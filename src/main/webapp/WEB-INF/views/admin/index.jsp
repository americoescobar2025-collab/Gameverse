<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gameverse | Administración</title>
    <link rel="stylesheet" href="<c:url value='/assets/css/gameverse.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/modulos.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/admin.css'/>">
</head>
<body class="admin-page">
<header class="barra-navegacion">
    <a class="marca" href="<c:url value='/admin'/>">GAME<span>VERSE</span> ADMIN</a>
    <nav>
        <a class="activo" href="<c:url value='/admin'/>">Panel</a>
        <a href="<c:url value='/admin/inventario'/>">Inventario</a>
        <a href="<c:url value='/admin/categorias'/>">Categorías</a>
        <a href="<c:url value='/admin/usuarios'/>">Usuarios</a>
        <a href="<c:url value='/admin/pedidos'/>">Pedidos</a>
        <a href="<c:url value='/logout'/>">Cerrar sesión</a>
    </nav>
</header>
<main class="admin-contenido">
    <h1>Panel administrativo</h1>
    <c:if test="${not empty mensaje}">
        <div class="admin-mensaje exito"><c:out value="${mensaje}"/></div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="admin-mensaje error"><c:out value="${error}"/></div>
    </c:if>

    <section class="admin-resumen">
        <article><strong><c:out value="${totalVideojuegos}"/></strong><span>Videojuegos</span></article>
        <article><strong><c:out value="${totalCategorias}"/></strong><span>Categorías</span></article>
    </section>

    <section class="admin-modulos">
        <a href="<c:url value='/admin/inventario'/>"><b>Inventario y videojuegos</b><span>Administrar existencias, precios y portadas.</span></a>
        <a href="<c:url value='/admin/categorias'/>"><b>Categorías</b><span>Crear, modificar y proteger categorías.</span></a>
        <a href="<c:url value='/admin/usuarios'/>"><b>Usuarios</b><span>Módulo administrado por Gabriel.</span></a>
        <a href="<c:url value='/admin/pedidos'/>"><b>Pedidos</b><span>Módulo administrado por Rebeca.</span></a>
    </section>
</main>
</body>
</html>
