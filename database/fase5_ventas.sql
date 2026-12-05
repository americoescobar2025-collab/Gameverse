-- Gameverse - tablas para registrar ventas del inventario
-- Ejecutar una vez después de fase4_instalacion.sql.

SET NAMES utf8mb4;
USE gameverse_db;

CREATE TABLE IF NOT EXISTS ventas (
    id_venta BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    fecha_venta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total DECIMAL(12,2) NOT NULL,
    INDEX idx_ventas_fecha (fecha_venta),
    CONSTRAINT chk_ventas_total CHECK (total >= 0)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS detalle_ventas (
    id_detalle BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_venta BIGINT UNSIGNED NOT NULL,
    id_videojuego INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    INDEX idx_detalle_ventas_videojuego (id_videojuego),
    CONSTRAINT fk_detalle_ventas_venta
        FOREIGN KEY (id_venta) REFERENCES ventas (id_venta)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_detalle_ventas_videojuego
        FOREIGN KEY (id_videojuego) REFERENCES videojuegos (id_videojuego)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_detalle_ventas_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_detalle_ventas_precio CHECK (precio_unitario >= 0)
) ENGINE = InnoDB;
