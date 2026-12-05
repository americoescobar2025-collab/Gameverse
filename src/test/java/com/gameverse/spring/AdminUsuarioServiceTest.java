package com.gameverse.spring;

import com.gameverse.model.dto.Usuario;
import org.junit.jupiter.api.Test;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class AdminUsuarioServiceTest {

    @Test
    void noPermiteDesactivarLaCuentaAdministradoraActual() {
        FakeAdminUsuarioRepository repository =
                new FakeAdminUsuarioRepository(usuario(1, "ADMIN", true), List.of(1, 2));
        AdminUsuarioService service = new AdminUsuarioService(repository);

        assertThrows(IllegalArgumentException.class,
                () -> service.actualizarAcceso(1, 1, "ADMIN", false));
        assertEquals(0, repository.actualizaciones);
    }

    @Test
    void rechazaUnaSesionDeAdministradorDesactivadaEnBaseDeDatos() {
        FakeAdminUsuarioRepository repository =
                new FakeAdminUsuarioRepository(usuario(2, "ADMIN", true), List.of(2));
        AdminUsuarioService service = new AdminUsuarioService(repository);

        assertThrows(IllegalStateException.class,
                () -> service.actualizarAcceso(2, 1, "CLIENTE", true));
        assertEquals(0, repository.actualizaciones);
    }

    @Test
    void permiteCambiarRolYEstadoDeOtroUsuario() {
        FakeAdminUsuarioRepository repository =
                new FakeAdminUsuarioRepository(usuario(2, "CLIENTE", true), List.of(1));
        AdminUsuarioService service = new AdminUsuarioService(repository);

        service.actualizarAcceso(2, 1, "admin", true);

        assertEquals(1, repository.actualizaciones);
        assertEquals("ADMIN", repository.rolActualizado);
        assertEquals(true, repository.activoActualizado);
    }

    private static Usuario usuario(int id, String rol, boolean activo) {
        Usuario usuario = new Usuario(id, "Usuario " + id, "usuario" + id + "@test.com", activo);
        usuario.setRol(rol);
        return usuario;
    }

    private static final class FakeAdminUsuarioRepository extends AdminUsuarioRepository {

        private final Usuario usuario;
        private final List<Integer> administradoresActivos;
        private int actualizaciones;
        private String rolActualizado;
        private boolean activoActualizado;

        private FakeAdminUsuarioRepository(Usuario usuario, List<Integer> administradoresActivos) {
            super(null);
            this.usuario = usuario;
            this.administradoresActivos = new ArrayList<>(administradoresActivos);
        }

        @Override
        public List<Integer> bloquearAdministradoresActivos() {
            return administradoresActivos;
        }

        @Override
        public Optional<Usuario> buscarPorIdParaActualizar(int id) {
            return usuario.getId() == id ? Optional.of(usuario) : Optional.empty();
        }

        @Override
        public void actualizarAcceso(int id, String rol, boolean activo) {
            actualizaciones++;
            rolActualizado = rol;
            activoActualizado = activo;
        }
    }
}
