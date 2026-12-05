package com.gameverse.spring;

import java.math.BigDecimal;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.Map;

@Service
@Transactional(readOnly = true)
public class PromocionLanzamientoService {

    private final PromocionLanzamientoRepository repository;

    // Inyeccion de dependencias mediante constructor.
    public PromocionLanzamientoService(
            PromocionLanzamientoRepository repository) {
        this.repository = repository;
    }

    public List<Map<String, Object>> listarDestacados() {
        return repository.listarDestacados();
    }

    public List<Map<String, Object>> listarOfertas() {
        return repository.listarOfertas();
    }

    public Map<Integer, BigDecimal> listarPreciosOferta() {
        return repository.listarPreciosOferta();
    }

    @Transactional
    public void guardarOferta(int idVideojuego, BigDecimal precioOferta) {
        if (idVideojuego <= 0) {
            throw new IllegalArgumentException("El videojuego no existe.");
        }
        if (precioOferta == null
                || precioOferta.signum() <= 0
                || precioOferta.scale() > 2) {
            throw new IllegalArgumentException(
                    "El precio de oferta debe ser mayor que cero y tener maximo dos decimales."
            );
        }

        BigDecimal precioOriginal = repository
                .buscarPrecioVideojuegoActivo(idVideojuego)
                .orElseThrow(() -> new IllegalArgumentException(
                        "El videojuego no existe o esta inactivo."
                ));
        if (precioOferta.compareTo(precioOriginal) >= 0) {
            throw new IllegalArgumentException(
                    "El precio de oferta debe ser menor que el precio original."
            );
        }

        repository.guardarOferta(idVideojuego, precioOferta);
    }

    @Transactional
    public void desactivarOferta(int idVideojuego) {
        if (idVideojuego <= 0 || !repository.desactivarOferta(idVideojuego)) {
            throw new IllegalArgumentException("La oferta no existe o ya fue retirada.");
        }
    }

    public List<Map<String, Object>> listarLanzamientos() {
        return repository.listarLanzamientos();
    }
}