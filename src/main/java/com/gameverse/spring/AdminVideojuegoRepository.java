package com.gameverse.spring;

import java.util.List;
import java.util.Optional;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class AdminVideojuegoRepository {

    private final JdbcTemplate jdbcTemplate;

    public AdminVideojuegoRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<AdminVideojuego> listar() {
        String sql = """
                SELECT v.id_videojuego, v.titulo, v.descripcion, v.precio, v.stock,
                       v.plataforma, v.desarrollador, v.fecha_lanzamiento,
                       v.imagen_url, v.activo, v.id_categoria, c.nombre AS categoria
                FROM videojuegos v
                JOIN categorias c ON c.id_categoria = v.id_categoria
                ORDER BY v.titulo
                """;
        return jdbcTemplate.query(sql, (rs, rowNum) -> mapear(rs));
    }

    public Optional<AdminVideojuego> buscarPorId(int id) {
        String sql = """
                SELECT v.id_videojuego, v.titulo, v.descripcion, v.precio, v.stock,
                       v.plataforma, v.desarrollador, v.fecha_lanzamiento,
                       v.imagen_url, v.activo, v.id_categoria, c.nombre AS categoria
                FROM videojuegos v
                JOIN categorias c ON c.id_categoria = v.id_categoria
                WHERE v.id_videojuego = ?
                """;
        List<AdminVideojuego> resultado =
                jdbcTemplate.query(sql, (rs, rowNum) -> mapear(rs), id);
        return resultado.stream().findFirst();
    }

    public int crear(AdminVideojuego juego) {
        String fecha = juego.getFechaLanzamiento();
        return jdbcTemplate.update("""
                INSERT INTO videojuegos
                (titulo, descripcion, precio, stock, plataforma, desarrollador,
                 fecha_lanzamiento, imagen_url, activo, id_categoria)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                juego.getTitulo(), juego.getDescripcion(), juego.getPrecio(), juego.getStock(),
                juego.getPlataforma(), juego.getDesarrollador(),
                fecha == null || fecha.isBlank() ? null : fecha, juego.getImagenUrl(),
                juego.isActivo(), juego.getIdCategoria()
        );
    }

    public boolean actualizar(AdminVideojuego juego) {
        String fecha = juego.getFechaLanzamiento();
        return jdbcTemplate.update("""
                UPDATE videojuegos
                SET titulo = ?, descripcion = ?, precio = ?, stock = ?, plataforma = ?,
                    desarrollador = ?, fecha_lanzamiento = ?, imagen_url = ?,
                    activo = ?, id_categoria = ?
                WHERE id_videojuego = ?
                """,
                juego.getTitulo(), juego.getDescripcion(), juego.getPrecio(), juego.getStock(),
                juego.getPlataforma(), juego.getDesarrollador(),
                fecha == null || fecha.isBlank() ? null : fecha, juego.getImagenUrl(),
                juego.isActivo(), juego.getIdCategoria(), juego.getId()
        ) > 0;
    }

    public boolean ajustarStock(int id, int stock) {
        return jdbcTemplate.update(
                "UPDATE videojuegos SET stock = ? WHERE id_videojuego = ?",
                stock,
                id
        ) > 0;
    }

    public boolean desactivar(int id) {
        return jdbcTemplate.update(
                "UPDATE videojuegos SET activo = 0 WHERE id_videojuego = ?",
                id
        ) > 0;
    }

    private AdminVideojuego mapear(java.sql.ResultSet rs) throws java.sql.SQLException {
        AdminVideojuego juego = new AdminVideojuego();
        juego.setId(rs.getInt("id_videojuego"));
        juego.setTitulo(rs.getString("titulo"));
        juego.setDescripcion(rs.getString("descripcion"));
        juego.setPrecio(rs.getBigDecimal("precio"));
        juego.setStock(rs.getInt("stock"));
        juego.setPlataforma(rs.getString("plataforma"));
        juego.setDesarrollador(rs.getString("desarrollador"));
        java.sql.Date fecha = rs.getDate("fecha_lanzamiento");
        juego.setFechaLanzamiento(fecha == null ? "" : fecha.toString());
        juego.setImagenUrl(rs.getString("imagen_url"));
        juego.setActivo(rs.getBoolean("activo"));
        juego.setIdCategoria(rs.getInt("id_categoria"));
        juego.setCategoria(rs.getString("categoria"));
        return juego;
    }
}
