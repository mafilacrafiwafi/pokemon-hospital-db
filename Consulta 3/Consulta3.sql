EXPLAIN ANALYZE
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


