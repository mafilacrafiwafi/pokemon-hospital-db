CREATE INDEX idx_diag_fecha ON diagnostico(fecha_diagnostico);
CREATE INDEX idx_trat_diag ON tratamiento(id_diagnostico);
CREATE INDEX idx_tobj_trat ON tratamiento_objeto(id_tratamiento);
CREATE INDEX idx_tobj_obj ON tratamiento_objeto(id_objeto);



DROP INDEX IF EXISTS idx_diag_fecha;
DROP INDEX IF EXISTS idx_trat_diag;
DROP INDEX IF EXISTS idx_tobj_trat;
DROP INDEX IF EXISTS idx_tobj_obj;