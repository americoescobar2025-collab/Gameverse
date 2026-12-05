-- Gameverse - instalador consolidado
-- Ejecutar completo en MySQL Workbench. No elimina la base ni los datos existentes.
-- Reúne instalación, usuarios/roles, catálogos, promociones/lanzamientos y ventas.
-- gameverse_db.sql no se incluye porque contiene DROP DATABASE.

-- =====================================================================
-- Archivo integrado: fase4_instalacion.sql
-- =====================================================================
-- GAMEVERSE - FASE 4
-- Instalacion segura de la estructura de base de datos.
-- No elimina registros existentes.

-- =====================================================================
-- Gameverse - Script de creación de base de datos
-- Motor: MySQL 8.x
-- Autor: Módulo de Acceso a Datos (JDBC)
-- =====================================================================


CREATE DATABASE IF NOT EXISTS gameverse_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE gameverse_db;

-- ---------------------------------------------------------------------
-- Tabla: categorias
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS categorias (
    id_categoria     INT AUTO_INCREMENT PRIMARY KEY,
    nombre           VARCHAR(100)  NOT NULL,
    descripcion      VARCHAR(255)  NULL,
    CONSTRAINT uq_categorias_nombre UNIQUE (nombre)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Tabla: videojuegos
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS videojuegos (
    id_videojuego     INT AUTO_INCREMENT PRIMARY KEY,
    titulo            VARCHAR(150)   NOT NULL,
    descripcion       TEXT           NULL,
    precio            DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
    stock             INT            NOT NULL DEFAULT 0,
    plataforma        VARCHAR(50)    NULL,
    desarrollador     VARCHAR(100)   NULL,
    fecha_lanzamiento DATE           NULL,
    imagen_url        VARCHAR(255)   NULL,
    activo            TINYINT(1)     NOT NULL DEFAULT 1,
    id_categoria      INT            NOT NULL,
    fecha_creacion    TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
                                     ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_videojuegos_categoria (id_categoria),
    INDEX idx_videojuegos_titulo (titulo),
    INDEX idx_videojuegos_plataforma (plataforma),
    INDEX idx_videojuegos_activo (activo),
    CONSTRAINT fk_videojuegos_categoria
        FOREIGN KEY (id_categoria) REFERENCES categorias (id_categoria)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_videojuegos_precio CHECK (precio >= 0),
    CONSTRAINT chk_videojuegos_stock  CHECK (stock >= 0)
) ENGINE = InnoDB;



-- Fase 3: usuarios basicos de Gameverse
-- No elimina ni modifica tablas existentes.

CREATE TABLE IF NOT EXISTS usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    correo VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;


-- Categorias iniciales sin duplicados.
INSERT INTO categorias (nombre, descripcion) VALUES
('Acción', 'Juegos de combate'),
('Aventura', 'Juegos de exploración'),
('RPG', 'Juegos de rol'),
('Deportes', 'Simuladores deportivos'),
('Estrategia', 'Juegos de planificación')
ON DUPLICATE KEY UPDATE nombre = categorias.nombre;

-- =====================================================================
-- Archivo integrado: fase3_usuarios.sql
-- =====================================================================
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

-- Datos de ejemplo del antiguo gameverse_db.sql, insertados sin duplicar.
INSERT INTO videojuegos
    (titulo, descripcion, precio, stock, plataforma, desarrollador,
     fecha_lanzamiento, imagen_url, activo, id_categoria)
SELECT juego.titulo, juego.descripcion, juego.precio, juego.stock,
       juego.plataforma, juego.desarrollador, juego.fecha_lanzamiento,
       NULL, 1, categoria.id_categoria
FROM (
    SELECT 'The Last Frontier' AS titulo,
           'Juego de acción post-apocalíptico' AS descripcion,
           59.99 AS precio, 25 AS stock, 'PC' AS plataforma,
           'Nova Studios' AS desarrollador, '2023-05-10' AS fecha_lanzamiento,
           'Acción' AS categoria
    UNION ALL SELECT 'Mystic Realms',
           'Aventura de fantasía en mundo abierto',
           49.99, 15, 'PS5', 'Aurora Games', '2022-11-02', 'Aventura'
    UNION ALL SELECT 'Kingdom Legacy',
           'RPG táctico por turnos',
           39.99, 30, 'Switch', 'Ironwood', '2021-09-14', 'RPG'
    UNION ALL SELECT 'Pro Kick 2026',
           'Simulador de fútbol',
           69.99, 40, 'Xbox', 'GoalLine Corp', '2026-08-01', 'Deportes'
    UNION ALL SELECT 'Empire Builders',
           'Estrategia de gestión de imperios',
           29.99, 20, 'PC', 'Grand Design', '2020-03-20', 'Estrategia'
) AS juego
INNER JOIN categorias AS categoria
    ON categoria.nombre COLLATE utf8mb4_unicode_ci =
       juego.categoria COLLATE utf8mb4_unicode_ci
WHERE NOT EXISTS (
    SELECT 1
    FROM videojuegos AS existente
    WHERE existente.titulo COLLATE utf8mb4_unicode_ci =
          juego.titulo COLLATE utf8mb4_unicode_ci
);

-- =====================================================================
-- Archivo integrado: fase4_catalogo.sql
-- =====================================================================
START TRANSACTION;

-- Catalogo de videojuegos fisicos para consolas.
-- Los precios y existencias son datos de demostracion.
-- Se conservan los registros anteriores.

INSERT INTO videojuegos
(titulo, descripcion, precio, stock, plataforma,
 desarrollador, fecha_lanzamiento, activo, id_categoria)

SELECT nuevos.*
FROM (

    -- PLAYSTATION

    SELECT
    'Resident Evil 2 Remake' AS titulo,
    'Sobrevive al desastre de Raccoon City junto a Leon Kennedy y Claire Redfield. Explora escenarios aterradores, resuelve acertijos y enfrenta criaturas infectadas.' AS descripcion,
    39.99 AS precio,
    15 AS stock,
    'PS4' AS plataforma,
    'Capcom' AS desarrollador,
    '2019-01-25' AS fecha_lanzamiento,
    1 AS activo,
    1 AS id_categoria

    UNION ALL SELECT
    'Skyrim Special Edition',
    'Explora las tierras de Skyrim como el Sangre de Dragon. Descubre ciudades, mazmorras, criaturas legendarias y una aventura de fantasia en mundo abierto.',
    39.99, 12, 'PS4',
    'Bethesda Game Studios', '2016-10-28', 1, 3

    UNION ALL SELECT
    'Metro Exodus Complete Edition',
    'Acompana a Artyom y los supervivientes del metro de Moscu en un viaje por una Rusia postapocaliptica llena de peligros y criaturas mutantes.',
    29.99, 10, 'PS5',
    '4A Games', '2021-06-18', 1, 1

    UNION ALL SELECT
    'Warhammer 40000: Space Marine 2',
    'Encarnando al teniente Titus, defiende al Imperio de la humanidad frente a las hordas tiranidas y las fuerzas del Caos.',
    59.99, 10, 'PS5',
    'Saber Interactive', '2024-09-09', 1, 1

    UNION ALL SELECT
    'BioShock: The Collection',
    'Descubre los secretos de Rapture y Columbia en una coleccion que incluye las aventuras principales de la saga BioShock.',
    29.99, 15, 'PS4',
    '2K Games', '2016-09-13', 1, 1

    UNION ALL SELECT
    'Silent Hill 2 Remake',
    'Acompana a James Sunderland en su regreso a Silent Hill, una ciudad cubierta de niebla donde debera enfrentar sus recuerdos y temores.',
    69.99, 10, 'PS5',
    'Bloober Team', '2024-10-08', 1, 2

    -- XBOX

    UNION ALL SELECT
    'Halo Infinite',
    'Asume el papel del Jefe Maestro y enfrenta a los Desterrados en una aventura de ciencia ficcion ambientada en el anillo Zeta Halo.',
    39.99, 5, 'Xbox Series X',
    '343 Industries', '2021-12-08', 1, 1

    UNION ALL SELECT
    'Gears 5',
    'Acompana a Kait Diaz en una aventura para descubrir su pasado mientras combate a las fuerzas del Enjambre.',
    29.99, 5, 'Xbox One',
    'The Coalition', '2019-09-10', 1, 1

    -- NINTENDO SWITCH 2

    UNION ALL SELECT
    'Mario Kart World',
    'Compite con Mario y sus amigos en carreras que conectan diferentes regiones. Explora circuitos, participa en competiciones y descubre nuevas rutas.',
    79.99, 10, 'Switch 2',
    'Nintendo', '2025-06-05', 1, 4

    UNION ALL SELECT
    'Zelda: Breath of the Wild - Switch 2 Edition',
    'Explora el reino de Hyrule como Link en una edicion mejorada para Nintendo Switch 2, con mejoras visuales y de rendimiento.',
    69.99, 8, 'Switch 2',
    'Nintendo', '2025-06-05', 1, 2

    -- NINTENDO SWITCH

    UNION ALL SELECT
    'The Legend of Zelda: Breath of the Wild',
    'Despierta como Link y recorre un vasto reino de Hyrule. Explora santuarios, resuelve acertijos y enfrenta a la calamidad Ganon.',
    59.99, 8, 'Switch',
    'Nintendo', '2017-03-03', 1, 2

    UNION ALL SELECT
    'Pokemon Legends: Arceus',
    'Viaja a la antigua region de Hisui, captura Pokemon, explora diferentes ecosistemas y ayuda a completar la primera Pokedex de la region.',
    59.99, 10, 'Switch',
    'Game Freak', '2022-01-28', 1, 3

    UNION ALL SELECT
    'Super Mario Odyssey',
    'Viaja junto a Mario y Cappy por diferentes reinos para rescatar a la princesa Peach. Descubre secretos y colecciona energilunas.',
    49.99, 10, 'Switch',
    'Nintendo', '2017-10-27', 1, 2

) AS nuevos

-- Evitar duplicados al ejecutar nuevamente el script.
WHERE NOT EXISTS (
    SELECT 1
    FROM videojuegos v
    WHERE v.titulo = nuevos.titulo
    AND v.plataforma = nuevos.plataforma
);

COMMIT;

-- Verificar los videojuegos registrados.
SELECT id_videojuego, titulo, plataforma, precio, stock
FROM videojuegos
ORDER BY id_videojuego;

-- Verificar cantidad total.
SELECT COUNT(*) AS total_videojuegos
FROM videojuegos;

-- Incorporar Ocarina of Time para Nintendo Switch 2.
INSERT INTO videojuegos
(titulo, descripcion, precio, stock, plataforma,
desarrollador, fecha_lanzamiento, activo, id_categoria)

SELECT
'The Legend of Zelda: Ocarina of Time',
'Acompana a Link y Navi en una aventura a traves del tiempo para detener a Ganondorf. Disfruta de graficos renovados, musica orquestal, mazmorras y nuevas mecanicas de juego.',
69.99, 10, 'Switch 2',
'Nintendo', '2026-11-05', 1, 2

WHERE NOT EXISTS (
    SELECT 1 FROM videojuegos
    WHERE titulo = 'The Legend of Zelda: Ocarina of Time'
    AND plataforma = 'Switch 2'
);

-- =====================================================================
-- Archivo integrado: fase4_catalogo_ampliado.sql
-- =====================================================================
-- Gameverse - catálogo ampliado de muestra
-- Ejecutar después de fase4_instalacion.sql. Se puede ejecutar varias veces.
-- Los precios y existencias son datos de demostración.
-- Reemplazar '' en imagen_url por la URL de cada portada cuando esté disponible.

SET NAMES utf8mb4;
USE gameverse_db;

INSERT INTO categorias (nombre, descripcion) VALUES
    ('Acción', 'Combate, reflejos y desafíos intensos'),
    ('Aventura', 'Exploración y experiencias narrativas'),
    ('RPG', 'Progresión, personajes e historias'),
    ('Deportes', 'Competición y simulación deportiva'),
    ('Estrategia', 'Planificación y gestión táctica')
ON DUPLICATE KEY UPDATE nombre = VALUES(nombre);

DROP TEMPORARY TABLE IF EXISTS gameverse_catalogo_seed;
CREATE TEMPORARY TABLE gameverse_catalogo_seed AS
    SELECT 'Hades' AS titulo, 'Escapa del inframundo en combates rápidos y partidas siempre distintas.' AS descripcion, 24.99 AS precio, 18 AS stock, 'PC / Switch' AS plataforma, 'Supergiant Games' AS desarrollador, 'Acción' AS categoria, CAST('https://cdn.cloudflare.steamstatic.com/steam/apps/1145360/header.jpg' AS CHAR(255)) AS imagen_url

UNION ALL SELECT 'Dead Cells', 'Combina exploración y combate preciso en un castillo que cambia en cada intento.', 22.99, 14, 'PC / PS5 / Xbox / Switch', 'Motion Twin', 'Acción', 'https://cdn.cloudflare.steamstatic.com/steam/apps/588650/header.jpg'

UNION ALL SELECT 'Cuphead', 'Enfrenta jefes desafiantes con animación inspirada en los dibujos clásicos.', 19.99, 12, 'PC / PS4 / Xbox / Switch', 'Studio MDHR', 'Acción', 'https://cdn.cloudflare.steamstatic.com/steam/apps/268910/header.jpg'

UNION ALL SELECT 'DOOM Eternal', 'Atraviesa arenas frenéticas con un arsenal diseñado para el combate constante.', 39.99, 10, 'PC / PS5 / Xbox', 'id Software', 'Acción', 'https://cdn.cloudflare.steamstatic.com/steam/apps/782330/header.jpg'

UNION ALL SELECT 'Control Ultimate Edition', 'Descubre una agencia misteriosa y domina poderes en un edificio cambiante.', 34.99, 9, 'PC / PS5 / Xbox', 'Remedy Entertainment', 'Acción', 'https://cdn.cloudflare.steamstatic.com/steam/apps/870780/header.jpg'

UNION ALL SELECT 'Sekiro: Shadows Die Twice', 'Domina el duelo y el sigilo en una aventura de acción ambientada en Japón.', 49.99, 7, 'PC / PS4 / Xbox', 'FromSoftware', 'Acción', 'https://cdn.cloudflare.steamstatic.com/steam/apps/814380/header.jpg'

UNION ALL SELECT 'Devil May Cry 5 Special Edition', 'Alterna estilos y personajes en combates de acción espectaculares.', 39.99, 8, 'PS5 / Xbox', 'Capcom', 'Acción', 'https://cdn.cloudflare.steamstatic.com/steam/apps/601150/header.jpg'

UNION ALL SELECT 'Resident Evil 2', 'Sobrevive a una noche de terror y descubre dos perspectivas de la misma historia.', 29.99, 11, 'PC / PS5 / Xbox', 'Capcom', 'Acción', 'https://cdn.cloudflare.steamstatic.com/steam/apps/883710/header.jpg'

UNION ALL SELECT 'Returnal', 'Explora un planeta hostil donde cada ciclo modifica el desafío.', 49.99, 6, 'PC / PS5', 'Housemarque', 'Acción', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1649240/header.jpg'

UNION ALL SELECT 'Sifu', 'Perfecciona tus movimientos en una historia de acción y artes marciales.', 29.99, 10, 'PC / PS5 / Xbox / Switch', 'Sloclap', 'Acción', 'https://cdn.cloudflare.steamstatic.com/steam/apps/2138710/header.jpg'


-- AVENTURA

UNION ALL SELECT 'Hollow Knight', 'Recorre un reino subterráneo lleno de secretos, criaturas y caminos ocultos.', 14.99, 20, 'PC / PS5 / Xbox / Switch', 'Team Cherry', 'Aventura', 'https://cdn.cloudflare.steamstatic.com/steam/apps/367520/header.jpg'

UNION ALL SELECT 'Celeste', 'Supera una montaña y desafíos de plataformas con controles precisos.', 19.99, 13, 'PC / PS5 / Xbox / Switch', 'Maddy Makes Games', 'Aventura', 'https://cdn.cloudflare.steamstatic.com/steam/apps/504230/header.jpg'

UNION ALL SELECT 'Ori and the Blind Forest', 'Explora un bosque ilustrado en una aventura de plataformas y descubrimiento.', 19.99, 9, 'PC / Xbox / Switch', 'Moon Studios', 'Aventura', 'https://cdn.cloudflare.steamstatic.com/steam/apps/261570/header.jpg'

UNION ALL SELECT 'Outer Wilds', 'Investiga un sistema solar atrapado en un ciclo y conecta sus misterios.', 24.99, 8, 'PC / PS5 / Xbox / Switch', 'Mobius Digital', 'Aventura', 'https://cdn.cloudflare.steamstatic.com/steam/apps/753640/header.jpg'

UNION ALL SELECT 'Firewatch', 'Sigue pistas y conversaciones desde una torre de vigilancia en Wyoming.', 19.99, 12, 'PC / PS4 / Xbox / Switch', 'Campo Santo', 'Aventura', 'https://cdn.cloudflare.steamstatic.com/steam/apps/383870/header.jpg'

UNION ALL SELECT 'Journey', 'Cruza un desierto visualmente evocador en una travesía breve y contemplativa.', 14.99, 15, 'PC / PS4', 'Thatgamecompany', 'Aventura', 'https://cdn.cloudflare.steamstatic.com/steam/apps/638230/header.jpg'

UNION ALL SELECT 'GRIS', 'Avanza por paisajes pintados en una aventura de plataformas sin combates.', 16.99, 10, 'PC / PS5 / Xbox / Switch', 'Nomada Studio', 'Aventura', 'https://cdn.cloudflare.steamstatic.com/steam/apps/683320/header.jpg'

UNION ALL SELECT 'Subnautica', 'Construye, explora y sobrevive en un océano alienígena lleno de vida.', 29.99, 8, 'PC / PS5 / Xbox / Switch', 'Unknown Worlds', 'Aventura', 'https://cdn.cloudflare.steamstatic.com/steam/apps/264710/header.jpg'

UNION ALL SELECT 'It Takes Two', 'Coopera para resolver desafíos variados en una aventura para dos jugadores.', 39.99, 6, 'PC / PS5 / Xbox', 'Hazelight Studios', 'Aventura', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1426210/header.jpg'

UNION ALL SELECT 'A Plague Tale: Innocence', 'Acompaña a dos hermanos en una huida entre conflictos y peligros.', 29.99, 7, 'PC / PS5 / Xbox', 'Asobo Studio', 'Aventura', 'https://cdn.cloudflare.steamstatic.com/steam/apps/752590/header.jpg'


-- RPG

UNION ALL SELECT 'Elden Ring', 'Explora tierras extensas y enfréntate a criaturas en una aventura de rol.', 59.99, 12, 'PC / PS5 / Xbox', 'FromSoftware', 'RPG', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1245620/header.jpg'

UNION ALL SELECT 'The Witcher 3: Wild Hunt', 'Sigue contratos y decisiones en una aventura de fantasía de mundo abierto.', 39.99, 10, 'PC / PS5 / Xbox / Switch', 'CD Projekt Red', 'RPG', 'https://cdn.cloudflare.steamstatic.com/steam/apps/292030/header.jpg'

UNION ALL SELECT 'Baldur''s Gate 3', 'Reúne un grupo y decide el rumbo de una aventura de rol por turnos.', 59.99, 9, 'PC / PS5 / Xbox', 'Larian Studios', 'RPG', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1086940/header.jpg'

UNION ALL SELECT 'Cyberpunk 2077', 'Recorre una ciudad futurista entre encargos, alianzas y decisiones.', 49.99, 8, 'PC / PS5 / Xbox', 'CD Projekt Red', 'RPG', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1091500/header.jpg'

UNION ALL SELECT 'Persona 5 Royal', 'Combina vida estudiantil y exploración de mazmorras en un RPG por turnos.', 49.99, 7, 'PC / PS5 / Xbox / Switch', 'Atlus', 'RPG', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1687950/header.jpg'

UNION ALL SELECT 'Divinity: Original Sin 2', 'Construye un equipo y resuelve encuentros tácticos con libertad de elección.', 44.99, 6, 'PC / PS5 / Xbox / Switch', 'Larian Studios', 'RPG', 'https://cdn.cloudflare.steamstatic.com/steam/apps/435150/header.jpg'

UNION ALL SELECT 'Disco Elysium: The Final Cut', 'Investiga un caso mediante diálogos, habilidades y decisiones de rol.', 34.99, 5, 'PC / PS5 / Xbox / Switch', 'ZA/UM', 'RPG', 'https://cdn.cloudflare.steamstatic.com/steam/apps/632470/header.jpg'

UNION ALL SELECT 'Final Fantasy VII Remake Intergrade', 'Redescubre una ciudad industrial en un RPG de acción cinematográfico.', 49.99, 6, 'PC / PS5', 'Square Enix', 'RPG', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1462040/header.jpg'

UNION ALL SELECT 'Dragon Age: Inquisition', 'Forma una alianza y explora regiones en una aventura de fantasía.', 29.99, 8, 'PC / PS4 / Xbox', 'BioWare', 'RPG', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1222690/header.jpg'

UNION ALL SELECT 'Mass Effect Legendary Edition', 'Reúne una tripulación y toma decisiones a través de una saga espacial.', 39.99, 7, 'PC / PS5 / Xbox', 'BioWare', 'RPG', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1328670/header.jpg'


-- DEPORTES

UNION ALL SELECT 'EA SPORTS FC 25', 'Compite en partidos de fútbol y crea tu equipo para distintos modos.', 69.99, 15, 'PC / PS5 / Xbox / Switch', 'EA Canada', 'Deportes', 'https://cdn.cloudflare.steamstatic.com/steam/apps/2669320/header.jpg'

UNION ALL SELECT 'NBA 2K25', 'Juega temporadas de baloncesto y desarrolla tu propio atleta.', 59.99, 9, 'PC / PS5 / Xbox / Switch', 'Visual Concepts', 'Deportes', 'https://cdn.cloudflare.steamstatic.com/steam/apps/2878980/header.jpg'

UNION ALL SELECT 'F1 24', 'Participa en carreras de fórmula y ajusta tu estrategia de equipo.', 59.99, 7, 'PC / PS5 / Xbox', 'Codemasters', 'Deportes', 'https://cdn.cloudflare.steamstatic.com/steam/apps/2488620/header.jpg'

UNION ALL SELECT 'Forza Horizon 5', 'Conduce por una extensa región mexicana en eventos de automovilismo.', 49.99, 12, 'PC / Xbox', 'Playground Games', 'Deportes', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1551360/header.jpg'

UNION ALL SELECT 'Tony Hawk''s Pro Skater 1 + 2', 'Completa retos de skate en escenarios clásicos renovados.', 39.99, 8, 'PC / PS5 / Xbox / Switch', 'Vicarious Visions', 'Deportes', 'https://cdn.cloudflare.steamstatic.com/steam/apps/2395210/header.jpg'

UNION ALL SELECT 'Rocket League', 'Compite en partidos de fútbol arcade con autos propulsados.', 19.99, 18, 'PC / PS5 / Xbox / Switch', 'Psyonix', 'Deportes', 'https://cdn.cloudflare.steamstatic.com/steam/apps/252950/header.jpg'

UNION ALL SELECT 'Riders Republic', 'Participa en pruebas al aire libre con bicicleta, esquí y otros deportes.', 39.99, 6, 'PC / PS5 / Xbox', 'Ubisoft Annecy', 'Deportes', 'https://cdn.cloudflare.steamstatic.com/steam/apps/2290180/header.jpg'

UNION ALL SELECT 'WWE 2K24', 'Organiza combates y crea historias en el mundo de la lucha libre.', 59.99, 5, 'PC / PS5 / Xbox', 'Visual Concepts', 'Deportes', 'https://cdn.cloudflare.steamstatic.com/steam/apps/2315690/header.jpg'

UNION ALL SELECT 'Gran Turismo 7', 'Colecciona autos y participa en carreras con ajustes de conducción.', 59.99, 7, 'PS5', 'Polyphony Digital', 'Deportes', 'https://commons.wikimedia.org/wiki/Special:FilePath/Gran_Turismo_7_logo.svg'

UNION ALL SELECT 'Madden NFL 25', 'Juega partidos de fútbol americano y gestiona tu franquicia.', 69.99, 6, 'PC / PS5 / Xbox', 'EA Orlando', 'Deportes', 'https://cdn.cloudflare.steamstatic.com/steam/apps/2582560/header.jpg'


-- ESTRATEGIA

UNION ALL SELECT 'Sid Meier''s Civilization VI', 'Desarrolla una civilización y compite por el control del mapa.', 29.99, 11, 'PC / PS5 / Xbox / Switch', 'Firaxis Games', 'Estrategia', 'https://cdn.cloudflare.steamstatic.com/steam/apps/289070/header.jpg'

UNION ALL SELECT 'Age of Empires IV', 'Reúne recursos y dirige ejércitos en campañas de estrategia en tiempo real.', 39.99, 8, 'PC / Xbox', 'Relic Entertainment', 'Estrategia', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1466860/header.jpg'

UNION ALL SELECT 'XCOM 2', 'Organiza una resistencia y toma decisiones en combates tácticos por turnos.', 29.99, 7, 'PC / PS5 / Xbox / Switch', 'Firaxis Games', 'Estrategia', 'https://cdn.cloudflare.steamstatic.com/steam/apps/268500/header.jpg'

UNION ALL SELECT 'Into the Breach', 'Defiende ciudades con escuadrones mecánicos en tableros tácticos compactos.', 14.99, 9, 'PC / Switch', 'Subset Games', 'Estrategia', 'https://cdn.cloudflare.steamstatic.com/steam/apps/590380/header.jpg'

UNION ALL SELECT 'Total War: Warhammer III', 'Dirige facciones fantásticas en campañas y batallas estratégicas.', 59.99, 6, 'PC', 'Creative Assembly', 'Estrategia', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1142710/header.jpg'

UNION ALL SELECT 'Frostpunk', 'Administra una ciudad en un invierno extremo y decide cómo sobrevivir.', 29.99, 8, 'PC / PS5 / Xbox', '11 bit studios', 'Estrategia', 'https://cdn.cloudflare.steamstatic.com/steam/apps/323190/header.jpg'

UNION ALL SELECT 'Cities: Skylines II', 'Diseña una ciudad y equilibra servicios, tráfico y crecimiento urbano.', 49.99, 5, 'PC / PS5 / Xbox', 'Colossal Order', 'Estrategia', 'https://cdn.cloudflare.steamstatic.com/steam/apps/949230/header.jpg'

UNION ALL SELECT 'Crusader Kings III', 'Gestiona una dinastía medieval a través de alianzas y conflictos.', 49.99, 6, 'PC / PS5 / Xbox', 'Paradox Development Studio', 'Estrategia', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1158310/header.jpg'

UNION ALL SELECT 'StarCraft II: Campaign Collection', 'Dirige facciones espaciales en campañas de estrategia en tiempo real.', 29.99, 7, 'PC', 'Blizzard Entertainment', 'Estrategia', 'https://en.wikipedia.org/wiki/Special:FilePath/StarCraft_II_-_Wings_of_Liberty_box_art.jpg'

UNION ALL SELECT 'Factorio', 'Automatiza una fábrica y construye redes de producción en un planeta remoto.', 32.99, 10, 'PC / Switch', 'Wube Software', 'Estrategia', 'https://cdn.cloudflare.steamstatic.com/steam/apps/427520/header.jpg';

UPDATE videojuegos AS existente
INNER JOIN gameverse_catalogo_seed AS juego
    ON juego.titulo COLLATE utf8mb4_unicode_ci = existente.titulo COLLATE utf8mb4_unicode_ci
SET existente.imagen_url = NULLIF(juego.imagen_url, '')
WHERE juego.imagen_url <> '';

INSERT INTO videojuegos
    (titulo, descripcion, precio, stock, plataforma, desarrollador, id_categoria, imagen_url)
SELECT juego.titulo, juego.descripcion, juego.precio, juego.stock,
       juego.plataforma, juego.desarrollador, categoria.id_categoria,
       NULLIF(juego.imagen_url, '')
FROM gameverse_catalogo_seed AS juego
INNER JOIN categorias AS categoria
    ON categoria.nombre COLLATE utf8mb4_unicode_ci = juego.categoria COLLATE utf8mb4_unicode_ci
WHERE NOT EXISTS (
    SELECT 1
    FROM videojuegos AS existente
    WHERE existente.titulo COLLATE utf8mb4_unicode_ci = juego.titulo COLLATE utf8mb4_unicode_ci
);

DROP TEMPORARY TABLE gameverse_catalogo_seed;

-- =====================================================================
-- Archivo integrado: fase4_mantenimiento.sql
-- =====================================================================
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

-- =====================================================================
-- Archivo integrado: fase4_promociones_lanzamientos.sql
-- =====================================================================
USE gameverse_db;

-- Promociones vinculadas al inventario existente.
CREATE TABLE IF NOT EXISTS promociones (
    id_promocion INT AUTO_INCREMENT PRIMARY KEY,
    id_videojuego INT NOT NULL UNIQUE,
    precio_oferta DECIMAL(10,2) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    FOREIGN KEY (id_videojuego)
        REFERENCES videojuegos(id_videojuego)
        ON DELETE CASCADE,
    CHECK (precio_oferta > 0)
);

-- Promociones iniciales de Gameverse.
INSERT INTO promociones (id_videojuego, precio_oferta)
SELECT id_videojuego,
    CASE titulo
        WHEN 'Resident Evil 2 Remake' THEN 24.99
        WHEN 'Skyrim Special Edition' THEN 29.99
        WHEN 'Metro Exodus Complete Edition' THEN 19.99
        WHEN 'Halo Infinite' THEN 29.99
        WHEN 'Super Mario Odyssey' THEN 39.99
    END
FROM videojuegos
WHERE titulo IN (
    'Resident Evil 2 Remake',
    'Skyrim Special Edition',
    'Metro Exodus Complete Edition',
    'Halo Infinite',
    'Super Mario Odyssey'
)
ON DUPLICATE KEY UPDATE activo = TRUE;

-- Completar portadas del catalogo para las promociones iniciales.
UPDATE videojuegos v
INNER JOIN promociones p
    ON p.id_videojuego = v.id_videojuego
SET v.imagen_url = CASE v.titulo
    WHEN 'Resident Evil 2 Remake'
        THEN 'https://cdn.cloudflare.steamstatic.com/steam/apps/883710/header.jpg'
    WHEN 'Skyrim Special Edition'
        THEN 'https://cdn.cloudflare.steamstatic.com/steam/apps/489830/header.jpg'
    WHEN 'Metro Exodus Complete Edition'
        THEN 'https://cdn.cloudflare.steamstatic.com/steam/apps/412020/header.jpg'
    WHEN 'Halo Infinite'
        THEN 'https://cdn.cloudflare.steamstatic.com/steam/apps/1240440/header.jpg'
    WHEN 'Super Mario Odyssey'
        THEN 'https://en.wikipedia.org/wiki/Special:FilePath/Super_Mario_Odyssey.jpg'
END
WHERE p.activo = 1
  AND v.titulo IN (
      'Resident Evil 2 Remake',
      'Skyrim Special Edition',
      'Metro Exodus Complete Edition',
      'Halo Infinite',
      'Super Mario Odyssey'
  )
  AND (v.imagen_url IS NULL OR TRIM(v.imagen_url) = '');

-- Registro independiente de futuros lanzamientos.
CREATE TABLE IF NOT EXISTS proximos_lanzamientos (
    id_lanzamiento INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL UNIQUE,
    descripcion TEXT NOT NULL,
    plataforma VARCHAR(100) NOT NULL,
    fecha_lanzamiento DATE NULL,
    imagen_url VARCHAR(255) NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE
);

-- Verificar las promociones registradas.
SELECT v.titulo, v.precio AS precio_original,
       p.precio_oferta
FROM promociones p
JOIN videojuegos v
ON p.id_videojuego = v.id_videojuego;

SHOW TABLES;

-- Registrar futuros lanzamientos sin afectar el inventario.
INSERT INTO proximos_lanzamientos
(titulo, descripcion, plataforma, fecha_lanzamiento, activo)
VALUES
(
    'Metro 2039',
    'Regresa a las ruinas de Moscu en una aventura de supervivencia, exploracion y combate protagonizada por un antiguo guerrero espartano.',
    'PS5 / Xbox Series X',
    '2027-02-04',
    1
),
(
    'Pokemon Vientos',
    'Descubre una nueva aventura Pokemon en un mundo abierto lleno de islas, criaturas y paisajes naturales. Lanzamiento previsto para 2027.',
    'Switch 2',
    NULL,
    1
),
(
    'Pokemon Olas',
    'Explora un mundo de islas y oceanos, conoce nuevos Pokemon y comienza una aventura con tu companero inicial. Lanzamiento previsto para 2027.',
    'Switch 2',
    NULL,
    1
)
ON DUPLICATE KEY UPDATE activo = TRUE;

-- Verificar lanzamientos registrados.
SELECT titulo, plataforma, fecha_lanzamiento
FROM proximos_lanzamientos;

-- =====================================================================
-- Archivo integrado: fase5_ventas.sql
-- =====================================================================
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

-- =====================================================================
-- Compras y pedidos de clientes
-- =====================================================================

CREATE TABLE IF NOT EXISTS pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    fecha_pedido TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total DECIMAL(10,2) NOT NULL,
    estado VARCHAR(30) NOT NULL DEFAULT 'PENDIENTE',
    metodo_pago VARCHAR(50) NOT NULL DEFAULT 'SIMULADO',
    INDEX idx_pedidos_usuario_fecha (id_usuario, fecha_pedido),
    CONSTRAINT fk_pedido_usuario
        FOREIGN KEY (id_usuario)
        REFERENCES usuarios (id_usuario)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_pedido_total CHECK (total >= 0)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS detalle_pedido (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_videojuego INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    INDEX idx_detalle_pedido_videojuego (id_videojuego),
    CONSTRAINT fk_detalle_pedido
        FOREIGN KEY (id_pedido)
        REFERENCES pedidos (id_pedido)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_detalle_videojuego
        FOREIGN KEY (id_videojuego)
        REFERENCES videojuegos (id_videojuego)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_detalle_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_detalle_precio CHECK (precio_unitario >= 0),
    CONSTRAINT chk_detalle_subtotal CHECK (subtotal >= 0)
) ENGINE = InnoDB;

