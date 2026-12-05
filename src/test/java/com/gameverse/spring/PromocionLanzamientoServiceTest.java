package com.gameverse.spring;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class PromocionLanzamientoServiceTest {

    @Test
    void guardaUnaOfertaMenorQueElPrecioDelCatalogo() {
        FakePromocionRepository repository = new FakePromocionRepository();
        PromocionLanzamientoService service =
                new PromocionLanzamientoService(repository);

        service.guardarOferta(7, new BigDecimal("19.99"));

        assertTrue(repository.ofertaGuardada);
        assertEquals(7, repository.idVideojuego);
        assertEquals(new BigDecimal("19.99"), repository.precioOferta);
    }

    @Test
    void rechazaUnaOfertaIgualAlPrecioOriginal() {
        FakePromocionRepository repository = new FakePromocionRepository();
        PromocionLanzamientoService service =
                new PromocionLanzamientoService(repository);

        assertThrows(IllegalArgumentException.class,
                () -> service.guardarOferta(7, new BigDecimal("24.99")));

        assertFalse(repository.ofertaGuardada);
    }

    @Test
    void rechazaOfertasConMasDeDosDecimales() {
        FakePromocionRepository repository = new FakePromocionRepository();
        PromocionLanzamientoService service =
                new PromocionLanzamientoService(repository);

        assertThrows(IllegalArgumentException.class,
                () -> service.guardarOferta(7, new BigDecimal("19.999")));

        assertFalse(repository.ofertaGuardada);
    }

    private static final class FakePromocionRepository
            extends PromocionLanzamientoRepository {

        private boolean ofertaGuardada;
        private int idVideojuego;
        private BigDecimal precioOferta;

        private FakePromocionRepository() {
            super(null);
        }

        @Override
        public Optional<BigDecimal> buscarPrecioVideojuegoActivo(int idVideojuego) {
            return Optional.of(new BigDecimal("24.99"));
        }

        @Override
        public void guardarOferta(int idVideojuego, BigDecimal precioOferta) {
            ofertaGuardada = true;
            this.idVideojuego = idVideojuego;
            this.precioOferta = precioOferta;
        }
    }
}
