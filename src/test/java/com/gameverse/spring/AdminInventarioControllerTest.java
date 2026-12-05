package com.gameverse.spring;

import org.junit.jupiter.api.Test;
import org.springframework.ui.ExtendedModelMap;
import org.springframework.web.servlet.mvc.support.RedirectAttributesModelMap;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;

class AdminInventarioControllerTest {

    @Test
    void listarFiltraStockBajoActivoYBuscaSinDistinguirAcentos() {
        AdminVideojuego bajoActivo = juego(1, "Hades", "Acción", "PC", 3, true);
        AdminVideojuego bajoInactivo = juego(2, "Hades II", "Acción", "PC", 1, false);
        AdminVideojuego bajoOtro = juego(3, "Celeste", "Plataformas", "PC", 5, true);
        AdminVideojuego stockNormal = juego(4, "Stardew Valley", "Simulación", "PC", 12, true);
        FakeVideojuegoService service = new FakeVideojuegoService(
                List.of(bajoActivo, bajoInactivo, bajoOtro, stockNormal)
        );
        AdminInventarioController controller =
                new AdminInventarioController(service, null, new FakePromocionService());
        ExtendedModelMap model = new ExtendedModelMap();

        String vista = controller.listar("accion", true, model);

        assertEquals("admin/inventario/lista", vista);
        assertEquals(List.of(bajoActivo), model.get("videojuegos"));
        assertEquals(2L, model.get("juegosStockBajo"));
        assertEquals(1, model.get("resultadosInventario"));
        assertEquals(true, model.get("soloStockBajo"));
    }

    @Test
    void crearCombinaLasPlataformasSeleccionadas() {
        FakeVideojuegoService service = new FakeVideojuegoService(List.of());
        AdminInventarioController controller =
                new AdminInventarioController(service, null, new FakePromocionService());

        String resultado = controller.crear(
                "Hades",
                "Descripcion de prueba suficientemente larga",
                BigDecimal.TEN,
                4,
                List.of("PC", "PS5", "PC"),
                null,
                null,
                null,
                1,
                new RedirectAttributesModelMap()
        );

        assertEquals("redirect:/admin/inventario", resultado);
        assertEquals("PC / PS5", service.videojuegoGuardado.getPlataforma());
    }

    private static AdminVideojuego juego(
            int id,
            String titulo,
            String categoria,
            String plataforma,
            int stock,
            boolean activo
    ) {
        AdminVideojuego juego = new AdminVideojuego();
        juego.setId(id);
        juego.setTitulo(titulo);
        juego.setCategoria(categoria);
        juego.setPlataforma(plataforma);
        juego.setStock(stock);
        juego.setActivo(activo);
        return juego;
    }

    private static final class FakeVideojuegoService extends AdminVideojuegoService {

        private final List<AdminVideojuego> videojuegos;
        private AdminVideojuego videojuegoGuardado;

        private FakeVideojuegoService(List<AdminVideojuego> videojuegos) {
            super(null);
            this.videojuegos = videojuegos;
        }

        @Override
        public List<AdminVideojuego> listar() {
            return videojuegos;
        }

        @Override
        public void guardar(AdminVideojuego juego) {
            videojuegoGuardado = juego;
        }
    }

    private static final class FakePromocionService extends PromocionLanzamientoService {

        private FakePromocionService() {
            super(null);
        }

        @Override
        public java.util.Map<Integer, BigDecimal> listarPreciosOferta() {
            return java.util.Map.of();
        }
    }
}
