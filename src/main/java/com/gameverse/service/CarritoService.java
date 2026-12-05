package com.gameverse.service;

import com.gameverse.model.Carrito;
import com.gameverse.model.dto.Videojuego;
import com.gameverse.inventory.InventoryService;
import jakarta.enterprise.context.SessionScoped;
import jakarta.inject.Inject;

import java.io.Serializable;
import java.util.Map;

@SessionScoped
public class CarritoService implements Serializable {

    private static final long serialVersionUID = 1L;

    private Carrito carrito = new Carrito();

    @Inject
    private InventoryService inventoryService;

    public void agregarProducto(int idVideojuego, int cantidad) {

        if (cantidad <= 0) {
            throw new IllegalArgumentException(
                    "La cantidad debe ser mayor que cero."
            );
        }

        Videojuego videojuego = inventoryService.buscarPorId(idVideojuego)
                .orElseThrow(() -> new IllegalArgumentException(
                        "El videojuego no existe."
                ));

        int cantidadActual = carrito.getProductos()
                .getOrDefault(idVideojuego, 0);

        if (cantidadActual + cantidad > videojuego.getStock()) {
            throw new IllegalArgumentException(
                    "No hay suficientes existencias disponibles."
            );
        }

        carrito.agregarProducto(idVideojuego, cantidad);
    }

    public void eliminarProducto(int idVideojuego) {
        carrito.eliminarProducto(idVideojuego);
    }

    public void actualizarCantidad(int idVideojuego, int cantidad) {

        if (cantidad <= 0) {
            carrito.eliminarProducto(idVideojuego);
            return;
        }

        Videojuego videojuego = inventoryService.buscarPorId(idVideojuego)
                .orElseThrow(() -> new IllegalArgumentException(
                        "El videojuego no existe."
                ));

        if (cantidad > videojuego.getStock()) {
            throw new IllegalArgumentException(
                    "La cantidad supera las existencias disponibles."
            );
        }

        carrito.actualizarCantidad(idVideojuego, cantidad);
    }

    public Map<Integer, Integer> obtenerProductos() {
        return carrito.getProductos();
    }

    public void vaciarCarrito() {
        carrito.vaciar();
    }

    public boolean carritoVacio() {
        return carrito.estaVacio();
    }
}