package com.gameverse.spring;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AdminVideojuegoService {

    private final AdminVideojuegoRepository repository;

    public AdminVideojuegoService(AdminVideojuegoRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public List<AdminVideojuego> listar() {
        return repository.listar();
    }

    @Transactional(readOnly = true)
    public Optional<AdminVideojuego> buscarPorId(int id) {
        validarId(id);
        return repository.buscarPorId(id);
    }

    @Transactional
    public void guardar(AdminVideojuego juego) {
        validarJuego(juego);
        if (juego.getId() > 0) {
            if (!repository.actualizar(juego)) {
                throw new IllegalArgumentException("El videojuego no existe.");
            }
        } else {
            repository.crear(juego);
        }
    }

    @Transactional
    public void ajustarStock(int id, int stock) {
        validarId(id);
        if (stock < 0) {
            throw new IllegalArgumentException("El stock no puede ser negativo.");
        }
        if (!repository.ajustarStock(id, stock)) {
            throw new IllegalArgumentException("El videojuego no existe.");
        }
    }

    @Transactional
    public void desactivar(int id) {
        validarId(id);
        if (!repository.desactivar(id)) {
            throw new IllegalArgumentException("El videojuego no existe.");
        }
    }

    private void validarId(int id) {
        if (id <= 0) {
            throw new IllegalArgumentException("El identificador no es válido.");
        }
    }

    private void validarJuego(AdminVideojuego juego) {
        if (juego == null) {
            throw new IllegalArgumentException("Debes proporcionar los datos del videojuego.");
        }
        String titulo = juego.getTitulo() == null ? "" : juego.getTitulo().trim();
        String descripcion = juego.getDescripcion() == null ? "" : juego.getDescripcion().trim();
        if (titulo.length() < 2 || titulo.length() > 100) {
            throw new IllegalArgumentException("El título debe tener entre 2 y 100 caracteres.");
        }
        if (descripcion.length() < 10 || descripcion.length() > 500) {
            throw new IllegalArgumentException("La descripción debe tener entre 10 y 500 caracteres.");
        }
        if (juego.getPrecio() == null
                || juego.getPrecio().compareTo(BigDecimal.ZERO) <= 0
                || juego.getPrecio().scale() > 2) {
            throw new IllegalArgumentException("El precio debe ser mayor que cero y tener máximo dos decimales.");
        }
        if (juego.getStock() < 0) {
            throw new IllegalArgumentException("El stock no puede ser negativo.");
        }
        if (juego.getPlataforma() != null
                && juego.getPlataforma().length() > 50) {
            throw new IllegalArgumentException(
                    "La seleccion de plataformas no puede superar 50 caracteres."
            );
        }
        if (juego.getIdCategoria() <= 0) {
            throw new IllegalArgumentException("Debes seleccionar una categoría.");
        }
        String imagenUrl = juego.getImagenUrl();
        if (imagenUrl != null && !imagenUrl.isBlank()
                && !(imagenUrl.startsWith("http://") || imagenUrl.startsWith("https://"))) {
            throw new IllegalArgumentException("La portada debe usar una URL HTTP o HTTPS.");
        }
        juego.setTitulo(titulo);
        juego.setDescripcion(descripcion);
    }
}
