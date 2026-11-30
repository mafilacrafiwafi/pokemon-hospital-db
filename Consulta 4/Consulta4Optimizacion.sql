set search_path to hospital_pokemon;

CREATE INDEX idx_diag_pokemon ON diagnostico(id_pokemon);
CREATE INDEX idx_diag_cita ON diagnostico(id_cita);
CREATE INDEX idx_pokemon_entrenador ON pokemon(id_entrenador);
CREATE INDEX idx_pokemon_especie ON pokemon(id_especie);


DROP INDEX IF EXISTS idx_diag_pokemon;
DROP INDEX IF EXISTS idx_diag_cita;
DROP INDEX IF EXISTS idx_pokemon_entrenador;
DROP INDEX IF EXISTS idx_pokemon_especie;

