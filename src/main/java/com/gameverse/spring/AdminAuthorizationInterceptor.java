package com.gameverse.spring;

import com.gameverse.model.dto.Usuario;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.springframework.web.servlet.HandlerInterceptor;
import java.security.SecureRandom;
import java.util.Base64;

public class AdminAuthorizationInterceptor implements HandlerInterceptor {

    private static final String CSRF_ATTRIBUTE = "adminCsrfToken";
    private static final SecureRandom RANDOM = new SecureRandom();

    @Override
    public boolean preHandle(
            HttpServletRequest request,
            HttpServletResponse response,
            Object handler
    ) throws Exception {
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        Object usuarioSession = session.getAttribute("usuario");
        if (!(usuarioSession instanceof Usuario usuario)
                || !"ADMIN".equalsIgnoreCase(usuario.getRol())) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Se requiere el rol ADMIN."
            );
            return false;
        }

        String method = request.getMethod();
        if ("GET".equalsIgnoreCase(method)
                || "HEAD".equalsIgnoreCase(method)
                || "OPTIONS".equalsIgnoreCase(method)) {
            String token = (String) session.getAttribute(CSRF_ATTRIBUTE);
            if (token == null) {
                byte[] bytes = new byte[32];
                RANDOM.nextBytes(bytes);
                token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
                session.setAttribute(CSRF_ATTRIBUTE, token);
            }
            request.setAttribute("csrfToken", token);
            return true;
        }

        String tokenEsperado = (String) session.getAttribute(CSRF_ATTRIBUTE);
        String tokenRecibido = request.getParameter("_csrf");
        if (tokenEsperado == null
                || tokenRecibido == null
                || !tokenEsperado.equals(tokenRecibido)) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "La solicitud no contiene un token CSRF válido."
            );
            return false;
        }
        return true;
    }
}
