--consulta1: Historial clínico de Psyduck (sin índices)
--VACUUM analyze
SET search_path TO hospital_pokemon;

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
WHERE p.id_pokemon = 4   -- el id del pokemon espesifico,, idice HASH
ORDER BY cm.fecha_hora_ingreso;