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
    <link rel="stylesheet" href="<c:url value='/assets/css/cliente.css'/>">
</head>
<body class="admin-page">
<%@ include file="/WEB-INF/views/cliente-header.jspf" %>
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
        <a class="admin-dashboard-stock-bajo"
           href="<c:url value='/admin/inventario?stockBajo=true'/>">
            <span>Stock bajo (5 o menos)</span>
            <strong><c:out value="${stockBajo}"/></strong>
            <small>Ver juegos por reponer <span aria-hidden="true">→</span></small>
        </a>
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

        <article class="admin-dashboard-panel admin-venta-panel">
            <div class="admin-venta-heading">
                <div>
                    <span class="admin-venta-etiqueta">VENTA DIRECTA</span>
                    <h2>Registrar venta</h2>
                </div>
                <span class="admin-venta-icono" aria-hidden="true">$</span>
            </div>
            <p class="admin-venta-descripcion">
                Busca varios juegos, ajusta las unidades y confirma una sola venta.
            </p>
            <c:choose>
                <c:when test="${empty videojuegosDisponibles}">
                    <div class="admin-venta-vacio">
                        <strong>No hay juegos disponibles</strong>
                        <span>Agrega stock para registrar una venta directa.</span>
                    </div>
                </c:when>
                <c:otherwise>
                    <form id="adminVentaForm" action="<c:url value='/admin/ventas'/>"
                          method="post" class="admin-venta-form">
                        <input type="hidden" name="_csrf" value="${csrfToken}">
                        <label for="buscarJuegoVenta">Busca un juego</label>
                        <div class="admin-venta-busqueda">
                            <span aria-hidden="true">⌕</span>
                            <input id="buscarJuegoVenta" type="search"
                                   placeholder="Buscar por nombre..."
                                   autocomplete="off">
                        </div>
                        <div id="resultadosVenta" class="admin-venta-resultados"
                             role="region" aria-label="Resultados de busqueda" hidden>
                            <c:forEach var="juego" items="${videojuegosDisponibles}">
                                <button class="admin-venta-producto" type="button"
                                        data-id="${juego.id}"
                                        data-nombre="<c:out value='${juego.titulo}'/>"
                                        data-precio="${juego.precio}"
                                        data-stock="${juego.stock}">
                                    <span class="admin-venta-producto-nombre">
                                        <c:out value="${juego.titulo}"/>
                                    </span>
                                    <span class="admin-venta-producto-detalle">
                                        <fmt:formatNumber value="${juego.precio}" type="currency"
                                                          currencySymbol="$" minFractionDigits="2"
                                                          maxFractionDigits="2"/>
                                        <span> | Stock: <c:out value="${juego.stock}"/></span>
                                    </span>
                                    <span class="admin-venta-producto-accion">Agregar</span>
                                </button>
                            </c:forEach>
                        </div>
                        <div id="sinResultadosVenta" class="admin-venta-sin-resultados"
                             role="status" hidden>
                            No se encontraron juegos.
                        </div>
                        <p id="feedbackVenta" class="admin-venta-feedback"
                           role="status" aria-live="polite" hidden></p>
                        <div class="admin-venta-lista-header">
                            <strong>Productos de la venta</strong>
                            <span id="contadorVenta">0 productos</span>
                        </div>
                        <div id="ventaVacia" class="admin-venta-vacia">
                            Busca un juego para agregarlo a la venta.
                        </div>
                        <div id="lineasVenta" class="admin-venta-lineas" hidden></div>
                        <div class="admin-venta-total">
                            <span>Total estimado</span>
                            <strong id="totalVenta">$0.00</strong>
                        </div>
                        <div id="camposVenta" hidden></div>
                        <button id="confirmarVenta" class="admin-venta-submit"
                                type="submit" disabled>
                            <span>Confirmar venta</span>
                            <span aria-hidden="true">→</span>
                        </button>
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
        <a href="<c:url value='/admin/pedidos'/>"><b>Pedidos</b><span>Consultar compras de clientes y sus detalles.</span></a>
    </section>
</main>
<script>
(() => {
    const formulario = document.getElementById('adminVentaForm');
    if (!formulario) return;

    const busqueda = document.getElementById('buscarJuegoVenta');
    const resultados = document.getElementById('resultadosVenta');
    const sinResultados = document.getElementById('sinResultadosVenta');
    const feedback = document.getElementById('feedbackVenta');
    const ventaVacia = document.getElementById('ventaVacia');
    const lineasVenta = document.getElementById('lineasVenta');
    const camposVenta = document.getElementById('camposVenta');
    const contadorVenta = document.getElementById('contadorVenta');
    const totalVenta = document.getElementById('totalVenta');
    const confirmarVenta = document.getElementById('confirmarVenta');
    const productos = Array.from(
        resultados.querySelectorAll('.admin-venta-producto')
    );
    const carritoVenta = new Map();
    const moneda = new Intl.NumberFormat('es-MX', {
        minimumFractionDigits: 2,
        maximumFractionDigits: 2
    });

    function normalizar(texto) {
        return texto.normalize('NFD')
            .replace(/[\u0300-\u036f]/g, '')
            .toLowerCase();
    }

    function mostrarFeedback(mensaje) {
        feedback.textContent = mensaje;
        feedback.hidden = false;
    }

    function filtrarProductos() {
        const termino = normalizar(busqueda.value.trim());
        let mostrados = 0;
        let coincidencias = 0;

        productos.forEach(producto => {
            const coincide = normalizar(producto.dataset.nombre)
                .includes(termino);
            if (termino && coincide) coincidencias++;
            producto.hidden = !termino || !coincide || mostrados >= 8;
            if (!producto.hidden) mostrados++;
        });

        resultados.hidden = !termino;
        sinResultados.hidden = !termino || coincidencias > 0;
    }

    function crearBoton(texto, accion, id, etiqueta) {
        const boton = document.createElement('button');
        boton.type = 'button';
        boton.className = 'admin-venta-control';
        boton.dataset.ventaAccion = accion;
        boton.dataset.id = id;
        boton.textContent = texto;
        boton.setAttribute('aria-label', etiqueta);
        return boton;
    }

    function renderizarVenta(foco) {
        lineasVenta.replaceChildren();
        camposVenta.replaceChildren();

        let unidadesTotales = 0;
        let total = 0;
        carritoVenta.forEach(producto => {
            unidadesTotales += producto.cantidad;
            total += producto.precio * producto.cantidad;

            const linea = document.createElement('article');
            linea.className = 'admin-venta-linea';
            linea.dataset.id = producto.id;

            const informacion = document.createElement('div');
            informacion.className = 'admin-venta-linea-info';
            const nombre = document.createElement('strong');
            nombre.textContent = producto.nombre;
            const detalle = document.createElement('span');
            detalle.textContent = '$' + moneda.format(producto.precio)
                + ' c/u | Stock: ' + producto.stock;
            informacion.append(nombre, detalle);

            const controles = document.createElement('div');
            controles.className = 'admin-venta-linea-controles';
            const menos = crearBoton(
                '−',
                'menos',
                producto.id,
                'Restar una unidad de ' + producto.nombre
            );
            menos.disabled = producto.cantidad <= 1;

            const cantidad = document.createElement('input');
            cantidad.type = 'number';
            cantidad.min = '1';
            cantidad.max = String(producto.stock);
            cantidad.value = String(producto.cantidad);
            cantidad.dataset.id = producto.id;
            cantidad.setAttribute(
                'aria-label',
                'Unidades de ' + producto.nombre
            );

            const mas = crearBoton(
                '+',
                'mas',
                producto.id,
                'Agregar una unidad de ' + producto.nombre
            );
            mas.disabled = producto.cantidad >= producto.stock;
            const quitar = crearBoton(
                'Quitar',
                'quitar',
                producto.id,
                'Quitar ' + producto.nombre + ' de la venta'
            );
            quitar.classList.add('admin-venta-quitar');

            controles.append(menos, cantidad, mas, quitar);
            linea.append(informacion, controles);
            lineasVenta.appendChild(linea);

            const idCampo = document.createElement('input');
            idCampo.type = 'hidden';
            idCampo.name = 'idVideojuego';
            idCampo.value = String(producto.id);
            const cantidadCampo = document.createElement('input');
            cantidadCampo.type = 'hidden';
            cantidadCampo.name = 'cantidad';
            cantidadCampo.value = String(producto.cantidad);
            camposVenta.append(idCampo, cantidadCampo);
        });

        const cantidadProductos = carritoVenta.size;
        contadorVenta.textContent = cantidadProductos
            + (cantidadProductos === 1 ? ' producto' : ' productos')
            + ' / ' + unidadesTotales + ' unidades';
        totalVenta.textContent = '$' + moneda.format(total);
        ventaVacia.hidden = cantidadProductos > 0;
        lineasVenta.hidden = cantidadProductos === 0;
        confirmarVenta.disabled = cantidadProductos === 0;

        if (foco) {
            const linea = Array.from(lineasVenta.children)
                .find(elemento => elemento.dataset.id === foco.id);
            const control = linea && Array.from(
                linea.querySelectorAll('[data-venta-accion]')
            ).find(elemento => elemento.dataset.ventaAccion === foco.accion);
            const campo = linea && linea.querySelector('input[data-id]');
            (control && !control.disabled ? control : campo || busqueda).focus();
        }
    }

    function agregarProducto(boton) {
        const id = boton.dataset.id;
        const existente = carritoVenta.get(id);
        if (existente) {
            if (existente.cantidad >= existente.stock) {
                mostrarFeedback('Ya agregaste todo el stock disponible.');
                return;
            }
            existente.cantidad++;
        } else {
            carritoVenta.set(id, {
                id: id,
                nombre: boton.dataset.nombre,
                precio: Number(boton.dataset.precio),
                stock: Number(boton.dataset.stock),
                cantidad: 1
            });
        }

        renderizarVenta();
        mostrarFeedback('Juego agregado a la venta.');
        busqueda.value = '';
        filtrarProductos();
        busqueda.focus();
    }

    resultados.addEventListener('click', event => {
        const boton = event.target.closest('.admin-venta-producto');
        if (boton) agregarProducto(boton);
    });

    busqueda.addEventListener('input', filtrarProductos);

    lineasVenta.addEventListener('click', event => {
        const boton = event.target.closest('[data-venta-accion]');
        if (!boton) return;

        const producto = carritoVenta.get(boton.dataset.id);
        if (!producto) return;

        const accion = boton.dataset.ventaAccion;
        if (accion === 'quitar') {
            carritoVenta.delete(boton.dataset.id);
            renderizarVenta();
            mostrarFeedback('Producto quitado de la venta.');
            busqueda.focus();
            return;
        }

        producto.cantidad += accion === 'mas' ? 1 : -1;
        producto.cantidad = Math.max(
            1,
            Math.min(producto.stock, producto.cantidad)
        );
        renderizarVenta({ id: producto.id, accion: accion });
    });

    lineasVenta.addEventListener('change', event => {
        const campo = event.target;
        if (!campo.matches('input[data-id]')) return;

        const producto = carritoVenta.get(campo.dataset.id);
        if (!producto) return;
        producto.cantidad = Math.max(
            1,
            Math.min(producto.stock, Number(campo.value) || 1)
        );
        renderizarVenta({ id: producto.id, accion: 'mas' });
    });

    formulario.addEventListener('submit', event => {
        if (carritoVenta.size === 0) {
            event.preventDefault();
            mostrarFeedback('Agrega al menos un juego a la venta.');
            busqueda.focus();
        }
    });
})();
</script>
</body>
</html>
