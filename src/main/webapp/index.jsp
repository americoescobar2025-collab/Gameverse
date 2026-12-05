<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gameverse | Tu próximo universo</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/gameverse.css">
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/cliente.css">
</head>

<body class="cliente-page">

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

    <section class="inicio-seccion" id="destacados">
        <div class="inicio-seccion-cabecera">
            <div>
                <span class="inicio-etiqueta">LOS FAVORITOS DE LA COMUNIDAD</span>
                <h2>Juegos mas destacados</h2>
                <p>Los titulos mas vendidos que todavia puedes llevar a tu coleccion.</p>
            </div>
            <a class="inicio-enlace-seccion"
               href="${pageContext.request.contextPath}/catalogo">
                Explorar catalogo <span aria-hidden="true">→</span>
            </a>
        </div>
        <div id="inicioDestacados" class="inicio-juegos-grid" aria-live="polite">
            <p class="inicio-estado">Cargando juegos destacados...</p>
        </div>
    </section>

    <section class="inicio-ofertas" id="ofertas">
        <div class="inicio-seccion-cabecera">
            <div>
                <span class="inicio-etiqueta">OPORTUNIDADES POR TIEMPO LIMITADO</span>
                <h2>Ofertas para tu proxima partida</h2>
                <p>Precios especiales en juegos disponibles ahora.</p>
            </div>
            <a class="inicio-enlace-seccion"
               href="${pageContext.request.contextPath}/ofertas.jsp">
                Ver todas las ofertas <span aria-hidden="true">→</span>
            </a>
        </div>
        <div id="inicioOfertas" class="inicio-ofertas-grid" aria-live="polite">
            <p class="inicio-estado">Cargando ofertas...</p>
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

<script>
(() => {
    const contextPath = '${pageContext.request.contextPath}';
    const destacados = document.getElementById('inicioDestacados');
    const ofertas = document.getElementById('inicioOfertas');

    function crearElemento(etiqueta, clase, texto) {
        const elemento = document.createElement(etiqueta);
        if (clase) elemento.className = clase;
        if (texto) elemento.textContent = texto;
        return elemento;
    }

    function crearPortada(url, titulo, clase) {
        const portada = crearElemento('div', clase, '');
        let urlSegura = null;
        if (url) {
            try {
                const candidata = new URL(url, window.location.origin);
                if (candidata.protocol === 'https:' || candidata.protocol === 'http:') {
                    urlSegura = candidata.href;
                }
            } catch (error) {
                console.warn('Se omitio una portada con URL no valida.', error);
            }
        }

        if (!urlSegura) {
            portada.appendChild(crearElemento('span', 'inicio-portada-icono', '▶'));
            return portada;
        }

        const imagen = document.createElement('img');
        imagen.src = urlSegura;
        imagen.alt = 'Portada de ' + titulo;
        imagen.loading = 'lazy';
        imagen.addEventListener('error', () => {
            const respaldo = crearElemento('span', 'inicio-portada-icono', '▶');
            imagen.replaceWith(respaldo);
        }, { once: true });
        portada.appendChild(imagen);
        return portada;
    }

    function crearEnlace(texto, href, clase) {
        const enlace = crearElemento('a', clase, texto);
        enlace.href = href;
        return enlace;
    }

    async function consultar(url) {
        const respuesta = await fetch(url);
        if (!respuesta.ok) {
            throw new Error('Error HTTP ' + respuesta.status);
        }
        return respuesta.json();
    }

    function mostrarEstado(contenedor, mensaje, enlaceTexto, href) {
        contenedor.replaceChildren();
        const estado = crearElemento('div', 'inicio-vacio', '');
        estado.appendChild(crearElemento('p', '', mensaje));
        if (enlaceTexto && href) {
            estado.appendChild(crearEnlace(enlaceTexto, href, 'inicio-enlace-seccion'));
        }
        contenedor.appendChild(estado);
    }

    function crearTarjetaDestacada(juego) {
        const tarjeta = crearElemento('article', 'inicio-juego-card', '');
        tarjeta.appendChild(
            crearPortada(juego.imagen_url, juego.titulo, 'inicio-juego-portada')
        );

        const cuerpo = crearElemento('div', 'inicio-juego-cuerpo', '');
        cuerpo.appendChild(crearElemento(
            'span',
            'inicio-juego-categoria',
            juego.categoria || 'Videojuego'
        ));
        cuerpo.appendChild(crearElemento('h3', '', juego.titulo));
        cuerpo.appendChild(crearElemento(
            'p',
            'inicio-juego-descripcion',
            juego.descripcion || 'Descubre este juego en el catalogo.'
        ));

        const pie = crearElemento('div', 'inicio-juego-pie', '');
        pie.appendChild(crearElemento(
            'strong',
            '',
            '$' + Number(juego.precio).toFixed(2)
        ));
        pie.appendChild(crearEnlace(
            'Ver catalogo',
            contextPath + '/catalogo',
            'inicio-boton'
        ));
        cuerpo.appendChild(pie);
        tarjeta.appendChild(cuerpo);
        return tarjeta;
    }

    function crearTarjetaOferta(oferta) {
        const tarjeta = crearElemento('article', 'inicio-oferta-card', '');
        const portada = crearPortada(
            oferta.imagen_url,
            oferta.titulo,
            'inicio-oferta-portada'
        );
        portada.appendChild(crearElemento(
            'span',
            'inicio-descuento',
            '-' + Number(oferta.descuento) + '%'
        ));
        tarjeta.appendChild(portada);

        const cuerpo = crearElemento('div', 'inicio-oferta-cuerpo', '');
        cuerpo.appendChild(crearElemento('h3', '', oferta.titulo));
        cuerpo.appendChild(crearElemento(
            'p',
            'inicio-oferta-plataforma',
            oferta.plataforma || 'Varias plataformas'
        ));
        const precios = crearElemento('div', 'inicio-oferta-precios', '');
        precios.appendChild(crearElemento(
            'del',
            '',
            '$' + Number(oferta.precio_original).toFixed(2)
        ));
        precios.appendChild(crearElemento(
            'strong',
            '',
            '$' + Number(oferta.precio_oferta).toFixed(2)
        ));
        cuerpo.appendChild(precios);
        cuerpo.appendChild(crearEnlace(
            'Ver oferta',
            contextPath + '/ofertas.jsp',
            'inicio-boton oferta'
        ));
        tarjeta.appendChild(cuerpo);
        return tarjeta;
    }

    async function cargarDestacados() {
        try {
            const juegos = await consultar(contextPath + '/spring/destacados');
            if (!juegos.length) {
                mostrarEstado(
                    destacados,
                    'Aun no hay juegos disponibles para destacar.',
                    'Explorar catalogo',
                    contextPath + '/catalogo'
                );
                return;
            }
            destacados.replaceChildren(...juegos.map(crearTarjetaDestacada));
        } catch (error) {
            console.error('No se pudieron cargar los juegos destacados.', error);
            mostrarEstado(
                destacados,
                'No pudimos cargar los juegos destacados en este momento.',
                'Abrir catalogo',
                contextPath + '/catalogo'
            );
        }
    }

    async function cargarOfertas() {
        try {
            const promociones = await consultar(contextPath + '/spring/ofertas');
            if (!promociones.length) {
                mostrarEstado(
                    ofertas,
                    'Por ahora no hay ofertas activas.',
                    'Volver al catalogo',
                    contextPath + '/catalogo'
                );
                return;
            }
            ofertas.replaceChildren(
                ...promociones.slice(0, 3).map(crearTarjetaOferta)
            );
        } catch (error) {
            console.error('No se pudieron cargar las ofertas.', error);
            mostrarEstado(
                ofertas,
                'No pudimos cargar las ofertas en este momento.',
                'Ver pagina de ofertas',
                contextPath + '/ofertas.jsp'
            );
        }
    }

    cargarDestacados();
    cargarOfertas();
})();
</script>

</body>
</html>