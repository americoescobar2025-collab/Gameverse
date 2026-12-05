<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gameverse | Categoría</title>
    <link rel="stylesheet" href="<c:url value='/assets/css/gameverse.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/modulos.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/admin.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/cliente.css'/>">
</head>
<body class="admin-page">
<%@ include file="/WEB-INF/views/cliente-header.jspf" %>
<main class="admin-contenido admin-formulario">
    <h1><c:choose><c:when test="${modo == 'editar'}">Editar categoría</c:when><c:otherwise>Nueva categoría</c:otherwise></c:choose></h1>
    <c:if test="${not empty error}"><div class="admin-mensaje error"><c:out value="${error}"/></div></c:if>
    <c:choose>
        <c:when test="${modo == 'editar'}">
            <form action="<c:url value='/admin/categorias/${categoria.id}/editar'/>" method="post">
                <input type="hidden" name="_csrf" value="${csrfToken}">
        </c:when>
        <c:otherwise>
            <form action="<c:url value='/admin/categorias'/>" method="post">
                <input type="hidden" name="_csrf" value="${csrfToken}">
        </c:otherwise>
    </c:choose>
        <label for="nombre">Nombre *</label>
        <input id="nombre" name="nombre" required minlength="2" maxlength="100"
               value="<c:out value='${categoria.nombre}'/>">
        <label for="descripcion">Descripción</label>
        <textarea id="descripcion" name="descripcion" maxlength="255"><c:out value="${categoria.descripcion}"/></textarea>
        <div class="admin-acciones">
            <button class="admin-boton" type="submit">Guardar</button>
            <a class="admin-boton secundario" href="<c:url value='/admin/categorias'/>">Cancelar</a>
        </div>
    </form>
</main>
</body>
</html>
