<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gameverse | Inventario administrativo</title>
    <link rel="stylesheet" href="<c:url value='/assets/css/gameverse.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/modulos.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/admin.css'/>">
</head>
<body class="admin-page">
<header class="barra-navegacion">
    <a class="marca" href="<c:url value='/admin'/>">GAME<span>VERSE</span> ADMIN</a>
    <nav><a href="<c:url value='/admin'/>">Panel</a><a class="activo" href="<c:url value='/admin/inventario'/>">Inventario</a><a href="<c:url value='/admin/categorias'/>">Categorías</a></nav>
</header>
<main class="admin-contenido">
    <div class="admin-cabecera">
        <h1>Inventario y videojuegos</h1>
        <a class="admin-boton" href="<c:url value='/admin/videojuegos/nuevo'/>">Nuevo videojuego</a>
    </div>
    <c:if test="${not empty mensaje}"><div class="admin-mensaje exito"><c:out value="${mensaje}"/></div></c:if>
    <c:if test="${not empty error}"><div class="admin-mensaje error"><c:out value="${error}"/></div></c:if>
    <div class="admin-tabla">
        <table>
            <thead><tr><th>ID</th><th>Juego</th><th>Categoría</th><th>Precio</th><th>Stock</th><th>Estado</th><th>Acciones</th></tr></thead>
            <tbody>
            <c:forEach var="juego" items="${videojuegos}">
                <tr>
                    <td><c:out value="${juego.id}"/></td>
                    <td><c:out value="${juego.titulo}"/></td>
                    <td><c:out value="${juego.categoria}"/></td>
                    <td>$<c:out value="${juego.precio}"/></td>
                    <td>
                        <form action="<c:url value='/admin/videojuegos/${juego.id}/stock'/>" method="post" class="stock-form">
                            <input type="hidden" name="_csrf" value="${csrfToken}">
                            <input type="number" name="stock" min="0" required value="${juego.stock}" aria-label="Stock">
                            <button type="submit" class="admin-boton stock">Actualizar</button>
                        </form>
                    </td>
                    <td><c:choose><c:when test="${juego.activo}">Activo</c:when><c:otherwise>Inactivo</c:otherwise></c:choose></td>
                    <td class="admin-acciones">
                        <a class="admin-boton secundario" href="<c:url value='/admin/videojuegos/${juego.id}/editar'/>">Editar</a>
                        <c:if test="${juego.activo}">
                            <form action="<c:url value='/admin/videojuegos/${juego.id}/desactivar'/>" method="post" onsubmit="return confirm('¿Desactivar este videojuego?');">
                                <input type="hidden" name="_csrf" value="${csrfToken}">
                                <button class="admin-boton peligro" type="submit">Desactivar</button>
                            </form>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty videojuegos}">
                <tr><td colspan="7">No hay videojuegos registrados.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</main>
</body>
</html>
