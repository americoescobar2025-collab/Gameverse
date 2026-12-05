package com.gameverse.spring;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;

@Controller
@RequestMapping("/admin")
public class AdminController {

    private final AdminVideojuegoService videojuegoService;
    private final CategoriaSpringService categoriaService;

    public AdminController(
            AdminVideojuegoService videojuegoService,
            CategoriaSpringService categoriaService
    ) {
        this.videojuegoService = videojuegoService;
        this.categoriaService = categoriaService;
    }

    @GetMapping
    public String panel(Model model) {
        model.addAttribute("totalVideojuegos",
                videojuegoService.listar().size());
        model.addAttribute("totalCategorias",
                categoriaService.listarCategoriasCompletas().size());
        return "admin/index";
    }
}
