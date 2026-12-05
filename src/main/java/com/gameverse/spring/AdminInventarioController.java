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
import java.text.Normalizer;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

@Controller
@RequestMapping("/admin")
public class AdminInventarioController {

    private static final List<String> PLATAFORMAS = List.of(
            "PC",
            "PS4",
            "PS5",
            "Xbox",
            "Xbox One",
            "Xbox Series X",
            "Nintendo Switch",
            "Nintendo Switch 2"
    );

    private final AdminVideojuegoService videojuegoService;
    private final CategoriaSpringService categoriaService;
    private final PromocionLanzamientoService promocionService;

    public AdminInventarioController(
            AdminVideojuegoService videojuegoService,
            CategoriaSpringService categoriaService,
            PromocionLanzamientoService promocionService
    ) {
        this.videojuegoService = videojuegoService;
        this.categoriaService = categoriaService;
        this.promocionService = promocionService;
    }

    @GetMapping("/inventario")
    public String listar(
            @RequestParam(required = false, defaultValue = "") String q,
            @RequestParam(defaultValue = "false") boolean stockBajo,
            Model model
    ) {
        List<AdminVideojuego> todos = videojuegoService.listar();
        String busqueda = q == null ? "" : q.trim();
        String criterio = normalizar(busqueda);
        List<AdminVideojuego> videojuegos = todos.stream()
                .filter(juego -> !stockBajo
                        || (juego.isActivo() && juego.getStock() <= 5))
                .filter(juego -> criterio.isEmpty()
                        || coincideConBusqueda(juego, criterio))
                .toList();

        model.addAttribute("videojuegos", videojuegos);
        model.addAttribute(
                "ofertasPorVideojuego",
                promocionService.listarPreciosOferta()
        );
        model.addAttribute("busqueda", busqueda);
        model.addAttribute("soloStockBajo", stockBajo);
        model.addAttribute("totalVideojuegos", todos.size());
        model.addAttribute("juegosActivos",
                todos.stream().filter(AdminVideojuego::isActivo).count());
        model.addAttribute("juegosStockBajo",
                todos.stream()
                        .filter(AdminVideojuego::isActivo)
                        .filter(juego -> juego.getStock() <= 5)
                        .count());
        model.addAttribute("resultadosInventario", videojuegos.size());
        return "admin/inventario/lista";
    }

    private boolean coincideConBusqueda(AdminVideojuego juego, String criterio) {
        return normalizar(juego.getTitulo()).contains(criterio)
                || normalizar(juego.getCategoria()).contains(criterio)
                || normalizar(juego.getPlataforma()).contains(criterio)
                || normalizar(juego.getDesarrollador()).contains(criterio)
                || String.valueOf(juego.getId()).contains(criterio);
    }

    private String normalizar(String texto) {
        return Normalizer.normalize(
                        texto == null ? "" : texto,
                        Normalizer.Form.NFD
                )
                .replaceAll("\\p{M}", "")
                .toLowerCase(Locale.ROOT);
    }

    @GetMapping("/videojuegos/nuevo")
    public String nuevo(Model model) {
        model.addAttribute("juego", new AdminVideojuego());
        model.addAttribute("categorias", categoriaService.listarCategoriasCompletas());
        agregarPlataformas(model, null);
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
        agregarPlataformas(model, juego.get().getPlataforma());
        model.addAttribute("modo", "editar");
        return "admin/inventario/formulario";
    }

    @PostMapping("/videojuegos")
    public String crear(
            @RequestParam String titulo,
            @RequestParam String descripcion,
            @RequestParam BigDecimal precio,
            @RequestParam int stock,
            @RequestParam(name = "plataforma", required = false)
            List<String> plataforma,
            @RequestParam(required = false) String desarrollador,
            @RequestParam(required = false) String fechaLanzamiento,
            @RequestParam(required = false) String imagenUrl,
            @RequestParam int idCategoria,
            RedirectAttributes redirect
    ) {
        try {
            AdminVideojuego juego = crearModelo(
                    0, titulo, descripcion, precio, stock,
                    combinarPlataformas(plataforma),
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
            @RequestParam(name = "plataforma", required = false)
            List<String> plataforma,
            @RequestParam(required = false) String desarrollador,
            @RequestParam(required = false) String fechaLanzamiento,
            @RequestParam(required = false) String imagenUrl,
            @RequestParam int idCategoria,
            @RequestParam(defaultValue = "false") boolean activo,
            RedirectAttributes redirect
    ) {
        try {
            AdminVideojuego juego = crearModelo(
                    id, titulo, descripcion, precio, stock,
                    combinarPlataformas(plataforma),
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

    private void agregarPlataformas(Model model, String plataformaActual) {
        List<String> seleccionadas = separarPlataformas(plataformaActual);
        Set<String> disponibles = new LinkedHashSet<>(PLATAFORMAS);
        disponibles.addAll(seleccionadas);
        model.addAttribute("plataformasDisponibles", new ArrayList<>(disponibles));
        model.addAttribute("plataformasSeleccionadas", seleccionadas);
    }

    private List<String> separarPlataformas(String plataforma) {
        if (plataforma == null || plataforma.isBlank()) {
            return List.of();
        }
        return List.of(plataforma.split("\\s*/\\s*")).stream()
                .map(String::trim)
                .filter(valor -> !valor.isEmpty())
                .distinct()
                .toList();
    }

    private String combinarPlataformas(List<String> plataformas) {
        if (plataformas == null || plataformas.isEmpty()) {
            return null;
        }
        List<String> seleccionadas = plataformas.stream()
                .filter(valor -> valor != null && !valor.isBlank())
                .map(String::trim)
                .distinct()
                .toList();
        return seleccionadas.isEmpty()
                ? null
                : String.join(" / ", seleccionadas);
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

    @PostMapping("/videojuegos/{id}/oferta")
    public String guardarOferta(
            @PathVariable int id,
            @RequestParam BigDecimal precioOferta,
            RedirectAttributes redirect
    ) {
        try {
            promocionService.guardarOferta(id, precioOferta);
            redirect.addFlashAttribute("mensaje", "Oferta guardada correctamente.");
        } catch (RuntimeException exception) {
            redirect.addFlashAttribute("error", exception.getMessage());
        }
        return "redirect:/admin/inventario";
    }

    @PostMapping("/videojuegos/{id}/oferta/desactivar")
    public String desactivarOferta(
            @PathVariable int id,
            RedirectAttributes redirect
    ) {
        try {
            promocionService.desactivarOferta(id);
            redirect.addFlashAttribute("mensaje", "Oferta retirada correctamente.");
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
