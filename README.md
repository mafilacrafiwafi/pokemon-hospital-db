# Hospital Pokémon: base de datos en PostgreSQL

Base de datos relacional de un hospital Pokémon y un experimento de optimización de consultas con índices sobre volúmenes de 1K a 1 millón de registros.

Proyecto en equipo del curso Base de Datos I, UTEC (2026).

## Resultados

Tiempo de ejecución promedio medido con `EXPLAIN ANALYZE`, sin índices y con índices, con 1 millón de registros:

| Consulta | Qué hace | Sin índices | Con índices | Mejora |
|---|---|---|---|---|
| 1 | Historial clínico completo de un Pokémon (JOINs sobre 9 tablas) | 69.4 ms | 0.20 ms | ~345× |
| 2 | Ranking de entrenadores por gasto en tratamientos | 180.7 ms | 6.8 ms | ~26× |
| 3 | Consumo mensual de objetos médicos y alerta de stock | 119.5 ms | 0.16 ms | ~750× |
| 4 | Charizards de Kanto con varias hospitalizaciones | 431.4 ms | 287.9 ms | ~1.5× |

Los tiempos para 1K, 10K y 100K registros están en el `.xlsx` de cada consulta.

## Modelo

El esquema `hospital_pokemon` tiene 15 tablas, entre ellas:

- **Pacientes y dueños:** `pokemon`, `especie`, `tipo_elemental`, `evolucion`, `entrenador`
- **Atención médica:** `cita_medica`, `detalle_cita`, `diagnostico`, `tratamiento`, `personal_medico`
- **Inventario y hospitalización:** `objeto_medico`, `tratamiento_objeto`, `habitacion`, `historial_ocupacion`

## Estructura del repositorio

| Archivo o carpeta | Contenido |
|---|---|
| `hito2_hospital_pokemon.sql` | Crea el esquema y las tablas, y carga datos base (20 especies, 15 entrenadores, 30 Pokémon, etc.) |
| `generar_datos_masivos.sql` | Genera datos sintéticos con `generate_series()` (por defecto, 1 millón de registros en las tablas principales) |
| `consultas_experimento.sql` | Las 4 consultas del experimento |
| `indices optimizacion.sql` | Los índices creados para cada consulta (Hash y B-Tree) |
| `Consulta 1/` a `Consulta 4/` | Consulta, script de optimización, tiempos (`.xlsx`) y planes de ejecución (`Plan/`, `Plan tree/`) |
| `Dumps/` | Dumps de la base con 1K, 10K y 100K registros |

## Cómo ejecutarlo

Requisitos: PostgreSQL 17 o superior.

1. Crea una base de datos vacía:
   ```bash
   createdb hospital_pokemon
   ```
2. Crea el esquema y carga los datos base:
   ```bash
   psql -d hospital_pokemon -f hito2_hospital_pokemon.sql
   ```
3. Genera los datos masivos. Para otro volumen, cambia el límite de `generate_series(1, 1000000)` en el script.
   ```bash
   psql -d hospital_pokemon -f generar_datos_masivos.sql
   ```
4. Corre una consulta sin índices, crea sus índices desde `indices optimizacion.sql` y vuelve a correrla para comparar.

También puedes restaurar directamente uno de los dumps:

```bash
psql -d hospital_pokemon -f Dumps/Dump10K.sql
```

Los dumps se generaron con PostgreSQL 18, así que necesitan `psql` 18 o superior.

## Metodología

- Cada consulta se ejecutó con `EXPLAIN ANALYZE` en 4 volúmenes: 1K, 10K, 100K y 1M registros.
- En cada volumen se midió primero sin índices y luego con índices en las columnas usadas en los `WHERE` y `JOIN`.
- Cada escenario se repitió varias veces y se reporta el promedio.
- La consulta 1 usa índices Hash porque sus condiciones son de igualdad. Las demás usan B-Tree.

## Tecnologías

PostgreSQL · SQL · `EXPLAIN ANALYZE`
