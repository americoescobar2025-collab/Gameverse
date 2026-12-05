package com.gameverse.spring;

import com.gameverse.model.dto.Usuario;
import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/admin/usuarios")
public class AdminUsuarioController {

    private final AdminUsuarioService service;

    public AdminUsuarioController(AdminUsuarioService service) {
        this.service = service;
    }

    @PostMapping("/{id}")
    public String actualizar(
            @PathVariable int id,
            @RequestParam String rol,
            @RequestParam boolean activo,
            @RequestParam(required = false, defaultValue = "") String q,
            HttpSession session,
            RedirectAttributes redirect
    ) {
        Usuario administrador = (Usuario) session.getAttribute("usuario");
        try {
            service.actualizarAcceso(id, administrador.getId(), rol, activo);
            redirect.addFlashAttribute("mensaje", "Acceso del usuario actualizado.");
        } catch (IllegalArgumentException | IllegalStateException exception) {
            redirect.addFlashAttribute("error", exception.getMessage());
        }
        return "redirect:/admin/usuarios" + construirQuery(q);
    }

    private String construirQuery(String busqueda) {
        if (busqueda == null || busqueda.isBlank()) {
            return "";
        }
        return "?q=" + java.net.URLEncoder.encode(
                busqueda.trim(),
                java.nio.charset.StandardCharsets.UTF_8
        );
    }
}
