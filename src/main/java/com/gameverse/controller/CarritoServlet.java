package com.gameverse.controller;

import com.gameverse.inventory.InventoryService;
import com.gameverse.model.Promocion;
import com.gameverse.model.dto.Videojuego;
import com.gameverse.service.CarritoService;
import com.gameverse.service.PromocionService;

import jakarta.enterprise.inject.spi.CDI;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/carrito")
public class CarritoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession(false);

        if (sesion == null || sesion.getAttribute("usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try {
            CarritoService carritoService =
                    CDI.current().select(CarritoService.class).get();

            InventoryService inventoryService =
                    CDI.current().select(InventoryService.class).get();

            PromocionService promocionService =
                    CDI.current().select(PromocionService.class).get();

            Map<Integer, Integer> productos =
                    carritoService.obtenerProductos();

            List<Videojuego> videojuegos =
                    inventoryService.obtenerInventario();

            List<Promocion> todasLasPromociones =
                    promocionService.listarPromociones();

            // Obtener las promociones vigentes.
            Map<Integer, Promocion> promocionesVigentes =
                    new HashMap<>();

            for (Promocion promocion : todasLasPromociones) {

                if (!promocion.estaVigente()) {
                    continue;
                }

                for (Videojuego juego : videojuegos) {

                    if (juego.getId() == promocion.getIdVideojuego()
                            && promocion.getPrecioPromocional().compareTo(
                            BigDecimal.valueOf(juego.getPrecio())
                    ) < 0) {

                        Promocion anterior =
                                promocionesVigentes.get(juego.getId());

                        if (anterior == null
                                || promocion.getPrecioPromocional()
                                .compareTo(anterior.getPrecioPromocional()) < 0) {

                            promocionesVigentes.put(
                                    juego.getId(),
                                    promocion
                            );
                        }
                    }
                }
            }

            // Calcular el total utilizando el precio promocional cuando exista.
            BigDecimal total = BigDecimal.ZERO;

            for (Videojuego juego : videojuegos) {

                Integer cantidad = productos.get(juego.getId());

                if (cantidad != null && cantidad > 0) {

                    Promocion promocion =
                            promocionesVigentes.get(juego.getId());

                    BigDecimal precioFinal;

                    if (promocion != null) {
                        precioFinal = promocion.getPrecioPromocional();
                    } else {
                        precioFinal = BigDecimal.valueOf(juego.getPrecio());
                    }

                    BigDecimal subtotal = precioFinal.multiply(
                            BigDecimal.valueOf(cantidad)
                    );

                    total = total.add(subtotal);
                }
            }

            request.setAttribute("listaJuegos", videojuegos);
            request.setAttribute("productosCarrito", productos);
            request.setAttribute("totalCarrito", total);
            request.setAttribute("promociones", promocionesVigentes);

            request.getRequestDispatcher(
                    "/WEB-INF/views/carrito.jsp"
            ).forward(request, response);

        } catch (Exception e) {

            getServletContext().log("Error al cargar el carrito.", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "No fue posible cargar el carrito."
            );
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession sesion = request.getSession(false);

        if (sesion == null || sesion.getAttribute("usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try {
            String accion = request.getParameter("accion");

            int idVideojuego = Integer.parseInt(
                    request.getParameter("idVideojuego")
            );

            CarritoService carritoService =
                    CDI.current().select(CarritoService.class).get();

            switch (accion == null ? "" : accion) {

                case "agregar":

                    int cantidadAgregar = Integer.parseInt(
                            request.getParameter("cantidad")
                    );

                    carritoService.agregarProducto(
                            idVideojuego, cantidadAgregar
                    );

                    redirigir(request, response, "/catalogo",
                            "Videojuego agregado correctamente.");

                    break;

                case "actualizar":

                    int nuevaCantidad = Integer.parseInt(
                            request.getParameter("cantidad")
                    );

                    carritoService.actualizarCantidad(
                            idVideojuego, nuevaCantidad
                    );

                    redirigir(request, response, "/carrito",
                            "Cantidad actualizada correctamente.");

                    break;

                case "eliminar":

                    carritoService.eliminarProducto(idVideojuego);

                    redirigir(request, response, "/carrito",
                            "Producto eliminado del carrito.");

                    break;

                default:

                    throw new IllegalArgumentException(
                            "La acción solicitada no es válida."
                    );
            }

        } catch (NumberFormatException e) {

            redirigir(request, response, "/carrito",
                    "Los datos ingresados no son válidos.");

        } catch (IllegalArgumentException | IllegalStateException e) {

            redirigir(request, response, "/carrito", e.getMessage());
        }
    }

    private void redirigir(
            HttpServletRequest request,
            HttpServletResponse response,
            String ruta,
            String mensaje
    ) throws IOException {

        String texto = URLEncoder.encode(
                mensaje,
                StandardCharsets.UTF_8
        );

        response.sendRedirect(
                request.getContextPath() + ruta + "?mensaje=" + texto
        );
    }
}