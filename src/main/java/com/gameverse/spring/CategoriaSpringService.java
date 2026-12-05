package com.gameverse.spring;

import java.util.List;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.gameverse.model.dto.Categoria;
import java.util.Optional;

@Service
public class CategoriaSpringService {

    private final CategoriaSpringRepository repository;

    // FASE 4: Inyeccion del repositorio mediante Spring.
    public CategoriaSpringService(CategoriaSpringRepository repository) {
        this.repository = repository;
    }

    // Consulta de categorias mediante una transaccion de lectura.
    @Transactional(readOnly = true)
    public List<String> listarCategorias() {
        return repository.listarCategorias();
    }

    @Transactional(readOnly = true)
    public List<Categoria> listarCategoriasCompletas() {
        return repository.listarCategoriasCompletas();
    }

    @Transactional(readOnly = true)
    public Optional<Categoria> buscarPorId(int id) {
        validarId(id);
        return repository.buscarPorId(id);
    }

    @Transactional
    public void guardar(Categoria categoria) {
        validarCategoria(categoria);

        Integer idExcluir = categoria.getId() > 0 ? categoria.getId() : null;
        if (repository.existeNombre(categoria.getNombre(), idExcluir)) {
            throw new IllegalArgumentException("Ya existe una categoría con ese nombre.");
        }

        if (categoria.getId() > 0) {
            repository.actualizar(categoria);
        } else {
            repository.crear(categoria);
        }
    }

    @Transactional
    public void eliminar(int id) {
        validarId(id);
        if (repository.contarVideojuegos(id) > 0) {
            throw new IllegalStateException(
                    "No se puede eliminar una categoría asociada a videojuegos."
            );
        }
        if (!repository.eliminar(id)) {
            throw new IllegalArgumentException("La categoría no existe.");
        }
    }

    private void validarId(int id) {
        if (id <= 0) {
            throw new IllegalArgumentException("El identificador de categoría no es válido.");
        }
    }

    private void validarCategoria(Categoria categoria) {
        if (categoria == null) {
            throw new IllegalArgumentException("Debes proporcionar los datos de la categoría.");
        }
        String nombre = categoria.getNombre() == null ? "" : categoria.getNombre().trim();
        String descripcion = categoria.getDescripcion() == null ? "" : categoria.getDescripcion().trim();
        if (nombre.length() < 2 || nombre.length() > 100) {
            throw new IllegalArgumentException("El nombre debe tener entre 2 y 100 caracteres.");
        }
        if (descripcion.length() > 255) {
            throw new IllegalArgumentException("La descripción no puede superar 255 caracteres.");
        }
        categoria.setNombre(nombre);
        categoria.setDescripcion(descripcion.isBlank() ? null : descripcion);
    }
}
