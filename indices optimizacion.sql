--Consulta 1
CREATE INDEX idx_pokemon_id_especie        ON pokemon       USING HASH (id_pokemon);
CREATE INDEX idx_detalle_cita_pokemon      ON detalle_cita  USING HASH (id_pokemon);
CREATE INDEX idx_diagnostico_cita_pokemon  ON diagnostico   USING HASH (id_pokemon);
CREATE INDEX idx_tratamiento_diagnostico   ON tratamiento   USING HASH (id_diagnostico);
CREATE INDEX idx_tratamiento_objeto_trat   ON tratamiento_objeto USING HASH (id_tratamiento);

--Consulta 2
CREATE INDEX idx_pokemon_entrenador ON pokemon(id_entrenador); 
CREATE INDEX idx_diagnostico_pokemon ON diagnostico(id_pokemon);
CREATE INDEX idx_tratamiento_diagnostico ON tratamiento(id_diagnostico);

--Consulta 3
CREATE INDEX idx_diag_fecha ON diagnostico(fecha_diagnostico);
CREATE INDEX idx_trat_diag ON tratamiento(id_diagnostico);
CREATE INDEX idx_tobj_trat ON tratamiento_objeto(id_tratamiento);
CREATE INDEX idx_tobj_obj ON tratamiento_objeto(id_objeto);

--Consulta 4
CREATE INDEX idx_diag_pokemon ON diagnostico(id_pokemon);
CREATE INDEX idx_diag_cita ON diagnostico(id_cita);
CREATE INDEX idx_pokemon_entrenador ON pokemon(id_entrenador);
CREATE INDEX idx_pokemon_especie ON pokemon(id_especie);
