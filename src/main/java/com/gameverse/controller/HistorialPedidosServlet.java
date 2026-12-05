package com.gameverse.controller;

import com.gameverse.model.dto.Usuario;
import com.gameverse.model.Pedido;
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

@WebServlet("/mis-pedidos")
public class HistorialPedidosServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession(false);

        // Verificar que el usuario haya iniciado sesión
        if (sesion == null || sesion.getAttribute("usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try {
            // Obtener el usuario de la sesión
            Usuario usuario = (Usuario) sesion.getAttribute("usuario");

            int idUsuario = usuario.getId();

            // Obtener el servicio administrado por CDI
            PedidoService pedidoService =
                    CDI.current().select(PedidoService.class).get();

            // Consultar los pedidos del usuario
            List<Pedido> pedidos =
                    pedidoService.obtenerHistorial(idUsuario);

            // Enviar los pedidos a la vista
            request.setAttribute("listaPedidos", pedidos);

            request.getRequestDispatcher(
                    "/WEB-INF/views/mis-pedidos.jsp"
            ).forward(request, response);

        } catch (Exception e) {

            getServletContext().log(
                    "Error al consultar el historial de compras.", e
            );

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "No fue posible consultar el historial de compras."
            );
        }
    }
}