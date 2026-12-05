<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gameverse | Categorías</title>
    <link rel="stylesheet" href="<c:url value='/assets/css/gameverse.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/modulos.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/admin.css'/>">
</head>
<body class="admin-page">
<header class="barra-navegacion">
    <a class="marca" href="<c:url value='/admin'/>">GAME<span>VERSE</span> ADMIN</a>
    <nav><a href="<c:url value='/admin'/>">Panel</a><a class="activo" href="<c:url value='/admin/categorias'/>">Categorías</a><a href="<c:url value='/admin/inventario'/>">Inventario</a></nav>
</header>
<main class="admin-contenido">
    <div class="admin-cabecera">
        <h1>Mantenimiento de categorías</h1>
        <a class="admin-boton" href="<c:url value='/admin/categorias/nueva'/>">Nueva categoría</a>
    </div>
    <c:if test="${not empty mensaje}"><div class="admin-mensaje exito"><c:out value="${mensaje}"/></div></c:if>
    <c:if test="${not empty error}"><div class="admin-mensaje error"><c:out value="${error}"/></div></c:if>
    <div class="admin-tabla">
        <table>
            <thead><tr><th>ID</th><th>Nombre</th><th>Descripción</th><th>Acciones</th></tr></thead>
            <tbody>
            <c:forEach var="categoria" items="${categorias}">
                <tr>
                    <td><c:out value="${categoria.id}"/></td>
                    <td><c:out value="${categoria.nombre}"/></td>
                    <td><c:out value="${categoria.descripcion}"/></td>
                    <td class="admin-acciones">
                        <a class="admin-boton secundario" href="<c:url value='/admin/categorias/${categoria.id}/editar'/>">Editar</a>
                        <form action="<c:url value='/admin/categorias/${categoria.id}/eliminar'/>" method="post" onsubmit="return confirm('¿Eliminar esta categoría?');">
                            <input type="hidden" name="_csrf" value="${csrfToken}">
                            <button class="admin-boton peligro" type="submit">Eliminar</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty categorias}">
                <tr><td colspan="4">No hay categorías registradas.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</main>
</body>
</html>
