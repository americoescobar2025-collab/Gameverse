package com.gameverse.filter;

import java.io.IOException;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import com.gameverse.model.dto.Usuario;

@WebFilter(urlPatterns = {
    "/inventario.xhtml",
    "/inventario-prueba.xhtml",
    "/cliente-api.jsp",
    "/videojuegos",
    "/catalogo",
    "/admin",
    "/admin/*",
    "/api/videojuegos",
    "/api/videojuegos/*"
})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(
            ServletRequest request,
            ServletResponse response,
            FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        HttpSession sesion = httpRequest.getSession(false);
        Usuario usuario = sesion == null
                ? null
                : (sesion.getAttribute("usuario") instanceof Usuario u ? u : null);

        String ruta = httpRequest.getRequestURI();
        String metodo = httpRequest.getMethod();
        boolean rutaApi = ruta.contains("/api/videojuegos");
        boolean escritura = !"GET".equalsIgnoreCase(metodo)
                && !"HEAD".equalsIgnoreCase(metodo)
                && !"OPTIONS".equalsIgnoreCase(metodo);
        boolean rutaAdministrativa = ruta.contains("/admin")
                || ruta.endsWith("/inventario.xhtml")
                || ruta.endsWith("/inventario-prueba.xhtml")
                || ruta.endsWith("/cliente-api.jsp")
                || (rutaApi && escritura);

        if (rutaAdministrativa) {
            if (usuario == null) {
                if (rutaApi) {
                    httpResponse.sendError(
                            HttpServletResponse.SC_UNAUTHORIZED,
                            "Se requiere autenticación."
                    );
                } else {
                    httpResponse.sendRedirect(
                            httpRequest.getContextPath() + "/login"
                    );
                }
                return;
            }

            if (!"ADMIN".equalsIgnoreCase(usuario.getRol())) {
                httpResponse.sendError(
                        HttpServletResponse.SC_FORBIDDEN,
                        "Se requiere el rol ADMIN."
                );
                return;
            }

            if (rutaApi && escritura) {
                String esperado = sesion == null
                        ? null
                        : (String) sesion.getAttribute("adminCsrfToken");
                String recibido = httpRequest.getHeader("X-CSRF-TOKEN");
                if (recibido == null) {
                    recibido = httpRequest.getParameter("_csrf");
                }
                if (esperado == null || recibido == null || !esperado.equals(recibido)) {
                    httpResponse.sendError(
                            HttpServletResponse.SC_FORBIDDEN,
                            "La solicitud no contiene un token CSRF válido."
                    );
                    return;
                }
            }
        } else if (usuario == null) {
            httpResponse.sendRedirect(
                    httpRequest.getContextPath() + "/login"
            );
            return;
        }

        chain.doFilter(request, response);
    }
}