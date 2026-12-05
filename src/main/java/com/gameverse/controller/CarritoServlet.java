package com.gameverse.controller;

import com.gameverse.model.Promocion;
import com.gameverse.model.dao.VideojuegoDAO;
import com.gameverse.model.dto.Videojuego;
import com.gameverse.security.ComprasCsrfToken;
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
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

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

            VideojuegoDAO videojuegoDAO =
                    CDI.current().select(VideojuegoDAO.class).get();

            PromocionService promocionService =
                    CDI.current().select(PromocionService.class).get();

            List<Videojuego> videojuegos =
                    videojuegoDAO.obtenerActivos();

            Map<Integer, Integer> productosSesion =
                    carritoService.obtenerProductos();
            Map<Integer, Integer> productos = new HashMap<>();
            synchronized (productosSesion) {
                productos.putAll(productosSesion);
            }

            Set<Integer> idsDisponibles = new HashSet<>();
            for (Videojuego juego : videojuegos) {
                if (juego.getStock() > 0) {
                    idsDisponibles.add(juego.getId());
                }
            }

            boolean productosNoDisponibles = false;
            for (Integer idVideojuego : productos.keySet()) {
                if (!idsDisponibles.contains(idVideojuego)) {
                    carritoService.eliminarProducto(idVideojuego);
                    productosNoDisponibles = true;
                }
            }
            productos.keySet().removeIf(
                    idVideojuego -> !idsDisponibles.contains(idVideojuego)
            );
            actualizarCantidadCarrito(sesion, productos);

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
            if (productosNoDisponibles) {
                request.setAttribute(
                        "mensajeCarrito",
                        "Se quitaron del carrito productos que ya no están disponibles."
                );
            }
            request.setAttribute(
                    "csrfToken",
                    ComprasCsrfToken.obtener(sesion)
            );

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
            if (esSolicitudAjax(request)) {
                responderErrorAjax(
                        response,
                        HttpServletResponse.SC_UNAUTHORIZED,
                        "Sesion expirada."
                );
            } else {
                response.sendRedirect(request.getContextPath() + "/login");
            }
            return;
        }

        if (!ComprasCsrfToken.validar(
                sesion,
                request.getParameter("_csrf")
        )) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "La solicitud no contiene un token CSRF válido."
            );
            return;
        }

        try {
            String accion = request.getParameter("accion");

            int idVideojuego = Integer.parseInt(
                    request.getParameter("idVideojuego")
            );

            CarritoService carritoService =
                    CDI.current().select(CarritoService.class).get();

            String ruta;
            String mensaje;
            switch (accion == null ? "" : accion) {

                case "agregar":

                    int cantidadAgregar = Integer.parseInt(
                            request.getParameter("cantidad")
                    );

                    carritoService.agregarProducto(
                            idVideojuego, cantidadAgregar
                    );

                    ruta = "/catalogo";
                    mensaje = "Videojuego agregado correctamente.";
                    break;

                case "actualizar":

                    int nuevaCantidad = Integer.parseInt(
                            request.getParameter("cantidad")
                    );

                    carritoService.actualizarCantidad(
                            idVideojuego, nuevaCantidad
                    );

                    ruta = "/carrito";
                    mensaje = "Cantidad actualizada correctamente.";
                    break;

                case "eliminar":

                    carritoService.eliminarProducto(idVideojuego);

                    ruta = "/carrito";
                    mensaje = "Producto eliminado del carrito.";
                    break;

                default:

                    throw new IllegalArgumentException(
                            "La acción solicitada no es válida."
                    );
            }

            long cantidadCarrito = actualizarCantidadCarrito(
                    sesion,
                    carritoService.obtenerProductos()
            );

            if (esSolicitudAjax(request)
                    && "agregar".equals(accion)) {
                response.setStatus(HttpServletResponse.SC_OK);
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                response.getWriter().write(
                        "{\"cantidad\":" + cantidadCarrito + "}"
                );
                return;
            }

            redirigir(request, response, ruta, mensaje);

        } catch (NumberFormatException e) {

            if (esSolicitudAjax(request)) {
                responderErrorAjax(
                        response,
                        HttpServletResponse.SC_BAD_REQUEST,
                        "Los datos ingresados no son validos."
                );
            } else {
                redirigir(request, response, "/carrito",
                        "Los datos ingresados no son válidos.");
            }

        } catch (IllegalArgumentException | IllegalStateException e) {

            if (esSolicitudAjax(request)) {
                int estado = e instanceof IllegalStateException
                        ? HttpServletResponse.SC_CONFLICT
                        : HttpServletResponse.SC_BAD_REQUEST;
                responderErrorAjax(
                        response,
                        estado,
                        "No se pudo actualizar el carrito."
                );
            } else {
                redirigir(request, response, "/carrito", e.getMessage());
            }
        }
    }

    private long actualizarCantidadCarrito(
            HttpSession sesion,
            Map<Integer, Integer> productos
    ) {
        long cantidad = 0;
        synchronized (productos) {
            for (Integer unidades : productos.values()) {
                if (unidades != null && unidades > 0) {
                    cantidad += unidades;
                }
            }
        }
        sesion.setAttribute("carritoCantidad", cantidad);
        return cantidad;
    }

    private boolean esSolicitudAjax(HttpServletRequest request) {
        return "XMLHttpRequest".equalsIgnoreCase(
                request.getHeader("X-Requested-With")
        );
    }

    private void responderErrorAjax(
            HttpServletResponse response,
            int estado,
            String mensaje
    ) throws IOException {
        response.setStatus(estado);
        response.setContentType("text/plain");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(mensaje);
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