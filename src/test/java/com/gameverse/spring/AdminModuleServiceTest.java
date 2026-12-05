package com.gameverse.spring;

import com.gameverse.model.dto.Categoria;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertThrows;

class AdminModuleServiceTest {

    @Test
    void categoriaRechazaNombreCorto() {
        CategoriaSpringRepository repository =
                new CategoriaSpringRepository(null) {
                    @Override
                    public boolean existeNombre(String nombre, Integer idExcluir) {
                        return false;
                    }
                };
        CategoriaSpringService service = new CategoriaSpringService(repository);
        Categoria categoria = new Categoria();
        categoria.setNombre("A");

        assertThrows(IllegalArgumentException.class,
                () -> service.guardar(categoria));
    }

    @Test
    void categoriaImpideNombreDuplicado() {
        CategoriaSpringRepository repository =
                new CategoriaSpringRepository(null) {
                    @Override
                    public boolean existeNombre(String nombre, Integer idExcluir) {
                        return true;
                    }
                };
        CategoriaSpringService service = new CategoriaSpringService(repository);
        Categoria categoria = new Categoria();
        categoria.setNombre("Acción");

        assertThrows(IllegalArgumentException.class,
                () -> service.guardar(categoria));
    }

    @Test
    void categoriaImpideEliminarConVideojuegos() {
        CategoriaSpringRepository repository =
                new CategoriaSpringRepository(null) {
                    @Override
                    public int contarVideojuegos(int idCategoria) {
                        return 3;
                    }
                };
        CategoriaSpringService service = new CategoriaSpringService(repository);

        assertThrows(IllegalStateException.class,
                () -> service.eliminar(1));
    }

    @Test
    void videojuegoRechazaStockNegativo() {
        AdminVideojuegoRepository repository =
                new AdminVideojuegoRepository(null);
        AdminVideojuegoService service =
                new AdminVideojuegoService(repository);

        assertThrows(IllegalArgumentException.class,
                () -> service.ajustarStock(1, -1));
    }

    @Test
    void videojuegoValidaDatosAntesDePersistir() {
        AdminVideojuegoRepository repository =
                new AdminVideojuegoRepository(null) {
                    @Override
                    public int crear(AdminVideojuego juego) {
                        throw new AssertionError("No debe persistir datos inválidos.");
                    }
                };
        AdminVideojuegoService service =
                new AdminVideojuegoService(repository);
        AdminVideojuego juego = new AdminVideojuego();
        juego.setTitulo("X");
        juego.setDescripcion("Descripción corta");
        juego.setPrecio(BigDecimal.ONE);
        juego.setStock(1);
        juego.setIdCategoria(1);

        assertThrows(IllegalArgumentException.class,
                () -> service.guardar(juego));
    }

    @Test
    void videojuegoRechazaPlataformasQueSuperanElLimiteDeBaseDeDatos() {
        AdminVideojuegoRepository repository =
                new AdminVideojuegoRepository(null) {
                    @Override
                    public int crear(AdminVideojuego juego) {
                        throw new AssertionError("No debe persistir datos invalidos.");
                    }
                };
        AdminVideojuegoService service =
                new AdminVideojuegoService(repository);
        AdminVideojuego juego = new AdminVideojuego();
        juego.setTitulo("Videojuego");
        juego.setDescripcion("Descripcion suficientemente larga");
        juego.setPrecio(BigDecimal.ONE);
        juego.setStock(1);
        juego.setPlataforma("P".repeat(51));
        juego.setIdCategoria(1);

        assertThrows(IllegalArgumentException.class,
                () -> service.guardar(juego));
    }
}
