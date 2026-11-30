--Eliminar si existen:
DROP INDEX IF EXISTS idx_pokemon_entrenador;
DROP INDEX IF EXISTS idx_diagnostico_pokemon;
DROP INDEX IF EXISTS idx_tratamiento_diagnostico;

--Crear indices:
CREATE INDEX idx_pokemon_entrenador
ON pokemon(id_entrenador);

CREATE INDEX idx_diagnostico_pokemon
ON diagnostico(id_pokemon);

CREATE INDEX idx_tratamiento_diagnostico
ON tratamiento(id_diagnostico);