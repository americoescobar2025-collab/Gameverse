-- Fase 4 - seguridad y mantenimiento administrativo.
-- Ejecutar una sola vez sobre gameverse_db.

SET @columna_rol = (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'usuarios'
      AND COLUMN_NAME = 'rol'
);

SET @sql_migracion = IF(
    @columna_rol = 0,
    'ALTER TABLE usuarios ADD COLUMN rol VARCHAR(20) NOT NULL DEFAULT ''CLIENTE''',
    'SELECT 1'
);

PREPARE migracion_rol FROM @sql_migracion;
EXECUTE migracion_rol;
DEALLOCATE PREPARE migracion_rol;

UPDATE usuarios
SET rol = 'CLIENTE'
WHERE rol IS NULL OR TRIM(rol) = '';
