package com.gameverse.spring;

import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import com.gameverse.model.dto.Categoria;
import java.util.Optional;

@Repository
public class CategoriaSpringRepository {

    private final JdbcTemplate jdbcTemplate;

    // FASE 4: Inyeccion de dependencias mediante Spring.
    public CategoriaSpringRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // Consulta las categorias registradas en MySQL.
    public List<String> listarCategorias() {

        String sql = "SELECT nombre FROM categorias ORDER BY nombre";

        return jdbcTemplate.queryForList(sql, String.class);
    }

    public List<Categoria> listarCategoriasCompletas() {
        String sql = """
                SELECT id_categoria, nombre, descripcion
                FROM categorias
                ORDER BY nombre
                """;
        return jdbcTemplate.query(sql, (rs, rowNum) -> new Categoria(
                rs.getInt("id_categoria"),
                rs.getString("nombre"),
                rs.getString("descripcion")
        ));
    }

    public Optional<Categoria> buscarPorId(int id) {
        String sql = """
                SELECT id_categoria, nombre, descripcion
                FROM categorias
                WHERE id_categoria = ?
                """;
        List<Categoria> resultado = jdbcTemplate.query(sql, (rs, rowNum) -> new Categoria(
                rs.getInt("id_categoria"),
                rs.getString("nombre"),
                rs.getString("descripcion")
        ), id);
        return resultado.stream().findFirst();
    }

    public boolean existeNombre(String nombre, Integer idExcluir) {
        if (idExcluir == null) {
            return Boolean.TRUE.equals(jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) > 0 FROM categorias WHERE LOWER(TRIM(nombre)) = LOWER(TRIM(?))",
                    Boolean.class,
                    nombre
            ));
        }
        return Boolean.TRUE.equals(jdbcTemplate.queryForObject(
                "SELECT COUNT(*) > 0 FROM categorias WHERE LOWER(TRIM(nombre)) = LOWER(TRIM(?)) AND id_categoria <> ?",
                Boolean.class,
                nombre,
                idExcluir
        ));
    }

    public int contarVideojuegos(int idCategoria) {
        Integer total = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM videojuegos WHERE id_categoria = ?",
                Integer.class,
                idCategoria
        );
        return total == null ? 0 : total;
    }

    public void crear(Categoria categoria) {
        jdbcTemplate.update(
                "INSERT INTO categorias (nombre, descripcion) VALUES (?, ?)",
                categoria.getNombre(),
                categoria.getDescripcion()
        );
    }

    public void actualizar(Categoria categoria) {
        jdbcTemplate.update(
                "UPDATE categorias SET nombre = ?, descripcion = ? WHERE id_categoria = ?",
                categoria.getNombre(),
                categoria.getDescripcion(),
                categoria.getId()
        );
    }

    public boolean eliminar(int id) {
        if (contarVideojuegos(id) > 0) {
            return false;
        }
        return jdbcTemplate.update(
                "DELETE FROM categorias WHERE id_categoria = ?",
                id
        ) > 0;
    }
}
