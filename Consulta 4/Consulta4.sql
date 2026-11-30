set search_path to hospital_pokemon;
EXPLAIN ANALYZE

SELECT
    p.id_pokemon,
    p.apodo,
    e.nombre_especie,
    ent.nombre || ' ' || ent.apellido AS entrenador,
    COUNT(DISTINCT c.id_cita) AS total_hospitalizaciones,
    COUNT(DISTINCT d.descripcion_dolencia) AS total_diagnosticos_distintos,
    STRING_AGG(DISTINCT d.descripcion_dolencia, ' | ') AS historial_dolencias
FROM pokemon p
JOIN especie e ON p.id_especie = e.id_especie
JOIN entrenador ent ON p.id_entrenador = ent.id_entrenador
JOIN diagnostico d ON p.id_pokemon = d.id_pokemon
JOIN cita_medica c ON d.id_cita = c.id_cita
WHERE e.nombre_especie = 'Charizard'
  AND ent.region_origen = 'Kanto'
GROUP BY
    p.id_pokemon,
    p.apodo,
    e.nombre_especie,
    ent.nombre,
    ent.apellido
HAVING
    COUNT(DISTINCT c.id_cita) > 1
    AND COUNT(DISTINCT d.descripcion_dolencia) > 1
ORDER BY
    total_hospitalizaciones DESC,
    total_diagnosticos_distintos DESC;