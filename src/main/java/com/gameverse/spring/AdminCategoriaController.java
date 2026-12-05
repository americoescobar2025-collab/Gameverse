package com.gameverse.spring;

import com.gameverse.model.dto.Categoria;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/admin/categorias")
public class AdminCategoriaController {

    private final CategoriaSpringService service;

    public AdminCategoriaController(CategoriaSpringService service) {
        this.service = service;
    }

    @GetMapping
    public String listar(Model model) {
        model.addAttribute("categorias", service.listarCategoriasCompletas());
        return "admin/categorias/lista";
    }

    @GetMapping("/nueva")
    public String nueva(Model model) {
        model.addAttribute("categoria", new Categoria());
        model.addAttribute("modo", "crear");
        return "admin/categorias/formulario";
    }

    @GetMapping("/{id}/editar")
    public String editar(@PathVariable int id, Model model, RedirectAttributes redirect) {
        var categoria = service.buscarPorId(id);
        if (categoria.isEmpty()) {
            redirect.addFlashAttribute("error", "La categoría no existe.");
            return "redirect:/admin/categorias";
        }
        model.addAttribute("categoria", categoria.get());
        model.addAttribute("modo", "editar");
        return "admin/categorias/formulario";
    }

    @PostMapping
    public String crear(
            @RequestParam String nombre,
            @RequestParam(required = false) String descripcion,
            RedirectAttributes redirect
    ) {
        try {
            Categoria categoria = new Categoria();
            categoria.setNombre(nombre);
            categoria.setDescripcion(descripcion);
            service.guardar(categoria);
            redirect.addFlashAttribute("mensaje", "Categoría creada correctamente.");
        } catch (RuntimeException exception) {
            redirect.addFlashAttribute("error", exception.getMessage());
            return "redirect:/admin/categorias/nueva";
        }
        return "redirect:/admin/categorias";
    }

    @PostMapping("/{id}/editar")
    public String actualizar(
            @PathVariable int id,
            @RequestParam String nombre,
            @RequestParam(required = false) String descripcion,
            RedirectAttributes redirect
    ) {
        try {
            Categoria categoria = new Categoria();
            categoria.setId(id);
            categoria.setNombre(nombre);
            categoria.setDescripcion(descripcion);
            service.guardar(categoria);
            redirect.addFlashAttribute("mensaje", "Categoría actualizada correctamente.");
        } catch (RuntimeException exception) {
            redirect.addFlashAttribute("error", exception.getMessage());
            return "redirect:/admin/categorias/" + id + "/editar";
        }
        return "redirect:/admin/categorias";
    }

    @PostMapping("/{id}/eliminar")
    public String eliminar(@PathVariable int id, RedirectAttributes redirect) {
        try {
            service.eliminar(id);
            redirect.addFlashAttribute("mensaje", "Categoría eliminada correctamente.");
        } catch (RuntimeException exception) {
            redirect.addFlashAttribute("error", exception.getMessage());
        }
        return "redirect:/admin/categorias";
    }
}
