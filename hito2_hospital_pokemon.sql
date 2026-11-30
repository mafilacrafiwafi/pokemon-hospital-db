-- 4.1. CREACIÓN DE TABLAS

-- Borrar esquema anterior (útil para re-ejecutar)
DROP SCHEMA IF EXISTS hospital_pokemon CASCADE;
CREATE SCHEMA hospital_pokemon;
SET search_path TO hospital_pokemon;


-- E04: TIPO_ELEMENTAL
CREATE TABLE tipo_elemental (
    id_tipo       SERIAL PRIMARY KEY,
    nombre_tipo   VARCHAR(50)  NOT NULL UNIQUE,
    color_representativo VARCHAR(20),
    descripcion   TEXT
);

-- E03: ESPECIE

CREATE TABLE especie (
    id_especie        SERIAL PRIMARY KEY,
    nombre_especie    VARCHAR(50)  NOT NULL UNIQUE,
    descripcion       TEXT,
    altura_promedio   DECIMAL(5,2),
    peso_promedio     DECIMAL(6,2),
    ps_base           INT CHECK (ps_base > 0),
    ataque_base       INT CHECK (ataque_base > 0),
    defensa_base      INT CHECK (defensa_base > 0),
    atq_especial_base INT CHECK (atq_especial_base > 0),
    def_especial_base INT CHECK (def_especial_base > 0),
    velocidad_base    INT CHECK (velocidad_base > 0),
    generacion        INT CHECK (generacion BETWEEN 1 AND 2)
);


-- R03: ESPECIE_TIPO (NM entre ESPECIE y TIPO_ELEMENTAL)

CREATE TABLE especie_tipo (
    id_especie      INT NOT NULL REFERENCES especie(id_especie)        ON DELETE CASCADE,
    id_tipo         INT NOT NULL REFERENCES tipo_elemental(id_tipo)     ON DELETE CASCADE,
    es_tipo_primario BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id_especie, id_tipo)
);


-- R04: EVOLUCION (relación recursiva en ESPECIE)
CREATE TABLE evolucion (
    id_especie_base   INT NOT NULL REFERENCES especie(id_especie) ON DELETE CASCADE,
    id_especie_evol   INT NOT NULL REFERENCES especie(id_especie) ON DELETE CASCADE,
    metodo_evolucion  VARCHAR(60),        -- 'Nivel', 'Piedra', 'Intercambio', etc.
    nivel_requerido   SMALLINT,
    objeto_requerido  VARCHAR(60),        -- nullable
    PRIMARY KEY (id_especie_base, id_especie_evol),
    CHECK (id_especie_base <> id_especie_evol)
);


-- E05: PERSONAL_MEDICO

CREATE TABLE personal_medico (
    id_personal       SERIAL PRIMARY KEY,
    nombre            VARCHAR(50) NOT NULL,
    apellido          VARCHAR(50) NOT NULL,
    cargo             VARCHAR(30) NOT NULL CHECK (cargo IN ('Enfermera','Doctor','Especialista')),
    turno             VARCHAR(20) NOT NULL CHECK (turno IN ('Mañana','Tarde','Noche')),
    fecha_contratacion DATE NOT NULL,
    telefono          VARCHAR(20),
    CONSTRAINT chk_personal_fecha CHECK (fecha_contratacion <= CURRENT_DATE)
);


-- E10: HABITACION
CREATE TABLE habitacion (
    id_habitacion     SERIAL PRIMARY KEY,
    numero_habitacion VARCHAR(10) NOT NULL UNIQUE,
    tipo              VARCHAR(30) NOT NULL CHECK (tipo IN ('General','CuidadosIntensivos','Aislamiento')),
    capacidad         SMALLINT    NOT NULL DEFAULT 1 CHECK (capacidad >= 1),
    estado            VARCHAR(20) NOT NULL DEFAULT 'Disponible'
                          CHECK (estado IN ('Disponible','Ocupada','Mantenimiento'))
);


-- E01: ENTRENADOR
CREATE TABLE entrenador (
    id_entrenador     SERIAL PRIMARY KEY,
    nombre            VARCHAR(50) NOT NULL,
    apellido          VARCHAR(50) NOT NULL,
    fecha_nacimiento  DATE,
    region_origen     VARCHAR(50),
    num_medallas      INT DEFAULT 0 CHECK (num_medallas BETWEEN 0 AND 8),
    nivel_entrenador  INT DEFAULT 1 CHECK (nivel_entrenador BETWEEN 1 AND 100),
    telefono          VARCHAR(20),
    email             VARCHAR(100) UNIQUE
);


-- E02: POKEMON

CREATE TABLE pokemon (
    id_pokemon        SERIAL PRIMARY KEY,
    apodo             VARCHAR(50),
    id_especie        INT NOT NULL REFERENCES especie(id_especie),
    id_entrenador     INT NOT NULL REFERENCES entrenador(id_entrenador),
    nivel             INT NOT NULL DEFAULT 1 CHECK (nivel BETWEEN 1 AND 100),
    naturaleza        VARCHAR(50),
    estado_salud      VARCHAR(30) NOT NULL DEFAULT 'Sano'
                          CHECK (estado_salud IN ('Sano','Herido','EnTratamiento','EnObservacion','Recuperado')),
    fecha_captura     DATE,
    genero            CHAR(1) CHECK (genero IN ('M','F','N'))
);

-- E06: CITA_MEDICA

CREATE TABLE cita_medica (
    id_cita             SERIAL PRIMARY KEY,
    id_personal         INT NOT NULL REFERENCES personal_medico(id_personal),
    fecha_hora_ingreso  TIMESTAMP NOT NULL DEFAULT NOW(),
    fecha_hora_alta     TIMESTAMP,
    motivo_consulta     TEXT,
    estado              VARCHAR(30) NOT NULL DEFAULT 'EnProceso'
                            CHECK (estado IN ('EnProceso','Finalizada','Cancelada')),
    CONSTRAINT chk_cita_fechas CHECK (fecha_hora_alta IS NULL OR fecha_hora_alta >= fecha_hora_ingreso)
);


-- R07: DETALLE_CITA (NM entre POKEMON y CITA_MEDICA)

CREATE TABLE detalle_cita (
    id_pokemon        INT NOT NULL REFERENCES pokemon(id_pokemon)    ON DELETE CASCADE,
    id_cita           INT NOT NULL REFERENCES cita_medica(id_cita)   ON DELETE CASCADE,
    es_motivo_principal BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (id_pokemon, id_cita)
);


-- E07: DIAGNOSTICO
CREATE TABLE diagnostico (
    id_diagnostico      SERIAL PRIMARY KEY,
    id_cita             INT NOT NULL REFERENCES cita_medica(id_cita),
    id_pokemon          INT NOT NULL REFERENCES pokemon(id_pokemon),
    descripcion_dolencia TEXT NOT NULL,
    gravedad            VARCHAR(20) NOT NULL CHECK (gravedad IN ('Leve','Moderado','Grave','Crítico')),
    observaciones       TEXT,
    fecha_diagnostico   DATE NOT NULL DEFAULT CURRENT_DATE
);


-- E08: TRATAMIENTO
CREATE TABLE tratamiento (
    id_tratamiento              SERIAL PRIMARY KEY,
    id_diagnostico              INT NOT NULL REFERENCES diagnostico(id_diagnostico),
    nombre_tratamiento          VARCHAR(100) NOT NULL,
    descripcion                 TEXT,
    duracion_estimada_minutos   INT CHECK (duracion_estimada_minutos > 0),
    costo_pokedolares           DECIMAL(8,2) CHECK (costo_pokedolares >= 0)
);


-- E09: OBJETO_MEDICO
CREATE TABLE objeto_medico (
    id_objeto       SERIAL PRIMARY KEY,
    nombre_objeto   VARCHAR(50) NOT NULL UNIQUE,
    tipo_objeto     VARCHAR(30) NOT NULL CHECK (tipo_objeto IN ('Pocion','Baya','Medicina','Revivir','Antidoto','Otro')),
    descripcion     TEXT,
    stock_actual    INT NOT NULL DEFAULT 0 CHECK (stock_actual >= 0),
    stock_minimo    INT NOT NULL DEFAULT 5  CHECK (stock_minimo >= 0),
    costo_unitario  DECIMAL(6,2) NOT NULL CHECK (costo_unitario >= 0)
);


-- R10: TRATAMIENTO_OBJETO (NM entre TRATAMIENTO y OBJETO_MEDICO)
CREATE TABLE tratamiento_objeto (
    id_tratamiento  INT NOT NULL REFERENCES tratamiento(id_tratamiento)   ON DELETE CASCADE,
    id_objeto       INT NOT NULL REFERENCES objeto_medico(id_objeto)      ON DELETE RESTRICT,
    cantidad_usada  INT NOT NULL DEFAULT 1 CHECK (cantidad_usada > 0),
    PRIMARY KEY (id_tratamiento, id_objeto)
);


-- R11: HISTORIAL_OCUPACION (NM entre POKEMON y HABITACION)
CREATE TABLE historial_ocupacion (
    id_pokemon      INT NOT NULL REFERENCES pokemon(id_pokemon)    ON DELETE CASCADE,
    id_habitacion   INT NOT NULL REFERENCES habitacion(id_habitacion),
    fecha_ingreso   TIMESTAMP NOT NULL,
    fecha_salida    TIMESTAMP,
    PRIMARY KEY (id_pokemon, id_habitacion, fecha_ingreso),
    CONSTRAINT chk_ocupacion_fechas CHECK (fecha_salida IS NULL OR fecha_salida >= fecha_ingreso)
);


-- TRIGGER: decrementar stock al insertar en tratamiento_objeto
CREATE OR REPLACE FUNCTION fn_descontar_stock()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE objeto_medico
    SET stock_actual = stock_actual - NEW.cantidad_usada
    WHERE id_objeto = NEW.id_objeto;

    IF (SELECT stock_actual FROM objeto_medico WHERE id_objeto = NEW.id_objeto) < 0 THEN
        RAISE EXCEPTION 'Stock insuficiente para el objeto id=%', NEW.id_objeto;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_descontar_stock
AFTER INSERT ON tratamiento_objeto
FOR EACH ROW EXECUTE FUNCTION fn_descontar_stock();


-- ============================================================
-- 4.2. CARGA DE DATOS(con datos reales)

-- TIPOS ELEMENTALES (18 tipos, gen 1-2 relevantes)

INSERT INTO tipo_elemental (nombre_tipo, color_representativo, descripcion) VALUES
  ('Normal',   '#A8A878', 'Tipo básico sin ventajas especiales'),
  ('Fuego',    '#F08030', 'Pokémon con ataques de llamas'),
  ('Agua',     '#6890F0', 'Pokémon acuáticos y de lluvia'),
  ('Planta',   '#78C850', 'Pokémon de naturaleza y hojas'),
  ('Eléctrico','#F8D030', 'Pokémon con electricidad'),
  ('Hielo',    '#98D8D8', 'Pokémon del frío y nieve'),
  ('Lucha',    '#C03028', 'Pokémon de artes marciales'),
  ('Veneno',   '#A040A0', 'Pokémon tóxicos'),
  ('Tierra',   '#E0C068', 'Pokémon de la tierra'),
  ('Volador',  '#A890F0', 'Pokémon aéreos'),
  ('Psíquico', '#F85888', 'Pokémon con poderes mentales'),
  ('Bicho',    '#A8B820', 'Pokémon insectos'),
  ('Roca',     '#B8A038', 'Pokémon de piedra'),
  ('Fantasma', '#705898', 'Pokémon espectrales'),
  ('Dragón',   '#7038F8', 'Pokémon de tipo dragón'),
  ('Siniestro','#705848', 'Pokémon de la oscuridad'),
  ('Acero',    '#B8B8D0', 'Pokémon metálicos'),
  ('Veneno',   '#A040A0', 'Pokémon tóxicos') -- evitar duplicado: se ignora
ON CONFLICT (nombre_tipo) DO NOTHING;

-- ESPECIES POKÉMON (gen 1 y 2, muestra de 20)
INSERT INTO especie (nombre_especie, descripcion, altura_promedio, peso_promedio,
    ps_base, ataque_base, defensa_base, atq_especial_base, def_especial_base, velocidad_base, generacion)
VALUES
  ('Bulbasaur',    'Pokémon semilla',           0.7,  6.9,  45, 49, 49, 65, 65, 45, 1),
  ('Ivysaur',      'Pokémon semilla (evolución)',1.0, 13.0,  60, 62, 63, 80, 80, 60, 1),
  ('Venusaur',     'Pokémon semilla (final)',   2.0, 100.0, 80, 82, 83,100,100, 80, 1),
  ('Charmander',   'Pokémon lagartija',         0.6,  8.5,  39, 52, 43, 60, 50, 65, 1),
  ('Charmeleon',   'Pokémon llama',             1.1, 19.0,  58, 64, 58, 80, 65, 80, 1),
  ('Charizard',    'Pokémon llama (final)',      1.7, 90.5,  78, 84, 78,109, 85,100, 1),
  ('Squirtle',     'Pokémon tortuguita',        0.5,  9.0,  44, 48, 65, 50, 64, 43, 1),
  ('Wartortle',    'Pokémon tortuga',           1.0, 22.5,  59, 63, 80, 65, 80, 58, 1),
  ('Blastoise',    'Pokémon marisco (final)',   1.6, 85.5,  79, 83,100, 85,105, 78, 1),
  ('Pikachu',      'Pokémon ratón eléctrico',   0.4,  6.0,  35, 55, 40, 50, 50, 90, 1),
  ('Raichu',       'Pokémon ratón (evolución)', 0.8, 30.0,  60, 90, 55, 90, 80,110, 1),
  ('Clefairy',     'Pokémon hada',              0.6,  7.5,  70, 45, 48, 60, 65, 35, 1),
  ('Jigglypuff',   'Pokémon globo',             0.5,  5.5, 115, 45, 20, 45, 25, 20, 1),
  ('Meowth',       'Pokémon gato rasguño',      0.4,  4.2,  40, 45, 35, 40, 40, 90, 1),
  ('Psyduck',      'Pokémon pato',              0.8, 19.6,  50, 52, 48, 65, 50, 55, 1),
  ('Eevee',        'Pokémon evolución',         0.3,  6.5,  55, 55, 50, 45, 65, 55, 1),
  ('Vaporeon',     'Pokémon burbuja (Eevee evo)',1.0, 29.0, 130, 65, 60,110, 95, 65, 1),
  ('Snorlax',      'Pokémon durmiente',         2.1,460.0, 160,110, 65, 65,110, 30, 1),
  ('Chikorita',    'Pokémon hoja (gen2)',        0.9,  6.4,  45, 49, 65, 49, 65, 45, 2),
  ('Cyndaquil',    'Pokémon musaraña (gen2)',   0.5,  7.9,  39, 52, 43, 60, 50, 65, 2);


-- ESPECIE_TIPO
INSERT INTO especie_tipo (id_especie, id_tipo, es_tipo_primario)
SELECT e.id_especie, t.id_tipo, TRUE
FROM especie e, tipo_elemental t
WHERE (e.nombre_especie = 'Bulbasaur'  AND t.nombre_tipo = 'Planta')
   OR (e.nombre_especie = 'Ivysaur'    AND t.nombre_tipo = 'Planta')
   OR (e.nombre_especie = 'Venusaur'   AND t.nombre_tipo = 'Planta')
   OR (e.nombre_especie = 'Charmander' AND t.nombre_tipo = 'Fuego')
   OR (e.nombre_especie = 'Charmeleon' AND t.nombre_tipo = 'Fuego')
   OR (e.nombre_especie = 'Charizard'  AND t.nombre_tipo = 'Fuego')
   OR (e.nombre_especie = 'Squirtle'   AND t.nombre_tipo = 'Agua')
   OR (e.nombre_especie = 'Wartortle'  AND t.nombre_tipo = 'Agua')
   OR (e.nombre_especie = 'Blastoise'  AND t.nombre_tipo = 'Agua')
   OR (e.nombre_especie = 'Pikachu'    AND t.nombre_tipo = 'Eléctrico')
   OR (e.nombre_especie = 'Raichu'     AND t.nombre_tipo = 'Eléctrico')
   OR (e.nombre_especie = 'Clefairy'   AND t.nombre_tipo = 'Normal')
   OR (e.nombre_especie = 'Jigglypuff' AND t.nombre_tipo = 'Normal')
   OR (e.nombre_especie = 'Meowth'     AND t.nombre_tipo = 'Normal')
   OR (e.nombre_especie = 'Psyduck'    AND t.nombre_tipo = 'Agua')
   OR (e.nombre_especie = 'Eevee'      AND t.nombre_tipo = 'Normal')
   OR (e.nombre_especie = 'Vaporeon'   AND t.nombre_tipo = 'Agua')
   OR (e.nombre_especie = 'Snorlax'    AND t.nombre_tipo = 'Normal')
   OR (e.nombre_especie = 'Chikorita'  AND t.nombre_tipo = 'Planta')
   OR (e.nombre_especie = 'Cyndaquil'  AND t.nombre_tipo = 'Fuego')
ON CONFLICT DO NOTHING;

-- Tipos secundarios
INSERT INTO especie_tipo (id_especie, id_tipo, es_tipo_primario)
SELECT e.id_especie, t.id_tipo, FALSE
FROM especie e, tipo_elemental t
WHERE (e.nombre_especie = 'Bulbasaur'  AND t.nombre_tipo = 'Veneno')
   OR (e.nombre_especie = 'Ivysaur'    AND t.nombre_tipo = 'Veneno')
   OR (e.nombre_especie = 'Venusaur'   AND t.nombre_tipo = 'Veneno')
   OR (e.nombre_especie = 'Charizard'  AND t.nombre_tipo = 'Volador')
ON CONFLICT DO NOTHING;


-- EVOLUCIONES
INSERT INTO evolucion (id_especie_base, id_especie_evol, metodo_evolucion, nivel_requerido, objeto_requerido)
SELECT b.id_especie, e.id_especie, metodo, nivel, obj
FROM (VALUES
  ('Bulbasaur',  'Ivysaur',    'Nivel', 16,   NULL),
  ('Ivysaur',    'Venusaur',   'Nivel', 32,   NULL),
  ('Charmander', 'Charmeleon', 'Nivel', 16,   NULL),
  ('Charmeleon', 'Charizard',  'Nivel', 36,   NULL),
  ('Squirtle',   'Wartortle',  'Nivel', 16,   NULL),
  ('Wartortle',  'Blastoise',  'Nivel', 36,   NULL),
  ('Pikachu',    'Raichu',     'Piedra', NULL, 'Piedra Trueno'),
  ('Eevee',      'Vaporeon',   'Piedra', NULL, 'Piedra Agua')
) AS v(base, evol, metodo, nivel, obj)
JOIN especie b ON b.nombre_especie = v.base
JOIN especie e ON e.nombre_especie = v.evol
ON CONFLICT DO NOTHING;


-- PERSONAL MÉDICO
INSERT INTO personal_medico (nombre, apellido, cargo, turno, fecha_contratacion, telefono) VALUES
  ('Joy',        'Kanto',     'Enfermera',   'Mañana', '2020-03-01', '555-0101'),
  ('Joy',        'Johto',     'Enfermera',   'Tarde',  '2021-06-15', '555-0102'),
  ('Oak',        'Samuel',    'Doctor',      'Mañana', '2015-01-10', '555-0103'),
  ('Fuji',       'Takeshi',   'Especialista','Noche',  '2018-09-20', '555-0104'),
  ('Akihabara',  'Rinta',     'Doctor',      'Tarde',  '2022-04-01', '555-0105'),
  ('Mimosa',     'Elena',     'Enfermera',   'Noche',  '2023-01-08', '555-0106'),
  ('Straton',    'Marcus',    'Doctor',      'Mañana', '2019-07-22', '555-0107'),
  ('Joy',        'Sinnoh',    'Enfermera',   'Tarde',  '2024-02-14', '555-0108'),
  ('Lund',       'Petra',     'Especialista','Mañana', '2017-11-03', '555-0109'),
  ('Kris',       'Daiki',     'Doctor',      'Noche',  '2020-05-30', '555-0110');

-- HABITACIONES
INSERT INTO habitacion (numero_habitacion, tipo, capacidad, estado) VALUES
  ('H-01', 'General',            1, 'Disponible'),
  ('H-02', 'General',            1, 'Disponible'),
  ('H-03', 'General',            1, 'Ocupada'),
  ('H-04', 'General',            1, 'Disponible'),
  ('H-05', 'General',            1, 'Disponible'),
  ('H-06', 'CuidadosIntensivos', 1, 'Ocupada'),
  ('H-07', 'CuidadosIntensivos', 1, 'Disponible'),
  ('H-08', 'Aislamiento',        1, 'Mantenimiento'),
  ('H-09', 'Aislamiento',        1, 'Disponible'),
  ('H-10', 'General',            1, 'Disponible');


-- OBJETOS MÉDICOS
INSERT INTO objeto_medico (nombre_objeto, tipo_objeto, descripcion, stock_actual, stock_minimo, costo_unitario) VALUES
  ('Poción',          'Pocion',   'Restaura 20 PS',                    500, 50,  300.00),
  ('Súper Poción',    'Pocion',   'Restaura 60 PS',                    300, 30,  700.00),
  ('Hiper Poción',    'Pocion',   'Restaura 120 PS',                   200, 20, 1200.00),
  ('Poción Máxima',   'Pocion',   'Restaura todos los PS',             100, 10, 2500.00),
  ('Revivir',         'Revivir',  'Revive con la mitad de PS',          80, 10, 1500.00),
  ('Revivir Máximo',  'Revivir',  'Revive con todos los PS',            40,  5, 4000.00),
  ('Antídoto',        'Antidoto', 'Cura el envenenamiento',            200, 20,  100.00),
  ('Antiparalítico',  'Medicina', 'Cura la parálisis',                 150, 15,  200.00),
  ('Cura Total',      'Medicina', 'Cura cualquier estado alterado',    100, 10,  600.00),
  ('Baya Oran',       'Baya',     'Restaura 10 PS al Pokémon',         600, 60,   50.00),
  ('Baya Pecha',      'Baya',     'Cura el envenenamiento',            400, 40,   80.00),
  ('Baya Rawst',      'Baya',     'Cura la quemadura',                 350, 35,   80.00),
  ('Baya Cheri',      'Baya',     'Cura la parálisis',                 380, 38,   80.00),
  ('Baya Aspear',     'Baya',     'Cura la congelación',               200, 20,   90.00),
  ('Suero Especial',  'Medicina', 'Tratamiento antiviral avanzado',     60, 10,  950.00);


-- ENTRENADORES (15 registros)
INSERT INTO entrenador (nombre, apellido, fecha_nacimiento, region_origen, num_medallas, nivel_entrenador, telefono, email) VALUES
  ('Ash',       'Ketchum',   '2001-05-22', 'Pueblo Paleta',  8,  47, '555-1001', 'ash@pokemon.com'),
  ('Misty',     'Cerulean',  '2001-11-03', 'Ciudad Celeste', 3,  38, '555-1002', 'misty@pokemon.com'),
  ('Brock',     'Pewter',    '2000-09-15', 'Ciudad Plateada',4,  42, '555-1003', 'brock@pokemon.com'),
  ('Gary',      'Oak',       '2001-05-22', 'Pueblo Paleta',  8,  50, '555-1004', 'gary@pokemon.com'),
  ('May',       'Birch',     '2003-01-30', 'Pueblo Raíz',    5,  35, '555-1005', 'may@pokemon.com'),
  ('Dawn',      'Berlitz',   '2003-07-04', 'Villa Aurora',   0,  30, '555-1006', 'dawn@pokemon.com'),
  ('Iris',      'Opelucid',  '2002-04-17', 'Ciudad Opelúcid',2,  33, '555-1007', 'iris@pokemon.com'),
  ('Clemont',   'Lumiose',   '2002-12-01', 'Ciudad Luminalia',3, 36, '555-1008', 'clemont@pokemon.com'),
  ('Serena',    'Vaniville', '2003-03-20', 'Pueblo Malva',   0,  28, '555-1009', 'serena@pokemon.com'),
  ('Lillie',    'Aether',    '2003-06-09', 'Isla Melemele',  0,  25, '555-1010', 'lillie@pokemon.com'),
  ('Kiawe',     'Akala',     '2002-08-18', 'Isla Akala',     1,  34, '555-1011', 'kiawe@pokemon.com'),
  ('Lana',      'Seafolk',   '2002-09-24', 'Isla Melemele',  0,  27, '555-1012', 'lana@pokemon.com'),
  ('Sophocles', 'Hokulani',  '2002-11-11', 'Isla Ula-Ula',   0,  29, '555-1013', 'sophocles@pokemon.com'),
  ('Mallow',    'Lush',      '2002-12-25', 'Isla Akala',     0,  26, '555-1014', 'mallow@pokemon.com'),
  ('Red',       'Pallet',    '2000-01-08', 'Pueblo Paleta',  8,  99, '555-1015', 'red@pokemon.com');


-- POKÉMON (30 registros, 2 por entrenador aprox.)
INSERT INTO pokemon (apodo, id_especie, id_entrenador, nivel, naturaleza, estado_salud, fecha_captura, genero)
SELECT apodo, e.id_especie, t.id_entrenador, nivel, naturaleza, estado_salud, fecha_captura::DATE, genero
FROM (VALUES
  ('Pikachu',     'Pikachu',    'Ash',       'Ketchum',  45, 'Alegre',    'Sano',            '2010-04-01', 'M'),
  ('Charizard',   'Charizard',  'Ash',       'Ketchum',  62, 'Valiente',  'Recuperado',      '2010-09-15', 'M'),
  ('Starmie',     'Psyduck',    'Misty',     'Cerulean', 38, 'Modesta',   'Herido',          '2011-03-20', 'F'),
  ('Psyduck',     'Psyduck',    'Misty',     'Cerulean', 28, 'Tranquila', 'EnTratamiento',   '2011-07-05', 'M'),
  ('Onix',        'Snorlax',    'Brock',     'Pewter',   42, 'Firme',     'Sano',            '2010-11-01', 'M'),
  ('Vulpix',      'Eevee',      'Brock',     'Pewter',   35, 'Osada',     'EnObservacion',   '2012-02-14', 'F'),
  ('Blastoise',   'Blastoise',  'Gary',      'Oak',      65, 'Seria',     'Sano',            '2010-04-01', 'M'),
  ('Eevee',       'Eevee',      'Gary',      'Oak',      30, 'Tímida',    'Sano',            '2012-05-01', 'F'),
  ('Venusaur',    'Venusaur',   'May',       'Birch',    55, 'Tranquila', 'Recuperado',      '2013-08-10', 'F'),
  ('Beautifly',   'Chikorita',  'May',       'Birch',    30, 'Alegre',    'Herido',          '2013-11-22', 'F'),
  ('Piplup',      'Squirtle',   'Dawn',      'Berlitz',  30, 'Modest',    'EnTratamiento',   '2014-01-15', 'F'),
  ('Buneary',     'Clefairy',   'Dawn',      'Berlitz',  25, 'Tímida',    'Sano',            '2014-04-01', 'F'),
  ('Dragonite',   'Charizard',  'Iris',      'Opelucid', 55, 'Naive',     'Sano',            '2014-09-09', 'M'),
  ('Emolga',      'Raichu',     'Iris',      'Opelucid', 35, 'Impish',    'Herido',          '2015-02-28', 'F'),
  ('Heliolisk',   'Pikachu',    'Clemont',   'Lumiose',  40, 'Timid',     'Sano',            '2015-06-17', 'M'),
  ('Chespin',     'Chikorita',  'Clemont',   'Lumiose',  28, 'Rash',      'EnTratamiento',   '2015-10-31', 'M'),
  ('Fennekin',    'Cyndaquil',  'Serena',    'Vaniville',25, 'Gentle',    'Sano',            '2016-01-20', 'F'),
  ('Pancham',     'Meowth',     'Serena',    'Vaniville',22, 'Jolly',     'Herido',          '2016-05-05', 'M'),
  ('Snowy',       'Jigglypuff', 'Lillie',    'Aether',   20, 'Calm',      'EnObservacion',   '2016-11-18', 'F'),
  ('Comfey',      'Clefairy',   'Lillie',    'Aether',   18, 'Bold',      'Sano',            '2017-03-07', 'F'),
  ('Turtonator',  'Charizard',  'Kiawe',     'Akala',    48, 'Brave',     'Herido',          '2017-07-04', 'M'),
  ('Marowak',     'Snorlax',    'Kiawe',     'Akala',    40, 'Adamant',   'Sano',            '2017-09-21', 'M'),
  ('Popplio',     'Squirtle',   'Lana',      'Seafolk',  22, 'Quiet',     'EnTratamiento',   '2017-12-01', 'F'),
  ('Sandy',       'Psyduck',    'Lana',      'Seafolk',  18, 'Naive',     'Sano',            '2018-02-10', 'F'),
  ('Togedemaru',  'Raichu',     'Sophocles', 'Hokulani', 30, 'Jolly',     'Herido',          '2018-04-22', 'M'),
  ('Vikavolt',    'Pikachu',    'Sophocles', 'Hokulani', 35, 'Modest',    'Sano',            '2018-06-15', 'M'),
  ('Tsareena',    'Venusaur',   'Mallow',    'Lush',     38, 'Bold',      'Sano',            '2018-09-01', 'F'),
  ('Bounsweet',   'Chikorita',  'Mallow',    'Lush',     15, 'Calm',      'EnObservacion',   '2018-11-30', 'F'),
  ('Espeon',      'Vaporeon',   'Red',       'Pallet',   80, 'Timid',     'Sano',            '2008-06-01', 'M'),
  ('Snorlax',     'Snorlax',    'Red',       'Pallet',   75, 'Relaxed',   'Sano',            '2009-01-01', 'M')
) AS v(apodo, nombre_especie, nombre_ent, apellido_ent, nivel, naturaleza, estado_salud, fecha_captura, genero)
JOIN especie e ON e.nombre_especie = v.nombre_especie
JOIN entrenador t ON t.nombre = v.nombre_ent AND t.apellido = v.apellido_ent;


-- CITAS MÉDICAS (20 registros)
INSERT INTO cita_medica (id_personal, fecha_hora_ingreso, fecha_hora_alta, motivo_consulta, estado) VALUES
  (1, '2026-01-05 08:00', '2026-01-05 09:30', 'Herida de combate',             'Finalizada'),
  (2, '2026-01-10 14:00', '2026-01-10 15:00', 'Quemadura por fuego',           'Finalizada'),
  (3, '2026-01-15 09:00', '2026-01-15 11:00', 'Envenenamiento',                'Finalizada'),
  (1, '2026-01-20 08:30', '2026-01-20 10:00', 'Parálisis por rayo',            'Finalizada'),
  (4, '2026-02-01 22:00', '2026-02-02 06:00', 'Traumatismo grave',             'Finalizada'),
  (2, '2026-02-05 15:00', '2026-02-05 16:30', 'Resfriado común',               'Finalizada'),
  (5, '2026-02-10 14:00', '2026-02-10 18:00', 'Congelación en extremidades',   'Finalizada'),
  (3, '2026-02-20 10:00', '2026-02-20 12:00', 'Fatiga extrema post-combate',   'Finalizada'),
  (1, '2026-03-01 08:00', '2026-03-01 09:00', 'Control de rutina',             'Finalizada'),
  (6, '2026-03-05 20:00', '2026-03-06 08:00', 'Herida profunda',               'Finalizada'),
  (2, '2026-03-10 13:00', '2026-03-11 09:00', 'Estado crítico desconocido',    'Finalizada'),
  (4, '2026-03-15 21:30', '2026-03-16 07:00', 'Sobredosis de objeto curativo', 'Finalizada'),
  (1, '2026-04-01 09:00', '2026-04-01 10:30', 'Contusión leve',                'Finalizada'),
  (3, '2026-04-05 10:00', '2026-04-05 11:00', 'Alergia a bayas',               'Finalizada'),
  (5, '2026-04-10 15:00', '2026-04-10 17:00', 'Revisión post-evolución',       'Finalizada'),
  (2, '2026-04-15 14:30', '2026-04-15 15:30', 'Fiebre alta',                   'Finalizada'),
  (7, '2026-05-01 09:00', '2026-05-01 10:00', 'Quemadura leve',                'Finalizada'),
  (1, '2026-05-05 08:00', '2026-05-05 09:30', 'Chequeo general',               'Finalizada'),
  (3, '2026-05-10 11:00', '2026-05-10 12:30', 'Luxación',                      'Finalizada'),
  (6, '2026-05-15 20:00', '2026-05-16 07:00', 'Intoxicación por veneno',       'Finalizada');


-- DETALLE_CITA (pokémon involucrados en cada cita)
INSERT INTO detalle_cita (id_pokemon, id_cita, es_motivo_principal)
VALUES
  (1,  1, TRUE),   -- Pikachu en cita 1
  (2,  2, TRUE),   -- Charizard en cita 2
  (3,  3, TRUE),   -- Starmie en cita 3
  (4,  3, FALSE),  -- Psyduck también en cita 3
  (5,  4, TRUE),
  (6,  5, TRUE),
  (7,  6, TRUE),
  (8,  7, TRUE),
  (9,  8, TRUE),
  (10, 9, TRUE),
  (11,10, TRUE),
  (12,11, TRUE),
  (13,12, TRUE),
  (14,13, TRUE),
  (15,14, TRUE),
  (16,15, TRUE),
  (17,16, TRUE),
  (18,17, TRUE),
  (19,18, TRUE),
  (20,19, TRUE),
  (21,20, TRUE),
  (1,  9, FALSE);


-- DIAGNÓSTICOS
INSERT INTO diagnostico (id_cita, id_pokemon, descripcion_dolencia, gravedad, observaciones, fecha_diagnostico)
VALUES
  (1,  1,  'Cortes y contusiones por combate',          'Leve',     'Sin complicaciones',              '2026-01-05'),
  (2,  2,  'Quemaduras de segundo grado',               'Moderado', 'Requiere ungüento curativo',      '2026-01-10'),
  (3,  3,  'Envenenamiento por Arbok',                  'Grave',    'Antiveneno aplicado de urgencia', '2026-01-15'),
  (3,  4,  'Trauma por combate',                        'Leve',     'Pokémon desorientado',            '2026-01-15'),
  (4,  5,  'Parálisis total por descarga eléctrica',    'Moderado', 'Antiparalítico administrado',     '2026-01-20'),
  (5,  6,  'Traumatismo craneoencefálico leve',         'Grave',    'Observación nocturna recomendada','2026-02-01'),
  (6,  7,  'Resfriado con fiebre moderada',             'Leve',     'Reposo y bayas Rawst',            '2026-02-05'),
  (7,  8,  'Congelación parcial de cola',               'Moderado', 'Calefacción y baya Aspear',       '2026-02-10'),
  (8,  9,  'Fatiga severa y PS mínimos',                'Grave',    'Poción máxima necesaria',         '2026-02-20'),
  (9, 10,  'Sin patología detectada - control',         'Leve',     'Todo normal',                     '2026-03-01'),
  (10,11,  'Herida profunda en pata delantera',         'Grave',    'Sutura y vendaje aplicados',      '2026-03-05'),
  (11,12,  'Estado confusional severo',                 'Crítico',  'Causa aún bajo investigación',    '2026-03-10'),
  (12,13,  'Reacción adversa a Revivir',                'Moderado', 'Se redujo dosis en futuros trat.','2026-03-15'),
  (13,14,  'Contusión en ala izquierda',                'Leve',     'Inmovilización temporal',         '2026-04-01'),
  (14,15,  'Alergia cutánea a baya Oran',               'Leve',     'Cambio de tratamiento',           '2026-04-05'),
  (15,16,  'Estrés post-evolutivo',                     'Leve',     'Pokémon recién evolucionado',     '2026-04-10'),
  (16,17,  'Fiebre alta (41°C)',                        'Moderado', 'Bajar temperatura con bayas',     '2026-04-15'),
  (17,18,  'Quemadura superficial en extremidades',     'Leve',     'Baya Rawst y reposo',             '2026-05-01'),
  (18,19,  'Sin patología - chequeo preventivo',        'Leve',     'Pokémon en buen estado general',  '2026-05-05'),
  (19,20,  'Luxación de articulación trasera',          'Moderado', 'Inmovilización 48h',              '2026-05-10'),
  (20,21,  'Intoxicación grave por veneno de Arbok',    'Crítico',  'UCI requerida',                   '2026-05-15');


-- TRATAMIENTOS
INSERT INTO tratamiento (id_diagnostico, nombre_tratamiento, descripcion, duracion_estimada_minutos, costo_pokedolares)
VALUES
  (1,  'Cura básica de heridas',     'Aplicación de Poción y vendaje',                   30,   300.00),
  (2,  'Tratamiento de quemaduras',  'Ungüento + Hiper Poción + reposo',                 90,  1500.00),
  (3,  'Antiveneno de emergencia',   'Antídoto + Cura Total + suero especial',           60,  1700.00),
  (4,  'Recuperación post-trauma',   'Poción + reposo 24h',                              60,   300.00),
  (5,  'Terapia antiparalítica',     'Antiparalítico + Súper Poción',                    45,   900.00),
  (6,  'UCI neurológica',            'Observación + Revivir preventivo',                 480, 4000.00),
  (7,  'Tratamiento resfriado',      'Baya Rawst + Poción + reposo',                     30,   380.00),
  (8,  'Descongelación terapéutica', 'Baya Aspear + calor controlado',                   120,  170.00),
  (9,  'Recarga total de PS',        'Poción Máxima + Poción Máxima',                    20,  5000.00),
  (10, 'Chequeo sin tratamiento',    'Solo revisión médica',                             10,     0.00),
  (11, 'Sutura y recuperación',      'Cura Total + Súper Poción + vendaje',              180, 1900.00),
  (12, 'Tratamiento crítico',        'Suero Especial + observación intensiva',           600, 2500.00),
  (13, 'Manejo de reacción adversa', 'Baya Oran + reducción de dosis',                   60,   450.00),
  (14, 'Inmovilización alar',        'Vendaje + Poción',                                 90,   300.00),
  (15, 'Cambio antihistamínico',     'Cura Total en lugar de baya',                      30,   600.00),
  (16, 'Terapia evolutiva',          'Reposo + Poción + monitoreo',                      120,  300.00),
  (17, 'Control de fiebre',          'Baya Rawst + Baya Oran + Poción',                  45,   430.00),
  (18, 'Cura de quemadura leve',     'Baya Rawst + reposo',                              30,    80.00),
  (19, 'Revisión preventiva',        'Sin medicación',                                   15,     0.00),
  (20, 'Inmovilización articular',   'Vendaje compresivo + Súper Poción',                180,  700.00),
  (21, 'UCI por intoxicación',       'Antídoto máximo + Suero Especial + Revivir Max',  720, 6450.00);


-- TRATAMIENTO_OBJETO (uso de objetos por tratamiento)
-- (trigger descontará stock automáticamente)
INSERT INTO tratamiento_objeto (id_tratamiento, id_objeto, cantidad_usada) VALUES
  (1,  1,  1),  -- Poción
  (2,  3,  2),  -- Hiper Poción x2
  (3,  7,  1),  -- Antídoto
  (3,  9,  1),  -- Cura Total
  (3,  15, 1),  -- Suero Especial
  (4,  1,  1),  -- Poción
  (5,  8,  1),  -- Antiparalítico
  (5,  2,  1),  -- Súper Poción
  (6,  5,  1),  -- Revivir
  (7,  12, 1),  -- Baya Rawst
  (7,  1,  1),  -- Poción
  (8,  14, 2),  -- Baya Aspear x2
  (9,  4,  2),  -- Poción Máxima x2
  (11, 9,  1),  -- Cura Total
  (11, 2,  1),  -- Súper Poción
  (12, 15, 2),  -- Suero Especial x2
  (13, 10, 3),  -- Baya Oran x3
  (14, 1,  1),  -- Poción
  (15, 9,  1),  -- Cura Total
  (16, 1,  1),  -- Poción
  (17, 12, 1),  -- Baya Rawst
  (17, 10, 2),  -- Baya Oran x2
  (17, 1,  1),  -- Poción
  (18, 12, 1),  -- Baya Rawst
  (20, 2,  1),  -- Súper Poción
  (21, 7,  2),  -- Antídoto x2
  (21, 15, 1),  -- Suero Especial
  (21, 6,  1);  -- Revivir Máximo


-- HISTORIAL DE OCUPACIÓN
INSERT INTO historial_ocupacion (id_pokemon, id_habitacion, fecha_ingreso, fecha_salida)
VALUES
  (6,  6, '2026-02-01 22:00', '2026-02-03 10:00'),
  (8,  7, '2026-02-10 14:00', '2026-02-12 09:00'),
  (9,  1, '2026-02-20 10:00', '2026-02-21 08:00'),
  (11, 2, '2026-03-05 20:00', '2026-03-07 11:00'),
  (12, 6, '2026-03-10 13:00', '2026-03-12 09:00'),
  (19, 3, '2026-05-05 08:00', '2026-05-06 10:00'),
  (21, 6, '2026-05-15 20:00', '2026-05-18 08:00'),
  (3,  9, '2026-01-15 09:00', '2026-01-17 10:00'),
  (4,  4, '2026-01-15 09:00', '2026-01-16 08:00'),
  (5,  5, '2026-01-20 08:30', '2026-01-21 10:00');