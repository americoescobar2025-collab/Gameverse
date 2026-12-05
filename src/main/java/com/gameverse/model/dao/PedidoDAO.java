package com.gameverse.model.dao;

import com.gameverse.config.DatabaseConfig;
import com.gameverse.model.Pedido;
import com.gameverse.model.DetallePedido;
import jakarta.enterprise.context.ApplicationScoped;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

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

        List<DetallePedido> detalles = new ArrayList<>();

        String sql = "SELECT * FROM detalle_pedido "
                + "WHERE id_pedido = ?";

        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, idPedido);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    DetallePedido detalle = new DetallePedido();

                    detalle.setIdDetalle(
                            rs.getInt("id_detalle")
                    );

                    detalle.setIdPedido(
                            rs.getInt("id_pedido")
                    );

                    detalle.setIdVideojuego(
                            rs.getInt("id_videojuego")
                    );

                    // Primero establecer el precio
                    detalle.setPrecioUnitario(
                            rs.getBigDecimal("precio_unitario")
                    );

                    // Después establecer la cantidad
                    detalle.setCantidad(
                            rs.getInt("cantidad")
                    );

                    // Finalmente recuperar el subtotal guardado
                    detalle.setSubtotal(
                            rs.getBigDecimal("subtotal")
                    );

                    detalles.add(detalle);
                }
            }
        }

        return detalles;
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