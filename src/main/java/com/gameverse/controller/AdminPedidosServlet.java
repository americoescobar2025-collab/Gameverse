package com.gameverse.controller;

import com.gameverse.model.Pedido;
import com.gameverse.model.DetallePedido;
import com.gameverse.service.PedidoService;

import jakarta.enterprise.inject.spi.CDI;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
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

        String rol = (String) sesion.getAttribute("rol");

        if (!"ADMIN".equalsIgnoreCase(rol)) {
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

            // Consultar detalles cuando se selecciona un pedido
            String idPedidoParametro =
                    request.getParameter("idPedido");

            if (idPedidoParametro != null
                    && !idPedidoParametro.isBlank()) {

                int idPedido = Integer.parseInt(idPedidoParametro);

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
}