<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gameverse | Videojuego</title>
    <link rel="stylesheet" href="<c:url value='/assets/css/gameverse.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/modulos.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/admin.css'/>">
    <link rel="stylesheet" href="<c:url value='/assets/css/cliente.css'/>">
</head>
<body class="admin-page">
<%@ include file="/WEB-INF/views/cliente-header.jspf" %>
<main class="admin-contenido admin-formulario">
    <h1><c:choose><c:when test="${modo == 'editar'}">Editar videojuego</c:when><c:otherwise>Nuevo videojuego</c:otherwise></c:choose></h1>
    <c:if test="${not empty error}"><div class="admin-mensaje error"><c:out value="${error}"/></div></c:if>
    <c:choose>
        <c:when test="${modo == 'editar'}">
            <form action="<c:url value='/admin/videojuegos/${juego.id}'/>" method="post">
                <input type="hidden" name="_csrf" value="${csrfToken}">
        </c:when>
        <c:otherwise>
            <form action="<c:url value='/admin/videojuegos'/>" method="post">
                <input type="hidden" name="_csrf" value="${csrfToken}">
        </c:otherwise>
    </c:choose>
        <label>Título *</label><input name="titulo" required minlength="2" maxlength="100" value="<c:out value='${juego.titulo}'/>">
        <label>Descripción *</label><textarea name="descripcion" required minlength="10" maxlength="500"><c:out value="${juego.descripcion}"/></textarea>
        <label>Precio *</label><input name="precio" type="number" required min="0.01" step="0.01" value="<c:out value='${juego.precio}'/>">
        <label>Stock *</label><input name="stock" type="number" required min="0" step="1" value="<c:out value='${juego.stock}'/>">
        <fieldset class="admin-plataformas">
            <legend>Plataforma</legend>
            <p id="ayudaPlataformas" class="admin-plataformas-ayuda">
                Selecciona una o varias opciones. Limite de 50 caracteres.
            </p>
            <div class="admin-plataformas-opciones">
                <c:forEach var="opcionPlataforma" items="${plataformasDisponibles}">
                    <label class="admin-plataforma-opcion">
                        <input type="checkbox" name="plataforma"
                               value="<c:out value='${opcionPlataforma}'/>"
                               <c:if test="${plataformasSeleccionadas.contains(opcionPlataforma)}">checked</c:if>>
                        <span><c:out value="${opcionPlataforma}"/></span>
                    </label>
                </c:forEach>
            </div>
        </fieldset>
        <label>Desarrollador</label><input name="desarrollador" maxlength="100" value="<c:out value='${juego.desarrollador}'/>">
        <label>Fecha de lanzamiento</label><input name="fechaLanzamiento" type="date" value="<c:out value='${juego.fechaLanzamiento}'/>">
        <label>URL de portada</label><input name="imagenUrl" type="url" value="<c:out value='${juego.imagenUrl}'/>">
        <label>Categoría *</label>
        <select name="idCategoria" required>
            <option value="">Seleccione una categoría</option>
            <c:forEach var="categoria" items="${categorias}">
                <option value="${categoria.id}" <c:if test="${juego.idCategoria == categoria.id}">selected</c:if>><c:out value="${categoria.nombre}"/></option>
            </c:forEach>
        </select>
        <c:if test="${modo == 'editar'}">
            <label class="admin-check"><input type="checkbox" name="activo" value="true" <c:if test="${juego.activo}">checked</c:if>> Activo</label>
        </c:if>
        <div class="admin-acciones">
            <button class="admin-boton" type="submit">Guardar</button>
            <a class="admin-boton secundario" href="<c:url value='/admin/inventario'/>">Cancelar</a>
        </div>
    </form>
</main>
<script>
(() => {
    const opciones = Array.from(
        document.querySelectorAll('.admin-plataforma-opcion input')
    );
    const ayuda = document.getElementById('ayudaPlataformas');
    const limite = 50;

    opciones.forEach(opcion => {
        opcion.addEventListener('change', () => {
            const seleccionadas = opciones.filter(item => item.checked);
            const longitud = seleccionadas
                .map(item => item.value)
                .join(' / ')
                .length;

            if (longitud > limite) {
                opcion.checked = false;
                ayuda.textContent = 'La seleccion supera el limite de 50 caracteres.';
                ayuda.classList.add('error');
                return;
            }

            ayuda.textContent = 'Selecciona una o varias opciones. Limite de 50 caracteres.';
            ayuda.classList.remove('error');
        });
    });
})();
</script>
</body>
</html>
