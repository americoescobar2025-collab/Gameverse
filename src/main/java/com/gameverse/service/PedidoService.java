package com.gameverse.service;

import com.gameverse.config.DatabaseConfig;
import com.gameverse.model.DetallePedido;
import com.gameverse.model.Pedido;
import com.gameverse.model.dao.PedidoDAO;
import jakarta.enterprise.context.ApplicationScoped;
import jakarta.inject.Inject;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@ApplicationScoped
public class PedidoService {

    @Inject
    private PedidoDAO pedidoDAO;

    @Inject
    private CarritoService carritoService;

    public int confirmarCompra(int idUsuario) {

        if (idUsuario <= 0) {
            throw new IllegalArgumentException(
                    "El identificador del usuario no es válido."
            );
        }

        Map<Integer, Integer> productos =
                carritoService.obtenerProductos();

        if (productos == null) {
            throw new IllegalStateException("El carrito está vacío.");
        }

        synchronized (productos) {
            if (productos.isEmpty()) {
                throw new IllegalStateException("El carrito está vacío.");
            }

            return confirmarCompraBloqueada(idUsuario, productos);
        }
    }

    private int confirmarCompraBloqueada(
            int idUsuario,
            Map<Integer, Integer> productos
    ) {
        try (Connection conn = DatabaseConfig.getConnection()) {

            conn.setAutoCommit(false);

            try {
                List<DetallePedido> detalles = new ArrayList<>();
                BigDecimal total = BigDecimal.ZERO;

                String sql = """
                        SELECT v.precio, v.stock,
                        (
                            SELECT MIN(p.precio_oferta)
                            FROM promociones p
                            WHERE p.id_videojuego = v.id_videojuego
                              AND p.activo = TRUE
                              AND p.precio_oferta < v.precio
                        ) AS precio_promocional
                        FROM videojuegos v
                        WHERE v.id_videojuego = ?
                          AND v.activo = TRUE
                        FOR UPDATE
                        """;

                for (Map.Entry<Integer, Integer> producto
                        : productos.entrySet()) {

                    int idVideojuego = producto.getKey();
                    int cantidad = producto.getValue();

                    if (cantidad <= 0) {
                        throw new IllegalArgumentException(
                                "La cantidad no es válida."
                        );
                    }

                    try (PreparedStatement ps =
                                 conn.prepareStatement(sql)) {

                        ps.setInt(1, idVideojuego);

                        try (ResultSet rs = ps.executeQuery()) {

                            if (!rs.next()) {
                                throw new IllegalArgumentException(
                                        "El videojuego ya no está disponible."
                                );
                            }

                            BigDecimal precioNormal =
                                    rs.getBigDecimal("precio");

                            BigDecimal precioPromocional =
                                    rs.getBigDecimal("precio_promocional");

                            int stock = rs.getInt("stock");

                            if (stock < cantidad) {
                                throw new IllegalStateException(
                                        "Stock insuficiente para el videojuego "
                                                + idVideojuego
                                );
                            }

                            BigDecimal precioFinal =
                                    precioPromocional != null
                                            ? precioPromocional
                                            : precioNormal;

                            DetallePedido detalle =
                                    new DetallePedido(
                                            idVideojuego,
                                            cantidad,
                                            precioFinal
                                    );

                            detalles.add(detalle);

                            total = total.add(detalle.getSubtotal());
                        }
                    }
                }

                Pedido pedido = new Pedido(idUsuario, total);

                int idPedido = pedidoDAO.registrar(conn, pedido);

                for (DetallePedido detalle : detalles) {

                    pedidoDAO.registrarDetalle(
                            conn,
                            idPedido,
                            detalle
                    );

                    String actualizarStock =
                            "UPDATE videojuegos "
                                    + "SET stock = stock - ? "
                                    + "WHERE id_videojuego = ? "
                                    + "AND stock >= ?";

                    try (PreparedStatement ps =
                                 conn.prepareStatement(actualizarStock)) {

                        ps.setInt(1, detalle.getCantidad());
                        ps.setInt(2, detalle.getIdVideojuego());
                        ps.setInt(3, detalle.getCantidad());

                        int filas = ps.executeUpdate();

                        if (filas != 1) {
                            throw new IllegalStateException(
                                    "No se pudo actualizar el inventario."
                            );
                        }
                    }
                }

                conn.commit();

                carritoService.vaciarCarrito();

                return idPedido;

            } catch (Exception e) {

                try {
                    conn.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }

                if (e instanceof IllegalArgumentException
                        || e instanceof IllegalStateException) {
                    throw (RuntimeException) e;
                }

                throw new IllegalStateException(
                        "No fue posible completar la compra.",
                        e
                );
            }

        } catch (SQLException e) {

            throw new IllegalStateException(
                    "No fue posible completar la compra.",
                    e
            );
        }
    }

    public List<Pedido> obtenerHistorial(int idUsuario) {
        try {
            return pedidoDAO.listarPorUsuario(idUsuario);
        } catch (SQLException e) {
            throw new IllegalStateException(
                    "Error al consultar el historial de compras.", e
            );
        }
    }

    public List<Pedido> listarPedidosAdmin() {
        try {
            return pedidoDAO.listarTodos();
        } catch (SQLException e) {
            throw new IllegalStateException(
                    "Error al consultar los pedidos.", e
            );
        }
    }

    public void marcarPedidoRealizado(int idPedido) {
        if (idPedido <= 0) {
            throw new IllegalArgumentException(
                    "El identificador del pedido no es valido."
            );
        }

        try (Connection conn = DatabaseConfig.getConnection()) {
            conn.setAutoCommit(false);

            try {
                Pedido pedido = pedidoDAO.obtenerParaActualizacion(
                                conn,
                                idPedido
                        )
                        .orElseThrow(() -> new IllegalArgumentException(
                                "El pedido no existe."
                        ));

                if (!"PENDIENTE".equalsIgnoreCase(pedido.getEstado())) {
                    throw new IllegalStateException(
                            "El pedido ya fue procesado."
                    );
                }

                List<DetallePedido> detalles =
                        pedidoDAO.obtenerDetalles(conn, idPedido);
                if (detalles.isEmpty()) {
                    throw new IllegalStateException(
                            "El pedido no tiene productos."
                    );
                }

                long idVenta = pedidoDAO.registrarVenta(
                        conn,
                        pedido.getTotal()
                );
                for (DetallePedido detalle : detalles) {
                    pedidoDAO.registrarDetalleVenta(
                            conn,
                            idVenta,
                            detalle
                    );
                }

                if (!pedidoDAO.marcarRealizado(conn, idPedido)) {
                    throw new IllegalStateException(
                            "No se pudo actualizar el estado del pedido."
                    );
                }

                conn.commit();
            } catch (Exception e) {
                try {
                    conn.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }

                if (e instanceof IllegalArgumentException
                        || e instanceof IllegalStateException) {
                    throw (RuntimeException) e;
                }

                throw new IllegalStateException(
                        "No fue posible registrar la venta del pedido.",
                        e
                );
            }
        } catch (SQLException e) {
            throw new IllegalStateException(
                    "No fue posible registrar la venta del pedido.",
                    e
            );
        }
    }

    public List<DetallePedido> obtenerDetallesPedido(int idPedido) {

        if (idPedido <= 0) {
            throw new IllegalArgumentException(
                    "El identificador del pedido no es válido."
            );
        }

        try {
            return pedidoDAO.obtenerDetalles(idPedido);
        } catch (SQLException e) {
            throw new IllegalStateException(
                    "Error al consultar los detalles del pedido.", e
            );
        }
    }
}