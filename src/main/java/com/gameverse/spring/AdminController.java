package com.gameverse.spring;

import com.gameverse.model.dto.Usuario;
import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.List;

@Controller
@RequestMapping("/admin")
public class AdminController {

    private final AdminVideojuegoService videojuegoService;
    private final CategoriaSpringService categoriaService;
    private final AdminVentaService ventaService;
    private final AdminUsuarioService usuarioService;

    public AdminController(
            AdminVideojuegoService videojuegoService,
            CategoriaSpringService categoriaService,
            AdminVentaService ventaService,
            AdminUsuarioService usuarioService
    ) {
        this.videojuegoService = videojuegoService;
        this.categoriaService = categoriaService;
        this.ventaService = ventaService;
        this.usuarioService = usuarioService;
    }

    @GetMapping
    public String panel(Model model) {
        List<AdminVideojuego> videojuegos = videojuegoService.listar();
        model.addAttribute("totalCategorias",
                categoriaService.listarCategoriasCompletas().size());
        model.addAttribute("juegosActivos",
                videojuegos.stream().filter(AdminVideojuego::isActivo).count());
        model.addAttribute("stockBajo",
                videojuegos.stream()
                        .filter(AdminVideojuego::isActivo)
                        .filter(juego -> juego.getStock() <= 5)
                        .count());
        model.addAttribute("videojuegosDisponibles",
                videojuegos.stream()
                        .filter(AdminVideojuego::isActivo)
                        .filter(juego -> juego.getStock() > 0)
                        .toList());
        model.addAttribute("resumenVentas", ventaService.obtenerResumenMes());
        model.addAttribute("juegosMasVendidos",
                ventaService.listarMasVendidosDelMes());
        model.addAttribute("ventasRecientes", ventaService.listarVentasRecientes());
        return "admin/index";
    }

    @GetMapping("/usuarios")
    public String listarUsuarios(
            @RequestParam(required = false, defaultValue = "") String q,
            HttpSession session,
            Model model
    ) {
        Usuario administrador = (Usuario) session.getAttribute("usuario");
        String criterio = q == null ? "" : q.trim();
        model.addAttribute("usuarios", usuarioService.listar(criterio));
        model.addAttribute("busqueda", criterio);
        model.addAttribute("usuarioActualId", administrador.getId());
        return "admin/usuarios/lista";
    }

    @PostMapping("/ventas")
    public String registrarVenta(
            @RequestParam("idVideojuego") List<Integer> idsVideojuego,
            @RequestParam("cantidad") List<Integer> cantidades,
            RedirectAttributes redirect
    ) {
        try {
            ventaService.registrarVenta(idsVideojuego, cantidades);
            redirect.addFlashAttribute("mensaje", "Venta registrada y stock actualizado.");
        } catch (IllegalArgumentException | IllegalStateException exception) {
            redirect.addFlashAttribute("error", exception.getMessage());
        }
        return "redirect:/admin";
    }
}
