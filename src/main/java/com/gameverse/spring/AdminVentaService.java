package com.gameverse.spring;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AdminVentaService {

    private final AdminVentaRepository repository;

    public AdminVentaService(AdminVentaRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public AdminDashboardResumen obtenerResumenMes() {
        return repository.obtenerResumenMes();
    }

    @Transactional(readOnly = true)
    public List<AdminJuegoMasVendido> listarMasVendidosDelMes() {
        return repository.listarMasVendidosDelMes();
    }

    @Transactional(readOnly = true)
    public List<AdminVentaReciente> listarVentasRecientes() {
        return repository.listarVentasRecientes();
    }

    @Transactional
    public void registrarVenta(int idVideojuego, int cantidad) {
        if (idVideojuego <= 0) {
            throw new IllegalArgumentException("Selecciona un videojuego válido.");
        }
        if (cantidad <= 0) {
            throw new IllegalArgumentException("La cantidad debe ser mayor que cero.");
        }

        Optional<AdminVideojuego> resultado =
                repository.buscarProductoParaVenta(idVideojuego);
        AdminVideojuego juego = resultado.orElseThrow(
                () -> new IllegalArgumentException("El videojuego no existe o está inactivo.")
        );
        if (cantidad > juego.getStock()) {
            throw new IllegalArgumentException("La cantidad supera el stock disponible.");
        }
        if (juego.getPrecio() == null
                || juego.getPrecio().compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalStateException("El videojuego no tiene un precio válido.");
        }

        BigDecimal total = juego.getPrecio()
                .multiply(BigDecimal.valueOf(cantidad))
                .setScale(2, RoundingMode.HALF_UP);
        long idVenta = repository.crearVenta(total);
        if (!repository.descontarStock(idVideojuego, cantidad)) {
            throw new IllegalStateException(
                    "No se pudo descontar el stock; la venta fue cancelada."
            );
        }
        repository.agregarDetalle(idVenta, idVideojuego, cantidad, juego.getPrecio());
    }
}
