<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gameverse | Inventario administrativo</title>
    <link rel="stylesheet" href="<c:url value='/assets/css/gameverse.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/modulos.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/admin.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/cliente.css'/>">
</head>
<body class="admin-page">
<%@ include file="/WEB-INF/views/cliente-header.jspf" %>
<main class="admin-contenido admin-inventario">
    <c:url var="urlInventario" value="/admin/inventario"/>
    <c:url var="urlStockBajo" value="/admin/inventario">
        <c:param name="stockBajo" value="true"/>
        <c:if test="${not empty busqueda}">
            <c:param name="q" value="${busqueda}"/>
        </c:if>
    </c:url>

    <header class="admin-inventario-cabecera">
        <div>
            <span class="admin-inventario-etiqueta">CONTROL DE EXISTENCIAS</span>
            <h1>Inventario</h1>
            <p>Administra juegos, precios y unidades disponibles.</p>
        </div>
        <a class="admin-inventario-nuevo"
           href="<c:url value='/admin/videojuegos/nuevo'/>">
            <span aria-hidden="true">+</span> Nuevo videojuego
        </a>
    </header>

    <c:if test="${not empty mensaje}">
        <div class="admin-mensaje exito"><c:out value="${mensaje}"/></div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="admin-mensaje error"><c:out value="${error}"/></div>
    </c:if>

    <section class="admin-inventario-metricas" aria-label="Resumen del inventario">
        <article>
            <span>Juegos registrados</span>
            <strong><c:out value="${totalVideojuegos}"/></strong>
        </article>
        <article>
            <span>Juegos activos</span>
            <strong><c:out value="${juegosActivos}"/></strong>
        </article>
        <a href="${urlStockBajo}" class="${soloStockBajo ? 'seleccionada' : ''}">
            <span>Stock bajo</span>
            <strong><c:out value="${juegosStockBajo}"/></strong>
            <small>5 unidades o menos <span aria-hidden="true">→</span></small>
        </a>
    </section>

    <section class="admin-inventario-panel">
        <form class="admin-inventario-busqueda"
              action="${urlInventario}" method="get">
            <label class="sr-only" for="buscarInventario">Buscar en el inventario</label>
            <div class="admin-inventario-campo-busqueda">
                <span aria-hidden="true">⌕</span>
                <input id="buscarInventario" type="search" name="q"
                       value="<c:out value='${busqueda}'/>"
                       placeholder="Buscar por juego, categoria o plataforma..."
                       autocomplete="off">
            </div>
            <c:if test="${soloStockBajo}">
                <input type="hidden" name="stockBajo" value="true">
            </c:if>
            <button type="submit">Buscar</button>
        </form>

        <div class="admin-inventario-filtros">
            <nav aria-label="Filtros de inventario">
                <a class="${not soloStockBajo ? 'seleccionado' : ''}"
                   href="${urlInventario}">Todo el inventario</a>
                <a class="${soloStockBajo ? 'seleccionado' : ''}"
                   href="${urlStockBajo}">Stock bajo</a>
            </nav>
            <span><c:out value="${resultadosInventario}"/> resultados</span>
        </div>

        <c:if test="${soloStockBajo}">
            <div class="admin-inventario-aviso" role="status">
                <span class="admin-inventario-aviso-icono" aria-hidden="true">!</span>
                <div>
                    <strong>Juegos por reponer</strong>
                    <p>Se muestran juegos activos con 5 unidades o menos.</p>
                </div>
            </div>
        </c:if>

        <c:choose>
            <c:when test="${empty videojuegos}">
                <div class="admin-inventario-vacio">
                    <span aria-hidden="true">⌕</span>
                    <c:choose>
                        <c:when test="${soloStockBajo and not empty busqueda}">
                            <strong>No hay juegos que coincidan</strong>
                            <p>No encontramos juegos de stock bajo con esa busqueda.</p>
                        </c:when>
                        <c:when test="${soloStockBajo}">
                            <strong>No hay juegos con stock bajo</strong>
                            <p>Los juegos activos tienen mas de 5 unidades disponibles.</p>
                        </c:when>
                        <c:when test="${not empty busqueda}">
                            <strong>No hay resultados</strong>
                            <p>Prueba con otro nombre, categoria o plataforma.</p>
                        </c:when>
                        <c:otherwise>
                            <strong>El inventario esta vacio</strong>
                            <p>Agrega un videojuego para empezar a administrar existencias.</p>
                        </c:otherwise>
                    </c:choose>
                    <a href="${urlInventario}">Limpiar filtros</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="admin-inventario-tabla">
                    <table>
                        <thead>
                        <tr>
                            <th>Videojuego</th>
                            <th>Categoria</th>
                            <th>Precio</th>
                            <th>Oferta</th>
                            <th>Stock</th>
                            <th>Estado</th>
                            <th>Acciones</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="juego" items="${videojuegos}">
                            <tr>
                                <td>
                                    <div class="admin-inventario-juego">
                                        <strong><c:out value="${juego.titulo}"/></strong>
                                        <small>
                                            #<c:out value="${juego.id}"/>
                                            <c:if test="${not empty juego.plataforma}">
                                                <span> | </span><c:out value="${juego.plataforma}"/>
                                            </c:if>
                                        </small>
                                    </div>
                                </td>
                                <td><c:out value="${juego.categoria}"/></td>
                                <td class="admin-inventario-precio">
                                    <fmt:formatNumber value="${juego.precio}" type="currency"
                                                      currencySymbol="$" minFractionDigits="2"
                                                      maxFractionDigits="2"/>
                                </td>
                                <td class="admin-inventario-oferta">
                                    <c:set var="precioOferta"
                                           value="${ofertasPorVideojuego[juego.id]}"/>
                                    <c:if test="${not empty precioOferta}">
                                        <span class="admin-inventario-oferta-actual">
                                            En oferta:
                                            <fmt:formatNumber value="${precioOferta}" type="currency"
                                                              currencySymbol="$" minFractionDigits="2"
                                                              maxFractionDigits="2"/>
                                        </span>
                                    </c:if>
                                    <c:choose>
                                        <c:when test="${juego.activo}">
                                            <form action="<c:url value='/admin/videojuegos/${juego.id}/oferta'/>"
                                                  method="post" class="admin-inventario-form-oferta">
                                                <input type="hidden" name="_csrf" value="${csrfToken}">
                                                <label class="sr-only" for="oferta-${juego.id}">
                                                    Precio de oferta para <c:out value="${juego.titulo}"/>
                                                </label>
                                                <input id="oferta-${juego.id}" type="number"
                                                       name="precioOferta" min="0.01" step="0.01"
                                                       max="${juego.precio}" required
                                                       value="${precioOferta}">
                                                <button type="submit">
                                                    ${not empty precioOferta ? 'Actualizar' : 'Poner en oferta'}
                                                </button>
                                            </form>
                                            <c:if test="${not empty precioOferta}">
                                                <form action="<c:url value='/admin/videojuegos/${juego.id}/oferta/desactivar'/>"
                                                      method="post">
                                                    <input type="hidden" name="_csrf" value="${csrfToken}">
                                                    <button class="admin-inventario-quitar-oferta"
                                                            type="submit">Quitar oferta</button>
                                                </form>
                                            </c:if>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="admin-inventario-sin-oferta">
                                                Activa el juego para gestionar ofertas
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${juego.activo and juego.stock <= 5}">
                                            <span class="admin-inventario-stock bajo">
                                                <c:out value="${juego.stock}"/> disponibles
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="admin-inventario-stock">
                                                <c:out value="${juego.stock}"/> disponibles
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${juego.activo}">
                                            <span class="admin-inventario-estado activo">Activo</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="admin-inventario-estado inactivo">Inactivo</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <div class="admin-inventario-acciones">
                                        <form action="<c:url value='/admin/videojuegos/${juego.id}/stock'/>"
                                              method="post" class="admin-inventario-form-stock">
                                            <input type="hidden" name="_csrf" value="${csrfToken}">
                                            <label class="sr-only" for="stock-${juego.id}">
                                                Nuevo stock de <c:out value="${juego.titulo}"/>
                                            </label>
                                            <input id="stock-${juego.id}" type="number" name="stock"
                                                   min="0" required value="${juego.stock}">
                                            <button type="submit">Actualizar</button>
                                        </form>
                                        <a class="admin-inventario-editar"
                                           href="<c:url value='/admin/videojuegos/${juego.id}/editar'/>">
                                            Editar
                                        </a>
                                        <c:if test="${juego.activo}">
                                            <form action="<c:url value='/admin/videojuegos/${juego.id}/desactivar'/>"
                                                  method="post"
                                                  onsubmit="return confirm('Desactivar este videojuego?');">
                                                <input type="hidden" name="_csrf" value="${csrfToken}">
                                                <button class="admin-inventario-desactivar"
                                                        type="submit">Desactivar</button>
                                            </form>
                                        </c:if>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </section>
</main>
</body>
</html>
