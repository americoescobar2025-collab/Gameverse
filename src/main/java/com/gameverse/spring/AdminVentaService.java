package com.gameverse.spring;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;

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
        registrarVenta(List.of(idVideojuego), List.of(cantidad));
    }

    @Transactional
    public void registrarVenta(
            List<Integer> idsVideojuego,
            List<Integer> cantidades
    ) {
        if (idsVideojuego == null
                || cantidades == null
                || idsVideojuego.isEmpty()
                || idsVideojuego.size() != cantidades.size()) {
            throw new IllegalArgumentException(
                    "Agrega al menos un juego a la venta."
            );
        }

        Set<Integer> idsUnicos = new HashSet<>();
        List<LineaVenta> lineas = new ArrayList<>();
        BigDecimal total = BigDecimal.ZERO;

        for (int indice = 0; indice < idsVideojuego.size(); indice++) {
            Integer idVideojuego = idsVideojuego.get(indice);
            Integer cantidad = cantidades.get(indice);

            if (idVideojuego == null || idVideojuego <= 0) {
                throw new IllegalArgumentException(
                        "Selecciona un juego valido."
                );
            }
            if (cantidad == null || cantidad <= 0) {
                throw new IllegalArgumentException(
                        "La cantidad debe ser mayor que cero."
                );
            }
            if (!idsUnicos.add(idVideojuego)) {
                throw new IllegalArgumentException(
                        "No agregues el mismo juego mas de una vez."
                );
            }

            Optional<AdminVideojuego> resultado =
                    repository.buscarProductoParaVenta(idVideojuego);
            AdminVideojuego juego = resultado.orElseThrow(
                    () -> new IllegalArgumentException(
                            "El juego no existe o esta inactivo."
                    )
            );
            if (cantidad > juego.getStock()) {
                throw new IllegalArgumentException(
                        "La cantidad supera el stock disponible."
                );
            }
            if (juego.getPrecio() == null
                    || juego.getPrecio().compareTo(BigDecimal.ZERO) <= 0) {
                throw new IllegalStateException(
                        "El juego no tiene un precio valido."
                );
            }

            lineas.add(new LineaVenta(idVideojuego, cantidad, juego));
            total = total.add(
                    juego.getPrecio().multiply(BigDecimal.valueOf(cantidad))
            );
        }

        total = total
                .setScale(2, RoundingMode.HALF_UP);
        long idVenta = repository.crearVenta(total);

        for (LineaVenta linea : lineas) {
            if (!repository.descontarStock(
                    linea.idVideojuego(),
                    linea.cantidad()
            )) {
                throw new IllegalStateException(
                        "No se pudo actualizar el stock; la venta fue cancelada."
                );
            }
            repository.agregarDetalle(
                    idVenta,
                    linea.idVideojuego(),
                    linea.cantidad(),
                    linea.juego().getPrecio()
            );
        }
    }

    private record LineaVenta(
            int idVideojuego,
            int cantidad,
            AdminVideojuego juego
    ) {
    }
}
