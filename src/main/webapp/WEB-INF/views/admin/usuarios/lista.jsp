<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gameverse | Usuarios</title>
    <link rel="stylesheet" href="<c:url value='/assets/css/gameverse.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/admin.css'/>">
</head>
<body class="admin-page">
<header class="barra-navegacion">
    <a class="marca" href="<c:url value='/admin'/>">GAME<span>VERSE</span> ADMIN</a>
    <nav>
        <a href="<c:url value='/admin'/>">Panel</a>
        <a href="<c:url value='/admin/inventario'/>">Inventario</a>
        <a href="<c:url value='/admin/categorias'/>">Categorías</a>
        <a href="<c:url value='/admin'/>#ventas">Ventas</a>
        <a class="activo" href="<c:url value='/admin/usuarios'/>">Usuarios</a>
        <a href="<c:url value='/logout'/>">Cerrar sesión</a>
    </nav>
</header>

<main class="admin-contenido">
    <div class="admin-cabecera">
        <div>
            <h1>Usuarios</h1>
            <p class="admin-usuarios-descripcion">
                Consulta las cuentas y administra sus permisos de acceso.
            </p>
        </div>
        <a class="admin-boton secundario" href="<c:url value='/admin'/>">Volver al panel</a>
    </div>

    <c:if test="${not empty mensaje}">
        <div class="admin-mensaje exito"><c:out value="${mensaje}"/></div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="admin-mensaje error"><c:out value="${error}"/></div>
    </c:if>

    <section class="admin-dashboard-panel admin-usuarios-panel">
        <form class="admin-usuarios-busqueda" action="<c:url value='/admin/usuarios'/>" method="get">
            <label for="busquedaUsuarios">Buscar por nombre o correo</label>
            <div>
                <input id="busquedaUsuarios" name="q" type="search" maxlength="100"
                       value="<c:out value='${busqueda}'/>"
                       placeholder="Nombre o correo electrónico">
                <button class="admin-boton" type="submit">Buscar</button>
                <a class="admin-boton secundario" href="<c:url value='/admin/usuarios'/>">Limpiar</a>
            </div>
        </form>

        <div class="admin-dashboard-tabla admin-usuarios-tabla">
            <table>
                <thead>
                <tr>
                    <th>Usuario</th>
                    <th>Correo</th>
                    <th>Rol</th>
                    <th>Estado</th>
                    <th>Administrar acceso</th>
                </tr>
                </thead>
                <tbody>
                <c:choose>
                    <c:when test="${empty usuarios}">
                        <tr>
                            <td colspan="5" class="admin-usuarios-vacio">
                                No se encontraron usuarios.
                            </td>
                        </tr>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="usuario" items="${usuarios}">
                            <tr>
                                <td>
                                    <strong><c:out value="${usuario.nombre}"/></strong>
                                    <small>#<c:out value="${usuario.id}"/></small>
                                </td>
                                <td><c:out value="${usuario.correo}"/></td>
                                <td>
                                    <span class="admin-usuario-insignia ${usuario.rol eq 'ADMIN' ? 'administrador' : 'cliente'}">
                                        <c:out value="${usuario.rol}"/>
                                    </span>
                                </td>
                                <td>
                                    <span class="admin-usuario-estado ${usuario.activo ? 'habilitado' : 'deshabilitado'}">
                                        <c:out value="${usuario.activo ? 'Activo' : 'Inactivo'}"/>
                                    </span>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${usuario.id eq usuarioActualId}">
                                            <span class="admin-usuario-propio">Tu cuenta</span>
                                        </c:when>
                                        <c:otherwise>
                                            <form class="admin-usuario-editar"
                                                  action="<c:url value='/admin/usuarios/${usuario.id}'/>"
                                                  method="post">
                                                <input type="hidden" name="_csrf" value="${csrfToken}">
                                                <c:if test="${not empty busqueda}">
                                                    <input type="hidden" name="q" value="<c:out value='${busqueda}'/>">
                                                </c:if>
                                                <label class="sr-only" for="rol-${usuario.id}">Rol de <c:out value="${usuario.nombre}"/></label>
                                                <select id="rol-${usuario.id}" name="rol" aria-label="Rol">
                                                    <c:choose>
                                                        <c:when test="${usuario.rol eq 'CLIENTE'}">
                                                            <option value="CLIENTE" selected>Cliente</option>
                                                            <option value="ADMIN">Administrador</option>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <option value="CLIENTE">Cliente</option>
                                                            <option value="ADMIN" selected>Administrador</option>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </select>
                                                <label class="sr-only" for="estado-${usuario.id}">Estado de <c:out value="${usuario.nombre}"/></label>
                                                <select id="estado-${usuario.id}" name="activo" aria-label="Estado">
                                                    <c:choose>
                                                        <c:when test="${usuario.activo}">
                                                            <option value="true" selected>Activo</option>
                                                            <option value="false">Inactivo</option>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <option value="true">Activo</option>
                                                            <option value="false" selected>Inactivo</option>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </select>
                                                <button class="admin-boton" type="submit">Guardar</button>
                                            </form>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
                </tbody>
            </table>
        </div>
    </section>
</main>
</body>
</html>
