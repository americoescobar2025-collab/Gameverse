<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Compra exitosa | Gameverse</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/gameverse.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cliente.css">
</head>

<body class="cliente-page">
<%@ include file="/WEB-INF/views/cliente-header.jspf" %>

<main class="cliente-main compra-success-main">
    <section class="compra-success-card">
        <div class="compra-success-icon" aria-hidden="true">✓</div>
        <div class="cliente-kicker">PEDIDO REGISTRADO</div>
        <h1>¡Compra realizada con éxito!</h1>
        <p>
            Gracias por comprar en Gameverse. Tu pedido quedó registrado
            correctamente.
        </p>

        <div class="compra-success-order">
            <span>Número de pedido</span>
            <strong>#<c:out value="${idPedido}" /></strong>
        </div>

        <p class="compra-success-note">
            El pago se procesó mediante nuestro sistema simulado.
        </p>

        <div class="compra-success-actions">
            <a class="compras-button primary"
               href="${pageContext.request.contextPath}/mis-pedidos">
                Ver mis pedidos
            </a>
            <a class="compras-button secondary"
               href="${pageContext.request.contextPath}/catalogo">
                Volver al catálogo
            </a>
        </div>
    </section>
</main>
</body>
</html>
