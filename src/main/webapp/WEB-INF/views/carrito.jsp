<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.math.RoundingMode" %>
<%@ page import="com.gameverse.model.dto.Videojuego" %>
<%@ page import="com.gameverse.model.Promocion" %>

<%
    List<Videojuego> listaJuegos =
            (List<Videojuego>) request.getAttribute("listaJuegos");

    Map<Integer, Integer> productosCarrito =
            (Map<Integer, Integer>) request.getAttribute("productosCarrito");

    Map<Integer, Promocion> promociones =
            (Map<Integer, Promocion>) request.getAttribute("promociones");

    BigDecimal totalCarrito =
            (BigDecimal) request.getAttribute("totalCarrito");

    if (totalCarrito == null) {
        totalCarrito = BigDecimal.ZERO;
    }

    boolean carritoVacio = productosCarrito == null
            || productosCarrito.isEmpty();
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Mi carrito | Gameverse</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            padding: 30px;
            font-family: Arial, sans-serif;
            background: #0d111c;
            color: white;
        }

        .contenedor {
            max-width: 1100px;
            margin: auto;
        }

        h1 {
            color: #00d9ff;
        }

        .subtitulo {
            color: #b8c1d1;
            margin-bottom: 30px;
        }

        .producto {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
            padding: 22px;
            margin-bottom: 15px;
            background: #171d2b;
            border: 1px solid #29354b;
            border-radius: 12px;
        }

        .informacion h3 {
            margin: 0 0 10px;
            text-transform: capitalize;
        }

        .informacion p {
            color: #b8c1d1;
            margin: 7px 0;
        }

        .precio {
            color: #ffe600;
            font-weight: bold;
        }

        /* ESTILOS DE PROMOCIONES */

        .etiqueta-oferta {
            display: inline-block;
            background: #dc2626;
            color: white;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
            margin-bottom: 10px;
        }

        .precio-anterior {
            color: #94a3b8;
            text-decoration: line-through;
            margin-left: 5px;
        }

        .precio-oferta {
            color: #facc15;
            font-weight: bold;
            font-size: 18px;
        }

        .acciones {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        input[type="number"] {
            width: 75px;
            padding: 10px;
            border-radius: 6px;
            border: 1px solid #00d9ff;
            background: #0d111c;
            color: white;
        }

        button, .boton {
            padding: 11px 16px;
            border: none;
            border-radius: 7px;
            cursor: pointer;
            text-decoration: none;
            font-weight: bold;
        }

        .actualizar {
            background: #00bce8;
            color: #07111b;
        }

        .eliminar {
            background: #d93652;
            color: white;
        }

        .resumen {
            margin-top: 30px;
            padding: 25px;
            background: #171d2b;
            border: 1px solid #00d9ff;
            border-radius: 12px;
            text-align: right;
        }

        .total {
            font-size: 25px;
            color: #ffe600;
            font-weight: bold;
        }

        .confirmar {
            display: inline-block;
            margin-top: 15px;
            padding: 14px 22px;
            background: #16b86a;
            color: white;
            border: none;
            border-radius: 8px;
            font-weight: bold;
            font-size: 16px;
            cursor: pointer;
        }

        .confirmar:hover {
            background: #0d9855;
        }

        .volver {
            display: inline-block;
            margin-top: 20px;
            color: #00d9ff;
            text-decoration: none;
        }

        .vacio {
            padding: 50px;
            text-align: center;
            background: #171d2b;
            border-radius: 12px;
            color: #b8c1d1;
        }

        .mensaje {
            padding: 13px;
            margin-bottom: 20px;
            border-radius: 8px;
            background: #173d2b;
            color: #8df0b3;
        }

        .error {
            padding: 13px;
            margin-bottom: 20px;
            border-radius: 8px;
            background: #4a2028;
            color: #ffb1bd;
        }

        @media (max-width: 700px) {
            .producto {
                flex-direction: column;
                align-items: flex-start;
            }

            .acciones {
                flex-wrap: wrap;
            }
        }
    </style>
</head>

<body>

<div class="contenedor">

    <h1>🛒 Mi carrito</h1>

    <p class="subtitulo">
        Revisa tus videojuegos antes de confirmar tu compra.
    </p>

    <% if (request.getParameter("mensaje") != null) { %>
        <div class="mensaje">
            <%= request.getParameter("mensaje") %>
        </div>
    <% } %>

    <% if (request.getParameter("error") != null) { %>
        <div class="error">
            <%= request.getParameter("error") %>
        </div>
    <% } %>

    <% if (carritoVacio) { %>

        <div class="vacio">
            <h2>Tu carrito está vacío</h2>

            <p>
                ¡Explora nuestro catálogo y agrega tus videojuegos favoritos!
            </p>

            <a class="boton actualizar"
               href="<%= request.getContextPath() %>/catalogo">
                Ir al catálogo
            </a>
        </div>

    <% } else { %>

        <% for (Videojuego juego : listaJuegos) {

            Integer cantidad = productosCarrito.get(juego.getId());

            if (cantidad != null && cantidad > 0) {

                BigDecimal precioNormal =
                        BigDecimal.valueOf(juego.getPrecio());

                Promocion promocion = promociones != null
                        ? promociones.get(juego.getId())
                        : null;

                boolean tieneOferta = promocion != null
                        && promocion.estaVigente()
                        && promocion.getPrecioPromocional() != null
                        && promocion.getPrecioPromocional()
                                .compareTo(precioNormal) < 0;

                BigDecimal precioFinal = tieneOferta
                        ? promocion.getPrecioPromocional()
                        : precioNormal;

                BigDecimal subtotal = precioFinal.multiply(
                        BigDecimal.valueOf(cantidad)
                ).setScale(2, RoundingMode.HALF_UP);

                precioNormal = precioNormal.setScale(
                        2, RoundingMode.HALF_UP
                );

                precioFinal = precioFinal.setScale(
                        2, RoundingMode.HALF_UP
                );
        %>

            <div class="producto">

                <div class="informacion">

                    <h3>
                        <%= juego.getTitulo() %>
                    </h3>

                    <% if (tieneOferta) { %>

                        <span class="etiqueta-oferta">
                            🔥 OFERTA
                        </span>

                        <p>
                            Precio normal:
                            <span class="precio-anterior">
                                $<%= precioNormal %>
                            </span>
                        </p>

                        <p>
                            Precio promocional:
                            <span class="precio-oferta">
                                $<%= precioFinal %>
                            </span>
                        </p>

                    <% } else { %>

                        <p>
                            Precio unitario:
                            <span class="precio">
                                $<%= precioFinal %>
                            </span>
                        </p>

                    <% } %>

                    <p>
                        Subtotal:
                        <span class="precio">
                            $<%= subtotal %>
                        </span>
                    </p>

                    <p>
                        Stock disponible: <%= juego.getStock() %>
                    </p>

                </div>

                <div class="acciones">

                    <form action="<%= request.getContextPath() %>/carrito"
                          method="post">

                        <input type="hidden"
                               name="accion"
                               value="actualizar">

                        <input type="hidden"
                               name="idVideojuego"
                               value="<%= juego.getId() %>">

                        <input type="number"
                               name="cantidad"
                               min="1"
                               max="<%= juego.getStock() %>"
                               value="<%= cantidad %>"
                               required>

                        <button class="actualizar" type="submit">
                            Actualizar
                        </button>
                    </form>

                    <form action="<%= request.getContextPath() %>/carrito"
                          method="post">

                        <input type="hidden"
                               name="accion"
                               value="eliminar">

                        <input type="hidden"
                               name="idVideojuego"
                               value="<%= juego.getId() %>">

                        <button class="eliminar" type="submit">
                            Eliminar
                        </button>
                    </form>

                </div>

            </div>

        <% } } %>

        <div class="resumen">

            <p>Total de la compra:</p>

            <div class="total">
                $<%= totalCarrito.setScale(2, RoundingMode.HALF_UP) %>
            </div>

            <p>
                El pago se realizará mediante el sistema simulado.
            </p>

            <a class="boton actualizar"
               href="<%= request.getContextPath() %>/catalogo">
                Seguir comprando
            </a>

            <form action="<%= request.getContextPath() %>/pedido"
                  method="post"
                  onsubmit="return confirm('¿Deseas confirmar esta compra?');">

                <button type="submit" class="confirmar">
                    ✓ Confirmar compra
                </button>

            </form>

        </div>

    <% } %>

    <a class="volver"
       href="<%= request.getContextPath() %>/catalogo">
        ← Volver al catálogo
    </a>

</div>

</body>
</html>