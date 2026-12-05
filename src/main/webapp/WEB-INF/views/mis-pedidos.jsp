<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.gameverse.model.Pedido" %>

<%
    List<Pedido> pedidos =
            (List<Pedido>) request.getAttribute("listaPedidos");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Mis pedidos | Gameverse</title>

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

        .pedido {
            background: #171d2b;
            border: 1px solid #29354b;
            border-radius: 12px;
            padding: 22px;
            margin-bottom: 18px;
        }

        .pedido h3 {
            color: #00d9ff;
            margin-top: 0;
        }

        .pedido p {
            color: #c4ccda;
            margin: 10px 0;
        }

        .total {
            color: #ffe600;
            font-weight: bold;
            font-size: 20px;
        }

        .estado {
            display: inline-block;
            padding: 6px 12px;
            background: #493c19;
            color: #ffe600;
            border-radius: 20px;
            font-size: 13px;
        }

        .vacio {
            text-align: center;
            background: #171d2b;
            border-radius: 12px;
            padding: 50px 20px;
            color: #b8c1d1;
        }

        .boton {
            display: inline-block;
            margin-top: 25px;
            padding: 12px 20px;
            background: #00bce8;
            color: #07111b;
            text-decoration: none;
            font-weight: bold;
            border-radius: 8px;
        }

        .boton:hover {
            background: #00d9ff;
        }
    </style>
</head>

<body>

<div class="contenedor">

    <h1>📦 Mis pedidos</h1>

    <p class="subtitulo">
        Aquí puedes consultar el historial de tus compras en Gameverse.
    </p>

    <% if (pedidos == null || pedidos.isEmpty()) { %>

        <div class="vacio">
            <h2>Aún no tienes compras registradas</h2>
            <p>Cuando realices una compra, aparecerá aquí.</p>
        </div>

    <% } else { %>

        <% for (Pedido pedido : pedidos) { %>

            <div class="pedido">

                <h3>Pedido #<%= pedido.getIdPedido() %></h3>

                <p>
                    Fecha:
                    <%= pedido.getFechaPedido() %>
                </p>

                <p>
                    Total:
                    <span class="total">
                        $<%= pedido.getTotal() %>
                    </span>
                </p>

                <p>
                    Estado:
                    <span class="estado">
                        <%= pedido.getEstado() %>
                    </span>
                </p>

                <p>
                    Método de pago:
                    <%= pedido.getMetodoPago() %>
                </p>

            </div>

        <% } %>

    <% } %>

    <a class="boton"
       href="<%= request.getContextPath() %>/catalogo">
        ← Volver al catálogo
    </a>

</div>

</body>
</html>