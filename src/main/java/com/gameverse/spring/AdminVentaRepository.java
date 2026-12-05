package com.gameverse.spring;

import java.math.BigDecimal;
import java.sql.Statement;
import java.util.List;
import java.util.Optional;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;

@Repository
public class AdminVentaRepository {

    private final JdbcTemplate jdbcTemplate;

    public AdminVentaRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public AdminDashboardResumen obtenerResumenMes() {
        return jdbcTemplate.queryForObject("""
                SELECT COALESCE(SUM(total), 0) AS ingresos_mes,
                       COUNT(*) AS ventas_mes
                FROM ventas
                WHERE fecha_venta >= DATE_FORMAT(CURRENT_DATE, '%Y-%m-01')
                  AND fecha_venta < DATE_FORMAT(
                      CURRENT_DATE + INTERVAL 1 MONTH, '%Y-%m-01'
                  )
                """,
                (rs, rowNum) -> new AdminDashboardResumen(
                        rs.getBigDecimal("ingresos_mes"),
                        rs.getInt("ventas_mes")
                )
        );
    }

    public List<AdminJuegoMasVendido> listarMasVendidosDelMes() {
        return jdbcTemplate.query("""
                SELECT juego.titulo,
                       SUM(detalle.cantidad) AS unidades,
                       SUM(detalle.cantidad * detalle.precio_unitario) AS ingresos
                FROM ventas venta
                JOIN detalle_ventas detalle ON detalle.id_venta = venta.id_venta
                JOIN videojuegos juego
                  ON juego.id_videojuego = detalle.id_videojuego
                WHERE venta.fecha_venta >= DATE_FORMAT(CURRENT_DATE, '%Y-%m-01')
                  AND venta.fecha_venta < DATE_FORMAT(
                      CURRENT_DATE + INTERVAL 1 MONTH, '%Y-%m-01'
                  )
                GROUP BY juego.id_videojuego, juego.titulo
                ORDER BY unidades DESC, ingresos DESC, juego.titulo
                LIMIT 5
                """,
                (rs, rowNum) -> new AdminJuegoMasVendido(
                        rs.getString("titulo"),
                        rs.getInt("unidades"),
                        rs.getBigDecimal("ingresos")
                )
        );
    }

    public List<AdminVentaReciente> listarVentasRecientes() {
        return jdbcTemplate.query("""
                SELECT venta.id_venta,
                       DATE_FORMAT(venta.fecha_venta, '%d/%m/%Y %H:%i') AS fecha,
                       COALESCE(SUM(detalle.cantidad), 0) AS unidades,
                       venta.total
                FROM ventas venta
                LEFT JOIN detalle_ventas detalle
                  ON detalle.id_venta = venta.id_venta
                GROUP BY venta.id_venta, venta.fecha_venta, venta.total
                ORDER BY venta.fecha_venta DESC, venta.id_venta DESC
                LIMIT 5
                """,
                (rs, rowNum) -> new AdminVentaReciente(
                        rs.getLong("id_venta"),
                        rs.getString("fecha"),
                        rs.getInt("unidades"),
                        rs.getBigDecimal("total")
                )
        );
    }

    public Optional<AdminVideojuego> buscarProductoParaVenta(int id) {
        List<AdminVideojuego> resultado = jdbcTemplate.query("""
                SELECT id_videojuego, titulo, precio, stock
                FROM videojuegos
                WHERE id_videojuego = ? AND activo = 1
                FOR UPDATE
                """,
                (rs, rowNum) -> {
                    AdminVideojuego juego = new AdminVideojuego();
                    juego.setId(rs.getInt("id_videojuego"));
                    juego.setTitulo(rs.getString("titulo"));
                    juego.setPrecio(rs.getBigDecimal("precio"));
                    juego.setStock(rs.getInt("stock"));
                    return juego;
                },
                id
        );
        return resultado.stream().findFirst();
    }

    public long crearVenta(BigDecimal total) {
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            var statement = connection.prepareStatement(
                    "INSERT INTO ventas (total) VALUES (?)",
                    Statement.RETURN_GENERATED_KEYS
            );
            statement.setBigDecimal(1, total);
            return statement;
        }, keyHolder);

        Number key = keyHolder.getKey();
        if (key == null) {
            throw new IllegalStateException("No se pudo obtener el identificador de la venta.");
        }
        return key.longValue();
    }

    public boolean descontarStock(int idVideojuego, int cantidad) {
        return jdbcTemplate.update("""
                UPDATE videojuegos
                SET stock = stock - ?
                WHERE id_videojuego = ? AND activo = 1 AND stock >= ?
                """,
                cantidad, idVideojuego, cantidad
        ) == 1;
    }

    public void agregarDetalle(
            long idVenta,
            int idVideojuego,
            int cantidad,
            BigDecimal precioUnitario
    ) {
        jdbcTemplate.update("""
                INSERT INTO detalle_ventas
                    (id_venta, id_videojuego, cantidad, precio_unitario)
                VALUES (?, ?, ?, ?)
                """,
                idVenta, idVideojuego, cantidad, precioUnitario
        );
    }
}
