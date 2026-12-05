package com.gameverse.service;

import com.gameverse.model.Promocion;
import com.gameverse.model.dao.PromocionDAO;
import jakarta.enterprise.context.ApplicationScoped;
import jakarta.inject.Inject;

import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

@ApplicationScoped
public class PromocionService {

    @Inject
    private PromocionDAO promocionDAO;

    public void registrarPromocion(Promocion promocion)
            throws SQLException {

        if (promocion == null) {
            throw new IllegalArgumentException(
                    "La promoción no puede estar vacía.");
        }

        if (promocion.getIdVideojuego() <= 0) {
            throw new IllegalArgumentException(
                    "Selecciona un videojuego válido.");
        }

        if (promocion.getPrecioPromocional() == null
                || promocion.getPrecioPromocional().signum() <= 0) {
            throw new IllegalArgumentException(
                    "El precio promocional debe ser mayor que cero.");
        }

        if (promocion.getFechaInicio() == null
                || promocion.getFechaFin() == null
                || !promocion.getFechaFin().isAfter(
                promocion.getFechaInicio())) {
            throw new IllegalArgumentException(
                    "Las fechas de la promoción no son válidas.");
        }

        promocionDAO.registrar(promocion);
    }

    public Optional<Promocion> obtenerPromocionVigente(
            int idVideojuego) throws SQLException {

        if (idVideojuego <= 0) {
            return Optional.empty();
        }

        return promocionDAO.buscarVigentePorVideojuego(idVideojuego);
    }

    public List<Promocion> listarPromociones() throws SQLException {
        return promocionDAO.listarTodas();
    }
}