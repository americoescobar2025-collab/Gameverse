package com.gameverse.spring;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertNull;

class AdminVentaServiceTest {

    @Test
    void registrarVentaGuardaTotalYDescuentaStock() {
        FakeVentaRepository repository = new FakeVentaRepository(8, "Hades", "24.99", 5);
        AdminVentaService service = new AdminVentaService(repository);

        service.registrarVenta(8, 2);

        assertEquals(new BigDecimal("49.98"), repository.total);
        assertEquals(8, repository.idVideojuego);
        assertEquals(2, repository.cantidad);
        assertEquals(new BigDecimal("24.99"), repository.precioUnitario);
        assertEquals(42L, repository.idVentaEnDetalle);
    }

    @Test
    void registrarVentaRechazaCantidadSuperiorAlStock() {
        FakeVentaRepository repository = new FakeVentaRepository(8, "Hades", "24.99", 1);
        AdminVentaService service = new AdminVentaService(repository);

        assertThrows(IllegalArgumentException.class,
                () -> service.registrarVenta(8, 2));
        assertNull(repository.total);
    }

    private static final class FakeVentaRepository extends AdminVentaRepository {

        private final AdminVideojuego juego;
        private BigDecimal total;
        private int idVideojuego;
        private int cantidad;
        private BigDecimal precioUnitario;
        private long idVentaEnDetalle;

        private FakeVentaRepository(int id, String titulo, String precio, int stock) {
            super(null);
            juego = new AdminVideojuego();
            juego.setId(id);
            juego.setTitulo(titulo);
            juego.setPrecio(new BigDecimal(precio));
            juego.setStock(stock);
        }

        @Override
        public Optional<AdminVideojuego> buscarProductoParaVenta(int id) {
            return juego.getId() == id ? Optional.of(juego) : Optional.empty();
        }

        @Override
        public long crearVenta(BigDecimal total) {
            this.total = total;
            return 42L;
        }

        @Override
        public boolean descontarStock(int idVideojuego, int cantidad) {
            this.idVideojuego = idVideojuego;
            this.cantidad = cantidad;
            return true;
        }

        @Override
        public void agregarDetalle(
                long idVenta,
                int idVideojuego,
                int cantidad,
                BigDecimal precioUnitario
        ) {
            this.idVentaEnDetalle = idVenta;
            this.idVideojuego = idVideojuego;
            this.cantidad = cantidad;
            this.precioUnitario = precioUnitario;
        }
    }
}
