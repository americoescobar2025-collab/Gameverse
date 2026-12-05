package com.gameverse.controller;

import com.gameverse.model.dto.Usuario;
import com.gameverse.security.ComprasCsrfToken;
import com.gameverse.service.PedidoService;

import jakarta.enterprise.inject.spi.CDI;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/pedido")
public class PedidoServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Verificar que exista una sesión iniciada
        HttpSession sesion = request.getSession(false);

        if (sesion == null || sesion.getAttribute("usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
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
            // Obtener el usuario que inició sesión
            Usuario usuario = (Usuario) sesion.getAttribute("usuario");

            int idUsuario = usuario.getId();

            // Obtener el servicio administrado por CDI
            PedidoService pedidoService =
                    CDI.current().select(PedidoService.class).get();

            // Procesar la compra
            int idPedido = pedidoService.confirmarCompra(idUsuario);

            // Guardar el número del pedido en la sesión
            sesion.setAttribute("ultimoPedido", idPedido);
            sesion.setAttribute("carritoCantidad", 0L);

            // Redirigir a la confirmación
            response.sendRedirect(
                    request.getContextPath()
                            + "/pedido?estado=exitoso"
            );

        } catch (IllegalArgumentException | IllegalStateException e) {
            String textoMensaje = e.getMessage();

            if (e.getCause() != null) {
                getServletContext().log(
                        "Error de persistencia al procesar la compra.", e
                );
                textoMensaje = "No fue posible completar la compra.";
            }

            String mensaje = java.net.URLEncoder.encode(
                    textoMensaje == null
                            ? "No fue posible completar la compra."
                            : textoMensaje,
                    java.nio.charset.StandardCharsets.UTF_8
            );

            response.sendRedirect(
                    request.getContextPath()
                            + "/carrito?error=" + mensaje
            );
        } catch (Exception e) {

            getServletContext().log(
                    "Error al procesar la compra.", e
            );

            String mensaje = java.net.URLEncoder.encode(
                    "No fue posible completar la compra.",
                    java.nio.charset.StandardCharsets.UTF_8
            );

            response.sendRedirect(
                    request.getContextPath()
                            + "/carrito?error=" + mensaje
            );
        }
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession(false);

        if (sesion == null || sesion.getAttribute("usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String estado = request.getParameter("estado");

        if ("exitoso".equals(estado)) {
            Object ultimoPedido = sesion.getAttribute("ultimoPedido");

            if (!(ultimoPedido instanceof Integer)) {
                response.sendRedirect(
                        request.getContextPath() + "/carrito"
                );
                return;
            }

            request.setAttribute(
                    "idPedido",
                    ultimoPedido
            );

            request.getRequestDispatcher(
                    "/WEB-INF/views/compra-exitosa.jsp"
            ).forward(request, response);

        } else {
            response.sendRedirect(
                    request.getContextPath() + "/carrito"
            );
        }
    }
}