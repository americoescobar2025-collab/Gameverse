<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="com.gameverse.model.Pedido" %>

<%
    List<Pedido> pedidos =
            (List<Pedido>) request.getAttribute("listaPedidos");
    DateTimeFormatter formatoFecha =
            DateTimeFormatter.ofPattern("dd/MM/yyyy · HH:mm");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mis pedidos | Gameverse</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/gameverse.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cliente.css">
</head>

<body class="cliente-page">
<%@ include file="/WEB-INF/views/cliente-header.jspf" %>

<main class="cliente-main compras-main">
    <section class="compras-page-hero">
        <div>
            <div class="cliente-kicker">GAMEVERSE / TU CUENTA</div>
            <h1>Mis pedidos</h1>
            <p>Consulta aquí el historial de tus compras.</p>
        </div>
        <div class="compras-hero-mark" aria-hidden="true">◷</div>
    </section>

    <% if (pedidos == null || pedidos.isEmpty()) { %>
        <section class="compras-empty">
            <div class="compras-empty-icon" aria-hidden="true">◷</div>
            <span class="cliente-kicker">TU HISTORIAL</span>
            <h2>Aún no tienes pedidos</h2>
            <p>Cuando completes una compra, aparecerá aquí con su total y estado.</p>
            <a class="compras-button primary"
               href="<%= request.getContextPath() %>/catalogo">
                Encontrar un juego
            </a>
        </section>
    <% } else { %>
        <div class="pedidos-grid">
            <% for (Pedido pedido : pedidos) { %>
                <article class="pedido-card">
                    <header class="pedido-card-header">
                        <div>
                            <span class="carrito-item-label">ORDEN GAMEVERSE</span>
                            <h2>Pedido #<%= pedido.getIdPedido() %></h2>
                        </div>
                        <span class="pedido-status">
                            <%= org.springframework.web.util.HtmlUtils.htmlEscape(
                                    pedido.getEstado()
                            ) %>
                        </span>
                    </header>

                    <div class="pedido-card-details">
                        <div class="pedido-detail">
                            <span>Fecha</span>
                            <strong><%= pedido.getFechaPedido().format(
                                    formatoFecha
                            ) %></strong>
                        </div>
                        <div class="pedido-detail">
                            <span>Total</span>
                            <strong class="pedido-total">
                                $<%= pedido.getTotal() %>
                            </strong>
                        </div>
                    </div>

                    <footer class="pedido-card-footer">
                        <span class="pedido-payment">
                            Método de pago:
                            <strong><%= org.springframework.web.util.HtmlUtils.htmlEscape(
                                    pedido.getMetodoPago()
                            ) %></strong>
                        </span>
                        <span class="pedido-confirmed" aria-label="Pedido registrado">
                            ● Registrado
                        </span>
                    </footer>
                </article>
            <% } %>
        </div>
    <% } %>
</main>
</body>
</html>
