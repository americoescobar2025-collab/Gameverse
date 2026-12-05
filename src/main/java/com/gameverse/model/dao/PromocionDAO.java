package com.gameverse.model.dao;

import com.gameverse.config.DatabaseConfig;
import com.gameverse.model.Promocion;
import jakarta.enterprise.context.ApplicationScoped;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@ApplicationScoped
public class PromocionDAO {

    public void registrar(Promocion promocion) throws SQLException {

        String sql = """
                INSERT INTO promociones
                (id_videojuego, precio_promocional, fecha_inicio,
                 fecha_fin, activo)
                VALUES (?, ?, ?, ?, ?)
                """;

        try (Connection conexion = DatabaseConfig.getConnection();
             PreparedStatement ps = conexion.prepareStatement(sql)) {

            ps.setInt(1, promocion.getIdVideojuego());
            ps.setBigDecimal(2, promocion.getPrecioPromocional());
            ps.setTimestamp(3, Timestamp.valueOf(promocion.getFechaInicio()));
            ps.setTimestamp(4, Timestamp.valueOf(promocion.getFechaFin()));
            ps.setBoolean(5, promocion.isActivo());

            ps.executeUpdate();
        }
    }

    public Optional<Promocion> buscarVigentePorVideojuego(
            int idVideojuego) throws SQLException {

        String sql = """
                SELECT id_promocion, id_videojuego, precio_promocional,
                       fecha_inicio, fecha_fin, activo
                FROM promociones
                WHERE id_videojuego = ?
                  AND activo = TRUE
                  AND NOW() BETWEEN fecha_inicio AND fecha_fin
                ORDER BY precio_promocional ASC
                LIMIT 1
                """;

        try (Connection conexion = DatabaseConfig.getConnection();
             PreparedStatement ps = conexion.prepareStatement(sql)) {

            ps.setInt(1, idVideojuego);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return Optional.of(mapearPromocion(rs));
                }
            }
        }

        return Optional.empty();
    }

    public List<Promocion> listarTodas() throws SQLException {

        List<Promocion> promociones = new ArrayList<>();

        String sql = """
                SELECT id_promocion, id_videojuego, precio_promocional,
                       fecha_inicio, fecha_fin, activo
                FROM promociones
                ORDER BY id_promocion DESC
                """;

        try (Connection conexion = DatabaseConfig.getConnection();
             PreparedStatement ps = conexion.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                promociones.add(mapearPromocion(rs));
            }
        }

        return promociones;
    }

    private Promocion mapearPromocion(ResultSet rs)
            throws SQLException {

        Promocion promocion = new Promocion();

        promocion.setIdPromocion(rs.getInt("id_promocion"));
        promocion.setIdVideojuego(rs.getInt("id_videojuego"));
        promocion.setPrecioPromocional(
                rs.getBigDecimal("precio_promocional"));
        promocion.setFechaInicio(
                rs.getTimestamp("fecha_inicio").toLocalDateTime());
        promocion.setFechaFin(
                rs.getTimestamp("fecha_fin").toLocalDateTime());
        promocion.setActivo(rs.getBoolean("activo"));

        return promocion;
    }
}