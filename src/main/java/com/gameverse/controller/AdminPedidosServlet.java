package com.gameverse.controller;

import com.gameverse.model.Pedido;
import com.gameverse.model.DetallePedido;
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
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

@WebServlet("/admin/pedidos")
public class AdminPedidosServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession(false);

        if (sesion == null || sesion.getAttribute("usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Object usuarioEnSesion = sesion.getAttribute("usuario");

        if (!(usuarioEnSesion instanceof Usuario usuario)
                || !"ADMIN".equalsIgnoreCase(usuario.getRol())) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "No tienes permisos para consultar los pedidos."
            );
            return;
        }

        try {
            PedidoService pedidoService =
                    CDI.current().select(PedidoService.class).get();

            List<Pedido> pedidos =
                    pedidoService.listarPedidosAdmin();

            request.setAttribute("listaPedidos", pedidos);
            request.setAttribute("mensaje", request.getParameter("mensaje"));
            request.setAttribute("error", request.getParameter("error"));
            request.setAttribute(
                    "csrfToken",
                    ComprasCsrfToken.obtener(sesion)
            );

            // Consultar detalles cuando se selecciona un pedido
            String idPedidoParametro =
                    request.getParameter("idPedido");

            if (idPedidoParametro != null
                    && !idPedidoParametro.isBlank()) {

                int idPedido = Integer.parseInt(idPedidoParametro);

                if (idPedido <= 0) {
                    response.sendError(
                            HttpServletResponse.SC_BAD_REQUEST,
                            "El número de pedido no es válido."
                    );
                    return;
                }

                List<DetallePedido> detalles =
                        pedidoService.obtenerDetallesPedido(idPedido);

                request.setAttribute("detallesPedido", detalles);
                request.setAttribute("pedidoSeleccionado", idPedido);
            }

            request.getRequestDispatcher(
                    "/WEB-INF/views/admin-pedidos.jsp"
            ).forward(request, response);

        } catch (NumberFormatException e) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "El número de pedido no es válido."
            );

        } catch (Exception e) {

            getServletContext().log(
                    "Error al consultar los pedidos administrativos.", e
            );

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "No fue posible cargar los pedidos."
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

        Object usuarioEnSesion = sesion.getAttribute("usuario");
        if (!(usuarioEnSesion instanceof Usuario usuario)
                || !"ADMIN".equalsIgnoreCase(usuario.getRol())) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "No tienes permisos para modificar los pedidos."
            );
            return;
        }

        if (!ComprasCsrfToken.validar(
                sesion,
                request.getParameter("_csrf")
        )) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "La solicitud no tiene un token valido."
            );
            return;
        }

        try {
            int idPedido = Integer.parseInt(
                    request.getParameter("idPedido")
            );
            if (idPedido <= 0) {
                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST,
                        "El numero de pedido no es valido."
                );
                return;
            }

            PedidoService pedidoService =
                    CDI.current().select(PedidoService.class).get();
            pedidoService.marcarPedidoRealizado(idPedido);

            response.sendRedirect(
                    request.getContextPath()
                            + "/admin/pedidos?mensaje=Pedido+marcado+como+realizado."
            );
        } catch (NumberFormatException e) {
            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "El numero de pedido no es valido."
            );
        } catch (IllegalArgumentException | IllegalStateException e) {
            String mensaje = e.getMessage();
            if (e.getCause() != null) {
                getServletContext().log(
                        "Error al registrar la venta del pedido.", e
                );
                mensaje = "No fue posible registrar la venta del pedido.";
            }
            String mensajeUrl = URLEncoder.encode(
                    mensaje == null
                            ? "No fue posible completar la solicitud."
                            : mensaje,
                    StandardCharsets.UTF_8
            );
            response.sendRedirect(
                    request.getContextPath()
                            + "/admin/pedidos?error=" + mensajeUrl
            );
        } catch (Exception e) {
            getServletContext().log(
                    "Error al marcar el pedido como realizado.", e
            );
            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "No fue posible procesar el pedido."
            );
        }
    }
}