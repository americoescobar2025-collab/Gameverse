package com.gameverse.model;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class CarritoTest {

    @Test
    void agregarMismoVideojuegoAcumulaLaCantidad() {
        Carrito carrito = new Carrito();

        carrito.agregarProducto(12, 1);
        carrito.agregarProducto(12, 2);

        assertEquals(3, carrito.getProductos().get(12));
    }

    @Test
    void actualizarEliminarYVaciarMantienenElEstadoDelCarrito() {
        Carrito carrito = new Carrito();
        carrito.agregarProducto(12, 2);
        carrito.agregarProducto(34, 1);

        carrito.actualizarCantidad(12, 4);
        carrito.eliminarProducto(34);
        assertEquals(4, carrito.getProductos().get(12));
        assertFalse(carrito.estaVacio());

        carrito.vaciar();

        assertTrue(carrito.estaVacio());
    }

    @Test
    void detallePedidoRecalculaSubtotalAlCambiarCantidad() {
        DetallePedido detalle = new DetallePedido(
                12,
                2,
                new BigDecimal("19.99")
        );

        assertEquals(new BigDecimal("39.98"), detalle.getSubtotal());

        detalle.setCantidad(3);

        assertEquals(new BigDecimal("59.97"), detalle.getSubtotal());
    }
}
