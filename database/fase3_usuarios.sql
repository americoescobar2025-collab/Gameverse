-- Fase 3: usuarios basicos de Gameverse
-- No elimina ni modifica tablas existentes.

CREATE TABLE IF NOT EXISTS usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    correo VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    rol VARCHAR(20) NOT NULL DEFAULT 'CLIENTE',
    activo TINYINT(1) NOT NULL DEFAULT 1,
    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Agrega rol a instalaciones anteriores sin cambiar los roles existentes.
SET @columna_rol = (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'usuarios'
      AND COLUMN_NAME = 'rol'
);

SET @sql_migracion_rol = IF(
    @columna_rol = 0,
    'ALTER TABLE usuarios ADD COLUMN rol VARCHAR(20) NOT NULL DEFAULT ''CLIENTE''',
    'SELECT 1'
);

PREPARE migracion_rol FROM @sql_migracion_rol;
EXECUTE migracion_rol;
DEALLOCATE PREPARE migracion_rol;

UPDATE usuarios
SET rol = 'CLIENTE'
WHERE rol IS NULL OR TRIM(rol) = '';

ALTER TABLE usuarios
    MODIFY COLUMN rol VARCHAR(20) NOT NULL DEFAULT 'CLIENTE';
