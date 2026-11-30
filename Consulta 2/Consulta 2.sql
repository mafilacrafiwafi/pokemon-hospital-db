--Consulta 2: 
EXPLAIN ANALYZE
SELECT
    e.id_entrenador,
    e.nombre || ' ' || e.apellido AS entrenador,
    COUNT(DISTINCT p.id_pokemon) AS total_pokemon_atendidos,
    COUNT(t.id_tratamiento) AS total_tratamientos,
    SUM(t.costo_pokedolares) AS gasto_total
FROM entrenador e
JOIN pokemon p
    ON p.id_entrenador = e.id_entrenador
JOIN diagnostico d
    ON d.id_pokemon = p.id_pokemon
JOIN tratamiento t
    ON t.id_diagnostico = d.id_diagnostico
WHERE p.id_entrenador BETWEEN 1 AND 1000
GROUP BY
    e.id_entrenador,
    e.nombre,
    e.apellido
ORDER BY gasto_total DESC
LIMIT 10;