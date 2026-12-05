<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ page import="java.util.List" %>
<%@ page import="com.gameverse.model.Pedido" %>
<%@ page import="com.gameverse.model.DetallePedido" %>

<%
    List<Pedido> pedidos =
            (List<Pedido>) request.getAttribute("listaPedidos");

    List<DetallePedido> detalles =
            (List<DetallePedido>) request.getAttribute("detallesPedido");

    Integer pedidoSeleccionado =
            (Integer) request.getAttribute("pedidoSeleccionado");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Administrar pedidos | Gameverse</title>
    <link rel="stylesheet" href="<c:url value='/assets/css/gameverse.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/cliente.css'/>">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            padding: 0;
            font-family: Arial, sans-serif;
            background: #0d111c;
            color: white;
        }

        .contenedor {
            width: min(1150px, calc(100% - 40px));
            margin: auto;
            padding: 30px 0;
        }

        h1, h2 {
            color: #00d9ff;
        }

        .subtitulo {
            color: #b8c1d1;
            margin-bottom: 30px;
        }

        .tabla-contenedor {
            overflow-x: auto;
            background: #171d2b;
            border: 1px solid #29354b;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 25px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 700px;
        }

        th {
            background: #202b40;
            color: #00d9ff;
            padding: 15px;
            text-align: left;
        }

        td {
            padding: 15px;
            border-bottom: 1px solid #29354b;
            color: #d4dbea;
        }

        tr:hover {
            background: #20283a;
        }

        .total {
            color: #ffe600;
            font-weight: bold;
        }

        .estado {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 20px;
            background: #493c19;
            color: #ffe600;
            font-size: 13px;
        }

        .boton {
            display: inline-block;
            padding: 9px 14px;
            background: #00bce8;
            color: #07111b;
            text-decoration: none;
            font-weight: bold;
            border-radius: 7px;
        }

        .boton:hover {
            background: #00d9ff;
        }

        .boton-volver {
            display: inline-block;
            margin-top: 20px;
            padding: 12px 20px;
            background: #00bce8;
            color: #07111b;
            text-decoration: none;
            font-weight: bold;
            border-radius: 8px;
        }

        .vacio {
            text-align: center;
            padding: 40px;
            color: #b8c1d1;
        }

        .mensaje {
            margin-bottom: 18px;
            padding: 12px 16px;
            border: 1px solid #2e7d59;
            border-radius: 8px;
            background: #123524;
            color: #bbf7d0;
        }

        .mensaje.error {
            border-color: #7f1d1d;
            background: #451a1a;
            color: #fecaca;
        }

        .acciones-pedido {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .acciones-pedido form {
            margin: 0;
        }

        .boton-completar {
            border: 0;
            cursor: pointer;
        }
    </style>
</head>

<body>
<%@ include file="/WEB-INF/views/cliente-header.jspf" %>
<div class="contenedor">

    <h1>📋 Administracion de pedidos</h1>

    <p class="subtitulo">
        Consulta todos los pedidos realizados en Gameverse y registra sus ventas.
    </p>

    <c:if test="${not empty mensaje}">
        <div class="mensaje" role="status"><c:out value="${mensaje}"/></div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="mensaje error" role="alert"><c:out value="${error}"/></div>
    </c:if>

    <div class="tabla-contenedor">

        <% if (pedidos == null || pedidos.isEmpty()) { %>

            <div class="vacio">
                <h2>No hay pedidos registrados</h2>
            </div>

        <% } else { %>

            <table>
                <thead>
                    <tr>
                        <th>Numero pedido</th>
                        <th>ID Usuario</th>
                        <th>Fecha</th>
                        <th>Total</th>
                        <th>Estado</th>
                        <th>Metodo de pago</th>
                        <th>Accion</th>
                    </tr>
                </thead>

                <tbody>

                <% for (Pedido pedido : pedidos) { %>

                    <tr>
                        <td>#<%= pedido.getIdPedido() %></td>

                        <td><%= pedido.getIdUsuario() %></td>

                        <td><%= pedido.getFechaPedido() %></td>

                        <td class="total">
                            $<%= pedido.getTotal() %>
                        </td>

                        <td>
                            <span class="estado">
                                <%= org.springframework.web.util.HtmlUtils.htmlEscape(pedido.getEstado()) %>
                            </span>
                        </td>

                        <td><%= org.springframework.web.util.HtmlUtils.htmlEscape(pedido.getMetodoPago()) %></td>

                        <td>
                            <div class="acciones-pedido">
                                <a class="boton"
                                   href="<%= request.getContextPath() %>/admin/pedidos?idPedido=<%= pedido.getIdPedido() %>">
                                    Ver detalles
                                </a>
                                <% if ("PENDIENTE".equalsIgnoreCase(pedido.getEstado())) { %>
                                    <form action="<%= request.getContextPath() %>/admin/pedidos"
                                          method="post"
                                          onsubmit="return confirm('Marcar el pedido como realizado?');">
                                        <input type="hidden" name="_csrf"
                                               value="<c:out value='${csrfToken}'/>">
                                        <input type="hidden" name="idPedido"
                                               value="<%= pedido.getIdPedido() %>">
                                        <button class="boton boton-completar" type="submit">
                                            Marcar realizado
                                        </button>
                                    </form>
                                <% } %>
                            </div>
                        </td>
                    </tr>

                <% } %>

                </tbody>
            </table>

        <% } %>

    </div>

    <% if (detalles != null && pedidoSeleccionado != null) { %>

        <div class="tabla-contenedor">

            <h2>🎮 Detalles del pedido #<%= pedidoSeleccionado %></h2>

            <% if (detalles.isEmpty()) { %>

                <p>No hay detalles registrados para este pedido.</p>

            <% } else { %>

                <table>
                    <thead>
                        <tr>
                            <th>ID Videojuego</th>
                            <th>Cantidad</th>
                            <th>Precio unitario</th>
                            <th>Subtotal</th>
                        </tr>
                    </thead>

                    <tbody>

                    <% for (DetallePedido detalle : detalles) { %>

                        <tr>
                            <td><%= detalle.getIdVideojuego() %></td>
                            <td><%= detalle.getCantidad() %></td>
                            <td>$<%= detalle.getPrecioUnitario() %></td>
                            <td class="total">$<%= detalle.getSubtotal() %></td>
                        </tr>

                    <% } %>

                    </tbody>
                </table>

            <% } %>

        </div>

    <% } %>

    <a class="boton-volver"
       href="<%= request.getContextPath() %>/admin">
        ← Volver al panel administrativo
    </a>

    <a class="boton-volver"
       href="<%= request.getContextPath() %>/catalogo">
        ← Volver al catalogo
    </a>

</div>

</body>
</html>