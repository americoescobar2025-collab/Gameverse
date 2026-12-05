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
