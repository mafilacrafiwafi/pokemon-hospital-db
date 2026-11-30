-- ============================================================
-- GENERACIÓN MASIVA DE DATOS - Hospital Pokémon
-- Objetivo: 1,000,000 registros en tablas principales
-- Ejecutar DESPUÉS de tu script original de creación (hito2)
-- ============================================================

SET search_path TO hospital_pokemon;

-- ============================================================
-- 1. ENTRENADORES (1,000,000)
-- ============================================================
INSERT INTO entrenador (nombre, apellido, fecha_nacimiento, region_origen, num_medallas, nivel_entrenador, telefono, email)
SELECT
    'Entrenador_' || i,
    'Apellido_'   || i,
    DATE '1985-01-01' + (random() * 7300)::INT,
    (ARRAY['Kanto','Johto','Hoenn','Sinnoh','Unova','Kalos','Alola','Galar'])[ceil(random()*8)::INT],
    floor(random() * 9)::SMALLINT,
    floor(random() * 99 + 1)::SMALLINT,
    '5' || lpad(i::TEXT, 8, '0'),
    'entrenador' || i || '@pokemon.com'
FROM generate_series(1, 1000000) AS i;

-- ============================================================
-- 2. POKÉMON (1,000,000)
-- ============================================================
INSERT INTO pokemon (apodo, id_especie, id_entrenador, nivel, naturaleza, estado_salud, fecha_captura, genero)
SELECT
    (ARRAY['Rayo','Llama','Cascada','Hoja','Tormenta','Hielo','Sombra','Roca','Viento','Chispa',
           'Furia','Tierra','Cristal','Brillo','Noche','Alba','Trueno','Marea','Volcán','Niebla',
           'Veneno','Garra','Espina','Fénix','Flor','Diente','Escudo','Lanza','Ola','Fuego']
    )[ceil(random()*30)::INT] || '_' || i,
    (MOD(i, 20) + 1),         -- Asigna especies del 1 al 20 secuencialmente
    (MOD(i, 1000000) + 1),    -- Asigna a los entrenadores recién creados
    floor(random() * 99 + 1)::INT,
    (ARRAY['Alegre','Tranquila','Firme','Osada','Modesta','Tímida','Valiente','Seria','Naive','Bold'])[ceil(random()*10)::INT],
    (ARRAY['Sano','Herido','EnTratamiento','EnObservacion','Recuperado'])[ceil(random()*5)::INT],
    DATE '2010-01-01' + (random() * 5000)::INT,
    (ARRAY['M','F','N'])[ceil(random()*3)::INT]
FROM generate_series(1, 1000000) AS i;

-- ============================================================
-- 3. CITAS MÉDICAS (1,000,000)
-- ============================================================
WITH base AS (
    SELECT
        i,
        TIMESTAMP '2020-01-01' + (random() * 1500)::INT * INTERVAL '1 day'
            + (random() * 23)::INT * INTERVAL '1 hour' AS ingreso
    FROM generate_series(1, 1000000) AS i
)
INSERT INTO cita_medica (id_personal, fecha_hora_ingreso, fecha_hora_alta, motivo_consulta, estado)
SELECT
    floor(random() * 10 + 1)::INT, -- Asigna directo a los 10 médicos existentes
    b.ingreso,
    b.ingreso + ((random() * 47)::INT + 1) * INTERVAL '1 hour',
    (ARRAY[
        'Herida de combate','Quemadura','Envenenamiento','Parálisis',
        'Fatiga extrema','Congelación','Control rutina','Traumatismo',
        'Alergia','Revisión post-evolución','Fiebre','Luxación',
        'Fractura','Debilitamiento severo','Intoxicación'
    ])[ceil(random()*15)::INT],
    (ARRAY['EnProceso','Finalizada','Cancelada'])[ceil(random()*3)::INT]
FROM base b;

-- ============================================================
-- 4. DETALLE_CITA (1,000,000 - Cero colisiones, mapeo directo)
-- ============================================================
INSERT INTO detalle_cita (id_pokemon, id_cita, es_motivo_principal)
SELECT
    floor(random() * 1000000 + 1)::INT, -- ID de Pokémon aleatorio
    id_cita,                            -- Toma directamente la cita que se acaba de crear
    (random() > 0.3)
FROM cita_medica
WHERE id_cita > 20 -- Solo toma las del bloque masivo
ON CONFLICT DO NOTHING;

-- ============================================================
-- 5. DIAGNÓSTICOS (1 a 1 con Detalle_Cita)
-- ============================================================
INSERT INTO diagnostico (id_cita, id_pokemon, descripcion_dolencia, gravedad, observaciones, fecha_diagnostico)
SELECT
    dc.id_cita,
    dc.id_pokemon,
    (ARRAY[
        'Cortes por combate','Quemadura de segundo grado','Envenenamiento agudo',
        'Parálisis eléctrica','Traumatismo craneal','Fatiga severa',
        'Congelación parcial','Resfriado común','Alergia cutánea',
        'Estrés post-evolutivo','Fiebre alta','Luxación articular',
        'Herida profunda','Intoxicación por veneno','Estado confusional'
    ])[ceil(random()*15)::INT],
    (ARRAY['Leve','Moderado','Grave','Crítico'])[ceil(random()*4)::INT],
    'Observación rápida generada en bulk',
    DATE '2020-01-01' + (random() * 1500)::INT
FROM detalle_cita dc
WHERE dc.id_cita > 20;

-- ============================================================
-- 6. TRATAMIENTOS (1 a 1 con Diagnósticos)
-- ============================================================
INSERT INTO tratamiento (id_diagnostico, nombre_tratamiento, descripcion, duracion_estimada_minutos, costo_pokedolares)
SELECT
    d.id_diagnostico,
    (ARRAY[
        'Cura básica','Tratamiento antiveneno','Terapia antiparalítica',
        'UCI neurológica','Descongelación','Recarga total de PS',
        'Sutura y recuperación','Control sin medicación','Inmovilización',
        'Terapia evolutiva','Control de fiebre','Cura de quemadura'
    ])[ceil(random()*12)::INT],
    'Tratamiento estándar aplicado',
    floor(random() * 480 + 10)::INT,
    round((random() * 4000 + 100)::NUMERIC, 2)
FROM diagnostico d
WHERE d.id_diagnostico > 22;

-- ============================================================
-- 7. TRATAMIENTO_OBJETO (Mapeo directo matemático)
-- ============================================================
ALTER TABLE tratamiento_objeto DISABLE TRIGGER trg_descontar_stock;

INSERT INTO tratamiento_objeto (id_tratamiento, id_objeto, cantidad_usada)
SELECT
    id_tratamiento,
    floor(random() * 15 + 1)::INT, -- Asigna directo a los 15 objetos médicos iniciales
    floor(random() * 3 + 1)::INT
FROM tratamiento
WHERE id_tratamiento > 21
ON CONFLICT DO NOTHING;

ALTER TABLE tratamiento_objeto ENABLE TRIGGER trg_descontar_stock;

-- ============================================================
-- 8. HISTORIAL OCUPACIÓN (1,000,000 generados nativamente)
-- ============================================================
WITH base_ocup AS (
    SELECT
        i,
        TIMESTAMP '2020-01-01 08:00' + (random() * 1500)::INT * INTERVAL '1 day'
            + (random() * 22)::INT * INTERVAL '1 hour' AS f_ingreso
    FROM generate_series(1, 1000000) AS i
)
INSERT INTO historial_ocupacion (id_pokemon, id_habitacion, fecha_ingreso, fecha_salida)
SELECT
    floor(random() * 1000000 + 1)::INT, -- Pokemon aleatorio
    floor(random() * 10 + 1)::INT,      -- Habitacion aleatoria (1 al 10)
    b.f_ingreso,
    b.f_ingreso + ((random() * 29)::INT + 1) * INTERVAL '1 day'
FROM base_ocup b
ON CONFLICT DO NOTHING;

-- ============================================================
-- VERIFICACIÓN FINAL
-- ============================================================
SELECT 'entrenador'          AS tabla, COUNT(*) AS total FROM entrenador
UNION ALL SELECT 'pokemon',            COUNT(*) FROM pokemon
UNION ALL SELECT 'cita_medica',        COUNT(*) FROM cita_medica
UNION ALL SELECT 'detalle_cita',       COUNT(*) FROM detalle_cita
UNION ALL SELECT 'diagnostico',        COUNT(*) FROM diagnostico
UNION ALL SELECT 'tratamiento',        COUNT(*) FROM tratamiento
UNION ALL SELECT 'tratamiento_objeto', COUNT(*) FROM tratamiento_objeto
UNION ALL SELECT 'historial_ocupacion',COUNT(*) FROM historial_ocupacion
ORDER BY total DESC;