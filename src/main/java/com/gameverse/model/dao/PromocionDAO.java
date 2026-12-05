package com.gameverse.model.dao;

import com.gameverse.config.DatabaseConfig;
import com.gameverse.model.Promocion;
import jakarta.enterprise.context.ApplicationScoped;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@ApplicationScoped
public class PromocionDAO {

    public void registrar(Promocion promocion) throws SQLException {

        String sql = """
                INSERT INTO promociones
                (id_videojuego, precio_oferta, activo)
                VALUES (?, ?, ?)
                ON DUPLICATE KEY UPDATE
                    precio_oferta = VALUES(precio_oferta),
                    activo = VALUES(activo)
                """;

        try (Connection conexion = DatabaseConfig.getConnection();
             PreparedStatement ps = conexion.prepareStatement(sql)) {

            ps.setInt(1, promocion.getIdVideojuego());
            ps.setBigDecimal(2, promocion.getPrecioPromocional());
            ps.setBoolean(3, promocion.isActivo());

            ps.executeUpdate();
        }
    }

    public Optional<Promocion> buscarVigentePorVideojuego(
            int idVideojuego) throws SQLException {

        String sql = """
                SELECT p.id_promocion, p.id_videojuego,
                       p.precio_oferta AS precio_promocional, p.activo
                FROM promociones p
                JOIN videojuegos v
                  ON v.id_videojuego = p.id_videojuego
                WHERE p.id_videojuego = ?
                  AND p.activo = TRUE
                  AND p.precio_oferta < v.precio
                ORDER BY p.precio_oferta ASC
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
                SELECT id_promocion, id_videojuego,
                       precio_oferta AS precio_promocional, activo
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
        promocion.setActivo(rs.getBoolean("activo"));

        return promocion;
    }
}