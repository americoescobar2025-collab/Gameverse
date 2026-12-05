<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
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
        <a href="<c:url value='/admin'/>#ventas">Ventas</a>
        <a href="<c:url value='/admin/usuarios'/>">Usuarios</a>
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

    <section class="admin-dashboard-resumen" aria-label="Resumen del negocio">
        <article>
            <span>Ingresos de este mes</span>
            <strong><fmt:formatNumber value="${resumenVentas.ingresosMes}" type="currency" currencySymbol="$" minFractionDigits="2" maxFractionDigits="2"/></strong>
        </article>
        <article>
            <span>Ventas de este mes</span>
            <strong><c:out value="${resumenVentas.ventasMes}"/></strong>
        </article>
        <article>
            <span>Juegos activos</span>
            <strong><c:out value="${juegosActivos}"/></strong>
        </article>
        <article>
            <span>Categorías</span>
            <strong><c:out value="${totalCategorias}"/></strong>
        </article>
        <article>
            <span>Stock bajo (5 o menos)</span>
            <strong><c:out value="${stockBajo}"/></strong>
        </article>
    </section>

    <section class="admin-dashboard-grid">
        <article class="admin-dashboard-panel" id="ventas">
            <h2>Juegos más vendidos este mes</h2>
            <c:choose>
                <c:when test="${empty juegosMasVendidos}">
                    <p class="admin-dashboard-vacio">Todavía no hay ventas registradas este mes.</p>
                </c:when>
                <c:otherwise>
                    <div class="admin-dashboard-tabla">
                        <table>
                            <thead><tr><th>Videojuego</th><th>Unidades</th><th>Ingresos</th></tr></thead>
                            <tbody>
                            <c:forEach var="juego" items="${juegosMasVendidos}">
                                <tr>
                                    <td><c:out value="${juego.titulo}"/></td>
                                    <td><c:out value="${juego.unidades}"/></td>
                                    <td><fmt:formatNumber value="${juego.ingresos}" type="currency" currencySymbol="$" minFractionDigits="2" maxFractionDigits="2"/></td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>
        </article>

        <article class="admin-dashboard-panel">
            <h2>Registrar venta</h2>
            <p class="admin-dashboard-vacio">Se usa el precio vigente del catálogo y se descuenta el stock.</p>
            <c:choose>
                <c:when test="${empty videojuegosDisponibles}">
                    <p class="admin-dashboard-vacio">No hay juegos activos con stock para vender.</p>
                </c:when>
                <c:otherwise>
                    <form action="<c:url value='/admin/ventas'/>" method="post" class="admin-venta-form">
                        <input type="hidden" name="_csrf" value="${csrfToken}">
                        <label for="idVideojuego">Videojuego</label>
                        <select id="idVideojuego" name="idVideojuego" required>
                            <c:forEach var="juego" items="${videojuegosDisponibles}">
                                <option value="${juego.id}" data-stock="${juego.stock}">
                                    <c:out value="${juego.titulo}"/> — <fmt:formatNumber value="${juego.precio}" type="currency" currencySymbol="$" minFractionDigits="2" maxFractionDigits="2"/> — stock: <c:out value="${juego.stock}"/>
                                </option>
                            </c:forEach>
                        </select>
                        <label for="cantidadVenta">Cantidad</label>
                        <input id="cantidadVenta" name="cantidad" type="number" min="1" value="1" required>
                        <button class="admin-boton" type="submit">Guardar venta</button>
                    </form>
                </c:otherwise>
            </c:choose>
        </article>
    </section>

    <section class="admin-dashboard-panel admin-ventas-recientes">
        <h2>Ventas recientes</h2>
        <c:choose>
            <c:when test="${empty ventasRecientes}">
                <p class="admin-dashboard-vacio">Aún no se han registrado ventas.</p>
            </c:when>
            <c:otherwise>
                <div class="admin-dashboard-tabla">
                    <table>
                        <thead><tr><th>Venta</th><th>Fecha</th><th>Unidades</th><th>Total</th></tr></thead>
                        <tbody>
                        <c:forEach var="venta" items="${ventasRecientes}">
                            <tr>
                                <td>#<c:out value="${venta.id}"/></td>
                                <td><c:out value="${venta.fecha}"/></td>
                                <td><c:out value="${venta.unidades}"/></td>
                                <td><fmt:formatNumber value="${venta.total}" type="currency" currencySymbol="$" minFractionDigits="2" maxFractionDigits="2"/></td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </section>

    <section class="admin-modulos">
        <a href="<c:url value='/admin/inventario'/>"><b>Inventario y videojuegos</b><span>Administrar existencias, precios y portadas.</span></a>
        <a href="<c:url value='/admin/categorias'/>"><b>Categorías</b><span>Crear, modificar y proteger categorías.</span></a>
        <a href="<c:url value='/admin/usuarios'/>"><b>Usuarios</b><span>Consultar cuentas, gestionar roles y estado de acceso.</span></a>
        <a href="<c:url value='/admin'/>#ventas"><b>Ventas y reportes</b><span>Registrar ventas y consultar el rendimiento mensual.</span></a>
    </section>
</main>
</body>
</html>
