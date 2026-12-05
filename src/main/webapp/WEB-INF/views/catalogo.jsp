<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Gameverse - Catálogo</title>

    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: Arial, sans-serif;
            background: #0f172a;
            color: #ffffff;
            padding: 30px;
        }

        .contenedor {
            max-width: 1200px;
            margin: 0 auto;
        }

        .encabezado {
            text-align: center;
            margin-bottom: 35px;
        }

        .encabezado h1 {
            font-size: 36px;
            margin-bottom: 10px;
        }

        .encabezado p {
            color: #cbd5e1;
            font-size: 16px;
        }

        .mensaje-vacio {
            background: #1e293b;
            border: 1px solid #334155;
            border-radius: 12px;
            padding: 30px;
            text-align: center;
            color: #cbd5e1;
        }

        .mensaje-exito {
            background: #143524;
            border: 1px solid #166534;
            border-radius: 10px;
            color: #bbf7d0;
            padding: 14px;
            margin-bottom: 25px;
            text-align: center;
        }

        .mensaje-error {
            background: #451a1a;
            border: 1px solid #b91c1c;
            border-radius: 10px;
            color: #fecaca;
            padding: 14px;
            margin-bottom: 25px;
            text-align: center;
        }

        .catalogo {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
            gap: 25px;
        }

        .tarjeta {
            background: #1e293b;
            border: 1px solid #334155;
            border-radius: 15px;
            overflow: hidden;
            transition: transform 0.2s ease;
        }

        .tarjeta:hover {
            transform: translateY(-5px);
        }

        .imagen-juego {
            width: 100%;
            height: 190px;
            object-fit: cover;
            display: block;
        }

        .sin-imagen {
            height: 190px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #334155;
            color: #94a3b8;
        }

        .contenido {
            padding: 20px;
        }

        .contenido h2 {
            font-size: 21px;
            margin-bottom: 10px;
        }

        .descripcion {
            color: #cbd5e1;
            line-height: 1.5;
            margin-bottom: 15px;
        }

        .dato {
            margin: 8px 0;
            color: #e2e8f0;
        }

        .precio {
            font-size: 20px;
            font-weight: bold;
            margin-top: 15px;
        }

        /* ESTILOS DE PROMOCIONES */

        .oferta {
            display: inline-block;
            background: #dc2626;
            color: white;
            padding: 6px 13px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: bold;
            margin-top: 12px;
        }

        .precio-anterior {
            color: #94a3b8;
            text-decoration: line-through;
            font-size: 16px;
            margin-left: 5px;
        }

        .precio-promocional {
            color: #facc15;
            font-size: 25px;
            font-weight: bold;
            margin-top: 10px;
        }

        .stock {
            color: #cbd5e1;
        }

        .categoria {
            display: inline-block;
            margin-top: 10px;
            padding: 6px 10px;
            border-radius: 20px;
            background: #334155;
            color: #ffffff;
            font-size: 13px;
        }

        .form-carrito {
            margin-top: 20px;
            padding-top: 15px;
            border-top: 1px solid #475569;
        }

        .form-carrito label {
            display: block;
            margin-bottom: 8px;
            color: #cbd5e1;
            font-size: 14px;
        }

        .form-carrito input {
            width: 100%;
            padding: 10px;
            border: 1px solid #475569;
            border-radius: 7px;
            background: #0f172a;
            color: #ffffff;
            margin-bottom: 12px;
        }

        .btn-carrito {
            width: 100%;
            padding: 12px;
            border: none;
            border-radius: 8px;
            background: #facc15;
            color: #111827;
            font-weight: bold;
            cursor: pointer;
            font-size: 14px;
        }

        .btn-carrito:hover {
            background: #fde047;
        }

        .btn-carrito:disabled {
            background: #64748b;
            color: #cbd5e1;
            cursor: not-allowed;
        }

        .sin-stock {
            color: #fca5a5;
            text-align: center;
            margin-top: 15px;
            font-weight: bold;
        }

        .botones-navegacion {
            display: flex;
            justify-content: center;
            gap: 15px;
            margin-top: 35px;
            flex-wrap: wrap;
        }

        .volver,
        .nuevo,
        .cerrar-sesion {
            display: inline-block;
            padding: 12px 20px;
            border-radius: 8px;
            background: #334155;
            color: #ffffff;
            text-decoration: none;
            font-weight: bold;
            border: none;
            cursor: pointer;
            font-size: 14px;
        }

        .volver:hover,
        .nuevo:hover {
            background: #475569;
        }

        .nuevo {
            background: #475569;
        }

        .cerrar-sesion {
            background: #b91c1c;
        }

        .cerrar-sesion:hover {
            background: #dc2626;
        }

        @media (max-width: 600px) {
            body {
                padding: 15px;
            }

            .encabezado h1 {
                font-size: 28px;
            }

            .botones-navegacion {
                flex-direction: column;
            }

            .volver,
            .nuevo,
            .cerrar-sesion {
                text-align: center;
                width: 100%;
            }
        }
    </style>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/modulos.css">
</head>

<body class="catalogo-page">

<div class="contenedor">

    <div class="encabezado">
        <h1>🎮 Catálogo de videojuegos</h1>
        <p>Explora los videojuegos disponibles en Gameverse</p>
    </div>

    <c:if test="${not empty mensaje}">
        <div class="mensaje-exito">
            ✅ <c:out value="${mensaje}" />
        </div>
    </c:if>

    <c:if test="${not empty param.error}">
        <div class="mensaje-error">
            ⚠️ <c:out value="${param.error}" />
        </div>
    </c:if>

    <c:choose>

        <c:when test="${empty listaJuegos}">

            <div class="mensaje-vacio">
                <h2>No hay videojuegos registrados</h2>
                <p>
                    Actualmente no existen videojuegos disponibles en el catálogo.
                </p>
            </div>

        </c:when>

        <c:otherwise>

            <div class="catalogo">

                <c:forEach var="juego" items="${listaJuegos}">

                    <div class="tarjeta">

                        <c:choose>

                            <c:when test="${not empty juego.imagenUrl}">

                                <img class="imagen-juego"
                                     src="${juego.imagenUrl}"
                                     alt="Imagen de ${juego.titulo}">

                            </c:when>

                            <c:otherwise>

                                <div class="sin-imagen">
                                    Sin imagen disponible
                                </div>

                            </c:otherwise>

                        </c:choose>

                        <div class="contenido">

                            <h2>
                                <c:out value="${juego.titulo}" />
                            </h2>

                            <p class="descripcion">
                                <c:out value="${juego.descripcion}" />
                            </p>

                            <!-- MOSTRAR PRECIOS Y PROMOCIONES -->

                            <c:choose>

                                <c:when test="${not empty promociones[juego.id]}">

                                    <span class="oferta">
                                        🔥 OFERTA
                                    </span>

                                    <p class="dato">
                                        Precio anterior:

                                        <span class="precio-anterior">
                                            <fmt:formatNumber
                                                value="${juego.precio}"
                                                type="currency"
                                                currencySymbol="$"
                                                minFractionDigits="2"
                                                maxFractionDigits="2"/>
                                        </span>
                                    </p>

                                    <p class="precio-promocional">
                                        Ahora:

                                        <fmt:formatNumber
                                            value="${promociones[juego.id].precioPromocional}"
                                            type="currency"
                                            currencySymbol="$"
                                            minFractionDigits="2"
                                            maxFractionDigits="2"/>
                                    </p>

                                </c:when>

                                <c:otherwise>

                                    <p class="dato precio">
                                        Precio:

                                        <fmt:formatNumber
                                            value="${juego.precio}"
                                            type="currency"
                                            currencySymbol="$"
                                            minFractionDigits="2"
                                            maxFractionDigits="2"/>
                                    </p>

                                </c:otherwise>

                            </c:choose>

                            <p class="dato stock">
                                Stock disponible:
                                <c:out value="${juego.stock}" />
                            </p>

                            <c:if test="${not empty juego.categoria}">
                                <span class="categoria">
                                    <c:out value="${juego.categoria}" />
                                </span>
                            </c:if>

                            <c:choose>

                                <c:when test="${juego.stock > 0}">

                                    <form class="form-carrito"
                                          action="${pageContext.request.contextPath}/carrito"
                                          method="post">

                                        <input type="hidden"
                                               name="accion"
                                               value="agregar">

                                        <input type="hidden"
                                               name="idVideojuego"
                                               value="${juego.id}">

                                        <label>
                                            Cantidad:
                                        </label>

                                        <input type="number"
                                               name="cantidad"
                                               value="1"
                                               min="1"
                                               max="${juego.stock}"
                                               required>

                                        <button type="submit"
                                                class="btn-carrito">
                                            🛒 Agregar al carrito
                                        </button>

                                    </form>

                                </c:when>

                                <c:otherwise>

                                    <p class="sin-stock">
                                        Sin existencias disponibles
                                    </p>

                                    <button class="btn-carrito"
                                            type="button"
                                            disabled>
                                        No disponible
                                    </button>

                                </c:otherwise>

                            </c:choose>

                        </div>

                    </div>

                </c:forEach>

            </div>

        </c:otherwise>

    </c:choose>

    <div class="botones-navegacion">

        <a class="volver"
           href="${pageContext.request.contextPath}/">
            ← Volver al inicio
        </a>

        <a class="nuevo"
           href="${pageContext.request.contextPath}/videojuegos">
            + Registrar videojuego
        </a>

        <a class="cerrar-sesion"
           href="${pageContext.request.contextPath}/logout">
            Cerrar sesión
        </a>

    </div>

</div>

</body>
</html>