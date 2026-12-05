USE gameverse_db;

-- ==========================================
-- TABLA: pedidos
-- ==========================================

CREATE TABLE IF NOT EXISTS pedidos (
                                       id_pedido INT AUTO_INCREMENT PRIMARY KEY,
                                       id_usuario INT NOT NULL,
                                       fecha_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                       total DECIMAL(10,2) NOT NULL,
    estado VARCHAR(30) NOT NULL DEFAULT 'PENDIENTE',
    metodo_pago VARCHAR(50) DEFAULT 'SIMULADO',

    CONSTRAINT fk_pedido_usuario
    FOREIGN KEY (id_usuario)
    REFERENCES usuarios(id_usuario),

    CONSTRAINT chk_pedido_total
    CHECK (total >= 0)
    ) ENGINE=InnoDB;


-- ==========================================
-- TABLA: detalle_pedido
-- ==========================================

CREATE TABLE IF NOT EXISTS detalle_pedido (
                                              id_detalle INT AUTO_INCREMENT PRIMARY KEY,
                                              id_pedido INT NOT NULL,
                                              id_videojuego INT NOT NULL,
                                              cantidad INT NOT NULL,
                                              precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_detalle_pedido
    FOREIGN KEY (id_pedido)
    REFERENCES pedidos(id_pedido),

    CONSTRAINT fk_detalle_videojuego
    FOREIGN KEY (id_videojuego)
    REFERENCES videojuegos(id_videojuego),

    CONSTRAINT chk_detalle_cantidad
    CHECK (cantidad > 0),

    CONSTRAINT chk_detalle_precio
    CHECK (precio_unitario >= 0),

    CONSTRAINT chk_detalle_subtotal
    CHECK (subtotal >= 0)
    ) ENGINE=InnoDB;