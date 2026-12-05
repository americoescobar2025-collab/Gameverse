<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gameverse | Catálogo</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/gameverse.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cliente.css">
</head>
<body class="cliente-page">
<%@ include file="/WEB-INF/views/cliente-header.jspf" %>

<main class="cliente-main">
    <section class="cliente-hero">
        <div class="cliente-hero-copy">
            <div class="cliente-kicker">Biblioteca Gameverse</div>
            <h1>Tu próxima aventura <span>empieza aquí</span></h1>
            <p>Explora mundos nuevos, encuentra tu favorito y arma tu colección.</p>
            <a class="cliente-hero-link" href="#catalogoGrid">Explorar catálogo <span aria-hidden="true">↓</span></a>
        </div>
        <div class="cliente-hero-art" aria-hidden="true">
            <div class="cliente-orbita cliente-orbita-externa"></div>
            <div class="cliente-orbita cliente-orbita-interna"></div>
            <div class="cliente-hero-icon">▶</div>
            <div class="cliente-hero-count">
                <strong>${empty listaJuegos ? 0 : listaJuegos.size()}</strong>
                <span>juegos<br>disponibles</span>
            </div>
        </div>
    </section>

    <section class="cliente-controles" aria-label="Filtros del catálogo">
        <label class="cliente-busqueda">
            <span aria-hidden="true">⌕</span>
            <input id="busqueda" type="search" placeholder="Buscar por título o categoría" aria-label="Buscar videojuegos">
        </label>
        <select id="categoriaFiltro" class="cliente-filtro" aria-label="Filtrar por categoría">
            <option value="">Todas las categorías</option>
        </select>
        <select id="plataformaFiltro" class="cliente-filtro" aria-label="Filtrar por plataforma">
            <option value="">Todas las plataformas</option>
        </select>
        <select id="orden" class="cliente-orden" aria-label="Ordenar videojuegos">
            <option value="destacados">Destacados</option>
            <option value="precio-asc">Precio: menor a mayor</option>
            <option value="precio-desc">Precio: mayor a menor</option>
            <option value="nombre">Nombre A-Z</option>
        </select>
    </section>

    <div class="cliente-resultados">
        <h2>Descubre juegos</h2>
        <span id="resultadoTexto">Cargando catálogo...</span>
    </div>

    <div id="clienteCartFeedback"
         class="cliente-toast ${not empty mensaje ? 'visible' : ''}"
         role="status"
         aria-live="polite">
        <c:if test="${not empty mensaje}"><c:out value="${mensaje}" /></c:if>
    </div>

    <section class="cliente-grid" id="catalogoGrid" aria-live="polite">
        <c:choose>
            <c:when test="${empty listaJuegos}">
                <div class="cliente-vacio">
                    <h2>No hay videojuegos disponibles</h2>
                    <p>Vuelve más tarde para descubrir nuevas aventuras.</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach var="juego" items="${listaJuegos}">
                    <c:set var="promocion" value="${promociones[juego.id]}" />
                    <article class="cliente-card"
                             data-titulo="<c:out value='${juego.titulo}' />"
                             data-categoria="<c:out value='${juego.categoria}' />"
                             data-plataforma="<c:out value='${juego.plataforma}' />"
                             data-precio="${not empty promocion ? promocion.precioPromocional : juego.precio}">
                        <div class="cliente-portada">
                            <c:choose>
                                <c:when test="${not empty juego.imagenUrl}">
                                    <img src="<c:out value='${juego.imagenUrl}' />"
                                         alt="Portada de <c:out value='${juego.titulo}' />">
                                </c:when>
                                <c:otherwise>
                                    <div class="cliente-portada-sin-imagen">
                                        <span class="cliente-portada-etiqueta">GAMEVERSE / SELECCIÓN</span>
                                        <strong><c:out value="${juego.titulo}" /></strong>
                                        <span class="cliente-portada-glifo" aria-hidden="true">▶</span>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                            <c:if test="${not empty juego.categoria}">
                                <span class="cliente-categoria"><c:out value="${juego.categoria}" /></span>
                            </c:if>
                            <c:if test="${not empty juego.plataforma}">
                                <span class="cliente-plataforma"><c:out value="${juego.plataforma}" /></span>
                            </c:if>
                            <span class="cliente-stock ${juego.stock == 0 ? 'agotado' : ''}">
                                <c:choose>
                                    <c:when test="${juego.stock == 0}">Agotado</c:when>
                                    <c:otherwise><c:out value="${juego.stock}" /> disponibles</c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                        <div class="cliente-card-body">
                            <h2><c:out value="${juego.titulo}" /></h2>
                            <p class="cliente-descripcion"><c:out value="${juego.descripcion}" /></p>
                            <div class="cliente-card-footer">
                                <div class="cliente-precios">
                                    <c:if test="${not empty promocion}">
                                        <span class="cliente-precio-anterior">
                                            <fmt:formatNumber value="${juego.precio}" type="currency" currencySymbol="$"
                                                              minFractionDigits="2" maxFractionDigits="2" />
                                        </span>
                                    </c:if>
                                    <span class="cliente-precio">
                                        <fmt:formatNumber value="${not empty promocion ? promocion.precioPromocional : juego.precio}"
                                                          type="currency" currencySymbol="$"
                                                          minFractionDigits="2" maxFractionDigits="2" />
                                    </span>
                                </div>
                                <form class="cliente-cart-form"
                                      action="${pageContext.request.contextPath}/carrito"
                                      method="post">
                                    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}' />">
                                    <input type="hidden" name="accion" value="agregar">
                                    <input type="hidden" name="idVideojuego" value="${juego.id}">
                                    <input type="hidden" name="cantidad" value="1">
                                    <button class="cliente-agregar"
                                            type="submit"
                                            ${juego.stock == 0 ? 'disabled' : ''}
                                            aria-label="Agregar <c:out value='${juego.titulo}' /> al carrito">+</button>
                                </form>
                            </div>
                        </div>
                    </article>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </section>

    <nav class="cliente-paginacion" aria-label="Paginación del catálogo">
        <button id="paginaAnterior" type="button" class="cliente-pagina-boton">← Anterior</button>
        <span id="paginaTexto"></span>
        <button id="paginaSiguiente" type="button" class="cliente-pagina-boton">Siguiente →</button>
    </nav>
</main>

<script>
(() => {
    const grid = document.getElementById('catalogoGrid');
    const cards = Array.from(grid.querySelectorAll('.cliente-card'));
    const busqueda = document.getElementById('busqueda');
    const categoria = document.getElementById('categoriaFiltro');
    const plataforma = document.getElementById('plataformaFiltro');
    const orden = document.getElementById('orden');
    const resultadoTexto = document.getElementById('resultadoTexto');
    const paginaTexto = document.getElementById('paginaTexto');
    const paginaAnterior = document.getElementById('paginaAnterior');
    const paginaSiguiente = document.getElementById('paginaSiguiente');
    const feedbackCarrito = document.getElementById('clienteCartFeedback');
    const tamanioPagina = 12;
    let paginaActual = 1;
    let temporizadorFeedback;

    function mostrarFeedbackCarrito(mensaje) {
        feedbackCarrito.textContent = mensaje;
        feedbackCarrito.classList.add('visible');
        window.clearTimeout(temporizadorFeedback);
        temporizadorFeedback = window.setTimeout(() => {
            feedbackCarrito.classList.remove('visible');
        }, 2800);
    }

    function actualizarContadorCarrito(cantidad) {
        const enlaceCarrito = document.querySelector('.cliente-cart-link');
        if (!enlaceCarrito) return;

        enlaceCarrito.setAttribute(
            'aria-label',
            'Carrito, ' + cantidad + ' objetos'
        );

        let contador = enlaceCarrito.querySelector('.cliente-cart-count');
        if (cantidad <= 0) {
            if (contador) contador.remove();
            return;
        }

        if (!contador) {
            contador = document.createElement('span');
            contador.className = 'cliente-cart-count';
            const textoAccesible = enlaceCarrito.querySelector('.sr-only');
            enlaceCarrito.insertBefore(contador, textoAccesible);
        }
        contador.textContent = String(cantidad);
    }

    function animarAlCarrito(boton) {
        if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
            return;
        }

        const enlaceCarrito = document.querySelector('.cliente-cart-link');
        const destino = enlaceCarrito &&
            (enlaceCarrito.querySelector('svg') || enlaceCarrito);
        if (!destino) return;

        const origenRect = boton.getBoundingClientRect();
        const destinoRect = destino.getBoundingClientRect();
        const origenX = origenRect.left + origenRect.width / 2;
        const origenY = origenRect.top + origenRect.height / 2;
        const destinoX = destinoRect.left + destinoRect.width / 2;
        const destinoY = destinoRect.top + destinoRect.height / 2;
        const cuadro = document.createElement('span');

        cuadro.className = 'cliente-cart-flight';
        cuadro.setAttribute('aria-hidden', 'true');
        cuadro.style.left = (origenX - 7) + 'px';
        cuadro.style.top = (origenY - 7) + 'px';
        document.body.appendChild(cuadro);

        requestAnimationFrame(() => {
            cuadro.style.transform = 'translate('
                + (destinoX - origenX) + 'px, '
                + (destinoY - origenY) + 'px) scale(.35)';
            cuadro.style.opacity = '0';
        });

        window.setTimeout(() => cuadro.remove(), 750);
        enlaceCarrito.classList.remove('cliente-cart-animado');
        void enlaceCarrito.offsetWidth;
        enlaceCarrito.classList.add('cliente-cart-animado');
        window.setTimeout(() => {
            enlaceCarrito.classList.remove('cliente-cart-animado');
        }, 450);
    }

    grid.addEventListener('submit', async event => {
        const formulario = event.target;
        if (!(formulario instanceof HTMLFormElement)
                || !formulario.matches('.cliente-cart-form')) {
            return;
        }

        event.preventDefault();
        const boton = event.submitter
            || formulario.querySelector('button[type="submit"]');
        if (!boton || boton.disabled) return;

        boton.disabled = true;
        try {
            const respuesta = await fetch(formulario.action, {
                method: 'POST',
                body: new URLSearchParams(new FormData(formulario)),
                headers: {
                    'Accept': 'application/json',
                    'X-Requested-With': 'XMLHttpRequest'
                }
            });

            if (!respuesta.ok) {
                throw new Error('Solicitud rechazada: ' + respuesta.status);
            }

            const resultado = await respuesta.json();
            if (!Number.isSafeInteger(resultado.cantidad)
                    || resultado.cantidad < 1) {
                throw new Error('El servidor devolvio un contador no valido.');
            }

            actualizarContadorCarrito(resultado.cantidad);
            animarAlCarrito(boton);
            mostrarFeedbackCarrito('Agregado al carrito.');
        } catch (error) {
            console.error('Error al agregar al carrito.', error);
            mostrarFeedbackCarrito(
                'No se pudo agregar el juego. Intenta de nuevo.'
            );
        } finally {
            boton.disabled = false;
        }
    });

    function agregarOpciones(select, values) {
        [...new Set(values.filter(Boolean))]
            .sort((a, b) => a.localeCompare(b))
            .forEach(nombre => {
            const option = document.createElement('option');
            option.value = nombre;
            option.textContent = nombre;
            select.appendChild(option);
        });
    }

    agregarOpciones(categoria, cards.map(card => card.dataset.categoria));
    agregarOpciones(plataforma, cards.flatMap(card =>
        card.dataset.plataforma.split('/').map(value => value.trim())
    ));

    function escaparSvg(texto) {
        return String(texto).replace(/[&<>]/g, caracter => ({
            '&': '&amp;',
            '<': '&lt;',
            '>': '&gt;'
        })[caracter]);
    }

    function crearPortada(titulo, categoriaNombre, indice) {
        const paletas = {
            'acción': ['#211436', '#c43d76', '#ffbd69'],
            'aventura': ['#102e3c', '#168b88', '#a7f3d0'],
            'rpg': ['#261844', '#7954c8', '#e7c6ff'],
            'deportes': ['#142c3c', '#1686a8', '#a5eeff'],
            'estrategia': ['#332514', '#b77b2d', '#ffe29a']
        };
        const colores = paletas[categoriaNombre.toLowerCase()] || ['#1d2340', '#5369bb', '#b5c5ff'];
        const semilla = Array.from(titulo).reduce(
            (valor, caracter) => (valor * 31 + caracter.charCodeAt(0)) | 0,
            indice + 1
        );
        const x = 70 + Math.abs(semilla % 210);
        const y = 110 + Math.abs((semilla >> 4) % 150);
        const giro = semilla % 80;
        const motivos = [
            '<circle cx="' + x + '" cy="' + y + '" r="96" fill="' + colores[1] + '" opacity=".52"/><circle cx="' + x + '" cy="' + y + '" r="63" fill="none" stroke="' + colores[2] + '" stroke-width="2" opacity=".8"/>',
            '<polygon points="' + x + ',' + (y - 100) + ' ' + (x + 90) + ',' + (y + 60) + ' ' + (x - 90) + ',' + (y + 60) + '" fill="' + colores[1] + '" opacity=".55"/><polygon points="' + x + ',' + (y - 60) + ' ' + (x + 54) + ',' + (y + 36) + ' ' + (x - 54) + ',' + (y + 36) + '" fill="none" stroke="' + colores[2] + '" stroke-width="3"/>',
            '<path d="M0 ' + (y + 30) + ' Q90 ' + (y - 80) + ' 180 ' + (y + 30) + ' T360 ' + (y + 30) + ' V460 H0Z" fill="' + colores[1] + '" opacity=".48"/><path d="M0 ' + (y + 75) + ' Q90 ' + (y - 35) + ' 180 ' + (y + 75) + ' T360 ' + (y + 75) + '" fill="none" stroke="' + colores[2] + '" stroke-width="3"/>',
            '<rect x="' + (x - 72) + '" y="' + (y - 72) + '" width="144" height="144" rx="26" transform="rotate(' + giro + ' ' + x + ' ' + y + ')" fill="' + colores[1] + '" opacity=".55"/><rect x="' + (x - 48) + '" y="' + (y - 48) + '" width="96" height="96" rx="20" transform="rotate(' + (-giro) + ' ' + x + ' ' + y + ')" fill="none" stroke="' + colores[2] + '" stroke-width="3"/>'
        ];
        const palabras = titulo.split(/\s+/);
        const lineas = ['', ''];
        let linea = 0;
        palabras.forEach(palabra => {
            if (linea > 1) return;
            const propuesta = lineas[linea] ? lineas[linea] + ' ' + palabra : palabra;
            if (propuesta.length <= 20) {
                lineas[linea] = propuesta;
            } else if (linea === 0) {
                linea = 1;
                lineas[linea] = palabra.slice(0, 20);
            } else if (lineas[linea].length < 18) {
                lineas[linea] = (lineas[linea] + ' ' + palabra).slice(0, 20);
            }
        });
        const svg = [
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 360 460">',
            '<defs><linearGradient id="f" x1="0" y1="0" x2="1" y2="1"><stop stop-color="' + colores[0] + '"/><stop offset="1" stop-color="#0b1020"/></linearGradient></defs>',
            '<rect width="360" height="460" fill="url(#f)"/>',
            motivos[Math.abs(semilla % motivos.length)],
            '<path d="M0 0H360V460H0Z" fill="url(#f)" opacity=".16"/>',
            '<text x="25" y="38" fill="' + colores[2] + '" font-family="Arial,sans-serif" font-size="12" font-weight="700" letter-spacing="3">GAMEVERSE / PLAY</text>',
            '<text x="25" y="372" fill="#ffffff" font-family="Arial,sans-serif" font-size="24" font-weight="700">' + escaparSvg(lineas[0]) + '</text>',
            '<text x="25" y="404" fill="#ffffff" font-family="Arial,sans-serif" font-size="24" font-weight="700">' + escaparSvg(lineas[1]) + '</text>',
            '<text x="25" y="434" fill="' + colores[2] + '" font-family="Arial,sans-serif" font-size="12" letter-spacing="2">' + escaparSvg(categoriaNombre.toUpperCase()) + '</text>',
            '</svg>'
        ].join('');
        return 'data:image/svg+xml;charset=UTF-8,' + encodeURIComponent(svg);
    }

    cards.forEach((card, indice) => {
        const placeholder = card.querySelector('.cliente-portada-sin-imagen');
        if (!placeholder) return;
        const portada = new Image();
        portada.alt = 'Portada ilustrada de ' + card.dataset.titulo;
        portada.src = crearPortada(card.dataset.titulo, card.dataset.categoria, indice);
        placeholder.replaceWith(portada);
    });

    function filtrar() {
        const termino = busqueda.value.trim().toLowerCase();
        const categoriaSeleccionada = categoria.value;
        const plataformaSeleccionada = plataforma.value;
        let visibles = cards.filter(card => {
            const coincideTexto =
                card.dataset.titulo.toLowerCase().includes(termino) ||
                card.dataset.categoria.toLowerCase().includes(termino) ||
                card.dataset.plataforma.toLowerCase().includes(termino);
            const coincideCategoria =
                !categoriaSeleccionada || card.dataset.categoria === categoriaSeleccionada;
            const coincidePlataforma =
                !plataformaSeleccionada ||
                card.dataset.plataforma.split('/').map(value => value.trim())
                    .includes(plataformaSeleccionada);
            return coincideTexto && coincideCategoria && coincidePlataforma;
        });

        if (orden.value === 'precio-asc') {
            visibles.sort((a, b) => Number(a.dataset.precio) - Number(b.dataset.precio));
        } else if (orden.value === 'precio-desc') {
            visibles.sort((a, b) => Number(b.dataset.precio) - Number(a.dataset.precio));
        } else if (orden.value === 'nombre') {
            visibles.sort((a, b) => a.dataset.titulo.localeCompare(b.dataset.titulo));
        }

        const paginas = Math.max(1, Math.ceil(visibles.length / tamanioPagina));
        paginaActual = Math.min(paginaActual, paginas);
        const inicio = (paginaActual - 1) * tamanioPagina;
        const paginaVisible = visibles.slice(inicio, inicio + tamanioPagina);

        cards.forEach(card => card.hidden = true);
        paginaVisible.forEach(card => {
            card.hidden = false;
            grid.appendChild(card);
        });

        resultadoTexto.textContent = visibles.length
            ? `Mostrando \${inicio + 1}–\${inicio + paginaVisible.length} de \${visibles.length} juegos`
            : 'No se encontraron juegos';
        paginaTexto.textContent = `Página \${paginaActual} de \${paginas}`;
        paginaAnterior.disabled = paginaActual === 1;
        paginaSiguiente.disabled = paginaActual === paginas;
        document.querySelector('.cliente-paginacion').hidden = visibles.length <= tamanioPagina;

        let vacio = grid.querySelector('.cliente-vacio');
        if (!visibles.length) {
            if (!vacio) {
                vacio = document.createElement('div');
                vacio.id = 'sinResultados';
                vacio.className = 'cliente-vacio';
                vacio.innerHTML = '<h2>Sin coincidencias</h2><p>Prueba otra búsqueda o categoría.</p>';
                grid.appendChild(vacio);
            }
            vacio.id = 'sinResultados';
            vacio.hidden = false;
        } else if (vacio) {
            vacio.hidden = true;
        }
    }

    busqueda.addEventListener('input', filtrar);
    [categoria, plataforma, orden].forEach(control => {
        control.addEventListener('change', () => {
            paginaActual = 1;
            filtrar();
        });
    });
    paginaAnterior.addEventListener('click', () => {
        if (paginaActual > 1) {
            paginaActual--;
            filtrar();
        }
    });
    paginaSiguiente.addEventListener('click', () => {
        paginaActual++;
        filtrar();
    });

    filtrar();
})();
</script>
</body>
</html>