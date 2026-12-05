package com.gameverse.spring;

import com.gameverse.model.dto.Usuario;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Locale;

@Service
public class AdminUsuarioService {

    private final AdminUsuarioRepository repository;

    public AdminUsuarioService(AdminUsuarioRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public List<Usuario> listar(String filtro) {
        String criterio = filtro == null ? "" : filtro.trim();
        if (criterio.length() > 100) {
            criterio = criterio.substring(0, 100);
        }
        return repository.listar(criterio);
    }

    @Transactional
    public void actualizarAcceso(
            int idUsuario,
            int idAdministrador,
            String rolSolicitado,
            boolean activo
    ) {
        if (idUsuario <= 0 || idAdministrador <= 0) {
            throw new IllegalArgumentException("El usuario indicado no es válido.");
        }

        String rol = rolSolicitado == null
                ? ""
                : rolSolicitado.trim().toUpperCase(Locale.ROOT);
        if (!"ADMIN".equals(rol) && !"CLIENTE".equals(rol)) {
            throw new IllegalArgumentException("Selecciona un rol válido.");
        }

        List<Integer> administradoresActivos =
                repository.bloquearAdministradoresActivos();
        if (!administradoresActivos.contains(idAdministrador)) {
            throw new IllegalStateException(
                    "Tu cuenta ya no tiene permisos de administración activos."
            );
        }

        Usuario usuario = repository.buscarPorIdParaActualizar(idUsuario)
                .orElseThrow(() ->
                        new IllegalArgumentException("El usuario no existe."));

        if (idUsuario == idAdministrador
                && (!"ADMIN".equals(rol) || !activo)) {
            throw new IllegalArgumentException(
                    "No puedes quitarte el rol de administrador ni desactivar tu cuenta."
            );
        }

        int administradoresDespues = administradoresActivos.size();
        if (administradoresActivos.contains(idUsuario)) {
            administradoresDespues--;
        }
        if ("ADMIN".equals(rol) && activo) {
            administradoresDespues++;
        }
        if (administradoresDespues < 1) {
            throw new IllegalStateException(
                    "Debe permanecer al menos un administrador activo."
            );
        }

        repository.actualizarAcceso(idUsuario, rol, activo);
    }
}
