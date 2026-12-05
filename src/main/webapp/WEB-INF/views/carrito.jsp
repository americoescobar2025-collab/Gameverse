<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.math.RoundingMode" %>
<%@ page import="com.gameverse.model.dto.Videojuego" %>
<%@ page import="com.gameverse.model.Promocion" %>

<%
    List<Videojuego> listaJuegos =
            (List<Videojuego>) request.getAttribute("listaJuegos");

    Map<Integer, Integer> productosCarrito =
            (Map<Integer, Integer>) request.getAttribute("productosCarrito");

    Map<Integer, Promocion> promociones =
            (Map<Integer, Promocion>) request.getAttribute("promociones");

    BigDecimal totalCarrito =
            (BigDecimal) request.getAttribute("totalCarrito");

    if (totalCarrito == null) {
        totalCarrito = BigDecimal.ZERO;
    }

    boolean carritoVacio = productosCarrito == null
            || productosCarrito.isEmpty();
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mi carrito | Gameverse</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/gameverse.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cliente.css">
</head>

<body class="cliente-page">
<%@ include file="/WEB-INF/views/cliente-header.jspf" %>

<main class="cliente-main compras-main">
    <section class="compras-page-hero">
        <div>
            <div class="cliente-kicker">GAMEVERSE / TU CUENTA</div>
            <h1>Mi carrito</h1>
            <p>Revisa tu selección antes de confirmar el pedido.</p>
        </div>
        <div class="compras-hero-mark" aria-hidden="true">▣</div>
    </section>

    <% if (request.getAttribute("mensajeCarrito") != null) { %>
        <div class="compras-notice">
            <%= org.springframework.web.util.HtmlUtils.htmlEscape(
                    (String) request.getAttribute("mensajeCarrito")
            ) %>
        </div>
    <% } %>

    <% if (request.getParameter("mensaje") != null) { %>
        <div class="compras-notice">
            <%= org.springframework.web.util.HtmlUtils.htmlEscape(
                    request.getParameter("mensaje")
            ) %>
        </div>
    <% } %>

    <% if (request.getParameter("error") != null) { %>
        <div class="compras-notice error">
            <%= org.springframework.web.util.HtmlUtils.htmlEscape(
                    request.getParameter("error")
            ) %>
        </div>
    <% } %>

    <% if (carritoVacio) { %>
        <section class="compras-empty">
            <div class="compras-empty-icon" aria-hidden="true">▣</div>
            <span class="cliente-kicker">AÚN NO HAY JUEGOS AQUÍ</span>
            <h2>Tu carrito está vacío</h2>
            <p>Explora el catálogo y agrega los juegos que quieras llevarte.</p>
            <a class="compras-button primary"
               href="<%= request.getContextPath() %>/catalogo">
                Explorar catálogo
            </a>
        </section>
    <% } else { %>
        <div class="carrito-layout">
            <section class="carrito-items" aria-label="Productos en el carrito">
                <% for (Videojuego juego : listaJuegos) {
                    Integer cantidad = productosCarrito.get(juego.getId());

                    if (cantidad != null && cantidad > 0) {
                        BigDecimal precioNormal =
                                BigDecimal.valueOf(juego.getPrecio());

                        Promocion promocion = promociones != null
                                ? promociones.get(juego.getId())
                                : null;

                        boolean tieneOferta = promocion != null
                                && promocion.estaVigente()
                                && promocion.getPrecioPromocional() != null
                                && promocion.getPrecioPromocional()
                                        .compareTo(precioNormal) < 0;

                        BigDecimal precioFinal = tieneOferta
                                ? promocion.getPrecioPromocional()
                                : precioNormal;

                        BigDecimal subtotal = precioFinal.multiply(
                                BigDecimal.valueOf(cantidad)
                        ).setScale(2, RoundingMode.HALF_UP);

                        precioNormal = precioNormal.setScale(
                                2, RoundingMode.HALF_UP
                        );
                        precioFinal = precioFinal.setScale(
                                2, RoundingMode.HALF_UP
                        );
                %>
                    <article class="carrito-item">
                        <div class="carrito-item-main">
                            <div class="carrito-item-art" aria-hidden="true">▶</div>
                            <div class="carrito-item-info">
                                <span class="carrito-item-label">VIDEOJUEGO</span>
                                <h2><%= org.springframework.web.util.HtmlUtils.htmlEscape(
                                        juego.getTitulo()
                                ) %></h2>

                                <% if (tieneOferta) { %>
                                    <span class="carrito-offer-tag">Precio especial</span>
                                    <div class="carrito-price-line">
                                        <span class="carrito-old-price">
                                            $<%= precioNormal %>
                                        </span>
                                        <strong class="carrito-unit-price">
                                            $<%= precioFinal %>
                                        </strong>
                                    </div>
                                <% } else { %>
                                    <div class="carrito-price-line">
                                        <span class="carrito-item-label">Precio por unidad</span>
                                        <strong class="carrito-unit-price">
                                            $<%= precioFinal %>
                                        </strong>
                                    </div>
                                <% } %>

                                <span class="carrito-stock">
                                    <%= juego.getStock() %> disponibles
                                </span>
                            </div>
                        </div>

                        <div class="carrito-item-side">
                            <div class="carrito-subtotal">
                                <span>Subtotal</span>
                                <strong>$<%= subtotal %></strong>
                            </div>

                            <div class="carrito-actions">
                                <form action="<%= request.getContextPath() %>/carrito"
                                      method="post"
                                      class="carrito-quantity-form">
                                    <input type="hidden"
                                           name="_csrf"
                                           value="<%= org.springframework.web.util.HtmlUtils.htmlEscape(
                                                   (String) request.getAttribute("csrfToken")
                                           ) %>">
                                    <input type="hidden" name="accion" value="actualizar">
                                    <input type="hidden"
                                           name="idVideojuego"
                                           value="<%= juego.getId() %>">
                                    <label class="sr-only" for="cantidad-<%= juego.getId() %>">
                                        Cantidad de <%= org.springframework.web.util.HtmlUtils.htmlEscape(
                                                juego.getTitulo()
                                        ) %>
                                    </label>
                                    <input id="cantidad-<%= juego.getId() %>"
                                           class="carrito-quantity"
                                           type="number"
                                           name="cantidad"
                                           min="1"
                                           max="<%= juego.getStock() %>"
                                           value="<%= cantidad %>"
                                           required>
                                    <button class="compras-button secondary" type="submit">
                                        Actualizar
                                    </button>
                                </form>

                                <form action="<%= request.getContextPath() %>/carrito"
                                      method="post">
                                    <input type="hidden"
                                           name="_csrf"
                                           value="<%= org.springframework.web.util.HtmlUtils.htmlEscape(
                                                   (String) request.getAttribute("csrfToken")
                                           ) %>">
                                    <input type="hidden" name="accion" value="eliminar">
                                    <input type="hidden"
                                           name="idVideojuego"
                                           value="<%= juego.getId() %>">
                                    <button class="compras-button danger" type="submit">
                                        Quitar
                                    </button>
                                </form>
                            </div>
                        </div>
                    </article>
                <% } } %>
            </section>

            <aside class="carrito-summary">
                <span class="carrito-item-label">RESUMEN DEL PEDIDO</span>
                <h2>Un último vistazo</h2>
                <div class="carrito-summary-row">
                    <span>Productos</span>
                    <span><%= productosCarrito.values().stream()
                            .mapToInt(Integer::intValue).sum() %></span>
                </div>
                <div class="carrito-summary-total">
                    <span>Total</span>
                    <strong>$<%= totalCarrito.setScale(
                            2, RoundingMode.HALF_UP
                    ) %></strong>
                </div>
                <p class="carrito-payment-note">
                    El pago se procesa mediante el sistema simulado.
                </p>
                <a class="compras-button secondary full-width"
                   href="<%= request.getContextPath() %>/catalogo">
                    Seguir explorando
                </a>
                <form action="<%= request.getContextPath() %>/pedido"
                      method="post"
                      onsubmit="return confirm('¿Deseas confirmar esta compra?');">
                    <input type="hidden"
                           name="_csrf"
                           value="<%= org.springframework.web.util.HtmlUtils.htmlEscape(
                                   (String) request.getAttribute("csrfToken")
                           ) %>">
                    <button class="compras-button primary full-width" type="submit">
                        Confirmar compra
                    </button>
                </form>
            </aside>
        </div>
    <% } %>
</main>
</body>
</html>
