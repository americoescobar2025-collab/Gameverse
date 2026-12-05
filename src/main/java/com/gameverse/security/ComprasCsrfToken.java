package com.gameverse.security;

import jakarta.servlet.http.HttpSession;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

public final class ComprasCsrfToken {

    private static final String ATRIBUTO = "comprasCsrfToken";
    private static final SecureRandom RANDOM = new SecureRandom();

    private ComprasCsrfToken() {
    }

    public static String obtener(HttpSession sesion) {
        Object existente = sesion.getAttribute(ATRIBUTO);

        if (existente instanceof String token) {
            return token;
        }

        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        String token = Base64.getUrlEncoder()
                .withoutPadding()
                .encodeToString(bytes);
        sesion.setAttribute(ATRIBUTO, token);
        return token;
    }

    public static boolean validar(HttpSession sesion, String recibido) {
        Object esperado = sesion.getAttribute(ATRIBUTO);

        if (!(esperado instanceof String token)
                || recibido == null
                || recibido.isBlank()) {
            return false;
        }

        return MessageDigest.isEqual(
                token.getBytes(StandardCharsets.UTF_8),
                recibido.getBytes(StandardCharsets.UTF_8)
        );
    }
}
