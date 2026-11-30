--Consulta 1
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

--Consulta 2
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

--Consulta 3
WITH ConsumoMensual AS (
    SELECT
        TO_CHAR(d.fecha_diagnostico, 'YYYY-MM') AS mes_consumo,
        om.id_objeto,
        om.nombre_objeto,
        om.stock_actual,
        om.stock_minimo,
        SUM(t_o.cantidad_usada) AS total_consumido
    FROM diagnostico d
    JOIN tratamiento t ON d.id_diagnostico = t.id_diagnostico
    JOIN tratamiento_objeto t_o ON t.id_tratamiento = t_o.id_tratamiento
    JOIN objeto_medico om ON t_o.id_objeto = om.id_objeto
    WHERE d.fecha_diagnostico >= '2026-01-01' AND d.fecha_diagnostico <= '2026-01-30'
    GROUP BY
        TO_CHAR(d.fecha_diagnostico, 'YYYY-MM'),
        om.id_objeto,
        om.nombre_objeto,
        om.stock_actual,
        om.stock_minimo
)
SELECT
    mes_consumo,
    nombre_objeto,
    total_consumido,
    stock_actual,
    stock_minimo,
    CASE
        WHEN stock_actual <= stock_minimo THEN 'ALERTA: Reabastecer urgente'
        ELSE 'Stock adecuado'
    END AS estado_inventario
FROM ConsumoMensual
ORDER BY
    mes_consumo DESC,
    total_consumido DESC;



--Consulta 4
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