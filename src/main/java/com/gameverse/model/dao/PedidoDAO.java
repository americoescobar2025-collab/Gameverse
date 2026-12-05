package com.gameverse.model.dao;

import com.gameverse.config.DatabaseConfig;
import com.gameverse.model.Pedido;
import com.gameverse.model.DetallePedido;
import jakarta.enterprise.context.ApplicationScoped;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@ApplicationScoped
public class PedidoDAO {

    // Registrar un pedido
    public int registrar(Connection conn, Pedido pedido)
            throws SQLException {

        String sql = "INSERT INTO pedidos "
                + "(id_usuario, fecha_pedido, total, estado, metodo_pago) "
                + "VALUES (?, ?, ?, ?, ?)";

        try (PreparedStatement ps = conn.prepareStatement(
                sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, pedido.getIdUsuario());

            ps.setTimestamp(
                    2,
                    java.sql.Timestamp.valueOf(pedido.getFechaPedido())
            );

            ps.setBigDecimal(3, pedido.getTotal());
            ps.setString(4, pedido.getEstado());
            ps.setString(5, pedido.getMetodoPago());

            int filas = ps.executeUpdate();

            if (filas == 0) {
                throw new SQLException(
                        "No se pudo registrar el pedido."
                );
            }

            try (ResultSet rs = ps.getGeneratedKeys()) {

                if (rs.next()) {
                    return rs.getInt(1);
                }
            }

            throw new SQLException(
                    "No se pudo obtener el ID del pedido."
            );
        }
    }

    public Optional<Pedido> obtenerParaActualizacion(
            Connection conn,
            int idPedido
    ) throws SQLException {
        String sql = "SELECT * FROM pedidos WHERE id_pedido = ? FOR UPDATE";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idPedido);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next()
                        ? Optional.of(mapearPedido(rs))
                        : Optional.empty();
            }
        }
    }

    public long registrarVenta(Connection conn, BigDecimal total)
            throws SQLException {
        String sql = "INSERT INTO ventas (total) VALUES (?)";

        try (PreparedStatement ps = conn.prepareStatement(
                sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setBigDecimal(1, total);

            if (ps.executeUpdate() == 0) {
                throw new SQLException("No se pudo registrar la venta.");
            }

            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    return rs.getLong(1);
                }
            }
        }

        throw new SQLException("No se pudo obtener el ID de la venta.");
    }

    public void registrarDetalleVenta(
            Connection conn,
            long idVenta,
            DetallePedido detalle
    ) throws SQLException {
        String sql = """
                INSERT INTO detalle_ventas
                    (id_venta, id_videojuego, cantidad, precio_unitario)
                VALUES (?, ?, ?, ?)
                """;

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, idVenta);
            ps.setInt(2, detalle.getIdVideojuego());
            ps.setInt(3, detalle.getCantidad());
            ps.setBigDecimal(4, detalle.getPrecioUnitario());
            ps.executeUpdate();
        }
    }

    public boolean marcarRealizado(Connection conn, int idPedido)
            throws SQLException {
        String sql = """
                UPDATE pedidos
                SET estado = 'REALIZADO'
                WHERE id_pedido = ?
                  AND UPPER(estado) = 'PENDIENTE'
                """;

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idPedido);
            return ps.executeUpdate() == 1;
        }
    }

    // Registrar los detalles de un pedido
    public void registrarDetalle(
            Connection conn,
            int idPedido,
            DetallePedido detalle
    ) throws SQLException {

        String sql = "INSERT INTO detalle_pedido "
                + "(id_pedido, id_videojuego, cantidad, precio_unitario, subtotal) "
                + "VALUES (?, ?, ?, ?, ?)";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, idPedido);
            ps.setInt(2, detalle.getIdVideojuego());
            ps.setInt(3, detalle.getCantidad());
            ps.setBigDecimal(4, detalle.getPrecioUnitario());
            ps.setBigDecimal(5, detalle.getSubtotal());

            ps.executeUpdate();
        }
    }

    // Consultar los pedidos de un usuario
    public List<Pedido> listarPorUsuario(int idUsuario)
            throws SQLException {

        List<Pedido> pedidos = new ArrayList<>();

        String sql = "SELECT * FROM pedidos "
                + "WHERE id_usuario = ? "
                + "ORDER BY fecha_pedido DESC";

        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, idUsuario);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    pedidos.add(mapearPedido(rs));
                }
            }
        }

        return pedidos;
    }

    // Consultar todos los pedidos para el administrador
    public List<Pedido> listarTodos() throws SQLException {

        List<Pedido> pedidos = new ArrayList<>();

        String sql = "SELECT * FROM pedidos "
                + "ORDER BY fecha_pedido DESC";

        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                pedidos.add(mapearPedido(rs));
            }
        }

        return pedidos;
    }

    // Consultar los detalles de un pedido
    public List<DetallePedido> obtenerDetalles(int idPedido)
            throws SQLException {
        try (Connection conn = DatabaseConfig.getConnection()) {
            return obtenerDetalles(conn, idPedido);
        }
    }

    public List<DetallePedido> obtenerDetalles(
            Connection conn,
            int idPedido
    ) throws SQLException {
        List<DetallePedido> detalles = new ArrayList<>();

        String sql = "SELECT * FROM detalle_pedido "
                + "WHERE id_pedido = ?";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, idPedido);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    detalles.add(mapearDetalle(rs));
                }
            }
        }

        return detalles;
    }

    private DetallePedido mapearDetalle(ResultSet rs) throws SQLException {
        DetallePedido detalle = new DetallePedido();
        detalle.setIdDetalle(rs.getInt("id_detalle"));
        detalle.setIdPedido(rs.getInt("id_pedido"));
        detalle.setIdVideojuego(rs.getInt("id_videojuego"));
        detalle.setPrecioUnitario(rs.getBigDecimal("precio_unitario"));
        detalle.setCantidad(rs.getInt("cantidad"));
        detalle.setSubtotal(rs.getBigDecimal("subtotal"));
        return detalle;
    }

    // Convertir los datos de MySQL en un objeto Pedido
    private Pedido mapearPedido(ResultSet rs)
            throws SQLException {

        Pedido pedido = new Pedido();

        pedido.setIdPedido(
                rs.getInt("id_pedido")
        );

        pedido.setIdUsuario(
                rs.getInt("id_usuario")
        );

        pedido.setFechaPedido(
                rs.getTimestamp("fecha_pedido").toLocalDateTime()
        );

        pedido.setTotal(
                rs.getBigDecimal("total")
        );

        pedido.setEstado(
                rs.getString("estado")
        );

        pedido.setMetodoPago(
                rs.getString("metodo_pago")
        );

        return pedido;
    }
}