package com.gameverse.service;

import com.gameverse.model.Carrito;
import com.gameverse.model.dto.Videojuego;
import com.gameverse.model.dao.VideojuegoDAO;
import jakarta.enterprise.context.SessionScoped;
import jakarta.inject.Inject;

import java.io.Serializable;
import java.util.Map;

@SessionScoped
public class CarritoService implements Serializable {

    private static final long serialVersionUID = 1L;

    private Carrito carrito = new Carrito();

    @Inject
    private VideojuegoDAO videojuegoDAO;

    public void agregarProducto(int idVideojuego, int cantidad) {

        synchronized (carrito.getProductos()) {
            if (cantidad <= 0) {
                throw new IllegalArgumentException(
                        "La cantidad debe ser mayor que cero."
                );
            }

            Videojuego videojuego = videojuegoDAO.buscarActivoPorId(idVideojuego)
                    .orElseThrow(() -> new IllegalArgumentException(
                            "El videojuego no existe o ya no está disponible."
                    ));

            int cantidadActual = carrito.getProductos()
                    .getOrDefault(idVideojuego, 0);

            if (cantidad > videojuego.getStock() - cantidadActual) {
                throw new IllegalArgumentException(
                        "No hay suficientes existencias disponibles."
                );
            }

            carrito.agregarProducto(idVideojuego, cantidad);
        }
    }

    public void eliminarProducto(int idVideojuego) {
        synchronized (carrito.getProductos()) {
            carrito.eliminarProducto(idVideojuego);
        }
    }

    public void actualizarCantidad(int idVideojuego, int cantidad) {

        synchronized (carrito.getProductos()) {
            if (cantidad <= 0) {
                carrito.eliminarProducto(idVideojuego);
                return;
            }

            Videojuego videojuego = videojuegoDAO.buscarActivoPorId(idVideojuego)
                    .orElseThrow(() -> new IllegalArgumentException(
                            "El videojuego no existe o ya no está disponible."
                    ));

            if (cantidad > videojuego.getStock()) {
                throw new IllegalArgumentException(
                        "La cantidad supera las existencias disponibles."
                );
            }

            carrito.actualizarCantidad(idVideojuego, cantidad);
        }
    }

    public Map<Integer, Integer> obtenerProductos() {
        return carrito.getProductos();
    }

    public void vaciarCarrito() {
        synchronized (carrito.getProductos()) {
            carrito.vaciar();
        }
    }

    public boolean carritoVacio() {
        synchronized (carrito.getProductos()) {
            return carrito.estaVacio();
        }
    }
}