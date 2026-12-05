package com.gameverse.spring;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class PromocionLanzamientoRepository {

    private final JdbcTemplate jdbc;

    public PromocionLanzamientoRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<Map<String, Object>> listarDestacados() {
        return jdbc.queryForList("""
            SELECT v.id_videojuego, v.titulo, v.descripcion,
                   v.precio, v.stock, v.plataforma, v.imagen_url,
                   c.nombre AS categoria,
                   COALESCE(SUM(d.cantidad), 0) AS unidades_vendidas
            FROM videojuegos v
            JOIN categorias c
              ON c.id_categoria = v.id_categoria
            LEFT JOIN detalle_ventas d
              ON d.id_videojuego = v.id_videojuego
            WHERE v.activo = 1
              AND v.stock > 0
            GROUP BY v.id_videojuego, v.titulo, v.descripcion,
                     v.precio, v.stock, v.plataforma, v.imagen_url,
                     c.nombre
            ORDER BY unidades_vendidas DESC, v.titulo
            LIMIT 4
            """);
    }

    // Consultar ofertas validas vinculadas al inventario.
    public List<Map<String, Object>> listarOfertas() {
        return jdbc.queryForList("""
            SELECT v.id_videojuego, v.titulo,
                   v.descripcion, v.plataforma,
                   v.precio AS precio_original,
                   p.precio_oferta, v.stock,
                   v.imagen_url,
                   ROUND((1 - p.precio_oferta /
                   NULLIF(v.precio, 0)) * 100) AS descuento
            FROM promociones p
            INNER JOIN videojuegos v
                ON p.id_videojuego = v.id_videojuego
            WHERE p.activo = 1
              AND v.activo = 1
              AND v.stock > 0
              AND p.precio_oferta < v.precio
            ORDER BY v.titulo
            """);
    }

    public Map<Integer, BigDecimal> listarPreciosOferta() {
        return jdbc.query("""
            SELECT id_videojuego, precio_oferta
            FROM promociones
            WHERE activo = 1
            """, rs -> {
                Map<Integer, BigDecimal> ofertas = new LinkedHashMap<>();
                while (rs.next()) {
                    ofertas.put(
                            rs.getInt("id_videojuego"),
                            rs.getBigDecimal("precio_oferta")
                    );
                }
                return ofertas;
            });
    }

    public Optional<BigDecimal> buscarPrecioVideojuegoActivo(int idVideojuego) {
        return jdbc.query("""
            SELECT precio
            FROM videojuegos
            WHERE id_videojuego = ?
              AND activo = 1
            """, rs -> rs.next()
                ? Optional.of(rs.getBigDecimal("precio"))
                : Optional.empty(), idVideojuego);
    }

    public void guardarOferta(int idVideojuego, BigDecimal precioOferta) {
        jdbc.update("""
            INSERT INTO promociones (id_videojuego, precio_oferta, activo)
            VALUES (?, ?, 1)
            ON DUPLICATE KEY UPDATE
                precio_oferta = VALUES(precio_oferta),
                activo = 1
            """, idVideojuego, precioOferta);
    }

    public boolean desactivarOferta(int idVideojuego) {
        return jdbc.update("""
            UPDATE promociones
            SET activo = 0
            WHERE id_videojuego = ?
              AND activo = 1
            """, idVideojuego) > 0;
    }

    // Consultar futuros lanzamientos sin afectar el inventario.
    public List<Map<String, Object>> listarLanzamientos() {
        return jdbc.queryForList("""
            SELECT id_lanzamiento, titulo, descripcion,
                   plataforma, fecha_lanzamiento, imagen_url
            FROM proximos_lanzamientos
            WHERE activo = 1
              AND (fecha_lanzamiento IS NULL
                   OR fecha_lanzamiento >= CURRENT_DATE)
            ORDER BY fecha_lanzamiento IS NULL,
                     fecha_lanzamiento, titulo
            """);
    }
}