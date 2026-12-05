package com.gameverse.spring;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.math.BigDecimal;

@Controller
@RequestMapping("/admin")
public class AdminInventarioController {

    private final AdminVideojuegoService videojuegoService;
    private final CategoriaSpringService categoriaService;

    public AdminInventarioController(
            AdminVideojuegoService videojuegoService,
            CategoriaSpringService categoriaService
    ) {
        this.videojuegoService = videojuegoService;
        this.categoriaService = categoriaService;
    }

    @GetMapping("/inventario")
    public String listar(Model model) {
        model.addAttribute("videojuegos", videojuegoService.listar());
        return "admin/inventario/lista";
    }

    @GetMapping("/videojuegos/nuevo")
    public String nuevo(Model model) {
        model.addAttribute("juego", new AdminVideojuego());
        model.addAttribute("categorias", categoriaService.listarCategoriasCompletas());
        model.addAttribute("modo", "crear");
        return "admin/inventario/formulario";
    }

    @GetMapping("/videojuegos/{id}/editar")
    public String editar(@PathVariable int id, Model model, RedirectAttributes redirect) {
        var juego = videojuegoService.buscarPorId(id);
        if (juego.isEmpty()) {
            redirect.addFlashAttribute("error", "El videojuego no existe.");
            return "redirect:/admin/inventario";
        }
        model.addAttribute("juego", juego.get());
        model.addAttribute("categorias", categoriaService.listarCategoriasCompletas());
        model.addAttribute("modo", "editar");
        return "admin/inventario/formulario";
    }

    @PostMapping("/videojuegos")
    public String crear(
            @RequestParam String titulo,
            @RequestParam String descripcion,
            @RequestParam BigDecimal precio,
            @RequestParam int stock,
            @RequestParam(required = false) String plataforma,
            @RequestParam(required = false) String desarrollador,
            @RequestParam(required = false) String fechaLanzamiento,
            @RequestParam(required = false) String imagenUrl,
            @RequestParam int idCategoria,
            RedirectAttributes redirect
    ) {
        try {
            AdminVideojuego juego = crearModelo(
                    0, titulo, descripcion, precio, stock, plataforma,
                    desarrollador, fechaLanzamiento, imagenUrl, idCategoria
            );
            videojuegoService.guardar(juego);
            redirect.addFlashAttribute("mensaje", "Videojuego creado correctamente.");
        } catch (RuntimeException exception) {
            redirect.addFlashAttribute("error", exception.getMessage());
            return "redirect:/admin/videojuegos/nuevo";
        }
        return "redirect:/admin/inventario";
    }

    @PostMapping("/videojuegos/{id}")
    public String actualizar(
            @PathVariable int id,
            @RequestParam String titulo,
            @RequestParam String descripcion,
            @RequestParam BigDecimal precio,
            @RequestParam int stock,
            @RequestParam(required = false) String plataforma,
            @RequestParam(required = false) String desarrollador,
            @RequestParam(required = false) String fechaLanzamiento,
            @RequestParam(required = false) String imagenUrl,
            @RequestParam int idCategoria,
            @RequestParam(defaultValue = "false") boolean activo,
            RedirectAttributes redirect
    ) {
        try {
            AdminVideojuego juego = crearModelo(
                    id, titulo, descripcion, precio, stock, plataforma,
                    desarrollador, fechaLanzamiento, imagenUrl, idCategoria
            );
            juego.setActivo(activo);
            videojuegoService.guardar(juego);
            redirect.addFlashAttribute("mensaje", "Videojuego actualizado correctamente.");
        } catch (RuntimeException exception) {
            redirect.addFlashAttribute("error", exception.getMessage());
            return "redirect:/admin/videojuegos/" + id + "/editar";
        }
        return "redirect:/admin/inventario";
    }

    @PostMapping("/videojuegos/{id}/stock")
    public String ajustarStock(
            @PathVariable int id,
            @RequestParam int stock,
            RedirectAttributes redirect
    ) {
        try {
            videojuegoService.ajustarStock(id, stock);
            redirect.addFlashAttribute("mensaje", "Stock actualizado correctamente.");
        } catch (RuntimeException exception) {
            redirect.addFlashAttribute("error", exception.getMessage());
        }
        return "redirect:/admin/inventario";
    }

    @PostMapping("/videojuegos/{id}/desactivar")
    public String desactivar(@PathVariable int id, RedirectAttributes redirect) {
        try {
            videojuegoService.desactivar(id);
            redirect.addFlashAttribute("mensaje", "Videojuego desactivado.");
        } catch (RuntimeException exception) {
            redirect.addFlashAttribute("error", exception.getMessage());
        }
        return "redirect:/admin/inventario";
    }

    private AdminVideojuego crearModelo(
            int id,
            String titulo,
            String descripcion,
            BigDecimal precio,
            int stock,
            String plataforma,
            String desarrollador,
            String fechaLanzamiento,
            String imagenUrl,
            int idCategoria
    ) {
        AdminVideojuego juego = new AdminVideojuego();
        juego.setId(id);
        juego.setTitulo(titulo);
        juego.setDescripcion(descripcion);
        juego.setPrecio(precio);
        juego.setStock(stock);
        juego.setPlataforma(plataforma);
        juego.setDesarrollador(desarrollador);
        juego.setFechaLanzamiento(fechaLanzamiento);
        juego.setImagenUrl(imagenUrl);
        juego.setActivo(true);
        juego.setIdCategoria(idCategoria);
        return juego;
    }
}
