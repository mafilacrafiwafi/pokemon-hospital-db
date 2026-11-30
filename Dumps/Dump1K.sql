--
-- PostgreSQL database dump
--

\restrict vi46XanKHMbbJQdcTGGH5jmgZ1F4kQUTfHL2X0gqozTOLfKCZEqKKKTuqf2cwsj

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: hospital_pokemon; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA hospital_pokemon;


ALTER SCHEMA hospital_pokemon OWNER TO postgres;

--
-- Name: fn_descontar_stock(); Type: FUNCTION; Schema: hospital_pokemon; Owner: postgres
--

CREATE FUNCTION hospital_pokemon.fn_descontar_stock() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE objeto_medico
    SET stock_actual = stock_actual - NEW.cantidad_usada
    WHERE id_objeto = NEW.id_objeto;

    IF (SELECT stock_actual FROM objeto_medico WHERE id_objeto = NEW.id_objeto) < 0 THEN
        RAISE EXCEPTION 'Stock insuficiente para el objeto id=%', NEW.id_objeto;
    END IF;

    RETURN NEW;
END;
$$;


ALTER FUNCTION hospital_pokemon.fn_descontar_stock() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: cita_medica; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.cita_medica (
    id_cita integer NOT NULL,
    id_personal integer NOT NULL,
    fecha_hora_ingreso timestamp without time zone DEFAULT now() NOT NULL,
    fecha_hora_alta timestamp without time zone,
    motivo_consulta text,
    estado character varying(30) DEFAULT 'EnProceso'::character varying NOT NULL,
    CONSTRAINT chk_cita_fechas CHECK (((fecha_hora_alta IS NULL) OR (fecha_hora_alta >= fecha_hora_ingreso))),
    CONSTRAINT cita_medica_estado_check CHECK (((estado)::text = ANY ((ARRAY['EnProceso'::character varying, 'Finalizada'::character varying, 'Cancelada'::character varying])::text[])))
);


ALTER TABLE hospital_pokemon.cita_medica OWNER TO postgres;

--
-- Name: cita_medica_id_cita_seq; Type: SEQUENCE; Schema: hospital_pokemon; Owner: postgres
--

CREATE SEQUENCE hospital_pokemon.cita_medica_id_cita_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hospital_pokemon.cita_medica_id_cita_seq OWNER TO postgres;

--
-- Name: cita_medica_id_cita_seq; Type: SEQUENCE OWNED BY; Schema: hospital_pokemon; Owner: postgres
--

ALTER SEQUENCE hospital_pokemon.cita_medica_id_cita_seq OWNED BY hospital_pokemon.cita_medica.id_cita;


--
-- Name: detalle_cita; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.detalle_cita (
    id_pokemon integer NOT NULL,
    id_cita integer NOT NULL,
    es_motivo_principal boolean DEFAULT false NOT NULL
);


ALTER TABLE hospital_pokemon.detalle_cita OWNER TO postgres;

--
-- Name: diagnostico; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.diagnostico (
    id_diagnostico integer NOT NULL,
    id_cita integer NOT NULL,
    id_pokemon integer NOT NULL,
    descripcion_dolencia text NOT NULL,
    gravedad character varying(20) NOT NULL,
    observaciones text,
    fecha_diagnostico date DEFAULT CURRENT_DATE NOT NULL,
    CONSTRAINT diagnostico_gravedad_check CHECK (((gravedad)::text = ANY ((ARRAY['Leve'::character varying, 'Moderado'::character varying, 'Grave'::character varying, 'Crítico'::character varying])::text[])))
);


ALTER TABLE hospital_pokemon.diagnostico OWNER TO postgres;

--
-- Name: diagnostico_id_diagnostico_seq; Type: SEQUENCE; Schema: hospital_pokemon; Owner: postgres
--

CREATE SEQUENCE hospital_pokemon.diagnostico_id_diagnostico_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hospital_pokemon.diagnostico_id_diagnostico_seq OWNER TO postgres;

--
-- Name: diagnostico_id_diagnostico_seq; Type: SEQUENCE OWNED BY; Schema: hospital_pokemon; Owner: postgres
--

ALTER SEQUENCE hospital_pokemon.diagnostico_id_diagnostico_seq OWNED BY hospital_pokemon.diagnostico.id_diagnostico;


--
-- Name: entrenador; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.entrenador (
    id_entrenador integer NOT NULL,
    nombre character varying(50) NOT NULL,
    apellido character varying(50) NOT NULL,
    fecha_nacimiento date,
    region_origen character varying(50),
    num_medallas integer DEFAULT 0,
    nivel_entrenador integer DEFAULT 1,
    telefono character varying(20),
    email character varying(100),
    CONSTRAINT entrenador_nivel_entrenador_check CHECK (((nivel_entrenador >= 1) AND (nivel_entrenador <= 100))),
    CONSTRAINT entrenador_num_medallas_check CHECK (((num_medallas >= 0) AND (num_medallas <= 8)))
);


ALTER TABLE hospital_pokemon.entrenador OWNER TO postgres;

--
-- Name: entrenador_id_entrenador_seq; Type: SEQUENCE; Schema: hospital_pokemon; Owner: postgres
--

CREATE SEQUENCE hospital_pokemon.entrenador_id_entrenador_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hospital_pokemon.entrenador_id_entrenador_seq OWNER TO postgres;

--
-- Name: entrenador_id_entrenador_seq; Type: SEQUENCE OWNED BY; Schema: hospital_pokemon; Owner: postgres
--

ALTER SEQUENCE hospital_pokemon.entrenador_id_entrenador_seq OWNED BY hospital_pokemon.entrenador.id_entrenador;


--
-- Name: especie; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.especie (
    id_especie integer NOT NULL,
    nombre_especie character varying(50) NOT NULL,
    descripcion text,
    altura_promedio numeric(5,2),
    peso_promedio numeric(6,2),
    ps_base integer,
    ataque_base integer,
    defensa_base integer,
    atq_especial_base integer,
    def_especial_base integer,
    velocidad_base integer,
    generacion integer,
    CONSTRAINT especie_ataque_base_check CHECK ((ataque_base > 0)),
    CONSTRAINT especie_atq_especial_base_check CHECK ((atq_especial_base > 0)),
    CONSTRAINT especie_def_especial_base_check CHECK ((def_especial_base > 0)),
    CONSTRAINT especie_defensa_base_check CHECK ((defensa_base > 0)),
    CONSTRAINT especie_generacion_check CHECK (((generacion >= 1) AND (generacion <= 2))),
    CONSTRAINT especie_ps_base_check CHECK ((ps_base > 0)),
    CONSTRAINT especie_velocidad_base_check CHECK ((velocidad_base > 0))
);


ALTER TABLE hospital_pokemon.especie OWNER TO postgres;

--
-- Name: especie_id_especie_seq; Type: SEQUENCE; Schema: hospital_pokemon; Owner: postgres
--

CREATE SEQUENCE hospital_pokemon.especie_id_especie_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hospital_pokemon.especie_id_especie_seq OWNER TO postgres;

--
-- Name: especie_id_especie_seq; Type: SEQUENCE OWNED BY; Schema: hospital_pokemon; Owner: postgres
--

ALTER SEQUENCE hospital_pokemon.especie_id_especie_seq OWNED BY hospital_pokemon.especie.id_especie;


--
-- Name: especie_tipo; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.especie_tipo (
    id_especie integer NOT NULL,
    id_tipo integer NOT NULL,
    es_tipo_primario boolean DEFAULT true NOT NULL
);


ALTER TABLE hospital_pokemon.especie_tipo OWNER TO postgres;

--
-- Name: evolucion; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.evolucion (
    id_especie_base integer NOT NULL,
    id_especie_evol integer NOT NULL,
    metodo_evolucion character varying(60),
    nivel_requerido smallint,
    objeto_requerido character varying(60),
    CONSTRAINT evolucion_check CHECK ((id_especie_base <> id_especie_evol))
);


ALTER TABLE hospital_pokemon.evolucion OWNER TO postgres;

--
-- Name: habitacion; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.habitacion (
    id_habitacion integer NOT NULL,
    numero_habitacion character varying(10) NOT NULL,
    tipo character varying(30) NOT NULL,
    capacidad smallint DEFAULT 1 NOT NULL,
    estado character varying(20) DEFAULT 'Disponible'::character varying NOT NULL,
    CONSTRAINT habitacion_capacidad_check CHECK ((capacidad >= 1)),
    CONSTRAINT habitacion_estado_check CHECK (((estado)::text = ANY ((ARRAY['Disponible'::character varying, 'Ocupada'::character varying, 'Mantenimiento'::character varying])::text[]))),
    CONSTRAINT habitacion_tipo_check CHECK (((tipo)::text = ANY ((ARRAY['General'::character varying, 'CuidadosIntensivos'::character varying, 'Aislamiento'::character varying])::text[])))
);


ALTER TABLE hospital_pokemon.habitacion OWNER TO postgres;

--
-- Name: habitacion_id_habitacion_seq; Type: SEQUENCE; Schema: hospital_pokemon; Owner: postgres
--

CREATE SEQUENCE hospital_pokemon.habitacion_id_habitacion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hospital_pokemon.habitacion_id_habitacion_seq OWNER TO postgres;

--
-- Name: habitacion_id_habitacion_seq; Type: SEQUENCE OWNED BY; Schema: hospital_pokemon; Owner: postgres
--

ALTER SEQUENCE hospital_pokemon.habitacion_id_habitacion_seq OWNED BY hospital_pokemon.habitacion.id_habitacion;


--
-- Name: historial_ocupacion; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.historial_ocupacion (
    id_pokemon integer NOT NULL,
    id_habitacion integer NOT NULL,
    fecha_ingreso timestamp without time zone NOT NULL,
    fecha_salida timestamp without time zone,
    CONSTRAINT chk_ocupacion_fechas CHECK (((fecha_salida IS NULL) OR (fecha_salida >= fecha_ingreso)))
);


ALTER TABLE hospital_pokemon.historial_ocupacion OWNER TO postgres;

--
-- Name: objeto_medico; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.objeto_medico (
    id_objeto integer NOT NULL,
    nombre_objeto character varying(50) NOT NULL,
    tipo_objeto character varying(30) NOT NULL,
    descripcion text,
    stock_actual integer DEFAULT 0 NOT NULL,
    stock_minimo integer DEFAULT 5 NOT NULL,
    costo_unitario numeric(6,2) NOT NULL,
    CONSTRAINT objeto_medico_costo_unitario_check CHECK ((costo_unitario >= (0)::numeric)),
    CONSTRAINT objeto_medico_stock_actual_check CHECK ((stock_actual >= 0)),
    CONSTRAINT objeto_medico_stock_minimo_check CHECK ((stock_minimo >= 0)),
    CONSTRAINT objeto_medico_tipo_objeto_check CHECK (((tipo_objeto)::text = ANY ((ARRAY['Pocion'::character varying, 'Baya'::character varying, 'Medicina'::character varying, 'Revivir'::character varying, 'Antidoto'::character varying, 'Otro'::character varying])::text[])))
);


ALTER TABLE hospital_pokemon.objeto_medico OWNER TO postgres;

--
-- Name: objeto_medico_id_objeto_seq; Type: SEQUENCE; Schema: hospital_pokemon; Owner: postgres
--

CREATE SEQUENCE hospital_pokemon.objeto_medico_id_objeto_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hospital_pokemon.objeto_medico_id_objeto_seq OWNER TO postgres;

--
-- Name: objeto_medico_id_objeto_seq; Type: SEQUENCE OWNED BY; Schema: hospital_pokemon; Owner: postgres
--

ALTER SEQUENCE hospital_pokemon.objeto_medico_id_objeto_seq OWNED BY hospital_pokemon.objeto_medico.id_objeto;


--
-- Name: personal_medico; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.personal_medico (
    id_personal integer NOT NULL,
    nombre character varying(50) NOT NULL,
    apellido character varying(50) NOT NULL,
    cargo character varying(30) NOT NULL,
    turno character varying(20) NOT NULL,
    fecha_contratacion date NOT NULL,
    telefono character varying(20),
    CONSTRAINT chk_personal_fecha CHECK ((fecha_contratacion <= CURRENT_DATE)),
    CONSTRAINT personal_medico_cargo_check CHECK (((cargo)::text = ANY ((ARRAY['Enfermera'::character varying, 'Doctor'::character varying, 'Especialista'::character varying])::text[]))),
    CONSTRAINT personal_medico_turno_check CHECK (((turno)::text = ANY ((ARRAY['Mañana'::character varying, 'Tarde'::character varying, 'Noche'::character varying])::text[])))
);


ALTER TABLE hospital_pokemon.personal_medico OWNER TO postgres;

--
-- Name: personal_medico_id_personal_seq; Type: SEQUENCE; Schema: hospital_pokemon; Owner: postgres
--

CREATE SEQUENCE hospital_pokemon.personal_medico_id_personal_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hospital_pokemon.personal_medico_id_personal_seq OWNER TO postgres;

--
-- Name: personal_medico_id_personal_seq; Type: SEQUENCE OWNED BY; Schema: hospital_pokemon; Owner: postgres
--

ALTER SEQUENCE hospital_pokemon.personal_medico_id_personal_seq OWNED BY hospital_pokemon.personal_medico.id_personal;


--
-- Name: pokemon; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.pokemon (
    id_pokemon integer NOT NULL,
    apodo character varying(50),
    id_especie integer NOT NULL,
    id_entrenador integer NOT NULL,
    nivel integer DEFAULT 1 NOT NULL,
    naturaleza character varying(50),
    estado_salud character varying(30) DEFAULT 'Sano'::character varying NOT NULL,
    fecha_captura date,
    genero character(1),
    CONSTRAINT pokemon_estado_salud_check CHECK (((estado_salud)::text = ANY ((ARRAY['Sano'::character varying, 'Herido'::character varying, 'EnTratamiento'::character varying, 'EnObservacion'::character varying, 'Recuperado'::character varying])::text[]))),
    CONSTRAINT pokemon_genero_check CHECK ((genero = ANY (ARRAY['M'::bpchar, 'F'::bpchar, 'N'::bpchar]))),
    CONSTRAINT pokemon_nivel_check CHECK (((nivel >= 1) AND (nivel <= 100)))
);


ALTER TABLE hospital_pokemon.pokemon OWNER TO postgres;

--
-- Name: pokemon_id_pokemon_seq; Type: SEQUENCE; Schema: hospital_pokemon; Owner: postgres
--

CREATE SEQUENCE hospital_pokemon.pokemon_id_pokemon_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hospital_pokemon.pokemon_id_pokemon_seq OWNER TO postgres;

--
-- Name: pokemon_id_pokemon_seq; Type: SEQUENCE OWNED BY; Schema: hospital_pokemon; Owner: postgres
--

ALTER SEQUENCE hospital_pokemon.pokemon_id_pokemon_seq OWNED BY hospital_pokemon.pokemon.id_pokemon;


--
-- Name: tipo_elemental; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.tipo_elemental (
    id_tipo integer NOT NULL,
    nombre_tipo character varying(50) NOT NULL,
    color_representativo character varying(20),
    descripcion text
);


ALTER TABLE hospital_pokemon.tipo_elemental OWNER TO postgres;

--
-- Name: tipo_elemental_id_tipo_seq; Type: SEQUENCE; Schema: hospital_pokemon; Owner: postgres
--

CREATE SEQUENCE hospital_pokemon.tipo_elemental_id_tipo_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hospital_pokemon.tipo_elemental_id_tipo_seq OWNER TO postgres;

--
-- Name: tipo_elemental_id_tipo_seq; Type: SEQUENCE OWNED BY; Schema: hospital_pokemon; Owner: postgres
--

ALTER SEQUENCE hospital_pokemon.tipo_elemental_id_tipo_seq OWNED BY hospital_pokemon.tipo_elemental.id_tipo;


--
-- Name: tratamiento; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.tratamiento (
    id_tratamiento integer NOT NULL,
    id_diagnostico integer NOT NULL,
    nombre_tratamiento character varying(100) NOT NULL,
    descripcion text,
    duracion_estimada_minutos integer,
    costo_pokedolares numeric(8,2),
    CONSTRAINT tratamiento_costo_pokedolares_check CHECK ((costo_pokedolares >= (0)::numeric)),
    CONSTRAINT tratamiento_duracion_estimada_minutos_check CHECK ((duracion_estimada_minutos > 0))
);


ALTER TABLE hospital_pokemon.tratamiento OWNER TO postgres;

--
-- Name: tratamiento_id_tratamiento_seq; Type: SEQUENCE; Schema: hospital_pokemon; Owner: postgres
--

CREATE SEQUENCE hospital_pokemon.tratamiento_id_tratamiento_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hospital_pokemon.tratamiento_id_tratamiento_seq OWNER TO postgres;

--
-- Name: tratamiento_id_tratamiento_seq; Type: SEQUENCE OWNED BY; Schema: hospital_pokemon; Owner: postgres
--

ALTER SEQUENCE hospital_pokemon.tratamiento_id_tratamiento_seq OWNED BY hospital_pokemon.tratamiento.id_tratamiento;


--
-- Name: tratamiento_objeto; Type: TABLE; Schema: hospital_pokemon; Owner: postgres
--

CREATE TABLE hospital_pokemon.tratamiento_objeto (
    id_tratamiento integer NOT NULL,
    id_objeto integer NOT NULL,
    cantidad_usada integer DEFAULT 1 NOT NULL,
    CONSTRAINT tratamiento_objeto_cantidad_usada_check CHECK ((cantidad_usada > 0))
);


ALTER TABLE hospital_pokemon.tratamiento_objeto OWNER TO postgres;

--
-- Name: cita_medica id_cita; Type: DEFAULT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.cita_medica ALTER COLUMN id_cita SET DEFAULT nextval('hospital_pokemon.cita_medica_id_cita_seq'::regclass);


--
-- Name: diagnostico id_diagnostico; Type: DEFAULT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.diagnostico ALTER COLUMN id_diagnostico SET DEFAULT nextval('hospital_pokemon.diagnostico_id_diagnostico_seq'::regclass);


--
-- Name: entrenador id_entrenador; Type: DEFAULT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.entrenador ALTER COLUMN id_entrenador SET DEFAULT nextval('hospital_pokemon.entrenador_id_entrenador_seq'::regclass);


--
-- Name: especie id_especie; Type: DEFAULT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.especie ALTER COLUMN id_especie SET DEFAULT nextval('hospital_pokemon.especie_id_especie_seq'::regclass);


--
-- Name: habitacion id_habitacion; Type: DEFAULT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.habitacion ALTER COLUMN id_habitacion SET DEFAULT nextval('hospital_pokemon.habitacion_id_habitacion_seq'::regclass);


--
-- Name: objeto_medico id_objeto; Type: DEFAULT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.objeto_medico ALTER COLUMN id_objeto SET DEFAULT nextval('hospital_pokemon.objeto_medico_id_objeto_seq'::regclass);


--
-- Name: personal_medico id_personal; Type: DEFAULT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.personal_medico ALTER COLUMN id_personal SET DEFAULT nextval('hospital_pokemon.personal_medico_id_personal_seq'::regclass);


--
-- Name: pokemon id_pokemon; Type: DEFAULT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.pokemon ALTER COLUMN id_pokemon SET DEFAULT nextval('hospital_pokemon.pokemon_id_pokemon_seq'::regclass);


--
-- Name: tipo_elemental id_tipo; Type: DEFAULT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.tipo_elemental ALTER COLUMN id_tipo SET DEFAULT nextval('hospital_pokemon.tipo_elemental_id_tipo_seq'::regclass);


--
-- Name: tratamiento id_tratamiento; Type: DEFAULT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.tratamiento ALTER COLUMN id_tratamiento SET DEFAULT nextval('hospital_pokemon.tratamiento_id_tratamiento_seq'::regclass);


--
-- Data for Name: cita_medica; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.cita_medica (id_cita, id_personal, fecha_hora_ingreso, fecha_hora_alta, motivo_consulta, estado) FROM stdin;
1	1	2026-01-05 08:00:00	2026-01-05 09:30:00	Herida de combate	Finalizada
2	2	2026-01-10 14:00:00	2026-01-10 15:00:00	Quemadura por fuego	Finalizada
3	3	2026-01-15 09:00:00	2026-01-15 11:00:00	Envenenamiento	Finalizada
4	1	2026-01-20 08:30:00	2026-01-20 10:00:00	Parálisis por rayo	Finalizada
5	4	2026-02-01 22:00:00	2026-02-02 06:00:00	Traumatismo grave	Finalizada
6	2	2026-02-05 15:00:00	2026-02-05 16:30:00	Resfriado común	Finalizada
7	5	2026-02-10 14:00:00	2026-02-10 18:00:00	Congelación en extremidades	Finalizada
8	3	2026-02-20 10:00:00	2026-02-20 12:00:00	Fatiga extrema post-combate	Finalizada
9	1	2026-03-01 08:00:00	2026-03-01 09:00:00	Control de rutina	Finalizada
10	6	2026-03-05 20:00:00	2026-03-06 08:00:00	Herida profunda	Finalizada
11	2	2026-03-10 13:00:00	2026-03-11 09:00:00	Estado crítico desconocido	Finalizada
12	4	2026-03-15 21:30:00	2026-03-16 07:00:00	Sobredosis de objeto curativo	Finalizada
13	1	2026-04-01 09:00:00	2026-04-01 10:30:00	Contusión leve	Finalizada
14	3	2026-04-05 10:00:00	2026-04-05 11:00:00	Alergia a bayas	Finalizada
15	5	2026-04-10 15:00:00	2026-04-10 17:00:00	Revisión post-evolución	Finalizada
16	2	2026-04-15 14:30:00	2026-04-15 15:30:00	Fiebre alta	Finalizada
17	7	2026-05-01 09:00:00	2026-05-01 10:00:00	Quemadura leve	Finalizada
18	1	2026-05-05 08:00:00	2026-05-05 09:30:00	Chequeo general	Finalizada
19	3	2026-05-10 11:00:00	2026-05-10 12:30:00	Luxación	Finalizada
20	6	2026-05-15 20:00:00	2026-05-16 07:00:00	Intoxicación por veneno	Finalizada
21	3	2023-06-06 03:00:00	2023-06-06 05:00:00	Debilitamiento severo	Cancelada
22	1	2024-01-01 01:00:00	2024-01-02 09:00:00	Control rutina	EnProceso
23	4	2021-07-16 04:00:00	2021-07-16 23:00:00	Control rutina	Cancelada
24	5	2021-01-08 16:00:00	2021-01-09 21:00:00	Revisión post-evolución	Cancelada
25	2	2021-01-24 04:00:00	2021-01-25 16:00:00	Debilitamiento severo	Finalizada
26	5	2021-12-06 14:00:00	2021-12-07 15:00:00	Luxación	Finalizada
27	2	2021-10-11 13:00:00	2021-10-12 20:00:00	Congelación	EnProceso
28	7	2020-10-17 03:00:00	2020-10-17 18:00:00	Intoxicación	EnProceso
29	8	2022-06-10 08:00:00	2022-06-11 01:00:00	Debilitamiento severo	Cancelada
30	6	2022-03-17 23:00:00	2022-03-18 05:00:00	Fatiga extrema	EnProceso
31	4	2023-10-12 11:00:00	2023-10-12 21:00:00	Parálisis	Cancelada
32	7	2023-06-26 11:00:00	2023-06-28 07:00:00	Alergia	Finalizada
33	6	2023-05-16 16:00:00	2023-05-17 07:00:00	Revisión post-evolución	Cancelada
34	6	2023-11-21 09:00:00	2023-11-21 14:00:00	Traumatismo	Finalizada
35	2	2023-03-31 22:00:00	2023-04-02 14:00:00	Fiebre	Cancelada
36	4	2022-05-21 12:00:00	2022-05-22 06:00:00	Traumatismo	Finalizada
37	8	2020-06-18 08:00:00	2020-06-20 07:00:00	Fractura	EnProceso
38	7	2023-11-14 03:00:00	2023-11-15 21:00:00	Quemadura	Finalizada
39	4	2020-07-25 02:00:00	2020-07-25 07:00:00	Fiebre	Finalizada
40	10	2023-09-06 23:00:00	2023-09-07 23:00:00	Envenenamiento	Finalizada
41	1	2022-07-03 22:00:00	2022-07-03 23:00:00	Traumatismo	EnProceso
42	7	2020-01-31 05:00:00	2020-02-01 01:00:00	Parálisis	Finalizada
43	10	2021-01-10 18:00:00	2021-01-12 11:00:00	Alergia	EnProceso
44	4	2020-06-25 12:00:00	2020-06-26 10:00:00	Traumatismo	Cancelada
45	6	2021-07-06 14:00:00	2021-07-07 19:00:00	Control rutina	Finalizada
46	9	2023-03-08 12:00:00	2023-03-09 05:00:00	Luxación	Cancelada
47	10	2023-03-31 07:00:00	2023-04-01 17:00:00	Luxación	Cancelada
48	5	2020-12-09 05:00:00	2020-12-11 03:00:00	Fiebre	Finalizada
49	9	2023-01-29 12:00:00	2023-01-30 15:00:00	Alergia	EnProceso
50	10	2024-01-26 10:00:00	2024-01-27 08:00:00	Herida de combate	EnProceso
51	7	2020-01-23 13:00:00	2020-01-25 09:00:00	Debilitamiento severo	Cancelada
52	7	2023-10-23 08:00:00	2023-10-23 18:00:00	Congelación	Finalizada
53	4	2023-03-23 19:00:00	2023-03-25 16:00:00	Congelación	EnProceso
54	4	2020-04-29 22:00:00	2020-04-30 19:00:00	Alergia	Cancelada
55	10	2022-05-12 18:00:00	2022-05-14 16:00:00	Alergia	Finalizada
56	1	2023-10-24 09:00:00	2023-10-24 23:00:00	Traumatismo	Finalizada
57	9	2023-07-31 20:00:00	2023-08-01 10:00:00	Envenenamiento	Finalizada
58	5	2021-01-06 08:00:00	2021-01-07 11:00:00	Fiebre	Cancelada
59	5	2022-05-12 12:00:00	2022-05-13 14:00:00	Revisión post-evolución	Finalizada
60	7	2023-09-08 09:00:00	2023-09-09 16:00:00	Revisión post-evolución	EnProceso
61	8	2022-03-28 21:00:00	2022-03-28 23:00:00	Debilitamiento severo	Cancelada
62	7	2021-02-08 09:00:00	2021-02-08 13:00:00	Envenenamiento	EnProceso
63	8	2021-06-09 12:00:00	2021-06-09 22:00:00	Fiebre	Cancelada
64	4	2022-09-22 16:00:00	2022-09-22 23:00:00	Congelación	EnProceso
65	9	2020-05-10 18:00:00	2020-05-12 05:00:00	Control rutina	Cancelada
66	8	2024-01-03 02:00:00	2024-01-03 09:00:00	Intoxicación	EnProceso
67	6	2020-01-05 05:00:00	2020-01-05 18:00:00	Control rutina	Finalizada
68	8	2020-06-24 07:00:00	2020-06-25 18:00:00	Fractura	Finalizada
69	6	2023-12-12 18:00:00	2023-12-14 11:00:00	Quemadura	EnProceso
70	10	2022-12-04 08:00:00	2022-12-04 14:00:00	Debilitamiento severo	Cancelada
71	8	2021-01-20 07:00:00	2021-01-22 05:00:00	Parálisis	Finalizada
72	10	2022-05-25 04:00:00	2022-05-26 00:00:00	Alergia	EnProceso
73	2	2024-01-15 18:00:00	2024-01-17 06:00:00	Debilitamiento severo	Cancelada
74	2	2023-02-07 12:00:00	2023-02-08 04:00:00	Congelación	Cancelada
75	6	2021-10-15 15:00:00	2021-10-16 18:00:00	Fractura	Cancelada
76	4	2021-02-08 03:00:00	2021-02-09 01:00:00	Herida de combate	EnProceso
77	3	2023-09-27 16:00:00	2023-09-28 23:00:00	Control rutina	Finalizada
78	6	2023-09-05 11:00:00	2023-09-07 08:00:00	Fractura	Finalizada
79	5	2021-01-21 09:00:00	2021-01-22 13:00:00	Herida de combate	EnProceso
80	8	2021-10-07 15:00:00	2021-10-09 07:00:00	Parálisis	Finalizada
81	5	2022-03-17 13:00:00	2022-03-18 06:00:00	Quemadura	Cancelada
82	6	2024-01-17 20:00:00	2024-01-18 21:00:00	Control rutina	Finalizada
83	1	2023-07-18 18:00:00	2023-07-20 13:00:00	Envenenamiento	Cancelada
84	2	2021-06-30 21:00:00	2021-07-02 00:00:00	Traumatismo	Cancelada
85	8	2021-06-02 02:00:00	2021-06-03 05:00:00	Alergia	Cancelada
86	3	2023-02-02 08:00:00	2023-02-04 05:00:00	Fractura	EnProceso
87	2	2023-01-21 16:00:00	2023-01-22 00:00:00	Debilitamiento severo	Cancelada
88	2	2021-10-24 15:00:00	2021-10-25 18:00:00	Luxación	Cancelada
89	5	2021-04-29 05:00:00	2021-04-30 11:00:00	Fiebre	Cancelada
90	6	2020-10-04 17:00:00	2020-10-05 17:00:00	Debilitamiento severo	EnProceso
91	2	2023-06-19 17:00:00	2023-06-20 07:00:00	Traumatismo	Cancelada
92	1	2023-04-28 05:00:00	2023-04-28 06:00:00	Alergia	EnProceso
93	5	2022-03-10 04:00:00	2022-03-12 01:00:00	Herida de combate	Cancelada
94	5	2020-05-18 02:00:00	2020-05-18 21:00:00	Fiebre	Finalizada
95	3	2021-06-21 13:00:00	2021-06-22 15:00:00	Parálisis	Cancelada
96	2	2021-11-19 16:00:00	2021-11-19 23:00:00	Intoxicación	EnProceso
97	7	2021-05-13 09:00:00	2021-05-14 01:00:00	Quemadura	EnProceso
98	8	2024-01-23 06:00:00	2024-01-23 11:00:00	Parálisis	Finalizada
99	8	2023-01-23 14:00:00	2023-01-24 16:00:00	Revisión post-evolución	EnProceso
100	10	2022-02-13 04:00:00	2022-02-13 17:00:00	Traumatismo	EnProceso
101	8	2020-03-13 09:00:00	2020-03-15 09:00:00	Fatiga extrema	Cancelada
102	3	2020-08-10 06:00:00	2020-08-10 20:00:00	Debilitamiento severo	EnProceso
103	3	2020-03-09 17:00:00	2020-03-09 20:00:00	Quemadura	Cancelada
104	4	2022-07-11 19:00:00	2022-07-12 16:00:00	Alergia	Finalizada
105	7	2021-01-31 02:00:00	2021-02-01 01:00:00	Herida de combate	EnProceso
106	3	2024-01-21 12:00:00	2024-01-22 18:00:00	Fatiga extrema	Cancelada
107	9	2023-06-18 15:00:00	2023-06-20 15:00:00	Fiebre	Cancelada
108	1	2022-02-08 00:00:00	2022-02-08 04:00:00	Parálisis	Cancelada
109	4	2023-03-20 12:00:00	2023-03-22 00:00:00	Fractura	Cancelada
110	4	2022-07-11 04:00:00	2022-07-11 16:00:00	Parálisis	EnProceso
111	8	2020-06-24 23:00:00	2020-06-25 20:00:00	Congelación	Cancelada
112	3	2023-01-13 11:00:00	2023-01-13 23:00:00	Envenenamiento	EnProceso
113	2	2022-05-10 19:00:00	2022-05-12 02:00:00	Debilitamiento severo	Cancelada
114	6	2021-07-15 02:00:00	2021-07-15 15:00:00	Revisión post-evolución	Finalizada
115	1	2023-03-29 11:00:00	2023-03-30 02:00:00	Fiebre	EnProceso
116	7	2022-09-27 16:00:00	2022-09-29 16:00:00	Intoxicación	EnProceso
117	8	2020-02-02 14:00:00	2020-02-04 13:00:00	Fatiga extrema	Finalizada
118	1	2020-11-21 01:00:00	2020-11-22 10:00:00	Debilitamiento severo	Cancelada
119	8	2021-01-28 06:00:00	2021-01-28 18:00:00	Intoxicación	Cancelada
120	4	2022-02-04 20:00:00	2022-02-06 15:00:00	Revisión post-evolución	Cancelada
121	6	2023-08-31 06:00:00	2023-09-01 23:00:00	Fiebre	Finalizada
122	4	2022-06-02 05:00:00	2022-06-03 14:00:00	Envenenamiento	Finalizada
123	7	2021-08-25 07:00:00	2021-08-26 16:00:00	Intoxicación	Cancelada
124	10	2020-10-09 06:00:00	2020-10-09 21:00:00	Debilitamiento severo	Finalizada
125	5	2021-09-20 08:00:00	2021-09-21 21:00:00	Fatiga extrema	EnProceso
126	9	2023-08-05 06:00:00	2023-08-06 09:00:00	Herida de combate	EnProceso
127	1	2022-09-01 21:00:00	2022-09-02 08:00:00	Traumatismo	Cancelada
128	1	2020-09-07 11:00:00	2020-09-08 12:00:00	Quemadura	Cancelada
129	4	2023-06-20 16:00:00	2023-06-22 10:00:00	Intoxicación	Finalizada
130	5	2021-05-29 05:00:00	2021-05-30 06:00:00	Fiebre	Cancelada
131	4	2020-09-04 13:00:00	2020-09-06 06:00:00	Fractura	Finalizada
132	7	2022-09-23 09:00:00	2022-09-23 14:00:00	Quemadura	EnProceso
133	7	2022-01-28 08:00:00	2022-01-30 04:00:00	Quemadura	Cancelada
134	7	2023-02-03 00:00:00	2023-02-03 19:00:00	Luxación	Finalizada
135	4	2021-03-31 08:00:00	2021-04-02 01:00:00	Traumatismo	Cancelada
136	10	2020-06-08 18:00:00	2020-06-10 04:00:00	Envenenamiento	Finalizada
137	9	2021-12-05 09:00:00	2021-12-06 19:00:00	Herida de combate	Finalizada
138	3	2022-08-11 11:00:00	2022-08-13 04:00:00	Debilitamiento severo	EnProceso
139	9	2021-05-19 06:00:00	2021-05-19 15:00:00	Parálisis	Finalizada
140	5	2022-11-27 14:00:00	2022-11-27 19:00:00	Quemadura	Finalizada
141	5	2020-06-17 21:00:00	2020-06-17 22:00:00	Traumatismo	Finalizada
142	5	2023-03-22 07:00:00	2023-03-23 15:00:00	Intoxicación	EnProceso
143	10	2022-03-21 05:00:00	2022-03-22 07:00:00	Luxación	EnProceso
144	1	2021-10-12 17:00:00	2021-10-13 02:00:00	Alergia	Cancelada
145	2	2022-07-17 18:00:00	2022-07-18 11:00:00	Intoxicación	EnProceso
146	2	2022-07-13 11:00:00	2022-07-14 00:00:00	Traumatismo	EnProceso
147	3	2021-06-09 07:00:00	2021-06-09 19:00:00	Parálisis	Cancelada
148	2	2020-07-20 01:00:00	2020-07-20 12:00:00	Fiebre	EnProceso
149	5	2021-02-01 16:00:00	2021-02-03 11:00:00	Herida de combate	EnProceso
150	9	2021-08-29 22:00:00	2021-08-31 22:00:00	Fractura	EnProceso
151	3	2020-12-16 14:00:00	2020-12-17 20:00:00	Congelación	EnProceso
152	9	2021-02-26 13:00:00	2021-02-27 15:00:00	Quemadura	Finalizada
153	9	2022-11-23 18:00:00	2022-11-25 06:00:00	Congelación	Cancelada
154	4	2023-07-25 19:00:00	2023-07-26 11:00:00	Envenenamiento	EnProceso
155	6	2021-12-25 19:00:00	2021-12-27 15:00:00	Fiebre	Finalizada
156	3	2022-12-14 23:00:00	2022-12-15 05:00:00	Herida de combate	Finalizada
157	5	2021-05-30 03:00:00	2021-05-30 22:00:00	Fractura	EnProceso
158	5	2022-05-07 19:00:00	2022-05-07 21:00:00	Traumatismo	Cancelada
159	5	2020-06-05 00:00:00	2020-06-06 05:00:00	Quemadura	Cancelada
160	9	2021-10-31 07:00:00	2021-11-01 14:00:00	Quemadura	EnProceso
161	7	2023-06-05 15:00:00	2023-06-07 05:00:00	Fiebre	Finalizada
162	6	2022-06-02 12:00:00	2022-06-03 16:00:00	Congelación	Finalizada
163	4	2024-01-11 01:00:00	2024-01-11 21:00:00	Intoxicación	Finalizada
164	4	2020-09-06 20:00:00	2020-09-07 07:00:00	Fiebre	Finalizada
165	4	2023-07-05 16:00:00	2023-07-07 13:00:00	Envenenamiento	Cancelada
166	4	2023-08-02 00:00:00	2023-08-02 17:00:00	Intoxicación	Cancelada
167	2	2023-03-15 01:00:00	2023-03-16 13:00:00	Quemadura	EnProceso
168	3	2023-01-14 06:00:00	2023-01-15 20:00:00	Herida de combate	EnProceso
169	6	2021-01-08 04:00:00	2021-01-09 03:00:00	Herida de combate	Cancelada
170	1	2023-08-08 22:00:00	2023-08-10 02:00:00	Quemadura	Finalizada
171	3	2020-12-21 23:00:00	2020-12-23 12:00:00	Fiebre	Cancelada
172	2	2021-03-09 22:00:00	2021-03-11 07:00:00	Fatiga extrema	Cancelada
173	6	2020-03-15 07:00:00	2020-03-16 11:00:00	Fatiga extrema	Cancelada
174	2	2020-06-03 17:00:00	2020-06-04 01:00:00	Revisión post-evolución	EnProceso
175	1	2020-02-02 21:00:00	2020-02-03 01:00:00	Herida de combate	EnProceso
176	2	2020-05-30 23:00:00	2020-06-01 21:00:00	Congelación	Finalizada
177	7	2023-10-23 15:00:00	2023-10-23 18:00:00	Debilitamiento severo	EnProceso
178	7	2020-08-26 15:00:00	2020-08-27 09:00:00	Alergia	EnProceso
179	7	2023-05-10 11:00:00	2023-05-12 05:00:00	Congelación	Cancelada
180	4	2020-05-30 20:00:00	2020-05-31 03:00:00	Fatiga extrema	Cancelada
181	4	2020-10-06 00:00:00	2020-10-06 11:00:00	Debilitamiento severo	EnProceso
182	2	2020-01-30 18:00:00	2020-01-31 05:00:00	Fiebre	EnProceso
183	2	2022-05-09 22:00:00	2022-05-11 02:00:00	Alergia	EnProceso
184	1	2020-12-26 06:00:00	2020-12-26 18:00:00	Fiebre	Cancelada
185	7	2021-02-21 06:00:00	2021-02-21 15:00:00	Fiebre	Finalizada
186	7	2021-08-26 04:00:00	2021-08-27 07:00:00	Quemadura	Finalizada
187	1	2021-02-21 02:00:00	2021-02-23 02:00:00	Congelación	EnProceso
188	4	2021-11-11 04:00:00	2021-11-12 16:00:00	Fiebre	Cancelada
189	5	2022-02-28 11:00:00	2022-03-01 21:00:00	Traumatismo	EnProceso
190	9	2022-04-21 21:00:00	2022-04-22 10:00:00	Revisión post-evolución	Finalizada
191	5	2021-11-11 17:00:00	2021-11-11 19:00:00	Fiebre	EnProceso
192	1	2020-11-14 08:00:00	2020-11-15 15:00:00	Control rutina	Cancelada
193	7	2020-08-02 22:00:00	2020-08-04 10:00:00	Fractura	Finalizada
194	10	2022-05-23 05:00:00	2022-05-25 01:00:00	Debilitamiento severo	Finalizada
195	6	2022-01-05 10:00:00	2022-01-07 03:00:00	Intoxicación	EnProceso
196	9	2022-05-21 07:00:00	2022-05-21 19:00:00	Luxación	EnProceso
197	9	2021-05-07 13:00:00	2021-05-07 20:00:00	Herida de combate	Finalizada
198	2	2021-06-04 12:00:00	2021-06-05 15:00:00	Intoxicación	Finalizada
199	10	2020-07-21 15:00:00	2020-07-23 03:00:00	Luxación	Cancelada
200	3	2021-09-05 22:00:00	2021-09-07 02:00:00	Fiebre	Cancelada
201	4	2020-11-11 17:00:00	2020-11-13 13:00:00	Envenenamiento	EnProceso
202	8	2023-07-03 22:00:00	2023-07-05 10:00:00	Alergia	EnProceso
203	7	2021-10-24 10:00:00	2021-10-25 10:00:00	Envenenamiento	EnProceso
204	4	2021-01-30 22:00:00	2021-02-01 09:00:00	Debilitamiento severo	Cancelada
205	1	2020-05-07 03:00:00	2020-05-08 12:00:00	Congelación	Cancelada
206	7	2020-11-16 04:00:00	2020-11-17 07:00:00	Intoxicación	Cancelada
207	10	2022-02-14 06:00:00	2022-02-15 17:00:00	Debilitamiento severo	EnProceso
208	3	2023-05-29 10:00:00	2023-05-29 20:00:00	Quemadura	Cancelada
209	8	2022-03-03 20:00:00	2022-03-04 11:00:00	Control rutina	Finalizada
210	2	2022-10-21 22:00:00	2022-10-23 01:00:00	Revisión post-evolución	Finalizada
211	8	2020-11-05 05:00:00	2020-11-05 18:00:00	Herida de combate	Finalizada
212	4	2022-01-18 08:00:00	2022-01-18 11:00:00	Envenenamiento	EnProceso
213	4	2020-03-04 20:00:00	2020-03-05 14:00:00	Fractura	Cancelada
214	5	2023-08-09 07:00:00	2023-08-10 10:00:00	Alergia	EnProceso
215	5	2022-04-04 07:00:00	2022-04-05 20:00:00	Luxación	Finalizada
216	8	2020-04-29 05:00:00	2020-04-29 11:00:00	Fatiga extrema	Cancelada
217	1	2021-09-22 13:00:00	2021-09-24 05:00:00	Fiebre	EnProceso
218	4	2023-01-16 22:00:00	2023-01-17 16:00:00	Revisión post-evolución	EnProceso
219	3	2020-04-10 20:00:00	2020-04-11 06:00:00	Quemadura	EnProceso
220	8	2020-04-10 15:00:00	2020-04-12 13:00:00	Luxación	Finalizada
221	2	2023-10-05 23:00:00	2023-10-06 09:00:00	Parálisis	EnProceso
222	9	2021-02-06 08:00:00	2021-02-07 02:00:00	Intoxicación	Cancelada
223	9	2022-10-16 22:00:00	2022-10-18 11:00:00	Fractura	Cancelada
224	3	2021-11-30 04:00:00	2021-11-30 13:00:00	Debilitamiento severo	Finalizada
225	3	2022-05-27 03:00:00	2022-05-27 06:00:00	Fatiga extrema	Cancelada
226	7	2023-08-27 18:00:00	2023-08-28 06:00:00	Control rutina	Finalizada
227	7	2020-08-04 13:00:00	2020-08-05 11:00:00	Control rutina	Cancelada
228	4	2023-11-15 09:00:00	2023-11-16 23:00:00	Alergia	Finalizada
229	6	2021-09-01 21:00:00	2021-09-01 23:00:00	Traumatismo	Finalizada
230	5	2021-03-24 06:00:00	2021-03-25 00:00:00	Parálisis	Cancelada
231	5	2021-02-22 22:00:00	2021-02-23 12:00:00	Parálisis	Finalizada
232	5	2021-01-20 06:00:00	2021-01-21 08:00:00	Parálisis	Cancelada
233	2	2020-07-21 17:00:00	2020-07-23 10:00:00	Fractura	Finalizada
234	6	2022-01-22 05:00:00	2022-01-24 00:00:00	Fractura	Cancelada
235	1	2020-01-23 16:00:00	2020-01-24 13:00:00	Envenenamiento	Finalizada
236	4	2023-04-12 17:00:00	2023-04-13 22:00:00	Fatiga extrema	Cancelada
237	1	2023-07-04 18:00:00	2023-07-05 04:00:00	Herida de combate	Cancelada
238	4	2023-03-05 03:00:00	2023-03-06 23:00:00	Envenenamiento	EnProceso
239	6	2022-11-28 05:00:00	2022-11-30 01:00:00	Quemadura	Finalizada
240	3	2022-12-19 19:00:00	2022-12-20 09:00:00	Intoxicación	Cancelada
241	5	2020-12-09 22:00:00	2020-12-10 00:00:00	Quemadura	EnProceso
242	5	2022-02-25 09:00:00	2022-02-25 14:00:00	Luxación	Cancelada
243	10	2023-08-26 21:00:00	2023-08-28 04:00:00	Fatiga extrema	Cancelada
244	10	2023-02-16 14:00:00	2023-02-17 17:00:00	Revisión post-evolución	EnProceso
245	7	2020-08-02 09:00:00	2020-08-04 07:00:00	Luxación	EnProceso
246	1	2023-01-12 12:00:00	2023-01-13 14:00:00	Traumatismo	Cancelada
247	3	2020-06-10 11:00:00	2020-06-11 02:00:00	Alergia	Finalizada
248	3	2023-10-12 17:00:00	2023-10-12 19:00:00	Luxación	Cancelada
249	9	2021-12-17 00:00:00	2021-12-18 19:00:00	Alergia	Finalizada
250	8	2023-01-31 22:00:00	2023-02-02 09:00:00	Control rutina	EnProceso
251	7	2020-10-02 12:00:00	2020-10-02 23:00:00	Debilitamiento severo	EnProceso
252	5	2022-12-31 08:00:00	2022-12-31 23:00:00	Debilitamiento severo	EnProceso
253	2	2022-06-11 06:00:00	2022-06-12 16:00:00	Intoxicación	Cancelada
254	5	2022-01-26 14:00:00	2022-01-26 17:00:00	Envenenamiento	Finalizada
255	4	2023-08-28 05:00:00	2023-08-29 15:00:00	Debilitamiento severo	Cancelada
256	3	2022-10-20 21:00:00	2022-10-22 06:00:00	Revisión post-evolución	EnProceso
257	8	2020-01-05 08:00:00	2020-01-06 16:00:00	Fiebre	Finalizada
258	7	2023-07-09 02:00:00	2023-07-10 17:00:00	Fiebre	Cancelada
259	7	2020-09-14 20:00:00	2020-09-15 05:00:00	Debilitamiento severo	Cancelada
260	1	2021-05-14 03:00:00	2021-05-15 19:00:00	Debilitamiento severo	EnProceso
261	1	2020-04-30 07:00:00	2020-05-02 03:00:00	Fiebre	Cancelada
262	1	2022-10-08 11:00:00	2022-10-09 21:00:00	Alergia	EnProceso
263	8	2023-08-26 02:00:00	2023-08-27 15:00:00	Debilitamiento severo	Cancelada
264	6	2020-02-14 06:00:00	2020-02-14 20:00:00	Luxación	Cancelada
265	3	2020-12-04 14:00:00	2020-12-05 19:00:00	Revisión post-evolución	Cancelada
266	10	2021-10-06 15:00:00	2021-10-08 06:00:00	Fatiga extrema	Finalizada
267	3	2023-10-28 13:00:00	2023-10-28 15:00:00	Intoxicación	Finalizada
268	7	2023-09-02 05:00:00	2023-09-02 11:00:00	Envenenamiento	Finalizada
269	10	2022-10-16 06:00:00	2022-10-17 16:00:00	Control rutina	Cancelada
270	4	2023-07-11 13:00:00	2023-07-11 15:00:00	Quemadura	Finalizada
271	4	2021-08-19 20:00:00	2021-08-20 10:00:00	Fiebre	Finalizada
272	6	2020-03-26 22:00:00	2020-03-27 16:00:00	Alergia	Finalizada
273	6	2020-09-06 11:00:00	2020-09-07 06:00:00	Fractura	Cancelada
274	4	2022-06-22 14:00:00	2022-06-22 23:00:00	Herida de combate	Cancelada
275	7	2020-06-11 18:00:00	2020-06-13 04:00:00	Intoxicación	Finalizada
276	1	2023-07-30 19:00:00	2023-08-01 18:00:00	Fatiga extrema	EnProceso
277	4	2021-07-09 15:00:00	2021-07-11 04:00:00	Debilitamiento severo	Cancelada
278	2	2022-05-27 20:00:00	2022-05-28 14:00:00	Fractura	EnProceso
279	1	2022-10-05 07:00:00	2022-10-06 12:00:00	Quemadura	Cancelada
280	3	2022-10-09 16:00:00	2022-10-11 01:00:00	Fractura	Finalizada
281	5	2023-12-01 11:00:00	2023-12-02 01:00:00	Fractura	EnProceso
282	4	2020-08-04 22:00:00	2020-08-05 16:00:00	Quemadura	Finalizada
283	6	2022-09-24 18:00:00	2022-09-25 22:00:00	Debilitamiento severo	Cancelada
284	3	2022-10-18 18:00:00	2022-10-19 10:00:00	Fractura	EnProceso
285	9	2022-03-29 09:00:00	2022-03-30 10:00:00	Parálisis	EnProceso
286	4	2023-01-24 06:00:00	2023-01-25 22:00:00	Alergia	Finalizada
287	7	2022-04-28 03:00:00	2022-04-29 04:00:00	Control rutina	EnProceso
288	6	2022-07-09 07:00:00	2022-07-10 00:00:00	Alergia	EnProceso
289	8	2024-01-06 09:00:00	2024-01-07 19:00:00	Alergia	Cancelada
290	8	2022-09-16 10:00:00	2022-09-17 11:00:00	Fractura	Cancelada
291	7	2022-02-02 21:00:00	2022-02-04 08:00:00	Parálisis	Cancelada
292	6	2020-08-28 10:00:00	2020-08-29 09:00:00	Luxación	Cancelada
293	7	2021-05-30 15:00:00	2021-05-31 00:00:00	Herida de combate	EnProceso
294	9	2020-02-22 04:00:00	2020-02-22 19:00:00	Traumatismo	EnProceso
295	2	2022-08-27 19:00:00	2022-08-28 08:00:00	Fiebre	Finalizada
296	1	2020-07-06 15:00:00	2020-07-06 22:00:00	Fractura	Cancelada
297	2	2021-07-12 16:00:00	2021-07-14 08:00:00	Envenenamiento	EnProceso
298	7	2020-12-21 19:00:00	2020-12-23 02:00:00	Fatiga extrema	EnProceso
299	1	2023-02-12 04:00:00	2023-02-13 00:00:00	Fractura	EnProceso
300	7	2021-08-22 19:00:00	2021-08-23 17:00:00	Fiebre	Cancelada
301	7	2023-09-20 10:00:00	2023-09-21 22:00:00	Alergia	Finalizada
302	1	2020-05-29 18:00:00	2020-05-30 22:00:00	Revisión post-evolución	Finalizada
303	2	2022-07-08 03:00:00	2022-07-09 06:00:00	Traumatismo	EnProceso
304	3	2022-01-25 13:00:00	2022-01-27 13:00:00	Quemadura	Finalizada
305	8	2023-05-28 06:00:00	2023-05-29 00:00:00	Luxación	Finalizada
306	8	2021-03-17 06:00:00	2021-03-19 04:00:00	Traumatismo	Finalizada
307	10	2021-05-13 08:00:00	2021-05-15 05:00:00	Envenenamiento	Cancelada
308	8	2020-09-02 18:00:00	2020-09-03 17:00:00	Control rutina	Finalizada
309	3	2020-05-02 12:00:00	2020-05-03 15:00:00	Herida de combate	Cancelada
310	7	2021-03-23 07:00:00	2021-03-25 00:00:00	Traumatismo	Finalizada
311	6	2022-12-11 15:00:00	2022-12-13 13:00:00	Congelación	Cancelada
312	2	2023-03-31 04:00:00	2023-04-01 12:00:00	Traumatismo	Finalizada
313	3	2020-08-11 02:00:00	2020-08-11 03:00:00	Luxación	Finalizada
314	6	2021-05-15 09:00:00	2021-05-16 21:00:00	Debilitamiento severo	Cancelada
315	9	2020-06-04 16:00:00	2020-06-05 00:00:00	Fractura	Finalizada
316	4	2023-04-27 19:00:00	2023-04-29 10:00:00	Traumatismo	Cancelada
317	3	2020-05-25 16:00:00	2020-05-26 21:00:00	Quemadura	Finalizada
318	6	2023-08-08 22:00:00	2023-08-09 21:00:00	Luxación	EnProceso
319	4	2021-08-08 22:00:00	2021-08-10 01:00:00	Envenenamiento	Finalizada
320	6	2022-02-12 09:00:00	2022-02-13 11:00:00	Control rutina	Finalizada
321	8	2020-10-03 06:00:00	2020-10-03 12:00:00	Revisión post-evolución	EnProceso
322	8	2021-02-11 05:00:00	2021-02-12 04:00:00	Luxación	EnProceso
323	4	2024-01-23 13:00:00	2024-01-23 19:00:00	Debilitamiento severo	Cancelada
324	4	2022-05-10 11:00:00	2022-05-10 17:00:00	Revisión post-evolución	EnProceso
325	8	2020-01-23 21:00:00	2020-01-25 06:00:00	Alergia	EnProceso
326	9	2021-10-15 01:00:00	2021-10-16 07:00:00	Fractura	Finalizada
327	5	2023-04-22 12:00:00	2023-04-23 08:00:00	Herida de combate	EnProceso
328	10	2023-04-27 03:00:00	2023-04-28 03:00:00	Debilitamiento severo	Finalizada
329	3	2021-06-10 08:00:00	2021-06-10 16:00:00	Quemadura	Finalizada
330	4	2021-11-22 01:00:00	2021-11-22 12:00:00	Intoxicación	EnProceso
331	1	2020-05-05 10:00:00	2020-05-05 22:00:00	Control rutina	EnProceso
332	6	2020-07-04 15:00:00	2020-07-06 12:00:00	Traumatismo	EnProceso
333	2	2023-09-06 16:00:00	2023-09-06 19:00:00	Traumatismo	EnProceso
334	6	2023-05-14 22:00:00	2023-05-15 11:00:00	Herida de combate	Cancelada
335	7	2020-12-19 10:00:00	2020-12-20 10:00:00	Fatiga extrema	Finalizada
336	7	2022-06-05 08:00:00	2022-06-06 17:00:00	Fatiga extrema	Finalizada
337	8	2020-12-15 21:00:00	2020-12-16 15:00:00	Traumatismo	Finalizada
338	3	2022-09-03 21:00:00	2022-09-04 15:00:00	Revisión post-evolución	EnProceso
339	10	2020-01-15 01:00:00	2020-01-17 00:00:00	Fiebre	EnProceso
340	3	2021-11-30 21:00:00	2021-12-01 05:00:00	Parálisis	EnProceso
341	1	2022-11-07 16:00:00	2022-11-07 18:00:00	Control rutina	Cancelada
342	4	2020-06-12 03:00:00	2020-06-13 00:00:00	Quemadura	EnProceso
343	1	2022-09-12 03:00:00	2022-09-13 02:00:00	Quemadura	Cancelada
344	1	2022-01-23 09:00:00	2022-01-25 00:00:00	Envenenamiento	Cancelada
345	10	2021-04-15 18:00:00	2021-04-17 18:00:00	Intoxicación	Finalizada
346	10	2021-08-03 16:00:00	2021-08-05 02:00:00	Fractura	Cancelada
347	3	2022-01-19 14:00:00	2022-01-19 19:00:00	Debilitamiento severo	Finalizada
348	10	2022-02-16 19:00:00	2022-02-17 13:00:00	Parálisis	EnProceso
349	1	2020-12-16 19:00:00	2020-12-18 10:00:00	Envenenamiento	EnProceso
350	9	2020-03-11 07:00:00	2020-03-13 00:00:00	Luxación	Cancelada
351	10	2022-11-16 12:00:00	2022-11-17 17:00:00	Parálisis	Finalizada
352	5	2022-07-31 23:00:00	2022-08-01 10:00:00	Traumatismo	Cancelada
353	6	2020-03-10 22:00:00	2020-03-12 13:00:00	Congelación	Finalizada
354	10	2023-04-27 04:00:00	2023-04-27 21:00:00	Traumatismo	Finalizada
355	4	2022-01-13 00:00:00	2022-01-14 20:00:00	Fiebre	Cancelada
356	1	2022-09-18 17:00:00	2022-09-20 16:00:00	Parálisis	Finalizada
357	7	2021-01-01 08:00:00	2021-01-02 16:00:00	Fatiga extrema	Cancelada
358	7	2022-12-14 03:00:00	2022-12-14 10:00:00	Envenenamiento	Cancelada
359	9	2020-07-23 19:00:00	2020-07-24 15:00:00	Congelación	Cancelada
360	10	2023-01-08 06:00:00	2023-01-09 00:00:00	Congelación	Finalizada
361	1	2024-01-30 03:00:00	2024-01-30 08:00:00	Intoxicación	Finalizada
362	5	2021-12-28 05:00:00	2021-12-28 22:00:00	Control rutina	Cancelada
363	10	2020-04-27 09:00:00	2020-04-28 03:00:00	Control rutina	Cancelada
364	8	2022-01-20 08:00:00	2022-01-21 15:00:00	Intoxicación	Cancelada
365	7	2023-09-04 04:00:00	2023-09-05 20:00:00	Fatiga extrema	EnProceso
366	6	2020-03-07 05:00:00	2020-03-09 04:00:00	Alergia	EnProceso
367	6	2023-09-23 13:00:00	2023-09-25 04:00:00	Herida de combate	Cancelada
368	2	2021-09-22 14:00:00	2021-09-23 20:00:00	Traumatismo	EnProceso
369	10	2021-08-22 16:00:00	2021-08-24 08:00:00	Fatiga extrema	Finalizada
370	6	2023-08-05 12:00:00	2023-08-05 13:00:00	Traumatismo	EnProceso
371	5	2023-11-20 14:00:00	2023-11-21 20:00:00	Quemadura	Cancelada
372	7	2020-11-27 21:00:00	2020-11-28 19:00:00	Herida de combate	EnProceso
373	7	2023-12-28 15:00:00	2023-12-29 14:00:00	Fractura	EnProceso
374	7	2023-02-01 12:00:00	2023-02-02 19:00:00	Envenenamiento	Finalizada
375	9	2023-09-17 19:00:00	2023-09-18 14:00:00	Debilitamiento severo	EnProceso
376	6	2022-07-18 11:00:00	2022-07-18 15:00:00	Traumatismo	Cancelada
377	6	2023-05-02 21:00:00	2023-05-03 15:00:00	Debilitamiento severo	Cancelada
378	8	2020-10-29 22:00:00	2020-10-31 00:00:00	Fatiga extrema	Cancelada
379	9	2023-11-26 01:00:00	2023-11-27 22:00:00	Revisión post-evolución	Finalizada
380	8	2023-04-17 16:00:00	2023-04-18 14:00:00	Control rutina	Finalizada
381	8	2022-10-17 20:00:00	2022-10-19 05:00:00	Parálisis	EnProceso
382	2	2021-03-31 16:00:00	2021-04-01 07:00:00	Envenenamiento	EnProceso
383	9	2020-02-10 19:00:00	2020-02-10 23:00:00	Fractura	Cancelada
384	9	2020-02-10 08:00:00	2020-02-11 08:00:00	Debilitamiento severo	Finalizada
385	6	2023-10-21 14:00:00	2023-10-23 00:00:00	Intoxicación	Cancelada
386	3	2020-12-12 20:00:00	2020-12-13 22:00:00	Herida de combate	Finalizada
387	6	2020-12-21 06:00:00	2020-12-22 04:00:00	Fatiga extrema	Finalizada
388	1	2023-07-12 06:00:00	2023-07-13 19:00:00	Congelación	Finalizada
389	1	2020-07-29 06:00:00	2020-07-29 23:00:00	Herida de combate	Finalizada
390	6	2022-08-21 00:00:00	2022-08-22 14:00:00	Luxación	Cancelada
391	8	2023-03-30 08:00:00	2023-03-30 10:00:00	Parálisis	Cancelada
392	9	2021-08-12 02:00:00	2021-08-13 01:00:00	Luxación	Finalizada
393	1	2020-11-04 01:00:00	2020-11-04 03:00:00	Parálisis	EnProceso
394	7	2020-10-30 08:00:00	2020-10-31 06:00:00	Debilitamiento severo	EnProceso
395	4	2023-05-08 01:00:00	2023-05-09 19:00:00	Herida de combate	EnProceso
396	5	2023-08-27 19:00:00	2023-08-29 17:00:00	Traumatismo	Finalizada
397	9	2021-05-30 18:00:00	2021-05-31 17:00:00	Envenenamiento	Finalizada
398	2	2020-12-28 15:00:00	2020-12-29 16:00:00	Quemadura	Finalizada
399	10	2022-07-18 11:00:00	2022-07-18 15:00:00	Alergia	EnProceso
400	4	2020-06-20 12:00:00	2020-06-21 16:00:00	Debilitamiento severo	Cancelada
401	6	2022-06-09 11:00:00	2022-06-09 16:00:00	Revisión post-evolución	Finalizada
402	9	2023-08-03 13:00:00	2023-08-05 00:00:00	Envenenamiento	Cancelada
403	10	2023-02-11 21:00:00	2023-02-12 03:00:00	Herida de combate	Finalizada
404	10	2024-01-19 02:00:00	2024-01-19 05:00:00	Control rutina	EnProceso
405	6	2023-11-17 17:00:00	2023-11-18 13:00:00	Debilitamiento severo	Cancelada
406	5	2024-01-17 13:00:00	2024-01-18 09:00:00	Parálisis	Cancelada
407	1	2020-11-24 10:00:00	2020-11-26 02:00:00	Fatiga extrema	EnProceso
408	10	2022-08-14 01:00:00	2022-08-15 08:00:00	Alergia	EnProceso
409	1	2022-01-01 01:00:00	2022-01-02 07:00:00	Fiebre	Finalizada
410	4	2020-08-14 09:00:00	2020-08-15 01:00:00	Parálisis	EnProceso
411	9	2022-10-19 22:00:00	2022-10-20 19:00:00	Debilitamiento severo	Finalizada
412	3	2021-04-28 15:00:00	2021-04-29 08:00:00	Intoxicación	EnProceso
413	1	2020-09-22 14:00:00	2020-09-23 11:00:00	Congelación	Cancelada
414	10	2020-10-26 17:00:00	2020-10-27 16:00:00	Quemadura	Cancelada
415	8	2022-03-12 07:00:00	2022-03-13 19:00:00	Traumatismo	Cancelada
416	5	2024-01-17 04:00:00	2024-01-18 02:00:00	Quemadura	Cancelada
417	3	2021-10-10 05:00:00	2021-10-11 10:00:00	Fiebre	Cancelada
418	1	2023-07-21 05:00:00	2023-07-23 01:00:00	Parálisis	Cancelada
419	4	2021-12-16 15:00:00	2021-12-16 18:00:00	Revisión post-evolución	Finalizada
420	10	2020-02-15 20:00:00	2020-02-16 11:00:00	Congelación	Finalizada
421	10	2020-10-13 20:00:00	2020-10-14 02:00:00	Fiebre	Finalizada
422	5	2024-01-05 06:00:00	2024-01-06 09:00:00	Herida de combate	Cancelada
423	10	2021-07-25 16:00:00	2021-07-25 18:00:00	Luxación	Cancelada
424	9	2023-08-05 15:00:00	2023-08-06 13:00:00	Fiebre	EnProceso
425	9	2021-07-24 19:00:00	2021-07-24 22:00:00	Quemadura	Finalizada
426	8	2021-04-16 03:00:00	2021-04-17 08:00:00	Control rutina	Cancelada
427	10	2021-06-15 12:00:00	2021-06-17 05:00:00	Parálisis	Cancelada
428	4	2021-07-31 13:00:00	2021-07-31 16:00:00	Intoxicación	EnProceso
429	7	2023-12-28 04:00:00	2023-12-29 09:00:00	Fatiga extrema	Finalizada
430	4	2020-07-22 16:00:00	2020-07-23 19:00:00	Debilitamiento severo	Cancelada
431	9	2022-07-14 16:00:00	2022-07-14 17:00:00	Herida de combate	EnProceso
432	10	2022-04-12 05:00:00	2022-04-12 21:00:00	Traumatismo	Cancelada
433	4	2020-08-13 15:00:00	2020-08-15 03:00:00	Debilitamiento severo	Finalizada
434	5	2023-02-03 01:00:00	2023-02-04 15:00:00	Fiebre	Cancelada
435	4	2022-12-25 14:00:00	2022-12-26 11:00:00	Quemadura	Cancelada
436	3	2020-02-28 16:00:00	2020-03-01 07:00:00	Debilitamiento severo	EnProceso
437	8	2022-10-23 10:00:00	2022-10-25 01:00:00	Fractura	Cancelada
438	3	2022-10-12 01:00:00	2022-10-13 21:00:00	Debilitamiento severo	Cancelada
439	3	2021-01-12 09:00:00	2021-01-13 00:00:00	Fatiga extrema	Cancelada
440	3	2023-03-10 15:00:00	2023-03-12 13:00:00	Traumatismo	EnProceso
441	7	2022-05-24 08:00:00	2022-05-25 09:00:00	Revisión post-evolución	EnProceso
442	3	2021-12-14 21:00:00	2021-12-16 19:00:00	Debilitamiento severo	Finalizada
443	4	2021-08-02 14:00:00	2021-08-03 04:00:00	Intoxicación	Finalizada
444	6	2021-08-19 09:00:00	2021-08-20 01:00:00	Control rutina	Finalizada
445	1	2023-09-10 00:00:00	2023-09-11 08:00:00	Envenenamiento	EnProceso
446	5	2020-07-01 22:00:00	2020-07-02 07:00:00	Luxación	Finalizada
447	4	2023-02-06 02:00:00	2023-02-07 15:00:00	Debilitamiento severo	Finalizada
448	2	2022-11-18 20:00:00	2022-11-19 02:00:00	Luxación	Finalizada
449	7	2022-06-13 01:00:00	2022-06-13 16:00:00	Control rutina	Cancelada
450	3	2021-02-28 10:00:00	2021-03-01 23:00:00	Control rutina	Finalizada
451	2	2020-06-08 00:00:00	2020-06-08 07:00:00	Control rutina	Cancelada
452	9	2021-03-23 09:00:00	2021-03-23 14:00:00	Fractura	Finalizada
453	8	2020-02-23 16:00:00	2020-02-25 00:00:00	Traumatismo	Cancelada
454	3	2021-05-08 10:00:00	2021-05-09 17:00:00	Fractura	EnProceso
455	5	2020-10-07 07:00:00	2020-10-08 15:00:00	Herida de combate	Finalizada
456	4	2020-05-26 11:00:00	2020-05-27 18:00:00	Debilitamiento severo	EnProceso
457	10	2020-02-03 19:00:00	2020-02-05 19:00:00	Intoxicación	Cancelada
458	7	2021-02-02 09:00:00	2021-02-02 13:00:00	Fractura	Finalizada
459	9	2022-06-14 10:00:00	2022-06-16 09:00:00	Control rutina	EnProceso
460	2	2021-09-03 10:00:00	2021-09-03 18:00:00	Control rutina	Finalizada
461	7	2023-07-28 01:00:00	2023-07-29 21:00:00	Debilitamiento severo	Cancelada
462	6	2021-05-22 04:00:00	2021-05-22 11:00:00	Control rutina	Cancelada
463	8	2020-11-15 07:00:00	2020-11-17 06:00:00	Luxación	EnProceso
464	3	2020-06-02 10:00:00	2020-06-02 17:00:00	Fatiga extrema	EnProceso
465	6	2020-05-01 11:00:00	2020-05-02 17:00:00	Parálisis	Cancelada
466	10	2023-10-16 08:00:00	2023-10-16 20:00:00	Herida de combate	Finalizada
467	3	2024-01-05 03:00:00	2024-01-06 10:00:00	Debilitamiento severo	Finalizada
468	4	2022-11-09 03:00:00	2022-11-10 21:00:00	Luxación	Cancelada
469	2	2021-08-05 02:00:00	2021-08-06 16:00:00	Congelación	EnProceso
470	7	2021-04-28 01:00:00	2021-04-29 21:00:00	Control rutina	Cancelada
471	10	2020-07-16 10:00:00	2020-07-17 21:00:00	Envenenamiento	Finalizada
472	5	2020-09-26 05:00:00	2020-09-27 10:00:00	Debilitamiento severo	Cancelada
473	4	2024-01-20 18:00:00	2024-01-20 22:00:00	Fractura	Cancelada
474	6	2022-05-23 03:00:00	2022-05-24 18:00:00	Revisión post-evolución	EnProceso
475	9	2021-01-08 22:00:00	2021-01-10 03:00:00	Control rutina	Finalizada
476	9	2021-08-11 16:00:00	2021-08-13 04:00:00	Herida de combate	Finalizada
477	6	2020-01-29 17:00:00	2020-01-30 11:00:00	Alergia	EnProceso
478	7	2021-12-13 15:00:00	2021-12-14 21:00:00	Fatiga extrema	Finalizada
479	6	2021-08-19 01:00:00	2021-08-20 09:00:00	Herida de combate	EnProceso
480	6	2023-09-17 11:00:00	2023-09-17 19:00:00	Quemadura	EnProceso
481	6	2021-04-29 08:00:00	2021-04-29 10:00:00	Luxación	EnProceso
482	5	2023-03-16 11:00:00	2023-03-17 17:00:00	Fractura	Cancelada
483	8	2022-05-03 01:00:00	2022-05-03 23:00:00	Parálisis	Cancelada
484	3	2022-07-14 09:00:00	2022-07-14 12:00:00	Parálisis	EnProceso
485	2	2020-01-18 12:00:00	2020-01-20 07:00:00	Revisión post-evolución	EnProceso
486	5	2022-08-27 13:00:00	2022-08-28 21:00:00	Fractura	EnProceso
487	4	2020-11-20 21:00:00	2020-11-21 00:00:00	Luxación	EnProceso
488	3	2022-01-10 12:00:00	2022-01-12 02:00:00	Herida de combate	Finalizada
489	6	2021-07-04 17:00:00	2021-07-06 02:00:00	Quemadura	Finalizada
490	8	2022-05-23 23:00:00	2022-05-25 07:00:00	Debilitamiento severo	Cancelada
491	10	2021-08-22 12:00:00	2021-08-24 08:00:00	Fatiga extrema	Finalizada
492	8	2020-08-15 05:00:00	2020-08-16 07:00:00	Intoxicación	Cancelada
493	4	2020-04-05 18:00:00	2020-04-06 20:00:00	Revisión post-evolución	Cancelada
494	1	2023-03-05 22:00:00	2023-03-07 01:00:00	Luxación	Cancelada
495	2	2021-10-21 10:00:00	2021-10-23 09:00:00	Fatiga extrema	Cancelada
496	9	2024-01-20 08:00:00	2024-01-22 04:00:00	Debilitamiento severo	Finalizada
497	3	2022-05-06 10:00:00	2022-05-06 19:00:00	Envenenamiento	Finalizada
498	6	2020-09-30 07:00:00	2020-10-02 03:00:00	Control rutina	EnProceso
499	8	2020-01-05 15:00:00	2020-01-07 01:00:00	Parálisis	EnProceso
500	1	2023-10-22 02:00:00	2023-10-23 03:00:00	Fatiga extrema	EnProceso
501	7	2020-04-29 06:00:00	2020-04-29 17:00:00	Herida de combate	Finalizada
502	5	2022-11-28 08:00:00	2022-11-30 07:00:00	Fatiga extrema	EnProceso
503	8	2022-09-15 02:00:00	2022-09-15 23:00:00	Congelación	Finalizada
504	3	2021-07-28 17:00:00	2021-07-29 22:00:00	Fatiga extrema	Finalizada
505	8	2023-01-24 02:00:00	2023-01-26 01:00:00	Fiebre	Finalizada
506	10	2020-08-08 17:00:00	2020-08-09 02:00:00	Alergia	Finalizada
507	7	2023-04-22 04:00:00	2023-04-22 12:00:00	Fatiga extrema	EnProceso
508	6	2020-05-14 06:00:00	2020-05-14 23:00:00	Luxación	Cancelada
509	9	2022-07-20 20:00:00	2022-07-21 18:00:00	Parálisis	EnProceso
510	8	2022-09-13 07:00:00	2022-09-15 03:00:00	Control rutina	EnProceso
511	9	2023-10-18 22:00:00	2023-10-19 10:00:00	Revisión post-evolución	Cancelada
512	7	2022-10-14 01:00:00	2022-10-15 02:00:00	Congelación	Cancelada
513	3	2020-11-02 09:00:00	2020-11-04 01:00:00	Fiebre	Finalizada
514	10	2023-09-27 13:00:00	2023-09-29 13:00:00	Fiebre	Finalizada
515	7	2021-08-27 10:00:00	2021-08-27 12:00:00	Fractura	Finalizada
516	3	2022-01-04 14:00:00	2022-01-05 16:00:00	Quemadura	EnProceso
517	7	2020-04-02 17:00:00	2020-04-03 07:00:00	Herida de combate	EnProceso
518	7	2022-12-09 16:00:00	2022-12-10 02:00:00	Alergia	Cancelada
519	6	2022-05-24 01:00:00	2022-05-24 22:00:00	Traumatismo	Finalizada
520	3	2020-03-13 07:00:00	2020-03-14 09:00:00	Intoxicación	EnProceso
521	10	2023-06-02 05:00:00	2023-06-02 14:00:00	Intoxicación	EnProceso
522	1	2021-07-05 14:00:00	2021-07-07 00:00:00	Intoxicación	Finalizada
523	4	2021-04-25 19:00:00	2021-04-27 19:00:00	Debilitamiento severo	Cancelada
524	7	2022-08-12 18:00:00	2022-08-14 00:00:00	Debilitamiento severo	Cancelada
525	5	2023-08-30 12:00:00	2023-08-30 20:00:00	Debilitamiento severo	Finalizada
526	4	2021-01-31 15:00:00	2021-02-02 08:00:00	Fiebre	Finalizada
527	10	2023-07-28 11:00:00	2023-07-30 06:00:00	Herida de combate	Cancelada
528	1	2020-11-06 02:00:00	2020-11-06 13:00:00	Envenenamiento	Cancelada
529	9	2021-04-21 15:00:00	2021-04-21 18:00:00	Alergia	Cancelada
530	8	2022-03-01 05:00:00	2022-03-02 17:00:00	Revisión post-evolución	Finalizada
531	6	2020-06-20 16:00:00	2020-06-21 12:00:00	Alergia	Cancelada
532	2	2020-02-09 23:00:00	2020-02-10 01:00:00	Luxación	EnProceso
533	6	2023-06-28 22:00:00	2023-06-29 03:00:00	Traumatismo	Finalizada
534	6	2023-11-21 14:00:00	2023-11-23 02:00:00	Luxación	Cancelada
535	6	2023-11-16 09:00:00	2023-11-16 23:00:00	Herida de combate	Cancelada
536	2	2020-02-25 06:00:00	2020-02-26 12:00:00	Congelación	Finalizada
537	8	2024-01-05 05:00:00	2024-01-05 16:00:00	Fiebre	Cancelada
538	5	2023-04-05 18:00:00	2023-04-06 11:00:00	Herida de combate	EnProceso
539	2	2020-11-18 05:00:00	2020-11-18 13:00:00	Fatiga extrema	EnProceso
540	4	2022-07-27 00:00:00	2022-07-28 04:00:00	Alergia	Finalizada
541	7	2022-04-12 20:00:00	2022-04-13 07:00:00	Fatiga extrema	Cancelada
542	8	2022-08-31 03:00:00	2022-08-31 04:00:00	Fatiga extrema	EnProceso
543	3	2022-02-25 02:00:00	2022-02-26 06:00:00	Debilitamiento severo	EnProceso
544	6	2022-11-17 16:00:00	2022-11-18 06:00:00	Revisión post-evolución	Cancelada
545	8	2020-11-30 08:00:00	2020-12-01 21:00:00	Parálisis	Finalizada
546	4	2020-01-23 09:00:00	2020-01-23 13:00:00	Fractura	EnProceso
547	10	2021-01-22 02:00:00	2021-01-24 02:00:00	Congelación	Cancelada
548	4	2023-12-14 19:00:00	2023-12-16 05:00:00	Fractura	EnProceso
549	5	2020-01-19 01:00:00	2020-01-19 12:00:00	Control rutina	EnProceso
550	1	2022-11-17 16:00:00	2022-11-18 14:00:00	Fiebre	Finalizada
551	4	2021-07-04 21:00:00	2021-07-06 05:00:00	Fractura	Finalizada
552	4	2020-12-14 22:00:00	2020-12-15 12:00:00	Fractura	Finalizada
553	9	2020-07-11 09:00:00	2020-07-11 14:00:00	Quemadura	EnProceso
554	4	2020-12-03 07:00:00	2020-12-04 06:00:00	Fractura	Cancelada
555	3	2022-09-24 08:00:00	2022-09-26 02:00:00	Intoxicación	EnProceso
556	7	2022-12-26 22:00:00	2022-12-28 16:00:00	Revisión post-evolución	Cancelada
557	1	2022-01-10 09:00:00	2022-01-12 06:00:00	Herida de combate	Cancelada
558	10	2020-03-03 22:00:00	2020-03-04 14:00:00	Envenenamiento	Finalizada
559	9	2021-11-15 19:00:00	2021-11-16 15:00:00	Alergia	Finalizada
560	10	2021-02-04 03:00:00	2021-02-05 18:00:00	Herida de combate	Cancelada
561	2	2023-04-01 01:00:00	2023-04-02 19:00:00	Parálisis	Finalizada
562	3	2022-08-18 17:00:00	2022-08-19 17:00:00	Congelación	EnProceso
563	8	2023-02-16 01:00:00	2023-02-17 19:00:00	Alergia	EnProceso
564	9	2022-09-10 10:00:00	2022-09-11 05:00:00	Revisión post-evolución	Finalizada
565	8	2022-07-13 01:00:00	2022-07-13 02:00:00	Fiebre	Finalizada
566	10	2020-09-03 10:00:00	2020-09-04 04:00:00	Revisión post-evolución	Cancelada
567	6	2021-12-16 08:00:00	2021-12-16 17:00:00	Luxación	Cancelada
568	4	2020-03-17 00:00:00	2020-03-18 13:00:00	Envenenamiento	EnProceso
569	7	2023-08-18 14:00:00	2023-08-19 11:00:00	Congelación	EnProceso
570	10	2022-07-23 08:00:00	2022-07-24 06:00:00	Intoxicación	EnProceso
571	7	2020-10-14 09:00:00	2020-10-16 05:00:00	Traumatismo	Cancelada
572	7	2020-11-18 16:00:00	2020-11-20 04:00:00	Herida de combate	Finalizada
573	2	2021-01-26 02:00:00	2021-01-26 12:00:00	Fatiga extrema	EnProceso
574	9	2022-08-03 18:00:00	2022-08-05 05:00:00	Intoxicación	EnProceso
575	10	2022-06-10 01:00:00	2022-06-10 20:00:00	Herida de combate	EnProceso
576	5	2023-04-21 06:00:00	2023-04-21 19:00:00	Control rutina	EnProceso
577	9	2021-01-12 06:00:00	2021-01-12 22:00:00	Herida de combate	Cancelada
578	1	2021-05-27 03:00:00	2021-05-28 06:00:00	Parálisis	Cancelada
579	3	2023-07-27 09:00:00	2023-07-27 20:00:00	Envenenamiento	Cancelada
580	6	2020-04-19 02:00:00	2020-04-19 23:00:00	Debilitamiento severo	Cancelada
581	3	2022-10-21 11:00:00	2022-10-23 06:00:00	Revisión post-evolución	EnProceso
582	1	2022-04-07 06:00:00	2022-04-08 13:00:00	Fiebre	Cancelada
583	1	2023-06-08 15:00:00	2023-06-09 14:00:00	Debilitamiento severo	Finalizada
584	6	2022-03-20 11:00:00	2022-03-21 22:00:00	Luxación	Finalizada
585	4	2020-03-13 14:00:00	2020-03-14 17:00:00	Alergia	Finalizada
586	8	2021-02-07 03:00:00	2021-02-07 20:00:00	Control rutina	Cancelada
587	5	2023-10-07 00:00:00	2023-10-07 23:00:00	Luxación	Finalizada
588	3	2023-03-11 00:00:00	2023-03-12 22:00:00	Control rutina	Finalizada
589	5	2021-09-26 02:00:00	2021-09-27 02:00:00	Fractura	EnProceso
590	7	2023-01-18 22:00:00	2023-01-19 20:00:00	Traumatismo	Cancelada
591	6	2020-01-07 13:00:00	2020-01-08 08:00:00	Fatiga extrema	Cancelada
592	7	2020-12-19 17:00:00	2020-12-20 20:00:00	Quemadura	Cancelada
593	9	2021-09-07 23:00:00	2021-09-09 11:00:00	Quemadura	EnProceso
594	4	2021-04-02 01:00:00	2021-04-02 15:00:00	Congelación	EnProceso
595	7	2023-03-14 18:00:00	2023-03-15 04:00:00	Luxación	Finalizada
596	1	2022-06-16 12:00:00	2022-06-17 12:00:00	Fractura	Finalizada
597	8	2024-01-08 03:00:00	2024-01-09 01:00:00	Debilitamiento severo	Finalizada
598	4	2021-07-10 02:00:00	2021-07-10 12:00:00	Herida de combate	EnProceso
599	6	2022-06-08 17:00:00	2022-06-09 19:00:00	Alergia	Finalizada
600	7	2023-12-09 16:00:00	2023-12-11 10:00:00	Fractura	Finalizada
601	1	2023-04-10 04:00:00	2023-04-12 00:00:00	Parálisis	Cancelada
602	9	2022-05-25 19:00:00	2022-05-26 15:00:00	Envenenamiento	EnProceso
603	9	2023-09-07 17:00:00	2023-09-08 18:00:00	Quemadura	EnProceso
604	1	2023-06-22 06:00:00	2023-06-23 04:00:00	Traumatismo	EnProceso
605	7	2023-08-19 16:00:00	2023-08-21 11:00:00	Fractura	Cancelada
606	3	2020-04-12 19:00:00	2020-04-14 03:00:00	Luxación	Cancelada
607	5	2021-06-07 13:00:00	2021-06-08 23:00:00	Revisión post-evolución	Finalizada
608	4	2022-08-20 06:00:00	2022-08-20 15:00:00	Envenenamiento	EnProceso
609	5	2023-10-13 15:00:00	2023-10-14 22:00:00	Luxación	EnProceso
610	7	2023-12-23 10:00:00	2023-12-25 09:00:00	Quemadura	Finalizada
611	1	2022-05-29 18:00:00	2022-05-30 09:00:00	Parálisis	Cancelada
612	2	2022-09-28 19:00:00	2022-09-30 12:00:00	Fatiga extrema	EnProceso
613	9	2022-06-05 18:00:00	2022-06-07 04:00:00	Debilitamiento severo	Cancelada
614	7	2021-05-18 19:00:00	2021-05-20 01:00:00	Envenenamiento	EnProceso
615	3	2022-09-20 07:00:00	2022-09-22 05:00:00	Fractura	Cancelada
616	10	2021-08-01 18:00:00	2021-08-02 18:00:00	Traumatismo	Cancelada
617	8	2022-12-25 07:00:00	2022-12-25 19:00:00	Traumatismo	EnProceso
618	10	2021-08-15 06:00:00	2021-08-15 12:00:00	Fatiga extrema	Finalizada
619	9	2022-12-17 10:00:00	2022-12-18 14:00:00	Congelación	Cancelada
620	6	2021-02-16 19:00:00	2021-02-16 23:00:00	Luxación	Cancelada
621	10	2020-09-07 16:00:00	2020-09-09 14:00:00	Luxación	EnProceso
622	8	2020-01-15 21:00:00	2020-01-17 18:00:00	Alergia	Finalizada
623	3	2021-06-07 19:00:00	2021-06-08 04:00:00	Parálisis	Finalizada
624	10	2022-07-20 17:00:00	2022-07-20 22:00:00	Fatiga extrema	Cancelada
625	6	2023-01-18 13:00:00	2023-01-20 06:00:00	Parálisis	EnProceso
626	6	2023-08-24 01:00:00	2023-08-25 01:00:00	Luxación	EnProceso
627	10	2023-10-25 04:00:00	2023-10-26 21:00:00	Intoxicación	Cancelada
628	5	2023-03-02 03:00:00	2023-03-03 12:00:00	Quemadura	EnProceso
629	2	2021-06-25 16:00:00	2021-06-26 13:00:00	Control rutina	Finalizada
630	10	2021-11-06 23:00:00	2021-11-08 17:00:00	Congelación	Cancelada
631	6	2022-04-30 20:00:00	2022-05-01 23:00:00	Congelación	EnProceso
632	5	2020-10-28 06:00:00	2020-10-28 14:00:00	Fatiga extrema	Finalizada
633	4	2023-04-23 14:00:00	2023-04-24 17:00:00	Parálisis	EnProceso
634	4	2023-11-04 06:00:00	2023-11-04 15:00:00	Quemadura	EnProceso
635	4	2020-01-23 21:00:00	2020-01-24 03:00:00	Envenenamiento	Finalizada
636	9	2022-05-04 22:00:00	2022-05-06 08:00:00	Luxación	Finalizada
637	3	2023-08-25 05:00:00	2023-08-26 06:00:00	Congelación	Finalizada
638	3	2020-09-04 03:00:00	2020-09-05 00:00:00	Fiebre	EnProceso
639	3	2021-09-09 10:00:00	2021-09-10 08:00:00	Alergia	Finalizada
640	8	2020-04-07 18:00:00	2020-04-07 19:00:00	Fiebre	Finalizada
641	6	2023-09-07 05:00:00	2023-09-08 05:00:00	Parálisis	Cancelada
642	8	2023-04-25 03:00:00	2023-04-25 05:00:00	Fiebre	EnProceso
643	9	2023-11-26 09:00:00	2023-11-27 03:00:00	Control rutina	Cancelada
644	5	2022-05-26 14:00:00	2022-05-28 13:00:00	Luxación	EnProceso
645	3	2022-04-01 05:00:00	2022-04-02 00:00:00	Fractura	Cancelada
646	2	2021-10-07 10:00:00	2021-10-08 04:00:00	Congelación	EnProceso
647	3	2023-08-08 22:00:00	2023-08-10 14:00:00	Debilitamiento severo	Finalizada
648	7	2022-09-28 16:00:00	2022-09-30 00:00:00	Revisión post-evolución	Finalizada
649	5	2021-07-04 18:00:00	2021-07-06 00:00:00	Envenenamiento	Finalizada
650	10	2023-07-07 16:00:00	2023-07-07 19:00:00	Control rutina	EnProceso
651	5	2020-02-20 16:00:00	2020-02-20 22:00:00	Fractura	EnProceso
652	2	2022-10-12 18:00:00	2022-10-14 01:00:00	Control rutina	Cancelada
653	7	2024-02-01 17:00:00	2024-02-02 08:00:00	Fatiga extrema	EnProceso
654	4	2023-06-18 01:00:00	2023-06-19 13:00:00	Luxación	EnProceso
655	7	2020-08-25 22:00:00	2020-08-27 16:00:00	Fiebre	Finalizada
656	8	2021-11-16 21:00:00	2021-11-18 06:00:00	Traumatismo	Cancelada
657	3	2021-05-16 10:00:00	2021-05-16 17:00:00	Herida de combate	Finalizada
658	1	2022-05-11 15:00:00	2022-05-11 23:00:00	Debilitamiento severo	Cancelada
659	6	2023-04-26 23:00:00	2023-04-28 18:00:00	Parálisis	Cancelada
660	8	2023-09-03 03:00:00	2023-09-05 00:00:00	Congelación	Finalizada
661	7	2022-08-07 19:00:00	2022-08-08 19:00:00	Luxación	EnProceso
662	7	2023-01-26 13:00:00	2023-01-27 09:00:00	Debilitamiento severo	Cancelada
663	9	2020-10-15 05:00:00	2020-10-16 03:00:00	Envenenamiento	Cancelada
664	1	2021-08-30 15:00:00	2021-08-31 15:00:00	Fatiga extrema	Finalizada
665	3	2022-09-22 17:00:00	2022-09-23 05:00:00	Envenenamiento	Finalizada
666	3	2022-09-01 13:00:00	2022-09-03 02:00:00	Luxación	Finalizada
667	9	2023-02-20 00:00:00	2023-02-20 08:00:00	Envenenamiento	Finalizada
668	4	2022-07-27 05:00:00	2022-07-27 21:00:00	Alergia	EnProceso
669	8	2023-12-06 05:00:00	2023-12-06 11:00:00	Alergia	EnProceso
670	1	2022-12-28 18:00:00	2022-12-29 21:00:00	Traumatismo	EnProceso
671	6	2021-08-23 11:00:00	2021-08-24 08:00:00	Herida de combate	Finalizada
672	8	2021-09-05 16:00:00	2021-09-07 04:00:00	Debilitamiento severo	EnProceso
673	2	2023-01-23 00:00:00	2023-01-24 04:00:00	Congelación	Finalizada
674	6	2022-06-13 15:00:00	2022-06-14 12:00:00	Traumatismo	EnProceso
675	9	2023-04-20 13:00:00	2023-04-21 12:00:00	Alergia	Finalizada
676	9	2023-02-23 17:00:00	2023-02-24 06:00:00	Herida de combate	Finalizada
677	8	2020-03-13 21:00:00	2020-03-15 10:00:00	Alergia	Finalizada
678	9	2020-10-04 19:00:00	2020-10-06 11:00:00	Herida de combate	Cancelada
679	2	2023-08-26 14:00:00	2023-08-27 05:00:00	Traumatismo	EnProceso
680	8	2022-05-12 20:00:00	2022-05-13 16:00:00	Quemadura	Finalizada
681	6	2022-06-22 02:00:00	2022-06-23 18:00:00	Envenenamiento	Cancelada
682	5	2023-12-27 04:00:00	2023-12-28 02:00:00	Herida de combate	Cancelada
683	9	2024-02-08 09:00:00	2024-02-10 03:00:00	Congelación	EnProceso
684	4	2023-11-23 10:00:00	2023-11-24 21:00:00	Traumatismo	Finalizada
685	2	2020-06-05 12:00:00	2020-06-06 02:00:00	Alergia	Finalizada
686	4	2020-09-14 20:00:00	2020-09-15 15:00:00	Parálisis	EnProceso
687	4	2021-04-01 14:00:00	2021-04-02 13:00:00	Envenenamiento	Cancelada
688	8	2021-05-06 11:00:00	2021-05-07 20:00:00	Traumatismo	EnProceso
689	8	2021-02-13 21:00:00	2021-02-15 12:00:00	Traumatismo	Finalizada
690	5	2022-10-02 20:00:00	2022-10-03 14:00:00	Traumatismo	Finalizada
691	3	2020-09-20 02:00:00	2020-09-21 03:00:00	Congelación	Cancelada
692	8	2022-04-01 03:00:00	2022-04-02 13:00:00	Quemadura	Finalizada
693	6	2023-10-14 10:00:00	2023-10-14 20:00:00	Intoxicación	Cancelada
694	4	2020-05-28 16:00:00	2020-05-30 07:00:00	Fiebre	EnProceso
695	8	2022-10-11 20:00:00	2022-10-13 08:00:00	Quemadura	Cancelada
696	3	2020-01-24 07:00:00	2020-01-25 00:00:00	Herida de combate	Cancelada
697	2	2021-12-11 11:00:00	2021-12-13 03:00:00	Fiebre	EnProceso
698	4	2023-06-10 07:00:00	2023-06-11 15:00:00	Quemadura	EnProceso
699	6	2022-03-24 02:00:00	2022-03-24 12:00:00	Quemadura	Cancelada
700	10	2024-01-19 18:00:00	2024-01-20 02:00:00	Intoxicación	EnProceso
701	6	2020-10-01 19:00:00	2020-10-02 11:00:00	Congelación	EnProceso
702	6	2023-02-20 01:00:00	2023-02-20 04:00:00	Fiebre	Finalizada
703	10	2023-03-18 14:00:00	2023-03-19 16:00:00	Debilitamiento severo	EnProceso
704	4	2021-02-01 14:00:00	2021-02-03 07:00:00	Revisión post-evolución	Cancelada
705	4	2020-12-05 22:00:00	2020-12-06 17:00:00	Quemadura	Cancelada
706	4	2022-05-26 17:00:00	2022-05-27 06:00:00	Quemadura	Finalizada
707	2	2021-10-14 21:00:00	2021-10-16 11:00:00	Quemadura	EnProceso
708	4	2020-11-24 09:00:00	2020-11-24 12:00:00	Fractura	Finalizada
709	7	2022-11-09 04:00:00	2022-11-11 03:00:00	Parálisis	Finalizada
710	3	2023-01-06 15:00:00	2023-01-06 17:00:00	Herida de combate	Finalizada
711	3	2020-09-03 01:00:00	2020-09-03 17:00:00	Control rutina	Finalizada
712	4	2021-10-28 04:00:00	2021-10-29 01:00:00	Herida de combate	EnProceso
713	9	2020-07-22 20:00:00	2020-07-24 14:00:00	Quemadura	Cancelada
714	3	2022-09-26 21:00:00	2022-09-28 19:00:00	Revisión post-evolución	EnProceso
715	1	2022-10-06 17:00:00	2022-10-08 10:00:00	Traumatismo	EnProceso
716	2	2023-09-27 05:00:00	2023-09-27 13:00:00	Congelación	EnProceso
717	6	2020-07-27 11:00:00	2020-07-28 15:00:00	Debilitamiento severo	Cancelada
718	9	2022-05-05 21:00:00	2022-05-06 05:00:00	Quemadura	Finalizada
719	5	2023-05-12 09:00:00	2023-05-13 01:00:00	Herida de combate	EnProceso
720	9	2020-06-11 10:00:00	2020-06-11 21:00:00	Fiebre	Cancelada
721	3	2020-01-06 09:00:00	2020-01-07 23:00:00	Fiebre	Cancelada
722	8	2020-10-01 02:00:00	2020-10-01 05:00:00	Revisión post-evolución	EnProceso
723	8	2021-10-16 17:00:00	2021-10-17 18:00:00	Intoxicación	EnProceso
724	4	2023-02-16 17:00:00	2023-02-17 06:00:00	Fatiga extrema	EnProceso
725	2	2023-04-16 03:00:00	2023-04-16 22:00:00	Fiebre	Finalizada
726	8	2024-01-18 15:00:00	2024-01-20 07:00:00	Fiebre	Finalizada
727	1	2021-12-21 03:00:00	2021-12-21 17:00:00	Debilitamiento severo	EnProceso
728	3	2022-11-08 17:00:00	2022-11-09 06:00:00	Fiebre	EnProceso
729	9	2023-05-31 09:00:00	2023-06-02 09:00:00	Parálisis	Cancelada
730	9	2023-03-19 17:00:00	2023-03-21 17:00:00	Fatiga extrema	EnProceso
731	9	2022-11-28 07:00:00	2022-11-29 19:00:00	Fiebre	EnProceso
732	10	2022-11-25 22:00:00	2022-11-26 00:00:00	Parálisis	EnProceso
733	3	2023-11-17 21:00:00	2023-11-19 10:00:00	Congelación	Cancelada
734	3	2020-12-05 07:00:00	2020-12-05 17:00:00	Congelación	Finalizada
735	10	2023-10-10 22:00:00	2023-10-12 20:00:00	Intoxicación	Finalizada
736	5	2021-07-15 03:00:00	2021-07-16 09:00:00	Quemadura	Cancelada
737	9	2022-11-17 15:00:00	2022-11-19 10:00:00	Luxación	Cancelada
738	1	2020-02-15 03:00:00	2020-02-15 13:00:00	Intoxicación	Finalizada
739	4	2020-10-13 17:00:00	2020-10-15 15:00:00	Alergia	EnProceso
740	2	2020-06-22 08:00:00	2020-06-23 15:00:00	Revisión post-evolución	Finalizada
741	1	2023-03-25 02:00:00	2023-03-26 06:00:00	Control rutina	Cancelada
742	5	2020-10-09 20:00:00	2020-10-11 08:00:00	Herida de combate	EnProceso
743	10	2021-04-25 04:00:00	2021-04-25 10:00:00	Revisión post-evolución	Cancelada
744	10	2021-04-07 05:00:00	2021-04-07 23:00:00	Alergia	Finalizada
745	2	2022-01-20 18:00:00	2022-01-22 15:00:00	Herida de combate	Finalizada
746	5	2021-02-15 15:00:00	2021-02-17 02:00:00	Traumatismo	EnProceso
747	2	2021-07-11 20:00:00	2021-07-12 16:00:00	Traumatismo	Finalizada
748	8	2021-04-06 18:00:00	2021-04-07 17:00:00	Control rutina	Cancelada
749	1	2020-11-22 16:00:00	2020-11-24 01:00:00	Fiebre	Finalizada
750	5	2023-01-27 03:00:00	2023-01-28 21:00:00	Intoxicación	Cancelada
751	5	2023-09-02 04:00:00	2023-09-02 18:00:00	Alergia	Cancelada
752	1	2020-12-20 22:00:00	2020-12-21 04:00:00	Fatiga extrema	EnProceso
753	9	2022-07-01 00:00:00	2022-07-02 15:00:00	Fiebre	Cancelada
754	1	2022-10-22 03:00:00	2022-10-24 00:00:00	Debilitamiento severo	Cancelada
755	8	2021-10-26 07:00:00	2021-10-27 11:00:00	Debilitamiento severo	Finalizada
756	8	2022-12-18 05:00:00	2022-12-18 19:00:00	Control rutina	EnProceso
757	6	2023-07-15 05:00:00	2023-07-16 22:00:00	Control rutina	Finalizada
758	4	2021-07-06 18:00:00	2021-07-08 04:00:00	Congelación	Cancelada
759	5	2020-02-29 01:00:00	2020-02-29 23:00:00	Luxación	Cancelada
760	5	2023-12-05 22:00:00	2023-12-07 21:00:00	Fatiga extrema	Cancelada
761	1	2023-02-19 14:00:00	2023-02-20 10:00:00	Luxación	Cancelada
762	5	2022-07-06 18:00:00	2022-07-08 17:00:00	Revisión post-evolución	EnProceso
763	6	2021-05-12 13:00:00	2021-05-12 15:00:00	Fiebre	Finalizada
764	3	2022-06-18 02:00:00	2022-06-19 03:00:00	Debilitamiento severo	Cancelada
765	9	2021-03-01 03:00:00	2021-03-02 22:00:00	Parálisis	EnProceso
766	8	2021-06-11 19:00:00	2021-06-12 04:00:00	Control rutina	EnProceso
767	2	2023-10-16 22:00:00	2023-10-17 06:00:00	Fatiga extrema	EnProceso
768	10	2020-04-09 22:00:00	2020-04-11 05:00:00	Herida de combate	Cancelada
769	5	2023-08-31 18:00:00	2023-09-01 06:00:00	Fractura	Finalizada
770	8	2020-01-02 19:00:00	2020-01-04 09:00:00	Parálisis	Finalizada
771	6	2023-10-31 06:00:00	2023-11-01 13:00:00	Revisión post-evolución	Finalizada
772	3	2021-02-23 15:00:00	2021-02-24 19:00:00	Debilitamiento severo	Cancelada
773	3	2023-01-20 05:00:00	2023-01-21 14:00:00	Control rutina	Cancelada
774	5	2022-06-01 23:00:00	2022-06-03 05:00:00	Intoxicación	Cancelada
775	5	2022-12-25 12:00:00	2022-12-26 17:00:00	Envenenamiento	EnProceso
776	10	2022-08-21 01:00:00	2022-08-21 23:00:00	Fiebre	EnProceso
777	3	2023-02-20 05:00:00	2023-02-21 21:00:00	Traumatismo	EnProceso
778	5	2020-03-10 19:00:00	2020-03-12 13:00:00	Alergia	Finalizada
779	6	2021-01-12 18:00:00	2021-01-14 16:00:00	Fiebre	EnProceso
780	6	2024-02-06 13:00:00	2024-02-07 23:00:00	Intoxicación	Finalizada
781	6	2021-02-02 16:00:00	2021-02-04 06:00:00	Envenenamiento	Finalizada
782	4	2022-11-22 19:00:00	2022-11-22 22:00:00	Parálisis	EnProceso
783	4	2021-10-09 17:00:00	2021-10-10 09:00:00	Fiebre	Cancelada
784	2	2022-04-19 12:00:00	2022-04-20 03:00:00	Parálisis	EnProceso
785	8	2022-12-18 17:00:00	2022-12-20 06:00:00	Herida de combate	Finalizada
786	3	2022-04-07 09:00:00	2022-04-07 23:00:00	Traumatismo	Cancelada
787	2	2020-03-10 22:00:00	2020-03-12 21:00:00	Congelación	Finalizada
788	2	2021-09-10 11:00:00	2021-09-11 11:00:00	Control rutina	EnProceso
789	2	2023-09-13 02:00:00	2023-09-13 15:00:00	Alergia	Finalizada
790	4	2020-06-12 21:00:00	2020-06-14 20:00:00	Alergia	Finalizada
791	10	2021-06-10 01:00:00	2021-06-11 18:00:00	Intoxicación	EnProceso
792	10	2022-10-16 22:00:00	2022-10-17 01:00:00	Herida de combate	EnProceso
793	6	2023-04-13 12:00:00	2023-04-14 16:00:00	Luxación	Finalizada
794	9	2023-07-07 01:00:00	2023-07-08 02:00:00	Alergia	Cancelada
795	2	2023-01-27 08:00:00	2023-01-28 22:00:00	Herida de combate	EnProceso
796	7	2022-07-31 23:00:00	2022-08-01 12:00:00	Alergia	EnProceso
797	8	2021-10-31 14:00:00	2021-11-02 11:00:00	Herida de combate	Cancelada
798	6	2022-07-05 03:00:00	2022-07-06 23:00:00	Parálisis	Cancelada
799	4	2021-02-05 05:00:00	2021-02-05 08:00:00	Quemadura	Finalizada
800	9	2020-12-30 08:00:00	2020-12-30 17:00:00	Intoxicación	Cancelada
801	4	2020-12-28 02:00:00	2020-12-29 06:00:00	Herida de combate	EnProceso
802	3	2020-10-28 10:00:00	2020-10-29 22:00:00	Alergia	Finalizada
803	8	2021-07-16 18:00:00	2021-07-18 15:00:00	Fractura	Cancelada
804	7	2022-07-03 11:00:00	2022-07-04 08:00:00	Parálisis	Finalizada
805	8	2022-07-15 12:00:00	2022-07-16 21:00:00	Intoxicación	EnProceso
806	4	2022-12-25 08:00:00	2022-12-26 20:00:00	Alergia	Finalizada
807	7	2020-03-09 10:00:00	2020-03-10 19:00:00	Congelación	EnProceso
808	8	2020-09-03 18:00:00	2020-09-04 08:00:00	Herida de combate	Cancelada
809	10	2023-08-20 10:00:00	2023-08-20 17:00:00	Fractura	EnProceso
810	7	2023-10-29 15:00:00	2023-10-30 06:00:00	Traumatismo	EnProceso
811	4	2021-06-26 10:00:00	2021-06-26 17:00:00	Quemadura	Cancelada
812	6	2022-09-09 02:00:00	2022-09-10 21:00:00	Fractura	Cancelada
813	1	2023-10-05 20:00:00	2023-10-07 13:00:00	Traumatismo	Finalizada
814	10	2020-12-03 11:00:00	2020-12-05 08:00:00	Envenenamiento	Finalizada
815	7	2022-04-26 10:00:00	2022-04-27 06:00:00	Control rutina	Finalizada
816	10	2020-03-31 16:00:00	2020-04-02 04:00:00	Envenenamiento	Cancelada
817	1	2021-02-07 07:00:00	2021-02-08 12:00:00	Intoxicación	EnProceso
818	9	2023-12-24 18:00:00	2023-12-26 06:00:00	Parálisis	EnProceso
819	3	2020-06-22 14:00:00	2020-06-22 20:00:00	Debilitamiento severo	Cancelada
820	5	2022-07-13 20:00:00	2022-07-14 11:00:00	Quemadura	EnProceso
821	10	2021-02-12 21:00:00	2021-02-14 04:00:00	Alergia	Cancelada
822	6	2021-09-06 22:00:00	2021-09-08 02:00:00	Parálisis	Cancelada
823	5	2021-12-07 03:00:00	2021-12-07 16:00:00	Alergia	EnProceso
824	8	2020-11-04 07:00:00	2020-11-05 21:00:00	Herida de combate	Cancelada
825	10	2022-06-24 07:00:00	2022-06-26 01:00:00	Debilitamiento severo	Finalizada
826	7	2023-09-15 10:00:00	2023-09-16 09:00:00	Herida de combate	EnProceso
827	5	2020-12-22 11:00:00	2020-12-23 19:00:00	Control rutina	EnProceso
828	9	2023-01-13 13:00:00	2023-01-15 04:00:00	Intoxicación	Cancelada
829	10	2023-05-23 08:00:00	2023-05-24 02:00:00	Envenenamiento	EnProceso
830	2	2023-10-09 21:00:00	2023-10-11 03:00:00	Fractura	Cancelada
831	1	2021-07-24 03:00:00	2021-07-24 06:00:00	Fractura	Finalizada
832	4	2022-11-04 17:00:00	2022-11-06 11:00:00	Revisión post-evolución	Finalizada
833	3	2022-06-21 03:00:00	2022-06-21 04:00:00	Congelación	Cancelada
834	9	2020-10-04 04:00:00	2020-10-04 10:00:00	Fatiga extrema	Finalizada
835	8	2021-05-21 18:00:00	2021-05-23 03:00:00	Quemadura	EnProceso
836	3	2023-09-13 16:00:00	2023-09-13 22:00:00	Intoxicación	Cancelada
837	7	2022-02-01 20:00:00	2022-02-03 02:00:00	Herida de combate	EnProceso
838	3	2023-01-21 11:00:00	2023-01-22 00:00:00	Debilitamiento severo	Cancelada
839	3	2023-06-28 19:00:00	2023-06-29 02:00:00	Debilitamiento severo	Cancelada
840	2	2021-07-19 00:00:00	2021-07-20 17:00:00	Luxación	Cancelada
841	10	2020-01-12 20:00:00	2020-01-14 05:00:00	Envenenamiento	Finalizada
842	6	2021-09-29 01:00:00	2021-09-29 11:00:00	Luxación	EnProceso
843	9	2021-06-23 21:00:00	2021-06-25 08:00:00	Quemadura	Cancelada
844	7	2023-03-18 14:00:00	2023-03-19 18:00:00	Debilitamiento severo	EnProceso
845	1	2022-03-24 09:00:00	2022-03-25 07:00:00	Traumatismo	EnProceso
846	8	2021-06-06 01:00:00	2021-06-06 09:00:00	Control rutina	Finalizada
847	3	2022-12-22 20:00:00	2022-12-23 17:00:00	Fatiga extrema	EnProceso
848	7	2022-06-02 22:00:00	2022-06-03 15:00:00	Traumatismo	EnProceso
849	1	2021-09-02 05:00:00	2021-09-02 16:00:00	Control rutina	EnProceso
850	4	2023-11-07 09:00:00	2023-11-08 16:00:00	Quemadura	Finalizada
851	2	2020-08-28 18:00:00	2020-08-30 16:00:00	Debilitamiento severo	Finalizada
852	10	2023-10-18 08:00:00	2023-10-19 23:00:00	Alergia	Finalizada
853	2	2020-12-11 22:00:00	2020-12-13 12:00:00	Fractura	Cancelada
854	6	2021-01-01 04:00:00	2021-01-03 00:00:00	Parálisis	Finalizada
855	1	2022-12-08 12:00:00	2022-12-08 23:00:00	Intoxicación	EnProceso
856	3	2021-07-07 00:00:00	2021-07-07 18:00:00	Fiebre	Finalizada
857	8	2020-12-14 15:00:00	2020-12-14 19:00:00	Congelación	EnProceso
858	8	2021-09-30 04:00:00	2021-10-01 13:00:00	Parálisis	EnProceso
859	10	2020-06-26 18:00:00	2020-06-28 01:00:00	Traumatismo	Finalizada
860	4	2021-02-04 18:00:00	2021-02-06 05:00:00	Fiebre	Finalizada
861	5	2020-05-28 13:00:00	2020-05-30 04:00:00	Envenenamiento	Finalizada
862	4	2021-01-09 16:00:00	2021-01-10 01:00:00	Fiebre	Finalizada
863	8	2020-05-11 01:00:00	2020-05-12 06:00:00	Quemadura	Finalizada
864	2	2024-01-11 01:00:00	2024-01-11 03:00:00	Parálisis	EnProceso
865	3	2021-08-04 18:00:00	2021-08-04 19:00:00	Fractura	Finalizada
866	2	2020-11-13 06:00:00	2020-11-14 14:00:00	Alergia	EnProceso
867	8	2020-07-10 12:00:00	2020-07-11 06:00:00	Fatiga extrema	Finalizada
868	2	2021-08-03 07:00:00	2021-08-05 05:00:00	Debilitamiento severo	EnProceso
869	4	2023-10-19 19:00:00	2023-10-20 22:00:00	Luxación	EnProceso
870	8	2023-10-20 19:00:00	2023-10-20 22:00:00	Herida de combate	Cancelada
871	5	2023-06-04 00:00:00	2023-06-05 23:00:00	Intoxicación	EnProceso
872	9	2020-10-29 08:00:00	2020-10-29 15:00:00	Revisión post-evolución	EnProceso
873	1	2020-03-14 10:00:00	2020-03-15 20:00:00	Fatiga extrema	Cancelada
874	2	2023-08-03 17:00:00	2023-08-04 22:00:00	Alergia	Finalizada
875	7	2021-06-13 22:00:00	2021-06-14 07:00:00	Fatiga extrema	EnProceso
876	4	2021-11-04 00:00:00	2021-11-05 07:00:00	Intoxicación	Cancelada
877	7	2022-01-23 10:00:00	2022-01-25 02:00:00	Parálisis	EnProceso
878	6	2023-03-18 12:00:00	2023-03-19 16:00:00	Luxación	Finalizada
879	2	2020-08-04 18:00:00	2020-08-05 15:00:00	Fatiga extrema	Finalizada
880	9	2020-04-25 13:00:00	2020-04-27 09:00:00	Debilitamiento severo	Finalizada
881	2	2023-02-27 13:00:00	2023-02-27 23:00:00	Congelación	Cancelada
882	10	2022-02-08 03:00:00	2022-02-09 05:00:00	Control rutina	EnProceso
883	2	2023-03-26 15:00:00	2023-03-26 16:00:00	Fiebre	EnProceso
884	8	2020-09-13 23:00:00	2020-09-15 23:00:00	Revisión post-evolución	Cancelada
885	9	2022-04-24 05:00:00	2022-04-25 05:00:00	Fiebre	Finalizada
886	7	2022-04-25 11:00:00	2022-04-25 13:00:00	Fatiga extrema	Finalizada
887	9	2020-08-10 17:00:00	2020-08-11 00:00:00	Luxación	Cancelada
888	3	2020-04-27 16:00:00	2020-04-28 20:00:00	Alergia	Finalizada
889	2	2020-06-14 08:00:00	2020-06-14 15:00:00	Luxación	Finalizada
890	9	2023-10-29 01:00:00	2023-10-30 15:00:00	Envenenamiento	Finalizada
891	2	2022-10-28 11:00:00	2022-10-30 07:00:00	Intoxicación	Finalizada
892	9	2023-02-09 21:00:00	2023-02-11 18:00:00	Fatiga extrema	EnProceso
893	3	2022-01-05 09:00:00	2022-01-06 13:00:00	Fiebre	Cancelada
894	6	2020-06-04 18:00:00	2020-06-06 11:00:00	Herida de combate	EnProceso
895	5	2023-12-11 03:00:00	2023-12-11 19:00:00	Control rutina	EnProceso
896	4	2020-04-21 23:00:00	2020-04-22 10:00:00	Herida de combate	Finalizada
897	6	2020-11-27 03:00:00	2020-11-27 05:00:00	Fractura	Cancelada
898	4	2021-01-08 08:00:00	2021-01-09 20:00:00	Herida de combate	Cancelada
899	3	2022-02-09 02:00:00	2022-02-09 04:00:00	Quemadura	Cancelada
900	8	2022-07-30 10:00:00	2022-08-01 05:00:00	Control rutina	EnProceso
901	1	2021-02-07 02:00:00	2021-02-08 04:00:00	Envenenamiento	Cancelada
902	7	2020-06-21 17:00:00	2020-06-23 14:00:00	Revisión post-evolución	Finalizada
903	6	2021-01-06 10:00:00	2021-01-07 03:00:00	Parálisis	EnProceso
904	2	2021-06-30 06:00:00	2021-07-01 06:00:00	Parálisis	EnProceso
905	10	2022-03-23 03:00:00	2022-03-23 11:00:00	Debilitamiento severo	Finalizada
906	6	2022-11-30 15:00:00	2022-12-01 18:00:00	Quemadura	EnProceso
907	5	2023-03-18 08:00:00	2023-03-18 14:00:00	Revisión post-evolución	Finalizada
908	10	2021-06-17 11:00:00	2021-06-18 10:00:00	Revisión post-evolución	EnProceso
909	4	2020-05-18 15:00:00	2020-05-19 09:00:00	Debilitamiento severo	Cancelada
910	1	2023-07-31 15:00:00	2023-08-01 11:00:00	Fractura	Finalizada
911	4	2021-01-19 21:00:00	2021-01-20 05:00:00	Congelación	Finalizada
912	8	2021-04-04 11:00:00	2021-04-05 20:00:00	Congelación	Finalizada
913	8	2023-07-08 09:00:00	2023-07-09 00:00:00	Fatiga extrema	Finalizada
914	4	2021-04-07 12:00:00	2021-04-08 10:00:00	Debilitamiento severo	Cancelada
915	4	2020-12-27 03:00:00	2020-12-27 10:00:00	Debilitamiento severo	Cancelada
916	8	2022-11-24 12:00:00	2022-11-24 15:00:00	Congelación	Finalizada
917	2	2022-03-01 03:00:00	2022-03-02 02:00:00	Luxación	EnProceso
918	8	2023-10-03 20:00:00	2023-10-04 01:00:00	Alergia	Finalizada
919	9	2022-07-27 11:00:00	2022-07-27 23:00:00	Congelación	Finalizada
920	4	2020-01-13 16:00:00	2020-01-14 19:00:00	Intoxicación	Finalizada
921	1	2023-09-12 15:00:00	2023-09-13 04:00:00	Revisión post-evolución	EnProceso
922	2	2022-03-29 14:00:00	2022-03-31 04:00:00	Fractura	EnProceso
923	7	2020-04-06 06:00:00	2020-04-06 09:00:00	Envenenamiento	Finalizada
924	9	2022-05-26 22:00:00	2022-05-27 16:00:00	Luxación	Cancelada
925	8	2021-05-18 04:00:00	2021-05-19 18:00:00	Intoxicación	EnProceso
926	2	2020-07-16 21:00:00	2020-07-18 09:00:00	Congelación	Finalizada
927	2	2024-01-18 10:00:00	2024-01-18 13:00:00	Fractura	Cancelada
928	6	2020-05-29 10:00:00	2020-05-29 22:00:00	Revisión post-evolución	EnProceso
929	8	2023-06-01 06:00:00	2023-06-02 19:00:00	Congelación	Cancelada
930	10	2022-10-28 22:00:00	2022-10-29 14:00:00	Debilitamiento severo	EnProceso
931	6	2020-02-25 05:00:00	2020-02-25 21:00:00	Quemadura	EnProceso
932	10	2022-02-17 00:00:00	2022-02-17 11:00:00	Debilitamiento severo	Finalizada
933	9	2021-03-26 01:00:00	2021-03-26 06:00:00	Revisión post-evolución	Cancelada
934	4	2022-02-14 00:00:00	2022-02-14 10:00:00	Parálisis	Finalizada
935	6	2020-07-17 15:00:00	2020-07-17 18:00:00	Parálisis	EnProceso
936	1	2022-04-14 22:00:00	2022-04-16 14:00:00	Herida de combate	Finalizada
937	7	2020-06-30 17:00:00	2020-07-01 07:00:00	Quemadura	EnProceso
938	7	2021-03-02 12:00:00	2021-03-04 02:00:00	Traumatismo	EnProceso
939	3	2020-03-05 15:00:00	2020-03-06 17:00:00	Fatiga extrema	EnProceso
940	2	2021-11-19 01:00:00	2021-11-19 16:00:00	Fiebre	EnProceso
941	10	2021-11-27 13:00:00	2021-11-27 17:00:00	Envenenamiento	Cancelada
942	1	2022-12-08 15:00:00	2022-12-09 08:00:00	Debilitamiento severo	EnProceso
943	8	2023-10-20 07:00:00	2023-10-21 19:00:00	Parálisis	Finalizada
944	3	2020-03-01 21:00:00	2020-03-03 02:00:00	Luxación	Cancelada
945	10	2020-10-06 01:00:00	2020-10-06 18:00:00	Fatiga extrema	Cancelada
946	10	2020-09-23 05:00:00	2020-09-23 22:00:00	Congelación	EnProceso
947	8	2021-05-03 10:00:00	2021-05-05 06:00:00	Parálisis	EnProceso
948	4	2022-08-07 02:00:00	2022-08-08 22:00:00	Fatiga extrema	EnProceso
949	10	2023-10-04 14:00:00	2023-10-06 14:00:00	Parálisis	Cancelada
950	9	2022-03-01 15:00:00	2022-03-02 13:00:00	Quemadura	Finalizada
951	7	2021-12-28 08:00:00	2021-12-29 03:00:00	Envenenamiento	EnProceso
952	4	2023-09-09 21:00:00	2023-09-10 01:00:00	Envenenamiento	Finalizada
953	6	2021-09-21 11:00:00	2021-09-21 12:00:00	Revisión post-evolución	Finalizada
954	2	2023-07-12 15:00:00	2023-07-13 02:00:00	Parálisis	EnProceso
955	5	2023-03-28 10:00:00	2023-03-29 22:00:00	Congelación	Cancelada
956	3	2023-08-03 08:00:00	2023-08-04 02:00:00	Revisión post-evolución	EnProceso
957	3	2021-11-12 05:00:00	2021-11-13 00:00:00	Fiebre	EnProceso
958	3	2022-06-23 05:00:00	2022-06-24 12:00:00	Herida de combate	EnProceso
959	10	2022-09-24 03:00:00	2022-09-24 12:00:00	Fatiga extrema	Finalizada
960	6	2022-07-04 14:00:00	2022-07-06 08:00:00	Control rutina	Finalizada
961	10	2024-01-15 03:00:00	2024-01-15 07:00:00	Fatiga extrema	EnProceso
962	9	2021-11-10 16:00:00	2021-11-12 04:00:00	Intoxicación	Cancelada
963	9	2022-06-01 12:00:00	2022-06-02 16:00:00	Fatiga extrema	EnProceso
964	5	2020-07-20 01:00:00	2020-07-21 16:00:00	Quemadura	Finalizada
965	10	2023-03-07 03:00:00	2023-03-08 05:00:00	Luxación	EnProceso
966	1	2021-03-15 00:00:00	2021-03-16 09:00:00	Alergia	EnProceso
967	2	2021-09-13 00:00:00	2021-09-13 13:00:00	Luxación	Cancelada
968	5	2022-09-17 21:00:00	2022-09-18 18:00:00	Control rutina	Finalizada
969	2	2023-06-27 14:00:00	2023-06-29 02:00:00	Quemadura	Cancelada
970	6	2023-01-11 22:00:00	2023-01-13 13:00:00	Debilitamiento severo	Finalizada
971	4	2022-01-08 13:00:00	2022-01-08 23:00:00	Revisión post-evolución	Finalizada
972	2	2021-08-07 10:00:00	2021-08-07 17:00:00	Revisión post-evolución	Finalizada
973	1	2023-07-17 15:00:00	2023-07-18 18:00:00	Fatiga extrema	Cancelada
974	8	2023-12-02 03:00:00	2023-12-03 19:00:00	Luxación	Finalizada
975	2	2020-02-01 07:00:00	2020-02-03 06:00:00	Debilitamiento severo	Finalizada
976	1	2024-01-08 14:00:00	2024-01-09 07:00:00	Parálisis	EnProceso
977	2	2022-09-21 09:00:00	2022-09-22 08:00:00	Quemadura	EnProceso
978	10	2023-02-27 01:00:00	2023-02-27 09:00:00	Envenenamiento	EnProceso
979	3	2024-02-01 06:00:00	2024-02-03 01:00:00	Revisión post-evolución	EnProceso
980	2	2020-04-17 07:00:00	2020-04-18 07:00:00	Envenenamiento	Finalizada
981	6	2022-01-12 09:00:00	2022-01-12 12:00:00	Envenenamiento	Cancelada
982	4	2023-09-17 13:00:00	2023-09-18 18:00:00	Fractura	Cancelada
983	3	2021-07-27 04:00:00	2021-07-27 08:00:00	Quemadura	Finalizada
984	7	2023-01-26 21:00:00	2023-01-28 03:00:00	Envenenamiento	EnProceso
985	1	2020-10-15 20:00:00	2020-10-17 20:00:00	Fractura	Cancelada
986	3	2022-02-05 08:00:00	2022-02-05 11:00:00	Fatiga extrema	EnProceso
987	5	2021-06-18 17:00:00	2021-06-20 05:00:00	Parálisis	Cancelada
988	1	2023-02-12 17:00:00	2023-02-12 18:00:00	Control rutina	EnProceso
989	6	2022-11-28 17:00:00	2022-11-29 14:00:00	Luxación	Finalizada
990	8	2023-04-14 06:00:00	2023-04-15 14:00:00	Revisión post-evolución	Cancelada
991	7	2022-07-22 22:00:00	2022-07-23 01:00:00	Fiebre	Cancelada
992	10	2022-04-27 22:00:00	2022-04-29 05:00:00	Traumatismo	Cancelada
993	3	2021-02-07 19:00:00	2021-02-09 04:00:00	Quemadura	Finalizada
994	8	2023-03-22 05:00:00	2023-03-23 08:00:00	Intoxicación	Finalizada
995	8	2021-12-23 17:00:00	2021-12-25 05:00:00	Fractura	Cancelada
996	3	2022-09-03 07:00:00	2022-09-04 12:00:00	Fiebre	Cancelada
997	3	2023-03-30 19:00:00	2023-03-31 23:00:00	Congelación	Finalizada
998	8	2022-06-09 07:00:00	2022-06-10 18:00:00	Traumatismo	EnProceso
999	7	2023-10-21 02:00:00	2023-10-22 04:00:00	Alergia	Cancelada
1000	2	2020-10-23 10:00:00	2020-10-23 15:00:00	Fiebre	EnProceso
1001	3	2023-04-09 23:00:00	2023-04-10 11:00:00	Revisión post-evolución	Cancelada
1002	7	2020-10-12 20:00:00	2020-10-13 07:00:00	Revisión post-evolución	Cancelada
1003	6	2021-11-22 16:00:00	2021-11-23 10:00:00	Herida de combate	Cancelada
1004	6	2023-12-30 11:00:00	2023-12-31 12:00:00	Parálisis	Finalizada
1005	9	2021-02-09 02:00:00	2021-02-09 18:00:00	Congelación	EnProceso
1006	5	2020-12-21 01:00:00	2020-12-22 05:00:00	Envenenamiento	Cancelada
1007	5	2022-07-31 02:00:00	2022-07-31 11:00:00	Revisión post-evolución	Cancelada
1008	1	2024-02-05 21:00:00	2024-02-06 05:00:00	Traumatismo	Finalizada
1009	10	2023-03-12 20:00:00	2023-03-14 00:00:00	Revisión post-evolución	Cancelada
1010	5	2023-08-26 05:00:00	2023-08-27 12:00:00	Envenenamiento	Finalizada
1011	9	2023-01-01 09:00:00	2023-01-02 17:00:00	Alergia	Finalizada
1012	6	2023-08-03 21:00:00	2023-08-05 18:00:00	Revisión post-evolución	Finalizada
1013	5	2021-01-11 04:00:00	2021-01-12 18:00:00	Debilitamiento severo	Cancelada
1014	10	2021-10-04 16:00:00	2021-10-05 19:00:00	Fractura	Cancelada
1015	7	2023-11-07 11:00:00	2023-11-08 10:00:00	Herida de combate	EnProceso
1016	9	2022-10-19 04:00:00	2022-10-19 21:00:00	Traumatismo	Finalizada
1017	10	2022-09-26 05:00:00	2022-09-27 12:00:00	Fatiga extrema	Finalizada
1018	3	2020-03-25 06:00:00	2020-03-25 18:00:00	Control rutina	Cancelada
1019	1	2023-01-09 05:00:00	2023-01-10 18:00:00	Debilitamiento severo	Cancelada
1020	4	2020-09-21 12:00:00	2020-09-22 02:00:00	Revisión post-evolución	Finalizada
\.


--
-- Data for Name: detalle_cita; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.detalle_cita (id_pokemon, id_cita, es_motivo_principal) FROM stdin;
1	1	t
2	2	t
3	3	t
4	3	f
5	4	t
6	5	t
7	6	t
8	7	t
9	8	t
10	9	t
11	10	t
12	11	t
13	12	t
14	13	t
15	14	t
16	15	t
17	16	t
18	17	t
19	18	t
20	19	t
21	20	t
1	9	f
783	21	t
741	22	t
666	23	t
97	24	f
84	25	t
53	26	f
45	27	f
908	28	t
687	29	t
146	30	f
264	31	t
17	32	t
590	33	f
881	34	t
20	35	t
767	36	f
832	37	f
755	38	t
125	39	t
321	40	t
20	41	t
906	42	t
272	43	f
923	44	t
909	45	t
406	46	t
329	47	t
459	48	t
557	49	f
560	50	f
171	51	t
455	52	f
412	53	t
793	54	t
865	55	t
819	56	f
347	57	f
279	58	t
176	59	t
127	60	f
370	61	t
893	62	f
707	63	t
704	64	f
739	65	f
920	66	t
805	67	t
822	68	f
386	69	t
880	70	f
390	71	t
792	72	f
219	73	t
1	74	t
403	75	t
137	76	f
751	77	t
41	78	f
300	79	t
188	80	t
234	81	t
282	82	f
927	83	f
565	84	f
873	85	t
485	86	t
171	87	f
131	88	t
905	89	t
355	90	t
290	91	f
523	92	t
205	93	t
342	94	t
543	95	t
612	96	t
858	97	t
374	98	t
763	99	t
279	100	f
825	101	t
600	102	f
316	103	t
918	104	t
685	105	t
838	106	t
456	107	f
368	108	t
892	109	t
685	110	t
782	111	t
458	112	t
870	113	f
475	114	t
758	115	f
77	116	t
492	117	t
805	118	t
270	119	t
6	120	f
441	121	t
484	122	t
274	123	f
923	124	t
376	125	f
392	126	t
198	127	f
153	128	t
374	129	t
832	130	t
445	131	f
810	132	t
747	133	t
183	134	f
75	135	t
434	136	f
589	137	f
284	138	t
327	139	t
784	140	t
657	141	t
363	142	f
366	143	f
546	144	f
436	145	f
453	146	t
366	147	t
221	148	f
558	149	t
460	150	t
133	151	t
324	152	t
311	153	t
243	154	f
21	155	t
668	156	t
18	157	t
812	158	t
467	159	f
582	160	t
106	161	t
744	162	t
618	163	t
109	164	t
853	165	f
262	166	f
829	167	f
276	168	f
385	169	t
769	170	f
464	171	f
467	172	t
80	173	f
745	174	f
528	175	t
408	176	t
700	177	f
411	178	t
350	179	t
255	180	t
245	181	t
252	182	t
507	183	t
670	184	f
947	185	t
582	186	f
667	187	f
768	188	f
326	189	t
388	190	f
373	191	t
328	192	f
785	193	t
564	194	f
926	195	t
513	196	t
727	197	f
349	198	t
162	199	t
474	200	t
975	201	f
435	202	f
610	203	t
903	204	f
636	205	t
561	206	f
258	207	t
467	208	t
412	209	t
47	210	t
70	211	t
461	212	f
333	213	t
577	214	f
47	215	t
63	216	t
875	217	f
890	218	f
1	219	t
551	220	t
143	221	t
278	222	t
487	223	f
623	224	t
356	225	f
922	226	t
814	227	f
974	228	f
709	229	t
698	230	t
452	231	f
271	232	t
130	233	t
211	234	f
345	235	t
624	236	t
36	237	t
277	238	f
979	239	t
924	240	t
848	241	t
411	242	t
417	243	t
66	244	t
466	245	f
496	246	t
369	247	t
811	248	t
669	249	t
388	250	f
897	251	t
753	252	t
534	253	t
489	254	t
440	255	f
679	256	t
54	257	t
816	258	f
13	259	t
349	260	t
459	261	t
362	262	t
739	263	f
798	264	t
163	265	t
265	266	f
907	267	t
203	268	t
170	269	t
373	270	t
919	271	f
290	272	f
555	273	t
674	274	t
586	275	t
547	276	t
847	277	t
795	278	f
824	279	t
535	280	t
292	281	t
659	282	t
218	283	t
741	284	t
906	285	f
163	286	t
292	287	f
497	288	t
264	289	f
484	290	f
569	291	f
781	292	t
535	293	t
434	294	t
263	295	t
941	296	t
426	297	t
24	298	t
866	299	f
726	300	t
786	301	f
384	302	f
902	303	t
228	304	f
739	305	t
250	306	f
109	307	f
173	308	t
865	309	t
76	310	t
666	311	f
694	312	t
251	313	f
480	314	f
958	315	t
978	316	f
342	317	t
495	318	t
65	319	t
833	320	t
965	321	t
344	322	f
893	323	t
711	324	t
750	325	t
214	326	t
745	327	t
427	328	t
818	329	f
343	330	t
102	331	f
822	332	f
25	333	f
170	334	t
128	335	t
488	336	t
357	337	t
774	338	t
947	339	t
204	340	f
182	341	t
995	342	t
874	343	t
604	344	t
821	345	t
785	346	t
138	347	t
590	348	t
498	349	t
266	350	f
861	351	t
328	352	f
819	353	t
736	354	t
454	355	t
553	356	f
134	357	t
84	358	f
922	359	f
69	360	t
132	361	t
398	362	t
612	363	t
28	364	f
557	365	t
548	366	t
788	367	t
18	368	t
247	369	f
60	370	t
789	371	t
694	372	t
446	373	f
691	374	t
450	375	f
947	376	t
781	377	t
224	378	t
258	379	t
57	380	t
321	381	t
717	382	t
227	383	f
614	384	t
618	385	t
671	386	f
131	387	t
927	388	t
295	389	t
20	390	f
398	391	t
122	392	t
62	393	t
804	394	t
375	395	t
166	396	t
111	397	f
782	398	t
437	399	t
259	400	t
777	401	t
737	402	t
69	403	t
865	404	t
783	405	t
716	406	t
486	407	f
700	408	t
682	409	t
194	410	t
726	411	t
99	412	t
88	413	t
33	414	f
296	415	t
215	416	t
413	417	t
617	418	f
369	419	t
102	420	t
939	421	t
314	422	f
140	423	f
272	424	t
676	425	f
656	426	t
446	427	t
764	428	t
852	429	t
560	430	t
324	431	t
9	432	t
544	433	t
727	434	t
932	435	f
268	436	f
525	437	t
173	438	f
219	439	f
916	440	t
227	441	f
465	442	t
459	443	f
804	444	t
388	445	t
52	446	t
189	447	t
816	448	t
935	449	f
874	450	t
543	451	f
708	452	t
501	453	t
403	454	t
970	455	t
456	456	t
316	457	t
852	458	t
793	459	t
297	460	f
279	461	t
183	462	f
225	463	t
88	464	t
857	465	t
533	466	f
735	467	t
248	468	f
887	469	t
605	470	t
170	471	f
998	472	t
98	473	t
538	474	t
443	475	f
117	476	f
975	477	t
613	478	t
937	479	t
325	480	f
97	481	t
199	482	f
285	483	t
402	484	t
927	485	t
123	486	f
898	487	t
972	488	t
568	489	t
727	490	t
110	491	f
598	492	t
775	493	t
193	494	t
928	495	t
202	496	f
21	497	t
568	498	f
546	499	t
749	500	t
877	501	t
454	502	f
668	503	f
297	504	t
52	505	t
190	506	t
271	507	t
411	508	f
189	509	t
773	510	t
471	511	f
196	512	f
69	513	t
746	514	t
880	515	t
101	516	f
61	517	f
222	518	t
966	519	t
610	520	t
151	521	t
713	522	t
993	523	t
75	524	t
893	525	t
99	526	t
291	527	t
778	528	t
867	529	t
583	530	t
604	531	t
996	532	t
745	533	t
963	534	t
726	535	f
146	536	t
723	537	t
30	538	f
259	539	t
314	540	t
23	541	t
443	542	t
164	543	t
545	544	f
241	545	f
66	546	t
148	547	f
394	548	t
610	549	t
307	550	t
162	551	t
190	552	t
10	553	t
700	554	t
681	555	t
631	556	t
978	557	f
623	558	f
700	559	t
414	560	t
469	561	f
234	562	f
689	563	t
32	564	t
181	565	t
857	566	t
530	567	f
228	568	t
618	569	f
793	570	f
975	571	t
904	572	t
267	573	t
949	574	t
760	575	t
627	576	t
635	577	f
795	578	t
416	579	t
408	580	t
399	581	t
120	582	t
875	583	f
675	584	t
604	585	f
539	586	f
65	587	t
568	588	t
837	589	t
680	590	t
793	591	t
642	592	f
395	593	t
934	594	t
254	595	t
46	596	t
254	597	f
475	598	f
199	599	t
869	600	t
505	601	f
638	602	t
41	603	t
609	604	t
117	605	t
982	606	f
768	607	t
598	608	f
974	609	t
141	610	t
894	611	t
911	612	t
209	613	t
768	614	t
926	615	t
986	616	t
814	617	t
457	618	t
320	619	f
937	620	t
601	621	t
380	622	t
994	623	f
179	624	f
202	625	t
893	626	t
496	627	t
241	628	t
695	629	t
333	630	f
942	631	f
266	632	t
325	633	t
395	634	t
973	635	t
569	636	t
415	637	t
437	638	f
617	639	t
851	640	t
3	641	t
474	642	t
991	643	t
473	644	f
870	645	t
595	646	t
814	647	f
633	648	t
484	649	t
348	650	t
903	651	t
373	652	f
497	653	t
843	654	t
536	655	f
694	656	f
964	657	f
147	658	t
844	659	f
932	660	f
636	661	t
101	662	t
504	663	t
500	664	f
808	665	t
12	666	t
915	667	f
799	668	t
512	669	t
915	670	t
926	671	t
839	672	t
980	673	t
593	674	t
284	675	t
218	676	t
857	677	t
434	678	t
397	679	t
311	680	t
262	681	t
346	682	f
85	683	t
935	684	t
319	685	t
909	686	t
515	687	t
169	688	t
224	689	f
329	690	t
920	691	f
699	692	t
622	693	t
60	694	t
204	695	f
806	696	t
993	697	f
447	698	t
610	699	t
565	700	t
832	701	f
983	702	f
507	703	t
382	704	t
18	705	t
663	706	t
670	707	t
819	708	f
665	709	f
265	710	f
851	711	f
401	712	f
657	713	t
327	714	f
553	715	t
236	716	t
76	717	t
76	718	t
539	719	f
159	720	f
59	721	t
222	722	t
762	723	t
346	724	t
869	725	f
510	726	f
443	727	f
706	728	t
800	729	t
170	730	t
174	731	t
749	732	f
192	733	f
44	734	f
702	735	t
489	736	t
423	737	t
113	738	t
75	739	t
746	740	t
500	741	f
669	742	f
512	743	f
213	744	t
396	745	f
352	746	t
351	747	f
51	748	t
722	749	t
748	750	t
363	751	f
480	752	t
19	753	t
331	754	t
121	755	f
863	756	t
143	757	t
561	758	t
244	759	t
905	760	t
701	761	t
900	762	f
489	763	f
539	764	t
187	765	t
21	766	t
584	767	t
725	768	t
566	769	f
454	770	t
775	771	t
525	772	t
39	773	f
552	774	t
895	775	f
34	776	t
977	777	t
253	778	t
986	779	t
57	780	t
567	781	t
286	782	t
357	783	f
189	784	t
673	785	t
307	786	t
828	787	t
44	788	f
826	789	t
851	790	t
771	791	t
613	792	f
395	793	f
865	794	f
617	795	f
27	796	f
438	797	f
541	798	f
617	799	t
828	800	t
585	801	t
561	802	t
91	803	t
107	804	t
273	805	f
472	806	f
796	807	t
996	808	f
905	809	t
118	810	t
964	811	t
721	812	f
362	813	t
172	814	t
262	815	t
322	816	t
7	817	t
367	818	t
826	819	t
117	820	f
791	821	f
460	822	t
999	823	f
125	824	t
194	825	f
897	826	t
511	827	t
995	828	f
671	829	t
13	830	t
287	831	t
388	832	t
505	833	f
303	834	t
894	835	t
686	836	f
727	837	t
491	838	f
886	839	t
756	840	t
234	841	t
449	842	t
843	843	t
350	844	t
12	845	t
468	846	t
221	847	f
456	848	t
347	849	t
228	850	t
671	851	f
400	852	t
571	853	t
933	854	t
735	855	t
953	856	f
640	857	t
328	858	t
664	859	t
961	860	f
219	861	f
820	862	t
464	863	t
321	864	t
98	865	f
355	866	t
933	867	t
106	868	t
277	869	t
919	870	t
573	871	t
108	872	t
297	873	f
219	874	f
548	875	t
738	876	f
340	877	f
926	878	t
538	879	t
184	880	t
764	881	f
419	882	t
821	883	t
332	884	t
858	885	t
624	886	t
238	887	t
542	888	t
67	889	t
115	890	t
130	891	t
563	892	t
173	893	f
719	894	t
82	895	t
118	896	t
567	897	f
606	898	f
709	899	t
94	900	f
427	901	f
116	902	t
120	903	f
454	904	t
865	905	t
814	906	t
121	907	f
776	908	t
717	909	t
939	910	t
343	911	t
797	912	t
427	913	f
308	914	f
385	915	t
251	916	t
469	917	t
824	918	f
978	919	t
764	920	t
962	921	t
767	922	t
378	923	t
415	924	t
961	925	t
761	926	f
49	927	f
895	928	f
735	929	t
132	930	f
32	931	t
621	932	f
134	933	t
134	934	t
816	935	f
928	936	t
427	937	f
252	938	f
477	939	t
630	940	t
671	941	t
102	942	t
282	943	t
13	944	t
963	945	f
306	946	t
193	947	t
412	948	t
591	949	t
773	950	t
711	951	f
935	952	t
792	953	f
760	954	t
790	955	t
182	956	t
761	957	t
211	958	t
376	959	f
787	960	f
707	961	f
340	962	t
231	963	f
643	964	f
883	965	t
703	966	t
631	967	t
982	968	t
61	969	t
855	970	t
171	971	t
87	972	t
663	973	t
498	974	t
726	975	f
544	976	t
997	977	t
901	978	t
583	979	t
333	980	t
395	981	t
464	982	f
705	983	t
311	984	f
700	985	t
44	986	f
923	987	t
614	988	t
803	989	f
731	990	t
97	991	f
299	992	t
665	993	t
904	994	f
271	995	t
793	996	f
106	997	t
195	998	f
263	999	f
739	1000	f
190	1001	t
695	1002	t
987	1003	t
210	1004	f
681	1005	t
500	1006	t
788	1007	f
125	1008	t
921	1009	t
677	1010	t
24	1011	f
603	1012	f
163	1013	f
369	1014	t
925	1015	t
96	1016	t
734	1017	t
473	1018	t
820	1019	f
304	1020	t
\.


--
-- Data for Name: diagnostico; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.diagnostico (id_diagnostico, id_cita, id_pokemon, descripcion_dolencia, gravedad, observaciones, fecha_diagnostico) FROM stdin;
1	1	1	Cortes y contusiones por combate	Leve	Sin complicaciones	2026-01-05
2	2	2	Quemaduras de segundo grado	Moderado	Requiere ungüento curativo	2026-01-10
3	3	3	Envenenamiento por Arbok	Grave	Antiveneno aplicado de urgencia	2026-01-15
4	3	4	Trauma por combate	Leve	Pokémon desorientado	2026-01-15
5	4	5	Parálisis total por descarga eléctrica	Moderado	Antiparalítico administrado	2026-01-20
6	5	6	Traumatismo craneoencefálico leve	Grave	Observación nocturna recomendada	2026-02-01
7	6	7	Resfriado con fiebre moderada	Leve	Reposo y bayas Rawst	2026-02-05
8	7	8	Congelación parcial de cola	Moderado	Calefacción y baya Aspear	2026-02-10
9	8	9	Fatiga severa y PS mínimos	Grave	Poción máxima necesaria	2026-02-20
10	9	10	Sin patología detectada - control	Leve	Todo normal	2026-03-01
11	10	11	Herida profunda en pata delantera	Grave	Sutura y vendaje aplicados	2026-03-05
12	11	12	Estado confusional severo	Crítico	Causa aún bajo investigación	2026-03-10
13	12	13	Reacción adversa a Revivir	Moderado	Se redujo dosis en futuros trat.	2026-03-15
14	13	14	Contusión en ala izquierda	Leve	Inmovilización temporal	2026-04-01
15	14	15	Alergia cutánea a baya Oran	Leve	Cambio de tratamiento	2026-04-05
16	15	16	Estrés post-evolutivo	Leve	Pokémon recién evolucionado	2026-04-10
17	16	17	Fiebre alta (41°C)	Moderado	Bajar temperatura con bayas	2026-04-15
18	17	18	Quemadura superficial en extremidades	Leve	Baya Rawst y reposo	2026-05-01
19	18	19	Sin patología - chequeo preventivo	Leve	Pokémon en buen estado general	2026-05-05
20	19	20	Luxación de articulación trasera	Moderado	Inmovilización 48h	2026-05-10
21	20	21	Intoxicación grave por veneno de Arbok	Crítico	UCI requerida	2026-05-15
22	21	783	Herida profunda	Grave	Observación rápida generada en bulk	2022-05-01
23	22	741	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2022-10-10
24	23	666	Cortes por combate	Leve	Observación rápida generada en bulk	2020-11-19
25	24	97	Congelación parcial	Leve	Observación rápida generada en bulk	2022-01-26
26	25	84	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2023-11-20
27	26	53	Congelación parcial	Moderado	Observación rápida generada en bulk	2022-08-25
28	27	45	Intoxicación por veneno	Moderado	Observación rápida generada en bulk	2021-10-05
29	28	908	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2021-10-19
30	29	687	Luxación articular	Grave	Observación rápida generada en bulk	2022-09-20
31	30	146	Luxación articular	Crítico	Observación rápida generada en bulk	2020-09-19
32	31	264	Parálisis eléctrica	Moderado	Observación rápida generada en bulk	2020-12-25
33	32	17	Fatiga severa	Grave	Observación rápida generada en bulk	2023-01-04
34	33	590	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2021-02-12
35	34	881	Herida profunda	Leve	Observación rápida generada en bulk	2023-07-05
36	35	20	Fiebre alta	Grave	Observación rápida generada en bulk	2020-08-25
37	36	767	Traumatismo craneal	Grave	Observación rápida generada en bulk	2023-04-03
38	37	832	Resfriado común	Moderado	Observación rápida generada en bulk	2022-07-21
39	38	755	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2023-03-27
40	39	125	Alergia cutánea	Crítico	Observación rápida generada en bulk	2021-01-20
41	40	321	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2021-12-23
42	41	20	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2022-08-04
43	42	906	Congelación parcial	Moderado	Observación rápida generada en bulk	2022-12-01
44	43	272	Cortes por combate	Moderado	Observación rápida generada en bulk	2021-03-17
45	44	923	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2021-07-21
46	45	909	Luxación articular	Crítico	Observación rápida generada en bulk	2022-10-12
47	46	406	Resfriado común	Moderado	Observación rápida generada en bulk	2023-02-05
48	47	329	Alergia cutánea	Moderado	Observación rápida generada en bulk	2023-07-05
49	48	459	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2023-03-18
50	49	557	Fatiga severa	Crítico	Observación rápida generada en bulk	2021-10-12
51	50	560	Alergia cutánea	Leve	Observación rápida generada en bulk	2021-09-11
52	51	171	Fiebre alta	Grave	Observación rápida generada en bulk	2023-11-20
53	52	455	Fatiga severa	Moderado	Observación rápida generada en bulk	2022-03-17
54	53	412	Fatiga severa	Crítico	Observación rápida generada en bulk	2023-02-22
55	54	793	Estado confusional	Leve	Observación rápida generada en bulk	2020-11-07
56	55	865	Herida profunda	Moderado	Observación rápida generada en bulk	2023-09-14
57	56	819	Congelación parcial	Moderado	Observación rápida generada en bulk	2020-11-15
58	57	347	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2022-10-17
59	58	279	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2021-09-12
60	59	176	Cortes por combate	Grave	Observación rápida generada en bulk	2020-07-19
61	60	127	Cortes por combate	Leve	Observación rápida generada en bulk	2023-09-02
62	61	370	Resfriado común	Moderado	Observación rápida generada en bulk	2020-05-08
63	62	893	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2020-04-23
64	63	707	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2021-05-29
65	64	704	Estado confusional	Crítico	Observación rápida generada en bulk	2022-12-21
66	65	739	Congelación parcial	Leve	Observación rápida generada en bulk	2023-06-04
67	66	920	Fiebre alta	Moderado	Observación rápida generada en bulk	2023-02-24
68	67	805	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2024-01-19
69	68	822	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2022-10-15
70	69	386	Herida profunda	Leve	Observación rápida generada en bulk	2023-03-03
71	70	880	Luxación articular	Moderado	Observación rápida generada en bulk	2021-04-10
72	71	390	Fatiga severa	Crítico	Observación rápida generada en bulk	2021-10-26
73	72	792	Traumatismo craneal	Leve	Observación rápida generada en bulk	2021-07-03
74	73	219	Alergia cutánea	Grave	Observación rápida generada en bulk	2020-05-13
75	74	1	Herida profunda	Moderado	Observación rápida generada en bulk	2022-12-24
76	75	403	Congelación parcial	Leve	Observación rápida generada en bulk	2023-02-16
77	76	137	Alergia cutánea	Grave	Observación rápida generada en bulk	2020-09-14
78	77	751	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2021-05-28
79	78	41	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2021-05-19
80	79	300	Alergia cutánea	Moderado	Observación rápida generada en bulk	2023-05-09
81	80	188	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2023-10-02
82	81	234	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2022-01-18
83	82	282	Luxación articular	Grave	Observación rápida generada en bulk	2022-06-27
84	83	927	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2023-04-25
85	84	565	Herida profunda	Leve	Observación rápida generada en bulk	2023-03-14
86	85	873	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2022-02-04
87	86	485	Luxación articular	Leve	Observación rápida generada en bulk	2023-10-21
88	87	171	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2020-10-03
89	88	131	Congelación parcial	Leve	Observación rápida generada en bulk	2020-10-11
90	89	905	Herida profunda	Moderado	Observación rápida generada en bulk	2022-02-17
91	90	355	Fatiga severa	Crítico	Observación rápida generada en bulk	2024-01-26
92	91	290	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2020-06-10
93	92	523	Estado confusional	Crítico	Observación rápida generada en bulk	2023-05-14
94	93	205	Luxación articular	Moderado	Observación rápida generada en bulk	2022-11-05
95	94	342	Resfriado común	Moderado	Observación rápida generada en bulk	2020-09-13
96	95	543	Herida profunda	Moderado	Observación rápida generada en bulk	2020-01-12
97	96	612	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2023-12-30
98	97	858	Resfriado común	Leve	Observación rápida generada en bulk	2022-05-15
99	98	374	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2020-01-11
100	99	763	Herida profunda	Moderado	Observación rápida generada en bulk	2020-08-04
101	100	279	Fiebre alta	Leve	Observación rápida generada en bulk	2021-09-28
102	101	825	Parálisis eléctrica	Grave	Observación rápida generada en bulk	2023-05-21
103	102	600	Resfriado común	Moderado	Observación rápida generada en bulk	2023-09-17
104	103	316	Congelación parcial	Crítico	Observación rápida generada en bulk	2022-01-11
105	104	918	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2020-11-30
106	105	685	Alergia cutánea	Leve	Observación rápida generada en bulk	2022-06-08
107	106	838	Congelación parcial	Leve	Observación rápida generada en bulk	2022-03-23
108	107	456	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2021-08-28
109	108	368	Resfriado común	Crítico	Observación rápida generada en bulk	2023-08-16
110	109	892	Congelación parcial	Crítico	Observación rápida generada en bulk	2023-12-22
111	110	685	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2022-08-02
112	111	782	Quemadura de segundo grado	Moderado	Observación rápida generada en bulk	2021-06-14
113	112	458	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2021-05-29
114	113	870	Fatiga severa	Moderado	Observación rápida generada en bulk	2020-12-24
115	114	475	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2020-04-26
116	115	758	Estrés post-evolutivo	Leve	Observación rápida generada en bulk	2021-10-20
117	116	77	Congelación parcial	Moderado	Observación rápida generada en bulk	2023-08-08
118	117	492	Intoxicación por veneno	Moderado	Observación rápida generada en bulk	2021-12-23
119	118	805	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2023-12-31
120	119	270	Estado confusional	Crítico	Observación rápida generada en bulk	2022-05-27
121	120	6	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2022-01-08
122	121	441	Estado confusional	Grave	Observación rápida generada en bulk	2021-03-28
123	122	484	Congelación parcial	Grave	Observación rápida generada en bulk	2022-09-24
124	123	274	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2020-01-10
125	124	923	Parálisis eléctrica	Grave	Observación rápida generada en bulk	2023-04-24
126	125	376	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2020-12-05
127	126	392	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2020-03-19
128	127	198	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2021-11-20
129	128	153	Herida profunda	Grave	Observación rápida generada en bulk	2020-01-05
130	129	374	Cortes por combate	Crítico	Observación rápida generada en bulk	2022-02-21
131	130	832	Quemadura de segundo grado	Moderado	Observación rápida generada en bulk	2021-01-10
132	131	445	Luxación articular	Crítico	Observación rápida generada en bulk	2022-03-12
133	132	810	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2023-08-02
134	133	747	Estado confusional	Crítico	Observación rápida generada en bulk	2023-12-04
135	134	183	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2021-08-29
136	135	75	Estado confusional	Grave	Observación rápida generada en bulk	2021-04-01
137	136	434	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2023-06-26
138	137	589	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2021-06-23
139	138	284	Cortes por combate	Crítico	Observación rápida generada en bulk	2023-12-22
140	139	327	Alergia cutánea	Moderado	Observación rápida generada en bulk	2021-11-23
141	140	784	Herida profunda	Leve	Observación rápida generada en bulk	2023-10-20
142	141	657	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2023-07-08
143	142	363	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2022-09-24
144	143	366	Alergia cutánea	Moderado	Observación rápida generada en bulk	2022-06-01
145	144	546	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2021-09-03
146	145	436	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2024-01-13
147	146	453	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2023-02-27
148	147	366	Congelación parcial	Crítico	Observación rápida generada en bulk	2023-02-05
149	148	221	Estado confusional	Grave	Observación rápida generada en bulk	2022-04-17
150	149	558	Cortes por combate	Moderado	Observación rápida generada en bulk	2023-02-08
151	150	460	Estado confusional	Crítico	Observación rápida generada en bulk	2022-04-21
152	151	133	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2023-08-06
153	152	324	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2020-05-27
154	153	311	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2022-09-23
155	154	243	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2022-08-24
156	155	21	Resfriado común	Grave	Observación rápida generada en bulk	2020-03-10
157	156	668	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2023-12-26
158	157	18	Traumatismo craneal	Grave	Observación rápida generada en bulk	2022-07-09
159	158	812	Resfriado común	Moderado	Observación rápida generada en bulk	2021-02-09
160	159	467	Parálisis eléctrica	Moderado	Observación rápida generada en bulk	2022-05-09
161	160	582	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2021-08-05
162	161	106	Intoxicación por veneno	Moderado	Observación rápida generada en bulk	2023-07-29
163	162	744	Luxación articular	Crítico	Observación rápida generada en bulk	2022-04-28
164	163	618	Congelación parcial	Crítico	Observación rápida generada en bulk	2020-03-15
165	164	109	Resfriado común	Crítico	Observación rápida generada en bulk	2021-01-01
166	165	853	Alergia cutánea	Moderado	Observación rápida generada en bulk	2023-07-25
167	166	262	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2022-07-18
168	167	829	Parálisis eléctrica	Moderado	Observación rápida generada en bulk	2024-01-25
169	168	276	Luxación articular	Crítico	Observación rápida generada en bulk	2022-06-15
170	169	385	Parálisis eléctrica	Moderado	Observación rápida generada en bulk	2021-01-28
171	170	769	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2020-03-28
172	171	464	Luxación articular	Grave	Observación rápida generada en bulk	2021-10-24
173	172	467	Alergia cutánea	Grave	Observación rápida generada en bulk	2022-08-13
174	173	80	Parálisis eléctrica	Moderado	Observación rápida generada en bulk	2022-08-14
175	174	745	Parálisis eléctrica	Moderado	Observación rápida generada en bulk	2021-01-26
176	175	528	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2022-07-10
177	176	408	Alergia cutánea	Leve	Observación rápida generada en bulk	2022-04-06
178	177	700	Alergia cutánea	Leve	Observación rápida generada en bulk	2023-10-06
179	178	411	Resfriado común	Crítico	Observación rápida generada en bulk	2021-03-22
180	179	350	Resfriado común	Leve	Observación rápida generada en bulk	2021-11-11
181	180	255	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2020-03-18
182	181	245	Herida profunda	Leve	Observación rápida generada en bulk	2020-04-16
183	182	252	Resfriado común	Grave	Observación rápida generada en bulk	2021-07-29
184	183	507	Estado confusional	Crítico	Observación rápida generada en bulk	2022-05-17
185	184	670	Fatiga severa	Leve	Observación rápida generada en bulk	2022-07-21
186	185	947	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2022-07-01
187	186	582	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2022-11-06
188	187	667	Quemadura de segundo grado	Moderado	Observación rápida generada en bulk	2020-06-17
189	188	768	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2022-04-08
190	189	326	Estrés post-evolutivo	Leve	Observación rápida generada en bulk	2021-11-30
191	190	388	Traumatismo craneal	Leve	Observación rápida generada en bulk	2020-10-04
192	191	373	Luxación articular	Crítico	Observación rápida generada en bulk	2022-10-21
193	192	328	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2020-03-15
194	193	785	Fiebre alta	Crítico	Observación rápida generada en bulk	2021-10-28
195	194	564	Congelación parcial	Grave	Observación rápida generada en bulk	2023-03-16
196	195	926	Resfriado común	Moderado	Observación rápida generada en bulk	2020-06-04
197	196	513	Herida profunda	Moderado	Observación rápida generada en bulk	2022-01-05
198	197	727	Congelación parcial	Crítico	Observación rápida generada en bulk	2021-09-12
199	198	349	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2023-10-09
200	199	162	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2023-05-08
201	200	474	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2021-07-07
202	201	975	Cortes por combate	Moderado	Observación rápida generada en bulk	2023-03-03
203	202	435	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2020-06-18
204	203	610	Estado confusional	Moderado	Observación rápida generada en bulk	2022-10-28
205	204	903	Herida profunda	Grave	Observación rápida generada en bulk	2020-09-06
206	205	636	Luxación articular	Leve	Observación rápida generada en bulk	2023-03-10
207	206	561	Luxación articular	Crítico	Observación rápida generada en bulk	2022-05-17
208	207	258	Fiebre alta	Leve	Observación rápida generada en bulk	2023-12-21
209	208	467	Fiebre alta	Leve	Observación rápida generada en bulk	2023-01-31
210	209	412	Parálisis eléctrica	Grave	Observación rápida generada en bulk	2020-10-19
211	210	47	Herida profunda	Leve	Observación rápida generada en bulk	2023-07-28
212	211	70	Estado confusional	Crítico	Observación rápida generada en bulk	2022-07-04
213	212	461	Traumatismo craneal	Leve	Observación rápida generada en bulk	2023-10-27
214	213	333	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2021-10-24
215	214	577	Fatiga severa	Grave	Observación rápida generada en bulk	2020-08-21
216	215	47	Herida profunda	Crítico	Observación rápida generada en bulk	2022-03-05
217	216	63	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2020-01-31
218	217	875	Traumatismo craneal	Grave	Observación rápida generada en bulk	2021-07-14
219	218	890	Parálisis eléctrica	Grave	Observación rápida generada en bulk	2022-04-15
220	219	1	Luxación articular	Crítico	Observación rápida generada en bulk	2022-09-16
221	220	551	Fatiga severa	Leve	Observación rápida generada en bulk	2022-10-21
222	221	143	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2022-08-10
223	222	278	Fiebre alta	Grave	Observación rápida generada en bulk	2022-03-31
224	223	487	Quemadura de segundo grado	Moderado	Observación rápida generada en bulk	2022-02-16
225	224	623	Congelación parcial	Crítico	Observación rápida generada en bulk	2023-02-07
226	225	356	Fatiga severa	Moderado	Observación rápida generada en bulk	2021-09-17
227	226	922	Congelación parcial	Leve	Observación rápida generada en bulk	2024-01-02
228	227	814	Cortes por combate	Grave	Observación rápida generada en bulk	2023-05-28
229	228	974	Alergia cutánea	Grave	Observación rápida generada en bulk	2023-02-25
230	229	709	Herida profunda	Grave	Observación rápida generada en bulk	2020-02-05
231	230	698	Quemadura de segundo grado	Moderado	Observación rápida generada en bulk	2020-09-03
232	231	452	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2023-04-14
233	232	271	Herida profunda	Crítico	Observación rápida generada en bulk	2022-06-07
234	233	130	Cortes por combate	Leve	Observación rápida generada en bulk	2020-02-18
235	234	211	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2022-12-19
236	235	345	Herida profunda	Grave	Observación rápida generada en bulk	2023-11-11
237	236	624	Luxación articular	Leve	Observación rápida generada en bulk	2021-03-18
238	237	36	Fatiga severa	Grave	Observación rápida generada en bulk	2020-11-17
239	238	277	Alergia cutánea	Crítico	Observación rápida generada en bulk	2022-03-08
240	239	979	Herida profunda	Leve	Observación rápida generada en bulk	2020-10-17
241	240	924	Alergia cutánea	Moderado	Observación rápida generada en bulk	2021-11-11
242	241	848	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2020-12-25
243	242	411	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2022-07-24
244	243	417	Resfriado común	Grave	Observación rápida generada en bulk	2021-07-17
245	244	66	Herida profunda	Grave	Observación rápida generada en bulk	2022-02-10
246	245	466	Alergia cutánea	Leve	Observación rápida generada en bulk	2021-04-20
247	246	496	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2023-11-03
248	247	369	Resfriado común	Grave	Observación rápida generada en bulk	2023-11-12
249	248	811	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2021-12-14
250	249	669	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2021-10-27
251	250	388	Alergia cutánea	Moderado	Observación rápida generada en bulk	2022-05-11
252	251	897	Luxación articular	Grave	Observación rápida generada en bulk	2020-10-19
253	252	753	Fatiga severa	Grave	Observación rápida generada en bulk	2020-09-28
254	253	534	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2022-03-10
255	254	489	Alergia cutánea	Moderado	Observación rápida generada en bulk	2022-08-07
256	255	440	Fiebre alta	Grave	Observación rápida generada en bulk	2020-04-12
257	256	679	Luxación articular	Crítico	Observación rápida generada en bulk	2023-11-14
258	257	54	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2021-11-17
259	258	816	Herida profunda	Leve	Observación rápida generada en bulk	2022-10-08
260	259	13	Alergia cutánea	Grave	Observación rápida generada en bulk	2023-03-18
261	260	349	Estado confusional	Grave	Observación rápida generada en bulk	2021-08-20
262	261	459	Cortes por combate	Crítico	Observación rápida generada en bulk	2020-09-11
263	262	362	Fatiga severa	Leve	Observación rápida generada en bulk	2021-10-28
264	263	739	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2022-05-13
265	264	798	Parálisis eléctrica	Moderado	Observación rápida generada en bulk	2022-08-26
266	265	163	Alergia cutánea	Grave	Observación rápida generada en bulk	2021-11-24
267	266	265	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2021-12-19
268	267	907	Luxación articular	Crítico	Observación rápida generada en bulk	2020-09-25
269	268	203	Alergia cutánea	Grave	Observación rápida generada en bulk	2022-09-27
270	269	170	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2022-05-21
271	270	373	Fiebre alta	Leve	Observación rápida generada en bulk	2021-07-28
272	271	919	Alergia cutánea	Moderado	Observación rápida generada en bulk	2021-01-04
273	272	290	Luxación articular	Crítico	Observación rápida generada en bulk	2022-11-23
274	273	555	Resfriado común	Leve	Observación rápida generada en bulk	2022-04-29
275	274	674	Herida profunda	Crítico	Observación rápida generada en bulk	2020-11-30
276	275	586	Fiebre alta	Leve	Observación rápida generada en bulk	2020-06-23
277	276	547	Alergia cutánea	Grave	Observación rápida generada en bulk	2021-10-01
278	277	847	Fiebre alta	Crítico	Observación rápida generada en bulk	2022-07-23
279	278	795	Estrés post-evolutivo	Leve	Observación rápida generada en bulk	2020-05-07
280	279	824	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2023-12-15
281	280	535	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2021-11-15
282	281	292	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2022-11-13
283	282	659	Fiebre alta	Crítico	Observación rápida generada en bulk	2020-10-25
284	283	218	Resfriado común	Moderado	Observación rápida generada en bulk	2023-02-11
285	284	741	Estado confusional	Leve	Observación rápida generada en bulk	2023-12-04
286	285	906	Parálisis eléctrica	Grave	Observación rápida generada en bulk	2023-04-04
287	286	163	Fatiga severa	Moderado	Observación rápida generada en bulk	2020-11-10
288	287	292	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2022-10-16
289	288	497	Fiebre alta	Moderado	Observación rápida generada en bulk	2023-02-26
290	289	264	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2023-04-27
291	290	484	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2020-10-25
292	291	569	Herida profunda	Moderado	Observación rápida generada en bulk	2022-10-17
293	292	781	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2023-12-10
294	293	535	Traumatismo craneal	Grave	Observación rápida generada en bulk	2022-07-18
295	294	434	Luxación articular	Leve	Observación rápida generada en bulk	2021-09-10
296	295	263	Fiebre alta	Leve	Observación rápida generada en bulk	2023-06-14
297	296	941	Fiebre alta	Grave	Observación rápida generada en bulk	2023-03-03
298	297	426	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2022-03-27
299	298	24	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2022-01-27
300	299	866	Herida profunda	Leve	Observación rápida generada en bulk	2021-03-11
301	300	726	Fiebre alta	Grave	Observación rápida generada en bulk	2022-04-23
302	301	786	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2020-02-13
303	302	384	Congelación parcial	Grave	Observación rápida generada en bulk	2020-10-24
304	303	902	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2020-08-22
305	304	228	Alergia cutánea	Moderado	Observación rápida generada en bulk	2024-01-03
306	305	739	Fatiga severa	Grave	Observación rápida generada en bulk	2022-05-27
307	306	250	Traumatismo craneal	Leve	Observación rápida generada en bulk	2023-10-12
308	307	109	Congelación parcial	Leve	Observación rápida generada en bulk	2023-10-20
309	308	173	Resfriado común	Crítico	Observación rápida generada en bulk	2021-06-08
310	309	865	Congelación parcial	Crítico	Observación rápida generada en bulk	2022-08-12
311	310	76	Fatiga severa	Grave	Observación rápida generada en bulk	2020-12-21
312	311	666	Fatiga severa	Leve	Observación rápida generada en bulk	2020-09-22
313	312	694	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2023-03-20
314	313	251	Cortes por combate	Grave	Observación rápida generada en bulk	2022-03-08
315	314	480	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2020-09-15
316	315	958	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2020-06-29
317	316	978	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2020-08-17
318	317	342	Fatiga severa	Crítico	Observación rápida generada en bulk	2022-09-30
319	318	495	Congelación parcial	Grave	Observación rápida generada en bulk	2023-06-19
320	319	65	Alergia cutánea	Grave	Observación rápida generada en bulk	2024-01-05
321	320	833	Luxación articular	Leve	Observación rápida generada en bulk	2020-04-25
322	321	965	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2021-06-26
323	322	344	Cortes por combate	Moderado	Observación rápida generada en bulk	2023-08-25
324	323	893	Herida profunda	Grave	Observación rápida generada en bulk	2023-11-08
325	324	711	Cortes por combate	Leve	Observación rápida generada en bulk	2020-03-15
326	325	750	Alergia cutánea	Crítico	Observación rápida generada en bulk	2020-06-08
327	326	214	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2021-01-31
328	327	745	Cortes por combate	Grave	Observación rápida generada en bulk	2021-11-16
329	328	427	Herida profunda	Leve	Observación rápida generada en bulk	2021-07-15
330	329	818	Fiebre alta	Crítico	Observación rápida generada en bulk	2022-03-20
331	330	343	Fatiga severa	Moderado	Observación rápida generada en bulk	2021-01-01
332	331	102	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2022-09-26
333	332	822	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2020-06-27
334	333	25	Alergia cutánea	Grave	Observación rápida generada en bulk	2020-04-22
335	334	170	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2022-05-27
336	335	128	Intoxicación por veneno	Moderado	Observación rápida generada en bulk	2022-10-10
337	336	488	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2023-12-31
338	337	357	Luxación articular	Grave	Observación rápida generada en bulk	2020-06-24
339	338	774	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2022-03-05
340	339	947	Herida profunda	Leve	Observación rápida generada en bulk	2021-10-17
341	340	204	Congelación parcial	Crítico	Observación rápida generada en bulk	2023-01-19
342	341	182	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2021-02-14
343	342	995	Herida profunda	Moderado	Observación rápida generada en bulk	2022-08-22
344	343	874	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2020-05-02
345	344	604	Cortes por combate	Grave	Observación rápida generada en bulk	2021-03-22
346	345	821	Congelación parcial	Crítico	Observación rápida generada en bulk	2023-08-04
347	346	785	Herida profunda	Leve	Observación rápida generada en bulk	2020-05-22
348	347	138	Herida profunda	Leve	Observación rápida generada en bulk	2023-06-07
349	348	590	Resfriado común	Leve	Observación rápida generada en bulk	2023-07-22
350	349	498	Estado confusional	Leve	Observación rápida generada en bulk	2024-01-31
351	350	266	Estado confusional	Crítico	Observación rápida generada en bulk	2020-06-09
352	351	861	Herida profunda	Grave	Observación rápida generada en bulk	2022-02-16
353	352	328	Cortes por combate	Crítico	Observación rápida generada en bulk	2022-09-30
354	353	819	Traumatismo craneal	Leve	Observación rápida generada en bulk	2022-12-27
355	354	736	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2020-06-05
356	355	454	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2021-10-20
357	356	553	Luxación articular	Moderado	Observación rápida generada en bulk	2023-07-02
358	357	134	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2022-06-14
359	358	84	Herida profunda	Crítico	Observación rápida generada en bulk	2022-10-09
360	359	922	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2021-08-23
361	360	69	Fatiga severa	Grave	Observación rápida generada en bulk	2022-09-09
362	361	132	Herida profunda	Grave	Observación rápida generada en bulk	2023-12-07
363	362	398	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2022-09-24
364	363	612	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2020-09-10
365	364	28	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2022-02-21
366	365	557	Luxación articular	Grave	Observación rápida generada en bulk	2023-07-25
367	366	548	Estado confusional	Grave	Observación rápida generada en bulk	2021-03-29
368	367	788	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2024-01-01
369	368	18	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2021-05-17
370	369	247	Herida profunda	Leve	Observación rápida generada en bulk	2023-10-16
371	370	60	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2023-05-09
372	371	789	Congelación parcial	Leve	Observación rápida generada en bulk	2021-03-24
373	372	694	Cortes por combate	Leve	Observación rápida generada en bulk	2022-02-26
374	373	446	Luxación articular	Crítico	Observación rápida generada en bulk	2021-08-05
375	374	691	Cortes por combate	Leve	Observación rápida generada en bulk	2023-06-22
376	375	450	Alergia cutánea	Grave	Observación rápida generada en bulk	2020-05-14
377	376	947	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2022-12-28
378	377	781	Fiebre alta	Grave	Observación rápida generada en bulk	2021-07-23
379	378	224	Herida profunda	Leve	Observación rápida generada en bulk	2023-10-13
380	379	258	Herida profunda	Leve	Observación rápida generada en bulk	2020-09-09
381	380	57	Cortes por combate	Moderado	Observación rápida generada en bulk	2020-07-07
382	381	321	Fiebre alta	Leve	Observación rápida generada en bulk	2023-09-25
383	382	717	Resfriado común	Crítico	Observación rápida generada en bulk	2021-11-07
384	383	227	Resfriado común	Leve	Observación rápida generada en bulk	2022-09-19
385	384	614	Fatiga severa	Grave	Observación rápida generada en bulk	2022-02-11
386	385	618	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2021-03-31
387	386	671	Resfriado común	Crítico	Observación rápida generada en bulk	2022-01-12
388	387	131	Parálisis eléctrica	Moderado	Observación rápida generada en bulk	2024-01-31
389	388	927	Alergia cutánea	Crítico	Observación rápida generada en bulk	2023-06-08
390	389	295	Alergia cutánea	Moderado	Observación rápida generada en bulk	2020-07-08
391	390	20	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2021-12-10
392	391	398	Resfriado común	Leve	Observación rápida generada en bulk	2020-10-17
393	392	122	Alergia cutánea	Grave	Observación rápida generada en bulk	2020-08-12
394	393	62	Cortes por combate	Crítico	Observación rápida generada en bulk	2023-02-14
395	394	804	Alergia cutánea	Grave	Observación rápida generada en bulk	2020-06-28
396	395	375	Herida profunda	Crítico	Observación rápida generada en bulk	2022-03-17
397	396	166	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2022-03-04
398	397	111	Fiebre alta	Grave	Observación rápida generada en bulk	2022-12-26
399	398	782	Cortes por combate	Leve	Observación rápida generada en bulk	2022-10-11
400	399	437	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2023-06-15
401	400	259	Alergia cutánea	Crítico	Observación rápida generada en bulk	2020-05-13
402	401	777	Estado confusional	Grave	Observación rápida generada en bulk	2022-01-06
403	402	737	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2023-08-03
404	403	69	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2022-09-04
405	404	865	Quemadura de segundo grado	Moderado	Observación rápida generada en bulk	2023-11-30
406	405	783	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2022-05-23
407	406	716	Cortes por combate	Moderado	Observación rápida generada en bulk	2020-01-30
408	407	486	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2022-08-09
409	408	700	Congelación parcial	Moderado	Observación rápida generada en bulk	2021-09-25
410	409	682	Quemadura de segundo grado	Moderado	Observación rápida generada en bulk	2021-07-01
411	410	194	Congelación parcial	Leve	Observación rápida generada en bulk	2022-08-02
412	411	726	Parálisis eléctrica	Grave	Observación rápida generada en bulk	2022-08-31
413	412	99	Fiebre alta	Crítico	Observación rápida generada en bulk	2022-11-12
414	413	88	Intoxicación por veneno	Moderado	Observación rápida generada en bulk	2022-10-01
415	414	33	Resfriado común	Moderado	Observación rápida generada en bulk	2021-10-08
416	415	296	Luxación articular	Crítico	Observación rápida generada en bulk	2022-11-25
417	416	215	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2020-09-14
418	417	413	Estado confusional	Leve	Observación rápida generada en bulk	2020-05-20
419	418	617	Estado confusional	Grave	Observación rápida generada en bulk	2021-12-18
420	419	369	Congelación parcial	Grave	Observación rápida generada en bulk	2021-02-02
421	420	102	Traumatismo craneal	Leve	Observación rápida generada en bulk	2021-09-26
422	421	939	Fiebre alta	Leve	Observación rápida generada en bulk	2022-09-18
423	422	314	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2023-09-03
424	423	140	Estado confusional	Moderado	Observación rápida generada en bulk	2022-06-11
425	424	272	Luxación articular	Grave	Observación rápida generada en bulk	2022-09-16
426	425	676	Herida profunda	Leve	Observación rápida generada en bulk	2022-11-28
427	426	656	Fiebre alta	Grave	Observación rápida generada en bulk	2022-11-13
428	427	446	Luxación articular	Crítico	Observación rápida generada en bulk	2023-10-21
429	428	764	Traumatismo craneal	Leve	Observación rápida generada en bulk	2023-12-12
430	429	852	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2023-11-07
431	430	560	Estado confusional	Crítico	Observación rápida generada en bulk	2022-11-04
432	431	324	Luxación articular	Leve	Observación rápida generada en bulk	2023-12-10
433	432	9	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2023-01-27
434	433	544	Resfriado común	Grave	Observación rápida generada en bulk	2023-09-13
435	434	727	Resfriado común	Leve	Observación rápida generada en bulk	2022-12-11
436	435	932	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2024-01-17
437	436	268	Luxación articular	Leve	Observación rápida generada en bulk	2020-06-02
438	437	525	Parálisis eléctrica	Grave	Observación rápida generada en bulk	2022-09-15
439	438	173	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2022-08-28
440	439	219	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2022-01-28
441	440	916	Fatiga severa	Crítico	Observación rápida generada en bulk	2023-10-03
442	441	227	Traumatismo craneal	Leve	Observación rápida generada en bulk	2020-10-12
443	442	465	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2020-07-01
444	443	459	Estado confusional	Crítico	Observación rápida generada en bulk	2021-06-11
445	444	804	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2020-05-21
446	445	388	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2023-05-10
447	446	52	Luxación articular	Grave	Observación rápida generada en bulk	2023-07-10
448	447	189	Luxación articular	Leve	Observación rápida generada en bulk	2020-11-01
449	448	816	Traumatismo craneal	Leve	Observación rápida generada en bulk	2023-09-28
450	449	935	Estado confusional	Grave	Observación rápida generada en bulk	2022-11-22
451	450	874	Estado confusional	Crítico	Observación rápida generada en bulk	2020-10-17
452	451	543	Estado confusional	Crítico	Observación rápida generada en bulk	2020-12-12
453	452	708	Estado confusional	Grave	Observación rápida generada en bulk	2023-10-08
454	453	501	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2021-06-07
455	454	403	Traumatismo craneal	Leve	Observación rápida generada en bulk	2020-11-15
456	455	970	Luxación articular	Grave	Observación rápida generada en bulk	2022-09-05
457	456	456	Herida profunda	Moderado	Observación rápida generada en bulk	2023-07-01
458	457	316	Fiebre alta	Leve	Observación rápida generada en bulk	2020-01-25
459	458	852	Resfriado común	Crítico	Observación rápida generada en bulk	2022-03-14
460	459	793	Fatiga severa	Crítico	Observación rápida generada en bulk	2020-09-03
461	460	297	Resfriado común	Moderado	Observación rápida generada en bulk	2022-02-26
462	461	279	Parálisis eléctrica	Moderado	Observación rápida generada en bulk	2022-05-09
463	462	183	Luxación articular	Grave	Observación rápida generada en bulk	2022-04-20
464	463	225	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2020-10-29
465	464	88	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2023-07-06
466	465	857	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2022-12-12
467	466	533	Fatiga severa	Moderado	Observación rápida generada en bulk	2020-01-01
468	467	735	Fatiga severa	Grave	Observación rápida generada en bulk	2022-06-22
469	468	248	Estado confusional	Leve	Observación rápida generada en bulk	2023-11-17
470	469	887	Alergia cutánea	Crítico	Observación rápida generada en bulk	2021-01-10
471	470	605	Herida profunda	Moderado	Observación rápida generada en bulk	2023-11-26
472	471	170	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2020-01-02
473	472	998	Congelación parcial	Grave	Observación rápida generada en bulk	2020-02-21
474	473	98	Estrés post-evolutivo	Leve	Observación rápida generada en bulk	2022-12-26
475	474	538	Alergia cutánea	Grave	Observación rápida generada en bulk	2021-07-08
476	475	443	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2023-01-12
477	476	117	Estado confusional	Grave	Observación rápida generada en bulk	2022-08-18
478	477	975	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2020-11-02
479	478	613	Luxación articular	Grave	Observación rápida generada en bulk	2020-04-26
480	479	937	Luxación articular	Crítico	Observación rápida generada en bulk	2022-08-22
481	480	325	Fatiga severa	Moderado	Observación rápida generada en bulk	2021-01-17
482	481	97	Cortes por combate	Crítico	Observación rápida generada en bulk	2023-02-18
483	482	199	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2023-05-31
484	483	285	Congelación parcial	Grave	Observación rápida generada en bulk	2023-04-03
485	484	402	Herida profunda	Leve	Observación rápida generada en bulk	2021-10-19
486	485	927	Herida profunda	Crítico	Observación rápida generada en bulk	2021-10-01
487	486	123	Fatiga severa	Leve	Observación rápida generada en bulk	2022-10-13
488	487	898	Fiebre alta	Grave	Observación rápida generada en bulk	2023-10-31
489	488	972	Estado confusional	Grave	Observación rápida generada en bulk	2023-11-02
490	489	568	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2021-01-05
491	490	727	Herida profunda	Crítico	Observación rápida generada en bulk	2022-08-03
492	491	110	Resfriado común	Leve	Observación rápida generada en bulk	2023-02-21
493	492	598	Alergia cutánea	Moderado	Observación rápida generada en bulk	2021-04-13
494	493	775	Herida profunda	Leve	Observación rápida generada en bulk	2022-12-11
495	494	193	Resfriado común	Leve	Observación rápida generada en bulk	2022-03-27
496	495	928	Fatiga severa	Leve	Observación rápida generada en bulk	2020-11-25
497	496	202	Alergia cutánea	Grave	Observación rápida generada en bulk	2021-08-19
498	497	21	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2023-12-14
499	498	568	Estado confusional	Leve	Observación rápida generada en bulk	2023-03-12
500	499	546	Resfriado común	Crítico	Observación rápida generada en bulk	2023-06-26
501	500	749	Fatiga severa	Grave	Observación rápida generada en bulk	2022-01-10
502	501	877	Congelación parcial	Grave	Observación rápida generada en bulk	2020-09-16
503	502	454	Congelación parcial	Grave	Observación rápida generada en bulk	2021-08-29
504	503	668	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2021-04-14
505	504	297	Luxación articular	Grave	Observación rápida generada en bulk	2020-07-07
506	505	52	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2020-05-23
507	506	190	Herida profunda	Crítico	Observación rápida generada en bulk	2021-10-13
508	507	271	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2022-07-07
509	508	411	Parálisis eléctrica	Grave	Observación rápida generada en bulk	2022-05-12
510	509	189	Fiebre alta	Crítico	Observación rápida generada en bulk	2022-05-27
511	510	773	Estado confusional	Moderado	Observación rápida generada en bulk	2021-07-04
512	511	471	Cortes por combate	Leve	Observación rápida generada en bulk	2023-11-08
513	512	196	Luxación articular	Grave	Observación rápida generada en bulk	2021-06-01
514	513	69	Alergia cutánea	Leve	Observación rápida generada en bulk	2020-07-12
515	514	746	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2021-12-20
516	515	880	Fatiga severa	Crítico	Observación rápida generada en bulk	2021-12-20
517	516	101	Fatiga severa	Moderado	Observación rápida generada en bulk	2022-02-19
518	517	61	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2020-11-07
519	518	222	Alergia cutánea	Crítico	Observación rápida generada en bulk	2022-03-09
520	519	966	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2021-04-16
521	520	610	Fatiga severa	Leve	Observación rápida generada en bulk	2020-05-12
522	521	151	Fatiga severa	Moderado	Observación rápida generada en bulk	2022-07-07
523	522	713	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2020-12-21
524	523	993	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2020-03-20
525	524	75	Estado confusional	Grave	Observación rápida generada en bulk	2021-12-16
526	525	893	Luxación articular	Grave	Observación rápida generada en bulk	2023-03-07
527	526	99	Cortes por combate	Grave	Observación rápida generada en bulk	2021-04-01
528	527	291	Luxación articular	Moderado	Observación rápida generada en bulk	2020-03-30
529	528	778	Estado confusional	Grave	Observación rápida generada en bulk	2023-02-10
530	529	867	Resfriado común	Grave	Observación rápida generada en bulk	2020-07-02
531	530	583	Alergia cutánea	Moderado	Observación rápida generada en bulk	2021-05-14
532	531	604	Fatiga severa	Grave	Observación rápida generada en bulk	2020-11-17
533	532	996	Luxación articular	Moderado	Observación rápida generada en bulk	2020-01-09
534	533	745	Fiebre alta	Moderado	Observación rápida generada en bulk	2022-04-08
535	534	963	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2023-12-02
536	535	726	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2021-04-06
537	536	146	Resfriado común	Grave	Observación rápida generada en bulk	2023-04-09
538	537	723	Traumatismo craneal	Leve	Observación rápida generada en bulk	2021-10-28
539	538	30	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2021-01-30
540	539	259	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2023-01-12
541	540	314	Herida profunda	Leve	Observación rápida generada en bulk	2021-02-12
542	541	23	Parálisis eléctrica	Grave	Observación rápida generada en bulk	2023-02-16
543	542	443	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2021-02-23
544	543	164	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2023-02-19
545	544	545	Herida profunda	Crítico	Observación rápida generada en bulk	2022-03-16
546	545	241	Cortes por combate	Leve	Observación rápida generada en bulk	2021-01-04
547	546	66	Traumatismo craneal	Leve	Observación rápida generada en bulk	2020-12-15
548	547	148	Estrés post-evolutivo	Leve	Observación rápida generada en bulk	2023-12-08
549	548	394	Fatiga severa	Crítico	Observación rápida generada en bulk	2022-04-02
550	549	610	Herida profunda	Grave	Observación rápida generada en bulk	2022-09-18
551	550	307	Herida profunda	Moderado	Observación rápida generada en bulk	2022-05-12
552	551	162	Cortes por combate	Crítico	Observación rápida generada en bulk	2020-04-02
553	552	190	Estado confusional	Crítico	Observación rápida generada en bulk	2021-11-29
554	553	10	Fatiga severa	Moderado	Observación rápida generada en bulk	2020-08-19
555	554	700	Resfriado común	Crítico	Observación rápida generada en bulk	2021-05-31
556	555	681	Estrés post-evolutivo	Leve	Observación rápida generada en bulk	2020-06-02
557	556	631	Herida profunda	Grave	Observación rápida generada en bulk	2023-10-15
558	557	978	Estado confusional	Leve	Observación rápida generada en bulk	2022-12-06
559	558	623	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2022-03-10
560	559	700	Fatiga severa	Moderado	Observación rápida generada en bulk	2021-12-27
561	560	414	Luxación articular	Leve	Observación rápida generada en bulk	2021-11-03
562	561	469	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2020-03-12
563	562	234	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2020-11-02
564	563	689	Cortes por combate	Moderado	Observación rápida generada en bulk	2023-11-04
565	564	32	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2023-01-29
566	565	181	Cortes por combate	Moderado	Observación rápida generada en bulk	2022-06-23
567	566	857	Luxación articular	Crítico	Observación rápida generada en bulk	2023-06-25
568	567	530	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2021-02-25
569	568	228	Traumatismo craneal	Grave	Observación rápida generada en bulk	2021-01-01
570	569	618	Cortes por combate	Crítico	Observación rápida generada en bulk	2021-10-11
571	570	793	Fatiga severa	Crítico	Observación rápida generada en bulk	2021-08-07
572	571	975	Congelación parcial	Moderado	Observación rápida generada en bulk	2020-06-27
573	572	904	Fatiga severa	Grave	Observación rápida generada en bulk	2023-02-06
574	573	267	Fiebre alta	Crítico	Observación rápida generada en bulk	2023-09-27
575	574	949	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2021-01-31
576	575	760	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2022-09-15
577	576	627	Fiebre alta	Crítico	Observación rápida generada en bulk	2020-09-29
578	577	635	Fatiga severa	Grave	Observación rápida generada en bulk	2021-04-01
579	578	795	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2021-03-20
580	579	416	Herida profunda	Leve	Observación rápida generada en bulk	2022-08-27
581	580	408	Quemadura de segundo grado	Moderado	Observación rápida generada en bulk	2022-01-17
582	581	399	Fatiga severa	Moderado	Observación rápida generada en bulk	2022-03-05
583	582	120	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2023-03-31
584	583	875	Alergia cutánea	Leve	Observación rápida generada en bulk	2021-08-10
585	584	675	Estado confusional	Grave	Observación rápida generada en bulk	2021-03-09
586	585	604	Estado confusional	Crítico	Observación rápida generada en bulk	2022-04-08
587	586	539	Cortes por combate	Moderado	Observación rápida generada en bulk	2022-10-27
588	587	65	Fiebre alta	Leve	Observación rápida generada en bulk	2020-08-08
589	588	568	Luxación articular	Moderado	Observación rápida generada en bulk	2022-08-12
590	589	837	Estado confusional	Crítico	Observación rápida generada en bulk	2021-06-27
591	590	680	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2020-11-22
592	591	793	Fiebre alta	Crítico	Observación rápida generada en bulk	2020-10-07
593	592	642	Congelación parcial	Moderado	Observación rápida generada en bulk	2022-01-12
594	593	395	Estado confusional	Crítico	Observación rápida generada en bulk	2021-09-03
595	594	934	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2021-09-08
596	595	254	Estado confusional	Moderado	Observación rápida generada en bulk	2022-04-10
597	596	46	Cortes por combate	Crítico	Observación rápida generada en bulk	2021-07-24
598	597	254	Fiebre alta	Moderado	Observación rápida generada en bulk	2022-12-27
599	598	475	Congelación parcial	Grave	Observación rápida generada en bulk	2021-07-22
600	599	199	Fatiga severa	Crítico	Observación rápida generada en bulk	2021-02-16
601	600	869	Fatiga severa	Moderado	Observación rápida generada en bulk	2021-02-01
602	601	505	Congelación parcial	Grave	Observación rápida generada en bulk	2022-07-14
603	602	638	Fiebre alta	Grave	Observación rápida generada en bulk	2024-01-19
604	603	41	Intoxicación por veneno	Moderado	Observación rápida generada en bulk	2022-11-12
605	604	609	Estado confusional	Grave	Observación rápida generada en bulk	2022-08-29
606	605	117	Fatiga severa	Leve	Observación rápida generada en bulk	2020-10-16
607	606	982	Resfriado común	Moderado	Observación rápida generada en bulk	2021-03-15
608	607	768	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2021-07-10
609	608	598	Resfriado común	Grave	Observación rápida generada en bulk	2021-10-28
610	609	974	Luxación articular	Leve	Observación rápida generada en bulk	2021-07-12
611	610	141	Estrés post-evolutivo	Leve	Observación rápida generada en bulk	2020-01-22
612	611	894	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2021-06-08
613	612	911	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2021-08-02
614	613	209	Luxación articular	Leve	Observación rápida generada en bulk	2022-11-13
615	614	768	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2020-07-18
616	615	926	Alergia cutánea	Leve	Observación rápida generada en bulk	2020-10-04
617	616	986	Alergia cutánea	Moderado	Observación rápida generada en bulk	2024-01-23
618	617	814	Alergia cutánea	Leve	Observación rápida generada en bulk	2022-06-15
619	618	457	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2023-12-02
620	619	320	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2022-11-12
621	620	937	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2022-12-07
622	621	601	Luxación articular	Moderado	Observación rápida generada en bulk	2021-09-17
623	622	380	Herida profunda	Leve	Observación rápida generada en bulk	2020-08-09
624	623	994	Resfriado común	Leve	Observación rápida generada en bulk	2020-03-08
625	624	179	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2020-01-15
626	625	202	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2024-01-08
627	626	893	Herida profunda	Grave	Observación rápida generada en bulk	2022-04-27
628	627	496	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2021-04-23
629	628	241	Herida profunda	Crítico	Observación rápida generada en bulk	2024-02-09
630	629	695	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2023-03-14
631	630	333	Alergia cutánea	Crítico	Observación rápida generada en bulk	2022-03-29
632	631	942	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2022-12-24
633	632	266	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2023-04-04
634	633	325	Herida profunda	Leve	Observación rápida generada en bulk	2020-11-09
635	634	395	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2023-03-31
636	635	973	Alergia cutánea	Leve	Observación rápida generada en bulk	2021-12-04
637	636	569	Herida profunda	Leve	Observación rápida generada en bulk	2020-07-16
638	637	415	Cortes por combate	Grave	Observación rápida generada en bulk	2022-11-04
639	638	437	Luxación articular	Crítico	Observación rápida generada en bulk	2020-07-05
640	639	617	Alergia cutánea	Grave	Observación rápida generada en bulk	2023-03-06
641	640	851	Fatiga severa	Crítico	Observación rápida generada en bulk	2021-09-03
642	641	3	Estado confusional	Crítico	Observación rápida generada en bulk	2023-01-11
643	642	474	Fiebre alta	Moderado	Observación rápida generada en bulk	2020-08-14
644	643	991	Intoxicación por veneno	Moderado	Observación rápida generada en bulk	2023-05-29
645	644	473	Fatiga severa	Moderado	Observación rápida generada en bulk	2023-12-09
646	645	870	Estrés post-evolutivo	Leve	Observación rápida generada en bulk	2021-09-03
647	646	595	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2022-03-22
648	647	814	Herida profunda	Leve	Observación rápida generada en bulk	2023-04-28
649	648	633	Luxación articular	Crítico	Observación rápida generada en bulk	2021-11-03
650	649	484	Fiebre alta	Crítico	Observación rápida generada en bulk	2021-11-19
651	650	348	Estado confusional	Moderado	Observación rápida generada en bulk	2024-01-09
652	651	903	Resfriado común	Grave	Observación rápida generada en bulk	2022-02-01
653	652	373	Resfriado común	Leve	Observación rápida generada en bulk	2020-07-25
654	653	497	Estado confusional	Crítico	Observación rápida generada en bulk	2020-01-09
655	654	843	Estado confusional	Crítico	Observación rápida generada en bulk	2020-10-27
656	655	536	Fiebre alta	Grave	Observación rápida generada en bulk	2022-11-15
657	656	694	Estado confusional	Crítico	Observación rápida generada en bulk	2021-02-20
658	657	964	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2021-01-25
659	658	147	Traumatismo craneal	Grave	Observación rápida generada en bulk	2021-06-23
660	659	844	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2021-09-01
661	660	932	Congelación parcial	Leve	Observación rápida generada en bulk	2023-04-10
662	661	636	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2023-02-08
663	662	101	Luxación articular	Moderado	Observación rápida generada en bulk	2023-07-03
664	663	504	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2021-03-02
665	664	500	Estado confusional	Grave	Observación rápida generada en bulk	2020-08-30
666	665	808	Alergia cutánea	Grave	Observación rápida generada en bulk	2021-03-12
667	666	12	Herida profunda	Grave	Observación rápida generada en bulk	2021-01-29
668	667	915	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2021-09-23
669	668	799	Fiebre alta	Leve	Observación rápida generada en bulk	2021-03-07
670	669	512	Alergia cutánea	Grave	Observación rápida generada en bulk	2021-08-15
671	670	915	Congelación parcial	Leve	Observación rápida generada en bulk	2020-07-22
672	671	926	Fiebre alta	Grave	Observación rápida generada en bulk	2021-01-31
673	672	839	Resfriado común	Crítico	Observación rápida generada en bulk	2022-05-23
674	673	980	Cortes por combate	Moderado	Observación rápida generada en bulk	2023-10-29
675	674	593	Luxación articular	Leve	Observación rápida generada en bulk	2023-03-10
676	675	284	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2022-08-25
677	676	218	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2022-04-09
678	677	857	Fatiga severa	Grave	Observación rápida generada en bulk	2022-09-12
679	678	434	Alergia cutánea	Leve	Observación rápida generada en bulk	2020-01-22
680	679	397	Parálisis eléctrica	Grave	Observación rápida generada en bulk	2020-01-20
681	680	311	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2020-01-03
682	681	262	Alergia cutánea	Leve	Observación rápida generada en bulk	2022-06-16
683	682	346	Fatiga severa	Moderado	Observación rápida generada en bulk	2022-12-21
684	683	85	Luxación articular	Grave	Observación rápida generada en bulk	2020-02-24
685	684	935	Parálisis eléctrica	Moderado	Observación rápida generada en bulk	2024-01-04
686	685	319	Alergia cutánea	Moderado	Observación rápida generada en bulk	2021-02-10
687	686	909	Alergia cutánea	Crítico	Observación rápida generada en bulk	2023-11-28
688	687	515	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2022-11-21
689	688	169	Herida profunda	Moderado	Observación rápida generada en bulk	2024-02-05
690	689	224	Alergia cutánea	Leve	Observación rápida generada en bulk	2020-09-19
691	690	329	Estado confusional	Grave	Observación rápida generada en bulk	2023-01-14
692	691	920	Estado confusional	Grave	Observación rápida generada en bulk	2023-12-15
693	692	699	Alergia cutánea	Grave	Observación rápida generada en bulk	2023-04-02
694	693	622	Alergia cutánea	Moderado	Observación rápida generada en bulk	2021-08-02
695	694	60	Estado confusional	Leve	Observación rápida generada en bulk	2021-01-05
696	695	204	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2023-08-16
697	696	806	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2022-09-03
698	697	993	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2020-12-26
699	698	447	Herida profunda	Moderado	Observación rápida generada en bulk	2024-02-01
700	699	610	Alergia cutánea	Crítico	Observación rápida generada en bulk	2022-02-25
701	700	565	Intoxicación por veneno	Moderado	Observación rápida generada en bulk	2020-03-09
702	701	832	Fatiga severa	Grave	Observación rápida generada en bulk	2023-11-25
703	702	983	Fiebre alta	Leve	Observación rápida generada en bulk	2023-09-25
704	703	507	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2022-04-09
705	704	382	Fatiga severa	Leve	Observación rápida generada en bulk	2021-01-14
706	705	18	Resfriado común	Crítico	Observación rápida generada en bulk	2020-05-10
707	706	663	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2024-01-07
708	707	670	Estado confusional	Grave	Observación rápida generada en bulk	2023-05-10
709	708	819	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2023-12-26
710	709	665	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2023-08-03
711	710	265	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2022-08-31
712	711	851	Estado confusional	Moderado	Observación rápida generada en bulk	2022-02-19
713	712	401	Resfriado común	Leve	Observación rápida generada en bulk	2020-06-16
714	713	657	Resfriado común	Grave	Observación rápida generada en bulk	2023-02-07
715	714	327	Congelación parcial	Leve	Observación rápida generada en bulk	2023-06-21
716	715	553	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2021-11-06
717	716	236	Congelación parcial	Crítico	Observación rápida generada en bulk	2022-03-17
718	717	76	Congelación parcial	Moderado	Observación rápida generada en bulk	2024-02-08
719	718	76	Cortes por combate	Crítico	Observación rápida generada en bulk	2023-08-12
720	719	539	Resfriado común	Grave	Observación rápida generada en bulk	2022-04-20
721	720	159	Alergia cutánea	Moderado	Observación rápida generada en bulk	2023-12-05
722	721	59	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2021-05-25
723	722	222	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2023-11-28
724	723	762	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2021-08-31
725	724	346	Herida profunda	Crítico	Observación rápida generada en bulk	2020-09-27
726	725	869	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2023-09-27
727	726	510	Cortes por combate	Moderado	Observación rápida generada en bulk	2022-07-13
728	727	443	Fiebre alta	Moderado	Observación rápida generada en bulk	2020-11-13
729	728	706	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2022-11-25
730	729	800	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2022-09-05
731	730	170	Resfriado común	Grave	Observación rápida generada en bulk	2021-10-31
732	731	174	Congelación parcial	Leve	Observación rápida generada en bulk	2023-11-26
733	732	749	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2022-03-23
734	733	192	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2023-05-16
735	734	44	Alergia cutánea	Crítico	Observación rápida generada en bulk	2022-07-13
736	735	702	Resfriado común	Moderado	Observación rápida generada en bulk	2020-12-13
737	736	489	Fiebre alta	Moderado	Observación rápida generada en bulk	2023-11-22
738	737	423	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2022-03-04
739	738	113	Luxación articular	Moderado	Observación rápida generada en bulk	2021-07-26
740	739	75	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2020-06-06
741	740	746	Estrés post-evolutivo	Leve	Observación rápida generada en bulk	2023-05-23
742	741	500	Alergia cutánea	Moderado	Observación rápida generada en bulk	2021-08-15
743	742	669	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2021-06-03
744	743	512	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2022-06-07
745	744	213	Alergia cutánea	Leve	Observación rápida generada en bulk	2021-10-07
746	745	396	Traumatismo craneal	Grave	Observación rápida generada en bulk	2021-01-30
747	746	352	Alergia cutánea	Grave	Observación rápida generada en bulk	2021-08-01
748	747	351	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2023-02-11
749	748	51	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2020-06-15
750	749	722	Estado confusional	Grave	Observación rápida generada en bulk	2021-06-27
751	750	748	Fatiga severa	Leve	Observación rápida generada en bulk	2020-05-24
752	751	363	Alergia cutánea	Grave	Observación rápida generada en bulk	2023-11-08
753	752	480	Congelación parcial	Leve	Observación rápida generada en bulk	2020-04-20
754	753	19	Fatiga severa	Grave	Observación rápida generada en bulk	2020-11-29
755	754	331	Fiebre alta	Moderado	Observación rápida generada en bulk	2021-04-09
756	755	121	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2023-11-28
757	756	863	Cortes por combate	Leve	Observación rápida generada en bulk	2023-05-22
758	757	143	Fiebre alta	Crítico	Observación rápida generada en bulk	2020-12-22
759	758	561	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2021-07-31
760	759	244	Cortes por combate	Grave	Observación rápida generada en bulk	2021-05-31
761	760	905	Alergia cutánea	Grave	Observación rápida generada en bulk	2022-07-14
762	761	701	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2021-06-02
763	762	900	Alergia cutánea	Leve	Observación rápida generada en bulk	2020-05-28
764	763	489	Fiebre alta	Grave	Observación rápida generada en bulk	2022-04-21
765	764	539	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2023-06-02
766	765	187	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2022-05-07
767	766	21	Alergia cutánea	Leve	Observación rápida generada en bulk	2020-10-25
768	767	584	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2021-02-27
769	768	725	Cortes por combate	Moderado	Observación rápida generada en bulk	2021-04-05
770	769	566	Estado confusional	Grave	Observación rápida generada en bulk	2021-09-27
771	770	454	Congelación parcial	Leve	Observación rápida generada en bulk	2021-03-22
772	771	775	Luxación articular	Leve	Observación rápida generada en bulk	2021-10-15
773	772	525	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2022-01-10
774	773	39	Resfriado común	Grave	Observación rápida generada en bulk	2023-05-12
775	774	552	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2021-06-18
776	775	895	Parálisis eléctrica	Moderado	Observación rápida generada en bulk	2021-03-04
777	776	34	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2022-05-02
778	777	977	Resfriado común	Grave	Observación rápida generada en bulk	2022-12-30
779	778	253	Luxación articular	Leve	Observación rápida generada en bulk	2020-07-08
780	779	986	Parálisis eléctrica	Grave	Observación rápida generada en bulk	2023-09-14
781	780	57	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2022-01-16
782	781	567	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2022-07-25
783	782	286	Herida profunda	Leve	Observación rápida generada en bulk	2020-09-20
784	783	357	Parálisis eléctrica	Grave	Observación rápida generada en bulk	2023-11-23
785	784	189	Luxación articular	Grave	Observación rápida generada en bulk	2023-11-24
786	785	673	Estado confusional	Leve	Observación rápida generada en bulk	2022-03-22
787	786	307	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2021-01-11
788	787	828	Fatiga severa	Grave	Observación rápida generada en bulk	2023-11-11
789	788	44	Alergia cutánea	Moderado	Observación rápida generada en bulk	2021-11-19
790	789	826	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2020-12-02
791	790	851	Fatiga severa	Moderado	Observación rápida generada en bulk	2024-01-30
792	791	771	Congelación parcial	Grave	Observación rápida generada en bulk	2020-04-30
793	792	613	Fatiga severa	Grave	Observación rápida generada en bulk	2022-08-06
794	793	395	Traumatismo craneal	Leve	Observación rápida generada en bulk	2022-06-09
795	794	865	Resfriado común	Grave	Observación rápida generada en bulk	2021-10-27
796	795	617	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2023-06-28
797	796	27	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2023-09-25
798	797	438	Luxación articular	Moderado	Observación rápida generada en bulk	2023-11-29
799	798	541	Cortes por combate	Grave	Observación rápida generada en bulk	2021-07-15
800	799	617	Cortes por combate	Leve	Observación rápida generada en bulk	2023-06-01
801	800	828	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2020-04-01
802	801	585	Alergia cutánea	Leve	Observación rápida generada en bulk	2021-05-02
803	802	561	Luxación articular	Crítico	Observación rápida generada en bulk	2020-08-30
804	803	91	Luxación articular	Grave	Observación rápida generada en bulk	2021-07-06
805	804	107	Cortes por combate	Moderado	Observación rápida generada en bulk	2020-05-11
806	805	273	Estado confusional	Crítico	Observación rápida generada en bulk	2023-10-28
807	806	472	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2022-06-01
808	807	796	Congelación parcial	Moderado	Observación rápida generada en bulk	2023-05-24
809	808	996	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2021-07-20
810	809	905	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2023-02-21
811	810	118	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2023-08-13
812	811	964	Luxación articular	Moderado	Observación rápida generada en bulk	2022-08-08
813	812	721	Congelación parcial	Leve	Observación rápida generada en bulk	2020-04-13
814	813	362	Estado confusional	Grave	Observación rápida generada en bulk	2022-07-01
815	814	172	Fatiga severa	Moderado	Observación rápida generada en bulk	2024-02-08
816	815	262	Alergia cutánea	Crítico	Observación rápida generada en bulk	2021-05-02
817	816	322	Estado confusional	Moderado	Observación rápida generada en bulk	2023-07-06
818	817	7	Congelación parcial	Leve	Observación rápida generada en bulk	2023-07-19
819	818	367	Cortes por combate	Leve	Observación rápida generada en bulk	2022-05-28
820	819	826	Herida profunda	Moderado	Observación rápida generada en bulk	2022-11-28
821	820	117	Fatiga severa	Leve	Observación rápida generada en bulk	2022-12-14
822	821	791	Herida profunda	Leve	Observación rápida generada en bulk	2021-09-21
823	822	460	Alergia cutánea	Moderado	Observación rápida generada en bulk	2023-03-02
824	823	999	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2021-07-08
825	824	125	Fatiga severa	Crítico	Observación rápida generada en bulk	2023-12-09
826	825	194	Fiebre alta	Crítico	Observación rápida generada en bulk	2022-07-08
827	826	897	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2021-06-21
828	827	511	Cortes por combate	Leve	Observación rápida generada en bulk	2023-12-18
829	828	995	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2022-07-01
830	829	671	Luxación articular	Leve	Observación rápida generada en bulk	2021-07-28
831	830	13	Fatiga severa	Leve	Observación rápida generada en bulk	2020-10-18
832	831	287	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2020-04-11
833	832	388	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2022-06-16
834	833	505	Luxación articular	Crítico	Observación rápida generada en bulk	2021-10-31
835	834	303	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2020-10-15
836	835	894	Cortes por combate	Moderado	Observación rápida generada en bulk	2022-07-20
837	836	686	Traumatismo craneal	Grave	Observación rápida generada en bulk	2020-06-22
838	837	727	Cortes por combate	Leve	Observación rápida generada en bulk	2023-12-20
839	838	491	Congelación parcial	Leve	Observación rápida generada en bulk	2022-10-21
840	839	886	Fiebre alta	Grave	Observación rápida generada en bulk	2020-08-25
841	840	756	Fiebre alta	Grave	Observación rápida generada en bulk	2023-09-29
842	841	234	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2022-03-23
843	842	449	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2023-09-26
844	843	843	Herida profunda	Grave	Observación rápida generada en bulk	2020-04-03
845	844	350	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2020-09-26
846	845	12	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2020-12-10
847	846	468	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2020-02-16
848	847	221	Cortes por combate	Grave	Observación rápida generada en bulk	2021-05-09
849	848	456	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2022-03-10
850	849	347	Congelación parcial	Crítico	Observación rápida generada en bulk	2022-01-06
851	850	228	Traumatismo craneal	Leve	Observación rápida generada en bulk	2022-01-16
852	851	671	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2022-05-19
853	852	400	Quemadura de segundo grado	Moderado	Observación rápida generada en bulk	2020-05-31
854	853	571	Fatiga severa	Moderado	Observación rápida generada en bulk	2020-04-11
855	854	933	Fiebre alta	Crítico	Observación rápida generada en bulk	2022-05-09
856	855	735	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2020-02-28
857	856	953	Congelación parcial	Leve	Observación rápida generada en bulk	2021-04-06
858	857	640	Fiebre alta	Crítico	Observación rápida generada en bulk	2020-01-09
859	858	328	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2023-11-13
860	859	664	Parálisis eléctrica	Grave	Observación rápida generada en bulk	2020-10-22
861	860	961	Quemadura de segundo grado	Moderado	Observación rápida generada en bulk	2023-08-15
862	861	219	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2022-05-01
863	862	820	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2022-12-18
864	863	464	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2022-09-18
865	864	321	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2021-08-12
866	865	98	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2022-03-06
867	866	355	Estado confusional	Leve	Observación rápida generada en bulk	2020-03-17
868	867	933	Herida profunda	Grave	Observación rápida generada en bulk	2022-10-25
869	868	106	Traumatismo craneal	Leve	Observación rápida generada en bulk	2020-08-04
870	869	277	Alergia cutánea	Moderado	Observación rápida generada en bulk	2022-12-11
871	870	919	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2022-07-30
872	871	573	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2022-11-14
873	872	108	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2021-07-02
874	873	297	Resfriado común	Crítico	Observación rápida generada en bulk	2023-12-15
875	874	219	Fatiga severa	Grave	Observación rápida generada en bulk	2022-07-14
876	875	548	Alergia cutánea	Moderado	Observación rápida generada en bulk	2020-02-01
877	876	738	Quemadura de segundo grado	Crítico	Observación rápida generada en bulk	2021-07-22
878	877	340	Alergia cutánea	Crítico	Observación rápida generada en bulk	2022-04-04
879	878	926	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2021-04-21
880	879	538	Resfriado común	Leve	Observación rápida generada en bulk	2020-06-05
881	880	184	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2020-12-05
882	881	764	Quemadura de segundo grado	Moderado	Observación rápida generada en bulk	2021-10-31
883	882	419	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2022-02-26
884	883	821	Luxación articular	Moderado	Observación rápida generada en bulk	2022-09-29
885	884	332	Estado confusional	Leve	Observación rápida generada en bulk	2021-07-03
886	885	858	Fatiga severa	Grave	Observación rápida generada en bulk	2020-02-27
887	886	624	Resfriado común	Crítico	Observación rápida generada en bulk	2022-06-09
888	887	238	Resfriado común	Moderado	Observación rápida generada en bulk	2020-02-23
889	888	542	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2023-01-28
890	889	67	Estado confusional	Crítico	Observación rápida generada en bulk	2023-12-20
891	890	115	Fiebre alta	Grave	Observación rápida generada en bulk	2020-11-14
892	891	130	Envenenamiento agudo	Crítico	Observación rápida generada en bulk	2020-05-19
893	892	563	Quemadura de segundo grado	Moderado	Observación rápida generada en bulk	2020-02-19
894	893	173	Luxación articular	Crítico	Observación rápida generada en bulk	2023-12-17
895	894	719	Herida profunda	Moderado	Observación rápida generada en bulk	2020-10-18
896	895	82	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2021-09-08
897	896	118	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2023-11-04
898	897	567	Herida profunda	Moderado	Observación rápida generada en bulk	2022-09-04
899	898	606	Fiebre alta	Leve	Observación rápida generada en bulk	2020-07-27
900	899	709	Luxación articular	Leve	Observación rápida generada en bulk	2020-05-10
901	900	94	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2024-02-04
902	901	427	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2020-07-11
903	902	116	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2023-10-23
904	903	120	Fiebre alta	Grave	Observación rápida generada en bulk	2020-12-02
905	904	454	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2024-01-20
906	905	865	Herida profunda	Grave	Observación rápida generada en bulk	2022-07-03
907	906	814	Estado confusional	Crítico	Observación rápida generada en bulk	2020-09-26
908	907	121	Cortes por combate	Moderado	Observación rápida generada en bulk	2020-02-28
909	908	776	Fatiga severa	Grave	Observación rápida generada en bulk	2022-11-07
910	909	717	Fiebre alta	Moderado	Observación rápida generada en bulk	2021-11-20
911	910	939	Congelación parcial	Moderado	Observación rápida generada en bulk	2022-02-14
912	911	343	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2023-03-09
913	912	797	Fatiga severa	Crítico	Observación rápida generada en bulk	2020-02-14
914	913	427	Cortes por combate	Grave	Observación rápida generada en bulk	2023-06-21
915	914	308	Fatiga severa	Grave	Observación rápida generada en bulk	2023-05-19
916	915	385	Congelación parcial	Crítico	Observación rápida generada en bulk	2023-03-10
917	916	251	Estado confusional	Crítico	Observación rápida generada en bulk	2023-12-23
918	917	469	Fatiga severa	Grave	Observación rápida generada en bulk	2021-01-14
919	918	824	Cortes por combate	Moderado	Observación rápida generada en bulk	2021-12-30
920	919	978	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2022-08-16
921	920	764	Congelación parcial	Moderado	Observación rápida generada en bulk	2020-05-16
922	921	962	Fiebre alta	Moderado	Observación rápida generada en bulk	2023-12-19
923	922	767	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2021-11-12
924	923	378	Herida profunda	Moderado	Observación rápida generada en bulk	2020-04-11
925	924	415	Luxación articular	Crítico	Observación rápida generada en bulk	2022-11-05
926	925	961	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2021-02-10
927	926	761	Resfriado común	Crítico	Observación rápida generada en bulk	2021-12-11
928	927	49	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2022-07-05
929	928	895	Resfriado común	Moderado	Observación rápida generada en bulk	2021-07-26
930	929	735	Resfriado común	Grave	Observación rápida generada en bulk	2022-05-08
931	930	132	Traumatismo craneal	Grave	Observación rápida generada en bulk	2021-03-23
932	931	32	Fiebre alta	Crítico	Observación rápida generada en bulk	2023-09-24
933	932	621	Alergia cutánea	Moderado	Observación rápida generada en bulk	2020-10-21
934	933	134	Fiebre alta	Leve	Observación rápida generada en bulk	2021-01-21
935	934	134	Traumatismo craneal	Grave	Observación rápida generada en bulk	2023-09-11
936	935	816	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2022-01-06
937	936	928	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2022-02-10
938	937	427	Estado confusional	Moderado	Observación rápida generada en bulk	2021-09-05
939	938	252	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2023-02-17
940	939	477	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2022-04-03
941	940	630	Fatiga severa	Moderado	Observación rápida generada en bulk	2020-03-25
942	941	671	Estado confusional	Grave	Observación rápida generada en bulk	2020-01-13
943	942	102	Luxación articular	Crítico	Observación rápida generada en bulk	2023-10-29
944	943	282	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2023-02-17
945	944	13	Traumatismo craneal	Crítico	Observación rápida generada en bulk	2022-03-19
946	945	963	Fatiga severa	Moderado	Observación rápida generada en bulk	2023-01-30
947	946	306	Estado confusional	Moderado	Observación rápida generada en bulk	2020-01-23
948	947	193	Traumatismo craneal	Grave	Observación rápida generada en bulk	2021-05-27
949	948	412	Intoxicación por veneno	Moderado	Observación rápida generada en bulk	2022-03-25
950	949	591	Fatiga severa	Moderado	Observación rápida generada en bulk	2023-04-13
951	950	773	Herida profunda	Crítico	Observación rápida generada en bulk	2023-08-24
952	951	711	Quemadura de segundo grado	Moderado	Observación rápida generada en bulk	2021-02-14
953	952	935	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2020-02-14
954	953	792	Traumatismo craneal	Moderado	Observación rápida generada en bulk	2022-03-26
955	954	760	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2022-08-04
956	955	790	Parálisis eléctrica	Moderado	Observación rápida generada en bulk	2024-01-10
957	956	182	Envenenamiento agudo	Leve	Observación rápida generada en bulk	2021-06-29
958	957	761	Alergia cutánea	Crítico	Observación rápida generada en bulk	2020-05-26
959	958	211	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2021-02-06
960	959	376	Alergia cutánea	Grave	Observación rápida generada en bulk	2021-12-29
961	960	787	Luxación articular	Crítico	Observación rápida generada en bulk	2022-06-03
962	961	707	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2022-03-08
963	962	340	Resfriado común	Moderado	Observación rápida generada en bulk	2021-07-21
964	963	231	Fatiga severa	Crítico	Observación rápida generada en bulk	2022-02-27
965	964	643	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2021-01-22
966	965	883	Congelación parcial	Moderado	Observación rápida generada en bulk	2020-09-18
967	966	703	Cortes por combate	Leve	Observación rápida generada en bulk	2023-12-21
968	967	631	Herida profunda	Leve	Observación rápida generada en bulk	2021-05-16
969	968	982	Fatiga severa	Grave	Observación rápida generada en bulk	2023-11-15
970	969	61	Fiebre alta	Moderado	Observación rápida generada en bulk	2023-03-28
971	970	855	Resfriado común	Grave	Observación rápida generada en bulk	2021-11-20
972	971	171	Fiebre alta	Leve	Observación rápida generada en bulk	2022-02-05
973	972	87	Alergia cutánea	Crítico	Observación rápida generada en bulk	2023-06-24
974	973	663	Fatiga severa	Moderado	Observación rápida generada en bulk	2023-01-18
975	974	498	Cortes por combate	Grave	Observación rápida generada en bulk	2023-12-31
976	975	726	Cortes por combate	Grave	Observación rápida generada en bulk	2022-08-29
977	976	544	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2020-08-12
978	977	997	Parálisis eléctrica	Leve	Observación rápida generada en bulk	2023-02-17
979	978	901	Envenenamiento agudo	Grave	Observación rápida generada en bulk	2022-06-05
980	979	583	Alergia cutánea	Grave	Observación rápida generada en bulk	2020-09-28
981	980	333	Herida profunda	Moderado	Observación rápida generada en bulk	2020-12-24
982	981	395	Alergia cutánea	Leve	Observación rápida generada en bulk	2023-01-21
983	982	464	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2023-02-07
984	983	705	Resfriado común	Moderado	Observación rápida generada en bulk	2020-03-26
985	984	311	Luxación articular	Leve	Observación rápida generada en bulk	2020-11-08
986	985	700	Congelación parcial	Crítico	Observación rápida generada en bulk	2023-05-19
987	986	44	Cortes por combate	Crítico	Observación rápida generada en bulk	2023-09-03
988	987	923	Envenenamiento agudo	Moderado	Observación rápida generada en bulk	2023-07-31
989	988	614	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2020-08-07
990	989	803	Herida profunda	Grave	Observación rápida generada en bulk	2020-07-04
991	990	731	Estrés post-evolutivo	Crítico	Observación rápida generada en bulk	2021-12-01
992	991	97	Intoxicación por veneno	Crítico	Observación rápida generada en bulk	2022-03-26
993	992	299	Herida profunda	Grave	Observación rápida generada en bulk	2023-04-04
994	993	665	Congelación parcial	Leve	Observación rápida generada en bulk	2023-11-18
995	994	904	Herida profunda	Crítico	Observación rápida generada en bulk	2023-07-01
996	995	271	Resfriado común	Grave	Observación rápida generada en bulk	2022-03-05
997	996	793	Cortes por combate	Grave	Observación rápida generada en bulk	2023-05-29
998	997	106	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2023-11-13
999	998	195	Cortes por combate	Moderado	Observación rápida generada en bulk	2021-09-04
1000	999	263	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2022-07-22
1001	1000	739	Herida profunda	Leve	Observación rápida generada en bulk	2023-07-29
1002	1001	190	Herida profunda	Crítico	Observación rápida generada en bulk	2021-11-29
1003	1002	695	Parálisis eléctrica	Crítico	Observación rápida generada en bulk	2022-12-05
1004	1003	987	Alergia cutánea	Grave	Observación rápida generada en bulk	2021-05-15
1005	1004	210	Herida profunda	Leve	Observación rápida generada en bulk	2020-03-24
1006	1005	681	Resfriado común	Grave	Observación rápida generada en bulk	2020-06-13
1007	1006	500	Cortes por combate	Crítico	Observación rápida generada en bulk	2022-07-31
1008	1007	788	Intoxicación por veneno	Leve	Observación rápida generada en bulk	2023-03-09
1009	1008	125	Estrés post-evolutivo	Grave	Observación rápida generada en bulk	2020-01-15
1010	1009	921	Fiebre alta	Moderado	Observación rápida generada en bulk	2023-10-21
1011	1010	677	Cortes por combate	Moderado	Observación rápida generada en bulk	2020-10-13
1012	1011	24	Estrés post-evolutivo	Moderado	Observación rápida generada en bulk	2022-03-17
1013	1012	603	Resfriado común	Crítico	Observación rápida generada en bulk	2024-01-10
1014	1013	163	Resfriado común	Leve	Observación rápida generada en bulk	2023-06-12
1015	1014	369	Resfriado común	Leve	Observación rápida generada en bulk	2021-09-22
1016	1015	925	Quemadura de segundo grado	Grave	Observación rápida generada en bulk	2023-09-07
1017	1016	96	Congelación parcial	Moderado	Observación rápida generada en bulk	2023-06-25
1018	1017	734	Intoxicación por veneno	Grave	Observación rápida generada en bulk	2023-11-13
1019	1018	473	Estado confusional	Moderado	Observación rápida generada en bulk	2023-11-02
1020	1019	820	Quemadura de segundo grado	Leve	Observación rápida generada en bulk	2021-03-20
1021	1020	304	Herida profunda	Grave	Observación rápida generada en bulk	2023-05-21
\.


--
-- Data for Name: entrenador; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.entrenador (id_entrenador, nombre, apellido, fecha_nacimiento, region_origen, num_medallas, nivel_entrenador, telefono, email) FROM stdin;
1	Ash	Ketchum	2001-05-22	Pueblo Paleta	8	47	555-1001	ash@pokemon.com
2	Misty	Cerulean	2001-11-03	Ciudad Celeste	3	38	555-1002	misty@pokemon.com
3	Brock	Pewter	2000-09-15	Ciudad Plateada	4	42	555-1003	brock@pokemon.com
4	Gary	Oak	2001-05-22	Pueblo Paleta	8	50	555-1004	gary@pokemon.com
5	May	Birch	2003-01-30	Pueblo Raíz	5	35	555-1005	may@pokemon.com
6	Dawn	Berlitz	2003-07-04	Villa Aurora	0	30	555-1006	dawn@pokemon.com
7	Iris	Opelucid	2002-04-17	Ciudad Opelúcid	2	33	555-1007	iris@pokemon.com
8	Clemont	Lumiose	2002-12-01	Ciudad Luminalia	3	36	555-1008	clemont@pokemon.com
9	Serena	Vaniville	2003-03-20	Pueblo Malva	0	28	555-1009	serena@pokemon.com
10	Lillie	Aether	2003-06-09	Isla Melemele	0	25	555-1010	lillie@pokemon.com
11	Kiawe	Akala	2002-08-18	Isla Akala	1	34	555-1011	kiawe@pokemon.com
12	Lana	Seafolk	2002-09-24	Isla Melemele	0	27	555-1012	lana@pokemon.com
13	Sophocles	Hokulani	2002-11-11	Isla Ula-Ula	0	29	555-1013	sophocles@pokemon.com
14	Mallow	Lush	2002-12-25	Isla Akala	0	26	555-1014	mallow@pokemon.com
15	Red	Pallet	2000-01-08	Pueblo Paleta	8	99	555-1015	red@pokemon.com
16	Entrenador_1	Apellido_1	2002-07-13	Hoenn	1	32	500000001	entrenador1@pokemon.com
17	Entrenador_2	Apellido_2	1991-08-23	Sinnoh	1	98	500000002	entrenador2@pokemon.com
18	Entrenador_3	Apellido_3	2004-10-25	Unova	7	6	500000003	entrenador3@pokemon.com
19	Entrenador_4	Apellido_4	1998-10-12	Sinnoh	4	38	500000004	entrenador4@pokemon.com
20	Entrenador_5	Apellido_5	1993-06-04	Kalos	1	56	500000005	entrenador5@pokemon.com
21	Entrenador_6	Apellido_6	1996-02-11	Hoenn	1	97	500000006	entrenador6@pokemon.com
22	Entrenador_7	Apellido_7	1987-02-06	Alola	4	62	500000007	entrenador7@pokemon.com
23	Entrenador_8	Apellido_8	1990-04-06	Galar	2	45	500000008	entrenador8@pokemon.com
24	Entrenador_9	Apellido_9	1986-01-10	Kalos	8	7	500000009	entrenador9@pokemon.com
25	Entrenador_10	Apellido_10	1987-03-23	Alola	0	7	500000010	entrenador10@pokemon.com
26	Entrenador_11	Apellido_11	2001-12-18	Unova	3	17	500000011	entrenador11@pokemon.com
27	Entrenador_12	Apellido_12	1991-08-27	Kalos	3	33	500000012	entrenador12@pokemon.com
28	Entrenador_13	Apellido_13	2001-06-06	Kalos	0	83	500000013	entrenador13@pokemon.com
29	Entrenador_14	Apellido_14	2004-02-17	Kanto	3	52	500000014	entrenador14@pokemon.com
30	Entrenador_15	Apellido_15	2000-10-03	Unova	3	1	500000015	entrenador15@pokemon.com
31	Entrenador_16	Apellido_16	1988-02-29	Sinnoh	2	35	500000016	entrenador16@pokemon.com
32	Entrenador_17	Apellido_17	1986-03-03	Hoenn	8	87	500000017	entrenador17@pokemon.com
33	Entrenador_18	Apellido_18	1998-12-18	Johto	4	61	500000018	entrenador18@pokemon.com
34	Entrenador_19	Apellido_19	1993-07-13	Kalos	1	56	500000019	entrenador19@pokemon.com
35	Entrenador_20	Apellido_20	1986-02-12	Johto	1	30	500000020	entrenador20@pokemon.com
36	Entrenador_21	Apellido_21	1985-01-28	Unova	1	14	500000021	entrenador21@pokemon.com
37	Entrenador_22	Apellido_22	2004-12-11	Sinnoh	8	53	500000022	entrenador22@pokemon.com
38	Entrenador_23	Apellido_23	2000-08-10	Kanto	0	91	500000023	entrenador23@pokemon.com
39	Entrenador_24	Apellido_24	1991-09-21	Sinnoh	7	17	500000024	entrenador24@pokemon.com
40	Entrenador_25	Apellido_25	2004-03-05	Galar	8	97	500000025	entrenador25@pokemon.com
41	Entrenador_26	Apellido_26	1989-06-26	Galar	8	40	500000026	entrenador26@pokemon.com
42	Entrenador_27	Apellido_27	2002-12-09	Kanto	2	61	500000027	entrenador27@pokemon.com
43	Entrenador_28	Apellido_28	1998-06-15	Unova	5	17	500000028	entrenador28@pokemon.com
44	Entrenador_29	Apellido_29	1991-10-20	Alola	6	73	500000029	entrenador29@pokemon.com
45	Entrenador_30	Apellido_30	1985-03-21	Galar	7	81	500000030	entrenador30@pokemon.com
46	Entrenador_31	Apellido_31	1991-03-10	Alola	7	10	500000031	entrenador31@pokemon.com
47	Entrenador_32	Apellido_32	1996-08-27	Alola	8	87	500000032	entrenador32@pokemon.com
48	Entrenador_33	Apellido_33	1998-07-30	Hoenn	3	96	500000033	entrenador33@pokemon.com
49	Entrenador_34	Apellido_34	1997-02-23	Johto	4	32	500000034	entrenador34@pokemon.com
50	Entrenador_35	Apellido_35	1988-03-04	Unova	2	38	500000035	entrenador35@pokemon.com
51	Entrenador_36	Apellido_36	1996-08-10	Sinnoh	1	73	500000036	entrenador36@pokemon.com
52	Entrenador_37	Apellido_37	1996-08-06	Johto	6	57	500000037	entrenador37@pokemon.com
53	Entrenador_38	Apellido_38	2003-09-28	Unova	6	69	500000038	entrenador38@pokemon.com
54	Entrenador_39	Apellido_39	2002-02-18	Galar	4	39	500000039	entrenador39@pokemon.com
55	Entrenador_40	Apellido_40	1986-11-17	Kanto	6	41	500000040	entrenador40@pokemon.com
56	Entrenador_41	Apellido_41	2004-06-04	Galar	5	7	500000041	entrenador41@pokemon.com
57	Entrenador_42	Apellido_42	2001-05-21	Unova	7	22	500000042	entrenador42@pokemon.com
58	Entrenador_43	Apellido_43	2002-03-08	Johto	3	71	500000043	entrenador43@pokemon.com
59	Entrenador_44	Apellido_44	1985-09-04	Sinnoh	4	49	500000044	entrenador44@pokemon.com
60	Entrenador_45	Apellido_45	1985-01-31	Kanto	6	26	500000045	entrenador45@pokemon.com
61	Entrenador_46	Apellido_46	2000-02-29	Hoenn	8	61	500000046	entrenador46@pokemon.com
62	Entrenador_47	Apellido_47	2003-01-10	Alola	2	76	500000047	entrenador47@pokemon.com
63	Entrenador_48	Apellido_48	2001-10-11	Galar	6	9	500000048	entrenador48@pokemon.com
64	Entrenador_49	Apellido_49	1991-05-12	Unova	7	73	500000049	entrenador49@pokemon.com
65	Entrenador_50	Apellido_50	2004-06-14	Johto	8	90	500000050	entrenador50@pokemon.com
66	Entrenador_51	Apellido_51	1995-11-27	Sinnoh	4	33	500000051	entrenador51@pokemon.com
67	Entrenador_52	Apellido_52	1988-06-16	Galar	2	41	500000052	entrenador52@pokemon.com
68	Entrenador_53	Apellido_53	1995-07-30	Kalos	2	96	500000053	entrenador53@pokemon.com
69	Entrenador_54	Apellido_54	1991-05-29	Galar	2	31	500000054	entrenador54@pokemon.com
70	Entrenador_55	Apellido_55	1985-11-28	Sinnoh	0	69	500000055	entrenador55@pokemon.com
71	Entrenador_56	Apellido_56	1995-10-14	Alola	2	88	500000056	entrenador56@pokemon.com
72	Entrenador_57	Apellido_57	1990-05-27	Alola	6	23	500000057	entrenador57@pokemon.com
73	Entrenador_58	Apellido_58	2004-05-09	Galar	3	17	500000058	entrenador58@pokemon.com
74	Entrenador_59	Apellido_59	1997-04-20	Alola	6	55	500000059	entrenador59@pokemon.com
75	Entrenador_60	Apellido_60	2000-07-09	Sinnoh	7	13	500000060	entrenador60@pokemon.com
76	Entrenador_61	Apellido_61	1995-01-14	Hoenn	1	40	500000061	entrenador61@pokemon.com
77	Entrenador_62	Apellido_62	1985-03-14	Hoenn	5	76	500000062	entrenador62@pokemon.com
78	Entrenador_63	Apellido_63	2002-06-22	Galar	8	89	500000063	entrenador63@pokemon.com
79	Entrenador_64	Apellido_64	1985-12-13	Johto	0	63	500000064	entrenador64@pokemon.com
80	Entrenador_65	Apellido_65	1993-07-09	Hoenn	0	52	500000065	entrenador65@pokemon.com
81	Entrenador_66	Apellido_66	1995-08-02	Alola	3	66	500000066	entrenador66@pokemon.com
82	Entrenador_67	Apellido_67	1994-11-13	Kalos	1	35	500000067	entrenador67@pokemon.com
83	Entrenador_68	Apellido_68	1995-10-19	Johto	5	87	500000068	entrenador68@pokemon.com
84	Entrenador_69	Apellido_69	1996-03-02	Alola	2	84	500000069	entrenador69@pokemon.com
85	Entrenador_70	Apellido_70	1994-11-26	Kalos	8	41	500000070	entrenador70@pokemon.com
86	Entrenador_71	Apellido_71	1985-11-07	Alola	0	6	500000071	entrenador71@pokemon.com
87	Entrenador_72	Apellido_72	1997-02-13	Sinnoh	5	86	500000072	entrenador72@pokemon.com
88	Entrenador_73	Apellido_73	1993-04-30	Unova	6	21	500000073	entrenador73@pokemon.com
89	Entrenador_74	Apellido_74	1992-09-26	Kanto	1	64	500000074	entrenador74@pokemon.com
90	Entrenador_75	Apellido_75	1998-04-26	Unova	8	84	500000075	entrenador75@pokemon.com
91	Entrenador_76	Apellido_76	2004-05-20	Galar	8	43	500000076	entrenador76@pokemon.com
92	Entrenador_77	Apellido_77	1988-08-05	Johto	1	76	500000077	entrenador77@pokemon.com
93	Entrenador_78	Apellido_78	2004-06-27	Sinnoh	1	86	500000078	entrenador78@pokemon.com
94	Entrenador_79	Apellido_79	1996-01-24	Kalos	6	16	500000079	entrenador79@pokemon.com
95	Entrenador_80	Apellido_80	1986-12-18	Kalos	6	45	500000080	entrenador80@pokemon.com
96	Entrenador_81	Apellido_81	1986-01-14	Sinnoh	0	86	500000081	entrenador81@pokemon.com
97	Entrenador_82	Apellido_82	1995-12-30	Alola	1	18	500000082	entrenador82@pokemon.com
98	Entrenador_83	Apellido_83	1996-08-04	Sinnoh	5	73	500000083	entrenador83@pokemon.com
99	Entrenador_84	Apellido_84	1998-03-20	Kalos	3	71	500000084	entrenador84@pokemon.com
100	Entrenador_85	Apellido_85	1995-07-07	Galar	2	9	500000085	entrenador85@pokemon.com
101	Entrenador_86	Apellido_86	1986-06-20	Kalos	4	68	500000086	entrenador86@pokemon.com
102	Entrenador_87	Apellido_87	1991-12-20	Sinnoh	0	39	500000087	entrenador87@pokemon.com
103	Entrenador_88	Apellido_88	2000-01-15	Unova	8	87	500000088	entrenador88@pokemon.com
104	Entrenador_89	Apellido_89	1988-08-22	Unova	7	71	500000089	entrenador89@pokemon.com
105	Entrenador_90	Apellido_90	1996-07-21	Kalos	4	36	500000090	entrenador90@pokemon.com
106	Entrenador_91	Apellido_91	1985-02-18	Kanto	3	58	500000091	entrenador91@pokemon.com
107	Entrenador_92	Apellido_92	1995-07-29	Johto	8	93	500000092	entrenador92@pokemon.com
108	Entrenador_93	Apellido_93	1993-01-27	Kalos	5	5	500000093	entrenador93@pokemon.com
109	Entrenador_94	Apellido_94	1999-02-12	Kanto	0	41	500000094	entrenador94@pokemon.com
110	Entrenador_95	Apellido_95	1996-08-08	Alola	4	64	500000095	entrenador95@pokemon.com
111	Entrenador_96	Apellido_96	1985-02-02	Sinnoh	0	92	500000096	entrenador96@pokemon.com
112	Entrenador_97	Apellido_97	2000-12-14	Kanto	8	99	500000097	entrenador97@pokemon.com
113	Entrenador_98	Apellido_98	2000-11-02	Alola	5	64	500000098	entrenador98@pokemon.com
114	Entrenador_99	Apellido_99	2000-11-23	Johto	0	41	500000099	entrenador99@pokemon.com
115	Entrenador_100	Apellido_100	1990-06-24	Unova	7	14	500000100	entrenador100@pokemon.com
116	Entrenador_101	Apellido_101	1985-09-19	Kalos	6	17	500000101	entrenador101@pokemon.com
117	Entrenador_102	Apellido_102	1999-01-31	Sinnoh	3	8	500000102	entrenador102@pokemon.com
118	Entrenador_103	Apellido_103	1988-11-15	Hoenn	3	38	500000103	entrenador103@pokemon.com
119	Entrenador_104	Apellido_104	1996-05-20	Galar	6	21	500000104	entrenador104@pokemon.com
120	Entrenador_105	Apellido_105	1991-10-07	Galar	2	41	500000105	entrenador105@pokemon.com
121	Entrenador_106	Apellido_106	1995-06-27	Alola	1	35	500000106	entrenador106@pokemon.com
122	Entrenador_107	Apellido_107	2004-05-15	Hoenn	5	9	500000107	entrenador107@pokemon.com
123	Entrenador_108	Apellido_108	1993-08-13	Hoenn	3	96	500000108	entrenador108@pokemon.com
124	Entrenador_109	Apellido_109	1994-09-09	Kanto	7	67	500000109	entrenador109@pokemon.com
125	Entrenador_110	Apellido_110	1997-06-03	Alola	3	98	500000110	entrenador110@pokemon.com
126	Entrenador_111	Apellido_111	1997-07-31	Galar	5	95	500000111	entrenador111@pokemon.com
127	Entrenador_112	Apellido_112	1989-04-21	Unova	1	37	500000112	entrenador112@pokemon.com
128	Entrenador_113	Apellido_113	1996-05-23	Unova	1	27	500000113	entrenador113@pokemon.com
129	Entrenador_114	Apellido_114	1989-03-30	Alola	5	11	500000114	entrenador114@pokemon.com
130	Entrenador_115	Apellido_115	1996-10-01	Sinnoh	8	20	500000115	entrenador115@pokemon.com
131	Entrenador_116	Apellido_116	1989-07-05	Kalos	7	72	500000116	entrenador116@pokemon.com
132	Entrenador_117	Apellido_117	1991-06-17	Kanto	5	66	500000117	entrenador117@pokemon.com
133	Entrenador_118	Apellido_118	2004-07-30	Kanto	7	12	500000118	entrenador118@pokemon.com
134	Entrenador_119	Apellido_119	1992-08-04	Sinnoh	6	90	500000119	entrenador119@pokemon.com
135	Entrenador_120	Apellido_120	1994-10-14	Hoenn	6	80	500000120	entrenador120@pokemon.com
136	Entrenador_121	Apellido_121	1993-05-28	Sinnoh	3	66	500000121	entrenador121@pokemon.com
137	Entrenador_122	Apellido_122	2002-01-26	Johto	3	60	500000122	entrenador122@pokemon.com
138	Entrenador_123	Apellido_123	2001-08-31	Kanto	5	27	500000123	entrenador123@pokemon.com
139	Entrenador_124	Apellido_124	1992-06-23	Kalos	1	39	500000124	entrenador124@pokemon.com
140	Entrenador_125	Apellido_125	1990-05-01	Johto	3	18	500000125	entrenador125@pokemon.com
141	Entrenador_126	Apellido_126	1993-10-18	Sinnoh	5	70	500000126	entrenador126@pokemon.com
142	Entrenador_127	Apellido_127	1991-05-06	Sinnoh	1	38	500000127	entrenador127@pokemon.com
143	Entrenador_128	Apellido_128	1986-01-31	Alola	0	73	500000128	entrenador128@pokemon.com
144	Entrenador_129	Apellido_129	1986-04-09	Alola	8	32	500000129	entrenador129@pokemon.com
145	Entrenador_130	Apellido_130	2000-09-05	Sinnoh	0	36	500000130	entrenador130@pokemon.com
146	Entrenador_131	Apellido_131	1990-02-24	Galar	3	58	500000131	entrenador131@pokemon.com
147	Entrenador_132	Apellido_132	1997-03-28	Sinnoh	7	99	500000132	entrenador132@pokemon.com
148	Entrenador_133	Apellido_133	1996-02-15	Sinnoh	1	66	500000133	entrenador133@pokemon.com
149	Entrenador_134	Apellido_134	2004-12-25	Hoenn	5	58	500000134	entrenador134@pokemon.com
150	Entrenador_135	Apellido_135	1999-02-07	Galar	2	32	500000135	entrenador135@pokemon.com
151	Entrenador_136	Apellido_136	2003-05-12	Johto	0	50	500000136	entrenador136@pokemon.com
152	Entrenador_137	Apellido_137	2002-12-23	Johto	6	72	500000137	entrenador137@pokemon.com
153	Entrenador_138	Apellido_138	1991-02-28	Kanto	7	74	500000138	entrenador138@pokemon.com
154	Entrenador_139	Apellido_139	1988-04-04	Alola	6	83	500000139	entrenador139@pokemon.com
155	Entrenador_140	Apellido_140	1990-10-01	Kanto	3	68	500000140	entrenador140@pokemon.com
156	Entrenador_141	Apellido_141	1997-01-04	Hoenn	1	15	500000141	entrenador141@pokemon.com
157	Entrenador_142	Apellido_142	1995-11-01	Unova	8	78	500000142	entrenador142@pokemon.com
158	Entrenador_143	Apellido_143	1985-10-15	Kanto	0	57	500000143	entrenador143@pokemon.com
159	Entrenador_144	Apellido_144	1988-08-02	Alola	8	43	500000144	entrenador144@pokemon.com
160	Entrenador_145	Apellido_145	1991-08-16	Sinnoh	2	19	500000145	entrenador145@pokemon.com
161	Entrenador_146	Apellido_146	2002-11-14	Hoenn	5	24	500000146	entrenador146@pokemon.com
162	Entrenador_147	Apellido_147	1998-04-12	Alola	8	66	500000147	entrenador147@pokemon.com
163	Entrenador_148	Apellido_148	1988-05-23	Hoenn	6	86	500000148	entrenador148@pokemon.com
164	Entrenador_149	Apellido_149	1985-05-14	Galar	7	87	500000149	entrenador149@pokemon.com
165	Entrenador_150	Apellido_150	1985-03-04	Unova	2	3	500000150	entrenador150@pokemon.com
166	Entrenador_151	Apellido_151	2004-01-13	Kanto	0	12	500000151	entrenador151@pokemon.com
167	Entrenador_152	Apellido_152	1987-07-07	Johto	4	76	500000152	entrenador152@pokemon.com
168	Entrenador_153	Apellido_153	2001-06-24	Hoenn	5	79	500000153	entrenador153@pokemon.com
169	Entrenador_154	Apellido_154	2000-09-16	Alola	3	83	500000154	entrenador154@pokemon.com
170	Entrenador_155	Apellido_155	2004-07-13	Kalos	6	23	500000155	entrenador155@pokemon.com
171	Entrenador_156	Apellido_156	1994-08-28	Sinnoh	4	69	500000156	entrenador156@pokemon.com
172	Entrenador_157	Apellido_157	1990-09-25	Unova	6	97	500000157	entrenador157@pokemon.com
173	Entrenador_158	Apellido_158	1988-03-13	Hoenn	4	69	500000158	entrenador158@pokemon.com
174	Entrenador_159	Apellido_159	1987-10-08	Kalos	3	87	500000159	entrenador159@pokemon.com
175	Entrenador_160	Apellido_160	1998-04-14	Hoenn	1	4	500000160	entrenador160@pokemon.com
176	Entrenador_161	Apellido_161	1986-05-22	Unova	7	64	500000161	entrenador161@pokemon.com
177	Entrenador_162	Apellido_162	2002-02-07	Kalos	8	91	500000162	entrenador162@pokemon.com
178	Entrenador_163	Apellido_163	1997-11-01	Kanto	2	6	500000163	entrenador163@pokemon.com
179	Entrenador_164	Apellido_164	2000-03-03	Galar	0	14	500000164	entrenador164@pokemon.com
180	Entrenador_165	Apellido_165	1997-02-03	Hoenn	2	69	500000165	entrenador165@pokemon.com
181	Entrenador_166	Apellido_166	1994-05-29	Kanto	0	72	500000166	entrenador166@pokemon.com
182	Entrenador_167	Apellido_167	2004-02-18	Johto	3	33	500000167	entrenador167@pokemon.com
183	Entrenador_168	Apellido_168	1997-10-01	Johto	2	45	500000168	entrenador168@pokemon.com
184	Entrenador_169	Apellido_169	1990-06-07	Sinnoh	1	12	500000169	entrenador169@pokemon.com
185	Entrenador_170	Apellido_170	1993-03-26	Johto	7	49	500000170	entrenador170@pokemon.com
186	Entrenador_171	Apellido_171	1989-08-14	Sinnoh	7	77	500000171	entrenador171@pokemon.com
187	Entrenador_172	Apellido_172	2000-08-12	Kanto	8	43	500000172	entrenador172@pokemon.com
188	Entrenador_173	Apellido_173	2004-09-01	Galar	0	10	500000173	entrenador173@pokemon.com
189	Entrenador_174	Apellido_174	1985-07-10	Kanto	4	8	500000174	entrenador174@pokemon.com
190	Entrenador_175	Apellido_175	2002-10-28	Hoenn	1	58	500000175	entrenador175@pokemon.com
191	Entrenador_176	Apellido_176	2003-10-17	Unova	8	2	500000176	entrenador176@pokemon.com
192	Entrenador_177	Apellido_177	1987-12-02	Sinnoh	2	28	500000177	entrenador177@pokemon.com
193	Entrenador_178	Apellido_178	1998-05-29	Johto	4	92	500000178	entrenador178@pokemon.com
194	Entrenador_179	Apellido_179	1994-04-02	Hoenn	1	71	500000179	entrenador179@pokemon.com
195	Entrenador_180	Apellido_180	1991-04-25	Sinnoh	4	90	500000180	entrenador180@pokemon.com
196	Entrenador_181	Apellido_181	2003-07-27	Unova	6	21	500000181	entrenador181@pokemon.com
197	Entrenador_182	Apellido_182	1995-02-10	Johto	0	62	500000182	entrenador182@pokemon.com
198	Entrenador_183	Apellido_183	2002-02-26	Hoenn	2	70	500000183	entrenador183@pokemon.com
199	Entrenador_184	Apellido_184	2003-04-24	Unova	8	40	500000184	entrenador184@pokemon.com
200	Entrenador_185	Apellido_185	1997-12-11	Galar	5	8	500000185	entrenador185@pokemon.com
201	Entrenador_186	Apellido_186	1992-10-18	Johto	0	96	500000186	entrenador186@pokemon.com
202	Entrenador_187	Apellido_187	1990-03-19	Sinnoh	3	48	500000187	entrenador187@pokemon.com
203	Entrenador_188	Apellido_188	1996-06-13	Kanto	4	82	500000188	entrenador188@pokemon.com
204	Entrenador_189	Apellido_189	1995-10-18	Alola	3	3	500000189	entrenador189@pokemon.com
205	Entrenador_190	Apellido_190	1993-02-25	Johto	6	54	500000190	entrenador190@pokemon.com
206	Entrenador_191	Apellido_191	1995-11-05	Galar	1	65	500000191	entrenador191@pokemon.com
207	Entrenador_192	Apellido_192	1996-05-01	Johto	2	56	500000192	entrenador192@pokemon.com
208	Entrenador_193	Apellido_193	1990-03-10	Unova	3	6	500000193	entrenador193@pokemon.com
209	Entrenador_194	Apellido_194	1989-12-21	Alola	1	94	500000194	entrenador194@pokemon.com
210	Entrenador_195	Apellido_195	1992-08-17	Unova	3	33	500000195	entrenador195@pokemon.com
211	Entrenador_196	Apellido_196	1987-03-04	Kalos	5	93	500000196	entrenador196@pokemon.com
212	Entrenador_197	Apellido_197	2004-03-26	Unova	0	71	500000197	entrenador197@pokemon.com
213	Entrenador_198	Apellido_198	2002-09-27	Unova	2	24	500000198	entrenador198@pokemon.com
214	Entrenador_199	Apellido_199	1992-06-01	Kanto	0	88	500000199	entrenador199@pokemon.com
215	Entrenador_200	Apellido_200	1985-02-05	Hoenn	6	91	500000200	entrenador200@pokemon.com
216	Entrenador_201	Apellido_201	1988-01-05	Alola	2	14	500000201	entrenador201@pokemon.com
217	Entrenador_202	Apellido_202	1985-08-13	Hoenn	5	3	500000202	entrenador202@pokemon.com
218	Entrenador_203	Apellido_203	1989-05-08	Unova	4	31	500000203	entrenador203@pokemon.com
219	Entrenador_204	Apellido_204	1985-12-29	Kanto	3	25	500000204	entrenador204@pokemon.com
220	Entrenador_205	Apellido_205	1989-11-03	Sinnoh	5	50	500000205	entrenador205@pokemon.com
221	Entrenador_206	Apellido_206	1986-06-23	Kanto	8	52	500000206	entrenador206@pokemon.com
222	Entrenador_207	Apellido_207	1996-02-13	Sinnoh	5	92	500000207	entrenador207@pokemon.com
223	Entrenador_208	Apellido_208	2004-02-08	Johto	0	98	500000208	entrenador208@pokemon.com
224	Entrenador_209	Apellido_209	1994-11-27	Galar	5	45	500000209	entrenador209@pokemon.com
225	Entrenador_210	Apellido_210	1994-04-09	Alola	6	1	500000210	entrenador210@pokemon.com
226	Entrenador_211	Apellido_211	2004-10-11	Galar	7	77	500000211	entrenador211@pokemon.com
227	Entrenador_212	Apellido_212	1990-02-05	Alola	5	45	500000212	entrenador212@pokemon.com
228	Entrenador_213	Apellido_213	2002-04-14	Sinnoh	5	65	500000213	entrenador213@pokemon.com
229	Entrenador_214	Apellido_214	1986-05-08	Johto	8	86	500000214	entrenador214@pokemon.com
230	Entrenador_215	Apellido_215	1991-05-29	Galar	8	58	500000215	entrenador215@pokemon.com
231	Entrenador_216	Apellido_216	1992-01-17	Kanto	2	69	500000216	entrenador216@pokemon.com
232	Entrenador_217	Apellido_217	2001-10-03	Sinnoh	0	2	500000217	entrenador217@pokemon.com
233	Entrenador_218	Apellido_218	2004-03-31	Kalos	4	21	500000218	entrenador218@pokemon.com
234	Entrenador_219	Apellido_219	1998-02-09	Hoenn	0	24	500000219	entrenador219@pokemon.com
235	Entrenador_220	Apellido_220	1989-12-13	Johto	8	55	500000220	entrenador220@pokemon.com
236	Entrenador_221	Apellido_221	1993-10-29	Hoenn	4	67	500000221	entrenador221@pokemon.com
237	Entrenador_222	Apellido_222	1986-09-13	Alola	8	90	500000222	entrenador222@pokemon.com
238	Entrenador_223	Apellido_223	1989-07-01	Galar	6	45	500000223	entrenador223@pokemon.com
239	Entrenador_224	Apellido_224	1990-10-27	Hoenn	5	73	500000224	entrenador224@pokemon.com
240	Entrenador_225	Apellido_225	1995-09-22	Kalos	8	80	500000225	entrenador225@pokemon.com
241	Entrenador_226	Apellido_226	1993-08-16	Johto	0	36	500000226	entrenador226@pokemon.com
242	Entrenador_227	Apellido_227	1990-01-18	Unova	6	87	500000227	entrenador227@pokemon.com
243	Entrenador_228	Apellido_228	1996-02-24	Kanto	6	61	500000228	entrenador228@pokemon.com
244	Entrenador_229	Apellido_229	2003-08-16	Hoenn	8	87	500000229	entrenador229@pokemon.com
245	Entrenador_230	Apellido_230	1999-12-30	Johto	1	68	500000230	entrenador230@pokemon.com
246	Entrenador_231	Apellido_231	1994-03-30	Sinnoh	8	14	500000231	entrenador231@pokemon.com
247	Entrenador_232	Apellido_232	2000-09-13	Sinnoh	4	65	500000232	entrenador232@pokemon.com
248	Entrenador_233	Apellido_233	1989-03-15	Kalos	2	22	500000233	entrenador233@pokemon.com
249	Entrenador_234	Apellido_234	1992-05-24	Hoenn	1	43	500000234	entrenador234@pokemon.com
250	Entrenador_235	Apellido_235	1987-11-28	Johto	0	28	500000235	entrenador235@pokemon.com
251	Entrenador_236	Apellido_236	1987-09-12	Kalos	2	36	500000236	entrenador236@pokemon.com
252	Entrenador_237	Apellido_237	2002-05-05	Alola	5	60	500000237	entrenador237@pokemon.com
253	Entrenador_238	Apellido_238	1987-03-21	Alola	8	40	500000238	entrenador238@pokemon.com
254	Entrenador_239	Apellido_239	1990-07-04	Unova	2	92	500000239	entrenador239@pokemon.com
255	Entrenador_240	Apellido_240	1989-11-06	Galar	6	63	500000240	entrenador240@pokemon.com
256	Entrenador_241	Apellido_241	1989-03-22	Kanto	3	58	500000241	entrenador241@pokemon.com
257	Entrenador_242	Apellido_242	1997-10-18	Unova	1	62	500000242	entrenador242@pokemon.com
258	Entrenador_243	Apellido_243	1990-06-02	Johto	1	82	500000243	entrenador243@pokemon.com
259	Entrenador_244	Apellido_244	2000-07-23	Kalos	7	84	500000244	entrenador244@pokemon.com
260	Entrenador_245	Apellido_245	1998-08-19	Kanto	2	61	500000245	entrenador245@pokemon.com
261	Entrenador_246	Apellido_246	1994-07-23	Galar	8	9	500000246	entrenador246@pokemon.com
262	Entrenador_247	Apellido_247	1999-07-03	Sinnoh	3	7	500000247	entrenador247@pokemon.com
263	Entrenador_248	Apellido_248	2002-10-28	Kanto	8	50	500000248	entrenador248@pokemon.com
264	Entrenador_249	Apellido_249	2001-11-01	Alola	5	82	500000249	entrenador249@pokemon.com
265	Entrenador_250	Apellido_250	2000-06-07	Kanto	0	21	500000250	entrenador250@pokemon.com
266	Entrenador_251	Apellido_251	1996-08-18	Unova	6	66	500000251	entrenador251@pokemon.com
267	Entrenador_252	Apellido_252	2002-01-22	Alola	5	72	500000252	entrenador252@pokemon.com
268	Entrenador_253	Apellido_253	2002-11-27	Unova	6	60	500000253	entrenador253@pokemon.com
269	Entrenador_254	Apellido_254	1998-05-13	Galar	1	23	500000254	entrenador254@pokemon.com
270	Entrenador_255	Apellido_255	2001-10-20	Kanto	3	66	500000255	entrenador255@pokemon.com
271	Entrenador_256	Apellido_256	1991-11-03	Johto	0	75	500000256	entrenador256@pokemon.com
272	Entrenador_257	Apellido_257	1986-02-01	Unova	7	73	500000257	entrenador257@pokemon.com
273	Entrenador_258	Apellido_258	1987-11-06	Kanto	4	24	500000258	entrenador258@pokemon.com
274	Entrenador_259	Apellido_259	1995-02-27	Johto	0	95	500000259	entrenador259@pokemon.com
275	Entrenador_260	Apellido_260	1997-03-09	Johto	1	52	500000260	entrenador260@pokemon.com
276	Entrenador_261	Apellido_261	1997-12-01	Kanto	7	13	500000261	entrenador261@pokemon.com
277	Entrenador_262	Apellido_262	1991-06-01	Hoenn	2	93	500000262	entrenador262@pokemon.com
278	Entrenador_263	Apellido_263	1987-10-08	Hoenn	8	51	500000263	entrenador263@pokemon.com
279	Entrenador_264	Apellido_264	1991-07-03	Kalos	3	61	500000264	entrenador264@pokemon.com
280	Entrenador_265	Apellido_265	1998-05-03	Johto	7	5	500000265	entrenador265@pokemon.com
281	Entrenador_266	Apellido_266	1991-07-01	Galar	7	49	500000266	entrenador266@pokemon.com
282	Entrenador_267	Apellido_267	1995-04-20	Unova	6	36	500000267	entrenador267@pokemon.com
283	Entrenador_268	Apellido_268	1998-03-14	Kalos	2	17	500000268	entrenador268@pokemon.com
284	Entrenador_269	Apellido_269	1986-03-15	Alola	0	21	500000269	entrenador269@pokemon.com
285	Entrenador_270	Apellido_270	1991-08-02	Alola	1	31	500000270	entrenador270@pokemon.com
286	Entrenador_271	Apellido_271	1999-12-27	Kalos	1	8	500000271	entrenador271@pokemon.com
287	Entrenador_272	Apellido_272	1991-07-27	Alola	4	96	500000272	entrenador272@pokemon.com
288	Entrenador_273	Apellido_273	2003-07-09	Galar	6	40	500000273	entrenador273@pokemon.com
289	Entrenador_274	Apellido_274	1997-12-01	Kanto	6	14	500000274	entrenador274@pokemon.com
290	Entrenador_275	Apellido_275	2001-07-16	Kanto	1	83	500000275	entrenador275@pokemon.com
291	Entrenador_276	Apellido_276	1990-09-29	Hoenn	5	85	500000276	entrenador276@pokemon.com
292	Entrenador_277	Apellido_277	1994-07-12	Alola	1	17	500000277	entrenador277@pokemon.com
293	Entrenador_278	Apellido_278	1992-06-05	Johto	0	95	500000278	entrenador278@pokemon.com
294	Entrenador_279	Apellido_279	1985-06-21	Hoenn	3	46	500000279	entrenador279@pokemon.com
295	Entrenador_280	Apellido_280	1996-12-18	Unova	8	27	500000280	entrenador280@pokemon.com
296	Entrenador_281	Apellido_281	1996-06-20	Unova	1	18	500000281	entrenador281@pokemon.com
297	Entrenador_282	Apellido_282	1999-06-19	Kanto	6	14	500000282	entrenador282@pokemon.com
298	Entrenador_283	Apellido_283	1987-03-15	Kalos	6	6	500000283	entrenador283@pokemon.com
299	Entrenador_284	Apellido_284	1987-04-08	Kanto	3	64	500000284	entrenador284@pokemon.com
300	Entrenador_285	Apellido_285	2002-07-11	Hoenn	7	65	500000285	entrenador285@pokemon.com
301	Entrenador_286	Apellido_286	1985-06-14	Sinnoh	2	2	500000286	entrenador286@pokemon.com
302	Entrenador_287	Apellido_287	1998-01-26	Johto	3	89	500000287	entrenador287@pokemon.com
303	Entrenador_288	Apellido_288	1992-02-01	Hoenn	1	74	500000288	entrenador288@pokemon.com
304	Entrenador_289	Apellido_289	1993-05-26	Hoenn	7	10	500000289	entrenador289@pokemon.com
305	Entrenador_290	Apellido_290	2001-06-24	Hoenn	2	69	500000290	entrenador290@pokemon.com
306	Entrenador_291	Apellido_291	1986-07-31	Johto	3	34	500000291	entrenador291@pokemon.com
307	Entrenador_292	Apellido_292	2000-07-04	Alola	8	52	500000292	entrenador292@pokemon.com
308	Entrenador_293	Apellido_293	1999-05-25	Johto	8	58	500000293	entrenador293@pokemon.com
309	Entrenador_294	Apellido_294	1995-12-01	Galar	7	98	500000294	entrenador294@pokemon.com
310	Entrenador_295	Apellido_295	1989-11-17	Johto	6	25	500000295	entrenador295@pokemon.com
311	Entrenador_296	Apellido_296	1987-10-09	Hoenn	0	71	500000296	entrenador296@pokemon.com
312	Entrenador_297	Apellido_297	1995-09-11	Unova	5	23	500000297	entrenador297@pokemon.com
313	Entrenador_298	Apellido_298	1990-11-10	Hoenn	5	78	500000298	entrenador298@pokemon.com
314	Entrenador_299	Apellido_299	1998-04-13	Johto	4	49	500000299	entrenador299@pokemon.com
315	Entrenador_300	Apellido_300	2001-10-28	Johto	2	21	500000300	entrenador300@pokemon.com
316	Entrenador_301	Apellido_301	2003-06-09	Johto	2	82	500000301	entrenador301@pokemon.com
317	Entrenador_302	Apellido_302	1986-12-10	Hoenn	2	58	500000302	entrenador302@pokemon.com
318	Entrenador_303	Apellido_303	1998-07-02	Galar	6	76	500000303	entrenador303@pokemon.com
319	Entrenador_304	Apellido_304	2000-12-08	Kanto	3	6	500000304	entrenador304@pokemon.com
320	Entrenador_305	Apellido_305	1992-11-02	Kalos	3	44	500000305	entrenador305@pokemon.com
321	Entrenador_306	Apellido_306	1992-03-22	Kanto	0	71	500000306	entrenador306@pokemon.com
322	Entrenador_307	Apellido_307	1996-10-23	Galar	0	39	500000307	entrenador307@pokemon.com
323	Entrenador_308	Apellido_308	1996-09-09	Sinnoh	6	55	500000308	entrenador308@pokemon.com
324	Entrenador_309	Apellido_309	2000-10-08	Johto	1	30	500000309	entrenador309@pokemon.com
325	Entrenador_310	Apellido_310	2000-06-17	Hoenn	1	51	500000310	entrenador310@pokemon.com
326	Entrenador_311	Apellido_311	1985-10-14	Kanto	3	92	500000311	entrenador311@pokemon.com
327	Entrenador_312	Apellido_312	1999-12-15	Johto	2	55	500000312	entrenador312@pokemon.com
328	Entrenador_313	Apellido_313	1999-06-25	Unova	6	99	500000313	entrenador313@pokemon.com
329	Entrenador_314	Apellido_314	1986-12-28	Hoenn	3	74	500000314	entrenador314@pokemon.com
330	Entrenador_315	Apellido_315	2000-11-17	Alola	2	20	500000315	entrenador315@pokemon.com
331	Entrenador_316	Apellido_316	2003-10-31	Kanto	8	37	500000316	entrenador316@pokemon.com
332	Entrenador_317	Apellido_317	1996-06-02	Galar	7	42	500000317	entrenador317@pokemon.com
333	Entrenador_318	Apellido_318	2001-11-26	Alola	6	97	500000318	entrenador318@pokemon.com
334	Entrenador_319	Apellido_319	1992-12-09	Hoenn	2	22	500000319	entrenador319@pokemon.com
335	Entrenador_320	Apellido_320	1992-01-31	Unova	4	79	500000320	entrenador320@pokemon.com
336	Entrenador_321	Apellido_321	1993-06-06	Unova	1	68	500000321	entrenador321@pokemon.com
337	Entrenador_322	Apellido_322	1998-10-03	Alola	3	99	500000322	entrenador322@pokemon.com
338	Entrenador_323	Apellido_323	1999-12-09	Unova	2	63	500000323	entrenador323@pokemon.com
339	Entrenador_324	Apellido_324	1987-02-09	Unova	1	29	500000324	entrenador324@pokemon.com
340	Entrenador_325	Apellido_325	1992-03-11	Unova	6	53	500000325	entrenador325@pokemon.com
341	Entrenador_326	Apellido_326	1994-11-04	Unova	0	97	500000326	entrenador326@pokemon.com
342	Entrenador_327	Apellido_327	1993-05-04	Alola	8	55	500000327	entrenador327@pokemon.com
343	Entrenador_328	Apellido_328	1997-05-07	Sinnoh	0	3	500000328	entrenador328@pokemon.com
344	Entrenador_329	Apellido_329	2001-12-10	Unova	0	64	500000329	entrenador329@pokemon.com
345	Entrenador_330	Apellido_330	1999-02-28	Kanto	4	14	500000330	entrenador330@pokemon.com
346	Entrenador_331	Apellido_331	1999-08-11	Hoenn	1	67	500000331	entrenador331@pokemon.com
347	Entrenador_332	Apellido_332	2001-08-30	Kalos	5	94	500000332	entrenador332@pokemon.com
348	Entrenador_333	Apellido_333	1985-07-24	Hoenn	3	64	500000333	entrenador333@pokemon.com
349	Entrenador_334	Apellido_334	1995-10-13	Kanto	0	49	500000334	entrenador334@pokemon.com
350	Entrenador_335	Apellido_335	1988-12-21	Sinnoh	5	62	500000335	entrenador335@pokemon.com
351	Entrenador_336	Apellido_336	1993-07-26	Unova	7	71	500000336	entrenador336@pokemon.com
352	Entrenador_337	Apellido_337	1986-09-08	Unova	4	98	500000337	entrenador337@pokemon.com
353	Entrenador_338	Apellido_338	2002-10-08	Kanto	1	18	500000338	entrenador338@pokemon.com
354	Entrenador_339	Apellido_339	1986-06-19	Unova	2	71	500000339	entrenador339@pokemon.com
355	Entrenador_340	Apellido_340	1986-11-20	Hoenn	0	42	500000340	entrenador340@pokemon.com
356	Entrenador_341	Apellido_341	1998-12-31	Kalos	5	1	500000341	entrenador341@pokemon.com
357	Entrenador_342	Apellido_342	1986-11-27	Kanto	4	99	500000342	entrenador342@pokemon.com
358	Entrenador_343	Apellido_343	1998-05-27	Kalos	7	60	500000343	entrenador343@pokemon.com
359	Entrenador_344	Apellido_344	1992-05-01	Unova	2	16	500000344	entrenador344@pokemon.com
360	Entrenador_345	Apellido_345	2002-02-10	Galar	6	30	500000345	entrenador345@pokemon.com
361	Entrenador_346	Apellido_346	2001-12-03	Johto	1	68	500000346	entrenador346@pokemon.com
362	Entrenador_347	Apellido_347	1998-09-04	Hoenn	4	87	500000347	entrenador347@pokemon.com
363	Entrenador_348	Apellido_348	2000-12-19	Kalos	0	63	500000348	entrenador348@pokemon.com
364	Entrenador_349	Apellido_349	2002-04-02	Kanto	4	27	500000349	entrenador349@pokemon.com
365	Entrenador_350	Apellido_350	1995-12-08	Galar	4	1	500000350	entrenador350@pokemon.com
366	Entrenador_351	Apellido_351	2004-12-14	Sinnoh	0	1	500000351	entrenador351@pokemon.com
367	Entrenador_352	Apellido_352	1997-05-28	Sinnoh	1	19	500000352	entrenador352@pokemon.com
368	Entrenador_353	Apellido_353	1995-02-16	Galar	2	48	500000353	entrenador353@pokemon.com
369	Entrenador_354	Apellido_354	2004-07-22	Johto	2	95	500000354	entrenador354@pokemon.com
370	Entrenador_355	Apellido_355	1999-02-20	Hoenn	1	64	500000355	entrenador355@pokemon.com
371	Entrenador_356	Apellido_356	2003-04-02	Kanto	0	13	500000356	entrenador356@pokemon.com
372	Entrenador_357	Apellido_357	1993-10-01	Alola	8	90	500000357	entrenador357@pokemon.com
373	Entrenador_358	Apellido_358	1995-06-22	Galar	6	82	500000358	entrenador358@pokemon.com
374	Entrenador_359	Apellido_359	1994-10-21	Alola	4	99	500000359	entrenador359@pokemon.com
375	Entrenador_360	Apellido_360	1996-02-16	Kalos	2	74	500000360	entrenador360@pokemon.com
376	Entrenador_361	Apellido_361	1992-09-23	Kalos	8	97	500000361	entrenador361@pokemon.com
377	Entrenador_362	Apellido_362	2000-08-05	Hoenn	6	9	500000362	entrenador362@pokemon.com
378	Entrenador_363	Apellido_363	2000-01-24	Hoenn	1	18	500000363	entrenador363@pokemon.com
379	Entrenador_364	Apellido_364	1999-12-01	Unova	6	74	500000364	entrenador364@pokemon.com
380	Entrenador_365	Apellido_365	2004-01-30	Hoenn	1	45	500000365	entrenador365@pokemon.com
381	Entrenador_366	Apellido_366	1986-04-24	Johto	3	45	500000366	entrenador366@pokemon.com
382	Entrenador_367	Apellido_367	1997-09-04	Kalos	2	80	500000367	entrenador367@pokemon.com
383	Entrenador_368	Apellido_368	1998-12-22	Unova	3	46	500000368	entrenador368@pokemon.com
384	Entrenador_369	Apellido_369	1994-09-13	Kanto	8	73	500000369	entrenador369@pokemon.com
385	Entrenador_370	Apellido_370	2001-06-29	Hoenn	1	25	500000370	entrenador370@pokemon.com
386	Entrenador_371	Apellido_371	1996-02-21	Galar	2	59	500000371	entrenador371@pokemon.com
387	Entrenador_372	Apellido_372	1995-09-08	Johto	4	57	500000372	entrenador372@pokemon.com
388	Entrenador_373	Apellido_373	1999-09-30	Kanto	8	69	500000373	entrenador373@pokemon.com
389	Entrenador_374	Apellido_374	1993-06-13	Galar	6	12	500000374	entrenador374@pokemon.com
390	Entrenador_375	Apellido_375	2004-02-29	Sinnoh	6	65	500000375	entrenador375@pokemon.com
391	Entrenador_376	Apellido_376	2002-10-25	Sinnoh	3	9	500000376	entrenador376@pokemon.com
392	Entrenador_377	Apellido_377	1985-12-29	Kalos	1	17	500000377	entrenador377@pokemon.com
393	Entrenador_378	Apellido_378	2001-07-29	Johto	8	80	500000378	entrenador378@pokemon.com
394	Entrenador_379	Apellido_379	1988-11-12	Unova	3	66	500000379	entrenador379@pokemon.com
395	Entrenador_380	Apellido_380	1999-11-27	Kanto	5	97	500000380	entrenador380@pokemon.com
396	Entrenador_381	Apellido_381	2004-12-04	Kanto	8	55	500000381	entrenador381@pokemon.com
397	Entrenador_382	Apellido_382	1990-04-28	Galar	7	56	500000382	entrenador382@pokemon.com
398	Entrenador_383	Apellido_383	1995-08-29	Galar	4	11	500000383	entrenador383@pokemon.com
399	Entrenador_384	Apellido_384	1988-08-09	Kalos	5	75	500000384	entrenador384@pokemon.com
400	Entrenador_385	Apellido_385	1994-08-15	Sinnoh	3	22	500000385	entrenador385@pokemon.com
401	Entrenador_386	Apellido_386	1987-02-10	Johto	1	87	500000386	entrenador386@pokemon.com
402	Entrenador_387	Apellido_387	1986-07-13	Kalos	3	11	500000387	entrenador387@pokemon.com
403	Entrenador_388	Apellido_388	1991-11-08	Sinnoh	0	23	500000388	entrenador388@pokemon.com
404	Entrenador_389	Apellido_389	1996-07-21	Hoenn	3	74	500000389	entrenador389@pokemon.com
405	Entrenador_390	Apellido_390	2000-06-10	Hoenn	5	25	500000390	entrenador390@pokemon.com
406	Entrenador_391	Apellido_391	1997-09-22	Unova	8	33	500000391	entrenador391@pokemon.com
407	Entrenador_392	Apellido_392	1989-03-22	Sinnoh	6	85	500000392	entrenador392@pokemon.com
408	Entrenador_393	Apellido_393	1995-03-31	Hoenn	8	17	500000393	entrenador393@pokemon.com
409	Entrenador_394	Apellido_394	1996-01-26	Unova	6	99	500000394	entrenador394@pokemon.com
410	Entrenador_395	Apellido_395	2002-01-15	Alola	8	15	500000395	entrenador395@pokemon.com
411	Entrenador_396	Apellido_396	1993-09-12	Hoenn	7	1	500000396	entrenador396@pokemon.com
412	Entrenador_397	Apellido_397	1996-01-12	Galar	7	27	500000397	entrenador397@pokemon.com
413	Entrenador_398	Apellido_398	1986-10-28	Johto	4	72	500000398	entrenador398@pokemon.com
414	Entrenador_399	Apellido_399	1991-01-20	Johto	3	27	500000399	entrenador399@pokemon.com
415	Entrenador_400	Apellido_400	2001-05-03	Sinnoh	3	44	500000400	entrenador400@pokemon.com
416	Entrenador_401	Apellido_401	1989-08-05	Alola	7	34	500000401	entrenador401@pokemon.com
417	Entrenador_402	Apellido_402	1986-12-05	Johto	7	5	500000402	entrenador402@pokemon.com
418	Entrenador_403	Apellido_403	2004-08-02	Johto	6	68	500000403	entrenador403@pokemon.com
419	Entrenador_404	Apellido_404	1987-06-14	Unova	5	97	500000404	entrenador404@pokemon.com
420	Entrenador_405	Apellido_405	1985-11-12	Kalos	1	22	500000405	entrenador405@pokemon.com
421	Entrenador_406	Apellido_406	2004-09-03	Unova	8	20	500000406	entrenador406@pokemon.com
422	Entrenador_407	Apellido_407	1996-09-07	Kalos	5	83	500000407	entrenador407@pokemon.com
423	Entrenador_408	Apellido_408	1994-01-19	Unova	5	40	500000408	entrenador408@pokemon.com
424	Entrenador_409	Apellido_409	1989-01-11	Sinnoh	8	69	500000409	entrenador409@pokemon.com
425	Entrenador_410	Apellido_410	1991-03-17	Galar	7	20	500000410	entrenador410@pokemon.com
426	Entrenador_411	Apellido_411	1994-01-25	Unova	1	43	500000411	entrenador411@pokemon.com
427	Entrenador_412	Apellido_412	1990-09-24	Kalos	1	66	500000412	entrenador412@pokemon.com
428	Entrenador_413	Apellido_413	1991-08-03	Hoenn	5	3	500000413	entrenador413@pokemon.com
429	Entrenador_414	Apellido_414	1999-10-27	Johto	2	46	500000414	entrenador414@pokemon.com
430	Entrenador_415	Apellido_415	1987-02-16	Alola	6	24	500000415	entrenador415@pokemon.com
431	Entrenador_416	Apellido_416	1992-05-05	Sinnoh	0	85	500000416	entrenador416@pokemon.com
432	Entrenador_417	Apellido_417	1988-04-24	Galar	1	45	500000417	entrenador417@pokemon.com
433	Entrenador_418	Apellido_418	1991-08-04	Alola	8	4	500000418	entrenador418@pokemon.com
434	Entrenador_419	Apellido_419	1994-11-27	Kalos	6	42	500000419	entrenador419@pokemon.com
435	Entrenador_420	Apellido_420	1991-11-06	Kalos	2	71	500000420	entrenador420@pokemon.com
436	Entrenador_421	Apellido_421	1999-10-17	Johto	3	30	500000421	entrenador421@pokemon.com
437	Entrenador_422	Apellido_422	1997-05-15	Unova	5	68	500000422	entrenador422@pokemon.com
438	Entrenador_423	Apellido_423	1988-12-09	Kanto	0	63	500000423	entrenador423@pokemon.com
439	Entrenador_424	Apellido_424	1988-03-02	Hoenn	5	72	500000424	entrenador424@pokemon.com
440	Entrenador_425	Apellido_425	1989-08-22	Kanto	1	3	500000425	entrenador425@pokemon.com
441	Entrenador_426	Apellido_426	1992-04-30	Kanto	6	8	500000426	entrenador426@pokemon.com
442	Entrenador_427	Apellido_427	2004-10-17	Kanto	3	91	500000427	entrenador427@pokemon.com
443	Entrenador_428	Apellido_428	1988-05-22	Unova	3	91	500000428	entrenador428@pokemon.com
444	Entrenador_429	Apellido_429	1992-12-11	Galar	2	31	500000429	entrenador429@pokemon.com
445	Entrenador_430	Apellido_430	2002-06-24	Unova	3	4	500000430	entrenador430@pokemon.com
446	Entrenador_431	Apellido_431	1994-05-11	Sinnoh	4	21	500000431	entrenador431@pokemon.com
447	Entrenador_432	Apellido_432	2001-02-01	Hoenn	6	97	500000432	entrenador432@pokemon.com
448	Entrenador_433	Apellido_433	1990-08-06	Galar	3	86	500000433	entrenador433@pokemon.com
449	Entrenador_434	Apellido_434	2004-01-02	Kanto	1	87	500000434	entrenador434@pokemon.com
450	Entrenador_435	Apellido_435	1988-11-20	Unova	0	68	500000435	entrenador435@pokemon.com
451	Entrenador_436	Apellido_436	1996-11-05	Unova	3	68	500000436	entrenador436@pokemon.com
452	Entrenador_437	Apellido_437	2001-07-24	Galar	4	35	500000437	entrenador437@pokemon.com
453	Entrenador_438	Apellido_438	1985-07-01	Kanto	4	63	500000438	entrenador438@pokemon.com
454	Entrenador_439	Apellido_439	1989-02-03	Alola	2	51	500000439	entrenador439@pokemon.com
455	Entrenador_440	Apellido_440	1988-12-04	Galar	6	84	500000440	entrenador440@pokemon.com
456	Entrenador_441	Apellido_441	1997-01-17	Unova	2	43	500000441	entrenador441@pokemon.com
457	Entrenador_442	Apellido_442	1995-12-08	Alola	7	40	500000442	entrenador442@pokemon.com
458	Entrenador_443	Apellido_443	1988-03-09	Alola	5	38	500000443	entrenador443@pokemon.com
459	Entrenador_444	Apellido_444	1993-12-19	Kalos	0	62	500000444	entrenador444@pokemon.com
460	Entrenador_445	Apellido_445	2004-06-07	Johto	3	59	500000445	entrenador445@pokemon.com
461	Entrenador_446	Apellido_446	1996-07-22	Kalos	5	21	500000446	entrenador446@pokemon.com
462	Entrenador_447	Apellido_447	1985-05-12	Sinnoh	8	86	500000447	entrenador447@pokemon.com
463	Entrenador_448	Apellido_448	2000-08-20	Kalos	3	12	500000448	entrenador448@pokemon.com
464	Entrenador_449	Apellido_449	1997-10-10	Johto	4	54	500000449	entrenador449@pokemon.com
465	Entrenador_450	Apellido_450	1991-02-12	Johto	8	87	500000450	entrenador450@pokemon.com
466	Entrenador_451	Apellido_451	1987-06-04	Kalos	6	90	500000451	entrenador451@pokemon.com
467	Entrenador_452	Apellido_452	1992-03-31	Sinnoh	7	77	500000452	entrenador452@pokemon.com
468	Entrenador_453	Apellido_453	1986-01-21	Kanto	7	78	500000453	entrenador453@pokemon.com
469	Entrenador_454	Apellido_454	1993-04-27	Sinnoh	8	88	500000454	entrenador454@pokemon.com
470	Entrenador_455	Apellido_455	1995-03-20	Galar	5	51	500000455	entrenador455@pokemon.com
471	Entrenador_456	Apellido_456	1985-07-12	Sinnoh	8	83	500000456	entrenador456@pokemon.com
472	Entrenador_457	Apellido_457	2001-08-24	Johto	1	16	500000457	entrenador457@pokemon.com
473	Entrenador_458	Apellido_458	1995-05-06	Alola	3	43	500000458	entrenador458@pokemon.com
474	Entrenador_459	Apellido_459	2004-04-12	Kanto	4	14	500000459	entrenador459@pokemon.com
475	Entrenador_460	Apellido_460	1986-05-04	Unova	0	11	500000460	entrenador460@pokemon.com
476	Entrenador_461	Apellido_461	1990-11-19	Hoenn	4	98	500000461	entrenador461@pokemon.com
477	Entrenador_462	Apellido_462	1998-04-30	Kalos	1	47	500000462	entrenador462@pokemon.com
478	Entrenador_463	Apellido_463	1985-03-14	Galar	6	88	500000463	entrenador463@pokemon.com
479	Entrenador_464	Apellido_464	1998-01-22	Alola	0	97	500000464	entrenador464@pokemon.com
480	Entrenador_465	Apellido_465	1990-02-24	Alola	5	43	500000465	entrenador465@pokemon.com
481	Entrenador_466	Apellido_466	2001-09-02	Hoenn	7	98	500000466	entrenador466@pokemon.com
482	Entrenador_467	Apellido_467	1989-04-20	Kanto	5	17	500000467	entrenador467@pokemon.com
483	Entrenador_468	Apellido_468	2000-01-22	Kalos	3	73	500000468	entrenador468@pokemon.com
484	Entrenador_469	Apellido_469	1993-01-07	Kanto	5	83	500000469	entrenador469@pokemon.com
485	Entrenador_470	Apellido_470	1985-05-16	Johto	7	39	500000470	entrenador470@pokemon.com
486	Entrenador_471	Apellido_471	1989-01-17	Hoenn	0	53	500000471	entrenador471@pokemon.com
487	Entrenador_472	Apellido_472	1986-07-20	Unova	7	36	500000472	entrenador472@pokemon.com
488	Entrenador_473	Apellido_473	1985-10-03	Alola	4	62	500000473	entrenador473@pokemon.com
489	Entrenador_474	Apellido_474	1996-09-30	Kalos	5	58	500000474	entrenador474@pokemon.com
490	Entrenador_475	Apellido_475	1996-09-21	Sinnoh	6	73	500000475	entrenador475@pokemon.com
491	Entrenador_476	Apellido_476	1993-11-13	Johto	7	56	500000476	entrenador476@pokemon.com
492	Entrenador_477	Apellido_477	1987-04-24	Johto	1	42	500000477	entrenador477@pokemon.com
493	Entrenador_478	Apellido_478	1999-10-31	Galar	6	99	500000478	entrenador478@pokemon.com
494	Entrenador_479	Apellido_479	1989-01-30	Alola	4	70	500000479	entrenador479@pokemon.com
495	Entrenador_480	Apellido_480	1990-03-17	Sinnoh	4	1	500000480	entrenador480@pokemon.com
496	Entrenador_481	Apellido_481	1996-09-17	Unova	1	7	500000481	entrenador481@pokemon.com
497	Entrenador_482	Apellido_482	1988-09-11	Johto	1	1	500000482	entrenador482@pokemon.com
498	Entrenador_483	Apellido_483	1994-11-18	Galar	2	61	500000483	entrenador483@pokemon.com
499	Entrenador_484	Apellido_484	1991-09-02	Kalos	1	60	500000484	entrenador484@pokemon.com
500	Entrenador_485	Apellido_485	2002-09-29	Kalos	3	14	500000485	entrenador485@pokemon.com
501	Entrenador_486	Apellido_486	1998-05-17	Unova	7	98	500000486	entrenador486@pokemon.com
502	Entrenador_487	Apellido_487	2002-08-19	Sinnoh	2	73	500000487	entrenador487@pokemon.com
503	Entrenador_488	Apellido_488	1989-05-24	Kalos	6	15	500000488	entrenador488@pokemon.com
504	Entrenador_489	Apellido_489	2004-06-28	Sinnoh	4	41	500000489	entrenador489@pokemon.com
505	Entrenador_490	Apellido_490	1997-09-09	Alola	1	27	500000490	entrenador490@pokemon.com
506	Entrenador_491	Apellido_491	2000-07-03	Kanto	1	82	500000491	entrenador491@pokemon.com
507	Entrenador_492	Apellido_492	2003-09-02	Kalos	1	75	500000492	entrenador492@pokemon.com
508	Entrenador_493	Apellido_493	2001-03-27	Kanto	5	72	500000493	entrenador493@pokemon.com
509	Entrenador_494	Apellido_494	1992-05-16	Galar	4	16	500000494	entrenador494@pokemon.com
510	Entrenador_495	Apellido_495	2002-11-21	Kanto	3	37	500000495	entrenador495@pokemon.com
511	Entrenador_496	Apellido_496	1986-01-04	Alola	7	98	500000496	entrenador496@pokemon.com
512	Entrenador_497	Apellido_497	1995-03-28	Kalos	0	17	500000497	entrenador497@pokemon.com
513	Entrenador_498	Apellido_498	1992-05-18	Kanto	8	70	500000498	entrenador498@pokemon.com
514	Entrenador_499	Apellido_499	1985-07-01	Galar	8	91	500000499	entrenador499@pokemon.com
515	Entrenador_500	Apellido_500	1987-04-16	Hoenn	6	8	500000500	entrenador500@pokemon.com
516	Entrenador_501	Apellido_501	1986-01-08	Kalos	5	98	500000501	entrenador501@pokemon.com
517	Entrenador_502	Apellido_502	1996-09-17	Unova	2	97	500000502	entrenador502@pokemon.com
518	Entrenador_503	Apellido_503	1986-09-15	Hoenn	6	40	500000503	entrenador503@pokemon.com
519	Entrenador_504	Apellido_504	1997-07-18	Galar	4	69	500000504	entrenador504@pokemon.com
520	Entrenador_505	Apellido_505	1997-02-23	Unova	8	66	500000505	entrenador505@pokemon.com
521	Entrenador_506	Apellido_506	1990-11-08	Kalos	4	92	500000506	entrenador506@pokemon.com
522	Entrenador_507	Apellido_507	1999-04-08	Kalos	0	84	500000507	entrenador507@pokemon.com
523	Entrenador_508	Apellido_508	1992-03-19	Galar	5	48	500000508	entrenador508@pokemon.com
524	Entrenador_509	Apellido_509	1987-01-06	Kalos	5	93	500000509	entrenador509@pokemon.com
525	Entrenador_510	Apellido_510	1995-07-03	Johto	8	24	500000510	entrenador510@pokemon.com
526	Entrenador_511	Apellido_511	1988-11-14	Kalos	4	52	500000511	entrenador511@pokemon.com
527	Entrenador_512	Apellido_512	2004-05-27	Hoenn	1	86	500000512	entrenador512@pokemon.com
528	Entrenador_513	Apellido_513	2000-02-26	Sinnoh	0	98	500000513	entrenador513@pokemon.com
529	Entrenador_514	Apellido_514	2002-07-01	Johto	6	9	500000514	entrenador514@pokemon.com
530	Entrenador_515	Apellido_515	1986-08-15	Alola	4	34	500000515	entrenador515@pokemon.com
531	Entrenador_516	Apellido_516	1999-11-09	Hoenn	6	83	500000516	entrenador516@pokemon.com
532	Entrenador_517	Apellido_517	1985-05-12	Johto	8	56	500000517	entrenador517@pokemon.com
533	Entrenador_518	Apellido_518	1985-02-21	Galar	6	44	500000518	entrenador518@pokemon.com
534	Entrenador_519	Apellido_519	1987-07-28	Hoenn	5	46	500000519	entrenador519@pokemon.com
535	Entrenador_520	Apellido_520	1992-06-11	Johto	3	83	500000520	entrenador520@pokemon.com
536	Entrenador_521	Apellido_521	1993-08-15	Sinnoh	7	62	500000521	entrenador521@pokemon.com
537	Entrenador_522	Apellido_522	1987-02-15	Alola	1	59	500000522	entrenador522@pokemon.com
538	Entrenador_523	Apellido_523	1991-08-28	Unova	4	59	500000523	entrenador523@pokemon.com
539	Entrenador_524	Apellido_524	1995-02-17	Kalos	6	80	500000524	entrenador524@pokemon.com
540	Entrenador_525	Apellido_525	1990-12-07	Kanto	3	79	500000525	entrenador525@pokemon.com
541	Entrenador_526	Apellido_526	1994-11-15	Alola	0	96	500000526	entrenador526@pokemon.com
542	Entrenador_527	Apellido_527	1987-04-22	Kanto	6	42	500000527	entrenador527@pokemon.com
543	Entrenador_528	Apellido_528	2004-10-10	Unova	3	16	500000528	entrenador528@pokemon.com
544	Entrenador_529	Apellido_529	1985-10-31	Hoenn	0	52	500000529	entrenador529@pokemon.com
545	Entrenador_530	Apellido_530	2002-01-30	Galar	3	82	500000530	entrenador530@pokemon.com
546	Entrenador_531	Apellido_531	1993-12-27	Alola	4	15	500000531	entrenador531@pokemon.com
547	Entrenador_532	Apellido_532	1995-03-09	Johto	3	68	500000532	entrenador532@pokemon.com
548	Entrenador_533	Apellido_533	1987-03-30	Galar	2	22	500000533	entrenador533@pokemon.com
549	Entrenador_534	Apellido_534	1985-08-07	Kanto	3	8	500000534	entrenador534@pokemon.com
550	Entrenador_535	Apellido_535	1994-04-12	Alola	8	12	500000535	entrenador535@pokemon.com
551	Entrenador_536	Apellido_536	1991-07-08	Galar	4	72	500000536	entrenador536@pokemon.com
552	Entrenador_537	Apellido_537	1999-08-07	Alola	4	1	500000537	entrenador537@pokemon.com
553	Entrenador_538	Apellido_538	1992-12-27	Sinnoh	5	31	500000538	entrenador538@pokemon.com
554	Entrenador_539	Apellido_539	2003-06-12	Galar	3	73	500000539	entrenador539@pokemon.com
555	Entrenador_540	Apellido_540	2003-01-23	Kalos	5	32	500000540	entrenador540@pokemon.com
556	Entrenador_541	Apellido_541	1996-03-10	Unova	0	19	500000541	entrenador541@pokemon.com
557	Entrenador_542	Apellido_542	2004-11-21	Unova	7	20	500000542	entrenador542@pokemon.com
558	Entrenador_543	Apellido_543	1986-10-25	Johto	7	74	500000543	entrenador543@pokemon.com
559	Entrenador_544	Apellido_544	2002-02-25	Kanto	4	79	500000544	entrenador544@pokemon.com
560	Entrenador_545	Apellido_545	1999-01-17	Galar	5	30	500000545	entrenador545@pokemon.com
561	Entrenador_546	Apellido_546	1994-06-30	Galar	3	55	500000546	entrenador546@pokemon.com
562	Entrenador_547	Apellido_547	1990-01-16	Sinnoh	3	70	500000547	entrenador547@pokemon.com
563	Entrenador_548	Apellido_548	1997-04-12	Sinnoh	8	57	500000548	entrenador548@pokemon.com
564	Entrenador_549	Apellido_549	1988-11-02	Alola	5	81	500000549	entrenador549@pokemon.com
565	Entrenador_550	Apellido_550	2001-04-25	Hoenn	6	83	500000550	entrenador550@pokemon.com
566	Entrenador_551	Apellido_551	2004-10-26	Hoenn	4	53	500000551	entrenador551@pokemon.com
567	Entrenador_552	Apellido_552	2001-01-14	Sinnoh	6	54	500000552	entrenador552@pokemon.com
568	Entrenador_553	Apellido_553	1999-07-24	Kalos	6	84	500000553	entrenador553@pokemon.com
569	Entrenador_554	Apellido_554	2004-08-01	Sinnoh	3	19	500000554	entrenador554@pokemon.com
570	Entrenador_555	Apellido_555	1987-01-02	Kanto	6	55	500000555	entrenador555@pokemon.com
571	Entrenador_556	Apellido_556	1996-04-09	Hoenn	6	35	500000556	entrenador556@pokemon.com
572	Entrenador_557	Apellido_557	1989-11-24	Alola	7	72	500000557	entrenador557@pokemon.com
573	Entrenador_558	Apellido_558	1987-02-18	Kanto	1	53	500000558	entrenador558@pokemon.com
574	Entrenador_559	Apellido_559	1989-02-11	Unova	7	53	500000559	entrenador559@pokemon.com
575	Entrenador_560	Apellido_560	1989-02-25	Sinnoh	8	63	500000560	entrenador560@pokemon.com
576	Entrenador_561	Apellido_561	2003-07-23	Kalos	2	25	500000561	entrenador561@pokemon.com
577	Entrenador_562	Apellido_562	1988-03-20	Sinnoh	6	5	500000562	entrenador562@pokemon.com
578	Entrenador_563	Apellido_563	1994-07-23	Hoenn	1	98	500000563	entrenador563@pokemon.com
579	Entrenador_564	Apellido_564	2000-04-05	Unova	3	32	500000564	entrenador564@pokemon.com
580	Entrenador_565	Apellido_565	2002-08-30	Galar	3	63	500000565	entrenador565@pokemon.com
581	Entrenador_566	Apellido_566	1999-09-04	Kalos	6	9	500000566	entrenador566@pokemon.com
582	Entrenador_567	Apellido_567	1988-03-21	Sinnoh	4	9	500000567	entrenador567@pokemon.com
583	Entrenador_568	Apellido_568	1995-02-05	Johto	7	49	500000568	entrenador568@pokemon.com
584	Entrenador_569	Apellido_569	2000-11-02	Unova	6	29	500000569	entrenador569@pokemon.com
585	Entrenador_570	Apellido_570	2002-04-19	Galar	1	9	500000570	entrenador570@pokemon.com
586	Entrenador_571	Apellido_571	1985-04-21	Kalos	7	52	500000571	entrenador571@pokemon.com
587	Entrenador_572	Apellido_572	1989-10-04	Alola	0	91	500000572	entrenador572@pokemon.com
588	Entrenador_573	Apellido_573	1987-07-02	Galar	8	97	500000573	entrenador573@pokemon.com
589	Entrenador_574	Apellido_574	2004-03-21	Kanto	1	81	500000574	entrenador574@pokemon.com
590	Entrenador_575	Apellido_575	1992-01-02	Kalos	3	7	500000575	entrenador575@pokemon.com
591	Entrenador_576	Apellido_576	2000-03-07	Johto	2	77	500000576	entrenador576@pokemon.com
592	Entrenador_577	Apellido_577	2001-08-30	Hoenn	7	30	500000577	entrenador577@pokemon.com
593	Entrenador_578	Apellido_578	1987-05-18	Johto	7	72	500000578	entrenador578@pokemon.com
594	Entrenador_579	Apellido_579	1986-05-18	Unova	5	48	500000579	entrenador579@pokemon.com
595	Entrenador_580	Apellido_580	1998-11-19	Johto	7	77	500000580	entrenador580@pokemon.com
596	Entrenador_581	Apellido_581	1991-04-01	Alola	6	8	500000581	entrenador581@pokemon.com
597	Entrenador_582	Apellido_582	1988-10-12	Galar	2	45	500000582	entrenador582@pokemon.com
598	Entrenador_583	Apellido_583	1997-01-01	Galar	4	92	500000583	entrenador583@pokemon.com
599	Entrenador_584	Apellido_584	1987-03-13	Alola	8	40	500000584	entrenador584@pokemon.com
600	Entrenador_585	Apellido_585	1999-04-09	Unova	7	71	500000585	entrenador585@pokemon.com
601	Entrenador_586	Apellido_586	2003-04-05	Hoenn	2	60	500000586	entrenador586@pokemon.com
602	Entrenador_587	Apellido_587	1986-10-03	Kanto	2	99	500000587	entrenador587@pokemon.com
603	Entrenador_588	Apellido_588	2004-01-09	Unova	1	86	500000588	entrenador588@pokemon.com
604	Entrenador_589	Apellido_589	1991-06-01	Kalos	4	76	500000589	entrenador589@pokemon.com
605	Entrenador_590	Apellido_590	1994-01-18	Hoenn	3	84	500000590	entrenador590@pokemon.com
606	Entrenador_591	Apellido_591	1989-07-06	Kalos	4	34	500000591	entrenador591@pokemon.com
607	Entrenador_592	Apellido_592	1994-11-01	Johto	4	16	500000592	entrenador592@pokemon.com
608	Entrenador_593	Apellido_593	1987-04-21	Kanto	8	44	500000593	entrenador593@pokemon.com
609	Entrenador_594	Apellido_594	1989-09-22	Sinnoh	4	71	500000594	entrenador594@pokemon.com
610	Entrenador_595	Apellido_595	2004-04-08	Kalos	2	28	500000595	entrenador595@pokemon.com
611	Entrenador_596	Apellido_596	1995-05-09	Johto	3	31	500000596	entrenador596@pokemon.com
612	Entrenador_597	Apellido_597	1989-07-21	Kanto	0	20	500000597	entrenador597@pokemon.com
613	Entrenador_598	Apellido_598	1994-02-13	Sinnoh	4	85	500000598	entrenador598@pokemon.com
614	Entrenador_599	Apellido_599	2002-04-25	Kalos	0	4	500000599	entrenador599@pokemon.com
615	Entrenador_600	Apellido_600	1995-01-21	Hoenn	2	55	500000600	entrenador600@pokemon.com
616	Entrenador_601	Apellido_601	1994-07-06	Unova	1	48	500000601	entrenador601@pokemon.com
617	Entrenador_602	Apellido_602	1998-04-27	Kanto	1	49	500000602	entrenador602@pokemon.com
618	Entrenador_603	Apellido_603	2001-09-01	Kanto	0	29	500000603	entrenador603@pokemon.com
619	Entrenador_604	Apellido_604	2000-12-15	Sinnoh	4	46	500000604	entrenador604@pokemon.com
620	Entrenador_605	Apellido_605	1990-11-05	Sinnoh	6	10	500000605	entrenador605@pokemon.com
621	Entrenador_606	Apellido_606	1989-03-12	Hoenn	7	60	500000606	entrenador606@pokemon.com
622	Entrenador_607	Apellido_607	1991-11-21	Johto	1	34	500000607	entrenador607@pokemon.com
623	Entrenador_608	Apellido_608	1991-10-31	Kanto	7	6	500000608	entrenador608@pokemon.com
624	Entrenador_609	Apellido_609	2004-01-28	Kalos	1	28	500000609	entrenador609@pokemon.com
625	Entrenador_610	Apellido_610	2003-01-17	Kalos	1	85	500000610	entrenador610@pokemon.com
626	Entrenador_611	Apellido_611	1998-01-14	Kalos	2	35	500000611	entrenador611@pokemon.com
627	Entrenador_612	Apellido_612	2001-04-14	Hoenn	8	44	500000612	entrenador612@pokemon.com
628	Entrenador_613	Apellido_613	1989-06-27	Alola	2	65	500000613	entrenador613@pokemon.com
629	Entrenador_614	Apellido_614	1985-10-22	Sinnoh	7	43	500000614	entrenador614@pokemon.com
630	Entrenador_615	Apellido_615	1995-02-04	Kanto	7	77	500000615	entrenador615@pokemon.com
631	Entrenador_616	Apellido_616	1990-05-03	Kalos	8	59	500000616	entrenador616@pokemon.com
632	Entrenador_617	Apellido_617	2003-01-25	Alola	3	95	500000617	entrenador617@pokemon.com
633	Entrenador_618	Apellido_618	1997-01-20	Hoenn	6	46	500000618	entrenador618@pokemon.com
634	Entrenador_619	Apellido_619	1988-08-27	Alola	1	64	500000619	entrenador619@pokemon.com
635	Entrenador_620	Apellido_620	2000-10-29	Sinnoh	7	40	500000620	entrenador620@pokemon.com
636	Entrenador_621	Apellido_621	1989-01-04	Alola	2	70	500000621	entrenador621@pokemon.com
637	Entrenador_622	Apellido_622	1990-02-09	Kalos	3	91	500000622	entrenador622@pokemon.com
638	Entrenador_623	Apellido_623	1996-12-09	Kalos	6	22	500000623	entrenador623@pokemon.com
639	Entrenador_624	Apellido_624	1992-10-19	Kalos	8	80	500000624	entrenador624@pokemon.com
640	Entrenador_625	Apellido_625	1996-08-03	Galar	0	30	500000625	entrenador625@pokemon.com
641	Entrenador_626	Apellido_626	1994-05-08	Galar	6	41	500000626	entrenador626@pokemon.com
642	Entrenador_627	Apellido_627	1989-11-23	Hoenn	7	32	500000627	entrenador627@pokemon.com
643	Entrenador_628	Apellido_628	1988-02-04	Kalos	2	56	500000628	entrenador628@pokemon.com
644	Entrenador_629	Apellido_629	1990-08-26	Sinnoh	4	14	500000629	entrenador629@pokemon.com
645	Entrenador_630	Apellido_630	1986-05-10	Kanto	5	55	500000630	entrenador630@pokemon.com
646	Entrenador_631	Apellido_631	1994-03-11	Alola	6	77	500000631	entrenador631@pokemon.com
647	Entrenador_632	Apellido_632	2004-06-17	Galar	5	94	500000632	entrenador632@pokemon.com
648	Entrenador_633	Apellido_633	1986-12-30	Sinnoh	3	61	500000633	entrenador633@pokemon.com
649	Entrenador_634	Apellido_634	1985-08-08	Johto	1	32	500000634	entrenador634@pokemon.com
650	Entrenador_635	Apellido_635	2000-09-03	Unova	3	68	500000635	entrenador635@pokemon.com
651	Entrenador_636	Apellido_636	1993-01-05	Alola	8	31	500000636	entrenador636@pokemon.com
652	Entrenador_637	Apellido_637	1986-07-01	Alola	7	24	500000637	entrenador637@pokemon.com
653	Entrenador_638	Apellido_638	1991-08-07	Hoenn	2	29	500000638	entrenador638@pokemon.com
654	Entrenador_639	Apellido_639	2003-08-12	Kalos	8	52	500000639	entrenador639@pokemon.com
655	Entrenador_640	Apellido_640	1997-08-04	Unova	3	81	500000640	entrenador640@pokemon.com
656	Entrenador_641	Apellido_641	2000-04-26	Kanto	5	45	500000641	entrenador641@pokemon.com
657	Entrenador_642	Apellido_642	1999-01-08	Hoenn	8	94	500000642	entrenador642@pokemon.com
658	Entrenador_643	Apellido_643	1985-01-30	Sinnoh	4	26	500000643	entrenador643@pokemon.com
659	Entrenador_644	Apellido_644	1997-01-01	Galar	2	38	500000644	entrenador644@pokemon.com
660	Entrenador_645	Apellido_645	2004-11-05	Alola	1	62	500000645	entrenador645@pokemon.com
661	Entrenador_646	Apellido_646	1987-05-09	Kalos	0	17	500000646	entrenador646@pokemon.com
662	Entrenador_647	Apellido_647	2003-12-11	Alola	7	54	500000647	entrenador647@pokemon.com
663	Entrenador_648	Apellido_648	1992-04-07	Galar	7	85	500000648	entrenador648@pokemon.com
664	Entrenador_649	Apellido_649	2004-07-15	Kanto	5	5	500000649	entrenador649@pokemon.com
665	Entrenador_650	Apellido_650	1985-09-26	Sinnoh	7	97	500000650	entrenador650@pokemon.com
666	Entrenador_651	Apellido_651	1988-06-15	Hoenn	4	44	500000651	entrenador651@pokemon.com
667	Entrenador_652	Apellido_652	2002-01-04	Hoenn	2	38	500000652	entrenador652@pokemon.com
668	Entrenador_653	Apellido_653	1991-07-12	Alola	5	67	500000653	entrenador653@pokemon.com
669	Entrenador_654	Apellido_654	2004-02-23	Hoenn	3	72	500000654	entrenador654@pokemon.com
670	Entrenador_655	Apellido_655	1995-05-03	Alola	2	12	500000655	entrenador655@pokemon.com
671	Entrenador_656	Apellido_656	1997-05-05	Sinnoh	3	79	500000656	entrenador656@pokemon.com
672	Entrenador_657	Apellido_657	1998-01-06	Unova	6	95	500000657	entrenador657@pokemon.com
673	Entrenador_658	Apellido_658	1994-03-23	Johto	8	34	500000658	entrenador658@pokemon.com
674	Entrenador_659	Apellido_659	2002-09-08	Galar	8	22	500000659	entrenador659@pokemon.com
675	Entrenador_660	Apellido_660	1992-01-25	Galar	1	63	500000660	entrenador660@pokemon.com
676	Entrenador_661	Apellido_661	1987-05-20	Johto	0	31	500000661	entrenador661@pokemon.com
677	Entrenador_662	Apellido_662	1986-09-03	Johto	3	4	500000662	entrenador662@pokemon.com
678	Entrenador_663	Apellido_663	1991-04-07	Alola	0	1	500000663	entrenador663@pokemon.com
679	Entrenador_664	Apellido_664	1994-10-15	Kanto	2	82	500000664	entrenador664@pokemon.com
680	Entrenador_665	Apellido_665	2003-11-15	Galar	3	30	500000665	entrenador665@pokemon.com
681	Entrenador_666	Apellido_666	1992-07-05	Alola	1	35	500000666	entrenador666@pokemon.com
682	Entrenador_667	Apellido_667	2001-12-27	Sinnoh	1	11	500000667	entrenador667@pokemon.com
683	Entrenador_668	Apellido_668	2003-02-28	Kalos	1	4	500000668	entrenador668@pokemon.com
684	Entrenador_669	Apellido_669	1991-05-01	Galar	0	26	500000669	entrenador669@pokemon.com
685	Entrenador_670	Apellido_670	1998-06-15	Sinnoh	8	20	500000670	entrenador670@pokemon.com
686	Entrenador_671	Apellido_671	1993-03-03	Alola	0	62	500000671	entrenador671@pokemon.com
687	Entrenador_672	Apellido_672	2000-03-19	Kanto	0	28	500000672	entrenador672@pokemon.com
688	Entrenador_673	Apellido_673	1991-02-21	Kanto	6	89	500000673	entrenador673@pokemon.com
689	Entrenador_674	Apellido_674	1991-08-15	Sinnoh	0	2	500000674	entrenador674@pokemon.com
690	Entrenador_675	Apellido_675	1985-10-20	Galar	3	59	500000675	entrenador675@pokemon.com
691	Entrenador_676	Apellido_676	1993-12-23	Johto	6	97	500000676	entrenador676@pokemon.com
692	Entrenador_677	Apellido_677	1999-10-26	Alola	4	39	500000677	entrenador677@pokemon.com
693	Entrenador_678	Apellido_678	1987-03-28	Unova	5	80	500000678	entrenador678@pokemon.com
694	Entrenador_679	Apellido_679	1986-09-06	Galar	1	58	500000679	entrenador679@pokemon.com
695	Entrenador_680	Apellido_680	1990-07-24	Kanto	4	68	500000680	entrenador680@pokemon.com
696	Entrenador_681	Apellido_681	1995-01-03	Alola	5	93	500000681	entrenador681@pokemon.com
697	Entrenador_682	Apellido_682	1991-02-21	Unova	0	55	500000682	entrenador682@pokemon.com
698	Entrenador_683	Apellido_683	1991-06-06	Alola	1	10	500000683	entrenador683@pokemon.com
699	Entrenador_684	Apellido_684	1990-03-24	Johto	1	39	500000684	entrenador684@pokemon.com
700	Entrenador_685	Apellido_685	1987-10-13	Alola	3	85	500000685	entrenador685@pokemon.com
701	Entrenador_686	Apellido_686	2003-09-03	Kalos	3	56	500000686	entrenador686@pokemon.com
702	Entrenador_687	Apellido_687	1986-08-04	Kanto	7	89	500000687	entrenador687@pokemon.com
703	Entrenador_688	Apellido_688	1995-08-09	Kanto	3	63	500000688	entrenador688@pokemon.com
704	Entrenador_689	Apellido_689	1985-10-14	Sinnoh	3	48	500000689	entrenador689@pokemon.com
705	Entrenador_690	Apellido_690	1991-08-24	Hoenn	2	15	500000690	entrenador690@pokemon.com
706	Entrenador_691	Apellido_691	1995-04-17	Galar	5	78	500000691	entrenador691@pokemon.com
707	Entrenador_692	Apellido_692	2001-06-10	Unova	2	13	500000692	entrenador692@pokemon.com
708	Entrenador_693	Apellido_693	1993-07-24	Galar	5	15	500000693	entrenador693@pokemon.com
709	Entrenador_694	Apellido_694	2001-07-23	Sinnoh	4	41	500000694	entrenador694@pokemon.com
710	Entrenador_695	Apellido_695	1999-07-06	Unova	7	68	500000695	entrenador695@pokemon.com
711	Entrenador_696	Apellido_696	1989-07-25	Galar	1	99	500000696	entrenador696@pokemon.com
712	Entrenador_697	Apellido_697	1992-06-23	Kanto	6	96	500000697	entrenador697@pokemon.com
713	Entrenador_698	Apellido_698	1988-10-08	Unova	8	70	500000698	entrenador698@pokemon.com
714	Entrenador_699	Apellido_699	1992-09-30	Galar	4	18	500000699	entrenador699@pokemon.com
715	Entrenador_700	Apellido_700	1991-11-04	Sinnoh	3	22	500000700	entrenador700@pokemon.com
716	Entrenador_701	Apellido_701	1990-10-11	Sinnoh	7	73	500000701	entrenador701@pokemon.com
717	Entrenador_702	Apellido_702	1997-11-23	Unova	1	33	500000702	entrenador702@pokemon.com
718	Entrenador_703	Apellido_703	2004-05-24	Sinnoh	7	81	500000703	entrenador703@pokemon.com
719	Entrenador_704	Apellido_704	1985-08-17	Galar	2	88	500000704	entrenador704@pokemon.com
720	Entrenador_705	Apellido_705	1999-09-02	Johto	2	32	500000705	entrenador705@pokemon.com
721	Entrenador_706	Apellido_706	2000-03-06	Kalos	2	67	500000706	entrenador706@pokemon.com
722	Entrenador_707	Apellido_707	1989-03-14	Kanto	2	89	500000707	entrenador707@pokemon.com
723	Entrenador_708	Apellido_708	1989-12-16	Hoenn	8	56	500000708	entrenador708@pokemon.com
724	Entrenador_709	Apellido_709	1988-09-25	Sinnoh	6	99	500000709	entrenador709@pokemon.com
725	Entrenador_710	Apellido_710	1985-06-23	Sinnoh	4	17	500000710	entrenador710@pokemon.com
726	Entrenador_711	Apellido_711	2002-03-07	Kanto	1	62	500000711	entrenador711@pokemon.com
727	Entrenador_712	Apellido_712	1990-03-23	Alola	0	50	500000712	entrenador712@pokemon.com
728	Entrenador_713	Apellido_713	2001-11-18	Johto	1	61	500000713	entrenador713@pokemon.com
729	Entrenador_714	Apellido_714	1998-09-05	Kanto	1	56	500000714	entrenador714@pokemon.com
730	Entrenador_715	Apellido_715	1987-01-12	Kanto	1	37	500000715	entrenador715@pokemon.com
731	Entrenador_716	Apellido_716	2000-08-28	Alola	3	3	500000716	entrenador716@pokemon.com
732	Entrenador_717	Apellido_717	2003-03-14	Alola	2	25	500000717	entrenador717@pokemon.com
733	Entrenador_718	Apellido_718	1997-02-07	Galar	7	48	500000718	entrenador718@pokemon.com
734	Entrenador_719	Apellido_719	1986-10-24	Sinnoh	8	26	500000719	entrenador719@pokemon.com
735	Entrenador_720	Apellido_720	1994-01-12	Galar	3	1	500000720	entrenador720@pokemon.com
736	Entrenador_721	Apellido_721	2000-10-27	Alola	0	94	500000721	entrenador721@pokemon.com
737	Entrenador_722	Apellido_722	1993-08-02	Sinnoh	8	70	500000722	entrenador722@pokemon.com
738	Entrenador_723	Apellido_723	1995-07-16	Sinnoh	7	40	500000723	entrenador723@pokemon.com
739	Entrenador_724	Apellido_724	2001-10-19	Unova	7	63	500000724	entrenador724@pokemon.com
740	Entrenador_725	Apellido_725	1997-07-12	Galar	7	1	500000725	entrenador725@pokemon.com
741	Entrenador_726	Apellido_726	1985-01-15	Alola	2	38	500000726	entrenador726@pokemon.com
742	Entrenador_727	Apellido_727	1987-02-12	Unova	3	56	500000727	entrenador727@pokemon.com
743	Entrenador_728	Apellido_728	1994-04-07	Hoenn	8	15	500000728	entrenador728@pokemon.com
744	Entrenador_729	Apellido_729	1990-01-11	Galar	0	71	500000729	entrenador729@pokemon.com
745	Entrenador_730	Apellido_730	1989-02-28	Sinnoh	8	30	500000730	entrenador730@pokemon.com
746	Entrenador_731	Apellido_731	1993-10-21	Unova	8	53	500000731	entrenador731@pokemon.com
747	Entrenador_732	Apellido_732	1990-02-07	Kanto	4	34	500000732	entrenador732@pokemon.com
748	Entrenador_733	Apellido_733	1987-05-16	Unova	6	3	500000733	entrenador733@pokemon.com
749	Entrenador_734	Apellido_734	1985-11-26	Unova	1	31	500000734	entrenador734@pokemon.com
750	Entrenador_735	Apellido_735	1987-04-28	Johto	0	53	500000735	entrenador735@pokemon.com
751	Entrenador_736	Apellido_736	1990-06-20	Hoenn	6	1	500000736	entrenador736@pokemon.com
752	Entrenador_737	Apellido_737	1989-11-03	Hoenn	2	65	500000737	entrenador737@pokemon.com
753	Entrenador_738	Apellido_738	1991-01-25	Alola	5	32	500000738	entrenador738@pokemon.com
754	Entrenador_739	Apellido_739	1993-03-11	Galar	3	97	500000739	entrenador739@pokemon.com
755	Entrenador_740	Apellido_740	1996-04-24	Unova	5	27	500000740	entrenador740@pokemon.com
756	Entrenador_741	Apellido_741	1994-07-27	Kanto	4	77	500000741	entrenador741@pokemon.com
757	Entrenador_742	Apellido_742	1995-04-25	Unova	6	43	500000742	entrenador742@pokemon.com
758	Entrenador_743	Apellido_743	2000-08-27	Kalos	2	29	500000743	entrenador743@pokemon.com
759	Entrenador_744	Apellido_744	1987-05-21	Galar	4	1	500000744	entrenador744@pokemon.com
760	Entrenador_745	Apellido_745	2004-02-07	Unova	2	38	500000745	entrenador745@pokemon.com
761	Entrenador_746	Apellido_746	1999-07-01	Kanto	4	53	500000746	entrenador746@pokemon.com
762	Entrenador_747	Apellido_747	1989-08-27	Hoenn	0	51	500000747	entrenador747@pokemon.com
763	Entrenador_748	Apellido_748	1994-01-13	Galar	7	80	500000748	entrenador748@pokemon.com
764	Entrenador_749	Apellido_749	1993-02-23	Johto	0	45	500000749	entrenador749@pokemon.com
765	Entrenador_750	Apellido_750	1995-08-14	Johto	4	78	500000750	entrenador750@pokemon.com
766	Entrenador_751	Apellido_751	2000-10-16	Unova	4	50	500000751	entrenador751@pokemon.com
767	Entrenador_752	Apellido_752	1997-09-21	Kalos	1	36	500000752	entrenador752@pokemon.com
768	Entrenador_753	Apellido_753	2002-09-27	Kalos	5	97	500000753	entrenador753@pokemon.com
769	Entrenador_754	Apellido_754	1998-01-06	Johto	5	98	500000754	entrenador754@pokemon.com
770	Entrenador_755	Apellido_755	2000-09-14	Sinnoh	2	94	500000755	entrenador755@pokemon.com
771	Entrenador_756	Apellido_756	1987-09-22	Unova	5	73	500000756	entrenador756@pokemon.com
772	Entrenador_757	Apellido_757	1990-06-21	Alola	1	30	500000757	entrenador757@pokemon.com
773	Entrenador_758	Apellido_758	1985-11-05	Galar	7	28	500000758	entrenador758@pokemon.com
774	Entrenador_759	Apellido_759	1985-11-17	Kanto	4	24	500000759	entrenador759@pokemon.com
775	Entrenador_760	Apellido_760	1992-04-21	Sinnoh	8	91	500000760	entrenador760@pokemon.com
776	Entrenador_761	Apellido_761	1998-08-12	Johto	6	76	500000761	entrenador761@pokemon.com
777	Entrenador_762	Apellido_762	1988-08-14	Hoenn	5	17	500000762	entrenador762@pokemon.com
778	Entrenador_763	Apellido_763	1985-06-29	Sinnoh	0	48	500000763	entrenador763@pokemon.com
779	Entrenador_764	Apellido_764	1995-10-28	Alola	6	38	500000764	entrenador764@pokemon.com
780	Entrenador_765	Apellido_765	1986-10-05	Unova	2	88	500000765	entrenador765@pokemon.com
781	Entrenador_766	Apellido_766	2004-05-07	Kalos	8	12	500000766	entrenador766@pokemon.com
782	Entrenador_767	Apellido_767	1990-11-30	Kalos	2	55	500000767	entrenador767@pokemon.com
783	Entrenador_768	Apellido_768	1987-11-14	Hoenn	1	86	500000768	entrenador768@pokemon.com
784	Entrenador_769	Apellido_769	1997-06-26	Unova	2	93	500000769	entrenador769@pokemon.com
785	Entrenador_770	Apellido_770	1997-07-02	Alola	1	92	500000770	entrenador770@pokemon.com
786	Entrenador_771	Apellido_771	1998-03-29	Kalos	4	96	500000771	entrenador771@pokemon.com
787	Entrenador_772	Apellido_772	1993-09-02	Sinnoh	5	11	500000772	entrenador772@pokemon.com
788	Entrenador_773	Apellido_773	1996-06-25	Kalos	2	80	500000773	entrenador773@pokemon.com
789	Entrenador_774	Apellido_774	1996-01-15	Alola	7	7	500000774	entrenador774@pokemon.com
790	Entrenador_775	Apellido_775	1988-04-23	Sinnoh	3	92	500000775	entrenador775@pokemon.com
791	Entrenador_776	Apellido_776	1993-06-21	Alola	6	96	500000776	entrenador776@pokemon.com
792	Entrenador_777	Apellido_777	1996-09-16	Unova	1	26	500000777	entrenador777@pokemon.com
793	Entrenador_778	Apellido_778	2003-04-28	Kanto	0	75	500000778	entrenador778@pokemon.com
794	Entrenador_779	Apellido_779	1993-06-01	Hoenn	7	32	500000779	entrenador779@pokemon.com
795	Entrenador_780	Apellido_780	1991-12-28	Kanto	6	61	500000780	entrenador780@pokemon.com
796	Entrenador_781	Apellido_781	1987-01-03	Kanto	1	53	500000781	entrenador781@pokemon.com
797	Entrenador_782	Apellido_782	1997-01-12	Unova	4	85	500000782	entrenador782@pokemon.com
798	Entrenador_783	Apellido_783	1992-02-15	Hoenn	1	21	500000783	entrenador783@pokemon.com
799	Entrenador_784	Apellido_784	2002-07-22	Unova	1	56	500000784	entrenador784@pokemon.com
800	Entrenador_785	Apellido_785	1998-02-17	Alola	1	53	500000785	entrenador785@pokemon.com
801	Entrenador_786	Apellido_786	1993-08-10	Galar	0	85	500000786	entrenador786@pokemon.com
802	Entrenador_787	Apellido_787	1994-05-25	Kanto	7	11	500000787	entrenador787@pokemon.com
803	Entrenador_788	Apellido_788	1996-07-24	Galar	4	88	500000788	entrenador788@pokemon.com
804	Entrenador_789	Apellido_789	1996-09-29	Hoenn	6	75	500000789	entrenador789@pokemon.com
805	Entrenador_790	Apellido_790	1989-08-17	Hoenn	7	53	500000790	entrenador790@pokemon.com
806	Entrenador_791	Apellido_791	1992-08-04	Kalos	6	71	500000791	entrenador791@pokemon.com
807	Entrenador_792	Apellido_792	1989-05-14	Sinnoh	2	50	500000792	entrenador792@pokemon.com
808	Entrenador_793	Apellido_793	1999-12-05	Galar	8	42	500000793	entrenador793@pokemon.com
809	Entrenador_794	Apellido_794	1990-12-18	Kanto	3	58	500000794	entrenador794@pokemon.com
810	Entrenador_795	Apellido_795	1997-04-05	Unova	6	42	500000795	entrenador795@pokemon.com
811	Entrenador_796	Apellido_796	1999-03-06	Hoenn	0	5	500000796	entrenador796@pokemon.com
812	Entrenador_797	Apellido_797	1990-12-12	Kalos	4	69	500000797	entrenador797@pokemon.com
813	Entrenador_798	Apellido_798	1989-12-25	Hoenn	7	3	500000798	entrenador798@pokemon.com
814	Entrenador_799	Apellido_799	1997-10-25	Galar	1	21	500000799	entrenador799@pokemon.com
815	Entrenador_800	Apellido_800	1990-05-11	Kalos	5	62	500000800	entrenador800@pokemon.com
816	Entrenador_801	Apellido_801	1986-04-15	Sinnoh	6	99	500000801	entrenador801@pokemon.com
817	Entrenador_802	Apellido_802	1987-07-02	Johto	3	10	500000802	entrenador802@pokemon.com
818	Entrenador_803	Apellido_803	1992-05-01	Hoenn	8	97	500000803	entrenador803@pokemon.com
819	Entrenador_804	Apellido_804	1997-09-03	Sinnoh	5	75	500000804	entrenador804@pokemon.com
820	Entrenador_805	Apellido_805	1985-01-27	Hoenn	0	20	500000805	entrenador805@pokemon.com
821	Entrenador_806	Apellido_806	1999-06-11	Johto	1	72	500000806	entrenador806@pokemon.com
822	Entrenador_807	Apellido_807	1989-03-18	Johto	8	49	500000807	entrenador807@pokemon.com
823	Entrenador_808	Apellido_808	1992-05-18	Hoenn	2	63	500000808	entrenador808@pokemon.com
824	Entrenador_809	Apellido_809	1994-02-15	Alola	5	1	500000809	entrenador809@pokemon.com
825	Entrenador_810	Apellido_810	1994-05-07	Alola	6	64	500000810	entrenador810@pokemon.com
826	Entrenador_811	Apellido_811	2001-02-28	Galar	7	26	500000811	entrenador811@pokemon.com
827	Entrenador_812	Apellido_812	2000-11-27	Kalos	2	26	500000812	entrenador812@pokemon.com
828	Entrenador_813	Apellido_813	1995-12-07	Galar	5	87	500000813	entrenador813@pokemon.com
829	Entrenador_814	Apellido_814	1989-06-05	Sinnoh	8	80	500000814	entrenador814@pokemon.com
830	Entrenador_815	Apellido_815	2000-12-29	Kalos	7	27	500000815	entrenador815@pokemon.com
831	Entrenador_816	Apellido_816	1990-06-21	Hoenn	2	21	500000816	entrenador816@pokemon.com
832	Entrenador_817	Apellido_817	1999-06-06	Unova	4	82	500000817	entrenador817@pokemon.com
833	Entrenador_818	Apellido_818	1999-11-21	Unova	2	36	500000818	entrenador818@pokemon.com
834	Entrenador_819	Apellido_819	1993-11-23	Galar	2	3	500000819	entrenador819@pokemon.com
835	Entrenador_820	Apellido_820	1995-02-15	Unova	4	23	500000820	entrenador820@pokemon.com
836	Entrenador_821	Apellido_821	1996-12-13	Kalos	6	41	500000821	entrenador821@pokemon.com
837	Entrenador_822	Apellido_822	1992-12-30	Alola	3	61	500000822	entrenador822@pokemon.com
838	Entrenador_823	Apellido_823	1999-10-11	Johto	6	76	500000823	entrenador823@pokemon.com
839	Entrenador_824	Apellido_824	2000-07-01	Galar	8	79	500000824	entrenador824@pokemon.com
840	Entrenador_825	Apellido_825	1986-04-26	Unova	1	31	500000825	entrenador825@pokemon.com
841	Entrenador_826	Apellido_826	1992-11-06	Kalos	7	52	500000826	entrenador826@pokemon.com
842	Entrenador_827	Apellido_827	1988-04-26	Unova	4	26	500000827	entrenador827@pokemon.com
843	Entrenador_828	Apellido_828	1985-05-27	Galar	8	23	500000828	entrenador828@pokemon.com
844	Entrenador_829	Apellido_829	1992-05-24	Alola	0	63	500000829	entrenador829@pokemon.com
845	Entrenador_830	Apellido_830	1993-10-07	Kanto	3	70	500000830	entrenador830@pokemon.com
846	Entrenador_831	Apellido_831	2003-04-11	Unova	4	59	500000831	entrenador831@pokemon.com
847	Entrenador_832	Apellido_832	2004-10-10	Unova	0	68	500000832	entrenador832@pokemon.com
848	Entrenador_833	Apellido_833	1998-08-10	Sinnoh	3	62	500000833	entrenador833@pokemon.com
849	Entrenador_834	Apellido_834	1992-08-26	Kalos	5	28	500000834	entrenador834@pokemon.com
850	Entrenador_835	Apellido_835	1999-08-15	Unova	4	35	500000835	entrenador835@pokemon.com
851	Entrenador_836	Apellido_836	1989-11-03	Galar	3	73	500000836	entrenador836@pokemon.com
852	Entrenador_837	Apellido_837	1989-03-25	Hoenn	4	7	500000837	entrenador837@pokemon.com
853	Entrenador_838	Apellido_838	1997-02-10	Unova	0	66	500000838	entrenador838@pokemon.com
854	Entrenador_839	Apellido_839	1992-02-23	Unova	1	83	500000839	entrenador839@pokemon.com
855	Entrenador_840	Apellido_840	1997-08-02	Kanto	4	32	500000840	entrenador840@pokemon.com
856	Entrenador_841	Apellido_841	2003-09-12	Sinnoh	2	11	500000841	entrenador841@pokemon.com
857	Entrenador_842	Apellido_842	2003-12-01	Johto	6	39	500000842	entrenador842@pokemon.com
858	Entrenador_843	Apellido_843	1987-10-18	Kanto	3	1	500000843	entrenador843@pokemon.com
859	Entrenador_844	Apellido_844	1993-06-02	Sinnoh	0	76	500000844	entrenador844@pokemon.com
860	Entrenador_845	Apellido_845	1998-12-03	Johto	1	53	500000845	entrenador845@pokemon.com
861	Entrenador_846	Apellido_846	2000-12-26	Unova	6	2	500000846	entrenador846@pokemon.com
862	Entrenador_847	Apellido_847	1987-06-01	Hoenn	5	67	500000847	entrenador847@pokemon.com
863	Entrenador_848	Apellido_848	2002-07-22	Kanto	7	61	500000848	entrenador848@pokemon.com
864	Entrenador_849	Apellido_849	1999-01-15	Kalos	1	63	500000849	entrenador849@pokemon.com
865	Entrenador_850	Apellido_850	1991-05-21	Sinnoh	1	7	500000850	entrenador850@pokemon.com
866	Entrenador_851	Apellido_851	1998-04-13	Johto	8	21	500000851	entrenador851@pokemon.com
867	Entrenador_852	Apellido_852	1986-06-19	Kanto	4	18	500000852	entrenador852@pokemon.com
868	Entrenador_853	Apellido_853	1985-08-18	Kalos	1	55	500000853	entrenador853@pokemon.com
869	Entrenador_854	Apellido_854	2004-04-25	Unova	0	9	500000854	entrenador854@pokemon.com
870	Entrenador_855	Apellido_855	1989-03-30	Alola	0	73	500000855	entrenador855@pokemon.com
871	Entrenador_856	Apellido_856	1991-10-04	Sinnoh	1	30	500000856	entrenador856@pokemon.com
872	Entrenador_857	Apellido_857	1987-08-19	Sinnoh	2	42	500000857	entrenador857@pokemon.com
873	Entrenador_858	Apellido_858	2002-04-22	Alola	0	78	500000858	entrenador858@pokemon.com
874	Entrenador_859	Apellido_859	1989-02-06	Johto	2	63	500000859	entrenador859@pokemon.com
875	Entrenador_860	Apellido_860	1991-12-07	Hoenn	5	87	500000860	entrenador860@pokemon.com
876	Entrenador_861	Apellido_861	2003-11-21	Kanto	2	36	500000861	entrenador861@pokemon.com
877	Entrenador_862	Apellido_862	2004-02-13	Kalos	2	47	500000862	entrenador862@pokemon.com
878	Entrenador_863	Apellido_863	2000-04-11	Sinnoh	4	86	500000863	entrenador863@pokemon.com
879	Entrenador_864	Apellido_864	2001-04-09	Sinnoh	6	52	500000864	entrenador864@pokemon.com
880	Entrenador_865	Apellido_865	1986-07-12	Kalos	8	25	500000865	entrenador865@pokemon.com
881	Entrenador_866	Apellido_866	1996-04-15	Alola	3	29	500000866	entrenador866@pokemon.com
882	Entrenador_867	Apellido_867	2001-05-22	Kalos	8	31	500000867	entrenador867@pokemon.com
883	Entrenador_868	Apellido_868	1991-11-23	Alola	1	2	500000868	entrenador868@pokemon.com
884	Entrenador_869	Apellido_869	1997-05-19	Alola	7	59	500000869	entrenador869@pokemon.com
885	Entrenador_870	Apellido_870	1989-08-24	Kalos	5	54	500000870	entrenador870@pokemon.com
886	Entrenador_871	Apellido_871	1996-06-04	Galar	8	78	500000871	entrenador871@pokemon.com
887	Entrenador_872	Apellido_872	1986-06-07	Alola	6	62	500000872	entrenador872@pokemon.com
888	Entrenador_873	Apellido_873	1992-03-14	Kanto	4	99	500000873	entrenador873@pokemon.com
889	Entrenador_874	Apellido_874	1992-02-17	Galar	6	70	500000874	entrenador874@pokemon.com
890	Entrenador_875	Apellido_875	2003-09-22	Galar	0	63	500000875	entrenador875@pokemon.com
891	Entrenador_876	Apellido_876	1990-04-18	Kalos	2	80	500000876	entrenador876@pokemon.com
892	Entrenador_877	Apellido_877	2001-05-13	Kalos	6	8	500000877	entrenador877@pokemon.com
893	Entrenador_878	Apellido_878	1999-05-19	Kalos	6	60	500000878	entrenador878@pokemon.com
894	Entrenador_879	Apellido_879	1988-08-28	Unova	8	32	500000879	entrenador879@pokemon.com
895	Entrenador_880	Apellido_880	1995-03-11	Sinnoh	3	81	500000880	entrenador880@pokemon.com
896	Entrenador_881	Apellido_881	1985-11-03	Unova	0	48	500000881	entrenador881@pokemon.com
897	Entrenador_882	Apellido_882	1994-10-28	Kalos	4	68	500000882	entrenador882@pokemon.com
898	Entrenador_883	Apellido_883	1996-02-07	Sinnoh	3	72	500000883	entrenador883@pokemon.com
899	Entrenador_884	Apellido_884	1998-10-17	Kanto	6	52	500000884	entrenador884@pokemon.com
900	Entrenador_885	Apellido_885	2004-11-18	Unova	7	91	500000885	entrenador885@pokemon.com
901	Entrenador_886	Apellido_886	1990-06-20	Unova	2	22	500000886	entrenador886@pokemon.com
902	Entrenador_887	Apellido_887	1985-11-03	Sinnoh	1	1	500000887	entrenador887@pokemon.com
903	Entrenador_888	Apellido_888	1993-03-27	Hoenn	0	17	500000888	entrenador888@pokemon.com
904	Entrenador_889	Apellido_889	2003-10-03	Kanto	4	14	500000889	entrenador889@pokemon.com
905	Entrenador_890	Apellido_890	2000-06-01	Hoenn	8	17	500000890	entrenador890@pokemon.com
906	Entrenador_891	Apellido_891	1989-09-25	Hoenn	5	22	500000891	entrenador891@pokemon.com
907	Entrenador_892	Apellido_892	2001-07-20	Johto	6	97	500000892	entrenador892@pokemon.com
908	Entrenador_893	Apellido_893	2004-10-28	Kalos	3	15	500000893	entrenador893@pokemon.com
909	Entrenador_894	Apellido_894	1997-07-03	Alola	7	98	500000894	entrenador894@pokemon.com
910	Entrenador_895	Apellido_895	1985-11-14	Sinnoh	4	93	500000895	entrenador895@pokemon.com
911	Entrenador_896	Apellido_896	1995-01-05	Kalos	4	83	500000896	entrenador896@pokemon.com
912	Entrenador_897	Apellido_897	1996-12-16	Sinnoh	1	28	500000897	entrenador897@pokemon.com
913	Entrenador_898	Apellido_898	1998-05-08	Alola	4	19	500000898	entrenador898@pokemon.com
914	Entrenador_899	Apellido_899	1989-11-26	Kalos	7	49	500000899	entrenador899@pokemon.com
915	Entrenador_900	Apellido_900	1996-07-15	Kalos	5	38	500000900	entrenador900@pokemon.com
916	Entrenador_901	Apellido_901	1992-05-19	Sinnoh	8	59	500000901	entrenador901@pokemon.com
917	Entrenador_902	Apellido_902	1986-03-05	Kanto	2	51	500000902	entrenador902@pokemon.com
918	Entrenador_903	Apellido_903	1995-11-12	Sinnoh	0	35	500000903	entrenador903@pokemon.com
919	Entrenador_904	Apellido_904	2001-12-26	Sinnoh	4	28	500000904	entrenador904@pokemon.com
920	Entrenador_905	Apellido_905	1998-06-05	Galar	2	30	500000905	entrenador905@pokemon.com
921	Entrenador_906	Apellido_906	1985-03-12	Johto	6	96	500000906	entrenador906@pokemon.com
922	Entrenador_907	Apellido_907	1995-02-21	Kanto	8	47	500000907	entrenador907@pokemon.com
923	Entrenador_908	Apellido_908	2004-11-01	Unova	6	48	500000908	entrenador908@pokemon.com
924	Entrenador_909	Apellido_909	1994-10-24	Hoenn	4	8	500000909	entrenador909@pokemon.com
925	Entrenador_910	Apellido_910	1996-06-22	Unova	2	88	500000910	entrenador910@pokemon.com
926	Entrenador_911	Apellido_911	2003-07-30	Alola	8	56	500000911	entrenador911@pokemon.com
927	Entrenador_912	Apellido_912	2000-11-05	Hoenn	8	4	500000912	entrenador912@pokemon.com
928	Entrenador_913	Apellido_913	2003-11-16	Hoenn	1	90	500000913	entrenador913@pokemon.com
929	Entrenador_914	Apellido_914	1987-04-26	Hoenn	7	42	500000914	entrenador914@pokemon.com
930	Entrenador_915	Apellido_915	2001-06-17	Galar	0	14	500000915	entrenador915@pokemon.com
931	Entrenador_916	Apellido_916	1987-08-03	Alola	8	88	500000916	entrenador916@pokemon.com
932	Entrenador_917	Apellido_917	2003-02-06	Johto	7	62	500000917	entrenador917@pokemon.com
933	Entrenador_918	Apellido_918	1985-02-15	Kanto	0	71	500000918	entrenador918@pokemon.com
934	Entrenador_919	Apellido_919	1991-11-27	Unova	8	5	500000919	entrenador919@pokemon.com
935	Entrenador_920	Apellido_920	1990-02-22	Galar	1	86	500000920	entrenador920@pokemon.com
936	Entrenador_921	Apellido_921	1992-05-24	Kalos	5	68	500000921	entrenador921@pokemon.com
937	Entrenador_922	Apellido_922	1996-04-01	Alola	7	10	500000922	entrenador922@pokemon.com
938	Entrenador_923	Apellido_923	2003-09-19	Hoenn	3	24	500000923	entrenador923@pokemon.com
939	Entrenador_924	Apellido_924	1986-11-14	Hoenn	6	82	500000924	entrenador924@pokemon.com
940	Entrenador_925	Apellido_925	1997-12-11	Hoenn	6	67	500000925	entrenador925@pokemon.com
941	Entrenador_926	Apellido_926	2001-12-01	Galar	0	81	500000926	entrenador926@pokemon.com
942	Entrenador_927	Apellido_927	1990-10-09	Hoenn	8	78	500000927	entrenador927@pokemon.com
943	Entrenador_928	Apellido_928	1990-10-13	Sinnoh	6	55	500000928	entrenador928@pokemon.com
944	Entrenador_929	Apellido_929	1998-08-07	Galar	7	63	500000929	entrenador929@pokemon.com
945	Entrenador_930	Apellido_930	1994-01-02	Hoenn	6	88	500000930	entrenador930@pokemon.com
946	Entrenador_931	Apellido_931	2000-10-17	Kalos	3	1	500000931	entrenador931@pokemon.com
947	Entrenador_932	Apellido_932	1985-03-28	Kanto	0	95	500000932	entrenador932@pokemon.com
948	Entrenador_933	Apellido_933	2004-09-29	Sinnoh	6	23	500000933	entrenador933@pokemon.com
949	Entrenador_934	Apellido_934	1985-02-14	Alola	5	65	500000934	entrenador934@pokemon.com
950	Entrenador_935	Apellido_935	1986-12-13	Kalos	3	97	500000935	entrenador935@pokemon.com
951	Entrenador_936	Apellido_936	1988-05-13	Hoenn	0	82	500000936	entrenador936@pokemon.com
952	Entrenador_937	Apellido_937	1988-05-11	Galar	8	14	500000937	entrenador937@pokemon.com
953	Entrenador_938	Apellido_938	1995-07-20	Kalos	7	37	500000938	entrenador938@pokemon.com
954	Entrenador_939	Apellido_939	2001-10-02	Unova	8	44	500000939	entrenador939@pokemon.com
955	Entrenador_940	Apellido_940	1986-09-28	Galar	4	9	500000940	entrenador940@pokemon.com
956	Entrenador_941	Apellido_941	1999-03-13	Sinnoh	7	16	500000941	entrenador941@pokemon.com
957	Entrenador_942	Apellido_942	1988-11-01	Sinnoh	7	9	500000942	entrenador942@pokemon.com
958	Entrenador_943	Apellido_943	1989-02-01	Galar	8	94	500000943	entrenador943@pokemon.com
959	Entrenador_944	Apellido_944	2003-01-11	Kalos	3	78	500000944	entrenador944@pokemon.com
960	Entrenador_945	Apellido_945	1986-05-17	Unova	0	42	500000945	entrenador945@pokemon.com
961	Entrenador_946	Apellido_946	1993-12-31	Sinnoh	4	90	500000946	entrenador946@pokemon.com
962	Entrenador_947	Apellido_947	1994-08-22	Johto	6	19	500000947	entrenador947@pokemon.com
963	Entrenador_948	Apellido_948	1991-09-29	Alola	4	11	500000948	entrenador948@pokemon.com
964	Entrenador_949	Apellido_949	1987-10-06	Johto	6	88	500000949	entrenador949@pokemon.com
965	Entrenador_950	Apellido_950	1996-11-01	Unova	6	75	500000950	entrenador950@pokemon.com
966	Entrenador_951	Apellido_951	2004-01-26	Johto	3	17	500000951	entrenador951@pokemon.com
967	Entrenador_952	Apellido_952	1999-01-23	Sinnoh	3	63	500000952	entrenador952@pokemon.com
968	Entrenador_953	Apellido_953	1994-09-26	Sinnoh	4	19	500000953	entrenador953@pokemon.com
969	Entrenador_954	Apellido_954	1997-04-30	Alola	6	8	500000954	entrenador954@pokemon.com
970	Entrenador_955	Apellido_955	1989-02-05	Galar	3	47	500000955	entrenador955@pokemon.com
971	Entrenador_956	Apellido_956	1998-10-04	Sinnoh	5	14	500000956	entrenador956@pokemon.com
972	Entrenador_957	Apellido_957	2004-11-14	Kalos	6	72	500000957	entrenador957@pokemon.com
973	Entrenador_958	Apellido_958	1999-02-26	Johto	5	69	500000958	entrenador958@pokemon.com
974	Entrenador_959	Apellido_959	2001-05-30	Unova	0	26	500000959	entrenador959@pokemon.com
975	Entrenador_960	Apellido_960	2002-05-02	Hoenn	6	45	500000960	entrenador960@pokemon.com
976	Entrenador_961	Apellido_961	1991-12-06	Sinnoh	0	32	500000961	entrenador961@pokemon.com
977	Entrenador_962	Apellido_962	1999-08-18	Kanto	0	62	500000962	entrenador962@pokemon.com
978	Entrenador_963	Apellido_963	1989-12-24	Alola	2	62	500000963	entrenador963@pokemon.com
979	Entrenador_964	Apellido_964	1985-07-02	Johto	3	73	500000964	entrenador964@pokemon.com
980	Entrenador_965	Apellido_965	1987-10-12	Alola	8	22	500000965	entrenador965@pokemon.com
981	Entrenador_966	Apellido_966	1988-06-27	Kalos	0	98	500000966	entrenador966@pokemon.com
982	Entrenador_967	Apellido_967	1993-06-21	Unova	4	44	500000967	entrenador967@pokemon.com
983	Entrenador_968	Apellido_968	2001-08-08	Johto	3	75	500000968	entrenador968@pokemon.com
984	Entrenador_969	Apellido_969	2004-08-02	Sinnoh	1	58	500000969	entrenador969@pokemon.com
985	Entrenador_970	Apellido_970	2002-06-06	Johto	0	51	500000970	entrenador970@pokemon.com
986	Entrenador_971	Apellido_971	1994-10-15	Sinnoh	7	87	500000971	entrenador971@pokemon.com
987	Entrenador_972	Apellido_972	2001-06-02	Sinnoh	5	44	500000972	entrenador972@pokemon.com
988	Entrenador_973	Apellido_973	1992-09-15	Kalos	1	62	500000973	entrenador973@pokemon.com
989	Entrenador_974	Apellido_974	2002-06-19	Hoenn	7	14	500000974	entrenador974@pokemon.com
990	Entrenador_975	Apellido_975	1993-11-29	Hoenn	1	97	500000975	entrenador975@pokemon.com
991	Entrenador_976	Apellido_976	1992-04-14	Galar	6	97	500000976	entrenador976@pokemon.com
992	Entrenador_977	Apellido_977	1998-02-03	Galar	3	43	500000977	entrenador977@pokemon.com
993	Entrenador_978	Apellido_978	2004-03-13	Alola	8	58	500000978	entrenador978@pokemon.com
994	Entrenador_979	Apellido_979	2003-06-24	Galar	6	23	500000979	entrenador979@pokemon.com
995	Entrenador_980	Apellido_980	1994-01-16	Kalos	1	44	500000980	entrenador980@pokemon.com
996	Entrenador_981	Apellido_981	1987-01-23	Kalos	1	88	500000981	entrenador981@pokemon.com
997	Entrenador_982	Apellido_982	2001-12-28	Kalos	7	95	500000982	entrenador982@pokemon.com
998	Entrenador_983	Apellido_983	1997-03-10	Hoenn	0	24	500000983	entrenador983@pokemon.com
999	Entrenador_984	Apellido_984	1994-03-17	Hoenn	7	38	500000984	entrenador984@pokemon.com
1000	Entrenador_985	Apellido_985	2003-12-27	Unova	7	41	500000985	entrenador985@pokemon.com
1001	Entrenador_986	Apellido_986	1990-01-08	Hoenn	4	23	500000986	entrenador986@pokemon.com
1002	Entrenador_987	Apellido_987	1996-02-23	Sinnoh	0	80	500000987	entrenador987@pokemon.com
1003	Entrenador_988	Apellido_988	1992-05-29	Alola	1	74	500000988	entrenador988@pokemon.com
1004	Entrenador_989	Apellido_989	2001-07-20	Alola	1	4	500000989	entrenador989@pokemon.com
1005	Entrenador_990	Apellido_990	2000-01-16	Alola	1	11	500000990	entrenador990@pokemon.com
1006	Entrenador_991	Apellido_991	1989-01-13	Kalos	0	90	500000991	entrenador991@pokemon.com
1007	Entrenador_992	Apellido_992	2000-06-20	Sinnoh	2	49	500000992	entrenador992@pokemon.com
1008	Entrenador_993	Apellido_993	1999-10-25	Hoenn	8	50	500000993	entrenador993@pokemon.com
1009	Entrenador_994	Apellido_994	1998-03-05	Alola	2	7	500000994	entrenador994@pokemon.com
1010	Entrenador_995	Apellido_995	1987-09-08	Unova	1	3	500000995	entrenador995@pokemon.com
1011	Entrenador_996	Apellido_996	1990-09-03	Johto	7	47	500000996	entrenador996@pokemon.com
1012	Entrenador_997	Apellido_997	1987-02-20	Alola	5	56	500000997	entrenador997@pokemon.com
1013	Entrenador_998	Apellido_998	2002-07-28	Hoenn	0	56	500000998	entrenador998@pokemon.com
1014	Entrenador_999	Apellido_999	1987-01-06	Hoenn	0	32	500000999	entrenador999@pokemon.com
1015	Entrenador_1000	Apellido_1000	2000-12-03	Sinnoh	4	70	500001000	entrenador1000@pokemon.com
\.


--
-- Data for Name: especie; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.especie (id_especie, nombre_especie, descripcion, altura_promedio, peso_promedio, ps_base, ataque_base, defensa_base, atq_especial_base, def_especial_base, velocidad_base, generacion) FROM stdin;
1	Bulbasaur	Pokémon semilla	0.70	6.90	45	49	49	65	65	45	1
2	Ivysaur	Pokémon semilla (evolución)	1.00	13.00	60	62	63	80	80	60	1
3	Venusaur	Pokémon semilla (final)	2.00	100.00	80	82	83	100	100	80	1
4	Charmander	Pokémon lagartija	0.60	8.50	39	52	43	60	50	65	1
5	Charmeleon	Pokémon llama	1.10	19.00	58	64	58	80	65	80	1
6	Charizard	Pokémon llama (final)	1.70	90.50	78	84	78	109	85	100	1
7	Squirtle	Pokémon tortuguita	0.50	9.00	44	48	65	50	64	43	1
8	Wartortle	Pokémon tortuga	1.00	22.50	59	63	80	65	80	58	1
9	Blastoise	Pokémon marisco (final)	1.60	85.50	79	83	100	85	105	78	1
10	Pikachu	Pokémon ratón eléctrico	0.40	6.00	35	55	40	50	50	90	1
11	Raichu	Pokémon ratón (evolución)	0.80	30.00	60	90	55	90	80	110	1
12	Clefairy	Pokémon hada	0.60	7.50	70	45	48	60	65	35	1
13	Jigglypuff	Pokémon globo	0.50	5.50	115	45	20	45	25	20	1
14	Meowth	Pokémon gato rasguño	0.40	4.20	40	45	35	40	40	90	1
15	Psyduck	Pokémon pato	0.80	19.60	50	52	48	65	50	55	1
16	Eevee	Pokémon evolución	0.30	6.50	55	55	50	45	65	55	1
17	Vaporeon	Pokémon burbuja (Eevee evo)	1.00	29.00	130	65	60	110	95	65	1
18	Snorlax	Pokémon durmiente	2.10	460.00	160	110	65	65	110	30	1
19	Chikorita	Pokémon hoja (gen2)	0.90	6.40	45	49	65	49	65	45	2
20	Cyndaquil	Pokémon musaraña (gen2)	0.50	7.90	39	52	43	60	50	65	2
\.


--
-- Data for Name: especie_tipo; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.especie_tipo (id_especie, id_tipo, es_tipo_primario) FROM stdin;
1	4	t
2	4	t
3	4	t
4	2	t
5	2	t
6	2	t
7	3	t
8	3	t
9	3	t
10	5	t
11	5	t
12	1	t
13	1	t
14	1	t
15	3	t
16	1	t
17	3	t
18	1	t
19	4	t
20	2	t
1	8	f
2	8	f
3	8	f
6	10	f
\.


--
-- Data for Name: evolucion; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.evolucion (id_especie_base, id_especie_evol, metodo_evolucion, nivel_requerido, objeto_requerido) FROM stdin;
1	2	Nivel	16	\N
2	3	Nivel	32	\N
4	5	Nivel	16	\N
5	6	Nivel	36	\N
7	8	Nivel	16	\N
8	9	Nivel	36	\N
10	11	Piedra	\N	Piedra Trueno
16	17	Piedra	\N	Piedra Agua
\.


--
-- Data for Name: habitacion; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.habitacion (id_habitacion, numero_habitacion, tipo, capacidad, estado) FROM stdin;
1	H-01	General	1	Disponible
2	H-02	General	1	Disponible
3	H-03	General	1	Ocupada
4	H-04	General	1	Disponible
5	H-05	General	1	Disponible
6	H-06	CuidadosIntensivos	1	Ocupada
7	H-07	CuidadosIntensivos	1	Disponible
8	H-08	Aislamiento	1	Mantenimiento
9	H-09	Aislamiento	1	Disponible
10	H-10	General	1	Disponible
\.


--
-- Data for Name: historial_ocupacion; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.historial_ocupacion (id_pokemon, id_habitacion, fecha_ingreso, fecha_salida) FROM stdin;
6	6	2026-02-01 22:00:00	2026-02-03 10:00:00
8	7	2026-02-10 14:00:00	2026-02-12 09:00:00
9	1	2026-02-20 10:00:00	2026-02-21 08:00:00
11	2	2026-03-05 20:00:00	2026-03-07 11:00:00
12	6	2026-03-10 13:00:00	2026-03-12 09:00:00
19	3	2026-05-05 08:00:00	2026-05-06 10:00:00
21	6	2026-05-15 20:00:00	2026-05-18 08:00:00
3	9	2026-01-15 09:00:00	2026-01-17 10:00:00
4	4	2026-01-15 09:00:00	2026-01-16 08:00:00
5	5	2026-01-20 08:30:00	2026-01-21 10:00:00
889	10	2022-09-29 16:00:00	2022-10-24 16:00:00
487	5	2020-08-05 00:00:00	2020-08-12 00:00:00
312	8	2021-12-22 16:00:00	2022-01-15 16:00:00
650	4	2024-01-04 20:00:00	2024-01-16 20:00:00
141	8	2020-04-14 11:00:00	2020-04-30 11:00:00
339	1	2020-04-13 13:00:00	2020-04-19 13:00:00
957	2	2020-11-13 20:00:00	2020-12-02 20:00:00
647	8	2021-07-20 05:00:00	2021-07-25 05:00:00
838	5	2020-03-21 02:00:00	2020-04-16 02:00:00
722	2	2020-10-22 11:00:00	2020-11-01 11:00:00
946	5	2023-07-20 16:00:00	2023-08-04 16:00:00
33	6	2020-02-11 17:00:00	2020-02-16 17:00:00
374	2	2023-07-10 11:00:00	2023-07-26 11:00:00
702	8	2023-09-04 13:00:00	2023-09-19 13:00:00
557	1	2020-09-16 03:00:00	2020-09-28 03:00:00
728	3	2022-02-03 01:00:00	2022-03-01 01:00:00
407	8	2022-02-28 18:00:00	2022-03-04 18:00:00
329	2	2021-10-09 20:00:00	2021-10-17 20:00:00
170	3	2023-09-01 11:00:00	2023-09-23 11:00:00
49	2	2020-07-01 10:00:00	2020-07-18 10:00:00
288	10	2022-12-02 21:00:00	2022-12-15 21:00:00
966	7	2021-08-17 00:00:00	2021-09-15 00:00:00
896	1	2022-01-09 16:00:00	2022-02-07 16:00:00
761	7	2020-11-13 13:00:00	2020-11-26 13:00:00
629	2	2023-01-02 03:00:00	2023-01-16 03:00:00
437	5	2022-09-27 02:00:00	2022-10-10 02:00:00
564	8	2022-11-24 20:00:00	2022-12-22 20:00:00
824	2	2022-04-06 10:00:00	2022-04-11 10:00:00
910	8	2023-07-26 00:00:00	2023-08-23 00:00:00
281	3	2021-10-15 13:00:00	2021-11-12 13:00:00
301	7	2023-08-01 10:00:00	2023-08-13 10:00:00
613	8	2023-06-09 01:00:00	2023-06-13 01:00:00
914	4	2021-09-14 21:00:00	2021-09-22 21:00:00
140	7	2020-11-28 05:00:00	2020-12-18 05:00:00
198	4	2023-08-20 05:00:00	2023-08-24 05:00:00
409	2	2020-07-12 08:00:00	2020-08-07 08:00:00
770	4	2022-01-20 14:00:00	2022-01-24 14:00:00
225	3	2023-09-06 04:00:00	2023-10-05 04:00:00
165	9	2020-09-30 04:00:00	2020-10-24 04:00:00
792	1	2023-06-03 23:00:00	2023-06-09 23:00:00
855	7	2020-12-18 23:00:00	2020-12-31 23:00:00
539	4	2021-07-21 13:00:00	2021-08-12 13:00:00
473	9	2021-05-29 19:00:00	2021-06-26 19:00:00
3	2	2022-08-16 11:00:00	2022-08-25 11:00:00
516	10	2023-12-26 18:00:00	2024-01-12 18:00:00
995	1	2021-11-06 05:00:00	2021-11-17 05:00:00
812	2	2022-10-19 21:00:00	2022-10-31 21:00:00
551	4	2021-07-17 06:00:00	2021-08-14 06:00:00
339	9	2020-01-13 15:00:00	2020-02-05 15:00:00
64	5	2020-01-20 10:00:00	2020-02-19 10:00:00
739	3	2022-06-05 17:00:00	2022-07-01 17:00:00
336	5	2020-06-22 15:00:00	2020-07-22 15:00:00
509	2	2020-03-13 19:00:00	2020-04-01 19:00:00
965	6	2023-06-07 16:00:00	2023-07-01 16:00:00
485	5	2022-08-12 20:00:00	2022-09-04 20:00:00
687	4	2023-07-19 20:00:00	2023-07-24 20:00:00
735	6	2021-05-22 19:00:00	2021-06-01 19:00:00
189	3	2021-07-26 05:00:00	2021-08-02 05:00:00
440	5	2021-06-16 23:00:00	2021-07-10 23:00:00
681	10	2023-10-05 17:00:00	2023-10-30 17:00:00
609	8	2021-11-25 09:00:00	2021-12-02 09:00:00
28	9	2023-04-22 14:00:00	2023-05-12 14:00:00
439	7	2020-04-08 03:00:00	2020-05-05 03:00:00
998	8	2021-09-05 00:00:00	2021-10-05 00:00:00
418	9	2023-05-11 05:00:00	2023-05-13 05:00:00
392	6	2024-02-07 13:00:00	2024-02-08 13:00:00
201	7	2023-08-31 18:00:00	2023-09-01 18:00:00
828	1	2022-06-20 13:00:00	2022-06-30 13:00:00
609	8	2023-07-01 04:00:00	2023-07-22 04:00:00
256	2	2023-10-21 21:00:00	2023-10-31 21:00:00
15	8	2020-07-23 01:00:00	2020-07-25 01:00:00
977	4	2020-07-01 11:00:00	2020-07-23 11:00:00
360	10	2020-06-28 15:00:00	2020-07-19 15:00:00
415	3	2022-06-06 22:00:00	2022-06-09 22:00:00
200	5	2020-03-09 10:00:00	2020-03-18 10:00:00
421	8	2021-03-28 14:00:00	2021-04-24 14:00:00
766	9	2022-10-28 21:00:00	2022-11-13 21:00:00
878	4	2022-06-07 03:00:00	2022-06-16 03:00:00
708	3	2023-02-22 13:00:00	2023-03-22 13:00:00
676	9	2021-08-18 01:00:00	2021-08-23 01:00:00
357	1	2021-11-22 20:00:00	2021-12-13 20:00:00
95	8	2022-06-30 17:00:00	2022-07-25 17:00:00
395	2	2021-12-13 23:00:00	2022-01-12 23:00:00
305	6	2020-06-30 22:00:00	2020-07-21 22:00:00
964	6	2022-03-25 22:00:00	2022-04-18 22:00:00
464	3	2020-02-22 01:00:00	2020-03-13 01:00:00
623	1	2020-03-22 19:00:00	2020-04-11 19:00:00
469	5	2021-01-01 01:00:00	2021-01-28 01:00:00
490	1	2021-01-22 09:00:00	2021-02-19 09:00:00
631	9	2021-03-21 15:00:00	2021-04-12 15:00:00
205	2	2023-02-28 16:00:00	2023-03-26 16:00:00
348	8	2021-11-14 19:00:00	2021-11-21 19:00:00
464	3	2022-01-08 01:00:00	2022-01-23 01:00:00
959	4	2023-12-10 20:00:00	2024-01-01 20:00:00
470	8	2023-02-17 04:00:00	2023-03-06 04:00:00
697	5	2022-08-02 02:00:00	2022-08-15 02:00:00
571	4	2021-07-11 01:00:00	2021-08-06 01:00:00
661	8	2021-01-12 18:00:00	2021-02-06 18:00:00
17	9	2022-04-24 02:00:00	2022-05-03 02:00:00
932	1	2021-11-12 01:00:00	2021-11-15 01:00:00
898	9	2021-01-08 11:00:00	2021-01-16 11:00:00
737	5	2020-10-14 08:00:00	2020-11-04 08:00:00
512	6	2020-01-13 01:00:00	2020-01-22 01:00:00
779	10	2022-05-20 15:00:00	2022-06-01 15:00:00
230	5	2023-12-21 04:00:00	2024-01-03 04:00:00
913	7	2022-08-24 09:00:00	2022-09-15 09:00:00
714	6	2020-02-11 05:00:00	2020-02-19 05:00:00
238	2	2020-01-04 15:00:00	2020-01-29 15:00:00
821	1	2022-04-12 09:00:00	2022-04-13 09:00:00
370	5	2020-08-24 14:00:00	2020-09-12 14:00:00
686	7	2023-09-24 16:00:00	2023-10-15 16:00:00
615	3	2021-02-22 02:00:00	2021-03-09 02:00:00
46	4	2021-01-08 03:00:00	2021-01-12 03:00:00
471	4	2020-08-06 14:00:00	2020-08-23 14:00:00
299	2	2020-06-19 14:00:00	2020-07-19 14:00:00
340	4	2022-12-19 11:00:00	2022-12-24 11:00:00
293	3	2023-04-06 10:00:00	2023-04-18 10:00:00
431	10	2023-12-06 12:00:00	2023-12-31 12:00:00
592	6	2024-01-28 19:00:00	2024-01-31 19:00:00
954	2	2022-07-05 22:00:00	2022-07-08 22:00:00
341	6	2022-12-05 17:00:00	2022-12-17 17:00:00
508	3	2020-08-09 22:00:00	2020-09-06 22:00:00
949	10	2021-01-04 19:00:00	2021-02-02 19:00:00
668	1	2023-02-22 10:00:00	2023-03-05 10:00:00
490	4	2021-10-19 17:00:00	2021-10-31 17:00:00
320	5	2022-09-18 21:00:00	2022-10-11 21:00:00
952	9	2021-05-17 23:00:00	2021-05-21 23:00:00
780	8	2023-04-09 15:00:00	2023-04-24 15:00:00
424	3	2022-05-19 12:00:00	2022-06-07 12:00:00
967	7	2023-07-21 00:00:00	2023-07-27 00:00:00
156	2	2022-12-20 05:00:00	2023-01-07 05:00:00
412	5	2022-05-14 09:00:00	2022-06-11 09:00:00
796	8	2021-11-09 00:00:00	2021-12-07 00:00:00
421	7	2021-06-08 21:00:00	2021-06-20 21:00:00
311	5	2021-04-14 15:00:00	2021-04-27 15:00:00
242	7	2021-05-30 22:00:00	2021-06-09 22:00:00
824	3	2022-03-28 14:00:00	2022-04-21 14:00:00
549	7	2023-06-01 23:00:00	2023-06-10 23:00:00
781	6	2021-11-13 19:00:00	2021-12-13 19:00:00
44	1	2022-06-21 15:00:00	2022-07-15 15:00:00
297	9	2021-06-04 11:00:00	2021-06-18 11:00:00
504	9	2022-09-22 19:00:00	2022-09-26 19:00:00
984	9	2021-08-03 09:00:00	2021-08-13 09:00:00
234	6	2023-01-28 00:00:00	2023-02-08 00:00:00
626	10	2020-09-07 18:00:00	2020-10-03 18:00:00
432	2	2020-09-05 18:00:00	2020-09-12 18:00:00
686	6	2023-09-21 18:00:00	2023-09-28 18:00:00
557	8	2023-06-02 19:00:00	2023-06-06 19:00:00
996	9	2023-08-29 20:00:00	2023-09-25 20:00:00
115	8	2023-10-19 00:00:00	2023-10-31 00:00:00
875	2	2020-04-19 14:00:00	2020-04-26 14:00:00
942	9	2022-04-29 00:00:00	2022-05-24 00:00:00
805	8	2023-04-13 19:00:00	2023-05-09 19:00:00
390	5	2021-09-23 15:00:00	2021-10-21 15:00:00
330	10	2023-10-28 05:00:00	2023-11-12 05:00:00
369	7	2021-08-26 17:00:00	2021-09-13 17:00:00
959	8	2020-07-08 05:00:00	2020-07-09 05:00:00
659	9	2022-05-27 13:00:00	2022-06-24 13:00:00
213	4	2022-05-02 11:00:00	2022-05-08 11:00:00
61	8	2021-05-16 02:00:00	2021-06-13 02:00:00
403	3	2022-09-04 16:00:00	2022-09-19 16:00:00
193	7	2021-09-27 05:00:00	2021-10-05 05:00:00
790	9	2020-04-24 21:00:00	2020-05-17 21:00:00
208	1	2021-04-10 23:00:00	2021-04-20 23:00:00
451	6	2021-10-14 16:00:00	2021-11-07 16:00:00
11	9	2023-05-06 09:00:00	2023-06-02 09:00:00
576	7	2023-03-14 23:00:00	2023-04-06 23:00:00
656	8	2022-11-13 08:00:00	2022-12-01 08:00:00
733	6	2021-04-04 15:00:00	2021-04-12 15:00:00
252	10	2021-12-02 03:00:00	2021-12-14 03:00:00
968	2	2022-09-21 17:00:00	2022-10-02 17:00:00
166	1	2022-07-11 19:00:00	2022-08-07 19:00:00
862	1	2023-07-15 13:00:00	2023-07-29 13:00:00
612	10	2023-02-25 08:00:00	2023-02-28 08:00:00
230	7	2022-03-14 12:00:00	2022-03-26 12:00:00
907	6	2020-05-08 17:00:00	2020-05-19 17:00:00
172	10	2023-04-16 10:00:00	2023-04-29 10:00:00
849	8	2020-06-22 16:00:00	2020-07-04 16:00:00
281	5	2023-04-20 13:00:00	2023-05-16 13:00:00
883	3	2023-10-26 10:00:00	2023-11-18 10:00:00
532	5	2022-09-26 05:00:00	2022-09-29 05:00:00
755	9	2020-08-05 19:00:00	2020-08-11 19:00:00
789	3	2023-08-17 20:00:00	2023-09-06 20:00:00
8	10	2023-10-18 13:00:00	2023-10-23 13:00:00
41	5	2020-02-09 15:00:00	2020-03-02 15:00:00
878	1	2020-05-06 04:00:00	2020-05-23 04:00:00
984	3	2022-03-07 21:00:00	2022-04-04 21:00:00
655	10	2020-04-28 11:00:00	2020-05-19 11:00:00
154	4	2023-03-07 03:00:00	2023-03-27 03:00:00
107	6	2020-09-16 23:00:00	2020-09-24 23:00:00
270	3	2022-06-03 05:00:00	2022-06-13 05:00:00
673	5	2020-11-07 08:00:00	2020-12-04 08:00:00
340	10	2022-08-11 11:00:00	2022-09-01 11:00:00
624	9	2022-07-11 01:00:00	2022-07-15 01:00:00
128	7	2022-01-11 18:00:00	2022-01-30 18:00:00
268	2	2022-06-14 03:00:00	2022-06-26 03:00:00
497	1	2021-07-17 10:00:00	2021-07-20 10:00:00
310	10	2020-07-18 18:00:00	2020-07-28 18:00:00
331	6	2023-07-08 04:00:00	2023-07-27 04:00:00
990	3	2021-04-10 19:00:00	2021-05-01 19:00:00
423	10	2021-07-28 22:00:00	2021-08-07 22:00:00
337	10	2021-06-12 20:00:00	2021-06-17 20:00:00
354	9	2021-01-10 03:00:00	2021-01-17 03:00:00
433	10	2023-05-10 09:00:00	2023-05-12 09:00:00
351	5	2021-05-19 23:00:00	2021-06-01 23:00:00
26	4	2023-01-27 01:00:00	2023-02-23 01:00:00
333	4	2020-10-28 13:00:00	2020-11-25 13:00:00
368	10	2020-07-12 19:00:00	2020-08-06 19:00:00
131	8	2020-09-28 18:00:00	2020-10-07 18:00:00
605	7	2021-05-20 10:00:00	2021-06-08 10:00:00
765	6	2020-08-09 18:00:00	2020-08-14 18:00:00
7	1	2020-02-21 01:00:00	2020-02-24 01:00:00
250	6	2021-09-24 16:00:00	2021-10-20 16:00:00
165	7	2022-03-02 22:00:00	2022-03-29 22:00:00
237	7	2020-09-05 15:00:00	2020-09-07 15:00:00
649	9	2022-08-04 22:00:00	2022-08-13 22:00:00
896	9	2023-03-06 21:00:00	2023-03-31 21:00:00
235	9	2022-11-05 16:00:00	2022-11-19 16:00:00
571	2	2020-02-14 19:00:00	2020-03-10 19:00:00
389	3	2021-10-04 05:00:00	2021-10-09 05:00:00
913	3	2023-04-12 20:00:00	2023-04-27 20:00:00
418	6	2020-04-14 13:00:00	2020-04-21 13:00:00
329	1	2020-01-31 15:00:00	2020-02-27 15:00:00
807	10	2023-02-12 19:00:00	2023-03-12 19:00:00
400	7	2022-12-28 23:00:00	2023-01-16 23:00:00
580	1	2023-01-24 05:00:00	2023-02-19 05:00:00
183	8	2020-09-24 14:00:00	2020-10-08 14:00:00
356	10	2022-02-18 06:00:00	2022-03-18 06:00:00
731	5	2021-08-14 22:00:00	2021-09-13 22:00:00
127	5	2021-03-04 06:00:00	2021-03-16 06:00:00
605	4	2022-09-09 16:00:00	2022-09-25 16:00:00
595	3	2023-03-17 09:00:00	2023-04-10 09:00:00
580	10	2022-12-19 20:00:00	2023-01-02 20:00:00
673	10	2022-11-19 21:00:00	2022-12-16 21:00:00
552	2	2022-12-30 10:00:00	2023-01-14 10:00:00
978	1	2022-10-02 11:00:00	2022-10-11 11:00:00
471	7	2024-02-05 22:00:00	2024-02-19 22:00:00
251	10	2020-12-03 23:00:00	2020-12-28 23:00:00
227	2	2020-07-26 16:00:00	2020-08-02 16:00:00
150	9	2023-12-28 14:00:00	2024-01-09 14:00:00
486	4	2022-12-06 23:00:00	2022-12-16 23:00:00
22	7	2024-01-27 21:00:00	2024-01-30 21:00:00
527	4	2020-05-14 16:00:00	2020-05-30 16:00:00
898	9	2020-11-17 09:00:00	2020-12-04 09:00:00
261	3	2020-08-26 23:00:00	2020-09-18 23:00:00
130	8	2020-11-06 04:00:00	2020-11-25 04:00:00
960	5	2021-10-16 10:00:00	2021-10-29 10:00:00
396	7	2023-06-14 10:00:00	2023-07-01 10:00:00
938	10	2022-08-12 20:00:00	2022-09-01 20:00:00
857	5	2020-07-29 00:00:00	2020-08-03 00:00:00
226	9	2023-08-17 16:00:00	2023-08-20 16:00:00
672	1	2021-03-29 05:00:00	2021-04-08 05:00:00
485	8	2022-12-08 22:00:00	2022-12-29 22:00:00
164	8	2023-09-29 18:00:00	2023-10-01 18:00:00
186	10	2020-10-26 15:00:00	2020-11-13 15:00:00
789	2	2020-02-27 10:00:00	2020-03-04 10:00:00
135	2	2022-06-30 04:00:00	2022-07-17 04:00:00
305	7	2020-09-13 01:00:00	2020-09-29 01:00:00
652	1	2023-10-05 03:00:00	2023-10-10 03:00:00
780	6	2021-09-21 19:00:00	2021-10-10 19:00:00
253	6	2023-08-10 04:00:00	2023-08-19 04:00:00
907	6	2021-03-11 01:00:00	2021-04-10 01:00:00
559	2	2022-02-10 20:00:00	2022-02-14 20:00:00
595	6	2022-11-11 10:00:00	2022-11-15 10:00:00
738	10	2022-02-10 22:00:00	2022-02-12 22:00:00
189	2	2023-02-16 03:00:00	2023-03-12 03:00:00
116	6	2021-02-06 05:00:00	2021-02-19 05:00:00
643	3	2022-01-04 21:00:00	2022-01-07 21:00:00
996	3	2020-03-02 19:00:00	2020-03-07 19:00:00
397	3	2021-02-23 04:00:00	2021-02-27 04:00:00
504	6	2023-11-15 20:00:00	2023-11-27 20:00:00
215	4	2022-05-27 16:00:00	2022-06-25 16:00:00
410	9	2020-12-31 20:00:00	2021-01-18 20:00:00
688	1	2023-04-21 15:00:00	2023-05-03 15:00:00
792	7	2020-06-23 20:00:00	2020-07-09 20:00:00
789	8	2023-02-20 17:00:00	2023-03-18 17:00:00
61	2	2022-02-28 21:00:00	2022-03-07 21:00:00
244	5	2023-12-19 11:00:00	2024-01-10 11:00:00
731	5	2022-07-14 12:00:00	2022-08-06 12:00:00
148	1	2021-03-30 23:00:00	2021-04-25 23:00:00
568	10	2020-10-05 17:00:00	2020-10-14 17:00:00
42	7	2021-12-03 05:00:00	2021-12-20 05:00:00
282	6	2020-06-09 20:00:00	2020-07-06 20:00:00
946	9	2022-06-25 21:00:00	2022-07-11 21:00:00
421	9	2022-08-26 20:00:00	2022-09-04 20:00:00
243	7	2024-01-01 00:00:00	2024-01-09 00:00:00
110	5	2020-02-27 02:00:00	2020-03-01 02:00:00
727	1	2022-01-19 00:00:00	2022-02-05 00:00:00
981	6	2020-05-22 23:00:00	2020-06-21 23:00:00
715	10	2021-03-05 22:00:00	2021-03-07 22:00:00
47	4	2021-04-28 04:00:00	2021-04-30 04:00:00
632	2	2023-11-06 16:00:00	2023-11-20 16:00:00
344	5	2020-11-12 05:00:00	2020-12-01 05:00:00
220	2	2022-11-20 23:00:00	2022-11-23 23:00:00
286	9	2022-04-04 03:00:00	2022-04-22 03:00:00
306	10	2020-06-17 16:00:00	2020-07-03 16:00:00
419	2	2020-08-02 15:00:00	2020-08-17 15:00:00
313	2	2024-02-06 16:00:00	2024-03-06 16:00:00
763	4	2023-10-20 16:00:00	2023-10-31 16:00:00
242	10	2022-06-20 10:00:00	2022-07-15 10:00:00
679	3	2023-04-04 17:00:00	2023-04-21 17:00:00
491	4	2022-02-22 00:00:00	2022-03-06 00:00:00
989	2	2023-04-12 15:00:00	2023-05-07 15:00:00
52	4	2022-02-18 11:00:00	2022-03-05 11:00:00
65	6	2021-10-20 04:00:00	2021-11-18 04:00:00
188	2	2021-01-19 23:00:00	2021-02-09 23:00:00
650	6	2021-08-13 01:00:00	2021-08-18 01:00:00
975	4	2022-06-16 21:00:00	2022-07-08 21:00:00
582	5	2022-08-14 20:00:00	2022-08-19 20:00:00
756	10	2023-05-24 20:00:00	2023-06-09 20:00:00
917	4	2021-09-06 08:00:00	2021-09-18 08:00:00
253	1	2021-12-08 18:00:00	2021-12-12 18:00:00
440	7	2022-02-15 22:00:00	2022-03-12 22:00:00
171	7	2021-04-09 11:00:00	2021-04-27 11:00:00
422	5	2021-02-03 09:00:00	2021-02-22 09:00:00
637	5	2020-06-21 17:00:00	2020-07-12 17:00:00
943	3	2022-10-23 23:00:00	2022-11-12 23:00:00
672	4	2021-04-24 11:00:00	2021-05-06 11:00:00
551	2	2022-04-04 04:00:00	2022-05-03 04:00:00
885	9	2021-05-06 16:00:00	2021-05-09 16:00:00
889	9	2021-10-08 00:00:00	2021-10-18 00:00:00
580	2	2021-05-02 16:00:00	2021-06-01 16:00:00
705	7	2021-02-03 20:00:00	2021-02-21 20:00:00
516	3	2021-04-16 18:00:00	2021-04-20 18:00:00
62	7	2021-08-21 20:00:00	2021-08-24 20:00:00
145	5	2023-04-24 19:00:00	2023-05-17 19:00:00
700	7	2023-05-26 03:00:00	2023-06-01 03:00:00
718	10	2023-04-08 11:00:00	2023-04-21 11:00:00
224	3	2022-10-12 10:00:00	2022-10-28 10:00:00
960	8	2021-10-15 00:00:00	2021-10-22 00:00:00
213	1	2020-02-23 12:00:00	2020-03-08 12:00:00
781	7	2023-01-24 19:00:00	2023-02-10 19:00:00
88	5	2022-03-23 22:00:00	2022-04-13 22:00:00
950	7	2022-04-09 01:00:00	2022-04-12 01:00:00
662	8	2021-01-23 12:00:00	2021-02-20 12:00:00
885	7	2020-08-26 22:00:00	2020-08-31 22:00:00
177	3	2023-06-05 18:00:00	2023-06-20 18:00:00
218	2	2021-08-05 01:00:00	2021-08-15 01:00:00
202	7	2022-06-06 01:00:00	2022-06-23 01:00:00
878	2	2022-01-04 14:00:00	2022-01-07 14:00:00
934	9	2021-08-18 01:00:00	2021-08-29 01:00:00
465	10	2021-04-20 18:00:00	2021-05-01 18:00:00
695	5	2023-10-06 04:00:00	2023-10-27 04:00:00
255	3	2021-07-24 00:00:00	2021-08-22 00:00:00
566	9	2020-06-03 03:00:00	2020-06-11 03:00:00
764	2	2021-08-30 00:00:00	2021-09-26 00:00:00
129	10	2023-07-28 06:00:00	2023-08-13 06:00:00
419	8	2023-01-26 02:00:00	2023-02-20 02:00:00
277	6	2021-05-27 02:00:00	2021-06-05 02:00:00
627	7	2020-04-10 00:00:00	2020-04-17 00:00:00
778	6	2021-07-31 13:00:00	2021-08-30 13:00:00
885	7	2020-10-27 16:00:00	2020-11-24 16:00:00
631	10	2021-03-16 18:00:00	2021-03-20 18:00:00
358	8	2023-10-28 20:00:00	2023-11-13 20:00:00
804	2	2022-10-28 21:00:00	2022-11-04 21:00:00
875	3	2021-04-11 20:00:00	2021-05-06 20:00:00
843	8	2021-11-02 04:00:00	2021-11-14 04:00:00
150	7	2020-12-12 17:00:00	2021-01-10 17:00:00
694	1	2023-08-04 05:00:00	2023-08-23 05:00:00
288	9	2022-10-07 00:00:00	2022-11-03 00:00:00
448	2	2023-09-23 22:00:00	2023-10-07 22:00:00
58	1	2024-01-11 09:00:00	2024-01-23 09:00:00
93	1	2022-06-12 18:00:00	2022-06-26 18:00:00
298	9	2023-02-04 05:00:00	2023-02-12 05:00:00
68	7	2023-01-13 05:00:00	2023-02-05 05:00:00
574	10	2020-05-13 23:00:00	2020-06-04 23:00:00
409	8	2021-07-30 03:00:00	2021-08-14 03:00:00
499	8	2021-11-04 04:00:00	2021-11-27 04:00:00
774	10	2023-01-30 18:00:00	2023-02-14 18:00:00
148	1	2022-06-02 05:00:00	2022-06-14 05:00:00
994	9	2021-03-09 08:00:00	2021-03-19 08:00:00
22	9	2021-01-22 15:00:00	2021-02-17 15:00:00
732	2	2020-12-22 14:00:00	2021-01-14 14:00:00
74	6	2020-01-15 00:00:00	2020-02-02 00:00:00
200	3	2023-10-15 09:00:00	2023-10-21 09:00:00
836	9	2023-09-22 16:00:00	2023-09-25 16:00:00
319	10	2024-01-04 13:00:00	2024-01-24 13:00:00
212	9	2021-12-18 03:00:00	2021-12-24 03:00:00
455	3	2023-06-03 16:00:00	2023-06-15 16:00:00
613	8	2022-03-09 21:00:00	2022-03-24 21:00:00
117	7	2020-11-01 20:00:00	2020-11-09 20:00:00
842	8	2022-07-31 17:00:00	2022-08-18 17:00:00
893	6	2022-10-22 10:00:00	2022-11-11 10:00:00
296	9	2020-05-19 13:00:00	2020-06-08 13:00:00
566	8	2020-05-03 22:00:00	2020-05-22 22:00:00
807	2	2022-10-03 18:00:00	2022-10-07 18:00:00
426	7	2022-11-14 15:00:00	2022-12-05 15:00:00
328	2	2020-09-30 00:00:00	2020-10-28 00:00:00
571	10	2021-05-03 02:00:00	2021-05-25 02:00:00
291	6	2023-03-21 19:00:00	2023-04-06 19:00:00
674	6	2022-05-02 19:00:00	2022-05-21 19:00:00
374	5	2021-12-31 19:00:00	2022-01-15 19:00:00
831	8	2022-09-11 02:00:00	2022-09-17 02:00:00
305	5	2021-06-13 16:00:00	2021-06-25 16:00:00
227	10	2020-10-11 22:00:00	2020-11-06 22:00:00
10	4	2022-12-02 14:00:00	2022-12-05 14:00:00
152	2	2023-10-13 15:00:00	2023-10-20 15:00:00
694	3	2022-06-23 13:00:00	2022-07-01 13:00:00
469	8	2022-09-15 23:00:00	2022-10-13 23:00:00
961	5	2020-12-27 17:00:00	2020-12-29 17:00:00
892	6	2023-12-20 03:00:00	2024-01-04 03:00:00
537	3	2020-08-06 14:00:00	2020-08-28 14:00:00
87	6	2022-02-08 14:00:00	2022-02-12 14:00:00
478	2	2021-03-08 12:00:00	2021-03-14 12:00:00
754	4	2020-11-13 20:00:00	2020-12-07 20:00:00
213	5	2020-05-27 22:00:00	2020-05-28 22:00:00
476	9	2023-12-12 01:00:00	2023-12-27 01:00:00
303	9	2020-03-14 20:00:00	2020-04-01 20:00:00
714	6	2020-12-20 04:00:00	2021-01-08 04:00:00
35	4	2021-06-01 17:00:00	2021-06-22 17:00:00
511	7	2021-06-11 16:00:00	2021-06-16 16:00:00
800	6	2021-09-28 02:00:00	2021-10-27 02:00:00
898	9	2023-07-23 09:00:00	2023-08-06 09:00:00
826	4	2021-08-18 11:00:00	2021-09-06 11:00:00
149	3	2022-06-21 18:00:00	2022-07-01 18:00:00
857	1	2021-03-25 22:00:00	2021-03-29 22:00:00
935	9	2020-01-26 17:00:00	2020-02-22 17:00:00
924	1	2021-10-07 20:00:00	2021-10-09 20:00:00
266	6	2020-12-06 05:00:00	2020-12-10 05:00:00
794	3	2022-03-27 19:00:00	2022-04-19 19:00:00
385	9	2022-11-17 00:00:00	2022-11-28 00:00:00
203	5	2021-01-29 20:00:00	2021-02-05 20:00:00
669	10	2020-02-14 19:00:00	2020-02-20 19:00:00
508	6	2023-12-18 20:00:00	2023-12-22 20:00:00
196	1	2023-03-02 19:00:00	2023-03-30 19:00:00
463	5	2023-02-01 17:00:00	2023-02-13 17:00:00
423	3	2022-06-27 04:00:00	2022-07-23 04:00:00
361	10	2023-04-28 17:00:00	2023-05-25 17:00:00
711	1	2021-06-29 16:00:00	2021-07-22 16:00:00
117	8	2021-03-11 17:00:00	2021-04-01 17:00:00
107	3	2020-08-07 08:00:00	2020-08-18 08:00:00
646	6	2021-03-04 14:00:00	2021-03-07 14:00:00
26	3	2022-04-29 06:00:00	2022-05-13 06:00:00
91	1	2022-12-03 03:00:00	2022-12-25 03:00:00
755	9	2021-12-18 15:00:00	2022-01-11 15:00:00
2	2	2020-12-11 06:00:00	2020-12-22 06:00:00
540	7	2023-07-12 22:00:00	2023-08-11 22:00:00
21	3	2022-12-04 00:00:00	2022-12-11 00:00:00
989	4	2020-07-24 13:00:00	2020-08-04 13:00:00
184	8	2023-03-26 15:00:00	2023-04-05 15:00:00
314	2	2022-12-19 13:00:00	2023-01-09 13:00:00
837	5	2021-06-05 05:00:00	2021-06-11 05:00:00
757	7	2020-03-22 20:00:00	2020-04-04 20:00:00
823	8	2021-04-20 17:00:00	2021-05-16 17:00:00
535	2	2021-03-14 08:00:00	2021-03-25 08:00:00
346	4	2021-06-19 19:00:00	2021-07-01 19:00:00
823	4	2022-09-25 15:00:00	2022-10-18 15:00:00
779	6	2021-01-02 17:00:00	2021-01-29 17:00:00
391	1	2021-02-05 01:00:00	2021-02-19 01:00:00
202	5	2023-01-26 22:00:00	2023-02-19 22:00:00
434	2	2021-05-23 22:00:00	2021-05-24 22:00:00
694	2	2020-05-15 23:00:00	2020-06-11 23:00:00
662	5	2021-11-03 15:00:00	2021-11-27 15:00:00
233	3	2020-08-23 00:00:00	2020-08-29 00:00:00
677	4	2022-03-07 02:00:00	2022-04-01 02:00:00
750	1	2020-01-15 09:00:00	2020-01-31 09:00:00
624	1	2021-09-24 20:00:00	2021-10-18 20:00:00
673	5	2021-01-17 22:00:00	2021-01-20 22:00:00
403	8	2020-03-17 22:00:00	2020-04-01 22:00:00
748	6	2021-12-19 23:00:00	2022-01-07 23:00:00
641	10	2022-08-22 12:00:00	2022-08-24 12:00:00
522	1	2022-05-09 03:00:00	2022-05-25 03:00:00
120	2	2023-04-07 17:00:00	2023-05-04 17:00:00
567	1	2022-10-13 11:00:00	2022-11-07 11:00:00
3	7	2021-05-23 12:00:00	2021-06-07 12:00:00
293	2	2023-11-19 02:00:00	2023-12-15 02:00:00
883	2	2023-10-15 09:00:00	2023-10-19 09:00:00
986	2	2023-02-22 12:00:00	2023-03-11 12:00:00
828	10	2022-07-14 21:00:00	2022-08-01 21:00:00
827	4	2022-03-01 19:00:00	2022-03-05 19:00:00
629	5	2023-10-20 20:00:00	2023-11-17 20:00:00
314	5	2020-09-22 02:00:00	2020-10-17 02:00:00
121	8	2020-08-21 15:00:00	2020-08-30 15:00:00
910	10	2022-02-25 04:00:00	2022-03-09 04:00:00
279	7	2021-03-06 05:00:00	2021-04-04 05:00:00
926	9	2023-04-09 13:00:00	2023-04-23 13:00:00
945	5	2023-06-19 10:00:00	2023-07-07 10:00:00
768	7	2021-03-14 14:00:00	2021-04-12 14:00:00
332	6	2020-01-25 15:00:00	2020-02-02 15:00:00
69	9	2021-10-06 17:00:00	2021-10-22 17:00:00
917	9	2021-02-23 15:00:00	2021-03-16 15:00:00
311	8	2023-06-11 18:00:00	2023-06-13 18:00:00
243	10	2024-02-04 23:00:00	2024-02-22 23:00:00
502	9	2020-02-06 00:00:00	2020-03-05 00:00:00
735	1	2021-01-16 00:00:00	2021-01-31 00:00:00
455	4	2020-05-10 00:00:00	2020-05-11 00:00:00
464	1	2022-05-04 19:00:00	2022-05-08 19:00:00
817	7	2023-05-16 17:00:00	2023-06-07 17:00:00
582	2	2022-03-16 12:00:00	2022-04-10 12:00:00
354	3	2022-11-07 02:00:00	2022-12-04 02:00:00
853	1	2021-06-01 16:00:00	2021-06-08 16:00:00
101	9	2022-05-12 18:00:00	2022-05-26 18:00:00
25	4	2024-01-09 12:00:00	2024-02-01 12:00:00
602	5	2020-01-27 19:00:00	2020-02-22 19:00:00
827	8	2022-04-10 19:00:00	2022-04-17 19:00:00
746	2	2022-05-26 02:00:00	2022-06-17 02:00:00
38	1	2023-05-25 04:00:00	2023-05-31 04:00:00
20	3	2020-10-07 21:00:00	2020-10-12 21:00:00
187	2	2021-02-22 21:00:00	2021-02-25 21:00:00
924	7	2021-10-20 08:00:00	2021-11-03 08:00:00
670	8	2020-10-01 17:00:00	2020-10-08 17:00:00
371	7	2023-10-29 21:00:00	2023-11-25 21:00:00
589	8	2020-11-20 15:00:00	2020-12-16 15:00:00
558	10	2020-01-12 03:00:00	2020-01-30 03:00:00
549	3	2021-12-08 22:00:00	2022-01-03 22:00:00
944	2	2023-09-15 13:00:00	2023-09-29 13:00:00
985	3	2021-04-07 06:00:00	2021-04-15 06:00:00
173	1	2023-04-03 23:00:00	2023-04-24 23:00:00
443	8	2022-08-08 00:00:00	2022-09-06 00:00:00
441	1	2021-10-02 00:00:00	2021-10-22 00:00:00
455	5	2021-06-05 03:00:00	2021-06-18 03:00:00
814	3	2023-06-20 03:00:00	2023-07-17 03:00:00
880	3	2023-09-23 02:00:00	2023-09-26 02:00:00
117	2	2021-04-23 01:00:00	2021-05-23 01:00:00
365	2	2020-06-12 16:00:00	2020-07-11 16:00:00
180	3	2021-11-27 20:00:00	2021-12-10 20:00:00
310	4	2021-12-08 21:00:00	2022-01-05 21:00:00
48	8	2023-05-22 16:00:00	2023-06-16 16:00:00
483	5	2022-03-13 13:00:00	2022-03-19 13:00:00
867	10	2023-09-30 09:00:00	2023-10-21 09:00:00
102	6	2021-04-18 00:00:00	2021-05-05 00:00:00
596	2	2022-12-09 14:00:00	2022-12-23 14:00:00
385	3	2020-02-20 20:00:00	2020-03-08 20:00:00
98	8	2020-01-29 01:00:00	2020-02-11 01:00:00
64	6	2023-10-22 12:00:00	2023-11-08 12:00:00
912	8	2022-02-09 14:00:00	2022-02-11 14:00:00
886	1	2023-02-22 01:00:00	2023-03-15 01:00:00
150	6	2022-11-13 19:00:00	2022-12-11 19:00:00
525	4	2021-01-22 12:00:00	2021-02-08 12:00:00
587	8	2022-12-07 12:00:00	2023-01-05 12:00:00
185	6	2022-04-08 16:00:00	2022-04-20 16:00:00
272	1	2020-11-19 21:00:00	2020-12-09 21:00:00
973	3	2023-07-06 22:00:00	2023-07-29 22:00:00
516	5	2020-03-07 13:00:00	2020-03-25 13:00:00
367	5	2023-11-24 22:00:00	2023-12-02 22:00:00
102	3	2020-01-23 21:00:00	2020-02-11 21:00:00
253	5	2022-03-07 03:00:00	2022-03-26 03:00:00
698	7	2021-03-31 22:00:00	2021-04-12 22:00:00
209	9	2022-06-14 21:00:00	2022-06-21 21:00:00
89	8	2021-11-19 18:00:00	2021-11-24 18:00:00
975	9	2022-03-01 04:00:00	2022-03-23 04:00:00
478	1	2020-02-10 19:00:00	2020-02-27 19:00:00
165	4	2023-11-09 12:00:00	2023-11-20 12:00:00
228	4	2022-09-25 18:00:00	2022-10-03 18:00:00
805	10	2020-02-24 16:00:00	2020-03-22 16:00:00
119	3	2022-10-14 19:00:00	2022-11-02 19:00:00
373	8	2022-05-20 20:00:00	2022-06-01 20:00:00
189	8	2023-08-18 15:00:00	2023-09-01 15:00:00
152	6	2023-11-07 12:00:00	2023-11-16 12:00:00
680	3	2021-06-27 18:00:00	2021-06-29 18:00:00
868	3	2021-02-17 10:00:00	2021-02-22 10:00:00
499	8	2022-03-28 19:00:00	2022-04-03 19:00:00
754	4	2021-02-24 16:00:00	2021-03-24 16:00:00
908	9	2023-12-27 04:00:00	2024-01-11 04:00:00
523	3	2023-04-06 14:00:00	2023-05-03 14:00:00
901	4	2020-09-23 10:00:00	2020-09-28 10:00:00
275	6	2021-06-24 19:00:00	2021-07-17 19:00:00
277	9	2020-07-27 21:00:00	2020-08-03 21:00:00
305	1	2022-09-02 20:00:00	2022-09-15 20:00:00
287	3	2024-01-28 10:00:00	2024-02-20 10:00:00
364	8	2023-03-08 13:00:00	2023-04-01 13:00:00
608	7	2021-10-31 09:00:00	2021-11-24 09:00:00
767	6	2021-10-30 05:00:00	2021-11-26 05:00:00
563	2	2022-02-26 00:00:00	2022-02-27 00:00:00
333	1	2020-11-19 02:00:00	2020-11-21 02:00:00
888	1	2022-05-05 05:00:00	2022-05-26 05:00:00
610	1	2022-01-22 19:00:00	2022-02-05 19:00:00
266	10	2021-02-12 19:00:00	2021-03-11 19:00:00
785	1	2023-05-28 03:00:00	2023-06-08 03:00:00
393	1	2021-06-13 19:00:00	2021-06-21 19:00:00
630	4	2020-09-05 22:00:00	2020-09-14 22:00:00
821	7	2021-02-01 17:00:00	2021-02-10 17:00:00
360	4	2021-12-30 05:00:00	2022-01-01 05:00:00
500	6	2022-01-03 04:00:00	2022-01-29 04:00:00
680	10	2022-07-13 00:00:00	2022-08-10 00:00:00
947	8	2023-06-10 10:00:00	2023-06-28 10:00:00
937	4	2022-01-16 18:00:00	2022-01-23 18:00:00
564	7	2023-06-04 09:00:00	2023-06-25 09:00:00
206	5	2022-01-31 16:00:00	2022-02-11 16:00:00
639	7	2024-01-16 14:00:00	2024-01-20 14:00:00
373	10	2023-06-10 15:00:00	2023-06-22 15:00:00
679	4	2022-02-22 13:00:00	2022-03-14 13:00:00
741	6	2020-10-08 10:00:00	2020-10-22 10:00:00
713	5	2020-02-05 15:00:00	2020-02-10 15:00:00
273	2	2021-05-14 10:00:00	2021-06-11 10:00:00
407	10	2022-07-04 17:00:00	2022-07-19 17:00:00
117	8	2022-08-28 15:00:00	2022-09-26 15:00:00
376	6	2020-05-06 01:00:00	2020-05-11 01:00:00
95	9	2020-10-29 11:00:00	2020-11-10 11:00:00
612	10	2022-09-16 02:00:00	2022-10-16 02:00:00
1000	5	2020-12-21 21:00:00	2020-12-23 21:00:00
837	4	2023-10-11 01:00:00	2023-11-07 01:00:00
7	8	2023-04-06 18:00:00	2023-04-20 18:00:00
257	10	2023-08-28 11:00:00	2023-09-15 11:00:00
207	3	2020-04-26 15:00:00	2020-05-13 15:00:00
837	5	2023-07-07 00:00:00	2023-07-12 00:00:00
306	4	2021-07-31 02:00:00	2021-08-19 02:00:00
931	7	2021-03-07 09:00:00	2021-04-01 09:00:00
495	1	2020-07-06 13:00:00	2020-07-07 13:00:00
491	10	2021-04-16 03:00:00	2021-04-27 03:00:00
54	4	2022-11-17 10:00:00	2022-12-05 10:00:00
644	1	2023-04-27 06:00:00	2023-05-17 06:00:00
221	2	2021-11-18 19:00:00	2021-12-07 19:00:00
291	5	2023-04-28 15:00:00	2023-05-21 15:00:00
781	9	2021-03-02 19:00:00	2021-03-26 19:00:00
53	4	2020-06-09 09:00:00	2020-07-05 09:00:00
334	1	2022-09-16 10:00:00	2022-10-05 10:00:00
272	7	2023-11-16 16:00:00	2023-12-02 16:00:00
399	7	2021-01-31 01:00:00	2021-03-01 01:00:00
11	2	2021-05-12 15:00:00	2021-06-01 15:00:00
504	7	2021-05-28 00:00:00	2021-06-16 00:00:00
494	2	2023-03-27 01:00:00	2023-04-06 01:00:00
175	2	2020-12-22 02:00:00	2021-01-07 02:00:00
980	10	2022-09-12 04:00:00	2022-10-09 04:00:00
683	1	2023-11-03 15:00:00	2023-11-24 15:00:00
731	10	2022-10-27 18:00:00	2022-11-07 18:00:00
22	6	2023-08-03 18:00:00	2023-08-13 18:00:00
535	5	2020-09-07 18:00:00	2020-09-27 18:00:00
834	3	2023-05-20 21:00:00	2023-06-13 21:00:00
105	2	2023-07-15 18:00:00	2023-07-20 18:00:00
593	9	2023-09-15 02:00:00	2023-10-05 02:00:00
936	7	2023-08-23 13:00:00	2023-09-01 13:00:00
484	1	2020-01-04 17:00:00	2020-01-31 17:00:00
901	3	2022-11-15 17:00:00	2022-11-29 17:00:00
888	2	2023-09-07 13:00:00	2023-09-12 13:00:00
478	1	2021-07-16 09:00:00	2021-07-22 09:00:00
848	9	2021-11-07 12:00:00	2021-12-06 12:00:00
143	6	2023-10-23 15:00:00	2023-11-14 15:00:00
937	1	2020-07-30 20:00:00	2020-08-23 20:00:00
636	1	2020-03-03 10:00:00	2020-03-09 10:00:00
929	7	2022-02-14 19:00:00	2022-02-27 19:00:00
345	7	2022-04-27 14:00:00	2022-05-12 14:00:00
811	4	2022-04-07 03:00:00	2022-05-02 03:00:00
161	2	2022-05-28 14:00:00	2022-06-25 14:00:00
362	9	2022-05-04 22:00:00	2022-05-28 22:00:00
140	7	2023-03-17 19:00:00	2023-04-14 19:00:00
297	8	2023-01-07 15:00:00	2023-01-20 15:00:00
625	8	2022-08-16 09:00:00	2022-09-08 09:00:00
37	3	2021-11-07 22:00:00	2021-11-09 22:00:00
225	10	2022-08-27 14:00:00	2022-09-15 14:00:00
485	3	2022-07-11 14:00:00	2022-07-27 14:00:00
383	8	2021-07-01 17:00:00	2021-07-03 17:00:00
272	1	2021-02-28 05:00:00	2021-03-11 05:00:00
355	10	2023-10-26 03:00:00	2023-10-31 03:00:00
873	5	2020-02-23 09:00:00	2020-03-22 09:00:00
310	1	2023-12-26 22:00:00	2024-01-13 22:00:00
408	9	2020-08-26 17:00:00	2020-08-29 17:00:00
273	10	2023-11-26 02:00:00	2023-12-21 02:00:00
232	4	2022-01-19 03:00:00	2022-02-01 03:00:00
12	8	2020-02-28 15:00:00	2020-03-18 15:00:00
480	4	2021-08-26 16:00:00	2021-08-27 16:00:00
455	3	2023-06-18 09:00:00	2023-06-23 09:00:00
519	2	2023-05-09 14:00:00	2023-05-24 14:00:00
568	4	2023-03-18 09:00:00	2023-03-29 09:00:00
939	8	2023-04-10 17:00:00	2023-04-22 17:00:00
604	6	2023-10-21 03:00:00	2023-11-18 03:00:00
990	7	2022-03-29 17:00:00	2022-04-05 17:00:00
451	9	2021-03-18 21:00:00	2021-04-16 21:00:00
224	3	2020-08-13 04:00:00	2020-08-25 04:00:00
626	1	2021-02-12 14:00:00	2021-02-24 14:00:00
854	4	2020-07-19 08:00:00	2020-08-07 08:00:00
183	7	2022-08-25 21:00:00	2022-09-11 21:00:00
282	6	2020-03-18 04:00:00	2020-03-31 04:00:00
507	6	2023-03-03 21:00:00	2023-03-12 21:00:00
592	8	2022-04-25 05:00:00	2022-05-07 05:00:00
706	5	2023-09-29 11:00:00	2023-10-21 11:00:00
924	10	2022-09-23 01:00:00	2022-10-11 01:00:00
857	10	2021-12-05 01:00:00	2021-12-27 01:00:00
252	7	2023-02-05 09:00:00	2023-02-15 09:00:00
722	7	2021-08-18 04:00:00	2021-09-12 04:00:00
112	10	2020-06-19 16:00:00	2020-07-04 16:00:00
890	3	2022-11-15 00:00:00	2022-11-20 00:00:00
391	3	2023-11-25 04:00:00	2023-12-01 04:00:00
850	1	2021-02-09 01:00:00	2021-03-01 01:00:00
134	4	2020-11-16 22:00:00	2020-12-15 22:00:00
224	9	2022-07-25 13:00:00	2022-08-11 13:00:00
826	2	2021-08-12 20:00:00	2021-08-17 20:00:00
647	8	2022-05-05 04:00:00	2022-05-27 04:00:00
711	9	2020-11-08 16:00:00	2020-11-25 16:00:00
613	1	2023-03-12 01:00:00	2023-03-19 01:00:00
88	1	2021-09-17 16:00:00	2021-09-20 16:00:00
21	3	2023-03-22 10:00:00	2023-04-08 10:00:00
888	10	2021-08-15 21:00:00	2021-08-30 21:00:00
310	10	2022-03-08 04:00:00	2022-03-22 04:00:00
878	10	2023-01-04 15:00:00	2023-01-11 15:00:00
586	3	2022-10-28 05:00:00	2022-11-07 05:00:00
886	3	2020-09-24 09:00:00	2020-10-01 09:00:00
98	3	2021-02-28 22:00:00	2021-03-17 22:00:00
889	9	2021-05-02 00:00:00	2021-05-22 00:00:00
102	7	2022-11-28 11:00:00	2022-12-24 11:00:00
533	7	2021-04-30 01:00:00	2021-05-27 01:00:00
289	5	2024-01-04 09:00:00	2024-01-31 09:00:00
131	10	2022-12-19 14:00:00	2023-01-07 14:00:00
910	5	2023-03-08 15:00:00	2023-03-13 15:00:00
378	1	2020-12-30 23:00:00	2021-01-16 23:00:00
549	3	2021-03-14 20:00:00	2021-03-26 20:00:00
814	1	2020-01-23 05:00:00	2020-02-09 05:00:00
860	8	2020-10-15 23:00:00	2020-10-22 23:00:00
45	7	2021-08-02 15:00:00	2021-08-05 15:00:00
270	9	2020-09-06 14:00:00	2020-09-22 14:00:00
458	10	2020-07-30 03:00:00	2020-08-09 03:00:00
24	5	2021-12-30 13:00:00	2022-01-04 13:00:00
876	3	2023-10-29 02:00:00	2023-11-27 02:00:00
456	5	2021-05-06 14:00:00	2021-06-01 14:00:00
794	10	2023-08-03 12:00:00	2023-08-22 12:00:00
478	4	2020-04-26 23:00:00	2020-05-18 23:00:00
654	2	2022-08-24 08:00:00	2022-09-14 08:00:00
870	5	2022-05-25 04:00:00	2022-05-31 04:00:00
752	2	2021-07-05 11:00:00	2021-07-31 11:00:00
218	9	2023-06-09 09:00:00	2023-07-07 09:00:00
511	6	2022-12-28 18:00:00	2023-01-13 18:00:00
65	2	2021-01-11 11:00:00	2021-02-10 11:00:00
429	6	2022-04-03 18:00:00	2022-04-27 18:00:00
560	5	2024-01-29 20:00:00	2024-02-18 20:00:00
245	2	2023-04-26 14:00:00	2023-05-01 14:00:00
802	1	2023-01-06 03:00:00	2023-01-26 03:00:00
499	9	2020-03-15 16:00:00	2020-03-18 16:00:00
97	6	2023-03-21 00:00:00	2023-03-26 00:00:00
986	2	2020-11-08 16:00:00	2020-11-20 16:00:00
879	7	2022-11-18 16:00:00	2022-12-13 16:00:00
562	2	2021-05-27 15:00:00	2021-06-25 15:00:00
521	3	2020-06-19 12:00:00	2020-07-02 12:00:00
910	2	2021-11-29 23:00:00	2021-12-13 23:00:00
324	6	2020-01-08 02:00:00	2020-01-10 02:00:00
393	10	2020-09-18 19:00:00	2020-09-28 19:00:00
17	3	2020-08-20 02:00:00	2020-09-12 02:00:00
260	2	2023-02-01 10:00:00	2023-02-05 10:00:00
74	3	2022-12-14 14:00:00	2022-12-17 14:00:00
646	6	2023-08-20 18:00:00	2023-09-04 18:00:00
400	4	2021-04-19 14:00:00	2021-04-30 14:00:00
932	1	2020-10-08 16:00:00	2020-10-27 16:00:00
293	9	2022-07-18 14:00:00	2022-07-26 14:00:00
299	10	2022-03-07 04:00:00	2022-03-15 04:00:00
899	5	2020-10-15 10:00:00	2020-10-26 10:00:00
158	9	2022-06-03 19:00:00	2022-06-28 19:00:00
28	9	2022-06-29 02:00:00	2022-07-27 02:00:00
133	5	2020-01-09 19:00:00	2020-02-03 19:00:00
54	5	2023-05-07 09:00:00	2023-05-23 09:00:00
571	2	2022-12-30 10:00:00	2023-01-08 10:00:00
587	8	2021-12-11 11:00:00	2022-01-08 11:00:00
511	3	2024-01-31 19:00:00	2024-02-11 19:00:00
274	1	2023-07-19 21:00:00	2023-07-30 21:00:00
608	2	2023-11-06 10:00:00	2023-11-13 10:00:00
295	10	2021-01-16 21:00:00	2021-01-20 21:00:00
46	7	2023-07-21 11:00:00	2023-08-07 11:00:00
565	5	2022-05-21 02:00:00	2022-05-29 02:00:00
875	8	2023-08-28 09:00:00	2023-09-07 09:00:00
860	4	2020-07-14 12:00:00	2020-08-10 12:00:00
526	2	2023-05-09 20:00:00	2023-06-07 20:00:00
450	7	2024-01-04 08:00:00	2024-01-30 08:00:00
218	3	2020-08-12 12:00:00	2020-08-16 12:00:00
413	7	2023-03-31 00:00:00	2023-04-28 00:00:00
222	5	2023-10-01 13:00:00	2023-10-17 13:00:00
740	10	2023-07-26 11:00:00	2023-08-19 11:00:00
725	9	2020-01-30 11:00:00	2020-02-20 11:00:00
194	9	2022-03-24 10:00:00	2022-04-02 10:00:00
107	9	2022-06-04 23:00:00	2022-06-25 23:00:00
905	5	2023-01-15 03:00:00	2023-02-10 03:00:00
118	7	2024-01-21 00:00:00	2024-01-22 00:00:00
973	6	2021-06-29 12:00:00	2021-07-15 12:00:00
878	4	2021-02-27 15:00:00	2021-03-06 15:00:00
888	5	2021-04-14 05:00:00	2021-04-19 05:00:00
800	3	2021-02-02 01:00:00	2021-02-28 01:00:00
216	10	2020-12-27 17:00:00	2021-01-15 17:00:00
546	8	2023-10-05 03:00:00	2023-10-12 03:00:00
712	8	2023-04-05 18:00:00	2023-04-24 18:00:00
149	1	2021-08-30 14:00:00	2021-09-28 14:00:00
904	1	2022-04-22 00:00:00	2022-05-11 00:00:00
931	4	2023-09-03 12:00:00	2023-09-29 12:00:00
285	4	2023-02-23 14:00:00	2023-02-25 14:00:00
731	10	2023-11-26 15:00:00	2023-11-29 15:00:00
819	6	2021-11-19 01:00:00	2021-11-28 01:00:00
80	2	2023-09-01 15:00:00	2023-09-21 15:00:00
212	6	2023-01-10 09:00:00	2023-01-30 09:00:00
554	10	2023-01-02 10:00:00	2023-01-05 10:00:00
94	6	2022-06-24 18:00:00	2022-07-11 18:00:00
294	10	2023-12-16 09:00:00	2024-01-06 09:00:00
512	8	2023-09-14 02:00:00	2023-09-28 02:00:00
637	7	2023-09-22 20:00:00	2023-09-23 20:00:00
876	2	2023-09-14 16:00:00	2023-10-09 16:00:00
683	2	2020-10-06 17:00:00	2020-11-04 17:00:00
726	9	2024-01-13 19:00:00	2024-02-02 19:00:00
253	3	2023-04-06 20:00:00	2023-05-06 20:00:00
934	5	2022-12-22 19:00:00	2022-12-24 19:00:00
483	6	2024-01-14 18:00:00	2024-01-17 18:00:00
59	5	2022-05-15 23:00:00	2022-06-02 23:00:00
234	7	2020-11-05 22:00:00	2020-11-07 22:00:00
842	1	2021-11-08 16:00:00	2021-12-07 16:00:00
644	4	2021-10-26 10:00:00	2021-10-30 10:00:00
82	8	2021-07-06 04:00:00	2021-08-01 04:00:00
723	1	2020-03-04 17:00:00	2020-03-17 17:00:00
706	2	2021-02-12 02:00:00	2021-02-20 02:00:00
563	6	2022-06-04 02:00:00	2022-06-10 02:00:00
380	5	2020-03-31 18:00:00	2020-04-08 18:00:00
38	5	2022-11-13 15:00:00	2022-11-30 15:00:00
568	10	2022-12-21 05:00:00	2023-01-04 05:00:00
124	6	2020-10-29 04:00:00	2020-11-26 04:00:00
177	10	2022-05-08 17:00:00	2022-05-27 17:00:00
305	1	2020-10-02 02:00:00	2020-10-05 02:00:00
326	6	2020-07-05 12:00:00	2020-07-30 12:00:00
852	8	2023-09-22 18:00:00	2023-10-10 18:00:00
609	1	2022-06-18 21:00:00	2022-07-10 21:00:00
6	4	2023-04-02 22:00:00	2023-04-12 22:00:00
14	6	2022-01-15 16:00:00	2022-01-21 16:00:00
329	5	2020-05-24 16:00:00	2020-06-19 16:00:00
407	8	2022-10-26 18:00:00	2022-11-12 18:00:00
316	5	2022-07-25 16:00:00	2022-08-04 16:00:00
88	10	2020-06-17 12:00:00	2020-06-25 12:00:00
551	6	2022-05-18 05:00:00	2022-06-02 05:00:00
813	10	2021-01-25 02:00:00	2021-02-06 02:00:00
284	6	2021-04-17 00:00:00	2021-05-13 00:00:00
896	1	2020-03-09 16:00:00	2020-04-01 16:00:00
326	1	2020-05-21 08:00:00	2020-06-16 08:00:00
435	7	2020-04-18 03:00:00	2020-05-17 03:00:00
630	4	2020-09-30 15:00:00	2020-10-08 15:00:00
432	4	2021-09-18 00:00:00	2021-10-09 00:00:00
889	2	2021-04-18 18:00:00	2021-04-29 18:00:00
90	5	2023-10-08 21:00:00	2023-10-09 21:00:00
998	2	2022-05-01 01:00:00	2022-05-25 01:00:00
811	1	2021-06-27 02:00:00	2021-07-11 02:00:00
340	5	2020-08-02 03:00:00	2020-08-13 03:00:00
6	10	2022-01-02 19:00:00	2022-01-13 19:00:00
756	9	2023-07-16 14:00:00	2023-08-03 14:00:00
527	5	2020-09-19 14:00:00	2020-10-04 14:00:00
663	10	2020-08-27 09:00:00	2020-09-02 09:00:00
641	6	2024-02-01 03:00:00	2024-02-14 03:00:00
704	10	2023-09-23 18:00:00	2023-09-27 18:00:00
16	7	2021-08-04 14:00:00	2021-08-21 14:00:00
569	2	2020-10-03 17:00:00	2020-10-20 17:00:00
887	10	2022-07-29 10:00:00	2022-08-26 10:00:00
537	4	2023-07-20 08:00:00	2023-08-01 08:00:00
218	5	2021-02-23 21:00:00	2021-02-28 21:00:00
52	6	2023-12-15 09:00:00	2023-12-23 09:00:00
621	6	2020-10-14 17:00:00	2020-10-27 17:00:00
573	3	2020-02-16 02:00:00	2020-03-16 02:00:00
380	1	2022-01-07 12:00:00	2022-01-29 12:00:00
45	6	2020-10-10 13:00:00	2020-11-09 13:00:00
69	3	2021-12-01 20:00:00	2021-12-17 20:00:00
195	7	2023-08-20 17:00:00	2023-09-01 17:00:00
319	7	2022-01-13 12:00:00	2022-01-19 12:00:00
691	9	2022-12-01 01:00:00	2022-12-16 01:00:00
457	10	2021-02-27 15:00:00	2021-03-01 15:00:00
169	8	2020-03-05 04:00:00	2020-03-16 04:00:00
480	4	2021-09-27 03:00:00	2021-10-27 03:00:00
384	5	2020-08-11 00:00:00	2020-08-27 00:00:00
141	9	2021-03-19 17:00:00	2021-04-06 17:00:00
638	3	2021-04-21 09:00:00	2021-05-11 09:00:00
663	7	2023-04-12 18:00:00	2023-05-07 18:00:00
522	8	2023-09-11 18:00:00	2023-10-10 18:00:00
80	2	2021-02-23 12:00:00	2021-03-04 12:00:00
123	4	2023-05-19 23:00:00	2023-06-15 23:00:00
689	5	2021-06-05 13:00:00	2021-06-25 13:00:00
939	5	2020-05-25 13:00:00	2020-06-21 13:00:00
461	8	2022-08-06 10:00:00	2022-09-04 10:00:00
981	2	2020-05-02 03:00:00	2020-05-15 03:00:00
143	5	2021-10-04 14:00:00	2021-10-20 14:00:00
221	4	2022-02-15 04:00:00	2022-03-16 04:00:00
751	10	2023-08-22 20:00:00	2023-09-15 20:00:00
484	6	2023-10-14 23:00:00	2023-10-16 23:00:00
121	1	2023-05-23 01:00:00	2023-06-18 01:00:00
529	9	2020-05-02 04:00:00	2020-05-17 04:00:00
79	3	2020-05-09 16:00:00	2020-05-24 16:00:00
678	4	2023-01-04 20:00:00	2023-01-18 20:00:00
978	3	2020-10-27 14:00:00	2020-11-03 14:00:00
679	3	2021-10-30 16:00:00	2021-11-22 16:00:00
437	10	2023-10-13 15:00:00	2023-11-08 15:00:00
948	1	2021-03-19 14:00:00	2021-03-23 14:00:00
145	2	2021-03-07 05:00:00	2021-03-11 05:00:00
283	6	2020-06-02 15:00:00	2020-06-30 15:00:00
40	6	2023-04-23 20:00:00	2023-05-02 20:00:00
14	6	2020-09-02 09:00:00	2020-09-10 09:00:00
880	4	2020-04-26 17:00:00	2020-05-18 17:00:00
400	1	2022-06-28 19:00:00	2022-07-06 19:00:00
360	3	2023-06-12 17:00:00	2023-07-08 17:00:00
817	8	2021-06-16 05:00:00	2021-06-19 05:00:00
152	3	2021-12-25 17:00:00	2022-01-16 17:00:00
908	7	2022-01-05 15:00:00	2022-01-16 15:00:00
640	3	2021-10-05 09:00:00	2021-10-09 09:00:00
187	4	2023-08-13 03:00:00	2023-08-22 03:00:00
598	3	2022-03-24 20:00:00	2022-04-17 20:00:00
337	4	2022-10-29 05:00:00	2022-11-12 05:00:00
764	7	2023-06-04 12:00:00	2023-06-29 12:00:00
218	2	2023-10-05 23:00:00	2023-11-03 23:00:00
320	8	2020-09-27 02:00:00	2020-10-11 02:00:00
355	1	2020-03-19 10:00:00	2020-03-25 10:00:00
90	9	2023-11-30 19:00:00	2023-12-26 19:00:00
536	10	2022-07-24 21:00:00	2022-08-03 21:00:00
162	7	2020-04-16 18:00:00	2020-05-04 18:00:00
735	6	2023-03-28 08:00:00	2023-04-07 08:00:00
754	3	2022-11-17 23:00:00	2022-11-27 23:00:00
724	3	2021-02-10 05:00:00	2021-03-11 05:00:00
187	9	2021-06-20 20:00:00	2021-07-02 20:00:00
546	4	2020-02-09 11:00:00	2020-02-25 11:00:00
882	1	2022-12-28 13:00:00	2023-01-17 13:00:00
106	8	2022-01-28 05:00:00	2022-02-23 05:00:00
871	5	2021-01-10 02:00:00	2021-01-12 02:00:00
291	10	2022-09-08 03:00:00	2022-10-06 03:00:00
105	7	2023-02-19 12:00:00	2023-02-22 12:00:00
432	6	2020-03-07 20:00:00	2020-03-24 20:00:00
601	5	2021-02-10 14:00:00	2021-02-18 14:00:00
760	5	2020-01-05 19:00:00	2020-01-10 19:00:00
439	8	2022-03-08 00:00:00	2022-03-15 00:00:00
239	7	2022-02-19 23:00:00	2022-03-12 23:00:00
410	1	2023-03-24 23:00:00	2023-04-05 23:00:00
231	8	2022-01-18 00:00:00	2022-01-24 00:00:00
349	7	2023-01-22 21:00:00	2023-02-12 21:00:00
119	8	2021-05-10 15:00:00	2021-06-03 15:00:00
658	4	2020-07-22 20:00:00	2020-08-20 20:00:00
38	4	2023-01-13 01:00:00	2023-02-09 01:00:00
39	1	2022-04-10 15:00:00	2022-04-21 15:00:00
617	5	2022-08-17 15:00:00	2022-09-09 15:00:00
599	3	2022-08-14 22:00:00	2022-09-03 22:00:00
682	1	2021-03-12 05:00:00	2021-03-24 05:00:00
826	6	2021-06-01 08:00:00	2021-06-08 08:00:00
969	4	2022-05-12 21:00:00	2022-05-13 21:00:00
304	8	2022-07-03 12:00:00	2022-07-20 12:00:00
898	1	2023-02-21 15:00:00	2023-03-09 15:00:00
277	1	2020-12-10 20:00:00	2020-12-25 20:00:00
872	6	2020-01-04 03:00:00	2020-01-30 03:00:00
691	3	2023-07-05 14:00:00	2023-07-08 14:00:00
514	3	2022-10-04 17:00:00	2022-10-24 17:00:00
393	6	2022-07-17 06:00:00	2022-07-23 06:00:00
685	5	2021-07-28 19:00:00	2021-07-31 19:00:00
679	10	2022-12-15 21:00:00	2023-01-03 21:00:00
220	4	2021-08-06 19:00:00	2021-09-03 19:00:00
62	9	2022-09-16 10:00:00	2022-10-13 10:00:00
335	9	2023-03-27 19:00:00	2023-04-12 19:00:00
331	5	2020-09-04 17:00:00	2020-09-30 17:00:00
636	6	2021-03-15 00:00:00	2021-04-13 00:00:00
668	6	2023-06-30 23:00:00	2023-07-25 23:00:00
10	8	2023-12-07 16:00:00	2023-12-25 16:00:00
983	9	2021-10-14 14:00:00	2021-10-17 14:00:00
807	7	2022-01-11 13:00:00	2022-01-15 13:00:00
539	9	2021-06-20 01:00:00	2021-07-11 01:00:00
745	5	2020-07-05 02:00:00	2020-07-26 02:00:00
359	5	2023-10-06 02:00:00	2023-10-21 02:00:00
346	7	2021-01-08 00:00:00	2021-02-02 00:00:00
114	6	2023-01-21 01:00:00	2023-01-31 01:00:00
370	6	2022-10-12 14:00:00	2022-10-19 14:00:00
732	7	2021-09-03 14:00:00	2021-09-24 14:00:00
490	4	2022-01-01 00:00:00	2022-01-15 00:00:00
213	1	2023-02-20 02:00:00	2023-03-14 02:00:00
276	2	2022-02-04 14:00:00	2022-02-25 14:00:00
227	6	2023-06-08 19:00:00	2023-06-23 19:00:00
611	8	2020-04-12 04:00:00	2020-04-13 04:00:00
66	5	2023-11-24 09:00:00	2023-12-04 09:00:00
550	3	2021-10-06 02:00:00	2021-10-24 02:00:00
908	3	2020-10-15 09:00:00	2020-10-29 09:00:00
612	1	2020-06-06 04:00:00	2020-06-15 04:00:00
677	3	2023-08-11 09:00:00	2023-08-14 09:00:00
412	6	2021-01-04 18:00:00	2021-01-15 18:00:00
707	8	2024-01-17 04:00:00	2024-01-31 04:00:00
596	1	2023-07-04 18:00:00	2023-07-11 18:00:00
159	1	2023-09-12 22:00:00	2023-09-20 22:00:00
751	6	2021-03-15 16:00:00	2021-03-25 16:00:00
161	7	2020-05-02 13:00:00	2020-05-24 13:00:00
632	1	2021-06-05 06:00:00	2021-06-17 06:00:00
45	3	2022-02-16 21:00:00	2022-02-21 21:00:00
368	6	2022-09-03 13:00:00	2022-09-13 13:00:00
817	6	2023-12-20 22:00:00	2024-01-18 22:00:00
556	2	2020-10-08 11:00:00	2020-11-01 11:00:00
540	7	2023-12-12 23:00:00	2023-12-26 23:00:00
226	6	2021-09-30 05:00:00	2021-10-22 05:00:00
849	7	2020-08-02 18:00:00	2020-08-04 18:00:00
848	3	2022-12-04 22:00:00	2023-01-02 22:00:00
321	4	2020-10-01 04:00:00	2020-10-29 04:00:00
607	10	2023-05-30 11:00:00	2023-06-28 11:00:00
940	8	2020-08-29 03:00:00	2020-09-15 03:00:00
671	5	2021-08-03 10:00:00	2021-08-27 10:00:00
584	3	2023-11-28 03:00:00	2023-12-23 03:00:00
373	2	2020-04-30 10:00:00	2020-05-16 10:00:00
426	5	2021-09-07 05:00:00	2021-09-25 05:00:00
909	10	2023-11-02 06:00:00	2023-12-01 06:00:00
783	3	2021-01-11 08:00:00	2021-02-04 08:00:00
891	10	2023-11-02 00:00:00	2023-11-08 00:00:00
645	3	2021-03-05 08:00:00	2021-03-22 08:00:00
574	10	2023-10-01 21:00:00	2023-10-23 21:00:00
57	4	2023-10-16 13:00:00	2023-10-27 13:00:00
618	10	2023-05-07 19:00:00	2023-05-26 19:00:00
32	10	2022-11-12 20:00:00	2022-11-29 20:00:00
74	7	2023-01-24 10:00:00	2023-02-07 10:00:00
190	5	2024-01-31 11:00:00	2024-02-02 11:00:00
699	5	2023-08-04 15:00:00	2023-08-07 15:00:00
435	6	2022-04-20 01:00:00	2022-04-24 01:00:00
490	7	2021-03-06 17:00:00	2021-03-13 17:00:00
866	4	2021-10-04 01:00:00	2021-10-11 01:00:00
508	10	2021-10-12 20:00:00	2021-11-09 20:00:00
959	4	2020-07-02 14:00:00	2020-07-03 14:00:00
793	8	2021-10-03 09:00:00	2021-10-27 09:00:00
191	4	2021-06-22 21:00:00	2021-07-19 21:00:00
940	3	2022-08-27 11:00:00	2022-09-25 11:00:00
299	7	2023-10-19 13:00:00	2023-10-25 13:00:00
500	5	2020-11-25 02:00:00	2020-12-17 02:00:00
586	5	2022-06-19 02:00:00	2022-07-05 02:00:00
32	4	2021-06-27 13:00:00	2021-07-08 13:00:00
635	6	2023-05-28 06:00:00	2023-06-20 06:00:00
427	8	2020-02-20 15:00:00	2020-03-06 15:00:00
421	1	2020-01-08 19:00:00	2020-01-15 19:00:00
237	8	2021-08-12 03:00:00	2021-08-23 03:00:00
49	7	2020-10-26 19:00:00	2020-11-10 19:00:00
\.


--
-- Data for Name: objeto_medico; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.objeto_medico (id_objeto, nombre_objeto, tipo_objeto, descripcion, stock_actual, stock_minimo, costo_unitario) FROM stdin;
11	Baya Pecha	Baya	Cura el envenenamiento	400	40	80.00
13	Baya Cheri	Baya	Cura la parálisis	380	38	80.00
3	Hiper Poción	Pocion	Restaura 120 PS	198	20	1200.00
8	Antiparalítico	Medicina	Cura la parálisis	149	15	200.00
5	Revivir	Revivir	Revive con la mitad de PS	79	10	1500.00
14	Baya Aspear	Baya	Cura la congelación	198	20	90.00
4	Poción Máxima	Pocion	Restaura todos los PS	98	10	2500.00
9	Cura Total	Medicina	Cura cualquier estado alterado	97	10	600.00
10	Baya Oran	Baya	Restaura 10 PS al Pokémon	595	60	50.00
1	Poción	Pocion	Restaura 20 PS	494	50	300.00
12	Baya Rawst	Baya	Cura la quemadura	347	35	80.00
2	Súper Poción	Pocion	Restaura 60 PS	297	30	700.00
7	Antídoto	Antidoto	Cura el envenenamiento	197	20	100.00
15	Suero Especial	Medicina	Tratamiento antiviral avanzado	56	10	950.00
6	Revivir Máximo	Revivir	Revive con todos los PS	39	5	4000.00
\.


--
-- Data for Name: personal_medico; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.personal_medico (id_personal, nombre, apellido, cargo, turno, fecha_contratacion, telefono) FROM stdin;
1	Joy	Kanto	Enfermera	Mañana	2020-03-01	555-0101
2	Joy	Johto	Enfermera	Tarde	2021-06-15	555-0102
3	Oak	Samuel	Doctor	Mañana	2015-01-10	555-0103
4	Fuji	Takeshi	Especialista	Noche	2018-09-20	555-0104
5	Akihabara	Rinta	Doctor	Tarde	2022-04-01	555-0105
6	Mimosa	Elena	Enfermera	Noche	2023-01-08	555-0106
7	Straton	Marcus	Doctor	Mañana	2019-07-22	555-0107
8	Joy	Sinnoh	Enfermera	Tarde	2024-02-14	555-0108
9	Lund	Petra	Especialista	Mañana	2017-11-03	555-0109
10	Kris	Daiki	Doctor	Noche	2020-05-30	555-0110
\.


--
-- Data for Name: pokemon; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.pokemon (id_pokemon, apodo, id_especie, id_entrenador, nivel, naturaleza, estado_salud, fecha_captura, genero) FROM stdin;
1	Charizard	6	1	62	Valiente	Recuperado	2010-09-15	M
2	Pikachu	10	1	45	Alegre	Sano	2010-04-01	M
3	Psyduck	15	2	28	Tranquila	EnTratamiento	2011-07-05	M
4	Starmie	15	2	38	Modesta	Herido	2011-03-20	F
5	Vulpix	16	3	35	Osada	EnObservacion	2012-02-14	F
6	Onix	18	3	42	Firme	Sano	2010-11-01	M
7	Eevee	16	4	30	Tímida	Sano	2012-05-01	F
8	Blastoise	9	4	65	Seria	Sano	2010-04-01	M
9	Beautifly	19	5	30	Alegre	Herido	2013-11-22	F
10	Venusaur	3	5	55	Tranquila	Recuperado	2013-08-10	F
11	Buneary	12	6	25	Tímida	Sano	2014-04-01	F
12	Piplup	7	6	30	Modest	EnTratamiento	2014-01-15	F
13	Emolga	11	7	35	Impish	Herido	2015-02-28	F
14	Dragonite	6	7	55	Naive	Sano	2014-09-09	M
15	Chespin	19	8	28	Rash	EnTratamiento	2015-10-31	M
16	Heliolisk	10	8	40	Timid	Sano	2015-06-17	M
17	Pancham	14	9	22	Jolly	Herido	2016-05-05	M
18	Fennekin	20	9	25	Gentle	Sano	2016-01-20	F
19	Comfey	12	10	18	Bold	Sano	2017-03-07	F
20	Snowy	13	10	20	Calm	EnObservacion	2016-11-18	F
21	Marowak	18	11	40	Adamant	Sano	2017-09-21	M
22	Turtonator	6	11	48	Brave	Herido	2017-07-04	M
23	Sandy	15	12	18	Naive	Sano	2018-02-10	F
24	Popplio	7	12	22	Quiet	EnTratamiento	2017-12-01	F
25	Vikavolt	10	13	35	Modest	Sano	2018-06-15	M
26	Togedemaru	11	13	30	Jolly	Herido	2018-04-22	M
27	Bounsweet	19	14	15	Calm	EnObservacion	2018-11-30	F
28	Tsareena	3	14	38	Bold	Sano	2018-09-01	F
29	Snorlax	18	15	75	Relaxed	Sano	2009-01-01	M
30	Espeon	17	15	80	Timid	Sano	2008-06-01	M
31	Fénix_1	2	2	52	Modesta	Recuperado	2022-03-27	M
32	Trueno_2	3	3	20	Osada	Sano	2013-06-26	N
33	Lanza_3	4	4	95	Modesta	EnObservacion	2014-05-28	N
34	Hielo_4	5	5	70	Alegre	Recuperado	2018-12-09	N
35	Escudo_5	6	6	17	Bold	Herido	2017-02-02	N
36	Furia_6	7	7	36	Naive	EnTratamiento	2018-03-22	N
37	Volcán_7	8	8	75	Tímida	Herido	2011-11-14	N
38	Furia_8	9	9	49	Seria	Recuperado	2022-07-16	N
39	Hielo_9	10	10	48	Naive	Herido	2018-07-07	F
40	Fénix_10	11	11	45	Tranquila	EnObservacion	2021-11-07	F
41	Diente_11	12	12	35	Firme	EnTratamiento	2022-02-01	N
42	Cascada_12	13	13	58	Osada	Herido	2021-03-20	M
43	Alba_13	14	14	65	Seria	Herido	2019-10-01	N
44	Brillo_14	15	15	96	Tranquila	Recuperado	2013-03-01	M
45	Viento_15	16	16	96	Seria	Herido	2020-08-11	F
46	Noche_16	17	17	17	Bold	Sano	2019-02-12	N
47	Sombra_17	18	18	68	Modesta	Herido	2013-07-23	M
48	Alba_18	19	19	11	Seria	EnTratamiento	2018-12-22	N
49	Trueno_19	20	20	44	Tranquila	Recuperado	2023-07-19	M
50	Volcán_20	1	21	3	Valiente	Herido	2012-08-04	M
51	Sombra_21	2	22	64	Osada	EnTratamiento	2022-05-30	F
52	Hielo_22	3	23	56	Osada	Sano	2013-10-19	N
53	Roca_23	4	24	82	Modesta	EnTratamiento	2018-12-30	N
54	Chispa_24	5	25	89	Modesta	Herido	2022-02-08	F
55	Fénix_25	6	26	56	Alegre	EnObservacion	2022-12-17	F
56	Flor_26	7	27	55	Firme	EnTratamiento	2021-07-17	F
57	Llama_27	8	28	37	Modesta	Recuperado	2020-10-09	N
58	Garra_28	9	29	81	Valiente	EnObservacion	2019-01-27	M
59	Veneno_29	10	30	66	Firme	EnObservacion	2014-03-29	N
60	Rayo_30	11	31	47	Valiente	Recuperado	2023-03-28	N
61	Lanza_31	12	32	24	Seria	Sano	2014-05-29	M
62	Chispa_32	13	33	22	Firme	Sano	2019-10-11	N
63	Cascada_33	14	34	35	Valiente	Recuperado	2013-06-08	M
64	Hoja_34	15	35	15	Firme	Herido	2017-04-16	F
65	Garra_35	16	36	98	Osada	Recuperado	2018-02-21	M
66	Diente_36	17	37	64	Valiente	Sano	2022-09-21	F
67	Brillo_37	18	38	11	Tranquila	EnObservacion	2016-06-07	F
68	Llama_38	19	39	55	Naive	EnObservacion	2015-03-20	F
69	Chispa_39	20	40	87	Osada	EnTratamiento	2016-09-21	F
70	Sombra_40	1	41	86	Valiente	EnTratamiento	2019-04-25	F
71	Tierra_41	2	42	77	Tranquila	Recuperado	2019-12-17	M
72	Llama_42	3	43	43	Osada	Sano	2020-11-03	M
73	Lanza_43	4	44	79	Modesta	Herido	2019-01-09	M
74	Espina_44	5	45	31	Alegre	Recuperado	2010-10-08	F
75	Marea_45	6	46	64	Firme	EnTratamiento	2012-02-14	M
76	Furia_46	7	47	70	Firme	Sano	2019-03-28	F
77	Garra_47	8	48	13	Modesta	Herido	2018-01-30	N
78	Chispa_48	9	49	99	Alegre	EnObservacion	2020-07-30	M
79	Hielo_49	10	50	94	Valiente	Herido	2014-07-13	F
80	Noche_50	11	51	63	Naive	Herido	2013-07-17	M
81	Garra_51	12	52	96	Naive	Recuperado	2018-09-23	M
82	Chispa_52	13	53	89	Osada	Recuperado	2019-11-18	F
83	Marea_53	14	54	79	Seria	EnTratamiento	2022-04-14	M
84	Lanza_54	15	55	87	Seria	Recuperado	2017-03-26	F
85	Furia_55	16	56	32	Modesta	Recuperado	2013-02-13	F
86	Alba_56	17	57	97	Tranquila	EnTratamiento	2013-10-20	F
87	Fénix_57	18	58	75	Valiente	Herido	2016-12-16	F
88	Niebla_58	19	59	7	Firme	EnTratamiento	2017-04-09	N
89	Alba_59	20	60	12	Alegre	EnTratamiento	2019-08-07	M
90	Veneno_60	1	61	97	Naive	Sano	2017-04-14	M
91	Llama_61	2	62	96	Seria	Herido	2019-10-13	M
92	Furia_62	3	63	42	Bold	Recuperado	2016-08-06	M
93	Tierra_63	4	64	44	Bold	EnObservacion	2014-01-28	F
94	Rayo_64	5	65	93	Bold	EnTratamiento	2022-10-28	M
95	Tierra_65	6	66	59	Alegre	EnTratamiento	2021-05-17	F
96	Viento_66	7	67	69	Bold	EnTratamiento	2021-02-12	F
97	Tormenta_67	8	68	9	Naive	EnObservacion	2016-01-15	M
98	Garra_68	9	69	76	Modesta	Herido	2023-06-30	F
99	Trueno_69	10	70	5	Naive	Herido	2021-12-28	M
100	Cristal_70	11	71	12	Firme	Recuperado	2020-12-12	N
101	Viento_71	12	72	35	Alegre	EnObservacion	2012-10-06	N
102	Trueno_72	13	73	54	Osada	EnObservacion	2013-06-24	F
103	Viento_73	14	74	88	Seria	Sano	2021-06-22	F
104	Roca_74	15	75	75	Osada	Herido	2010-04-02	N
105	Noche_75	16	76	45	Tranquila	EnTratamiento	2016-09-14	F
106	Flor_76	17	77	53	Alegre	EnTratamiento	2017-05-26	N
107	Roca_77	18	78	62	Osada	Herido	2012-06-07	F
108	Roca_78	19	79	47	Alegre	Herido	2016-02-08	F
109	Fénix_79	20	80	76	Firme	Recuperado	2019-08-24	F
110	Llama_80	1	81	82	Naive	Herido	2017-11-16	M
111	Diente_81	2	82	72	Bold	EnTratamiento	2016-05-14	F
112	Fuego_82	3	83	79	Naive	EnObservacion	2023-02-07	F
113	Lanza_83	4	84	1	Tímida	EnObservacion	2011-10-13	M
114	Rayo_84	5	85	47	Modesta	Recuperado	2012-07-06	N
115	Marea_85	6	86	96	Naive	Sano	2023-01-23	F
116	Noche_86	7	87	70	Modesta	Recuperado	2021-09-23	M
117	Furia_87	8	88	16	Tranquila	EnObservacion	2016-07-08	M
118	Hielo_88	9	89	2	Osada	EnObservacion	2022-03-23	N
119	Flor_89	10	90	88	Valiente	Sano	2017-07-18	M
120	Ola_90	11	91	30	Alegre	Sano	2021-09-30	F
121	Escudo_91	12	92	22	Seria	Recuperado	2015-07-10	M
122	Brillo_92	13	93	4	Tímida	EnObservacion	2021-03-03	F
123	Ola_93	14	94	98	Seria	Herido	2018-10-17	F
124	Lanza_94	15	95	41	Seria	Recuperado	2020-11-20	F
125	Veneno_95	16	96	17	Osada	EnObservacion	2021-11-29	F
126	Tierra_96	17	97	66	Seria	Recuperado	2019-02-23	F
127	Lanza_97	18	98	10	Firme	EnTratamiento	2022-10-22	M
128	Chispa_98	19	99	69	Modesta	EnObservacion	2011-07-26	F
129	Volcán_99	20	100	46	Tranquila	Sano	2017-11-04	N
130	Trueno_100	1	101	15	Bold	EnObservacion	2020-01-03	F
131	Veneno_101	2	102	17	Seria	Herido	2017-06-12	N
132	Trueno_102	3	103	85	Osada	Sano	2017-11-14	F
133	Trueno_103	4	104	27	Alegre	Sano	2022-08-20	M
134	Viento_104	5	105	61	Tranquila	Herido	2014-08-21	M
135	Hielo_105	6	106	96	Bold	EnTratamiento	2020-10-27	F
136	Roca_106	7	107	7	Seria	EnTratamiento	2019-01-16	F
137	Fuego_107	8	108	19	Tranquila	Sano	2014-06-18	F
138	Tierra_108	9	109	24	Bold	EnObservacion	2013-08-01	M
139	Niebla_109	10	110	64	Tímida	Recuperado	2019-02-26	N
140	Espina_110	11	111	43	Firme	Recuperado	2013-01-19	M
141	Brillo_111	12	112	30	Osada	Recuperado	2011-06-16	N
142	Cristal_112	13	113	43	Osada	EnObservacion	2014-12-17	N
143	Hoja_113	14	114	88	Alegre	EnTratamiento	2011-09-28	F
144	Sombra_114	15	115	83	Tímida	Herido	2010-03-05	M
145	Hielo_115	16	116	23	Seria	Herido	2010-08-29	F
146	Tormenta_116	17	117	51	Osada	Sano	2016-04-08	N
147	Chispa_117	18	118	83	Seria	Recuperado	2010-04-20	F
148	Cristal_118	19	119	5	Tímida	EnTratamiento	2022-09-09	M
149	Lanza_119	20	120	65	Firme	EnObservacion	2010-11-22	F
150	Espina_120	1	121	16	Tímida	EnTratamiento	2016-06-28	M
151	Chispa_121	2	122	86	Naive	Sano	2016-05-31	N
152	Ola_122	3	123	40	Tranquila	EnObservacion	2010-11-04	N
153	Rayo_123	4	124	72	Tranquila	Recuperado	2017-01-13	M
154	Niebla_124	5	125	86	Modesta	EnObservacion	2016-01-12	F
155	Ola_125	6	126	80	Bold	Herido	2016-05-20	F
156	Viento_126	7	127	30	Osada	Recuperado	2014-03-04	N
157	Sombra_127	8	128	77	Alegre	EnObservacion	2015-02-24	F
158	Fénix_128	9	129	92	Modesta	EnObservacion	2010-07-07	N
159	Lanza_129	10	130	54	Tranquila	EnObservacion	2020-08-16	F
160	Viento_130	11	131	7	Alegre	EnObservacion	2021-09-20	F
161	Fuego_131	12	132	59	Bold	Recuperado	2021-06-22	N
162	Marea_132	13	133	71	Tranquila	EnObservacion	2017-08-09	M
163	Hoja_133	14	134	49	Alegre	EnTratamiento	2012-08-07	M
164	Marea_134	15	135	32	Bold	Herido	2022-01-08	N
165	Hoja_135	16	136	25	Seria	Recuperado	2019-07-30	M
166	Rayo_136	17	137	91	Valiente	Sano	2019-12-26	F
167	Garra_137	18	138	39	Tranquila	Herido	2013-02-23	M
168	Viento_138	19	139	50	Osada	Sano	2014-01-20	M
169	Rayo_139	20	140	46	Modesta	Herido	2015-07-27	M
170	Roca_140	1	141	70	Modesta	EnObservacion	2018-03-18	M
171	Trueno_141	2	142	20	Naive	Sano	2020-05-08	N
172	Brillo_142	3	143	92	Modesta	Sano	2011-08-06	F
173	Cascada_143	4	144	1	Naive	EnObservacion	2011-07-31	M
174	Hoja_144	5	145	85	Alegre	EnTratamiento	2013-11-26	N
175	Chispa_145	6	146	29	Modesta	Sano	2017-03-06	N
176	Trueno_146	7	147	21	Bold	Recuperado	2010-06-12	F
177	Ola_147	8	148	22	Bold	Sano	2010-12-13	N
178	Cascada_148	9	149	78	Tímida	EnObservacion	2019-09-26	N
179	Volcán_149	10	150	73	Bold	Herido	2010-11-05	F
180	Diente_150	11	151	99	Seria	EnObservacion	2018-02-20	F
181	Noche_151	12	152	60	Alegre	Herido	2015-05-16	M
182	Sombra_152	13	153	54	Bold	EnTratamiento	2018-02-05	M
183	Furia_153	14	154	21	Firme	EnTratamiento	2015-12-06	M
184	Brillo_154	15	155	84	Osada	EnObservacion	2021-10-31	N
185	Marea_155	16	156	32	Valiente	Sano	2019-11-24	F
186	Niebla_156	17	157	64	Seria	Recuperado	2011-09-02	N
187	Roca_157	18	158	68	Modesta	EnTratamiento	2017-11-29	F
188	Sombra_158	19	159	78	Tímida	Recuperado	2021-06-21	N
189	Veneno_159	20	160	91	Modesta	Sano	2016-12-26	N
190	Espina_160	1	161	38	Naive	Herido	2020-12-24	M
191	Noche_161	2	162	1	Alegre	Herido	2019-05-02	M
192	Marea_162	3	163	50	Modesta	EnTratamiento	2014-11-27	M
193	Alba_163	4	164	78	Tímida	EnTratamiento	2016-06-29	F
194	Roca_164	5	165	9	Bold	Herido	2012-12-25	M
195	Cristal_165	6	166	19	Naive	Recuperado	2013-06-20	M
196	Trueno_166	7	167	65	Tranquila	Sano	2019-10-11	M
197	Fénix_167	8	168	11	Osada	Recuperado	2018-08-14	N
198	Noche_168	9	169	7	Naive	Sano	2017-09-13	F
199	Espina_169	10	170	93	Valiente	EnObservacion	2010-11-04	N
200	Fénix_170	11	171	91	Firme	Sano	2022-12-29	M
201	Marea_171	12	172	25	Alegre	EnTratamiento	2014-07-21	F
202	Alba_172	13	173	80	Osada	Herido	2018-06-01	M
203	Llama_173	14	174	99	Alegre	Sano	2020-09-01	M
204	Noche_174	15	175	44	Seria	EnObservacion	2013-06-25	F
205	Roca_175	16	176	79	Bold	Recuperado	2020-10-30	M
206	Viento_176	17	177	87	Osada	Sano	2021-01-13	N
207	Flor_177	18	178	91	Seria	Herido	2023-01-02	F
208	Sombra_178	19	179	61	Bold	Sano	2021-12-31	F
209	Tierra_179	20	180	30	Alegre	EnTratamiento	2010-02-10	M
210	Niebla_180	1	181	96	Valiente	EnTratamiento	2015-09-11	N
211	Flor_181	2	182	74	Seria	Sano	2021-02-12	F
212	Volcán_182	3	183	43	Alegre	EnTratamiento	2012-05-21	M
213	Tormenta_183	4	184	13	Tímida	EnTratamiento	2012-10-30	M
214	Fénix_184	5	185	36	Tímida	EnObservacion	2013-06-28	F
215	Escudo_185	6	186	1	Naive	EnObservacion	2016-04-24	F
216	Furia_186	7	187	37	Tranquila	Sano	2017-05-17	N
217	Cascada_187	8	188	48	Osada	EnTratamiento	2015-08-22	N
218	Fuego_188	9	189	92	Modesta	EnTratamiento	2011-05-10	N
219	Cristal_189	10	190	59	Osada	EnTratamiento	2013-05-27	N
220	Viento_190	11	191	57	Bold	Sano	2023-07-20	F
221	Escudo_191	12	192	51	Tranquila	Herido	2021-09-22	N
222	Sombra_192	13	193	66	Seria	EnTratamiento	2012-06-15	N
223	Ola_193	14	194	62	Naive	EnTratamiento	2023-06-05	M
224	Tierra_194	15	195	15	Alegre	Sano	2022-09-06	N
225	Flor_195	16	196	27	Firme	Herido	2018-05-14	F
226	Ola_196	17	197	23	Tranquila	Herido	2019-06-25	N
227	Garra_197	18	198	26	Alegre	Recuperado	2018-04-14	M
228	Cascada_198	19	199	17	Tranquila	EnObservacion	2021-07-11	F
229	Lanza_199	20	200	63	Naive	Sano	2013-09-18	N
230	Hoja_200	1	201	16	Naive	Herido	2022-05-14	N
231	Volcán_201	2	202	26	Seria	Sano	2016-05-24	F
232	Alba_202	3	203	19	Firme	Recuperado	2012-01-22	F
233	Viento_203	4	204	44	Naive	EnObservacion	2022-12-04	N
234	Brillo_204	5	205	71	Valiente	Sano	2021-04-24	N
235	Diente_205	6	206	68	Valiente	EnTratamiento	2021-08-27	N
236	Tierra_206	7	207	23	Valiente	Sano	2014-02-25	F
237	Brillo_207	8	208	16	Seria	Herido	2018-08-01	M
238	Cristal_208	9	209	35	Tranquila	EnTratamiento	2015-07-09	F
239	Tierra_209	10	210	85	Bold	Herido	2022-11-27	N
240	Veneno_210	11	211	60	Modesta	Herido	2015-01-23	N
241	Niebla_211	12	212	38	Seria	EnObservacion	2010-07-29	M
242	Flor_212	13	213	70	Modesta	Herido	2018-12-02	F
243	Veneno_213	14	214	74	Modesta	EnObservacion	2022-11-17	F
244	Lanza_214	15	215	77	Modesta	EnObservacion	2021-08-21	F
245	Cascada_215	16	216	59	Alegre	EnObservacion	2019-05-17	M
246	Veneno_216	17	217	53	Tranquila	EnObservacion	2012-09-10	M
247	Espina_217	18	218	70	Firme	EnObservacion	2016-05-17	F
248	Niebla_218	19	219	32	Modesta	EnObservacion	2015-10-16	M
249	Roca_219	20	220	16	Firme	EnTratamiento	2021-04-03	N
250	Diente_220	1	221	30	Osada	Recuperado	2021-07-29	F
251	Furia_221	2	222	71	Seria	Recuperado	2016-05-12	M
252	Brillo_222	3	223	15	Seria	EnTratamiento	2021-02-18	M
253	Cristal_223	4	224	78	Osada	EnTratamiento	2021-06-06	M
254	Cristal_224	5	225	44	Tímida	Herido	2017-08-19	F
255	Tierra_225	6	226	53	Modesta	EnObservacion	2012-08-24	F
256	Tormenta_226	7	227	32	Bold	EnTratamiento	2011-05-22	N
257	Brillo_227	8	228	32	Alegre	Herido	2014-12-29	N
258	Cristal_228	9	229	78	Naive	Recuperado	2022-01-18	M
259	Llama_229	10	230	41	Tímida	Sano	2018-07-14	N
260	Diente_230	11	231	87	Tranquila	Herido	2020-07-19	N
261	Niebla_231	12	232	98	Bold	EnObservacion	2016-08-25	M
262	Brillo_232	13	233	91	Valiente	EnObservacion	2010-02-16	F
263	Diente_233	14	234	69	Naive	EnTratamiento	2015-08-19	F
264	Noche_234	15	235	43	Naive	EnObservacion	2020-06-08	M
265	Fuego_235	16	236	54	Seria	Recuperado	2016-04-20	F
266	Roca_236	17	237	96	Tímida	EnObservacion	2014-12-16	N
267	Diente_237	18	238	94	Tímida	EnTratamiento	2016-01-01	F
268	Volcán_238	19	239	27	Osada	Recuperado	2013-12-26	F
269	Volcán_239	20	240	14	Tímida	Recuperado	2013-12-11	N
270	Trueno_240	1	241	22	Osada	Recuperado	2017-07-08	F
271	Furia_241	2	242	7	Firme	Sano	2022-02-20	N
272	Noche_242	3	243	44	Bold	EnObservacion	2022-02-06	M
273	Sombra_243	4	244	56	Naive	Herido	2010-02-19	N
274	Fénix_244	5	245	25	Osada	Recuperado	2014-07-19	M
275	Roca_245	6	246	7	Bold	Sano	2017-12-27	F
276	Alba_246	7	247	55	Modesta	Recuperado	2023-04-14	N
277	Fénix_247	8	248	75	Valiente	Herido	2021-05-19	F
278	Escudo_248	9	249	41	Alegre	Recuperado	2021-06-13	M
279	Alba_249	10	250	72	Osada	Herido	2019-02-16	M
280	Chispa_250	11	251	97	Seria	Sano	2014-06-02	N
281	Escudo_251	12	252	58	Seria	EnObservacion	2012-05-19	F
282	Diente_252	13	253	93	Osada	Herido	2023-04-23	N
283	Lanza_253	14	254	78	Modesta	Herido	2015-06-16	N
284	Roca_254	15	255	22	Osada	Recuperado	2017-01-22	N
285	Lanza_255	16	256	74	Tranquila	Sano	2016-02-06	M
286	Lanza_256	17	257	63	Seria	EnTratamiento	2012-02-06	M
287	Brillo_257	18	258	92	Seria	EnObservacion	2012-10-02	F
288	Lanza_258	19	259	72	Firme	Sano	2010-06-16	F
289	Garra_259	20	260	44	Bold	Herido	2016-04-25	M
290	Lanza_260	1	261	77	Modesta	EnObservacion	2017-06-23	N
291	Diente_261	2	262	68	Firme	Recuperado	2017-08-11	N
292	Hielo_262	3	263	68	Osada	Sano	2022-12-23	M
293	Diente_263	4	264	73	Naive	EnTratamiento	2017-03-21	F
294	Cascada_264	5	265	99	Valiente	Herido	2015-08-05	N
295	Hielo_265	6	266	40	Tranquila	Herido	2010-03-28	F
296	Alba_266	7	267	15	Naive	EnObservacion	2011-08-27	M
297	Tierra_267	8	268	62	Seria	Recuperado	2019-01-29	N
298	Tormenta_268	9	269	34	Seria	EnTratamiento	2014-11-12	F
299	Roca_269	10	270	26	Bold	EnTratamiento	2017-01-26	M
300	Volcán_270	11	271	6	Alegre	Sano	2010-03-03	F
301	Hoja_271	12	272	6	Tímida	Sano	2023-03-06	N
302	Tierra_272	13	273	97	Firme	Sano	2015-03-15	M
303	Tormenta_273	14	274	98	Seria	EnTratamiento	2012-08-23	M
304	Fénix_274	15	275	45	Naive	Herido	2014-01-11	F
305	Hoja_275	16	276	99	Tranquila	EnTratamiento	2012-01-18	M
306	Cascada_276	17	277	9	Tímida	EnTratamiento	2023-03-25	N
307	Flor_277	18	278	23	Bold	Herido	2013-06-28	M
308	Brillo_278	19	279	10	Alegre	EnObservacion	2023-08-03	N
309	Roca_279	20	280	60	Osada	Recuperado	2014-02-27	N
310	Ola_280	1	281	8	Seria	EnObservacion	2013-03-28	N
311	Diente_281	2	282	81	Alegre	Sano	2010-03-01	N
312	Marea_282	3	283	91	Tímida	EnObservacion	2015-03-10	N
313	Rayo_283	4	284	43	Osada	Herido	2022-02-13	M
314	Ola_284	5	285	5	Osada	Herido	2013-01-17	M
315	Llama_285	6	286	44	Osada	Sano	2017-03-14	M
316	Niebla_286	7	287	1	Osada	Sano	2017-02-06	N
317	Tormenta_287	8	288	99	Bold	EnObservacion	2013-12-27	M
318	Viento_288	9	289	37	Firme	Herido	2016-11-12	M
319	Diente_289	10	290	83	Tímida	EnTratamiento	2014-10-29	N
320	Fuego_290	11	291	98	Seria	EnObservacion	2014-12-25	F
321	Niebla_291	12	292	92	Naive	Sano	2011-12-13	F
322	Ola_292	13	293	94	Osada	Sano	2023-08-23	M
323	Cristal_293	14	294	97	Seria	Herido	2021-08-17	M
324	Roca_294	15	295	50	Seria	EnTratamiento	2012-09-10	N
325	Veneno_295	16	296	17	Firme	Recuperado	2016-04-14	N
326	Fuego_296	17	297	67	Alegre	Recuperado	2014-08-01	N
327	Ola_297	18	298	94	Firme	Sano	2023-04-10	F
328	Escudo_298	19	299	91	Valiente	Recuperado	2011-04-22	N
329	Ola_299	20	300	88	Tímida	EnObservacion	2015-11-28	N
330	Rayo_300	1	301	75	Bold	EnObservacion	2018-12-11	M
331	Veneno_301	2	302	85	Osada	Herido	2010-01-06	N
332	Brillo_302	3	303	54	Firme	Herido	2012-05-08	N
333	Brillo_303	4	304	22	Valiente	Recuperado	2013-12-17	M
334	Fuego_304	5	305	95	Osada	Recuperado	2022-03-10	M
335	Hoja_305	6	306	89	Valiente	EnObservacion	2014-04-27	N
336	Fuego_306	7	307	89	Seria	Herido	2023-04-10	N
337	Viento_307	8	308	1	Osada	EnObservacion	2010-05-11	N
338	Lanza_308	9	309	78	Naive	Sano	2022-03-22	F
339	Trueno_309	10	310	34	Valiente	Sano	2013-07-02	F
340	Fénix_310	11	311	51	Tímida	Recuperado	2017-10-24	N
341	Ola_311	12	312	80	Tranquila	Recuperado	2013-08-09	F
342	Sombra_312	13	313	12	Valiente	Herido	2021-01-26	F
343	Noche_313	14	314	67	Bold	EnTratamiento	2013-10-09	F
344	Hoja_314	15	315	54	Bold	Sano	2012-04-20	M
345	Hoja_315	16	316	52	Osada	Herido	2015-07-05	F
346	Tierra_316	17	317	21	Modesta	EnObservacion	2023-07-01	N
347	Furia_317	18	318	24	Naive	Recuperado	2019-06-09	F
348	Flor_318	19	319	13	Firme	Herido	2017-12-07	M
349	Espina_319	20	320	75	Naive	Recuperado	2019-12-09	M
350	Tierra_320	1	321	61	Naive	EnTratamiento	2013-07-14	N
351	Cascada_321	2	322	17	Naive	Sano	2011-11-19	M
352	Llama_322	3	323	3	Seria	Herido	2012-06-11	F
353	Llama_323	4	324	46	Modesta	Recuperado	2012-06-11	N
354	Ola_324	5	325	98	Modesta	Sano	2014-11-04	M
355	Viento_325	6	326	84	Valiente	Recuperado	2011-07-18	N
356	Viento_326	7	327	31	Alegre	EnObservacion	2020-07-24	N
357	Fénix_327	8	328	65	Osada	EnObservacion	2012-12-09	M
358	Llama_328	9	329	84	Tímida	EnObservacion	2015-05-09	F
359	Hielo_329	10	330	16	Valiente	Herido	2016-11-22	M
360	Trueno_330	11	331	51	Naive	EnObservacion	2011-08-06	F
361	Ola_331	12	332	88	Valiente	Recuperado	2013-04-04	M
362	Diente_332	13	333	15	Naive	EnObservacion	2018-12-17	M
363	Alba_333	14	334	52	Tímida	EnObservacion	2017-09-19	F
364	Ola_334	15	335	41	Osada	Sano	2014-11-12	N
365	Roca_335	16	336	31	Osada	Sano	2021-06-12	N
366	Espina_336	17	337	28	Modesta	Herido	2021-08-19	M
367	Tormenta_337	18	338	85	Firme	Herido	2017-03-20	F
368	Roca_338	19	339	4	Firme	EnTratamiento	2010-07-27	N
369	Fénix_339	20	340	91	Firme	Recuperado	2011-10-06	M
370	Garra_340	1	341	79	Modesta	Sano	2014-07-04	F
371	Llama_341	2	342	15	Tímida	EnTratamiento	2020-07-22	F
372	Viento_342	3	343	54	Tímida	Herido	2021-08-06	N
373	Rayo_343	4	344	43	Tímida	EnTratamiento	2022-11-14	N
374	Tormenta_344	5	345	60	Bold	EnObservacion	2015-04-17	M
375	Garra_345	6	346	94	Firme	Sano	2016-02-29	N
376	Llama_346	7	347	20	Valiente	EnTratamiento	2012-12-03	N
377	Noche_347	8	348	57	Naive	Recuperado	2022-07-24	N
378	Sombra_348	9	349	65	Firme	Recuperado	2014-07-26	M
379	Noche_349	10	350	83	Modesta	EnObservacion	2012-08-09	N
380	Veneno_350	11	351	84	Firme	Sano	2014-11-15	M
381	Rayo_351	12	352	5	Tímida	EnTratamiento	2013-05-31	F
382	Espina_352	13	353	67	Naive	Herido	2015-04-13	F
383	Roca_353	14	354	51	Firme	EnObservacion	2020-09-20	N
384	Diente_354	15	355	6	Modesta	Sano	2022-07-04	F
385	Hoja_355	16	356	44	Tranquila	Sano	2019-10-27	N
386	Rayo_356	17	357	73	Valiente	Recuperado	2016-08-06	M
387	Hielo_357	18	358	96	Valiente	EnTratamiento	2015-08-17	F
388	Brillo_358	19	359	30	Bold	Sano	2021-11-07	N
389	Hielo_359	20	360	30	Modesta	EnObservacion	2018-12-11	M
390	Volcán_360	1	361	38	Firme	Recuperado	2018-04-05	N
391	Escudo_361	2	362	49	Bold	Herido	2021-03-28	M
392	Tierra_362	3	363	39	Firme	EnObservacion	2017-04-10	M
393	Tierra_363	4	364	76	Firme	EnObservacion	2014-03-25	N
394	Llama_364	5	365	21	Modesta	EnObservacion	2011-05-27	M
395	Marea_365	6	366	96	Valiente	Sano	2021-04-30	F
396	Tormenta_366	7	367	57	Valiente	EnObservacion	2019-12-17	M
397	Rayo_367	8	368	65	Modesta	EnObservacion	2023-06-21	N
398	Trueno_368	9	369	51	Tímida	Herido	2010-01-31	F
399	Chispa_369	10	370	26	Alegre	EnTratamiento	2020-03-02	M
400	Tormenta_370	11	371	14	Tímida	EnTratamiento	2020-10-14	M
401	Viento_371	12	372	80	Tranquila	EnObservacion	2014-08-10	F
402	Viento_372	13	373	28	Valiente	EnTratamiento	2022-04-10	N
403	Espina_373	14	374	58	Osada	Herido	2015-10-07	F
404	Llama_374	15	375	34	Tranquila	Herido	2012-12-19	N
405	Chispa_375	16	376	23	Tímida	EnTratamiento	2011-03-27	M
406	Ola_376	17	377	21	Valiente	Recuperado	2011-02-26	F
407	Niebla_377	18	378	21	Bold	Sano	2013-10-31	N
408	Ola_378	19	379	83	Naive	EnObservacion	2015-07-12	N
409	Furia_379	20	380	72	Osada	Recuperado	2012-02-13	M
410	Espina_380	1	381	84	Tímida	EnTratamiento	2020-10-04	M
411	Cascada_381	2	382	20	Tímida	Herido	2011-07-02	M
412	Furia_382	3	383	48	Naive	EnTratamiento	2010-11-02	M
413	Llama_383	4	384	54	Valiente	EnTratamiento	2014-07-22	M
414	Llama_384	5	385	1	Tranquila	Herido	2015-09-25	F
415	Fuego_385	6	386	51	Bold	Sano	2014-08-19	M
416	Rayo_386	7	387	81	Seria	EnTratamiento	2023-05-24	F
417	Cristal_387	8	388	44	Valiente	Sano	2012-02-09	F
418	Marea_388	9	389	65	Tranquila	EnTratamiento	2016-05-21	N
419	Viento_389	10	390	4	Firme	Herido	2013-07-23	M
420	Furia_390	11	391	69	Alegre	EnTratamiento	2021-11-11	N
421	Trueno_391	12	392	81	Bold	Herido	2021-07-03	M
422	Flor_392	13	393	39	Modesta	EnTratamiento	2023-03-08	F
423	Alba_393	14	394	82	Naive	Herido	2017-05-07	N
424	Noche_394	15	395	93	Tranquila	Recuperado	2018-02-07	N
425	Diente_395	16	396	21	Bold	EnTratamiento	2010-06-28	M
426	Fuego_396	17	397	1	Tímida	Sano	2018-12-08	F
427	Cristal_397	18	398	79	Bold	Recuperado	2023-04-19	N
428	Alba_398	19	399	31	Modesta	EnTratamiento	2019-08-04	N
429	Furia_399	20	400	68	Bold	Sano	2020-03-05	M
430	Marea_400	1	401	45	Valiente	EnTratamiento	2012-12-22	M
431	Fénix_401	2	402	62	Tímida	Sano	2010-05-25	F
432	Volcán_402	3	403	98	Valiente	Herido	2017-06-20	F
433	Hoja_403	4	404	72	Seria	Herido	2012-05-30	N
434	Cascada_404	5	405	83	Valiente	EnTratamiento	2015-11-29	N
435	Trueno_405	6	406	67	Seria	Recuperado	2021-05-11	M
436	Hoja_406	7	407	15	Osada	EnObservacion	2019-12-04	F
437	Llama_407	8	408	43	Modesta	Sano	2018-08-18	F
438	Diente_408	9	409	86	Bold	Recuperado	2018-10-04	M
439	Alba_409	10	410	84	Valiente	Herido	2015-10-01	F
440	Diente_410	11	411	15	Tímida	Recuperado	2022-04-17	F
441	Cristal_411	12	412	42	Osada	Herido	2018-06-09	M
442	Chispa_412	13	413	79	Valiente	Herido	2014-01-20	M
443	Hielo_413	14	414	33	Bold	Herido	2015-08-06	N
444	Cascada_414	15	415	56	Modesta	Herido	2017-09-01	N
445	Diente_415	16	416	80	Firme	EnTratamiento	2010-05-24	M
446	Hielo_416	17	417	83	Tranquila	EnObservacion	2011-07-03	M
447	Lanza_417	18	418	82	Firme	Herido	2011-01-09	F
448	Tierra_418	19	419	71	Seria	EnObservacion	2016-12-24	M
449	Veneno_419	20	420	47	Valiente	Sano	2020-01-19	F
450	Hielo_420	1	421	47	Valiente	Sano	2017-11-29	N
451	Espina_421	2	422	77	Seria	EnObservacion	2013-09-11	N
452	Fuego_422	3	423	39	Valiente	Recuperado	2012-02-13	F
453	Noche_423	4	424	1	Tímida	EnObservacion	2022-10-20	F
454	Fuego_424	5	425	94	Modesta	EnTratamiento	2014-08-24	M
455	Sombra_425	6	426	51	Alegre	Recuperado	2014-11-18	N
456	Lanza_426	7	427	36	Modesta	EnObservacion	2018-02-13	F
457	Furia_427	8	428	96	Seria	Sano	2013-10-29	M
458	Cascada_428	9	429	71	Seria	EnObservacion	2018-10-12	F
459	Flor_429	10	430	86	Alegre	Recuperado	2021-02-28	M
460	Flor_430	11	431	21	Tranquila	Recuperado	2022-12-15	N
461	Marea_431	12	432	81	Bold	EnTratamiento	2016-01-13	N
462	Volcán_432	13	433	2	Alegre	Sano	2018-07-12	F
463	Cristal_433	14	434	19	Firme	Sano	2017-03-27	M
464	Diente_434	15	435	21	Naive	Recuperado	2011-12-14	M
465	Tierra_435	16	436	96	Alegre	EnObservacion	2022-07-15	F
466	Alba_436	17	437	56	Valiente	Recuperado	2016-10-05	F
467	Escudo_437	18	438	71	Alegre	EnTratamiento	2011-05-22	F
468	Flor_438	19	439	75	Seria	Herido	2023-03-15	F
469	Escudo_439	20	440	13	Alegre	Recuperado	2017-02-10	F
470	Rayo_440	1	441	15	Seria	EnTratamiento	2019-11-15	N
471	Roca_441	2	442	24	Tímida	Sano	2013-08-20	N
472	Trueno_442	3	443	57	Tímida	Sano	2018-09-28	F
473	Noche_443	4	444	36	Tímida	Herido	2016-07-06	M
474	Roca_444	5	445	18	Firme	Recuperado	2017-06-18	M
475	Escudo_445	6	446	40	Seria	Recuperado	2012-06-02	M
476	Ola_446	7	447	5	Seria	EnTratamiento	2016-09-14	F
477	Sombra_447	8	448	40	Modesta	EnObservacion	2018-01-20	M
478	Escudo_448	9	449	46	Seria	EnObservacion	2014-07-08	M
479	Lanza_449	10	450	72	Osada	Herido	2023-04-11	F
480	Tierra_450	11	451	3	Osada	Herido	2017-08-06	F
481	Cristal_451	12	452	18	Naive	Recuperado	2019-11-02	N
482	Garra_452	13	453	86	Tímida	Sano	2022-10-16	F
483	Fuego_453	14	454	10	Naive	EnObservacion	2019-09-11	M
484	Lanza_454	15	455	19	Tímida	EnObservacion	2014-09-13	F
485	Chispa_455	16	456	20	Tranquila	Recuperado	2010-10-18	N
486	Viento_456	17	457	96	Bold	Recuperado	2018-03-13	N
487	Noche_457	18	458	95	Tímida	Sano	2020-03-17	M
488	Viento_458	19	459	70	Modesta	Recuperado	2019-04-01	M
489	Cristal_459	20	460	61	Alegre	EnTratamiento	2012-04-30	N
490	Escudo_460	1	461	38	Tranquila	EnTratamiento	2023-03-10	M
491	Cristal_461	2	462	84	Bold	Sano	2018-03-13	M
492	Veneno_462	3	463	38	Tímida	Sano	2016-04-23	N
493	Chispa_463	4	464	80	Tímida	EnTratamiento	2022-08-18	M
494	Trueno_464	5	465	15	Seria	Sano	2014-04-16	M
495	Alba_465	6	466	3	Osada	EnObservacion	2013-10-15	F
496	Llama_466	7	467	44	Alegre	EnTratamiento	2022-06-25	F
497	Lanza_467	8	468	56	Modesta	EnObservacion	2012-10-27	M
498	Lanza_468	9	469	43	Valiente	Herido	2019-12-12	M
499	Hielo_469	10	470	37	Osada	Herido	2023-05-08	F
500	Viento_470	11	471	94	Modesta	EnObservacion	2012-08-09	M
501	Trueno_471	12	472	46	Firme	EnTratamiento	2018-11-06	M
502	Escudo_472	13	473	81	Naive	EnObservacion	2011-07-31	N
503	Fuego_473	14	474	8	Modesta	EnObservacion	2011-03-11	M
504	Roca_474	15	475	90	Tímida	Sano	2017-09-17	N
505	Cascada_475	16	476	95	Alegre	Herido	2014-08-12	N
506	Escudo_476	17	477	3	Osada	Recuperado	2015-01-21	F
507	Brillo_477	18	478	10	Seria	EnObservacion	2016-04-19	M
508	Roca_478	19	479	92	Naive	Sano	2011-06-10	N
509	Sombra_479	20	480	81	Modesta	Sano	2021-06-13	F
510	Cristal_480	1	481	43	Tranquila	Herido	2012-03-18	F
511	Brillo_481	2	482	94	Valiente	Herido	2016-11-24	F
512	Cristal_482	3	483	57	Alegre	EnObservacion	2014-12-27	M
513	Roca_483	4	484	97	Tranquila	EnObservacion	2021-04-21	F
514	Furia_484	5	485	95	Bold	Sano	2021-09-01	N
515	Tierra_485	6	486	69	Seria	Herido	2016-08-18	F
516	Volcán_486	7	487	72	Modesta	Sano	2019-07-07	F
517	Furia_487	8	488	77	Osada	EnTratamiento	2022-10-04	M
518	Llama_488	9	489	84	Bold	EnTratamiento	2011-04-22	F
519	Flor_489	10	490	71	Naive	Recuperado	2017-08-23	N
520	Rayo_490	11	491	57	Bold	EnObservacion	2016-10-28	M
521	Noche_491	12	492	66	Firme	Sano	2018-12-04	M
522	Noche_492	13	493	52	Osada	Sano	2021-01-27	N
523	Veneno_493	14	494	40	Seria	EnTratamiento	2019-04-21	F
524	Marea_494	15	495	98	Naive	EnObservacion	2014-07-10	N
525	Llama_495	16	496	54	Tímida	Herido	2014-11-27	F
526	Alba_496	17	497	75	Valiente	Recuperado	2014-07-12	F
527	Volcán_497	18	498	40	Tímida	Herido	2019-10-09	N
528	Marea_498	19	499	30	Valiente	Recuperado	2013-06-11	N
529	Marea_499	20	500	42	Naive	EnTratamiento	2023-08-28	N
530	Fénix_500	1	501	46	Osada	Herido	2012-09-07	N
531	Espina_501	2	502	43	Modesta	Herido	2021-02-01	F
532	Chispa_502	3	503	16	Valiente	Herido	2010-06-01	N
533	Volcán_503	4	504	62	Tímida	EnTratamiento	2015-02-09	N
534	Ola_504	5	505	27	Valiente	Sano	2016-02-07	F
535	Volcán_505	6	506	8	Tranquila	Herido	2015-11-23	F
536	Viento_506	7	507	23	Naive	EnTratamiento	2019-11-02	M
537	Viento_507	8	508	49	Tímida	Sano	2012-02-06	N
538	Niebla_508	9	509	93	Tranquila	Recuperado	2016-02-15	N
539	Brillo_509	10	510	27	Alegre	Herido	2021-09-17	N
540	Niebla_510	11	511	36	Alegre	Recuperado	2020-10-27	F
541	Chispa_511	12	512	36	Osada	Recuperado	2018-08-30	N
542	Marea_512	13	513	60	Modesta	EnObservacion	2019-05-12	M
543	Volcán_513	14	514	95	Firme	Herido	2014-05-20	N
544	Tormenta_514	15	515	42	Valiente	Sano	2014-04-09	N
545	Llama_515	16	516	53	Modesta	EnTratamiento	2012-04-10	F
546	Chispa_516	17	517	32	Tranquila	Sano	2011-11-25	M
547	Lanza_517	18	518	68	Naive	Herido	2016-04-07	M
548	Flor_518	19	519	13	Osada	Herido	2010-07-03	M
549	Chispa_519	20	520	3	Seria	Sano	2017-10-09	F
550	Alba_520	1	521	12	Tranquila	Herido	2019-09-07	M
551	Alba_521	2	522	16	Modesta	EnObservacion	2022-02-23	N
552	Furia_522	3	523	34	Tímida	Herido	2010-11-23	N
553	Fuego_523	4	524	39	Bold	EnTratamiento	2016-04-15	F
554	Alba_524	5	525	8	Seria	EnObservacion	2010-12-07	M
555	Trueno_525	6	526	82	Naive	EnObservacion	2020-11-06	N
556	Escudo_526	7	527	40	Firme	Herido	2019-05-17	F
557	Furia_527	8	528	76	Naive	Recuperado	2011-03-14	N
558	Llama_528	9	529	38	Osada	Recuperado	2016-10-21	M
559	Niebla_529	10	530	10	Tímida	Sano	2018-02-20	N
560	Ola_530	11	531	37	Modesta	Recuperado	2010-08-27	F
561	Chispa_531	12	532	33	Firme	Herido	2023-07-29	N
562	Niebla_532	13	533	77	Bold	Herido	2017-07-29	M
563	Roca_533	14	534	32	Alegre	Sano	2016-08-02	N
564	Noche_534	15	535	46	Naive	EnObservacion	2016-07-22	F
565	Garra_535	16	536	25	Modesta	Sano	2015-09-05	F
566	Chispa_536	17	537	24	Modesta	EnObservacion	2018-03-06	F
567	Cristal_537	18	538	98	Valiente	Herido	2018-01-01	F
568	Noche_538	19	539	98	Alegre	EnTratamiento	2013-08-16	M
569	Espina_539	20	540	30	Tranquila	Recuperado	2023-07-28	F
570	Espina_540	1	541	97	Modesta	EnObservacion	2022-02-18	M
571	Brillo_541	2	542	36	Alegre	Herido	2011-08-06	M
572	Sombra_542	3	543	81	Tranquila	Sano	2017-07-03	N
573	Hoja_543	4	544	41	Tímida	Sano	2020-02-05	N
574	Llama_544	5	545	41	Alegre	Herido	2016-01-10	M
575	Garra_545	6	546	98	Firme	Herido	2013-12-12	M
576	Alba_546	7	547	72	Alegre	EnTratamiento	2023-06-08	N
577	Garra_547	8	548	7	Alegre	EnTratamiento	2015-09-15	F
578	Hielo_548	9	549	77	Osada	Sano	2016-06-08	F
579	Cristal_549	10	550	11	Tímida	Herido	2016-12-21	F
580	Escudo_550	11	551	10	Naive	EnTratamiento	2012-09-02	N
581	Fénix_551	12	552	88	Naive	Sano	2015-03-10	N
582	Rayo_552	13	553	57	Tranquila	Herido	2016-08-01	F
583	Espina_553	14	554	6	Tímida	Herido	2023-03-24	M
584	Noche_554	15	555	9	Tímida	Herido	2012-02-18	N
585	Chispa_555	16	556	13	Naive	EnTratamiento	2010-07-19	N
586	Tormenta_556	17	557	50	Tímida	EnTratamiento	2015-10-12	F
587	Chispa_557	18	558	79	Bold	EnTratamiento	2019-12-16	F
588	Escudo_558	19	559	99	Osada	Herido	2011-02-27	M
589	Fénix_559	20	560	98	Seria	EnTratamiento	2017-04-30	F
590	Chispa_560	1	561	87	Firme	EnTratamiento	2013-05-12	N
591	Sombra_561	2	562	98	Modesta	Herido	2023-02-14	F
592	Llama_562	3	563	40	Tímida	Recuperado	2014-03-26	F
593	Niebla_563	4	564	95	Bold	Sano	2019-03-18	N
594	Tierra_564	5	565	18	Seria	EnTratamiento	2018-10-05	N
595	Tierra_565	6	566	28	Bold	Recuperado	2016-06-09	M
596	Cristal_566	7	567	66	Bold	Recuperado	2010-04-18	M
597	Lanza_567	8	568	67	Tímida	Herido	2015-12-03	M
598	Garra_568	9	569	39	Naive	Recuperado	2012-06-18	N
599	Sombra_569	10	570	45	Tímida	EnTratamiento	2021-06-08	N
600	Fénix_570	11	571	28	Valiente	EnTratamiento	2012-08-26	N
601	Volcán_571	12	572	55	Tímida	EnTratamiento	2019-03-27	N
602	Cascada_572	13	573	92	Alegre	Herido	2015-02-13	F
603	Escudo_573	14	574	79	Modesta	Recuperado	2020-12-14	M
604	Diente_574	15	575	47	Valiente	Recuperado	2020-11-15	F
605	Cascada_575	16	576	73	Firme	Herido	2023-08-25	N
606	Escudo_576	17	577	58	Seria	Recuperado	2013-12-19	M
607	Noche_577	18	578	87	Osada	EnObservacion	2010-11-20	N
608	Ola_578	19	579	10	Naive	Sano	2010-12-10	N
609	Marea_579	20	580	88	Tranquila	Sano	2017-01-07	F
610	Cascada_580	1	581	46	Seria	Recuperado	2023-02-09	M
611	Volcán_581	2	582	27	Alegre	Herido	2019-04-16	N
612	Escudo_582	3	583	94	Tímida	EnTratamiento	2019-08-23	M
613	Lanza_583	4	584	31	Tranquila	Herido	2017-04-22	N
614	Niebla_584	5	585	59	Valiente	EnTratamiento	2010-09-17	N
615	Flor_585	6	586	46	Tímida	EnObservacion	2015-08-16	N
616	Hoja_586	7	587	12	Osada	EnTratamiento	2012-09-14	F
617	Hielo_587	8	588	76	Alegre	EnTratamiento	2020-11-23	M
618	Cascada_588	9	589	27	Tímida	EnTratamiento	2023-01-22	N
619	Hielo_589	10	590	91	Valiente	EnObservacion	2011-03-04	F
620	Escudo_590	11	591	7	Valiente	Sano	2019-02-12	N
621	Noche_591	12	592	81	Tranquila	EnTratamiento	2014-12-21	M
622	Rayo_592	13	593	45	Modesta	EnTratamiento	2016-06-01	M
623	Sombra_593	14	594	83	Naive	Herido	2022-12-24	M
624	Fuego_594	15	595	18	Modesta	Herido	2015-05-12	F
625	Espina_595	16	596	19	Firme	Herido	2011-04-07	F
626	Veneno_596	17	597	68	Firme	Herido	2014-09-20	N
627	Marea_597	18	598	21	Tímida	Herido	2019-06-09	F
628	Tormenta_598	19	599	30	Bold	Recuperado	2015-11-22	N
629	Niebla_599	20	600	5	Alegre	Recuperado	2022-06-13	M
630	Niebla_600	1	601	17	Valiente	Recuperado	2013-05-03	N
631	Tierra_601	2	602	27	Osada	EnTratamiento	2021-02-15	F
632	Viento_602	3	603	83	Bold	Herido	2012-10-29	N
633	Chispa_603	4	604	40	Modesta	Herido	2012-10-22	F
634	Cristal_604	5	605	42	Modesta	EnObservacion	2012-12-09	M
635	Alba_605	6	606	70	Seria	EnObservacion	2016-06-24	M
636	Lanza_606	7	607	49	Tranquila	Herido	2015-09-05	N
637	Llama_607	8	608	33	Seria	Recuperado	2015-09-21	F
638	Cristal_608	9	609	50	Osada	EnObservacion	2022-09-03	M
639	Noche_609	10	610	98	Osada	Sano	2016-04-07	N
640	Ola_610	11	611	3	Firme	EnTratamiento	2017-02-27	N
641	Sombra_611	12	612	60	Modesta	Sano	2019-08-15	F
642	Furia_612	13	613	6	Tímida	Recuperado	2012-02-23	N
643	Sombra_613	14	614	26	Bold	Herido	2021-07-06	F
644	Fuego_614	15	615	2	Firme	Herido	2018-04-12	M
645	Hielo_615	16	616	39	Seria	Herido	2018-05-23	M
646	Rayo_616	17	617	22	Modesta	EnTratamiento	2012-04-16	N
647	Llama_617	18	618	19	Tímida	Herido	2010-01-24	N
648	Sombra_618	19	619	9	Naive	EnObservacion	2019-09-02	F
649	Tierra_619	20	620	36	Naive	Herido	2018-10-09	F
650	Hoja_620	1	621	5	Modesta	EnObservacion	2012-09-21	M
651	Hoja_621	2	622	58	Bold	EnTratamiento	2023-01-30	F
652	Trueno_622	3	623	88	Firme	Sano	2021-12-13	M
653	Garra_623	4	624	83	Firme	Herido	2016-05-22	F
654	Volcán_624	5	625	93	Osada	EnObservacion	2022-07-31	N
655	Espina_625	6	626	43	Alegre	EnObservacion	2014-09-04	M
656	Volcán_626	7	627	38	Tímida	EnObservacion	2023-03-30	M
657	Tormenta_627	8	628	55	Bold	Recuperado	2017-09-26	M
658	Brillo_628	9	629	26	Valiente	Sano	2016-10-20	F
659	Fénix_629	10	630	65	Tímida	Herido	2020-08-05	N
660	Tormenta_630	11	631	17	Tranquila	EnObservacion	2018-09-29	F
661	Llama_631	12	632	45	Tímida	Herido	2022-02-07	N
662	Veneno_632	13	633	43	Alegre	Herido	2013-02-23	M
663	Flor_633	14	634	2	Firme	Sano	2022-06-17	M
664	Escudo_634	15	635	54	Naive	Recuperado	2014-09-13	N
665	Furia_635	16	636	47	Firme	Herido	2022-07-11	M
666	Tierra_636	17	637	40	Osada	Herido	2011-05-23	N
667	Rayo_637	18	638	93	Tranquila	Herido	2017-11-29	F
668	Diente_638	19	639	52	Osada	Herido	2021-06-22	N
669	Espina_639	20	640	1	Osada	EnObservacion	2021-01-13	M
670	Cascada_640	1	641	15	Osada	EnObservacion	2021-10-09	F
671	Noche_641	2	642	77	Tranquila	EnTratamiento	2011-10-30	F
672	Noche_642	3	643	78	Osada	EnObservacion	2021-11-26	N
673	Furia_643	4	644	82	Firme	EnTratamiento	2018-02-08	M
674	Tierra_644	5	645	19	Naive	Recuperado	2022-05-17	M
675	Fénix_645	6	646	78	Osada	EnObservacion	2018-11-19	M
676	Llama_646	7	647	92	Valiente	EnTratamiento	2010-07-25	F
677	Brillo_647	8	648	55	Seria	EnObservacion	2020-07-04	F
678	Chispa_648	9	649	61	Valiente	Herido	2014-12-31	F
679	Llama_649	10	650	56	Valiente	Sano	2015-10-03	M
680	Viento_650	11	651	10	Tímida	EnObservacion	2023-07-31	F
681	Tormenta_651	12	652	12	Osada	EnObservacion	2021-06-10	N
682	Roca_652	13	653	26	Valiente	Sano	2017-11-26	N
683	Tormenta_653	14	654	55	Seria	Herido	2015-05-28	M
684	Sombra_654	15	655	68	Osada	Recuperado	2016-07-10	M
685	Tormenta_655	16	656	63	Modesta	EnTratamiento	2016-07-12	F
686	Trueno_656	17	657	4	Osada	Recuperado	2014-09-06	F
687	Diente_657	18	658	89	Seria	EnTratamiento	2015-05-18	N
688	Garra_658	19	659	31	Firme	EnTratamiento	2016-09-25	N
689	Diente_659	20	660	70	Osada	Herido	2013-04-16	F
690	Ola_660	1	661	24	Tímida	EnTratamiento	2015-03-13	M
691	Roca_661	2	662	58	Firme	Recuperado	2020-05-12	N
692	Sombra_662	3	663	50	Naive	EnObservacion	2016-03-17	N
693	Niebla_663	4	664	22	Seria	Recuperado	2015-12-26	M
694	Alba_664	5	665	63	Bold	Herido	2016-11-18	N
695	Tierra_665	6	666	86	Osada	EnObservacion	2012-07-10	N
696	Chispa_666	7	667	36	Tranquila	EnObservacion	2020-07-12	F
697	Furia_667	8	668	67	Naive	Sano	2010-01-20	M
698	Cristal_668	9	669	84	Firme	Recuperado	2013-04-02	F
699	Diente_669	10	670	19	Modesta	Herido	2018-09-21	M
700	Cascada_670	11	671	53	Bold	Recuperado	2021-04-17	N
701	Niebla_671	12	672	80	Firme	EnTratamiento	2021-02-22	M
702	Lanza_672	13	673	14	Seria	EnObservacion	2013-11-04	F
703	Flor_673	14	674	79	Seria	Recuperado	2018-11-23	F
704	Fuego_674	15	675	47	Naive	EnObservacion	2017-07-05	F
705	Noche_675	16	676	15	Seria	Herido	2013-07-27	N
706	Viento_676	17	677	68	Modesta	EnTratamiento	2016-05-03	N
707	Niebla_677	18	678	51	Tímida	EnObservacion	2011-12-13	F
708	Fénix_678	19	679	71	Tranquila	Herido	2019-05-10	F
709	Espina_679	20	680	31	Osada	EnTratamiento	2019-08-29	M
710	Espina_680	1	681	9	Bold	Sano	2020-11-06	F
711	Fuego_681	2	682	19	Bold	EnObservacion	2022-03-20	N
712	Roca_682	3	683	97	Tranquila	Sano	2012-05-30	F
713	Chispa_683	4	684	95	Bold	Herido	2020-06-13	F
714	Tormenta_684	5	685	81	Firme	EnObservacion	2011-09-28	N
715	Hoja_685	6	686	89	Firme	EnTratamiento	2019-06-21	M
716	Sombra_686	7	687	17	Naive	EnObservacion	2011-09-06	N
717	Cascada_687	8	688	19	Firme	Recuperado	2012-09-22	F
718	Viento_688	9	689	11	Alegre	Sano	2020-03-26	N
719	Viento_689	10	690	34	Tímida	Recuperado	2014-08-27	N
720	Trueno_690	11	691	67	Valiente	Recuperado	2013-09-24	N
721	Lanza_691	12	692	16	Naive	EnTratamiento	2019-05-02	N
722	Furia_692	13	693	80	Tranquila	EnObservacion	2011-02-02	F
723	Escudo_693	14	694	87	Modesta	Herido	2017-11-15	M
724	Sombra_694	15	695	89	Bold	EnObservacion	2020-03-25	N
725	Llama_695	16	696	58	Naive	EnTratamiento	2016-12-25	M
726	Brillo_696	17	697	13	Firme	EnObservacion	2023-06-26	M
727	Rayo_697	18	698	44	Alegre	EnObservacion	2023-03-06	N
728	Fuego_698	19	699	88	Firme	EnTratamiento	2014-02-16	N
729	Alba_699	20	700	52	Naive	EnObservacion	2011-08-25	M
730	Noche_700	1	701	30	Modesta	EnTratamiento	2017-05-19	M
731	Viento_701	2	702	40	Naive	Recuperado	2014-04-17	N
732	Viento_702	3	703	33	Tranquila	EnTratamiento	2014-11-18	M
733	Chispa_703	4	704	13	Naive	EnObservacion	2020-03-27	F
734	Marea_704	5	705	64	Firme	Sano	2020-12-31	F
735	Tierra_705	6	706	49	Tímida	EnObservacion	2022-01-30	N
736	Viento_706	7	707	89	Tímida	EnTratamiento	2014-09-16	M
737	Veneno_707	8	708	35	Osada	EnTratamiento	2018-11-06	F
738	Veneno_708	9	709	62	Tranquila	Recuperado	2023-08-30	F
739	Escudo_709	10	710	17	Valiente	EnObservacion	2023-07-07	F
740	Espina_710	11	711	74	Tímida	EnTratamiento	2017-08-29	N
741	Fénix_711	12	712	94	Bold	Recuperado	2011-11-12	M
742	Tierra_712	13	713	62	Modesta	EnObservacion	2016-04-07	N
743	Garra_713	14	714	4	Modesta	EnTratamiento	2011-04-29	N
744	Roca_714	15	715	70	Modesta	EnObservacion	2010-02-20	M
745	Viento_715	16	716	36	Osada	Sano	2017-02-19	F
746	Volcán_716	17	717	11	Osada	Recuperado	2014-04-07	N
747	Fuego_717	18	718	94	Tranquila	Sano	2022-05-24	F
748	Cristal_718	19	719	52	Osada	EnObservacion	2014-06-24	M
749	Cristal_719	20	720	27	Modesta	Sano	2011-11-19	F
750	Niebla_720	1	721	20	Osada	Sano	2019-01-23	M
751	Marea_721	2	722	48	Seria	Sano	2020-09-08	N
752	Veneno_722	3	723	20	Tranquila	Sano	2011-01-19	N
753	Marea_723	4	724	48	Tranquila	Sano	2022-09-04	F
754	Niebla_724	5	725	12	Firme	Herido	2016-01-08	M
755	Niebla_725	6	726	92	Tímida	Recuperado	2022-01-30	N
756	Hielo_726	7	727	91	Seria	Recuperado	2010-12-17	M
757	Garra_727	8	728	14	Bold	EnObservacion	2011-12-12	N
758	Noche_728	9	729	99	Naive	Recuperado	2020-06-16	N
759	Diente_729	10	730	11	Osada	Recuperado	2010-03-11	F
760	Ola_730	11	731	86	Tranquila	Herido	2022-02-20	M
761	Tormenta_731	12	732	59	Tranquila	Herido	2014-05-25	N
762	Tormenta_732	13	733	16	Valiente	Sano	2011-01-14	F
763	Hoja_733	14	734	31	Alegre	EnTratamiento	2013-01-25	F
764	Brillo_734	15	735	37	Firme	EnTratamiento	2010-05-10	M
765	Flor_735	16	736	60	Naive	Recuperado	2014-12-17	M
766	Flor_736	17	737	79	Alegre	EnObservacion	2022-11-03	N
767	Veneno_737	18	738	61	Firme	Sano	2014-06-05	N
768	Noche_738	19	739	54	Tranquila	Recuperado	2016-11-30	F
769	Veneno_739	20	740	28	Tímida	Herido	2012-01-12	F
770	Marea_740	1	741	82	Osada	Sano	2018-04-02	M
771	Garra_741	2	742	74	Valiente	Recuperado	2021-07-29	F
772	Lanza_742	3	743	83	Alegre	Herido	2019-10-26	M
773	Brillo_743	4	744	18	Tímida	Recuperado	2012-03-09	N
774	Flor_744	5	745	77	Naive	Sano	2017-06-05	M
775	Lanza_745	6	746	93	Naive	Sano	2014-09-07	N
776	Viento_746	7	747	47	Valiente	EnObservacion	2013-09-07	M
777	Ola_747	8	748	6	Osada	EnTratamiento	2020-12-20	N
778	Lanza_748	9	749	85	Bold	Recuperado	2016-06-16	F
779	Tormenta_749	10	750	26	Tranquila	Sano	2012-08-07	F
780	Marea_750	11	751	40	Valiente	Herido	2011-08-27	N
781	Volcán_751	12	752	85	Firme	Recuperado	2011-05-26	N
782	Fuego_752	13	753	84	Modesta	Recuperado	2013-06-22	M
783	Viento_753	14	754	29	Osada	Sano	2020-07-12	F
784	Viento_754	15	755	97	Osada	Sano	2010-12-23	F
785	Trueno_755	16	756	68	Tranquila	Herido	2011-03-06	F
786	Lanza_756	17	757	61	Seria	EnTratamiento	2015-06-26	N
787	Chispa_757	18	758	71	Firme	Recuperado	2015-12-15	N
788	Tormenta_758	19	759	71	Naive	EnObservacion	2010-10-04	N
789	Fuego_759	20	760	96	Bold	EnTratamiento	2012-09-09	M
790	Cristal_760	1	761	74	Alegre	Herido	2012-10-15	M
791	Noche_761	2	762	43	Modesta	EnTratamiento	2018-11-17	F
792	Niebla_762	3	763	91	Osada	Recuperado	2010-03-31	F
793	Noche_763	4	764	12	Osada	Recuperado	2010-03-22	M
794	Ola_764	5	765	20	Osada	EnTratamiento	2023-08-17	F
795	Cristal_765	6	766	24	Tímida	Herido	2023-02-25	M
796	Hoja_766	7	767	84	Naive	EnObservacion	2014-06-17	M
797	Ola_767	8	768	2	Bold	EnObservacion	2011-01-05	N
798	Tormenta_768	9	769	33	Firme	Recuperado	2019-02-10	N
799	Diente_769	10	770	95	Osada	Herido	2010-09-29	M
800	Cascada_770	11	771	3	Seria	EnTratamiento	2018-11-17	M
801	Fuego_771	12	772	78	Naive	Recuperado	2016-07-17	M
802	Volcán_772	13	773	38	Modesta	EnTratamiento	2016-07-30	F
803	Cascada_773	14	774	98	Tímida	EnObservacion	2022-12-09	F
804	Tierra_774	15	775	55	Alegre	Sano	2021-08-07	N
805	Alba_775	16	776	65	Valiente	Sano	2022-12-26	M
806	Furia_776	17	777	90	Firme	Herido	2021-01-20	M
807	Noche_777	18	778	68	Seria	EnObservacion	2010-09-12	M
808	Chispa_778	19	779	90	Modesta	Sano	2012-07-14	F
809	Garra_779	20	780	2	Osada	Sano	2014-05-12	N
810	Garra_780	1	781	11	Naive	EnTratamiento	2013-04-22	N
811	Veneno_781	2	782	13	Valiente	EnObservacion	2017-08-11	M
812	Ola_782	3	783	99	Bold	EnTratamiento	2017-12-05	F
813	Viento_783	4	784	30	Alegre	Sano	2010-05-26	N
814	Niebla_784	5	785	67	Alegre	Herido	2012-02-18	M
815	Tormenta_785	6	786	48	Firme	Sano	2011-07-23	F
816	Roca_786	7	787	65	Alegre	EnTratamiento	2014-11-05	F
817	Escudo_787	8	788	18	Alegre	Sano	2012-07-30	M
818	Viento_788	9	789	54	Seria	Herido	2019-12-09	N
819	Brillo_789	10	790	7	Alegre	EnTratamiento	2014-02-09	F
820	Rayo_790	11	791	76	Naive	Recuperado	2015-11-15	F
821	Flor_791	12	792	66	Bold	EnObservacion	2023-05-02	N
822	Alba_792	13	793	51	Tímida	Herido	2015-01-07	M
823	Niebla_793	14	794	94	Valiente	EnObservacion	2010-02-23	M
824	Cascada_794	15	795	33	Tímida	Sano	2014-10-05	M
825	Llama_795	16	796	15	Tranquila	Sano	2018-06-08	M
826	Tormenta_796	17	797	69	Firme	Herido	2019-11-09	N
827	Volcán_797	18	798	46	Modesta	Recuperado	2017-03-26	F
828	Tormenta_798	19	799	24	Tímida	EnTratamiento	2015-05-24	F
829	Sombra_799	20	800	10	Tímida	EnObservacion	2020-03-23	F
830	Hielo_800	1	801	58	Modesta	Sano	2010-03-11	N
831	Sombra_801	2	802	28	Naive	Recuperado	2012-08-29	N
832	Trueno_802	3	803	93	Firme	EnObservacion	2017-09-25	M
833	Hielo_803	4	804	22	Alegre	Sano	2021-12-13	F
834	Alba_804	5	805	30	Naive	EnObservacion	2013-01-17	F
835	Cascada_805	6	806	88	Valiente	EnObservacion	2011-06-22	N
836	Espina_806	7	807	70	Firme	Recuperado	2015-08-26	F
837	Volcán_807	8	808	88	Osada	Herido	2022-10-08	F
838	Ola_808	9	809	92	Valiente	Herido	2023-04-10	N
839	Cascada_809	10	810	56	Bold	Herido	2012-01-24	N
840	Chispa_810	11	811	54	Tranquila	EnTratamiento	2018-12-25	F
841	Roca_811	12	812	33	Tranquila	Herido	2015-02-20	F
842	Cristal_812	13	813	57	Bold	Recuperado	2022-10-02	M
843	Alba_813	14	814	47	Osada	Recuperado	2010-05-21	F
844	Cristal_814	15	815	69	Firme	EnObservacion	2022-03-29	M
845	Marea_815	16	816	38	Valiente	Herido	2012-09-09	M
846	Marea_816	17	817	26	Tímida	EnTratamiento	2017-05-18	M
847	Volcán_817	18	818	22	Tranquila	Sano	2011-09-24	N
848	Hielo_818	19	819	63	Valiente	Recuperado	2022-01-14	F
849	Diente_819	20	820	73	Naive	EnTratamiento	2013-11-30	N
850	Viento_820	1	821	98	Bold	Sano	2022-06-30	F
851	Rayo_821	2	822	14	Modesta	Recuperado	2011-11-24	M
852	Roca_822	3	823	89	Naive	Herido	2013-02-15	N
853	Tormenta_823	4	824	47	Modesta	Recuperado	2014-10-06	N
854	Lanza_824	5	825	6	Alegre	Sano	2014-12-11	F
855	Sombra_825	6	826	15	Naive	EnObservacion	2015-05-16	F
856	Viento_826	7	827	75	Seria	Herido	2014-06-24	F
857	Noche_827	8	828	56	Seria	Sano	2012-03-29	N
858	Lanza_828	9	829	59	Tímida	EnObservacion	2014-01-09	N
859	Hoja_829	10	830	85	Valiente	EnTratamiento	2016-08-19	F
860	Cristal_830	11	831	28	Seria	EnObservacion	2017-03-24	N
861	Rayo_831	12	832	33	Osada	EnTratamiento	2022-07-18	N
862	Sombra_832	13	833	9	Alegre	Recuperado	2016-02-12	F
863	Cascada_833	14	834	59	Naive	EnObservacion	2019-05-02	F
864	Cristal_834	15	835	30	Valiente	Sano	2010-02-04	F
865	Fénix_835	16	836	80	Tímida	Recuperado	2013-07-08	N
866	Espina_836	17	837	36	Alegre	Recuperado	2022-12-10	F
867	Fuego_837	18	838	56	Naive	Herido	2019-01-17	F
868	Espina_838	19	839	65	Firme	Herido	2017-07-01	N
869	Fuego_839	20	840	94	Naive	Recuperado	2017-06-15	M
870	Veneno_840	1	841	47	Naive	EnObservacion	2016-02-20	M
871	Cristal_841	2	842	6	Tímida	Herido	2017-02-25	N
872	Trueno_842	3	843	99	Tranquila	Sano	2022-12-10	F
873	Tormenta_843	4	844	88	Bold	EnObservacion	2020-12-03	F
874	Fénix_844	5	845	30	Tímida	Herido	2020-12-20	M
875	Espina_845	6	846	35	Tranquila	Herido	2021-10-06	N
876	Ola_846	7	847	92	Alegre	EnObservacion	2016-12-02	M
877	Llama_847	8	848	1	Alegre	EnObservacion	2022-02-09	M
878	Veneno_848	9	849	79	Firme	EnTratamiento	2011-04-06	F
879	Niebla_849	10	850	89	Alegre	Sano	2019-09-07	F
880	Brillo_850	11	851	93	Modesta	EnObservacion	2020-07-29	F
881	Diente_851	12	852	79	Tranquila	EnTratamiento	2020-02-01	F
882	Tierra_852	13	853	46	Alegre	Herido	2022-11-02	N
883	Cristal_853	14	854	81	Modesta	EnObservacion	2016-06-01	N
884	Volcán_854	15	855	69	Modesta	EnObservacion	2019-11-13	M
885	Llama_855	16	856	47	Modesta	EnTratamiento	2017-08-27	N
886	Chispa_856	17	857	61	Naive	EnTratamiento	2016-09-01	F
887	Trueno_857	18	858	5	Alegre	Recuperado	2018-06-24	M
888	Roca_858	19	859	27	Bold	Recuperado	2011-01-29	F
889	Viento_859	20	860	22	Tímida	Recuperado	2010-12-01	M
890	Niebla_860	1	861	14	Valiente	EnObservacion	2011-08-25	N
891	Lanza_861	2	862	67	Tranquila	EnObservacion	2019-11-01	F
892	Volcán_862	3	863	79	Valiente	EnTratamiento	2014-04-28	N
893	Tierra_863	4	864	6	Firme	Herido	2013-02-18	M
894	Chispa_864	5	865	39	Naive	Recuperado	2013-02-28	M
895	Cascada_865	6	866	39	Bold	EnTratamiento	2012-10-10	M
896	Llama_866	7	867	83	Bold	Recuperado	2015-01-06	F
897	Viento_867	8	868	33	Osada	Herido	2021-11-14	N
898	Hielo_868	9	869	11	Firme	Sano	2016-10-05	M
899	Diente_869	10	870	72	Tímida	EnObservacion	2022-03-01	N
900	Fénix_870	11	871	57	Osada	Recuperado	2012-10-10	N
901	Volcán_871	12	872	54	Naive	Sano	2022-07-24	N
902	Alba_872	13	873	74	Bold	EnObservacion	2011-11-02	M
903	Diente_873	14	874	58	Alegre	Recuperado	2010-11-19	N
904	Diente_874	15	875	91	Firme	EnObservacion	2019-10-11	N
905	Flor_875	16	876	3	Tímida	Herido	2013-06-06	N
906	Cristal_876	17	877	24	Naive	EnObservacion	2021-03-22	F
907	Tormenta_877	18	878	18	Seria	Herido	2012-01-23	N
908	Viento_878	19	879	8	Osada	EnObservacion	2016-08-14	F
909	Garra_879	20	880	81	Firme	EnTratamiento	2010-07-11	F
910	Cristal_880	1	881	50	Alegre	Herido	2013-05-30	M
911	Diente_881	2	882	26	Firme	Recuperado	2020-01-27	M
912	Alba_882	3	883	81	Modesta	Recuperado	2021-08-13	N
913	Ola_883	4	884	63	Osada	Sano	2010-09-13	N
914	Fuego_884	5	885	53	Bold	Herido	2023-08-13	M
915	Fénix_885	6	886	2	Alegre	Recuperado	2019-07-17	M
916	Lanza_886	7	887	56	Tímida	EnObservacion	2022-12-14	F
917	Tormenta_887	8	888	67	Tranquila	Sano	2019-06-10	N
918	Rayo_888	9	889	89	Alegre	Recuperado	2017-12-13	M
919	Fuego_889	10	890	12	Osada	EnObservacion	2021-09-19	M
920	Llama_890	11	891	78	Tímida	Herido	2014-11-01	M
921	Fénix_891	12	892	44	Bold	Sano	2020-11-29	F
922	Viento_892	13	893	42	Bold	EnTratamiento	2018-03-12	N
923	Niebla_893	14	894	31	Firme	EnTratamiento	2020-03-21	F
924	Hoja_894	15	895	67	Valiente	EnTratamiento	2010-06-10	N
925	Cristal_895	16	896	10	Seria	EnTratamiento	2014-03-28	M
926	Cristal_896	17	897	60	Naive	EnTratamiento	2019-11-27	N
927	Garra_897	18	898	55	Bold	EnTratamiento	2018-07-18	M
928	Fénix_898	19	899	43	Tranquila	EnTratamiento	2010-11-09	M
929	Hoja_899	20	900	98	Valiente	Sano	2012-02-11	M
930	Alba_900	1	901	2	Tímida	EnObservacion	2017-09-03	N
931	Flor_901	2	902	87	Tímida	EnTratamiento	2021-04-03	N
932	Trueno_902	3	903	31	Tranquila	Recuperado	2011-03-04	N
933	Rayo_903	4	904	17	Osada	Recuperado	2010-09-02	F
934	Lanza_904	5	905	2	Naive	EnTratamiento	2014-09-15	F
935	Trueno_905	6	906	42	Naive	Recuperado	2016-04-22	F
936	Alba_906	7	907	12	Tímida	EnObservacion	2020-11-16	F
937	Flor_907	8	908	91	Tranquila	Herido	2015-06-04	F
938	Espina_908	9	909	65	Tímida	Recuperado	2017-02-25	M
939	Trueno_909	10	910	72	Naive	Recuperado	2018-07-03	N
940	Veneno_910	11	911	2	Seria	Recuperado	2015-09-10	F
941	Niebla_911	12	912	30	Modesta	Sano	2023-03-12	N
942	Marea_912	13	913	8	Naive	Herido	2022-09-25	M
943	Alba_913	14	914	61	Naive	Sano	2010-11-24	M
944	Flor_914	15	915	84	Modesta	Recuperado	2013-04-25	M
945	Llama_915	16	916	5	Alegre	EnObservacion	2018-09-28	N
946	Hoja_916	17	917	57	Seria	Sano	2012-08-18	N
947	Niebla_917	18	918	52	Bold	Recuperado	2010-11-21	N
948	Trueno_918	19	919	61	Naive	Sano	2014-01-19	M
949	Escudo_919	20	920	94	Firme	EnObservacion	2014-01-28	F
950	Cascada_920	1	921	95	Bold	Sano	2011-01-19	N
951	Volcán_921	2	922	39	Alegre	Herido	2014-05-27	N
952	Llama_922	3	923	31	Modesta	EnTratamiento	2022-02-26	N
953	Furia_923	4	924	39	Firme	Sano	2020-05-25	F
954	Escudo_924	5	925	37	Tímida	EnTratamiento	2019-01-02	N
955	Furia_925	6	926	11	Modesta	Sano	2023-02-19	N
956	Marea_926	7	927	11	Naive	EnTratamiento	2013-11-21	N
957	Niebla_927	8	928	4	Valiente	Recuperado	2021-01-23	F
958	Fénix_928	9	929	59	Osada	Herido	2011-11-13	M
959	Chispa_929	10	930	85	Naive	EnObservacion	2010-06-26	M
960	Escudo_930	11	931	57	Tímida	Recuperado	2022-08-12	M
961	Hielo_931	12	932	37	Osada	EnObservacion	2010-06-05	M
962	Ola_932	13	933	20	Naive	Sano	2010-08-01	M
963	Marea_933	14	934	3	Valiente	Sano	2017-09-15	M
964	Trueno_934	15	935	17	Osada	EnTratamiento	2013-08-11	M
965	Hoja_935	16	936	45	Tímida	EnTratamiento	2019-10-17	F
966	Roca_936	17	937	66	Tranquila	Herido	2012-12-27	M
967	Cristal_937	18	938	63	Modesta	EnObservacion	2023-06-21	N
968	Sombra_938	19	939	37	Firme	EnTratamiento	2023-01-13	F
969	Chispa_939	20	940	65	Valiente	EnObservacion	2010-03-25	N
970	Escudo_940	1	941	43	Bold	EnTratamiento	2019-06-20	N
971	Escudo_941	2	942	47	Valiente	Recuperado	2013-10-22	M
972	Volcán_942	3	943	55	Seria	Sano	2010-03-31	M
973	Noche_943	4	944	9	Tímida	Sano	2014-02-05	M
974	Hoja_944	5	945	70	Valiente	Sano	2023-05-25	M
975	Escudo_945	6	946	39	Modesta	Sano	2010-07-26	N
976	Marea_946	7	947	33	Modesta	Herido	2015-12-17	M
977	Llama_947	8	948	42	Valiente	Herido	2011-02-26	M
978	Volcán_948	9	949	65	Seria	Recuperado	2014-03-11	F
979	Furia_949	10	950	58	Firme	EnObservacion	2023-09-04	N
980	Volcán_950	11	951	47	Firme	Sano	2011-10-12	N
981	Marea_951	12	952	64	Naive	Herido	2022-12-13	M
982	Roca_952	13	953	17	Tímida	Herido	2013-01-17	M
983	Hoja_953	14	954	33	Tranquila	Sano	2010-08-20	M
984	Diente_954	15	955	73	Tímida	Herido	2014-10-23	F
985	Brillo_955	16	956	5	Valiente	Recuperado	2016-04-12	M
986	Hielo_956	17	957	27	Osada	EnTratamiento	2020-04-05	F
987	Garra_957	18	958	65	Alegre	Herido	2015-10-18	F
988	Hielo_958	19	959	5	Naive	Sano	2018-04-08	M
989	Niebla_959	20	960	8	Tímida	EnTratamiento	2021-03-15	M
990	Niebla_960	1	961	84	Bold	Sano	2020-06-20	M
991	Trueno_961	2	962	97	Tímida	EnObservacion	2010-09-09	F
992	Espina_962	3	963	45	Osada	Recuperado	2016-01-06	N
993	Volcán_963	4	964	35	Firme	EnObservacion	2010-06-24	F
994	Brillo_964	5	965	79	Tímida	Herido	2012-03-02	N
995	Hielo_965	6	966	10	Valiente	EnObservacion	2018-04-12	N
996	Veneno_966	7	967	31	Seria	EnObservacion	2019-08-01	F
997	Ola_967	8	968	62	Valiente	EnObservacion	2013-05-27	F
998	Cristal_968	9	969	83	Modesta	Herido	2015-02-25	M
999	Tierra_969	10	970	80	Modesta	EnObservacion	2019-06-21	N
1000	Marea_970	11	971	85	Firme	Sano	2012-03-05	F
1001	Llama_971	12	972	40	Naive	Recuperado	2014-04-01	F
1002	Rayo_972	13	973	83	Firme	Herido	2012-07-10	F
1003	Diente_973	14	974	52	Valiente	Recuperado	2012-10-23	M
1004	Roca_974	15	975	62	Alegre	Herido	2021-05-07	N
1005	Fénix_975	16	976	8	Alegre	EnObservacion	2010-08-03	N
1006	Escudo_976	17	977	31	Tímida	EnObservacion	2010-09-23	M
1007	Rayo_977	18	978	70	Tranquila	Herido	2016-12-26	F
1008	Fuego_978	19	979	97	Modesta	Recuperado	2012-12-31	M
1009	Fénix_979	20	980	85	Seria	EnObservacion	2014-11-27	F
1010	Noche_980	1	981	80	Alegre	EnObservacion	2015-03-19	F
1011	Veneno_981	2	982	69	Valiente	Recuperado	2016-08-15	F
1012	Tierra_982	3	983	53	Tímida	EnObservacion	2012-05-13	M
1013	Fuego_983	4	984	53	Seria	Herido	2017-01-21	M
1014	Tormenta_984	5	985	74	Firme	Herido	2020-02-08	M
1015	Alba_985	6	986	85	Seria	Recuperado	2017-02-26	M
1016	Diente_986	7	987	12	Tranquila	EnObservacion	2014-10-14	M
1017	Cristal_987	8	988	93	Tímida	Herido	2017-11-28	F
1018	Escudo_988	9	989	51	Naive	EnObservacion	2017-12-10	F
1019	Niebla_989	10	990	33	Tímida	EnObservacion	2013-11-10	N
1020	Ola_990	11	991	9	Seria	EnObservacion	2015-07-14	F
1021	Alba_991	12	992	46	Alegre	Recuperado	2012-08-24	F
1022	Fuego_992	13	993	93	Tranquila	EnTratamiento	2010-02-12	M
1023	Tierra_993	14	994	52	Firme	Herido	2018-11-17	N
1024	Veneno_994	15	995	63	Alegre	Herido	2010-10-18	M
1025	Cristal_995	16	996	60	Tranquila	EnObservacion	2016-06-05	F
1026	Noche_996	17	997	94	Naive	Sano	2014-01-24	N
1027	Sombra_997	18	998	91	Modesta	EnTratamiento	2016-11-19	F
1028	Cristal_998	19	999	88	Tranquila	Sano	2021-07-16	N
1029	Rayo_999	20	1000	20	Tímida	Recuperado	2012-09-08	F
1030	Cristal_1000	1	1	34	Alegre	Recuperado	2013-08-30	M
\.


--
-- Data for Name: tipo_elemental; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.tipo_elemental (id_tipo, nombre_tipo, color_representativo, descripcion) FROM stdin;
1	Normal	#A8A878	Tipo básico sin ventajas especiales
2	Fuego	#F08030	Pokémon con ataques de llamas
3	Agua	#6890F0	Pokémon acuáticos y de lluvia
4	Planta	#78C850	Pokémon de naturaleza y hojas
5	Eléctrico	#F8D030	Pokémon con electricidad
6	Hielo	#98D8D8	Pokémon del frío y nieve
7	Lucha	#C03028	Pokémon de artes marciales
8	Veneno	#A040A0	Pokémon tóxicos
9	Tierra	#E0C068	Pokémon de la tierra
10	Volador	#A890F0	Pokémon aéreos
11	Psíquico	#F85888	Pokémon con poderes mentales
12	Bicho	#A8B820	Pokémon insectos
13	Roca	#B8A038	Pokémon de piedra
14	Fantasma	#705898	Pokémon espectrales
15	Dragón	#7038F8	Pokémon de tipo dragón
16	Siniestro	#705848	Pokémon de la oscuridad
17	Acero	#B8B8D0	Pokémon metálicos
\.


--
-- Data for Name: tratamiento; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.tratamiento (id_tratamiento, id_diagnostico, nombre_tratamiento, descripcion, duracion_estimada_minutos, costo_pokedolares) FROM stdin;
1	1	Cura básica de heridas	Aplicación de Poción y vendaje	30	300.00
2	2	Tratamiento de quemaduras	Ungüento + Hiper Poción + reposo	90	1500.00
3	3	Antiveneno de emergencia	Antídoto + Cura Total + suero especial	60	1700.00
4	4	Recuperación post-trauma	Poción + reposo 24h	60	300.00
5	5	Terapia antiparalítica	Antiparalítico + Súper Poción	45	900.00
6	6	UCI neurológica	Observación + Revivir preventivo	480	4000.00
7	7	Tratamiento resfriado	Baya Rawst + Poción + reposo	30	380.00
8	8	Descongelación terapéutica	Baya Aspear + calor controlado	120	170.00
9	9	Recarga total de PS	Poción Máxima + Poción Máxima	20	5000.00
10	10	Chequeo sin tratamiento	Solo revisión médica	10	0.00
11	11	Sutura y recuperación	Cura Total + Súper Poción + vendaje	180	1900.00
12	12	Tratamiento crítico	Suero Especial + observación intensiva	600	2500.00
13	13	Manejo de reacción adversa	Baya Oran + reducción de dosis	60	450.00
14	14	Inmovilización alar	Vendaje + Poción	90	300.00
15	15	Cambio antihistamínico	Cura Total en lugar de baya	30	600.00
16	16	Terapia evolutiva	Reposo + Poción + monitoreo	120	300.00
17	17	Control de fiebre	Baya Rawst + Baya Oran + Poción	45	430.00
18	18	Cura de quemadura leve	Baya Rawst + reposo	30	80.00
19	19	Revisión preventiva	Sin medicación	15	0.00
20	20	Inmovilización articular	Vendaje compresivo + Súper Poción	180	700.00
21	21	UCI por intoxicación	Antídoto máximo + Suero Especial + Revivir Max	720	6450.00
22	23	UCI neurológica	Tratamiento estándar aplicado	62	3697.10
23	24	Inmovilización	Tratamiento estándar aplicado	302	2526.11
24	25	Tratamiento antiveneno	Tratamiento estándar aplicado	421	2020.91
25	26	Terapia antiparalítica	Tratamiento estándar aplicado	84	3148.52
26	27	Recarga total de PS	Tratamiento estándar aplicado	179	2034.30
27	28	Descongelación	Tratamiento estándar aplicado	476	2733.86
28	29	Control de fiebre	Tratamiento estándar aplicado	367	3031.21
29	30	Inmovilización	Tratamiento estándar aplicado	253	2163.17
30	31	Cura básica	Tratamiento estándar aplicado	13	2193.20
31	32	Terapia antiparalítica	Tratamiento estándar aplicado	185	838.22
32	33	Sutura y recuperación	Tratamiento estándar aplicado	458	1180.25
33	34	Descongelación	Tratamiento estándar aplicado	252	622.39
34	35	Sutura y recuperación	Tratamiento estándar aplicado	376	3519.40
35	36	UCI neurológica	Tratamiento estándar aplicado	327	1938.98
36	37	Control de fiebre	Tratamiento estándar aplicado	310	2429.66
37	38	Sutura y recuperación	Tratamiento estándar aplicado	403	2025.14
38	39	Sutura y recuperación	Tratamiento estándar aplicado	231	3399.74
39	40	UCI neurológica	Tratamiento estándar aplicado	282	791.84
40	41	Terapia evolutiva	Tratamiento estándar aplicado	162	613.65
41	42	Recarga total de PS	Tratamiento estándar aplicado	458	3396.61
42	43	Tratamiento antiveneno	Tratamiento estándar aplicado	220	3524.37
43	44	Tratamiento antiveneno	Tratamiento estándar aplicado	149	1799.39
44	45	Terapia antiparalítica	Tratamiento estándar aplicado	304	3804.03
45	46	UCI neurológica	Tratamiento estándar aplicado	182	1414.95
46	47	Recarga total de PS	Tratamiento estándar aplicado	359	1946.37
47	48	Terapia evolutiva	Tratamiento estándar aplicado	353	2898.90
48	49	Sutura y recuperación	Tratamiento estándar aplicado	219	2374.60
49	50	Recarga total de PS	Tratamiento estándar aplicado	332	3251.28
50	51	Inmovilización	Tratamiento estándar aplicado	482	1914.23
51	52	Descongelación	Tratamiento estándar aplicado	70	2027.92
52	53	Terapia antiparalítica	Tratamiento estándar aplicado	61	203.56
53	54	Inmovilización	Tratamiento estándar aplicado	257	3470.97
54	55	UCI neurológica	Tratamiento estándar aplicado	217	2443.28
55	56	Tratamiento antiveneno	Tratamiento estándar aplicado	457	450.96
56	57	Cura básica	Tratamiento estándar aplicado	418	1561.47
57	58	Control de fiebre	Tratamiento estándar aplicado	138	3258.78
58	59	Terapia evolutiva	Tratamiento estándar aplicado	93	232.98
59	60	Terapia evolutiva	Tratamiento estándar aplicado	123	1513.62
60	61	Inmovilización	Tratamiento estándar aplicado	119	985.97
61	62	Inmovilización	Tratamiento estándar aplicado	396	2413.38
62	63	Tratamiento antiveneno	Tratamiento estándar aplicado	333	3254.96
63	64	Cura de quemadura	Tratamiento estándar aplicado	137	2973.75
64	65	Control sin medicación	Tratamiento estándar aplicado	456	1420.78
65	66	Terapia evolutiva	Tratamiento estándar aplicado	285	3086.90
66	67	Cura básica	Tratamiento estándar aplicado	74	2125.56
67	68	Recarga total de PS	Tratamiento estándar aplicado	153	3666.37
68	69	Inmovilización	Tratamiento estándar aplicado	183	3727.74
69	70	Descongelación	Tratamiento estándar aplicado	218	1670.82
70	71	Cura de quemadura	Tratamiento estándar aplicado	31	2169.95
71	72	UCI neurológica	Tratamiento estándar aplicado	101	1082.24
72	73	Sutura y recuperación	Tratamiento estándar aplicado	466	4002.73
73	74	Sutura y recuperación	Tratamiento estándar aplicado	393	3837.84
74	75	Control de fiebre	Tratamiento estándar aplicado	334	3936.87
75	76	Control de fiebre	Tratamiento estándar aplicado	473	270.22
76	77	Descongelación	Tratamiento estándar aplicado	395	3106.83
77	78	Sutura y recuperación	Tratamiento estándar aplicado	188	3080.67
78	79	Terapia evolutiva	Tratamiento estándar aplicado	232	1220.50
79	80	Terapia evolutiva	Tratamiento estándar aplicado	220	3815.57
80	81	Control de fiebre	Tratamiento estándar aplicado	452	259.49
81	82	Recarga total de PS	Tratamiento estándar aplicado	256	1556.54
82	83	Descongelación	Tratamiento estándar aplicado	169	304.74
83	84	Cura de quemadura	Tratamiento estándar aplicado	252	1466.80
84	85	Terapia antiparalítica	Tratamiento estándar aplicado	467	601.37
85	86	Sutura y recuperación	Tratamiento estándar aplicado	375	3048.54
86	87	Control de fiebre	Tratamiento estándar aplicado	27	3315.23
87	88	Inmovilización	Tratamiento estándar aplicado	472	1035.80
88	89	Inmovilización	Tratamiento estándar aplicado	72	1300.13
89	90	Recarga total de PS	Tratamiento estándar aplicado	19	2562.89
90	91	Inmovilización	Tratamiento estándar aplicado	138	3395.30
91	92	Control de fiebre	Tratamiento estándar aplicado	317	886.42
92	93	Terapia evolutiva	Tratamiento estándar aplicado	68	3658.22
93	94	Terapia antiparalítica	Tratamiento estándar aplicado	149	231.49
94	95	Sutura y recuperación	Tratamiento estándar aplicado	297	2754.03
95	96	Control sin medicación	Tratamiento estándar aplicado	51	3847.59
96	97	Control de fiebre	Tratamiento estándar aplicado	49	2912.94
97	98	Cura básica	Tratamiento estándar aplicado	298	2315.59
98	99	Descongelación	Tratamiento estándar aplicado	126	441.68
99	100	Inmovilización	Tratamiento estándar aplicado	403	3756.31
100	101	Tratamiento antiveneno	Tratamiento estándar aplicado	361	686.74
101	102	Control de fiebre	Tratamiento estándar aplicado	297	1235.52
102	103	Cura básica	Tratamiento estándar aplicado	119	3790.00
103	104	Recarga total de PS	Tratamiento estándar aplicado	254	3724.47
104	105	Terapia evolutiva	Tratamiento estándar aplicado	400	3117.96
105	106	Control de fiebre	Tratamiento estándar aplicado	375	2723.30
106	107	Control de fiebre	Tratamiento estándar aplicado	283	4023.05
107	108	Inmovilización	Tratamiento estándar aplicado	42	3482.48
108	109	Recarga total de PS	Tratamiento estándar aplicado	297	2743.53
109	110	Recarga total de PS	Tratamiento estándar aplicado	32	1423.81
110	111	Inmovilización	Tratamiento estándar aplicado	303	3680.20
111	112	Tratamiento antiveneno	Tratamiento estándar aplicado	418	449.68
112	113	Tratamiento antiveneno	Tratamiento estándar aplicado	338	792.04
113	114	Inmovilización	Tratamiento estándar aplicado	99	3571.10
114	115	UCI neurológica	Tratamiento estándar aplicado	32	2289.58
115	116	Cura básica	Tratamiento estándar aplicado	288	2689.23
116	117	Terapia evolutiva	Tratamiento estándar aplicado	194	1787.82
117	118	UCI neurológica	Tratamiento estándar aplicado	368	2842.22
118	119	Terapia antiparalítica	Tratamiento estándar aplicado	371	1967.25
119	120	Cura de quemadura	Tratamiento estándar aplicado	444	799.92
120	121	Inmovilización	Tratamiento estándar aplicado	447	1137.71
121	122	Recarga total de PS	Tratamiento estándar aplicado	183	3273.83
122	123	Sutura y recuperación	Tratamiento estándar aplicado	387	1278.09
123	124	Tratamiento antiveneno	Tratamiento estándar aplicado	451	605.28
124	125	Sutura y recuperación	Tratamiento estándar aplicado	199	3038.97
125	126	Inmovilización	Tratamiento estándar aplicado	290	2257.60
126	127	Terapia evolutiva	Tratamiento estándar aplicado	49	179.01
127	128	Terapia antiparalítica	Tratamiento estándar aplicado	336	2207.37
128	129	Recarga total de PS	Tratamiento estándar aplicado	290	1743.83
129	130	UCI neurológica	Tratamiento estándar aplicado	183	3175.66
130	131	Descongelación	Tratamiento estándar aplicado	447	785.29
131	132	Terapia antiparalítica	Tratamiento estándar aplicado	15	3831.44
132	133	Tratamiento antiveneno	Tratamiento estándar aplicado	414	3590.53
133	134	Cura de quemadura	Tratamiento estándar aplicado	60	820.56
134	135	Control sin medicación	Tratamiento estándar aplicado	366	3467.48
135	136	Cura básica	Tratamiento estándar aplicado	273	3076.74
136	137	Cura básica	Tratamiento estándar aplicado	65	3748.33
137	138	Cura de quemadura	Tratamiento estándar aplicado	437	1800.60
138	139	Inmovilización	Tratamiento estándar aplicado	187	514.02
139	140	Descongelación	Tratamiento estándar aplicado	130	808.30
140	141	Sutura y recuperación	Tratamiento estándar aplicado	347	1551.20
141	142	Terapia antiparalítica	Tratamiento estándar aplicado	430	3832.68
142	143	Terapia evolutiva	Tratamiento estándar aplicado	417	3865.59
143	144	Terapia evolutiva	Tratamiento estándar aplicado	212	1587.06
144	145	Control de fiebre	Tratamiento estándar aplicado	278	1901.20
145	146	Terapia evolutiva	Tratamiento estándar aplicado	329	1254.70
146	147	UCI neurológica	Tratamiento estándar aplicado	59	1610.85
147	148	Tratamiento antiveneno	Tratamiento estándar aplicado	162	2374.36
148	149	Terapia evolutiva	Tratamiento estándar aplicado	479	317.67
149	150	Tratamiento antiveneno	Tratamiento estándar aplicado	122	2442.94
150	151	Control de fiebre	Tratamiento estándar aplicado	214	1437.21
151	152	Descongelación	Tratamiento estándar aplicado	259	3714.77
152	153	Recarga total de PS	Tratamiento estándar aplicado	468	1499.08
153	154	Control sin medicación	Tratamiento estándar aplicado	60	3496.40
154	155	Control de fiebre	Tratamiento estándar aplicado	120	3810.88
155	156	Terapia evolutiva	Tratamiento estándar aplicado	233	705.43
156	157	Control sin medicación	Tratamiento estándar aplicado	335	1225.91
157	158	Terapia evolutiva	Tratamiento estándar aplicado	123	565.57
158	159	Descongelación	Tratamiento estándar aplicado	42	2322.32
159	160	UCI neurológica	Tratamiento estándar aplicado	444	2705.59
160	161	Cura básica	Tratamiento estándar aplicado	115	2581.08
161	162	Tratamiento antiveneno	Tratamiento estándar aplicado	78	3542.30
162	163	Recarga total de PS	Tratamiento estándar aplicado	435	3259.38
163	164	Tratamiento antiveneno	Tratamiento estándar aplicado	165	3791.50
164	165	Cura básica	Tratamiento estándar aplicado	294	2044.87
165	166	UCI neurológica	Tratamiento estándar aplicado	369	1137.33
166	167	Control sin medicación	Tratamiento estándar aplicado	138	1808.95
167	168	Terapia antiparalítica	Tratamiento estándar aplicado	283	1824.80
168	169	Tratamiento antiveneno	Tratamiento estándar aplicado	370	3596.95
169	170	Sutura y recuperación	Tratamiento estándar aplicado	380	2020.33
170	171	Control de fiebre	Tratamiento estándar aplicado	254	3773.92
171	172	Terapia evolutiva	Tratamiento estándar aplicado	458	1912.13
172	173	Sutura y recuperación	Tratamiento estándar aplicado	437	2903.43
173	174	Cura básica	Tratamiento estándar aplicado	312	2111.46
174	175	Sutura y recuperación	Tratamiento estándar aplicado	465	2987.05
175	176	Tratamiento antiveneno	Tratamiento estándar aplicado	167	1011.10
176	177	Terapia antiparalítica	Tratamiento estándar aplicado	309	1147.96
177	178	Cura de quemadura	Tratamiento estándar aplicado	50	2430.09
178	179	Control sin medicación	Tratamiento estándar aplicado	13	2972.11
179	180	Control de fiebre	Tratamiento estándar aplicado	99	1399.55
180	181	Cura básica	Tratamiento estándar aplicado	124	2967.98
181	182	Recarga total de PS	Tratamiento estándar aplicado	376	842.00
182	183	Tratamiento antiveneno	Tratamiento estándar aplicado	183	2323.37
183	184	Sutura y recuperación	Tratamiento estándar aplicado	486	364.28
184	185	Control sin medicación	Tratamiento estándar aplicado	374	151.58
185	186	Terapia antiparalítica	Tratamiento estándar aplicado	396	104.16
186	187	Recarga total de PS	Tratamiento estándar aplicado	128	671.20
187	188	Terapia antiparalítica	Tratamiento estándar aplicado	98	3442.36
188	189	Cura de quemadura	Tratamiento estándar aplicado	407	3228.24
189	190	Recarga total de PS	Tratamiento estándar aplicado	60	2013.33
190	191	Cura básica	Tratamiento estándar aplicado	158	1304.01
191	192	Cura de quemadura	Tratamiento estándar aplicado	131	3041.94
192	193	Terapia evolutiva	Tratamiento estándar aplicado	446	3416.85
193	194	Control sin medicación	Tratamiento estándar aplicado	196	1676.65
194	195	Recarga total de PS	Tratamiento estándar aplicado	86	2015.64
195	196	Control de fiebre	Tratamiento estándar aplicado	382	1919.49
196	197	Terapia antiparalítica	Tratamiento estándar aplicado	87	1854.46
197	198	Control sin medicación	Tratamiento estándar aplicado	201	3367.12
198	199	Inmovilización	Tratamiento estándar aplicado	447	3890.21
199	200	UCI neurológica	Tratamiento estándar aplicado	272	2703.96
200	201	Sutura y recuperación	Tratamiento estándar aplicado	479	4079.15
201	202	Control de fiebre	Tratamiento estándar aplicado	468	1349.87
202	203	Cura básica	Tratamiento estándar aplicado	138	251.95
203	204	Terapia evolutiva	Tratamiento estándar aplicado	161	1751.46
204	205	Terapia evolutiva	Tratamiento estándar aplicado	64	1842.76
205	206	Terapia evolutiva	Tratamiento estándar aplicado	378	3711.49
206	207	Cura básica	Tratamiento estándar aplicado	334	1890.40
207	208	Control sin medicación	Tratamiento estándar aplicado	328	2478.08
208	209	Tratamiento antiveneno	Tratamiento estándar aplicado	87	1375.64
209	210	Recarga total de PS	Tratamiento estándar aplicado	15	375.20
210	211	Terapia antiparalítica	Tratamiento estándar aplicado	382	1843.34
211	212	Cura de quemadura	Tratamiento estándar aplicado	191	3781.82
212	213	Tratamiento antiveneno	Tratamiento estándar aplicado	203	3798.74
213	214	Terapia evolutiva	Tratamiento estándar aplicado	58	1862.78
214	215	Control sin medicación	Tratamiento estándar aplicado	202	3593.85
215	216	Descongelación	Tratamiento estándar aplicado	151	2524.80
216	217	Recarga total de PS	Tratamiento estándar aplicado	413	2399.24
217	218	UCI neurológica	Tratamiento estándar aplicado	312	2917.28
218	219	Terapia antiparalítica	Tratamiento estándar aplicado	419	1240.82
219	220	Cura básica	Tratamiento estándar aplicado	402	2072.36
220	221	UCI neurológica	Tratamiento estándar aplicado	14	3533.59
221	222	Terapia evolutiva	Tratamiento estándar aplicado	107	4028.69
222	223	Control sin medicación	Tratamiento estándar aplicado	198	2516.45
223	224	Cura básica	Tratamiento estándar aplicado	128	1142.02
224	225	Terapia evolutiva	Tratamiento estándar aplicado	81	564.67
225	226	Cura de quemadura	Tratamiento estándar aplicado	214	1954.28
226	227	Cura básica	Tratamiento estándar aplicado	380	1194.53
227	228	Control sin medicación	Tratamiento estándar aplicado	56	2772.51
228	229	Cura básica	Tratamiento estándar aplicado	232	2046.19
229	230	Cura de quemadura	Tratamiento estándar aplicado	83	3279.91
230	231	Control de fiebre	Tratamiento estándar aplicado	425	2874.09
231	232	Control de fiebre	Tratamiento estándar aplicado	156	2260.73
232	233	Sutura y recuperación	Tratamiento estándar aplicado	82	3833.97
233	234	Tratamiento antiveneno	Tratamiento estándar aplicado	106	359.07
234	235	Cura básica	Tratamiento estándar aplicado	301	3883.29
235	236	Tratamiento antiveneno	Tratamiento estándar aplicado	418	2849.42
236	237	Cura de quemadura	Tratamiento estándar aplicado	302	2189.80
237	238	Cura básica	Tratamiento estándar aplicado	481	2554.17
238	239	Control de fiebre	Tratamiento estándar aplicado	121	3751.79
239	240	Recarga total de PS	Tratamiento estándar aplicado	12	3393.10
240	241	Sutura y recuperación	Tratamiento estándar aplicado	164	2479.87
241	242	Sutura y recuperación	Tratamiento estándar aplicado	128	2313.53
242	243	Terapia antiparalítica	Tratamiento estándar aplicado	205	2689.89
243	244	Recarga total de PS	Tratamiento estándar aplicado	134	508.59
244	245	Terapia antiparalítica	Tratamiento estándar aplicado	300	2308.54
245	246	Cura de quemadura	Tratamiento estándar aplicado	408	3279.17
246	247	Control de fiebre	Tratamiento estándar aplicado	440	3670.20
247	248	Recarga total de PS	Tratamiento estándar aplicado	301	3968.82
248	249	Control de fiebre	Tratamiento estándar aplicado	338	2049.99
249	250	Control de fiebre	Tratamiento estándar aplicado	211	795.14
250	251	Tratamiento antiveneno	Tratamiento estándar aplicado	368	3237.06
251	252	Cura básica	Tratamiento estándar aplicado	20	3416.09
252	253	Tratamiento antiveneno	Tratamiento estándar aplicado	323	2200.43
253	254	Control sin medicación	Tratamiento estándar aplicado	280	4076.28
254	255	Descongelación	Tratamiento estándar aplicado	88	503.58
255	256	Control sin medicación	Tratamiento estándar aplicado	437	1885.38
256	257	Cura de quemadura	Tratamiento estándar aplicado	130	4024.82
257	258	Sutura y recuperación	Tratamiento estándar aplicado	275	1690.66
258	259	Recarga total de PS	Tratamiento estándar aplicado	204	1357.25
259	260	Tratamiento antiveneno	Tratamiento estándar aplicado	332	3836.00
260	261	Descongelación	Tratamiento estándar aplicado	249	288.87
261	262	Cura básica	Tratamiento estándar aplicado	398	2853.66
262	263	Inmovilización	Tratamiento estándar aplicado	35	663.54
263	264	Recarga total de PS	Tratamiento estándar aplicado	219	3451.75
264	265	UCI neurológica	Tratamiento estándar aplicado	43	1508.46
265	266	Sutura y recuperación	Tratamiento estándar aplicado	256	1023.30
266	267	Control sin medicación	Tratamiento estándar aplicado	419	3340.49
267	268	UCI neurológica	Tratamiento estándar aplicado	417	2202.12
268	269	Control de fiebre	Tratamiento estándar aplicado	357	3490.55
269	270	Recarga total de PS	Tratamiento estándar aplicado	342	1956.07
270	271	Terapia antiparalítica	Tratamiento estándar aplicado	404	969.50
271	272	Tratamiento antiveneno	Tratamiento estándar aplicado	65	4083.52
272	273	Control sin medicación	Tratamiento estándar aplicado	273	1011.85
273	274	Recarga total de PS	Tratamiento estándar aplicado	87	1269.33
274	275	Terapia evolutiva	Tratamiento estándar aplicado	427	2154.26
275	276	Inmovilización	Tratamiento estándar aplicado	95	442.77
276	277	Terapia evolutiva	Tratamiento estándar aplicado	332	121.63
277	278	Cura de quemadura	Tratamiento estándar aplicado	372	2154.55
278	279	Cura de quemadura	Tratamiento estándar aplicado	89	3375.57
279	280	UCI neurológica	Tratamiento estándar aplicado	98	3735.13
280	281	Sutura y recuperación	Tratamiento estándar aplicado	103	1807.64
281	282	UCI neurológica	Tratamiento estándar aplicado	368	2429.29
282	283	Inmovilización	Tratamiento estándar aplicado	126	2809.57
283	284	Descongelación	Tratamiento estándar aplicado	162	2675.00
284	285	UCI neurológica	Tratamiento estándar aplicado	450	684.99
285	286	Tratamiento antiveneno	Tratamiento estándar aplicado	142	1836.64
286	287	Descongelación	Tratamiento estándar aplicado	41	3946.79
287	288	Sutura y recuperación	Tratamiento estándar aplicado	178	3861.99
288	289	Descongelación	Tratamiento estándar aplicado	258	523.94
289	290	UCI neurológica	Tratamiento estándar aplicado	226	3665.26
290	291	UCI neurológica	Tratamiento estándar aplicado	294	1521.51
291	292	Cura de quemadura	Tratamiento estándar aplicado	274	990.14
292	293	Recarga total de PS	Tratamiento estándar aplicado	11	3654.45
293	294	Control sin medicación	Tratamiento estándar aplicado	479	423.75
294	295	Terapia evolutiva	Tratamiento estándar aplicado	254	3566.85
295	296	Cura de quemadura	Tratamiento estándar aplicado	188	877.89
296	297	Cura de quemadura	Tratamiento estándar aplicado	366	1364.85
297	298	Descongelación	Tratamiento estándar aplicado	319	2499.01
298	299	Control sin medicación	Tratamiento estándar aplicado	180	4018.58
299	300	UCI neurológica	Tratamiento estándar aplicado	226	249.24
300	301	Recarga total de PS	Tratamiento estándar aplicado	371	1594.72
301	302	Cura de quemadura	Tratamiento estándar aplicado	461	4077.08
302	303	Control de fiebre	Tratamiento estándar aplicado	414	845.13
303	304	Terapia evolutiva	Tratamiento estándar aplicado	280	568.03
304	305	Terapia antiparalítica	Tratamiento estándar aplicado	270	3782.04
305	306	Descongelación	Tratamiento estándar aplicado	449	2566.06
306	307	Control de fiebre	Tratamiento estándar aplicado	439	1468.53
307	308	Recarga total de PS	Tratamiento estándar aplicado	324	958.69
308	309	Terapia evolutiva	Tratamiento estándar aplicado	314	1221.72
309	310	Recarga total de PS	Tratamiento estándar aplicado	22	2995.52
310	311	Control sin medicación	Tratamiento estándar aplicado	141	3638.22
311	312	Cura de quemadura	Tratamiento estándar aplicado	205	2215.42
312	313	Tratamiento antiveneno	Tratamiento estándar aplicado	228	1182.00
313	314	Sutura y recuperación	Tratamiento estándar aplicado	65	2081.08
314	315	Control sin medicación	Tratamiento estándar aplicado	76	1460.20
315	316	Terapia evolutiva	Tratamiento estándar aplicado	226	1130.67
316	317	Cura de quemadura	Tratamiento estándar aplicado	357	1362.65
317	318	Inmovilización	Tratamiento estándar aplicado	394	778.01
318	319	Sutura y recuperación	Tratamiento estándar aplicado	71	3244.66
319	320	Recarga total de PS	Tratamiento estándar aplicado	349	3535.76
320	321	Cura de quemadura	Tratamiento estándar aplicado	145	1472.18
321	322	Recarga total de PS	Tratamiento estándar aplicado	66	3717.43
322	323	Inmovilización	Tratamiento estándar aplicado	71	2425.79
323	324	Recarga total de PS	Tratamiento estándar aplicado	17	2984.45
324	325	Control sin medicación	Tratamiento estándar aplicado	126	691.66
325	326	Control de fiebre	Tratamiento estándar aplicado	33	3253.48
326	327	Control de fiebre	Tratamiento estándar aplicado	473	1850.45
327	328	Descongelación	Tratamiento estándar aplicado	412	1125.89
328	329	Descongelación	Tratamiento estándar aplicado	104	2077.83
329	330	Control de fiebre	Tratamiento estándar aplicado	482	1065.93
330	331	Recarga total de PS	Tratamiento estándar aplicado	334	3669.71
331	332	Terapia evolutiva	Tratamiento estándar aplicado	109	1622.07
332	333	Terapia antiparalítica	Tratamiento estándar aplicado	326	3446.55
333	334	Cura de quemadura	Tratamiento estándar aplicado	42	3541.24
334	335	Recarga total de PS	Tratamiento estándar aplicado	24	3289.82
335	336	Inmovilización	Tratamiento estándar aplicado	336	786.15
336	337	Descongelación	Tratamiento estándar aplicado	392	2289.60
337	338	Recarga total de PS	Tratamiento estándar aplicado	11	3143.82
338	339	Control sin medicación	Tratamiento estándar aplicado	34	1676.12
339	340	Cura básica	Tratamiento estándar aplicado	78	2973.30
340	341	Descongelación	Tratamiento estándar aplicado	243	3133.99
341	342	Sutura y recuperación	Tratamiento estándar aplicado	319	530.31
342	343	Tratamiento antiveneno	Tratamiento estándar aplicado	16	317.64
343	344	Sutura y recuperación	Tratamiento estándar aplicado	306	2328.06
344	345	Cura de quemadura	Tratamiento estándar aplicado	387	2321.76
345	346	Cura de quemadura	Tratamiento estándar aplicado	386	3977.70
346	347	Terapia evolutiva	Tratamiento estándar aplicado	149	2379.95
347	348	Control de fiebre	Tratamiento estándar aplicado	107	2748.52
348	349	Tratamiento antiveneno	Tratamiento estándar aplicado	354	2190.49
349	350	UCI neurológica	Tratamiento estándar aplicado	218	807.31
350	351	Tratamiento antiveneno	Tratamiento estándar aplicado	98	1485.93
351	352	Inmovilización	Tratamiento estándar aplicado	462	2056.23
352	353	Terapia antiparalítica	Tratamiento estándar aplicado	281	2006.00
353	354	Cura de quemadura	Tratamiento estándar aplicado	446	3001.95
354	355	Cura básica	Tratamiento estándar aplicado	393	3833.38
355	356	Recarga total de PS	Tratamiento estándar aplicado	375	1287.86
356	357	Terapia antiparalítica	Tratamiento estándar aplicado	102	2190.64
357	358	Control de fiebre	Tratamiento estándar aplicado	173	165.04
358	359	UCI neurológica	Tratamiento estándar aplicado	244	1247.50
359	360	Terapia evolutiva	Tratamiento estándar aplicado	355	2888.87
360	361	Cura básica	Tratamiento estándar aplicado	422	972.15
361	362	Cura de quemadura	Tratamiento estándar aplicado	223	1081.96
362	363	Control de fiebre	Tratamiento estándar aplicado	93	2235.79
363	364	Terapia evolutiva	Tratamiento estándar aplicado	461	3695.10
364	365	Control de fiebre	Tratamiento estándar aplicado	486	3526.39
365	366	Descongelación	Tratamiento estándar aplicado	350	2068.47
366	367	UCI neurológica	Tratamiento estándar aplicado	453	1086.28
367	368	Descongelación	Tratamiento estándar aplicado	440	1544.74
368	369	Tratamiento antiveneno	Tratamiento estándar aplicado	441	2631.22
369	370	Cura de quemadura	Tratamiento estándar aplicado	469	3893.79
370	371	Cura de quemadura	Tratamiento estándar aplicado	189	2848.39
371	372	Control de fiebre	Tratamiento estándar aplicado	255	1109.83
372	373	Control de fiebre	Tratamiento estándar aplicado	235	3720.83
373	374	Descongelación	Tratamiento estándar aplicado	40	1223.61
374	375	Inmovilización	Tratamiento estándar aplicado	89	760.71
375	376	Tratamiento antiveneno	Tratamiento estándar aplicado	298	1768.82
376	377	Terapia evolutiva	Tratamiento estándar aplicado	235	1917.85
377	378	Control sin medicación	Tratamiento estándar aplicado	365	403.30
378	379	Cura básica	Tratamiento estándar aplicado	76	2024.44
379	380	Descongelación	Tratamiento estándar aplicado	463	479.79
380	381	Recarga total de PS	Tratamiento estándar aplicado	389	3811.66
381	382	Tratamiento antiveneno	Tratamiento estándar aplicado	426	933.90
382	383	Descongelación	Tratamiento estándar aplicado	385	186.57
383	384	Tratamiento antiveneno	Tratamiento estándar aplicado	193	2785.71
384	385	Descongelación	Tratamiento estándar aplicado	157	1661.93
385	386	Inmovilización	Tratamiento estándar aplicado	245	737.38
386	387	Sutura y recuperación	Tratamiento estándar aplicado	281	100.46
387	388	Cura de quemadura	Tratamiento estándar aplicado	446	2589.37
388	389	Sutura y recuperación	Tratamiento estándar aplicado	113	3983.66
389	390	UCI neurológica	Tratamiento estándar aplicado	453	3998.83
390	391	UCI neurológica	Tratamiento estándar aplicado	276	1873.40
391	392	Cura básica	Tratamiento estándar aplicado	21	3558.61
392	393	Inmovilización	Tratamiento estándar aplicado	413	1661.61
393	394	Descongelación	Tratamiento estándar aplicado	31	3776.81
394	395	Terapia antiparalítica	Tratamiento estándar aplicado	196	2017.48
395	396	Control de fiebre	Tratamiento estándar aplicado	71	3085.55
396	397	Recarga total de PS	Tratamiento estándar aplicado	419	3350.20
397	398	Terapia evolutiva	Tratamiento estándar aplicado	432	1015.85
398	399	UCI neurológica	Tratamiento estándar aplicado	208	3643.23
399	400	Tratamiento antiveneno	Tratamiento estándar aplicado	117	247.37
400	401	Control de fiebre	Tratamiento estándar aplicado	289	3886.74
401	402	Cura básica	Tratamiento estándar aplicado	438	3612.45
402	403	Inmovilización	Tratamiento estándar aplicado	295	1790.26
403	404	Control de fiebre	Tratamiento estándar aplicado	409	2754.38
404	405	Terapia antiparalítica	Tratamiento estándar aplicado	176	2922.40
405	406	Recarga total de PS	Tratamiento estándar aplicado	14	2817.14
406	407	Terapia antiparalítica	Tratamiento estándar aplicado	169	3329.91
407	408	Terapia evolutiva	Tratamiento estándar aplicado	267	2768.56
408	409	Cura de quemadura	Tratamiento estándar aplicado	456	2499.88
409	410	Sutura y recuperación	Tratamiento estándar aplicado	258	3264.93
410	411	Sutura y recuperación	Tratamiento estándar aplicado	148	954.38
411	412	Descongelación	Tratamiento estándar aplicado	475	3532.17
412	413	Terapia evolutiva	Tratamiento estándar aplicado	15	2195.45
413	414	Sutura y recuperación	Tratamiento estándar aplicado	110	2191.50
414	415	UCI neurológica	Tratamiento estándar aplicado	340	4041.81
415	416	Inmovilización	Tratamiento estándar aplicado	253	2598.81
416	417	Cura de quemadura	Tratamiento estándar aplicado	51	3875.26
417	418	Tratamiento antiveneno	Tratamiento estándar aplicado	299	1845.27
418	419	Tratamiento antiveneno	Tratamiento estándar aplicado	228	1174.88
419	420	Descongelación	Tratamiento estándar aplicado	92	3407.46
420	421	Control de fiebre	Tratamiento estándar aplicado	111	956.49
421	422	Inmovilización	Tratamiento estándar aplicado	401	2636.70
422	423	Cura básica	Tratamiento estándar aplicado	444	1941.66
423	424	Recarga total de PS	Tratamiento estándar aplicado	33	1069.76
424	425	Terapia evolutiva	Tratamiento estándar aplicado	422	1139.89
425	426	Cura básica	Tratamiento estándar aplicado	135	4083.74
426	427	Tratamiento antiveneno	Tratamiento estándar aplicado	300	549.23
427	428	Recarga total de PS	Tratamiento estándar aplicado	434	3067.07
428	429	Terapia antiparalítica	Tratamiento estándar aplicado	227	1416.08
429	430	Control de fiebre	Tratamiento estándar aplicado	433	4097.06
430	431	Control sin medicación	Tratamiento estándar aplicado	124	2698.70
431	432	Terapia evolutiva	Tratamiento estándar aplicado	57	3739.60
432	433	Recarga total de PS	Tratamiento estándar aplicado	227	1571.10
433	434	Control sin medicación	Tratamiento estándar aplicado	376	3116.55
434	435	Terapia antiparalítica	Tratamiento estándar aplicado	142	2428.43
435	436	Recarga total de PS	Tratamiento estándar aplicado	128	1075.30
436	437	UCI neurológica	Tratamiento estándar aplicado	380	1367.05
437	438	Descongelación	Tratamiento estándar aplicado	102	3228.00
438	439	Cura de quemadura	Tratamiento estándar aplicado	121	3810.85
439	440	Sutura y recuperación	Tratamiento estándar aplicado	417	2644.52
440	441	Recarga total de PS	Tratamiento estándar aplicado	55	934.00
441	442	Tratamiento antiveneno	Tratamiento estándar aplicado	79	2963.55
442	443	Sutura y recuperación	Tratamiento estándar aplicado	317	2002.03
443	444	Tratamiento antiveneno	Tratamiento estándar aplicado	458	3059.48
444	445	Control sin medicación	Tratamiento estándar aplicado	160	2695.81
445	446	Sutura y recuperación	Tratamiento estándar aplicado	132	211.48
446	447	Recarga total de PS	Tratamiento estándar aplicado	445	3389.26
447	448	Descongelación	Tratamiento estándar aplicado	436	1529.94
448	449	UCI neurológica	Tratamiento estándar aplicado	48	2322.34
449	450	UCI neurológica	Tratamiento estándar aplicado	447	2785.81
450	451	Control de fiebre	Tratamiento estándar aplicado	56	3858.53
451	452	Cura básica	Tratamiento estándar aplicado	239	944.07
452	453	Cura básica	Tratamiento estándar aplicado	328	978.24
453	454	Control de fiebre	Tratamiento estándar aplicado	329	1207.62
454	455	UCI neurológica	Tratamiento estándar aplicado	261	269.04
455	456	Terapia antiparalítica	Tratamiento estándar aplicado	484	1382.40
456	457	Sutura y recuperación	Tratamiento estándar aplicado	421	3374.58
457	458	Control de fiebre	Tratamiento estándar aplicado	250	1174.09
458	459	Control de fiebre	Tratamiento estándar aplicado	270	1304.06
459	460	Recarga total de PS	Tratamiento estándar aplicado	21	2145.90
460	461	UCI neurológica	Tratamiento estándar aplicado	379	2653.55
461	462	Recarga total de PS	Tratamiento estándar aplicado	27	750.87
462	463	Terapia evolutiva	Tratamiento estándar aplicado	404	2663.23
463	464	Cura básica	Tratamiento estándar aplicado	155	654.42
464	465	Cura de quemadura	Tratamiento estándar aplicado	467	3132.96
465	466	Control de fiebre	Tratamiento estándar aplicado	361	2799.87
466	467	Terapia evolutiva	Tratamiento estándar aplicado	282	761.04
467	468	Cura de quemadura	Tratamiento estándar aplicado	100	851.46
468	469	Control de fiebre	Tratamiento estándar aplicado	109	3892.86
469	470	Tratamiento antiveneno	Tratamiento estándar aplicado	472	3975.43
470	471	Sutura y recuperación	Tratamiento estándar aplicado	115	3081.78
471	472	Control de fiebre	Tratamiento estándar aplicado	15	474.19
472	473	Inmovilización	Tratamiento estándar aplicado	385	2166.75
473	474	Control sin medicación	Tratamiento estándar aplicado	335	1905.00
474	475	Tratamiento antiveneno	Tratamiento estándar aplicado	455	1722.08
475	476	Terapia antiparalítica	Tratamiento estándar aplicado	409	388.84
476	477	Terapia antiparalítica	Tratamiento estándar aplicado	261	2090.43
477	478	Cura básica	Tratamiento estándar aplicado	439	859.76
478	479	Cura de quemadura	Tratamiento estándar aplicado	323	3872.07
479	480	Control sin medicación	Tratamiento estándar aplicado	450	2760.50
480	481	Terapia evolutiva	Tratamiento estándar aplicado	133	828.63
481	482	Terapia antiparalítica	Tratamiento estándar aplicado	140	3901.79
482	483	Control sin medicación	Tratamiento estándar aplicado	297	530.45
483	484	Recarga total de PS	Tratamiento estándar aplicado	33	1471.29
484	485	Terapia antiparalítica	Tratamiento estándar aplicado	387	2055.72
485	486	Control de fiebre	Tratamiento estándar aplicado	104	3388.84
486	487	Cura básica	Tratamiento estándar aplicado	210	3168.83
487	488	Cura de quemadura	Tratamiento estándar aplicado	211	3089.18
488	489	Control de fiebre	Tratamiento estándar aplicado	464	3444.18
489	490	Cura básica	Tratamiento estándar aplicado	79	3418.60
490	491	Terapia antiparalítica	Tratamiento estándar aplicado	285	1345.54
491	492	Terapia evolutiva	Tratamiento estándar aplicado	361	3765.11
492	493	Inmovilización	Tratamiento estándar aplicado	264	668.12
493	494	Terapia evolutiva	Tratamiento estándar aplicado	261	3913.81
494	495	Sutura y recuperación	Tratamiento estándar aplicado	266	1524.35
495	496	UCI neurológica	Tratamiento estándar aplicado	280	802.37
496	497	Cura básica	Tratamiento estándar aplicado	58	2655.06
497	498	Recarga total de PS	Tratamiento estándar aplicado	381	1972.61
498	499	Control de fiebre	Tratamiento estándar aplicado	264	1948.02
499	500	Control de fiebre	Tratamiento estándar aplicado	430	3256.49
500	501	Sutura y recuperación	Tratamiento estándar aplicado	374	3745.11
501	502	Cura básica	Tratamiento estándar aplicado	158	345.22
502	503	Terapia evolutiva	Tratamiento estándar aplicado	409	3041.12
503	504	UCI neurológica	Tratamiento estándar aplicado	63	3283.36
504	505	Sutura y recuperación	Tratamiento estándar aplicado	235	2831.01
505	506	Terapia antiparalítica	Tratamiento estándar aplicado	333	866.21
506	507	Control sin medicación	Tratamiento estándar aplicado	97	1173.83
507	508	Control sin medicación	Tratamiento estándar aplicado	231	2823.35
508	509	Control de fiebre	Tratamiento estándar aplicado	457	508.54
509	510	Recarga total de PS	Tratamiento estándar aplicado	210	2071.06
510	511	Terapia evolutiva	Tratamiento estándar aplicado	228	1957.43
511	512	Recarga total de PS	Tratamiento estándar aplicado	124	703.40
512	513	UCI neurológica	Tratamiento estándar aplicado	17	1744.25
513	514	Terapia evolutiva	Tratamiento estándar aplicado	10	3884.59
514	515	UCI neurológica	Tratamiento estándar aplicado	146	2793.08
515	516	Terapia antiparalítica	Tratamiento estándar aplicado	203	750.77
516	517	Cura de quemadura	Tratamiento estándar aplicado	44	1006.61
517	518	Control sin medicación	Tratamiento estándar aplicado	139	1169.97
518	519	Recarga total de PS	Tratamiento estándar aplicado	443	884.95
519	520	Control de fiebre	Tratamiento estándar aplicado	99	3505.01
520	521	Inmovilización	Tratamiento estándar aplicado	309	1589.57
521	522	Cura básica	Tratamiento estándar aplicado	101	3518.77
522	523	Inmovilización	Tratamiento estándar aplicado	235	2189.71
523	524	Cura básica	Tratamiento estándar aplicado	125	2934.18
524	525	Descongelación	Tratamiento estándar aplicado	329	1578.10
525	526	Inmovilización	Tratamiento estándar aplicado	424	3623.99
526	527	Inmovilización	Tratamiento estándar aplicado	308	1287.63
527	528	Sutura y recuperación	Tratamiento estándar aplicado	265	850.26
528	529	Cura de quemadura	Tratamiento estándar aplicado	256	2269.77
529	530	Terapia evolutiva	Tratamiento estándar aplicado	131	3787.34
530	531	Descongelación	Tratamiento estándar aplicado	130	718.62
531	532	Sutura y recuperación	Tratamiento estándar aplicado	104	3465.17
532	533	UCI neurológica	Tratamiento estándar aplicado	377	2140.45
533	534	Descongelación	Tratamiento estándar aplicado	442	3345.78
534	535	Control de fiebre	Tratamiento estándar aplicado	12	556.37
535	536	Cura básica	Tratamiento estándar aplicado	20	2781.32
536	537	Sutura y recuperación	Tratamiento estándar aplicado	109	1274.69
537	538	Cura de quemadura	Tratamiento estándar aplicado	161	3868.59
538	539	Tratamiento antiveneno	Tratamiento estándar aplicado	384	1867.43
539	540	Terapia antiparalítica	Tratamiento estándar aplicado	235	324.40
540	541	Recarga total de PS	Tratamiento estándar aplicado	480	979.66
541	542	Terapia antiparalítica	Tratamiento estándar aplicado	390	3769.58
542	543	Sutura y recuperación	Tratamiento estándar aplicado	266	2064.71
543	544	Terapia evolutiva	Tratamiento estándar aplicado	144	1336.22
544	545	Descongelación	Tratamiento estándar aplicado	21	1036.29
545	546	UCI neurológica	Tratamiento estándar aplicado	248	2084.36
546	547	Sutura y recuperación	Tratamiento estándar aplicado	292	1473.09
547	548	Inmovilización	Tratamiento estándar aplicado	195	1607.39
548	549	Terapia evolutiva	Tratamiento estándar aplicado	141	3305.06
549	550	Inmovilización	Tratamiento estándar aplicado	468	317.56
550	551	Terapia antiparalítica	Tratamiento estándar aplicado	376	3656.05
551	552	Sutura y recuperación	Tratamiento estándar aplicado	448	2873.82
552	553	Control de fiebre	Tratamiento estándar aplicado	65	2068.73
553	554	Tratamiento antiveneno	Tratamiento estándar aplicado	456	904.08
554	555	Sutura y recuperación	Tratamiento estándar aplicado	71	3313.69
555	556	Tratamiento antiveneno	Tratamiento estándar aplicado	479	1100.54
556	557	Cura básica	Tratamiento estándar aplicado	369	1422.29
557	558	Sutura y recuperación	Tratamiento estándar aplicado	372	713.09
558	559	UCI neurológica	Tratamiento estándar aplicado	225	1581.03
559	560	Control de fiebre	Tratamiento estándar aplicado	361	632.49
560	561	Inmovilización	Tratamiento estándar aplicado	223	3231.15
561	562	Sutura y recuperación	Tratamiento estándar aplicado	391	1860.30
562	563	Sutura y recuperación	Tratamiento estándar aplicado	303	2286.10
563	564	Cura de quemadura	Tratamiento estándar aplicado	313	2392.93
564	565	Sutura y recuperación	Tratamiento estándar aplicado	88	3815.11
565	566	Sutura y recuperación	Tratamiento estándar aplicado	69	1082.81
566	567	Tratamiento antiveneno	Tratamiento estándar aplicado	151	3322.46
567	568	Inmovilización	Tratamiento estándar aplicado	428	2013.62
568	569	Control sin medicación	Tratamiento estándar aplicado	28	1180.80
569	570	Terapia antiparalítica	Tratamiento estándar aplicado	321	313.48
570	571	Sutura y recuperación	Tratamiento estándar aplicado	360	3379.49
571	572	Control de fiebre	Tratamiento estándar aplicado	235	318.95
572	573	Terapia evolutiva	Tratamiento estándar aplicado	452	1087.70
573	574	Tratamiento antiveneno	Tratamiento estándar aplicado	202	3628.65
574	575	Terapia antiparalítica	Tratamiento estándar aplicado	471	953.80
575	576	UCI neurológica	Tratamiento estándar aplicado	257	3145.02
576	577	Terapia antiparalítica	Tratamiento estándar aplicado	56	1132.09
577	578	Cura básica	Tratamiento estándar aplicado	458	2312.29
578	579	UCI neurológica	Tratamiento estándar aplicado	235	1584.81
579	580	Cura de quemadura	Tratamiento estándar aplicado	353	1959.21
580	581	Cura de quemadura	Tratamiento estándar aplicado	257	1993.25
581	582	Cura básica	Tratamiento estándar aplicado	431	317.13
582	583	Recarga total de PS	Tratamiento estándar aplicado	296	2596.10
583	584	Tratamiento antiveneno	Tratamiento estándar aplicado	62	3372.87
584	585	Sutura y recuperación	Tratamiento estándar aplicado	289	2378.11
585	586	UCI neurológica	Tratamiento estándar aplicado	277	3706.43
586	587	Control sin medicación	Tratamiento estándar aplicado	228	417.68
587	588	UCI neurológica	Tratamiento estándar aplicado	242	4016.99
588	589	Recarga total de PS	Tratamiento estándar aplicado	134	3556.70
589	590	Terapia evolutiva	Tratamiento estándar aplicado	40	2501.29
590	591	Control de fiebre	Tratamiento estándar aplicado	21	2904.91
591	592	Descongelación	Tratamiento estándar aplicado	106	3261.85
592	593	Recarga total de PS	Tratamiento estándar aplicado	453	2302.86
593	594	Recarga total de PS	Tratamiento estándar aplicado	82	345.64
594	595	Terapia evolutiva	Tratamiento estándar aplicado	68	2383.54
595	596	UCI neurológica	Tratamiento estándar aplicado	11	938.97
596	597	Inmovilización	Tratamiento estándar aplicado	390	157.26
597	598	Terapia evolutiva	Tratamiento estándar aplicado	406	1441.14
598	599	Control sin medicación	Tratamiento estándar aplicado	329	1532.20
599	600	Sutura y recuperación	Tratamiento estándar aplicado	254	547.52
600	601	Descongelación	Tratamiento estándar aplicado	17	3127.86
601	602	Tratamiento antiveneno	Tratamiento estándar aplicado	305	3220.72
602	603	Tratamiento antiveneno	Tratamiento estándar aplicado	91	1684.47
603	604	Tratamiento antiveneno	Tratamiento estándar aplicado	290	644.52
604	605	Tratamiento antiveneno	Tratamiento estándar aplicado	60	3215.67
605	606	Terapia evolutiva	Tratamiento estándar aplicado	477	3554.88
606	607	UCI neurológica	Tratamiento estándar aplicado	175	3621.94
607	608	Terapia evolutiva	Tratamiento estándar aplicado	51	4026.75
608	609	Terapia antiparalítica	Tratamiento estándar aplicado	17	995.63
609	610	Inmovilización	Tratamiento estándar aplicado	66	4010.37
610	611	Recarga total de PS	Tratamiento estándar aplicado	226	3212.59
611	612	Terapia evolutiva	Tratamiento estándar aplicado	31	2019.67
612	613	Tratamiento antiveneno	Tratamiento estándar aplicado	370	828.93
613	614	Tratamiento antiveneno	Tratamiento estándar aplicado	157	3853.36
614	615	Sutura y recuperación	Tratamiento estándar aplicado	113	3417.82
615	616	Cura de quemadura	Tratamiento estándar aplicado	60	1378.58
616	617	Terapia antiparalítica	Tratamiento estándar aplicado	153	3789.64
617	618	Control sin medicación	Tratamiento estándar aplicado	178	2374.56
618	619	Tratamiento antiveneno	Tratamiento estándar aplicado	82	1582.18
619	620	Terapia evolutiva	Tratamiento estándar aplicado	266	2357.88
620	621	Sutura y recuperación	Tratamiento estándar aplicado	259	1139.64
621	622	Terapia evolutiva	Tratamiento estándar aplicado	398	3412.16
622	623	Cura de quemadura	Tratamiento estándar aplicado	445	1570.66
623	624	Tratamiento antiveneno	Tratamiento estándar aplicado	81	2083.60
624	625	Terapia antiparalítica	Tratamiento estándar aplicado	240	2201.04
625	626	Inmovilización	Tratamiento estándar aplicado	422	2257.73
626	627	Terapia evolutiva	Tratamiento estándar aplicado	481	2568.23
627	628	Control sin medicación	Tratamiento estándar aplicado	317	851.43
628	629	Control sin medicación	Tratamiento estándar aplicado	15	3281.71
629	630	Terapia antiparalítica	Tratamiento estándar aplicado	45	3151.74
630	631	Descongelación	Tratamiento estándar aplicado	75	1358.99
631	632	Terapia evolutiva	Tratamiento estándar aplicado	293	537.68
632	633	Inmovilización	Tratamiento estándar aplicado	480	2404.18
633	634	Control de fiebre	Tratamiento estándar aplicado	419	3278.15
634	635	Control de fiebre	Tratamiento estándar aplicado	114	1380.76
635	636	Terapia antiparalítica	Tratamiento estándar aplicado	162	1049.11
636	637	Recarga total de PS	Tratamiento estándar aplicado	285	3138.36
637	638	Terapia antiparalítica	Tratamiento estándar aplicado	306	600.92
638	639	Recarga total de PS	Tratamiento estándar aplicado	134	772.72
639	640	Cura de quemadura	Tratamiento estándar aplicado	277	392.22
640	641	Terapia antiparalítica	Tratamiento estándar aplicado	24	1761.28
641	642	Recarga total de PS	Tratamiento estándar aplicado	144	2823.40
642	643	Control de fiebre	Tratamiento estándar aplicado	336	2103.35
643	644	Descongelación	Tratamiento estándar aplicado	359	3888.30
644	645	Terapia evolutiva	Tratamiento estándar aplicado	443	129.34
645	646	Descongelación	Tratamiento estándar aplicado	127	3302.03
646	647	Cura de quemadura	Tratamiento estándar aplicado	280	2329.12
647	648	Terapia antiparalítica	Tratamiento estándar aplicado	464	3177.85
648	649	Descongelación	Tratamiento estándar aplicado	393	2197.94
649	650	UCI neurológica	Tratamiento estándar aplicado	213	1707.36
650	651	Control de fiebre	Tratamiento estándar aplicado	449	3343.18
651	652	Terapia evolutiva	Tratamiento estándar aplicado	89	2426.46
652	653	Terapia antiparalítica	Tratamiento estándar aplicado	167	2912.17
653	654	Descongelación	Tratamiento estándar aplicado	189	1110.80
654	655	Terapia antiparalítica	Tratamiento estándar aplicado	331	734.01
655	656	Recarga total de PS	Tratamiento estándar aplicado	297	1398.23
656	657	Cura básica	Tratamiento estándar aplicado	421	2769.43
657	658	UCI neurológica	Tratamiento estándar aplicado	363	1735.57
658	659	Cura de quemadura	Tratamiento estándar aplicado	336	3676.72
659	660	Inmovilización	Tratamiento estándar aplicado	229	1442.44
660	661	Control sin medicación	Tratamiento estándar aplicado	443	577.18
661	662	Cura básica	Tratamiento estándar aplicado	39	2193.02
662	663	Inmovilización	Tratamiento estándar aplicado	277	3638.25
663	664	Descongelación	Tratamiento estándar aplicado	63	1588.87
664	665	Recarga total de PS	Tratamiento estándar aplicado	445	1808.18
665	666	Tratamiento antiveneno	Tratamiento estándar aplicado	280	1459.55
666	667	Cura de quemadura	Tratamiento estándar aplicado	317	1286.67
667	668	Recarga total de PS	Tratamiento estándar aplicado	57	2022.17
668	669	UCI neurológica	Tratamiento estándar aplicado	167	2316.26
669	670	Descongelación	Tratamiento estándar aplicado	100	147.96
670	671	Terapia antiparalítica	Tratamiento estándar aplicado	236	2332.76
671	672	Descongelación	Tratamiento estándar aplicado	53	3236.21
672	673	Cura básica	Tratamiento estándar aplicado	117	1877.60
673	674	Terapia antiparalítica	Tratamiento estándar aplicado	195	126.70
674	675	Terapia antiparalítica	Tratamiento estándar aplicado	235	3681.47
675	676	Terapia antiparalítica	Tratamiento estándar aplicado	436	1219.68
676	677	Control de fiebre	Tratamiento estándar aplicado	198	3215.25
677	678	Cura de quemadura	Tratamiento estándar aplicado	43	1633.31
678	679	Recarga total de PS	Tratamiento estándar aplicado	254	2587.17
679	680	UCI neurológica	Tratamiento estándar aplicado	454	3232.33
680	681	Cura básica	Tratamiento estándar aplicado	195	3369.37
681	682	Descongelación	Tratamiento estándar aplicado	439	2153.38
682	683	Inmovilización	Tratamiento estándar aplicado	405	200.37
683	684	Tratamiento antiveneno	Tratamiento estándar aplicado	343	989.21
684	685	Descongelación	Tratamiento estándar aplicado	67	3415.28
685	686	Recarga total de PS	Tratamiento estándar aplicado	464	1073.54
686	687	Control de fiebre	Tratamiento estándar aplicado	310	3883.59
687	688	Sutura y recuperación	Tratamiento estándar aplicado	416	1604.37
688	689	Inmovilización	Tratamiento estándar aplicado	178	2348.45
689	690	Tratamiento antiveneno	Tratamiento estándar aplicado	157	2067.51
690	691	Control sin medicación	Tratamiento estándar aplicado	138	1139.33
691	692	UCI neurológica	Tratamiento estándar aplicado	178	3234.12
692	693	Terapia evolutiva	Tratamiento estándar aplicado	294	2142.01
693	694	Tratamiento antiveneno	Tratamiento estándar aplicado	316	1225.53
694	695	UCI neurológica	Tratamiento estándar aplicado	211	2127.88
695	696	Inmovilización	Tratamiento estándar aplicado	182	893.97
696	697	Recarga total de PS	Tratamiento estándar aplicado	122	3337.06
697	698	UCI neurológica	Tratamiento estándar aplicado	229	466.38
698	699	Descongelación	Tratamiento estándar aplicado	301	1065.99
699	700	Inmovilización	Tratamiento estándar aplicado	75	1559.62
700	701	Recarga total de PS	Tratamiento estándar aplicado	476	1508.14
701	702	Recarga total de PS	Tratamiento estándar aplicado	117	2321.78
702	703	Terapia antiparalítica	Tratamiento estándar aplicado	230	785.68
703	704	Control de fiebre	Tratamiento estándar aplicado	361	557.62
704	705	Terapia evolutiva	Tratamiento estándar aplicado	349	3521.09
705	706	Recarga total de PS	Tratamiento estándar aplicado	105	1892.18
706	707	Descongelación	Tratamiento estándar aplicado	294	3457.23
707	708	Inmovilización	Tratamiento estándar aplicado	348	938.34
708	709	Inmovilización	Tratamiento estándar aplicado	406	3643.66
709	710	Inmovilización	Tratamiento estándar aplicado	297	995.10
710	711	UCI neurológica	Tratamiento estándar aplicado	443	248.42
711	712	Tratamiento antiveneno	Tratamiento estándar aplicado	260	1992.59
712	713	Recarga total de PS	Tratamiento estándar aplicado	355	1389.17
713	714	Tratamiento antiveneno	Tratamiento estándar aplicado	266	1069.70
714	715	Recarga total de PS	Tratamiento estándar aplicado	434	487.71
715	716	Inmovilización	Tratamiento estándar aplicado	221	943.23
716	717	Cura de quemadura	Tratamiento estándar aplicado	399	3811.93
717	718	Sutura y recuperación	Tratamiento estándar aplicado	182	942.48
718	719	Inmovilización	Tratamiento estándar aplicado	266	757.14
719	720	Descongelación	Tratamiento estándar aplicado	333	2268.50
720	721	Control de fiebre	Tratamiento estándar aplicado	389	2466.48
721	722	Sutura y recuperación	Tratamiento estándar aplicado	312	3136.62
722	723	Descongelación	Tratamiento estándar aplicado	336	3521.56
723	724	Control sin medicación	Tratamiento estándar aplicado	325	1354.47
724	725	Control sin medicación	Tratamiento estándar aplicado	349	2410.55
725	726	Cura de quemadura	Tratamiento estándar aplicado	351	3702.29
726	727	Recarga total de PS	Tratamiento estándar aplicado	425	3463.85
727	728	Terapia antiparalítica	Tratamiento estándar aplicado	134	1510.11
728	729	Recarga total de PS	Tratamiento estándar aplicado	241	2679.05
729	730	UCI neurológica	Tratamiento estándar aplicado	398	3949.00
730	731	UCI neurológica	Tratamiento estándar aplicado	465	3535.36
731	732	Recarga total de PS	Tratamiento estándar aplicado	427	1394.61
732	733	Control sin medicación	Tratamiento estándar aplicado	182	2372.57
733	734	UCI neurológica	Tratamiento estándar aplicado	253	2988.25
734	735	Control sin medicación	Tratamiento estándar aplicado	420	3174.66
735	736	Inmovilización	Tratamiento estándar aplicado	83	3011.21
736	737	UCI neurológica	Tratamiento estándar aplicado	462	593.65
737	738	UCI neurológica	Tratamiento estándar aplicado	215	411.97
738	739	Control sin medicación	Tratamiento estándar aplicado	147	1547.94
739	740	Inmovilización	Tratamiento estándar aplicado	253	4089.27
740	741	Terapia evolutiva	Tratamiento estándar aplicado	24	1753.70
741	742	Sutura y recuperación	Tratamiento estándar aplicado	440	4075.61
742	743	Terapia evolutiva	Tratamiento estándar aplicado	233	1666.74
743	744	Cura básica	Tratamiento estándar aplicado	371	3793.90
744	745	Terapia evolutiva	Tratamiento estándar aplicado	105	801.74
745	746	Control sin medicación	Tratamiento estándar aplicado	440	3625.91
746	747	Cura de quemadura	Tratamiento estándar aplicado	120	2942.61
747	748	UCI neurológica	Tratamiento estándar aplicado	134	1133.88
748	749	Control sin medicación	Tratamiento estándar aplicado	395	1168.54
749	750	Control de fiebre	Tratamiento estándar aplicado	232	2725.61
750	751	Control sin medicación	Tratamiento estándar aplicado	319	3816.97
751	752	Cura básica	Tratamiento estándar aplicado	230	2643.18
752	753	Terapia antiparalítica	Tratamiento estándar aplicado	224	792.52
753	754	Sutura y recuperación	Tratamiento estándar aplicado	165	3949.58
754	755	Cura de quemadura	Tratamiento estándar aplicado	353	3039.62
755	756	Terapia antiparalítica	Tratamiento estándar aplicado	148	1792.83
756	757	Cura básica	Tratamiento estándar aplicado	358	2065.85
757	758	Control sin medicación	Tratamiento estándar aplicado	396	2025.47
758	759	Cura de quemadura	Tratamiento estándar aplicado	302	1330.27
759	760	Cura básica	Tratamiento estándar aplicado	452	1497.76
760	761	Sutura y recuperación	Tratamiento estándar aplicado	125	245.62
761	762	Recarga total de PS	Tratamiento estándar aplicado	260	1441.31
762	763	Inmovilización	Tratamiento estándar aplicado	375	1900.29
763	764	Control de fiebre	Tratamiento estándar aplicado	44	3907.63
764	765	Descongelación	Tratamiento estándar aplicado	456	368.94
765	766	Terapia evolutiva	Tratamiento estándar aplicado	19	1342.00
766	767	Control sin medicación	Tratamiento estándar aplicado	212	3070.05
767	768	Recarga total de PS	Tratamiento estándar aplicado	150	319.54
768	769	Inmovilización	Tratamiento estándar aplicado	481	2971.09
769	770	Recarga total de PS	Tratamiento estándar aplicado	267	2316.31
770	771	Cura de quemadura	Tratamiento estándar aplicado	115	1453.33
771	772	Control de fiebre	Tratamiento estándar aplicado	356	3412.97
772	773	Terapia evolutiva	Tratamiento estándar aplicado	116	1958.83
773	774	Recarga total de PS	Tratamiento estándar aplicado	34	3011.85
774	775	Descongelación	Tratamiento estándar aplicado	403	2925.58
775	776	Inmovilización	Tratamiento estándar aplicado	445	4094.56
776	777	Sutura y recuperación	Tratamiento estándar aplicado	407	1830.46
777	778	Control sin medicación	Tratamiento estándar aplicado	119	3552.27
778	779	Inmovilización	Tratamiento estándar aplicado	349	3224.66
779	780	Cura de quemadura	Tratamiento estándar aplicado	226	2169.36
780	781	Terapia evolutiva	Tratamiento estándar aplicado	352	822.25
781	782	Control de fiebre	Tratamiento estándar aplicado	27	3193.66
782	783	Terapia antiparalítica	Tratamiento estándar aplicado	363	1840.93
783	784	Terapia evolutiva	Tratamiento estándar aplicado	206	1739.53
784	785	Control de fiebre	Tratamiento estándar aplicado	27	374.76
785	786	Sutura y recuperación	Tratamiento estándar aplicado	67	507.02
786	787	Inmovilización	Tratamiento estándar aplicado	419	3934.49
787	788	UCI neurológica	Tratamiento estándar aplicado	199	3971.46
788	789	Cura de quemadura	Tratamiento estándar aplicado	386	1118.86
789	790	Terapia evolutiva	Tratamiento estándar aplicado	421	119.91
790	791	Control sin medicación	Tratamiento estándar aplicado	410	1461.34
791	792	Inmovilización	Tratamiento estándar aplicado	50	126.06
792	793	Terapia evolutiva	Tratamiento estándar aplicado	24	2974.86
793	794	Cura básica	Tratamiento estándar aplicado	59	2456.65
794	795	UCI neurológica	Tratamiento estándar aplicado	315	1369.98
795	796	Tratamiento antiveneno	Tratamiento estándar aplicado	93	3808.93
796	797	Cura básica	Tratamiento estándar aplicado	247	3575.57
797	798	Recarga total de PS	Tratamiento estándar aplicado	85	686.51
798	799	Cura básica	Tratamiento estándar aplicado	372	3396.62
799	800	Inmovilización	Tratamiento estándar aplicado	305	3718.01
800	801	Inmovilización	Tratamiento estándar aplicado	405	471.40
801	802	Descongelación	Tratamiento estándar aplicado	164	2112.50
802	803	Descongelación	Tratamiento estándar aplicado	337	3199.48
803	804	UCI neurológica	Tratamiento estándar aplicado	188	3895.85
804	805	Inmovilización	Tratamiento estándar aplicado	125	1406.16
805	806	Terapia antiparalítica	Tratamiento estándar aplicado	447	2956.13
806	807	Descongelación	Tratamiento estándar aplicado	449	3333.43
807	808	Sutura y recuperación	Tratamiento estándar aplicado	332	3314.37
808	809	Recarga total de PS	Tratamiento estándar aplicado	321	460.72
809	810	UCI neurológica	Tratamiento estándar aplicado	242	2148.56
810	811	Control sin medicación	Tratamiento estándar aplicado	341	1166.77
811	812	Inmovilización	Tratamiento estándar aplicado	453	3193.33
812	813	Descongelación	Tratamiento estándar aplicado	73	3979.99
813	814	Cura de quemadura	Tratamiento estándar aplicado	20	2651.64
814	815	Cura básica	Tratamiento estándar aplicado	371	466.76
815	816	Cura básica	Tratamiento estándar aplicado	139	2074.62
816	817	Control de fiebre	Tratamiento estándar aplicado	370	2357.90
817	818	Terapia antiparalítica	Tratamiento estándar aplicado	347	2723.39
818	819	Terapia antiparalítica	Tratamiento estándar aplicado	24	3630.40
819	820	Descongelación	Tratamiento estándar aplicado	202	1349.29
820	821	Terapia antiparalítica	Tratamiento estándar aplicado	335	3531.23
821	822	Sutura y recuperación	Tratamiento estándar aplicado	380	1528.16
822	823	Descongelación	Tratamiento estándar aplicado	363	985.69
823	824	Inmovilización	Tratamiento estándar aplicado	79	3100.61
824	825	Cura básica	Tratamiento estándar aplicado	363	2106.55
825	826	Inmovilización	Tratamiento estándar aplicado	334	1090.94
826	827	Cura básica	Tratamiento estándar aplicado	392	993.49
827	828	Control sin medicación	Tratamiento estándar aplicado	241	1484.97
828	829	Recarga total de PS	Tratamiento estándar aplicado	445	1802.07
829	830	Cura básica	Tratamiento estándar aplicado	32	3229.81
830	831	Terapia evolutiva	Tratamiento estándar aplicado	23	2544.00
831	832	Cura básica	Tratamiento estándar aplicado	381	616.75
832	833	Descongelación	Tratamiento estándar aplicado	104	822.42
833	834	Descongelación	Tratamiento estándar aplicado	162	962.23
834	835	Cura de quemadura	Tratamiento estándar aplicado	227	2128.40
835	836	Cura básica	Tratamiento estándar aplicado	260	3336.20
836	837	Descongelación	Tratamiento estándar aplicado	145	3998.55
837	838	Cura básica	Tratamiento estándar aplicado	165	453.00
838	839	Cura de quemadura	Tratamiento estándar aplicado	21	317.65
839	840	Sutura y recuperación	Tratamiento estándar aplicado	178	732.40
840	841	UCI neurológica	Tratamiento estándar aplicado	328	3488.55
841	842	Inmovilización	Tratamiento estándar aplicado	52	2696.18
842	843	Sutura y recuperación	Tratamiento estándar aplicado	439	1956.45
843	844	UCI neurológica	Tratamiento estándar aplicado	365	3062.57
844	845	Recarga total de PS	Tratamiento estándar aplicado	376	2483.71
845	846	Cura básica	Tratamiento estándar aplicado	41	3633.70
846	847	Sutura y recuperación	Tratamiento estándar aplicado	278	528.64
847	848	Sutura y recuperación	Tratamiento estándar aplicado	406	3199.49
848	849	Recarga total de PS	Tratamiento estándar aplicado	433	2419.23
849	850	Descongelación	Tratamiento estándar aplicado	276	4003.08
850	851	Sutura y recuperación	Tratamiento estándar aplicado	230	3230.45
851	852	Control de fiebre	Tratamiento estándar aplicado	28	3843.47
852	853	Terapia evolutiva	Tratamiento estándar aplicado	146	3986.52
853	854	UCI neurológica	Tratamiento estándar aplicado	373	1730.61
854	855	Tratamiento antiveneno	Tratamiento estándar aplicado	247	2392.72
855	856	Inmovilización	Tratamiento estándar aplicado	248	3578.63
856	857	Control sin medicación	Tratamiento estándar aplicado	279	1824.32
857	858	Descongelación	Tratamiento estándar aplicado	403	1057.77
858	859	Descongelación	Tratamiento estándar aplicado	335	759.66
859	860	Tratamiento antiveneno	Tratamiento estándar aplicado	192	2622.58
860	861	Sutura y recuperación	Tratamiento estándar aplicado	325	305.79
861	862	Tratamiento antiveneno	Tratamiento estándar aplicado	376	2303.93
862	863	Control sin medicación	Tratamiento estándar aplicado	468	2721.29
863	864	Terapia evolutiva	Tratamiento estándar aplicado	346	3775.87
864	865	Sutura y recuperación	Tratamiento estándar aplicado	224	269.13
865	866	Descongelación	Tratamiento estándar aplicado	471	556.44
866	867	Terapia evolutiva	Tratamiento estándar aplicado	111	1802.56
867	868	Control de fiebre	Tratamiento estándar aplicado	372	875.22
868	869	Cura de quemadura	Tratamiento estándar aplicado	237	891.64
869	870	UCI neurológica	Tratamiento estándar aplicado	401	2472.18
870	871	UCI neurológica	Tratamiento estándar aplicado	233	4090.21
871	872	Cura de quemadura	Tratamiento estándar aplicado	255	4004.06
872	873	UCI neurológica	Tratamiento estándar aplicado	353	1396.31
873	874	Recarga total de PS	Tratamiento estándar aplicado	227	3502.48
874	875	Control sin medicación	Tratamiento estándar aplicado	363	3423.84
875	876	Descongelación	Tratamiento estándar aplicado	227	1800.41
876	877	Cura básica	Tratamiento estándar aplicado	267	158.61
877	878	Sutura y recuperación	Tratamiento estándar aplicado	29	2302.14
878	879	Sutura y recuperación	Tratamiento estándar aplicado	468	3832.79
879	880	Inmovilización	Tratamiento estándar aplicado	482	2919.92
880	881	Sutura y recuperación	Tratamiento estándar aplicado	303	2144.47
881	882	Tratamiento antiveneno	Tratamiento estándar aplicado	369	2190.79
882	883	Terapia antiparalítica	Tratamiento estándar aplicado	146	2068.43
883	884	Inmovilización	Tratamiento estándar aplicado	261	3011.16
884	885	Recarga total de PS	Tratamiento estándar aplicado	167	3028.56
885	886	Terapia antiparalítica	Tratamiento estándar aplicado	173	567.55
886	887	Control de fiebre	Tratamiento estándar aplicado	271	2999.38
887	888	Recarga total de PS	Tratamiento estándar aplicado	225	3162.90
888	889	Inmovilización	Tratamiento estándar aplicado	66	2467.22
889	890	Descongelación	Tratamiento estándar aplicado	45	118.73
890	891	Recarga total de PS	Tratamiento estándar aplicado	397	1363.26
891	892	Cura básica	Tratamiento estándar aplicado	223	3377.59
892	893	Control de fiebre	Tratamiento estándar aplicado	288	1393.05
893	894	Terapia evolutiva	Tratamiento estándar aplicado	415	2483.73
894	895	Cura básica	Tratamiento estándar aplicado	463	655.95
895	896	Recarga total de PS	Tratamiento estándar aplicado	319	3611.57
896	897	Terapia antiparalítica	Tratamiento estándar aplicado	282	1550.30
897	898	Terapia evolutiva	Tratamiento estándar aplicado	272	2755.31
898	899	Inmovilización	Tratamiento estándar aplicado	201	959.54
899	900	Cura de quemadura	Tratamiento estándar aplicado	204	1966.53
900	901	Cura básica	Tratamiento estándar aplicado	397	1541.27
901	902	Tratamiento antiveneno	Tratamiento estándar aplicado	78	252.18
902	903	Recarga total de PS	Tratamiento estándar aplicado	298	211.04
903	904	Tratamiento antiveneno	Tratamiento estándar aplicado	195	3423.07
904	905	Terapia antiparalítica	Tratamiento estándar aplicado	108	3949.86
905	906	Terapia evolutiva	Tratamiento estándar aplicado	176	3510.27
906	907	Tratamiento antiveneno	Tratamiento estándar aplicado	471	245.33
907	908	Terapia antiparalítica	Tratamiento estándar aplicado	16	2886.03
908	909	UCI neurológica	Tratamiento estándar aplicado	475	338.94
909	910	Control sin medicación	Tratamiento estándar aplicado	485	1000.64
910	911	Recarga total de PS	Tratamiento estándar aplicado	131	764.66
911	912	Control de fiebre	Tratamiento estándar aplicado	199	2102.66
912	913	Cura de quemadura	Tratamiento estándar aplicado	79	1417.15
913	914	Terapia evolutiva	Tratamiento estándar aplicado	236	1129.07
914	915	Terapia evolutiva	Tratamiento estándar aplicado	400	2800.54
915	916	Recarga total de PS	Tratamiento estándar aplicado	83	1373.44
916	917	Sutura y recuperación	Tratamiento estándar aplicado	173	1492.27
917	918	Control sin medicación	Tratamiento estándar aplicado	390	2422.49
918	919	Cura de quemadura	Tratamiento estándar aplicado	190	2650.55
919	920	Terapia evolutiva	Tratamiento estándar aplicado	345	1373.80
920	921	Control sin medicación	Tratamiento estándar aplicado	42	705.07
921	922	Cura básica	Tratamiento estándar aplicado	228	820.52
922	923	Inmovilización	Tratamiento estándar aplicado	455	1313.77
923	924	Inmovilización	Tratamiento estándar aplicado	56	852.58
924	925	Terapia evolutiva	Tratamiento estándar aplicado	56	560.19
925	926	Control de fiebre	Tratamiento estándar aplicado	99	829.50
926	927	Cura básica	Tratamiento estándar aplicado	231	1862.68
927	928	Sutura y recuperación	Tratamiento estándar aplicado	356	632.51
928	929	Control sin medicación	Tratamiento estándar aplicado	451	1720.47
929	930	Sutura y recuperación	Tratamiento estándar aplicado	294	212.74
930	931	Cura básica	Tratamiento estándar aplicado	297	566.29
931	932	Terapia evolutiva	Tratamiento estándar aplicado	319	3621.79
932	933	Descongelación	Tratamiento estándar aplicado	432	845.45
933	934	Tratamiento antiveneno	Tratamiento estándar aplicado	391	101.54
934	935	Terapia antiparalítica	Tratamiento estándar aplicado	319	2049.41
935	936	Terapia antiparalítica	Tratamiento estándar aplicado	401	452.13
936	937	Tratamiento antiveneno	Tratamiento estándar aplicado	471	1950.27
937	938	Sutura y recuperación	Tratamiento estándar aplicado	464	2575.74
938	939	Recarga total de PS	Tratamiento estándar aplicado	32	1614.56
939	940	Terapia evolutiva	Tratamiento estándar aplicado	242	1103.90
940	941	Terapia evolutiva	Tratamiento estándar aplicado	477	3954.24
941	942	Inmovilización	Tratamiento estándar aplicado	78	212.67
942	943	Sutura y recuperación	Tratamiento estándar aplicado	142	1172.28
943	944	Terapia antiparalítica	Tratamiento estándar aplicado	408	1680.90
944	945	Control sin medicación	Tratamiento estándar aplicado	76	2680.15
945	946	Cura de quemadura	Tratamiento estándar aplicado	325	272.14
946	947	Recarga total de PS	Tratamiento estándar aplicado	325	1771.34
947	948	Sutura y recuperación	Tratamiento estándar aplicado	417	2669.35
948	949	Terapia evolutiva	Tratamiento estándar aplicado	469	3781.31
949	950	Cura básica	Tratamiento estándar aplicado	86	439.51
950	951	Cura de quemadura	Tratamiento estándar aplicado	236	3501.47
951	952	Terapia antiparalítica	Tratamiento estándar aplicado	11	3807.00
952	953	Terapia antiparalítica	Tratamiento estándar aplicado	341	610.86
953	954	Terapia evolutiva	Tratamiento estándar aplicado	412	1030.06
954	955	Control de fiebre	Tratamiento estándar aplicado	464	2438.90
955	956	Descongelación	Tratamiento estándar aplicado	103	3543.57
956	957	Sutura y recuperación	Tratamiento estándar aplicado	466	1650.66
957	958	Control de fiebre	Tratamiento estándar aplicado	223	4069.94
958	959	Inmovilización	Tratamiento estándar aplicado	125	1797.15
959	960	Terapia evolutiva	Tratamiento estándar aplicado	71	718.36
960	961	Cura básica	Tratamiento estándar aplicado	51	1079.57
961	962	Control de fiebre	Tratamiento estándar aplicado	127	3890.72
962	963	Cura básica	Tratamiento estándar aplicado	436	386.28
963	964	Cura de quemadura	Tratamiento estándar aplicado	435	3116.96
964	965	Control sin medicación	Tratamiento estándar aplicado	52	1089.40
965	966	Cura básica	Tratamiento estándar aplicado	196	3665.13
966	967	Sutura y recuperación	Tratamiento estándar aplicado	158	1226.83
967	968	Cura básica	Tratamiento estándar aplicado	10	1042.16
968	969	Control de fiebre	Tratamiento estándar aplicado	322	3995.71
969	970	Cura básica	Tratamiento estándar aplicado	136	2301.55
970	971	Control sin medicación	Tratamiento estándar aplicado	305	3086.97
971	972	Control de fiebre	Tratamiento estándar aplicado	371	1975.13
972	973	Terapia evolutiva	Tratamiento estándar aplicado	48	4064.00
973	974	Recarga total de PS	Tratamiento estándar aplicado	89	713.34
974	975	UCI neurológica	Tratamiento estándar aplicado	94	3712.08
975	976	Control sin medicación	Tratamiento estándar aplicado	275	3510.17
976	977	Control de fiebre	Tratamiento estándar aplicado	384	1022.45
977	978	Control sin medicación	Tratamiento estándar aplicado	449	646.28
978	979	Descongelación	Tratamiento estándar aplicado	113	3900.87
979	980	Sutura y recuperación	Tratamiento estándar aplicado	137	3402.83
980	981	Recarga total de PS	Tratamiento estándar aplicado	302	3264.57
981	982	Control sin medicación	Tratamiento estándar aplicado	90	504.52
982	983	Recarga total de PS	Tratamiento estándar aplicado	386	3281.21
983	984	Recarga total de PS	Tratamiento estándar aplicado	419	249.40
984	985	Terapia antiparalítica	Tratamiento estándar aplicado	288	1453.59
985	986	Cura básica	Tratamiento estándar aplicado	420	3406.90
986	987	Cura básica	Tratamiento estándar aplicado	66	3152.81
987	988	Control sin medicación	Tratamiento estándar aplicado	329	1695.54
988	989	Descongelación	Tratamiento estándar aplicado	212	4094.07
989	990	Sutura y recuperación	Tratamiento estándar aplicado	397	1359.99
990	991	Inmovilización	Tratamiento estándar aplicado	242	1971.44
991	992	Terapia evolutiva	Tratamiento estándar aplicado	409	3572.93
992	993	Cura básica	Tratamiento estándar aplicado	226	2265.96
993	994	UCI neurológica	Tratamiento estándar aplicado	233	3326.37
994	995	UCI neurológica	Tratamiento estándar aplicado	341	3654.03
995	996	Control sin medicación	Tratamiento estándar aplicado	447	2531.68
996	997	Terapia evolutiva	Tratamiento estándar aplicado	324	2838.98
997	998	Control de fiebre	Tratamiento estándar aplicado	227	822.22
998	999	Recarga total de PS	Tratamiento estándar aplicado	341	1749.35
999	1000	Tratamiento antiveneno	Tratamiento estándar aplicado	225	1959.26
1000	1001	Terapia antiparalítica	Tratamiento estándar aplicado	93	3043.64
1001	1002	Terapia evolutiva	Tratamiento estándar aplicado	465	2346.90
1002	1003	Control de fiebre	Tratamiento estándar aplicado	254	1864.01
1003	1004	Control sin medicación	Tratamiento estándar aplicado	349	1245.44
1004	1005	Control sin medicación	Tratamiento estándar aplicado	234	569.68
1005	1006	Terapia evolutiva	Tratamiento estándar aplicado	55	494.29
1006	1007	Cura básica	Tratamiento estándar aplicado	330	3948.73
1007	1008	Cura de quemadura	Tratamiento estándar aplicado	104	927.30
1008	1009	Control de fiebre	Tratamiento estándar aplicado	227	3103.33
1009	1010	Sutura y recuperación	Tratamiento estándar aplicado	196	4082.28
1010	1011	Inmovilización	Tratamiento estándar aplicado	463	2435.76
1011	1012	Terapia evolutiva	Tratamiento estándar aplicado	79	976.21
1012	1013	Sutura y recuperación	Tratamiento estándar aplicado	439	2243.11
1013	1014	Control de fiebre	Tratamiento estándar aplicado	414	169.38
1014	1015	Cura de quemadura	Tratamiento estándar aplicado	125	3589.89
1015	1016	Sutura y recuperación	Tratamiento estándar aplicado	266	3806.95
1016	1017	Cura de quemadura	Tratamiento estándar aplicado	283	474.00
1017	1018	UCI neurológica	Tratamiento estándar aplicado	69	1808.27
1018	1019	Tratamiento antiveneno	Tratamiento estándar aplicado	420	232.14
1019	1020	Control sin medicación	Tratamiento estándar aplicado	25	3996.63
1020	1021	Terapia antiparalítica	Tratamiento estándar aplicado	244	1912.45
\.


--
-- Data for Name: tratamiento_objeto; Type: TABLE DATA; Schema: hospital_pokemon; Owner: postgres
--

COPY hospital_pokemon.tratamiento_objeto (id_tratamiento, id_objeto, cantidad_usada) FROM stdin;
1	1	1
2	3	2
3	7	1
3	9	1
3	15	1
4	1	1
5	8	1
5	2	1
6	5	1
7	12	1
7	1	1
8	14	2
9	4	2
11	9	1
11	2	1
12	15	2
13	10	3
14	1	1
15	9	1
16	1	1
17	12	1
17	10	2
17	1	1
18	12	1
20	2	1
21	7	2
21	15	1
21	6	1
22	11	2
23	13	3
24	4	3
25	13	2
26	13	3
27	6	3
28	1	3
29	1	2
30	12	1
31	14	2
32	15	2
33	8	3
34	13	2
35	10	3
36	7	1
37	12	3
38	14	2
39	10	2
40	10	1
41	10	1
42	1	2
43	10	2
44	5	3
45	1	2
46	14	2
47	5	1
48	5	3
49	12	3
50	8	1
51	15	3
52	14	1
53	12	3
54	8	1
55	6	2
56	1	3
57	6	1
58	14	3
59	3	3
60	8	2
61	15	3
62	1	2
63	5	2
64	11	3
65	3	2
66	7	2
67	3	1
68	2	3
69	6	3
70	7	1
71	6	1
72	11	1
73	11	2
74	1	1
75	7	3
76	4	2
77	10	3
78	2	2
79	3	2
80	12	2
81	11	1
82	12	2
83	13	3
84	10	1
85	8	3
86	7	1
87	9	2
88	6	1
89	6	1
90	2	2
91	2	3
92	12	1
93	4	3
94	11	1
95	14	2
96	9	3
97	2	2
98	1	1
99	3	3
100	15	2
101	10	2
102	13	2
103	2	3
104	1	2
105	9	3
106	12	1
107	14	3
108	9	1
109	14	2
110	1	2
111	10	1
112	9	1
113	14	3
114	6	3
115	13	2
116	3	1
117	1	3
118	12	2
119	9	3
120	12	3
121	8	3
122	11	3
123	2	1
124	10	2
125	9	1
126	7	1
127	2	1
128	12	1
129	14	2
130	14	3
131	3	3
132	11	3
133	10	2
134	5	1
135	11	2
136	11	1
137	7	1
138	7	3
139	14	3
140	9	1
141	10	3
142	6	3
143	14	1
144	14	3
145	8	3
146	4	1
147	1	3
148	12	2
149	6	3
150	11	1
151	8	2
152	5	1
153	5	1
154	2	2
155	4	1
156	11	1
157	7	1
158	4	2
159	15	1
160	9	3
161	2	3
162	13	2
163	12	1
164	12	2
165	10	2
166	6	3
167	11	1
168	5	1
169	7	2
170	15	3
171	7	1
172	12	2
173	7	2
174	3	2
175	5	1
176	1	3
177	4	1
178	4	1
179	4	3
180	10	3
181	9	3
182	1	1
183	11	3
184	3	3
185	13	1
186	4	1
187	7	3
188	9	2
189	1	2
190	11	3
191	6	2
192	6	2
193	6	3
194	5	1
195	6	1
196	3	1
197	15	2
198	11	3
199	2	3
200	4	1
201	15	2
202	12	1
203	12	2
204	4	3
205	11	1
206	10	1
207	3	2
208	3	3
209	10	3
210	11	2
211	6	2
212	14	1
213	8	3
214	4	3
215	13	2
216	4	1
217	10	1
218	7	2
219	10	2
220	11	2
221	1	1
222	7	2
223	1	2
224	6	2
225	9	2
226	13	2
227	15	3
228	14	3
229	7	2
230	6	1
231	2	1
232	15	2
233	5	1
234	15	1
235	14	2
236	8	1
237	3	1
238	4	3
239	10	1
240	15	3
241	9	3
242	13	1
243	3	2
244	2	2
245	14	3
246	15	1
247	2	3
248	4	2
249	8	1
250	10	3
251	6	2
252	10	1
253	15	3
254	6	1
255	1	2
256	8	2
257	8	3
258	13	3
259	1	2
260	12	1
261	8	3
262	7	1
263	11	1
264	12	1
265	12	1
266	13	2
267	13	2
268	15	3
269	11	2
270	14	3
271	3	1
272	5	2
273	15	1
274	7	2
275	8	1
276	8	1
277	14	3
278	5	3
279	10	1
280	15	1
281	6	2
282	9	2
283	7	3
284	12	2
285	10	3
286	13	2
287	3	3
288	11	1
289	1	3
290	7	3
291	3	3
292	10	1
293	13	1
294	2	1
295	10	2
296	7	1
297	14	2
298	7	3
299	8	3
300	8	3
301	3	3
302	13	2
303	2	2
304	6	3
305	11	2
306	3	2
307	8	1
308	8	3
309	12	1
310	10	3
311	3	2
312	8	3
313	5	2
314	8	1
315	6	1
316	15	3
317	1	3
318	3	2
319	10	2
320	8	3
321	3	3
322	11	3
323	6	2
324	4	1
325	13	3
326	9	3
327	11	2
328	7	2
329	11	3
330	13	1
331	11	2
332	11	3
333	1	3
334	13	3
335	11	3
336	4	2
337	2	2
338	15	3
339	14	1
340	7	2
341	13	2
342	5	1
343	15	2
344	2	1
345	5	1
346	6	3
347	13	3
348	14	3
349	6	1
350	5	2
351	15	2
352	1	3
353	3	1
354	4	3
355	6	3
356	15	3
357	3	1
358	9	1
359	1	2
360	7	3
361	1	1
362	13	3
363	15	2
364	1	3
365	12	3
366	1	3
367	14	3
368	2	1
369	5	3
370	5	1
371	3	2
372	4	1
373	10	2
374	10	1
375	7	1
376	14	1
377	14	3
378	5	1
379	4	3
380	2	3
381	5	2
382	13	3
383	4	2
384	9	3
385	2	1
386	2	3
387	12	2
388	9	3
389	13	2
390	8	3
391	1	1
392	13	3
393	14	3
394	8	1
395	11	1
396	1	1
397	6	2
398	13	1
399	11	2
400	2	2
401	9	3
402	4	3
403	1	2
404	7	2
405	9	2
406	5	1
407	13	3
408	9	3
409	15	1
410	11	2
411	8	2
412	12	3
413	11	2
414	8	2
415	4	3
416	6	3
417	6	2
418	10	3
419	6	1
420	1	1
421	4	1
422	14	3
423	7	3
424	12	2
425	13	3
426	8	1
427	8	3
428	1	2
429	10	3
430	12	2
431	2	3
432	13	3
433	10	1
434	11	1
435	7	3
436	8	1
437	15	1
438	1	3
439	9	2
440	13	1
441	4	3
442	11	3
443	1	1
444	14	2
445	5	1
446	13	3
447	15	2
448	3	3
449	6	3
450	12	3
451	11	2
452	10	3
453	8	2
454	4	1
455	11	1
456	9	3
457	5	1
458	8	3
459	15	1
460	11	2
461	4	2
462	10	1
463	8	1
464	13	2
465	10	1
466	9	1
467	10	1
468	8	1
469	4	1
470	13	1
471	11	3
472	15	1
473	15	2
474	9	2
475	1	3
476	14	3
477	10	1
478	4	3
479	11	3
480	12	2
481	3	2
482	3	1
483	10	1
484	11	3
485	1	3
486	9	3
487	12	2
488	5	1
489	2	2
490	1	3
491	8	2
492	8	1
493	13	1
494	10	1
495	2	3
496	13	1
497	2	1
498	2	1
499	2	1
500	4	1
501	10	3
502	13	3
503	10	3
504	7	2
505	10	3
506	1	3
507	9	1
508	15	3
509	2	2
510	5	1
511	15	3
512	13	3
513	13	2
514	12	2
515	1	3
516	12	3
517	3	3
518	4	3
519	12	2
520	12	1
521	5	2
522	9	2
523	14	3
524	15	1
525	10	1
526	7	3
527	14	1
528	13	3
529	9	2
530	5	1
531	4	2
532	9	1
533	15	2
534	10	3
535	10	3
536	4	1
537	1	3
538	14	1
539	3	2
540	9	1
541	3	3
542	11	1
543	9	2
544	13	1
545	1	3
546	10	3
547	9	2
548	6	2
549	2	1
550	6	1
551	13	2
552	13	1
553	9	2
554	7	1
555	9	2
556	12	1
557	6	1
558	5	1
559	2	1
560	5	1
561	8	2
562	5	1
563	10	3
564	8	1
565	10	1
566	13	2
567	11	2
568	8	2
569	12	3
570	11	1
571	14	3
572	4	1
573	9	1
574	1	2
575	10	2
576	14	2
577	10	3
578	13	3
579	10	1
580	11	3
581	9	3
582	3	3
583	3	3
584	4	2
585	11	3
586	15	1
587	11	2
588	14	2
589	8	2
590	5	3
591	4	3
592	10	2
593	2	1
594	3	1
595	5	3
596	11	3
597	2	1
598	11	3
599	6	3
600	10	1
601	13	3
602	2	1
603	8	3
604	15	2
605	12	3
606	4	2
607	11	3
608	10	2
609	7	3
610	5	3
611	4	1
612	6	2
613	2	1
614	14	3
615	7	3
616	12	2
617	6	1
618	9	1
619	1	2
620	2	3
621	14	1
622	7	3
623	9	2
624	10	3
625	13	1
626	1	1
627	15	2
628	13	3
629	10	2
630	6	1
631	1	1
632	7	3
633	2	2
634	7	1
635	14	1
636	15	2
637	13	2
638	15	2
639	15	3
640	12	2
641	13	2
642	8	2
643	4	2
644	13	2
645	8	2
646	6	3
647	7	3
648	9	3
649	6	3
650	4	3
651	4	2
652	11	3
653	3	3
654	9	3
655	10	1
656	11	2
657	2	2
658	3	3
659	15	1
660	2	2
661	15	3
662	15	2
663	5	3
664	13	2
665	13	3
666	7	3
667	3	1
668	3	2
669	9	2
670	15	3
671	9	3
672	2	1
673	11	3
674	13	2
675	2	1
676	5	3
677	8	3
678	7	1
679	10	2
680	6	2
681	11	2
682	4	1
683	4	1
684	4	2
685	5	1
686	8	1
687	9	2
688	14	3
689	14	2
690	1	2
691	11	2
692	7	1
693	9	2
694	4	1
695	11	2
696	15	2
697	1	2
698	7	2
699	5	3
700	8	2
701	11	2
702	4	3
703	5	3
704	10	1
705	14	1
706	11	2
707	10	3
708	14	3
709	6	2
710	4	2
711	2	3
712	11	2
713	8	1
714	3	2
715	11	3
716	6	2
717	15	1
718	5	1
719	14	3
720	3	3
721	1	3
722	6	3
723	12	2
724	7	3
725	8	1
726	14	1
727	15	2
728	11	2
729	3	2
730	5	1
731	8	1
732	2	1
733	10	2
734	3	2
735	12	1
736	14	2
737	14	1
738	10	2
739	3	2
740	12	2
741	15	1
742	9	2
743	2	2
744	13	2
745	6	2
746	3	1
747	15	2
748	9	2
749	5	3
750	3	1
751	6	3
752	4	3
753	11	3
754	8	2
755	5	1
756	1	3
757	3	2
758	2	2
759	8	3
760	2	2
761	10	2
762	7	2
763	2	2
764	12	2
765	11	3
766	9	2
767	12	1
768	3	3
769	10	2
770	12	3
771	7	1
772	6	1
773	14	1
774	11	2
775	15	1
776	3	2
777	7	3
778	11	1
779	10	2
780	9	3
781	2	3
782	9	2
783	6	3
784	1	3
785	7	3
786	8	1
787	7	3
788	12	1
789	2	1
790	9	1
791	2	3
792	13	1
793	7	3
794	15	2
795	1	2
796	12	1
797	9	3
798	12	3
799	10	3
800	13	2
801	13	1
802	10	2
803	3	1
804	3	2
805	10	1
806	10	2
807	10	1
808	13	2
809	5	2
810	4	1
811	4	2
812	2	1
813	15	2
814	2	2
815	10	1
816	6	3
817	5	3
818	13	1
819	5	3
820	13	2
821	15	3
822	7	2
823	14	2
824	10	1
825	11	3
826	10	1
827	9	3
828	12	1
829	9	3
830	5	3
831	6	2
832	1	2
833	12	1
834	3	2
835	11	2
836	9	1
837	14	2
838	2	1
839	10	3
840	13	2
841	11	3
842	1	2
843	13	2
844	8	1
845	8	3
846	14	1
847	8	3
848	3	2
849	13	2
850	10	2
851	3	3
852	13	3
853	2	1
854	14	1
855	9	3
856	12	3
857	5	1
858	8	1
859	12	3
860	7	3
861	8	1
862	15	1
863	1	3
864	10	2
865	1	3
866	2	2
867	8	3
868	7	2
869	6	1
870	15	2
871	14	3
872	7	3
873	14	2
874	6	3
875	4	2
876	6	2
877	2	3
878	15	3
879	5	3
880	4	3
881	13	3
882	1	3
883	10	1
884	5	1
885	8	1
886	11	3
887	13	1
888	12	3
889	6	3
890	4	3
891	12	2
892	6	3
893	3	1
894	1	2
895	7	2
896	2	1
897	3	1
898	6	3
899	12	1
900	13	3
901	1	1
902	15	1
903	8	3
904	4	3
905	7	1
906	11	2
907	12	1
908	12	3
909	2	3
910	10	3
911	7	1
912	11	1
913	5	3
914	8	3
915	5	2
916	5	1
917	14	2
918	9	2
919	7	1
920	1	1
921	14	3
922	4	3
923	9	2
924	15	3
925	7	3
926	1	1
927	8	2
928	14	3
929	6	2
930	2	2
931	4	3
932	4	1
933	5	2
934	9	3
935	10	2
936	6	1
937	8	3
938	2	3
939	3	2
940	11	3
941	3	3
942	13	1
943	13	2
944	13	3
945	5	2
946	8	2
947	15	3
948	2	2
949	11	3
950	8	1
951	12	1
952	4	2
953	8	1
954	3	3
955	2	2
956	5	2
957	7	1
958	7	2
959	13	3
960	10	1
961	5	2
962	1	3
963	4	3
964	15	1
965	10	2
966	1	2
967	9	2
968	13	2
969	15	3
970	13	3
971	7	1
972	9	1
973	3	2
974	15	3
975	10	3
976	10	2
977	11	1
978	3	3
979	13	2
980	7	2
981	4	2
982	7	1
983	6	2
984	10	2
985	1	1
986	4	2
987	6	1
988	8	2
989	13	2
990	9	3
991	7	1
992	3	3
993	4	3
994	10	1
995	10	3
996	15	3
997	4	2
998	2	1
999	13	1
1000	14	2
1001	12	3
1002	15	3
1003	3	1
1004	7	2
1005	3	1
1006	5	1
1007	15	3
1008	9	1
1009	2	2
1010	2	2
1011	15	2
1012	1	1
1013	7	2
1014	8	3
1015	10	3
1016	4	2
1017	12	1
1018	1	1
1019	9	3
1020	5	2
\.


--
-- Name: cita_medica_id_cita_seq; Type: SEQUENCE SET; Schema: hospital_pokemon; Owner: postgres
--

SELECT pg_catalog.setval('hospital_pokemon.cita_medica_id_cita_seq', 1020, true);


--
-- Name: diagnostico_id_diagnostico_seq; Type: SEQUENCE SET; Schema: hospital_pokemon; Owner: postgres
--

SELECT pg_catalog.setval('hospital_pokemon.diagnostico_id_diagnostico_seq', 1021, true);


--
-- Name: entrenador_id_entrenador_seq; Type: SEQUENCE SET; Schema: hospital_pokemon; Owner: postgres
--

SELECT pg_catalog.setval('hospital_pokemon.entrenador_id_entrenador_seq', 1015, true);


--
-- Name: especie_id_especie_seq; Type: SEQUENCE SET; Schema: hospital_pokemon; Owner: postgres
--

SELECT pg_catalog.setval('hospital_pokemon.especie_id_especie_seq', 20, true);


--
-- Name: habitacion_id_habitacion_seq; Type: SEQUENCE SET; Schema: hospital_pokemon; Owner: postgres
--

SELECT pg_catalog.setval('hospital_pokemon.habitacion_id_habitacion_seq', 10, true);


--
-- Name: objeto_medico_id_objeto_seq; Type: SEQUENCE SET; Schema: hospital_pokemon; Owner: postgres
--

SELECT pg_catalog.setval('hospital_pokemon.objeto_medico_id_objeto_seq', 15, true);


--
-- Name: personal_medico_id_personal_seq; Type: SEQUENCE SET; Schema: hospital_pokemon; Owner: postgres
--

SELECT pg_catalog.setval('hospital_pokemon.personal_medico_id_personal_seq', 10, true);


--
-- Name: pokemon_id_pokemon_seq; Type: SEQUENCE SET; Schema: hospital_pokemon; Owner: postgres
--

SELECT pg_catalog.setval('hospital_pokemon.pokemon_id_pokemon_seq', 1030, true);


--
-- Name: tipo_elemental_id_tipo_seq; Type: SEQUENCE SET; Schema: hospital_pokemon; Owner: postgres
--

SELECT pg_catalog.setval('hospital_pokemon.tipo_elemental_id_tipo_seq', 18, true);


--
-- Name: tratamiento_id_tratamiento_seq; Type: SEQUENCE SET; Schema: hospital_pokemon; Owner: postgres
--

SELECT pg_catalog.setval('hospital_pokemon.tratamiento_id_tratamiento_seq', 1020, true);


--
-- Name: cita_medica cita_medica_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.cita_medica
    ADD CONSTRAINT cita_medica_pkey PRIMARY KEY (id_cita);


--
-- Name: detalle_cita detalle_cita_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.detalle_cita
    ADD CONSTRAINT detalle_cita_pkey PRIMARY KEY (id_pokemon, id_cita);


--
-- Name: diagnostico diagnostico_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.diagnostico
    ADD CONSTRAINT diagnostico_pkey PRIMARY KEY (id_diagnostico);


--
-- Name: entrenador entrenador_email_key; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.entrenador
    ADD CONSTRAINT entrenador_email_key UNIQUE (email);


--
-- Name: entrenador entrenador_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.entrenador
    ADD CONSTRAINT entrenador_pkey PRIMARY KEY (id_entrenador);


--
-- Name: especie especie_nombre_especie_key; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.especie
    ADD CONSTRAINT especie_nombre_especie_key UNIQUE (nombre_especie);


--
-- Name: especie especie_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.especie
    ADD CONSTRAINT especie_pkey PRIMARY KEY (id_especie);


--
-- Name: especie_tipo especie_tipo_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.especie_tipo
    ADD CONSTRAINT especie_tipo_pkey PRIMARY KEY (id_especie, id_tipo);


--
-- Name: evolucion evolucion_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.evolucion
    ADD CONSTRAINT evolucion_pkey PRIMARY KEY (id_especie_base, id_especie_evol);


--
-- Name: habitacion habitacion_numero_habitacion_key; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.habitacion
    ADD CONSTRAINT habitacion_numero_habitacion_key UNIQUE (numero_habitacion);


--
-- Name: habitacion habitacion_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.habitacion
    ADD CONSTRAINT habitacion_pkey PRIMARY KEY (id_habitacion);


--
-- Name: historial_ocupacion historial_ocupacion_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.historial_ocupacion
    ADD CONSTRAINT historial_ocupacion_pkey PRIMARY KEY (id_pokemon, id_habitacion, fecha_ingreso);


--
-- Name: objeto_medico objeto_medico_nombre_objeto_key; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.objeto_medico
    ADD CONSTRAINT objeto_medico_nombre_objeto_key UNIQUE (nombre_objeto);


--
-- Name: objeto_medico objeto_medico_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.objeto_medico
    ADD CONSTRAINT objeto_medico_pkey PRIMARY KEY (id_objeto);


--
-- Name: personal_medico personal_medico_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.personal_medico
    ADD CONSTRAINT personal_medico_pkey PRIMARY KEY (id_personal);


--
-- Name: pokemon pokemon_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.pokemon
    ADD CONSTRAINT pokemon_pkey PRIMARY KEY (id_pokemon);


--
-- Name: tipo_elemental tipo_elemental_nombre_tipo_key; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.tipo_elemental
    ADD CONSTRAINT tipo_elemental_nombre_tipo_key UNIQUE (nombre_tipo);


--
-- Name: tipo_elemental tipo_elemental_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.tipo_elemental
    ADD CONSTRAINT tipo_elemental_pkey PRIMARY KEY (id_tipo);


--
-- Name: tratamiento_objeto tratamiento_objeto_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.tratamiento_objeto
    ADD CONSTRAINT tratamiento_objeto_pkey PRIMARY KEY (id_tratamiento, id_objeto);


--
-- Name: tratamiento tratamiento_pkey; Type: CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.tratamiento
    ADD CONSTRAINT tratamiento_pkey PRIMARY KEY (id_tratamiento);


--
-- Name: tratamiento_objeto trg_descontar_stock; Type: TRIGGER; Schema: hospital_pokemon; Owner: postgres
--

CREATE TRIGGER trg_descontar_stock AFTER INSERT ON hospital_pokemon.tratamiento_objeto FOR EACH ROW EXECUTE FUNCTION hospital_pokemon.fn_descontar_stock();


--
-- Name: cita_medica cita_medica_id_personal_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.cita_medica
    ADD CONSTRAINT cita_medica_id_personal_fkey FOREIGN KEY (id_personal) REFERENCES hospital_pokemon.personal_medico(id_personal);


--
-- Name: detalle_cita detalle_cita_id_cita_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.detalle_cita
    ADD CONSTRAINT detalle_cita_id_cita_fkey FOREIGN KEY (id_cita) REFERENCES hospital_pokemon.cita_medica(id_cita) ON DELETE CASCADE;


--
-- Name: detalle_cita detalle_cita_id_pokemon_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.detalle_cita
    ADD CONSTRAINT detalle_cita_id_pokemon_fkey FOREIGN KEY (id_pokemon) REFERENCES hospital_pokemon.pokemon(id_pokemon) ON DELETE CASCADE;


--
-- Name: diagnostico diagnostico_id_cita_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.diagnostico
    ADD CONSTRAINT diagnostico_id_cita_fkey FOREIGN KEY (id_cita) REFERENCES hospital_pokemon.cita_medica(id_cita);


--
-- Name: diagnostico diagnostico_id_pokemon_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.diagnostico
    ADD CONSTRAINT diagnostico_id_pokemon_fkey FOREIGN KEY (id_pokemon) REFERENCES hospital_pokemon.pokemon(id_pokemon);


--
-- Name: especie_tipo especie_tipo_id_especie_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.especie_tipo
    ADD CONSTRAINT especie_tipo_id_especie_fkey FOREIGN KEY (id_especie) REFERENCES hospital_pokemon.especie(id_especie) ON DELETE CASCADE;


--
-- Name: especie_tipo especie_tipo_id_tipo_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.especie_tipo
    ADD CONSTRAINT especie_tipo_id_tipo_fkey FOREIGN KEY (id_tipo) REFERENCES hospital_pokemon.tipo_elemental(id_tipo) ON DELETE CASCADE;


--
-- Name: evolucion evolucion_id_especie_base_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.evolucion
    ADD CONSTRAINT evolucion_id_especie_base_fkey FOREIGN KEY (id_especie_base) REFERENCES hospital_pokemon.especie(id_especie) ON DELETE CASCADE;


--
-- Name: evolucion evolucion_id_especie_evol_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.evolucion
    ADD CONSTRAINT evolucion_id_especie_evol_fkey FOREIGN KEY (id_especie_evol) REFERENCES hospital_pokemon.especie(id_especie) ON DELETE CASCADE;


--
-- Name: historial_ocupacion historial_ocupacion_id_habitacion_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.historial_ocupacion
    ADD CONSTRAINT historial_ocupacion_id_habitacion_fkey FOREIGN KEY (id_habitacion) REFERENCES hospital_pokemon.habitacion(id_habitacion);


--
-- Name: historial_ocupacion historial_ocupacion_id_pokemon_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.historial_ocupacion
    ADD CONSTRAINT historial_ocupacion_id_pokemon_fkey FOREIGN KEY (id_pokemon) REFERENCES hospital_pokemon.pokemon(id_pokemon) ON DELETE CASCADE;


--
-- Name: pokemon pokemon_id_entrenador_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.pokemon
    ADD CONSTRAINT pokemon_id_entrenador_fkey FOREIGN KEY (id_entrenador) REFERENCES hospital_pokemon.entrenador(id_entrenador);


--
-- Name: pokemon pokemon_id_especie_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.pokemon
    ADD CONSTRAINT pokemon_id_especie_fkey FOREIGN KEY (id_especie) REFERENCES hospital_pokemon.especie(id_especie);


--
-- Name: tratamiento tratamiento_id_diagnostico_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.tratamiento
    ADD CONSTRAINT tratamiento_id_diagnostico_fkey FOREIGN KEY (id_diagnostico) REFERENCES hospital_pokemon.diagnostico(id_diagnostico);


--
-- Name: tratamiento_objeto tratamiento_objeto_id_objeto_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.tratamiento_objeto
    ADD CONSTRAINT tratamiento_objeto_id_objeto_fkey FOREIGN KEY (id_objeto) REFERENCES hospital_pokemon.objeto_medico(id_objeto) ON DELETE RESTRICT;


--
-- Name: tratamiento_objeto tratamiento_objeto_id_tratamiento_fkey; Type: FK CONSTRAINT; Schema: hospital_pokemon; Owner: postgres
--

ALTER TABLE ONLY hospital_pokemon.tratamiento_objeto
    ADD CONSTRAINT tratamiento_objeto_id_tratamiento_fkey FOREIGN KEY (id_tratamiento) REFERENCES hospital_pokemon.tratamiento(id_tratamiento) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict vi46XanKHMbbJQdcTGGH5jmgZ1F4kQUTfHL2X0gqozTOLfKCZEqKKKTuqf2cwsj

