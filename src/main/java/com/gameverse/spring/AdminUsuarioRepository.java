package com.gameverse.spring;

import com.gameverse.model.dto.Usuario;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public class AdminUsuarioRepository {

    private final JdbcTemplate jdbcTemplate;

    public AdminUsuarioRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<Usuario> listar(String filtro) {
        String sql = """
                SELECT id_usuario, nombre, correo, activo, rol
                FROM usuarios
                """;
        if (filtro != null && !filtro.isBlank()) {
            sql += """
                    WHERE nombre LIKE ? OR correo LIKE ?
                    """;
            String criterio = "%" + filtro.trim() + "%";
            return jdbcTemplate.query(sql + " ORDER BY id_usuario",
                    (rs, rowNum) -> mapear(rs),
                    criterio, criterio);
        }
        return jdbcTemplate.query(sql + " ORDER BY id_usuario",
                (rs, rowNum) -> mapear(rs));
    }

    public List<Integer> bloquearAdministradoresActivos() {
        return jdbcTemplate.query("""
                SELECT id_usuario
                FROM usuarios
                WHERE rol = 'ADMIN' AND activo = 1
                ORDER BY id_usuario
                FOR UPDATE
                """,
                (rs, rowNum) -> rs.getInt("id_usuario")
        );
    }

    public Optional<Usuario> buscarPorIdParaActualizar(int id) {
        List<Usuario> resultado = jdbcTemplate.query("""
                SELECT id_usuario, nombre, correo, activo, rol
                FROM usuarios
                WHERE id_usuario = ?
                FOR UPDATE
                """,
                (rs, rowNum) -> mapear(rs),
                id
        );
        return resultado.stream().findFirst();
    }

    public void actualizarAcceso(int id, String rol, boolean activo) {
        jdbcTemplate.update("""
                UPDATE usuarios
                SET rol = ?, activo = ?
                WHERE id_usuario = ?
                """,
                rol, activo, id
        );
    }

    private Usuario mapear(java.sql.ResultSet rs) throws java.sql.SQLException {
        Usuario usuario = new Usuario(
                rs.getInt("id_usuario"),
                rs.getString("nombre"),
                rs.getString("correo"),
                rs.getBoolean("activo")
        );
        usuario.setRol(rs.getString("rol"));
        return usuario;
    }
}
