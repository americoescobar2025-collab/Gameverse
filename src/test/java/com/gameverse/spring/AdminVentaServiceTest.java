package com.gameverse.spring;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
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

    @Test
    void registrarVentaGuardaVariasLineasEnUnaSolaVenta() {
        FakeVentaRepository repository = new FakeVentaRepository(
                new Producto(8, "Hades", "24.99", 5),
                new Producto(9, "Celeste", "10.00", 6)
        );
        AdminVentaService service = new AdminVentaService(repository);

        service.registrarVenta(List.of(8, 9), List.of(2, 3));

        assertEquals(new BigDecimal("79.98"), repository.total);
        assertEquals(List.of(8, 9), repository.idsDescontados);
        assertEquals(List.of(2, 3), repository.cantidadesDescontadas);
        assertEquals(List.of(
                new DetalleRegistrado(42L, 8, 2, new BigDecimal("24.99")),
                new DetalleRegistrado(42L, 9, 3, new BigDecimal("10.00"))
        ), repository.detalles);
    }

    @Test
    void registrarVentaRechazaJuegosDuplicados() {
        FakeVentaRepository repository = new FakeVentaRepository(
                new Producto(8, "Hades", "24.99", 5)
        );
        AdminVentaService service = new AdminVentaService(repository);

        assertThrows(IllegalArgumentException.class,
                () -> service.registrarVenta(List.of(8, 8), List.of(1, 1)));
        assertNull(repository.total);
    }

    private static final class FakeVentaRepository extends AdminVentaRepository {

        private final Map<Integer, AdminVideojuego> juegos = new HashMap<>();
        private final List<Integer> idsDescontados = new ArrayList<>();
        private final List<Integer> cantidadesDescontadas = new ArrayList<>();
        private final List<DetalleRegistrado> detalles = new ArrayList<>();
        private BigDecimal total;
        private int idVideojuego;
        private int cantidad;
        private BigDecimal precioUnitario;
        private long idVentaEnDetalle;

        private FakeVentaRepository(int id, String titulo, String precio, int stock) {
            this(new Producto(id, titulo, precio, stock));
        }

        private FakeVentaRepository(Producto... productos) {
            super(null);
            for (Producto producto : productos) {
                AdminVideojuego juego = new AdminVideojuego();
                juego.setId(producto.id());
                juego.setTitulo(producto.titulo());
                juego.setPrecio(new BigDecimal(producto.precio()));
                juego.setStock(producto.stock());
                juegos.put(juego.getId(), juego);
            }
        }

        @Override
        public Optional<AdminVideojuego> buscarProductoParaVenta(int id) {
            return Optional.ofNullable(juegos.get(id));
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
            idsDescontados.add(idVideojuego);
            cantidadesDescontadas.add(cantidad);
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
            detalles.add(new DetalleRegistrado(
                    idVenta, idVideojuego, cantidad, precioUnitario
            ));
        }
    }

    private record Producto(int id, String titulo, String precio, int stock) {
    }

    private record DetalleRegistrado(
            long idVenta,
            int idVideojuego,
            int cantidad,
            BigDecimal precioUnitario
    ) {
    }
}
