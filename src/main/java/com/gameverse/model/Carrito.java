package com.gameverse.model;

import java.io.Serializable;
import java.util.HashMap;
import java.util.Map;

public class Carrito implements Serializable {

    private static final long serialVersionUID = 1L;

    private Map<Integer, Integer> productos = new HashMap<>();

    public void agregarProducto(int idVideojuego, int cantidad) {
        if (cantidad <= 0) {
            throw new IllegalArgumentException(
                    "La cantidad debe ser mayor que cero."
            );
        }

        productos.put(
                idVideojuego,
                productos.getOrDefault(idVideojuego, 0) + cantidad
        );
    }

    public void eliminarProducto(int idVideojuego) {
        productos.remove(idVideojuego);
    }

    public void actualizarCantidad(int idVideojuego, int cantidad) {
        if (cantidad <= 0) {
            eliminarProducto(idVideojuego);
        } else if (productos.containsKey(idVideojuego)) {
            productos.put(idVideojuego, cantidad);
        }
    }

    public Map<Integer, Integer> getProductos() {
        return productos;
    }

    public void vaciar() {
        productos.clear();
    }

    public boolean estaVacio() {
        return productos.isEmpty();
    }
}