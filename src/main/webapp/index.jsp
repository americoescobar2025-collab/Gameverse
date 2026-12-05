<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gameverse | Tu próximo universo</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/gameverse.css">
</head>

<body>

<%@ include file="/WEB-INF/views/cliente-header.jspf" %>

<main>

    <!-- Presentacion principal -->
    <section class="hero">
        <div class="hero-content">

            <div class="eyebrow">BIENVENIDO A GAMEVERSE</div>

            <h1>
                Tu próximo <span>universo</span>
                comienza aquí.
            </h1>

            <p>
                Descubre nuevos mundos, explora nuestro catálogo
                y encuentra tu próxima aventura.
            </p>

            <a class="btn"
               href="${pageContext.request.contextPath}/catalogo">
                EXPLORAR CATÁLOGO
            </a>

        </div>
    </section>

    <!-- Presentacion de proximos lanzamientos -->
    <section class="proximamente" id="proximamente">

        <div>
            <div class="eyebrow">PRÓXIMAMENTE EN GAMEVERSE</div>

            <h2>Una nueva aventura te espera.</h2>

            <p>
                Nuevos mundos, nuevas historias y experiencias
                que estarán por llegar a nuestro universo.
            </p>

            <a class="btn" href="${pageContext.request.contextPath}/proximamente.jsp">VER PRÓXIMOS LANZAMIENTOS</a>
        </div>

    </section>

</main>

<footer>
    <p>© 2026 Gameverse | Todos los derechos reservados.</p>
</footer>

</body>
</html>