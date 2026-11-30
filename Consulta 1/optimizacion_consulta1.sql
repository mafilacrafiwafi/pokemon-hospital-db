--consulta1: Historial clínico de Psyduck (con índices)


--VACUUM analyze
SET search_path TO hospital_pokemon;


SELECT
    p.id_pokemon,
    p.apodo,
    e.nombre_especie,
    ent.nombre || ' ' || ent.apellido AS entrenador,
    cm.fecha_hora_ingreso,
    cm.motivo_consulta,
    cm.estado,
    d.descripcion_dolencia,
    d.gravedad,
    t.nombre_tratamiento,
    t.duracion_estimada_minutos,
    t.costo_pokedolares,
    om.nombre_objeto,
    to2.cantidad_usada
FROM pokemon p
JOIN especie e               ON e.id_especie        = p.id_especie
JOIN entrenador ent          ON ent.id_entrenador   = p.id_entrenador
JOIN detalle_cita dc         ON dc.id_pokemon       = p.id_pokemon
JOIN cita_medica cm          ON cm.id_cita          = dc.id_cita
JOIN diagnostico d           ON d.id_cita           = cm.id_cita
                            AND d.id_pokemon        = p.id_pokemon
JOIN tratamiento t           ON t.id_diagnostico    = d.id_diagnostico
JOIN tratamiento_objeto to2  ON to2.id_tratamiento  = t.id_tratamiento
JOIN objeto_medico om        ON om.id_objeto        = to2.id_objeto
WHERE p.id_pokemon = 4
ORDER BY cm.fecha_hora_ingreso;


-- CREAR ÍNDICES
DROP INDEX IF EXISTS idx_pokemon_id_especie;
DROP INDEX IF EXISTS idx_detalle_cita_pokemon;
DROP INDEX IF EXISTS idx_diagnostico_cita_pokemon;
DROP INDEX IF EXISTS idx_tratamiento_diagnostico;
DROP INDEX IF EXISTS idx_tratamiento_objeto_trat;

CREATE INDEX idx_pokemon_id_especie        ON pokemon       USING HASH (id_pokemon);
CREATE INDEX idx_detalle_cita_pokemon      ON detalle_cita  USING HASH (id_pokemon);
CREATE INDEX idx_diagnostico_cita_pokemon  ON diagnostico   USING HASH (id_pokemon);
CREATE INDEX idx_tratamiento_diagnostico   ON tratamiento   USING HASH (id_diagnostico);
CREATE INDEX idx_tratamiento_objeto_trat   ON tratamiento_objeto USING HASH (id_tratamiento);


-- MEDICIÓN DE TIEMPO (con índices)
EXPLAIN ANALYZE
SELECT
    p.id_pokemon,
    p.apodo,
    e.nombre_especie,
    ent.nombre || ' ' || ent.apellido AS entrenador,
    cm.fecha_hora_ingreso,
    cm.motivo_consulta,
    cm.estado,
    d.descripcion_dolencia,
    d.gravedad,
    t.nombre_tratamiento,
    t.duracion_estimada_minutos,
    t.costo_pokedolares,
    om.nombre_objeto,
    to2.cantidad_usada
FROM pokemon p
JOIN especie e               ON e.id_especie        = p.id_especie
JOIN entrenador ent          ON ent.id_entrenador   = p.id_entrenador
JOIN detalle_cita dc         ON dc.id_pokemon       = p.id_pokemon
JOIN cita_medica cm          ON cm.id_cita          = dc.id_cita
JOIN diagnostico d           ON d.id_cita           = cm.id_cita
                            AND d.id_pokemon        = p.id_pokemon
JOIN tratamiento t           ON t.id_diagnostico    = d.id_diagnostico
JOIN tratamiento_objeto to2  ON to2.id_tratamiento  = t.id_tratamiento
JOIN objeto_medico om        ON om.id_objeto        = to2.id_objeto
WHERE p.id_pokemon = 4
ORDER BY cm.fecha_hora_ingreso;
