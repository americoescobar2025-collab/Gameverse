<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Compra exitosa | Gameverse</title>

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
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
        }

        .contenedor {
            max-width: 600px;
            width: 100%;
            padding: 45px 30px;
            text-align: center;
            background: #171d2b;
            border: 1px solid #00d9ff;
            border-radius: 16px;
            box-shadow: 0 0 20px rgba(0, 217, 255, 0.12);
        }

        .icono {
            font-size: 75px;
            margin-bottom: 15px;
        }

        h1 {
            color: #00d9ff;
            margin-bottom: 15px;
        }

        p {
            color: #c4ccda;
            line-height: 1.6;
        }

        .pedido {
            margin: 25px 0;
            padding: 18px;
            background: #0d111c;
            border-radius: 10px;
        }

        .pedido strong {
            color: #ffe600;
            font-size: 22px;
        }

        .boton {
            display: inline-block;
            margin-top: 20px;
            padding: 13px 22px;
            background: #00c5ec;
            color: #07111b;
            text-decoration: none;
            font-weight: bold;
            border-radius: 8px;
        }

        .boton:hover {
            background: #00e0ff;
        }
    </style>
</head>

<body>

<div class="contenedor">

    <div class="icono">🎮</div>

    <h1>¡Compra realizada con éxito!</h1>

    <p>
        Gracias por comprar en Gameverse.
        Tu pedido ha sido registrado correctamente.
    </p>

    <div class="pedido">
        <p>Número de pedido:</p>

        <strong>
            #<%= request.getAttribute("idPedido") %>
        </strong>
    </div>

    <p>
        El pago se procesó mediante nuestro sistema simulado.
    </p>

    <a class="boton"
       href="<%= request.getContextPath() %>/catalogo">
        Volver al catálogo
    </a>

</div>

</body>
</html>