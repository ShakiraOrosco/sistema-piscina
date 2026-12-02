--
-- PostgreSQL database dump
--

\restrict Lb0Q3KxC5Z5TGfPfDoNCBMhD7pS5dIXMjRFKTgaPgTBxajUaX0e5jO36K3Lo2qk

-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.12

-- Started on 2026-11-27 17:43:12 UTC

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
-- TOC entry 15 (class 2615 OID 17748)
-- Name: piscina_lstm3; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA piscina_lstm3;


--
-- TOC entry 136 (class 2615 OID 18588)
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public;


--
-- TOC entry 578 (class 1255 OID 18969)
-- Name: fn_auditar_cambios_tabla(); Type: FUNCTION; Schema: piscina_lstm3; Owner: -
--

CREATE FUNCTION piscina_lstm3.fn_auditar_cambios_tabla() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        INSERT INTO log_auditoria (id_usuario, modulo, accion, entidad, detalle, fecha_hora)
        VALUES (
            CASE WHEN to_jsonb(NEW) ? 'id_usuario' THEN (to_jsonb(NEW)->>'id_usuario')::INTEGER ELSE NULL END,
            TG_TABLE_NAME,
            'INSERT',
            TG_TABLE_NAME,
            to_jsonb(NEW),
            CURRENT_TIMESTAMP
        );
        RETURN NEW;
    ELSIF (TG_OP = 'UPDATE') THEN
        INSERT INTO log_auditoria (id_usuario, modulo, accion, entidad, detalle, fecha_hora)
        VALUES (
            CASE WHEN to_jsonb(NEW) ? 'id_usuario' THEN (to_jsonb(NEW)->>'id_usuario')::INTEGER ELSE NULL END,
            TG_TABLE_NAME,
            'UPDATE',
            TG_TABLE_NAME,
            jsonb_build_object('anterior', to_jsonb(OLD), 'nuevo', to_jsonb(NEW)),
            CURRENT_TIMESTAMP
        );
        RETURN NEW;
    ELSIF (TG_OP = 'DELETE') THEN
        INSERT INTO log_auditoria (id_usuario, modulo, accion, entidad, detalle, fecha_hora)
        VALUES (
            CASE WHEN to_jsonb(OLD) ? 'id_usuario' THEN (to_jsonb(OLD)->>'id_usuario')::INTEGER ELSE NULL END,
            TG_TABLE_NAME,
            'DELETE',
            TG_TABLE_NAME,
            to_jsonb(OLD),
            CURRENT_TIMESTAMP
        );
        RETURN OLD;
    END IF;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 424 (class 1259 OID 18001)
-- Name: aforo_camara; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.aforo_camara (
    id_registro integer NOT NULL,
    id_jornada integer NOT NULL,
    fecha_hora timestamp with time zone DEFAULT now() NOT NULL,
    cantidad_personas integer NOT NULL,
    id_dispositivo character varying(50) NOT NULL,
    creado_en timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT aforo_camara_cantidad_personas_check CHECK ((cantidad_personas >= 0))
);


--
-- TOC entry 423 (class 1259 OID 18000)
-- Name: aforo_camara_id_registro_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

CREATE SEQUENCE piscina_lstm3.aforo_camara_id_registro_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4420 (class 0 OID 0)
-- Dependencies: 423
-- Name: aforo_camara_id_registro_seq; Type: SEQUENCE OWNED BY; Schema: piscina_lstm3; Owner: -
--

ALTER SEQUENCE piscina_lstm3.aforo_camara_id_registro_seq OWNED BY piscina_lstm3.aforo_camara.id_registro;


--
-- TOC entry 464 (class 1259 OID 18909)
-- Name: aforo_manual; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.aforo_manual (
    id_registro integer NOT NULL,
    id_jornada integer NOT NULL,
    id_usuario integer,
    hora_entrada timestamp with time zone DEFAULT now() NOT NULL,
    cantidad_tarifa_15 integer DEFAULT 0 NOT NULL,
    cantidad_tarifa_20 integer DEFAULT 0 NOT NULL,
    total_personas integer GENERATED ALWAYS AS ((cantidad_tarifa_15 + cantidad_tarifa_20)) STORED,
    total_recaudado numeric(10,2) GENERATED ALWAYS AS (((cantidad_tarifa_15 * 15) + (cantidad_tarifa_20 * 20))) STORED,
    observaciones text,
    creado_en timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT aforo_manual_cantidad_tarifa_15_check CHECK ((cantidad_tarifa_15 >= 0)),
    CONSTRAINT aforo_manual_cantidad_tarifa_20_check CHECK ((cantidad_tarifa_20 >= 0))
);


--
-- TOC entry 463 (class 1259 OID 18908)
-- Name: aforo_manual_id_registro_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

CREATE SEQUENCE piscina_lstm3.aforo_manual_id_registro_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4421 (class 0 OID 0)
-- Dependencies: 463
-- Name: aforo_manual_id_registro_seq; Type: SEQUENCE OWNED BY; Schema: piscina_lstm3; Owner: -
--

ALTER SEQUENCE piscina_lstm3.aforo_manual_id_registro_seq OWNED BY piscina_lstm3.aforo_manual.id_registro;


--
-- TOC entry 416 (class 1259 OID 17870)
-- Name: dosificacion; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.dosificacion (
    id_dosificacion integer NOT NULL,
    id_jornada integer NOT NULL,
    aluminio_g numeric(10,2),
    cobre_g numeric(10,2),
    cloro_g numeric(10,2),
    sigla_metodo character varying(5) NOT NULL,
    sigla_estado character varying(5) NOT NULL,
    fecha_activacion timestamp with time zone,
    fecha_finalizacion timestamp with time zone,
    creado_en timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT dosificacion_aluminio_g_check CHECK ((aluminio_g >= (0)::numeric)),
    CONSTRAINT dosificacion_cloro_g_check CHECK ((cloro_g >= (0)::numeric)),
    CONSTRAINT dosificacion_cobre_g_check CHECK ((cobre_g >= (0)::numeric))
);


--
-- TOC entry 415 (class 1259 OID 17869)
-- Name: dosificacion_id_dosificacion_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

CREATE SEQUENCE piscina_lstm3.dosificacion_id_dosificacion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4422 (class 0 OID 0)
-- Dependencies: 415
-- Name: dosificacion_id_dosificacion_seq; Type: SEQUENCE OWNED BY; Schema: piscina_lstm3; Owner: -
--

ALTER SEQUENCE piscina_lstm3.dosificacion_id_dosificacion_seq OWNED BY piscina_lstm3.dosificacion.id_dosificacion;


--
-- TOC entry 470 (class 1259 OID 25418)
-- Name: dosificacion_parcial; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.dosificacion_parcial (
    id_parcial integer NOT NULL,
    id_jornada integer NOT NULL,
    fecha_hora timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    quimico character varying(50),
    cantidad_g numeric(10,2)
);


--
-- TOC entry 469 (class 1259 OID 25417)
-- Name: dosificacion_parcial_id_parcial_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

CREATE SEQUENCE piscina_lstm3.dosificacion_parcial_id_parcial_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4423 (class 0 OID 0)
-- Dependencies: 469
-- Name: dosificacion_parcial_id_parcial_seq; Type: SEQUENCE OWNED BY; Schema: piscina_lstm3; Owner: -
--

ALTER SEQUENCE piscina_lstm3.dosificacion_parcial_id_parcial_seq OWNED BY piscina_lstm3.dosificacion_parcial.id_parcial;


--
-- TOC entry 398 (class 1259 OID 17766)
-- Name: estado_dosificacion; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.estado_dosificacion (
    id_estado integer NOT NULL,
    nombre character varying(20) NOT NULL,
    sigla character varying(5) NOT NULL
);


--
-- TOC entry 397 (class 1259 OID 17765)
-- Name: estado_dosificacion_id_estado_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.estado_dosificacion ALTER COLUMN id_estado ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME piscina_lstm3.estado_dosificacion_id_estado_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 408 (class 1259 OID 17814)
-- Name: jornada; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.jornada (
    id_jornada integer NOT NULL,
    fecha date NOT NULL,
    observaciones text,
    creado_en timestamp with time zone DEFAULT now() NOT NULL
);


--
-- TOC entry 407 (class 1259 OID 17813)
-- Name: jornada_id_jornada_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

CREATE SEQUENCE piscina_lstm3.jornada_id_jornada_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4424 (class 0 OID 0)
-- Dependencies: 407
-- Name: jornada_id_jornada_seq; Type: SEQUENCE OWNED BY; Schema: piscina_lstm3; Owner: -
--

ALTER SEQUENCE piscina_lstm3.jornada_id_jornada_seq OWNED BY piscina_lstm3.jornada.id_jornada;


--
-- TOC entry 410 (class 1259 OID 17824)
-- Name: medicion; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.medicion (
    id_medicion integer NOT NULL,
    id_jornada integer NOT NULL,
    fecha_hora timestamp with time zone DEFAULT now() NOT NULL,
    ph numeric(4,2),
    turbidez numeric(6,2),
    temperatura numeric(5,2),
    CONSTRAINT medicion_ph_check CHECK (((ph >= (0)::numeric) AND (ph <= (14)::numeric))),
    CONSTRAINT medicion_turbidez_check CHECK ((turbidez >= (0)::numeric))
);


--
-- TOC entry 471 (class 1259 OID 25573)
-- Name: lecturas; Type: VIEW; Schema: piscina_lstm3; Owner: -
--

CREATE VIEW piscina_lstm3.lecturas AS
 SELECT id_medicion,
    id_jornada,
    fecha_hora,
    ph,
    turbidez,
    temperatura
   FROM piscina_lstm3.medicion;


--
-- TOC entry 426 (class 1259 OID 18018)
-- Name: log_auditoria; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.log_auditoria (
    id_log integer NOT NULL,
    id_usuario integer,
    modulo character varying(50) NOT NULL,
    accion character varying(50) NOT NULL,
    entidad character varying(50) NOT NULL,
    detalle jsonb,
    ip_origen character varying(45),
    fecha_hora timestamp with time zone DEFAULT now() NOT NULL
);


--
-- TOC entry 425 (class 1259 OID 18017)
-- Name: log_auditoria_id_log_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

CREATE SEQUENCE piscina_lstm3.log_auditoria_id_log_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4425 (class 0 OID 0)
-- Dependencies: 425
-- Name: log_auditoria_id_log_seq; Type: SEQUENCE OWNED BY; Schema: piscina_lstm3; Owner: -
--

ALTER SEQUENCE piscina_lstm3.log_auditoria_id_log_seq OWNED BY piscina_lstm3.log_auditoria.id_log;


--
-- TOC entry 409 (class 1259 OID 17823)
-- Name: medicion_id_medicion_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

CREATE SEQUENCE piscina_lstm3.medicion_id_medicion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4426 (class 0 OID 0)
-- Dependencies: 409
-- Name: medicion_id_medicion_seq; Type: SEQUENCE OWNED BY; Schema: piscina_lstm3; Owner: -
--

ALTER SEQUENCE piscina_lstm3.medicion_id_medicion_seq OWNED BY piscina_lstm3.medicion.id_medicion;


--
-- TOC entry 396 (class 1259 OID 17758)
-- Name: metodo_dosificacion; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.metodo_dosificacion (
    id_metodo integer NOT NULL,
    nombre character varying(20) NOT NULL,
    sigla character varying(5) NOT NULL
);


--
-- TOC entry 395 (class 1259 OID 17757)
-- Name: metodo_dosificacion_id_metodo_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.metodo_dosificacion ALTER COLUMN id_metodo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME piscina_lstm3.metodo_dosificacion_id_metodo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 422 (class 1259 OID 17936)
-- Name: movimiento_inventario; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.movimiento_inventario (
    id_movimiento integer NOT NULL,
    sigla_quimico character varying(5) NOT NULL,
    sigla_tipo_movimiento character varying(5) NOT NULL,
    sigla_origen character varying(5) NOT NULL,
    cantidad numeric(12,2) NOT NULL,
    stock_resultante numeric(12,2) NOT NULL,
    id_dosificacion integer,
    id_usuario integer,
    fecha_hora timestamp with time zone DEFAULT now() NOT NULL,
    observaciones text,
    CONSTRAINT movimiento_inventario_stock_resultante_check CHECK ((stock_resultante >= (0)::numeric))
);


--
-- TOC entry 421 (class 1259 OID 17935)
-- Name: movimiento_inventario_id_movimiento_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

CREATE SEQUENCE piscina_lstm3.movimiento_inventario_id_movimiento_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4427 (class 0 OID 0)
-- Dependencies: 421
-- Name: movimiento_inventario_id_movimiento_seq; Type: SEQUENCE OWNED BY; Schema: piscina_lstm3; Owner: -
--

ALTER SEQUENCE piscina_lstm3.movimiento_inventario_id_movimiento_seq OWNED BY piscina_lstm3.movimiento_inventario.id_movimiento;


--
-- TOC entry 404 (class 1259 OID 17790)
-- Name: origen_movimiento; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.origen_movimiento (
    id_origen integer NOT NULL,
    nombre character varying(20) NOT NULL,
    sigla character varying(5) NOT NULL
);


--
-- TOC entry 403 (class 1259 OID 17789)
-- Name: origen_movimiento_id_origen_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.origen_movimiento ALTER COLUMN id_origen ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME piscina_lstm3.origen_movimiento_id_origen_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 414 (class 1259 OID 17856)
-- Name: prediccion; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.prediccion (
    id_prediccion integer NOT NULL,
    id_jornada integer NOT NULL,
    aluminio_pred numeric(10,2),
    cobre_pred numeric(10,2),
    cloro_pred numeric(10,2),
    error_aluminio numeric(10,2),
    error_cobre numeric(10,2),
    error_cloro numeric(10,2),
    fecha_prediccion timestamp with time zone DEFAULT now() NOT NULL
);


--
-- TOC entry 413 (class 1259 OID 17855)
-- Name: prediccion_id_prediccion_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

CREATE SEQUENCE piscina_lstm3.prediccion_id_prediccion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4428 (class 0 OID 0)
-- Dependencies: 413
-- Name: prediccion_id_prediccion_seq; Type: SEQUENCE OWNED BY; Schema: piscina_lstm3; Owner: -
--

ALTER SEQUENCE piscina_lstm3.prediccion_id_prediccion_seq OWNED BY piscina_lstm3.prediccion.id_prediccion;


--
-- TOC entry 420 (class 1259 OID 17921)
-- Name: quimico; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.quimico (
    id_quimico integer NOT NULL,
    nombre character varying(100) NOT NULL,
    sigla character varying(5) NOT NULL,
    unidad_medida character varying(10) NOT NULL,
    stock_actual numeric(12,2) DEFAULT 0 NOT NULL,
    stock_minimo numeric(12,2) DEFAULT 0 NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    creado_en timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT quimico_stock_actual_check CHECK ((stock_actual >= (0)::numeric)),
    CONSTRAINT quimico_stock_minimo_check CHECK ((stock_minimo >= (0)::numeric))
);


--
-- TOC entry 419 (class 1259 OID 17920)
-- Name: quimico_id_quimico_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

CREATE SEQUENCE piscina_lstm3.quimico_id_quimico_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4429 (class 0 OID 0)
-- Dependencies: 419
-- Name: quimico_id_quimico_seq; Type: SEQUENCE OWNED BY; Schema: piscina_lstm3; Owner: -
--

ALTER SEQUENCE piscina_lstm3.quimico_id_quimico_seq OWNED BY piscina_lstm3.quimico.id_quimico;


--
-- TOC entry 412 (class 1259 OID 17841)
-- Name: resumen_diario; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.resumen_diario (
    id_resumen integer NOT NULL,
    id_jornada integer NOT NULL,
    promedio_ph numeric(4,2),
    max_ph numeric(4,2),
    min_ph numeric(4,2),
    promedio_turbidez numeric(6,2),
    max_turbidez numeric(6,2),
    promedio_temperatura numeric(5,2),
    total_personas integer,
    promedio_personas numeric(6,2),
    pico_personas integer,
    CONSTRAINT resumen_diario_pico_personas_check CHECK ((pico_personas >= 0)),
    CONSTRAINT resumen_diario_total_personas_check CHECK ((total_personas >= 0))
);


--
-- TOC entry 411 (class 1259 OID 17840)
-- Name: resumen_diario_id_resumen_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

CREATE SEQUENCE piscina_lstm3.resumen_diario_id_resumen_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4430 (class 0 OID 0)
-- Dependencies: 411
-- Name: resumen_diario_id_resumen_seq; Type: SEQUENCE OWNED BY; Schema: piscina_lstm3; Owner: -
--

ALTER SEQUENCE piscina_lstm3.resumen_diario_id_resumen_seq OWNED BY piscina_lstm3.resumen_diario.id_resumen;


--
-- TOC entry 394 (class 1259 OID 17750)
-- Name: rol_usuario; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.rol_usuario (
    id_rol integer NOT NULL,
    nombre character varying(30) NOT NULL,
    sigla character varying(5) NOT NULL
);


--
-- TOC entry 393 (class 1259 OID 17749)
-- Name: rol_usuario_id_rol_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.rol_usuario ALTER COLUMN id_rol ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME piscina_lstm3.rol_usuario_id_rol_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 418 (class 1259 OID 17899)
-- Name: senal_dosificacion; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.senal_dosificacion (
    id_senal integer NOT NULL,
    id_dosificacion integer NOT NULL,
    id_dispositivo character varying(50) NOT NULL,
    sigla_tipo_senal character varying(5) NOT NULL,
    fecha_hora timestamp with time zone DEFAULT now() NOT NULL,
    detalle text
);


--
-- TOC entry 417 (class 1259 OID 17898)
-- Name: senal_dosificacion_id_senal_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

CREATE SEQUENCE piscina_lstm3.senal_dosificacion_id_senal_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4431 (class 0 OID 0)
-- Dependencies: 417
-- Name: senal_dosificacion_id_senal_seq; Type: SEQUENCE OWNED BY; Schema: piscina_lstm3; Owner: -
--

ALTER SEQUENCE piscina_lstm3.senal_dosificacion_id_senal_seq OWNED BY piscina_lstm3.senal_dosificacion.id_senal;


--
-- TOC entry 402 (class 1259 OID 17782)
-- Name: tipo_movimiento_inventario; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.tipo_movimiento_inventario (
    id_tipo_movimiento integer NOT NULL,
    nombre character varying(20) NOT NULL,
    sigla character varying(5) NOT NULL
);


--
-- TOC entry 401 (class 1259 OID 17781)
-- Name: tipo_movimiento_inventario_id_tipo_movimiento_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.tipo_movimiento_inventario ALTER COLUMN id_tipo_movimiento ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME piscina_lstm3.tipo_movimiento_inventario_id_tipo_movimiento_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 400 (class 1259 OID 17774)
-- Name: tipo_senal; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.tipo_senal (
    id_tipo_senal integer NOT NULL,
    nombre character varying(20) NOT NULL,
    sigla character varying(5) NOT NULL
);


--
-- TOC entry 399 (class 1259 OID 17773)
-- Name: tipo_senal_id_tipo_senal_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.tipo_senal ALTER COLUMN id_tipo_senal ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME piscina_lstm3.tipo_senal_id_tipo_senal_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 406 (class 1259 OID 17798)
-- Name: usuario; Type: TABLE; Schema: piscina_lstm3; Owner: -
--

CREATE TABLE piscina_lstm3.usuario (
    id_usuario integer NOT NULL,
    nombre_completo character varying(100),
    correo character varying(100) NOT NULL,
    password character varying(255) NOT NULL,
    sigla_rol character varying(5) NOT NULL,
    fecha_registro timestamp with time zone DEFAULT now() NOT NULL,
    debe_cambiar_password boolean DEFAULT true NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    nombre character varying(60),
    primer_apellido character varying(60),
    segundo_apellido character varying(60),
    doble_factor_activo boolean DEFAULT false NOT NULL,
    codigo_2fa_hash text,
    codigo_2fa_expira timestamp with time zone
);


--
-- TOC entry 405 (class 1259 OID 17797)
-- Name: usuario_id_usuario_seq; Type: SEQUENCE; Schema: piscina_lstm3; Owner: -
--

CREATE SEQUENCE piscina_lstm3.usuario_id_usuario_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4432 (class 0 OID 0)
-- Dependencies: 405
-- Name: usuario_id_usuario_seq; Type: SEQUENCE OWNED BY; Schema: piscina_lstm3; Owner: -
--

ALTER SEQUENCE piscina_lstm3.usuario_id_usuario_seq OWNED BY piscina_lstm3.usuario.id_usuario;


--
-- TOC entry 460 (class 1259 OID 18841)
-- Name: aforo_camara; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.aforo_camara (
    id_registro integer NOT NULL,
    id_jornada integer NOT NULL,
    fecha_hora timestamp with time zone DEFAULT now() NOT NULL,
    cantidad_personas integer NOT NULL,
    id_dispositivo character varying(50) NOT NULL,
    creado_en timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT aforo_camara_cantidad_personas_check CHECK ((cantidad_personas >= 0))
);


--
-- TOC entry 459 (class 1259 OID 18840)
-- Name: aforo_camara_id_registro_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.aforo_camara_id_registro_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4433 (class 0 OID 0)
-- Dependencies: 459
-- Name: aforo_camara_id_registro_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.aforo_camara_id_registro_seq OWNED BY public.aforo_camara.id_registro;


--
-- TOC entry 458 (class 1259 OID 18817)
-- Name: aforo_manual; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.aforo_manual (
    id_registro integer NOT NULL,
    id_jornada integer NOT NULL,
    id_usuario integer NOT NULL,
    fecha date NOT NULL,
    hora_inicio time without time zone NOT NULL,
    hora_fin time without time zone NOT NULL,
    cantidad_personas integer NOT NULL,
    observaciones text,
    creado_en timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT aforo_manual_cantidad_personas_check CHECK ((cantidad_personas >= 0)),
    CONSTRAINT aforo_manual_check CHECK ((hora_fin > hora_inicio))
);


--
-- TOC entry 457 (class 1259 OID 18816)
-- Name: aforo_manual_id_registro_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.aforo_manual_id_registro_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4434 (class 0 OID 0)
-- Dependencies: 457
-- Name: aforo_manual_id_registro_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.aforo_manual_id_registro_seq OWNED BY public.aforo_manual.id_registro;


--
-- TOC entry 450 (class 1259 OID 18710)
-- Name: dosificacion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dosificacion (
    id_dosificacion integer NOT NULL,
    id_jornada integer NOT NULL,
    aluminio_g numeric(10,2),
    cobre_g numeric(10,2),
    cloro_g numeric(10,2),
    sigla_metodo character varying(5) NOT NULL,
    sigla_estado character varying(5) NOT NULL,
    fecha_activacion timestamp with time zone,
    fecha_finalizacion timestamp with time zone,
    creado_en timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT dosificacion_aluminio_g_check CHECK ((aluminio_g >= (0)::numeric)),
    CONSTRAINT dosificacion_cloro_g_check CHECK ((cloro_g >= (0)::numeric)),
    CONSTRAINT dosificacion_cobre_g_check CHECK ((cobre_g >= (0)::numeric))
);


--
-- TOC entry 449 (class 1259 OID 18709)
-- Name: dosificacion_id_dosificacion_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dosificacion_id_dosificacion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4435 (class 0 OID 0)
-- Dependencies: 449
-- Name: dosificacion_id_dosificacion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dosificacion_id_dosificacion_seq OWNED BY public.dosificacion.id_dosificacion;


--
-- TOC entry 432 (class 1259 OID 18606)
-- Name: estado_dosificacion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.estado_dosificacion (
    id_estado integer NOT NULL,
    nombre character varying(20) NOT NULL,
    sigla character varying(5) NOT NULL
);


--
-- TOC entry 431 (class 1259 OID 18605)
-- Name: estado_dosificacion_id_estado_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.estado_dosificacion ALTER COLUMN id_estado ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.estado_dosificacion_id_estado_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 442 (class 1259 OID 18654)
-- Name: jornada; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.jornada (
    id_jornada integer NOT NULL,
    fecha date NOT NULL,
    observaciones text,
    creado_en timestamp with time zone DEFAULT now() NOT NULL
);


--
-- TOC entry 441 (class 1259 OID 18653)
-- Name: jornada_id_jornada_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.jornada_id_jornada_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4436 (class 0 OID 0)
-- Dependencies: 441
-- Name: jornada_id_jornada_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.jornada_id_jornada_seq OWNED BY public.jornada.id_jornada;


--
-- TOC entry 462 (class 1259 OID 18858)
-- Name: log_auditoria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.log_auditoria (
    id_log integer NOT NULL,
    id_usuario integer,
    modulo character varying(50) NOT NULL,
    accion character varying(50) NOT NULL,
    entidad character varying(50) NOT NULL,
    detalle jsonb,
    ip_origen character varying(45),
    fecha_hora timestamp with time zone DEFAULT now() NOT NULL
);


--
-- TOC entry 461 (class 1259 OID 18857)
-- Name: log_auditoria_id_log_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.log_auditoria_id_log_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4437 (class 0 OID 0)
-- Dependencies: 461
-- Name: log_auditoria_id_log_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.log_auditoria_id_log_seq OWNED BY public.log_auditoria.id_log;


--
-- TOC entry 444 (class 1259 OID 18664)
-- Name: medicion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.medicion (
    id_medicion integer NOT NULL,
    id_jornada integer NOT NULL,
    fecha_hora timestamp with time zone DEFAULT now() NOT NULL,
    ph numeric(4,2),
    turbidez numeric(6,2),
    temperatura numeric(5,2),
    CONSTRAINT medicion_ph_check CHECK (((ph >= (0)::numeric) AND (ph <= (14)::numeric))),
    CONSTRAINT medicion_turbidez_check CHECK ((turbidez >= (0)::numeric))
);


--
-- TOC entry 443 (class 1259 OID 18663)
-- Name: medicion_id_medicion_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.medicion_id_medicion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4438 (class 0 OID 0)
-- Dependencies: 443
-- Name: medicion_id_medicion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.medicion_id_medicion_seq OWNED BY public.medicion.id_medicion;


--
-- TOC entry 430 (class 1259 OID 18598)
-- Name: metodo_dosificacion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.metodo_dosificacion (
    id_metodo integer NOT NULL,
    nombre character varying(20) NOT NULL,
    sigla character varying(5) NOT NULL
);


--
-- TOC entry 429 (class 1259 OID 18597)
-- Name: metodo_dosificacion_id_metodo_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.metodo_dosificacion ALTER COLUMN id_metodo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.metodo_dosificacion_id_metodo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 456 (class 1259 OID 18776)
-- Name: movimiento_inventario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.movimiento_inventario (
    id_movimiento integer NOT NULL,
    sigla_quimico character varying(5) NOT NULL,
    sigla_tipo_movimiento character varying(5) NOT NULL,
    sigla_origen character varying(5) NOT NULL,
    cantidad numeric(12,2) NOT NULL,
    stock_resultante numeric(12,2) NOT NULL,
    id_dosificacion integer,
    id_usuario integer,
    fecha_hora timestamp with time zone DEFAULT now() NOT NULL,
    observaciones text,
    CONSTRAINT movimiento_inventario_stock_resultante_check CHECK ((stock_resultante >= (0)::numeric))
);


--
-- TOC entry 455 (class 1259 OID 18775)
-- Name: movimiento_inventario_id_movimiento_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.movimiento_inventario_id_movimiento_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4439 (class 0 OID 0)
-- Dependencies: 455
-- Name: movimiento_inventario_id_movimiento_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.movimiento_inventario_id_movimiento_seq OWNED BY public.movimiento_inventario.id_movimiento;


--
-- TOC entry 438 (class 1259 OID 18630)
-- Name: origen_movimiento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.origen_movimiento (
    id_origen integer NOT NULL,
    nombre character varying(20) NOT NULL,
    sigla character varying(5) NOT NULL
);


--
-- TOC entry 437 (class 1259 OID 18629)
-- Name: origen_movimiento_id_origen_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.origen_movimiento ALTER COLUMN id_origen ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.origen_movimiento_id_origen_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 448 (class 1259 OID 18696)
-- Name: prediccion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prediccion (
    id_prediccion integer NOT NULL,
    id_jornada integer NOT NULL,
    aluminio_pred numeric(10,2),
    cobre_pred numeric(10,2),
    cloro_pred numeric(10,2),
    error_aluminio numeric(10,2),
    error_cobre numeric(10,2),
    error_cloro numeric(10,2),
    fecha_prediccion timestamp with time zone DEFAULT now() NOT NULL
);


--
-- TOC entry 447 (class 1259 OID 18695)
-- Name: prediccion_id_prediccion_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.prediccion_id_prediccion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4440 (class 0 OID 0)
-- Dependencies: 447
-- Name: prediccion_id_prediccion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.prediccion_id_prediccion_seq OWNED BY public.prediccion.id_prediccion;


--
-- TOC entry 454 (class 1259 OID 18761)
-- Name: quimico; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.quimico (
    id_quimico integer NOT NULL,
    nombre character varying(100) NOT NULL,
    sigla character varying(5) NOT NULL,
    unidad_medida character varying(10) NOT NULL,
    stock_actual numeric(12,2) DEFAULT 0 NOT NULL,
    stock_minimo numeric(12,2) DEFAULT 0 NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    creado_en timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT quimico_stock_actual_check CHECK ((stock_actual >= (0)::numeric)),
    CONSTRAINT quimico_stock_minimo_check CHECK ((stock_minimo >= (0)::numeric))
);


--
-- TOC entry 453 (class 1259 OID 18760)
-- Name: quimico_id_quimico_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.quimico_id_quimico_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4441 (class 0 OID 0)
-- Dependencies: 453
-- Name: quimico_id_quimico_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.quimico_id_quimico_seq OWNED BY public.quimico.id_quimico;


--
-- TOC entry 446 (class 1259 OID 18681)
-- Name: resumen_diario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.resumen_diario (
    id_resumen integer NOT NULL,
    id_jornada integer NOT NULL,
    promedio_ph numeric(4,2),
    max_ph numeric(4,2),
    min_ph numeric(4,2),
    promedio_turbidez numeric(6,2),
    max_turbidez numeric(6,2),
    promedio_temperatura numeric(5,2),
    total_personas integer,
    promedio_personas numeric(6,2),
    pico_personas integer,
    CONSTRAINT resumen_diario_pico_personas_check CHECK ((pico_personas >= 0)),
    CONSTRAINT resumen_diario_total_personas_check CHECK ((total_personas >= 0))
);


--
-- TOC entry 445 (class 1259 OID 18680)
-- Name: resumen_diario_id_resumen_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.resumen_diario_id_resumen_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4442 (class 0 OID 0)
-- Dependencies: 445
-- Name: resumen_diario_id_resumen_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.resumen_diario_id_resumen_seq OWNED BY public.resumen_diario.id_resumen;


--
-- TOC entry 428 (class 1259 OID 18590)
-- Name: rol_usuario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rol_usuario (
    id_rol integer NOT NULL,
    nombre character varying(30) NOT NULL,
    sigla character varying(5) NOT NULL
);


--
-- TOC entry 427 (class 1259 OID 18589)
-- Name: rol_usuario_id_rol_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.rol_usuario ALTER COLUMN id_rol ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.rol_usuario_id_rol_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 452 (class 1259 OID 18739)
-- Name: senal_dosificacion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.senal_dosificacion (
    id_senal integer NOT NULL,
    id_dosificacion integer NOT NULL,
    id_dispositivo character varying(50) NOT NULL,
    sigla_tipo_senal character varying(5) NOT NULL,
    fecha_hora timestamp with time zone DEFAULT now() NOT NULL,
    detalle text
);


--
-- TOC entry 451 (class 1259 OID 18738)
-- Name: senal_dosificacion_id_senal_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.senal_dosificacion_id_senal_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4443 (class 0 OID 0)
-- Dependencies: 451
-- Name: senal_dosificacion_id_senal_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.senal_dosificacion_id_senal_seq OWNED BY public.senal_dosificacion.id_senal;


--
-- TOC entry 436 (class 1259 OID 18622)
-- Name: tipo_movimiento_inventario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tipo_movimiento_inventario (
    id_tipo_movimiento integer NOT NULL,
    nombre character varying(20) NOT NULL,
    sigla character varying(5) NOT NULL
);


--
-- TOC entry 435 (class 1259 OID 18621)
-- Name: tipo_movimiento_inventario_id_tipo_movimiento_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tipo_movimiento_inventario ALTER COLUMN id_tipo_movimiento ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tipo_movimiento_inventario_id_tipo_movimiento_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 434 (class 1259 OID 18614)
-- Name: tipo_senal; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tipo_senal (
    id_tipo_senal integer NOT NULL,
    nombre character varying(20) NOT NULL,
    sigla character varying(5) NOT NULL
);


--
-- TOC entry 433 (class 1259 OID 18613)
-- Name: tipo_senal_id_tipo_senal_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tipo_senal ALTER COLUMN id_tipo_senal ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tipo_senal_id_tipo_senal_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 440 (class 1259 OID 18638)
-- Name: usuario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario (
    id_usuario integer NOT NULL,
    nombre character varying(100) NOT NULL,
    correo character varying(100) NOT NULL,
    password character varying(255) NOT NULL,
    sigla_rol character varying(5) NOT NULL,
    fecha_registro timestamp with time zone DEFAULT now() NOT NULL
);


--
-- TOC entry 439 (class 1259 OID 18637)
-- Name: usuario_id_usuario_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.usuario_id_usuario_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 4444 (class 0 OID 0)
-- Dependencies: 439
-- Name: usuario_id_usuario_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.usuario_id_usuario_seq OWNED BY public.usuario.id_usuario;


--
-- TOC entry 3898 (class 2604 OID 18004)
-- Name: aforo_camara id_registro; Type: DEFAULT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.aforo_camara ALTER COLUMN id_registro SET DEFAULT nextval('piscina_lstm3.aforo_camara_id_registro_seq'::regclass);


--
-- TOC entry 3930 (class 2604 OID 18912)
-- Name: aforo_manual id_registro; Type: DEFAULT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.aforo_manual ALTER COLUMN id_registro SET DEFAULT nextval('piscina_lstm3.aforo_manual_id_registro_seq'::regclass);


--
-- TOC entry 3887 (class 2604 OID 17873)
-- Name: dosificacion id_dosificacion; Type: DEFAULT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.dosificacion ALTER COLUMN id_dosificacion SET DEFAULT nextval('piscina_lstm3.dosificacion_id_dosificacion_seq'::regclass);


--
-- TOC entry 3937 (class 2604 OID 25421)
-- Name: dosificacion_parcial id_parcial; Type: DEFAULT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.dosificacion_parcial ALTER COLUMN id_parcial SET DEFAULT nextval('piscina_lstm3.dosificacion_parcial_id_parcial_seq'::regclass);


--
-- TOC entry 3880 (class 2604 OID 17817)
-- Name: jornada id_jornada; Type: DEFAULT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.jornada ALTER COLUMN id_jornada SET DEFAULT nextval('piscina_lstm3.jornada_id_jornada_seq'::regclass);


--
-- TOC entry 3901 (class 2604 OID 18021)
-- Name: log_auditoria id_log; Type: DEFAULT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.log_auditoria ALTER COLUMN id_log SET DEFAULT nextval('piscina_lstm3.log_auditoria_id_log_seq'::regclass);


--
-- TOC entry 3882 (class 2604 OID 17827)
-- Name: medicion id_medicion; Type: DEFAULT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.medicion ALTER COLUMN id_medicion SET DEFAULT nextval('piscina_lstm3.medicion_id_medicion_seq'::regclass);


--
-- TOC entry 3896 (class 2604 OID 17939)
-- Name: movimiento_inventario id_movimiento; Type: DEFAULT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.movimiento_inventario ALTER COLUMN id_movimiento SET DEFAULT nextval('piscina_lstm3.movimiento_inventario_id_movimiento_seq'::regclass);


--
-- TOC entry 3885 (class 2604 OID 17859)
-- Name: prediccion id_prediccion; Type: DEFAULT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.prediccion ALTER COLUMN id_prediccion SET DEFAULT nextval('piscina_lstm3.prediccion_id_prediccion_seq'::regclass);


--
-- TOC entry 3891 (class 2604 OID 17924)
-- Name: quimico id_quimico; Type: DEFAULT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.quimico ALTER COLUMN id_quimico SET DEFAULT nextval('piscina_lstm3.quimico_id_quimico_seq'::regclass);


--
-- TOC entry 3884 (class 2604 OID 17844)
-- Name: resumen_diario id_resumen; Type: DEFAULT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.resumen_diario ALTER COLUMN id_resumen SET DEFAULT nextval('piscina_lstm3.resumen_diario_id_resumen_seq'::regclass);


--
-- TOC entry 3889 (class 2604 OID 17902)
-- Name: senal_dosificacion id_senal; Type: DEFAULT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.senal_dosificacion ALTER COLUMN id_senal SET DEFAULT nextval('piscina_lstm3.senal_dosificacion_id_senal_seq'::regclass);


--
-- TOC entry 3875 (class 2604 OID 17801)
-- Name: usuario id_usuario; Type: DEFAULT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.usuario ALTER COLUMN id_usuario SET DEFAULT nextval('piscina_lstm3.usuario_id_usuario_seq'::regclass);


--
-- TOC entry 3925 (class 2604 OID 18844)
-- Name: aforo_camara id_registro; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aforo_camara ALTER COLUMN id_registro SET DEFAULT nextval('public.aforo_camara_id_registro_seq'::regclass);


--
-- TOC entry 3923 (class 2604 OID 18820)
-- Name: aforo_manual id_registro; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aforo_manual ALTER COLUMN id_registro SET DEFAULT nextval('public.aforo_manual_id_registro_seq'::regclass);


--
-- TOC entry 3912 (class 2604 OID 18713)
-- Name: dosificacion id_dosificacion; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dosificacion ALTER COLUMN id_dosificacion SET DEFAULT nextval('public.dosificacion_id_dosificacion_seq'::regclass);


--
-- TOC entry 3905 (class 2604 OID 18657)
-- Name: jornada id_jornada; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jornada ALTER COLUMN id_jornada SET DEFAULT nextval('public.jornada_id_jornada_seq'::regclass);


--
-- TOC entry 3928 (class 2604 OID 18861)
-- Name: log_auditoria id_log; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_auditoria ALTER COLUMN id_log SET DEFAULT nextval('public.log_auditoria_id_log_seq'::regclass);


--
-- TOC entry 3907 (class 2604 OID 18667)
-- Name: medicion id_medicion; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medicion ALTER COLUMN id_medicion SET DEFAULT nextval('public.medicion_id_medicion_seq'::regclass);


--
-- TOC entry 3921 (class 2604 OID 18779)
-- Name: movimiento_inventario id_movimiento; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimiento_inventario ALTER COLUMN id_movimiento SET DEFAULT nextval('public.movimiento_inventario_id_movimiento_seq'::regclass);


--
-- TOC entry 3910 (class 2604 OID 18699)
-- Name: prediccion id_prediccion; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prediccion ALTER COLUMN id_prediccion SET DEFAULT nextval('public.prediccion_id_prediccion_seq'::regclass);


--
-- TOC entry 3916 (class 2604 OID 18764)
-- Name: quimico id_quimico; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quimico ALTER COLUMN id_quimico SET DEFAULT nextval('public.quimico_id_quimico_seq'::regclass);


--
-- TOC entry 3909 (class 2604 OID 18684)
-- Name: resumen_diario id_resumen; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resumen_diario ALTER COLUMN id_resumen SET DEFAULT nextval('public.resumen_diario_id_resumen_seq'::regclass);


--
-- TOC entry 3914 (class 2604 OID 18742)
-- Name: senal_dosificacion id_senal; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.senal_dosificacion ALTER COLUMN id_senal SET DEFAULT nextval('public.senal_dosificacion_id_senal_seq'::regclass);


--
-- TOC entry 3903 (class 2604 OID 18641)
-- Name: usuario id_usuario; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario ALTER COLUMN id_usuario SET DEFAULT nextval('public.usuario_id_usuario_seq'::regclass);


--
-- TOC entry 4372 (class 0 OID 18001)
-- Dependencies: 424
-- Data for Name: aforo_camara; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.aforo_camara (id_registro, id_jornada, fecha_hora, cantidad_personas, id_dispositivo, creado_en) FROM stdin;
1	3	2026-09-16 06:58:59.319377+00	0	ESP32-CAM-PISCINA	2026-09-16 10:59:02.373205+00
2	3	2026-09-16 06:59:03.150433+00	0	ESP32-CAM-PISCINA	2026-09-16 10:59:05.815514+00
3	3	2026-09-16 06:59:16.081743+00	0	ESP32-CAM-PISCINA	2026-09-16 10:59:18.72803+00
4	3	2026-09-16 06:59:21.408287+00	0	ESP32-CAM-PISCINA	2026-09-16 10:59:24.090023+00
5	3	2026-09-16 06:59:30.544437+00	0	ESP32-CAM-PISCINA	2026-09-16 10:59:32.970211+00
6	3	2026-09-16 06:59:40.851638+00	0	ESP32-CAM-PISCINA	2026-09-16 10:59:43.60467+00
7	3	2026-09-16 06:59:44.113403+00	0	ESP32-CAM-PISCINA	2026-09-16 10:59:46.91809+00
8	3	2026-09-16 06:59:52.128155+00	0	ESP32-CAM-PISCINA	2026-09-16 10:59:53.701828+00
9	3	2026-09-16 06:59:53.769164+00	0	ESP32-CAM-PISCINA	2026-09-16 10:59:56.583578+00
10	3	2026-09-16 06:59:57.116113+00	0	ESP32-CAM-PISCINA	2026-09-16 10:59:59.888025+00
11	3	2026-09-16 07:00:07.546485+00	0	ESP32-CAM-PISCINA	2026-09-16 11:00:07.634514+00
12	3	2026-09-16 07:00:16.921522+00	0	ESP32-CAM-PISCINA	2026-09-16 11:00:19.681046+00
13	3	2026-09-16 07:00:20.490143+00	0	ESP32-CAM-PISCINA	2026-09-16 11:00:23.287284+00
14	3	2026-09-16 07:00:22.721355+00	0	ESP32-CAM-PISCINA	2026-09-16 11:00:25.493863+00
15	3	2026-09-16 07:00:26.97838+00	0	ESP32-CAM-PISCINA	2026-09-16 11:00:29.771298+00
16	3	2026-09-16 07:00:28.682162+00	0	ESP32-CAM-PISCINA	2026-09-16 11:00:31.483035+00
17	3	2026-09-16 07:00:36.932962+00	0	ESP32-CAM-PISCINA	2026-09-16 11:00:39.463376+00
18	3	2026-09-16 07:00:48.396892+00	0	ESP32-CAM-PISCINA	2026-09-16 11:00:49.182524+00
19	3	2026-09-16 07:02:27.229124+00	0	ESP32-CAM-PISCINA	2026-09-16 11:02:29.741945+00
20	3	2026-09-16 07:03:51.253694+00	0	ESP32-CAM-PISCINA	2026-09-16 11:03:53.714519+00
21	3	2026-09-16 07:04:01.36675+00	0	ESP32-CAM-PISCINA	2026-09-16 11:04:02.727782+00
22	3	2026-09-16 07:11:41.771503+00	0	ESP32-CAM-PISCINA	2026-09-16 11:11:44.501216+00
23	3	2026-09-16 07:11:49.504944+00	0	ESP32-CAM-PISCINA	2026-09-16 11:11:52.155838+00
24	3	2026-09-16 07:11:57.781569+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:00.423977+00
25	3	2026-09-16 07:11:59.84437+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:02.568765+00
26	3	2026-09-16 07:12:05.940321+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:08.737345+00
27	3	2026-09-16 07:12:09.704979+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:12.491786+00
28	3	2026-09-16 07:12:12.187538+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:14.767861+00
29	3	2026-09-16 07:12:14.56649+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:17.358788+00
30	3	2026-09-16 07:12:19.207743+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:21.910463+00
31	3	2026-09-16 07:12:23.119131+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:25.816039+00
32	3	2026-09-16 07:12:27.692914+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:30.23735+00
33	3	2026-09-16 07:12:40.885322+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:43.478525+00
34	3	2026-09-16 07:12:43.096128+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:45.822794+00
35	3	2026-09-16 07:12:45.629273+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:48.289163+00
36	3	2026-09-16 07:12:47.946767+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:50.628933+00
37	3	2026-09-16 07:12:50.910867+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:53.632762+00
38	3	2026-09-16 07:12:55.293097+00	0	ESP32-CAM-PISCINA	2026-09-16 11:12:57.989967+00
39	3	2026-09-16 07:13:00.086649+00	0	ESP32-CAM-PISCINA	2026-09-16 11:13:02.856962+00
40	3	2026-09-16 07:13:04.598958+00	0	ESP32-CAM-PISCINA	2026-09-16 11:13:07.237632+00
41	3	2026-09-16 07:13:09.424891+00	0	ESP32-CAM-PISCINA	2026-09-16 11:13:12.140306+00
42	3	2026-09-16 07:13:13.897577+00	0	ESP32-CAM-PISCINA	2026-09-16 11:13:16.547965+00
43	3	2026-09-16 07:13:18.934301+00	0	ESP32-CAM-PISCINA	2026-09-16 11:13:21.726469+00
44	3	2026-09-16 07:13:23.554124+00	0	ESP32-CAM-PISCINA	2026-09-16 11:13:26.346346+00
45	3	2026-09-16 07:13:28.219391+00	0	ESP32-CAM-PISCINA	2026-09-16 11:13:31.009683+00
46	3	2026-09-16 07:13:39.083287+00	0	ESP32-CAM-PISCINA	2026-09-16 11:13:41.863103+00
47	3	2026-09-16 07:13:44.159579+00	0	ESP32-CAM-PISCINA	2026-09-16 11:13:46.749456+00
48	3	2026-09-16 07:13:46.530509+00	0	ESP32-CAM-PISCINA	2026-09-16 11:13:49.335479+00
49	3	2026-09-16 07:13:48.738546+00	0	ESP32-CAM-PISCINA	2026-09-16 11:13:51.470654+00
50	3	2026-09-16 07:13:51.434216+00	0	ESP32-CAM-PISCINA	2026-09-16 11:13:54.098557+00
51	3	2026-09-16 07:13:54.980996+00	0	ESP32-CAM-PISCINA	2026-09-16 11:13:57.66087+00
52	3	2026-09-16 07:13:59.449165+00	0	ESP32-CAM-PISCINA	2026-09-16 11:14:02.183898+00
53	3	2026-09-16 07:14:03.404318+00	0	ESP32-CAM-PISCINA	2026-09-16 11:14:06.124855+00
54	3	2026-09-16 07:14:09.299698+00	0	ESP32-CAM-PISCINA	2026-09-16 11:14:11.918011+00
55	3	2026-09-16 07:14:13.681397+00	0	ESP32-CAM-PISCINA	2026-09-16 11:14:16.389343+00
56	3	2026-09-16 07:14:18.735591+00	0	ESP32-CAM-PISCINA	2026-09-16 11:14:21.381389+00
57	3	2026-09-16 07:14:23.142293+00	0	ESP32-CAM-PISCINA	2026-09-16 11:14:25.735109+00
58	3	2026-09-16 07:14:27.574875+00	0	ESP32-CAM-PISCINA	2026-09-16 11:14:30.372827+00
59	3	2026-09-16 07:14:40.228469+00	0	ESP32-CAM-PISCINA	2026-09-16 11:14:42.988016+00
60	3	2026-09-16 07:14:42.835042+00	0	ESP32-CAM-PISCINA	2026-09-16 11:14:45.553529+00
61	3	2026-09-16 07:14:45.133124+00	0	ESP32-CAM-PISCINA	2026-09-16 11:14:47.775135+00
62	3	2026-09-16 07:14:47.519965+00	0	ESP32-CAM-PISCINA	2026-09-16 11:14:50.10685+00
63	3	2026-09-16 07:14:51.281652+00	0	ESP32-CAM-PISCINA	2026-09-16 11:14:54.01298+00
64	3	2026-09-16 07:14:55.58866+00	0	ESP32-CAM-PISCINA	2026-09-16 11:14:58.287771+00
65	3	2026-09-16 07:15:00.499626+00	0	ESP32-CAM-PISCINA	2026-09-16 11:15:03.209117+00
66	3	2026-09-16 07:15:04.382256+00	0	ESP32-CAM-PISCINA	2026-09-16 11:15:07.15373+00
67	3	2026-09-16 07:15:09.362315+00	0	ESP32-CAM-PISCINA	2026-09-16 11:15:11.814159+00
68	3	2026-09-16 07:15:14.615579+00	0	ESP32-CAM-PISCINA	2026-09-16 11:15:17.235409+00
69	3	2026-09-16 07:15:19.035114+00	0	ESP32-CAM-PISCINA	2026-09-16 11:15:21.587256+00
70	3	2026-09-16 07:15:23.681451+00	0	ESP32-CAM-PISCINA	2026-09-16 11:15:26.453347+00
71	3	2026-09-16 07:15:27.582587+00	0	ESP32-CAM-PISCINA	2026-09-16 11:15:30.295193+00
72	3	2026-09-16 07:15:46.340556+00	0	ESP32-CAM-PISCINA	2026-09-16 11:15:49.034087+00
73	3	2026-09-16 07:15:48.829361+00	0	ESP32-CAM-PISCINA	2026-09-16 11:15:51.6053+00
74	3	2026-09-16 07:15:59.164975+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:01.928288+00
75	3	2026-09-16 07:16:03.183026+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:05.87478+00
76	3	2026-09-16 07:16:07.997339+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:10.638301+00
77	3	2026-09-16 07:16:11.872405+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:14.431889+00
78	3	2026-09-16 07:16:16.253578+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:19.044686+00
79	3	2026-09-16 07:16:20.299817+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:22.93194+00
80	3	2026-09-16 07:16:24.660229+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:27.418138+00
81	3	2026-09-16 07:16:28.902799+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:31.628494+00
82	3	2026-09-16 07:16:41.320777+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:43.868617+00
83	3	2026-09-16 07:16:44.32019+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:46.766986+00
84	3	2026-09-16 07:16:46.756632+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:49.54858+00
85	3	2026-09-16 07:16:49.46936+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:52.046322+00
86	3	2026-09-16 07:16:52.355259+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:55.084199+00
87	3	2026-09-16 07:16:54.969+00	0	ESP32-CAM-PISCINA	2026-09-16 11:16:57.738432+00
88	3	2026-09-16 07:16:59.355266+00	0	ESP32-CAM-PISCINA	2026-09-16 11:17:02.028294+00
89	3	2026-09-16 07:17:03.106641+00	0	ESP32-CAM-PISCINA	2026-09-16 11:17:05.43028+00
90	3	2026-09-16 07:17:07.704778+00	0	ESP32-CAM-PISCINA	2026-09-16 11:17:10.496458+00
91	3	2026-09-16 07:17:12.479324+00	0	ESP32-CAM-PISCINA	2026-09-16 11:17:14.583293+00
92	3	2026-09-16 07:17:16.821328+00	0	ESP32-CAM-PISCINA	2026-09-16 11:17:19.512939+00
93	3	2026-09-16 07:17:20.588221+00	0	ESP32-CAM-PISCINA	2026-09-16 11:17:23.086585+00
94	3	2026-09-16 07:17:25.246475+00	0	ESP32-CAM-PISCINA	2026-09-16 11:17:27.905723+00
95	3	2026-09-16 07:17:29.375556+00	0	ESP32-CAM-PISCINA	2026-09-16 11:17:32.092039+00
96	3	2026-09-16 07:17:44.419393+00	0	ESP32-CAM-PISCINA	2026-09-16 11:17:47.204566+00
97	3	2026-09-16 07:17:47.815845+00	0	ESP32-CAM-PISCINA	2026-09-16 11:17:50.454621+00
98	3	2026-09-16 07:17:50.950849+00	0	ESP32-CAM-PISCINA	2026-09-16 11:17:53.677285+00
99	3	2026-09-16 07:17:54.39942+00	0	ESP32-CAM-PISCINA	2026-09-16 11:17:57.122431+00
100	3	2026-09-16 07:17:58.815312+00	0	ESP32-CAM-PISCINA	2026-09-16 11:18:01.240779+00
101	3	2026-09-16 07:18:00.782759+00	0	ESP32-CAM-PISCINA	2026-09-16 11:18:03.503446+00
102	3	2026-09-16 07:18:03.369996+00	0	ESP32-CAM-PISCINA	2026-09-16 11:18:05.927829+00
103	3	2026-09-16 07:18:06.497237+00	0	ESP32-CAM-PISCINA	2026-09-16 11:18:09.219871+00
104	3	2026-09-16 07:18:09.619245+00	0	ESP32-CAM-PISCINA	2026-09-16 11:18:12.325967+00
105	3	2026-09-16 07:18:12.331406+00	0	ESP32-CAM-PISCINA	2026-09-16 11:18:15.145077+00
106	3	2026-09-16 07:18:15.62455+00	0	ESP32-CAM-PISCINA	2026-09-16 11:18:18.269987+00
107	3	2026-09-16 07:18:18.599977+00	0	ESP32-CAM-PISCINA	2026-09-16 11:18:21.322178+00
108	3	2026-09-16 07:18:21.848933+00	0	ESP32-CAM-PISCINA	2026-09-16 11:18:24.533297+00
109	3	2026-09-16 07:18:25.175048+00	0	ESP32-CAM-PISCINA	2026-09-16 11:18:27.783394+00
110	3	2026-09-16 07:18:27.812702+00	0	ESP32-CAM-PISCINA	2026-09-16 11:18:30.577363+00
111	3	2026-09-16 07:19:53.31163+00	0	ESP32-CAM-PISCINA	2026-09-16 11:19:56.040406+00
112	3	2026-09-16 07:19:57.0007+00	0	ESP32-CAM-PISCINA	2026-09-16 11:19:59.677769+00
113	3	2026-09-16 07:19:59.630807+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:02.373608+00
114	3	2026-09-16 07:20:03.646676+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:05.965397+00
115	3	2026-09-16 07:20:06.096888+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:08.773548+00
116	3	2026-09-16 07:20:09.188736+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:11.651718+00
117	3	2026-09-16 07:20:12.39516+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:15.189297+00
118	3	2026-09-16 07:20:15.561156+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:18.314325+00
119	3	2026-09-16 07:20:18.484584+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:21.263296+00
120	3	2026-09-16 07:20:21.591345+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:24.391346+00
121	3	2026-09-16 07:20:24.790858+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:27.511666+00
122	3	2026-09-16 07:20:27.737507+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:30.417023+00
123	3	2026-09-16 07:20:31.23555+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:33.930671+00
124	3	2026-09-16 07:20:33.901848+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:36.69989+00
125	3	2026-09-16 07:20:37.592238+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:40.380972+00
126	3	2026-09-16 07:20:40.544212+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:43.225318+00
127	3	2026-09-16 07:20:43.300163+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:46.021906+00
128	3	2026-09-16 07:20:46.916295+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:49.616168+00
129	3	2026-09-16 07:20:49.858482+00	0	ESP32-CAM-PISCINA	2026-09-16 11:20:52.650118+00
130	3	2026-09-16 07:21:09.73384+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:12.297546+00
131	3	2026-09-16 07:21:12.942985+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:15.651584+00
132	3	2026-09-16 07:21:16.157892+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:18.778922+00
133	3	2026-09-16 07:21:18.869773+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:21.626342+00
134	3	2026-09-16 07:21:22.091842+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:24.880735+00
135	3	2026-09-16 07:21:25.003922+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:27.808807+00
136	3	2026-09-16 07:21:28.745689+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:31.402167+00
137	3	2026-09-16 07:21:31.544767+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:34.344799+00
138	3	2026-09-16 07:21:34.685543+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:37.266258+00
139	3	2026-09-16 07:21:37.908466+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:40.698993+00
140	3	2026-09-16 07:21:40.704971+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:43.493676+00
141	3	2026-09-16 07:21:44.355292+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:47.125527+00
142	3	2026-09-16 07:21:48.110514+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:50.821997+00
143	3	2026-09-16 07:21:49.96687+00	1	ESP32-CAM-PISCINA	2026-09-16 11:21:52.769236+00
144	3	2026-09-16 07:22:00.477773+00	1	ESP32-CAM-PISCINA	2026-09-16 11:22:03.205785+00
145	3	2026-09-16 07:22:05.721248+00	1	ESP32-CAM-PISCINA	2026-09-16 11:22:08.176839+00
146	3	2026-09-16 07:22:11.484149+00	1	ESP32-CAM-PISCINA	2026-09-16 11:22:13.996899+00
147	3	2026-09-16 07:22:14.346217+00	1	ESP32-CAM-PISCINA	2026-09-16 11:22:16.83422+00
148	3	2026-09-16 07:22:22.244466+00	1	ESP32-CAM-PISCINA	2026-09-16 11:22:25.014415+00
149	3	2026-09-16 07:22:24.816719+00	1	ESP32-CAM-PISCINA	2026-09-16 11:22:27.497319+00
150	3	2026-09-16 07:22:30.650858+00	1	ESP32-CAM-PISCINA	2026-09-16 11:22:33.336115+00
151	3	2026-09-16 07:22:32.872795+00	1	ESP32-CAM-PISCINA	2026-09-16 11:22:35.514849+00
152	3	2026-09-16 16:55:04.059271+00	0	ESP32-CAM-PISCINA	2026-09-16 20:55:06.635309+00
153	3	2026-09-16 16:55:07.123673+00	0	ESP32-CAM-PISCINA	2026-09-16 20:55:09.753099+00
154	3	2026-09-16 16:55:10.262366+00	0	ESP32-CAM-PISCINA	2026-09-16 20:55:12.874612+00
155	3	2026-09-16 16:55:13.304959+00	0	ESP32-CAM-PISCINA	2026-09-16 20:55:15.939538+00
156	3	2026-09-16 16:55:16.378934+00	0	ESP32-CAM-PISCINA	2026-09-16 20:55:19.005243+00
157	3	2026-09-16 16:55:19.508884+00	0	ESP32-CAM-PISCINA	2026-09-16 20:55:22.122121+00
158	3	2026-09-16 16:55:22.522295+00	0	ESP32-CAM-PISCINA	2026-09-16 20:55:25.159909+00
159	3	2026-09-16 16:55:25.638376+00	0	ESP32-CAM-PISCINA	2026-09-16 20:55:28.251143+00
160	3	2026-09-16 16:55:28.721584+00	0	ESP32-CAM-PISCINA	2026-09-16 20:55:31.344362+00
161	3	2026-09-16 16:55:31.838183+00	0	ESP32-CAM-PISCINA	2026-09-16 20:55:34.455892+00
162	3	2026-09-16 16:55:34.861058+00	0	ESP32-CAM-PISCINA	2026-09-16 20:55:37.478287+00
163	3	2026-09-16 16:55:38.006512+00	0	ESP32-CAM-PISCINA	2026-09-16 20:55:40.635604+00
164	3	2026-09-16 16:56:48.689128+00	5	ESP32-CAM-PISCINA	2026-09-16 20:56:51.27228+00
165	3	2026-09-16 16:56:51.885656+00	5	ESP32-CAM-PISCINA	2026-09-16 20:56:54.47747+00
166	3	2026-09-16 16:56:55.152024+00	5	ESP32-CAM-PISCINA	2026-09-16 20:56:57.748034+00
167	3	2026-09-16 16:56:58.576624+00	6	ESP32-CAM-PISCINA	2026-09-16 20:57:01.186413+00
168	3	2026-09-16 16:57:01.810048+00	5	ESP32-CAM-PISCINA	2026-09-16 20:57:04.426063+00
169	3	2026-09-16 16:57:07.286796+00	5	ESP32-CAM-PISCINA	2026-09-16 20:57:09.909254+00
170	3	2026-09-16 16:57:12.077491+00	5	ESP32-CAM-PISCINA	2026-09-16 20:57:14.706126+00
171	3	2026-09-16 16:57:15.532625+00	6	ESP32-CAM-PISCINA	2026-09-16 20:57:18.154439+00
172	3	2026-09-16 16:57:18.610368+00	1	ESP32-CAM-PISCINA	2026-09-16 20:57:21.23479+00
173	3	2026-09-16 16:58:57.80399+00	2	ESP32-CAM-PISCINA	2026-09-16 20:59:00.405109+00
174	3	2026-09-16 16:59:01.078866+00	2	ESP32-CAM-PISCINA	2026-09-16 20:59:03.666947+00
175	3	2026-09-16 16:59:04.234687+00	2	ESP32-CAM-PISCINA	2026-09-16 20:59:06.850298+00
176	3	2026-09-16 16:59:07.70625+00	2	ESP32-CAM-PISCINA	2026-09-16 20:59:10.244377+00
177	3	2026-09-16 16:59:10.853126+00	2	ESP32-CAM-PISCINA	2026-09-16 20:59:13.484019+00
178	3	2026-09-16 16:59:14.126713+00	2	ESP32-CAM-PISCINA	2026-09-16 20:59:16.755116+00
179	3	2026-09-16 16:59:17.74392+00	2	ESP32-CAM-PISCINA	2026-09-16 20:59:20.271858+00
180	3	2026-09-16 16:59:20.746083+00	2	ESP32-CAM-PISCINA	2026-09-16 20:59:23.362891+00
181	3	2026-09-16 16:59:24.113245+00	2	ESP32-CAM-PISCINA	2026-09-16 20:59:26.69283+00
182	3	2026-09-16 17:01:16.034648+00	5	ESP32-CAM-PISCINA	2026-09-16 21:01:18.465022+00
183	3	2026-09-16 17:01:19.951594+00	6	ESP32-CAM-PISCINA	2026-09-16 21:01:22.289227+00
184	3	2026-09-16 17:01:23.818375+00	6	ESP32-CAM-PISCINA	2026-09-16 21:01:26.127656+00
185	3	2026-09-16 17:01:27.127404+00	7	ESP32-CAM-PISCINA	2026-09-16 21:01:29.704305+00
186	3	2026-09-16 17:01:30.710618+00	3	ESP32-CAM-PISCINA	2026-09-16 21:01:33.185426+00
187	3	2026-09-16 17:01:35.001729+00	4	ESP32-CAM-PISCINA	2026-09-16 21:01:37.125136+00
188	3	2026-09-16 17:01:37.862045+00	4	ESP32-CAM-PISCINA	2026-09-16 21:01:40.387644+00
189	3	2026-09-16 17:01:41.564796+00	5	ESP32-CAM-PISCINA	2026-09-16 21:01:44.028172+00
190	3	2026-09-16 17:01:44.828574+00	4	ESP32-CAM-PISCINA	2026-09-16 21:01:47.329056+00
191	3	2026-09-16 17:01:48.288722+00	7	ESP32-CAM-PISCINA	2026-09-16 21:01:50.861916+00
192	3	2026-09-16 17:01:52.004342+00	7	ESP32-CAM-PISCINA	2026-09-16 21:01:54.428241+00
193	3	2026-09-16 17:01:56.06077+00	4	ESP32-CAM-PISCINA	2026-09-16 21:01:58.471679+00
194	3	2026-09-16 17:01:59.169389+00	6	ESP32-CAM-PISCINA	2026-09-16 21:02:01.75444+00
195	3	2026-09-16 17:02:02.927169+00	6	ESP32-CAM-PISCINA	2026-09-16 21:02:05.303119+00
196	3	2026-09-16 17:02:06.742089+00	6	ESP32-CAM-PISCINA	2026-09-16 21:02:09.281582+00
197	3	2026-09-16 17:02:09.856833+00	5	ESP32-CAM-PISCINA	2026-09-16 21:02:12.453168+00
198	3	2026-09-16 17:02:13.330849+00	5	ESP32-CAM-PISCINA	2026-09-16 21:02:15.927773+00
199	3	2026-09-16 17:02:16.719573+00	6	ESP32-CAM-PISCINA	2026-09-16 21:02:19.297869+00
200	3	2026-09-16 17:02:19.893381+00	5	ESP32-CAM-PISCINA	2026-09-16 21:02:22.496695+00
201	3	2026-09-16 17:02:23.172795+00	4	ESP32-CAM-PISCINA	2026-09-16 21:02:25.786689+00
202	3	2026-09-16 17:02:26.728844+00	5	ESP32-CAM-PISCINA	2026-09-16 21:02:29.28165+00
203	3	2026-09-16 17:02:30.971053+00	3	ESP32-CAM-PISCINA	2026-09-16 21:02:33.515303+00
204	3	2026-09-16 17:02:36.304505+00	6	ESP32-CAM-PISCINA	2026-09-16 21:02:38.707309+00
205	3	2026-09-16 17:02:41.517838+00	5	ESP32-CAM-PISCINA	2026-09-16 21:02:43.478909+00
206	3	2026-09-16 17:02:44.385743+00	6	ESP32-CAM-PISCINA	2026-09-16 21:02:46.673352+00
207	3	2026-09-16 17:02:47.605987+00	4	ESP32-CAM-PISCINA	2026-09-16 21:02:50.135304+00
208	3	2026-09-16 17:02:52.066143+00	7	ESP32-CAM-PISCINA	2026-09-16 21:02:54.590949+00
209	3	2026-09-16 17:02:54.866854+00	6	ESP32-CAM-PISCINA	2026-09-16 21:02:57.400951+00
210	3	2026-09-16 17:02:58.333543+00	4	ESP32-CAM-PISCINA	2026-09-16 21:03:00.947914+00
211	3	2026-09-16 17:03:02.332803+00	5	ESP32-CAM-PISCINA	2026-09-16 21:03:04.886636+00
212	3	2026-09-16 17:03:53.448947+00	11	ESP32-CAM-PISCINA	2026-09-16 21:03:56.055181+00
213	3	2026-09-16 17:03:57.016886+00	10	ESP32-CAM-PISCINA	2026-09-16 21:03:59.616786+00
214	3	2026-09-16 17:04:00.284503+00	11	ESP32-CAM-PISCINA	2026-09-16 21:04:02.898932+00
215	3	2026-09-16 17:04:03.421241+00	8	ESP32-CAM-PISCINA	2026-09-16 21:04:06.034479+00
216	3	2026-09-16 17:04:07.051566+00	10	ESP32-CAM-PISCINA	2026-09-16 21:04:09.604161+00
217	3	2026-09-16 17:04:10.256967+00	9	ESP32-CAM-PISCINA	2026-09-16 21:04:12.803055+00
218	3	2026-09-16 17:04:13.48768+00	10	ESP32-CAM-PISCINA	2026-09-16 21:04:16.08522+00
219	3	2026-09-16 17:04:16.7135+00	9	ESP32-CAM-PISCINA	2026-09-16 21:04:19.333656+00
220	3	2026-09-16 17:04:25.55959+00	10	ESP32-CAM-PISCINA	2026-09-16 21:04:28.150009+00
221	3	2026-09-16 17:04:31.62307+00	9	ESP32-CAM-PISCINA	2026-09-16 21:04:34.237719+00
222	3	2026-09-16 17:04:33.329275+00	10	ESP32-CAM-PISCINA	2026-09-16 21:04:35.955934+00
223	3	2026-09-16 17:04:37.558627+00	11	ESP32-CAM-PISCINA	2026-09-16 21:04:40.022437+00
224	3	2026-09-16 17:04:39.250762+00	7	ESP32-CAM-PISCINA	2026-09-16 21:04:41.879762+00
225	3	2026-09-16 17:04:44.342701+00	7	ESP32-CAM-PISCINA	2026-09-16 21:04:46.456807+00
226	3	2026-09-16 17:04:50.26959+00	8	ESP32-CAM-PISCINA	2026-09-16 21:04:52.890174+00
227	3	2026-09-16 17:04:52.244828+00	10	ESP32-CAM-PISCINA	2026-09-16 21:04:54.859029+00
228	3	2026-09-16 17:04:56.427016+00	8	ESP32-CAM-PISCINA	2026-09-16 21:04:58.980603+00
229	3	2026-09-16 17:05:03.706963+00	11	ESP32-CAM-PISCINA	2026-09-16 21:05:06.280445+00
230	3	2026-09-16 17:05:05.836534+00	10	ESP32-CAM-PISCINA	2026-09-16 21:05:08.415542+00
231	3	2026-09-16 17:05:09.249994+00	8	ESP32-CAM-PISCINA	2026-09-16 21:05:11.862711+00
232	3	2026-09-16 17:05:11.139575+00	9	ESP32-CAM-PISCINA	2026-09-16 21:05:13.639315+00
233	3	2026-09-16 17:05:15.379669+00	1	ESP32-CAM-PISCINA	2026-09-16 21:05:17.819803+00
234	3	2026-09-16 17:05:20.15537+00	1	ESP32-CAM-PISCINA	2026-09-16 21:05:22.771292+00
235	3	2026-09-16 17:05:42.967584+00	8	ESP32-CAM-PISCINA	2026-09-16 21:05:42.459059+00
236	3	2026-09-16 17:06:04.088784+00	9	ESP32-CAM-PISCINA	2026-09-16 21:06:06.53494+00
237	3	2026-09-16 17:06:07.853431+00	8	ESP32-CAM-PISCINA	2026-09-16 21:06:10.431307+00
238	3	2026-09-16 17:06:09.84954+00	8	ESP32-CAM-PISCINA	2026-09-16 21:06:12.449776+00
239	3	2026-09-16 17:06:11.866579+00	8	ESP32-CAM-PISCINA	2026-09-16 21:06:14.474083+00
240	3	2026-09-16 17:06:13.930046+00	8	ESP32-CAM-PISCINA	2026-09-16 21:06:16.399871+00
241	3	2026-09-16 17:06:21.368461+00	8	ESP32-CAM-PISCINA	2026-09-16 21:06:23.946445+00
242	3	2026-09-16 17:06:23.375225+00	9	ESP32-CAM-PISCINA	2026-09-16 21:06:25.88238+00
243	3	2026-09-16 17:06:28.332816+00	8	ESP32-CAM-PISCINA	2026-09-16 21:06:30.648368+00
244	3	2026-09-16 17:06:30.776095+00	10	ESP32-CAM-PISCINA	2026-09-16 21:06:33.372153+00
245	3	2026-09-16 17:06:32.879017+00	7	ESP32-CAM-PISCINA	2026-09-16 21:06:35.450051+00
246	3	2026-09-16 17:06:40.863274+00	8	ESP32-CAM-PISCINA	2026-09-16 21:06:43.394642+00
247	3	2026-09-16 17:06:44.480813+00	9	ESP32-CAM-PISCINA	2026-09-16 21:06:46.955034+00
248	3	2026-09-16 17:06:51.23506+00	9	ESP32-CAM-PISCINA	2026-09-16 21:06:53.604282+00
249	3	2026-09-16 17:07:04.423822+00	7	ESP32-CAM-PISCINA	2026-09-16 21:07:05.57661+00
250	3	2026-09-16 17:07:13.692045+00	8	ESP32-CAM-PISCINA	2026-09-16 21:07:15.894688+00
251	3	2026-09-16 17:07:17.197353+00	9	ESP32-CAM-PISCINA	2026-09-16 21:07:19.338818+00
252	3	2026-09-16 17:07:20.477612+00	7	ESP32-CAM-PISCINA	2026-09-16 21:07:22.940863+00
253	3	2026-09-16 17:07:24.450375+00	10	ESP32-CAM-PISCINA	2026-09-16 21:07:26.15823+00
254	3	2026-09-16 17:07:27.731236+00	6	ESP32-CAM-PISCINA	2026-09-16 21:07:30.308619+00
255	3	2026-09-16 17:07:35.226762+00	9	ESP32-CAM-PISCINA	2026-09-16 21:07:37.584972+00
256	3	2026-09-16 17:07:42.563354+00	7	ESP32-CAM-PISCINA	2026-09-16 21:07:44.968419+00
257	3	2026-09-16 17:07:51.178491+00	12	ESP32-CAM-PISCINA	2026-09-16 21:07:53.607624+00
258	3	2026-09-16 17:07:53.89249+00	7	ESP32-CAM-PISCINA	2026-09-16 21:07:56.25672+00
259	3	2026-09-16 17:07:58.495483+00	9	ESP32-CAM-PISCINA	2026-09-16 21:08:01.062179+00
260	3	2026-09-16 17:08:00.705288+00	9	ESP32-CAM-PISCINA	2026-09-16 21:08:03.179337+00
261	3	2026-09-16 17:08:07.455724+00	7	ESP32-CAM-PISCINA	2026-09-16 21:08:09.930098+00
262	3	2026-09-16 17:08:10.022108+00	10	ESP32-CAM-PISCINA	2026-09-16 21:08:12.600303+00
263	3	2026-09-16 17:08:25.123143+00	7	ESP32-CAM-PISCINA	2026-09-16 21:08:27.461426+00
264	3	2026-09-16 17:08:38.686433+00	10	ESP32-CAM-PISCINA	2026-09-16 21:08:41.129711+00
265	3	2026-09-16 17:08:48.281072+00	9	ESP32-CAM-PISCINA	2026-09-16 21:08:50.753143+00
266	3	2026-09-16 17:08:53.746849+00	9	ESP32-CAM-PISCINA	2026-09-16 21:08:56.311137+00
267	3	2026-09-16 17:09:03.895561+00	8	ESP32-CAM-PISCINA	2026-09-16 21:09:06.416296+00
268	3	2026-09-16 17:09:06.564312+00	10	ESP32-CAM-PISCINA	2026-09-16 21:09:09.052557+00
269	3	2026-09-16 17:09:13.29378+00	8	ESP32-CAM-PISCINA	2026-09-16 21:09:15.816789+00
270	3	2026-09-16 17:09:22.727442+00	9	ESP32-CAM-PISCINA	2026-09-16 21:09:25.117354+00
271	3	2026-09-16 17:09:24.94418+00	9	ESP32-CAM-PISCINA	2026-09-16 21:09:27.524376+00
272	3	2026-09-16 17:09:29.846978+00	7	ESP32-CAM-PISCINA	2026-09-16 21:09:32.452482+00
273	3	2026-09-16 17:09:35.723197+00	10	ESP32-CAM-PISCINA	2026-09-16 21:09:38.221687+00
274	3	2026-09-16 17:09:44.561188+00	8	ESP32-CAM-PISCINA	2026-09-16 21:09:47.137715+00
275	3	2026-09-16 17:09:46.924809+00	6	ESP32-CAM-PISCINA	2026-09-16 21:09:49.529558+00
276	3	2026-09-16 17:09:54.938149+00	8	ESP32-CAM-PISCINA	2026-09-16 21:09:57.489439+00
277	3	2026-09-16 17:10:00.168576+00	10	ESP32-CAM-PISCINA	2026-09-16 21:10:02.683091+00
278	3	2026-09-16 17:10:04.09329+00	7	ESP32-CAM-PISCINA	2026-09-16 21:10:06.62715+00
279	3	2026-09-16 17:10:09.629262+00	8	ESP32-CAM-PISCINA	2026-09-16 21:10:12.222181+00
280	3	2026-09-16 17:10:13.609237+00	10	ESP32-CAM-PISCINA	2026-09-16 21:10:16.211397+00
281	3	2026-09-16 17:10:18.348127+00	7	ESP32-CAM-PISCINA	2026-09-16 21:10:20.938804+00
282	3	2026-09-16 17:10:22.363001+00	11	ESP32-CAM-PISCINA	2026-09-16 21:10:24.947215+00
283	3	2026-09-16 17:10:27.398731+00	9	ESP32-CAM-PISCINA	2026-09-16 21:10:30.012594+00
284	3	2026-09-16 17:10:32.429971+00	10	ESP32-CAM-PISCINA	2026-09-16 21:10:35.024849+00
285	3	2026-09-16 17:10:37.060688+00	8	ESP32-CAM-PISCINA	2026-09-16 21:10:39.673236+00
286	3	2026-09-16 17:10:40.783906+00	11	ESP32-CAM-PISCINA	2026-09-16 21:10:43.397726+00
287	3	2026-09-16 17:10:49.132224+00	9	ESP32-CAM-PISCINA	2026-09-16 21:10:51.736532+00
288	3	2026-09-16 17:10:53.547201+00	9	ESP32-CAM-PISCINA	2026-09-16 21:10:56.169115+00
289	3	2026-09-16 17:10:58.835777+00	10	ESP32-CAM-PISCINA	2026-09-16 21:11:01.436153+00
290	3	2026-09-16 17:11:03.57093+00	10	ESP32-CAM-PISCINA	2026-09-16 21:11:06.089847+00
291	3	2026-09-16 17:11:08.094563+00	11	ESP32-CAM-PISCINA	2026-09-16 21:11:10.695142+00
292	3	2026-09-16 17:11:12.134408+00	10	ESP32-CAM-PISCINA	2026-09-16 21:11:14.721748+00
293	3	2026-09-16 17:11:16.506249+00	9	ESP32-CAM-PISCINA	2026-09-16 21:11:19.112621+00
294	3	2026-09-16 17:11:21.250403+00	12	ESP32-CAM-PISCINA	2026-09-16 21:11:23.534442+00
295	3	2026-09-16 17:11:30.872776+00	6	ESP32-CAM-PISCINA	2026-09-16 21:11:33.270314+00
296	3	2026-09-16 17:11:32.751976+00	10	ESP32-CAM-PISCINA	2026-09-16 21:11:35.357738+00
297	3	2026-09-16 17:11:39.149571+00	10	ESP32-CAM-PISCINA	2026-09-16 21:11:41.759415+00
298	3	2026-09-16 17:11:41.085651+00	10	ESP32-CAM-PISCINA	2026-09-16 21:11:43.569858+00
299	3	2026-09-16 17:11:50.523478+00	10	ESP32-CAM-PISCINA	2026-09-16 21:11:53.063488+00
300	3	2026-09-16 17:11:52.681205+00	10	ESP32-CAM-PISCINA	2026-09-16 21:11:55.274426+00
301	3	2026-09-16 17:11:56.554873+00	9	ESP32-CAM-PISCINA	2026-09-16 21:11:59.148446+00
302	3	2026-09-16 17:12:01.402995+00	9	ESP32-CAM-PISCINA	2026-09-16 21:12:03.967995+00
303	3	2026-09-16 17:12:03.271701+00	10	ESP32-CAM-PISCINA	2026-09-16 21:12:05.872582+00
304	3	2026-09-16 17:12:07.802493+00	10	ESP32-CAM-PISCINA	2026-09-16 21:12:10.407874+00
305	3	2026-09-16 17:12:09.821957+00	11	ESP32-CAM-PISCINA	2026-09-16 21:12:12.370101+00
306	3	2026-09-16 17:12:11.662705+00	10	ESP32-CAM-PISCINA	2026-09-16 21:12:14.285868+00
307	3	2026-09-16 17:12:13.416131+00	9	ESP32-CAM-PISCINA	2026-09-16 21:12:16.032413+00
308	3	2026-09-16 17:12:15.251038+00	9	ESP32-CAM-PISCINA	2026-09-16 21:12:17.81731+00
309	3	2026-09-16 17:12:16.954545+00	8	ESP32-CAM-PISCINA	2026-09-16 21:12:19.558453+00
310	3	2026-09-16 17:12:18.766682+00	12	ESP32-CAM-PISCINA	2026-09-16 21:12:21.382387+00
311	3	2026-09-16 17:12:20.5575+00	8	ESP32-CAM-PISCINA	2026-09-16 21:12:23.180518+00
312	3	2026-09-16 17:12:22.345772+00	13	ESP32-CAM-PISCINA	2026-09-16 21:12:24.961671+00
313	3	2026-09-16 17:12:24.045428+00	10	ESP32-CAM-PISCINA	2026-09-16 21:12:26.661363+00
314	3	2026-09-16 17:12:25.898642+00	14	ESP32-CAM-PISCINA	2026-09-16 21:12:28.471223+00
315	3	2026-09-16 17:12:28.178097+00	11	ESP32-CAM-PISCINA	2026-09-16 21:12:30.699889+00
316	3	2026-09-16 17:12:30.424969+00	11	ESP32-CAM-PISCINA	2026-09-16 21:12:32.903201+00
317	3	2026-09-16 17:12:32.602954+00	11	ESP32-CAM-PISCINA	2026-09-16 21:12:35.201927+00
318	3	2026-09-16 17:12:34.79937+00	12	ESP32-CAM-PISCINA	2026-09-16 21:12:37.351402+00
319	3	2026-09-16 17:12:37.171365+00	14	ESP32-CAM-PISCINA	2026-09-16 21:12:39.701451+00
320	3	2026-09-16 17:12:39.328195+00	11	ESP32-CAM-PISCINA	2026-09-16 21:12:41.892525+00
321	3	2026-09-16 17:12:41.260896+00	12	ESP32-CAM-PISCINA	2026-09-16 21:12:43.817648+00
322	3	2026-09-16 17:12:43.299071+00	11	ESP32-CAM-PISCINA	2026-09-16 21:12:45.867554+00
323	3	2026-09-16 17:12:45.075418+00	12	ESP32-CAM-PISCINA	2026-09-16 21:12:47.694665+00
324	3	2026-09-16 17:12:47.25573+00	12	ESP32-CAM-PISCINA	2026-09-16 21:12:49.717934+00
325	3	2026-09-16 17:12:49.553712+00	14	ESP32-CAM-PISCINA	2026-09-16 21:12:52.040391+00
326	3	2026-09-16 17:12:51.624515+00	11	ESP32-CAM-PISCINA	2026-09-16 21:12:54.224404+00
327	3	2026-09-16 17:12:53.614237+00	12	ESP32-CAM-PISCINA	2026-09-16 21:12:56.169704+00
328	3	2026-09-16 17:12:55.725372+00	13	ESP32-CAM-PISCINA	2026-09-16 21:12:58.319363+00
329	3	2026-09-16 17:13:00.053263+00	12	ESP32-CAM-PISCINA	2026-09-16 21:13:02.503807+00
330	3	2026-09-16 17:13:02.585809+00	11	ESP32-CAM-PISCINA	2026-09-16 21:13:05.181675+00
331	3	2026-09-16 17:13:06.8503+00	11	ESP32-CAM-PISCINA	2026-09-16 21:13:09.462359+00
332	3	2026-09-16 17:13:09.038566+00	11	ESP32-CAM-PISCINA	2026-09-16 21:13:11.584353+00
333	3	2026-09-16 17:13:11.159086+00	12	ESP32-CAM-PISCINA	2026-09-16 21:13:13.770988+00
334	3	2026-09-16 17:13:16.634537+00	12	ESP32-CAM-PISCINA	2026-09-16 21:13:19.213578+00
335	3	2026-09-16 17:13:18.810877+00	11	ESP32-CAM-PISCINA	2026-09-16 21:13:21.369713+00
336	3	2026-09-16 17:13:21.044775+00	13	ESP32-CAM-PISCINA	2026-09-16 21:13:23.601375+00
337	3	2026-09-16 17:13:25.223023+00	12	ESP32-CAM-PISCINA	2026-09-16 21:13:27.811759+00
338	3	2026-09-16 17:13:27.18473+00	14	ESP32-CAM-PISCINA	2026-09-16 21:13:29.784311+00
339	3	2026-09-16 17:13:29.509757+00	11	ESP32-CAM-PISCINA	2026-09-16 21:13:32.009555+00
340	3	2026-09-16 17:13:35.208061+00	12	ESP32-CAM-PISCINA	2026-09-16 21:13:37.720748+00
341	3	2026-09-16 17:13:37.300402+00	14	ESP32-CAM-PISCINA	2026-09-16 21:13:39.922027+00
342	3	2026-09-16 17:13:42.486741+00	13	ESP32-CAM-PISCINA	2026-09-16 21:13:44.902967+00
343	3	2026-09-16 17:13:49.90187+00	13	ESP32-CAM-PISCINA	2026-09-16 21:13:52.48791+00
344	3	2026-09-16 17:13:52.006664+00	12	ESP32-CAM-PISCINA	2026-09-16 21:13:54.624871+00
345	3	2026-09-16 17:13:57.925237+00	12	ESP32-CAM-PISCINA	2026-09-16 21:14:00.528339+00
346	3	2026-09-16 17:14:01.817172+00	12	ESP32-CAM-PISCINA	2026-09-16 21:14:04.422813+00
347	3	2026-09-16 17:14:05.985082+00	13	ESP32-CAM-PISCINA	2026-09-16 21:14:08.600533+00
348	3	2026-09-16 17:14:16.986026+00	11	ESP32-CAM-PISCINA	2026-09-16 21:14:19.604594+00
349	3	2026-09-16 17:14:18.768376+00	14	ESP32-CAM-PISCINA	2026-09-16 21:14:21.389088+00
350	3	2026-09-16 17:14:20.59157+00	14	ESP32-CAM-PISCINA	2026-09-16 21:14:23.20251+00
351	3	2026-09-16 17:14:24.814366+00	13	ESP32-CAM-PISCINA	2026-09-16 21:14:27.372495+00
352	3	2026-09-16 17:14:26.616233+00	13	ESP32-CAM-PISCINA	2026-09-16 21:14:29.23421+00
353	3	2026-09-16 17:14:28.406371+00	12	ESP32-CAM-PISCINA	2026-09-16 21:14:30.956663+00
354	3	2026-09-16 17:14:30.235651+00	13	ESP32-CAM-PISCINA	2026-09-16 21:14:32.853321+00
355	3	2026-09-16 17:14:32.060411+00	12	ESP32-CAM-PISCINA	2026-09-16 21:14:34.67865+00
356	3	2026-09-16 17:14:33.767934+00	14	ESP32-CAM-PISCINA	2026-09-16 21:14:36.4019+00
357	3	2026-09-16 17:14:35.508034+00	12	ESP32-CAM-PISCINA	2026-09-16 21:14:38.128088+00
358	3	2026-09-16 17:14:37.512468+00	11	ESP32-CAM-PISCINA	2026-09-16 21:14:40.126446+00
359	3	2026-09-16 17:14:39.331141+00	12	ESP32-CAM-PISCINA	2026-09-16 21:14:41.928805+00
360	3	2026-09-16 17:14:41.645437+00	12	ESP32-CAM-PISCINA	2026-09-16 21:14:44.183324+00
361	3	2026-09-16 17:14:43.503148+00	12	ESP32-CAM-PISCINA	2026-09-16 21:14:46.107928+00
362	3	2026-09-16 17:14:45.299772+00	14	ESP32-CAM-PISCINA	2026-09-16 21:14:47.890667+00
363	3	2026-09-16 17:14:47.042465+00	12	ESP32-CAM-PISCINA	2026-09-16 21:14:49.663788+00
364	3	2026-09-16 17:14:48.955247+00	13	ESP32-CAM-PISCINA	2026-09-16 21:14:51.560918+00
365	3	2026-09-16 17:14:50.778345+00	12	ESP32-CAM-PISCINA	2026-09-16 21:14:53.397073+00
366	3	2026-09-16 17:14:52.718703+00	14	ESP32-CAM-PISCINA	2026-09-16 21:14:55.309449+00
367	3	2026-09-16 17:14:54.560769+00	13	ESP32-CAM-PISCINA	2026-09-16 21:14:57.179413+00
368	3	2026-09-16 17:14:56.315461+00	12	ESP32-CAM-PISCINA	2026-09-16 21:14:58.929465+00
369	3	2026-09-16 17:14:58.115846+00	12	ESP32-CAM-PISCINA	2026-09-16 21:15:00.726299+00
370	3	2026-09-16 17:14:59.899192+00	13	ESP32-CAM-PISCINA	2026-09-16 21:15:02.514853+00
371	3	2026-09-16 17:15:01.743615+00	12	ESP32-CAM-PISCINA	2026-09-16 21:15:04.345086+00
372	3	2026-09-16 17:15:03.552581+00	12	ESP32-CAM-PISCINA	2026-09-16 21:15:06.168063+00
373	3	2026-09-16 17:15:05.299231+00	12	ESP32-CAM-PISCINA	2026-09-16 21:15:07.923819+00
374	3	2026-09-16 17:15:07.228848+00	13	ESP32-CAM-PISCINA	2026-09-16 21:15:09.822461+00
375	3	2026-09-16 17:15:09.359552+00	15	ESP32-CAM-PISCINA	2026-09-16 21:15:11.927776+00
376	3	2026-09-16 17:15:11.207985+00	15	ESP32-CAM-PISCINA	2026-09-16 21:15:13.828587+00
377	3	2026-09-16 17:15:13.066907+00	12	ESP32-CAM-PISCINA	2026-09-16 21:15:15.658473+00
378	3	2026-09-16 17:15:15.341041+00	13	ESP32-CAM-PISCINA	2026-09-16 21:15:17.922467+00
379	3	2026-09-16 17:15:17.389045+00	14	ESP32-CAM-PISCINA	2026-09-16 21:15:19.948771+00
380	3	2026-09-16 17:15:19.459431+00	15	ESP32-CAM-PISCINA	2026-09-16 21:15:21.938321+00
381	3	2026-09-16 17:15:21.635835+00	13	ESP32-CAM-PISCINA	2026-09-16 21:15:24.158578+00
382	3	2026-09-16 17:15:24.087497+00	15	ESP32-CAM-PISCINA	2026-09-16 21:15:26.600301+00
383	3	2026-09-16 17:15:26.481501+00	13	ESP32-CAM-PISCINA	2026-09-16 21:15:29.072253+00
384	3	2026-09-16 17:15:29.314546+00	13	ESP32-CAM-PISCINA	2026-09-16 21:15:31.694932+00
385	3	2026-09-16 17:15:31.225046+00	13	ESP32-CAM-PISCINA	2026-09-16 21:15:33.812824+00
386	3	2026-09-16 17:15:33.124301+00	13	ESP32-CAM-PISCINA	2026-09-16 21:15:35.619952+00
387	3	2026-09-16 17:15:35.069691+00	14	ESP32-CAM-PISCINA	2026-09-16 21:15:37.671311+00
388	3	2026-09-16 17:15:37.057986+00	13	ESP32-CAM-PISCINA	2026-09-16 21:15:39.663029+00
389	3	2026-09-16 17:15:38.869936+00	13	ESP32-CAM-PISCINA	2026-09-16 21:15:41.474855+00
390	3	2026-09-16 17:15:40.615971+00	14	ESP32-CAM-PISCINA	2026-09-16 21:15:43.221046+00
391	3	2026-09-16 17:15:42.465864+00	14	ESP32-CAM-PISCINA	2026-09-16 21:15:45.072302+00
392	3	2026-09-16 17:15:44.261086+00	13	ESP32-CAM-PISCINA	2026-09-16 21:15:46.852687+00
393	3	2026-09-16 17:15:46.315062+00	14	ESP32-CAM-PISCINA	2026-09-16 21:15:48.920781+00
394	3	2026-09-16 17:15:48.206295+00	13	ESP32-CAM-PISCINA	2026-09-16 21:15:50.794945+00
395	3	2026-09-16 17:15:49.927665+00	14	ESP32-CAM-PISCINA	2026-09-16 21:15:52.542856+00
396	3	2026-09-16 17:15:51.709916+00	14	ESP32-CAM-PISCINA	2026-09-16 21:15:54.330191+00
397	3	2026-09-16 17:15:53.554623+00	13	ESP32-CAM-PISCINA	2026-09-16 21:15:56.149025+00
398	3	2026-09-16 17:15:55.434322+00	11	ESP32-CAM-PISCINA	2026-09-16 21:15:58.017071+00
399	3	2026-09-16 17:15:57.292076+00	14	ESP32-CAM-PISCINA	2026-09-16 21:15:59.903866+00
400	3	2026-09-16 17:15:59.124812+00	14	ESP32-CAM-PISCINA	2026-09-16 21:16:01.74886+00
401	3	2026-09-16 17:16:00.883293+00	13	ESP32-CAM-PISCINA	2026-09-16 21:16:03.502635+00
402	3	2026-09-16 17:16:02.726488+00	14	ESP32-CAM-PISCINA	2026-09-16 21:16:05.314949+00
403	3	2026-09-16 17:16:04.943514+00	14	ESP32-CAM-PISCINA	2026-09-16 21:16:07.331971+00
404	3	2026-09-16 17:16:06.682554+00	14	ESP32-CAM-PISCINA	2026-09-16 21:16:09.29442+00
405	3	2026-09-16 17:16:08.816395+00	14	ESP32-CAM-PISCINA	2026-09-16 21:16:11.4272+00
406	3	2026-09-16 17:16:10.547789+00	13	ESP32-CAM-PISCINA	2026-09-16 21:16:13.170363+00
407	3	2026-09-16 17:16:12.333191+00	14	ESP32-CAM-PISCINA	2026-09-16 21:16:14.942865+00
408	3	2026-09-16 17:16:14.090072+00	13	ESP32-CAM-PISCINA	2026-09-16 21:16:16.690469+00
409	3	2026-09-16 17:16:16.159443+00	13	ESP32-CAM-PISCINA	2026-09-16 21:16:18.779605+00
410	3	2026-09-16 17:16:18.007356+00	14	ESP32-CAM-PISCINA	2026-09-16 21:16:20.566177+00
411	3	2026-09-16 17:16:19.661694+00	14	ESP32-CAM-PISCINA	2026-09-16 21:16:22.29+00
412	3	2026-09-16 17:16:21.397678+00	14	ESP32-CAM-PISCINA	2026-09-16 21:16:24.031158+00
413	3	2026-09-16 17:16:23.149736+00	13	ESP32-CAM-PISCINA	2026-09-16 21:16:25.772049+00
414	3	2026-09-16 17:16:25.246705+00	12	ESP32-CAM-PISCINA	2026-09-16 21:16:27.835724+00
415	3	2026-09-16 17:16:27.387601+00	13	ESP32-CAM-PISCINA	2026-09-16 21:16:29.934306+00
416	3	2026-09-16 17:16:29.410983+00	15	ESP32-CAM-PISCINA	2026-09-16 21:16:31.945604+00
417	3	2026-09-16 17:16:31.231666+00	14	ESP32-CAM-PISCINA	2026-09-16 21:16:33.85708+00
418	3	2026-09-16 17:16:33.358962+00	14	ESP32-CAM-PISCINA	2026-09-16 21:16:35.963142+00
419	3	2026-09-16 17:16:35.20718+00	14	ESP32-CAM-PISCINA	2026-09-16 21:16:37.784829+00
420	3	2026-09-16 17:16:37.11549+00	13	ESP32-CAM-PISCINA	2026-09-16 21:16:39.672347+00
421	3	2026-09-16 17:16:39.452159+00	8	ESP32-CAM-PISCINA	2026-09-16 21:16:42.033187+00
422	3	2026-09-16 17:16:41.405818+00	14	ESP32-CAM-PISCINA	2026-09-16 21:16:44.020746+00
423	3	2026-09-16 17:16:43.139769+00	10	ESP32-CAM-PISCINA	2026-09-16 21:16:45.727969+00
424	3	2026-09-16 17:16:45.048203+00	13	ESP32-CAM-PISCINA	2026-09-16 21:16:47.57177+00
425	3	2026-09-16 17:16:46.850036+00	11	ESP32-CAM-PISCINA	2026-09-16 21:16:49.472101+00
426	3	2026-09-16 17:16:48.749317+00	11	ESP32-CAM-PISCINA	2026-09-16 21:16:51.351727+00
427	3	2026-09-16 17:16:50.64922+00	11	ESP32-CAM-PISCINA	2026-09-16 21:16:53.200158+00
428	3	2026-09-16 17:16:52.905731+00	11	ESP32-CAM-PISCINA	2026-09-16 21:16:55.085109+00
429	3	2026-09-16 17:16:54.838878+00	9	ESP32-CAM-PISCINA	2026-09-16 21:16:57.449146+00
430	3	2026-09-16 17:16:56.674767+00	9	ESP32-CAM-PISCINA	2026-09-16 21:16:59.290369+00
431	3	2026-09-16 17:16:58.466993+00	8	ESP32-CAM-PISCINA	2026-09-16 21:17:01.07856+00
432	3	2026-09-16 17:17:00.365531+00	0	ESP32-CAM-PISCINA	2026-09-16 21:17:02.976068+00
433	3	2026-09-16 17:17:02.577303+00	0	ESP32-CAM-PISCINA	2026-09-16 21:17:04.879187+00
434	4	2026-09-23 06:47:38.875869+00	1	ESP32-CAM-PISCINA	2026-09-23 10:47:38.267988+00
435	4	2026-09-23 06:47:42.284551+00	1	ESP32-CAM-PISCINA	2026-09-23 10:47:41.033723+00
436	4	2026-09-23 06:47:44.713829+00	1	ESP32-CAM-PISCINA	2026-09-23 10:47:43.688009+00
437	4	2026-09-23 06:47:47.463703+00	1	ESP32-CAM-PISCINA	2026-09-23 10:47:46.468921+00
438	4	2026-09-23 06:47:50.803424+00	0	ESP32-CAM-PISCINA	2026-09-23 10:47:49.946052+00
439	4	2026-09-23 06:47:54.393451+00	0	ESP32-CAM-PISCINA	2026-09-23 10:47:53.322322+00
440	4	2026-09-23 06:47:57.422382+00	0	ESP32-CAM-PISCINA	2026-09-23 10:47:56.503779+00
441	4	2026-09-23 06:48:01.49765+00	0	ESP32-CAM-PISCINA	2026-09-23 10:48:00.517967+00
442	4	2026-09-23 06:48:04.052562+00	0	ESP32-CAM-PISCINA	2026-09-23 10:48:03.015481+00
443	4	2026-09-23 06:48:07.688123+00	1	ESP32-CAM-PISCINA	2026-09-23 10:48:06.718296+00
444	4	2026-09-23 06:48:10.938788+00	0	ESP32-CAM-PISCINA	2026-09-23 10:48:09.821773+00
445	4	2026-09-23 06:48:15.253431+00	0	ESP32-CAM-PISCINA	2026-09-23 10:48:14.256315+00
446	4	2026-09-23 06:48:18.716861+00	0	ESP32-CAM-PISCINA	2026-09-23 10:48:17.522258+00
447	4	2026-09-23 06:48:21.838196+00	1	ESP32-CAM-PISCINA	2026-09-23 10:48:20.913799+00
448	4	2026-09-23 06:48:45.769+00	0	ESP32-CAM-PISCINA	2026-09-23 10:48:44.896785+00
449	4	2026-09-23 06:48:49.914743+00	0	ESP32-CAM-PISCINA	2026-09-23 10:48:48.932538+00
450	4	2026-09-23 06:48:52.890277+00	0	ESP32-CAM-PISCINA	2026-09-23 10:48:51.913338+00
451	4	2026-09-23 06:48:55.958034+00	0	ESP32-CAM-PISCINA	2026-09-23 10:48:54.934547+00
452	4	2026-09-23 06:48:59.497312+00	0	ESP32-CAM-PISCINA	2026-09-23 10:48:58.275871+00
453	4	2026-09-23 06:49:02.265313+00	0	ESP32-CAM-PISCINA	2026-09-23 10:49:01.406319+00
454	4	2026-09-23 06:49:06.243951+00	0	ESP32-CAM-PISCINA	2026-09-23 10:49:05.318373+00
455	4	2026-09-23 06:49:08.606705+00	0	ESP32-CAM-PISCINA	2026-09-23 10:49:07.748243+00
456	4	2026-09-23 06:49:12.729959+00	0	ESP32-CAM-PISCINA	2026-09-23 10:49:11.585415+00
457	4	2026-09-23 06:49:15.960666+00	0	ESP32-CAM-PISCINA	2026-09-23 10:49:15.016471+00
458	4	2026-09-23 06:49:20.654438+00	0	ESP32-CAM-PISCINA	2026-09-23 10:49:19.678689+00
459	4	2026-09-23 06:49:23.4253+00	0	ESP32-CAM-PISCINA	2026-09-23 10:49:22.482917+00
460	4	2026-09-23 06:49:26.740231+00	0	ESP32-CAM-PISCINA	2026-09-23 10:49:25.853537+00
461	4	2026-09-23 06:49:30.343556+00	0	ESP32-CAM-PISCINA	2026-09-23 10:49:29.484251+00
462	4	2026-09-23 06:49:33.363284+00	0	ESP32-CAM-PISCINA	2026-09-23 10:49:32.495552+00
463	4	2026-09-23 06:56:38.440133+00	0	ESP32-CAM-PISCINA	2026-09-23 10:56:37.5459+00
464	4	2026-09-23 06:56:42.389451+00	0	ESP32-CAM-PISCINA	2026-09-23 10:56:41.127954+00
465	4	2026-09-23 06:56:47.169384+00	0	ESP32-CAM-PISCINA	2026-09-23 10:56:46.198239+00
466	4	2026-09-23 06:56:51.260397+00	1	ESP32-CAM-PISCINA	2026-09-23 10:56:49.979948+00
467	4	2026-09-23 06:56:53.526992+00	2	ESP32-CAM-PISCINA	2026-09-23 10:56:52.597027+00
468	4	2026-09-23 06:56:57.12218+00	0	ESP32-CAM-PISCINA	2026-09-23 10:56:56.080048+00
469	4	2026-09-23 06:57:00.803997+00	0	ESP32-CAM-PISCINA	2026-09-23 10:56:59.90739+00
470	4	2026-09-23 06:57:04.960447+00	0	ESP32-CAM-PISCINA	2026-09-23 10:57:03.698481+00
471	4	2026-09-23 06:57:07.538597+00	0	ESP32-CAM-PISCINA	2026-09-23 10:57:06.667409+00
472	4	2026-09-23 06:57:11.166756+00	0	ESP32-CAM-PISCINA	2026-09-23 10:57:10.298766+00
473	4	2026-09-23 06:57:14.782368+00	0	ESP32-CAM-PISCINA	2026-09-23 10:57:13.858426+00
474	4	2026-09-23 07:01:03.492352+00	9	ESP32-CAM-PISCINA	2026-09-23 11:01:02.375854+00
475	4	2026-09-23 07:01:07.562666+00	10	ESP32-CAM-PISCINA	2026-09-23 11:01:06.570821+00
476	4	2026-09-23 07:01:11.262692+00	12	ESP32-CAM-PISCINA	2026-09-23 11:01:09.995259+00
477	4	2026-09-23 07:01:16.52395+00	12	ESP32-CAM-PISCINA	2026-09-23 11:01:15.464418+00
478	4	2026-09-23 07:01:25.972953+00	11	ESP32-CAM-PISCINA	2026-09-23 11:01:25.096255+00
479	4	2026-09-23 07:01:29.794559+00	11	ESP32-CAM-PISCINA	2026-09-23 11:01:28.920569+00
480	4	2026-09-23 07:01:33.49254+00	11	ESP32-CAM-PISCINA	2026-09-23 11:01:32.530057+00
481	4	2026-09-23 07:01:38.803255+00	11	ESP32-CAM-PISCINA	2026-09-23 11:01:36.997118+00
482	4	2026-09-23 07:01:44.013754+00	11	ESP32-CAM-PISCINA	2026-09-23 11:01:42.924257+00
483	4	2026-09-23 07:01:48.383971+00	11	ESP32-CAM-PISCINA	2026-09-23 11:01:47.252252+00
484	4	2026-09-23 07:01:51.090984+00	10	ESP32-CAM-PISCINA	2026-09-23 11:01:50.178738+00
485	4	2026-09-23 07:01:54.800029+00	11	ESP32-CAM-PISCINA	2026-09-23 11:01:53.662725+00
486	4	2026-09-23 07:07:08.125198+00	3	ESP32-CAM-PISCINA	2026-09-23 11:07:07.22592+00
487	4	2026-09-23 07:07:11.468126+00	6	ESP32-CAM-PISCINA	2026-09-23 11:07:10.595402+00
488	4	2026-09-23 07:07:15.032208+00	4	ESP32-CAM-PISCINA	2026-09-23 11:07:14.096322+00
489	4	2026-09-23 07:07:18.720855+00	4	ESP32-CAM-PISCINA	2026-09-23 11:07:17.853021+00
490	4	2026-09-23 07:07:22.497903+00	3	ESP32-CAM-PISCINA	2026-09-23 11:07:21.219411+00
491	4	2026-09-23 07:07:25.547492+00	4	ESP32-CAM-PISCINA	2026-09-23 11:07:24.543383+00
492	4	2026-09-23 07:07:29.031971+00	5	ESP32-CAM-PISCINA	2026-09-23 11:07:28.155656+00
493	4	2026-09-23 07:07:32.944654+00	3	ESP32-CAM-PISCINA	2026-09-23 11:07:31.922521+00
494	4	2026-09-23 07:07:35.585446+00	3	ESP32-CAM-PISCINA	2026-09-23 11:07:34.627666+00
495	4	2026-09-23 07:07:39.668671+00	5	ESP32-CAM-PISCINA	2026-09-23 11:07:38.525788+00
496	4	2026-09-23 07:07:43.307228+00	5	ESP32-CAM-PISCINA	2026-09-23 11:07:42.340959+00
497	4	2026-09-23 07:07:47.940632+00	6	ESP32-CAM-PISCINA	2026-09-23 11:07:47.057943+00
498	4	2026-09-23 07:07:50.956839+00	3	ESP32-CAM-PISCINA	2026-09-23 11:07:50.068146+00
499	4	2026-09-23 07:07:54.69842+00	5	ESP32-CAM-PISCINA	2026-09-23 11:07:53.796065+00
500	4	2026-09-23 07:07:57.804412+00	5	ESP32-CAM-PISCINA	2026-09-23 11:07:56.867812+00
501	4	2026-09-23 07:08:02.341588+00	3	ESP32-CAM-PISCINA	2026-09-23 11:08:00.734582+00
502	4	2026-09-23 07:08:05.000357+00	3	ESP32-CAM-PISCINA	2026-09-23 11:08:04.117322+00
503	4	2026-09-23 07:08:08.499275+00	5	ESP32-CAM-PISCINA	2026-09-23 11:08:07.492512+00
504	4	2026-09-23 17:08:59.805602+00	5	ESP32-CAM-PISCINA	2026-09-23 21:08:58.385722+00
505	4	2026-09-23 17:09:02.801734+00	5	ESP32-CAM-PISCINA	2026-09-23 21:09:01.453634+00
506	4	2026-09-23 17:09:06.141503+00	6	ESP32-CAM-PISCINA	2026-09-23 21:09:04.79049+00
507	4	2026-09-23 17:09:09.540661+00	5	ESP32-CAM-PISCINA	2026-09-23 21:09:08.190439+00
508	4	2026-09-23 17:09:29.599272+00	6	ESP32-CAM-PISCINA	2026-09-23 21:09:28.249676+00
509	4	2026-09-23 17:09:33.402938+00	4	ESP32-CAM-PISCINA	2026-09-23 21:09:32.044969+00
510	4	2026-09-23 17:09:36.79071+00	5	ESP32-CAM-PISCINA	2026-09-23 21:09:35.438743+00
511	4	2026-09-23 17:09:41.217605+00	6	ESP32-CAM-PISCINA	2026-09-23 21:09:39.870277+00
512	4	2026-09-23 17:09:45.132153+00	5	ESP32-CAM-PISCINA	2026-09-23 21:09:43.787414+00
513	4	2026-09-23 17:09:48.62244+00	5	ESP32-CAM-PISCINA	2026-09-23 21:09:47.265714+00
514	4	2026-09-23 17:09:54.016758+00	5	ESP32-CAM-PISCINA	2026-09-23 21:09:52.69026+00
515	4	2026-09-23 17:09:57.493221+00	4	ESP32-CAM-PISCINA	2026-09-23 21:09:56.147309+00
516	4	2026-09-23 17:10:00.915362+00	3	ESP32-CAM-PISCINA	2026-09-23 21:09:59.574436+00
517	4	2026-09-23 17:10:04.197931+00	6	ESP32-CAM-PISCINA	2026-09-23 21:10:02.84757+00
518	4	2026-09-23 17:10:07.55112+00	6	ESP32-CAM-PISCINA	2026-09-23 21:10:06.207123+00
519	4	2026-09-23 17:10:10.86069+00	6	ESP32-CAM-PISCINA	2026-09-23 21:10:09.514666+00
520	4	2026-09-23 17:10:14.198507+00	5	ESP32-CAM-PISCINA	2026-09-23 21:10:12.855952+00
521	4	2026-09-23 17:10:17.674329+00	4	ESP32-CAM-PISCINA	2026-09-23 21:10:16.325177+00
522	4	2026-09-23 17:10:20.879417+00	6	ESP32-CAM-PISCINA	2026-09-23 21:10:19.5429+00
523	4	2026-09-23 17:10:24.433985+00	6	ESP32-CAM-PISCINA	2026-09-23 21:10:23.086841+00
524	4	2026-09-23 17:10:27.805451+00	5	ESP32-CAM-PISCINA	2026-09-23 21:10:26.453545+00
525	4	2026-09-23 17:10:31.245894+00	5	ESP32-CAM-PISCINA	2026-09-23 21:10:29.899027+00
526	4	2026-09-23 17:10:34.769736+00	5	ESP32-CAM-PISCINA	2026-09-23 21:10:33.394032+00
527	4	2026-09-23 17:10:38.124+00	5	ESP32-CAM-PISCINA	2026-09-23 21:10:36.753937+00
528	4	2026-09-23 17:10:41.850065+00	4	ESP32-CAM-PISCINA	2026-09-23 21:10:40.492961+00
529	4	2026-09-23 17:13:36.447335+00	5	ESP32-CAM-PISCINA	2026-09-23 21:13:35.072416+00
530	4	2026-09-23 17:13:39.718325+00	5	ESP32-CAM-PISCINA	2026-09-23 21:13:38.375319+00
531	4	2026-09-23 17:13:42.957508+00	5	ESP32-CAM-PISCINA	2026-09-23 21:13:41.621792+00
532	4	2026-09-23 17:13:46.51831+00	4	ESP32-CAM-PISCINA	2026-09-23 21:13:45.161592+00
533	4	2026-09-23 17:13:54.464507+00	4	ESP32-CAM-PISCINA	2026-09-23 21:13:53.105781+00
534	4	2026-09-23 17:13:57.937345+00	3	ESP32-CAM-PISCINA	2026-09-23 21:13:56.583502+00
535	4	2026-09-23 17:14:01.132567+00	6	ESP32-CAM-PISCINA	2026-09-23 21:13:59.780614+00
536	4	2026-09-23 17:14:04.456849+00	4	ESP32-CAM-PISCINA	2026-09-23 21:14:03.126584+00
537	4	2026-09-23 17:14:07.905993+00	6	ESP32-CAM-PISCINA	2026-09-23 21:14:06.559061+00
538	4	2026-09-23 17:14:11.327237+00	6	ESP32-CAM-PISCINA	2026-09-23 21:14:09.983173+00
539	4	2026-09-23 17:14:14.722161+00	5	ESP32-CAM-PISCINA	2026-09-23 21:14:13.371565+00
540	4	2026-09-23 17:14:18.085392+00	4	ESP32-CAM-PISCINA	2026-09-23 21:14:16.741454+00
541	4	2026-09-23 17:14:21.402777+00	6	ESP32-CAM-PISCINA	2026-09-23 21:14:20.04642+00
542	4	2026-09-23 17:14:24.899561+00	5	ESP32-CAM-PISCINA	2026-09-23 21:14:23.545081+00
543	4	2026-09-23 17:14:28.178403+00	6	ESP32-CAM-PISCINA	2026-09-23 21:14:26.829432+00
544	4	2026-09-23 17:14:31.576278+00	6	ESP32-CAM-PISCINA	2026-09-23 21:14:30.210824+00
545	4	2026-09-23 17:14:35.168879+00	6	ESP32-CAM-PISCINA	2026-09-23 21:14:33.714292+00
546	4	2026-09-23 17:14:38.298582+00	6	ESP32-CAM-PISCINA	2026-09-23 21:14:36.944474+00
547	4	2026-09-23 17:14:41.768379+00	0	ESP32-CAM-PISCINA	2026-09-23 21:14:40.382662+00
548	4	2026-09-23 17:14:45.230141+00	1	ESP32-CAM-PISCINA	2026-09-23 21:14:43.878233+00
549	4	2026-09-23 17:16:27.557692+00	0	ESP32-CAM-PISCINA	2026-09-23 21:16:26.193924+00
550	4	2026-09-23 17:16:30.684106+00	0	ESP32-CAM-PISCINA	2026-09-23 21:16:29.347131+00
551	4	2026-09-23 17:16:34.243214+00	0	ESP32-CAM-PISCINA	2026-09-23 21:16:32.889511+00
552	4	2026-09-23 17:16:42.703363+00	0	ESP32-CAM-PISCINA	2026-09-23 21:16:41.358399+00
553	4	2026-09-23 17:16:45.877738+00	0	ESP32-CAM-PISCINA	2026-09-23 21:16:44.494522+00
554	4	2026-09-23 17:16:49.078867+00	0	ESP32-CAM-PISCINA	2026-09-23 21:16:47.695435+00
555	4	2026-09-23 17:16:52.204352+00	0	ESP32-CAM-PISCINA	2026-09-23 21:16:50.847547+00
556	4	2026-09-23 17:16:55.42934+00	0	ESP32-CAM-PISCINA	2026-09-23 21:16:54.023986+00
557	4	2026-09-23 17:16:59.456627+00	0	ESP32-CAM-PISCINA	2026-09-23 21:16:57.883096+00
558	4	2026-09-23 17:17:02.543652+00	0	ESP32-CAM-PISCINA	2026-09-23 21:17:01.185999+00
559	4	2026-09-23 17:17:04.776988+00	0	ESP32-CAM-PISCINA	2026-09-23 21:17:03.372767+00
560	4	2026-09-23 17:17:07.732383+00	0	ESP32-CAM-PISCINA	2026-09-23 21:17:06.385227+00
561	4	2026-09-23 17:17:10.926833+00	0	ESP32-CAM-PISCINA	2026-09-23 21:17:09.568373+00
562	4	2026-09-23 17:18:40.857115+00	5	ESP32-CAM-PISCINA	2026-09-23 21:18:39.478528+00
563	4	2026-09-23 17:18:44.383533+00	5	ESP32-CAM-PISCINA	2026-09-23 21:18:43.024572+00
564	4	2026-09-23 17:18:50.004387+00	4	ESP32-CAM-PISCINA	2026-09-23 21:18:48.653471+00
565	4	2026-09-23 17:18:55.437916+00	3	ESP32-CAM-PISCINA	2026-09-23 21:18:54.086594+00
566	4	2026-09-23 17:18:57.221538+00	4	ESP32-CAM-PISCINA	2026-09-23 21:18:55.871409+00
567	4	2026-09-23 17:19:03.936158+00	4	ESP32-CAM-PISCINA	2026-09-23 21:19:02.586643+00
568	4	2026-09-23 17:19:05.745683+00	5	ESP32-CAM-PISCINA	2026-09-23 21:19:04.382325+00
569	4	2026-09-23 17:19:11.468246+00	4	ESP32-CAM-PISCINA	2026-09-23 21:19:10.101498+00
570	4	2026-09-23 17:19:13.307307+00	5	ESP32-CAM-PISCINA	2026-09-23 21:19:11.918717+00
571	4	2026-09-23 17:19:15.072254+00	4	ESP32-CAM-PISCINA	2026-09-23 21:19:13.721043+00
572	4	2026-09-23 17:19:19.278829+00	4	ESP32-CAM-PISCINA	2026-09-23 21:19:17.905101+00
573	4	2026-09-23 17:19:22.431506+00	4	ESP32-CAM-PISCINA	2026-09-23 21:19:21.094207+00
574	4	2026-09-23 17:19:24.306581+00	4	ESP32-CAM-PISCINA	2026-09-23 21:19:22.900847+00
575	4	2026-09-23 17:19:26.712262+00	5	ESP32-CAM-PISCINA	2026-09-23 21:19:25.348848+00
576	4	2026-09-23 17:19:32.324564+00	5	ESP32-CAM-PISCINA	2026-09-23 21:19:30.968354+00
577	4	2026-09-23 17:19:34.087301+00	5	ESP32-CAM-PISCINA	2026-09-23 21:19:32.744135+00
578	4	2026-09-23 17:19:36.729285+00	3	ESP32-CAM-PISCINA	2026-09-23 21:19:35.382364+00
579	4	2026-09-23 17:19:42.435488+00	4	ESP32-CAM-PISCINA	2026-09-23 21:19:41.090315+00
580	4	2026-09-23 17:19:44.233132+00	4	ESP32-CAM-PISCINA	2026-09-23 21:19:42.895183+00
581	4	2026-09-23 17:21:02.459081+00	4	ESP32-CAM-PISCINA	2026-09-23 21:21:01.104163+00
582	4	2026-09-23 17:21:06.485564+00	5	ESP32-CAM-PISCINA	2026-09-23 21:21:05.124801+00
583	4	2026-09-23 17:21:10.683004+00	4	ESP32-CAM-PISCINA	2026-09-23 21:21:09.322657+00
584	4	2026-09-23 17:21:16.947257+00	4	ESP32-CAM-PISCINA	2026-09-23 21:21:15.58905+00
585	4	2026-09-23 17:21:22.747645+00	5	ESP32-CAM-PISCINA	2026-09-23 21:21:21.38126+00
586	4	2026-09-23 17:21:29.752176+00	4	ESP32-CAM-PISCINA	2026-09-23 21:21:28.377292+00
587	4	2026-09-23 17:21:31.515832+00	5	ESP32-CAM-PISCINA	2026-09-23 21:21:30.16134+00
588	4	2026-09-23 17:21:37.286675+00	4	ESP32-CAM-PISCINA	2026-09-23 21:21:35.897687+00
589	4	2026-09-23 17:21:39.451083+00	3	ESP32-CAM-PISCINA	2026-09-23 21:21:38.03206+00
590	4	2026-09-23 17:21:44.807132+00	4	ESP32-CAM-PISCINA	2026-09-23 21:21:43.434179+00
591	4	2026-09-23 17:21:48.799782+00	5	ESP32-CAM-PISCINA	2026-09-23 21:21:47.428978+00
592	4	2026-09-23 17:21:53.920459+00	5	ESP32-CAM-PISCINA	2026-09-23 21:21:52.543781+00
593	4	2026-09-23 17:22:00.179523+00	5	ESP32-CAM-PISCINA	2026-09-23 21:21:58.81556+00
594	4	2026-09-23 17:22:04.322941+00	5	ESP32-CAM-PISCINA	2026-09-23 21:22:02.959441+00
595	4	2026-09-23 17:22:09.061193+00	6	ESP32-CAM-PISCINA	2026-09-23 21:22:07.692854+00
596	4	2026-09-23 17:22:15.581963+00	6	ESP32-CAM-PISCINA	2026-09-23 21:22:14.206537+00
597	4	2026-09-23 17:22:19.421429+00	6	ESP32-CAM-PISCINA	2026-09-23 21:22:18.009443+00
598	4	2026-09-23 17:22:26.508715+00	5	ESP32-CAM-PISCINA	2026-09-23 21:22:25.139324+00
599	4	2026-09-23 17:22:28.402375+00	6	ESP32-CAM-PISCINA	2026-09-23 21:22:27.04317+00
600	4	2026-09-23 17:22:34.562789+00	7	ESP32-CAM-PISCINA	2026-09-23 21:22:33.181347+00
601	4	2026-09-23 17:22:36.463539+00	5	ESP32-CAM-PISCINA	2026-09-23 21:22:35.105359+00
602	4	2026-09-23 17:22:38.33414+00	5	ESP32-CAM-PISCINA	2026-09-23 21:22:36.946716+00
603	4	2026-09-23 17:22:45.739504+00	5	ESP32-CAM-PISCINA	2026-09-23 21:22:44.378953+00
604	4	2026-09-23 17:22:47.765344+00	6	ESP32-CAM-PISCINA	2026-09-23 21:22:46.391179+00
605	4	2026-09-23 17:22:49.693098+00	1	ESP32-CAM-PISCINA	2026-09-23 21:22:48.331428+00
606	4	2026-09-23 17:22:55.839997+00	0	ESP32-CAM-PISCINA	2026-09-23 21:22:54.468422+00
607	4	2026-09-23 17:22:57.784129+00	1	ESP32-CAM-PISCINA	2026-09-23 21:22:56.419971+00
608	4	2026-09-23 17:22:59.856545+00	1	ESP32-CAM-PISCINA	2026-09-23 21:22:58.482001+00
609	4	2026-09-23 17:23:06.270296+00	1	ESP32-CAM-PISCINA	2026-09-23 21:23:04.893385+00
610	4	2026-09-23 17:23:08.218621+00	1	ESP32-CAM-PISCINA	2026-09-23 21:23:06.836025+00
611	4	2026-09-23 17:23:46.71287+00	5	ESP32-CAM-PISCINA	2026-09-23 21:23:45.35744+00
612	4	2026-09-23 17:23:48.529552+00	5	ESP32-CAM-PISCINA	2026-09-23 21:23:47.18422+00
613	4	2026-09-23 17:23:51.18056+00	5	ESP32-CAM-PISCINA	2026-09-23 21:23:49.826405+00
614	4	2026-09-23 17:23:56.798974+00	5	ESP32-CAM-PISCINA	2026-09-23 21:23:55.418739+00
615	4	2026-09-23 17:23:58.620327+00	5	ESP32-CAM-PISCINA	2026-09-23 21:23:57.261073+00
616	4	2026-09-23 17:24:01.699037+00	6	ESP32-CAM-PISCINA	2026-09-23 21:24:00.348502+00
617	4	2026-09-23 17:24:07.323702+00	6	ESP32-CAM-PISCINA	2026-09-23 21:24:05.987664+00
618	4	2026-09-23 17:24:09.497332+00	5	ESP32-CAM-PISCINA	2026-09-23 21:24:08.142305+00
619	4	2026-09-23 17:24:12.221007+00	5	ESP32-CAM-PISCINA	2026-09-23 21:24:10.872786+00
620	4	2026-09-23 17:24:17.699774+00	5	ESP32-CAM-PISCINA	2026-09-23 21:24:16.347279+00
621	4	2026-09-23 17:24:19.543975+00	5	ESP32-CAM-PISCINA	2026-09-23 21:24:18.158785+00
622	4	2026-09-23 17:24:26.698338+00	6	ESP32-CAM-PISCINA	2026-09-23 21:24:25.282033+00
623	4	2026-09-23 17:24:28.644686+00	6	ESP32-CAM-PISCINA	2026-09-23 21:24:27.297828+00
624	4	2026-09-23 17:24:30.588098+00	6	ESP32-CAM-PISCINA	2026-09-23 21:24:29.237998+00
625	4	2026-09-23 17:25:17.581682+00	6	ESP32-CAM-PISCINA	2026-09-23 21:25:16.216108+00
626	4	2026-09-23 17:25:21.187722+00	6	ESP32-CAM-PISCINA	2026-09-23 21:25:19.831029+00
627	4	2026-09-23 17:25:24.676549+00	5	ESP32-CAM-PISCINA	2026-09-23 21:25:23.268903+00
628	4	2026-09-23 17:25:37.915279+00	6	ESP32-CAM-PISCINA	2026-09-23 21:25:36.546142+00
629	4	2026-09-23 17:25:41.337258+00	4	ESP32-CAM-PISCINA	2026-09-23 21:25:39.973569+00
630	4	2026-09-23 17:25:44.569345+00	6	ESP32-CAM-PISCINA	2026-09-23 21:25:43.215993+00
631	4	2026-09-23 17:25:48.09365+00	6	ESP32-CAM-PISCINA	2026-09-23 21:25:46.742554+00
632	4	2026-09-23 17:25:51.666739+00	6	ESP32-CAM-PISCINA	2026-09-23 21:25:50.301472+00
633	4	2026-09-23 17:27:53.331002+00	5	ESP32-CAM-PISCINA	2026-09-23 21:27:51.975617+00
634	4	2026-09-23 17:27:56.564647+00	5	ESP32-CAM-PISCINA	2026-09-23 21:27:55.214484+00
635	4	2026-09-23 17:28:02.53471+00	5	ESP32-CAM-PISCINA	2026-09-23 21:28:01.169095+00
636	4	2026-09-23 17:28:18.14267+00	5	ESP32-CAM-PISCINA	2026-09-23 21:28:16.783886+00
637	4	2026-09-23 17:28:23.6477+00	5	ESP32-CAM-PISCINA	2026-09-23 21:28:22.307899+00
638	4	2026-09-23 17:28:27.804646+00	6	ESP32-CAM-PISCINA	2026-09-23 21:28:26.448822+00
639	4	2026-09-23 17:28:29.588566+00	5	ESP32-CAM-PISCINA	2026-09-23 21:28:28.244914+00
640	4	2026-09-23 17:28:31.264021+00	4	ESP32-CAM-PISCINA	2026-09-23 21:28:29.933645+00
641	4	2026-09-23 17:28:32.986711+00	5	ESP32-CAM-PISCINA	2026-09-23 21:28:31.639389+00
642	4	2026-09-23 17:28:34.745868+00	5	ESP32-CAM-PISCINA	2026-09-23 21:28:33.395438+00
643	4	2026-09-23 17:28:38.038882+00	5	ESP32-CAM-PISCINA	2026-09-23 21:28:36.687712+00
644	4	2026-09-23 17:28:39.772719+00	6	ESP32-CAM-PISCINA	2026-09-23 21:28:38.426576+00
645	4	2026-09-23 17:28:41.60756+00	6	ESP32-CAM-PISCINA	2026-09-23 21:28:40.238997+00
646	4	2026-09-23 17:28:45.954763+00	5	ESP32-CAM-PISCINA	2026-09-23 21:28:44.59619+00
647	4	2026-09-23 17:28:47.747954+00	5	ESP32-CAM-PISCINA	2026-09-23 21:28:46.383931+00
648	4	2026-09-23 17:28:51.09388+00	5	ESP32-CAM-PISCINA	2026-09-23 21:28:49.740297+00
649	4	2026-09-23 17:28:52.961535+00	5	ESP32-CAM-PISCINA	2026-09-23 21:28:51.602295+00
650	4	2026-09-23 17:29:02.582573+00	5	ESP32-CAM-PISCINA	2026-09-23 21:29:01.230188+00
651	4	2026-09-23 17:29:04.350063+00	5	ESP32-CAM-PISCINA	2026-09-23 21:29:02.994079+00
652	4	2026-09-23 17:29:07.554984+00	4	ESP32-CAM-PISCINA	2026-09-23 21:29:06.201094+00
653	4	2026-09-23 17:29:09.365146+00	4	ESP32-CAM-PISCINA	2026-09-23 21:29:07.996211+00
654	4	2026-09-23 17:29:15.08914+00	5	ESP32-CAM-PISCINA	2026-09-23 21:29:13.729003+00
655	4	2026-09-23 17:29:17.020098+00	5	ESP32-CAM-PISCINA	2026-09-23 21:29:15.660377+00
656	4	2026-09-23 17:29:20.319615+00	5	ESP32-CAM-PISCINA	2026-09-23 21:29:18.96108+00
657	4	2026-09-23 17:29:26.267261+00	5	ESP32-CAM-PISCINA	2026-09-23 21:29:24.911419+00
658	4	2026-09-23 17:29:30.70538+00	5	ESP32-CAM-PISCINA	2026-09-23 21:29:29.003683+00
659	4	2026-09-23 17:29:34.299585+00	5	ESP32-CAM-PISCINA	2026-09-23 21:29:32.964468+00
660	4	2026-09-23 17:29:36.068732+00	4	ESP32-CAM-PISCINA	2026-09-23 21:29:34.698578+00
661	4	2026-09-23 17:29:37.860449+00	5	ESP32-CAM-PISCINA	2026-09-23 21:29:36.503356+00
662	4	2026-09-23 17:29:39.651077+00	5	ESP32-CAM-PISCINA	2026-09-23 21:29:38.301369+00
663	4	2026-09-23 17:29:41.401483+00	5	ESP32-CAM-PISCINA	2026-09-23 21:29:40.054609+00
664	4	2026-09-23 17:29:43.178239+00	6	ESP32-CAM-PISCINA	2026-09-23 21:29:41.794261+00
665	4	2026-09-23 17:29:44.977803+00	5	ESP32-CAM-PISCINA	2026-09-23 21:29:43.595832+00
666	4	2026-09-23 17:29:48.138719+00	4	ESP32-CAM-PISCINA	2026-09-23 21:29:46.771668+00
667	4	2026-09-23 17:29:51.416568+00	4	ESP32-CAM-PISCINA	2026-09-23 21:29:50.038225+00
668	4	2026-09-23 17:29:56.498067+00	4	ESP32-CAM-PISCINA	2026-09-23 21:29:55.1487+00
669	4	2026-09-23 17:29:58.470106+00	5	ESP32-CAM-PISCINA	2026-09-23 21:29:57.115828+00
670	4	2026-09-23 17:30:02.008393+00	6	ESP32-CAM-PISCINA	2026-09-23 21:30:00.657414+00
671	4	2026-09-23 17:30:10.091551+00	6	ESP32-CAM-PISCINA	2026-09-23 21:30:08.723176+00
672	4	2026-09-23 17:30:13.22836+00	6	ESP32-CAM-PISCINA	2026-09-23 21:30:11.872518+00
673	4	2026-09-23 17:30:14.987632+00	6	ESP32-CAM-PISCINA	2026-09-23 21:30:13.632766+00
674	4	2026-09-23 17:30:20.594642+00	6	ESP32-CAM-PISCINA	2026-09-23 21:30:19.245074+00
675	4	2026-09-23 17:30:22.286842+00	4	ESP32-CAM-PISCINA	2026-09-23 21:30:20.938193+00
676	4	2026-09-23 17:30:30.292773+00	5	ESP32-CAM-PISCINA	2026-09-23 21:30:28.940996+00
677	4	2026-09-23 17:30:37.502009+00	4	ESP32-CAM-PISCINA	2026-09-23 21:30:36.148094+00
678	4	2026-09-23 17:30:39.312363+00	5	ESP32-CAM-PISCINA	2026-09-23 21:30:37.944967+00
679	4	2026-09-23 17:30:41.085114+00	4	ESP32-CAM-PISCINA	2026-09-23 21:30:39.731351+00
680	4	2026-09-23 17:30:48.197882+00	4	ESP32-CAM-PISCINA	2026-09-23 21:30:46.807097+00
681	4	2026-09-23 17:31:29.996224+00	6	ESP32-CAM-PISCINA	2026-09-23 21:31:28.639553+00
682	4	2026-09-23 17:31:33.648664+00	5	ESP32-CAM-PISCINA	2026-09-23 21:31:32.2749+00
683	4	2026-09-23 17:31:39.608736+00	6	ESP32-CAM-PISCINA	2026-09-23 21:31:38.248565+00
684	4	2026-09-23 17:31:41.933132+00	5	ESP32-CAM-PISCINA	2026-09-23 21:31:40.580284+00
685	4	2026-09-23 17:31:47.617445+00	6	ESP32-CAM-PISCINA	2026-09-23 21:31:46.27856+00
686	4	2026-09-23 17:31:49.352034+00	6	ESP32-CAM-PISCINA	2026-09-23 21:31:48.005012+00
687	4	2026-09-23 17:31:53.087415+00	6	ESP32-CAM-PISCINA	2026-09-23 21:31:51.711506+00
688	4	2026-09-23 17:31:58.642238+00	5	ESP32-CAM-PISCINA	2026-09-23 21:31:57.282707+00
689	4	2026-09-23 17:32:00.444309+00	6	ESP32-CAM-PISCINA	2026-09-23 21:31:59.083772+00
690	4	2026-09-23 17:32:03.485769+00	6	ESP32-CAM-PISCINA	2026-09-23 21:32:02.133846+00
691	4	2026-09-23 17:32:09.061937+00	6	ESP32-CAM-PISCINA	2026-09-23 21:32:07.711073+00
692	4	2026-09-23 17:32:10.85585+00	6	ESP32-CAM-PISCINA	2026-09-23 21:32:09.504446+00
693	4	2026-09-23 17:32:17.774765+00	6	ESP32-CAM-PISCINA	2026-09-23 21:32:16.379102+00
694	4	2026-09-23 17:32:19.555391+00	6	ESP32-CAM-PISCINA	2026-09-23 21:32:18.203038+00
695	4	2026-09-23 17:32:21.38323+00	6	ESP32-CAM-PISCINA	2026-09-23 21:32:20.014876+00
696	4	2026-09-23 17:32:40.974398+00	6	ESP32-CAM-PISCINA	2026-09-23 21:32:39.598846+00
697	4	2026-09-23 17:32:47.74547+00	6	ESP32-CAM-PISCINA	2026-09-23 21:32:46.391241+00
698	4	2026-09-23 17:32:49.529295+00	5	ESP32-CAM-PISCINA	2026-09-23 21:32:48.164202+00
699	4	2026-09-23 17:32:52.873647+00	5	ESP32-CAM-PISCINA	2026-09-23 21:32:51.520289+00
700	4	2026-09-23 17:32:58.547926+00	5	ESP32-CAM-PISCINA	2026-09-23 21:32:57.205552+00
701	4	2026-09-23 17:33:00.474889+00	5	ESP32-CAM-PISCINA	2026-09-23 21:32:59.115134+00
702	4	2026-09-23 17:33:07.347425+00	6	ESP32-CAM-PISCINA	2026-09-23 21:33:05.991432+00
703	4	2026-09-23 17:33:09.066481+00	6	ESP32-CAM-PISCINA	2026-09-23 21:33:07.720153+00
704	4	2026-09-23 17:33:11.985763+00	5	ESP32-CAM-PISCINA	2026-09-23 21:33:10.631801+00
705	4	2026-09-23 17:33:17.597097+00	6	ESP32-CAM-PISCINA	2026-09-23 21:33:16.247626+00
706	4	2026-09-23 17:33:20.424885+00	5	ESP32-CAM-PISCINA	2026-09-23 21:33:19.058513+00
707	4	2026-09-23 17:33:27.955798+00	6	ESP32-CAM-PISCINA	2026-09-23 21:33:26.578777+00
708	4	2026-09-23 17:33:29.727852+00	6	ESP32-CAM-PISCINA	2026-09-23 21:33:28.359843+00
709	4	2026-09-23 17:33:31.464916+00	4	ESP32-CAM-PISCINA	2026-09-23 21:33:30.117701+00
710	4	2026-09-23 17:33:37.552442+00	4	ESP32-CAM-PISCINA	2026-09-23 21:33:36.195531+00
711	4	2026-09-23 17:33:39.322661+00	5	ESP32-CAM-PISCINA	2026-09-23 21:33:37.971001+00
712	4	2026-09-23 17:33:41.626883+00	6	ESP32-CAM-PISCINA	2026-09-23 21:33:40.270564+00
713	4	2026-09-23 17:33:47.605507+00	6	ESP32-CAM-PISCINA	2026-09-23 21:33:46.25775+00
714	4	2026-09-23 17:33:49.304284+00	6	ESP32-CAM-PISCINA	2026-09-23 21:33:47.961574+00
715	4	2026-09-23 17:33:51.957785+00	5	ESP32-CAM-PISCINA	2026-09-23 21:33:50.621952+00
716	4	2026-09-23 17:33:57.786158+00	5	ESP32-CAM-PISCINA	2026-09-23 21:33:56.384546+00
717	4	2026-09-23 17:33:59.813441+00	6	ESP32-CAM-PISCINA	2026-09-23 21:33:58.472513+00
718	4	2026-09-23 17:34:03.305739+00	5	ESP32-CAM-PISCINA	2026-09-23 21:34:01.963715+00
719	4	2026-09-23 17:34:08.939411+00	6	ESP32-CAM-PISCINA	2026-09-23 21:34:07.584228+00
720	4	2026-09-23 17:34:10.761652+00	6	ESP32-CAM-PISCINA	2026-09-23 21:34:09.394676+00
721	4	2026-09-23 17:34:17.438895+00	5	ESP32-CAM-PISCINA	2026-09-23 21:34:16.061313+00
722	4	2026-09-23 17:34:19.255361+00	6	ESP32-CAM-PISCINA	2026-09-23 21:34:17.897863+00
723	4	2026-09-23 17:34:21.226423+00	5	ESP32-CAM-PISCINA	2026-09-23 21:34:19.868171+00
724	4	2026-09-23 17:34:27.360358+00	4	ESP32-CAM-PISCINA	2026-09-23 21:34:26.008128+00
725	4	2026-09-23 17:34:29.09933+00	4	ESP32-CAM-PISCINA	2026-09-23 21:34:27.751122+00
726	4	2026-09-23 17:34:31.698005+00	5	ESP32-CAM-PISCINA	2026-09-23 21:34:30.333633+00
727	4	2026-09-23 17:34:37.726325+00	5	ESP32-CAM-PISCINA	2026-09-23 21:34:36.367333+00
728	4	2026-09-23 17:34:42.897788+00	4	ESP32-CAM-PISCINA	2026-09-23 21:34:41.53895+00
729	4	2026-09-23 17:34:48.484554+00	5	ESP32-CAM-PISCINA	2026-09-23 21:34:47.130673+00
730	4	2026-09-23 17:34:50.278968+00	5	ESP32-CAM-PISCINA	2026-09-23 21:34:48.923755+00
731	4	2026-09-23 17:35:17.529658+00	5	ESP32-CAM-PISCINA	2026-09-23 21:35:16.172437+00
732	4	2026-09-23 17:35:19.324687+00	5	ESP32-CAM-PISCINA	2026-09-23 21:35:17.972631+00
733	4	2026-09-23 17:35:21.142496+00	5	ESP32-CAM-PISCINA	2026-09-23 21:35:19.795357+00
734	4	2026-09-23 17:35:27.638066+00	6	ESP32-CAM-PISCINA	2026-09-23 21:35:26.271958+00
735	4	2026-09-23 17:35:29.331813+00	4	ESP32-CAM-PISCINA	2026-09-23 21:35:27.992784+00
736	4	2026-09-23 17:35:31.162297+00	6	ESP32-CAM-PISCINA	2026-09-23 21:35:29.796465+00
737	4	2026-09-23 17:35:37.582952+00	5	ESP32-CAM-PISCINA	2026-09-23 21:35:36.240107+00
738	4	2026-09-23 17:35:39.369385+00	4	ESP32-CAM-PISCINA	2026-09-23 21:35:38.007735+00
739	4	2026-09-23 17:35:41.719554+00	4	ESP32-CAM-PISCINA	2026-09-23 21:35:40.369843+00
740	4	2026-09-23 17:35:47.631877+00	5	ESP32-CAM-PISCINA	2026-09-23 21:35:46.27969+00
741	4	2026-09-23 17:35:49.331561+00	4	ESP32-CAM-PISCINA	2026-09-23 21:35:47.98903+00
742	4	2026-09-23 17:35:52.208918+00	5	ESP32-CAM-PISCINA	2026-09-23 21:35:50.837479+00
743	4	2026-09-23 17:35:59.085495+00	5	ESP32-CAM-PISCINA	2026-09-23 21:35:57.734323+00
744	4	2026-09-23 17:36:03.81974+00	5	ESP32-CAM-PISCINA	2026-09-23 21:36:02.461867+00
745	4	2026-09-23 17:36:06.21656+00	6	ESP32-CAM-PISCINA	2026-09-23 21:36:04.872004+00
746	4	2026-09-23 17:36:09.753472+00	6	ESP32-CAM-PISCINA	2026-09-23 21:36:08.399904+00
747	4	2026-09-23 17:36:13.271217+00	5	ESP32-CAM-PISCINA	2026-09-23 21:36:11.925142+00
748	4	2026-09-23 17:36:17.084792+00	5	ESP32-CAM-PISCINA	2026-09-23 21:36:15.732008+00
749	4	2026-09-23 17:36:21.93985+00	5	ESP32-CAM-PISCINA	2026-09-23 21:36:20.582151+00
750	4	2026-09-23 17:36:25.971873+00	6	ESP32-CAM-PISCINA	2026-09-23 21:36:24.413816+00
751	4	2026-09-23 17:36:35.365792+00	5	ESP32-CAM-PISCINA	2026-09-23 21:36:34.014521+00
752	4	2026-09-23 17:36:37.131657+00	6	ESP32-CAM-PISCINA	2026-09-23 21:36:35.778962+00
753	4	2026-09-23 17:36:39.00602+00	6	ESP32-CAM-PISCINA	2026-09-23 21:36:37.665147+00
754	4	2026-09-23 17:36:42.505562+00	5	ESP32-CAM-PISCINA	2026-09-23 21:36:41.163016+00
755	4	2026-09-23 17:36:46.197801+00	5	ESP32-CAM-PISCINA	2026-09-23 21:36:44.825739+00
756	4	2026-09-23 17:36:49.666054+00	4	ESP32-CAM-PISCINA	2026-09-23 21:36:48.328483+00
757	4	2026-09-23 17:36:57.454823+00	5	ESP32-CAM-PISCINA	2026-09-23 21:36:56.106524+00
758	4	2026-09-23 17:37:01.027079+00	6	ESP32-CAM-PISCINA	2026-09-23 21:36:59.676066+00
759	4	2026-09-23 17:37:04.407337+00	6	ESP32-CAM-PISCINA	2026-09-23 21:37:03.053551+00
760	4	2026-09-23 17:37:08.917359+00	6	ESP32-CAM-PISCINA	2026-09-23 21:37:07.519372+00
761	4	2026-09-23 17:37:12.549934+00	4	ESP32-CAM-PISCINA	2026-09-23 21:37:11.19945+00
762	4	2026-09-23 17:37:16.048903+00	5	ESP32-CAM-PISCINA	2026-09-23 21:37:14.695808+00
763	4	2026-09-23 17:37:21.876236+00	5	ESP32-CAM-PISCINA	2026-09-23 21:37:20.520232+00
764	4	2026-09-23 17:37:27.40383+00	6	ESP32-CAM-PISCINA	2026-09-23 21:37:26.052429+00
765	4	2026-09-23 17:37:29.155602+00	5	ESP32-CAM-PISCINA	2026-09-23 21:37:27.798856+00
766	4	2026-09-23 17:37:31.708412+00	6	ESP32-CAM-PISCINA	2026-09-23 21:37:30.323896+00
767	4	2026-09-23 17:37:37.585008+00	5	ESP32-CAM-PISCINA	2026-09-23 21:37:36.238352+00
768	4	2026-09-23 17:37:39.272938+00	5	ESP32-CAM-PISCINA	2026-09-23 21:37:37.932811+00
769	4	2026-09-23 17:37:41.885206+00	0	ESP32-CAM-PISCINA	2026-09-23 21:37:40.528123+00
770	4	2026-09-23 17:37:47.482934+00	0	ESP32-CAM-PISCINA	2026-09-23 21:37:46.129477+00
771	4	2026-09-23 17:37:49.182071+00	0	ESP32-CAM-PISCINA	2026-09-23 21:37:47.843209+00
772	4	2026-09-23 17:37:52.086888+00	0	ESP32-CAM-PISCINA	2026-09-23 21:37:50.741113+00
773	4	2026-09-23 17:37:59.450456+00	0	ESP32-CAM-PISCINA	2026-09-23 21:37:58.114123+00
774	4	2026-09-23 17:38:03.049931+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:01.695978+00
775	4	2026-09-23 17:38:04.828706+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:03.470347+00
776	4	2026-09-23 17:38:07.153528+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:05.784536+00
777	4	2026-09-23 17:38:10.870854+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:09.517251+00
778	4	2026-09-23 17:38:14.604172+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:13.214477+00
779	4	2026-09-23 17:38:18.221097+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:16.858651+00
780	4	2026-09-23 17:38:21.823924+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:20.469979+00
781	4	2026-09-23 17:38:25.348659+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:23.99989+00
782	4	2026-09-23 17:38:29.120588+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:27.779204+00
783	4	2026-09-23 17:38:32.88865+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:31.531289+00
784	4	2026-09-23 17:38:36.483861+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:35.114657+00
785	4	2026-09-23 17:38:39.983097+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:38.611661+00
786	4	2026-09-23 17:38:43.666881+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:42.30935+00
787	4	2026-09-23 17:38:47.238584+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:45.879021+00
788	4	2026-09-23 17:38:51.010413+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:49.640422+00
789	4	2026-09-23 17:38:55.509099+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:54.159599+00
790	4	2026-09-23 17:38:58.992826+00	0	ESP32-CAM-PISCINA	2026-09-23 21:38:57.636386+00
791	4	2026-09-23 17:39:01.888077+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:00.518177+00
792	4	2026-09-23 17:39:05.411704+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:04.053699+00
793	4	2026-09-23 17:39:08.964792+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:07.603346+00
794	4	2026-09-23 17:39:12.856241+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:11.488317+00
795	4	2026-09-23 17:39:16.256586+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:14.928322+00
796	4	2026-09-23 17:39:19.996859+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:18.645392+00
797	4	2026-09-23 17:39:23.579863+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:22.219803+00
798	4	2026-09-23 17:39:27.269268+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:25.891937+00
799	4	2026-09-23 17:39:31.118492+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:29.758343+00
800	4	2026-09-23 17:39:34.805094+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:33.452659+00
801	4	2026-09-23 17:39:39.137492+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:37.764385+00
802	4	2026-09-23 17:39:42.799821+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:41.420322+00
803	4	2026-09-23 17:39:46.258538+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:44.879599+00
804	4	2026-09-23 17:39:49.851316+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:48.48561+00
805	4	2026-09-23 17:39:53.306394+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:51.933323+00
806	4	2026-09-23 17:39:57.016864+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:55.648409+00
807	4	2026-09-23 17:40:00.706024+00	0	ESP32-CAM-PISCINA	2026-09-23 21:39:59.302168+00
808	4	2026-09-23 17:40:04.287+00	0	ESP32-CAM-PISCINA	2026-09-23 21:40:02.892661+00
809	4	2026-09-23 17:40:14.506016+00	0	ESP32-CAM-PISCINA	2026-09-23 21:40:13.100735+00
810	4	2026-09-23 17:40:24.147116+00	0	ESP32-CAM-PISCINA	2026-09-23 21:40:22.780813+00
811	4	2026-09-23 17:40:26.05138+00	0	ESP32-CAM-PISCINA	2026-09-23 21:40:24.686604+00
812	4	2026-09-23 17:40:32.631802+00	0	ESP32-CAM-PISCINA	2026-09-23 21:40:31.257208+00
813	4	2026-09-23 17:40:36.446565+00	0	ESP32-CAM-PISCINA	2026-09-23 21:40:35.048108+00
814	4	2026-09-23 17:40:38.413728+00	0	ESP32-CAM-PISCINA	2026-09-23 21:40:37.033976+00
815	4	2026-09-23 17:40:44.479835+00	0	ESP32-CAM-PISCINA	2026-09-23 21:40:43.113537+00
816	4	2026-09-23 17:40:46.510915+00	0	ESP32-CAM-PISCINA	2026-09-23 21:40:45.124461+00
817	4	2026-09-23 17:40:48.81477+00	0	ESP32-CAM-PISCINA	2026-09-23 21:40:47.45613+00
818	4	2026-09-23 17:40:55.088723+00	0	ESP32-CAM-PISCINA	2026-09-23 21:40:53.71644+00
819	4	2026-09-23 17:40:56.976672+00	0	ESP32-CAM-PISCINA	2026-09-23 21:40:55.615345+00
820	4	2026-09-23 17:40:58.892942+00	0	ESP32-CAM-PISCINA	2026-09-23 21:40:57.518907+00
821	4	2026-09-23 17:41:05.064378+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:03.718663+00
822	4	2026-09-23 17:41:06.749615+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:05.401764+00
823	4	2026-09-23 17:41:08.50492+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:07.144456+00
824	4	2026-09-23 17:41:14.228127+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:12.85413+00
825	4	2026-09-23 17:41:16.123638+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:14.759701+00
826	4	2026-09-23 17:41:18.037038+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:16.679786+00
827	4	2026-09-23 17:41:23.958373+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:22.597104+00
828	4	2026-09-23 17:41:25.746514+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:24.388814+00
829	4	2026-09-23 17:41:29.351101+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:27.992352+00
830	4	2026-09-23 17:41:31.078703+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:29.711803+00
831	4	2026-09-23 17:41:34.757269+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:33.399+00
832	4	2026-09-23 17:41:36.590292+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:35.234962+00
833	4	2026-09-23 17:41:38.362562+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:37.007857+00
834	4	2026-09-23 17:41:40.537572+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:39.190944+00
835	4	2026-09-23 17:41:44.375031+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:43.005529+00
836	4	2026-09-23 17:41:47.972817+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:46.616113+00
837	4	2026-09-23 17:41:51.551734+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:50.166065+00
838	4	2026-09-23 17:41:55.21357+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:53.829437+00
839	4	2026-09-23 17:41:58.774606+00	0	ESP32-CAM-PISCINA	2026-09-23 21:41:57.420117+00
840	4	2026-09-23 17:42:02.404201+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:01.039972+00
841	4	2026-09-23 17:42:05.999237+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:04.637091+00
842	4	2026-09-23 17:42:09.802113+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:08.451726+00
843	4	2026-09-23 17:42:13.472649+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:12.122121+00
844	4	2026-09-23 17:42:16.956264+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:15.614576+00
845	4	2026-09-23 17:42:20.637741+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:19.267142+00
846	4	2026-09-23 17:42:24.158517+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:22.803766+00
847	4	2026-09-23 17:42:27.568926+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:26.213298+00
848	4	2026-09-23 17:42:30.984808+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:29.642564+00
849	4	2026-09-23 17:42:34.562244+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:33.166917+00
850	4	2026-09-23 17:42:37.96762+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:36.604168+00
851	4	2026-09-23 17:42:41.450981+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:40.082914+00
852	4	2026-09-23 17:42:44.878135+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:43.493295+00
853	4	2026-09-23 17:42:48.645952+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:47.297391+00
854	4	2026-09-23 17:42:51.949558+00	1	ESP32-CAM-PISCINA	2026-09-23 21:42:50.582473+00
855	4	2026-09-23 17:42:55.38219+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:54.022495+00
856	4	2026-09-23 17:42:58.858157+00	0	ESP32-CAM-PISCINA	2026-09-23 21:42:57.518955+00
857	4	2026-09-23 17:43:02.063809+00	0	ESP32-CAM-PISCINA	2026-09-23 21:43:00.721465+00
858	4	2026-09-23 17:43:05.463314+00	0	ESP32-CAM-PISCINA	2026-09-23 21:43:04.1148+00
859	4	2026-09-23 17:43:08.910957+00	0	ESP32-CAM-PISCINA	2026-09-23 21:43:07.55723+00
860	4	2026-09-23 17:43:12.422007+00	0	ESP32-CAM-PISCINA	2026-09-23 21:43:11.071288+00
861	4	2026-09-23 17:43:15.845109+00	0	ESP32-CAM-PISCINA	2026-09-23 21:43:14.492455+00
862	4	2026-09-23 17:43:19.435913+00	0	ESP32-CAM-PISCINA	2026-09-23 21:43:18.101728+00
863	4	2026-09-23 17:43:22.830533+00	0	ESP32-CAM-PISCINA	2026-09-23 21:43:21.459176+00
864	4	2026-09-23 17:43:26.143967+00	0	ESP32-CAM-PISCINA	2026-09-23 21:43:24.790014+00
865	4	2026-09-23 17:43:29.436326+00	0	ESP32-CAM-PISCINA	2026-09-23 21:43:28.090963+00
866	4	2026-09-23 17:43:32.857916+00	0	ESP32-CAM-PISCINA	2026-09-23 21:43:31.473648+00
867	4	2026-09-23 17:43:36.344299+00	0	ESP32-CAM-PISCINA	2026-09-23 21:43:34.955577+00
868	4	2026-09-23 17:43:39.954864+00	0	ESP32-CAM-PISCINA	2026-09-23 21:43:38.602299+00
869	4	2026-09-23 17:43:43.36254+00	0	ESP32-CAM-PISCINA	2026-09-23 21:43:42.013089+00
1376	15	2026-10-01 13:00:00+00	32	ESP32-CAM	2026-10-27 04:54:42.708718+00
1377	15	2026-10-01 14:00:00+00	31	ESP32-CAM	2026-10-27 04:54:42.708718+00
1378	15	2026-10-01 15:00:00+00	34	ESP32-CAM	2026-10-27 04:54:42.708718+00
1379	15	2026-10-01 16:00:00+00	26	ESP32-CAM	2026-10-27 04:54:42.708718+00
1380	15	2026-10-01 17:00:00+00	8	ESP32-CAM	2026-10-27 04:54:42.708718+00
1381	15	2026-10-01 18:00:00+00	10	ESP32-CAM	2026-10-27 04:54:42.708718+00
1382	15	2026-10-01 19:00:00+00	0	ESP32-CAM	2026-10-27 04:54:42.708718+00
1383	15	2026-10-01 20:00:00+00	0	ESP32-CAM	2026-10-27 04:54:42.708718+00
1384	16	2026-10-02 08:00:00+00	0	ESP32-CAM	2026-10-27 04:54:48.924643+00
1385	16	2026-10-02 09:00:00+00	11	ESP32-CAM	2026-10-27 04:54:48.924643+00
1386	16	2026-10-02 10:00:00+00	17	ESP32-CAM	2026-10-27 04:54:48.924643+00
1387	16	2026-10-02 11:00:00+00	33	ESP32-CAM	2026-10-27 04:54:48.924643+00
1388	16	2026-10-02 12:00:00+00	34	ESP32-CAM	2026-10-27 04:54:48.924643+00
1389	16	2026-10-02 13:00:00+00	27	ESP32-CAM	2026-10-27 04:54:48.924643+00
1390	16	2026-10-02 14:00:00+00	30	ESP32-CAM	2026-10-27 04:54:48.924643+00
1391	16	2026-10-02 15:00:00+00	31	ESP32-CAM	2026-10-27 04:54:48.924643+00
1392	16	2026-10-02 16:00:00+00	40	ESP32-CAM	2026-10-27 04:54:48.924643+00
1393	16	2026-10-02 17:00:00+00	15	ESP32-CAM	2026-10-27 04:54:48.924643+00
1394	16	2026-10-02 18:00:00+00	9	ESP32-CAM	2026-10-27 04:54:48.924643+00
1395	16	2026-10-02 19:00:00+00	0	ESP32-CAM	2026-10-27 04:54:48.924643+00
1396	16	2026-10-02 20:00:00+00	1	ESP32-CAM	2026-10-27 04:54:48.924643+00
1397	17	2026-10-03 08:00:00+00	4	ESP32-CAM	2026-10-27 04:54:55.111034+00
1398	17	2026-10-03 09:00:00+00	38	ESP32-CAM	2026-10-27 04:54:55.111034+00
1399	17	2026-10-03 10:00:00+00	28	ESP32-CAM	2026-10-27 04:54:55.111034+00
1400	17	2026-10-03 11:00:00+00	50	ESP32-CAM	2026-10-27 04:54:55.111034+00
1401	17	2026-10-03 12:00:00+00	52	ESP32-CAM	2026-10-27 04:54:55.111034+00
1402	17	2026-10-03 13:00:00+00	66	ESP32-CAM	2026-10-27 04:54:55.111034+00
1403	17	2026-10-03 14:00:00+00	73	ESP32-CAM	2026-10-27 04:54:55.111034+00
1404	17	2026-10-03 15:00:00+00	66	ESP32-CAM	2026-10-27 04:54:55.111034+00
1405	17	2026-10-03 16:00:00+00	53	ESP32-CAM	2026-10-27 04:54:55.111034+00
1406	17	2026-10-03 17:00:00+00	18	ESP32-CAM	2026-10-27 04:54:55.111034+00
1407	17	2026-10-03 18:00:00+00	23	ESP32-CAM	2026-10-27 04:54:55.111034+00
1408	17	2026-10-03 19:00:00+00	5	ESP32-CAM	2026-10-27 04:54:55.111034+00
1409	17	2026-10-03 20:00:00+00	3	ESP32-CAM	2026-10-27 04:54:55.111034+00
1410	18	2026-10-04 08:00:00+00	4	ESP32-CAM	2026-10-27 04:55:01.206031+00
1411	18	2026-10-04 09:00:00+00	32	ESP32-CAM	2026-10-27 04:55:01.206031+00
1412	18	2026-10-04 10:00:00+00	20	ESP32-CAM	2026-10-27 04:55:01.206031+00
1413	18	2026-10-04 11:00:00+00	46	ESP32-CAM	2026-10-27 04:55:01.206031+00
1414	18	2026-10-04 12:00:00+00	52	ESP32-CAM	2026-10-27 04:55:01.206031+00
1415	18	2026-10-04 13:00:00+00	51	ESP32-CAM	2026-10-27 04:55:01.206031+00
1416	18	2026-10-04 14:00:00+00	45	ESP32-CAM	2026-10-27 04:55:01.206031+00
1417	18	2026-10-04 15:00:00+00	59	ESP32-CAM	2026-10-27 04:55:01.206031+00
1418	18	2026-10-04 16:00:00+00	54	ESP32-CAM	2026-10-27 04:55:01.206031+00
1419	18	2026-10-04 17:00:00+00	21	ESP32-CAM	2026-10-27 04:55:01.206031+00
1420	18	2026-10-04 18:00:00+00	15	ESP32-CAM	2026-10-27 04:55:01.206031+00
1421	18	2026-10-04 19:00:00+00	0	ESP32-CAM	2026-10-27 04:55:01.206031+00
1422	18	2026-10-04 20:00:00+00	6	ESP32-CAM	2026-10-27 04:55:01.206031+00
1423	19	2026-10-05 08:00:00+00	1	ESP32-CAM	2026-10-27 04:55:07.240205+00
1424	19	2026-10-05 09:00:00+00	14	ESP32-CAM	2026-10-27 04:55:07.240205+00
1425	19	2026-10-05 10:00:00+00	15	ESP32-CAM	2026-10-27 04:55:07.240205+00
1426	19	2026-10-05 11:00:00+00	34	ESP32-CAM	2026-10-27 04:55:07.240205+00
1427	19	2026-10-05 12:00:00+00	45	ESP32-CAM	2026-10-27 04:55:07.240205+00
1428	19	2026-10-05 13:00:00+00	36	ESP32-CAM	2026-10-27 04:55:07.240205+00
1429	19	2026-10-05 14:00:00+00	38	ESP32-CAM	2026-10-27 04:55:07.240205+00
1430	19	2026-10-05 15:00:00+00	35	ESP32-CAM	2026-10-27 04:55:07.240205+00
1431	19	2026-10-05 16:00:00+00	28	ESP32-CAM	2026-10-27 04:55:07.240205+00
1432	19	2026-10-05 17:00:00+00	13	ESP32-CAM	2026-10-27 04:55:07.240205+00
1433	19	2026-10-05 18:00:00+00	11	ESP32-CAM	2026-10-27 04:55:07.240205+00
1434	19	2026-10-05 19:00:00+00	4	ESP32-CAM	2026-10-27 04:55:07.240205+00
1435	19	2026-10-05 20:00:00+00	4	ESP32-CAM	2026-10-27 04:55:07.240205+00
1436	5	2026-10-06 08:00:00+00	1	ESP32-CAM	2026-10-27 04:55:13.284201+00
1437	5	2026-10-06 09:00:00+00	9	ESP32-CAM	2026-10-27 04:55:13.284201+00
1438	5	2026-10-06 10:00:00+00	11	ESP32-CAM	2026-10-27 04:55:13.284201+00
1439	5	2026-10-06 11:00:00+00	39	ESP32-CAM	2026-10-27 04:55:13.284201+00
1440	5	2026-10-06 12:00:00+00	30	ESP32-CAM	2026-10-27 04:55:13.284201+00
1441	5	2026-10-06 13:00:00+00	36	ESP32-CAM	2026-10-27 04:55:13.284201+00
1442	5	2026-10-06 14:00:00+00	30	ESP32-CAM	2026-10-27 04:55:13.284201+00
1443	5	2026-10-06 15:00:00+00	25	ESP32-CAM	2026-10-27 04:55:13.284201+00
1444	5	2026-10-06 16:00:00+00	34	ESP32-CAM	2026-10-27 04:55:13.284201+00
1445	5	2026-10-06 17:00:00+00	16	ESP32-CAM	2026-10-27 04:55:13.284201+00
1446	5	2026-10-06 18:00:00+00	13	ESP32-CAM	2026-10-27 04:55:13.284201+00
1447	5	2026-10-06 19:00:00+00	1	ESP32-CAM	2026-10-27 04:55:13.284201+00
1448	5	2026-10-06 20:00:00+00	2	ESP32-CAM	2026-10-27 04:55:13.284201+00
1449	6	2026-10-07 08:00:00+00	2	ESP32-CAM	2026-10-27 04:55:19.367453+00
1450	6	2026-10-07 09:00:00+00	16	ESP32-CAM	2026-10-27 04:55:19.367453+00
1451	6	2026-10-07 10:00:00+00	8	ESP32-CAM	2026-10-27 04:55:19.367453+00
1452	6	2026-10-07 11:00:00+00	25	ESP32-CAM	2026-10-27 04:55:19.367453+00
1453	6	2026-10-07 12:00:00+00	39	ESP32-CAM	2026-10-27 04:55:19.367453+00
1454	6	2026-10-07 13:00:00+00	36	ESP32-CAM	2026-10-27 04:55:19.367453+00
1455	6	2026-10-07 14:00:00+00	26	ESP32-CAM	2026-10-27 04:55:19.367453+00
1456	6	2026-10-07 15:00:00+00	32	ESP32-CAM	2026-10-27 04:55:19.367453+00
1457	6	2026-10-07 16:00:00+00	29	ESP32-CAM	2026-10-27 04:55:19.367453+00
1458	6	2026-10-07 17:00:00+00	13	ESP32-CAM	2026-10-27 04:55:19.367453+00
1459	6	2026-10-07 18:00:00+00	10	ESP32-CAM	2026-10-27 04:55:19.367453+00
1460	6	2026-10-07 19:00:00+00	3	ESP32-CAM	2026-10-27 04:55:19.367453+00
1461	6	2026-10-07 20:00:00+00	3	ESP32-CAM	2026-10-27 04:55:19.367453+00
1462	20	2026-10-08 08:00:00+00	0	ESP32-CAM	2026-10-27 04:55:25.418761+00
1463	20	2026-10-08 09:00:00+00	22	ESP32-CAM	2026-10-27 04:55:25.418761+00
1464	20	2026-10-08 10:00:00+00	11	ESP32-CAM	2026-10-27 04:55:25.418761+00
1465	20	2026-10-08 11:00:00+00	44	ESP32-CAM	2026-10-27 04:55:25.418761+00
1466	20	2026-10-08 12:00:00+00	39	ESP32-CAM	2026-10-27 04:55:25.418761+00
1467	20	2026-10-08 13:00:00+00	44	ESP32-CAM	2026-10-27 04:55:25.418761+00
1468	20	2026-10-08 14:00:00+00	53	ESP32-CAM	2026-10-27 04:55:25.418761+00
1469	20	2026-10-08 15:00:00+00	50	ESP32-CAM	2026-10-27 04:55:25.418761+00
1470	20	2026-10-08 16:00:00+00	49	ESP32-CAM	2026-10-27 04:55:25.418761+00
1471	20	2026-10-08 17:00:00+00	22	ESP32-CAM	2026-10-27 04:55:25.418761+00
1472	20	2026-10-08 18:00:00+00	18	ESP32-CAM	2026-10-27 04:55:25.418761+00
1473	20	2026-10-08 19:00:00+00	3	ESP32-CAM	2026-10-27 04:55:25.418761+00
1474	20	2026-10-08 20:00:00+00	5	ESP32-CAM	2026-10-27 04:55:25.418761+00
1475	21	2026-10-09 08:00:00+00	2	ESP32-CAM	2026-10-27 04:55:31.529866+00
1476	21	2026-10-09 09:00:00+00	11	ESP32-CAM	2026-10-27 04:55:31.529866+00
1477	21	2026-10-09 10:00:00+00	18	ESP32-CAM	2026-10-27 04:55:31.529866+00
1478	21	2026-10-09 11:00:00+00	46	ESP32-CAM	2026-10-27 04:55:31.529866+00
1479	21	2026-10-09 12:00:00+00	31	ESP32-CAM	2026-10-27 04:55:31.529866+00
1480	21	2026-10-09 13:00:00+00	36	ESP32-CAM	2026-10-27 04:55:31.529866+00
1481	21	2026-10-09 14:00:00+00	35	ESP32-CAM	2026-10-27 04:55:31.529866+00
1482	21	2026-10-09 15:00:00+00	41	ESP32-CAM	2026-10-27 04:55:31.529866+00
1483	21	2026-10-09 16:00:00+00	33	ESP32-CAM	2026-10-27 04:55:31.529866+00
1484	21	2026-10-09 17:00:00+00	9	ESP32-CAM	2026-10-27 04:55:31.529866+00
1485	21	2026-10-09 18:00:00+00	19	ESP32-CAM	2026-10-27 04:55:31.529866+00
1486	21	2026-10-09 19:00:00+00	2	ESP32-CAM	2026-10-27 04:55:31.529866+00
1487	21	2026-10-09 20:00:00+00	2	ESP32-CAM	2026-10-27 04:55:31.529866+00
1488	7	2026-10-10 08:00:00+00	4	ESP32-CAM	2026-10-27 04:55:37.671142+00
1489	7	2026-10-10 09:00:00+00	24	ESP32-CAM	2026-10-27 04:55:37.671142+00
1490	7	2026-10-10 10:00:00+00	24	ESP32-CAM	2026-10-27 04:55:37.671142+00
1491	7	2026-10-10 11:00:00+00	53	ESP32-CAM	2026-10-27 04:55:37.671142+00
1492	7	2026-10-10 12:00:00+00	79	ESP32-CAM	2026-10-27 04:55:37.671142+00
1493	7	2026-10-10 13:00:00+00	56	ESP32-CAM	2026-10-27 04:55:37.671142+00
1494	7	2026-10-10 14:00:00+00	55	ESP32-CAM	2026-10-27 04:55:37.671142+00
1495	7	2026-10-10 15:00:00+00	72	ESP32-CAM	2026-10-27 04:55:37.671142+00
1496	7	2026-10-10 16:00:00+00	82	ESP32-CAM	2026-10-27 04:55:37.671142+00
1497	7	2026-10-10 17:00:00+00	22	ESP32-CAM	2026-10-27 04:55:37.671142+00
1498	7	2026-10-10 18:00:00+00	40	ESP32-CAM	2026-10-27 04:55:37.671142+00
1499	7	2026-10-10 19:00:00+00	5	ESP32-CAM	2026-10-27 04:55:37.671142+00
1500	7	2026-10-10 20:00:00+00	3	ESP32-CAM	2026-10-27 04:55:37.671142+00
1501	8	2026-10-11 08:00:00+00	6	ESP32-CAM	2026-10-27 04:55:43.701436+00
1502	8	2026-10-11 09:00:00+00	20	ESP32-CAM	2026-10-27 04:55:43.701436+00
1503	8	2026-10-11 10:00:00+00	27	ESP32-CAM	2026-10-27 04:55:43.701436+00
1504	8	2026-10-11 11:00:00+00	62	ESP32-CAM	2026-10-27 04:55:43.701436+00
1505	8	2026-10-11 12:00:00+00	61	ESP32-CAM	2026-10-27 04:55:43.701436+00
1506	8	2026-10-11 13:00:00+00	54	ESP32-CAM	2026-10-27 04:55:43.701436+00
1507	8	2026-10-11 14:00:00+00	82	ESP32-CAM	2026-10-27 04:55:43.701436+00
1508	8	2026-10-11 15:00:00+00	78	ESP32-CAM	2026-10-27 04:55:43.701436+00
1509	8	2026-10-11 16:00:00+00	74	ESP32-CAM	2026-10-27 04:55:43.701436+00
1510	8	2026-10-11 17:00:00+00	24	ESP32-CAM	2026-10-27 04:55:43.701436+00
1511	8	2026-10-11 18:00:00+00	23	ESP32-CAM	2026-10-27 04:55:43.701436+00
1512	8	2026-10-11 19:00:00+00	4	ESP32-CAM	2026-10-27 04:55:43.701436+00
1513	8	2026-10-11 20:00:00+00	4	ESP32-CAM	2026-10-27 04:55:43.701436+00
1514	9	2026-10-12 08:00:00+00	0	ESP32-CAM	2026-10-27 04:55:49.808329+00
1515	9	2026-10-12 09:00:00+00	11	ESP32-CAM	2026-10-27 04:55:49.808329+00
1516	9	2026-10-12 10:00:00+00	14	ESP32-CAM	2026-10-27 04:55:49.808329+00
1517	9	2026-10-12 11:00:00+00	40	ESP32-CAM	2026-10-27 04:55:49.808329+00
1518	9	2026-10-12 12:00:00+00	47	ESP32-CAM	2026-10-27 04:55:49.808329+00
1519	9	2026-10-12 13:00:00+00	31	ESP32-CAM	2026-10-27 04:55:49.808329+00
1520	9	2026-10-12 14:00:00+00	47	ESP32-CAM	2026-10-27 04:55:49.808329+00
1521	9	2026-10-12 15:00:00+00	36	ESP32-CAM	2026-10-27 04:55:49.808329+00
1522	9	2026-10-12 16:00:00+00	53	ESP32-CAM	2026-10-27 04:55:49.808329+00
1523	9	2026-10-12 17:00:00+00	23	ESP32-CAM	2026-10-27 04:55:49.808329+00
1524	9	2026-10-12 18:00:00+00	22	ESP32-CAM	2026-10-27 04:55:49.808329+00
1525	9	2026-10-12 19:00:00+00	3	ESP32-CAM	2026-10-27 04:55:49.808329+00
1526	9	2026-10-12 20:00:00+00	4	ESP32-CAM	2026-10-27 04:55:49.808329+00
1527	22	2026-10-13 08:00:00+00	3	ESP32-CAM	2026-10-27 04:55:55.820886+00
1528	22	2026-10-13 09:00:00+00	23	ESP32-CAM	2026-10-27 04:55:55.820886+00
1529	22	2026-10-13 10:00:00+00	22	ESP32-CAM	2026-10-27 04:55:55.820886+00
1530	22	2026-10-13 11:00:00+00	38	ESP32-CAM	2026-10-27 04:55:55.820886+00
1531	22	2026-10-13 12:00:00+00	43	ESP32-CAM	2026-10-27 04:55:55.820886+00
1532	22	2026-10-13 13:00:00+00	42	ESP32-CAM	2026-10-27 04:55:55.820886+00
1533	22	2026-10-13 14:00:00+00	40	ESP32-CAM	2026-10-27 04:55:55.820886+00
1534	22	2026-10-13 15:00:00+00	47	ESP32-CAM	2026-10-27 04:55:55.820886+00
1535	22	2026-10-13 16:00:00+00	51	ESP32-CAM	2026-10-27 04:55:55.820886+00
1536	22	2026-10-13 17:00:00+00	11	ESP32-CAM	2026-10-27 04:55:55.820886+00
1537	22	2026-10-13 18:00:00+00	10	ESP32-CAM	2026-10-27 04:55:55.820886+00
1538	22	2026-10-13 19:00:00+00	0	ESP32-CAM	2026-10-27 04:55:55.820886+00
1539	22	2026-10-13 20:00:00+00	1	ESP32-CAM	2026-10-27 04:55:55.820886+00
1540	10	2026-10-14 08:00:00+00	1	ESP32-CAM	2026-10-27 04:56:01.932533+00
1541	10	2026-10-14 09:00:00+00	13	ESP32-CAM	2026-10-27 04:56:01.932533+00
1542	10	2026-10-14 10:00:00+00	11	ESP32-CAM	2026-10-27 04:56:01.932533+00
1543	10	2026-10-14 11:00:00+00	40	ESP32-CAM	2026-10-27 04:56:01.932533+00
1544	10	2026-10-14 12:00:00+00	32	ESP32-CAM	2026-10-27 04:56:01.932533+00
1545	10	2026-10-14 13:00:00+00	38	ESP32-CAM	2026-10-27 04:56:01.932533+00
1546	10	2026-10-14 14:00:00+00	30	ESP32-CAM	2026-10-27 04:56:01.932533+00
1547	10	2026-10-14 15:00:00+00	38	ESP32-CAM	2026-10-27 04:56:01.932533+00
1548	10	2026-10-14 16:00:00+00	34	ESP32-CAM	2026-10-27 04:56:01.932533+00
1549	10	2026-10-14 17:00:00+00	23	ESP32-CAM	2026-10-27 04:56:01.932533+00
1550	10	2026-10-14 18:00:00+00	15	ESP32-CAM	2026-10-27 04:56:01.932533+00
1551	10	2026-10-14 19:00:00+00	0	ESP32-CAM	2026-10-27 04:56:01.932533+00
1552	10	2026-10-14 20:00:00+00	0	ESP32-CAM	2026-10-27 04:56:01.932533+00
1553	23	2026-10-15 08:00:00+00	3	ESP32-CAM	2026-10-27 04:56:08.012844+00
1554	23	2026-10-15 09:00:00+00	14	ESP32-CAM	2026-10-27 04:56:08.012844+00
1555	23	2026-10-15 10:00:00+00	21	ESP32-CAM	2026-10-27 04:56:08.012844+00
1556	23	2026-10-15 11:00:00+00	37	ESP32-CAM	2026-10-27 04:56:08.012844+00
1557	23	2026-10-15 12:00:00+00	48	ESP32-CAM	2026-10-27 04:56:08.012844+00
1558	23	2026-10-15 13:00:00+00	53	ESP32-CAM	2026-10-27 04:56:08.012844+00
1559	23	2026-10-15 14:00:00+00	44	ESP32-CAM	2026-10-27 04:56:08.012844+00
1560	23	2026-10-15 15:00:00+00	48	ESP32-CAM	2026-10-27 04:56:08.012844+00
1561	23	2026-10-15 16:00:00+00	42	ESP32-CAM	2026-10-27 04:56:08.012844+00
1562	23	2026-10-15 17:00:00+00	11	ESP32-CAM	2026-10-27 04:56:08.012844+00
1563	23	2026-10-15 18:00:00+00	22	ESP32-CAM	2026-10-27 04:56:08.012844+00
1564	23	2026-10-15 19:00:00+00	1	ESP32-CAM	2026-10-27 04:56:08.012844+00
1565	23	2026-10-15 20:00:00+00	0	ESP32-CAM	2026-10-27 04:56:08.012844+00
1566	24	2026-10-16 08:00:00+00	2	ESP32-CAM	2026-10-27 04:56:14.090042+00
1567	24	2026-10-16 09:00:00+00	13	ESP32-CAM	2026-10-27 04:56:14.090042+00
1568	24	2026-10-16 10:00:00+00	21	ESP32-CAM	2026-10-27 04:56:14.090042+00
1569	24	2026-10-16 11:00:00+00	33	ESP32-CAM	2026-10-27 04:56:14.090042+00
1570	24	2026-10-16 12:00:00+00	28	ESP32-CAM	2026-10-27 04:56:14.090042+00
1571	24	2026-10-16 13:00:00+00	27	ESP32-CAM	2026-10-27 04:56:14.090042+00
1572	24	2026-10-16 14:00:00+00	42	ESP32-CAM	2026-10-27 04:56:14.090042+00
1573	24	2026-10-16 15:00:00+00	32	ESP32-CAM	2026-10-27 04:56:14.090042+00
1574	24	2026-10-16 16:00:00+00	29	ESP32-CAM	2026-10-27 04:56:14.090042+00
1575	24	2026-10-16 17:00:00+00	20	ESP32-CAM	2026-10-27 04:56:14.090042+00
1576	24	2026-10-16 18:00:00+00	19	ESP32-CAM	2026-10-27 04:56:14.090042+00
1577	24	2026-10-16 19:00:00+00	1	ESP32-CAM	2026-10-27 04:56:14.090042+00
1578	24	2026-10-16 20:00:00+00	0	ESP32-CAM	2026-10-27 04:56:14.090042+00
1579	25	2026-10-17 08:00:00+00	0	ESP32-CAM	2026-10-27 04:56:20.133078+00
1580	25	2026-10-17 09:00:00+00	35	ESP32-CAM	2026-10-27 04:56:20.133078+00
1581	25	2026-10-17 10:00:00+00	33	ESP32-CAM	2026-10-27 04:56:20.133078+00
1582	25	2026-10-17 11:00:00+00	68	ESP32-CAM	2026-10-27 04:56:20.133078+00
1583	25	2026-10-17 12:00:00+00	76	ESP32-CAM	2026-10-27 04:56:20.133078+00
1584	25	2026-10-17 13:00:00+00	80	ESP32-CAM	2026-10-27 04:56:20.133078+00
1585	25	2026-10-17 14:00:00+00	64	ESP32-CAM	2026-10-27 04:56:20.133078+00
1586	25	2026-10-17 15:00:00+00	79	ESP32-CAM	2026-10-27 04:56:20.133078+00
1587	25	2026-10-17 16:00:00+00	90	ESP32-CAM	2026-10-27 04:56:20.133078+00
1588	25	2026-10-17 17:00:00+00	20	ESP32-CAM	2026-10-27 04:56:20.133078+00
1589	25	2026-10-17 18:00:00+00	40	ESP32-CAM	2026-10-27 04:56:20.133078+00
1590	25	2026-10-17 19:00:00+00	5	ESP32-CAM	2026-10-27 04:56:20.133078+00
1591	25	2026-10-17 20:00:00+00	1	ESP32-CAM	2026-10-27 04:56:20.133078+00
1592	11	2026-10-18 08:00:00+00	2	ESP32-CAM	2026-10-27 04:56:26.215376+00
1593	11	2026-10-18 09:00:00+00	19	ESP32-CAM	2026-10-27 04:56:26.215376+00
1594	11	2026-10-18 10:00:00+00	31	ESP32-CAM	2026-10-27 04:56:26.215376+00
1595	11	2026-10-18 11:00:00+00	87	ESP32-CAM	2026-10-27 04:56:26.215376+00
1596	11	2026-10-18 12:00:00+00	56	ESP32-CAM	2026-10-27 04:56:26.215376+00
1597	11	2026-10-18 13:00:00+00	79	ESP32-CAM	2026-10-27 04:56:26.215376+00
1598	11	2026-10-18 14:00:00+00	53	ESP32-CAM	2026-10-27 04:56:26.215376+00
1599	11	2026-10-18 15:00:00+00	66	ESP32-CAM	2026-10-27 04:56:26.215376+00
1600	11	2026-10-18 16:00:00+00	82	ESP32-CAM	2026-10-27 04:56:26.215376+00
1601	11	2026-10-18 17:00:00+00	21	ESP32-CAM	2026-10-27 04:56:26.215376+00
1602	11	2026-10-18 18:00:00+00	31	ESP32-CAM	2026-10-27 04:56:26.215376+00
1603	11	2026-10-18 19:00:00+00	1	ESP32-CAM	2026-10-27 04:56:26.215376+00
1604	11	2026-10-18 20:00:00+00	7	ESP32-CAM	2026-10-27 04:56:26.215376+00
1605	26	2026-10-19 08:00:00+00	1	ESP32-CAM	2026-10-27 04:56:32.382378+00
1606	26	2026-10-19 09:00:00+00	16	ESP32-CAM	2026-10-27 04:56:32.382378+00
1607	26	2026-10-19 10:00:00+00	10	ESP32-CAM	2026-10-27 04:56:32.382378+00
1608	26	2026-10-19 11:00:00+00	40	ESP32-CAM	2026-10-27 04:56:32.382378+00
1609	26	2026-10-19 12:00:00+00	39	ESP32-CAM	2026-10-27 04:56:32.382378+00
1610	26	2026-10-19 13:00:00+00	32	ESP32-CAM	2026-10-27 04:56:32.382378+00
1611	26	2026-10-19 14:00:00+00	40	ESP32-CAM	2026-10-27 04:56:32.382378+00
1612	26	2026-10-19 15:00:00+00	32	ESP32-CAM	2026-10-27 04:56:32.382378+00
1613	26	2026-10-19 16:00:00+00	54	ESP32-CAM	2026-10-27 04:56:32.382378+00
1614	26	2026-10-19 17:00:00+00	14	ESP32-CAM	2026-10-27 04:56:32.382378+00
1615	26	2026-10-19 18:00:00+00	19	ESP32-CAM	2026-10-27 04:56:32.382378+00
1616	26	2026-10-19 19:00:00+00	2	ESP32-CAM	2026-10-27 04:56:32.382378+00
1617	26	2026-10-19 20:00:00+00	2	ESP32-CAM	2026-10-27 04:56:32.382378+00
1618	27	2026-10-20 08:00:00+00	0	ESP32-CAM	2026-10-27 04:56:38.424491+00
1619	27	2026-10-20 09:00:00+00	12	ESP32-CAM	2026-10-27 04:56:38.424491+00
1620	27	2026-10-20 10:00:00+00	22	ESP32-CAM	2026-10-27 04:56:38.424491+00
1621	27	2026-10-20 11:00:00+00	43	ESP32-CAM	2026-10-27 04:56:38.424491+00
1622	27	2026-10-20 12:00:00+00	50	ESP32-CAM	2026-10-27 04:56:38.424491+00
1623	27	2026-10-20 13:00:00+00	37	ESP32-CAM	2026-10-27 04:56:38.424491+00
1624	27	2026-10-20 14:00:00+00	32	ESP32-CAM	2026-10-27 04:56:38.424491+00
1625	27	2026-10-20 15:00:00+00	41	ESP32-CAM	2026-10-27 04:56:38.424491+00
1626	27	2026-10-20 16:00:00+00	29	ESP32-CAM	2026-10-27 04:56:38.424491+00
1627	27	2026-10-20 17:00:00+00	21	ESP32-CAM	2026-10-27 04:56:38.424491+00
1628	27	2026-10-20 18:00:00+00	12	ESP32-CAM	2026-10-27 04:56:38.424491+00
1629	27	2026-10-20 19:00:00+00	0	ESP32-CAM	2026-10-27 04:56:38.424491+00
1630	27	2026-10-20 20:00:00+00	1	ESP32-CAM	2026-10-27 04:56:38.424491+00
1809	46	2026-11-01 08:00:00+00	6	ESP32-CAM	2026-11-20 01:38:19.933703+00
1810	46	2026-11-01 09:00:00+00	17	ESP32-CAM	2026-11-20 01:38:19.933703+00
1811	46	2026-11-01 10:00:00+00	19	ESP32-CAM	2026-11-20 01:38:19.933703+00
1812	46	2026-11-01 11:00:00+00	50	ESP32-CAM	2026-11-20 01:38:19.933703+00
1813	46	2026-11-01 12:00:00+00	62	ESP32-CAM	2026-11-20 01:38:19.933703+00
1814	46	2026-11-01 13:00:00+00	72	ESP32-CAM	2026-11-20 01:38:19.933703+00
1815	46	2026-11-01 14:00:00+00	55	ESP32-CAM	2026-11-20 01:38:19.933703+00
1816	46	2026-11-01 15:00:00+00	50	ESP32-CAM	2026-11-20 01:38:19.933703+00
1817	46	2026-11-01 16:00:00+00	45	ESP32-CAM	2026-11-20 01:38:19.933703+00
1818	46	2026-11-01 17:00:00+00	20	ESP32-CAM	2026-11-20 01:38:19.933703+00
1819	46	2026-11-01 18:00:00+00	29	ESP32-CAM	2026-11-20 01:38:19.933703+00
1820	46	2026-11-01 19:00:00+00	5	ESP32-CAM	2026-11-20 01:38:19.933703+00
1821	46	2026-11-01 20:00:00+00	6	ESP32-CAM	2026-11-20 01:38:19.933703+00
1822	47	2026-11-02 08:00:00+00	1	ESP32-CAM	2026-11-20 01:38:26.335491+00
1823	47	2026-11-02 09:00:00+00	12	ESP32-CAM	2026-11-20 01:38:26.335491+00
1824	47	2026-11-02 10:00:00+00	20	ESP32-CAM	2026-11-20 01:38:26.335491+00
1825	47	2026-11-02 11:00:00+00	47	ESP32-CAM	2026-11-20 01:38:26.335491+00
1826	47	2026-11-02 12:00:00+00	35	ESP32-CAM	2026-11-20 01:38:26.335491+00
1827	47	2026-11-02 13:00:00+00	33	ESP32-CAM	2026-11-20 01:38:26.335491+00
1828	47	2026-11-02 14:00:00+00	31	ESP32-CAM	2026-11-20 01:38:26.335491+00
1829	47	2026-11-02 15:00:00+00	35	ESP32-CAM	2026-11-20 01:38:26.335491+00
1830	47	2026-11-02 16:00:00+00	45	ESP32-CAM	2026-11-20 01:38:26.335491+00
1831	47	2026-11-02 17:00:00+00	20	ESP32-CAM	2026-11-20 01:38:26.335491+00
1832	47	2026-11-02 18:00:00+00	21	ESP32-CAM	2026-11-20 01:38:26.335491+00
1833	47	2026-11-02 19:00:00+00	3	ESP32-CAM	2026-11-20 01:38:26.335491+00
1834	47	2026-11-02 20:00:00+00	2	ESP32-CAM	2026-11-20 01:38:26.335491+00
1835	36	2026-11-03 08:00:00+00	5	ESP32-CAM	2026-11-20 01:38:32.549975+00
1836	36	2026-11-03 09:00:00+00	18	ESP32-CAM	2026-11-20 01:38:32.549975+00
1837	36	2026-11-03 10:00:00+00	18	ESP32-CAM	2026-11-20 01:38:32.549975+00
1838	36	2026-11-03 11:00:00+00	44	ESP32-CAM	2026-11-20 01:38:32.549975+00
1839	36	2026-11-03 12:00:00+00	49	ESP32-CAM	2026-11-20 01:38:32.549975+00
1840	36	2026-11-03 13:00:00+00	34	ESP32-CAM	2026-11-20 01:38:32.549975+00
1841	36	2026-11-03 14:00:00+00	33	ESP32-CAM	2026-11-20 01:38:32.549975+00
1842	36	2026-11-03 15:00:00+00	37	ESP32-CAM	2026-11-20 01:38:32.549975+00
1843	36	2026-11-03 16:00:00+00	37	ESP32-CAM	2026-11-20 01:38:32.549975+00
1844	36	2026-11-03 17:00:00+00	22	ESP32-CAM	2026-11-20 01:38:32.549975+00
1845	36	2026-11-03 18:00:00+00	23	ESP32-CAM	2026-11-20 01:38:32.549975+00
1846	36	2026-11-03 19:00:00+00	2	ESP32-CAM	2026-11-20 01:38:32.549975+00
1847	36	2026-11-03 20:00:00+00	0	ESP32-CAM	2026-11-20 01:38:32.549975+00
1848	37	2026-11-04 08:00:00+00	2	ESP32-CAM	2026-11-20 01:38:38.791319+00
1849	37	2026-11-04 09:00:00+00	11	ESP32-CAM	2026-11-20 01:38:38.791319+00
1850	37	2026-11-04 10:00:00+00	8	ESP32-CAM	2026-11-20 01:38:38.791319+00
1851	37	2026-11-04 11:00:00+00	35	ESP32-CAM	2026-11-20 01:38:38.791319+00
1852	37	2026-11-04 12:00:00+00	31	ESP32-CAM	2026-11-20 01:38:38.791319+00
1853	37	2026-11-04 13:00:00+00	25	ESP32-CAM	2026-11-20 01:38:38.791319+00
1854	37	2026-11-04 14:00:00+00	36	ESP32-CAM	2026-11-20 01:38:38.791319+00
1855	37	2026-11-04 15:00:00+00	37	ESP32-CAM	2026-11-20 01:38:38.791319+00
1856	37	2026-11-04 16:00:00+00	34	ESP32-CAM	2026-11-20 01:38:38.791319+00
1857	37	2026-11-04 17:00:00+00	13	ESP32-CAM	2026-11-20 01:38:38.791319+00
1858	37	2026-11-04 18:00:00+00	18	ESP32-CAM	2026-11-20 01:38:38.791319+00
1859	37	2026-11-04 19:00:00+00	3	ESP32-CAM	2026-11-20 01:38:38.791319+00
1860	37	2026-11-04 20:00:00+00	1	ESP32-CAM	2026-11-20 01:38:38.791319+00
1861	48	2026-11-05 08:00:00+00	1	ESP32-CAM	2026-11-20 01:38:45.108976+00
1862	48	2026-11-05 09:00:00+00	11	ESP32-CAM	2026-11-20 01:38:45.108976+00
1863	48	2026-11-05 10:00:00+00	20	ESP32-CAM	2026-11-20 01:38:45.108976+00
1864	48	2026-11-05 11:00:00+00	47	ESP32-CAM	2026-11-20 01:38:45.108976+00
1865	48	2026-11-05 12:00:00+00	47	ESP32-CAM	2026-11-20 01:38:45.108976+00
1866	48	2026-11-05 13:00:00+00	39	ESP32-CAM	2026-11-20 01:38:45.108976+00
1867	48	2026-11-05 14:00:00+00	34	ESP32-CAM	2026-11-20 01:38:45.108976+00
1868	48	2026-11-05 15:00:00+00	41	ESP32-CAM	2026-11-20 01:38:45.108976+00
1869	48	2026-11-05 16:00:00+00	37	ESP32-CAM	2026-11-20 01:38:45.108976+00
1870	48	2026-11-05 17:00:00+00	20	ESP32-CAM	2026-11-20 01:38:45.108976+00
1871	48	2026-11-05 18:00:00+00	16	ESP32-CAM	2026-11-20 01:38:45.108976+00
1872	48	2026-11-05 19:00:00+00	3	ESP32-CAM	2026-11-20 01:38:45.108976+00
1873	48	2026-11-05 20:00:00+00	0	ESP32-CAM	2026-11-20 01:38:45.108976+00
1874	49	2026-11-06 08:00:00+00	0	ESP32-CAM	2026-11-20 01:38:51.479597+00
1875	49	2026-11-06 09:00:00+00	9	ESP32-CAM	2026-11-20 01:38:51.479597+00
1876	49	2026-11-06 10:00:00+00	9	ESP32-CAM	2026-11-20 01:38:51.479597+00
1877	49	2026-11-06 11:00:00+00	35	ESP32-CAM	2026-11-20 01:38:51.479597+00
1878	49	2026-11-06 12:00:00+00	29	ESP32-CAM	2026-11-20 01:38:51.479597+00
1879	49	2026-11-06 13:00:00+00	35	ESP32-CAM	2026-11-20 01:38:51.479597+00
1880	49	2026-11-06 14:00:00+00	36	ESP32-CAM	2026-11-20 01:38:51.479597+00
1881	49	2026-11-06 15:00:00+00	42	ESP32-CAM	2026-11-20 01:38:51.479597+00
1882	49	2026-11-06 16:00:00+00	41	ESP32-CAM	2026-11-20 01:38:51.479597+00
1883	49	2026-11-06 17:00:00+00	13	ESP32-CAM	2026-11-20 01:38:51.479597+00
1884	49	2026-11-06 18:00:00+00	17	ESP32-CAM	2026-11-20 01:38:51.479597+00
1885	49	2026-11-06 19:00:00+00	2	ESP32-CAM	2026-11-20 01:38:51.479597+00
1631	12	2026-10-21 08:00:00+00	3	ESP32-CAM	2026-10-27 04:56:44.470673+00
1632	12	2026-10-21 09:00:00+00	11	ESP32-CAM	2026-10-27 04:56:44.470673+00
1633	12	2026-10-21 10:00:00+00	11	ESP32-CAM	2026-10-27 04:56:44.470673+00
1634	12	2026-10-21 11:00:00+00	49	ESP32-CAM	2026-10-27 04:56:44.470673+00
1635	12	2026-10-21 12:00:00+00	48	ESP32-CAM	2026-10-27 04:56:44.470673+00
1636	12	2026-10-21 13:00:00+00	51	ESP32-CAM	2026-10-27 04:56:44.470673+00
1637	12	2026-10-21 14:00:00+00	37	ESP32-CAM	2026-10-27 04:56:44.470673+00
1638	12	2026-10-21 15:00:00+00	40	ESP32-CAM	2026-10-27 04:56:44.470673+00
1639	12	2026-10-21 16:00:00+00	42	ESP32-CAM	2026-10-27 04:56:44.470673+00
1640	12	2026-10-21 17:00:00+00	14	ESP32-CAM	2026-10-27 04:56:44.470673+00
1641	12	2026-10-21 18:00:00+00	19	ESP32-CAM	2026-10-27 04:56:44.470673+00
1642	12	2026-10-21 19:00:00+00	1	ESP32-CAM	2026-10-27 04:56:44.470673+00
1643	12	2026-10-21 20:00:00+00	4	ESP32-CAM	2026-10-27 04:56:44.470673+00
1644	28	2026-10-22 08:00:00+00	0	ESP32-CAM	2026-10-27 04:56:50.614488+00
1645	28	2026-10-22 09:00:00+00	10	ESP32-CAM	2026-10-27 04:56:50.614488+00
1646	28	2026-10-22 10:00:00+00	8	ESP32-CAM	2026-10-27 04:56:50.614488+00
1647	28	2026-10-22 11:00:00+00	41	ESP32-CAM	2026-10-27 04:56:50.614488+00
1648	28	2026-10-22 12:00:00+00	44	ESP32-CAM	2026-10-27 04:56:50.614488+00
1649	28	2026-10-22 13:00:00+00	29	ESP32-CAM	2026-10-27 04:56:50.614488+00
1650	28	2026-10-22 14:00:00+00	33	ESP32-CAM	2026-10-27 04:56:50.614488+00
1651	28	2026-10-22 15:00:00+00	42	ESP32-CAM	2026-10-27 04:56:50.614488+00
1652	28	2026-10-22 16:00:00+00	37	ESP32-CAM	2026-10-27 04:56:50.614488+00
1653	28	2026-10-22 17:00:00+00	19	ESP32-CAM	2026-10-27 04:56:50.614488+00
1654	28	2026-10-22 18:00:00+00	8	ESP32-CAM	2026-10-27 04:56:50.614488+00
1655	28	2026-10-22 19:00:00+00	3	ESP32-CAM	2026-10-27 04:56:50.614488+00
1656	28	2026-10-22 20:00:00+00	1	ESP32-CAM	2026-10-27 04:56:50.614488+00
1657	29	2026-10-23 08:00:00+00	4	ESP32-CAM	2026-10-27 04:56:57.174124+00
1658	29	2026-10-23 09:00:00+00	12	ESP32-CAM	2026-10-27 04:56:57.174124+00
1659	29	2026-10-23 10:00:00+00	20	ESP32-CAM	2026-10-27 04:56:57.174124+00
1660	29	2026-10-23 11:00:00+00	33	ESP32-CAM	2026-10-27 04:56:57.174124+00
1661	29	2026-10-23 12:00:00+00	31	ESP32-CAM	2026-10-27 04:56:57.174124+00
1662	29	2026-10-23 13:00:00+00	46	ESP32-CAM	2026-10-27 04:56:57.174124+00
1663	29	2026-10-23 14:00:00+00	46	ESP32-CAM	2026-10-27 04:56:57.174124+00
1664	29	2026-10-23 15:00:00+00	47	ESP32-CAM	2026-10-27 04:56:57.174124+00
1665	29	2026-10-23 16:00:00+00	37	ESP32-CAM	2026-10-27 04:56:57.174124+00
1666	29	2026-10-23 17:00:00+00	15	ESP32-CAM	2026-10-27 04:56:57.174124+00
1667	29	2026-10-23 18:00:00+00	18	ESP32-CAM	2026-10-27 04:56:57.174124+00
1668	29	2026-10-23 19:00:00+00	3	ESP32-CAM	2026-10-27 04:56:57.174124+00
1669	29	2026-10-23 20:00:00+00	3	ESP32-CAM	2026-10-27 04:56:57.174124+00
1670	30	2026-10-24 08:00:00+00	2	ESP32-CAM	2026-10-27 04:57:03.288377+00
1671	30	2026-10-24 09:00:00+00	36	ESP32-CAM	2026-10-27 04:57:03.288377+00
1672	30	2026-10-24 10:00:00+00	20	ESP32-CAM	2026-10-27 04:57:03.288377+00
1673	30	2026-10-24 11:00:00+00	81	ESP32-CAM	2026-10-27 04:57:03.288377+00
1674	30	2026-10-24 12:00:00+00	81	ESP32-CAM	2026-10-27 04:57:03.288377+00
1675	30	2026-10-24 13:00:00+00	54	ESP32-CAM	2026-10-27 04:57:03.288377+00
1676	30	2026-10-24 14:00:00+00	74	ESP32-CAM	2026-10-27 04:57:03.288377+00
1677	30	2026-10-24 15:00:00+00	56	ESP32-CAM	2026-10-27 04:57:03.288377+00
1678	30	2026-10-24 16:00:00+00	70	ESP32-CAM	2026-10-27 04:57:03.288377+00
1679	30	2026-10-24 17:00:00+00	22	ESP32-CAM	2026-10-27 04:57:03.288377+00
1680	30	2026-10-24 18:00:00+00	28	ESP32-CAM	2026-10-27 04:57:03.288377+00
1681	30	2026-10-24 19:00:00+00	7	ESP32-CAM	2026-10-27 04:57:03.288377+00
1682	30	2026-10-24 20:00:00+00	6	ESP32-CAM	2026-10-27 04:57:03.288377+00
1683	13	2026-10-25 08:00:00+00	6	ESP32-CAM	2026-10-27 04:57:09.327359+00
1684	13	2026-10-25 09:00:00+00	32	ESP32-CAM	2026-10-27 04:57:09.327359+00
1685	13	2026-10-25 10:00:00+00	33	ESP32-CAM	2026-10-27 04:57:09.327359+00
1686	13	2026-10-25 11:00:00+00	47	ESP32-CAM	2026-10-27 04:57:09.327359+00
1687	13	2026-10-25 12:00:00+00	62	ESP32-CAM	2026-10-27 04:57:09.327359+00
1688	13	2026-10-25 13:00:00+00	55	ESP32-CAM	2026-10-27 04:57:09.327359+00
1689	13	2026-10-25 14:00:00+00	49	ESP32-CAM	2026-10-27 04:57:09.327359+00
1690	13	2026-10-25 15:00:00+00	66	ESP32-CAM	2026-10-27 04:57:09.327359+00
1691	13	2026-10-25 16:00:00+00	57	ESP32-CAM	2026-10-27 04:57:09.327359+00
1692	13	2026-10-25 17:00:00+00	30	ESP32-CAM	2026-10-27 04:57:09.327359+00
1693	13	2026-10-25 18:00:00+00	17	ESP32-CAM	2026-10-27 04:57:09.327359+00
1694	13	2026-10-25 19:00:00+00	1	ESP32-CAM	2026-10-27 04:57:09.327359+00
1695	13	2026-10-25 20:00:00+00	2	ESP32-CAM	2026-10-27 04:57:09.327359+00
1696	14	2026-10-26 08:00:00+00	4	ESP32-CAM	2026-10-27 04:57:15.356454+00
1697	14	2026-10-26 09:00:00+00	15	ESP32-CAM	2026-10-27 04:57:15.356454+00
1698	14	2026-10-26 10:00:00+00	12	ESP32-CAM	2026-10-27 04:57:15.356454+00
1699	14	2026-10-26 11:00:00+00	28	ESP32-CAM	2026-10-27 04:57:15.356454+00
1700	14	2026-10-26 12:00:00+00	42	ESP32-CAM	2026-10-27 04:57:15.356454+00
1701	14	2026-10-26 13:00:00+00	28	ESP32-CAM	2026-10-27 04:57:15.356454+00
1702	14	2026-10-26 14:00:00+00	44	ESP32-CAM	2026-10-27 04:57:15.356454+00
1703	14	2026-10-26 15:00:00+00	45	ESP32-CAM	2026-10-27 04:57:15.356454+00
1704	14	2026-10-26 16:00:00+00	27	ESP32-CAM	2026-10-27 04:57:15.356454+00
1705	14	2026-10-26 17:00:00+00	20	ESP32-CAM	2026-10-27 04:57:15.356454+00
1706	14	2026-10-26 18:00:00+00	16	ESP32-CAM	2026-10-27 04:57:15.356454+00
1707	14	2026-10-26 19:00:00+00	0	ESP32-CAM	2026-10-27 04:57:15.356454+00
1708	14	2026-10-26 20:00:00+00	3	ESP32-CAM	2026-10-27 04:57:15.356454+00
1709	31	2026-10-27 08:00:00+00	0	ESP32-CAM	2026-10-27 04:57:21.42064+00
1710	31	2026-10-27 09:00:00+00	13	ESP32-CAM	2026-10-27 04:57:21.42064+00
1711	31	2026-10-27 10:00:00+00	10	ESP32-CAM	2026-10-27 04:57:21.42064+00
1712	31	2026-10-27 11:00:00+00	51	ESP32-CAM	2026-10-27 04:57:21.42064+00
1713	31	2026-10-27 12:00:00+00	36	ESP32-CAM	2026-10-27 04:57:21.42064+00
1714	31	2026-10-27 13:00:00+00	43	ESP32-CAM	2026-10-27 04:57:21.42064+00
1715	31	2026-10-27 14:00:00+00	43	ESP32-CAM	2026-10-27 04:57:21.42064+00
1716	31	2026-10-27 15:00:00+00	31	ESP32-CAM	2026-10-27 04:57:21.42064+00
1717	31	2026-10-27 16:00:00+00	50	ESP32-CAM	2026-10-27 04:57:21.42064+00
1718	31	2026-10-27 17:00:00+00	22	ESP32-CAM	2026-10-27 04:57:21.42064+00
1719	31	2026-10-27 18:00:00+00	12	ESP32-CAM	2026-10-27 04:57:21.42064+00
1720	31	2026-10-27 19:00:00+00	3	ESP32-CAM	2026-10-27 04:57:21.42064+00
1721	31	2026-10-27 20:00:00+00	5	ESP32-CAM	2026-10-27 04:57:21.42064+00
1722	32	2026-10-28 08:00:00+00	3	ESP32-CAM	2026-10-27 04:57:27.47907+00
1723	32	2026-10-28 09:00:00+00	8	ESP32-CAM	2026-10-27 04:57:27.47907+00
1724	32	2026-10-28 10:00:00+00	18	ESP32-CAM	2026-10-27 04:57:27.47907+00
1725	32	2026-10-28 11:00:00+00	29	ESP32-CAM	2026-10-27 04:57:27.47907+00
1726	32	2026-10-28 12:00:00+00	41	ESP32-CAM	2026-10-27 04:57:27.47907+00
1727	32	2026-10-28 13:00:00+00	37	ESP32-CAM	2026-10-27 04:57:27.47907+00
1728	32	2026-10-28 14:00:00+00	28	ESP32-CAM	2026-10-27 04:57:27.47907+00
1729	32	2026-10-28 15:00:00+00	33	ESP32-CAM	2026-10-27 04:57:27.47907+00
1730	32	2026-10-28 16:00:00+00	29	ESP32-CAM	2026-10-27 04:57:27.47907+00
1731	32	2026-10-28 17:00:00+00	14	ESP32-CAM	2026-10-27 04:57:27.47907+00
1732	32	2026-10-28 18:00:00+00	18	ESP32-CAM	2026-10-27 04:57:27.47907+00
1733	32	2026-10-28 19:00:00+00	3	ESP32-CAM	2026-10-27 04:57:27.47907+00
1734	32	2026-10-28 20:00:00+00	3	ESP32-CAM	2026-10-27 04:57:27.47907+00
1735	33	2026-10-29 08:00:00+00	0	ESP32-CAM	2026-10-27 04:57:33.554129+00
1736	33	2026-10-29 09:00:00+00	7	ESP32-CAM	2026-10-27 04:57:33.554129+00
1737	33	2026-10-29 10:00:00+00	15	ESP32-CAM	2026-10-27 04:57:33.554129+00
1738	33	2026-10-29 11:00:00+00	21	ESP32-CAM	2026-10-27 04:57:33.554129+00
1739	33	2026-10-29 12:00:00+00	21	ESP32-CAM	2026-10-27 04:57:33.554129+00
1740	33	2026-10-29 13:00:00+00	27	ESP32-CAM	2026-10-27 04:57:33.554129+00
1741	33	2026-10-29 14:00:00+00	30	ESP32-CAM	2026-10-27 04:57:33.554129+00
1742	33	2026-10-29 15:00:00+00	35	ESP32-CAM	2026-10-27 04:57:33.554129+00
1743	33	2026-10-29 16:00:00+00	34	ESP32-CAM	2026-10-27 04:57:33.554129+00
1744	33	2026-10-29 17:00:00+00	13	ESP32-CAM	2026-10-27 04:57:33.554129+00
1745	33	2026-10-29 18:00:00+00	10	ESP32-CAM	2026-10-27 04:57:33.554129+00
1746	33	2026-10-29 19:00:00+00	0	ESP32-CAM	2026-10-27 04:57:33.554129+00
1747	33	2026-10-29 20:00:00+00	0	ESP32-CAM	2026-10-27 04:57:33.554129+00
1748	34	2026-10-30 08:00:00+00	3	ESP32-CAM	2026-10-27 04:57:39.598276+00
1749	34	2026-10-30 09:00:00+00	11	ESP32-CAM	2026-10-27 04:57:39.598276+00
1750	34	2026-10-30 10:00:00+00	10	ESP32-CAM	2026-10-27 04:57:39.598276+00
1751	34	2026-10-30 11:00:00+00	36	ESP32-CAM	2026-10-27 04:57:39.598276+00
1752	34	2026-10-30 12:00:00+00	42	ESP32-CAM	2026-10-27 04:57:39.598276+00
1753	34	2026-10-30 13:00:00+00	39	ESP32-CAM	2026-10-27 04:57:39.598276+00
1754	34	2026-10-30 14:00:00+00	31	ESP32-CAM	2026-10-27 04:57:39.598276+00
1755	34	2026-10-30 15:00:00+00	36	ESP32-CAM	2026-10-27 04:57:39.598276+00
1371	15	2026-10-01 08:00:00+00	0	ESP32-CAM	2026-10-27 04:54:42.708718+00
1372	15	2026-10-01 09:00:00+00	7	ESP32-CAM	2026-10-27 04:54:42.708718+00
1373	15	2026-10-01 10:00:00+00	14	ESP32-CAM	2026-10-27 04:54:42.708718+00
1374	15	2026-10-01 11:00:00+00	27	ESP32-CAM	2026-10-27 04:54:42.708718+00
1375	15	2026-10-01 12:00:00+00	26	ESP32-CAM	2026-10-27 04:54:42.708718+00
1756	34	2026-10-30 16:00:00+00	44	ESP32-CAM	2026-10-27 04:57:39.598276+00
1757	34	2026-10-30 17:00:00+00	13	ESP32-CAM	2026-10-27 04:57:39.598276+00
1758	34	2026-10-30 18:00:00+00	14	ESP32-CAM	2026-10-27 04:57:39.598276+00
1759	34	2026-10-30 19:00:00+00	1	ESP32-CAM	2026-10-27 04:57:39.598276+00
1760	34	2026-10-30 20:00:00+00	3	ESP32-CAM	2026-10-27 04:57:39.598276+00
1761	35	2026-10-31 08:00:00+00	5	ESP32-CAM	2026-10-27 04:57:45.630498+00
1762	35	2026-10-31 09:00:00+00	15	ESP32-CAM	2026-10-27 04:57:45.630498+00
1763	35	2026-10-31 10:00:00+00	26	ESP32-CAM	2026-10-27 04:57:45.630498+00
1764	35	2026-10-31 11:00:00+00	40	ESP32-CAM	2026-10-27 04:57:45.630498+00
1765	35	2026-10-31 12:00:00+00	59	ESP32-CAM	2026-10-27 04:57:45.630498+00
1766	35	2026-10-31 13:00:00+00	68	ESP32-CAM	2026-10-27 04:57:45.630498+00
1767	35	2026-10-31 14:00:00+00	58	ESP32-CAM	2026-10-27 04:57:45.630498+00
1768	35	2026-10-31 15:00:00+00	46	ESP32-CAM	2026-10-27 04:57:45.630498+00
1769	35	2026-10-31 16:00:00+00	51	ESP32-CAM	2026-10-27 04:57:45.630498+00
1770	35	2026-10-31 17:00:00+00	30	ESP32-CAM	2026-10-27 04:57:45.630498+00
1771	35	2026-10-31 18:00:00+00	15	ESP32-CAM	2026-10-27 04:57:45.630498+00
1772	35	2026-10-31 19:00:00+00	4	ESP32-CAM	2026-10-27 04:57:45.630498+00
1773	35	2026-10-31 20:00:00+00	2	ESP32-CAM	2026-10-27 04:57:45.630498+00
1886	49	2026-11-06 20:00:00+00	4	ESP32-CAM	2026-11-20 01:38:51.479597+00
1887	38	2026-11-07 08:00:00+00	2	ESP32-CAM	2026-11-20 01:38:57.834543+00
1888	38	2026-11-07 09:00:00+00	15	ESP32-CAM	2026-11-20 01:38:57.834543+00
1889	38	2026-11-07 10:00:00+00	13	ESP32-CAM	2026-11-20 01:38:57.834543+00
1890	38	2026-11-07 11:00:00+00	60	ESP32-CAM	2026-11-20 01:38:57.834543+00
1891	38	2026-11-07 12:00:00+00	66	ESP32-CAM	2026-11-20 01:38:57.834543+00
1892	38	2026-11-07 13:00:00+00	54	ESP32-CAM	2026-11-20 01:38:57.834543+00
1893	38	2026-11-07 14:00:00+00	53	ESP32-CAM	2026-11-20 01:38:57.834543+00
1894	38	2026-11-07 15:00:00+00	60	ESP32-CAM	2026-11-20 01:38:57.834543+00
1895	38	2026-11-07 16:00:00+00	41	ESP32-CAM	2026-11-20 01:38:57.834543+00
1896	38	2026-11-07 17:00:00+00	22	ESP32-CAM	2026-11-20 01:38:57.834543+00
1897	38	2026-11-07 18:00:00+00	16	ESP32-CAM	2026-11-20 01:38:57.834543+00
1898	38	2026-11-07 19:00:00+00	3	ESP32-CAM	2026-11-20 01:38:57.834543+00
1899	38	2026-11-07 20:00:00+00	2	ESP32-CAM	2026-11-20 01:38:57.834543+00
1900	50	2026-11-08 08:00:00+00	2	ESP32-CAM	2026-11-20 01:39:04.028869+00
1901	50	2026-11-08 09:00:00+00	30	ESP32-CAM	2026-11-20 01:39:04.028869+00
1902	50	2026-11-08 10:00:00+00	14	ESP32-CAM	2026-11-20 01:39:04.028869+00
1903	50	2026-11-08 11:00:00+00	45	ESP32-CAM	2026-11-20 01:39:04.028869+00
1904	50	2026-11-08 12:00:00+00	46	ESP32-CAM	2026-11-20 01:39:04.028869+00
1905	50	2026-11-08 13:00:00+00	53	ESP32-CAM	2026-11-20 01:39:04.028869+00
1906	50	2026-11-08 14:00:00+00	48	ESP32-CAM	2026-11-20 01:39:04.028869+00
1907	50	2026-11-08 15:00:00+00	51	ESP32-CAM	2026-11-20 01:39:04.028869+00
1908	50	2026-11-08 16:00:00+00	45	ESP32-CAM	2026-11-20 01:39:04.028869+00
1909	50	2026-11-08 17:00:00+00	24	ESP32-CAM	2026-11-20 01:39:04.028869+00
1910	50	2026-11-08 18:00:00+00	24	ESP32-CAM	2026-11-20 01:39:04.028869+00
1911	50	2026-11-08 19:00:00+00	1	ESP32-CAM	2026-11-20 01:39:04.028869+00
1912	50	2026-11-08 20:00:00+00	4	ESP32-CAM	2026-11-20 01:39:04.028869+00
1913	51	2026-11-09 08:00:00+00	0	ESP32-CAM	2026-11-20 01:39:10.225044+00
1914	51	2026-11-09 09:00:00+00	12	ESP32-CAM	2026-11-20 01:39:10.225044+00
1915	51	2026-11-09 10:00:00+00	8	ESP32-CAM	2026-11-20 01:39:10.225044+00
1916	51	2026-11-09 11:00:00+00	36	ESP32-CAM	2026-11-20 01:39:10.225044+00
1917	51	2026-11-09 12:00:00+00	27	ESP32-CAM	2026-11-20 01:39:10.225044+00
1918	51	2026-11-09 13:00:00+00	42	ESP32-CAM	2026-11-20 01:39:10.225044+00
1919	51	2026-11-09 14:00:00+00	30	ESP32-CAM	2026-11-20 01:39:10.225044+00
1920	51	2026-11-09 15:00:00+00	27	ESP32-CAM	2026-11-20 01:39:10.225044+00
1921	51	2026-11-09 16:00:00+00	29	ESP32-CAM	2026-11-20 01:39:10.225044+00
1922	51	2026-11-09 17:00:00+00	19	ESP32-CAM	2026-11-20 01:39:10.225044+00
1923	51	2026-11-09 18:00:00+00	16	ESP32-CAM	2026-11-20 01:39:10.225044+00
1924	51	2026-11-09 19:00:00+00	0	ESP32-CAM	2026-11-20 01:39:10.225044+00
1925	51	2026-11-09 20:00:00+00	1	ESP32-CAM	2026-11-20 01:39:10.225044+00
1926	52	2026-11-10 08:00:00+00	4	ESP32-CAM	2026-11-20 01:39:16.510175+00
1927	52	2026-11-10 09:00:00+00	18	ESP32-CAM	2026-11-20 01:39:16.510175+00
1928	52	2026-11-10 10:00:00+00	22	ESP32-CAM	2026-11-20 01:39:16.510175+00
1929	52	2026-11-10 11:00:00+00	38	ESP32-CAM	2026-11-20 01:39:16.510175+00
1930	52	2026-11-10 12:00:00+00	45	ESP32-CAM	2026-11-20 01:39:16.510175+00
1931	52	2026-11-10 13:00:00+00	37	ESP32-CAM	2026-11-20 01:39:16.510175+00
1932	52	2026-11-10 14:00:00+00	36	ESP32-CAM	2026-11-20 01:39:16.510175+00
1933	52	2026-11-10 15:00:00+00	33	ESP32-CAM	2026-11-20 01:39:16.510175+00
1934	52	2026-11-10 16:00:00+00	47	ESP32-CAM	2026-11-20 01:39:16.510175+00
1935	52	2026-11-10 17:00:00+00	21	ESP32-CAM	2026-11-20 01:39:16.510175+00
1936	52	2026-11-10 18:00:00+00	19	ESP32-CAM	2026-11-20 01:39:16.510175+00
1937	52	2026-11-10 19:00:00+00	5	ESP32-CAM	2026-11-20 01:39:16.510175+00
1938	52	2026-11-10 20:00:00+00	1	ESP32-CAM	2026-11-20 01:39:16.510175+00
1939	53	2026-11-11 08:00:00+00	2	ESP32-CAM	2026-11-20 01:39:22.897149+00
1940	53	2026-11-11 09:00:00+00	23	ESP32-CAM	2026-11-20 01:39:22.897149+00
1941	53	2026-11-11 10:00:00+00	20	ESP32-CAM	2026-11-20 01:39:22.897149+00
1942	53	2026-11-11 11:00:00+00	37	ESP32-CAM	2026-11-20 01:39:22.897149+00
1943	53	2026-11-11 12:00:00+00	44	ESP32-CAM	2026-11-20 01:39:22.897149+00
1944	53	2026-11-11 13:00:00+00	52	ESP32-CAM	2026-11-20 01:39:22.897149+00
1945	53	2026-11-11 14:00:00+00	42	ESP32-CAM	2026-11-20 01:39:22.897149+00
1946	53	2026-11-11 15:00:00+00	49	ESP32-CAM	2026-11-20 01:39:22.897149+00
1947	53	2026-11-11 16:00:00+00	40	ESP32-CAM	2026-11-20 01:39:22.897149+00
1948	53	2026-11-11 17:00:00+00	23	ESP32-CAM	2026-11-20 01:39:22.897149+00
1949	53	2026-11-11 18:00:00+00	24	ESP32-CAM	2026-11-20 01:39:22.897149+00
1950	53	2026-11-11 19:00:00+00	5	ESP32-CAM	2026-11-20 01:39:22.897149+00
1951	53	2026-11-11 20:00:00+00	0	ESP32-CAM	2026-11-20 01:39:22.897149+00
1952	40	2026-11-12 08:00:00+00	0	ESP32-CAM	2026-11-20 01:39:29.096658+00
1953	40	2026-11-12 09:00:00+00	8	ESP32-CAM	2026-11-20 01:39:29.096658+00
1965	41	2026-11-13 08:00:00+00	4	ESP32-CAM	2026-11-20 01:39:35.311576+00
1966	41	2026-11-13 09:00:00+00	16	ESP32-CAM	2026-11-20 01:39:35.311576+00
1967	41	2026-11-13 10:00:00+00	15	ESP32-CAM	2026-11-20 01:39:35.311576+00
1968	41	2026-11-13 11:00:00+00	52	ESP32-CAM	2026-11-20 01:39:35.311576+00
1969	41	2026-11-13 12:00:00+00	41	ESP32-CAM	2026-11-20 01:39:35.311576+00
1970	41	2026-11-13 13:00:00+00	52	ESP32-CAM	2026-11-20 01:39:35.311576+00
1971	41	2026-11-13 14:00:00+00	45	ESP32-CAM	2026-11-20 01:39:35.311576+00
1972	41	2026-11-13 15:00:00+00	39	ESP32-CAM	2026-11-20 01:39:35.311576+00
1973	41	2026-11-13 16:00:00+00	37	ESP32-CAM	2026-11-20 01:39:35.311576+00
1974	41	2026-11-13 17:00:00+00	13	ESP32-CAM	2026-11-20 01:39:35.311576+00
1975	41	2026-11-13 18:00:00+00	17	ESP32-CAM	2026-11-20 01:39:35.311576+00
1976	41	2026-11-13 19:00:00+00	1	ESP32-CAM	2026-11-20 01:39:35.311576+00
1977	41	2026-11-13 20:00:00+00	3	ESP32-CAM	2026-11-20 01:39:35.311576+00
1991	54	2026-11-15 08:00:00+00	1	ESP32-CAM	2026-11-20 01:39:47.646936+00
1992	54	2026-11-15 09:00:00+00	21	ESP32-CAM	2026-11-20 01:39:47.646936+00
1993	54	2026-11-15 10:00:00+00	32	ESP32-CAM	2026-11-20 01:39:47.646936+00
1994	54	2026-11-15 11:00:00+00	70	ESP32-CAM	2026-11-20 01:39:47.646936+00
1995	54	2026-11-15 12:00:00+00	66	ESP32-CAM	2026-11-20 01:39:47.646936+00
1996	54	2026-11-15 13:00:00+00	66	ESP32-CAM	2026-11-20 01:39:47.646936+00
1997	54	2026-11-15 14:00:00+00	62	ESP32-CAM	2026-11-20 01:39:47.646936+00
1998	54	2026-11-15 15:00:00+00	49	ESP32-CAM	2026-11-20 01:39:47.646936+00
1999	54	2026-11-15 16:00:00+00	66	ESP32-CAM	2026-11-20 01:39:47.646936+00
2000	54	2026-11-15 17:00:00+00	29	ESP32-CAM	2026-11-20 01:39:47.646936+00
2001	54	2026-11-15 18:00:00+00	22	ESP32-CAM	2026-11-20 01:39:47.646936+00
2002	54	2026-11-15 19:00:00+00	0	ESP32-CAM	2026-11-20 01:39:47.646936+00
2003	54	2026-11-15 20:00:00+00	4	ESP32-CAM	2026-11-20 01:39:47.646936+00
2004	55	2026-11-16 08:00:00+00	2	ESP32-CAM	2026-11-20 01:39:53.945938+00
2005	55	2026-11-16 09:00:00+00	13	ESP32-CAM	2026-11-20 01:39:53.945938+00
2006	55	2026-11-16 10:00:00+00	16	ESP32-CAM	2026-11-20 01:39:53.945938+00
2007	55	2026-11-16 11:00:00+00	30	ESP32-CAM	2026-11-20 01:39:53.945938+00
2008	55	2026-11-16 12:00:00+00	22	ESP32-CAM	2026-11-20 01:39:53.945938+00
2009	55	2026-11-16 13:00:00+00	34	ESP32-CAM	2026-11-20 01:39:53.945938+00
2010	55	2026-11-16 14:00:00+00	33	ESP32-CAM	2026-11-20 01:39:53.945938+00
2011	55	2026-11-16 15:00:00+00	33	ESP32-CAM	2026-11-20 01:39:53.945938+00
2012	55	2026-11-16 16:00:00+00	27	ESP32-CAM	2026-11-20 01:39:53.945938+00
2013	55	2026-11-16 17:00:00+00	16	ESP32-CAM	2026-11-20 01:39:53.945938+00
2014	55	2026-11-16 18:00:00+00	15	ESP32-CAM	2026-11-20 01:39:53.945938+00
2015	55	2026-11-16 19:00:00+00	1	ESP32-CAM	2026-11-20 01:39:53.945938+00
2016	55	2026-11-16 20:00:00+00	2	ESP32-CAM	2026-11-20 01:39:53.945938+00
2017	56	2026-11-17 08:00:00+00	1	ESP32-CAM	2026-11-20 01:40:00.216034+00
2018	56	2026-11-17 09:00:00+00	21	ESP32-CAM	2026-11-20 01:40:00.216034+00
2019	56	2026-11-17 10:00:00+00	11	ESP32-CAM	2026-11-20 01:40:00.216034+00
2020	56	2026-11-17 11:00:00+00	34	ESP32-CAM	2026-11-20 01:40:00.216034+00
2021	56	2026-11-17 12:00:00+00	49	ESP32-CAM	2026-11-20 01:40:00.216034+00
2022	56	2026-11-17 13:00:00+00	35	ESP32-CAM	2026-11-20 01:40:00.216034+00
2023	56	2026-11-17 14:00:00+00	42	ESP32-CAM	2026-11-20 01:40:00.216034+00
2024	56	2026-11-17 15:00:00+00	37	ESP32-CAM	2026-11-20 01:40:00.216034+00
2025	56	2026-11-17 16:00:00+00	38	ESP32-CAM	2026-11-20 01:40:00.216034+00
2026	56	2026-11-17 17:00:00+00	17	ESP32-CAM	2026-11-20 01:40:00.216034+00
2027	56	2026-11-17 18:00:00+00	22	ESP32-CAM	2026-11-20 01:40:00.216034+00
2028	56	2026-11-17 19:00:00+00	4	ESP32-CAM	2026-11-20 01:40:00.216034+00
2029	56	2026-11-17 20:00:00+00	3	ESP32-CAM	2026-11-20 01:40:00.216034+00
2030	57	2026-11-18 08:00:00+00	0	ESP32-CAM	2026-11-20 01:40:06.655509+00
2031	57	2026-11-18 09:00:00+00	16	ESP32-CAM	2026-11-20 01:40:06.655509+00
2032	57	2026-11-18 10:00:00+00	15	ESP32-CAM	2026-11-20 01:40:06.655509+00
2033	57	2026-11-18 11:00:00+00	42	ESP32-CAM	2026-11-20 01:40:06.655509+00
2034	57	2026-11-18 12:00:00+00	44	ESP32-CAM	2026-11-20 01:40:06.655509+00
2035	57	2026-11-18 13:00:00+00	33	ESP32-CAM	2026-11-20 01:40:06.655509+00
2036	57	2026-11-18 14:00:00+00	31	ESP32-CAM	2026-11-20 01:40:06.655509+00
2037	57	2026-11-18 15:00:00+00	35	ESP32-CAM	2026-11-20 01:40:06.655509+00
2038	57	2026-11-18 16:00:00+00	28	ESP32-CAM	2026-11-20 01:40:06.655509+00
2039	57	2026-11-18 17:00:00+00	13	ESP32-CAM	2026-11-20 01:40:06.655509+00
2040	57	2026-11-18 18:00:00+00	12	ESP32-CAM	2026-11-20 01:40:06.655509+00
2041	57	2026-11-18 19:00:00+00	1	ESP32-CAM	2026-11-20 01:40:06.655509+00
2042	57	2026-11-18 20:00:00+00	3	ESP32-CAM	2026-11-20 01:40:06.655509+00
2056	58	2026-11-20 08:00:00+00	2	ESP32-CAM	2026-11-20 01:40:18.928763+00
2057	58	2026-11-20 09:00:00+00	15	ESP32-CAM	2026-11-20 01:40:18.928763+00
2058	58	2026-11-20 10:00:00+00	20	ESP32-CAM	2026-11-20 01:40:18.928763+00
2059	58	2026-11-20 11:00:00+00	41	ESP32-CAM	2026-11-20 01:40:18.928763+00
2060	58	2026-11-20 12:00:00+00	33	ESP32-CAM	2026-11-20 01:40:18.928763+00
2061	58	2026-11-20 13:00:00+00	35	ESP32-CAM	2026-11-20 01:40:18.928763+00
2062	58	2026-11-20 14:00:00+00	35	ESP32-CAM	2026-11-20 01:40:18.928763+00
2063	58	2026-11-20 15:00:00+00	53	ESP32-CAM	2026-11-20 01:40:18.928763+00
2064	58	2026-11-20 16:00:00+00	46	ESP32-CAM	2026-11-20 01:40:18.928763+00
2065	58	2026-11-20 17:00:00+00	23	ESP32-CAM	2026-11-20 01:40:18.928763+00
1954	40	2026-11-12 10:00:00+00	9	ESP32-CAM	2026-11-20 01:39:29.096658+00
1955	40	2026-11-12 11:00:00+00	22	ESP32-CAM	2026-11-20 01:39:29.096658+00
1956	40	2026-11-12 12:00:00+00	25	ESP32-CAM	2026-11-20 01:39:29.096658+00
1957	40	2026-11-12 13:00:00+00	27	ESP32-CAM	2026-11-20 01:39:29.096658+00
1958	40	2026-11-12 14:00:00+00	35	ESP32-CAM	2026-11-20 01:39:29.096658+00
1959	40	2026-11-12 15:00:00+00	23	ESP32-CAM	2026-11-20 01:39:29.096658+00
1960	40	2026-11-12 16:00:00+00	27	ESP32-CAM	2026-11-20 01:39:29.096658+00
1961	40	2026-11-12 17:00:00+00	16	ESP32-CAM	2026-11-20 01:39:29.096658+00
1962	40	2026-11-12 18:00:00+00	8	ESP32-CAM	2026-11-20 01:39:29.096658+00
1963	40	2026-11-12 19:00:00+00	3	ESP32-CAM	2026-11-20 01:39:29.096658+00
1964	40	2026-11-12 20:00:00+00	2	ESP32-CAM	2026-11-20 01:39:29.096658+00
1978	43	2026-11-14 08:00:00+00	6	ESP32-CAM	2026-11-20 01:39:41.427886+00
1979	43	2026-11-14 09:00:00+00	37	ESP32-CAM	2026-11-20 01:39:41.427886+00
1980	43	2026-11-14 10:00:00+00	19	ESP32-CAM	2026-11-20 01:39:41.427886+00
1981	43	2026-11-14 11:00:00+00	55	ESP32-CAM	2026-11-20 01:39:41.427886+00
1982	43	2026-11-14 12:00:00+00	57	ESP32-CAM	2026-11-20 01:39:41.427886+00
1983	43	2026-11-14 13:00:00+00	83	ESP32-CAM	2026-11-20 01:39:41.427886+00
1984	43	2026-11-14 14:00:00+00	85	ESP32-CAM	2026-11-20 01:39:41.427886+00
1985	43	2026-11-14 15:00:00+00	61	ESP32-CAM	2026-11-20 01:39:41.427886+00
1986	43	2026-11-14 16:00:00+00	74	ESP32-CAM	2026-11-20 01:39:41.427886+00
1987	43	2026-11-14 17:00:00+00	28	ESP32-CAM	2026-11-20 01:39:41.427886+00
1988	43	2026-11-14 18:00:00+00	37	ESP32-CAM	2026-11-20 01:39:41.427886+00
1989	43	2026-11-14 19:00:00+00	6	ESP32-CAM	2026-11-20 01:39:41.427886+00
1990	43	2026-11-14 20:00:00+00	4	ESP32-CAM	2026-11-20 01:39:41.427886+00
2043	45	2026-11-19 08:00:00+00	1	ESP32-CAM	2026-11-20 01:40:12.821535+00
2044	45	2026-11-19 09:00:00+00	9	ESP32-CAM	2026-11-20 01:40:12.821535+00
2045	45	2026-11-19 10:00:00+00	16	ESP32-CAM	2026-11-20 01:40:12.821535+00
2046	45	2026-11-19 11:00:00+00	35	ESP32-CAM	2026-11-20 01:40:12.821535+00
2047	45	2026-11-19 12:00:00+00	37	ESP32-CAM	2026-11-20 01:40:12.821535+00
2048	45	2026-11-19 13:00:00+00	31	ESP32-CAM	2026-11-20 01:40:12.821535+00
2049	45	2026-11-19 14:00:00+00	23	ESP32-CAM	2026-11-20 01:40:12.821535+00
2050	45	2026-11-19 15:00:00+00	39	ESP32-CAM	2026-11-20 01:40:12.821535+00
2051	45	2026-11-19 16:00:00+00	22	ESP32-CAM	2026-11-20 01:40:12.821535+00
2052	45	2026-11-19 17:00:00+00	10	ESP32-CAM	2026-11-20 01:40:12.821535+00
2053	45	2026-11-19 18:00:00+00	13	ESP32-CAM	2026-11-20 01:40:12.821535+00
2054	45	2026-11-19 19:00:00+00	3	ESP32-CAM	2026-11-20 01:40:12.821535+00
2055	45	2026-11-19 20:00:00+00	1	ESP32-CAM	2026-11-20 01:40:12.821535+00
2066	58	2026-11-20 18:00:00+00	10	ESP32-CAM	2026-11-21 03:24:07.531035+00
2067	58	2026-11-20 19:00:00+00	2	ESP32-CAM	2026-11-21 03:24:07.531035+00
2068	58	2026-11-20 20:00:00+00	2	ESP32-CAM	2026-11-21 03:24:07.531035+00
2069	59	2026-11-21 08:00:00+00	7	ESP32-CAM	2026-11-21 04:03:06.430549+00
2070	59	2026-11-21 09:00:00+00	13	ESP32-CAM	2026-11-21 04:03:06.430549+00
2071	59	2026-11-21 10:00:00+00	31	ESP32-CAM	2026-11-21 04:03:06.430549+00
2072	59	2026-11-21 11:00:00+00	49	ESP32-CAM	2026-11-21 04:03:06.430549+00
2073	59	2026-11-21 12:00:00+00	62	ESP32-CAM	2026-11-21 04:03:06.430549+00
2074	59	2026-11-21 13:00:00+00	68	ESP32-CAM	2026-11-21 04:03:06.430549+00
2075	59	2026-11-21 14:00:00+00	75	ESP32-CAM	2026-11-21 04:03:06.430549+00
2076	59	2026-11-21 15:00:00+00	64	ESP32-CAM	2026-11-21 04:03:06.430549+00
2077	59	2026-11-21 16:00:00+00	51	ESP32-CAM	2026-11-21 04:03:06.430549+00
2078	59	2026-11-21 17:00:00+00	30	ESP32-CAM	2026-11-21 04:03:06.430549+00
2079	59	2026-11-21 18:00:00+00	19	ESP32-CAM	2026-11-21 04:03:06.430549+00
2080	59	2026-11-21 19:00:00+00	7	ESP32-CAM	2026-11-21 04:03:06.430549+00
2081	59	2026-11-21 20:00:00+00	5	ESP32-CAM	2026-11-21 04:03:06.430549+00
2082	62	2026-11-23 08:00:00+00	4	ESP32-CAM	2026-11-23 19:09:20.89807+00
2083	62	2026-11-23 09:00:00+00	11	ESP32-CAM	2026-11-23 19:09:20.89807+00
2084	62	2026-11-23 10:00:00+00	22	ESP32-CAM	2026-11-23 19:09:20.89807+00
2085	62	2026-11-23 11:00:00+00	36	ESP32-CAM	2026-11-23 19:09:20.89807+00
2086	62	2026-11-23 12:00:00+00	44	ESP32-CAM	2026-11-23 19:09:20.89807+00
2087	62	2026-11-23 13:00:00+00	41	ESP32-CAM	2026-11-23 19:09:20.89807+00
2088	62	2026-11-23 14:00:00+00	49	ESP32-CAM	2026-11-23 19:09:20.89807+00
2089	62	2026-11-23 15:00:00+00	45	ESP32-CAM	2026-11-23 19:09:20.89807+00
2100	67	2026-11-27 08:00:00+00	8	ESP32-CAM	2026-11-27 16:13:56.468525+00
2101	67	2026-11-27 09:00:00+00	18	ESP32-CAM	2026-11-27 16:13:56.468525+00
2102	67	2026-11-27 10:00:00+00	30	ESP32-CAM	2026-11-27 16:13:56.468525+00
2103	67	2026-11-27 11:00:00+00	48	ESP32-CAM	2026-11-27 16:13:56.468525+00
2104	67	2026-11-27 12:00:00+00	62	ESP32-CAM	2026-11-27 16:13:56.468525+00
2105	67	2026-11-27 13:00:00+00	55	ESP32-CAM	2026-11-27 16:13:56.468525+00
2106	67	2026-11-27 14:00:00+00	70	ESP32-CAM	2026-11-27 16:13:56.468525+00
2107	67	2026-11-27 15:00:00+00	64	ESP32-CAM	2026-11-27 16:13:56.468525+00
2108	67	2026-11-27 16:00:00+00	46	ESP32-CAM	2026-11-27 16:13:56.468525+00
2109	67	2026-11-27 17:00:00+00	38	ESP32-CAM	2026-11-27 16:13:56.468525+00
\.


--
-- TOC entry 4412 (class 0 OID 18909)
-- Dependencies: 464
-- Data for Name: aforo_manual; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.aforo_manual (id_registro, id_jornada, id_usuario, hora_entrada, cantidad_tarifa_15, cantidad_tarifa_20, observaciones, creado_en) FROM stdin;
1	1	1	2026-09-13 23:52:46.580332+00	2	2	\N	2026-09-13 23:52:46.580332+00
2	1	1	2026-09-13 23:58:51.096973+00	4	0	\N	2026-09-13 23:58:51.096973+00
3	2	1	2026-09-14 00:05:03.593064+00	3	2	\N	2026-09-14 00:05:03.593064+00
4	2	1	2026-09-14 00:51:38.584987+00	3	3	\N	2026-09-14 00:51:38.584987+00
5	2	1	2026-09-14 00:51:53.442085+00	6	0	\N	2026-09-14 00:51:53.442085+00
6	1	1	2026-09-13 21:18:49.064167+00	3	0	\N	2026-09-14 01:18:49.817308+00
7	1	1	2026-09-13 21:54:10.301362+00	2	2	grupo escolar	2026-09-14 01:54:11.132304+00
8	1	1	2026-09-13 22:07:23.95515+00	48	99	\N	2026-09-14 02:07:24.801307+00
9	2	1	2026-09-14 00:04:29.999644+00	3	2	\N	2026-09-14 04:04:30.507218+00
10	2	1	2026-09-14 00:22:21.085116+00	0	2	aja	2026-09-14 04:22:22.456309+00
11	4	1	2026-09-23 17:29:53.139637+00	2	2	\N	2026-09-23 21:29:51.780765+00
12	4	1	2026-09-23 17:38:53.700543+00	2	4	\N	2026-09-23 21:38:52.330992+00
323	16	1	2026-10-02 08:30:00+00	2	4	Ingreso matutino socios	2026-10-27 04:54:47.603619+00
324	16	1	2026-10-02 10:15:00+00	6	9	Grupo matutino libre	2026-10-27 04:54:47.603619+00
325	16	1	2026-10-02 11:45:00+00	12	17	Pico mañana mediodía	2026-10-27 04:54:47.603619+00
326	16	1	2026-10-02 13:30:00+00	9	14	Turno tarde apertura	2026-10-27 04:54:47.603619+00
327	16	1	2026-10-02 15:00:00+00	14	20	Pico vespertino tarde	2026-10-27 04:54:47.603619+00
328	16	1	2026-10-02 16:45:00+00	8	12	Tarde recreativa	2026-10-27 04:54:47.603619+00
329	16	1	2026-10-02 18:15:00+00	3	6	Horario noche / cierre	2026-10-27 04:54:47.603619+00
330	17	1	2026-10-03 08:30:00+00	4	8	Ingreso matutino socios	2026-10-27 04:54:53.905086+00
331	17	1	2026-10-03 10:15:00+00	13	19	Grupo matutino libre	2026-10-27 04:54:53.905086+00
332	17	1	2026-10-03 11:45:00+00	24	36	Pico mañana mediodía	2026-10-27 04:54:53.905086+00
333	17	1	2026-10-03 13:30:00+00	19	29	Turno tarde apertura	2026-10-27 04:54:53.905086+00
334	17	1	2026-10-03 15:00:00+00	29	42	Pico vespertino tarde	2026-10-27 04:54:53.905086+00
335	17	1	2026-10-03 16:45:00+00	16	26	Tarde recreativa	2026-10-27 04:54:53.905086+00
336	17	1	2026-10-03 18:15:00+00	6	13	Horario noche / cierre	2026-10-27 04:54:53.905086+00
337	18	1	2026-10-04 08:30:00+00	4	7	Ingreso matutino socios	2026-10-27 04:54:59.991957+00
338	18	1	2026-10-04 10:15:00+00	11	17	Grupo matutino libre	2026-10-27 04:54:59.991957+00
339	18	1	2026-10-04 11:45:00+00	22	32	Pico mañana mediodía	2026-10-27 04:54:59.991957+00
340	18	1	2026-10-04 13:30:00+00	17	26	Turno tarde apertura	2026-10-27 04:54:59.991957+00
341	18	1	2026-10-04 15:00:00+00	26	38	Pico vespertino tarde	2026-10-27 04:54:59.991957+00
342	18	1	2026-10-04 16:45:00+00	14	23	Tarde recreativa	2026-10-27 04:54:59.991957+00
343	18	1	2026-10-04 18:15:00+00	5	11	Horario noche / cierre	2026-10-27 04:54:59.991957+00
344	19	1	2026-10-05 08:30:00+00	2	4	Ingreso matutino socios	2026-10-27 04:55:06.034436+00
345	19	1	2026-10-05 10:15:00+00	7	11	Grupo matutino libre	2026-10-27 04:55:06.034436+00
346	19	1	2026-10-05 11:45:00+00	14	21	Pico mañana mediodía	2026-10-27 04:55:06.034436+00
347	19	1	2026-10-05 13:30:00+00	11	17	Turno tarde apertura	2026-10-27 04:55:06.034436+00
348	19	1	2026-10-05 15:00:00+00	17	24	Pico vespertino tarde	2026-10-27 04:55:06.034436+00
349	19	1	2026-10-05 16:45:00+00	9	15	Tarde recreativa	2026-10-27 04:55:06.034436+00
350	19	1	2026-10-05 18:15:00+00	3	7	Horario noche / cierre	2026-10-27 04:55:06.034436+00
351	5	1	2026-10-06 08:30:00+00	2	4	Ingreso matutino socios	2026-10-27 04:55:12.072329+00
352	5	1	2026-10-06 10:15:00+00	6	10	Grupo matutino libre	2026-10-27 04:55:12.072329+00
353	5	1	2026-10-06 11:45:00+00	12	18	Pico mañana mediodía	2026-10-27 04:55:12.072329+00
354	5	1	2026-10-06 13:30:00+00	10	15	Turno tarde apertura	2026-10-27 04:55:12.072329+00
355	5	1	2026-10-06 15:00:00+00	15	22	Pico vespertino tarde	2026-10-27 04:55:12.072329+00
356	5	1	2026-10-06 16:45:00+00	8	13	Tarde recreativa	2026-10-27 04:55:12.072329+00
357	5	1	2026-10-06 18:15:00+00	3	6	Horario noche / cierre	2026-10-27 04:55:12.072329+00
358	6	1	2026-10-07 08:30:00+00	2	3	Ingreso matutino socios	2026-10-27 04:55:18.147531+00
359	6	1	2026-10-07 10:15:00+00	6	9	Grupo matutino libre	2026-10-27 04:55:18.147531+00
360	6	1	2026-10-07 11:45:00+00	11	17	Pico mañana mediodía	2026-10-27 04:55:18.147531+00
361	6	1	2026-10-07 13:30:00+00	9	14	Turno tarde apertura	2026-10-27 04:55:18.147531+00
362	6	1	2026-10-07 15:00:00+00	14	20	Pico vespertino tarde	2026-10-27 04:55:18.147531+00
363	6	1	2026-10-07 16:45:00+00	7	12	Tarde recreativa	2026-10-27 04:55:18.147531+00
364	6	1	2026-10-07 18:15:00+00	3	6	Horario noche / cierre	2026-10-27 04:55:18.147531+00
365	20	1	2026-10-08 08:30:00+00	3	5	Ingreso matutino socios	2026-10-27 04:55:24.218396+00
366	20	1	2026-10-08 10:15:00+00	8	12	Grupo matutino libre	2026-10-27 04:55:24.218396+00
367	20	1	2026-10-08 11:45:00+00	15	23	Pico mañana mediodía	2026-10-27 04:55:24.218396+00
368	20	1	2026-10-08 13:30:00+00	12	18	Turno tarde apertura	2026-10-27 04:55:24.218396+00
369	20	1	2026-10-08 15:00:00+00	18	27	Pico vespertino tarde	2026-10-27 04:55:24.218396+00
370	20	1	2026-10-08 16:45:00+00	10	16	Tarde recreativa	2026-10-27 04:55:24.218396+00
371	20	1	2026-10-08 18:15:00+00	4	8	Horario noche / cierre	2026-10-27 04:55:24.218396+00
372	21	1	2026-10-09 08:30:00+00	2	4	Ingreso matutino socios	2026-10-27 04:55:30.301821+00
373	21	1	2026-10-09 10:15:00+00	7	10	Grupo matutino libre	2026-10-27 04:55:30.301821+00
374	21	1	2026-10-09 11:45:00+00	13	19	Pico mañana mediodía	2026-10-27 04:55:30.301821+00
375	21	1	2026-10-09 13:30:00+00	10	16	Turno tarde apertura	2026-10-27 04:55:30.301821+00
376	21	1	2026-10-09 15:00:00+00	16	23	Pico vespertino tarde	2026-10-27 04:55:30.301821+00
377	21	1	2026-10-09 16:45:00+00	8	14	Tarde recreativa	2026-10-27 04:55:30.301821+00
378	21	1	2026-10-09 18:15:00+00	3	7	Horario noche / cierre	2026-10-27 04:55:30.301821+00
379	7	1	2026-10-10 08:30:00+00	5	8	Ingreso matutino socios	2026-10-27 04:55:36.417151+00
380	7	1	2026-10-10 10:15:00+00	13	20	Grupo matutino libre	2026-10-27 04:55:36.417151+00
381	7	1	2026-10-10 11:45:00+00	25	37	Pico mañana mediodía	2026-10-27 04:55:36.417151+00
382	7	1	2026-10-10 13:30:00+00	20	30	Turno tarde apertura	2026-10-27 04:55:36.417151+00
383	7	1	2026-10-10 15:00:00+00	30	44	Pico vespertino tarde	2026-10-27 04:55:36.417151+00
384	7	1	2026-10-10 16:45:00+00	17	27	Tarde recreativa	2026-10-27 04:55:36.417151+00
385	7	1	2026-10-10 18:15:00+00	6	13	Horario noche / cierre	2026-10-27 04:55:36.417151+00
386	8	1	2026-10-11 08:30:00+00	5	8	Ingreso matutino socios	2026-10-27 04:55:42.477687+00
387	8	1	2026-10-11 10:15:00+00	14	21	Grupo matutino libre	2026-10-27 04:55:42.477687+00
388	8	1	2026-10-11 11:45:00+00	26	39	Pico mañana mediodía	2026-10-27 04:55:42.477687+00
389	8	1	2026-10-11 13:30:00+00	21	32	Turno tarde apertura	2026-10-27 04:55:42.477687+00
390	8	1	2026-10-11 15:00:00+00	32	46	Pico vespertino tarde	2026-10-27 04:55:42.477687+00
391	8	1	2026-10-11 16:45:00+00	17	28	Tarde recreativa	2026-10-27 04:55:42.477687+00
392	8	1	2026-10-11 18:15:00+00	7	14	Horario noche / cierre	2026-10-27 04:55:42.477687+00
526	35	1	2026-10-31 08:30:00+00	3	6	Ingreso matutino socios	2026-10-27 04:57:44.429487+00
527	35	1	2026-10-31 10:15:00+00	10	15	Grupo matutino libre	2026-10-27 04:57:44.429487+00
528	35	1	2026-10-31 11:45:00+00	19	29	Pico mañana mediodía	2026-10-27 04:57:44.429487+00
529	35	1	2026-10-31 13:30:00+00	15	23	Turno tarde apertura	2026-10-27 04:57:44.429487+00
530	35	1	2026-10-31 15:00:00+00	23	34	Pico vespertino tarde	2026-10-27 04:57:44.429487+00
531	35	1	2026-10-31 16:45:00+00	13	21	Tarde recreativa	2026-10-27 04:57:44.429487+00
532	35	1	2026-10-31 18:15:00+00	5	10	Horario noche / cierre	2026-10-27 04:57:44.429487+00
557	46	1	2026-11-01 08:30:00+00	4	7	Ingreso matutino socios	2026-11-20 01:38:18.696587+00
558	46	1	2026-11-01 10:15:00+00	11	17	Grupo matutino libre	2026-11-20 01:38:18.696587+00
559	46	1	2026-11-01 11:45:00+00	21	31	Pico mañana mediodía	2026-11-20 01:38:18.696587+00
560	46	1	2026-11-01 13:30:00+00	17	25	Turno tarde apertura	2026-11-20 01:38:18.696587+00
561	46	1	2026-11-01 15:00:00+00	25	37	Pico vespertino tarde	2026-11-20 01:38:18.696587+00
562	46	1	2026-11-01 16:45:00+00	14	23	Tarde recreativa	2026-11-20 01:38:18.696587+00
563	46	1	2026-11-01 18:15:00+00	5	11	Horario noche / cierre	2026-11-20 01:38:18.696587+00
564	47	1	2026-11-02 08:30:00+00	2	4	Ingreso matutino socios	2026-11-20 01:38:25.004077+00
565	47	1	2026-11-02 10:15:00+00	7	11	Grupo matutino libre	2026-11-20 01:38:25.004077+00
566	47	1	2026-11-02 11:45:00+00	13	20	Pico mañana mediodía	2026-11-20 01:38:25.004077+00
567	47	1	2026-11-02 13:30:00+00	11	16	Turno tarde apertura	2026-11-20 01:38:25.004077+00
568	47	1	2026-11-02 15:00:00+00	16	23	Pico vespertino tarde	2026-11-20 01:38:25.004077+00
569	47	1	2026-11-02 16:45:00+00	9	14	Tarde recreativa	2026-11-20 01:38:25.004077+00
570	47	1	2026-11-02 18:15:00+00	3	7	Horario noche / cierre	2026-11-20 01:38:25.004077+00
571	36	1	2026-11-03 08:30:00+00	3	5	Ingreso matutino socios	2026-11-20 01:38:31.333916+00
572	36	1	2026-11-03 10:15:00+00	8	13	Grupo matutino libre	2026-11-20 01:38:31.333916+00
573	36	1	2026-11-03 11:45:00+00	16	23	Pico mañana mediodía	2026-11-20 01:38:31.333916+00
574	36	1	2026-11-03 13:30:00+00	13	19	Turno tarde apertura	2026-11-20 01:38:31.333916+00
575	36	1	2026-11-03 15:00:00+00	19	28	Pico vespertino tarde	2026-11-20 01:38:31.333916+00
576	36	1	2026-11-03 16:45:00+00	10	17	Tarde recreativa	2026-11-20 01:38:31.333916+00
577	36	1	2026-11-03 18:15:00+00	4	8	Horario noche / cierre	2026-11-20 01:38:31.333916+00
578	37	1	2026-11-04 08:30:00+00	2	3	Ingreso matutino socios	2026-11-20 01:38:37.55215+00
579	37	1	2026-11-04 10:15:00+00	6	9	Grupo matutino libre	2026-11-20 01:38:37.55215+00
580	37	1	2026-11-04 11:45:00+00	11	16	Pico mañana mediodía	2026-11-20 01:38:37.55215+00
581	37	1	2026-11-04 13:30:00+00	9	13	Turno tarde apertura	2026-11-20 01:38:37.55215+00
582	37	1	2026-11-04 15:00:00+00	13	19	Pico vespertino tarde	2026-11-20 01:38:37.55215+00
583	37	1	2026-11-04 16:45:00+00	7	12	Tarde recreativa	2026-11-20 01:38:37.55215+00
584	37	1	2026-11-04 18:15:00+00	3	6	Horario noche / cierre	2026-11-20 01:38:37.55215+00
585	48	1	2026-11-05 08:30:00+00	2	4	Ingreso matutino socios	2026-11-20 01:38:43.876194+00
586	48	1	2026-11-05 10:15:00+00	7	11	Grupo matutino libre	2026-11-20 01:38:43.876194+00
587	48	1	2026-11-05 11:45:00+00	14	20	Pico mañana mediodía	2026-11-20 01:38:43.876194+00
588	48	1	2026-11-05 13:30:00+00	11	16	Turno tarde apertura	2026-11-20 01:38:43.876194+00
589	48	1	2026-11-05 15:00:00+00	16	24	Pico vespertino tarde	2026-11-20 01:38:43.876194+00
590	48	1	2026-11-05 16:45:00+00	9	15	Tarde recreativa	2026-11-20 01:38:43.876194+00
591	48	1	2026-11-05 18:15:00+00	3	7	Horario noche / cierre	2026-11-20 01:38:43.876194+00
592	49	1	2026-11-06 08:30:00+00	2	4	Ingreso matutino socios	2026-11-20 01:38:50.273392+00
593	49	1	2026-11-06 10:15:00+00	6	10	Grupo matutino libre	2026-11-20 01:38:50.273392+00
594	49	1	2026-11-06 11:45:00+00	12	18	Pico mañana mediodía	2026-11-20 01:38:50.273392+00
595	49	1	2026-11-06 13:30:00+00	10	15	Turno tarde apertura	2026-11-20 01:38:50.273392+00
596	49	1	2026-11-06 15:00:00+00	15	22	Pico vespertino tarde	2026-11-20 01:38:50.273392+00
597	49	1	2026-11-06 16:45:00+00	8	13	Tarde recreativa	2026-11-20 01:38:50.273392+00
598	49	1	2026-11-06 18:15:00+00	3	6	Horario noche / cierre	2026-11-20 01:38:50.273392+00
599	38	1	2026-11-07 08:30:00+00	3	6	Ingreso matutino socios	2026-11-20 01:38:56.607822+00
600	38	1	2026-11-07 10:15:00+00	10	15	Grupo matutino libre	2026-11-20 01:38:56.607822+00
601	38	1	2026-11-07 11:45:00+00	19	28	Pico mañana mediodía	2026-11-20 01:38:56.607822+00
602	38	1	2026-11-07 13:30:00+00	15	23	Turno tarde apertura	2026-11-20 01:38:56.607822+00
603	38	1	2026-11-07 15:00:00+00	23	33	Pico vespertino tarde	2026-11-20 01:38:56.607822+00
604	38	1	2026-11-07 16:45:00+00	13	20	Tarde recreativa	2026-11-20 01:38:56.607822+00
605	38	1	2026-11-07 18:15:00+00	5	10	Horario noche / cierre	2026-11-20 01:38:56.607822+00
606	50	1	2026-11-08 08:30:00+00	3	6	Ingreso matutino socios	2026-11-20 01:39:02.816518+00
607	50	1	2026-11-08 10:15:00+00	10	15	Grupo matutino libre	2026-11-20 01:39:02.816518+00
608	50	1	2026-11-08 11:45:00+00	19	28	Pico mañana mediodía	2026-11-20 01:39:02.816518+00
609	50	1	2026-11-08 13:30:00+00	15	23	Turno tarde apertura	2026-11-20 01:39:02.816518+00
610	50	1	2026-11-08 15:00:00+00	23	33	Pico vespertino tarde	2026-11-20 01:39:02.816518+00
611	50	1	2026-11-08 16:45:00+00	13	20	Tarde recreativa	2026-11-20 01:39:02.816518+00
612	50	1	2026-11-08 18:15:00+00	5	10	Horario noche / cierre	2026-11-20 01:39:02.816518+00
613	51	1	2026-11-09 08:30:00+00	2	4	Ingreso matutino socios	2026-11-20 01:39:09.016977+00
614	51	1	2026-11-09 10:15:00+00	6	10	Grupo matutino libre	2026-11-20 01:39:09.016977+00
615	51	1	2026-11-09 11:45:00+00	12	18	Pico mañana mediodía	2026-11-20 01:39:09.016977+00
616	51	1	2026-11-09 13:30:00+00	10	15	Turno tarde apertura	2026-11-20 01:39:09.016977+00
617	51	1	2026-11-09 15:00:00+00	15	21	Pico vespertino tarde	2026-11-20 01:39:09.016977+00
618	51	1	2026-11-09 16:45:00+00	8	13	Tarde recreativa	2026-11-20 01:39:09.016977+00
619	51	1	2026-11-09 18:15:00+00	3	6	Horario noche / cierre	2026-11-20 01:39:09.016977+00
620	52	1	2026-11-10 08:30:00+00	3	5	Ingreso matutino socios	2026-11-20 01:39:15.287102+00
621	52	1	2026-11-10 10:15:00+00	8	12	Grupo matutino libre	2026-11-20 01:39:15.287102+00
622	52	1	2026-11-10 11:45:00+00	15	23	Pico mañana mediodía	2026-11-20 01:39:15.287102+00
623	52	1	2026-11-10 13:30:00+00	12	19	Turno tarde apertura	2026-11-20 01:39:15.287102+00
624	52	1	2026-11-10 15:00:00+00	19	27	Pico vespertino tarde	2026-11-20 01:39:15.287102+00
393	9	1	2026-10-12 08:30:00+00	3	5	Ingreso matutino socios	2026-10-27 04:55:48.611169+00
394	9	1	2026-10-12 10:15:00+00	8	12	Grupo matutino libre	2026-10-27 04:55:48.611169+00
395	9	1	2026-10-12 11:45:00+00	15	23	Pico mañana mediodía	2026-10-27 04:55:48.611169+00
396	9	1	2026-10-12 13:30:00+00	12	18	Turno tarde apertura	2026-10-27 04:55:48.611169+00
397	9	1	2026-10-12 15:00:00+00	18	27	Pico vespertino tarde	2026-10-27 04:55:48.611169+00
398	9	1	2026-10-12 16:45:00+00	10	16	Tarde recreativa	2026-10-27 04:55:48.611169+00
399	9	1	2026-10-12 18:15:00+00	4	8	Horario noche / cierre	2026-10-27 04:55:48.611169+00
400	22	1	2026-10-13 08:30:00+00	3	5	Ingreso matutino socios	2026-10-27 04:55:54.6174+00
401	22	1	2026-10-13 10:15:00+00	8	12	Grupo matutino libre	2026-10-27 04:55:54.6174+00
402	22	1	2026-10-13 11:45:00+00	15	22	Pico mañana mediodía	2026-10-27 04:55:54.6174+00
403	22	1	2026-10-13 13:30:00+00	12	18	Turno tarde apertura	2026-10-27 04:55:54.6174+00
404	22	1	2026-10-13 15:00:00+00	18	27	Pico vespertino tarde	2026-10-27 04:55:54.6174+00
405	22	1	2026-10-13 16:45:00+00	10	16	Tarde recreativa	2026-10-27 04:55:54.6174+00
406	22	1	2026-10-13 18:15:00+00	4	8	Horario noche / cierre	2026-10-27 04:55:54.6174+00
407	10	1	2026-10-14 08:30:00+00	3	5	Ingreso matutino socios	2026-10-27 04:56:00.703488+00
408	10	1	2026-10-14 10:15:00+00	8	12	Grupo matutino libre	2026-10-27 04:56:00.703488+00
409	10	1	2026-10-14 11:45:00+00	15	22	Pico mañana mediodía	2026-10-27 04:56:00.703488+00
410	10	1	2026-10-14 13:30:00+00	12	18	Turno tarde apertura	2026-10-27 04:56:00.703488+00
411	10	1	2026-10-14 15:00:00+00	18	26	Pico vespertino tarde	2026-10-27 04:56:00.703488+00
412	10	1	2026-10-14 16:45:00+00	10	16	Tarde recreativa	2026-10-27 04:56:00.703488+00
413	10	1	2026-10-14 18:15:00+00	4	8	Horario noche / cierre	2026-10-27 04:56:00.703488+00
414	23	1	2026-10-15 08:30:00+00	3	5	Ingreso matutino socios	2026-10-27 04:56:06.800776+00
415	23	1	2026-10-15 10:15:00+00	8	12	Grupo matutino libre	2026-10-27 04:56:06.800776+00
416	23	1	2026-10-15 11:45:00+00	16	23	Pico mañana mediodía	2026-10-27 04:56:06.800776+00
417	23	1	2026-10-15 13:30:00+00	12	19	Turno tarde apertura	2026-10-27 04:56:06.800776+00
418	23	1	2026-10-15 15:00:00+00	19	28	Pico vespertino tarde	2026-10-27 04:56:06.800776+00
419	23	1	2026-10-15 16:45:00+00	10	17	Tarde recreativa	2026-10-27 04:56:06.800776+00
420	23	1	2026-10-15 18:15:00+00	4	8	Horario noche / cierre	2026-10-27 04:56:06.800776+00
421	24	1	2026-10-16 08:30:00+00	2	4	Ingreso matutino socios	2026-10-27 04:56:12.86187+00
422	24	1	2026-10-16 10:15:00+00	7	10	Grupo matutino libre	2026-10-27 04:56:12.86187+00
423	24	1	2026-10-16 11:45:00+00	13	19	Pico mañana mediodía	2026-10-27 04:56:12.86187+00
424	24	1	2026-10-16 13:30:00+00	10	15	Turno tarde apertura	2026-10-27 04:56:12.86187+00
425	24	1	2026-10-16 15:00:00+00	15	23	Pico vespertino tarde	2026-10-27 04:56:12.86187+00
426	24	1	2026-10-16 16:45:00+00	8	14	Tarde recreativa	2026-10-27 04:56:12.86187+00
427	24	1	2026-10-16 18:15:00+00	3	7	Horario noche / cierre	2026-10-27 04:56:12.86187+00
428	25	1	2026-10-17 08:30:00+00	5	8	Ingreso matutino socios	2026-10-27 04:56:18.928063+00
429	25	1	2026-10-17 10:15:00+00	14	21	Grupo matutino libre	2026-10-27 04:56:18.928063+00
430	25	1	2026-10-17 11:45:00+00	26	39	Pico mañana mediodía	2026-10-27 04:56:18.928063+00
431	25	1	2026-10-17 13:30:00+00	21	31	Turno tarde apertura	2026-10-27 04:56:18.928063+00
432	25	1	2026-10-17 15:00:00+00	31	46	Pico vespertino tarde	2026-10-27 04:56:18.928063+00
433	25	1	2026-10-17 16:45:00+00	17	28	Tarde recreativa	2026-10-27 04:56:18.928063+00
434	25	1	2026-10-17 18:15:00+00	7	14	Horario noche / cierre	2026-10-27 04:56:18.928063+00
435	11	1	2026-10-18 08:30:00+00	5	8	Ingreso matutino socios	2026-10-27 04:56:25.014301+00
436	11	1	2026-10-18 10:15:00+00	14	21	Grupo matutino libre	2026-10-27 04:56:25.014301+00
437	11	1	2026-10-18 11:45:00+00	26	38	Pico mañana mediodía	2026-10-27 04:56:25.014301+00
438	11	1	2026-10-18 13:30:00+00	21	31	Turno tarde apertura	2026-10-27 04:56:25.014301+00
439	11	1	2026-10-18 15:00:00+00	31	45	Pico vespertino tarde	2026-10-27 04:56:25.014301+00
440	11	1	2026-10-18 16:45:00+00	17	28	Tarde recreativa	2026-10-27 04:56:25.014301+00
441	11	1	2026-10-18 18:15:00+00	7	14	Horario noche / cierre	2026-10-27 04:56:25.014301+00
442	26	1	2026-10-19 08:30:00+00	3	5	Ingreso matutino socios	2026-10-27 04:56:31.178387+00
443	26	1	2026-10-19 10:15:00+00	8	12	Grupo matutino libre	2026-10-27 04:56:31.178387+00
444	26	1	2026-10-19 11:45:00+00	15	22	Pico mañana mediodía	2026-10-27 04:56:31.178387+00
445	26	1	2026-10-19 13:30:00+00	12	18	Turno tarde apertura	2026-10-27 04:56:31.178387+00
446	26	1	2026-10-19 15:00:00+00	18	27	Pico vespertino tarde	2026-10-27 04:56:31.178387+00
447	26	1	2026-10-19 16:45:00+00	10	16	Tarde recreativa	2026-10-27 04:56:31.178387+00
448	26	1	2026-10-19 18:15:00+00	4	8	Horario noche / cierre	2026-10-27 04:56:31.178387+00
449	27	1	2026-10-20 08:30:00+00	2	4	Ingreso matutino socios	2026-10-27 04:56:37.199637+00
450	27	1	2026-10-20 10:15:00+00	7	11	Grupo matutino libre	2026-10-27 04:56:37.199637+00
451	27	1	2026-10-20 11:45:00+00	14	21	Pico mañana mediodía	2026-10-27 04:56:37.199637+00
452	27	1	2026-10-20 13:30:00+00	11	17	Turno tarde apertura	2026-10-27 04:56:37.199637+00
453	27	1	2026-10-20 15:00:00+00	17	25	Pico vespertino tarde	2026-10-27 04:56:37.199637+00
454	27	1	2026-10-20 16:45:00+00	9	15	Tarde recreativa	2026-10-27 04:56:37.199637+00
455	27	1	2026-10-20 18:15:00+00	3	7	Horario noche / cierre	2026-10-27 04:56:37.199637+00
456	12	1	2026-10-21 08:30:00+00	2	4	Ingreso matutino socios	2026-10-27 04:56:43.263926+00
457	12	1	2026-10-21 10:15:00+00	7	11	Grupo matutino libre	2026-10-27 04:56:43.263926+00
458	12	1	2026-10-21 11:45:00+00	14	21	Pico mañana mediodía	2026-10-27 04:56:43.263926+00
459	12	1	2026-10-21 13:30:00+00	11	17	Turno tarde apertura	2026-10-27 04:56:43.263926+00
460	12	1	2026-10-21 15:00:00+00	17	25	Pico vespertino tarde	2026-10-27 04:56:43.263926+00
461	12	1	2026-10-21 16:45:00+00	9	15	Tarde recreativa	2026-10-27 04:56:43.263926+00
462	12	1	2026-10-21 18:15:00+00	3	7	Horario noche / cierre	2026-10-27 04:56:43.263926+00
316	15	1	2026-10-01 08:30:00+00	2	3	Ingreso matutino socios	2026-10-27 04:54:41.459361+00
317	15	1	2026-10-01 10:15:00+00	6	9	Grupo matutino libre	2026-10-27 04:54:41.459361+00
318	15	1	2026-10-01 11:45:00+00	11	17	Pico mañana mediodía	2026-10-27 04:54:41.459361+00
319	15	1	2026-10-01 13:30:00+00	9	14	Turno tarde apertura	2026-10-27 04:54:41.459361+00
320	15	1	2026-10-01 15:00:00+00	14	20	Pico vespertino tarde	2026-10-27 04:54:41.459361+00
321	15	1	2026-10-01 16:45:00+00	7	12	Tarde recreativa	2026-10-27 04:54:41.459361+00
322	15	1	2026-10-01 18:15:00+00	3	6	Horario noche / cierre	2026-10-27 04:54:41.459361+00
463	28	1	2026-10-22 08:30:00+00	2	4	Ingreso matutino socios	2026-10-27 04:56:49.382819+00
464	28	1	2026-10-22 10:15:00+00	6	10	Grupo matutino libre	2026-10-27 04:56:49.382819+00
465	28	1	2026-10-22 11:45:00+00	13	19	Pico mañana mediodía	2026-10-27 04:56:49.382819+00
466	28	1	2026-10-22 13:30:00+00	10	15	Turno tarde apertura	2026-10-27 04:56:49.382819+00
467	28	1	2026-10-22 15:00:00+00	15	22	Pico vespertino tarde	2026-10-27 04:56:49.382819+00
468	28	1	2026-10-22 16:45:00+00	8	13	Tarde recreativa	2026-10-27 04:56:49.382819+00
469	28	1	2026-10-22 18:15:00+00	3	6	Horario noche / cierre	2026-10-27 04:56:49.382819+00
470	29	1	2026-10-23 08:30:00+00	2	4	Ingreso matutino socios	2026-10-27 04:56:55.954149+00
471	29	1	2026-10-23 10:15:00+00	7	11	Grupo matutino libre	2026-10-27 04:56:55.954149+00
472	29	1	2026-10-23 11:45:00+00	14	20	Pico mañana mediodía	2026-10-27 04:56:55.954149+00
473	29	1	2026-10-23 13:30:00+00	11	16	Turno tarde apertura	2026-10-27 04:56:55.954149+00
474	29	1	2026-10-23 15:00:00+00	16	24	Pico vespertino tarde	2026-10-27 04:56:55.954149+00
475	29	1	2026-10-23 16:45:00+00	9	14	Tarde recreativa	2026-10-27 04:56:55.954149+00
476	29	1	2026-10-23 18:15:00+00	3	7	Horario noche / cierre	2026-10-27 04:56:55.954149+00
477	30	1	2026-10-24 08:30:00+00	5	8	Ingreso matutino socios	2026-10-27 04:57:02.049107+00
478	30	1	2026-10-24 10:15:00+00	13	20	Grupo matutino libre	2026-10-27 04:57:02.049107+00
479	30	1	2026-10-24 11:45:00+00	25	37	Pico mañana mediodía	2026-10-27 04:57:02.049107+00
480	30	1	2026-10-24 13:30:00+00	20	30	Turno tarde apertura	2026-10-27 04:57:02.049107+00
481	30	1	2026-10-24 15:00:00+00	30	43	Pico vespertino tarde	2026-10-27 04:57:02.049107+00
482	30	1	2026-10-24 16:45:00+00	16	26	Tarde recreativa	2026-10-27 04:57:02.049107+00
483	30	1	2026-10-24 18:15:00+00	6	13	Horario noche / cierre	2026-10-27 04:57:02.049107+00
484	13	1	2026-10-25 08:30:00+00	4	7	Ingreso matutino socios	2026-10-27 04:57:08.113447+00
485	13	1	2026-10-25 10:15:00+00	11	17	Grupo matutino libre	2026-10-27 04:57:08.113447+00
486	13	1	2026-10-25 11:45:00+00	22	32	Pico mañana mediodía	2026-10-27 04:57:08.113447+00
487	13	1	2026-10-25 13:30:00+00	17	26	Turno tarde apertura	2026-10-27 04:57:08.113447+00
488	13	1	2026-10-25 15:00:00+00	26	38	Pico vespertino tarde	2026-10-27 04:57:08.113447+00
489	13	1	2026-10-25 16:45:00+00	14	23	Tarde recreativa	2026-10-27 04:57:08.113447+00
490	13	1	2026-10-25 18:15:00+00	5	11	Horario noche / cierre	2026-10-27 04:57:08.113447+00
491	14	1	2026-10-26 08:30:00+00	2	4	Ingreso matutino socios	2026-10-27 04:57:14.133877+00
492	14	1	2026-10-26 10:15:00+00	7	10	Grupo matutino libre	2026-10-27 04:57:14.133877+00
493	14	1	2026-10-26 11:45:00+00	13	19	Pico mañana mediodía	2026-10-27 04:57:14.133877+00
494	14	1	2026-10-26 13:30:00+00	10	16	Turno tarde apertura	2026-10-27 04:57:14.133877+00
495	14	1	2026-10-26 15:00:00+00	16	23	Pico vespertino tarde	2026-10-27 04:57:14.133877+00
496	14	1	2026-10-26 16:45:00+00	8	14	Tarde recreativa	2026-10-27 04:57:14.133877+00
497	14	1	2026-10-26 18:15:00+00	3	7	Horario noche / cierre	2026-10-27 04:57:14.133877+00
498	31	1	2026-10-27 08:30:00+00	3	5	Ingreso matutino socios	2026-10-27 04:57:20.206544+00
499	31	1	2026-10-27 10:15:00+00	8	12	Grupo matutino libre	2026-10-27 04:57:20.206544+00
500	31	1	2026-10-27 11:45:00+00	15	22	Pico mañana mediodía	2026-10-27 04:57:20.206544+00
501	31	1	2026-10-27 13:30:00+00	12	18	Turno tarde apertura	2026-10-27 04:57:20.206544+00
502	31	1	2026-10-27 15:00:00+00	18	26	Pico vespertino tarde	2026-10-27 04:57:20.206544+00
503	31	1	2026-10-27 16:45:00+00	10	16	Tarde recreativa	2026-10-27 04:57:20.206544+00
504	31	1	2026-10-27 18:15:00+00	4	8	Horario noche / cierre	2026-10-27 04:57:20.206544+00
505	32	1	2026-10-28 08:30:00+00	2	4	Ingreso matutino socios	2026-10-27 04:57:26.283711+00
506	32	1	2026-10-28 10:15:00+00	6	9	Grupo matutino libre	2026-10-27 04:57:26.283711+00
507	32	1	2026-10-28 11:45:00+00	12	17	Pico mañana mediodía	2026-10-27 04:57:26.283711+00
508	32	1	2026-10-28 13:30:00+00	9	14	Turno tarde apertura	2026-10-27 04:57:26.283711+00
509	32	1	2026-10-28 15:00:00+00	14	20	Pico vespertino tarde	2026-10-27 04:57:26.283711+00
510	32	1	2026-10-28 16:45:00+00	8	12	Tarde recreativa	2026-10-27 04:57:26.283711+00
511	32	1	2026-10-28 18:15:00+00	3	6	Horario noche / cierre	2026-10-27 04:57:26.283711+00
512	33	1	2026-10-29 08:30:00+00	2	3	Ingreso matutino socios	2026-10-27 04:57:32.323993+00
513	33	1	2026-10-29 10:15:00+00	5	8	Grupo matutino libre	2026-10-27 04:57:32.323993+00
514	33	1	2026-10-29 11:45:00+00	10	15	Pico mañana mediodía	2026-10-27 04:57:32.323993+00
515	33	1	2026-10-29 13:30:00+00	8	12	Turno tarde apertura	2026-10-27 04:57:32.323993+00
516	33	1	2026-10-29 15:00:00+00	12	18	Pico vespertino tarde	2026-10-27 04:57:32.323993+00
517	33	1	2026-10-29 16:45:00+00	7	11	Tarde recreativa	2026-10-27 04:57:32.323993+00
518	33	1	2026-10-29 18:15:00+00	2	5	Horario noche / cierre	2026-10-27 04:57:32.323993+00
519	34	1	2026-10-30 08:30:00+00	2	4	Ingreso matutino socios	2026-10-27 04:57:38.393177+00
520	34	1	2026-10-30 10:15:00+00	7	10	Grupo matutino libre	2026-10-27 04:57:38.393177+00
521	34	1	2026-10-30 11:45:00+00	13	19	Pico mañana mediodía	2026-10-27 04:57:38.393177+00
522	34	1	2026-10-30 13:30:00+00	10	16	Turno tarde apertura	2026-10-27 04:57:38.393177+00
523	34	1	2026-10-30 15:00:00+00	16	23	Pico vespertino tarde	2026-10-27 04:57:38.393177+00
524	34	1	2026-10-30 16:45:00+00	9	14	Tarde recreativa	2026-10-27 04:57:38.393177+00
525	34	1	2026-10-30 18:15:00+00	3	7	Horario noche / cierre	2026-10-27 04:57:38.393177+00
625	52	1	2026-11-10 16:45:00+00	10	17	Tarde recreativa	2026-11-20 01:39:15.287102+00
626	52	1	2026-11-10 18:15:00+00	4	8	Horario noche / cierre	2026-11-20 01:39:15.287102+00
627	53	1	2026-11-11 08:30:00+00	3	5	Ingreso matutino socios	2026-11-20 01:39:21.624178+00
628	53	1	2026-11-11 10:15:00+00	8	12	Grupo matutino libre	2026-11-20 01:39:21.624178+00
629	53	1	2026-11-11 11:45:00+00	15	23	Pico mañana mediodía	2026-11-20 01:39:21.624178+00
630	53	1	2026-11-11 13:30:00+00	12	18	Turno tarde apertura	2026-11-20 01:39:21.624178+00
631	53	1	2026-11-11 15:00:00+00	18	27	Pico vespertino tarde	2026-11-20 01:39:21.624178+00
632	53	1	2026-11-11 16:45:00+00	10	16	Tarde recreativa	2026-11-20 01:39:21.624178+00
633	53	1	2026-11-11 18:15:00+00	4	8	Horario noche / cierre	2026-11-20 01:39:21.624178+00
641	41	1	2026-11-13 08:30:00+00	3	5	Ingreso matutino socios	2026-11-20 01:39:34.067661+00
642	41	1	2026-11-13 10:15:00+00	8	12	Grupo matutino libre	2026-11-20 01:39:34.067661+00
643	41	1	2026-11-13 11:45:00+00	15	23	Pico mañana mediodía	2026-11-20 01:39:34.067661+00
644	41	1	2026-11-13 13:30:00+00	12	18	Turno tarde apertura	2026-11-20 01:39:34.067661+00
645	41	1	2026-11-13 15:00:00+00	18	27	Pico vespertino tarde	2026-11-20 01:39:34.067661+00
646	41	1	2026-11-13 16:45:00+00	10	16	Tarde recreativa	2026-11-20 01:39:34.067661+00
647	41	1	2026-11-13 18:15:00+00	4	8	Horario noche / cierre	2026-11-20 01:39:34.067661+00
655	54	1	2026-11-15 08:30:00+00	4	7	Ingreso matutino socios	2026-11-20 01:39:46.409939+00
656	54	1	2026-11-15 10:15:00+00	12	18	Grupo matutino libre	2026-11-20 01:39:46.409939+00
657	54	1	2026-11-15 11:45:00+00	22	33	Pico mañana mediodía	2026-11-20 01:39:46.409939+00
658	54	1	2026-11-15 13:30:00+00	18	27	Turno tarde apertura	2026-11-20 01:39:46.409939+00
659	54	1	2026-11-15 15:00:00+00	27	39	Pico vespertino tarde	2026-11-20 01:39:46.409939+00
660	54	1	2026-11-15 16:45:00+00	15	24	Tarde recreativa	2026-11-20 01:39:46.409939+00
661	54	1	2026-11-15 18:15:00+00	6	12	Horario noche / cierre	2026-11-20 01:39:46.409939+00
662	55	1	2026-11-16 08:30:00+00	2	3	Ingreso matutino socios	2026-11-20 01:39:52.72283+00
663	55	1	2026-11-16 10:15:00+00	5	8	Grupo matutino libre	2026-11-20 01:39:52.72283+00
664	55	1	2026-11-16 11:45:00+00	11	16	Pico mañana mediodía	2026-11-20 01:39:52.72283+00
665	55	1	2026-11-16 13:30:00+00	8	13	Turno tarde apertura	2026-11-20 01:39:52.72283+00
666	55	1	2026-11-16 15:00:00+00	13	19	Pico vespertino tarde	2026-11-20 01:39:52.72283+00
667	55	1	2026-11-16 16:45:00+00	7	11	Tarde recreativa	2026-11-20 01:39:52.72283+00
668	55	1	2026-11-16 18:15:00+00	2	5	Horario noche / cierre	2026-11-20 01:39:52.72283+00
669	56	1	2026-11-17 08:30:00+00	3	5	Ingreso matutino socios	2026-11-20 01:39:58.973255+00
670	56	1	2026-11-17 10:15:00+00	8	12	Grupo matutino libre	2026-11-20 01:39:58.973255+00
671	56	1	2026-11-17 11:45:00+00	15	22	Pico mañana mediodía	2026-11-20 01:39:58.973255+00
672	56	1	2026-11-17 13:30:00+00	12	18	Turno tarde apertura	2026-11-20 01:39:58.973255+00
673	56	1	2026-11-17 15:00:00+00	18	27	Pico vespertino tarde	2026-11-20 01:39:58.973255+00
674	56	1	2026-11-17 16:45:00+00	10	16	Tarde recreativa	2026-11-20 01:39:58.973255+00
675	56	1	2026-11-17 18:15:00+00	4	8	Horario noche / cierre	2026-11-20 01:39:58.973255+00
676	57	1	2026-11-18 08:30:00+00	2	4	Ingreso matutino socios	2026-11-20 01:40:05.436564+00
677	57	1	2026-11-18 10:15:00+00	7	10	Grupo matutino libre	2026-11-20 01:40:05.436564+00
678	57	1	2026-11-18 11:45:00+00	13	19	Pico mañana mediodía	2026-11-20 01:40:05.436564+00
679	57	1	2026-11-18 13:30:00+00	10	15	Turno tarde apertura	2026-11-20 01:40:05.436564+00
680	57	1	2026-11-18 15:00:00+00	15	22	Pico vespertino tarde	2026-11-20 01:40:05.436564+00
681	57	1	2026-11-18 16:45:00+00	8	14	Tarde recreativa	2026-11-20 01:40:05.436564+00
682	57	1	2026-11-18 18:15:00+00	3	7	Horario noche / cierre	2026-11-20 01:40:05.436564+00
690	58	1	2026-11-20 08:30:00+00	3	5	Ingreso matutino socios	2026-11-20 01:40:17.817715+00
691	58	1	2026-11-20 10:15:00+00	8	13	Grupo matutino libre	2026-11-20 01:40:17.817715+00
692	58	1	2026-11-20 11:45:00+00	16	23	Pico mañana mediodía	2026-11-20 01:40:17.817715+00
693	58	1	2026-11-20 13:30:00+00	13	19	Turno tarde apertura	2026-11-20 01:40:17.817715+00
694	58	1	2026-11-20 15:00:00+00	19	28	Pico vespertino tarde	2026-11-20 01:40:17.817715+00
695	58	1	2026-11-20 16:45:00+00	10	17	Tarde recreativa	2026-11-20 01:40:17.817715+00
634	40	1	2026-11-12 08:30:00+00	2	3	Ingreso matutino socios	2026-11-20 01:39:27.888273+00
635	40	1	2026-11-12 10:15:00+00	6	9	Grupo matutino libre	2026-11-20 01:39:27.888273+00
636	40	1	2026-11-12 11:45:00+00	11	16	Pico mañana mediodía	2026-11-20 01:39:27.888273+00
637	40	1	2026-11-12 13:30:00+00	9	13	Turno tarde apertura	2026-11-20 01:39:27.888273+00
638	40	1	2026-11-12 15:00:00+00	13	19	Pico vespertino tarde	2026-11-20 01:39:27.888273+00
639	40	1	2026-11-12 16:45:00+00	7	12	Tarde recreativa	2026-11-20 01:39:27.888273+00
640	40	1	2026-11-12 18:15:00+00	3	6	Horario noche / cierre	2026-11-20 01:39:27.888273+00
648	43	1	2026-11-14 08:30:00+00	5	8	Ingreso matutino socios	2026-11-20 01:39:40.213814+00
649	43	1	2026-11-14 10:15:00+00	13	20	Grupo matutino libre	2026-11-20 01:39:40.213814+00
650	43	1	2026-11-14 11:45:00+00	25	37	Pico mañana mediodía	2026-11-20 01:39:40.213814+00
651	43	1	2026-11-14 13:30:00+00	20	30	Turno tarde apertura	2026-11-20 01:39:40.213814+00
652	43	1	2026-11-14 15:00:00+00	30	44	Pico vespertino tarde	2026-11-20 01:39:40.213814+00
653	43	1	2026-11-14 16:45:00+00	16	27	Tarde recreativa	2026-11-20 01:39:40.213814+00
654	43	1	2026-11-14 18:15:00+00	6	13	Horario noche / cierre	2026-11-20 01:39:40.213814+00
683	45	1	2026-11-19 08:30:00+00	2	3	Ingreso matutino socios	2026-11-20 01:40:11.541221+00
684	45	1	2026-11-19 10:15:00+00	6	9	Grupo matutino libre	2026-11-20 01:40:11.541221+00
685	45	1	2026-11-19 11:45:00+00	11	16	Pico mañana mediodía	2026-11-20 01:40:11.541221+00
686	45	1	2026-11-19 13:30:00+00	9	13	Turno tarde apertura	2026-11-20 01:40:11.541221+00
687	45	1	2026-11-19 15:00:00+00	13	19	Pico vespertino tarde	2026-11-20 01:40:11.541221+00
688	45	1	2026-11-19 16:45:00+00	7	12	Tarde recreativa	2026-11-20 01:40:11.541221+00
689	45	1	2026-11-19 18:15:00+00	3	6	Horario noche / cierre	2026-11-20 01:40:11.541221+00
696	58	1	2026-11-20 18:15:00+00	3	7	Horario noche / cierre	2026-11-21 03:24:07.531035+00
697	59	1	2026-11-21 08:30:00+00	4	7	Ingreso matutino socios	2026-11-21 04:03:06.430549+00
698	59	1	2026-11-21 10:15:00+00	12	18	Grupo matutino libre	2026-11-21 04:03:06.430549+00
699	59	1	2026-11-21 11:45:00+00	22	33	Pico mañana mediodía	2026-11-21 04:03:06.430549+00
700	59	1	2026-11-21 13:30:00+00	18	27	Turno tarde apertura	2026-11-21 04:03:06.430549+00
701	59	1	2026-11-21 15:00:00+00	27	39	Pico vespertino tarde	2026-11-21 04:03:06.430549+00
702	59	1	2026-11-21 16:45:00+00	15	24	Tarde recreativa	2026-11-21 04:03:06.430549+00
703	59	1	2026-11-21 18:15:00+00	6	12	Horario noche / cierre	2026-11-21 04:03:06.430549+00
704	62	1	2026-11-23 08:15:00+00	2	4	Apertura temprana	2026-11-23 19:09:19.630741+00
705	62	1	2026-11-23 09:20:00+00	4	7	Entrada matutina	2026-11-23 19:09:19.630741+00
706	62	1	2026-11-23 10:10:00+00	6	11	Grupo matutino	2026-11-23 19:09:19.630741+00
707	62	1	2026-11-23 11:30:00+00	10	16	Pico de mañana	2026-11-23 19:09:19.630741+00
708	62	1	2026-11-23 12:25:00+00	9	15	Entradas mediodía	2026-11-23 19:09:19.630741+00
709	62	1	2026-11-23 13:40:00+00	8	13	Turno tarde	2026-11-23 19:09:19.630741+00
710	62	1	2026-11-23 14:20:00+00	11	18	Pico vespertino	2026-11-23 19:09:19.630741+00
711	62	1	2026-11-23 15:00:00+00	6	10	Ingreso 15:00	2026-11-23 19:09:19.630741+00
722	67	1	2026-11-27 08:15:00+00	3	4	Apertura temprana	2026-11-27 16:13:54.506286+00
723	67	1	2026-11-27 09:10:00+00	6	10	Entrada matutina familias	2026-11-27 16:13:54.506286+00
724	67	1	2026-11-27 10:05:00+00	10	16	Grupo escolar / recreativo	2026-11-27 16:13:54.506286+00
725	67	1	2026-11-27 11:15:00+00	14	25	Pico de mañana	2026-11-27 16:13:54.506286+00
726	67	1	2026-11-27 12:20:00+00	12	22	Entradas mediodía	2026-11-27 16:13:54.506286+00
727	67	1	2026-11-27 13:30:00+00	10	19	Turno tarde	2026-11-27 16:13:54.506286+00
728	67	1	2026-11-27 14:15:00+00	12	24	Pico vespertino	2026-11-27 16:13:54.506286+00
729	67	1	2026-11-27 15:10:00+00	10	18	Tarde familiar	2026-11-27 16:13:54.506286+00
730	67	1	2026-11-27 16:05:00+00	8	14	Tarde recreativa	2026-11-27 16:13:54.506286+00
731	67	1	2026-11-27 17:00:00+00	6	12	Turno vespertino (5:00 PM)	2026-11-27 16:13:54.506286+00
\.


--
-- TOC entry 4364 (class 0 OID 17870)
-- Dependencies: 416
-- Data for Name: dosificacion; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.dosificacion (id_dosificacion, id_jornada, aluminio_g, cobre_g, cloro_g, sigla_metodo, sigla_estado, fecha_activacion, fecha_finalizacion, creado_en) FROM stdin;
32	15	501.60	434.70	46.30	AUT	FIN	2026-10-01 20:30:00+00	2026-10-01 21:00:00+00	2026-10-27 04:54:46.526809+00
33	16	515.30	428.60	48.10	AUT	FIN	2026-10-02 20:30:00+00	2026-10-02 21:00:00+00	2026-10-27 04:54:52.73391+00
34	17	550.40	478.90	51.40	AUT	FIN	2026-10-03 20:30:00+00	2026-10-03 21:00:00+00	2026-10-27 04:54:58.926946+00
35	18	536.10	437.00	52.50	AUT	FIN	2026-10-04 20:30:00+00	2026-10-04 21:00:00+00	2026-10-27 04:55:04.962253+00
36	19	530.10	435.20	47.40	AUT	FIN	2026-10-05 20:30:00+00	2026-10-05 21:00:00+00	2026-10-27 04:55:11.006167+00
37	5	506.60	426.90	48.50	AUT	FIN	2026-10-06 20:30:00+00	2026-10-06 21:00:00+00	2026-10-27 04:55:17.066487+00
38	6	506.20	437.10	45.40	AUT	FIN	2026-10-07 20:30:00+00	2026-10-07 21:00:00+00	2026-10-27 04:55:23.160702+00
39	20	492.50	422.10	49.90	AUT	FIN	2026-10-08 20:30:00+00	2026-10-08 21:00:00+00	2026-10-27 04:55:29.203742+00
40	21	498.70	439.10	50.70	AUT	FIN	2026-10-09 20:30:00+00	2026-10-09 21:00:00+00	2026-10-27 04:55:35.30096+00
41	7	557.20	456.30	52.40	AUT	FIN	2026-10-10 20:30:00+00	2026-10-10 21:00:00+00	2026-10-27 04:55:41.403779+00
42	8	528.70	442.40	52.00	AUT	FIN	2026-10-11 20:30:00+00	2026-10-11 21:00:00+00	2026-10-27 04:55:47.549221+00
43	9	533.40	444.20	50.10	AUT	FIN	2026-10-12 20:30:00+00	2026-10-12 21:00:00+00	2026-10-27 04:55:53.545602+00
44	22	537.50	442.20	48.90	AUT	FIN	2026-10-13 20:30:00+00	2026-10-13 21:00:00+00	2026-10-27 04:55:59.611523+00
45	10	526.60	430.90	49.60	AUT	FIN	2026-10-14 20:30:00+00	2026-10-14 21:00:00+00	2026-10-27 04:56:05.732909+00
46	23	524.40	440.00	49.20	AUT	FIN	2026-10-15 20:30:00+00	2026-10-15 21:00:00+00	2026-10-27 04:56:11.790808+00
47	24	555.20	420.60	46.80	AUT	FIN	2026-10-16 20:30:00+00	2026-10-16 21:00:00+00	2026-10-27 04:56:17.860176+00
48	25	537.30	435.40	51.10	AUT	FIN	2026-10-17 20:30:00+00	2026-10-17 21:00:00+00	2026-10-27 04:56:23.929383+00
49	11	543.60	457.70	53.50	AUT	FIN	2026-10-18 20:30:00+00	2026-10-18 21:00:00+00	2026-10-27 04:56:30.094359+00
50	26	523.70	443.90	48.40	AUT	FIN	2026-10-19 20:30:00+00	2026-10-19 21:00:00+00	2026-10-27 04:56:36.133641+00
51	27	533.70	428.50	47.80	AUT	FIN	2026-10-20 20:30:00+00	2026-10-20 21:00:00+00	2026-10-27 04:56:42.190655+00
52	12	526.80	440.10	46.10	AUT	FIN	2026-10-21 20:30:00+00	2026-10-21 21:00:00+00	2026-10-27 04:56:48.278867+00
53	28	504.70	423.80	48.10	AUT	FIN	2026-10-22 20:30:00+00	2026-10-22 21:00:00+00	2026-10-27 04:56:54.869898+00
54	29	497.80	429.80	48.80	AUT	FIN	2026-10-23 20:30:00+00	2026-10-23 21:00:00+00	2026-10-27 04:57:00.969081+00
55	30	532.30	453.60	52.10	AUT	FIN	2026-10-24 20:30:00+00	2026-10-24 21:00:00+00	2026-10-27 04:57:07.042605+00
56	13	538.60	444.20	50.50	AUT	FIN	2026-10-25 20:30:00+00	2026-10-25 21:00:00+00	2026-10-27 04:57:13.070643+00
57	14	502.60	441.70	48.30	AUT	FIN	2026-10-26 20:30:00+00	2026-10-26 21:00:00+00	2026-10-27 04:57:19.141575+00
58	31	518.40	443.40	51.00	AUT	FIN	2026-10-27 20:30:00+00	2026-10-27 21:00:00+00	2026-10-27 04:57:25.211865+00
59	32	538.20	438.50	49.20	AUT	FIN	2026-10-28 20:30:00+00	2026-10-28 21:00:00+00	2026-10-27 04:57:31.224918+00
60	33	496.90	426.80	48.70	AUT	FIN	2026-10-29 20:30:00+00	2026-10-29 21:00:00+00	2026-10-27 04:57:37.329143+00
61	34	512.60	417.90	51.30	AUT	FIN	2026-10-30 20:30:00+00	2026-10-30 21:00:00+00	2026-10-27 04:57:43.363552+00
62	35	520.40	475.00	50.00	AUT	FIN	2026-10-31 20:30:00+00	2026-10-31 21:00:00+00	2026-10-27 04:57:49.385432+00
63	46	536.40	470.50	50.80	AUT	FIN	2026-11-01 20:30:00+00	2026-11-01 21:00:00+00	2026-11-20 01:38:23.767661+00
64	47	506.40	437.30	50.70	AUT	FIN	2026-11-02 20:30:00+00	2026-11-02 21:00:00+00	2026-11-20 01:38:30.144152+00
65	36	522.40	436.20	49.30	AUT	FIN	2026-11-03 20:30:00+00	2026-11-03 21:00:00+00	2026-11-20 01:38:36.471071+00
66	37	490.50	425.70	48.00	AUT	FIN	2026-11-04 20:30:00+00	2026-11-04 21:00:00+00	2026-11-20 01:38:42.668027+00
67	48	530.00	425.50	50.00	AUT	FIN	2026-11-05 20:30:00+00	2026-11-05 21:00:00+00	2026-11-20 01:38:49.054455+00
68	49	482.30	428.00	47.40	AUT	FIN	2026-11-06 20:30:00+00	2026-11-06 21:00:00+00	2026-11-20 01:38:55.528698+00
69	38	522.90	438.00	51.00	AUT	FIN	2026-11-07 20:30:00+00	2026-11-07 21:00:00+00	2026-11-20 01:39:01.596623+00
70	50	497.50	446.10	50.20	AUT	FIN	2026-11-08 20:30:00+00	2026-11-08 21:00:00+00	2026-11-20 01:39:07.809814+00
71	51	510.70	455.80	49.60	AUT	FIN	2026-11-09 20:30:00+00	2026-11-09 21:00:00+00	2026-11-20 01:39:14.039936+00
72	52	522.20	443.10	51.40	AUT	FIN	2026-11-10 20:30:00+00	2026-11-10 21:00:00+00	2026-11-20 01:39:20.42026+00
73	53	555.10	437.70	46.40	AUT	FIN	2026-11-11 20:30:00+00	2026-11-11 21:00:00+00	2026-11-20 01:39:26.692328+00
75	41	529.30	454.10	47.90	AUT	FIN	2026-11-13 20:30:00+00	2026-11-13 21:00:00+00	2026-11-20 01:39:39.138837+00
77	54	534.40	443.40	54.60	AUT	FIN	2026-11-15 20:30:00+00	2026-11-15 21:00:00+00	2026-11-20 01:39:51.491086+00
78	55	521.90	436.80	48.60	AUT	FIN	2026-11-16 20:30:00+00	2026-11-16 21:00:00+00	2026-11-20 01:39:57.755287+00
79	56	509.20	440.30	51.70	AUT	FIN	2026-11-17 20:30:00+00	2026-11-17 21:00:00+00	2026-11-20 01:40:04.064409+00
80	57	516.00	426.70	46.30	AUT	FIN	2026-11-18 20:30:00+00	2026-11-18 21:00:00+00	2026-11-20 01:40:10.440453+00
74	40	525.10	445.40	45.10	AUT	FIN	2026-11-12 20:30:00+00	2026-11-12 21:00:00+00	2026-11-20 01:39:32.967484+00
76	43	539.10	440.30	49.70	AUT	FIN	2026-11-14 20:30:00+00	2026-11-14 21:00:00+00	2026-11-20 01:39:45.201961+00
81	45	510.10	420.50	45.20	AUT	FIN	2026-11-19 20:30:00+00	2026-11-19 21:00:00+00	2026-11-20 01:40:16.605738+00
82	58	511.50	447.20	49.50	AUT	FIN	2026-11-20 20:30:00+00	2026-11-20 21:00:00+00	2026-11-21 03:24:07.531035+00
83	59	520.50	463.70	54.20	AUT	FIN	2026-11-21 20:30:00+00	2026-11-21 21:00:00+00	2026-11-21 04:03:06.430549+00
\.


--
-- TOC entry 4414 (class 0 OID 25418)
-- Dependencies: 470
-- Data for Name: dosificacion_parcial; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.dosificacion_parcial (id_parcial, id_jornada, fecha_hora, quimico, cantidad_g) FROM stdin;
1	6	2026-10-07 10:51:01.985619+00	Cloro	25.00
2	6	2026-10-07 10:51:08.36186+00	Sulfato de Cobre	5.00
3	7	2026-10-10 16:05:06.049038+00	Cloro	25.00
4	7	2026-10-10 16:31:58.244966+00	Sulfato de Cobre	5.00
5	10	2026-10-14 21:05:54.753568+00	Cloro	25.00
28	37	2026-11-04 10:00:00+00	Cloro	25.00
29	37	2026-11-04 10:00:00+00	Sulfato de Cobre	5.00
30	37	2026-11-04 21:15:52.153277+00	Sulfato de Cobre	5.00
31	37	2026-11-04 21:39:07.66826+00	Cloro	25.00
32	37	2026-11-04 23:04:14.600344+00	Cloro	50.00
33	37	2026-11-04 23:04:29.435654+00	Sulfato de Aluminio	100.00
35	38	2026-11-07 11:06:16.954923+00	Sulfato de Cobre	50.00
36	38	2026-11-07 11:12:50.848612+00	Sulfato de Cobre	5.00
37	38	2026-11-07 11:13:33.486628+00	Sulfato de Cobre	5.00
38	38	2026-11-07 11:16:21.939326+00	Sulfato de Cobre	5.00
39	38	2026-11-07 11:39:25.838373+00	Sulfato de Cobre	50.00
40	38	2026-11-07 11:40:15.034404+00	Sulfato de Cobre	50.00
41	38	2026-11-07 11:41:19.396937+00	Sulfato de Cobre	100.00
42	38	2026-11-07 11:42:44.917388+00	Sulfato de Cobre	100.00
43	38	2026-11-07 11:46:43.609164+00	Sulfato de Cobre	5.00
44	38	2026-11-07 11:49:59.747068+00	Sulfato de Cobre	50.00
45	38	2026-11-07 11:50:51.44347+00	Sulfato de Cobre	50.00
46	38	2026-11-07 11:52:02.23529+00	Cloro	25.00
47	38	2026-11-07 13:32:31.764233+00	Sulfato de Cobre	5.00
48	38	2026-11-07 13:43:52.445589+00	Sulfato de Cobre	25.00
49	38	2026-11-07 13:44:17.922297+00	Sulfato de Cobre	5.00
50	38	2026-11-07 13:44:54.030132+00	Sulfato de Cobre	25.00
51	38	2026-11-07 13:45:24.391451+00	Sulfato de Cobre	5.00
52	38	2026-11-07 13:45:55.804121+00	Sulfato de Cobre	50.00
53	38	2026-11-07 13:46:42.074937+00	Sulfato de Cobre	5.00
54	38	2026-11-07 13:46:53.544529+00	Sulfato de Cobre	100.00
55	38	2026-11-07 13:47:18.71425+00	Cloro	25.00
56	38	2026-11-07 14:10:40.875588+00	Sulfato de Cobre	5.00
57	38	2026-11-07 14:10:55.767881+00	Sulfato de Cobre	5.00
58	38	2026-11-07 14:11:15.236455+00	Sulfato de Cobre	5.00
59	38	2026-11-07 14:11:56.3757+00	Sulfato de Cobre	5.00
60	38	2026-11-07 14:21:55.033369+00	Sulfato de Cobre	5.00
61	38	2026-11-07 14:32:29.266525+00	Sulfato de Cobre	5.00
62	38	2026-11-07 14:50:24.839398+00	Sulfato de Cobre	5.00
63	38	2026-11-07 15:05:08.10758+00	Sulfato de Cobre	50.00
64	38	2026-11-07 15:05:48.455459+00	Sulfato de Cobre	5.00
65	38	2026-11-07 15:06:14.259287+00	Sulfato de Cobre	5.00
66	38	2026-11-07 15:06:52.354047+00	Cloro	24.00
67	38	2026-11-07 15:07:46.459213+00	Sulfato de Cobre	5.00
68	38	2026-11-07 15:13:14.132711+00	Sulfato de Cobre	13.00
69	38	2026-11-07 15:29:00.878777+00	Sulfato de Aluminio	25.00
70	38	2026-11-07 15:45:24.774023+00	Sulfato de Aluminio	25.00
71	38	2026-11-07 15:45:44.33322+00	Sulfato de Aluminio	25.00
72	38	2026-11-07 15:46:28.264963+00	Sulfato de Aluminio	25.00
73	38	2026-11-07 16:00:50.721522+00	Sulfato de Aluminio	25.00
74	40	2026-11-13 03:26:35.952582+00	Sulfato de Aluminio	25.00
75	41	2026-11-13 04:28:00.589084+00	Cloro	50.00
76	41	2026-11-13 04:28:00.710087+00	Sulfato de Aluminio	100.00
77	41	2026-11-13 04:29:12.528258+00	Cloro	50.00
78	41	2026-11-13 04:29:12.66826+00	Sulfato de Aluminio	100.00
79	59	2026-11-21 05:02:12.302456+00	Sulfato de Cobre	5.00
80	59	2026-11-21 05:11:23.154485+00	Sulfato de Cobre	5.00
81	59	2026-11-21 05:15:01.915053+00	Sulfato de Cobre	5.00
82	59	2026-11-21 05:15:35.117375+00	Sulfato de Cobre	25.00
83	61	2026-11-23 03:39:18.499349+00	Cloro	50.00
85	67	2026-11-27 16:24:36.312986+00	Sulfato de Cobre	5.00
86	67	2026-11-27 16:25:38.433505+00	Sulfato de Cobre	50.00
87	67	2026-11-27 16:27:35.630491+00	Sulfato de Cobre	5.00
88	67	2026-11-27 16:29:42.274012+00	Sulfato de Cobre	50.00
89	67	2026-11-27 16:30:56.805735+00	Sulfato de Cobre	50.00
90	67	2026-11-27 16:33:11.296703+00	Sulfato de Cobre	5.00
91	67	2026-11-27 16:34:09.211888+00	Sulfato de Cobre	25.00
92	67	2026-11-27 16:41:36.832359+00	Sulfato de Cobre	25.00
93	67	2026-11-27 16:42:36.321643+00	Sulfato de Cobre	25.00
94	67	2026-11-27 16:43:34.83241+00	Sulfato de Cobre	5.00
95	67	2026-11-27 16:43:57.995563+00	Sulfato de Cobre	25.00
96	67	2026-11-27 16:46:12.524867+00	Sulfato de Cobre	25.00
\.


--
-- TOC entry 4346 (class 0 OID 17766)
-- Dependencies: 398
-- Data for Name: estado_dosificacion; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.estado_dosificacion (id_estado, nombre, sigla) FROM stdin;
1	Activa	ACT
2	Finalizada	FIN
3	Cancelada	CAN
\.


--
-- TOC entry 4356 (class 0 OID 17814)
-- Dependencies: 408
-- Data for Name: jornada; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.jornada (id_jornada, fecha, observaciones, creado_en) FROM stdin;
1	2026-09-13	\N	2026-09-13 23:51:06.407905+00
2	2026-09-14	\N	2026-09-14 00:05:02.316746+00
3	2026-09-16	\N	2026-09-16 10:59:01.666175+00
4	2026-09-23	\N	2026-09-23 10:47:37.559695+00
5	2026-10-06	\N	2026-10-07 02:10:38+00
6	2026-10-07	\N	2026-10-07 09:56:33+00
7	2026-10-10	\N	2026-10-10 15:48:45.222468+00
8	2026-10-11	\N	2026-10-12 00:42:13.932996+00
9	2026-10-12	\N	2026-10-12 04:00:05.52855+00
10	2026-10-14	\N	2026-10-14 20:49:19.764292+00
11	2026-10-18	\N	2026-10-18 18:34:14.543753+00
12	2026-10-21	\N	2026-10-21 11:06:31.191667+00
13	2026-10-25	\N	2026-10-25 20:34:54.272137+00
14	2026-10-26	\N	2026-10-26 22:55:45.256105+00
15	2026-10-01	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:41:18.492304+00
16	2026-10-02	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:42:02.044561+00
17	2026-10-03	Jornada operativa Fin de semana - Monitoreo IoT continuo	2026-10-27 04:42:08.352001+00
18	2026-10-04	Jornada operativa Fin de semana - Monitoreo IoT continuo	2026-10-27 04:42:14.659204+00
19	2026-10-05	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:42:20.882218+00
20	2026-10-08	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:42:39.887835+00
21	2026-10-09	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:42:46.18401+00
22	2026-10-13	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:43:11.121793+00
23	2026-10-15	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:43:23.442129+00
24	2026-10-16	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:43:29.710064+00
25	2026-10-17	Jornada operativa Fin de semana - Monitoreo IoT continuo	2026-10-27 04:43:35.901321+00
26	2026-10-19	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:43:48.195548+00
27	2026-10-20	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:43:54.436708+00
28	2026-10-22	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:44:06.694869+00
29	2026-10-23	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:44:12.922319+00
30	2026-10-24	Jornada operativa Fin de semana - Monitoreo IoT continuo	2026-10-27 04:44:19.644351+00
31	2026-10-27	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:44:38.181811+00
32	2026-10-28	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:44:44.425042+00
33	2026-10-29	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:44:50.667989+00
34	2026-10-30	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-10-27 04:44:56.93305+00
35	2026-10-31	Jornada operativa Fin de semana - Monitoreo IoT continuo	2026-10-27 04:45:03.303506+00
36	2026-11-03	\N	2026-11-03 22:13:55.696641+00
37	2026-11-04	\N	2026-11-04 08:54:38.410042+00
38	2026-11-07	\N	2026-11-07 10:23:38.462388+00
40	2026-11-12	\N	2026-11-13 03:26:25.293199+00
41	2026-11-13	\N	2026-11-13 04:24:42.290849+00
43	2026-11-14	\N	2026-11-14 12:07:51.233454+00
45	2026-11-19	\N	2026-11-20 01:36:00.868014+00
46	2026-11-01	Jornada operativa Fin de semana - Monitoreo IoT continuo	2026-11-20 01:38:18.155627+00
47	2026-11-02	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-11-20 01:38:24.45406+00
48	2026-11-05	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-11-20 01:38:43.340329+00
49	2026-11-06	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-11-20 01:38:49.734457+00
50	2026-11-08	Jornada operativa Fin de semana - Monitoreo IoT continuo	2026-11-20 01:39:02.278659+00
51	2026-11-09	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-11-20 01:39:08.481059+00
52	2026-11-10	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-11-20 01:39:14.742233+00
53	2026-11-11	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-11-20 01:39:21.08925+00
54	2026-11-15	Jornada operativa Fin de semana - Monitoreo IoT continuo	2026-11-20 01:39:45.873901+00
55	2026-11-16	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-11-20 01:39:52.165927+00
56	2026-11-17	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-11-20 01:39:58.432143+00
57	2026-11-18	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-11-20 01:40:04.775481+00
58	2026-11-20	Jornada operativa Día hábil - Monitoreo IoT continuo	2026-11-20 01:40:17.276647+00
59	2026-11-21	\N	2026-11-21 04:00:11.440982+00
61	2026-11-22	\N	2026-11-23 03:39:17.888358+00
62	2026-11-23	\N	2026-11-23 14:57:04.810665+00
65	2026-11-26	\N	2026-11-26 06:22:07.585304+00
66	2026-11-26	\N	2026-11-26 06:22:07.586184+00
67	2026-11-27	\N	2026-11-27 13:21:37.25683+00
\.


--
-- TOC entry 4374 (class 0 OID 18018)
-- Dependencies: 426
-- Data for Name: log_auditoria; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.log_auditoria (id_log, id_usuario, modulo, accion, entidad, detalle, ip_origen, fecha_hora) FROM stdin;
1	\N	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-09-14T04:04:30.507218+00:00", "id_jornada": 2, "id_usuario": 1, "id_registro": 9, "hora_entrada": "2026-09-14T00:04:29.999644+00:00", "observaciones": null, "total_personas": 5, "total_recaudado": 85.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 2}	\N	2026-09-14 04:04:30.507218+00
2	1	Autenticacion	LOGIN_TEST	usuario	{"test": true}	127.0.0.1	2026-09-14 04:17:18.922657+00
3	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "admin@test.com"}	127.0.0.1	2026-09-14 00:17:42.775382+00
4	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-09-14T04:22:22.456309+00:00", "id_jornada": 2, "id_usuario": 1, "id_registro": 10, "hora_entrada": "2026-09-14T00:22:21.085116+00:00", "observaciones": "aja", "total_personas": 2, "total_recaudado": 40.00, "cantidad_tarifa_15": 0, "cantidad_tarifa_20": 2}	\N	2026-09-14 04:22:22.456309+00
5	11	usuario	UPDATE	usuario	{"nuevo": {"activo": false, "correo": "orosquitogutierrez@gmail.com", "nombre": "Anastacia", "password": "$2b$12$MzimVKa56eorrlVzaeDaAe92TWQgUeZScQSEdv8U6pk/eCNrDvh9y", "sigla_rol": "OPE", "id_usuario": 11, "fecha_registro": "2026-09-09T10:47:03.107411+00:00", "codigo_2fa_hash": null, "nombre_completo": null, "primer_apellido": "Bejarano", "segundo_apellido": "Saavedra", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": true}, "anterior": {"activo": true, "correo": "orosquitogutierrez@gmail.com", "nombre": "Anastacia", "password": "$2b$12$MzimVKa56eorrlVzaeDaAe92TWQgUeZScQSEdv8U6pk/eCNrDvh9y", "sigla_rol": "OPE", "id_usuario": 11, "fecha_registro": "2026-09-09T10:47:03.107411+00:00", "codigo_2fa_hash": null, "nombre_completo": null, "primer_apellido": "Bejarano", "segundo_apellido": "Saavedra", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": true}}	\N	2026-09-14 04:23:04.590061+00
6	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-09-14 00:37:23.962995+00
7	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-09-16 06:26:27.061015+00
8	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-09-16 06:54:35.83309+00
9	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-09-16 07:06:53.517667+00
10	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-09-16 07:06:53.584684+00
11	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-09-16 07:08:45.77555+00
12	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-09-16 07:08:45.77555+00
13	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-09-16 07:21:49.662717+00
14	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-09-16 17:04:16.882925+00
15	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-09-23 17:18:42.536975+00
16	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-09-23 17:28:33.002078+00
17	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-09-23 17:28:43.239737+00
18	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-09-23 17:28:52.599055+00
19	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-09-23T21:29:51.780765+00:00", "id_jornada": 4, "id_usuario": 1, "id_registro": 11, "hora_entrada": "2026-09-23T17:29:53.139637+00:00", "observaciones": null, "total_personas": 4, "total_recaudado": 70.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 2}	\N	2026-09-23 21:29:51.780765+00
20	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-09-23T21:38:52.330992+00:00", "id_jornada": 4, "id_usuario": 1, "id_registro": 12, "hora_entrada": "2026-09-23T17:38:53.700543+00:00", "observaciones": null, "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-09-23 21:38:52.330992+00
21	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-03 10:22:48.145817+00
22	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-06 21:58:54.167524+00
23	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-06 21:58:58.147618+00
24	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-06 22:05:01.509795+00
25	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-06 22:33:54.525044+00
26	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-06 23:35:15.05309+00
27	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-06 23:35:18.407075+00
28	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-06 23:42:17.793744+00
29	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-07 05:53:45.440694+00
30	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-07 05:58:57.038628+00
31	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-07T09:59:56.232517+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 13, "hora_entrada": "2026-10-07T05:59:56.497988+00:00", "observaciones": null, "total_personas": 2, "total_recaudado": 30.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 0}	\N	2026-10-07 09:59:56.232517+00
32	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-07 06:10:01.884532+00
33	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-07 06:16:33.615193+00
34	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-07 06:34:18.282727+00
35	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-07 06:50:10.525154+00
36	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-07 06:58:01.542829+00
37	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-07 16:53:19.140934+00
38	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-10 11:47:20.24828+00
39	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-10 11:47:22.254161+00
40	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com"}	127.0.0.1	2026-10-10 11:53:52.873321+00
41	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-10 11:53:53.967091+00
42	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-10 11:53:56.075963+00
43	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-10 11:53:56.235737+00
44	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-10 11:53:56.390377+00
45	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-10 12:00:17.637384+00
46	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-10 12:16:06.12192+00
47	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-10 12:16:08.060422+00
48	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 20:41:37.922905+00
49	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 20:41:40.06066+00
50	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 20:55:33.812129+00
51	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 20:58:47.570001+00
52	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 20:59:01.685275+00
53	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 21:00:42.192366+00
54	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 21:00:43.100686+00
55	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 21:00:41.958889+00
56	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com"}	127.0.0.1	2026-10-11 21:05:38.985474+00
57	1	Autenticacion	TEST	usuario	\N	127.0.0.1	2026-10-11 21:06:04.063138+00
58	14	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "oroscoshakira43@gmail.com", "sigla_rol": "OPE"}	127.0.0.1	2026-10-11 21:08:41.831744+00
59	14	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "oroscoshakira43@gmail.com", "sigla_rol": "OPE"}	127.0.0.1	2026-10-11 21:09:43.811875+00
60	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 21:13:02.359886+00
61	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 21:30:15.367175+00
62	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 21:30:21.176763+00
63	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 23:39:59.555562+00
64	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 23:40:03.44425+00
65	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 23:53:01.660496+00
66	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-11 23:53:01.745407+00
67	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T04:00:06.310555+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 14, "hora_entrada": "2026-10-12T00:00:06.854998+00:00", "observaciones": null, "total_personas": 1, "total_recaudado": 15.00, "cantidad_tarifa_15": 1, "cantidad_tarifa_20": 0}	\N	2026-10-12 04:00:06.310555+00
68	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-12 15:30:49.675638+00
69	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-12 15:30:51.188224+00
70	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-12 17:07:02.582123+00
71	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:10:13.572942+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 15, "hora_entrada": "2026-10-12T17:10:14.568396+00:00", "observaciones": null, "total_personas": 198, "total_recaudado": 3465.00, "cantidad_tarifa_15": 99, "cantidad_tarifa_20": 99}	\N	2026-10-12 21:10:13.572942+00
72	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T04:00:06.310555+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 14, "hora_entrada": "2026-10-12T00:00:06.854998+00:00", "observaciones": null, "total_personas": 1, "total_recaudado": 15.00, "cantidad_tarifa_15": 1, "cantidad_tarifa_20": 0}	\N	2026-10-12 21:10:37.546813+00
73	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:10:13.572942+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 15, "hora_entrada": "2026-10-12T17:10:14.568396+00:00", "observaciones": null, "total_personas": 198, "total_recaudado": 3465.00, "cantidad_tarifa_15": 99, "cantidad_tarifa_20": 99}	\N	2026-10-12 21:10:37.546813+00
74	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 16, "hora_entrada": "2026-10-12T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-12 21:12:24.293334+00
75	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 17, "hora_entrada": "2026-10-12T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-12 21:12:24.293334+00
76	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 18, "hora_entrada": "2026-10-12T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-12 21:12:24.293334+00
203	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-09-19", "registros": 38, "tipo_rango": "mes"}	\N	2026-10-18 17:37:27.986968+00
77	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 19, "hora_entrada": "2026-10-12T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-12 21:12:24.293334+00
78	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 20, "hora_entrada": "2026-10-12T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-12 21:12:24.293334+00
79	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 21, "hora_entrada": "2026-10-12T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-12 21:12:24.293334+00
80	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 22, "hora_entrada": "2026-10-12T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-12 21:12:24.293334+00
81	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 23, "hora_entrada": "2026-10-12T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-12 21:12:24.293334+00
82	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 24, "hora_entrada": "2026-10-12T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-12 21:12:24.293334+00
83	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 16, "hora_entrada": "2026-10-12T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-12 21:13:50.40089+00
84	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 17, "hora_entrada": "2026-10-12T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-12 21:13:50.40089+00
85	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 18, "hora_entrada": "2026-10-12T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-12 21:13:50.40089+00
86	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 19, "hora_entrada": "2026-10-12T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-12 21:13:50.40089+00
87	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 20, "hora_entrada": "2026-10-12T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-12 21:13:50.40089+00
88	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 21, "hora_entrada": "2026-10-12T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-12 21:13:50.40089+00
89	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 22, "hora_entrada": "2026-10-12T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-12 21:13:50.40089+00
90	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 23, "hora_entrada": "2026-10-12T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-12 21:13:50.40089+00
91	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:12:24.293334+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 24, "hora_entrada": "2026-10-12T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-12 21:13:50.40089+00
92	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 25, "hora_entrada": "2026-10-12T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-12 21:13:52.870302+00
93	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 26, "hora_entrada": "2026-10-12T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-12 21:13:52.870302+00
94	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 27, "hora_entrada": "2026-10-12T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-12 21:13:52.870302+00
204	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "personalizado"}	\N	2026-10-18 17:37:30.753155+00
95	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 28, "hora_entrada": "2026-10-12T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-12 21:13:52.870302+00
96	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 29, "hora_entrada": "2026-10-12T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-12 21:13:52.870302+00
97	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 30, "hora_entrada": "2026-10-12T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-12 21:13:52.870302+00
98	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 31, "hora_entrada": "2026-10-12T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-12 21:13:52.870302+00
99	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 32, "hora_entrada": "2026-10-12T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-12 21:13:52.870302+00
100	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 33, "hora_entrada": "2026-10-12T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-12 21:13:52.870302+00
101	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 2100.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 1100.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-12 21:15:56.187096+00
102	1	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1000.00, "fecha_hora": "2026-10-12T17:15:57.322035+00:00", "id_usuario": 1, "sigla_origen": "COM", "id_movimiento": 3, "observaciones": "Distribuidora Azul", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 2100.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-10-12 21:15:56.187096+00
103	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-14 16:43:36.390359+00
104	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-14 16:43:37.528727+00
105	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:49:20.349956+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 34, "hora_entrada": "2026-10-14T16:49:21.242783+00:00", "observaciones": null, "total_personas": 3, "total_recaudado": 45.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 0}	\N	2026-10-14 20:49:20.349956+00
106	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:49:20.349956+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 34, "hora_entrada": "2026-10-14T16:49:21.242783+00:00", "observaciones": null, "total_personas": 3, "total_recaudado": 45.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 0}	\N	2026-10-14 20:49:23.511519+00
107	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 35, "hora_entrada": "2026-10-14T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-14 20:49:26.988652+00
108	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 36, "hora_entrada": "2026-10-14T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-14 20:49:26.988652+00
109	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 37, "hora_entrada": "2026-10-14T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-14 20:49:26.988652+00
110	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 38, "hora_entrada": "2026-10-14T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-14 20:49:26.988652+00
111	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 39, "hora_entrada": "2026-10-14T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-14 20:49:26.988652+00
112	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 40, "hora_entrada": "2026-10-14T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-14 20:49:26.988652+00
113	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 41, "hora_entrada": "2026-10-14T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-14 20:49:26.988652+00
114	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 42, "hora_entrada": "2026-10-14T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-14 20:49:26.988652+00
115	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 43, "hora_entrada": "2026-10-14T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-14 20:49:26.988652+00
116	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 35, "hora_entrada": "2026-10-14T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-14 20:57:32.857058+00
117	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 36, "hora_entrada": "2026-10-14T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-14 20:57:32.857058+00
118	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 37, "hora_entrada": "2026-10-14T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-14 20:57:32.857058+00
119	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 38, "hora_entrada": "2026-10-14T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-14 20:57:32.857058+00
120	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 39, "hora_entrada": "2026-10-14T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-14 20:57:32.857058+00
121	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 40, "hora_entrada": "2026-10-14T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-14 20:57:32.857058+00
122	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 41, "hora_entrada": "2026-10-14T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-14 20:57:32.857058+00
123	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 42, "hora_entrada": "2026-10-14T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-14 20:57:32.857058+00
124	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:49:26.988652+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 43, "hora_entrada": "2026-10-14T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-14 20:57:32.857058+00
125	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 44, "hora_entrada": "2026-10-14T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-14 20:57:35.280532+00
126	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 45, "hora_entrada": "2026-10-14T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-14 20:57:35.280532+00
127	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 46, "hora_entrada": "2026-10-14T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-14 20:57:35.280532+00
128	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 47, "hora_entrada": "2026-10-14T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-14 20:57:35.280532+00
129	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 48, "hora_entrada": "2026-10-14T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-14 20:57:35.280532+00
130	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 49, "hora_entrada": "2026-10-14T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-14 20:57:35.280532+00
131	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 50, "hora_entrada": "2026-10-14T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-14 20:57:35.280532+00
132	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 51, "hora_entrada": "2026-10-14T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-14 20:57:35.280532+00
205	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-09-19", "registros": 38, "tipo_rango": "mes"}	\N	2026-10-18 17:37:39.697515+00
133	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 52, "hora_entrada": "2026-10-14T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-14 20:57:35.280532+00
134	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-14T21:06:57.46996+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 53, "hora_entrada": "2026-10-14T17:06:58.697379+00:00", "observaciones": null, "total_personas": 1, "total_recaudado": 15.00, "cantidad_tarifa_15": 1, "cantidad_tarifa_20": 0}	\N	2026-10-14 21:06:57.46996+00
135	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3100.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 2100.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-14 21:08:21.317379+00
136	1	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1000.00, "fecha_hora": "2026-10-14T17:08:22.720231+00:00", "id_usuario": 1, "sigla_origen": "COM", "id_movimiento": 4, "observaciones": "Ingreso por compra de insumos", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3100.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-10-14 21:08:21.317379+00
137	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-14 17:27:28.277385+00
138	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 1030.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 30.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-10-14 21:30:57.249034+00
139	1	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1000.00, "fecha_hora": "2026-10-14T17:30:59.052334+00:00", "id_usuario": 1, "sigla_origen": "COM", "id_movimiento": 5, "observaciones": "Ingreso por compra de insumos", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 1030.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-10-14 21:30:57.249034+00
140	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-17 10:47:50.839602+00
141	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-17 10:47:52.32047+00
142	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-17 10:54:07.965245+00
143	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-17 10:54:09.836325+00
144	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$DY.xTwpRMxeQcC1/2x6HGeWh.MzoZcd4D2Kv2Ca2dafRirpmKyerC", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": true}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$O50ROD1V/MMzYzDnBw7Iru3HER09KZtkEe8enhpvKhF/Qp/9rD/D6", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}}	\N	2026-10-17 15:50:02.531581+00
145	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-17 11:52:39.833834+00
146	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$DY.xTwpRMxeQcC1/2x6HGeWh.MzoZcd4D2Kv2Ca2dafRirpmKyerC", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": true}}	\N	2026-10-17 15:52:54.630386+00
147	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-17 12:01:35.492188+00
148	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-17 12:01:37.45678+00
149	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-17 12:25:58.028079+00
150	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-17 12:25:58.703733+00
151	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}}	\N	2026-10-17 16:29:39.011553+00
152	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-17 12:29:55.914845+00
206	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-18 17:43:07.273032+00
207	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:44:26.840504+00
208	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:44:30.052954+00
209	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:44:33.361327+00
153	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$LeoBNLkd1hgDpDlyKPOFO.dlh91ElbnviB0mVyn8Ec/CxrwWtKv1q", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-10-17T16:39:56.30375+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-10-17 16:29:53.848291+00
154	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-17 22:02:34.114137+00
155	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$8lVaHpM5Hw81faL133fX3.q7l.mFmGVXn0PKxRdw6nCxl1nb941GK", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-10-18T02:12:34.772651+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$LeoBNLkd1hgDpDlyKPOFO.dlh91ElbnviB0mVyn8Ec/CxrwWtKv1q", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-10-17T16:39:56.30375+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-10-18 02:02:31.529502+00
156	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$8lVaHpM5Hw81faL133fX3.q7l.mFmGVXn0PKxRdw6nCxl1nb941GK", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-10-18T02:12:34.772651+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-10-18 02:03:07.580805+00
157	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-17 23:16:45.338079+00
158	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$9SsMG5BrQbfyBaEJPHb0eO8I1j8j6Q90VCmeGed.M8XHK7XRomOpi", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-10-18T03:26:45.761817+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-10-18 03:16:42.10555+00
159	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$9SsMG5BrQbfyBaEJPHb0eO8I1j8j6Q90VCmeGed.M8XHK7XRomOpi", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-10-18T03:26:45.761817+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-10-18 03:17:19.622749+00
160	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-17 23:45:03.893542+00
161	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$ISQeGSmP1z8SlhfWB0Rw4OLCR/kI9XAiUb9sL61pQCLFPqqc4ruM.", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-10-18T03:55:04.362245+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-10-18 03:45:00.932725+00
162	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$ISQeGSmP1z8SlhfWB0Rw4OLCR/kI9XAiUb9sL61pQCLFPqqc4ruM.", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-10-18T03:55:04.362245+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-10-18 03:45:28.556218+00
163	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-10-18 03:48:22.636892+00
164	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-18 12:52:49.6619+00
165	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-18", "registros": 1, "tipo_rango": "hoy"}	\N	2026-10-18 14:39:28.588671+00
166	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-18", "registros": 1, "tipo_rango": "hoy"}	\N	2026-10-18 14:39:41.001727+00
167	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261018_20261018.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-10-18 14:39:43.251007+00
168	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-18", "registros": 2, "tipo_rango": "hoy"}	\N	2026-10-18 14:40:40.660527+00
169	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-18", "registros": 2, "tipo_rango": "hoy"}	\N	2026-10-18 14:40:51.404755+00
170	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261018_20261018.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-10-18 14:40:53.557707+00
171	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com"}	127.0.0.1	2026-10-18 14:46:00.233602+00
172	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com"}	127.0.0.1	2026-10-18 14:46:02.639083+00
173	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-18 14:46:10.996892+00
174	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-18", "registros": 2, "tipo_rango": "hoy"}	\N	2026-10-18 14:48:00.845968+00
175	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-18", "registros": 2, "tipo_rango": "hoy"}	\N	2026-10-18 14:48:09.562784+00
176	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261018_20261018.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-10-18 14:48:11.222756+00
177	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-18 14:55:05.44063+00
178	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-18 14:55:07.933299+00
179	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-18", "registros": 2, "tipo_rango": "hoy"}	\N	2026-10-18 15:13:53.557899+00
180	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-18", "registros": 2, "tipo_rango": "hoy"}	\N	2026-10-18 15:14:05.34583+00
181	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261018_20261018.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-10-18 15:14:07.978694+00
182	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-18 15:17:40.565477+00
183	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 15:19:49.875817+00
184	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-09-19", "registros": 38, "tipo_rango": "mes"}	\N	2026-10-18 15:19:50.012232+00
185	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-09-19", "registros": 38, "tipo_rango": "mes"}	\N	2026-10-18 15:20:49.052196+00
186	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-09-19", "registros": 38, "tipo_rango": "mes"}	\N	2026-10-18 15:23:32.66179+00
187	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20260919_20261018.pdf", "usuario": "Shakira", "tipo_reporte": "calidad_agua"}	\N	2026-10-18 15:23:35.886098+00
188	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 15:28:37.485226+00
189	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 15:28:42.779455+00
190	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 15:28:47.220621+00
191	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-18 17:21:47.228313+00
192	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:22:04.289425+00
193	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:22:08.335399+00
194	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:22:11.893108+00
195	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:22:15.33126+00
196	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-18 17:36:02.66271+00
197	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:37:04.082876+00
198	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:37:07.280279+00
199	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:37:11.029473+00
200	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-18", "registros": 2, "tipo_rango": "hoy"}	\N	2026-10-18 17:37:18.735739+00
201	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-09-19", "registros": 38, "tipo_rango": "mes"}	\N	2026-10-18 17:37:22.533852+00
202	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:37:25.402576+00
210	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-09-19", "registros": 38, "tipo_rango": "mes"}	\N	2026-10-18 17:46:01.421169+00
211	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-18 17:59:14.285563+00
212	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-18 17:59:17.096104+00
213	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:59:27.464849+00
214	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:59:42.257342+00
215	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 17:59:52.291644+00
216	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 18:00:33.678941+00
217	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 18:00:37.046533+00
218	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 18:00:40.518952+00
219	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-09-19", "registros": 38, "tipo_rango": "mes"}	\N	2026-10-18 18:01:23.710765+00
220	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-09-19", "registros": 38, "tipo_rango": "mes"}	\N	2026-10-18 18:02:25.347308+00
221	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_completo_20260919_20261018.pdf", "usuario": "Shakira", "tipo_reporte": "completo"}	\N	2026-10-18 18:02:30.224279+00
222	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-18 18:57:08.385448+00
223	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 18:57:30.480587+00
224	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 18:57:33.752004+00
225	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "personalizado"}	\N	2026-10-18 18:57:35.769023+00
226	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-10-12", "registros": 21, "tipo_rango": "semana"}	\N	2026-10-18 18:57:37.044727+00
227	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-18", "inicio": "2026-09-19", "registros": 38, "tipo_rango": "mes"}	\N	2026-10-18 18:57:38.901612+00
228	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-20 23:16:08.240296+00
229	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-21 04:09:56.210353+00
230	\N	quimico	INSERT	quimico	{"sigla": "SAL", "activo": true, "nombre": "sal", "creado_en": "2026-10-21T08:11:10.240812+00:00", "id_quimico": 4, "stock_actual": 1000.00, "stock_minimo": 100.00, "unidad_medida": "g"}	\N	2026-10-21 08:11:10.240812+00
231	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-21 06:58:13.656276+00
232	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-10-21", "registros": 1, "tipo_rango": "hoy"}	\N	2026-10-21 07:07:07.854005+00
233	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-10-21", "registros": 1, "tipo_rango": "hoy"}	\N	2026-10-21 07:07:16.346399+00
234	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261021_20261021.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-10-21 07:07:18.196136+00
235	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3105.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3100.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 11:13:40.849336+00
236	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-10-21T07:13:42.458107+00:00", "id_usuario": null, "sigla_origen": "COM", "id_movimiento": 6, "observaciones": "Test unitario de compra", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3105.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-10-21 11:13:40.849336+00
237	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3103.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3105.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 11:13:43.531458+00
238	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 2.00, "fecha_hora": "2026-10-21T07:13:44.970103+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 7, "observaciones": "Test unitario de dosificación", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3103.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-21 11:13:43.531458+00
239	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3102.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3103.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 11:13:46.153316+00
240	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-10-21T07:13:47.966423+00:00", "id_usuario": null, "sigla_origen": "MER", "id_movimiento": 8, "observaciones": "Test unitario de merma", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3102.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-21 11:13:46.153316+00
241	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3107.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3102.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 11:14:28.650758+00
300	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-10-21", "registros": 11, "tipo_rango": "hoy"}	\N	2026-10-21 18:20:22.66045+00
1244	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 19:07:26.582577+00
242	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-10-21T07:14:30.224073+00:00", "id_usuario": null, "sigla_origen": "COM", "id_movimiento": 9, "observaciones": "Test unitario de compra", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3107.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-10-21 11:14:28.650758+00
243	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3105.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3107.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 11:14:31.521928+00
244	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 2.00, "fecha_hora": "2026-10-21T07:14:33.144446+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 10, "observaciones": "Test unitario de dosificación", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3105.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-21 11:14:31.521928+00
245	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3104.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3105.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 11:14:34.494086+00
246	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-10-21T07:14:36.06624+00:00", "id_usuario": null, "sigla_origen": "MER", "id_movimiento": 11, "observaciones": "Test unitario de merma", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3104.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-21 11:14:34.494086+00
247	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-21 07:15:23.831748+00
248	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3103.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3104.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 11:20:43.247769+00
249	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-10-21T07:20:44.908696+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 12, "observaciones": "Prueba dosificacion", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3103.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-21 11:20:43.247769+00
250	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3102.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3103.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 11:20:59.841403+00
251	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-10-21T07:21:01.292242+00:00", "id_usuario": null, "sigla_origen": "MER", "id_movimiento": 13, "observaciones": "Prueba merma", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3102.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-21 11:20:59.841403+00
252	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3107.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3102.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 11:21:28.801155+00
253	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-10-21T07:21:30.479331+00:00", "id_usuario": null, "sigla_origen": "COM", "id_movimiento": 14, "observaciones": "Test unitario de compra", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3107.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-10-21 11:21:28.801155+00
254	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3105.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3107.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 11:21:31.364218+00
255	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 2.00, "fecha_hora": "2026-10-21T07:21:32.753958+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 15, "observaciones": "Test unitario de dosificación", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3105.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-21 11:21:31.364218+00
256	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3104.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3105.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 11:21:33.412696+00
257	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-10-21T07:21:34.823259+00:00", "id_usuario": null, "sigla_origen": "MER", "id_movimiento": 16, "observaciones": "Test unitario de merma", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3104.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-21 11:21:33.412696+00
258	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-21 07:22:27.992376+00
259	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 950.00, "stock_minimo": 10.00, "unidad_medida": "g"}, "anterior": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1050.00, "stock_minimo": 10.00, "unidad_medida": "g"}}	\N	2026-10-21 11:24:57.595161+00
301	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261021_20261021.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-10-21 18:20:24.258911+00
1265	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-07 07:39:00.417008+00
260	1	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 100.00, "fecha_hora": "2026-10-21T07:24:59.138664+00:00", "id_usuario": 1, "sigla_origen": "DOS", "id_movimiento": 17, "observaciones": "dosificacion preventiva", "sigla_quimico": "ALU", "id_dosificacion": null, "stock_resultante": 950.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-21 11:24:57.595161+00
261	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-21 17:44:02.795608+00
262	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 54, "hora_entrada": "2026-10-21T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-21 21:49:20.150197+00
263	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 55, "hora_entrada": "2026-10-21T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-21 21:49:20.150197+00
264	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 56, "hora_entrada": "2026-10-21T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-21 21:49:20.150197+00
265	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 57, "hora_entrada": "2026-10-21T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-21 21:49:20.150197+00
266	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 58, "hora_entrada": "2026-10-21T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-21 21:49:20.150197+00
267	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 59, "hora_entrada": "2026-10-21T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-21 21:49:20.150197+00
268	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 60, "hora_entrada": "2026-10-21T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-21 21:49:20.150197+00
269	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 61, "hora_entrada": "2026-10-21T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-21 21:49:20.150197+00
270	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 62, "hora_entrada": "2026-10-21T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-21 21:49:20.150197+00
271	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 54, "hora_entrada": "2026-10-21T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-21 21:52:03.06587+00
272	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 55, "hora_entrada": "2026-10-21T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-21 21:52:03.06587+00
273	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 56, "hora_entrada": "2026-10-21T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-21 21:52:03.06587+00
274	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 57, "hora_entrada": "2026-10-21T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-21 21:52:03.06587+00
275	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 58, "hora_entrada": "2026-10-21T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-21 21:52:03.06587+00
276	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 59, "hora_entrada": "2026-10-21T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-21 21:52:03.06587+00
277	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 60, "hora_entrada": "2026-10-21T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-21 21:52:03.06587+00
278	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 61, "hora_entrada": "2026-10-21T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-21 21:52:03.06587+00
302	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-21 18:28:47.382072+00
279	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:49:20.150197+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 62, "hora_entrada": "2026-10-21T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-21 21:52:03.06587+00
280	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 63, "hora_entrada": "2026-10-21T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-21 21:52:05.737469+00
281	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 64, "hora_entrada": "2026-10-21T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-21 21:52:05.737469+00
282	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 65, "hora_entrada": "2026-10-21T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-21 21:52:05.737469+00
283	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 66, "hora_entrada": "2026-10-21T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-21 21:52:05.737469+00
284	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 67, "hora_entrada": "2026-10-21T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-21 21:52:05.737469+00
285	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 68, "hora_entrada": "2026-10-21T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-21 21:52:05.737469+00
286	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 69, "hora_entrada": "2026-10-21T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-21 21:52:05.737469+00
287	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 70, "hora_entrada": "2026-10-21T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-21 21:52:05.737469+00
288	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 71, "hora_entrada": "2026-10-21T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-21 21:52:05.737469+00
289	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-21 18:08:19.045642+00
290	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-10-15", "registros": 12, "tipo_rango": "semana"}	\N	2026-10-21 18:08:36.405758+00
291	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-10-15", "registros": 12, "tipo_rango": "semana"}	\N	2026-10-21 18:08:39.81383+00
292	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-10-15", "registros": 12, "tipo_rango": "semana"}	\N	2026-10-21 18:08:43.653957+00
293	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3109.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3104.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 22:20:05.334752+00
294	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-10-21T18:20:06.782068+00:00", "id_usuario": null, "sigla_origen": "COM", "id_movimiento": 18, "observaciones": "Test unitario de compra", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3109.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-10-21 22:20:05.334752+00
295	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3107.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3109.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 22:20:07.313994+00
296	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 2.00, "fecha_hora": "2026-10-21T18:20:08.814827+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 19, "observaciones": "Test unitario de dosificación", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3107.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-21 22:20:07.313994+00
297	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3106.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3107.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 22:20:09.576031+00
298	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-10-21T18:20:11.001449+00:00", "id_usuario": null, "sigla_origen": "MER", "id_movimiento": 20, "observaciones": "Test unitario de merma", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3106.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-21 22:20:09.576031+00
299	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-10-21", "registros": 11, "tipo_rango": "hoy"}	\N	2026-10-21 18:20:15.995552+00
303	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3111.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3106.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 22:29:07.922757+00
304	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-10-21T18:29:09.407277+00:00", "id_usuario": null, "sigla_origen": "COM", "id_movimiento": 21, "observaciones": "Test unitario de compra", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3111.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-10-21 22:29:07.922757+00
305	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3109.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3111.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 22:29:10.008217+00
306	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 2.00, "fecha_hora": "2026-10-21T18:29:11.448545+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 22, "observaciones": "Test unitario de dosificación", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3109.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-21 22:29:10.008217+00
307	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3108.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3109.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-21 22:29:12.069657+00
308	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-10-21T18:29:13.588313+00:00", "id_usuario": null, "sigla_origen": "MER", "id_movimiento": 23, "observaciones": "Test unitario de merma", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3108.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-21 22:29:12.069657+00
309	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-10-15", "registros": 13, "tipo_rango": "semana"}	\N	2026-10-21 18:33:05.839731+00
310	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-10-15", "registros": 13, "tipo_rango": "semana"}	\N	2026-10-21 18:33:09.334685+00
311	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-10-15", "registros": 13, "tipo_rango": "semana"}	\N	2026-10-21 18:33:12.97945+00
312	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-09-22", "registros": 49, "tipo_rango": "mes"}	\N	2026-10-21 18:34:32.84275+00
313	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-21 18:43:49.550602+00
314	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1950.00, "stock_minimo": 10.00, "unidad_medida": "g"}, "anterior": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 950.00, "stock_minimo": 10.00, "unidad_medida": "g"}}	\N	2026-10-21 22:47:12.785446+00
315	1	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1000.00, "fecha_hora": "2026-10-21T18:47:14.279152+00:00", "id_usuario": 1, "sigla_origen": "COM", "id_movimiento": 24, "observaciones": "Distribuidora Azul", "sigla_quimico": "ALU", "id_dosificacion": null, "stock_resultante": 1950.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-10-21 22:47:12.785446+00
316	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-21 18:48:54.802214+00
317	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-10-15", "registros": 13, "tipo_rango": "semana"}	\N	2026-10-21 18:54:08.070079+00
318	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-10-15", "registros": 13, "tipo_rango": "semana"}	\N	2026-10-21 18:54:12.466019+00
319	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-21", "inicio": "2026-10-15", "registros": 13, "tipo_rango": "semana"}	\N	2026-10-21 18:54:16.469481+00
320	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-25 15:26:09.647428+00
321	14	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "oroscoshakira43@gmail.com", "nombre": "Ayana", "password": "$2b$12$orlJmEXc72oqr4Ztj/kwYeUccOqJU48C3u7iCCtgp6QwSNaI/EsZG", "sigla_rol": "CAJ", "id_usuario": 14, "fecha_registro": "2026-09-12T16:54:10.804494+00:00", "codigo_2fa_hash": null, "nombre_completo": null, "primer_apellido": "Gutierrez", "segundo_apellido": "Saavedra", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "oroscoshakira43@gmail.com", "nombre": "Ayana", "password": "$2b$12$orlJmEXc72oqr4Ztj/kwYeUccOqJU48C3u7iCCtgp6QwSNaI/EsZG", "sigla_rol": "OPE", "id_usuario": 14, "fecha_registro": "2026-09-12T16:54:10.804494+00:00", "codigo_2fa_hash": null, "nombre_completo": null, "primer_apellido": "Gutierrez", "segundo_apellido": "Saavedra", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}}	\N	2026-10-25 19:27:15.898742+00
322	15	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "oroskitogutierrez@gmail.com", "nombre": "Edgar", "password": "$2b$12$.dn03X0mEIkWmlEmubCIjeSNIoKR/s08F5brSKeEWmt97blnMZvpq", "sigla_rol": "OPE", "id_usuario": 15, "fecha_registro": "2026-09-14T03:16:13.181136+00:00", "codigo_2fa_hash": null, "nombre_completo": null, "primer_apellido": "Orosco", "segundo_apellido": "Linares", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "oroskitogutierrez@gmail.com", "nombre": "Edgar", "password": "$2b$12$.dn03X0mEIkWmlEmubCIjeSNIoKR/s08F5brSKeEWmt97blnMZvpq", "sigla_rol": "CAJ", "id_usuario": 15, "fecha_registro": "2026-09-14T03:16:13.181136+00:00", "codigo_2fa_hash": null, "nombre_completo": null, "primer_apellido": "Orosco", "segundo_apellido": "Linares", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}}	\N	2026-10-25 19:27:25.105164+00
345	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-10-26T18:56:29.427722+00:00", "id_usuario": null, "sigla_origen": "COM", "id_movimiento": 25, "observaciones": "Test unitario de compra", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3113.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-10-26 22:56:29.708812+00
1245	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 119, "tipo_rango": "semana"}	\N	2026-11-04 19:12:36.388158+00
323	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$8T1E8/8p0J1p7O1o6YZAPOCehXG7okfzI9RD49ErUxTuHK0PPxmvy", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": true}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$YuLigd1AEUI1XWQIDyrFyuaP2qBKamKTJAZ7RL42zbra/qADsfSnq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}}	\N	2026-10-25 20:06:34.23532+00
324	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-25 16:07:10.92771+00
325	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com"}	127.0.0.1	2026-10-25 16:31:19.088564+00
326	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com"}	127.0.0.1	2026-10-25 16:31:33.08609+00
327	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-25 16:31:38.467336+00
328	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-25 16:31:44.079681+00
329	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$T8P0RkbPZnhz9918iCg0UObW5QOnQ8iOWq0fFNbf0FbJUcteKL7eK", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$8T1E8/8p0J1p7O1o6YZAPOCehXG7okfzI9RD49ErUxTuHK0PPxmvy", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": true}}	\N	2026-10-25 20:31:53.878789+00
330	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 72, "hora_entrada": "2026-10-25T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-25 20:34:58.744014+00
331	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 73, "hora_entrada": "2026-10-25T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-25 20:34:58.744014+00
332	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 74, "hora_entrada": "2026-10-25T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-25 20:34:58.744014+00
333	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 75, "hora_entrada": "2026-10-25T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-25 20:34:58.744014+00
334	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 76, "hora_entrada": "2026-10-25T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-25 20:34:58.744014+00
335	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 77, "hora_entrada": "2026-10-25T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-25 20:34:58.744014+00
336	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 78, "hora_entrada": "2026-10-25T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-25 20:34:58.744014+00
337	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 79, "hora_entrada": "2026-10-25T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-25 20:34:58.744014+00
338	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 80, "hora_entrada": "2026-10-25T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-25 20:34:58.744014+00
339	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-25 17:04:04.737754+00
340	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-25 18:23:47.492304+00
341	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-25 20:11:42.324784+00
342	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-25 20:29:58.473493+00
343	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-26 02:27:10.602486+00
344	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3113.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3108.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-26 22:56:29.708812+00
346	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3111.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3113.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-26 22:56:31.7638+00
347	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 2.00, "fecha_hora": "2026-10-26T18:56:31.473998+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 26, "observaciones": "Test unitario de dosificación", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3111.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-26 22:56:31.7638+00
348	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3110.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3111.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-26 22:56:33.831446+00
349	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-10-26T18:56:33.540704+00:00", "id_usuario": null, "sigla_origen": "MER", "id_movimiento": 27, "observaciones": "Test unitario de merma", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3110.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-26 22:56:33.831446+00
350	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-26", "inicio": "2026-10-26", "registros": 1, "tipo_rango": "hoy"}	\N	2026-10-26 18:56:39.76612+00
351	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-26", "inicio": "2026-10-26", "registros": 1, "tipo_rango": "hoy"}	\N	2026-10-26 18:56:46.118198+00
352	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261026_20261026.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-10-26 18:56:47.743533+00
353	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 81, "hora_entrada": "2026-10-26T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-26 23:41:35.088831+00
354	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 82, "hora_entrada": "2026-10-26T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-26 23:41:35.088831+00
355	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 83, "hora_entrada": "2026-10-26T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-26 23:41:35.088831+00
356	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 84, "hora_entrada": "2026-10-26T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-26 23:41:35.088831+00
357	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 85, "hora_entrada": "2026-10-26T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-26 23:41:35.088831+00
358	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 86, "hora_entrada": "2026-10-26T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-26 23:41:35.088831+00
359	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 87, "hora_entrada": "2026-10-26T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-26 23:41:35.088831+00
360	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 88, "hora_entrada": "2026-10-26T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-26 23:41:35.088831+00
361	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 89, "hora_entrada": "2026-10-26T16:05:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-26 23:41:35.088831+00
362	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 90, "hora_entrada": "2026-10-26T17:15:00+00:00", "observaciones": "Turno noche / vespertino", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-26 23:41:35.088831+00
363	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 91, "hora_entrada": "2026-10-26T18:05:00+00:00", "observaciones": "Último ingreso antes del cierre", "total_personas": 3, "total_recaudado": 55.00, "cantidad_tarifa_15": 1, "cantidad_tarifa_20": 2}	\N	2026-10-26 23:41:35.088831+00
364	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3115.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3110.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-26 23:52:28.741309+00
1151	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 05:14:36.778135+00
1246	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 119, "tipo_rango": "semana"}	\N	2026-11-04 19:13:18.211893+00
365	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-10-26T19:52:28.427963+00:00", "id_usuario": null, "sigla_origen": "COM", "id_movimiento": 28, "observaciones": "Test unitario de compra", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3115.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-10-26 23:52:28.741309+00
366	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3113.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3115.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-26 23:52:30.740576+00
367	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 2.00, "fecha_hora": "2026-10-26T19:52:30.405881+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 29, "observaciones": "Test unitario de dosificación", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3113.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-26 23:52:30.740576+00
368	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3112.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3113.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-26 23:52:32.833399+00
369	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-10-26T19:52:32.551274+00:00", "id_usuario": null, "sigla_origen": "MER", "id_movimiento": 30, "observaciones": "Test unitario de merma", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3112.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-10-26 23:52:32.833399+00
370	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-26", "inicio": "2026-10-26", "registros": 14, "tipo_rango": "hoy"}	\N	2026-10-26 19:52:37.402711+00
371	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-26", "inicio": "2026-10-26", "registros": 14, "tipo_rango": "hoy"}	\N	2026-10-26 19:52:43.656185+00
372	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261026_20261026.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-10-26 19:52:45.287705+00
373	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-26 20:10:10.095086+00
374	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-27 00:04:17.611413+00
375	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-07T09:59:56.232517+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 13, "hora_entrada": "2026-10-07T05:59:56.497988+00:00", "observaciones": null, "total_personas": 2, "total_recaudado": 30.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 0}	\N	2026-10-27 04:41:17.284377+00
376	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 25, "hora_entrada": "2026-10-12T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:41:17.284377+00
377	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 26, "hora_entrada": "2026-10-12T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:41:17.284377+00
378	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 27, "hora_entrada": "2026-10-12T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:41:17.284377+00
379	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 28, "hora_entrada": "2026-10-12T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:41:17.284377+00
380	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 29, "hora_entrada": "2026-10-12T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:41:17.284377+00
381	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 30, "hora_entrada": "2026-10-12T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:41:17.284377+00
382	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 31, "hora_entrada": "2026-10-12T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:41:17.284377+00
383	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 32, "hora_entrada": "2026-10-12T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:41:17.284377+00
384	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-12T21:13:52.870302+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 33, "hora_entrada": "2026-10-12T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:41:17.284377+00
385	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 44, "hora_entrada": "2026-10-14T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:41:17.284377+00
1247	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 119, "tipo_rango": "semana"}	\N	2026-11-04 19:13:21.489608+00
386	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 45, "hora_entrada": "2026-10-14T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:41:17.284377+00
387	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 46, "hora_entrada": "2026-10-14T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:41:17.284377+00
388	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 47, "hora_entrada": "2026-10-14T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:41:17.284377+00
389	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 48, "hora_entrada": "2026-10-14T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:41:17.284377+00
390	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 49, "hora_entrada": "2026-10-14T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:41:17.284377+00
391	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 50, "hora_entrada": "2026-10-14T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:41:17.284377+00
392	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 51, "hora_entrada": "2026-10-14T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:41:17.284377+00
393	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T20:57:35.280532+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 52, "hora_entrada": "2026-10-14T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:41:17.284377+00
394	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-14T21:06:57.46996+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 53, "hora_entrada": "2026-10-14T17:06:58.697379+00:00", "observaciones": null, "total_personas": 1, "total_recaudado": 15.00, "cantidad_tarifa_15": 1, "cantidad_tarifa_20": 0}	\N	2026-10-27 04:41:17.284377+00
395	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 63, "hora_entrada": "2026-10-21T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:41:17.284377+00
396	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 64, "hora_entrada": "2026-10-21T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:41:17.284377+00
397	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 65, "hora_entrada": "2026-10-21T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:41:17.284377+00
398	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 66, "hora_entrada": "2026-10-21T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:41:17.284377+00
399	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 67, "hora_entrada": "2026-10-21T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:41:17.284377+00
400	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 68, "hora_entrada": "2026-10-21T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:41:17.284377+00
401	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 69, "hora_entrada": "2026-10-21T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:41:17.284377+00
402	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 70, "hora_entrada": "2026-10-21T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:41:17.284377+00
403	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-21T21:52:05.737469+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 71, "hora_entrada": "2026-10-21T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:41:17.284377+00
1248	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 119, "tipo_rango": "semana"}	\N	2026-11-04 19:16:21.672374+00
1282	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-07 09:27:02.669988+00
404	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 72, "hora_entrada": "2026-10-25T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:41:17.284377+00
405	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 73, "hora_entrada": "2026-10-25T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:41:17.284377+00
406	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 74, "hora_entrada": "2026-10-25T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:41:17.284377+00
407	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 75, "hora_entrada": "2026-10-25T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:41:17.284377+00
408	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 76, "hora_entrada": "2026-10-25T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:41:17.284377+00
409	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 77, "hora_entrada": "2026-10-25T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:41:17.284377+00
410	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 78, "hora_entrada": "2026-10-25T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:41:17.284377+00
411	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 79, "hora_entrada": "2026-10-25T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:41:17.284377+00
412	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-25T20:34:58.744014+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 80, "hora_entrada": "2026-10-25T16:05:00+00:00", "observaciones": "Último ingreso de la jornada", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:41:17.284377+00
413	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 81, "hora_entrada": "2026-10-26T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:41:17.284377+00
414	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 82, "hora_entrada": "2026-10-26T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:41:17.284377+00
415	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 83, "hora_entrada": "2026-10-26T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:41:17.284377+00
416	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 84, "hora_entrada": "2026-10-26T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:41:17.284377+00
417	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 85, "hora_entrada": "2026-10-26T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:41:17.284377+00
418	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 86, "hora_entrada": "2026-10-26T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:41:17.284377+00
419	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 87, "hora_entrada": "2026-10-26T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:41:17.284377+00
420	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 88, "hora_entrada": "2026-10-26T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:41:17.284377+00
421	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 89, "hora_entrada": "2026-10-26T16:05:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:41:17.284377+00
1249	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 119, "tipo_rango": "semana"}	\N	2026-11-04 19:16:27.898897+00
1285	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-07 09:41:29.575258+00
422	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 90, "hora_entrada": "2026-10-26T17:15:00+00:00", "observaciones": "Turno noche / vespertino", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:41:17.284377+00
423	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-26T23:41:35.088831+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 91, "hora_entrada": "2026-10-26T18:05:00+00:00", "observaciones": "Último ingreso antes del cierre", "total_personas": 3, "total_recaudado": 55.00, "cantidad_tarifa_15": 1, "cantidad_tarifa_20": 2}	\N	2026-10-27 04:41:17.284377+00
424	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 92, "hora_entrada": "2026-10-01T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:41:19.02145+00
425	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 93, "hora_entrada": "2026-10-01T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:41:19.02145+00
426	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 94, "hora_entrada": "2026-10-01T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:41:19.02145+00
427	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 95, "hora_entrada": "2026-10-01T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:41:19.02145+00
428	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 96, "hora_entrada": "2026-10-01T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 40, "total_recaudado": 720.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 24}	\N	2026-10-27 04:41:19.02145+00
429	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 97, "hora_entrada": "2026-10-01T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:41:19.02145+00
430	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 98, "hora_entrada": "2026-10-01T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:41:19.02145+00
431	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 92, "hora_entrada": "2026-10-01T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:41:54.568455+00
432	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 93, "hora_entrada": "2026-10-01T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:41:54.568455+00
433	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 94, "hora_entrada": "2026-10-01T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:41:54.568455+00
434	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 95, "hora_entrada": "2026-10-01T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:41:54.568455+00
435	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 96, "hora_entrada": "2026-10-01T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 40, "total_recaudado": 720.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 24}	\N	2026-10-27 04:41:54.568455+00
436	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 97, "hora_entrada": "2026-10-01T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:41:54.568455+00
437	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:19.02145+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 98, "hora_entrada": "2026-10-01T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:41:54.568455+00
438	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 99, "hora_entrada": "2026-10-01T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:41:56.199881+00
439	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 100, "hora_entrada": "2026-10-01T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:41:56.199881+00
1250	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-07 06:22:21.589099+00
440	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 101, "hora_entrada": "2026-10-01T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:41:56.199881+00
441	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 102, "hora_entrada": "2026-10-01T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:41:56.199881+00
442	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 103, "hora_entrada": "2026-10-01T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 40, "total_recaudado": 720.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 24}	\N	2026-10-27 04:41:56.199881+00
443	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 104, "hora_entrada": "2026-10-01T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:41:56.199881+00
444	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 105, "hora_entrada": "2026-10-01T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:41:56.199881+00
445	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 106, "hora_entrada": "2026-10-02T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:42:02.575951+00
446	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 107, "hora_entrada": "2026-10-02T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:42:02.575951+00
447	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 108, "hora_entrada": "2026-10-02T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:42:02.575951+00
448	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 109, "hora_entrada": "2026-10-02T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:42:02.575951+00
449	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 110, "hora_entrada": "2026-10-02T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:42:02.575951+00
450	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 111, "hora_entrada": "2026-10-02T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:42:02.575951+00
451	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 112, "hora_entrada": "2026-10-02T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 7, "total_recaudado": 130.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:42:02.575951+00
452	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 113, "hora_entrada": "2026-10-03T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:42:08.891817+00
453	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 114, "hora_entrada": "2026-10-03T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:42:08.891817+00
454	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 115, "hora_entrada": "2026-10-03T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 64, "total_recaudado": 1150.00, "cantidad_tarifa_15": 26, "cantidad_tarifa_20": 38}	\N	2026-10-27 04:42:08.891817+00
455	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 116, "hora_entrada": "2026-10-03T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 51, "total_recaudado": 920.00, "cantidad_tarifa_15": 20, "cantidad_tarifa_20": 31}	\N	2026-10-27 04:42:08.891817+00
456	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 117, "hora_entrada": "2026-10-03T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 76, "total_recaudado": 1365.00, "cantidad_tarifa_15": 31, "cantidad_tarifa_20": 45}	\N	2026-10-27 04:42:08.891817+00
457	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 118, "hora_entrada": "2026-10-03T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 44, "total_recaudado": 795.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:42:08.891817+00
1304	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-07", "inicio": "2026-11-01", "registros": 25, "tipo_rango": "semana"}	\N	2026-11-07 09:55:11.674763+00
458	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 119, "hora_entrada": "2026-10-03T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 19, "total_recaudado": 350.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:42:08.891817+00
459	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 120, "hora_entrada": "2026-10-04T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:42:15.195245+00
460	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 121, "hora_entrada": "2026-10-04T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:42:15.195245+00
461	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 122, "hora_entrada": "2026-10-04T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 50, "total_recaudado": 900.00, "cantidad_tarifa_15": 20, "cantidad_tarifa_20": 30}	\N	2026-10-27 04:42:15.195245+00
462	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 123, "hora_entrada": "2026-10-04T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 40, "total_recaudado": 720.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 24}	\N	2026-10-27 04:42:15.195245+00
463	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 124, "hora_entrada": "2026-10-04T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 59, "total_recaudado": 1060.00, "cantidad_tarifa_15": 24, "cantidad_tarifa_20": 35}	\N	2026-10-27 04:42:15.195245+00
464	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 125, "hora_entrada": "2026-10-04T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 35, "total_recaudado": 635.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:42:15.195245+00
465	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 126, "hora_entrada": "2026-10-04T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 16, "total_recaudado": 295.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:42:15.195245+00
466	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 127, "hora_entrada": "2026-10-05T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:42:21.420379+00
467	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 128, "hora_entrada": "2026-10-05T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:42:21.420379+00
468	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 129, "hora_entrada": "2026-10-05T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:42:21.420379+00
469	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 130, "hora_entrada": "2026-10-05T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:42:21.420379+00
470	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 131, "hora_entrada": "2026-10-05T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 42, "total_recaudado": 755.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 25}	\N	2026-10-27 04:42:21.420379+00
471	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 132, "hora_entrada": "2026-10-05T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 24, "total_recaudado": 435.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:42:21.420379+00
472	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 133, "hora_entrada": "2026-10-05T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:42:21.420379+00
473	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 134, "hora_entrada": "2026-10-06T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:42:27.497392+00
474	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 135, "hora_entrada": "2026-10-06T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:42:27.497392+00
475	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 136, "hora_entrada": "2026-10-06T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:42:27.497392+00
1305	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-07", "inicio": "2026-10-09", "registros": 382, "tipo_rango": "mes"}	\N	2026-11-07 09:56:10.77301+00
476	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 137, "hora_entrada": "2026-10-06T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 22, "total_recaudado": 395.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:42:27.497392+00
477	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 138, "hora_entrada": "2026-10-06T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:42:27.497392+00
478	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 139, "hora_entrada": "2026-10-06T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:42:27.497392+00
479	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 140, "hora_entrada": "2026-10-06T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:42:27.497392+00
480	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 141, "hora_entrada": "2026-10-07T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:42:33.729811+00
481	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 142, "hora_entrada": "2026-10-07T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 16, "total_recaudado": 290.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:42:33.729811+00
482	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 143, "hora_entrada": "2026-10-07T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:42:33.729811+00
483	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 144, "hora_entrada": "2026-10-07T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:42:33.729811+00
484	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 145, "hora_entrada": "2026-10-07T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 36, "total_recaudado": 645.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:42:33.729811+00
485	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 146, "hora_entrada": "2026-10-07T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:42:33.729811+00
486	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 147, "hora_entrada": "2026-10-07T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:42:33.729811+00
487	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 148, "hora_entrada": "2026-10-08T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:42:40.432373+00
488	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 149, "hora_entrada": "2026-10-08T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:42:40.432373+00
489	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 150, "hora_entrada": "2026-10-08T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:42:40.432373+00
490	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 151, "hora_entrada": "2026-10-08T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:42:40.432373+00
491	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 152, "hora_entrada": "2026-10-08T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:42:40.432373+00
492	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 153, "hora_entrada": "2026-10-08T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:42:40.432373+00
493	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 154, "hora_entrada": "2026-10-08T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:42:40.432373+00
1306	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-07", "inicio": "2026-10-09", "registros": 382, "tipo_rango": "mes"}	\N	2026-11-07 09:56:30.484843+00
494	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 155, "hora_entrada": "2026-10-09T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:42:46.719971+00
495	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 156, "hora_entrada": "2026-10-09T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:42:46.719971+00
496	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 157, "hora_entrada": "2026-10-09T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 29, "total_recaudado": 520.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:42:46.719971+00
497	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 158, "hora_entrada": "2026-10-09T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:42:46.719971+00
498	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 159, "hora_entrada": "2026-10-09T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:42:46.719971+00
499	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 160, "hora_entrada": "2026-10-09T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:42:46.719971+00
500	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 161, "hora_entrada": "2026-10-09T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:42:46.719971+00
501	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 162, "hora_entrada": "2026-10-10T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:42:53.246161+00
502	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 163, "hora_entrada": "2026-10-10T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:42:53.246161+00
503	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 164, "hora_entrada": "2026-10-10T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 60, "total_recaudado": 1080.00, "cantidad_tarifa_15": 24, "cantidad_tarifa_20": 36}	\N	2026-10-27 04:42:53.246161+00
504	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 165, "hora_entrada": "2026-10-10T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 48, "total_recaudado": 865.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 29}	\N	2026-10-27 04:42:53.246161+00
505	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 166, "hora_entrada": "2026-10-10T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 71, "total_recaudado": 1275.00, "cantidad_tarifa_15": 29, "cantidad_tarifa_20": 42}	\N	2026-10-27 04:42:53.246161+00
506	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 167, "hora_entrada": "2026-10-10T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 42, "total_recaudado": 760.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:42:53.246161+00
507	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 168, "hora_entrada": "2026-10-10T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 19, "total_recaudado": 350.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:42:53.246161+00
508	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 169, "hora_entrada": "2026-10-11T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:42:59.321176+00
509	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 170, "hora_entrada": "2026-10-11T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:42:59.321176+00
510	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 171, "hora_entrada": "2026-10-11T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 48, "total_recaudado": 865.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 29}	\N	2026-10-27 04:42:59.321176+00
511	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 172, "hora_entrada": "2026-10-11T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:42:59.321176+00
1308	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-07 10:08:55.590414+00
1455	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	testclient	2026-11-13 10:40:40.616992+00
512	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 173, "hora_entrada": "2026-10-11T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 57, "total_recaudado": 1025.00, "cantidad_tarifa_15": 23, "cantidad_tarifa_20": 34}	\N	2026-10-27 04:42:59.321176+00
513	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 174, "hora_entrada": "2026-10-11T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 34, "total_recaudado": 615.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:42:59.321176+00
514	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 175, "hora_entrada": "2026-10-11T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 15, "total_recaudado": 275.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:42:59.321176+00
515	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 176, "hora_entrada": "2026-10-12T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:43:05.439523+00
516	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 177, "hora_entrada": "2026-10-12T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 17, "total_recaudado": 305.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:43:05.439523+00
517	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 178, "hora_entrada": "2026-10-12T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:43:05.439523+00
518	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 179, "hora_entrada": "2026-10-12T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:43:05.439523+00
519	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 180, "hora_entrada": "2026-10-12T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:43:05.439523+00
520	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 181, "hora_entrada": "2026-10-12T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:43:05.439523+00
521	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 182, "hora_entrada": "2026-10-12T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:43:05.439523+00
522	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 183, "hora_entrada": "2026-10-13T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:43:11.654235+00
523	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 184, "hora_entrada": "2026-10-13T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:43:11.654235+00
524	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 185, "hora_entrada": "2026-10-13T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:43:11.654235+00
525	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 186, "hora_entrada": "2026-10-13T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:43:11.654235+00
526	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 187, "hora_entrada": "2026-10-13T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 42, "total_recaudado": 755.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 25}	\N	2026-10-27 04:43:11.654235+00
527	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 188, "hora_entrada": "2026-10-13T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 24, "total_recaudado": 435.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:43:11.654235+00
528	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 189, "hora_entrada": "2026-10-13T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:43:11.654235+00
529	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 190, "hora_entrada": "2026-10-14T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:43:17.739681+00
1353	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com"}	127.0.0.1	2026-11-12 23:08:37.251062+00
530	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 191, "hora_entrada": "2026-10-14T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:43:17.739681+00
531	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 192, "hora_entrada": "2026-10-14T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:43:17.739681+00
532	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 193, "hora_entrada": "2026-10-14T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:43:17.739681+00
533	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 194, "hora_entrada": "2026-10-14T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 42, "total_recaudado": 755.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 25}	\N	2026-10-27 04:43:17.739681+00
534	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 195, "hora_entrada": "2026-10-14T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 24, "total_recaudado": 435.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:43:17.739681+00
535	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 196, "hora_entrada": "2026-10-14T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:43:17.739681+00
536	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 197, "hora_entrada": "2026-10-15T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:43:23.980949+00
537	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 198, "hora_entrada": "2026-10-15T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:43:23.980949+00
538	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 199, "hora_entrada": "2026-10-15T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:43:23.980949+00
539	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 200, "hora_entrada": "2026-10-15T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 31, "total_recaudado": 560.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:43:23.980949+00
540	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 201, "hora_entrada": "2026-10-15T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 46, "total_recaudado": 825.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:43:23.980949+00
541	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 202, "hora_entrada": "2026-10-15T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:43:23.980949+00
542	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 203, "hora_entrada": "2026-10-15T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:43:23.980949+00
543	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 204, "hora_entrada": "2026-10-16T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:43:30.253119+00
544	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 205, "hora_entrada": "2026-10-16T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:43:30.253119+00
545	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 206, "hora_entrada": "2026-10-16T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 29, "total_recaudado": 520.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:43:30.253119+00
546	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 207, "hora_entrada": "2026-10-16T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:43:30.253119+00
547	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 208, "hora_entrada": "2026-10-16T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:43:30.253119+00
1354	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com"}	127.0.0.1	2026-11-12 23:16:02.996959+00
548	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 209, "hora_entrada": "2026-10-16T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:43:30.253119+00
549	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 210, "hora_entrada": "2026-10-16T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:43:30.253119+00
550	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 211, "hora_entrada": "2026-10-17T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:43:36.440169+00
551	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 212, "hora_entrada": "2026-10-17T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:43:36.440169+00
552	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 213, "hora_entrada": "2026-10-17T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 47, "total_recaudado": 845.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 28}	\N	2026-10-27 04:43:36.440169+00
553	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 214, "hora_entrada": "2026-10-17T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:43:36.440169+00
554	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 215, "hora_entrada": "2026-10-17T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 57, "total_recaudado": 1025.00, "cantidad_tarifa_15": 23, "cantidad_tarifa_20": 34}	\N	2026-10-27 04:43:36.440169+00
555	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 216, "hora_entrada": "2026-10-17T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 34, "total_recaudado": 615.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:43:36.440169+00
556	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 217, "hora_entrada": "2026-10-17T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 15, "total_recaudado": 275.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:43:36.440169+00
557	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 218, "hora_entrada": "2026-10-18T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:43:42.528157+00
558	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 219, "hora_entrada": "2026-10-18T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:43:42.528157+00
559	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 220, "hora_entrada": "2026-10-18T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 52, "total_recaudado": 935.00, "cantidad_tarifa_15": 21, "cantidad_tarifa_20": 31}	\N	2026-10-27 04:43:42.528157+00
560	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 221, "hora_entrada": "2026-10-18T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 41, "total_recaudado": 740.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 25}	\N	2026-10-27 04:43:42.528157+00
561	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 222, "hora_entrada": "2026-10-18T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 61, "total_recaudado": 1095.00, "cantidad_tarifa_15": 25, "cantidad_tarifa_20": 36}	\N	2026-10-27 04:43:42.528157+00
562	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 223, "hora_entrada": "2026-10-18T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 36, "total_recaudado": 650.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:43:42.528157+00
563	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 224, "hora_entrada": "2026-10-18T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 16, "total_recaudado": 295.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:43:42.528157+00
564	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 225, "hora_entrada": "2026-10-19T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:43:48.738242+00
565	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 226, "hora_entrada": "2026-10-19T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:43:48.738242+00
1355	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.coms"}	127.0.0.1	2026-11-12 23:16:14.361332+00
566	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 227, "hora_entrada": "2026-10-19T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:43:48.738242+00
567	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 228, "hora_entrada": "2026-10-19T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:43:48.738242+00
568	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 229, "hora_entrada": "2026-10-19T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:43:48.738242+00
569	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 230, "hora_entrada": "2026-10-19T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:43:48.738242+00
570	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 231, "hora_entrada": "2026-10-19T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:43:48.738242+00
571	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 232, "hora_entrada": "2026-10-20T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:43:54.968836+00
572	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 233, "hora_entrada": "2026-10-20T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:43:54.968836+00
573	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 234, "hora_entrada": "2026-10-20T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:43:54.968836+00
574	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 235, "hora_entrada": "2026-10-20T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:43:54.968836+00
575	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 236, "hora_entrada": "2026-10-20T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 44, "total_recaudado": 790.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:43:54.968836+00
576	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 237, "hora_entrada": "2026-10-20T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:43:54.968836+00
577	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 238, "hora_entrada": "2026-10-20T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:43:54.968836+00
578	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 239, "hora_entrada": "2026-10-21T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:44:01.03684+00
579	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 240, "hora_entrada": "2026-10-21T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 17, "total_recaudado": 305.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:44:01.03684+00
580	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 241, "hora_entrada": "2026-10-21T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:44:01.03684+00
581	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 242, "hora_entrada": "2026-10-21T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:44:01.03684+00
582	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 243, "hora_entrada": "2026-10-21T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 39, "total_recaudado": 700.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:44:01.03684+00
583	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 244, "hora_entrada": "2026-10-21T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:44:01.03684+00
1356	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com"}	127.0.0.1	2026-11-12 23:16:23.917352+00
584	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 245, "hora_entrada": "2026-10-21T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:44:01.03684+00
585	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 246, "hora_entrada": "2026-10-22T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:44:07.239022+00
586	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 247, "hora_entrada": "2026-10-22T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:44:07.239022+00
587	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 248, "hora_entrada": "2026-10-22T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:44:07.239022+00
588	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 249, "hora_entrada": "2026-10-22T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:44:07.239022+00
589	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 250, "hora_entrada": "2026-10-22T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 34, "total_recaudado": 610.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:44:07.239022+00
590	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 251, "hora_entrada": "2026-10-22T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:44:07.239022+00
591	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 252, "hora_entrada": "2026-10-22T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:44:07.239022+00
592	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 253, "hora_entrada": "2026-10-23T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:44:13.556198+00
593	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 254, "hora_entrada": "2026-10-23T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:44:13.556198+00
594	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 255, "hora_entrada": "2026-10-23T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:44:13.556198+00
595	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 256, "hora_entrada": "2026-10-23T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:44:13.556198+00
596	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 257, "hora_entrada": "2026-10-23T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 44, "total_recaudado": 790.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:44:13.556198+00
597	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 258, "hora_entrada": "2026-10-23T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:44:13.556198+00
598	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 259, "hora_entrada": "2026-10-23T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:44:13.556198+00
599	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 260, "hora_entrada": "2026-10-24T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:44:20.200458+00
600	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 261, "hora_entrada": "2026-10-24T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:44:20.200458+00
601	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 262, "hora_entrada": "2026-10-24T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 60, "total_recaudado": 1080.00, "cantidad_tarifa_15": 24, "cantidad_tarifa_20": 36}	\N	2026-10-27 04:44:20.200458+00
1358	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-12 23:20:02.81699+00
1456	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	testclient	2026-11-13 10:42:04.013104+00
602	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 263, "hora_entrada": "2026-10-24T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 48, "total_recaudado": 865.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 29}	\N	2026-10-27 04:44:20.200458+00
603	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 264, "hora_entrada": "2026-10-24T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 72, "total_recaudado": 1295.00, "cantidad_tarifa_15": 29, "cantidad_tarifa_20": 43}	\N	2026-10-27 04:44:20.200458+00
604	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 265, "hora_entrada": "2026-10-24T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 42, "total_recaudado": 760.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:44:20.200458+00
605	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 266, "hora_entrada": "2026-10-24T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 19, "total_recaudado": 350.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:44:20.200458+00
606	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 267, "hora_entrada": "2026-10-25T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:44:26.361464+00
607	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 268, "hora_entrada": "2026-10-25T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:44:26.361464+00
608	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 269, "hora_entrada": "2026-10-25T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 50, "total_recaudado": 900.00, "cantidad_tarifa_15": 20, "cantidad_tarifa_20": 30}	\N	2026-10-27 04:44:26.361464+00
609	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 270, "hora_entrada": "2026-10-25T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 40, "total_recaudado": 720.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 24}	\N	2026-10-27 04:44:26.361464+00
610	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 271, "hora_entrada": "2026-10-25T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 59, "total_recaudado": 1060.00, "cantidad_tarifa_15": 24, "cantidad_tarifa_20": 35}	\N	2026-10-27 04:44:26.361464+00
611	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 272, "hora_entrada": "2026-10-25T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 34, "total_recaudado": 615.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:44:26.361464+00
612	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 273, "hora_entrada": "2026-10-25T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 15, "total_recaudado": 275.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:44:26.361464+00
613	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 274, "hora_entrada": "2026-10-26T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:44:32.461036+00
614	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 275, "hora_entrada": "2026-10-26T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:44:32.461036+00
615	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 276, "hora_entrada": "2026-10-26T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:44:32.461036+00
616	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 277, "hora_entrada": "2026-10-26T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 22, "total_recaudado": 395.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:44:32.461036+00
617	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 278, "hora_entrada": "2026-10-26T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:44:32.461036+00
618	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 279, "hora_entrada": "2026-10-26T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:44:32.461036+00
619	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 280, "hora_entrada": "2026-10-26T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:44:32.461036+00
1367	14	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "oroscoshakira43@gmail.com", "intentos_fallidos": 1}	127.0.0.1	2026-11-12 23:31:49.540894+00
620	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 281, "hora_entrada": "2026-10-27T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:44:38.71979+00
621	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 282, "hora_entrada": "2026-10-27T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:44:38.71979+00
622	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 283, "hora_entrada": "2026-10-27T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:44:38.71979+00
623	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 284, "hora_entrada": "2026-10-27T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:44:38.71979+00
624	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 285, "hora_entrada": "2026-10-27T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:44:38.71979+00
625	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 286, "hora_entrada": "2026-10-27T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:44:38.71979+00
626	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 287, "hora_entrada": "2026-10-27T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:44:38.71979+00
627	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 288, "hora_entrada": "2026-10-28T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:44:44.959069+00
628	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 289, "hora_entrada": "2026-10-28T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:44:44.959069+00
629	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 290, "hora_entrada": "2026-10-28T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 29, "total_recaudado": 520.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:44:44.959069+00
630	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 291, "hora_entrada": "2026-10-28T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:44:44.959069+00
631	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 292, "hora_entrada": "2026-10-28T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 34, "total_recaudado": 610.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:44:44.959069+00
632	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 293, "hora_entrada": "2026-10-28T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:44:44.959069+00
633	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 294, "hora_entrada": "2026-10-28T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:44:44.959069+00
634	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 295, "hora_entrada": "2026-10-29T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:44:51.238903+00
635	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 296, "hora_entrada": "2026-10-29T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:44:51.238903+00
636	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 297, "hora_entrada": "2026-10-29T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 39, "total_recaudado": 700.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:44:51.238903+00
637	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 298, "hora_entrada": "2026-10-29T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 31, "total_recaudado": 560.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:44:51.238903+00
1368	14	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "oroscoshakira43@gmail.com", "intentos_fallidos": 2}	127.0.0.1	2026-11-12 23:31:58.671498+00
638	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 299, "hora_entrada": "2026-10-29T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 46, "total_recaudado": 825.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:44:51.238903+00
639	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 300, "hora_entrada": "2026-10-29T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 27, "total_recaudado": 490.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:44:51.238903+00
640	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 301, "hora_entrada": "2026-10-29T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:44:51.238903+00
641	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 302, "hora_entrada": "2026-10-30T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:44:57.485435+00
642	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 303, "hora_entrada": "2026-10-30T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:44:57.485435+00
643	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 304, "hora_entrada": "2026-10-30T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:44:57.485435+00
644	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 305, "hora_entrada": "2026-10-30T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:44:57.485435+00
645	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 306, "hora_entrada": "2026-10-30T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:44:57.485435+00
646	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 307, "hora_entrada": "2026-10-30T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:44:57.485435+00
647	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 308, "hora_entrada": "2026-10-30T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:44:57.485435+00
648	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 309, "hora_entrada": "2026-10-31T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:45:03.84132+00
649	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 310, "hora_entrada": "2026-10-31T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:45:03.84132+00
650	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 311, "hora_entrada": "2026-10-31T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 55, "total_recaudado": 990.00, "cantidad_tarifa_15": 22, "cantidad_tarifa_20": 33}	\N	2026-10-27 04:45:03.84132+00
651	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 312, "hora_entrada": "2026-10-31T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:45:03.84132+00
652	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 313, "hora_entrada": "2026-10-31T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 66, "total_recaudado": 1185.00, "cantidad_tarifa_15": 27, "cantidad_tarifa_20": 39}	\N	2026-10-27 04:45:03.84132+00
653	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 314, "hora_entrada": "2026-10-31T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 39, "total_recaudado": 705.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 24}	\N	2026-10-27 04:45:03.84132+00
654	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 315, "hora_entrada": "2026-10-31T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:45:03.84132+00
655	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 99, "hora_entrada": "2026-10-01T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:54:39.772457+00
1369	14	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "oroscoshakira43@gmail.com", "intentos_fallidos": 3}	127.0.0.1	2026-11-12 23:32:01.840021+00
656	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 100, "hora_entrada": "2026-10-01T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:54:39.772457+00
657	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 101, "hora_entrada": "2026-10-01T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:54:39.772457+00
658	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 102, "hora_entrada": "2026-10-01T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
659	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 103, "hora_entrada": "2026-10-01T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 40, "total_recaudado": 720.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 24}	\N	2026-10-27 04:54:39.772457+00
660	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 104, "hora_entrada": "2026-10-01T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:54:39.772457+00
661	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:41:56.199881+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 105, "hora_entrada": "2026-10-01T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:54:39.772457+00
662	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 106, "hora_entrada": "2026-10-02T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:54:39.772457+00
663	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 107, "hora_entrada": "2026-10-02T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:54:39.772457+00
664	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 108, "hora_entrada": "2026-10-02T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
665	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 109, "hora_entrada": "2026-10-02T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:54:39.772457+00
666	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 110, "hora_entrada": "2026-10-02T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:54:39.772457+00
667	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 111, "hora_entrada": "2026-10-02T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:54:39.772457+00
668	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:02.575951+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 112, "hora_entrada": "2026-10-02T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 7, "total_recaudado": 130.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:54:39.772457+00
669	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 113, "hora_entrada": "2026-10-03T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:54:39.772457+00
670	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 114, "hora_entrada": "2026-10-03T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:54:39.772457+00
671	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 115, "hora_entrada": "2026-10-03T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 64, "total_recaudado": 1150.00, "cantidad_tarifa_15": 26, "cantidad_tarifa_20": 38}	\N	2026-10-27 04:54:39.772457+00
672	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 116, "hora_entrada": "2026-10-03T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 51, "total_recaudado": 920.00, "cantidad_tarifa_15": 20, "cantidad_tarifa_20": 31}	\N	2026-10-27 04:54:39.772457+00
673	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 117, "hora_entrada": "2026-10-03T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 76, "total_recaudado": 1365.00, "cantidad_tarifa_15": 31, "cantidad_tarifa_20": 45}	\N	2026-10-27 04:54:39.772457+00
1370	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-12 23:33:35.171998+00
1461	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 10:42:31.6855+00
674	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 118, "hora_entrada": "2026-10-03T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 44, "total_recaudado": 795.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:54:39.772457+00
675	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:08.891817+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 119, "hora_entrada": "2026-10-03T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 19, "total_recaudado": 350.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:54:39.772457+00
676	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 120, "hora_entrada": "2026-10-04T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:39.772457+00
677	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 121, "hora_entrada": "2026-10-04T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
678	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 122, "hora_entrada": "2026-10-04T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 50, "total_recaudado": 900.00, "cantidad_tarifa_15": 20, "cantidad_tarifa_20": 30}	\N	2026-10-27 04:54:39.772457+00
679	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 123, "hora_entrada": "2026-10-04T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 40, "total_recaudado": 720.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 24}	\N	2026-10-27 04:54:39.772457+00
680	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 124, "hora_entrada": "2026-10-04T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 59, "total_recaudado": 1060.00, "cantidad_tarifa_15": 24, "cantidad_tarifa_20": 35}	\N	2026-10-27 04:54:39.772457+00
681	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 125, "hora_entrada": "2026-10-04T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 35, "total_recaudado": 635.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:54:39.772457+00
682	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:15.195245+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 126, "hora_entrada": "2026-10-04T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 16, "total_recaudado": 295.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:54:39.772457+00
683	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 127, "hora_entrada": "2026-10-05T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:54:39.772457+00
684	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 128, "hora_entrada": "2026-10-05T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:54:39.772457+00
685	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 129, "hora_entrada": "2026-10-05T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:54:39.772457+00
686	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 130, "hora_entrada": "2026-10-05T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:54:39.772457+00
687	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 131, "hora_entrada": "2026-10-05T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 42, "total_recaudado": 755.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 25}	\N	2026-10-27 04:54:39.772457+00
688	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 132, "hora_entrada": "2026-10-05T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 24, "total_recaudado": 435.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:54:39.772457+00
689	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:21.420379+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 133, "hora_entrada": "2026-10-05T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:54:39.772457+00
690	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 134, "hora_entrada": "2026-10-06T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:54:39.772457+00
691	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 135, "hora_entrada": "2026-10-06T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:54:39.772457+00
1371	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-12 23:44:47.68959+00
1474	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 14:37:32.052991+00
692	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 136, "hora_entrada": "2026-10-06T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
693	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 137, "hora_entrada": "2026-10-06T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 22, "total_recaudado": 395.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:54:39.772457+00
694	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 138, "hora_entrada": "2026-10-06T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:54:39.772457+00
695	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 139, "hora_entrada": "2026-10-06T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:39.772457+00
696	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:27.497392+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 140, "hora_entrada": "2026-10-06T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:39.772457+00
697	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 141, "hora_entrada": "2026-10-07T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:54:39.772457+00
698	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 142, "hora_entrada": "2026-10-07T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 16, "total_recaudado": 290.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:54:39.772457+00
699	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 143, "hora_entrada": "2026-10-07T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:54:39.772457+00
700	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 144, "hora_entrada": "2026-10-07T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:54:39.772457+00
701	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 145, "hora_entrada": "2026-10-07T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 36, "total_recaudado": 645.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:54:39.772457+00
702	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 146, "hora_entrada": "2026-10-07T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:54:39.772457+00
703	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:33.729811+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 147, "hora_entrada": "2026-10-07T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:39.772457+00
704	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 148, "hora_entrada": "2026-10-08T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:54:39.772457+00
705	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 149, "hora_entrada": "2026-10-08T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:39.772457+00
706	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 150, "hora_entrada": "2026-10-08T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:54:39.772457+00
707	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 151, "hora_entrada": "2026-10-08T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:54:39.772457+00
708	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 152, "hora_entrada": "2026-10-08T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:54:39.772457+00
709	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 153, "hora_entrada": "2026-10-08T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
1372	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-12", "inicio": "2026-11-06", "registros": 3, "tipo_rango": "semana"}	\N	2026-11-12 23:51:44.514444+00
710	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:40.432373+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 154, "hora_entrada": "2026-10-08T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:54:39.772457+00
711	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 155, "hora_entrada": "2026-10-09T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:54:39.772457+00
712	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 156, "hora_entrada": "2026-10-09T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:54:39.772457+00
713	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 157, "hora_entrada": "2026-10-09T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 29, "total_recaudado": 520.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:54:39.772457+00
714	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 158, "hora_entrada": "2026-10-09T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:54:39.772457+00
715	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 159, "hora_entrada": "2026-10-09T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:54:39.772457+00
716	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 160, "hora_entrada": "2026-10-09T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:54:39.772457+00
717	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:46.719971+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 161, "hora_entrada": "2026-10-09T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:39.772457+00
718	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 162, "hora_entrada": "2026-10-10T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:54:39.772457+00
719	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 163, "hora_entrada": "2026-10-10T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:54:39.772457+00
720	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 164, "hora_entrada": "2026-10-10T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 60, "total_recaudado": 1080.00, "cantidad_tarifa_15": 24, "cantidad_tarifa_20": 36}	\N	2026-10-27 04:54:39.772457+00
721	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 165, "hora_entrada": "2026-10-10T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 48, "total_recaudado": 865.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 29}	\N	2026-10-27 04:54:39.772457+00
722	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 166, "hora_entrada": "2026-10-10T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 71, "total_recaudado": 1275.00, "cantidad_tarifa_15": 29, "cantidad_tarifa_20": 42}	\N	2026-10-27 04:54:39.772457+00
723	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 167, "hora_entrada": "2026-10-10T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 42, "total_recaudado": 760.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:54:39.772457+00
724	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:53.246161+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 168, "hora_entrada": "2026-10-10T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 19, "total_recaudado": 350.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:54:39.772457+00
725	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 169, "hora_entrada": "2026-10-11T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:39.772457+00
726	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 170, "hora_entrada": "2026-10-11T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:54:39.772457+00
727	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 171, "hora_entrada": "2026-10-11T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 48, "total_recaudado": 865.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 29}	\N	2026-10-27 04:54:39.772457+00
1373	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-12", "inicio": "2026-11-06", "registros": 3, "tipo_rango": "semana"}	\N	2026-11-12 23:51:46.920665+00
728	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 172, "hora_entrada": "2026-10-11T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:54:39.772457+00
729	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 173, "hora_entrada": "2026-10-11T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 57, "total_recaudado": 1025.00, "cantidad_tarifa_15": 23, "cantidad_tarifa_20": 34}	\N	2026-10-27 04:54:39.772457+00
730	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 174, "hora_entrada": "2026-10-11T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 34, "total_recaudado": 615.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:54:39.772457+00
731	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:42:59.321176+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 175, "hora_entrada": "2026-10-11T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 15, "total_recaudado": 275.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:54:39.772457+00
732	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 176, "hora_entrada": "2026-10-12T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:54:39.772457+00
733	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 177, "hora_entrada": "2026-10-12T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 17, "total_recaudado": 305.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:54:39.772457+00
734	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 178, "hora_entrada": "2026-10-12T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:54:39.772457+00
735	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 179, "hora_entrada": "2026-10-12T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:54:39.772457+00
736	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 180, "hora_entrada": "2026-10-12T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:54:39.772457+00
737	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 181, "hora_entrada": "2026-10-12T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:54:39.772457+00
738	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:05.439523+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 182, "hora_entrada": "2026-10-12T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:54:39.772457+00
739	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 183, "hora_entrada": "2026-10-13T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:54:39.772457+00
740	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 184, "hora_entrada": "2026-10-13T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:54:39.772457+00
741	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 185, "hora_entrada": "2026-10-13T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:54:39.772457+00
742	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 186, "hora_entrada": "2026-10-13T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:54:39.772457+00
743	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 187, "hora_entrada": "2026-10-13T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 42, "total_recaudado": 755.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 25}	\N	2026-10-27 04:54:39.772457+00
744	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 188, "hora_entrada": "2026-10-13T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 24, "total_recaudado": 435.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:54:39.772457+00
745	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:11.654235+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 189, "hora_entrada": "2026-10-13T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:54:39.772457+00
1374	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-12", "inicio": "2026-11-06", "registros": 3, "tipo_rango": "semana"}	\N	2026-11-12 23:51:47.828421+00
746	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 190, "hora_entrada": "2026-10-14T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:54:39.772457+00
747	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 191, "hora_entrada": "2026-10-14T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:54:39.772457+00
748	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 192, "hora_entrada": "2026-10-14T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:54:39.772457+00
749	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 193, "hora_entrada": "2026-10-14T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:54:39.772457+00
750	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 194, "hora_entrada": "2026-10-14T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 42, "total_recaudado": 755.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 25}	\N	2026-10-27 04:54:39.772457+00
751	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 195, "hora_entrada": "2026-10-14T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 24, "total_recaudado": 435.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:54:39.772457+00
752	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:17.739681+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 196, "hora_entrada": "2026-10-14T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:54:39.772457+00
753	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 197, "hora_entrada": "2026-10-15T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:54:39.772457+00
754	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 198, "hora_entrada": "2026-10-15T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:39.772457+00
755	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 199, "hora_entrada": "2026-10-15T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:54:39.772457+00
756	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 200, "hora_entrada": "2026-10-15T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 31, "total_recaudado": 560.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:54:39.772457+00
757	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 201, "hora_entrada": "2026-10-15T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 46, "total_recaudado": 825.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:54:39.772457+00
758	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 202, "hora_entrada": "2026-10-15T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
759	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:23.980949+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 203, "hora_entrada": "2026-10-15T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:54:39.772457+00
760	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 204, "hora_entrada": "2026-10-16T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:54:39.772457+00
761	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 205, "hora_entrada": "2026-10-16T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:54:39.772457+00
762	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 206, "hora_entrada": "2026-10-16T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 29, "total_recaudado": 520.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:54:39.772457+00
763	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 207, "hora_entrada": "2026-10-16T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:54:39.772457+00
1375	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-12", "inicio": "2026-10-14", "registros": 317, "tipo_rango": "mes"}	\N	2026-11-12 23:51:55.612682+00
764	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 208, "hora_entrada": "2026-10-16T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:54:39.772457+00
765	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 209, "hora_entrada": "2026-10-16T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:54:39.772457+00
766	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:30.253119+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 210, "hora_entrada": "2026-10-16T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:39.772457+00
767	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 211, "hora_entrada": "2026-10-17T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:39.772457+00
768	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 212, "hora_entrada": "2026-10-17T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:54:39.772457+00
769	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 213, "hora_entrada": "2026-10-17T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 47, "total_recaudado": 845.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 28}	\N	2026-10-27 04:54:39.772457+00
770	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 214, "hora_entrada": "2026-10-17T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:54:39.772457+00
771	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 215, "hora_entrada": "2026-10-17T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 57, "total_recaudado": 1025.00, "cantidad_tarifa_15": 23, "cantidad_tarifa_20": 34}	\N	2026-10-27 04:54:39.772457+00
772	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 216, "hora_entrada": "2026-10-17T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 34, "total_recaudado": 615.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:54:39.772457+00
773	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:36.440169+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 217, "hora_entrada": "2026-10-17T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 15, "total_recaudado": 275.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:54:39.772457+00
774	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 218, "hora_entrada": "2026-10-18T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:54:39.772457+00
775	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 219, "hora_entrada": "2026-10-18T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
776	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 220, "hora_entrada": "2026-10-18T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 52, "total_recaudado": 935.00, "cantidad_tarifa_15": 21, "cantidad_tarifa_20": 31}	\N	2026-10-27 04:54:39.772457+00
777	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 221, "hora_entrada": "2026-10-18T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 41, "total_recaudado": 740.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 25}	\N	2026-10-27 04:54:39.772457+00
778	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 222, "hora_entrada": "2026-10-18T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 61, "total_recaudado": 1095.00, "cantidad_tarifa_15": 25, "cantidad_tarifa_20": 36}	\N	2026-10-27 04:54:39.772457+00
779	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 223, "hora_entrada": "2026-10-18T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 36, "total_recaudado": 650.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:54:39.772457+00
780	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:42.528157+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 224, "hora_entrada": "2026-10-18T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 16, "total_recaudado": 295.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:54:39.772457+00
781	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 225, "hora_entrada": "2026-10-19T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:54:39.772457+00
1376	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-12", "inicio": "2026-10-14", "registros": 317, "tipo_rango": "mes"}	\N	2026-11-12 23:52:11.855219+00
782	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 226, "hora_entrada": "2026-10-19T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:39.772457+00
783	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 227, "hora_entrada": "2026-10-19T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:54:39.772457+00
784	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 228, "hora_entrada": "2026-10-19T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:54:39.772457+00
785	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 229, "hora_entrada": "2026-10-19T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:54:39.772457+00
786	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 230, "hora_entrada": "2026-10-19T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
787	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:48.738242+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 231, "hora_entrada": "2026-10-19T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:54:39.772457+00
788	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 232, "hora_entrada": "2026-10-20T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:54:39.772457+00
789	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 233, "hora_entrada": "2026-10-20T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:39.772457+00
790	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 234, "hora_entrada": "2026-10-20T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:54:39.772457+00
791	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 235, "hora_entrada": "2026-10-20T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:54:39.772457+00
792	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 236, "hora_entrada": "2026-10-20T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 44, "total_recaudado": 790.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:54:39.772457+00
793	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 237, "hora_entrada": "2026-10-20T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
794	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:43:54.968836+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 238, "hora_entrada": "2026-10-20T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:54:39.772457+00
795	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 239, "hora_entrada": "2026-10-21T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:54:39.772457+00
796	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 240, "hora_entrada": "2026-10-21T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 17, "total_recaudado": 305.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:54:39.772457+00
797	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 241, "hora_entrada": "2026-10-21T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:54:39.772457+00
798	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 242, "hora_entrada": "2026-10-21T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
799	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 243, "hora_entrada": "2026-10-21T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 39, "total_recaudado": 700.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:54:39.772457+00
1377	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261014_20261112.pdf", "usuario": "Shakira", "tipo_reporte": "calidad_agua"}	\N	2026-11-12 23:52:12.447509+00
800	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 244, "hora_entrada": "2026-10-21T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:54:39.772457+00
801	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:01.03684+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 245, "hora_entrada": "2026-10-21T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:54:39.772457+00
802	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 246, "hora_entrada": "2026-10-22T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:54:39.772457+00
803	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 247, "hora_entrada": "2026-10-22T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:54:39.772457+00
804	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 248, "hora_entrada": "2026-10-22T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:54:39.772457+00
805	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 249, "hora_entrada": "2026-10-22T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:54:39.772457+00
806	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 250, "hora_entrada": "2026-10-22T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 34, "total_recaudado": 610.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:54:39.772457+00
807	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 251, "hora_entrada": "2026-10-22T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:39.772457+00
808	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:07.239022+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 252, "hora_entrada": "2026-10-22T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:39.772457+00
809	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 253, "hora_entrada": "2026-10-23T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:54:39.772457+00
810	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 254, "hora_entrada": "2026-10-23T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:39.772457+00
811	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 255, "hora_entrada": "2026-10-23T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:54:39.772457+00
812	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 256, "hora_entrada": "2026-10-23T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:54:39.772457+00
813	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 257, "hora_entrada": "2026-10-23T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 44, "total_recaudado": 790.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:54:39.772457+00
814	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 258, "hora_entrada": "2026-10-23T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
815	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:13.556198+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 259, "hora_entrada": "2026-10-23T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:54:39.772457+00
816	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 260, "hora_entrada": "2026-10-24T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:54:39.772457+00
817	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 261, "hora_entrada": "2026-10-24T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:54:39.772457+00
1384	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 1, "tipo_rango": "hoy"}	\N	2026-11-13 00:25:18.07087+00
818	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 262, "hora_entrada": "2026-10-24T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 60, "total_recaudado": 1080.00, "cantidad_tarifa_15": 24, "cantidad_tarifa_20": 36}	\N	2026-10-27 04:54:39.772457+00
819	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 263, "hora_entrada": "2026-10-24T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 48, "total_recaudado": 865.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 29}	\N	2026-10-27 04:54:39.772457+00
820	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 264, "hora_entrada": "2026-10-24T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 72, "total_recaudado": 1295.00, "cantidad_tarifa_15": 29, "cantidad_tarifa_20": 43}	\N	2026-10-27 04:54:39.772457+00
821	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 265, "hora_entrada": "2026-10-24T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 42, "total_recaudado": 760.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:54:39.772457+00
822	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:20.200458+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 266, "hora_entrada": "2026-10-24T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 19, "total_recaudado": 350.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:54:39.772457+00
823	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 267, "hora_entrada": "2026-10-25T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:39.772457+00
824	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 268, "hora_entrada": "2026-10-25T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
825	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 269, "hora_entrada": "2026-10-25T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 50, "total_recaudado": 900.00, "cantidad_tarifa_15": 20, "cantidad_tarifa_20": 30}	\N	2026-10-27 04:54:39.772457+00
826	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 270, "hora_entrada": "2026-10-25T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 40, "total_recaudado": 720.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 24}	\N	2026-10-27 04:54:39.772457+00
827	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 271, "hora_entrada": "2026-10-25T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 59, "total_recaudado": 1060.00, "cantidad_tarifa_15": 24, "cantidad_tarifa_20": 35}	\N	2026-10-27 04:54:39.772457+00
828	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 272, "hora_entrada": "2026-10-25T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 34, "total_recaudado": 615.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:54:39.772457+00
829	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:26.361464+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 273, "hora_entrada": "2026-10-25T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 15, "total_recaudado": 275.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:54:39.772457+00
830	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 274, "hora_entrada": "2026-10-26T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:54:39.772457+00
831	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 275, "hora_entrada": "2026-10-26T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:54:39.772457+00
832	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 276, "hora_entrada": "2026-10-26T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
833	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 277, "hora_entrada": "2026-10-26T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 22, "total_recaudado": 395.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:54:39.772457+00
834	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 278, "hora_entrada": "2026-10-26T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:54:39.772457+00
835	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 279, "hora_entrada": "2026-10-26T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:39.772457+00
1385	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 1, "tipo_rango": "hoy"}	\N	2026-11-13 00:25:20.072945+00
836	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:32.461036+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 280, "hora_entrada": "2026-10-26T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:39.772457+00
837	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 281, "hora_entrada": "2026-10-27T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:54:39.772457+00
838	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 282, "hora_entrada": "2026-10-27T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:54:39.772457+00
839	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 283, "hora_entrada": "2026-10-27T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:54:39.772457+00
840	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 284, "hora_entrada": "2026-10-27T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:54:39.772457+00
841	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 285, "hora_entrada": "2026-10-27T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:54:39.772457+00
842	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 286, "hora_entrada": "2026-10-27T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:54:39.772457+00
843	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:38.71979+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 287, "hora_entrada": "2026-10-27T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:39.772457+00
844	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 288, "hora_entrada": "2026-10-28T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:54:39.772457+00
845	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 289, "hora_entrada": "2026-10-28T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:54:39.772457+00
846	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 290, "hora_entrada": "2026-10-28T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 29, "total_recaudado": 520.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:54:39.772457+00
847	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 291, "hora_entrada": "2026-10-28T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:54:39.772457+00
848	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 292, "hora_entrada": "2026-10-28T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 34, "total_recaudado": 610.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:54:39.772457+00
849	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 293, "hora_entrada": "2026-10-28T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:39.772457+00
850	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:44.959069+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 294, "hora_entrada": "2026-10-28T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:39.772457+00
851	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 295, "hora_entrada": "2026-10-29T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:54:39.772457+00
852	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 296, "hora_entrada": "2026-10-29T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:39.772457+00
853	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 297, "hora_entrada": "2026-10-29T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 39, "total_recaudado": 700.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:54:39.772457+00
1394	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 2, "tipo_rango": "hoy"}	\N	2026-11-13 00:28:09.170642+00
854	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 298, "hora_entrada": "2026-10-29T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 31, "total_recaudado": 560.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:54:39.772457+00
855	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 299, "hora_entrada": "2026-10-29T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 46, "total_recaudado": 825.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:54:39.772457+00
856	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 300, "hora_entrada": "2026-10-29T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 27, "total_recaudado": 490.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:54:39.772457+00
857	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:51.238903+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 301, "hora_entrada": "2026-10-29T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:54:39.772457+00
858	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 302, "hora_entrada": "2026-10-30T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:54:39.772457+00
859	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 303, "hora_entrada": "2026-10-30T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:39.772457+00
860	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 304, "hora_entrada": "2026-10-30T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:54:39.772457+00
861	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 305, "hora_entrada": "2026-10-30T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:54:39.772457+00
862	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 306, "hora_entrada": "2026-10-30T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:54:39.772457+00
863	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 307, "hora_entrada": "2026-10-30T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:54:39.772457+00
864	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:44:57.485435+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 308, "hora_entrada": "2026-10-30T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:54:39.772457+00
865	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 309, "hora_entrada": "2026-10-31T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:54:39.772457+00
866	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 310, "hora_entrada": "2026-10-31T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:54:39.772457+00
867	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 311, "hora_entrada": "2026-10-31T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 55, "total_recaudado": 990.00, "cantidad_tarifa_15": 22, "cantidad_tarifa_20": 33}	\N	2026-10-27 04:54:39.772457+00
868	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 312, "hora_entrada": "2026-10-31T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:54:39.772457+00
869	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 313, "hora_entrada": "2026-10-31T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 66, "total_recaudado": 1185.00, "cantidad_tarifa_15": 27, "cantidad_tarifa_20": 39}	\N	2026-10-27 04:54:39.772457+00
870	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 314, "hora_entrada": "2026-10-31T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 39, "total_recaudado": 705.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 24}	\N	2026-10-27 04:54:39.772457+00
871	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-10-27T04:45:03.84132+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 315, "hora_entrada": "2026-10-31T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:39.772457+00
1396	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "bloqueo_test_e2e@playaazul.bo", "intentos_fallidos": 1}	testclient	2026-11-13 00:28:10.439098+00
872	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:41.459361+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 316, "hora_entrada": "2026-10-01T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:54:41.459361+00
873	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:41.459361+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 317, "hora_entrada": "2026-10-01T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:54:41.459361+00
874	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:41.459361+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 318, "hora_entrada": "2026-10-01T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:54:41.459361+00
875	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:41.459361+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 319, "hora_entrada": "2026-10-01T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:54:41.459361+00
876	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:41.459361+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 320, "hora_entrada": "2026-10-01T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 34, "total_recaudado": 610.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:54:41.459361+00
877	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:41.459361+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 321, "hora_entrada": "2026-10-01T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:41.459361+00
878	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:41.459361+00:00", "id_jornada": 15, "id_usuario": 1, "id_registro": 322, "hora_entrada": "2026-10-01T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:41.459361+00
879	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:47.603619+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 323, "hora_entrada": "2026-10-02T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:54:47.603619+00
880	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:47.603619+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 324, "hora_entrada": "2026-10-02T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:54:47.603619+00
881	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:47.603619+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 325, "hora_entrada": "2026-10-02T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 29, "total_recaudado": 520.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:54:47.603619+00
882	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:47.603619+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 326, "hora_entrada": "2026-10-02T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:54:47.603619+00
883	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:47.603619+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 327, "hora_entrada": "2026-10-02T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 34, "total_recaudado": 610.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:54:47.603619+00
884	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:47.603619+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 328, "hora_entrada": "2026-10-02T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:54:47.603619+00
885	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:47.603619+00:00", "id_jornada": 16, "id_usuario": 1, "id_registro": 329, "hora_entrada": "2026-10-02T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:54:47.603619+00
886	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:53.905086+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 330, "hora_entrada": "2026-10-03T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:54:53.905086+00
887	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:53.905086+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 331, "hora_entrada": "2026-10-03T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:54:53.905086+00
888	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:53.905086+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 332, "hora_entrada": "2026-10-03T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 60, "total_recaudado": 1080.00, "cantidad_tarifa_15": 24, "cantidad_tarifa_20": 36}	\N	2026-10-27 04:54:53.905086+00
889	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:53.905086+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 333, "hora_entrada": "2026-10-03T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 48, "total_recaudado": 865.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 29}	\N	2026-10-27 04:54:53.905086+00
1397	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "bloqueo_test_e2e@playaazul.bo", "intentos_fallidos": 2}	testclient	2026-11-13 00:28:11.237912+00
890	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:53.905086+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 334, "hora_entrada": "2026-10-03T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 71, "total_recaudado": 1275.00, "cantidad_tarifa_15": 29, "cantidad_tarifa_20": 42}	\N	2026-10-27 04:54:53.905086+00
891	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:53.905086+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 335, "hora_entrada": "2026-10-03T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 42, "total_recaudado": 760.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:54:53.905086+00
892	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:53.905086+00:00", "id_jornada": 17, "id_usuario": 1, "id_registro": 336, "hora_entrada": "2026-10-03T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 19, "total_recaudado": 350.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:54:53.905086+00
893	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:59.991957+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 337, "hora_entrada": "2026-10-04T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:54:59.991957+00
894	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:59.991957+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 338, "hora_entrada": "2026-10-04T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:54:59.991957+00
895	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:59.991957+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 339, "hora_entrada": "2026-10-04T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 54, "total_recaudado": 970.00, "cantidad_tarifa_15": 22, "cantidad_tarifa_20": 32}	\N	2026-10-27 04:54:59.991957+00
896	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:59.991957+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 340, "hora_entrada": "2026-10-04T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 43, "total_recaudado": 775.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:54:59.991957+00
897	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:59.991957+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 341, "hora_entrada": "2026-10-04T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 64, "total_recaudado": 1150.00, "cantidad_tarifa_15": 26, "cantidad_tarifa_20": 38}	\N	2026-10-27 04:54:59.991957+00
898	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:59.991957+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 342, "hora_entrada": "2026-10-04T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 37, "total_recaudado": 670.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:54:59.991957+00
899	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:54:59.991957+00:00", "id_jornada": 18, "id_usuario": 1, "id_registro": 343, "hora_entrada": "2026-10-04T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 16, "total_recaudado": 295.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:54:59.991957+00
900	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:06.034436+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 344, "hora_entrada": "2026-10-05T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:55:06.034436+00
901	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:06.034436+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 345, "hora_entrada": "2026-10-05T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:55:06.034436+00
902	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:06.034436+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 346, "hora_entrada": "2026-10-05T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:55:06.034436+00
903	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:06.034436+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 347, "hora_entrada": "2026-10-05T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:55:06.034436+00
904	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:06.034436+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 348, "hora_entrada": "2026-10-05T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 41, "total_recaudado": 735.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 24}	\N	2026-10-27 04:55:06.034436+00
905	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:06.034436+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 349, "hora_entrada": "2026-10-05T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 24, "total_recaudado": 435.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:55:06.034436+00
906	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:06.034436+00:00", "id_jornada": 19, "id_usuario": 1, "id_registro": 350, "hora_entrada": "2026-10-05T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:55:06.034436+00
907	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:12.072329+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 351, "hora_entrada": "2026-10-06T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:55:12.072329+00
1398	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "bloqueo_test_e2e@playaazul.bo", "intentos_fallidos": 3}	testclient	2026-11-13 00:28:12.033989+00
908	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:12.072329+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 352, "hora_entrada": "2026-10-06T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 16, "total_recaudado": 290.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:55:12.072329+00
909	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:12.072329+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 353, "hora_entrada": "2026-10-06T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:55:12.072329+00
910	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:12.072329+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 354, "hora_entrada": "2026-10-06T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:55:12.072329+00
911	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:12.072329+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 355, "hora_entrada": "2026-10-06T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:55:12.072329+00
912	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:12.072329+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 356, "hora_entrada": "2026-10-06T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:55:12.072329+00
913	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:12.072329+00:00", "id_jornada": 5, "id_usuario": 1, "id_registro": 357, "hora_entrada": "2026-10-06T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:55:12.072329+00
914	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:18.147531+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 358, "hora_entrada": "2026-10-07T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:55:18.147531+00
915	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:18.147531+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 359, "hora_entrada": "2026-10-07T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:55:18.147531+00
916	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:18.147531+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 360, "hora_entrada": "2026-10-07T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:55:18.147531+00
917	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:18.147531+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 361, "hora_entrada": "2026-10-07T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:55:18.147531+00
918	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:18.147531+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 362, "hora_entrada": "2026-10-07T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 34, "total_recaudado": 610.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:55:18.147531+00
919	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:18.147531+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 363, "hora_entrada": "2026-10-07T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:55:18.147531+00
920	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:18.147531+00:00", "id_jornada": 6, "id_usuario": 1, "id_registro": 364, "hora_entrada": "2026-10-07T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:55:18.147531+00
921	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:24.218396+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 365, "hora_entrada": "2026-10-08T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:55:24.218396+00
922	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:24.218396+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 366, "hora_entrada": "2026-10-08T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:55:24.218396+00
923	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:24.218396+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 367, "hora_entrada": "2026-10-08T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:55:24.218396+00
924	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:24.218396+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 368, "hora_entrada": "2026-10-08T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:55:24.218396+00
925	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:24.218396+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 369, "hora_entrada": "2026-10-08T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:55:24.218396+00
1399	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 2, "tipo_rango": "hoy"}	\N	2026-11-13 00:28:17.728741+00
926	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:24.218396+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 370, "hora_entrada": "2026-10-08T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:55:24.218396+00
927	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:24.218396+00:00", "id_jornada": 20, "id_usuario": 1, "id_registro": 371, "hora_entrada": "2026-10-08T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:55:24.218396+00
928	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:30.301821+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 372, "hora_entrada": "2026-10-09T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:55:30.301821+00
929	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:30.301821+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 373, "hora_entrada": "2026-10-09T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 17, "total_recaudado": 305.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:55:30.301821+00
930	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:30.301821+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 374, "hora_entrada": "2026-10-09T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:55:30.301821+00
931	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:30.301821+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 375, "hora_entrada": "2026-10-09T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:55:30.301821+00
932	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:30.301821+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 376, "hora_entrada": "2026-10-09T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 39, "total_recaudado": 700.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:55:30.301821+00
933	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:30.301821+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 377, "hora_entrada": "2026-10-09T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:55:30.301821+00
934	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:30.301821+00:00", "id_jornada": 21, "id_usuario": 1, "id_registro": 378, "hora_entrada": "2026-10-09T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:55:30.301821+00
935	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:36.417151+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 379, "hora_entrada": "2026-10-10T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:55:36.417151+00
936	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:36.417151+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 380, "hora_entrada": "2026-10-10T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:55:36.417151+00
937	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:36.417151+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 381, "hora_entrada": "2026-10-10T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 62, "total_recaudado": 1115.00, "cantidad_tarifa_15": 25, "cantidad_tarifa_20": 37}	\N	2026-10-27 04:55:36.417151+00
938	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:36.417151+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 382, "hora_entrada": "2026-10-10T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 50, "total_recaudado": 900.00, "cantidad_tarifa_15": 20, "cantidad_tarifa_20": 30}	\N	2026-10-27 04:55:36.417151+00
939	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:36.417151+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 383, "hora_entrada": "2026-10-10T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 74, "total_recaudado": 1330.00, "cantidad_tarifa_15": 30, "cantidad_tarifa_20": 44}	\N	2026-10-27 04:55:36.417151+00
940	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:36.417151+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 384, "hora_entrada": "2026-10-10T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 44, "total_recaudado": 795.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:55:36.417151+00
941	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:36.417151+00:00", "id_jornada": 7, "id_usuario": 1, "id_registro": 385, "hora_entrada": "2026-10-10T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 19, "total_recaudado": 350.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:55:36.417151+00
942	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:42.477687+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 386, "hora_entrada": "2026-10-11T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:55:42.477687+00
943	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:42.477687+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 387, "hora_entrada": "2026-10-11T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:55:42.477687+00
1400	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 2, "tipo_rango": "hoy"}	\N	2026-11-13 00:28:19.199148+00
944	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:42.477687+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 388, "hora_entrada": "2026-10-11T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 65, "total_recaudado": 1170.00, "cantidad_tarifa_15": 26, "cantidad_tarifa_20": 39}	\N	2026-10-27 04:55:42.477687+00
945	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:42.477687+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 389, "hora_entrada": "2026-10-11T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 53, "total_recaudado": 955.00, "cantidad_tarifa_15": 21, "cantidad_tarifa_20": 32}	\N	2026-10-27 04:55:42.477687+00
946	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:42.477687+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 390, "hora_entrada": "2026-10-11T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 78, "total_recaudado": 1400.00, "cantidad_tarifa_15": 32, "cantidad_tarifa_20": 46}	\N	2026-10-27 04:55:42.477687+00
947	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:42.477687+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 391, "hora_entrada": "2026-10-11T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 45, "total_recaudado": 815.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 28}	\N	2026-10-27 04:55:42.477687+00
948	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:42.477687+00:00", "id_jornada": 8, "id_usuario": 1, "id_registro": 392, "hora_entrada": "2026-10-11T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 21, "total_recaudado": 385.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:55:42.477687+00
949	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:48.611169+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 393, "hora_entrada": "2026-10-12T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:55:48.611169+00
950	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:48.611169+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 394, "hora_entrada": "2026-10-12T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:55:48.611169+00
951	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:48.611169+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 395, "hora_entrada": "2026-10-12T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:55:48.611169+00
952	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:48.611169+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 396, "hora_entrada": "2026-10-12T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:55:48.611169+00
953	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:48.611169+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 397, "hora_entrada": "2026-10-12T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:55:48.611169+00
954	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:48.611169+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 398, "hora_entrada": "2026-10-12T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:55:48.611169+00
955	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:48.611169+00:00", "id_jornada": 9, "id_usuario": 1, "id_registro": 399, "hora_entrada": "2026-10-12T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:55:48.611169+00
956	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:54.6174+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 400, "hora_entrada": "2026-10-13T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:55:54.6174+00
957	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:54.6174+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 401, "hora_entrada": "2026-10-13T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:55:54.6174+00
958	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:54.6174+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 402, "hora_entrada": "2026-10-13T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:55:54.6174+00
959	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:54.6174+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 403, "hora_entrada": "2026-10-13T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:55:54.6174+00
960	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:54.6174+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 404, "hora_entrada": "2026-10-13T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:55:54.6174+00
961	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:54.6174+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 405, "hora_entrada": "2026-10-13T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:55:54.6174+00
1419	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794544264745@playaazul.bo", "intentos_fallidos": 2}	127.0.0.1	2026-11-13 00:31:06.962243+00
962	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:55:54.6174+00:00", "id_jornada": 22, "id_usuario": 1, "id_registro": 406, "hora_entrada": "2026-10-13T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:55:54.6174+00
963	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:00.703488+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 407, "hora_entrada": "2026-10-14T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:56:00.703488+00
964	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:00.703488+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 408, "hora_entrada": "2026-10-14T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:56:00.703488+00
965	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:00.703488+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 409, "hora_entrada": "2026-10-14T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:56:00.703488+00
966	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:00.703488+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 410, "hora_entrada": "2026-10-14T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:56:00.703488+00
967	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:00.703488+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 411, "hora_entrada": "2026-10-14T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 44, "total_recaudado": 790.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:56:00.703488+00
968	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:00.703488+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 412, "hora_entrada": "2026-10-14T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:56:00.703488+00
969	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:00.703488+00:00", "id_jornada": 10, "id_usuario": 1, "id_registro": 413, "hora_entrada": "2026-10-14T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:56:00.703488+00
970	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:06.800776+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 414, "hora_entrada": "2026-10-15T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:56:06.800776+00
971	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:06.800776+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 415, "hora_entrada": "2026-10-15T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:56:06.800776+00
972	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:06.800776+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 416, "hora_entrada": "2026-10-15T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 39, "total_recaudado": 700.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:56:06.800776+00
973	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:06.800776+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 417, "hora_entrada": "2026-10-15T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 31, "total_recaudado": 560.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:56:06.800776+00
974	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:06.800776+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 418, "hora_entrada": "2026-10-15T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 47, "total_recaudado": 845.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 28}	\N	2026-10-27 04:56:06.800776+00
975	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:06.800776+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 419, "hora_entrada": "2026-10-15T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 27, "total_recaudado": 490.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:56:06.800776+00
976	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:06.800776+00:00", "id_jornada": 23, "id_usuario": 1, "id_registro": 420, "hora_entrada": "2026-10-15T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:56:06.800776+00
977	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:12.86187+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 421, "hora_entrada": "2026-10-16T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:56:12.86187+00
978	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:12.86187+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 422, "hora_entrada": "2026-10-16T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 17, "total_recaudado": 305.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:56:12.86187+00
979	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:12.86187+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 423, "hora_entrada": "2026-10-16T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:56:12.86187+00
1421	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 08:14:41.757484+00
980	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:12.86187+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 424, "hora_entrada": "2026-10-16T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:56:12.86187+00
981	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:12.86187+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 425, "hora_entrada": "2026-10-16T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:56:12.86187+00
982	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:12.86187+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 426, "hora_entrada": "2026-10-16T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:56:12.86187+00
983	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:12.86187+00:00", "id_jornada": 24, "id_usuario": 1, "id_registro": 427, "hora_entrada": "2026-10-16T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:56:12.86187+00
984	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:18.928063+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 428, "hora_entrada": "2026-10-17T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:56:18.928063+00
985	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:18.928063+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 429, "hora_entrada": "2026-10-17T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:56:18.928063+00
986	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:18.928063+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 430, "hora_entrada": "2026-10-17T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 65, "total_recaudado": 1170.00, "cantidad_tarifa_15": 26, "cantidad_tarifa_20": 39}	\N	2026-10-27 04:56:18.928063+00
987	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:18.928063+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 431, "hora_entrada": "2026-10-17T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 52, "total_recaudado": 935.00, "cantidad_tarifa_15": 21, "cantidad_tarifa_20": 31}	\N	2026-10-27 04:56:18.928063+00
988	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:18.928063+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 432, "hora_entrada": "2026-10-17T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 77, "total_recaudado": 1385.00, "cantidad_tarifa_15": 31, "cantidad_tarifa_20": 46}	\N	2026-10-27 04:56:18.928063+00
989	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:18.928063+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 433, "hora_entrada": "2026-10-17T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 45, "total_recaudado": 815.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 28}	\N	2026-10-27 04:56:18.928063+00
990	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:18.928063+00:00", "id_jornada": 25, "id_usuario": 1, "id_registro": 434, "hora_entrada": "2026-10-17T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 21, "total_recaudado": 385.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:56:18.928063+00
991	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:25.014301+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 435, "hora_entrada": "2026-10-18T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:56:25.014301+00
992	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:25.014301+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 436, "hora_entrada": "2026-10-18T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:56:25.014301+00
993	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:25.014301+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 437, "hora_entrada": "2026-10-18T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 64, "total_recaudado": 1150.00, "cantidad_tarifa_15": 26, "cantidad_tarifa_20": 38}	\N	2026-10-27 04:56:25.014301+00
994	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:25.014301+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 438, "hora_entrada": "2026-10-18T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 52, "total_recaudado": 935.00, "cantidad_tarifa_15": 21, "cantidad_tarifa_20": 31}	\N	2026-10-27 04:56:25.014301+00
995	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:25.014301+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 439, "hora_entrada": "2026-10-18T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 76, "total_recaudado": 1365.00, "cantidad_tarifa_15": 31, "cantidad_tarifa_20": 45}	\N	2026-10-27 04:56:25.014301+00
996	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:25.014301+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 440, "hora_entrada": "2026-10-18T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 45, "total_recaudado": 815.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 28}	\N	2026-10-27 04:56:25.014301+00
997	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:25.014301+00:00", "id_jornada": 11, "id_usuario": 1, "id_registro": 441, "hora_entrada": "2026-10-18T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 21, "total_recaudado": 385.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:56:25.014301+00
1422	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 08:14:43.53957+00
998	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:31.178387+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 442, "hora_entrada": "2026-10-19T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:56:31.178387+00
999	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:31.178387+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 443, "hora_entrada": "2026-10-19T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:56:31.178387+00
1000	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:31.178387+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 444, "hora_entrada": "2026-10-19T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:56:31.178387+00
1001	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:31.178387+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 445, "hora_entrada": "2026-10-19T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:56:31.178387+00
1002	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:31.178387+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 446, "hora_entrada": "2026-10-19T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-10-27 04:56:31.178387+00
1003	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:31.178387+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 447, "hora_entrada": "2026-10-19T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:56:31.178387+00
1004	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:31.178387+00:00", "id_jornada": 26, "id_usuario": 1, "id_registro": 448, "hora_entrada": "2026-10-19T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:56:31.178387+00
1005	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:37.199637+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 449, "hora_entrada": "2026-10-20T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:56:37.199637+00
1006	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:37.199637+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 450, "hora_entrada": "2026-10-20T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:56:37.199637+00
1007	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:37.199637+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 451, "hora_entrada": "2026-10-20T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:56:37.199637+00
1008	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:37.199637+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 452, "hora_entrada": "2026-10-20T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:56:37.199637+00
1009	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:37.199637+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 453, "hora_entrada": "2026-10-20T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 42, "total_recaudado": 755.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 25}	\N	2026-10-27 04:56:37.199637+00
1010	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:37.199637+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 454, "hora_entrada": "2026-10-20T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 24, "total_recaudado": 435.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:56:37.199637+00
1011	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:37.199637+00:00", "id_jornada": 27, "id_usuario": 1, "id_registro": 455, "hora_entrada": "2026-10-20T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:56:37.199637+00
1012	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:43.263926+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 456, "hora_entrada": "2026-10-21T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:56:43.263926+00
1013	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:43.263926+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 457, "hora_entrada": "2026-10-21T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:56:43.263926+00
1014	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:43.263926+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 458, "hora_entrada": "2026-10-21T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 35, "total_recaudado": 630.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:56:43.263926+00
1015	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:43.263926+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 459, "hora_entrada": "2026-10-21T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:56:43.263926+00
1423	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 08:14:44.15831+00
1016	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:43.263926+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 460, "hora_entrada": "2026-10-21T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 42, "total_recaudado": 755.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 25}	\N	2026-10-27 04:56:43.263926+00
1017	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:43.263926+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 461, "hora_entrada": "2026-10-21T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 24, "total_recaudado": 435.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:56:43.263926+00
1018	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:43.263926+00:00", "id_jornada": 12, "id_usuario": 1, "id_registro": 462, "hora_entrada": "2026-10-21T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:56:43.263926+00
1019	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:49.382819+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 463, "hora_entrada": "2026-10-22T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:56:49.382819+00
1020	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:49.382819+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 464, "hora_entrada": "2026-10-22T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 16, "total_recaudado": 290.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:56:49.382819+00
1021	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:49.382819+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 465, "hora_entrada": "2026-10-22T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:56:49.382819+00
1022	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:49.382819+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 466, "hora_entrada": "2026-10-22T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:56:49.382819+00
1023	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:49.382819+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 467, "hora_entrada": "2026-10-22T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:56:49.382819+00
1024	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:49.382819+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 468, "hora_entrada": "2026-10-22T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:56:49.382819+00
1025	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:49.382819+00:00", "id_jornada": 28, "id_usuario": 1, "id_registro": 469, "hora_entrada": "2026-10-22T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:56:49.382819+00
1026	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:55.954149+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 470, "hora_entrada": "2026-10-23T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:56:55.954149+00
1027	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:55.954149+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 471, "hora_entrada": "2026-10-23T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:56:55.954149+00
1028	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:55.954149+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 472, "hora_entrada": "2026-10-23T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 34, "total_recaudado": 610.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:56:55.954149+00
1029	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:55.954149+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 473, "hora_entrada": "2026-10-23T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:56:55.954149+00
1030	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:55.954149+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 474, "hora_entrada": "2026-10-23T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 40, "total_recaudado": 720.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 24}	\N	2026-10-27 04:56:55.954149+00
1031	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:55.954149+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 475, "hora_entrada": "2026-10-23T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:56:55.954149+00
1032	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:56:55.954149+00:00", "id_jornada": 29, "id_usuario": 1, "id_registro": 476, "hora_entrada": "2026-10-23T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:56:55.954149+00
1033	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:02.049107+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 477, "hora_entrada": "2026-10-24T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:57:02.049107+00
1424	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794572124490@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 08:15:25.204676+00
1034	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:02.049107+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 478, "hora_entrada": "2026-10-24T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:57:02.049107+00
1035	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:02.049107+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 479, "hora_entrada": "2026-10-24T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 62, "total_recaudado": 1115.00, "cantidad_tarifa_15": 25, "cantidad_tarifa_20": 37}	\N	2026-10-27 04:57:02.049107+00
1036	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:02.049107+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 480, "hora_entrada": "2026-10-24T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 50, "total_recaudado": 900.00, "cantidad_tarifa_15": 20, "cantidad_tarifa_20": 30}	\N	2026-10-27 04:57:02.049107+00
1037	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:02.049107+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 481, "hora_entrada": "2026-10-24T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 73, "total_recaudado": 1310.00, "cantidad_tarifa_15": 30, "cantidad_tarifa_20": 43}	\N	2026-10-27 04:57:02.049107+00
1038	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:02.049107+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 482, "hora_entrada": "2026-10-24T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 42, "total_recaudado": 760.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:57:02.049107+00
1039	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:02.049107+00:00", "id_jornada": 30, "id_usuario": 1, "id_registro": 483, "hora_entrada": "2026-10-24T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 19, "total_recaudado": 350.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 13}	\N	2026-10-27 04:57:02.049107+00
1040	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:08.113447+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 484, "hora_entrada": "2026-10-25T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:57:08.113447+00
1041	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:08.113447+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 485, "hora_entrada": "2026-10-25T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:57:08.113447+00
1042	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:08.113447+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 486, "hora_entrada": "2026-10-25T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 54, "total_recaudado": 970.00, "cantidad_tarifa_15": 22, "cantidad_tarifa_20": 32}	\N	2026-10-27 04:57:08.113447+00
1043	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:08.113447+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 487, "hora_entrada": "2026-10-25T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 43, "total_recaudado": 775.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:57:08.113447+00
1044	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:08.113447+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 488, "hora_entrada": "2026-10-25T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 64, "total_recaudado": 1150.00, "cantidad_tarifa_15": 26, "cantidad_tarifa_20": 38}	\N	2026-10-27 04:57:08.113447+00
1045	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:08.113447+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 489, "hora_entrada": "2026-10-25T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 37, "total_recaudado": 670.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:57:08.113447+00
1046	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:08.113447+00:00", "id_jornada": 13, "id_usuario": 1, "id_registro": 490, "hora_entrada": "2026-10-25T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 16, "total_recaudado": 295.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:57:08.113447+00
1047	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:14.133877+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 491, "hora_entrada": "2026-10-26T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:57:14.133877+00
1048	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:14.133877+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 492, "hora_entrada": "2026-10-26T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 17, "total_recaudado": 305.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:57:14.133877+00
1049	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:14.133877+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 493, "hora_entrada": "2026-10-26T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:57:14.133877+00
1050	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:14.133877+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 494, "hora_entrada": "2026-10-26T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:57:14.133877+00
1051	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:14.133877+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 495, "hora_entrada": "2026-10-26T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 39, "total_recaudado": 700.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:57:14.133877+00
1425	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794572124490@playaazul.bo", "intentos_fallidos": 2}	127.0.0.1	2026-11-13 08:15:26.49711+00
1052	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:14.133877+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 496, "hora_entrada": "2026-10-26T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:57:14.133877+00
1053	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:14.133877+00:00", "id_jornada": 14, "id_usuario": 1, "id_registro": 497, "hora_entrada": "2026-10-26T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:57:14.133877+00
1054	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:20.206544+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 498, "hora_entrada": "2026-10-27T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:57:20.206544+00
1055	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:20.206544+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 499, "hora_entrada": "2026-10-27T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:57:20.206544+00
1056	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:20.206544+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 500, "hora_entrada": "2026-10-27T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-10-27 04:57:20.206544+00
1057	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:20.206544+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 501, "hora_entrada": "2026-10-27T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:57:20.206544+00
1058	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:20.206544+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 502, "hora_entrada": "2026-10-27T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 44, "total_recaudado": 790.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 26}	\N	2026-10-27 04:57:20.206544+00
1059	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:20.206544+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 503, "hora_entrada": "2026-10-27T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:57:20.206544+00
1060	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:20.206544+00:00", "id_jornada": 31, "id_usuario": 1, "id_registro": 504, "hora_entrada": "2026-10-27T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:57:20.206544+00
1061	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:26.283711+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 505, "hora_entrada": "2026-10-28T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:57:26.283711+00
1062	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:26.283711+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 506, "hora_entrada": "2026-10-28T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-10-27 04:57:26.283711+00
1063	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:26.283711+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 507, "hora_entrada": "2026-10-28T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 29, "total_recaudado": 520.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 17}	\N	2026-10-27 04:57:26.283711+00
1064	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:26.283711+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 508, "hora_entrada": "2026-10-28T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:57:26.283711+00
1065	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:26.283711+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 509, "hora_entrada": "2026-10-28T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 34, "total_recaudado": 610.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 20}	\N	2026-10-27 04:57:26.283711+00
1066	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:26.283711+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 510, "hora_entrada": "2026-10-28T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:57:26.283711+00
1067	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:26.283711+00:00", "id_jornada": 32, "id_usuario": 1, "id_registro": 511, "hora_entrada": "2026-10-28T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:57:26.283711+00
1068	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:32.323993+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 512, "hora_entrada": "2026-10-29T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-10-27 04:57:32.323993+00
1069	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:32.323993+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 513, "hora_entrada": "2026-10-29T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}	\N	2026-10-27 04:57:32.323993+00
1426	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "e2e_lockout_1794572124490@playaazul.bo", "intentos_fallidos": 3}	127.0.0.1	2026-11-13 08:15:27.544559+00
1070	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:32.323993+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 514, "hora_entrada": "2026-10-29T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:57:32.323993+00
1071	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:32.323993+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 515, "hora_entrada": "2026-10-29T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-10-27 04:57:32.323993+00
1072	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:32.323993+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 516, "hora_entrada": "2026-10-29T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-10-27 04:57:32.323993+00
1073	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:32.323993+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 517, "hora_entrada": "2026-10-29T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-10-27 04:57:32.323993+00
1074	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:32.323993+00:00", "id_jornada": 33, "id_usuario": 1, "id_registro": 518, "hora_entrada": "2026-10-29T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 7, "total_recaudado": 130.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 5}	\N	2026-10-27 04:57:32.323993+00
1075	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:38.393177+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 519, "hora_entrada": "2026-10-30T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-10-27 04:57:38.393177+00
1076	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:38.393177+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 520, "hora_entrada": "2026-10-30T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 17, "total_recaudado": 305.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:57:38.393177+00
1077	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:38.393177+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 521, "hora_entrada": "2026-10-30T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-10-27 04:57:38.393177+00
1078	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:38.393177+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 522, "hora_entrada": "2026-10-30T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-10-27 04:57:38.393177+00
1079	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:38.393177+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 523, "hora_entrada": "2026-10-30T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 39, "total_recaudado": 700.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:57:38.393177+00
1080	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:38.393177+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 524, "hora_entrada": "2026-10-30T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-10-27 04:57:38.393177+00
1081	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:38.393177+00:00", "id_jornada": 34, "id_usuario": 1, "id_registro": 525, "hora_entrada": "2026-10-30T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-10-27 04:57:38.393177+00
1082	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:44.429487+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 526, "hora_entrada": "2026-10-31T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-10-27 04:57:44.429487+00
1083	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:44.429487+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 527, "hora_entrada": "2026-10-31T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-10-27 04:57:44.429487+00
1084	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:44.429487+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 528, "hora_entrada": "2026-10-31T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 48, "total_recaudado": 865.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 29}	\N	2026-10-27 04:57:44.429487+00
1085	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:44.429487+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 529, "hora_entrada": "2026-10-31T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-10-27 04:57:44.429487+00
1086	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:44.429487+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 530, "hora_entrada": "2026-10-31T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 57, "total_recaudado": 1025.00, "cantidad_tarifa_15": 23, "cantidad_tarifa_20": 34}	\N	2026-10-27 04:57:44.429487+00
1087	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:44.429487+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 531, "hora_entrada": "2026-10-31T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 34, "total_recaudado": 615.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 21}	\N	2026-10-27 04:57:44.429487+00
1427	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_invalid_1794572129430@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 08:15:29.817537+00
1088	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-10-27T04:57:44.429487+00:00", "id_jornada": 35, "id_usuario": 1, "id_registro": 532, "hora_entrada": "2026-10-31T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 15, "total_recaudado": 275.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 10}	\N	2026-10-27 04:57:44.429487+00
1089	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com"}	127.0.0.1	2026-10-27 02:00:41.954451+00
1090	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-27 02:00:54.023609+00
1091	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-27", "inicio": "2026-10-21", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-27 02:01:18.872033+00
1092	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-27", "inicio": "2026-10-21", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-27 02:01:23.241013+00
1093	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-27", "inicio": "2026-10-21", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-27 02:01:27.265173+00
1094	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-28 18:32:33.1201+00
1095	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-10-22", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-28 18:33:23.544799+00
1096	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-10-22", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-28 18:33:26.947914+00
1097	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-10-22", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-28 18:33:30.583384+00
1098	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-09-29", "registros": 364, "tipo_rango": "mes"}	\N	2026-10-28 18:33:39.094255+00
1099	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-09-29", "registros": 364, "tipo_rango": "mes"}	\N	2026-10-28 18:34:18.539973+00
1100	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-09-29", "registros": 364, "tipo_rango": "mes"}	\N	2026-10-28 18:34:22.143264+00
1101	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-09-29", "registros": 364, "tipo_rango": "mes"}	\N	2026-10-28 18:34:28.878564+00
1102	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_completo_20260929_20261028.pdf", "usuario": "Shakira", "tipo_reporte": "completo"}	\N	2026-10-28 18:34:33.92944+00
1103	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-09-29", "registros": 364, "tipo_rango": "mes"}	\N	2026-10-28 18:34:37.266782+00
1104	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-10-28", "registros": 13, "tipo_rango": "hoy"}	\N	2026-10-28 18:35:52.364009+00
1105	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-10-22", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-28 18:36:46.213143+00
1106	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-10-22", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-28 18:36:49.395499+00
1107	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-10-22", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-28 18:36:52.779146+00
1108	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com"}	127.0.0.1	2026-10-28 18:44:55.624847+00
1109	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-28 18:45:06.773165+00
1110	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-10-22", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-28 18:45:37.834834+00
1111	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-10-22", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-28 18:45:41.109782+00
1112	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-10-22", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-28 18:45:44.384243+00
1113	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-28 18:52:22.9765+00
1114	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-10-22", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-28 18:52:39.083723+00
1115	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-10-22", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-28 18:52:42.601186+00
1116	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-10-22", "registros": 91, "tipo_rango": "semana"}	\N	2026-10-28 18:52:45.855744+00
1117	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-09-29", "registros": 364, "tipo_rango": "mes"}	\N	2026-10-28 18:54:28.283781+00
1118	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-28", "inicio": "2026-09-29", "registros": 364, "tipo_rango": "mes"}	\N	2026-10-28 18:54:39.0715+00
1119	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_completo_20260929_20261028.pdf", "usuario": "Shakira", "tipo_reporte": "completo"}	\N	2026-10-28 18:54:44.487092+00
1120	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-31 06:57:19.980072+00
1121	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-31 09:12:46.032948+00
1122	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-31 09:12:47.040852+00
1123	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-31", "inicio": "2026-10-25", "registros": 149, "tipo_rango": "semana"}	\N	2026-10-31 09:24:32.585745+00
1124	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-31", "inicio": "2026-10-25", "registros": 149, "tipo_rango": "semana"}	\N	2026-10-31 09:24:41.195046+00
1125	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-10-31", "inicio": "2026-10-25", "registros": 149, "tipo_rango": "semana"}	\N	2026-10-31 09:24:41.222696+00
1126	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-31 11:33:52.667705+00
1127	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-10-31 12:16:54.892223+00
1128	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-03 18:13:51.796416+00
1129	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 533, "hora_entrada": "2026-11-03T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-03 22:13:57.276855+00
1428	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 08:16:45.974665+00
1130	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 534, "hora_entrada": "2026-11-03T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-11-03 22:13:57.276855+00
1131	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 535, "hora_entrada": "2026-11-03T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-11-03 22:13:57.276855+00
1132	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 536, "hora_entrada": "2026-11-03T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-11-03 22:13:57.276855+00
1133	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 537, "hora_entrada": "2026-11-03T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-11-03 22:13:57.276855+00
1134	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 538, "hora_entrada": "2026-11-03T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-11-03 22:13:57.276855+00
1135	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 539, "hora_entrada": "2026-11-03T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-11-03 22:13:57.276855+00
1136	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 540, "hora_entrada": "2026-11-03T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-11-03 22:13:57.276855+00
1137	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 541, "hora_entrada": "2026-11-03T16:05:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-11-03 22:13:57.276855+00
1138	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 542, "hora_entrada": "2026-11-03T17:15:00+00:00", "observaciones": "Turno noche / vespertino", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-03 22:13:57.276855+00
1139	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 543, "hora_entrada": "2026-11-03T18:00:00+00:00", "observaciones": "Ingreso 18:00 (6:00 PM)", "total_personas": 3, "total_recaudado": 55.00, "cantidad_tarifa_15": 1, "cantidad_tarifa_20": 2}	\N	2026-11-03 22:13:57.276855+00
1140	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-03 18:31:27.063036+00
1141	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3117.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3112.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-04 08:55:05.165848+00
1142	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-04T04:55:05.357745+00:00", "id_usuario": null, "sigla_origen": "COM", "id_movimiento": 31, "observaciones": "Test unitario de compra", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3117.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-11-04 08:55:05.165848+00
1143	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3115.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3117.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-04 08:55:07.269553+00
1144	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 2.00, "fecha_hora": "2026-11-04T04:55:07.471068+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 32, "observaciones": "Test unitario de dosificación", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3115.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-04 08:55:07.269553+00
1145	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3114.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3115.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-04 08:55:09.316045+00
1146	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-11-04T04:55:09.495868+00:00", "id_usuario": null, "sigla_origen": "MER", "id_movimiento": 33, "observaciones": "Test unitario de merma", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3114.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-04 08:55:09.316045+00
1147	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-11-04", "registros": 1, "tipo_rango": "hoy"}	\N	2026-11-04 04:55:14.314227+00
1148	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-11-04", "registros": 1, "tipo_rango": "hoy"}	\N	2026-11-04 04:55:20.861787+00
1149	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261104_20261104.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-04 04:55:22.517591+00
1150	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 05:06:22.118685+00
1251	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-07T10:27:30.920465+00:00", "id_jornada": 38, "id_usuario": 1, "id_registro": 544, "hora_entrada": "2026-11-07T08:15:00+00:00", "observaciones": "Apertura turno mañana", "total_personas": 3, "total_recaudado": 50.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 1}	\N	2026-11-07 10:27:30.920465+00
1153	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 05:23:23.527646+00
1154	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 05:42:59.226981+00
1155	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 05:42:59.48888+00
1156	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "test@test.com"}	127.0.0.1	2026-11-04 05:43:34.293379+00
1252	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-07T10:27:30.920465+00:00", "id_jornada": 38, "id_usuario": 1, "id_registro": 545, "hora_entrada": "2026-11-07T08:45:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}	\N	2026-11-07 10:27:30.920465+00
1254	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 385.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 390.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 10:41:25.691014+00
1255	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T10:41:25.691014+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 51, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 385.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 10:41:25.691014+00
1257	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 335.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 385.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 11:06:17.600799+00
1258	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 50.00, "fecha_hora": "2026-11-07T11:06:17.600799+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 52, "observaciones": "Salida automática por dosificación parcial: 50.0g (2.5L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 335.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 11:06:17.600799+00
1162	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 06:17:18.993696+00
1163	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 1005.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 1030.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-04 10:18:19.045043+00
1164	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-04T10:18:19.045043+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 40, "observaciones": "Salida automática por dosificación parcial: 25.0g (0.375L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 1005.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-04 10:18:19.045043+00
1165	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 805.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 1005.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-04 10:20:54.076743+00
1166	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 200.00, "fecha_hora": "2026-11-04T10:20:54.076743+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 41, "observaciones": "Salida automática por dosificación parcial: 200.0g (3.0L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 805.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-04 10:20:54.076743+00
1167	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 06:28:43.303+00
1168	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 06:35:58.329752+00
1169	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 800.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 805.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-04 10:36:40.985454+00
1170	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-04T10:36:40.985454+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 42, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.075L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 800.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-04 10:36:40.985454+00
1171	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 600.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 800.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-04 10:38:25.78034+00
1261	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 325.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 330.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 11:13:34.202614+00
1172	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 200.00, "fecha_hora": "2026-11-04T10:38:25.78034+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 43, "observaciones": "Salida automática por dosificación parcial: 200.0g (3.0L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 600.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-04 10:38:25.78034+00
1173	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 06:59:33.442373+00
1174	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 595.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 600.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-04 11:00:36.399532+00
1175	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-04T11:00:36.399532+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 44, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.075L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 595.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-04 11:00:36.399532+00
1176	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 395.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 595.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-04 11:04:40.894086+00
1177	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 200.00, "fecha_hora": "2026-11-04T11:04:40.894086+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 45, "observaciones": "Salida automática por dosificación parcial: 200.0g (3.0L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 395.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-04 11:04:40.894086+00
1178	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 109, "tipo_rango": "semana"}	\N	2026-11-04 15:19:40.562373+00
1179	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 109, "tipo_rango": "semana"}	\N	2026-11-04 15:20:02.936627+00
1180	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261029_20261104.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-04 15:20:05.862249+00
1181	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 15:25:21.100346+00
1182	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 15:35:47.43716+00
1183	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 15:35:47.495258+00
1184	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 15:36:12.734525+00
1185	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 15:36:12.786418+00
1186	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 15:44:57.040931+00
1187	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 15:45:22.788969+00
1188	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 15:45:22.789512+00
1189	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 15:46:50.647475+00
1190	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 15:47:38.418078+00
1191	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261006_20261104.pdf", "usuario": "Shakira", "tipo_reporte": "calidad_agua"}	\N	2026-11-04 15:47:41.488346+00
1192	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 15:53:09.533241+00
1193	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 15:54:26.231265+00
1194	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261006_20261104.pdf", "usuario": "Administrador", "tipo_reporte": "calidad_agua"}	\N	2026-11-04 15:54:29.361919+00
1195	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 15:54:54.597439+00
1196	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261006_20261104.pdf", "usuario": "Administrador", "tipo_reporte": "calidad_agua"}	\N	2026-11-04 15:54:57.822508+00
1197	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 15:56:23.904197+00
1198	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261006_20261104.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-04 15:56:27.018717+00
1199	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 15:57:41.876534+00
1200	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 15:57:47.503793+00
1201	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 15:57:53.035363+00
1202	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 15:59:34.56418+00
1203	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 16:00:00.480144+00
1204	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261006_20261104.pdf", "usuario": "Shakira", "tipo_reporte": "calidad_agua"}	\N	2026-11-04 16:00:03.291152+00
1205	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 17:08:55.800723+00
1206	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 390.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 395.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-04 21:15:52.746026+00
1207	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-04T21:15:52.746026+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 46, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 390.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-04 21:15:52.746026+00
1208	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 17:20:30.741374+00
1209	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 17:20:46.483513+00
1210	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 17:20:46.51376+00
1211	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 17:20:46.564957+00
1212	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 17:22:55.403296+00
1213	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261006_20261104.pdf", "usuario": "Shakira", "tipo_reporte": "calidad_agua"}	\N	2026-11-04 17:22:57.168471+00
1214	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 17:25:43.485927+00
1215	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 17:25:44.852903+00
1216	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-11-04", "registros": 10, "tipo_rango": "hoy"}	\N	2026-11-04 17:25:52.11708+00
1217	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 17:26:09.907621+00
1218	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 17:26:17.985288+00
1219	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 17:26:56.057534+00
1220	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 17:27:13.589946+00
1221	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 17:28:19.45397+00
1222	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 17:28:34.624452+00
1223	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 17:28:34.860528+00
1224	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 17:28:47.959385+00
1225	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 17:34:51.587929+00
1226	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 17:34:55.123757+00
1227	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-29", "registros": 118, "tipo_rango": "semana"}	\N	2026-11-04 17:34:59.202671+00
1228	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 17:35:17.896469+00
1229	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-10-06", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-04 17:37:12.245902+00
1230	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261006_20261104.pdf", "usuario": "Shakira", "tipo_reporte": "calidad_agua"}	\N	2026-11-04 17:37:14.135958+00
1231	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3089.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3114.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-04 21:39:08.26657+00
1232	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-04T21:39:08.26657+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 47, "observaciones": "Salida automática por dosificación parcial: 25.0g (2.5L)", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3089.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-04 21:39:08.26657+00
1233	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 17:56:04.113594+00
1234	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-04 18:07:18.760874+00
1235	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3094.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3089.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-04 23:04:28.425632+00
1236	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-04T19:04:28.682972+00:00", "id_usuario": null, "sigla_origen": "COM", "id_movimiento": 48, "observaciones": "Test unitario de compra", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3094.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-11-04 23:04:28.425632+00
1237	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3092.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3094.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-04 23:04:30.402148+00
1238	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 2.00, "fecha_hora": "2026-11-04T19:04:30.653137+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 49, "observaciones": "Test unitario de dosificación", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3092.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-04 23:04:30.402148+00
1241	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-11-04", "registros": 11, "tipo_rango": "hoy"}	\N	2026-11-04 19:04:37.447602+00
1242	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-04", "inicio": "2026-11-04", "registros": 11, "tipo_rango": "hoy"}	\N	2026-11-04 19:04:44.383795+00
1239	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3091.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3092.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-04 23:04:32.423376+00
1240	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-11-04T19:04:32.678697+00:00", "id_usuario": null, "sigla_origen": "MER", "id_movimiento": 50, "observaciones": "Test unitario de merma", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3091.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-04 23:04:32.423376+00
1243	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261104_20261104.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-04 19:04:46.012636+00
1253	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-07 06:28:49.993979+00
1256	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-07 07:02:29.700994+00
1259	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 330.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 335.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 11:12:51.407448+00
1260	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T11:12:51.407448+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 53, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 330.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 11:12:51.407448+00
1262	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T11:13:34.202614+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 54, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 325.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 11:13:34.202614+00
1263	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 320.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 325.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 11:16:22.648655+00
1264	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T11:16:22.648655+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 55, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 320.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 11:16:22.648655+00
1266	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 270.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 320.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 11:39:26.246575+00
1267	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 50.00, "fecha_hora": "2026-11-07T11:39:26.246575+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 56, "observaciones": "Salida automática por dosificación parcial: 50.0g (2.5L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 270.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 11:39:26.246575+00
1268	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 220.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 270.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 11:40:15.579318+00
1269	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 50.00, "fecha_hora": "2026-11-07T11:40:15.579318+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 57, "observaciones": "Salida automática por dosificación parcial: 50.0g (2.5L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 220.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 11:40:15.579318+00
1270	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 120.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 220.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 11:41:19.814885+00
1271	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 100.00, "fecha_hora": "2026-11-07T11:41:19.814885+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 58, "observaciones": "Salida automática por dosificación parcial: 100.0g (5.0L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 120.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 11:41:19.814885+00
1272	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 20.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 120.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 11:42:45.321468+00
1273	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 100.00, "fecha_hora": "2026-11-07T11:42:45.321468+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 59, "observaciones": "Salida automática por dosificación parcial: 100.0g (5.0L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 20.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 11:42:45.321468+00
1429	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 08:16:47.921372+00
1274	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 15.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 20.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 11:46:44.053087+00
1275	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T11:46:44.053087+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 60, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 15.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 11:46:44.053087+00
1276	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 15.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 11:50:00.188252+00
1277	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 50.00, "fecha_hora": "2026-11-07T11:50:00.188252+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 61, "observaciones": "Salida automática por dosificación parcial: 50.0g (2.5L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 11:50:00.188252+00
1278	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 11:50:51.85743+00
1279	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 50.00, "fecha_hora": "2026-11-07T11:50:51.85743+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 62, "observaciones": "Salida automática por dosificación parcial: 50.0g (2.5L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 11:50:51.85743+00
1280	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3066.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3091.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-07 11:52:02.650273+00
1281	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-07T11:52:02.650273+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 63, "observaciones": "Salida automática por dosificación parcial: 25.0g (2.5L)", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3066.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 11:52:02.650273+00
1283	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 13:32:32.179222+00
1284	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T13:32:32.179222+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 64, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 13:32:32.179222+00
1286	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 13:43:52.866216+00
1287	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-07T13:43:52.866216+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 65, "observaciones": "Salida automática por dosificación parcial: 25.0g (1.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 13:43:52.866216+00
1288	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 13:44:18.317143+00
1289	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T13:44:18.317143+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 66, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 13:44:18.317143+00
1290	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 13:44:54.429202+00
1291	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-07T13:44:54.429202+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 67, "observaciones": "Salida automática por dosificación parcial: 25.0g (1.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 13:44:54.429202+00
1430	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 08:16:48.573434+00
1292	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 13:45:24.786221+00
1293	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T13:45:24.786221+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 68, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 13:45:24.786221+00
1294	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 13:45:56.208693+00
1295	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 50.00, "fecha_hora": "2026-11-07T13:45:56.208693+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 69, "observaciones": "Salida automática por dosificación parcial: 50.0g (2.5L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 13:45:56.208693+00
1298	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 13:46:54.259458+00
1299	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 100.00, "fecha_hora": "2026-11-07T13:46:54.259458+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 71, "observaciones": "Salida automática por dosificación parcial: 100.0g (5.0L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 13:46:54.259458+00
1300	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3041.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3066.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-07 13:47:19.109381+00
1301	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-07T13:47:19.109381+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 72, "observaciones": "Salida automática por dosificación parcial: 25.0g (2.5L)", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3041.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 13:47:19.109381+00
1302	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-07", "inicio": "2026-11-01", "registros": 25, "tipo_rango": "semana"}	\N	2026-11-07 09:55:07.943862+00
1296	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 13:46:42.490952+00
1297	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T13:46:42.490952+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 70, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 13:46:42.490952+00
1303	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-07", "inicio": "2026-11-01", "registros": 25, "tipo_rango": "semana"}	\N	2026-11-07 09:55:09.831601+00
1307	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_completo_20261009_20261107.pdf", "usuario": "Shakira", "tipo_reporte": "completo"}	\N	2026-11-07 09:56:32.129092+00
1309	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 14:10:41.35282+00
1310	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T14:10:41.35282+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 73, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 14:10:41.35282+00
1313	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 14:11:15.644307+00
1314	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T14:11:15.644307+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 75, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 14:11:15.644307+00
1315	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 14:11:56.791446+00
1316	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T14:11:56.791446+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 76, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 14:11:56.791446+00
1321	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-07 10:44:07.782342+00
1336	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9935.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9940.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 15:07:47.91331+00
1337	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T15:07:47.91331+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 85, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9935.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 15:07:47.91331+00
1311	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 14:10:56.189636+00
1312	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T14:10:56.189636+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 74, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 14:10:56.189636+00
1317	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 14:21:55.447588+00
1318	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T14:21:55.447588+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 77, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 14:21:55.447588+00
1319	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 14:32:29.680652+00
1320	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T14:32:29.680652+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 78, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 14:32:29.680652+00
1322	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-07 10:49:26.641503+00
1323	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 14:50:25.269439+00
1324	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T14:50:25.269439+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 79, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 0.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 14:50:25.269439+00
1325	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-07 11:03:43.536783+00
1326	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 10000.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 0.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 15:04:13.939598+00
1327	1	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 10000.00, "fecha_hora": "2026-11-07T11:04:16.110061+00:00", "id_usuario": 1, "sigla_origen": "COM", "id_movimiento": 80, "observaciones": "Ingreso por compra de insumos", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 10000.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-11-07 15:04:13.939598+00
1328	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9950.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 10000.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 15:05:09.368387+00
1329	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 50.00, "fecha_hora": "2026-11-07T15:05:09.368387+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 81, "observaciones": "Salida automática por dosificación parcial: 50.0g (2.5L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9950.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 15:05:09.368387+00
1330	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9945.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9950.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 15:05:50.125351+00
1331	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T15:05:50.125351+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 82, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9945.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 15:05:50.125351+00
1332	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9940.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9945.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 15:06:15.094337+00
1431	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794572247769@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 08:17:28.269142+00
1333	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-07T15:06:15.094337+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 83, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9940.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 15:06:15.094337+00
1338	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9922.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9935.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-07 15:13:15.028654+00
1339	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 13.00, "fecha_hora": "2026-11-07T15:13:15.028654+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 86, "observaciones": "Salida automática por dosificación parcial: 13.0g (0.65L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9922.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 15:13:15.028654+00
1334	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3017.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3041.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-07 15:06:53.619565+00
1335	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 24.00, "fecha_hora": "2026-11-07T15:06:53.619565+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 84, "observaciones": "Salida automática por dosificación parcial: 24.0g (2.4L)", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3017.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 15:06:53.619565+00
1340	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-07 11:26:32.699326+00
1341	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1925.00, "stock_minimo": 10.00, "unidad_medida": "g"}, "anterior": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1950.00, "stock_minimo": 10.00, "unidad_medida": "g"}}	\N	2026-11-07 15:29:01.627828+00
1342	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-07T15:29:01.627828+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 87, "observaciones": "Salida automática por dosificación final: 25.0g (1.25L)", "sigla_quimico": "ALU", "id_dosificacion": null, "stock_resultante": 1925.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 15:29:01.627828+00
1343	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-07 11:37:49.420441+00
1344	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1900.00, "stock_minimo": 10.00, "unidad_medida": "g"}, "anterior": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1925.00, "stock_minimo": 10.00, "unidad_medida": "g"}}	\N	2026-11-07 15:45:25.18435+00
1345	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-07T15:45:25.18435+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 88, "observaciones": "Salida automática por dosificación final: 25.0g (1.25L)", "sigla_quimico": "ALU", "id_dosificacion": null, "stock_resultante": 1900.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 15:45:25.18435+00
1346	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1875.00, "stock_minimo": 10.00, "unidad_medida": "g"}, "anterior": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1900.00, "stock_minimo": 10.00, "unidad_medida": "g"}}	\N	2026-11-07 15:45:44.748207+00
1347	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-07T15:45:44.748207+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 89, "observaciones": "Salida automática por dosificación final: 25.0g (1.25L)", "sigla_quimico": "ALU", "id_dosificacion": null, "stock_resultante": 1875.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 15:45:44.748207+00
1348	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1850.00, "stock_minimo": 10.00, "unidad_medida": "g"}, "anterior": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1875.00, "stock_minimo": 10.00, "unidad_medida": "g"}}	\N	2026-11-07 15:46:28.676022+00
1349	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-07T15:46:28.676022+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 90, "observaciones": "Salida automática por dosificación final: 25.0g (1.25L)", "sigla_quimico": "ALU", "id_dosificacion": null, "stock_resultante": 1850.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 15:46:28.676022+00
1350	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-07 11:53:51.802814+00
1351	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1825.00, "stock_minimo": 10.00, "unidad_medida": "g"}, "anterior": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1850.00, "stock_minimo": 10.00, "unidad_medida": "g"}}	\N	2026-11-07 16:00:51.137545+00
1352	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-07T16:00:51.137545+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 91, "observaciones": "Salida automática por dosificación final: 25.0g (1.25L)", "sigla_quimico": "ALU", "id_dosificacion": null, "stock_resultante": 1825.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-07 16:00:51.137545+00
1357	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$mXHJ2xEbolbJgbe6crA1EOUI6QD.NayCoJkqEkyyaRWo7NRFcs.Zq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": true}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$T8P0RkbPZnhz9918iCg0UObW5QOnQ8iOWq0fFNbf0FbJUcteKL7eK", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}}	\N	2026-11-13 03:18:03.840144+00
1391	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3021.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3022.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-13 04:28:03.78433+00
1432	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794572247769@playaazul.bo", "intentos_fallidos": 2}	127.0.0.1	2026-11-13 08:17:29.837548+00
1359	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$mXHJ2xEbolbJgbe6crA1EOUI6QD.NayCoJkqEkyyaRWo7NRFcs.Zq", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": true}}	\N	2026-11-13 03:26:22.495784+00
1360	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1800.00, "stock_minimo": 10.00, "unidad_medida": "g"}, "anterior": {"sigla": "ALU", "activo": true, "nombre": "Sulfato de Aluminio", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 2, "stock_actual": 1825.00, "stock_minimo": 10.00, "unidad_medida": "g"}}	\N	2026-11-13 03:26:36.352436+00
1361	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-13T03:26:36.352436+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 92, "observaciones": "Salida automática por dosificación final: 25.0g (1.25L)", "sigla_quimico": "ALU", "id_dosificacion": null, "stock_resultante": 1800.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-13 03:26:36.352436+00
1362	14	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "oroscoshakira43@gmail.com"}	127.0.0.1	2026-11-12 23:28:15.597219+00
1363	14	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "oroscoshakira43@gmail.com"}	127.0.0.1	2026-11-12 23:28:22.127026+00
1364	14	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "oroscoshakira43@gmail.com"}	127.0.0.1	2026-11-12 23:28:35.80292+00
1365	14	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "oroscoshakira43@gmail.com"}	127.0.0.1	2026-11-12 23:28:52.204061+00
1366	14	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "oroscoshakira43@gmail.com"}	127.0.0.1	2026-11-12 23:29:18.86833+00
1378	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3022.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3017.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-13 04:25:12.339652+00
1379	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-13T00:25:14.620385+00:00", "id_usuario": null, "sigla_origen": "COM", "id_movimiento": 93, "observaciones": "Test unitario de compra", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3022.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-11-13 04:25:12.339652+00
1380	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3020.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3022.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-13 04:25:13.154783+00
1381	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 2.00, "fecha_hora": "2026-11-13T00:25:15.409714+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 94, "observaciones": "Test unitario de dosificación", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3020.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-13 04:25:13.154783+00
1382	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3019.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3020.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-13 04:25:13.941712+00
1383	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-11-13T00:25:16.203681+00:00", "id_usuario": null, "sigla_origen": "MER", "id_movimiento": 95, "observaciones": "Test unitario de merma", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3019.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-13 04:25:13.941712+00
1386	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 00:25:20.603005+00
1387	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3024.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3019.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-13 04:28:02.182374+00
1388	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-13T00:28:04.455735+00:00", "id_usuario": null, "sigla_origen": "COM", "id_movimiento": 96, "observaciones": "Test unitario de compra", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3024.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-11-13 04:28:02.182374+00
1389	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3022.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3024.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-13 04:28:02.98527+00
1390	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 2.00, "fecha_hora": "2026-11-13T00:28:05.253714+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 97, "observaciones": "Test unitario de dosificación", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3022.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-13 04:28:02.98527+00
1393	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 2, "tipo_rango": "hoy"}	\N	2026-11-13 00:28:07.1474+00
1392	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-11-13T00:28:06.05487+00:00", "id_usuario": null, "sigla_origen": "MER", "id_movimiento": 98, "observaciones": "Test unitario de merma", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3021.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-13 04:28:03.78433+00
1395	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 00:28:09.724799+00
1401	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 00:28:19.747283+00
1408	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 00:29:19.045629+00
1409	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 00:29:21.080021+00
1411	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "bloqueo_test_e2e@playaazul.bo", "intentos_fallidos": 1}	testclient	2026-11-13 00:29:22.333481+00
1412	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "bloqueo_test_e2e@playaazul.bo", "intentos_fallidos": 2}	testclient	2026-11-13 00:29:23.163342+00
1413	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "bloqueo_test_e2e@playaazul.bo", "intentos_fallidos": 3}	testclient	2026-11-13 00:29:23.967647+00
1414	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 00:29:29.549171+00
1415	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 00:29:31.04244+00
1417	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_invalid_1794544261835@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 00:31:03.161253+00
1418	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794544264745@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 00:31:05.172104+00
1402	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3026.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3021.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-13 04:29:14.153352+00
1403	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-13T00:29:16.418797+00:00", "id_usuario": null, "sigla_origen": "COM", "id_movimiento": 99, "observaciones": "Test unitario de compra", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3026.00, "sigla_tipo_movimiento": "ENT"}	\N	2026-11-13 04:29:14.153352+00
1404	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3024.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3026.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-13 04:29:14.942281+00
1405	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 2.00, "fecha_hora": "2026-11-13T00:29:17.201381+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 100, "observaciones": "Test unitario de dosificación", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3024.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-13 04:29:14.942281+00
1406	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3023.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 3024.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-11-13 04:29:15.722277+00
1407	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 1.00, "fecha_hora": "2026-11-13T00:29:17.986212+00:00", "id_usuario": null, "sigla_origen": "MER", "id_movimiento": 101, "observaciones": "Test unitario de merma", "sigla_quimico": "CLO", "id_dosificacion": null, "stock_resultante": 3023.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-13 04:29:15.722277+00
1410	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 00:29:21.661062+00
1416	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 00:29:31.663775+00
1420	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "e2e_lockout_1794544264745@playaazul.bo", "intentos_fallidos": 3}	127.0.0.1	2026-11-13 00:31:07.03002+00
1433	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "e2e_lockout_1794572247769@playaazul.bo", "intentos_fallidos": 3}	127.0.0.1	2026-11-13 08:17:30.749988+00
1434	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_invalid_1794572252058@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 08:17:32.435742+00
1435	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_invalid_1794572364539@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 08:19:26.939983+00
1436	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794572368654@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 08:19:29.127082+00
1437	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794572368654@playaazul.bo", "intentos_fallidos": 2}	127.0.0.1	2026-11-13 08:19:30.859455+00
1438	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "e2e_lockout_1794572368654@playaazul.bo", "intentos_fallidos": 3}	127.0.0.1	2026-11-13 08:19:30.966194+00
1439	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 08:20:51.736989+00
1440	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 08:20:53.376428+00
1441	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 08:20:53.946945+00
1442	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_invalid_1794578293668@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 09:58:16.272969+00
1443	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794578298093@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 09:58:18.492154+00
1444	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794578298093@playaazul.bo", "intentos_fallidos": 2}	127.0.0.1	2026-11-13 09:58:20.284867+00
1445	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "e2e_lockout_1794578298093@playaazul.bo", "intentos_fallidos": 3}	127.0.0.1	2026-11-13 09:58:20.373478+00
1446	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 09:59:37.163205+00
1447	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 09:59:38.728503+00
1448	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 09:59:39.289808+00
1449	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_invalid_1794578430913@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 10:00:33.019377+00
1450	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794578436135@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 10:00:36.513504+00
1451	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794578436135@playaazul.bo", "intentos_fallidos": 2}	127.0.0.1	2026-11-13 10:00:38.275892+00
1452	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "e2e_lockout_1794578436135@playaazul.bo", "intentos_fallidos": 3}	127.0.0.1	2026-11-13 10:00:38.439503+00
1453	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 10:02:15.308449+00
1454	14	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "oroscoshakira43@gmail.com", "intentos_fallidos": 1}	testclient	2026-11-13 10:39:23.814063+00
1457	14	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "oroscoshakira43@gmail.com", "intentos_fallidos": 1}	testclient	2026-11-13 10:42:05.044181+00
1458	14	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "oroscoshakira43@gmail.com", "intentos_fallidos": 2}	testclient	2026-11-13 10:42:06.079966+00
1459	14	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "oroscoshakira43@gmail.com", "intentos_fallidos": 3}	testclient	2026-11-13 10:42:07.09548+00
1460	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	testclient	2026-11-13 10:42:08.811128+00
1462	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 10:42:32.491713+00
1463	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 10:42:34.0095+00
1464	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_invalid_1794580953091@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 10:42:34.198331+00
1465	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 10:42:34.549032+00
1466	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	testclient	2026-11-13 10:42:35.529925+00
1467	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794580955627@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 10:42:35.967898+00
1473	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 10:43:18.360786+00
1468	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "e2e_lockout_1794580955627@playaazul.bo", "intentos_fallidos": 2}	127.0.0.1	2026-11-13 10:42:36.918782+00
1469	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "e2e_lockout_1794580955627@playaazul.bo", "intentos_fallidos": 3}	127.0.0.1	2026-11-13 10:42:37.876605+00
1470	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 10:42:39.248122+00
1471	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 10:43:16.715428+00
1472	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 10:43:17.814537+00
1475	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_invalido_1794595053692@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 14:37:34.05581+00
1476	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_intentos_1794595054778@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 14:37:35.044847+00
1477	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_bloqueo_1794595056419@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 14:37:36.774903+00
1478	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_bloqueo_1794595056419@playaazul.bo", "intentos_fallidos": 2}	127.0.0.1	2026-11-13 14:37:38.474015+00
1479	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "it1_bloqueo_1794595056419@playaazul.bo", "intentos_fallidos": 3}	127.0.0.1	2026-11-13 14:37:38.567527+00
1481	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 14:37:49.09046+00
1482	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-07", "registros": 6, "tipo_rango": "semana"}	\N	2026-11-13 14:37:53.68231+00
1483	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 14:37:57.346296+00
1484	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 14:37:57.877026+00
1486	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 14:38:19.74536+00
1487	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 14:38:58.680771+00
1488	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_invalido_1794595139918@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 14:39:01.062837+00
1489	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_intentos_1794595142056@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 14:39:02.336962+00
1490	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_bloqueo_1794595143675@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 14:39:04.04026+00
1491	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_bloqueo_1794595143675@playaazul.bo", "intentos_fallidos": 2}	127.0.0.1	2026-11-13 14:39:04.959698+00
1497	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 14:39:19.637412+00
1498	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 14:39:40.965776+00
1480	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 14:37:40.537484+00
1485	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 14:38:19.1913+00
1492	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "it1_bloqueo_1794595143675@playaazul.bo", "intentos_fallidos": 3}	127.0.0.1	2026-11-13 14:39:05.816215+00
1493	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 14:39:07.743115+00
1494	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 14:39:10.093424+00
1495	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-07", "registros": 6, "tipo_rango": "semana"}	\N	2026-11-13 14:39:15.766042+00
1496	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 14:39:19.072791+00
1499	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 14:39:41.513338+00
1500	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 14:52:14.176497+00
1501	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_invalido_1794595935790@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 14:52:16.234212+00
1502	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_intentos_1794595937394@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 14:52:17.673493+00
1503	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_bloqueo_1794595939047@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 14:52:19.439652+00
1504	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_bloqueo_1794595939047@playaazul.bo", "intentos_fallidos": 2}	127.0.0.1	2026-11-13 14:52:21.756359+00
1505	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "it1_bloqueo_1794595939047@playaazul.bo", "intentos_fallidos": 3}	127.0.0.1	2026-11-13 14:52:21.787705+00
1506	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 14:52:23.68703+00
1507	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 14:52:26.281535+00
1508	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-07", "registros": 6, "tipo_rango": "semana"}	\N	2026-11-13 14:52:31.761741+00
1509	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 14:52:35.225251+00
1510	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 14:52:35.822234+00
1511	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 14:53:02.205+00
1512	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 14:53:02.81574+00
1513	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 17:13:23.718965+00
1514	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_invalido_1794604405503@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 17:13:25.897105+00
1515	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_intentos_1794604406756@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 17:13:27.036277+00
1516	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_bloqueo_1794604408698@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 17:13:29.082834+00
1517	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_bloqueo_1794604408698@playaazul.bo", "intentos_fallidos": 2}	127.0.0.1	2026-11-13 17:13:30.937024+00
1518	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "it1_bloqueo_1794604408698@playaazul.bo", "intentos_fallidos": 3}	127.0.0.1	2026-11-13 17:13:30.961159+00
1519	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 17:13:33.322038+00
1520	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 17:13:36.371456+00
1521	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-07", "registros": 6, "tipo_rango": "semana"}	\N	2026-11-13 17:13:44.179494+00
1522	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 17:13:48.738318+00
1523	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 17:13:49.463254+00
1524	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-13", "inicio": "2026-11-13", "registros": 3, "tipo_rango": "hoy"}	\N	2026-11-13 17:14:17.437051+00
1525	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261113_20261113.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-13 17:14:18.013748+00
1526	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 20:49:30.75702+00
1527	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_invalido_1794617372883@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 20:49:33.42565+00
1528	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_intentos_1794617375507@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 20:49:35.977601+00
1529	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 20:49:37.89966+00
1530	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_bloqueo_1794617382672@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 20:49:43.14434+00
1531	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_bloqueo_1794617382672@playaazul.bo", "intentos_fallidos": 2}	127.0.0.1	2026-11-13 20:49:45.50041+00
1532	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "it1_bloqueo_1794617382672@playaazul.bo", "intentos_fallidos": 3}	127.0.0.1	2026-11-13 20:49:45.658633+00
1533	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 20:49:52.667629+00
1534	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 546, "hora_entrada": "2026-11-13T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-14 03:51:13.156629+00
1535	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 547, "hora_entrada": "2026-11-13T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-11-14 03:51:13.156629+00
1536	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 548, "hora_entrada": "2026-11-13T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-11-14 03:51:13.156629+00
1537	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 549, "hora_entrada": "2026-11-13T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-11-14 03:51:13.156629+00
1538	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 550, "hora_entrada": "2026-11-13T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-11-14 03:51:13.156629+00
1539	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 551, "hora_entrada": "2026-11-13T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-11-14 03:51:13.156629+00
1540	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 552, "hora_entrada": "2026-11-13T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-11-14 03:51:13.156629+00
1541	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 553, "hora_entrada": "2026-11-13T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-11-14 03:51:13.156629+00
1542	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 554, "hora_entrada": "2026-11-13T16:05:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-11-14 03:51:13.156629+00
1543	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 555, "hora_entrada": "2026-11-13T17:15:00+00:00", "observaciones": "Turno noche / vespertino", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-14 03:51:13.156629+00
1544	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 556, "hora_entrada": "2026-11-13T18:00:00+00:00", "observaciones": "Ingreso 18:00 (6:00 PM)", "total_personas": 3, "total_recaudado": 55.00, "cantidad_tarifa_15": 1, "cantidad_tarifa_20": 2}	\N	2026-11-14 03:51:13.156629+00
1545	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com", "intentos_fallidos": 1}	127.0.0.1	2026-11-13 23:55:01.616643+00
1546	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-13 23:55:14.894756+00
1547	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-14 08:07:50.957491+00
1548	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-14 12:20:31.841979+00
1549	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_invalido_1794673233473@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-14 12:20:33.843986+00
1550	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_intentos_1794673235048@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-14 12:20:35.406297+00
1551	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-14 12:20:36.848478+00
1552	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_bloqueo_1794673239672@playaazul.bo", "intentos_fallidos": 1}	127.0.0.1	2026-11-14 12:20:40.025607+00
1553	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "it1_bloqueo_1794673239672@playaazul.bo", "intentos_fallidos": 2}	127.0.0.1	2026-11-14 12:20:41.728146+00
1554	\N	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "it1_bloqueo_1794673239672@playaazul.bo", "intentos_fallidos": 3}	127.0.0.1	2026-11-14 12:20:41.764287+00
1555	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-14 12:20:46.643382+00
1556	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-14", "inicio": "2026-11-08", "registros": 11, "tipo_rango": "semana"}	\N	2026-11-14 12:20:53.190111+00
1557	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-14", "inicio": "2026-11-14", "registros": 0, "tipo_rango": "hoy"}	\N	2026-11-14 12:20:57.84727+00
1558	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261114_20261114.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-14 12:20:58.379511+00
1559	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-14", "inicio": "2026-11-14", "registros": 0, "tipo_rango": "hoy"}	\N	2026-11-14 12:21:25.657526+00
1560	\N	Reportes	EXPORTAR_PDF	reporte_pdf	{"archivo": "reporte_calidad_agua_20261114_20261114.pdf", "usuario": "Administrador del Sistema", "tipo_reporte": "calidad_agua"}	\N	2026-11-14 12:21:26.285632+00
1561	14	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "oroscoshakira43@gmail.com", "intentos_fallidos": 1}	127.0.0.1	2026-11-14 20:39:34.259919+00
1562	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-14 20:41:30.620609+00
1563	14	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "oroscoshakira43@gmail.com", "intentos_fallidos": 2}	127.0.0.1	2026-11-14 20:45:08.245832+00
1564	14	Autenticación	LOGIN_BLOCKED	usuario	{"motivo": "Bloqueo temporal (5 min) tras 3 intentos fallidos", "correo_intentado": "oroscoshakira43@gmail.com", "intentos_fallidos": 3}	127.0.0.1	2026-11-14 20:45:13.878245+00
1565	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-14 20:47:41.26156+00
1566	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-14 21:04:33.584074+00
1567	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-14 21:17:09.631848+00
1568	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}}	\N	2026-11-15 01:17:16.88073+00
1569	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-14 21:17:49.228325+00
1570	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$8nzP8c0TjQ6rnWpNzNr07uQDidYT0BEH4y2JKuEXn0RuxKQg5OxPS", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-15T01:27:49.645366+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-15 01:17:49.501482+00
1571	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-14 22:25:56.697203+00
1572	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$cLV7QX4c7/xwUnf6D9nZk.pHD21cjurs6Ss3TXO9clIvMze8ifHoO", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-15T02:35:57.025412+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$8nzP8c0TjQ6rnWpNzNr07uQDidYT0BEH4y2JKuEXn0RuxKQg5OxPS", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-15T01:27:49.645366+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-15 02:25:56.462046+00
1573	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-14 22:26:00.031795+00
1574	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$GDjZTmbq/M1P0kdMR57zdu3JuIb6UX7ecxtVvaxFL0nb3CRMtJz8q", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-15T02:36:00.434134+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$cLV7QX4c7/xwUnf6D9nZk.pHD21cjurs6Ss3TXO9clIvMze8ifHoO", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-15T02:35:57.025412+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-15 02:25:59.488956+00
1575	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$GDjZTmbq/M1P0kdMR57zdu3JuIb6UX7ecxtVvaxFL0nb3CRMtJz8q", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-15T02:36:00.434134+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-15 02:26:25.231534+00
1577	14	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "oroscoshakira43@gmail.com", "sigla_rol": "CAJ"}	127.0.0.1	2026-11-14 22:29:46.804723+00
1579	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-14 22:31:27.875514+00
1585	5	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "ayanaog2005@gmail.com", "sigla_rol": "OPE"}	127.0.0.1	2026-11-14 22:34:15.826309+00
1798	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-21", "inicio": "2026-11-15", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-21 00:03:38.452933+00
1576	14	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "oroscoshakira43@gmail.com", "nombre": "Ayana", "password": "$2b$12$XMWm/P0nlIsQ6aeHLP8gNupGgRwIuCsWgdT08B2AIJjRna1EHKzpK", "sigla_rol": "CAJ", "id_usuario": 14, "fecha_registro": "2026-09-12T16:54:10.804494+00:00", "codigo_2fa_hash": null, "nombre_completo": null, "primer_apellido": "Gutierrez", "segundo_apellido": "Saavedra", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": true}, "anterior": {"activo": true, "correo": "oroscoshakira43@gmail.com", "nombre": "Ayana", "password": "$2b$12$orlJmEXc72oqr4Ztj/kwYeUccOqJU48C3u7iCCtgp6QwSNaI/EsZG", "sigla_rol": "CAJ", "id_usuario": 14, "fecha_registro": "2026-09-12T16:54:10.804494+00:00", "codigo_2fa_hash": null, "nombre_completo": null, "primer_apellido": "Gutierrez", "segundo_apellido": "Saavedra", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}}	\N	2026-11-15 02:29:13.77612+00
1578	14	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "oroscoshakira43@gmail.com", "nombre": "Ayana", "password": "$2b$12$ug0.ufPO.WWg3uR3Ux9zpOi9PL/yRofJANVj8ukGetkbcq4FIUhJ6", "sigla_rol": "CAJ", "id_usuario": 14, "fecha_registro": "2026-09-12T16:54:10.804494+00:00", "codigo_2fa_hash": null, "nombre_completo": null, "primer_apellido": "Gutierrez", "segundo_apellido": "Saavedra", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "oroscoshakira43@gmail.com", "nombre": "Ayana", "password": "$2b$12$XMWm/P0nlIsQ6aeHLP8gNupGgRwIuCsWgdT08B2AIJjRna1EHKzpK", "sigla_rol": "CAJ", "id_usuario": 14, "fecha_registro": "2026-09-12T16:54:10.804494+00:00", "codigo_2fa_hash": null, "nombre_completo": null, "primer_apellido": "Gutierrez", "segundo_apellido": "Saavedra", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": true}}	\N	2026-11-15 02:30:38.747528+00
1580	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$U3KZHGBC0gVDIT1g6I3rCeye6ng8mvRLHSquOu2bGa9mIY9x0pMRe", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-15T02:41:28.143485+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-15 02:31:27.745799+00
1581	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$U3KZHGBC0gVDIT1g6I3rCeye6ng8mvRLHSquOu2bGa9mIY9x0pMRe", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-15T02:41:28.143485+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-15 02:32:11.303886+00
1582	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-15 02:32:23.130135+00
1583	5	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "ayanaog2005@gmail.com", "nombre": "Anastacia", "password": "$2b$12$Q75BtXDI7D5F12ElucRSCe7ffzch0.WuyNi7yBvj0p8O8Wu6dvCHG", "sigla_rol": "OPE", "id_usuario": 5, "fecha_registro": "2026-09-08T03:53:37.873075+00:00", "codigo_2fa_hash": null, "nombre_completo": "Anastacia Bejarano", "primer_apellido": "Bejarano", "segundo_apellido": "ludovico", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "ayanaog2005@gmail.com", "nombre": "Anastacia", "password": "$2b$12$Q75BtXDI7D5F12ElucRSCe7ffzch0.WuyNi7yBvj0p8O8Wu6dvCHG", "sigla_rol": "ADM", "id_usuario": 5, "fecha_registro": "2026-09-08T03:53:37.873075+00:00", "codigo_2fa_hash": null, "nombre_completo": "Anastacia Bejarano", "primer_apellido": "Bejarano", "segundo_apellido": "ludovico", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}}	\N	2026-11-15 02:33:14.111551+00
1584	5	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "ayanaog2005@gmail.com", "nombre": "Anastacia", "password": "$2b$12$hIvargsI6bzk9K3baq8GXedccclCisHZtXNDknePLGQ7ruNMjp1Ii", "sigla_rol": "OPE", "id_usuario": 5, "fecha_registro": "2026-09-08T03:53:37.873075+00:00", "codigo_2fa_hash": null, "nombre_completo": "Anastacia Bejarano", "primer_apellido": "Bejarano", "segundo_apellido": "ludovico", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": true}, "anterior": {"activo": true, "correo": "ayanaog2005@gmail.com", "nombre": "Anastacia", "password": "$2b$12$Q75BtXDI7D5F12ElucRSCe7ffzch0.WuyNi7yBvj0p8O8Wu6dvCHG", "sigla_rol": "OPE", "id_usuario": 5, "fecha_registro": "2026-09-08T03:53:37.873075+00:00", "codigo_2fa_hash": null, "nombre_completo": "Anastacia Bejarano", "primer_apellido": "Bejarano", "segundo_apellido": "ludovico", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}}	\N	2026-11-15 02:33:41.269267+00
1605	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 546, "hora_entrada": "2026-11-13T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-20 01:38:16.909761+00
1606	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 547, "hora_entrada": "2026-11-13T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-11-20 01:38:16.909761+00
1586	5	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "ayanaog2005@gmail.com", "nombre": "Anastacia", "password": "$2b$12$ZfIsMR0J8iz8XpCE/WLSHOU4Si1THPleaB.cj.H886CPxmKfD16hy", "sigla_rol": "OPE", "id_usuario": 5, "fecha_registro": "2026-09-08T03:53:37.873075+00:00", "codigo_2fa_hash": null, "nombre_completo": "Anastacia Bejarano", "primer_apellido": "Bejarano", "segundo_apellido": "ludovico", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "ayanaog2005@gmail.com", "nombre": "Anastacia", "password": "$2b$12$hIvargsI6bzk9K3baq8GXedccclCisHZtXNDknePLGQ7ruNMjp1Ii", "sigla_rol": "OPE", "id_usuario": 5, "fecha_registro": "2026-09-08T03:53:37.873075+00:00", "codigo_2fa_hash": null, "nombre_completo": "Anastacia Bejarano", "primer_apellido": "Bejarano", "segundo_apellido": "ludovico", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": true}}	\N	2026-11-15 02:34:36.599833+00
1587	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-14 22:44:25.405657+00
1588	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-19 21:36:00.74067+00
1589	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-19 21:38:12.119302+00
1590	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 533, "hora_entrada": "2026-11-03T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-20 01:38:16.909761+00
1591	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 534, "hora_entrada": "2026-11-03T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-11-20 01:38:16.909761+00
1592	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 535, "hora_entrada": "2026-11-03T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-11-20 01:38:16.909761+00
1593	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 536, "hora_entrada": "2026-11-03T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-11-20 01:38:16.909761+00
1594	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 537, "hora_entrada": "2026-11-03T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-11-20 01:38:16.909761+00
1595	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 538, "hora_entrada": "2026-11-03T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-11-20 01:38:16.909761+00
1596	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 539, "hora_entrada": "2026-11-03T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-11-20 01:38:16.909761+00
1597	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 540, "hora_entrada": "2026-11-03T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-11-20 01:38:16.909761+00
1598	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 541, "hora_entrada": "2026-11-03T16:05:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-11-20 01:38:16.909761+00
1599	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 542, "hora_entrada": "2026-11-03T17:15:00+00:00", "observaciones": "Turno noche / vespertino", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-20 01:38:16.909761+00
1600	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-03T22:13:57.276855+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 543, "hora_entrada": "2026-11-03T18:00:00+00:00", "observaciones": "Ingreso 18:00 (6:00 PM)", "total_personas": 3, "total_recaudado": 55.00, "cantidad_tarifa_15": 1, "cantidad_tarifa_20": 2}	\N	2026-11-20 01:38:16.909761+00
1601	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-07T10:27:30.920465+00:00", "id_jornada": 38, "id_usuario": 1, "id_registro": 544, "hora_entrada": "2026-11-07T08:15:00+00:00", "observaciones": "Apertura turno mañana", "total_personas": 3, "total_recaudado": 50.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 1}	\N	2026-11-20 01:38:16.909761+00
1602	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-07T10:27:30.920465+00:00", "id_jornada": 38, "id_usuario": 1, "id_registro": 545, "hora_entrada": "2026-11-07T08:45:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}	\N	2026-11-20 01:38:16.909761+00
1603	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 555, "hora_entrada": "2026-11-13T17:15:00+00:00", "observaciones": "Turno noche / vespertino", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-20 01:38:16.909761+00
1604	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 556, "hora_entrada": "2026-11-13T18:00:00+00:00", "observaciones": "Ingreso 18:00 (6:00 PM)", "total_personas": 3, "total_recaudado": 55.00, "cantidad_tarifa_15": 1, "cantidad_tarifa_20": 2}	\N	2026-11-20 01:38:16.909761+00
1607	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 548, "hora_entrada": "2026-11-13T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-11-20 01:38:16.909761+00
1608	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 549, "hora_entrada": "2026-11-13T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-11-20 01:38:16.909761+00
1609	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 550, "hora_entrada": "2026-11-13T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-11-20 01:38:16.909761+00
1610	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 551, "hora_entrada": "2026-11-13T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-11-20 01:38:16.909761+00
1611	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 552, "hora_entrada": "2026-11-13T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-11-20 01:38:16.909761+00
1612	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 553, "hora_entrada": "2026-11-13T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-11-20 01:38:16.909761+00
1613	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-14T03:51:13.156629+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 554, "hora_entrada": "2026-11-13T16:05:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-11-20 01:38:16.909761+00
1614	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:18.696587+00:00", "id_jornada": 46, "id_usuario": 1, "id_registro": 557, "hora_entrada": "2026-11-01T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}	\N	2026-11-20 01:38:18.696587+00
1615	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:18.696587+00:00", "id_jornada": 46, "id_usuario": 1, "id_registro": 558, "hora_entrada": "2026-11-01T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 28, "total_recaudado": 505.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 17}	\N	2026-11-20 01:38:18.696587+00
1616	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:18.696587+00:00", "id_jornada": 46, "id_usuario": 1, "id_registro": 559, "hora_entrada": "2026-11-01T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 52, "total_recaudado": 935.00, "cantidad_tarifa_15": 21, "cantidad_tarifa_20": 31}	\N	2026-11-20 01:38:18.696587+00
1617	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:18.696587+00:00", "id_jornada": 46, "id_usuario": 1, "id_registro": 560, "hora_entrada": "2026-11-01T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 42, "total_recaudado": 755.00, "cantidad_tarifa_15": 17, "cantidad_tarifa_20": 25}	\N	2026-11-20 01:38:18.696587+00
1618	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:18.696587+00:00", "id_jornada": 46, "id_usuario": 1, "id_registro": 561, "hora_entrada": "2026-11-01T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 62, "total_recaudado": 1115.00, "cantidad_tarifa_15": 25, "cantidad_tarifa_20": 37}	\N	2026-11-20 01:38:18.696587+00
1619	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:18.696587+00:00", "id_jornada": 46, "id_usuario": 1, "id_registro": 562, "hora_entrada": "2026-11-01T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 37, "total_recaudado": 670.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 23}	\N	2026-11-20 01:38:18.696587+00
1620	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:18.696587+00:00", "id_jornada": 46, "id_usuario": 1, "id_registro": 563, "hora_entrada": "2026-11-01T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 16, "total_recaudado": 295.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 11}	\N	2026-11-20 01:38:18.696587+00
1621	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:25.004077+00:00", "id_jornada": 47, "id_usuario": 1, "id_registro": 564, "hora_entrada": "2026-11-02T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-11-20 01:38:25.004077+00
1622	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:25.004077+00:00", "id_jornada": 47, "id_usuario": 1, "id_registro": 565, "hora_entrada": "2026-11-02T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-11-20 01:38:25.004077+00
1623	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:25.004077+00:00", "id_jornada": 47, "id_usuario": 1, "id_registro": 566, "hora_entrada": "2026-11-02T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}	\N	2026-11-20 01:38:25.004077+00
1624	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:25.004077+00:00", "id_jornada": 47, "id_usuario": 1, "id_registro": 567, "hora_entrada": "2026-11-02T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-11-20 01:38:25.004077+00
1867	\N	IoT / Telemetría	PRUEBA_ALERTA_SENSOR	sensor_ph	{"motivo": "sin conexión", "sensor": "pH", "es_prueba": true, "valor_estimado": 7.41, "notificacion_email": false, "notificacion_whatsapp": false}	\N	2026-11-23 19:33:25.972779+00
1625	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:25.004077+00:00", "id_jornada": 47, "id_usuario": 1, "id_registro": 568, "hora_entrada": "2026-11-02T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 39, "total_recaudado": 700.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 23}	\N	2026-11-20 01:38:25.004077+00
1626	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:25.004077+00:00", "id_jornada": 47, "id_usuario": 1, "id_registro": 569, "hora_entrada": "2026-11-02T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 23, "total_recaudado": 415.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 14}	\N	2026-11-20 01:38:25.004077+00
1627	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:25.004077+00:00", "id_jornada": 47, "id_usuario": 1, "id_registro": 570, "hora_entrada": "2026-11-02T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-11-20 01:38:25.004077+00
1628	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:31.333916+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 571, "hora_entrada": "2026-11-03T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-11-20 01:38:31.333916+00
1629	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:31.333916+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 572, "hora_entrada": "2026-11-03T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-11-20 01:38:31.333916+00
1630	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:31.333916+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 573, "hora_entrada": "2026-11-03T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 39, "total_recaudado": 700.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 23}	\N	2026-11-20 01:38:31.333916+00
1631	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:31.333916+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 574, "hora_entrada": "2026-11-03T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-11-20 01:38:31.333916+00
1632	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:31.333916+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 575, "hora_entrada": "2026-11-03T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 47, "total_recaudado": 845.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 28}	\N	2026-11-20 01:38:31.333916+00
1633	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:31.333916+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 576, "hora_entrada": "2026-11-03T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 27, "total_recaudado": 490.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 17}	\N	2026-11-20 01:38:31.333916+00
1634	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:31.333916+00:00", "id_jornada": 36, "id_usuario": 1, "id_registro": 577, "hora_entrada": "2026-11-03T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-11-20 01:38:31.333916+00
1635	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:37.55215+00:00", "id_jornada": 37, "id_usuario": 1, "id_registro": 578, "hora_entrada": "2026-11-04T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-20 01:38:37.55215+00
1636	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:37.55215+00:00", "id_jornada": 37, "id_usuario": 1, "id_registro": 579, "hora_entrada": "2026-11-04T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-11-20 01:38:37.55215+00
1637	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:37.55215+00:00", "id_jornada": 37, "id_usuario": 1, "id_registro": 580, "hora_entrada": "2026-11-04T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-11-20 01:38:37.55215+00
1638	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:37.55215+00:00", "id_jornada": 37, "id_usuario": 1, "id_registro": 581, "hora_entrada": "2026-11-04T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 22, "total_recaudado": 395.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 13}	\N	2026-11-20 01:38:37.55215+00
1639	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:37.55215+00:00", "id_jornada": 37, "id_usuario": 1, "id_registro": 582, "hora_entrada": "2026-11-04T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-11-20 01:38:37.55215+00
1640	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:37.55215+00:00", "id_jornada": 37, "id_usuario": 1, "id_registro": 583, "hora_entrada": "2026-11-04T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}	\N	2026-11-20 01:38:37.55215+00
1641	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:37.55215+00:00", "id_jornada": 37, "id_usuario": 1, "id_registro": 584, "hora_entrada": "2026-11-04T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-11-20 01:38:37.55215+00
1642	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:43.876194+00:00", "id_jornada": 48, "id_usuario": 1, "id_registro": 585, "hora_entrada": "2026-11-05T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-11-20 01:38:43.876194+00
1868	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.19.0.3	2026-11-24 00:31:38.388481+00
1873	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.19.0.3	2026-11-23 20:48:23.881414+00
1643	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:43.876194+00:00", "id_jornada": 48, "id_usuario": 1, "id_registro": 586, "hora_entrada": "2026-11-05T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-11-20 01:38:43.876194+00
1644	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:43.876194+00:00", "id_jornada": 48, "id_usuario": 1, "id_registro": 587, "hora_entrada": "2026-11-05T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 34, "total_recaudado": 610.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 20}	\N	2026-11-20 01:38:43.876194+00
1645	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:43.876194+00:00", "id_jornada": 48, "id_usuario": 1, "id_registro": 588, "hora_entrada": "2026-11-05T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-11-20 01:38:43.876194+00
1646	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:43.876194+00:00", "id_jornada": 48, "id_usuario": 1, "id_registro": 589, "hora_entrada": "2026-11-05T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 40, "total_recaudado": 720.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 24}	\N	2026-11-20 01:38:43.876194+00
1647	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:43.876194+00:00", "id_jornada": 48, "id_usuario": 1, "id_registro": 590, "hora_entrada": "2026-11-05T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 24, "total_recaudado": 435.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 15}	\N	2026-11-20 01:38:43.876194+00
1648	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:43.876194+00:00", "id_jornada": 48, "id_usuario": 1, "id_registro": 591, "hora_entrada": "2026-11-05T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-11-20 01:38:43.876194+00
1649	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:50.273392+00:00", "id_jornada": 49, "id_usuario": 1, "id_registro": 592, "hora_entrada": "2026-11-06T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-11-20 01:38:50.273392+00
1650	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:50.273392+00:00", "id_jornada": 49, "id_usuario": 1, "id_registro": 593, "hora_entrada": "2026-11-06T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 16, "total_recaudado": 290.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 10}	\N	2026-11-20 01:38:50.273392+00
1651	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:50.273392+00:00", "id_jornada": 49, "id_usuario": 1, "id_registro": 594, "hora_entrada": "2026-11-06T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-11-20 01:38:50.273392+00
1652	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:50.273392+00:00", "id_jornada": 49, "id_usuario": 1, "id_registro": 595, "hora_entrada": "2026-11-06T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-11-20 01:38:50.273392+00
1653	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:50.273392+00:00", "id_jornada": 49, "id_usuario": 1, "id_registro": 596, "hora_entrada": "2026-11-06T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-11-20 01:38:50.273392+00
1654	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:50.273392+00:00", "id_jornada": 49, "id_usuario": 1, "id_registro": 597, "hora_entrada": "2026-11-06T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-11-20 01:38:50.273392+00
1655	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:50.273392+00:00", "id_jornada": 49, "id_usuario": 1, "id_registro": 598, "hora_entrada": "2026-11-06T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-11-20 01:38:50.273392+00
1656	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:56.607822+00:00", "id_jornada": 38, "id_usuario": 1, "id_registro": 599, "hora_entrada": "2026-11-07T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-11-20 01:38:56.607822+00
1657	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:56.607822+00:00", "id_jornada": 38, "id_usuario": 1, "id_registro": 600, "hora_entrada": "2026-11-07T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-11-20 01:38:56.607822+00
1658	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:56.607822+00:00", "id_jornada": 38, "id_usuario": 1, "id_registro": 601, "hora_entrada": "2026-11-07T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 47, "total_recaudado": 845.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 28}	\N	2026-11-20 01:38:56.607822+00
1659	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:56.607822+00:00", "id_jornada": 38, "id_usuario": 1, "id_registro": 602, "hora_entrada": "2026-11-07T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-11-20 01:38:56.607822+00
1660	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:56.607822+00:00", "id_jornada": 38, "id_usuario": 1, "id_registro": 603, "hora_entrada": "2026-11-07T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 56, "total_recaudado": 1005.00, "cantidad_tarifa_15": 23, "cantidad_tarifa_20": 33}	\N	2026-11-20 01:38:56.607822+00
1869	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.19.0.3	2026-11-24 00:39:49.761575+00
1661	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:56.607822+00:00", "id_jornada": 38, "id_usuario": 1, "id_registro": 604, "hora_entrada": "2026-11-07T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}	\N	2026-11-20 01:38:56.607822+00
1662	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:38:56.607822+00:00", "id_jornada": 38, "id_usuario": 1, "id_registro": 605, "hora_entrada": "2026-11-07T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 15, "total_recaudado": 275.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 10}	\N	2026-11-20 01:38:56.607822+00
1663	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:02.816518+00:00", "id_jornada": 50, "id_usuario": 1, "id_registro": 606, "hora_entrada": "2026-11-08T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-11-20 01:39:02.816518+00
1664	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:02.816518+00:00", "id_jornada": 50, "id_usuario": 1, "id_registro": 607, "hora_entrada": "2026-11-08T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-11-20 01:39:02.816518+00
1665	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:02.816518+00:00", "id_jornada": 50, "id_usuario": 1, "id_registro": 608, "hora_entrada": "2026-11-08T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 47, "total_recaudado": 845.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 28}	\N	2026-11-20 01:39:02.816518+00
1666	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:02.816518+00:00", "id_jornada": 50, "id_usuario": 1, "id_registro": 609, "hora_entrada": "2026-11-08T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-11-20 01:39:02.816518+00
1667	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:02.816518+00:00", "id_jornada": 50, "id_usuario": 1, "id_registro": 610, "hora_entrada": "2026-11-08T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 56, "total_recaudado": 1005.00, "cantidad_tarifa_15": 23, "cantidad_tarifa_20": 33}	\N	2026-11-20 01:39:02.816518+00
1668	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:02.816518+00:00", "id_jornada": 50, "id_usuario": 1, "id_registro": 611, "hora_entrada": "2026-11-08T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}	\N	2026-11-20 01:39:02.816518+00
1669	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:02.816518+00:00", "id_jornada": 50, "id_usuario": 1, "id_registro": 612, "hora_entrada": "2026-11-08T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 15, "total_recaudado": 275.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 10}	\N	2026-11-20 01:39:02.816518+00
1670	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:09.016977+00:00", "id_jornada": 51, "id_usuario": 1, "id_registro": 613, "hora_entrada": "2026-11-09T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-11-20 01:39:09.016977+00
1671	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:09.016977+00:00", "id_jornada": 51, "id_usuario": 1, "id_registro": 614, "hora_entrada": "2026-11-09T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 16, "total_recaudado": 290.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 10}	\N	2026-11-20 01:39:09.016977+00
1672	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:09.016977+00:00", "id_jornada": 51, "id_usuario": 1, "id_registro": 615, "hora_entrada": "2026-11-09T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-11-20 01:39:09.016977+00
1673	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:09.016977+00:00", "id_jornada": 51, "id_usuario": 1, "id_registro": 616, "hora_entrada": "2026-11-09T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-11-20 01:39:09.016977+00
1674	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:09.016977+00:00", "id_jornada": 51, "id_usuario": 1, "id_registro": 617, "hora_entrada": "2026-11-09T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 36, "total_recaudado": 645.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 21}	\N	2026-11-20 01:39:09.016977+00
1675	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:09.016977+00:00", "id_jornada": 51, "id_usuario": 1, "id_registro": 618, "hora_entrada": "2026-11-09T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-11-20 01:39:09.016977+00
1676	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:09.016977+00:00", "id_jornada": 51, "id_usuario": 1, "id_registro": 619, "hora_entrada": "2026-11-09T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-11-20 01:39:09.016977+00
1677	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:15.287102+00:00", "id_jornada": 52, "id_usuario": 1, "id_registro": 620, "hora_entrada": "2026-11-10T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-11-20 01:39:15.287102+00
1678	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:15.287102+00:00", "id_jornada": 52, "id_usuario": 1, "id_registro": 621, "hora_entrada": "2026-11-10T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-11-20 01:39:15.287102+00
1870	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-24", "inicio": "2026-11-18", "registros": 60, "tipo_rango": "semana"}	\N	2026-11-24 00:41:14.173857+00
1679	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:15.287102+00:00", "id_jornada": 52, "id_usuario": 1, "id_registro": 622, "hora_entrada": "2026-11-10T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-11-20 01:39:15.287102+00
1680	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:15.287102+00:00", "id_jornada": 52, "id_usuario": 1, "id_registro": 623, "hora_entrada": "2026-11-10T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 31, "total_recaudado": 560.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 19}	\N	2026-11-20 01:39:15.287102+00
1681	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:15.287102+00:00", "id_jornada": 52, "id_usuario": 1, "id_registro": 624, "hora_entrada": "2026-11-10T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 46, "total_recaudado": 825.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 27}	\N	2026-11-20 01:39:15.287102+00
1682	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:15.287102+00:00", "id_jornada": 52, "id_usuario": 1, "id_registro": 625, "hora_entrada": "2026-11-10T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 27, "total_recaudado": 490.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 17}	\N	2026-11-20 01:39:15.287102+00
1683	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:15.287102+00:00", "id_jornada": 52, "id_usuario": 1, "id_registro": 626, "hora_entrada": "2026-11-10T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-11-20 01:39:15.287102+00
1684	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:21.624178+00:00", "id_jornada": 53, "id_usuario": 1, "id_registro": 627, "hora_entrada": "2026-11-11T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-11-20 01:39:21.624178+00
1685	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:21.624178+00:00", "id_jornada": 53, "id_usuario": 1, "id_registro": 628, "hora_entrada": "2026-11-11T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-11-20 01:39:21.624178+00
1686	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:21.624178+00:00", "id_jornada": 53, "id_usuario": 1, "id_registro": 629, "hora_entrada": "2026-11-11T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-11-20 01:39:21.624178+00
1687	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:21.624178+00:00", "id_jornada": 53, "id_usuario": 1, "id_registro": 630, "hora_entrada": "2026-11-11T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-11-20 01:39:21.624178+00
1688	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:21.624178+00:00", "id_jornada": 53, "id_usuario": 1, "id_registro": 631, "hora_entrada": "2026-11-11T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-11-20 01:39:21.624178+00
1689	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:21.624178+00:00", "id_jornada": 53, "id_usuario": 1, "id_registro": 632, "hora_entrada": "2026-11-11T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-11-20 01:39:21.624178+00
1690	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:21.624178+00:00", "id_jornada": 53, "id_usuario": 1, "id_registro": 633, "hora_entrada": "2026-11-11T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-11-20 01:39:21.624178+00
1691	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 634, "hora_entrada": "2026-11-12T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-20 01:39:27.888273+00
1692	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 635, "hora_entrada": "2026-11-12T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-11-20 01:39:27.888273+00
1693	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 636, "hora_entrada": "2026-11-12T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-11-20 01:39:27.888273+00
1694	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 637, "hora_entrada": "2026-11-12T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 22, "total_recaudado": 395.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 13}	\N	2026-11-20 01:39:27.888273+00
1695	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 638, "hora_entrada": "2026-11-12T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-11-20 01:39:27.888273+00
1696	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 639, "hora_entrada": "2026-11-12T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}	\N	2026-11-20 01:39:27.888273+00
1871	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-24", "inicio": "2026-11-18", "registros": 60, "tipo_rango": "semana"}	\N	2026-11-24 00:41:15.266119+00
1697	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 640, "hora_entrada": "2026-11-12T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-11-20 01:39:27.888273+00
1698	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:34.067661+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 641, "hora_entrada": "2026-11-13T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-11-20 01:39:34.067661+00
1699	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:34.067661+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 642, "hora_entrada": "2026-11-13T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-11-20 01:39:34.067661+00
1700	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:34.067661+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 643, "hora_entrada": "2026-11-13T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 38, "total_recaudado": 685.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 23}	\N	2026-11-20 01:39:34.067661+00
1701	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:34.067661+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 644, "hora_entrada": "2026-11-13T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-11-20 01:39:34.067661+00
1702	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:34.067661+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 645, "hora_entrada": "2026-11-13T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-11-20 01:39:34.067661+00
1703	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:34.067661+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 646, "hora_entrada": "2026-11-13T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-11-20 01:39:34.067661+00
1704	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:34.067661+00:00", "id_jornada": 41, "id_usuario": 1, "id_registro": 647, "hora_entrada": "2026-11-13T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-11-20 01:39:34.067661+00
1705	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 648, "hora_entrada": "2026-11-14T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}	\N	2026-11-20 01:39:40.213814+00
1706	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 649, "hora_entrada": "2026-11-14T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}	\N	2026-11-20 01:39:40.213814+00
1707	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 650, "hora_entrada": "2026-11-14T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 62, "total_recaudado": 1115.00, "cantidad_tarifa_15": 25, "cantidad_tarifa_20": 37}	\N	2026-11-20 01:39:40.213814+00
1708	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 651, "hora_entrada": "2026-11-14T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 50, "total_recaudado": 900.00, "cantidad_tarifa_15": 20, "cantidad_tarifa_20": 30}	\N	2026-11-20 01:39:40.213814+00
1709	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 652, "hora_entrada": "2026-11-14T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 74, "total_recaudado": 1330.00, "cantidad_tarifa_15": 30, "cantidad_tarifa_20": 44}	\N	2026-11-20 01:39:40.213814+00
1710	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 653, "hora_entrada": "2026-11-14T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 43, "total_recaudado": 780.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 27}	\N	2026-11-20 01:39:40.213814+00
1711	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 654, "hora_entrada": "2026-11-14T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 19, "total_recaudado": 350.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 13}	\N	2026-11-20 01:39:40.213814+00
1712	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:46.409939+00:00", "id_jornada": 54, "id_usuario": 1, "id_registro": 655, "hora_entrada": "2026-11-15T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}	\N	2026-11-20 01:39:46.409939+00
1713	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:46.409939+00:00", "id_jornada": 54, "id_usuario": 1, "id_registro": 656, "hora_entrada": "2026-11-15T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-11-20 01:39:46.409939+00
1714	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:46.409939+00:00", "id_jornada": 54, "id_usuario": 1, "id_registro": 657, "hora_entrada": "2026-11-15T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 55, "total_recaudado": 990.00, "cantidad_tarifa_15": 22, "cantidad_tarifa_20": 33}	\N	2026-11-20 01:39:46.409939+00
1872	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-24", "inicio": "2026-10-26", "registros": 417, "tipo_rango": "mes"}	\N	2026-11-24 00:41:19.004334+00
1715	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:46.409939+00:00", "id_jornada": 54, "id_usuario": 1, "id_registro": 658, "hora_entrada": "2026-11-15T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-11-20 01:39:46.409939+00
1716	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:46.409939+00:00", "id_jornada": 54, "id_usuario": 1, "id_registro": 659, "hora_entrada": "2026-11-15T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 66, "total_recaudado": 1185.00, "cantidad_tarifa_15": 27, "cantidad_tarifa_20": 39}	\N	2026-11-20 01:39:46.409939+00
1717	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:46.409939+00:00", "id_jornada": 54, "id_usuario": 1, "id_registro": 660, "hora_entrada": "2026-11-15T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 39, "total_recaudado": 705.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 24}	\N	2026-11-20 01:39:46.409939+00
1718	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:46.409939+00:00", "id_jornada": 54, "id_usuario": 1, "id_registro": 661, "hora_entrada": "2026-11-15T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-11-20 01:39:46.409939+00
1719	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:52.72283+00:00", "id_jornada": 55, "id_usuario": 1, "id_registro": 662, "hora_entrada": "2026-11-16T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-20 01:39:52.72283+00
1720	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:52.72283+00:00", "id_jornada": 55, "id_usuario": 1, "id_registro": 663, "hora_entrada": "2026-11-16T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}	\N	2026-11-20 01:39:52.72283+00
1721	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:52.72283+00:00", "id_jornada": 55, "id_usuario": 1, "id_registro": 664, "hora_entrada": "2026-11-16T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-11-20 01:39:52.72283+00
1722	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:52.72283+00:00", "id_jornada": 55, "id_usuario": 1, "id_registro": 665, "hora_entrada": "2026-11-16T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-11-20 01:39:52.72283+00
1723	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:52.72283+00:00", "id_jornada": 55, "id_usuario": 1, "id_registro": 666, "hora_entrada": "2026-11-16T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-11-20 01:39:52.72283+00
1724	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:52.72283+00:00", "id_jornada": 55, "id_usuario": 1, "id_registro": 667, "hora_entrada": "2026-11-16T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 18, "total_recaudado": 325.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 11}	\N	2026-11-20 01:39:52.72283+00
1725	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:52.72283+00:00", "id_jornada": 55, "id_usuario": 1, "id_registro": 668, "hora_entrada": "2026-11-16T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 7, "total_recaudado": 130.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 5}	\N	2026-11-20 01:39:52.72283+00
1726	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:58.973255+00:00", "id_jornada": 56, "id_usuario": 1, "id_registro": 669, "hora_entrada": "2026-11-17T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-11-20 01:39:58.973255+00
1727	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:58.973255+00:00", "id_jornada": 56, "id_usuario": 1, "id_registro": 670, "hora_entrada": "2026-11-17T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 20, "total_recaudado": 360.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 12}	\N	2026-11-20 01:39:58.973255+00
1728	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:58.973255+00:00", "id_jornada": 56, "id_usuario": 1, "id_registro": 671, "hora_entrada": "2026-11-17T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-11-20 01:39:58.973255+00
1729	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:58.973255+00:00", "id_jornada": 56, "id_usuario": 1, "id_registro": 672, "hora_entrada": "2026-11-17T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-11-20 01:39:58.973255+00
1730	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:58.973255+00:00", "id_jornada": 56, "id_usuario": 1, "id_registro": 673, "hora_entrada": "2026-11-17T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-11-20 01:39:58.973255+00
1731	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:58.973255+00:00", "id_jornada": 56, "id_usuario": 1, "id_registro": 674, "hora_entrada": "2026-11-17T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-11-20 01:39:58.973255+00
1732	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:39:58.973255+00:00", "id_jornada": 56, "id_usuario": 1, "id_registro": 675, "hora_entrada": "2026-11-17T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-11-20 01:39:58.973255+00
1874	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.19.0.3	2026-11-23 20:54:16.174738+00
1733	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:05.436564+00:00", "id_jornada": 57, "id_usuario": 1, "id_registro": 676, "hora_entrada": "2026-11-18T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-11-20 01:40:05.436564+00
1734	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:05.436564+00:00", "id_jornada": 57, "id_usuario": 1, "id_registro": 677, "hora_entrada": "2026-11-18T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 17, "total_recaudado": 305.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 10}	\N	2026-11-20 01:40:05.436564+00
1735	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:05.436564+00:00", "id_jornada": 57, "id_usuario": 1, "id_registro": 678, "hora_entrada": "2026-11-18T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-11-20 01:40:05.436564+00
1736	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:05.436564+00:00", "id_jornada": 57, "id_usuario": 1, "id_registro": 679, "hora_entrada": "2026-11-18T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 25, "total_recaudado": 450.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 15}	\N	2026-11-20 01:40:05.436564+00
1737	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:05.436564+00:00", "id_jornada": 57, "id_usuario": 1, "id_registro": 680, "hora_entrada": "2026-11-18T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 37, "total_recaudado": 665.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 22}	\N	2026-11-20 01:40:05.436564+00
1738	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:05.436564+00:00", "id_jornada": 57, "id_usuario": 1, "id_registro": 681, "hora_entrada": "2026-11-18T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-11-20 01:40:05.436564+00
1739	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:05.436564+00:00", "id_jornada": 57, "id_usuario": 1, "id_registro": 682, "hora_entrada": "2026-11-18T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-11-20 01:40:05.436564+00
1740	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 683, "hora_entrada": "2026-11-19T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-20 01:40:11.541221+00
1741	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 684, "hora_entrada": "2026-11-19T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}	\N	2026-11-20 01:40:11.541221+00
1742	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 685, "hora_entrada": "2026-11-19T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}	\N	2026-11-20 01:40:11.541221+00
1743	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 686, "hora_entrada": "2026-11-19T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 22, "total_recaudado": 395.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 13}	\N	2026-11-20 01:40:11.541221+00
1744	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 687, "hora_entrada": "2026-11-19T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-11-20 01:40:11.541221+00
1745	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 688, "hora_entrada": "2026-11-19T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}	\N	2026-11-20 01:40:11.541221+00
1746	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 689, "hora_entrada": "2026-11-19T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}	\N	2026-11-20 01:40:11.541221+00
1747	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:17.817715+00:00", "id_jornada": 58, "id_usuario": 1, "id_registro": 690, "hora_entrada": "2026-11-20T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 8, "total_recaudado": 145.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 5}	\N	2026-11-20 01:40:17.817715+00
1748	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:17.817715+00:00", "id_jornada": 58, "id_usuario": 1, "id_registro": 691, "hora_entrada": "2026-11-20T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-11-20 01:40:17.817715+00
1749	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:17.817715+00:00", "id_jornada": 58, "id_usuario": 1, "id_registro": 692, "hora_entrada": "2026-11-20T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 39, "total_recaudado": 700.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 23}	\N	2026-11-20 01:40:17.817715+00
1750	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:17.817715+00:00", "id_jornada": 58, "id_usuario": 1, "id_registro": 693, "hora_entrada": "2026-11-20T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}	\N	2026-11-20 01:40:17.817715+00
1875	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.19.0.2	2026-11-26 02:22:07.330365+00
1751	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:17.817715+00:00", "id_jornada": 58, "id_usuario": 1, "id_registro": 694, "hora_entrada": "2026-11-20T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 47, "total_recaudado": 845.00, "cantidad_tarifa_15": 19, "cantidad_tarifa_20": 28}	\N	2026-11-20 01:40:17.817715+00
1752	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-20T01:40:17.817715+00:00", "id_jornada": 58, "id_usuario": 1, "id_registro": 695, "hora_entrada": "2026-11-20T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 27, "total_recaudado": 490.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 17}	\N	2026-11-20 01:40:17.817715+00
1753	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-19", "inicio": "2026-11-13", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-19 21:43:21.978537+00
1754	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-19", "inicio": "2026-11-13", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-19 21:43:22.926909+00
1755	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-19", "inicio": "2026-11-13", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-19 21:43:23.876884+00
1756	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 40, "id_usuario": 1, "id_registro": 634, "hora_entrada": "2026-11-12T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}, "anterior": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 634, "hora_entrada": "2026-11-12T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}}	\N	2026-11-20 01:43:40.957925+00
1757	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 40, "id_usuario": 1, "id_registro": 635, "hora_entrada": "2026-11-12T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}, "anterior": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 635, "hora_entrada": "2026-11-12T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}}	\N	2026-11-20 01:43:40.957925+00
1758	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 40, "id_usuario": 1, "id_registro": 636, "hora_entrada": "2026-11-12T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}, "anterior": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 636, "hora_entrada": "2026-11-12T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}}	\N	2026-11-20 01:43:40.957925+00
1759	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 40, "id_usuario": 1, "id_registro": 637, "hora_entrada": "2026-11-12T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 22, "total_recaudado": 395.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 13}, "anterior": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 637, "hora_entrada": "2026-11-12T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 22, "total_recaudado": 395.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 13}}	\N	2026-11-20 01:43:40.957925+00
1760	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 40, "id_usuario": 1, "id_registro": 638, "hora_entrada": "2026-11-12T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}, "anterior": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 638, "hora_entrada": "2026-11-12T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}}	\N	2026-11-20 01:43:40.957925+00
1761	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 40, "id_usuario": 1, "id_registro": 639, "hora_entrada": "2026-11-12T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}, "anterior": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 639, "hora_entrada": "2026-11-12T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}}	\N	2026-11-20 01:43:40.957925+00
1762	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 40, "id_usuario": 1, "id_registro": 640, "hora_entrada": "2026-11-12T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}, "anterior": {"creado_en": "2026-11-20T01:39:27.888273+00:00", "id_jornada": 39, "id_usuario": 1, "id_registro": 640, "hora_entrada": "2026-11-12T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}}	\N	2026-11-20 01:43:40.957925+00
1763	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 43, "id_usuario": 1, "id_registro": 648, "hora_entrada": "2026-11-14T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}, "anterior": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 648, "hora_entrada": "2026-11-14T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 13, "total_recaudado": 235.00, "cantidad_tarifa_15": 5, "cantidad_tarifa_20": 8}}	\N	2026-11-20 01:43:40.957925+00
1764	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 43, "id_usuario": 1, "id_registro": 649, "hora_entrada": "2026-11-14T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}, "anterior": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 649, "hora_entrada": "2026-11-14T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 33, "total_recaudado": 595.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 20}}	\N	2026-11-20 01:43:40.957925+00
1765	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 43, "id_usuario": 1, "id_registro": 650, "hora_entrada": "2026-11-14T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 62, "total_recaudado": 1115.00, "cantidad_tarifa_15": 25, "cantidad_tarifa_20": 37}, "anterior": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 650, "hora_entrada": "2026-11-14T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 62, "total_recaudado": 1115.00, "cantidad_tarifa_15": 25, "cantidad_tarifa_20": 37}}	\N	2026-11-20 01:43:40.957925+00
1766	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 43, "id_usuario": 1, "id_registro": 651, "hora_entrada": "2026-11-14T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 50, "total_recaudado": 900.00, "cantidad_tarifa_15": 20, "cantidad_tarifa_20": 30}, "anterior": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 651, "hora_entrada": "2026-11-14T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 50, "total_recaudado": 900.00, "cantidad_tarifa_15": 20, "cantidad_tarifa_20": 30}}	\N	2026-11-20 01:43:40.957925+00
1767	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 43, "id_usuario": 1, "id_registro": 652, "hora_entrada": "2026-11-14T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 74, "total_recaudado": 1330.00, "cantidad_tarifa_15": 30, "cantidad_tarifa_20": 44}, "anterior": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 652, "hora_entrada": "2026-11-14T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 74, "total_recaudado": 1330.00, "cantidad_tarifa_15": 30, "cantidad_tarifa_20": 44}}	\N	2026-11-20 01:43:40.957925+00
1768	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 43, "id_usuario": 1, "id_registro": 653, "hora_entrada": "2026-11-14T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 43, "total_recaudado": 780.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 27}, "anterior": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 653, "hora_entrada": "2026-11-14T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 43, "total_recaudado": 780.00, "cantidad_tarifa_15": 16, "cantidad_tarifa_20": 27}}	\N	2026-11-20 01:43:40.957925+00
1769	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 43, "id_usuario": 1, "id_registro": 654, "hora_entrada": "2026-11-14T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 19, "total_recaudado": 350.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 13}, "anterior": {"creado_en": "2026-11-20T01:39:40.213814+00:00", "id_jornada": 42, "id_usuario": 1, "id_registro": 654, "hora_entrada": "2026-11-14T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 19, "total_recaudado": 350.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 13}}	\N	2026-11-20 01:43:40.957925+00
1770	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 45, "id_usuario": 1, "id_registro": 683, "hora_entrada": "2026-11-19T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}, "anterior": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 683, "hora_entrada": "2026-11-19T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}}	\N	2026-11-20 01:43:40.957925+00
1771	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 45, "id_usuario": 1, "id_registro": 684, "hora_entrada": "2026-11-19T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}, "anterior": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 684, "hora_entrada": "2026-11-19T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 15, "total_recaudado": 270.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 9}}	\N	2026-11-20 01:43:40.957925+00
1772	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 45, "id_usuario": 1, "id_registro": 685, "hora_entrada": "2026-11-19T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}, "anterior": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 685, "hora_entrada": "2026-11-19T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 27, "total_recaudado": 485.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 16}}	\N	2026-11-20 01:43:40.957925+00
1794	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 702, "hora_entrada": "2026-11-21T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 39, "total_recaudado": 705.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 24}	\N	2026-11-21 04:03:06.430549+00
1773	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 45, "id_usuario": 1, "id_registro": 686, "hora_entrada": "2026-11-19T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 22, "total_recaudado": 395.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 13}, "anterior": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 686, "hora_entrada": "2026-11-19T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 22, "total_recaudado": 395.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 13}}	\N	2026-11-20 01:43:40.957925+00
1774	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 45, "id_usuario": 1, "id_registro": 687, "hora_entrada": "2026-11-19T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}, "anterior": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 687, "hora_entrada": "2026-11-19T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 32, "total_recaudado": 575.00, "cantidad_tarifa_15": 13, "cantidad_tarifa_20": 19}}	\N	2026-11-20 01:43:40.957925+00
1775	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 45, "id_usuario": 1, "id_registro": 688, "hora_entrada": "2026-11-19T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}, "anterior": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 688, "hora_entrada": "2026-11-19T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 19, "total_recaudado": 345.00, "cantidad_tarifa_15": 7, "cantidad_tarifa_20": 12}}	\N	2026-11-20 01:43:40.957925+00
1776	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 45, "id_usuario": 1, "id_registro": 689, "hora_entrada": "2026-11-19T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}, "anterior": {"creado_en": "2026-11-20T01:40:11.541221+00:00", "id_jornada": 44, "id_usuario": 1, "id_registro": 689, "hora_entrada": "2026-11-19T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 9, "total_recaudado": 165.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 6}}	\N	2026-11-20 01:43:40.957925+00
1777	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-19", "inicio": "2026-11-13", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-19 21:43:52.625897+00
1778	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-19", "inicio": "2026-11-13", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-19 21:43:53.562452+00
1779	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-19", "inicio": "2026-11-13", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-19 21:43:54.501042+00
1780	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-19", "inicio": "2026-11-13", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-19 21:44:25.855357+00
1781	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-19", "inicio": "2026-11-13", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-19 21:44:26.79935+00
1782	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-19", "inicio": "2026-11-13", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-19 21:44:27.72317+00
1783	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-19", "inicio": "2026-10-21", "registros": 448, "tipo_rango": "mes"}	\N	2026-11-19 21:44:34.023604+00
1784	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-20 03:19:39.72159+00
1785	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-21T03:24:07.531035+00:00", "id_jornada": 58, "id_usuario": 1, "id_registro": 696, "hora_entrada": "2026-11-20T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 10, "total_recaudado": 185.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 7}	\N	2026-11-21 03:24:07.531035+00
1786	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-20 23:27:48.884355+00
1787	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-20 23:53:58.862609+00
1788	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-21 00:02:21.411185+00
1789	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 697, "hora_entrada": "2026-11-21T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}	\N	2026-11-21 04:03:06.430549+00
1790	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 698, "hora_entrada": "2026-11-21T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}	\N	2026-11-21 04:03:06.430549+00
1791	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 699, "hora_entrada": "2026-11-21T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 55, "total_recaudado": 990.00, "cantidad_tarifa_15": 22, "cantidad_tarifa_20": 33}	\N	2026-11-21 04:03:06.430549+00
1792	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 700, "hora_entrada": "2026-11-21T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}	\N	2026-11-21 04:03:06.430549+00
1793	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 701, "hora_entrada": "2026-11-21T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 66, "total_recaudado": 1185.00, "cantidad_tarifa_15": 27, "cantidad_tarifa_20": 39}	\N	2026-11-21 04:03:06.430549+00
1796	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-21", "inicio": "2026-11-15", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-21 00:03:36.092454+00
1797	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-21", "inicio": "2026-11-15", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-21 00:03:37.32196+00
1795	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 703, "hora_entrada": "2026-11-21T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-11-21 04:03:06.430549+00
1799	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 59, "id_usuario": 1, "id_registro": 697, "hora_entrada": "2026-11-21T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}, "anterior": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 697, "hora_entrada": "2026-11-21T08:30:00+00:00", "observaciones": "Ingreso matutino socios", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}}	\N	2026-11-21 04:04:54.97683+00
1800	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 59, "id_usuario": 1, "id_registro": 698, "hora_entrada": "2026-11-21T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}, "anterior": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 698, "hora_entrada": "2026-11-21T10:15:00+00:00", "observaciones": "Grupo matutino libre", "total_personas": 30, "total_recaudado": 540.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 18}}	\N	2026-11-21 04:04:54.97683+00
1801	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 59, "id_usuario": 1, "id_registro": 699, "hora_entrada": "2026-11-21T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 55, "total_recaudado": 990.00, "cantidad_tarifa_15": 22, "cantidad_tarifa_20": 33}, "anterior": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 699, "hora_entrada": "2026-11-21T11:45:00+00:00", "observaciones": "Pico mañana mediodía", "total_personas": 55, "total_recaudado": 990.00, "cantidad_tarifa_15": 22, "cantidad_tarifa_20": 33}}	\N	2026-11-21 04:04:54.97683+00
1802	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 59, "id_usuario": 1, "id_registro": 700, "hora_entrada": "2026-11-21T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}, "anterior": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 700, "hora_entrada": "2026-11-21T13:30:00+00:00", "observaciones": "Turno tarde apertura", "total_personas": 45, "total_recaudado": 810.00, "cantidad_tarifa_15": 18, "cantidad_tarifa_20": 27}}	\N	2026-11-21 04:04:54.97683+00
1803	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 59, "id_usuario": 1, "id_registro": 701, "hora_entrada": "2026-11-21T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 66, "total_recaudado": 1185.00, "cantidad_tarifa_15": 27, "cantidad_tarifa_20": 39}, "anterior": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 701, "hora_entrada": "2026-11-21T15:00:00+00:00", "observaciones": "Pico vespertino tarde", "total_personas": 66, "total_recaudado": 1185.00, "cantidad_tarifa_15": 27, "cantidad_tarifa_20": 39}}	\N	2026-11-21 04:04:54.97683+00
1804	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 59, "id_usuario": 1, "id_registro": 702, "hora_entrada": "2026-11-21T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 39, "total_recaudado": 705.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 24}, "anterior": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 702, "hora_entrada": "2026-11-21T16:45:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 39, "total_recaudado": 705.00, "cantidad_tarifa_15": 15, "cantidad_tarifa_20": 24}}	\N	2026-11-21 04:04:54.97683+00
1805	1	aforo_manual	UPDATE	aforo_manual	{"nuevo": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 59, "id_usuario": 1, "id_registro": 703, "hora_entrada": "2026-11-21T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}, "anterior": {"creado_en": "2026-11-21T04:03:06.430549+00:00", "id_jornada": 60, "id_usuario": 1, "id_registro": 703, "hora_entrada": "2026-11-21T18:15:00+00:00", "observaciones": "Horario noche / cierre", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}}	\N	2026-11-21 04:04:54.97683+00
1806	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-21", "inicio": "2026-11-15", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-21 00:05:26.862779+00
1807	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-21", "inicio": "2026-11-15", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-21 00:05:32.115811+00
1808	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-21", "inicio": "2026-11-15", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-21 00:05:33.574474+00
1809	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-21 00:10:58.114648+00
1810	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-21 00:56:11.395282+00
1811	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9917.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9922.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-21 05:02:12.742042+00
1812	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-21T05:02:12.742042+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 102, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9917.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-21 05:02:12.742042+00
1813	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9912.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9917.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-21 05:11:23.53738+00
1814	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-21T05:11:23.53738+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 103, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9912.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-21 05:11:23.53738+00
1815	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9907.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9912.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-21 05:15:02.409009+00
1816	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-21T05:15:02.409009+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 104, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9907.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-21 05:15:02.409009+00
1817	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9882.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9907.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-21 05:15:35.517182+00
1818	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-21T05:15:35.517182+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 105, "observaciones": "Salida automática por dosificación parcial: 25.0g (1.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9882.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-21 05:15:35.517182+00
1819	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-21", "inicio": "2026-11-15", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-21 01:25:25.153042+00
1820	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-21", "inicio": "2026-11-15", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-21 01:25:26.090963+00
1821	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-21", "inicio": "2026-11-15", "registros": 91, "tipo_rango": "semana"}	\N	2026-11-21 01:25:27.029055+00
1822	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}}	\N	2026-11-21 05:26:36.298966+00
1823	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-21 01:26:53.85727+00
1824	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$V5chUCotaNZOkclxn35l5uhnyfEpQXeA8Se3dwjICzzNodSxp7p6m", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-21T05:36:54.126299+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-21 05:26:53.056629+00
1825	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$V5chUCotaNZOkclxn35l5uhnyfEpQXeA8Se3dwjICzzNodSxp7p6m", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-21T05:36:54.126299+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-21 05:27:50.239669+00
1826	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com", "intentos_fallidos": 1}	127.0.0.1	2026-11-21 02:07:35.397892+00
1827	\N	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shaksasdiraog2005@gmail.com", "intentos_fallidos": 1}	127.0.0.1	2026-11-21 02:07:43.313639+00
1828	1	Autenticación	LOGIN_FAILED	usuario	{"motivo": "Contraseña o usuario inválido", "correo_intentado": "shakiraog2005@gmail.com", "intentos_fallidos": 2}	127.0.0.1	2026-11-21 02:08:13.677178+00
1829	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	127.0.0.1	2026-11-21 02:08:30.068931+00
1876	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 712, "hora_entrada": "2026-11-27T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-27 13:21:38.762079+00
1830	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$a2wAnvDyedfdbcC2AZzqQOGR5ba2HWiXn1Dghc7DH62hvEBMYtFOq", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-21T06:18:30.465494+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-21 06:08:29.574275+00
1831	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$a2wAnvDyedfdbcC2AZzqQOGR5ba2HWiXn1Dghc7DH62hvEBMYtFOq", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-21T06:18:30.465494+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-21 06:09:10.277451+00
1832	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.18.0.3	2026-11-23 15:06:18.594437+00
1834	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.18.0.3	2026-11-23 15:09:35.192881+00
1835	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$rqshkKdoWboQnnNR/.ESseJRnOD2n9DlJvo8EgYmysfB0LZFVyM3W", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-23T15:19:35.576404+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-23 15:09:33.910366+00
1836	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.18.0.3	2026-11-23 15:13:27.394705+00
1837	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$skIgyFT6rdXpzyuYTQdlB.JmFe1WZBDlj9.W1vRx/PN62Jm7Pm4YO", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-23T15:23:27.657506+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$rqshkKdoWboQnnNR/.ESseJRnOD2n9DlJvo8EgYmysfB0LZFVyM3W", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-23T15:19:35.576404+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-23 15:13:26.5446+00
1838	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.18.0.3	2026-11-23 15:19:11.677264+00
1839	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$6hqsEnUc5N9RZfPx13SpPOkptrg4GfKiDBGmtDpAMOILx0Gt1olce", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-23T15:29:12.069114+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$skIgyFT6rdXpzyuYTQdlB.JmFe1WZBDlj9.W1vRx/PN62Jm7Pm4YO", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-23T15:23:27.657506+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-23 15:19:10.421051+00
1840	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.18.0.3	2026-11-23 15:21:30.134739+00
1842	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.18.0.3	2026-11-23 15:22:33.47705+00
1877	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 713, "hora_entrada": "2026-11-27T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-11-27 13:21:38.762079+00
1841	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$cDVrJj7hY0wpZ3D8fqXIn.n2wbxuHU3vpZHQZSGFu2IRV8qddwakS", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-23T15:31:30.393021+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$6hqsEnUc5N9RZfPx13SpPOkptrg4GfKiDBGmtDpAMOILx0Gt1olce", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-23T15:29:12.069114+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-23 15:21:29.295642+00
1843	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$uDitiWs2wr1xE4NkjU8gOeiGsd9XoZT4VUwyj8h8YPPQmEwQxB3pW", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-23T15:32:33.852981+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$cDVrJj7hY0wpZ3D8fqXIn.n2wbxuHU3vpZHQZSGFu2IRV8qddwakS", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-23T15:31:30.393021+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-23 15:22:32.260759+00
1844	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.18.0.3	2026-11-23 15:22:39.68043+00
1847	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.18.0.3	2026-11-23 15:37:39.218435+00
1845	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$4CaS2DirZFRMJNY4WHQHFOGk5SPU8uFeFefeH8sRJXp6bwnZzLjse", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-23T15:32:40.061116+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$uDitiWs2wr1xE4NkjU8gOeiGsd9XoZT4VUwyj8h8YPPQmEwQxB3pW", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-23T15:32:33.852981+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-23 15:22:38.445531+00
1846	1	usuario	UPDATE	usuario	{"nuevo": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": null, "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": null, "doble_factor_activo": false, "debe_cambiar_password": false}, "anterior": {"activo": true, "correo": "shakiraog2005@gmail.com", "nombre": "Shakira", "password": "$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2", "sigla_rol": "ADM", "id_usuario": 1, "fecha_registro": "2026-09-08T01:14:37.861379+00:00", "codigo_2fa_hash": "$2b$12$4CaS2DirZFRMJNY4WHQHFOGk5SPU8uFeFefeH8sRJXp6bwnZzLjse", "nombre_completo": "Shakira", "primer_apellido": "", "segundo_apellido": "", "codigo_2fa_expira": "2026-11-23T15:32:40.061116+00:00", "doble_factor_activo": true, "debe_cambiar_password": false}}	\N	2026-11-23 15:36:21.181445+00
1848	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-23T19:09:19.630741+00:00", "id_jornada": 62, "id_usuario": 1, "id_registro": 704, "hora_entrada": "2026-11-23T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 6, "total_recaudado": 110.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 4}	\N	2026-11-23 19:09:19.630741+00
1849	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-23T19:09:19.630741+00:00", "id_jornada": 62, "id_usuario": 1, "id_registro": 705, "hora_entrada": "2026-11-23T09:20:00+00:00", "observaciones": "Entrada matutina", "total_personas": 11, "total_recaudado": 200.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 7}	\N	2026-11-23 19:09:19.630741+00
1850	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-23T19:09:19.630741+00:00", "id_jornada": 62, "id_usuario": 1, "id_registro": 706, "hora_entrada": "2026-11-23T10:10:00+00:00", "observaciones": "Grupo matutino", "total_personas": 17, "total_recaudado": 310.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 11}	\N	2026-11-23 19:09:19.630741+00
1851	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-23T19:09:19.630741+00:00", "id_jornada": 62, "id_usuario": 1, "id_registro": 707, "hora_entrada": "2026-11-23T11:30:00+00:00", "observaciones": "Pico de mañana", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-11-23 19:09:19.630741+00
1852	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-23T19:09:19.630741+00:00", "id_jornada": 62, "id_usuario": 1, "id_registro": 708, "hora_entrada": "2026-11-23T12:25:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 24, "total_recaudado": 435.00, "cantidad_tarifa_15": 9, "cantidad_tarifa_20": 15}	\N	2026-11-23 19:09:19.630741+00
1853	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-23T19:09:19.630741+00:00", "id_jornada": 62, "id_usuario": 1, "id_registro": 709, "hora_entrada": "2026-11-23T13:40:00+00:00", "observaciones": "Turno tarde", "total_personas": 21, "total_recaudado": 380.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 13}	\N	2026-11-23 19:09:19.630741+00
1854	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-23T19:09:19.630741+00:00", "id_jornada": 62, "id_usuario": 1, "id_registro": 710, "hora_entrada": "2026-11-23T14:20:00+00:00", "observaciones": "Pico vespertino", "total_personas": 29, "total_recaudado": 525.00, "cantidad_tarifa_15": 11, "cantidad_tarifa_20": 18}	\N	2026-11-23 19:09:19.630741+00
1855	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-23T19:09:19.630741+00:00", "id_jornada": 62, "id_usuario": 1, "id_registro": 711, "hora_entrada": "2026-11-23T15:00:00+00:00", "observaciones": "Ingreso 15:00", "total_personas": 16, "total_recaudado": 290.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 10}	\N	2026-11-23 19:09:19.630741+00
1856	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.18.0.3	2026-11-23 19:10:15.314544+00
1857	\N	IoT / Telemetría	PRUEBA_ALERTA_SENSOR	sensor_ph	{"motivo": "sin conexión", "sensor": "pH", "es_prueba": true, "valor_estimado": 7.41, "notificacion_email": false, "notificacion_whatsapp": false}	\N	2026-11-23 19:19:29.607766+00
1858	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.18.0.3	2026-11-23 19:24:32.912524+00
1859	\N	IoT / Telemetría	ALERTA_SENSOR_DESCONECTADO	sensor_turbidez	{"motivo": "sin conexión", "sensor": "turbidez", "es_prueba": false, "valor_estimado": 1.997, "notificacion_email": false, "notificacion_whatsapp": false}	\N	2026-11-23 19:24:45.397742+00
1860	\N	IoT / Telemetría	ALERTA_SENSOR_DESCONECTADO	sensor_temperatura	{"motivo": "sin conexión", "sensor": "temperatura", "es_prueba": false, "valor_estimado": 27.957, "notificacion_email": false, "notificacion_whatsapp": false}	\N	2026-11-23 19:24:45.398061+00
1861	\N	IoT / Telemetría	ALERTA_SENSOR_DESCONECTADO	sensor_ph	{"motivo": "sin conexión", "sensor": "pH", "es_prueba": false, "valor_estimado": 7.389, "notificacion_email": false, "notificacion_whatsapp": false}	\N	2026-11-23 19:24:46.15646+00
1862	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-23", "inicio": "2026-11-17", "registros": 73, "tipo_rango": "semana"}	\N	2026-11-23 19:27:40.9906+00
1863	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-23", "inicio": "2026-11-17", "registros": 73, "tipo_rango": "semana"}	\N	2026-11-23 19:27:42.842238+00
1864	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-23", "inicio": "2026-10-25", "registros": 430, "tipo_rango": "mes"}	\N	2026-11-23 19:27:50.96012+00
1865	\N	Reportes	CONSULTAR	reporte_calidad_agua	{"fin": "2026-11-23", "inicio": "2026-11-23", "registros": 8, "tipo_rango": "hoy"}	\N	2026-11-23 19:31:46.132324+00
1866	\N	IoT / Telemetría	PRUEBA_ALERTA_SENSOR	sensor_ph	{"motivo": "sin conexión", "sensor": "pH", "es_prueba": true, "valor_estimado": 7.41, "notificacion_email": false, "notificacion_whatsapp": false}	\N	2026-11-23 19:32:18.583374+00
1878	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 714, "hora_entrada": "2026-11-27T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-11-27 13:21:38.762079+00
1879	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 715, "hora_entrada": "2026-11-27T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-11-27 13:21:38.762079+00
1880	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 716, "hora_entrada": "2026-11-27T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-11-27 13:21:38.762079+00
1881	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 717, "hora_entrada": "2026-11-27T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-11-27 13:21:38.762079+00
1882	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 718, "hora_entrada": "2026-11-27T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-11-27 13:21:38.762079+00
1883	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 719, "hora_entrada": "2026-11-27T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-11-27 13:21:38.762079+00
1884	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 720, "hora_entrada": "2026-11-27T16:05:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-11-27 13:21:38.762079+00
1885	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 721, "hora_entrada": "2026-11-27T17:00:00+00:00", "observaciones": "Turno vespertino (5:00 PM)", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-27 13:21:38.762079+00
1886	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.19.0.3	2026-11-27 12:08:50.379779+00
1887	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 712, "hora_entrada": "2026-11-27T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-27 16:13:52.959261+00
1888	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 713, "hora_entrada": "2026-11-27T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 12, "total_recaudado": 220.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 8}	\N	2026-11-27 16:13:52.959261+00
1889	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 714, "hora_entrada": "2026-11-27T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-11-27 16:13:52.959261+00
1890	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 715, "hora_entrada": "2026-11-27T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 35, "total_recaudado": 640.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 23}	\N	2026-11-27 16:13:52.959261+00
1891	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 716, "hora_entrada": "2026-11-27T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 30, "total_recaudado": 550.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 20}	\N	2026-11-27 16:13:52.959261+00
1892	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 717, "hora_entrada": "2026-11-27T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 25, "total_recaudado": 460.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 17}	\N	2026-11-27 16:13:52.959261+00
1893	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 718, "hora_entrada": "2026-11-27T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 28, "total_recaudado": 520.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 20}	\N	2026-11-27 16:13:52.959261+00
1894	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 719, "hora_entrada": "2026-11-27T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-11-27 16:13:52.959261+00
1895	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 720, "hora_entrada": "2026-11-27T16:05:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 10, "total_recaudado": 180.00, "cantidad_tarifa_15": 4, "cantidad_tarifa_20": 6}	\N	2026-11-27 16:13:52.959261+00
1896	1	aforo_manual	DELETE	aforo_manual	{"creado_en": "2026-11-27T13:21:38.762079+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 721, "hora_entrada": "2026-11-27T17:00:00+00:00", "observaciones": "Turno vespertino (5:00 PM)", "total_personas": 5, "total_recaudado": 90.00, "cantidad_tarifa_15": 2, "cantidad_tarifa_20": 3}	\N	2026-11-27 16:13:52.959261+00
1907	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.19.0.3	2026-11-27 12:24:20.115776+00
1897	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T16:13:54.506286+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 722, "hora_entrada": "2026-11-27T08:15:00+00:00", "observaciones": "Apertura temprana", "total_personas": 7, "total_recaudado": 125.00, "cantidad_tarifa_15": 3, "cantidad_tarifa_20": 4}	\N	2026-11-27 16:13:54.506286+00
1898	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T16:13:54.506286+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 723, "hora_entrada": "2026-11-27T09:10:00+00:00", "observaciones": "Entrada matutina familias", "total_personas": 16, "total_recaudado": 290.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 10}	\N	2026-11-27 16:13:54.506286+00
1899	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T16:13:54.506286+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 724, "hora_entrada": "2026-11-27T10:05:00+00:00", "observaciones": "Grupo escolar / recreativo", "total_personas": 26, "total_recaudado": 470.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 16}	\N	2026-11-27 16:13:54.506286+00
1900	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T16:13:54.506286+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 725, "hora_entrada": "2026-11-27T11:15:00+00:00", "observaciones": "Pico de mañana", "total_personas": 39, "total_recaudado": 710.00, "cantidad_tarifa_15": 14, "cantidad_tarifa_20": 25}	\N	2026-11-27 16:13:54.506286+00
1901	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T16:13:54.506286+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 726, "hora_entrada": "2026-11-27T12:20:00+00:00", "observaciones": "Entradas mediodía", "total_personas": 34, "total_recaudado": 620.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 22}	\N	2026-11-27 16:13:54.506286+00
1902	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T16:13:54.506286+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 727, "hora_entrada": "2026-11-27T13:30:00+00:00", "observaciones": "Turno tarde", "total_personas": 29, "total_recaudado": 530.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 19}	\N	2026-11-27 16:13:54.506286+00
1903	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T16:13:54.506286+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 728, "hora_entrada": "2026-11-27T14:15:00+00:00", "observaciones": "Pico vespertino", "total_personas": 36, "total_recaudado": 660.00, "cantidad_tarifa_15": 12, "cantidad_tarifa_20": 24}	\N	2026-11-27 16:13:54.506286+00
1904	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T16:13:54.506286+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 729, "hora_entrada": "2026-11-27T15:10:00+00:00", "observaciones": "Tarde familiar", "total_personas": 28, "total_recaudado": 510.00, "cantidad_tarifa_15": 10, "cantidad_tarifa_20": 18}	\N	2026-11-27 16:13:54.506286+00
1905	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T16:13:54.506286+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 730, "hora_entrada": "2026-11-27T16:05:00+00:00", "observaciones": "Tarde recreativa", "total_personas": 22, "total_recaudado": 400.00, "cantidad_tarifa_15": 8, "cantidad_tarifa_20": 14}	\N	2026-11-27 16:13:54.506286+00
1906	1	aforo_manual	INSERT	aforo_manual	{"creado_en": "2026-11-27T16:13:54.506286+00:00", "id_jornada": 67, "id_usuario": 1, "id_registro": 731, "hora_entrada": "2026-11-27T17:00:00+00:00", "observaciones": "Turno vespertino (5:00 PM)", "total_personas": 18, "total_recaudado": 330.00, "cantidad_tarifa_15": 6, "cantidad_tarifa_20": 12}	\N	2026-11-27 16:13:54.506286+00
1908	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9877.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9882.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-27 16:24:36.712066+00
1909	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-27T16:24:36.712066+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 106, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9877.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-27 16:24:36.712066+00
1910	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9827.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9877.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-27 16:25:39.010507+00
1911	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 50.00, "fecha_hora": "2026-11-27T16:25:39.010507+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 107, "observaciones": "Salida automática por dosificación parcial: 50.0g (2.5L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9827.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-27 16:25:39.010507+00
1912	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9822.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9827.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-27 16:27:36.261475+00
1913	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-27T16:27:36.261475+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 108, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9822.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-27 16:27:36.261475+00
1914	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9772.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9822.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-27 16:29:42.663802+00
1915	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 50.00, "fecha_hora": "2026-11-27T16:29:42.663802+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 109, "observaciones": "Salida automática por dosificación parcial: 50.0g (2.5L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9772.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-27 16:29:42.663802+00
1922	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.19.0.3	2026-11-27 12:40:21.499198+00
1927	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9637.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9642.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-27 16:43:35.243439+00
1928	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-27T16:43:35.243439+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 115, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9637.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-27 16:43:35.243439+00
1916	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9722.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9772.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-27 16:30:57.340651+00
1917	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 50.00, "fecha_hora": "2026-11-27T16:30:57.340651+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 110, "observaciones": "Salida automática por dosificación parcial: 50.0g (2.5L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9722.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-27 16:30:57.340651+00
1918	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9717.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9722.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-27 16:33:11.865701+00
1919	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 5.00, "fecha_hora": "2026-11-27T16:33:11.865701+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 111, "observaciones": "Salida automática por dosificación parcial: 5.0g (0.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9717.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-27 16:33:11.865701+00
1920	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9692.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9717.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-27 16:34:09.717083+00
1921	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-27T16:34:09.717083+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 112, "observaciones": "Salida automática por dosificación parcial: 25.0g (1.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9692.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-27 16:34:09.717083+00
1923	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9667.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9692.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-27 16:41:37.338556+00
1924	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-27T16:41:37.338556+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 113, "observaciones": "Salida automática por dosificación parcial: 25.0g (1.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9667.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-27 16:41:37.338556+00
1925	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9642.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9667.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-27 16:42:36.874477+00
1926	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-27T16:42:36.874477+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 114, "observaciones": "Salida automática por dosificación parcial: 25.0g (1.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9642.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-27 16:42:36.874477+00
1929	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9612.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9637.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-27 16:43:58.524434+00
1930	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-27T16:43:58.524434+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 116, "observaciones": "Salida automática por dosificación parcial: 25.0g (1.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9612.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-27 16:43:58.524434+00
1931	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9587.00, "stock_minimo": 5.00, "unidad_medida": "g"}, "anterior": {"sigla": "COB", "activo": true, "nombre": "Sulfato de Cobre", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 3, "stock_actual": 9612.00, "stock_minimo": 5.00, "unidad_medida": "g"}}	\N	2026-11-27 16:46:13.040929+00
1932	\N	movimiento_inventario	INSERT	movimiento_inventario	{"cantidad": 25.00, "fecha_hora": "2026-11-27T16:46:13.040929+00:00", "id_usuario": null, "sigla_origen": "DOS", "id_movimiento": 117, "observaciones": "Salida automática por dosificación parcial: 25.0g (1.25L)", "sigla_quimico": "COB", "id_dosificacion": null, "stock_resultante": 9587.00, "sigla_tipo_movimiento": "SAL"}	\N	2026-11-27 16:46:13.040929+00
1933	1	Autenticación	LOGIN_SUCCESS	usuario	{"correo": "shakiraog2005@gmail.com", "sigla_rol": "ADM"}	172.19.0.3	2026-11-27 13:35:03.353865+00
\.


--
-- TOC entry 4358 (class 0 OID 17824)
-- Dependencies: 410
-- Data for Name: medicion; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.medicion (id_medicion, id_jornada, fecha_hora, ph, turbidez, temperatura) FROM stdin;
623	15	2026-10-01 14:00:00+00	7.66	4.00	26.90
624	15	2026-10-01 15:00:00+00	7.48	3.35	28.60
625	15	2026-10-01 16:00:00+00	7.54	3.30	28.00
626	15	2026-10-01 17:00:00+00	7.53	2.49	26.80
627	15	2026-10-01 18:00:00+00	7.43	1.86	27.20
628	15	2026-10-01 19:00:00+00	7.31	1.41	27.60
629	15	2026-10-01 20:00:00+00	7.31	1.29	26.50
630	16	2026-10-02 08:00:00+00	7.40	0.95	27.30
631	16	2026-10-02 09:00:00+00	7.47	2.60	27.00
632	16	2026-10-02 10:00:00+00	7.45	2.03	27.20
633	16	2026-10-02 11:00:00+00	7.42	3.11	27.60
634	16	2026-10-02 12:00:00+00	7.60	3.07	27.50
635	16	2026-10-02 13:00:00+00	7.43	3.46	27.20
636	16	2026-10-02 14:00:00+00	7.58	4.10	27.60
637	16	2026-10-02 15:00:00+00	7.58	3.32	27.80
638	16	2026-10-02 16:00:00+00	7.50	4.05	27.10
639	16	2026-10-02 17:00:00+00	7.63	2.49	27.90
640	16	2026-10-02 18:00:00+00	7.32	2.13	27.10
641	16	2026-10-02 19:00:00+00	7.32	2.06	27.20
642	16	2026-10-02 20:00:00+00	7.32	2.00	27.60
643	17	2026-10-03 08:00:00+00	7.31	1.16	27.30
644	17	2026-10-03 09:00:00+00	7.25	3.02	26.70
645	17	2026-10-03 10:00:00+00	7.57	2.34	27.50
646	17	2026-10-03 11:00:00+00	7.47	3.96	27.80
647	17	2026-10-03 12:00:00+00	7.65	4.17	27.20
648	17	2026-10-03 13:00:00+00	7.62	4.82	27.10
649	17	2026-10-03 14:00:00+00	7.58	5.04	28.00
650	17	2026-10-03 15:00:00+00	7.64	4.79	28.60
651	17	2026-10-03 16:00:00+00	7.56	4.39	27.20
652	17	2026-10-03 17:00:00+00	7.39	3.49	27.20
653	17	2026-10-03 18:00:00+00	7.45	3.33	27.90
654	17	2026-10-03 19:00:00+00	7.52	1.55	27.20
655	17	2026-10-03 20:00:00+00	7.40	1.15	27.70
656	18	2026-10-04 08:00:00+00	7.44	1.63	27.20
657	18	2026-10-04 09:00:00+00	7.40	3.01	27.10
658	18	2026-10-04 10:00:00+00	7.53	2.74	27.80
659	18	2026-10-04 11:00:00+00	7.68	3.29	27.60
660	18	2026-10-04 12:00:00+00	7.56	4.11	27.60
661	18	2026-10-04 13:00:00+00	7.52	4.10	27.50
662	18	2026-10-04 14:00:00+00	7.51	3.22	28.20
663	18	2026-10-04 15:00:00+00	7.64	4.66	27.70
664	18	2026-10-04 16:00:00+00	7.74	3.42	27.70
665	18	2026-10-04 17:00:00+00	7.38	2.76	27.00
666	18	2026-10-04 18:00:00+00	7.36	2.51	27.20
667	18	2026-10-04 19:00:00+00	7.39	1.63	27.20
668	18	2026-10-04 20:00:00+00	7.55	1.36	27.90
669	19	2026-10-05 08:00:00+00	7.29	1.41	28.00
670	19	2026-10-05 09:00:00+00	7.44	1.83	27.70
671	19	2026-10-05 10:00:00+00	7.69	2.42	28.00
672	19	2026-10-05 11:00:00+00	7.62	2.88	28.70
673	19	2026-10-05 12:00:00+00	7.41	4.47	28.40
674	19	2026-10-05 13:00:00+00	7.58	3.17	28.50
675	19	2026-10-05 14:00:00+00	7.74	4.24	28.70
676	19	2026-10-05 15:00:00+00	7.21	4.16	27.60
677	19	2026-10-05 16:00:00+00	7.43	2.91	28.40
678	19	2026-10-05 17:00:00+00	7.44	3.23	27.30
679	19	2026-10-05 18:00:00+00	7.52	2.30	28.30
680	19	2026-10-05 19:00:00+00	7.48	1.33	27.80
681	19	2026-10-05 20:00:00+00	7.36	0.95	27.70
682	5	2026-10-06 08:00:00+00	7.44	1.01	26.70
683	5	2026-10-06 09:00:00+00	7.52	1.74	27.80
684	5	2026-10-06 10:00:00+00	7.52	2.40	27.60
685	5	2026-10-06 11:00:00+00	7.58	3.14	27.40
686	5	2026-10-06 12:00:00+00	7.46	3.46	27.90
687	5	2026-10-06 13:00:00+00	7.57	3.39	27.10
688	5	2026-10-06 14:00:00+00	7.65	3.95	27.90
689	5	2026-10-06 15:00:00+00	7.55	2.93	27.80
690	5	2026-10-06 16:00:00+00	7.53	3.37	28.00
691	5	2026-10-06 17:00:00+00	7.38	2.43	28.00
692	5	2026-10-06 18:00:00+00	7.57	2.30	27.50
693	5	2026-10-06 19:00:00+00	7.12	1.15	27.10
694	5	2026-10-06 20:00:00+00	7.22	2.28	26.90
695	6	2026-10-07 08:00:00+00	7.58	1.28	26.40
696	6	2026-10-07 09:00:00+00	7.37	2.51	26.90
697	6	2026-10-07 10:00:00+00	7.36	2.16	27.00
698	6	2026-10-07 11:00:00+00	7.43	2.41	27.50
699	6	2026-10-07 12:00:00+00	7.50	3.88	26.70
700	6	2026-10-07 13:00:00+00	7.54	3.50	27.20
701	6	2026-10-07 14:00:00+00	7.70	3.88	27.30
702	6	2026-10-07 15:00:00+00	7.46	3.92	27.40
703	6	2026-10-07 16:00:00+00	7.47	3.81	26.80
704	6	2026-10-07 17:00:00+00	7.33	2.81	26.60
705	6	2026-10-07 18:00:00+00	7.37	1.67	26.50
706	6	2026-10-07 19:00:00+00	7.61	1.85	26.80
707	6	2026-10-07 20:00:00+00	7.49	2.19	26.30
708	20	2026-10-08 08:00:00+00	7.36	1.45	26.40
709	20	2026-10-08 09:00:00+00	7.41	2.08	26.80
710	20	2026-10-08 10:00:00+00	7.44	2.00	27.80
711	20	2026-10-08 11:00:00+00	7.38	3.39	27.10
712	20	2026-10-08 12:00:00+00	7.65	3.55	27.30
713	20	2026-10-08 13:00:00+00	7.59	5.17	28.50
714	20	2026-10-08 14:00:00+00	7.62	4.36	28.10
715	20	2026-10-08 15:00:00+00	7.53	4.37	28.30
716	20	2026-10-08 16:00:00+00	7.44	3.84	28.40
717	20	2026-10-08 17:00:00+00	7.51	3.25	27.60
718	20	2026-10-08 18:00:00+00	7.51	2.53	28.50
719	20	2026-10-08 19:00:00+00	7.42	2.53	27.50
720	20	2026-10-08 20:00:00+00	7.18	1.46	26.80
721	21	2026-10-09 08:00:00+00	7.40	2.30	27.50
722	21	2026-10-09 09:00:00+00	7.32	1.29	26.30
723	21	2026-10-09 10:00:00+00	7.34	2.57	26.80
724	21	2026-10-09 11:00:00+00	7.51	4.33	27.70
103	4	2026-09-23 21:20:41.838121+00	7.00	3.00	28.00
104	4	2026-09-23 21:33:51.195121+00	8.00	5.00	28.00
725	21	2026-10-09 12:00:00+00	7.48	3.62	28.20
726	21	2026-10-09 13:00:00+00	7.37	3.69	28.10
727	21	2026-10-09 14:00:00+00	7.53	3.26	28.10
728	21	2026-10-09 15:00:00+00	7.57	4.04	28.70
729	21	2026-10-09 16:00:00+00	7.57	3.70	27.90
730	21	2026-10-09 17:00:00+00	7.31	1.99	27.30
731	21	2026-10-09 18:00:00+00	7.38	2.95	27.80
732	21	2026-10-09 19:00:00+00	7.36	1.62	28.10
733	21	2026-10-09 20:00:00+00	7.30	0.95	27.10
734	7	2026-10-10 08:00:00+00	7.32	2.20	26.80
735	7	2026-10-10 09:00:00+00	7.51	1.65	27.60
736	7	2026-10-10 10:00:00+00	7.35	2.54	27.20
737	7	2026-10-10 11:00:00+00	7.57	4.58	27.40
738	7	2026-10-10 12:00:00+00	7.67	5.26	27.80
739	7	2026-10-10 13:00:00+00	7.43	4.35	27.70
740	7	2026-10-10 14:00:00+00	7.55	4.32	27.40
741	7	2026-10-10 15:00:00+00	7.57	4.87	28.30
742	7	2026-10-10 16:00:00+00	7.55	5.21	27.00
743	7	2026-10-10 17:00:00+00	7.43	2.62	27.90
744	7	2026-10-10 18:00:00+00	7.47	3.29	28.10
745	7	2026-10-10 19:00:00+00	7.42	2.22	26.90
746	7	2026-10-10 20:00:00+00	7.35	1.02	27.00
747	8	2026-10-11 08:00:00+00	7.49	1.14	27.50
748	8	2026-10-11 09:00:00+00	7.47	2.35	27.80
877	12	2026-10-21 08:00:00+00	7.37	1.41	26.00
878	12	2026-10-21 09:00:00+00	7.60	2.83	26.80
879	12	2026-10-21 10:00:00+00	7.48	2.34	26.50
880	12	2026-10-21 11:00:00+00	7.43	4.13	27.30
881	12	2026-10-21 12:00:00+00	7.54	3.82	27.30
882	12	2026-10-21 13:00:00+00	7.63	4.41	27.20
883	12	2026-10-21 14:00:00+00	7.57	3.69	27.10
884	12	2026-10-21 15:00:00+00	7.58	4.09	27.00
885	12	2026-10-21 16:00:00+00	7.54	3.66	26.80
886	12	2026-10-21 17:00:00+00	7.31	2.77	27.20
887	12	2026-10-21 18:00:00+00	7.40	2.91	26.90
888	12	2026-10-21 19:00:00+00	7.54	1.71	26.80
889	12	2026-10-21 20:00:00+00	7.28	1.56	25.90
890	28	2026-10-22 08:00:00+00	7.35	1.35	26.60
891	28	2026-10-22 09:00:00+00	7.23	1.80	27.60
892	28	2026-10-22 10:00:00+00	7.45	2.26	26.70
893	28	2026-10-22 11:00:00+00	7.55	3.81	27.20
894	28	2026-10-22 12:00:00+00	7.31	3.88	27.50
895	28	2026-10-22 13:00:00+00	7.38	3.65	28.20
896	28	2026-10-22 14:00:00+00	7.42	3.40	27.50
897	28	2026-10-22 15:00:00+00	7.50	3.87	27.10
898	28	2026-10-22 16:00:00+00	7.50	3.27	27.30
899	28	2026-10-22 17:00:00+00	7.31	2.71	27.10
900	28	2026-10-22 18:00:00+00	7.58	2.23	26.70
901	28	2026-10-22 19:00:00+00	7.46	0.95	26.60
902	28	2026-10-22 20:00:00+00	7.25	1.23	27.00
903	29	2026-10-23 08:00:00+00	7.35	1.16	26.80
904	29	2026-10-23 09:00:00+00	7.39	2.17	26.30
905	29	2026-10-23 10:00:00+00	7.27	2.24	26.50
906	29	2026-10-23 11:00:00+00	7.39	3.47	26.70
907	29	2026-10-23 12:00:00+00	7.62	3.13	27.50
908	29	2026-10-23 13:00:00+00	7.47	3.92	26.90
909	29	2026-10-23 14:00:00+00	7.47	4.11	27.60
910	29	2026-10-23 15:00:00+00	7.52	3.95	27.00
911	29	2026-10-23 16:00:00+00	7.21	3.39	27.80
912	29	2026-10-23 17:00:00+00	7.42	2.54	27.30
913	29	2026-10-23 18:00:00+00	7.41	2.29	27.00
914	29	2026-10-23 19:00:00+00	7.48	2.23	26.20
915	29	2026-10-23 20:00:00+00	7.43	1.22	26.70
916	30	2026-10-24 08:00:00+00	7.35	0.95	26.30
917	30	2026-10-24 09:00:00+00	7.48	3.47	26.50
918	30	2026-10-24 10:00:00+00	7.46	2.62	27.20
919	30	2026-10-24 11:00:00+00	7.49	4.31	26.80
920	30	2026-10-24 12:00:00+00	7.64	5.65	26.90
921	30	2026-10-24 13:00:00+00	7.73	5.13	26.80
922	30	2026-10-24 14:00:00+00	7.38	5.19	28.00
923	30	2026-10-24 15:00:00+00	7.41	3.87	27.10
924	30	2026-10-24 16:00:00+00	7.33	4.96	27.00
925	30	2026-10-24 17:00:00+00	7.38	2.98	26.80
926	30	2026-10-24 18:00:00+00	7.44	2.34	26.70
927	30	2026-10-24 19:00:00+00	7.58	1.78	26.80
928	30	2026-10-24 20:00:00+00	7.49	1.86	26.80
929	13	2026-10-25 08:00:00+00	7.39	1.52	26.50
930	13	2026-10-25 09:00:00+00	7.39	3.09	25.90
931	13	2026-10-25 10:00:00+00	7.54	2.81	26.90
932	13	2026-10-25 11:00:00+00	7.59	2.94	26.70
933	13	2026-10-25 12:00:00+00	7.44	4.50	27.10
934	13	2026-10-25 13:00:00+00	7.56	3.97	27.40
935	13	2026-10-25 14:00:00+00	7.70	4.20	26.80
936	13	2026-10-25 15:00:00+00	7.54	4.28	27.10
937	13	2026-10-25 16:00:00+00	7.49	4.49	26.90
938	13	2026-10-25 17:00:00+00	7.53	3.13	26.80
939	13	2026-10-25 18:00:00+00	7.50	2.95	26.80
940	13	2026-10-25 19:00:00+00	7.54	1.86	26.70
941	13	2026-10-25 20:00:00+00	7.32	1.56	25.80
942	14	2026-10-26 08:00:00+00	7.54	1.25	25.70
943	14	2026-10-26 09:00:00+00	7.39	2.05	25.70
944	14	2026-10-26 10:00:00+00	7.49	2.32	26.80
945	14	2026-10-26 11:00:00+00	7.50	2.84	26.50
946	14	2026-10-26 12:00:00+00	7.69	3.50	26.20
947	14	2026-10-26 13:00:00+00	7.41	4.02	25.80
948	14	2026-10-26 14:00:00+00	7.44	3.33	27.30
949	14	2026-10-26 15:00:00+00	7.38	3.97	26.40
950	14	2026-10-26 16:00:00+00	7.41	3.70	26.80
951	14	2026-10-26 17:00:00+00	7.43	2.42	25.90
952	14	2026-10-26 18:00:00+00	7.46	2.51	26.00
953	14	2026-10-26 19:00:00+00	7.50	1.85	26.00
954	14	2026-10-26 20:00:00+00	7.49	1.55	25.50
955	31	2026-10-27 08:00:00+00	7.38	1.88	27.20
956	31	2026-10-27 09:00:00+00	7.41	2.00	26.70
957	31	2026-10-27 10:00:00+00	7.41	2.40	26.60
958	31	2026-10-27 11:00:00+00	7.51	4.11	27.00
959	31	2026-10-27 12:00:00+00	7.58	3.04	27.20
960	31	2026-10-27 13:00:00+00	7.55	4.05	27.20
961	31	2026-10-27 14:00:00+00	7.53	3.92	27.70
962	31	2026-10-27 15:00:00+00	7.69	2.67	27.60
963	31	2026-10-27 16:00:00+00	7.55	4.78	27.30
964	31	2026-10-27 17:00:00+00	7.61	3.42	26.90
965	31	2026-10-27 18:00:00+00	7.44	1.43	27.30
966	31	2026-10-27 19:00:00+00	7.34	1.71	26.60
967	31	2026-10-27 20:00:00+00	7.17	1.53	27.10
968	32	2026-10-28 08:00:00+00	7.41	0.95	26.10
969	32	2026-10-28 09:00:00+00	7.37	1.74	26.90
970	32	2026-10-28 10:00:00+00	7.38	2.26	27.80
971	32	2026-10-28 11:00:00+00	7.54	2.88	27.80
972	32	2026-10-28 12:00:00+00	7.65	3.97	27.00
973	32	2026-10-28 13:00:00+00	7.71	3.70	27.20
974	32	2026-10-28 14:00:00+00	7.58	3.73	27.20
975	32	2026-10-28 15:00:00+00	7.57	3.44	27.10
976	32	2026-10-28 16:00:00+00	7.55	3.38	26.90
977	32	2026-10-28 17:00:00+00	7.32	2.49	27.20
978	32	2026-10-28 18:00:00+00	7.51	2.27	27.30
979	32	2026-10-28 19:00:00+00	7.53	1.93	27.00
980	32	2026-10-28 20:00:00+00	7.30	1.33	25.80
981	33	2026-10-29 08:00:00+00	7.38	1.10	26.50
982	33	2026-10-29 09:00:00+00	7.40	1.97	27.10
983	33	2026-10-29 10:00:00+00	7.47	2.21	27.40
984	33	2026-10-29 11:00:00+00	7.45	3.42	27.20
985	33	2026-10-29 12:00:00+00	7.57	3.24	26.80
986	33	2026-10-29 13:00:00+00	7.43	3.00	27.50
987	33	2026-10-29 14:00:00+00	7.63	3.58	27.30
988	33	2026-10-29 15:00:00+00	7.57	3.95	26.90
749	8	2026-10-11 10:00:00+00	7.43	2.15	27.20
750	8	2026-10-11 11:00:00+00	7.58	3.60	28.40
751	8	2026-10-11 12:00:00+00	7.29	4.90	28.70
752	8	2026-10-11 13:00:00+00	7.63	4.09	28.60
753	8	2026-10-11 14:00:00+00	7.54	5.30	27.70
754	8	2026-10-11 15:00:00+00	7.55	5.04	27.80
755	8	2026-10-11 16:00:00+00	7.52	4.99	28.10
756	8	2026-10-11 17:00:00+00	7.17	2.56	27.70
757	8	2026-10-11 18:00:00+00	7.38	2.40	26.90
758	8	2026-10-11 19:00:00+00	7.40	2.39	27.10
759	8	2026-10-11 20:00:00+00	7.35	1.08	27.90
760	9	2026-10-12 08:00:00+00	7.35	0.95	27.20
761	9	2026-10-12 09:00:00+00	7.35	2.07	26.50
762	9	2026-10-12 10:00:00+00	7.27	2.40	26.90
763	9	2026-10-12 11:00:00+00	7.57	3.79	27.80
764	9	2026-10-12 12:00:00+00	7.45	3.44	27.80
765	9	2026-10-12 13:00:00+00	7.69	3.10	28.40
766	9	2026-10-12 14:00:00+00	7.69	4.77	27.80
767	9	2026-10-12 15:00:00+00	7.69	3.51	28.10
768	9	2026-10-12 16:00:00+00	7.61	4.26	27.10
769	9	2026-10-12 17:00:00+00	7.43	2.75	27.40
770	9	2026-10-12 18:00:00+00	7.34	2.87	28.10
771	9	2026-10-12 19:00:00+00	7.57	1.72	27.80
772	9	2026-10-12 20:00:00+00	7.25	1.80	26.80
773	22	2026-10-13 08:00:00+00	7.38	1.45	26.70
774	22	2026-10-13 09:00:00+00	7.56	1.67	27.20
775	22	2026-10-13 10:00:00+00	7.37	2.67	27.00
776	22	2026-10-13 11:00:00+00	7.54	2.58	27.50
777	22	2026-10-13 12:00:00+00	7.55	4.27	27.60
778	22	2026-10-13 13:00:00+00	7.41	4.34	27.70
779	22	2026-10-13 14:00:00+00	7.34	4.02	27.90
780	22	2026-10-13 15:00:00+00	7.50	3.28	27.30
781	22	2026-10-13 16:00:00+00	7.52	3.44	28.10
782	22	2026-10-13 17:00:00+00	7.35	2.23	28.10
783	22	2026-10-13 18:00:00+00	7.27	1.95	27.50
784	22	2026-10-13 19:00:00+00	7.41	1.54	27.70
785	22	2026-10-13 20:00:00+00	7.45	1.40	27.00
786	10	2026-10-14 08:00:00+00	7.46	1.44	27.00
787	10	2026-10-14 09:00:00+00	7.27	2.18	27.40
788	10	2026-10-14 10:00:00+00	7.45	2.46	27.70
789	10	2026-10-14 11:00:00+00	7.44	3.42	27.60
790	10	2026-10-14 12:00:00+00	7.37	3.63	27.70
791	10	2026-10-14 13:00:00+00	7.42	4.04	27.80
792	10	2026-10-14 14:00:00+00	7.35	3.58	28.30
793	10	2026-10-14 15:00:00+00	7.49	3.96	28.40
794	10	2026-10-14 16:00:00+00	7.57	4.44	27.20
795	10	2026-10-14 17:00:00+00	7.34	2.82	27.50
796	10	2026-10-14 18:00:00+00	7.40	2.31	27.30
797	10	2026-10-14 19:00:00+00	7.33	1.57	27.60
798	10	2026-10-14 20:00:00+00	7.30	1.23	26.80
799	23	2026-10-15 08:00:00+00	7.36	1.08	26.70
800	23	2026-10-15 09:00:00+00	7.28	1.69	27.10
801	23	2026-10-15 10:00:00+00	7.45	2.89	26.80
802	23	2026-10-15 11:00:00+00	7.39	3.94	27.40
803	23	2026-10-15 12:00:00+00	7.42	4.09	27.30
804	23	2026-10-15 13:00:00+00	7.58	4.03	27.40
805	23	2026-10-15 14:00:00+00	7.62	3.26	27.70
806	23	2026-10-15 15:00:00+00	7.64	4.02	27.50
807	23	2026-10-15 16:00:00+00	7.45	3.71	27.90
808	23	2026-10-15 17:00:00+00	7.34	2.62	27.60
809	23	2026-10-15 18:00:00+00	7.27	2.23	26.60
810	23	2026-10-15 19:00:00+00	7.49	1.33	27.30
811	23	2026-10-15 20:00:00+00	7.30	1.06	27.40
812	24	2026-10-16 08:00:00+00	7.38	1.98	26.70
813	24	2026-10-16 09:00:00+00	7.30	2.21	27.00
814	24	2026-10-16 10:00:00+00	7.33	2.68	27.60
815	24	2026-10-16 11:00:00+00	7.51	3.45	26.40
816	24	2026-10-16 12:00:00+00	7.47	2.91	27.90
817	24	2026-10-16 13:00:00+00	7.53	3.84	27.70
818	24	2026-10-16 14:00:00+00	7.45	3.88	27.00
819	24	2026-10-16 15:00:00+00	7.40	3.55	27.60
820	24	2026-10-16 16:00:00+00	7.61	3.39	27.30
821	24	2026-10-16 17:00:00+00	7.57	3.15	27.00
822	24	2026-10-16 18:00:00+00	7.26	3.02	27.60
823	24	2026-10-16 19:00:00+00	7.45	1.50	26.30
824	24	2026-10-16 20:00:00+00	7.55	0.95	27.20
825	25	2026-10-17 08:00:00+00	7.19	1.62	26.80
826	25	2026-10-17 09:00:00+00	7.29	3.48	26.40
827	25	2026-10-17 10:00:00+00	7.39	3.12	26.70
828	25	2026-10-17 11:00:00+00	7.48	4.56	27.20
829	25	2026-10-17 12:00:00+00	7.55	4.39	27.50
830	25	2026-10-17 13:00:00+00	7.54	5.60	27.50
831	25	2026-10-17 14:00:00+00	7.49	4.75	27.90
832	25	2026-10-17 15:00:00+00	7.58	4.48	27.90
833	25	2026-10-17 16:00:00+00	7.55	5.54	27.30
834	25	2026-10-17 17:00:00+00	7.45	1.82	27.40
835	25	2026-10-17 18:00:00+00	7.46	2.99	26.20
836	25	2026-10-17 19:00:00+00	7.18	1.51	26.60
837	25	2026-10-17 20:00:00+00	7.45	0.95	27.00
838	11	2026-10-18 08:00:00+00	7.30	1.49	26.30
839	11	2026-10-18 09:00:00+00	7.26	2.35	26.20
840	11	2026-10-18 10:00:00+00	7.34	3.04	25.80
841	11	2026-10-18 11:00:00+00	7.46	5.65	26.70
842	11	2026-10-18 12:00:00+00	7.73	3.87	27.20
843	11	2026-10-18 13:00:00+00	7.71	4.89	26.10
844	11	2026-10-18 14:00:00+00	7.51	3.95	27.00
845	11	2026-10-18 15:00:00+00	7.53	4.69	27.30
846	11	2026-10-18 16:00:00+00	7.58	5.05	26.00
847	11	2026-10-18 17:00:00+00	7.47	3.12	26.10
848	11	2026-10-18 18:00:00+00	7.45	2.99	25.10
849	11	2026-10-18 19:00:00+00	7.36	1.42	26.10
850	11	2026-10-18 20:00:00+00	7.20	0.95	25.70
851	26	2026-10-19 08:00:00+00	7.22	0.95	26.80
852	26	2026-10-19 09:00:00+00	7.40	2.32	27.10
853	26	2026-10-19 10:00:00+00	7.40	1.44	27.00
854	26	2026-10-19 11:00:00+00	7.38	2.91	26.90
855	26	2026-10-19 12:00:00+00	7.45	3.58	27.20
856	26	2026-10-19 13:00:00+00	7.50	4.07	28.20
857	26	2026-10-19 14:00:00+00	7.51	4.02	27.30
858	26	2026-10-19 15:00:00+00	7.48	3.04	27.20
859	26	2026-10-19 16:00:00+00	7.59	4.34	27.00
860	26	2026-10-19 17:00:00+00	7.52	2.71	26.90
861	26	2026-10-19 18:00:00+00	7.48	2.52	26.70
862	26	2026-10-19 19:00:00+00	7.28	1.51	27.00
863	26	2026-10-19 20:00:00+00	7.13	1.31	26.10
864	27	2026-10-20 08:00:00+00	7.30	1.20	27.20
865	27	2026-10-20 09:00:00+00	7.39	2.15	27.30
866	27	2026-10-20 10:00:00+00	7.40	1.65	27.50
867	27	2026-10-20 11:00:00+00	7.55	4.17	27.80
868	27	2026-10-20 12:00:00+00	7.45	4.15	27.70
869	27	2026-10-20 13:00:00+00	7.53	4.16	28.50
870	27	2026-10-20 14:00:00+00	7.25	3.84	27.30
871	27	2026-10-20 15:00:00+00	7.33	3.65	27.60
872	27	2026-10-20 16:00:00+00	7.56	3.53	27.00
873	27	2026-10-20 17:00:00+00	7.46	2.71	27.80
874	27	2026-10-20 18:00:00+00	7.36	2.47	27.50
875	27	2026-10-20 19:00:00+00	7.40	0.95	27.90
876	27	2026-10-20 20:00:00+00	7.32	1.05	27.00
989	33	2026-10-29 16:00:00+00	7.36	3.98	27.60
990	33	2026-10-29 17:00:00+00	7.36	2.80	27.50
991	33	2026-10-29 18:00:00+00	7.44	1.38	27.50
992	33	2026-10-29 19:00:00+00	7.46	1.53	27.00
993	33	2026-10-29 20:00:00+00	7.35	0.95	26.80
994	34	2026-10-30 08:00:00+00	7.59	0.95	27.00
995	34	2026-10-30 09:00:00+00	7.32	2.42	27.00
996	34	2026-10-30 10:00:00+00	7.43	2.60	27.50
997	34	2026-10-30 11:00:00+00	7.50	3.63	26.60
998	34	2026-10-30 12:00:00+00	7.56	4.12	27.40
999	34	2026-10-30 13:00:00+00	7.71	4.30	27.60
1000	34	2026-10-30 14:00:00+00	7.56	3.37	27.30
1001	34	2026-10-30 15:00:00+00	7.60	3.83	28.00
1002	34	2026-10-30 16:00:00+00	7.71	4.08	27.10
1003	34	2026-10-30 17:00:00+00	7.65	2.35	27.10
1004	34	2026-10-30 18:00:00+00	7.48	2.70	26.70
1005	34	2026-10-30 19:00:00+00	7.48	1.20	27.60
1006	34	2026-10-30 20:00:00+00	7.36	1.24	26.60
1007	35	2026-10-31 08:00:00+00	7.40	1.08	26.80
1020	35	2026-10-31 09:13:24.374216+00	2.22	0.00	\N
1021	35	2026-10-31 09:13:50.917224+00	2.22	0.00	17.12
1022	35	2026-10-31 09:13:54.649706+00	2.22	0.00	17.12
1023	35	2026-10-31 09:14:00.872652+00	2.22	0.00	17.12
1024	35	2026-10-31 09:14:04.578015+00	2.22	0.00	17.12
1025	35	2026-10-31 09:14:12.108495+00	2.22	0.00	17.12
617	15	2026-10-01 08:00:00+00	7.42	1.55	27.20
618	15	2026-10-01 09:00:00+00	7.37	1.46	27.40
619	15	2026-10-01 10:00:00+00	7.45	2.51	27.00
620	15	2026-10-01 11:00:00+00	7.60	2.96	27.00
621	15	2026-10-01 12:00:00+00	7.48	3.52	27.60
622	15	2026-10-01 13:00:00+00	7.48	4.20	28.30
1026	35	2026-10-31 09:14:15.845253+00	2.22	0.00	17.12
1027	35	2026-10-31 09:14:19.635721+00	2.22	0.00	17.06
1028	35	2026-10-31 09:14:29.540489+00	2.22	0.00	17.12
1029	35	2026-10-31 09:14:36.96191+00	2.22	0.00	17.12
1030	35	2026-10-31 09:14:45.67001+00	2.22	0.00	17.12
1031	35	2026-10-31 09:14:49.355436+00	2.22	0.00	17.12
1032	35	2026-10-31 09:15:02.763039+00	2.22	0.00	17.12
1033	35	2026-10-31 09:15:10.08324+00	2.22	0.00	17.12
1034	35	2026-10-31 09:15:23.61353+00	2.22	0.00	17.12
1035	35	2026-10-31 09:15:33.91393+00	2.22	0.00	17.12
1036	35	2026-10-31 09:16:54.308337+00	2.22	0.00	\N
1037	35	2026-10-31 09:16:57.926867+00	2.22	0.00	17.12
1038	35	2026-10-31 09:17:07.716903+00	2.22	0.00	17.12
1039	35	2026-10-31 09:17:17.637851+00	2.22	0.00	17.12
1040	35	2026-10-31 09:17:21.322794+00	2.22	0.00	17.12
1041	35	2026-10-31 09:17:31.038849+00	2.22	0.00	17.12
1042	35	2026-10-31 09:17:34.525908+00	2.22	0.00	17.12
1043	35	2026-10-31 09:17:44.209162+00	2.22	0.00	17.12
1044	35	2026-10-31 09:17:51.966255+00	2.22	0.00	17.12
1045	35	2026-10-31 09:18:01.724348+00	2.22	0.00	17.12
1046	35	2026-10-31 09:18:05.556593+00	2.22	0.00	17.12
1047	35	2026-10-31 09:18:12.787144+00	2.22	0.00	17.12
1048	35	2026-10-31 09:18:20.335827+00	2.22	0.00	17.12
1049	35	2026-10-31 09:18:30.177383+00	2.22	0.00	17.12
1050	35	2026-10-31 09:18:33.756327+00	2.22	0.00	17.12
1051	35	2026-10-31 09:18:41.100933+00	2.22	0.00	17.12
1052	35	2026-10-31 09:18:48.152903+00	2.22	0.00	17.12
1053	35	2026-10-31 09:18:52.106562+00	2.22	0.00	17.12
1054	35	2026-10-31 09:19:04.59549+00	2.22	0.00	17.12
1055	35	2026-10-31 09:19:10.905963+00	2.22	0.00	17.12
1056	35	2026-10-31 09:19:18.64443+00	2.22	0.00	17.12
1057	35	2026-10-31 09:19:38.271496+00	2.22	0.00	17.12
1058	35	2026-10-31 09:19:41.915899+00	2.22	0.00	17.12
1059	35	2026-10-31 09:19:51.473109+00	2.22	0.00	17.06
1060	35	2026-10-31 09:19:55.256161+00	2.22	0.00	17.12
1061	35	2026-10-31 09:20:01.467587+00	2.22	0.00	17.06
1062	35	2026-10-31 09:20:05.185713+00	2.22	0.00	17.12
1063	35	2026-10-31 09:20:08.89247+00	2.22	0.00	17.12
1064	35	2026-10-31 09:20:22.841917+00	2.22	0.00	17.06
1065	35	2026-10-31 09:20:30.178791+00	2.22	0.00	17.12
1066	35	2026-10-31 09:20:47.331003+00	2.22	0.00	17.06
1067	35	2026-10-31 09:20:51.055371+00	2.22	0.00	17.12
1068	35	2026-10-31 09:21:16.201429+00	2.22	0.00	17.06
1069	35	2026-10-31 09:21:22.62566+00	2.22	0.00	17.12
1070	35	2026-10-31 09:21:33.324091+00	2.22	0.00	17.12
1071	35	2026-10-31 09:21:39.566627+00	2.22	0.00	17.06
1072	35	2026-10-31 09:21:54.239093+00	2.22	0.00	17.12
1073	35	2026-10-31 09:22:00.256443+00	2.22	0.00	17.12
1074	35	2026-10-31 09:22:09.984466+00	2.22	0.00	17.12
1075	35	2026-10-31 09:22:17.347119+00	2.22	0.00	17.06
1076	35	2026-10-31 09:22:23.424974+00	2.22	0.00	17.12
1077	35	2026-10-31 09:22:29.575596+00	2.22	0.00	17.12
1078	35	2026-10-31 09:22:37.114236+00	2.22	0.00	17.06
1079	35	2026-10-31 09:22:51.06547+00	2.22	0.00	17.06
1080	35	2026-10-31 09:22:57.276885+00	2.22	0.00	17.12
1081	35	2026-10-31 09:23:07.508873+00	2.22	0.00	17.06
1082	35	2026-10-31 09:23:14.982706+00	2.22	0.00	17.06
1083	35	2026-10-31 09:23:26.371057+00	2.22	0.00	17.12
1084	35	2026-10-31 09:23:32.730637+00	2.22	0.00	17.06
1085	35	2026-10-31 09:23:44.16371+00	2.22	0.00	17.06
1086	35	2026-10-31 09:23:51.413775+00	2.22	0.00	17.06
1087	35	2026-10-31 09:23:58.90052+00	2.22	0.00	17.06
1088	35	2026-10-31 09:24:05.183749+00	2.22	0.00	17.06
1089	35	2026-10-31 09:24:16.750049+00	2.22	0.00	17.06
1130	46	2026-11-01 08:00:00+00	7.30	2.02	26.60
1131	46	2026-11-01 09:00:00+00	7.40	2.27	26.80
1132	46	2026-11-01 10:00:00+00	7.45	2.04	27.50
1133	46	2026-11-01 11:00:00+00	7.67	4.39	27.50
1134	46	2026-11-01 12:00:00+00	7.55	4.64	27.30
1135	46	2026-11-01 13:00:00+00	7.56	5.24	27.60
1136	46	2026-11-01 14:00:00+00	7.74	4.47	27.40
1137	46	2026-11-01 15:00:00+00	7.39	4.00	27.50
1138	46	2026-11-01 16:00:00+00	7.57	3.53	27.30
1139	46	2026-11-01 17:00:00+00	7.41	2.93	27.40
1140	46	2026-11-01 18:00:00+00	7.61	3.36	27.60
1141	46	2026-11-01 19:00:00+00	7.39	1.81	28.00
1142	46	2026-11-01 20:00:00+00	7.47	1.11	27.50
1143	47	2026-11-02 08:00:00+00	7.36	1.63	26.90
1144	47	2026-11-02 09:00:00+00	7.34	2.53	27.40
1145	47	2026-11-02 10:00:00+00	7.56	3.19	27.70
1146	47	2026-11-02 11:00:00+00	7.54	3.88	27.80
1147	47	2026-11-02 12:00:00+00	7.36	3.13	27.70
1148	47	2026-11-02 13:00:00+00	7.52	3.67	27.60
1149	47	2026-11-02 14:00:00+00	7.63	3.22	28.10
1150	47	2026-11-02 15:00:00+00	7.56	3.32	27.50
1151	47	2026-11-02 16:00:00+00	7.51	4.10	28.30
1152	47	2026-11-02 17:00:00+00	7.56	2.53	27.50
1153	47	2026-11-02 18:00:00+00	7.23	2.81	26.70
1154	47	2026-11-02 19:00:00+00	7.31	1.62	27.00
1155	47	2026-11-02 20:00:00+00	7.40	1.14	27.10
1156	36	2026-11-03 08:00:00+00	7.54	1.34	27.10
1157	36	2026-11-03 09:00:00+00	7.51	1.91	27.10
1158	36	2026-11-03 10:00:00+00	7.59	2.67	27.50
1159	36	2026-11-03 11:00:00+00	7.49	3.97	27.30
1160	36	2026-11-03 12:00:00+00	7.44	3.48	28.00
1161	36	2026-11-03 13:00:00+00	7.60	3.62	28.20
1162	36	2026-11-03 14:00:00+00	7.48	3.12	26.80
1163	36	2026-11-03 15:00:00+00	7.63	3.13	28.00
1164	36	2026-11-03 16:00:00+00	7.63	3.12	28.50
1165	36	2026-11-03 17:00:00+00	7.43	3.02	27.60
1166	36	2026-11-03 18:00:00+00	7.44	2.62	27.10
1167	36	2026-11-03 19:00:00+00	7.54	1.54	26.80
1168	36	2026-11-03 20:00:00+00	7.31	0.95	26.50
1169	37	2026-11-04 08:00:00+00	7.48	1.24	26.20
1170	37	2026-11-04 09:00:00+00	7.34	1.39	26.30
1171	37	2026-11-04 10:00:00+00	7.36	1.86	26.20
1172	37	2026-11-04 11:00:00+00	7.63	3.03	26.70
1173	37	2026-11-04 12:00:00+00	7.40	3.11	27.40
1174	37	2026-11-04 13:00:00+00	7.68	3.40	26.50
1175	37	2026-11-04 14:00:00+00	7.43	3.79	27.30
1176	37	2026-11-04 15:00:00+00	7.48	3.63	27.60
1177	37	2026-11-04 16:00:00+00	7.48	3.32	27.10
1178	37	2026-11-04 17:00:00+00	7.58	2.01	26.10
1179	37	2026-11-04 18:00:00+00	7.50	2.93	27.00
1180	37	2026-11-04 19:00:00+00	7.41	1.14	26.70
1181	37	2026-11-04 20:00:00+00	7.51	1.47	26.20
1182	48	2026-11-05 08:00:00+00	7.63	1.40	26.70
1183	48	2026-11-05 09:00:00+00	7.46	2.16	27.30
1184	48	2026-11-05 10:00:00+00	7.39	2.76	27.80
1185	48	2026-11-05 11:00:00+00	7.58	3.14	27.00
1186	48	2026-11-05 12:00:00+00	7.59	4.12	28.30
1187	48	2026-11-05 13:00:00+00	7.48	4.20	28.00
1188	48	2026-11-05 14:00:00+00	7.60	3.49	28.10
1189	48	2026-11-05 15:00:00+00	7.42	3.87	27.80
1190	48	2026-11-05 16:00:00+00	7.57	3.62	28.10
1191	48	2026-11-05 17:00:00+00	7.52	3.47	27.70
1192	48	2026-11-05 18:00:00+00	7.53	2.12	27.90
1193	48	2026-11-05 19:00:00+00	7.38	1.49	26.80
1194	48	2026-11-05 20:00:00+00	7.53	1.79	27.10
1195	49	2026-11-06 08:00:00+00	7.43	1.11	27.40
1196	49	2026-11-06 09:00:00+00	7.34	1.88	27.70
1197	49	2026-11-06 10:00:00+00	7.56	2.97	26.80
1198	49	2026-11-06 11:00:00+00	7.52	3.24	27.30
1199	49	2026-11-06 12:00:00+00	7.57	3.48	28.40
1200	49	2026-11-06 13:00:00+00	7.67	4.40	27.70
1201	49	2026-11-06 14:00:00+00	7.55	3.78	27.40
1202	49	2026-11-06 15:00:00+00	7.59	3.90	26.80
1203	49	2026-11-06 16:00:00+00	7.62	3.91	27.70
1204	49	2026-11-06 17:00:00+00	7.40	2.50	27.80
1205	49	2026-11-06 18:00:00+00	7.38	2.11	28.40
1206	49	2026-11-06 19:00:00+00	7.61	0.95	27.30
1207	49	2026-11-06 20:00:00+00	7.35	1.45	26.60
1208	38	2026-11-07 08:00:00+00	7.39	1.87	26.50
1209	38	2026-11-07 09:00:00+00	7.36	2.17	26.80
1210	38	2026-11-07 10:00:00+00	7.54	2.21	27.40
1211	38	2026-11-07 11:00:00+00	7.40	4.34	27.70
1212	38	2026-11-07 12:00:00+00	7.52	5.35	27.80
1213	38	2026-11-07 13:00:00+00	7.43	4.17	28.30
1214	38	2026-11-07 14:00:00+00	7.52	4.68	27.00
1215	38	2026-11-07 15:00:00+00	7.55	4.97	28.20
1216	38	2026-11-07 16:00:00+00	7.41	3.53	28.40
1217	38	2026-11-07 17:00:00+00	7.32	2.42	27.60
1218	38	2026-11-07 18:00:00+00	7.27	2.43	27.90
1219	38	2026-11-07 19:00:00+00	7.37	1.60	27.00
1220	38	2026-11-07 20:00:00+00	7.39	1.18	27.50
1221	50	2026-11-08 08:00:00+00	7.39	0.95	27.20
1222	50	2026-11-08 09:00:00+00	7.39	1.99	27.80
1223	50	2026-11-08 10:00:00+00	7.38	2.01	27.70
1224	50	2026-11-08 11:00:00+00	7.48	3.84	27.60
1225	50	2026-11-08 12:00:00+00	7.43	4.02	28.50
1226	50	2026-11-08 13:00:00+00	7.47	4.58	28.70
1227	50	2026-11-08 14:00:00+00	7.41	4.20	28.00
1228	50	2026-11-08 15:00:00+00	7.59	4.55	28.10
1229	50	2026-11-08 16:00:00+00	7.44	4.48	28.60
1230	50	2026-11-08 17:00:00+00	7.37	2.88	27.80
1231	50	2026-11-08 18:00:00+00	7.54	2.18	28.20
1232	50	2026-11-08 19:00:00+00	7.38	1.75	27.90
1233	50	2026-11-08 20:00:00+00	7.28	1.54	27.50
1234	51	2026-11-09 08:00:00+00	7.53	1.60	27.30
1235	51	2026-11-09 09:00:00+00	7.43	1.90	27.60
1236	51	2026-11-09 10:00:00+00	7.53	2.20	26.90
1237	51	2026-11-09 11:00:00+00	7.51	3.26	28.20
1238	51	2026-11-09 12:00:00+00	7.40	3.57	27.90
1239	51	2026-11-09 13:00:00+00	7.52	3.82	28.20
1240	51	2026-11-09 14:00:00+00	7.45	3.21	27.80
1241	51	2026-11-09 15:00:00+00	7.42	3.42	28.60
1242	51	2026-11-09 16:00:00+00	7.65	3.32	27.60
1243	51	2026-11-09 17:00:00+00	7.28	2.47	27.30
1244	51	2026-11-09 18:00:00+00	7.44	3.13	27.50
1245	51	2026-11-09 19:00:00+00	7.54	1.69	27.70
1246	51	2026-11-09 20:00:00+00	7.16	1.68	27.20
1247	52	2026-11-10 08:00:00+00	7.38	1.37	27.20
1248	52	2026-11-10 09:00:00+00	7.56	2.59	28.00
1249	52	2026-11-10 10:00:00+00	7.46	2.05	27.70
1250	52	2026-11-10 11:00:00+00	7.47	3.32	27.30
1251	52	2026-11-10 12:00:00+00	7.45	4.65	27.80
1252	52	2026-11-10 13:00:00+00	7.39	3.26	28.30
1253	52	2026-11-10 14:00:00+00	7.60	3.89	28.00
1254	52	2026-11-10 15:00:00+00	7.74	3.54	27.40
1255	52	2026-11-10 16:00:00+00	7.52	4.08	27.90
1256	52	2026-11-10 17:00:00+00	7.42	2.78	28.20
1257	52	2026-11-10 18:00:00+00	7.38	3.22	27.20
1258	52	2026-11-10 19:00:00+00	7.46	2.08	27.20
1259	52	2026-11-10 20:00:00+00	7.22	1.12	26.70
1260	53	2026-11-11 08:00:00+00	7.41	1.35	26.90
1261	53	2026-11-11 09:00:00+00	7.28	2.50	27.50
1262	53	2026-11-11 10:00:00+00	7.37	2.14	27.70
1263	53	2026-11-11 11:00:00+00	7.61	3.74	27.60
1264	53	2026-11-11 12:00:00+00	7.41	3.09	26.80
1265	53	2026-11-11 13:00:00+00	7.46	3.90	28.60
1266	53	2026-11-11 14:00:00+00	7.60	4.04	28.60
1267	53	2026-11-11 15:00:00+00	7.59	3.97	28.40
1268	53	2026-11-11 16:00:00+00	7.46	3.34	27.00
1269	53	2026-11-11 17:00:00+00	7.34	1.91	27.70
1270	53	2026-11-11 18:00:00+00	7.49	2.79	27.20
1271	53	2026-11-11 19:00:00+00	7.39	2.48	27.90
1272	53	2026-11-11 20:00:00+00	7.31	0.95	26.60
1286	41	2026-11-13 08:00:00+00	7.55	0.95	26.90
1287	41	2026-11-13 09:00:00+00	7.22	1.38	26.40
1288	41	2026-11-13 10:00:00+00	7.49	2.46	27.60
1289	41	2026-11-13 11:00:00+00	7.46	4.17	27.30
1290	41	2026-11-13 12:00:00+00	7.53	3.31	27.50
1291	41	2026-11-13 13:00:00+00	7.53	4.46	27.10
1292	41	2026-11-13 14:00:00+00	7.42	4.37	28.10
1293	41	2026-11-13 15:00:00+00	7.65	3.56	27.80
1294	41	2026-11-13 16:00:00+00	7.50	3.73	27.80
1295	41	2026-11-13 17:00:00+00	7.60	2.48	27.10
1296	41	2026-11-13 18:00:00+00	7.53	2.05	27.20
1297	41	2026-11-13 19:00:00+00	7.44	1.83	27.10
1298	41	2026-11-13 20:00:00+00	7.27	1.75	26.50
1312	54	2026-11-15 08:00:00+00	7.18	1.41	27.00
1313	54	2026-11-15 09:00:00+00	7.34	3.06	26.50
1314	54	2026-11-15 10:00:00+00	7.50	2.89	27.10
1315	54	2026-11-15 11:00:00+00	7.61	5.07	27.70
1316	54	2026-11-15 12:00:00+00	7.48	5.24	27.10
1317	54	2026-11-15 13:00:00+00	7.32	5.07	27.60
1318	54	2026-11-15 14:00:00+00	7.57	5.07	27.20
1319	54	2026-11-15 15:00:00+00	7.53	4.36	27.40
1320	54	2026-11-15 16:00:00+00	7.34	4.80	26.70
1321	54	2026-11-15 17:00:00+00	7.51	3.32	27.40
1322	54	2026-11-15 18:00:00+00	7.50	2.95	27.30
1323	54	2026-11-15 19:00:00+00	7.56	1.77	27.00
1324	54	2026-11-15 20:00:00+00	7.33	1.35	26.40
1325	55	2026-11-16 08:00:00+00	7.26	1.45	27.00
1326	55	2026-11-16 09:00:00+00	7.40	1.97	26.90
1327	55	2026-11-16 10:00:00+00	7.48	1.79	27.40
1328	55	2026-11-16 11:00:00+00	7.50	3.54	28.00
1329	55	2026-11-16 12:00:00+00	7.45	3.12	26.90
1330	55	2026-11-16 13:00:00+00	7.46	4.05	27.20
1331	55	2026-11-16 14:00:00+00	7.46	4.13	28.40
1332	55	2026-11-16 15:00:00+00	7.47	3.44	28.30
1333	55	2026-11-16 16:00:00+00	7.37	3.08	27.40
1334	55	2026-11-16 17:00:00+00	7.41	3.12	26.80
1335	55	2026-11-16 18:00:00+00	7.36	2.14	27.10
1336	55	2026-11-16 19:00:00+00	7.37	1.27	27.70
1337	55	2026-11-16 20:00:00+00	7.24	1.11	26.50
1338	56	2026-11-17 08:00:00+00	7.25	0.95	25.60
1339	56	2026-11-17 09:00:00+00	7.40	1.54	26.40
1340	56	2026-11-17 10:00:00+00	7.42	3.23	26.50
1341	56	2026-11-17 11:00:00+00	7.21	3.19	26.20
1342	56	2026-11-17 12:00:00+00	7.36	4.12	26.00
1343	56	2026-11-17 13:00:00+00	7.45	3.57	26.40
1344	56	2026-11-17 14:00:00+00	7.45	3.90	26.60
1345	56	2026-11-17 15:00:00+00	7.36	3.60	26.80
1346	56	2026-11-17 16:00:00+00	7.42	3.81	26.70
1347	56	2026-11-17 17:00:00+00	7.26	3.01	26.30
1348	56	2026-11-17 18:00:00+00	7.31	2.96	26.10
1349	56	2026-11-17 19:00:00+00	7.51	1.58	26.30
1350	56	2026-11-17 20:00:00+00	7.34	1.03	26.00
1351	57	2026-11-18 08:00:00+00	7.41	2.00	26.00
1352	57	2026-11-18 09:00:00+00	7.35	2.05	26.80
1353	57	2026-11-18 10:00:00+00	7.55	3.15	26.70
1354	57	2026-11-18 11:00:00+00	7.43	4.03	27.90
1355	57	2026-11-18 12:00:00+00	7.41	4.51	27.40
1356	57	2026-11-18 13:00:00+00	7.56	3.39	27.50
1357	57	2026-11-18 14:00:00+00	7.44	3.31	27.50
1358	57	2026-11-18 15:00:00+00	7.53	4.01	27.10
1359	57	2026-11-18 16:00:00+00	7.56	2.96	27.90
1360	57	2026-11-18 17:00:00+00	7.66	2.04	27.30
1361	57	2026-11-18 18:00:00+00	7.44	2.24	27.20
1362	57	2026-11-18 19:00:00+00	7.23	1.38	26.90
1363	57	2026-11-18 20:00:00+00	7.55	0.95	26.50
1273	40	2026-11-12 08:00:00+00	7.29	1.28	27.00
1274	40	2026-11-12 09:00:00+00	7.49	1.98	26.10
1275	40	2026-11-12 10:00:00+00	7.35	2.74	26.30
1276	40	2026-11-12 11:00:00+00	7.62	3.30	27.40
1277	40	2026-11-12 12:00:00+00	7.64	3.03	27.00
1278	40	2026-11-12 13:00:00+00	7.39	3.98	26.60
1279	40	2026-11-12 14:00:00+00	7.60	4.08	27.30
1280	40	2026-11-12 15:00:00+00	7.31	3.14	26.80
1281	40	2026-11-12 16:00:00+00	7.50	3.91	27.10
1282	40	2026-11-12 17:00:00+00	7.65	2.46	26.70
1283	40	2026-11-12 18:00:00+00	7.46	1.66	26.50
1284	40	2026-11-12 19:00:00+00	7.40	1.61	26.70
1285	40	2026-11-12 20:00:00+00	7.30	1.51	26.40
1299	43	2026-11-14 08:00:00+00	7.42	1.81	27.80
1300	43	2026-11-14 09:00:00+00	7.41	3.40	28.50
1301	43	2026-11-14 10:00:00+00	7.44	2.13	27.60
1302	43	2026-11-14 11:00:00+00	7.45	3.69	27.80
1303	43	2026-11-14 12:00:00+00	7.52	3.73	27.60
1304	43	2026-11-14 13:00:00+00	7.74	4.97	28.40
1305	43	2026-11-14 14:00:00+00	7.54	5.33	28.10
1306	43	2026-11-14 15:00:00+00	7.55	4.04	28.70
1307	43	2026-11-14 16:00:00+00	7.45	4.93	27.60
1308	43	2026-11-14 17:00:00+00	7.28	3.08	27.50
1309	43	2026-11-14 18:00:00+00	7.41	3.11	27.90
1310	43	2026-11-14 19:00:00+00	7.40	2.14	27.20
1311	43	2026-11-14 20:00:00+00	7.21	1.17	27.40
1364	45	2026-11-19 08:00:00+00	7.26	0.95	26.30
1365	45	2026-11-19 09:00:00+00	7.44	2.26	26.80
1366	45	2026-11-19 10:00:00+00	7.29	2.31	27.40
1367	45	2026-11-19 11:00:00+00	7.53	3.95	27.10
1368	45	2026-11-19 12:00:00+00	7.48	3.97	27.40
1369	45	2026-11-19 13:00:00+00	7.50	3.57	27.70
1370	45	2026-11-19 14:00:00+00	7.47	3.22	27.60
1371	45	2026-11-19 15:00:00+00	7.42	4.32	27.20
1372	45	2026-11-19 16:00:00+00	7.52	2.47	27.20
1373	45	2026-11-19 17:00:00+00	7.66	2.32	27.40
1374	45	2026-11-19 18:00:00+00	7.49	2.36	27.50
1375	45	2026-11-19 19:00:00+00	7.22	2.05	27.00
1376	45	2026-11-19 20:00:00+00	7.29	1.40	26.00
1377	58	2026-11-20 08:00:00+00	7.30	1.30	26.50
1378	58	2026-11-20 09:00:00+00	7.33	1.53	26.60
1379	58	2026-11-20 10:00:00+00	7.36	1.93	26.90
1380	58	2026-11-20 11:00:00+00	7.42	2.60	27.20
1381	58	2026-11-20 12:00:00+00	7.44	3.01	27.40
1382	58	2026-11-20 13:00:00+00	7.47	3.55	27.70
1383	58	2026-11-20 14:00:00+00	7.49	3.78	27.70
1384	58	2026-11-20 15:00:00+00	7.50	3.60	27.70
1385	58	2026-11-20 16:00:00+00	7.49	3.10	27.40
1386	58	2026-11-20 17:00:00+00	7.42	2.81	27.20
1393	58	2026-11-20 18:00:00+00	7.40	2.30	27.00
1394	58	2026-11-20 19:00:00+00	7.34	1.95	26.90
1395	58	2026-11-20 20:00:00+00	7.36	1.54	26.60
1399	59	2026-11-21 08:00:00+00	7.30	1.42	26.30
1400	59	2026-11-21 09:00:00+00	7.34	1.74	26.60
1401	59	2026-11-21 10:00:00+00	7.39	2.57	26.90
1402	59	2026-11-21 11:00:00+00	7.42	3.07	27.30
1403	59	2026-11-21 12:00:00+00	7.51	3.90	27.40
1404	59	2026-11-21 13:00:00+00	7.53	4.22	27.80
1405	59	2026-11-21 14:00:00+00	7.54	4.57	27.90
1406	59	2026-11-21 15:00:00+00	7.52	4.44	27.80
1407	59	2026-11-21 16:00:00+00	7.48	3.98	27.60
1408	59	2026-11-21 17:00:00+00	7.45	3.15	27.30
1409	59	2026-11-21 18:00:00+00	7.41	2.68	27.00
1410	59	2026-11-21 19:00:00+00	7.36	2.08	26.70
1411	59	2026-11-21 20:00:00+00	7.34	1.68	26.60
1423	62	2026-11-23 08:00:00+00	7.24	1.20	26.40
1424	62	2026-11-23 09:00:00+00	7.27	1.48	26.80
1425	62	2026-11-23 10:00:00+00	7.31	1.92	27.20
1426	62	2026-11-23 11:00:00+00	7.36	2.45	27.60
1427	62	2026-11-23 12:00:00+00	7.40	2.95	27.90
1428	62	2026-11-23 13:00:00+00	7.42	3.12	28.10
1429	62	2026-11-23 14:00:00+00	7.46	3.48	28.30
1430	62	2026-11-23 15:00:00+00	7.45	3.35	28.20
1443	67	2026-11-27 08:00:00+00	7.24	1.25	26.50
1444	67	2026-11-27 09:00:00+00	7.28	1.60	27.30
1445	67	2026-11-27 10:00:00+00	7.33	2.15	28.40
1446	67	2026-11-27 11:00:00+00	7.39	2.85	29.60
1447	67	2026-11-27 12:00:00+00	7.44	3.45	30.70
1448	67	2026-11-27 13:00:00+00	7.48	3.90	31.30
1449	67	2026-11-27 14:00:00+00	7.53	4.45	31.90
1450	67	2026-11-27 15:00:00+00	7.57	4.85	31.60
1453	67	2026-11-27 13:00:02.185905+00	5.28	27.69	31.00
\.


--
-- TOC entry 4344 (class 0 OID 17758)
-- Dependencies: 396
-- Data for Name: metodo_dosificacion; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.metodo_dosificacion (id_metodo, nombre, sigla) FROM stdin;
1	Manual	MAN
2	Automático	AUT
\.


--
-- TOC entry 4370 (class 0 OID 17936)
-- Dependencies: 422
-- Data for Name: movimiento_inventario; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.movimiento_inventario (id_movimiento, sigla_quimico, sigla_tipo_movimiento, sigla_origen, cantidad, stock_resultante, id_dosificacion, id_usuario, fecha_hora, observaciones) FROM stdin;
1	CLO	ENT	COM	1000.00	1100.00	\N	14	2026-09-13 23:49:43.851065+00	proveedor 1
2	ALU	ENT	COM	1000.00	1050.00	\N	14	2026-09-13 23:52:27.268584+00	Ingreso por compra de insumos
3	CLO	ENT	COM	1000.00	2100.00	\N	1	2026-10-12 17:15:57.322035+00	Distribuidora Azul
4	CLO	ENT	COM	1000.00	3100.00	\N	1	2026-10-14 17:08:22.720231+00	Ingreso por compra de insumos
5	COB	ENT	COM	1000.00	1030.00	\N	1	2026-10-14 17:30:59.052334+00	Ingreso por compra de insumos
6	CLO	ENT	COM	5.00	3105.00	\N	\N	2026-10-21 07:13:42.458107+00	Test unitario de compra
7	CLO	SAL	DOS	2.00	3103.00	\N	\N	2026-10-21 07:13:44.970103+00	Test unitario de dosificación
8	CLO	SAL	MER	1.00	3102.00	\N	\N	2026-10-21 07:13:47.966423+00	Test unitario de merma
9	CLO	ENT	COM	5.00	3107.00	\N	\N	2026-10-21 07:14:30.224073+00	Test unitario de compra
10	CLO	SAL	DOS	2.00	3105.00	\N	\N	2026-10-21 07:14:33.144446+00	Test unitario de dosificación
11	CLO	SAL	MER	1.00	3104.00	\N	\N	2026-10-21 07:14:36.06624+00	Test unitario de merma
12	CLO	SAL	DOS	1.00	3103.00	\N	\N	2026-10-21 07:20:44.908696+00	Prueba dosificacion
13	CLO	SAL	MER	1.00	3102.00	\N	\N	2026-10-21 07:21:01.292242+00	Prueba merma
14	CLO	ENT	COM	5.00	3107.00	\N	\N	2026-10-21 07:21:30.479331+00	Test unitario de compra
15	CLO	SAL	DOS	2.00	3105.00	\N	\N	2026-10-21 07:21:32.753958+00	Test unitario de dosificación
16	CLO	SAL	MER	1.00	3104.00	\N	\N	2026-10-21 07:21:34.823259+00	Test unitario de merma
17	ALU	SAL	DOS	100.00	950.00	\N	1	2026-10-21 07:24:59.138664+00	dosificacion preventiva
18	CLO	ENT	COM	5.00	3109.00	\N	\N	2026-10-21 18:20:06.782068+00	Test unitario de compra
19	CLO	SAL	DOS	2.00	3107.00	\N	\N	2026-10-21 18:20:08.814827+00	Test unitario de dosificación
20	CLO	SAL	MER	1.00	3106.00	\N	\N	2026-10-21 18:20:11.001449+00	Test unitario de merma
21	CLO	ENT	COM	5.00	3111.00	\N	\N	2026-10-21 18:29:09.407277+00	Test unitario de compra
22	CLO	SAL	DOS	2.00	3109.00	\N	\N	2026-10-21 18:29:11.448545+00	Test unitario de dosificación
23	CLO	SAL	MER	1.00	3108.00	\N	\N	2026-10-21 18:29:13.588313+00	Test unitario de merma
24	ALU	ENT	COM	1000.00	1950.00	\N	1	2026-10-21 18:47:14.279152+00	Distribuidora Azul
25	CLO	ENT	COM	5.00	3113.00	\N	\N	2026-10-26 18:56:29.427722+00	Test unitario de compra
26	CLO	SAL	DOS	2.00	3111.00	\N	\N	2026-10-26 18:56:31.473998+00	Test unitario de dosificación
27	CLO	SAL	MER	1.00	3110.00	\N	\N	2026-10-26 18:56:33.540704+00	Test unitario de merma
28	CLO	ENT	COM	5.00	3115.00	\N	\N	2026-10-26 19:52:28.427963+00	Test unitario de compra
29	CLO	SAL	DOS	2.00	3113.00	\N	\N	2026-10-26 19:52:30.405881+00	Test unitario de dosificación
30	CLO	SAL	MER	1.00	3112.00	\N	\N	2026-10-26 19:52:32.551274+00	Test unitario de merma
31	CLO	ENT	COM	5.00	3117.00	\N	\N	2026-11-04 04:55:05.357745+00	Test unitario de compra
32	CLO	SAL	DOS	2.00	3115.00	\N	\N	2026-11-04 04:55:07.471068+00	Test unitario de dosificación
33	CLO	SAL	MER	1.00	3114.00	\N	\N	2026-11-04 04:55:09.495868+00	Test unitario de merma
40	COB	SAL	DOS	25.00	1005.00	\N	\N	2026-11-04 10:18:19.045043+00	Salida automática por dosificación parcial: 25.0g (0.375L)
41	COB	SAL	DOS	200.00	805.00	\N	\N	2026-11-04 10:20:54.076743+00	Salida automática por dosificación parcial: 200.0g (3.0L)
42	COB	SAL	DOS	5.00	800.00	\N	\N	2026-11-04 10:36:40.985454+00	Salida automática por dosificación parcial: 5.0g (0.075L)
43	COB	SAL	DOS	200.00	600.00	\N	\N	2026-11-04 10:38:25.78034+00	Salida automática por dosificación parcial: 200.0g (3.0L)
44	COB	SAL	DOS	5.00	595.00	\N	\N	2026-11-04 11:00:36.399532+00	Salida automática por dosificación parcial: 5.0g (0.075L)
45	COB	SAL	DOS	200.00	395.00	\N	\N	2026-11-04 11:04:40.894086+00	Salida automática por dosificación parcial: 200.0g (3.0L)
46	COB	SAL	DOS	5.00	390.00	\N	\N	2026-11-04 21:15:52.746026+00	Salida automática por dosificación parcial: 5.0g (0.25L)
47	CLO	SAL	DOS	25.00	3089.00	\N	\N	2026-11-04 21:39:08.26657+00	Salida automática por dosificación parcial: 25.0g (2.5L)
48	CLO	ENT	COM	5.00	3094.00	\N	\N	2026-11-04 19:04:28.682972+00	Test unitario de compra
49	CLO	SAL	DOS	2.00	3092.00	\N	\N	2026-11-04 19:04:30.653137+00	Test unitario de dosificación
50	CLO	SAL	MER	1.00	3091.00	\N	\N	2026-11-04 19:04:32.678697+00	Test unitario de merma
51	COB	SAL	DOS	5.00	385.00	\N	\N	2026-11-07 10:41:25.691014+00	Salida automática por dosificación parcial: 5.0g (0.25L)
52	COB	SAL	DOS	50.00	335.00	\N	\N	2026-11-07 11:06:17.600799+00	Salida automática por dosificación parcial: 50.0g (2.5L)
53	COB	SAL	DOS	5.00	330.00	\N	\N	2026-11-07 11:12:51.407448+00	Salida automática por dosificación parcial: 5.0g (0.25L)
54	COB	SAL	DOS	5.00	325.00	\N	\N	2026-11-07 11:13:34.202614+00	Salida automática por dosificación parcial: 5.0g (0.25L)
55	COB	SAL	DOS	5.00	320.00	\N	\N	2026-11-07 11:16:22.648655+00	Salida automática por dosificación parcial: 5.0g (0.25L)
56	COB	SAL	DOS	50.00	270.00	\N	\N	2026-11-07 11:39:26.246575+00	Salida automática por dosificación parcial: 50.0g (2.5L)
57	COB	SAL	DOS	50.00	220.00	\N	\N	2026-11-07 11:40:15.579318+00	Salida automática por dosificación parcial: 50.0g (2.5L)
58	COB	SAL	DOS	100.00	120.00	\N	\N	2026-11-07 11:41:19.814885+00	Salida automática por dosificación parcial: 100.0g (5.0L)
59	COB	SAL	DOS	100.00	20.00	\N	\N	2026-11-07 11:42:45.321468+00	Salida automática por dosificación parcial: 100.0g (5.0L)
60	COB	SAL	DOS	5.00	15.00	\N	\N	2026-11-07 11:46:44.053087+00	Salida automática por dosificación parcial: 5.0g (0.25L)
61	COB	SAL	DOS	50.00	0.00	\N	\N	2026-11-07 11:50:00.188252+00	Salida automática por dosificación parcial: 50.0g (2.5L)
62	COB	SAL	DOS	50.00	0.00	\N	\N	2026-11-07 11:50:51.85743+00	Salida automática por dosificación parcial: 50.0g (2.5L)
63	CLO	SAL	DOS	25.00	3066.00	\N	\N	2026-11-07 11:52:02.650273+00	Salida automática por dosificación parcial: 25.0g (2.5L)
64	COB	SAL	DOS	5.00	0.00	\N	\N	2026-11-07 13:32:32.179222+00	Salida automática por dosificación parcial: 5.0g (0.25L)
65	COB	SAL	DOS	25.00	0.00	\N	\N	2026-11-07 13:43:52.866216+00	Salida automática por dosificación parcial: 25.0g (1.25L)
66	COB	SAL	DOS	5.00	0.00	\N	\N	2026-11-07 13:44:18.317143+00	Salida automática por dosificación parcial: 5.0g (0.25L)
67	COB	SAL	DOS	25.00	0.00	\N	\N	2026-11-07 13:44:54.429202+00	Salida automática por dosificación parcial: 25.0g (1.25L)
68	COB	SAL	DOS	5.00	0.00	\N	\N	2026-11-07 13:45:24.786221+00	Salida automática por dosificación parcial: 5.0g (0.25L)
69	COB	SAL	DOS	50.00	0.00	\N	\N	2026-11-07 13:45:56.208693+00	Salida automática por dosificación parcial: 50.0g (2.5L)
71	COB	SAL	DOS	100.00	0.00	\N	\N	2026-11-07 13:46:54.259458+00	Salida automática por dosificación parcial: 100.0g (5.0L)
72	CLO	SAL	DOS	25.00	3041.00	\N	\N	2026-11-07 13:47:19.109381+00	Salida automática por dosificación parcial: 25.0g (2.5L)
70	COB	SAL	DOS	5.00	0.00	\N	\N	2026-11-07 13:46:42.490952+00	Salida automática por dosificación parcial: 5.0g (0.25L)
73	COB	SAL	DOS	5.00	0.00	\N	\N	2026-11-07 14:10:41.35282+00	Salida automática por dosificación parcial: 5.0g (0.25L)
74	COB	SAL	DOS	5.00	0.00	\N	\N	2026-11-07 14:10:56.189636+00	Salida automática por dosificación parcial: 5.0g (0.25L)
75	COB	SAL	DOS	5.00	0.00	\N	\N	2026-11-07 14:11:15.644307+00	Salida automática por dosificación parcial: 5.0g (0.25L)
76	COB	SAL	DOS	5.00	0.00	\N	\N	2026-11-07 14:11:56.791446+00	Salida automática por dosificación parcial: 5.0g (0.25L)
77	COB	SAL	DOS	5.00	0.00	\N	\N	2026-11-07 14:21:55.447588+00	Salida automática por dosificación parcial: 5.0g (0.25L)
78	COB	SAL	DOS	5.00	0.00	\N	\N	2026-11-07 14:32:29.680652+00	Salida automática por dosificación parcial: 5.0g (0.25L)
79	COB	SAL	DOS	5.00	0.00	\N	\N	2026-11-07 14:50:25.269439+00	Salida automática por dosificación parcial: 5.0g (0.25L)
80	COB	ENT	COM	10000.00	10000.00	\N	1	2026-11-07 11:04:16.110061+00	Ingreso por compra de insumos
81	COB	SAL	DOS	50.00	9950.00	\N	\N	2026-11-07 15:05:09.368387+00	Salida automática por dosificación parcial: 50.0g (2.5L)
82	COB	SAL	DOS	5.00	9945.00	\N	\N	2026-11-07 15:05:50.125351+00	Salida automática por dosificación parcial: 5.0g (0.25L)
83	COB	SAL	DOS	5.00	9940.00	\N	\N	2026-11-07 15:06:15.094337+00	Salida automática por dosificación parcial: 5.0g (0.25L)
84	CLO	SAL	DOS	24.00	3017.00	\N	\N	2026-11-07 15:06:53.619565+00	Salida automática por dosificación parcial: 24.0g (2.4L)
85	COB	SAL	DOS	5.00	9935.00	\N	\N	2026-11-07 15:07:47.91331+00	Salida automática por dosificación parcial: 5.0g (0.25L)
86	COB	SAL	DOS	13.00	9922.00	\N	\N	2026-11-07 15:13:15.028654+00	Salida automática por dosificación parcial: 13.0g (0.65L)
87	ALU	SAL	DOS	25.00	1925.00	\N	\N	2026-11-07 15:29:01.627828+00	Salida automática por dosificación final: 25.0g (1.25L)
88	ALU	SAL	DOS	25.00	1900.00	\N	\N	2026-11-07 15:45:25.18435+00	Salida automática por dosificación final: 25.0g (1.25L)
89	ALU	SAL	DOS	25.00	1875.00	\N	\N	2026-11-07 15:45:44.748207+00	Salida automática por dosificación final: 25.0g (1.25L)
90	ALU	SAL	DOS	25.00	1850.00	\N	\N	2026-11-07 15:46:28.676022+00	Salida automática por dosificación final: 25.0g (1.25L)
91	ALU	SAL	DOS	25.00	1825.00	\N	\N	2026-11-07 16:00:51.137545+00	Salida automática por dosificación final: 25.0g (1.25L)
92	ALU	SAL	DOS	25.00	1800.00	\N	\N	2026-11-13 03:26:36.352436+00	Salida automática por dosificación final: 25.0g (1.25L)
93	CLO	ENT	COM	5.00	3022.00	\N	\N	2026-11-13 00:25:14.620385+00	Test unitario de compra
94	CLO	SAL	DOS	2.00	3020.00	\N	\N	2026-11-13 00:25:15.409714+00	Test unitario de dosificación
95	CLO	SAL	MER	1.00	3019.00	\N	\N	2026-11-13 00:25:16.203681+00	Test unitario de merma
96	CLO	ENT	COM	5.00	3024.00	\N	\N	2026-11-13 00:28:04.455735+00	Test unitario de compra
97	CLO	SAL	DOS	2.00	3022.00	\N	\N	2026-11-13 00:28:05.253714+00	Test unitario de dosificación
98	CLO	SAL	MER	1.00	3021.00	\N	\N	2026-11-13 00:28:06.05487+00	Test unitario de merma
99	CLO	ENT	COM	5.00	3026.00	\N	\N	2026-11-13 00:29:16.418797+00	Test unitario de compra
100	CLO	SAL	DOS	2.00	3024.00	\N	\N	2026-11-13 00:29:17.201381+00	Test unitario de dosificación
101	CLO	SAL	MER	1.00	3023.00	\N	\N	2026-11-13 00:29:17.986212+00	Test unitario de merma
102	COB	SAL	DOS	5.00	9917.00	\N	\N	2026-11-21 05:02:12.742042+00	Salida automática por dosificación parcial: 5.0g (0.25L)
103	COB	SAL	DOS	5.00	9912.00	\N	\N	2026-11-21 05:11:23.53738+00	Salida automática por dosificación parcial: 5.0g (0.25L)
104	COB	SAL	DOS	5.00	9907.00	\N	\N	2026-11-21 05:15:02.409009+00	Salida automática por dosificación parcial: 5.0g (0.25L)
105	COB	SAL	DOS	25.00	9882.00	\N	\N	2026-11-21 05:15:35.517182+00	Salida automática por dosificación parcial: 25.0g (1.25L)
106	COB	SAL	DOS	5.00	9877.00	\N	\N	2026-11-27 16:24:36.712066+00	Salida automática por dosificación parcial: 5.0g (0.25L)
107	COB	SAL	DOS	50.00	9827.00	\N	\N	2026-11-27 16:25:39.010507+00	Salida automática por dosificación parcial: 50.0g (2.5L)
108	COB	SAL	DOS	5.00	9822.00	\N	\N	2026-11-27 16:27:36.261475+00	Salida automática por dosificación parcial: 5.0g (0.25L)
109	COB	SAL	DOS	50.00	9772.00	\N	\N	2026-11-27 16:29:42.663802+00	Salida automática por dosificación parcial: 50.0g (2.5L)
110	COB	SAL	DOS	50.00	9722.00	\N	\N	2026-11-27 16:30:57.340651+00	Salida automática por dosificación parcial: 50.0g (2.5L)
111	COB	SAL	DOS	5.00	9717.00	\N	\N	2026-11-27 16:33:11.865701+00	Salida automática por dosificación parcial: 5.0g (0.25L)
112	COB	SAL	DOS	25.00	9692.00	\N	\N	2026-11-27 16:34:09.717083+00	Salida automática por dosificación parcial: 25.0g (1.25L)
113	COB	SAL	DOS	25.00	9667.00	\N	\N	2026-11-27 16:41:37.338556+00	Salida automática por dosificación parcial: 25.0g (1.25L)
114	COB	SAL	DOS	25.00	9642.00	\N	\N	2026-11-27 16:42:36.874477+00	Salida automática por dosificación parcial: 25.0g (1.25L)
115	COB	SAL	DOS	5.00	9637.00	\N	\N	2026-11-27 16:43:35.243439+00	Salida automática por dosificación parcial: 5.0g (0.25L)
116	COB	SAL	DOS	25.00	9612.00	\N	\N	2026-11-27 16:43:58.524434+00	Salida automática por dosificación parcial: 25.0g (1.25L)
117	COB	SAL	DOS	25.00	9587.00	\N	\N	2026-11-27 16:46:13.040929+00	Salida automática por dosificación parcial: 25.0g (1.25L)
\.


--
-- TOC entry 4352 (class 0 OID 17790)
-- Dependencies: 404
-- Data for Name: origen_movimiento; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.origen_movimiento (id_origen, nombre, sigla) FROM stdin;
1	Dosificación	DOS
2	Compra	COM
3	Ajuste manual	AJM
4	Merma	MER
\.


--
-- TOC entry 4362 (class 0 OID 17856)
-- Dependencies: 414
-- Data for Name: prediccion; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.prediccion (id_prediccion, id_jornada, aluminio_pred, cobre_pred, cloro_pred, error_aluminio, error_cobre, error_cloro, fecha_prediccion) FROM stdin;
121	15	501.60	434.70	46.30	8.80	6.70	1.30	2026-10-01 20:15:00+00
122	16	515.30	428.60	48.10	8.80	6.70	1.30	2026-10-02 20:15:00+00
123	17	550.40	478.90	51.40	8.80	6.70	1.30	2026-10-03 20:15:00+00
124	18	536.10	437.00	52.50	8.80	6.70	1.30	2026-10-04 20:15:00+00
125	19	530.10	435.20	47.40	8.80	6.70	1.30	2026-10-05 20:15:00+00
126	5	506.60	426.90	48.50	8.80	6.70	1.30	2026-10-06 20:15:00+00
127	6	506.20	437.10	45.40	8.80	6.70	1.30	2026-10-07 20:15:00+00
128	20	492.50	422.10	49.90	8.80	6.70	1.30	2026-10-08 20:15:00+00
129	21	498.70	439.10	50.70	8.80	6.70	1.30	2026-10-09 20:15:00+00
130	7	557.20	456.30	52.40	8.80	6.70	1.30	2026-10-10 20:15:00+00
131	8	528.70	442.40	52.00	8.80	6.70	1.30	2026-10-11 20:15:00+00
132	9	533.40	444.20	50.10	8.80	6.70	1.30	2026-10-12 20:15:00+00
133	22	537.50	442.20	48.90	8.80	6.70	1.30	2026-10-13 20:15:00+00
134	10	526.60	430.90	49.60	8.80	6.70	1.30	2026-10-14 20:15:00+00
135	23	524.40	440.00	49.20	8.80	6.70	1.30	2026-10-15 20:15:00+00
136	24	555.20	420.60	46.80	8.80	6.70	1.30	2026-10-16 20:15:00+00
137	25	537.30	435.40	51.10	8.80	6.70	1.30	2026-10-17 20:15:00+00
138	11	543.60	457.70	53.50	8.80	6.70	1.30	2026-10-18 20:15:00+00
139	26	523.70	443.90	48.40	8.80	6.70	1.30	2026-10-19 20:15:00+00
140	27	533.70	428.50	47.80	8.80	6.70	1.30	2026-10-20 20:15:00+00
141	12	526.80	440.10	46.10	8.80	6.70	1.30	2026-10-21 20:15:00+00
142	28	504.70	423.80	48.10	8.80	6.70	1.30	2026-10-22 20:15:00+00
143	29	497.80	429.80	48.80	8.80	6.70	1.30	2026-10-23 20:15:00+00
144	30	532.30	453.60	52.10	8.80	6.70	1.30	2026-10-24 20:15:00+00
145	13	538.60	444.20	50.50	8.80	6.70	1.30	2026-10-25 20:15:00+00
146	14	502.60	441.70	48.30	8.80	6.70	1.30	2026-10-26 20:15:00+00
147	31	518.40	443.40	51.00	8.80	6.70	1.30	2026-10-27 20:15:00+00
148	32	538.20	438.50	49.20	8.80	6.70	1.30	2026-10-28 20:15:00+00
149	33	496.90	426.80	48.70	8.80	6.70	1.30	2026-10-29 20:15:00+00
150	34	512.60	417.90	51.30	8.80	6.70	1.30	2026-10-30 20:15:00+00
151	35	520.40	475.00	50.00	8.80	6.70	1.30	2026-10-31 20:15:00+00
152	35	630.00	660.00	62.00	\N	\N	\N	2026-10-31 09:13:42.926279+00
153	35	624.00	476.00	51.00	\N	\N	\N	2026-10-31 09:13:52.861035+00
154	35	625.00	467.00	51.00	\N	\N	\N	2026-10-31 09:13:56.573385+00
155	35	625.00	467.00	51.00	\N	\N	\N	2026-10-31 09:14:02.783989+00
156	35	625.00	467.00	51.00	\N	\N	\N	2026-10-31 09:14:06.449021+00
157	35	655.00	461.00	51.00	\N	\N	\N	2026-10-31 09:14:14.019472+00
158	35	649.00	497.00	53.00	\N	\N	\N	2026-10-31 09:14:17.796402+00
159	35	655.00	461.00	51.00	\N	\N	\N	2026-10-31 09:14:21.568026+00
160	35	651.00	486.00	53.00	\N	\N	\N	2026-10-31 09:14:31.461539+00
161	35	648.00	507.00	54.00	\N	\N	\N	2026-10-31 09:14:38.836939+00
162	35	648.00	516.00	54.00	\N	\N	\N	2026-10-31 09:14:47.61884+00
163	35	648.00	521.00	54.00	\N	\N	\N	2026-10-31 09:14:51.245162+00
164	35	648.00	517.00	54.00	\N	\N	\N	2026-10-31 09:15:04.654882+00
165	35	649.00	497.00	53.00	\N	\N	\N	2026-10-31 09:15:11.974124+00
166	35	649.00	497.00	53.00	\N	\N	\N	2026-10-31 09:15:25.578971+00
167	35	649.00	497.00	53.00	\N	\N	\N	2026-10-31 09:15:35.761651+00
168	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:16:56.208457+00
169	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:16:59.765943+00
170	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:17:09.681571+00
171	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:17:19.499591+00
172	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:17:23.258866+00
173	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:17:32.831532+00
174	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:17:36.332126+00
175	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:17:46.033182+00
176	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:17:53.817419+00
177	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:18:03.554059+00
178	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:18:08.515283+00
179	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:18:14.742179+00
180	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:18:22.562235+00
181	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:18:32.017612+00
182	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:18:35.625135+00
183	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:18:43.017447+00
184	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:18:50.323015+00
185	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:18:54.005449+00
186	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:19:06.530671+00
187	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:19:13.041935+00
188	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:19:20.694849+00
189	35	648.00	497.00	53.00	\N	\N	\N	2026-10-31 09:19:40.173952+00
190	35	647.00	497.00	53.00	\N	\N	\N	2026-10-31 09:19:43.774081+00
191	35	652.00	471.00	52.00	\N	\N	\N	2026-10-31 09:19:53.419054+00
192	35	650.00	480.00	52.00	\N	\N	\N	2026-10-31 09:19:57.200345+00
193	35	653.00	464.00	51.00	\N	\N	\N	2026-10-31 09:20:03.414758+00
194	35	649.00	483.00	52.00	\N	\N	\N	2026-10-31 09:20:07.079385+00
195	35	647.00	517.00	54.00	\N	\N	\N	2026-10-31 09:20:10.775443+00
196	35	651.00	473.00	52.00	\N	\N	\N	2026-10-31 09:20:24.788385+00
197	35	648.00	495.00	53.00	\N	\N	\N	2026-10-31 09:20:32.110967+00
198	35	650.00	475.00	52.00	\N	\N	\N	2026-10-31 09:20:49.247212+00
199	35	648.00	488.00	53.00	\N	\N	\N	2026-10-31 09:20:53.033379+00
200	35	650.00	479.00	52.00	\N	\N	\N	2026-10-31 09:21:18.302556+00
201	35	646.00	500.00	53.00	\N	\N	\N	2026-10-31 09:21:24.536895+00
202	35	646.00	503.00	53.00	\N	\N	\N	2026-10-31 09:21:35.268801+00
203	35	648.00	492.00	53.00	\N	\N	\N	2026-10-31 09:21:41.482392+00
204	35	647.00	499.00	53.00	\N	\N	\N	2026-10-31 09:21:56.046729+00
205	35	646.00	517.00	54.00	\N	\N	\N	2026-10-31 09:22:02.080394+00
206	35	646.00	510.00	54.00	\N	\N	\N	2026-10-31 09:22:11.821777+00
207	35	649.00	484.00	52.00	\N	\N	\N	2026-10-31 09:22:19.232402+00
208	35	646.00	503.00	53.00	\N	\N	\N	2026-10-31 09:22:25.337845+00
209	35	647.00	495.00	53.00	\N	\N	\N	2026-10-31 09:22:31.476331+00
210	35	651.00	469.00	52.00	\N	\N	\N	2026-10-31 09:22:39.090105+00
211	35	652.00	466.00	51.00	\N	\N	\N	2026-10-31 09:22:52.982143+00
212	35	646.00	499.00	53.00	\N	\N	\N	2026-10-31 09:22:59.250399+00
213	35	650.00	474.00	52.00	\N	\N	\N	2026-10-31 09:23:09.414902+00
214	35	650.00	476.00	52.00	\N	\N	\N	2026-10-31 09:23:16.939356+00
215	35	646.00	519.00	54.00	\N	\N	\N	2026-10-31 09:23:28.360104+00
216	35	647.00	495.00	53.00	\N	\N	\N	2026-10-31 09:23:34.611111+00
217	35	649.00	479.00	52.00	\N	\N	\N	2026-10-31 09:23:46.040396+00
218	35	648.00	486.00	52.00	\N	\N	\N	2026-10-31 09:23:53.329038+00
219	35	649.00	479.00	52.00	\N	\N	\N	2026-10-31 09:24:00.874819+00
220	35	650.00	475.00	52.00	\N	\N	\N	2026-10-31 09:24:07.135373+00
221	35	646.00	496.00	53.00	\N	\N	\N	2026-10-31 09:24:18.684527+00
238	46	536.40	470.50	50.80	8.80	6.70	1.30	2026-11-01 20:15:00+00
239	47	506.40	437.30	50.70	8.80	6.70	1.30	2026-11-02 20:15:00+00
240	36	522.40	436.20	49.30	8.80	6.70	1.30	2026-11-03 20:15:00+00
241	37	490.50	425.70	48.00	8.80	6.70	1.30	2026-11-04 20:15:00+00
242	48	530.00	425.50	50.00	8.80	6.70	1.30	2026-11-05 20:15:00+00
243	49	482.30	428.00	47.40	8.80	6.70	1.30	2026-11-06 20:15:00+00
244	38	522.90	438.00	51.00	8.80	6.70	1.30	2026-11-07 20:15:00+00
245	50	497.50	446.10	50.20	8.80	6.70	1.30	2026-11-08 20:15:00+00
246	51	510.70	455.80	49.60	8.80	6.70	1.30	2026-11-09 20:15:00+00
247	52	522.20	443.10	51.40	8.80	6.70	1.30	2026-11-10 20:15:00+00
248	53	555.10	437.70	46.40	8.80	6.70	1.30	2026-11-11 20:15:00+00
250	41	529.30	454.10	47.90	8.80	6.70	1.30	2026-11-13 20:15:00+00
252	54	534.40	443.40	54.60	8.80	6.70	1.30	2026-11-15 20:15:00+00
253	55	521.90	436.80	48.60	8.80	6.70	1.30	2026-11-16 20:15:00+00
254	56	509.20	440.30	51.70	8.80	6.70	1.30	2026-11-17 20:15:00+00
255	57	516.00	426.70	46.30	8.80	6.70	1.30	2026-11-18 20:15:00+00
249	40	525.10	445.40	45.10	8.80	6.70	1.30	2026-11-12 20:15:00+00
251	43	539.10	440.30	49.70	8.80	6.70	1.30	2026-11-14 20:15:00+00
256	45	510.10	420.50	45.20	8.80	6.70	1.30	2026-11-19 20:15:00+00
263	58	511.50	447.20	49.50	8.80	6.70	1.30	2026-11-20 20:15:00+00
264	58	770.00	663.00	63.00	\N	\N	\N	2026-11-20 23:49:57.613955+00
265	58	770.00	663.00	63.00	\N	\N	\N	2026-11-20 23:50:10.512765+00
266	58	770.00	663.00	63.00	\N	\N	\N	2026-11-20 23:51:11.131803+00
267	59	520.50	463.70	54.20	8.80	6.70	1.30	2026-11-21 20:15:00+00
268	59	888.00	696.00	70.00	\N	\N	\N	2026-11-21 00:54:52.256599+00
269	59	888.00	696.00	70.00	\N	\N	\N	2026-11-21 00:55:35.160954+00
270	59	888.00	696.00	70.00	\N	\N	\N	2026-11-21 01:02:42.396466+00
271	59	888.00	696.00	70.00	\N	\N	\N	2026-11-21 01:09:19.412624+00
272	59	888.00	696.00	70.00	\N	\N	\N	2026-11-21 01:09:56.154485+00
273	59	888.00	696.00	70.00	\N	\N	\N	2026-11-21 01:10:57.025279+00
274	59	888.00	696.00	70.00	\N	\N	\N	2026-11-21 01:11:56.10174+00
275	59	888.00	696.00	70.00	\N	\N	\N	2026-11-21 01:12:57.336822+00
276	59	888.00	696.00	70.00	\N	\N	\N	2026-11-21 01:13:56.120688+00
277	59	888.00	696.00	70.00	\N	\N	\N	2026-11-21 01:14:56.843952+00
278	59	888.00	696.00	70.00	\N	\N	\N	2026-11-21 01:15:56.560278+00
279	62	796.00	680.00	64.00	\N	\N	\N	2026-11-23 15:09:28.682017+00
283	67	931.00	754.00	75.00	\N	\N	\N	2026-11-27 12:14:31.107496+00
284	67	931.00	754.00	75.00	\N	\N	\N	2026-11-27 13:00:15.289357+00
285	67	931.00	754.00	75.00	\N	\N	\N	2026-11-27 13:00:18.389251+00
\.


--
-- TOC entry 4368 (class 0 OID 17921)
-- Dependencies: 420
-- Data for Name: quimico; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.quimico (id_quimico, nombre, sigla, unidad_medida, stock_actual, stock_minimo, activo, creado_en) FROM stdin;
3	Sulfato de Cobre	COB	g	9587.00	5.00	t	2026-09-14 03:44:44.71076+00
2	Sulfato de Aluminio	ALU	g	1800.00	10.00	t	2026-09-14 03:44:44.71076+00
1	Cloro	CLO	g	3023.00	20.00	t	2026-09-14 03:44:44.71076+00
\.


--
-- TOC entry 4360 (class 0 OID 17841)
-- Dependencies: 412
-- Data for Name: resumen_diario; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.resumen_diario (id_resumen, id_jornada, promedio_ph, max_ph, min_ph, promedio_turbidez, max_turbidez, promedio_temperatura, total_personas, promedio_personas, pico_personas) FROM stdin;
67	15	7.47	7.66	7.31	2.61	4.20	27.39	133	16.50	34
68	16	7.46	7.63	7.32	2.72	4.10	27.39	136	19.10	40
69	17	7.49	7.65	7.25	3.32	5.04	27.49	284	36.80	73
70	18	7.52	7.74	7.36	2.96	4.66	27.52	253	31.20	59
71	19	7.48	7.74	7.21	2.72	4.47	28.08	162	21.40	45
72	5	7.47	7.65	7.12	2.58	3.95	27.52	144	19.00	39
73	6	7.48	7.70	7.33	2.76	3.92	26.88	133	18.60	39
74	20	7.46	7.65	7.18	3.08	5.17	27.62	179	27.70	53
75	21	7.42	7.57	7.30	2.79	4.33	27.66	152	21.90	46
76	7	7.48	7.67	7.32	3.39	5.26	27.47	295	39.90	82
77	8	7.45	7.63	7.17	3.23	5.30	27.80	310	39.90	82
78	9	7.48	7.69	7.25	2.88	4.77	27.52	179	25.50	53
79	22	7.43	7.56	7.27	2.68	4.34	27.48	178	25.50	51
80	10	7.40	7.57	7.27	2.85	4.44	27.56	177	21.20	40
81	23	7.43	7.64	7.27	2.77	4.09	27.28	184	26.50	53
82	24	7.45	7.61	7.26	2.81	3.88	27.18	150	20.50	42
83	25	7.43	7.58	7.18	3.45	5.60	27.11	308	45.50	90
84	11	7.45	7.73	7.20	3.34	5.65	26.28	306	41.20	87
85	26	7.41	7.59	7.13	2.67	4.34	27.03	178	23.20	54
86	27	7.41	7.56	7.25	2.74	4.17	27.55	163	23.10	50
87	12	7.48	7.63	7.28	3.03	4.41	26.83	163	25.40	51
88	28	7.41	7.58	7.23	2.65	3.88	27.16	146	21.20	44
89	29	7.42	7.62	7.21	2.76	4.11	26.95	158	24.20	47
90	30	7.47	7.73	7.33	3.47	5.65	26.90	292	41.30	81
91	13	7.50	7.70	7.32	3.18	4.50	26.72	253	35.20	66
92	14	7.47	7.69	7.38	2.72	4.02	26.20	152	21.80	45
93	31	7.47	7.69	7.17	2.84	4.78	27.11	177	24.50	51
94	32	7.49	7.71	7.30	2.62	3.97	27.02	136	20.30	41
95	33	7.45	7.63	7.35	2.55	3.98	27.16	118	16.40	35
96	34	7.53	7.71	7.32	2.83	4.30	27.19	153	21.80	44
111	51	7.45	7.65	7.16	2.71	3.82	27.68	143	19.00	42
112	52	7.47	7.74	7.22	2.92	4.65	27.61	182	25.10	47
113	53	7.44	7.61	7.28	2.78	4.04	27.58	179	27.80	52
115	41	7.48	7.65	7.22	2.81	4.46	27.26	179	25.80	52
117	54	7.44	7.61	7.18	3.57	5.24	27.11	264	37.50	70
118	55	7.40	7.50	7.24	2.63	4.13	27.35	123	18.80	34
119	56	7.36	7.51	7.21	2.81	4.12	26.30	178	24.20	49
120	57	7.47	7.66	7.23	2.77	4.51	27.13	149	21.00	44
114	40	7.46	7.65	7.29	2.67	4.08	26.76	129	15.80	35
116	43	7.45	7.74	7.21	3.35	5.33	27.85	294	42.50	85
121	45	7.43	7.66	7.22	2.70	4.32	27.12	129	18.50	39
124	59	5.61	7.54	2.22	1.98	4.57	27.17	264	13.20	264
125	62	7.36	7.46	7.24	2.49	3.48	27.56	150	18.75	150
97	35	2.29	7.40	2.22	0.02	1.08	17.25	226	3.18	226
123	58	6.44	7.50	2.22	2.06	3.78	27.14	184	11.50	184
127	67	7.09	7.64	5.28	5.23	27.69	30.03	255	21.25	255
103	46	7.50	7.74	7.30	3.22	5.24	27.38	248	33.50	72
104	47	7.45	7.63	7.23	2.83	4.10	27.48	156	23.50	47
105	36	7.51	7.63	7.31	2.65	3.97	27.42	186	24.80	49
106	37	7.48	7.68	7.34	2.49	3.79	26.72	129	19.50	37
107	48	7.51	7.63	7.38	2.89	4.20	27.58	159	24.30	47
108	49	7.51	7.67	7.34	2.74	4.40	27.48	144	20.90	42
109	38	7.42	7.55	7.27	3.15	5.35	27.55	223	31.30	66
110	50	7.43	7.59	7.28	3.00	4.58	27.97	223	29.80	53
\.


--
-- TOC entry 4342 (class 0 OID 17750)
-- Dependencies: 394
-- Data for Name: rol_usuario; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.rol_usuario (id_rol, nombre, sigla) FROM stdin;
1	Administrador	ADM
2	Operador	OPE
3	Cajero	CAJ
\.


--
-- TOC entry 4366 (class 0 OID 17899)
-- Dependencies: 418
-- Data for Name: senal_dosificacion; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.senal_dosificacion (id_senal, id_dosificacion, id_dispositivo, sigla_tipo_senal, fecha_hora, detalle) FROM stdin;
\.


--
-- TOC entry 4350 (class 0 OID 17782)
-- Dependencies: 402
-- Data for Name: tipo_movimiento_inventario; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.tipo_movimiento_inventario (id_tipo_movimiento, nombre, sigla) FROM stdin;
1	Entrada	ENT
2	Salida	SAL
3	Ajuste	AJU
\.


--
-- TOC entry 4348 (class 0 OID 17774)
-- Dependencies: 400
-- Data for Name: tipo_senal; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.tipo_senal (id_tipo_senal, nombre, sigla) FROM stdin;
1	Inicio	INI
2	Fin	FIN
3	Error	ERR
4	Alerta	ALE
\.


--
-- TOC entry 4354 (class 0 OID 17798)
-- Dependencies: 406
-- Data for Name: usuario; Type: TABLE DATA; Schema: piscina_lstm3; Owner: -
--

COPY piscina_lstm3.usuario (id_usuario, nombre_completo, correo, password, sigla_rol, fecha_registro, debe_cambiar_password, activo, nombre, primer_apellido, segundo_apellido, doble_factor_activo, codigo_2fa_hash, codigo_2fa_expira) FROM stdin;
13	\N	oroscoshakira43@gmail.com	$2b$12$TcwtBCgtKj5ezgxMFW8go.N7doEIipwzmWl45.db5zKLLWZAPpOI2	ADM	2026-09-09 21:17:41.379622+00	f	f	Anastacia	Bejarano	ludovico	t	\N	\N
14	\N	oroscoshakira43@gmail.com	$2b$12$ug0.ufPO.WWg3uR3Ux9zpOi9PL/yRofJANVj8ukGetkbcq4FIUhJ6	CAJ	2026-09-12 16:54:10.804494+00	f	t	Ayana	Gutierrez	Saavedra	f	\N	\N
6	Ayana Gutierrez Saavedra	oroscoshakira43@gmail.com	$2b$12$UnwodEbVW3kwkiq8eRiNh.aEJwjId7pYW2c8dVm9LmgDL.WSnp9Yi	OPE	2026-09-08 06:43:32.888991+00	f	f	Ayana	Gutierrez	Saavedra	f	\N	\N
5	Anastacia Bejarano	ayanaog2005@gmail.com	$2b$12$ZfIsMR0J8iz8XpCE/WLSHOU4Si1THPleaB.cj.H886CPxmKfD16hy	OPE	2026-09-08 03:53:37.873075+00	f	t	Anastacia	Bejarano	ludovico	f	\N	\N
11	\N	orosquitogutierrez@gmail.com	$2b$12$MzimVKa56eorrlVzaeDaAe92TWQgUeZScQSEdv8U6pk/eCNrDvh9y	OPE	2026-09-09 10:47:03.107411+00	t	f	Anastacia	Bejarano	Saavedra	f	\N	\N
10	\N	oroscoshakira43@gmail.com	$2b$12$mA0RYnyDRb8krnE3OawzR.yHbSiCXzAt4owPeOtR/rEiFNx.D1q3C	OPE	2026-09-09 10:29:33.650841+00	f	f	Anastacia	Gutierrez	ludovico	f	\N	\N
12	\N	oroscoshakira43@gmail.com	$2b$12$QnqerB9X9ulWDoM6uC0EAO2Xtc5PIb.pnVaDooFtPk.qfY7f6f52S	ADM	2026-09-09 21:00:48.745616+00	f	f	Anastacia	Gutierrez	Saavedra	f	\N	\N
15	\N	oroskitogutierrez@gmail.com	$2b$12$.dn03X0mEIkWmlEmubCIjeSNIoKR/s08F5brSKeEWmt97blnMZvpq	OPE	2026-09-14 03:16:13.181136+00	f	t	Edgar	Orosco	Linares	f	\N	\N
1	Shakira	shakiraog2005@gmail.com	$2b$12$MhD5xGnCkcq6Wi9NShhRFuwAcrS08YH0TSpIS5LghN1fL687CMNX2	ADM	2026-09-08 01:14:37.861379+00	f	t	Shakira			f	\N	\N
\.


--
-- TOC entry 4408 (class 0 OID 18841)
-- Dependencies: 460
-- Data for Name: aforo_camara; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.aforo_camara (id_registro, id_jornada, fecha_hora, cantidad_personas, id_dispositivo, creado_en) FROM stdin;
\.


--
-- TOC entry 4406 (class 0 OID 18817)
-- Dependencies: 458
-- Data for Name: aforo_manual; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.aforo_manual (id_registro, id_jornada, id_usuario, fecha, hora_inicio, hora_fin, cantidad_personas, observaciones, creado_en) FROM stdin;
\.


--
-- TOC entry 4398 (class 0 OID 18710)
-- Dependencies: 450
-- Data for Name: dosificacion; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dosificacion (id_dosificacion, id_jornada, aluminio_g, cobre_g, cloro_g, sigla_metodo, sigla_estado, fecha_activacion, fecha_finalizacion, creado_en) FROM stdin;
\.


--
-- TOC entry 4380 (class 0 OID 18606)
-- Dependencies: 432
-- Data for Name: estado_dosificacion; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.estado_dosificacion (id_estado, nombre, sigla) FROM stdin;
1	Activa	ACT
2	Finalizada	FIN
3	Cancelada	CAN
\.


--
-- TOC entry 4390 (class 0 OID 18654)
-- Dependencies: 442
-- Data for Name: jornada; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.jornada (id_jornada, fecha, observaciones, creado_en) FROM stdin;
\.


--
-- TOC entry 4410 (class 0 OID 18858)
-- Dependencies: 462
-- Data for Name: log_auditoria; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.log_auditoria (id_log, id_usuario, modulo, accion, entidad, detalle, ip_origen, fecha_hora) FROM stdin;
1	\N	quimico	UPDATE	quimico	{"nuevo": {"sigla": "CLO", "activo": true, "nombre": "Cloro", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 1100.00, "stock_minimo": 20.00, "unidad_medida": "g"}, "anterior": {"sigla": "CLO", "activo": true, "nombre": "Cloro Liquido", "creado_en": "2026-09-14T03:44:44.71076+00:00", "id_quimico": 1, "stock_actual": 1100.00, "stock_minimo": 20.00, "unidad_medida": "g"}}	\N	2026-10-12 21:14:44.608529+00
2	\N	quimico	DELETE	quimico	{"sigla": "SAL", "activo": true, "nombre": "sal", "creado_en": "2026-10-21T08:11:10.240812+00:00", "id_quimico": 4, "stock_actual": 1000.00, "stock_minimo": 100.00, "unidad_medida": "g"}	\N	2026-10-21 08:12:33.027543+00
\.


--
-- TOC entry 4392 (class 0 OID 18664)
-- Dependencies: 444
-- Data for Name: medicion; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.medicion (id_medicion, id_jornada, fecha_hora, ph, turbidez, temperatura) FROM stdin;
\.


--
-- TOC entry 4378 (class 0 OID 18598)
-- Dependencies: 430
-- Data for Name: metodo_dosificacion; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.metodo_dosificacion (id_metodo, nombre, sigla) FROM stdin;
1	Manual	MAN
2	Automático	AUT
\.


--
-- TOC entry 4404 (class 0 OID 18776)
-- Dependencies: 456
-- Data for Name: movimiento_inventario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.movimiento_inventario (id_movimiento, sigla_quimico, sigla_tipo_movimiento, sigla_origen, cantidad, stock_resultante, id_dosificacion, id_usuario, fecha_hora, observaciones) FROM stdin;
\.


--
-- TOC entry 4386 (class 0 OID 18630)
-- Dependencies: 438
-- Data for Name: origen_movimiento; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.origen_movimiento (id_origen, nombre, sigla) FROM stdin;
1	Dosificación	DOS
2	Compra	COM
3	Ajuste manual	AJM
\.


--
-- TOC entry 4396 (class 0 OID 18696)
-- Dependencies: 448
-- Data for Name: prediccion; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.prediccion (id_prediccion, id_jornada, aluminio_pred, cobre_pred, cloro_pred, error_aluminio, error_cobre, error_cloro, fecha_prediccion) FROM stdin;
\.


--
-- TOC entry 4402 (class 0 OID 18761)
-- Dependencies: 454
-- Data for Name: quimico; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.quimico (id_quimico, nombre, sigla, unidad_medida, stock_actual, stock_minimo, activo, creado_en) FROM stdin;
1	Sulfato de cobre	SCOB	g	0.00	500.00	t	2026-09-14 03:47:51.038088+00
2	Sulfato de aluminio	SALU	g	0.00	500.00	t	2026-09-14 03:47:51.038088+00
3	Cloro	CLORO	g	0.00	500.00	t	2026-09-14 03:47:51.038088+00
\.


--
-- TOC entry 4394 (class 0 OID 18681)
-- Dependencies: 446
-- Data for Name: resumen_diario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.resumen_diario (id_resumen, id_jornada, promedio_ph, max_ph, min_ph, promedio_turbidez, max_turbidez, promedio_temperatura, total_personas, promedio_personas, pico_personas) FROM stdin;
\.


--
-- TOC entry 4376 (class 0 OID 18590)
-- Dependencies: 428
-- Data for Name: rol_usuario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rol_usuario (id_rol, nombre, sigla) FROM stdin;
1	Administrador	ADM
2	Operador	OPE
\.


--
-- TOC entry 4400 (class 0 OID 18739)
-- Dependencies: 452
-- Data for Name: senal_dosificacion; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.senal_dosificacion (id_senal, id_dosificacion, id_dispositivo, sigla_tipo_senal, fecha_hora, detalle) FROM stdin;
\.


--
-- TOC entry 4384 (class 0 OID 18622)
-- Dependencies: 436
-- Data for Name: tipo_movimiento_inventario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tipo_movimiento_inventario (id_tipo_movimiento, nombre, sigla) FROM stdin;
1	Entrada	ENT
2	Salida	SAL
3	Ajuste	AJU
\.


--
-- TOC entry 4382 (class 0 OID 18614)
-- Dependencies: 434
-- Data for Name: tipo_senal; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tipo_senal (id_tipo_senal, nombre, sigla) FROM stdin;
1	Inicio	INI
2	Fin	FIN
3	Error	ERR
4	Alerta	ALE
\.


--
-- TOC entry 4388 (class 0 OID 18638)
-- Dependencies: 440
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.usuario (id_usuario, nombre, correo, password, sigla_rol, fecha_registro) FROM stdin;
\.


--
-- TOC entry 4445 (class 0 OID 0)
-- Dependencies: 423
-- Name: aforo_camara_id_registro_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.aforo_camara_id_registro_seq', 2109, true);


--
-- TOC entry 4446 (class 0 OID 0)
-- Dependencies: 463
-- Name: aforo_manual_id_registro_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.aforo_manual_id_registro_seq', 731, true);


--
-- TOC entry 4447 (class 0 OID 0)
-- Dependencies: 415
-- Name: dosificacion_id_dosificacion_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.dosificacion_id_dosificacion_seq', 83, true);


--
-- TOC entry 4448 (class 0 OID 0)
-- Dependencies: 469
-- Name: dosificacion_parcial_id_parcial_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.dosificacion_parcial_id_parcial_seq', 96, true);


--
-- TOC entry 4449 (class 0 OID 0)
-- Dependencies: 397
-- Name: estado_dosificacion_id_estado_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.estado_dosificacion_id_estado_seq', 3, true);


--
-- TOC entry 4450 (class 0 OID 0)
-- Dependencies: 407
-- Name: jornada_id_jornada_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.jornada_id_jornada_seq', 67, true);


--
-- TOC entry 4451 (class 0 OID 0)
-- Dependencies: 425
-- Name: log_auditoria_id_log_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.log_auditoria_id_log_seq', 1933, true);


--
-- TOC entry 4452 (class 0 OID 0)
-- Dependencies: 409
-- Name: medicion_id_medicion_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.medicion_id_medicion_seq', 1454, true);


--
-- TOC entry 4453 (class 0 OID 0)
-- Dependencies: 395
-- Name: metodo_dosificacion_id_metodo_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.metodo_dosificacion_id_metodo_seq', 2, true);


--
-- TOC entry 4454 (class 0 OID 0)
-- Dependencies: 421
-- Name: movimiento_inventario_id_movimiento_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.movimiento_inventario_id_movimiento_seq', 117, true);


--
-- TOC entry 4455 (class 0 OID 0)
-- Dependencies: 403
-- Name: origen_movimiento_id_origen_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.origen_movimiento_id_origen_seq', 207, true);


--
-- TOC entry 4456 (class 0 OID 0)
-- Dependencies: 413
-- Name: prediccion_id_prediccion_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.prediccion_id_prediccion_seq', 285, true);


--
-- TOC entry 4457 (class 0 OID 0)
-- Dependencies: 419
-- Name: quimico_id_quimico_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.quimico_id_quimico_seq', 4, true);


--
-- TOC entry 4458 (class 0 OID 0)
-- Dependencies: 411
-- Name: resumen_diario_id_resumen_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.resumen_diario_id_resumen_seq', 127, true);


--
-- TOC entry 4459 (class 0 OID 0)
-- Dependencies: 393
-- Name: rol_usuario_id_rol_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.rol_usuario_id_rol_seq', 3, true);


--
-- TOC entry 4460 (class 0 OID 0)
-- Dependencies: 417
-- Name: senal_dosificacion_id_senal_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.senal_dosificacion_id_senal_seq', 1, false);


--
-- TOC entry 4461 (class 0 OID 0)
-- Dependencies: 401
-- Name: tipo_movimiento_inventario_id_tipo_movimiento_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.tipo_movimiento_inventario_id_tipo_movimiento_seq', 3, true);


--
-- TOC entry 4462 (class 0 OID 0)
-- Dependencies: 399
-- Name: tipo_senal_id_tipo_senal_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.tipo_senal_id_tipo_senal_seq', 4, true);


--
-- TOC entry 4463 (class 0 OID 0)
-- Dependencies: 405
-- Name: usuario_id_usuario_seq; Type: SEQUENCE SET; Schema: piscina_lstm3; Owner: -
--

SELECT pg_catalog.setval('piscina_lstm3.usuario_id_usuario_seq', 15, true);


--
-- TOC entry 4464 (class 0 OID 0)
-- Dependencies: 459
-- Name: aforo_camara_id_registro_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.aforo_camara_id_registro_seq', 1, false);


--
-- TOC entry 4465 (class 0 OID 0)
-- Dependencies: 457
-- Name: aforo_manual_id_registro_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.aforo_manual_id_registro_seq', 1, false);


--
-- TOC entry 4466 (class 0 OID 0)
-- Dependencies: 449
-- Name: dosificacion_id_dosificacion_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dosificacion_id_dosificacion_seq', 1, false);


--
-- TOC entry 4467 (class 0 OID 0)
-- Dependencies: 431
-- Name: estado_dosificacion_id_estado_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.estado_dosificacion_id_estado_seq', 3, true);


--
-- TOC entry 4468 (class 0 OID 0)
-- Dependencies: 441
-- Name: jornada_id_jornada_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.jornada_id_jornada_seq', 1, false);


--
-- TOC entry 4469 (class 0 OID 0)
-- Dependencies: 461
-- Name: log_auditoria_id_log_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.log_auditoria_id_log_seq', 3, true);


--
-- TOC entry 4470 (class 0 OID 0)
-- Dependencies: 443
-- Name: medicion_id_medicion_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.medicion_id_medicion_seq', 1, false);


--
-- TOC entry 4471 (class 0 OID 0)
-- Dependencies: 429
-- Name: metodo_dosificacion_id_metodo_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.metodo_dosificacion_id_metodo_seq', 2, true);


--
-- TOC entry 4472 (class 0 OID 0)
-- Dependencies: 455
-- Name: movimiento_inventario_id_movimiento_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.movimiento_inventario_id_movimiento_seq', 1, false);


--
-- TOC entry 4473 (class 0 OID 0)
-- Dependencies: 437
-- Name: origen_movimiento_id_origen_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.origen_movimiento_id_origen_seq', 3, true);


--
-- TOC entry 4474 (class 0 OID 0)
-- Dependencies: 447
-- Name: prediccion_id_prediccion_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.prediccion_id_prediccion_seq', 1, false);


--
-- TOC entry 4475 (class 0 OID 0)
-- Dependencies: 453
-- Name: quimico_id_quimico_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.quimico_id_quimico_seq', 3, true);


--
-- TOC entry 4476 (class 0 OID 0)
-- Dependencies: 445
-- Name: resumen_diario_id_resumen_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.resumen_diario_id_resumen_seq', 1, false);


--
-- TOC entry 4477 (class 0 OID 0)
-- Dependencies: 427
-- Name: rol_usuario_id_rol_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rol_usuario_id_rol_seq', 2, true);


--
-- TOC entry 4478 (class 0 OID 0)
-- Dependencies: 451
-- Name: senal_dosificacion_id_senal_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.senal_dosificacion_id_senal_seq', 1, false);


--
-- TOC entry 4479 (class 0 OID 0)
-- Dependencies: 435
-- Name: tipo_movimiento_inventario_id_tipo_movimiento_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tipo_movimiento_inventario_id_tipo_movimiento_seq', 3, true);


--
-- TOC entry 4480 (class 0 OID 0)
-- Dependencies: 433
-- Name: tipo_senal_id_tipo_senal_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tipo_senal_id_tipo_senal_seq', 4, true);


--
-- TOC entry 4481 (class 0 OID 0)
-- Dependencies: 439
-- Name: usuario_id_usuario_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.usuario_id_usuario_seq', 1, false);


--
-- TOC entry 4026 (class 2606 OID 18009)
-- Name: aforo_camara aforo_camara_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.aforo_camara
    ADD CONSTRAINT aforo_camara_pkey PRIMARY KEY (id_registro);


--
-- TOC entry 4109 (class 2606 OID 18924)
-- Name: aforo_manual aforo_manual_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.aforo_manual
    ADD CONSTRAINT aforo_manual_pkey PRIMARY KEY (id_registro);


--
-- TOC entry 4113 (class 2606 OID 25424)
-- Name: dosificacion_parcial dosificacion_parcial_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.dosificacion_parcial
    ADD CONSTRAINT dosificacion_parcial_pkey PRIMARY KEY (id_parcial);


--
-- TOC entry 4006 (class 2606 OID 17879)
-- Name: dosificacion dosificacion_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.dosificacion
    ADD CONSTRAINT dosificacion_pkey PRIMARY KEY (id_dosificacion);


--
-- TOC entry 3974 (class 2606 OID 17770)
-- Name: estado_dosificacion estado_dosificacion_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.estado_dosificacion
    ADD CONSTRAINT estado_dosificacion_pkey PRIMARY KEY (id_estado);


--
-- TOC entry 3976 (class 2606 OID 17772)
-- Name: estado_dosificacion estado_dosificacion_sigla_key; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.estado_dosificacion
    ADD CONSTRAINT estado_dosificacion_sigla_key UNIQUE (sigla);


--
-- TOC entry 3994 (class 2606 OID 17822)
-- Name: jornada jornada_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.jornada
    ADD CONSTRAINT jornada_pkey PRIMARY KEY (id_jornada);


--
-- TOC entry 4033 (class 2606 OID 18026)
-- Name: log_auditoria log_auditoria_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.log_auditoria
    ADD CONSTRAINT log_auditoria_pkey PRIMARY KEY (id_log);


--
-- TOC entry 3998 (class 2606 OID 17832)
-- Name: medicion medicion_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.medicion
    ADD CONSTRAINT medicion_pkey PRIMARY KEY (id_medicion);


--
-- TOC entry 3970 (class 2606 OID 17762)
-- Name: metodo_dosificacion metodo_dosificacion_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.metodo_dosificacion
    ADD CONSTRAINT metodo_dosificacion_pkey PRIMARY KEY (id_metodo);


--
-- TOC entry 3972 (class 2606 OID 17764)
-- Name: metodo_dosificacion metodo_dosificacion_sigla_key; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.metodo_dosificacion
    ADD CONSTRAINT metodo_dosificacion_sigla_key UNIQUE (sigla);


--
-- TOC entry 4024 (class 2606 OID 17945)
-- Name: movimiento_inventario movimiento_inventario_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_pkey PRIMARY KEY (id_movimiento);


--
-- TOC entry 3986 (class 2606 OID 17794)
-- Name: origen_movimiento origen_movimiento_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.origen_movimiento
    ADD CONSTRAINT origen_movimiento_pkey PRIMARY KEY (id_origen);


--
-- TOC entry 3988 (class 2606 OID 17796)
-- Name: origen_movimiento origen_movimiento_sigla_key; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.origen_movimiento
    ADD CONSTRAINT origen_movimiento_sigla_key UNIQUE (sigla);


--
-- TOC entry 4004 (class 2606 OID 17862)
-- Name: prediccion prediccion_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.prediccion
    ADD CONSTRAINT prediccion_pkey PRIMARY KEY (id_prediccion);


--
-- TOC entry 4015 (class 2606 OID 17932)
-- Name: quimico quimico_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.quimico
    ADD CONSTRAINT quimico_pkey PRIMARY KEY (id_quimico);


--
-- TOC entry 4017 (class 2606 OID 17934)
-- Name: quimico quimico_sigla_key; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.quimico
    ADD CONSTRAINT quimico_sigla_key UNIQUE (sigla);


--
-- TOC entry 4001 (class 2606 OID 17848)
-- Name: resumen_diario resumen_diario_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.resumen_diario
    ADD CONSTRAINT resumen_diario_pkey PRIMARY KEY (id_resumen);


--
-- TOC entry 3966 (class 2606 OID 17754)
-- Name: rol_usuario rol_usuario_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.rol_usuario
    ADD CONSTRAINT rol_usuario_pkey PRIMARY KEY (id_rol);


--
-- TOC entry 3968 (class 2606 OID 17756)
-- Name: rol_usuario rol_usuario_sigla_key; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.rol_usuario
    ADD CONSTRAINT rol_usuario_sigla_key UNIQUE (sigla);


--
-- TOC entry 4013 (class 2606 OID 17907)
-- Name: senal_dosificacion senal_dosificacion_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.senal_dosificacion
    ADD CONSTRAINT senal_dosificacion_pkey PRIMARY KEY (id_senal);


--
-- TOC entry 3982 (class 2606 OID 17786)
-- Name: tipo_movimiento_inventario tipo_movimiento_inventario_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.tipo_movimiento_inventario
    ADD CONSTRAINT tipo_movimiento_inventario_pkey PRIMARY KEY (id_tipo_movimiento);


--
-- TOC entry 3984 (class 2606 OID 17788)
-- Name: tipo_movimiento_inventario tipo_movimiento_inventario_sigla_key; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.tipo_movimiento_inventario
    ADD CONSTRAINT tipo_movimiento_inventario_sigla_key UNIQUE (sigla);


--
-- TOC entry 3978 (class 2606 OID 17778)
-- Name: tipo_senal tipo_senal_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.tipo_senal
    ADD CONSTRAINT tipo_senal_pkey PRIMARY KEY (id_tipo_senal);


--
-- TOC entry 3980 (class 2606 OID 17780)
-- Name: tipo_senal tipo_senal_sigla_key; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.tipo_senal
    ADD CONSTRAINT tipo_senal_sigla_key UNIQUE (sigla);


--
-- TOC entry 3992 (class 2606 OID 17804)
-- Name: usuario usuario_pkey; Type: CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id_usuario);


--
-- TOC entry 4100 (class 2606 OID 18849)
-- Name: aforo_camara aforo_camara_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aforo_camara
    ADD CONSTRAINT aforo_camara_pkey PRIMARY KEY (id_registro);


--
-- TOC entry 4096 (class 2606 OID 18827)
-- Name: aforo_manual aforo_manual_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aforo_manual
    ADD CONSTRAINT aforo_manual_pkey PRIMARY KEY (id_registro);


--
-- TOC entry 4076 (class 2606 OID 18719)
-- Name: dosificacion dosificacion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dosificacion
    ADD CONSTRAINT dosificacion_pkey PRIMARY KEY (id_dosificacion);


--
-- TOC entry 4043 (class 2606 OID 18610)
-- Name: estado_dosificacion estado_dosificacion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.estado_dosificacion
    ADD CONSTRAINT estado_dosificacion_pkey PRIMARY KEY (id_estado);


--
-- TOC entry 4045 (class 2606 OID 18612)
-- Name: estado_dosificacion estado_dosificacion_sigla_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.estado_dosificacion
    ADD CONSTRAINT estado_dosificacion_sigla_key UNIQUE (sigla);


--
-- TOC entry 4064 (class 2606 OID 18662)
-- Name: jornada jornada_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jornada
    ADD CONSTRAINT jornada_pkey PRIMARY KEY (id_jornada);


--
-- TOC entry 4107 (class 2606 OID 18866)
-- Name: log_auditoria log_auditoria_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_auditoria
    ADD CONSTRAINT log_auditoria_pkey PRIMARY KEY (id_log);


--
-- TOC entry 4068 (class 2606 OID 18672)
-- Name: medicion medicion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medicion
    ADD CONSTRAINT medicion_pkey PRIMARY KEY (id_medicion);


--
-- TOC entry 4039 (class 2606 OID 18602)
-- Name: metodo_dosificacion metodo_dosificacion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.metodo_dosificacion
    ADD CONSTRAINT metodo_dosificacion_pkey PRIMARY KEY (id_metodo);


--
-- TOC entry 4041 (class 2606 OID 18604)
-- Name: metodo_dosificacion metodo_dosificacion_sigla_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.metodo_dosificacion
    ADD CONSTRAINT metodo_dosificacion_sigla_key UNIQUE (sigla);


--
-- TOC entry 4094 (class 2606 OID 18785)
-- Name: movimiento_inventario movimiento_inventario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_pkey PRIMARY KEY (id_movimiento);


--
-- TOC entry 4055 (class 2606 OID 18634)
-- Name: origen_movimiento origen_movimiento_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.origen_movimiento
    ADD CONSTRAINT origen_movimiento_pkey PRIMARY KEY (id_origen);


--
-- TOC entry 4057 (class 2606 OID 18636)
-- Name: origen_movimiento origen_movimiento_sigla_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.origen_movimiento
    ADD CONSTRAINT origen_movimiento_sigla_key UNIQUE (sigla);


--
-- TOC entry 4074 (class 2606 OID 18702)
-- Name: prediccion prediccion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prediccion
    ADD CONSTRAINT prediccion_pkey PRIMARY KEY (id_prediccion);


--
-- TOC entry 4085 (class 2606 OID 18772)
-- Name: quimico quimico_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quimico
    ADD CONSTRAINT quimico_pkey PRIMARY KEY (id_quimico);


--
-- TOC entry 4087 (class 2606 OID 18774)
-- Name: quimico quimico_sigla_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quimico
    ADD CONSTRAINT quimico_sigla_key UNIQUE (sigla);


--
-- TOC entry 4071 (class 2606 OID 18688)
-- Name: resumen_diario resumen_diario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resumen_diario
    ADD CONSTRAINT resumen_diario_pkey PRIMARY KEY (id_resumen);


--
-- TOC entry 4035 (class 2606 OID 18594)
-- Name: rol_usuario rol_usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol_usuario
    ADD CONSTRAINT rol_usuario_pkey PRIMARY KEY (id_rol);


--
-- TOC entry 4037 (class 2606 OID 18596)
-- Name: rol_usuario rol_usuario_sigla_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol_usuario
    ADD CONSTRAINT rol_usuario_sigla_key UNIQUE (sigla);


--
-- TOC entry 4083 (class 2606 OID 18747)
-- Name: senal_dosificacion senal_dosificacion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.senal_dosificacion
    ADD CONSTRAINT senal_dosificacion_pkey PRIMARY KEY (id_senal);


--
-- TOC entry 4051 (class 2606 OID 18626)
-- Name: tipo_movimiento_inventario tipo_movimiento_inventario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_movimiento_inventario
    ADD CONSTRAINT tipo_movimiento_inventario_pkey PRIMARY KEY (id_tipo_movimiento);


--
-- TOC entry 4053 (class 2606 OID 18628)
-- Name: tipo_movimiento_inventario tipo_movimiento_inventario_sigla_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_movimiento_inventario
    ADD CONSTRAINT tipo_movimiento_inventario_sigla_key UNIQUE (sigla);


--
-- TOC entry 4047 (class 2606 OID 18618)
-- Name: tipo_senal tipo_senal_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_senal
    ADD CONSTRAINT tipo_senal_pkey PRIMARY KEY (id_tipo_senal);


--
-- TOC entry 4049 (class 2606 OID 18620)
-- Name: tipo_senal tipo_senal_sigla_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_senal
    ADD CONSTRAINT tipo_senal_sigla_key UNIQUE (sigla);


--
-- TOC entry 4060 (class 2606 OID 18646)
-- Name: usuario usuario_correo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_correo_key UNIQUE (correo);


--
-- TOC entry 4062 (class 2606 OID 18644)
-- Name: usuario usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id_usuario);


--
-- TOC entry 4027 (class 1259 OID 18016)
-- Name: idx_aforo_camara_fecha_hora; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_aforo_camara_fecha_hora ON piscina_lstm3.aforo_camara USING btree (fecha_hora);


--
-- TOC entry 4028 (class 1259 OID 18015)
-- Name: idx_aforo_camara_jornada; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_aforo_camara_jornada ON piscina_lstm3.aforo_camara USING btree (id_jornada);


--
-- TOC entry 4110 (class 1259 OID 18935)
-- Name: idx_aforo_manual_jornada; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_aforo_manual_jornada ON piscina_lstm3.aforo_manual USING btree (id_jornada);


--
-- TOC entry 4111 (class 1259 OID 18936)
-- Name: idx_aforo_manual_usuario; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_aforo_manual_usuario ON piscina_lstm3.aforo_manual USING btree (id_usuario);


--
-- TOC entry 4007 (class 1259 OID 17895)
-- Name: idx_dosificacion_jornada; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_dosificacion_jornada ON piscina_lstm3.dosificacion USING btree (id_jornada);


--
-- TOC entry 4008 (class 1259 OID 17897)
-- Name: idx_dosificacion_sigla_estado; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_dosificacion_sigla_estado ON piscina_lstm3.dosificacion USING btree (sigla_estado);


--
-- TOC entry 4009 (class 1259 OID 17896)
-- Name: idx_dosificacion_sigla_metodo; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_dosificacion_sigla_metodo ON piscina_lstm3.dosificacion USING btree (sigla_metodo);


--
-- TOC entry 4029 (class 1259 OID 18034)
-- Name: idx_log_detalle; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_log_detalle ON piscina_lstm3.log_auditoria USING gin (detalle);


--
-- TOC entry 4030 (class 1259 OID 18033)
-- Name: idx_log_fecha_hora; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_log_fecha_hora ON piscina_lstm3.log_auditoria USING btree (fecha_hora);


--
-- TOC entry 4031 (class 1259 OID 18032)
-- Name: idx_log_usuario; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_log_usuario ON piscina_lstm3.log_auditoria USING btree (id_usuario);


--
-- TOC entry 3995 (class 1259 OID 17839)
-- Name: idx_medicion_fecha_hora; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_medicion_fecha_hora ON piscina_lstm3.medicion USING btree (fecha_hora);


--
-- TOC entry 3996 (class 1259 OID 17838)
-- Name: idx_medicion_jornada; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_medicion_jornada ON piscina_lstm3.medicion USING btree (id_jornada);


--
-- TOC entry 4018 (class 1259 OID 17974)
-- Name: idx_movimiento_dosificacion; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_movimiento_dosificacion ON piscina_lstm3.movimiento_inventario USING btree (id_dosificacion);


--
-- TOC entry 4019 (class 1259 OID 17973)
-- Name: idx_movimiento_origen; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_movimiento_origen ON piscina_lstm3.movimiento_inventario USING btree (sigla_origen);


--
-- TOC entry 4020 (class 1259 OID 17971)
-- Name: idx_movimiento_sigla_quimico; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_movimiento_sigla_quimico ON piscina_lstm3.movimiento_inventario USING btree (sigla_quimico);


--
-- TOC entry 4021 (class 1259 OID 17972)
-- Name: idx_movimiento_tipo; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_movimiento_tipo ON piscina_lstm3.movimiento_inventario USING btree (sigla_tipo_movimiento);


--
-- TOC entry 4022 (class 1259 OID 17975)
-- Name: idx_movimiento_usuario; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_movimiento_usuario ON piscina_lstm3.movimiento_inventario USING btree (id_usuario);


--
-- TOC entry 4002 (class 1259 OID 17868)
-- Name: idx_prediccion_jornada; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_prediccion_jornada ON piscina_lstm3.prediccion USING btree (id_jornada);


--
-- TOC entry 3999 (class 1259 OID 17854)
-- Name: idx_resumen_jornada; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_resumen_jornada ON piscina_lstm3.resumen_diario USING btree (id_jornada);


--
-- TOC entry 4010 (class 1259 OID 17918)
-- Name: idx_senal_dosificacion; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_senal_dosificacion ON piscina_lstm3.senal_dosificacion USING btree (id_dosificacion);


--
-- TOC entry 4011 (class 1259 OID 17919)
-- Name: idx_senal_sigla_tipo; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_senal_sigla_tipo ON piscina_lstm3.senal_dosificacion USING btree (sigla_tipo_senal);


--
-- TOC entry 3989 (class 1259 OID 17812)
-- Name: idx_usuario_sigla_rol; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE INDEX idx_usuario_sigla_rol ON piscina_lstm3.usuario USING btree (sigla_rol);


--
-- TOC entry 3990 (class 1259 OID 18357)
-- Name: usuario_correo_activo_key; Type: INDEX; Schema: piscina_lstm3; Owner: -
--

CREATE UNIQUE INDEX usuario_correo_activo_key ON piscina_lstm3.usuario USING btree (correo) WHERE (activo = true);


--
-- TOC entry 4101 (class 1259 OID 18856)
-- Name: idx_aforo_camara_fecha_hora; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_aforo_camara_fecha_hora ON public.aforo_camara USING btree (fecha_hora);


--
-- TOC entry 4102 (class 1259 OID 18855)
-- Name: idx_aforo_camara_jornada; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_aforo_camara_jornada ON public.aforo_camara USING btree (id_jornada);


--
-- TOC entry 4097 (class 1259 OID 18838)
-- Name: idx_aforo_manual_jornada; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_aforo_manual_jornada ON public.aforo_manual USING btree (id_jornada);


--
-- TOC entry 4098 (class 1259 OID 18839)
-- Name: idx_aforo_manual_usuario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_aforo_manual_usuario ON public.aforo_manual USING btree (id_usuario);


--
-- TOC entry 4077 (class 1259 OID 18735)
-- Name: idx_dosificacion_jornada; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dosificacion_jornada ON public.dosificacion USING btree (id_jornada);


--
-- TOC entry 4078 (class 1259 OID 18737)
-- Name: idx_dosificacion_sigla_estado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dosificacion_sigla_estado ON public.dosificacion USING btree (sigla_estado);


--
-- TOC entry 4079 (class 1259 OID 18736)
-- Name: idx_dosificacion_sigla_metodo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dosificacion_sigla_metodo ON public.dosificacion USING btree (sigla_metodo);


--
-- TOC entry 4103 (class 1259 OID 18874)
-- Name: idx_log_detalle; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_log_detalle ON public.log_auditoria USING gin (detalle);


--
-- TOC entry 4104 (class 1259 OID 18873)
-- Name: idx_log_fecha_hora; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_log_fecha_hora ON public.log_auditoria USING btree (fecha_hora);


--
-- TOC entry 4105 (class 1259 OID 18872)
-- Name: idx_log_usuario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_log_usuario ON public.log_auditoria USING btree (id_usuario);


--
-- TOC entry 4065 (class 1259 OID 18679)
-- Name: idx_medicion_fecha_hora; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_medicion_fecha_hora ON public.medicion USING btree (fecha_hora);


--
-- TOC entry 4066 (class 1259 OID 18678)
-- Name: idx_medicion_jornada; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_medicion_jornada ON public.medicion USING btree (id_jornada);


--
-- TOC entry 4088 (class 1259 OID 18814)
-- Name: idx_movimiento_dosificacion; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_movimiento_dosificacion ON public.movimiento_inventario USING btree (id_dosificacion);


--
-- TOC entry 4089 (class 1259 OID 18813)
-- Name: idx_movimiento_origen; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_movimiento_origen ON public.movimiento_inventario USING btree (sigla_origen);


--
-- TOC entry 4090 (class 1259 OID 18811)
-- Name: idx_movimiento_sigla_quimico; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_movimiento_sigla_quimico ON public.movimiento_inventario USING btree (sigla_quimico);


--
-- TOC entry 4091 (class 1259 OID 18812)
-- Name: idx_movimiento_tipo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_movimiento_tipo ON public.movimiento_inventario USING btree (sigla_tipo_movimiento);


--
-- TOC entry 4092 (class 1259 OID 18815)
-- Name: idx_movimiento_usuario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_movimiento_usuario ON public.movimiento_inventario USING btree (id_usuario);


--
-- TOC entry 4072 (class 1259 OID 18708)
-- Name: idx_prediccion_jornada; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prediccion_jornada ON public.prediccion USING btree (id_jornada);


--
-- TOC entry 4069 (class 1259 OID 18694)
-- Name: idx_resumen_jornada; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_resumen_jornada ON public.resumen_diario USING btree (id_jornada);


--
-- TOC entry 4080 (class 1259 OID 18758)
-- Name: idx_senal_dosificacion; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_senal_dosificacion ON public.senal_dosificacion USING btree (id_dosificacion);


--
-- TOC entry 4081 (class 1259 OID 18759)
-- Name: idx_senal_sigla_tipo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_senal_sigla_tipo ON public.senal_dosificacion USING btree (sigla_tipo_senal);


--
-- TOC entry 4058 (class 1259 OID 18652)
-- Name: idx_usuario_sigla_rol; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_usuario_sigla_rol ON public.usuario USING btree (sigla_rol);


--
-- TOC entry 4154 (class 2620 OID 18970)
-- Name: aforo_manual trg_audit_aforo_manual; Type: TRIGGER; Schema: piscina_lstm3; Owner: -
--

CREATE TRIGGER trg_audit_aforo_manual AFTER INSERT OR DELETE OR UPDATE ON piscina_lstm3.aforo_manual FOR EACH ROW EXECUTE FUNCTION piscina_lstm3.fn_auditar_cambios_tabla();


--
-- TOC entry 4153 (class 2620 OID 18972)
-- Name: movimiento_inventario trg_audit_movimiento_inventario; Type: TRIGGER; Schema: piscina_lstm3; Owner: -
--

CREATE TRIGGER trg_audit_movimiento_inventario AFTER INSERT OR DELETE OR UPDATE ON piscina_lstm3.movimiento_inventario FOR EACH ROW EXECUTE FUNCTION piscina_lstm3.fn_auditar_cambios_tabla();


--
-- TOC entry 4152 (class 2620 OID 18971)
-- Name: quimico trg_audit_quimico; Type: TRIGGER; Schema: piscina_lstm3; Owner: -
--

CREATE TRIGGER trg_audit_quimico AFTER INSERT OR DELETE OR UPDATE ON piscina_lstm3.quimico FOR EACH ROW EXECUTE FUNCTION piscina_lstm3.fn_auditar_cambios_tabla();


--
-- TOC entry 4151 (class 2620 OID 18973)
-- Name: usuario trg_audit_usuario; Type: TRIGGER; Schema: piscina_lstm3; Owner: -
--

CREATE TRIGGER trg_audit_usuario AFTER INSERT OR DELETE OR UPDATE ON piscina_lstm3.usuario FOR EACH ROW EXECUTE FUNCTION piscina_lstm3.fn_auditar_cambios_tabla();


--
-- TOC entry 4128 (class 2606 OID 18010)
-- Name: aforo_camara aforo_camara_id_jornada_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.aforo_camara
    ADD CONSTRAINT aforo_camara_id_jornada_fkey FOREIGN KEY (id_jornada) REFERENCES piscina_lstm3.jornada(id_jornada) ON DELETE CASCADE;


--
-- TOC entry 4148 (class 2606 OID 18925)
-- Name: aforo_manual aforo_manual_id_jornada_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.aforo_manual
    ADD CONSTRAINT aforo_manual_id_jornada_fkey FOREIGN KEY (id_jornada) REFERENCES piscina_lstm3.jornada(id_jornada) ON DELETE CASCADE;


--
-- TOC entry 4149 (class 2606 OID 18930)
-- Name: aforo_manual aforo_manual_id_usuario_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.aforo_manual
    ADD CONSTRAINT aforo_manual_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES piscina_lstm3.usuario(id_usuario);


--
-- TOC entry 4118 (class 2606 OID 17880)
-- Name: dosificacion dosificacion_id_jornada_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.dosificacion
    ADD CONSTRAINT dosificacion_id_jornada_fkey FOREIGN KEY (id_jornada) REFERENCES piscina_lstm3.jornada(id_jornada) ON DELETE CASCADE;


--
-- TOC entry 4150 (class 2606 OID 25425)
-- Name: dosificacion_parcial dosificacion_parcial_id_jornada_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.dosificacion_parcial
    ADD CONSTRAINT dosificacion_parcial_id_jornada_fkey FOREIGN KEY (id_jornada) REFERENCES piscina_lstm3.jornada(id_jornada);


--
-- TOC entry 4119 (class 2606 OID 17890)
-- Name: dosificacion dosificacion_sigla_estado_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.dosificacion
    ADD CONSTRAINT dosificacion_sigla_estado_fkey FOREIGN KEY (sigla_estado) REFERENCES piscina_lstm3.estado_dosificacion(sigla);


--
-- TOC entry 4120 (class 2606 OID 17885)
-- Name: dosificacion dosificacion_sigla_metodo_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.dosificacion
    ADD CONSTRAINT dosificacion_sigla_metodo_fkey FOREIGN KEY (sigla_metodo) REFERENCES piscina_lstm3.metodo_dosificacion(sigla);


--
-- TOC entry 4129 (class 2606 OID 18027)
-- Name: log_auditoria log_auditoria_id_usuario_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.log_auditoria
    ADD CONSTRAINT log_auditoria_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES piscina_lstm3.usuario(id_usuario);


--
-- TOC entry 4115 (class 2606 OID 17833)
-- Name: medicion medicion_id_jornada_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.medicion
    ADD CONSTRAINT medicion_id_jornada_fkey FOREIGN KEY (id_jornada) REFERENCES piscina_lstm3.jornada(id_jornada) ON DELETE CASCADE;


--
-- TOC entry 4123 (class 2606 OID 17961)
-- Name: movimiento_inventario movimiento_inventario_id_dosificacion_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_id_dosificacion_fkey FOREIGN KEY (id_dosificacion) REFERENCES piscina_lstm3.dosificacion(id_dosificacion);


--
-- TOC entry 4124 (class 2606 OID 17966)
-- Name: movimiento_inventario movimiento_inventario_id_usuario_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES piscina_lstm3.usuario(id_usuario);


--
-- TOC entry 4125 (class 2606 OID 17956)
-- Name: movimiento_inventario movimiento_inventario_sigla_origen_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_sigla_origen_fkey FOREIGN KEY (sigla_origen) REFERENCES piscina_lstm3.origen_movimiento(sigla);


--
-- TOC entry 4126 (class 2606 OID 17946)
-- Name: movimiento_inventario movimiento_inventario_sigla_quimico_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_sigla_quimico_fkey FOREIGN KEY (sigla_quimico) REFERENCES piscina_lstm3.quimico(sigla);


--
-- TOC entry 4127 (class 2606 OID 17951)
-- Name: movimiento_inventario movimiento_inventario_sigla_tipo_movimiento_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_sigla_tipo_movimiento_fkey FOREIGN KEY (sigla_tipo_movimiento) REFERENCES piscina_lstm3.tipo_movimiento_inventario(sigla);


--
-- TOC entry 4117 (class 2606 OID 17863)
-- Name: prediccion prediccion_id_jornada_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.prediccion
    ADD CONSTRAINT prediccion_id_jornada_fkey FOREIGN KEY (id_jornada) REFERENCES piscina_lstm3.jornada(id_jornada) ON DELETE CASCADE;


--
-- TOC entry 4116 (class 2606 OID 17849)
-- Name: resumen_diario resumen_diario_id_jornada_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.resumen_diario
    ADD CONSTRAINT resumen_diario_id_jornada_fkey FOREIGN KEY (id_jornada) REFERENCES piscina_lstm3.jornada(id_jornada) ON DELETE CASCADE;


--
-- TOC entry 4121 (class 2606 OID 17908)
-- Name: senal_dosificacion senal_dosificacion_id_dosificacion_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.senal_dosificacion
    ADD CONSTRAINT senal_dosificacion_id_dosificacion_fkey FOREIGN KEY (id_dosificacion) REFERENCES piscina_lstm3.dosificacion(id_dosificacion) ON DELETE CASCADE;


--
-- TOC entry 4122 (class 2606 OID 17913)
-- Name: senal_dosificacion senal_dosificacion_sigla_tipo_senal_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.senal_dosificacion
    ADD CONSTRAINT senal_dosificacion_sigla_tipo_senal_fkey FOREIGN KEY (sigla_tipo_senal) REFERENCES piscina_lstm3.tipo_senal(sigla);


--
-- TOC entry 4114 (class 2606 OID 17807)
-- Name: usuario usuario_sigla_rol_fkey; Type: FK CONSTRAINT; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE ONLY piscina_lstm3.usuario
    ADD CONSTRAINT usuario_sigla_rol_fkey FOREIGN KEY (sigla_rol) REFERENCES piscina_lstm3.rol_usuario(sigla);


--
-- TOC entry 4146 (class 2606 OID 18850)
-- Name: aforo_camara aforo_camara_id_jornada_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aforo_camara
    ADD CONSTRAINT aforo_camara_id_jornada_fkey FOREIGN KEY (id_jornada) REFERENCES public.jornada(id_jornada) ON DELETE CASCADE;


--
-- TOC entry 4144 (class 2606 OID 18828)
-- Name: aforo_manual aforo_manual_id_jornada_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aforo_manual
    ADD CONSTRAINT aforo_manual_id_jornada_fkey FOREIGN KEY (id_jornada) REFERENCES public.jornada(id_jornada) ON DELETE CASCADE;


--
-- TOC entry 4145 (class 2606 OID 18833)
-- Name: aforo_manual aforo_manual_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aforo_manual
    ADD CONSTRAINT aforo_manual_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario);


--
-- TOC entry 4134 (class 2606 OID 18720)
-- Name: dosificacion dosificacion_id_jornada_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dosificacion
    ADD CONSTRAINT dosificacion_id_jornada_fkey FOREIGN KEY (id_jornada) REFERENCES public.jornada(id_jornada) ON DELETE CASCADE;


--
-- TOC entry 4135 (class 2606 OID 18730)
-- Name: dosificacion dosificacion_sigla_estado_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dosificacion
    ADD CONSTRAINT dosificacion_sigla_estado_fkey FOREIGN KEY (sigla_estado) REFERENCES public.estado_dosificacion(sigla);


--
-- TOC entry 4136 (class 2606 OID 18725)
-- Name: dosificacion dosificacion_sigla_metodo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dosificacion
    ADD CONSTRAINT dosificacion_sigla_metodo_fkey FOREIGN KEY (sigla_metodo) REFERENCES public.metodo_dosificacion(sigla);


--
-- TOC entry 4147 (class 2606 OID 18867)
-- Name: log_auditoria log_auditoria_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_auditoria
    ADD CONSTRAINT log_auditoria_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario);


--
-- TOC entry 4131 (class 2606 OID 18673)
-- Name: medicion medicion_id_jornada_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medicion
    ADD CONSTRAINT medicion_id_jornada_fkey FOREIGN KEY (id_jornada) REFERENCES public.jornada(id_jornada) ON DELETE CASCADE;


--
-- TOC entry 4139 (class 2606 OID 18801)
-- Name: movimiento_inventario movimiento_inventario_id_dosificacion_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_id_dosificacion_fkey FOREIGN KEY (id_dosificacion) REFERENCES public.dosificacion(id_dosificacion);


--
-- TOC entry 4140 (class 2606 OID 18806)
-- Name: movimiento_inventario movimiento_inventario_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario);


--
-- TOC entry 4141 (class 2606 OID 18796)
-- Name: movimiento_inventario movimiento_inventario_sigla_origen_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_sigla_origen_fkey FOREIGN KEY (sigla_origen) REFERENCES public.origen_movimiento(sigla);


--
-- TOC entry 4142 (class 2606 OID 18786)
-- Name: movimiento_inventario movimiento_inventario_sigla_quimico_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_sigla_quimico_fkey FOREIGN KEY (sigla_quimico) REFERENCES public.quimico(sigla);


--
-- TOC entry 4143 (class 2606 OID 18791)
-- Name: movimiento_inventario movimiento_inventario_sigla_tipo_movimiento_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_sigla_tipo_movimiento_fkey FOREIGN KEY (sigla_tipo_movimiento) REFERENCES public.tipo_movimiento_inventario(sigla);


--
-- TOC entry 4133 (class 2606 OID 18703)
-- Name: prediccion prediccion_id_jornada_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prediccion
    ADD CONSTRAINT prediccion_id_jornada_fkey FOREIGN KEY (id_jornada) REFERENCES public.jornada(id_jornada) ON DELETE CASCADE;


--
-- TOC entry 4132 (class 2606 OID 18689)
-- Name: resumen_diario resumen_diario_id_jornada_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resumen_diario
    ADD CONSTRAINT resumen_diario_id_jornada_fkey FOREIGN KEY (id_jornada) REFERENCES public.jornada(id_jornada) ON DELETE CASCADE;


--
-- TOC entry 4137 (class 2606 OID 18748)
-- Name: senal_dosificacion senal_dosificacion_id_dosificacion_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.senal_dosificacion
    ADD CONSTRAINT senal_dosificacion_id_dosificacion_fkey FOREIGN KEY (id_dosificacion) REFERENCES public.dosificacion(id_dosificacion) ON DELETE CASCADE;


--
-- TOC entry 4138 (class 2606 OID 18753)
-- Name: senal_dosificacion senal_dosificacion_sigla_tipo_senal_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.senal_dosificacion
    ADD CONSTRAINT senal_dosificacion_sigla_tipo_senal_fkey FOREIGN KEY (sigla_tipo_senal) REFERENCES public.tipo_senal(sigla);


--
-- TOC entry 4130 (class 2606 OID 18647)
-- Name: usuario usuario_sigla_rol_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_sigla_rol_fkey FOREIGN KEY (sigla_rol) REFERENCES public.rol_usuario(sigla);


--
-- TOC entry 4319 (class 0 OID 18001)
-- Dependencies: 424
-- Name: aforo_camara; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.aforo_camara ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4339 (class 0 OID 18909)
-- Dependencies: 464
-- Name: aforo_manual; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.aforo_manual ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4315 (class 0 OID 17870)
-- Dependencies: 416
-- Name: dosificacion; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.dosificacion ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4306 (class 0 OID 17766)
-- Dependencies: 398
-- Name: estado_dosificacion; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.estado_dosificacion ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4311 (class 0 OID 17814)
-- Dependencies: 408
-- Name: jornada; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.jornada ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4320 (class 0 OID 18018)
-- Dependencies: 426
-- Name: log_auditoria; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.log_auditoria ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4312 (class 0 OID 17824)
-- Dependencies: 410
-- Name: medicion; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.medicion ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4305 (class 0 OID 17758)
-- Dependencies: 396
-- Name: metodo_dosificacion; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.metodo_dosificacion ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4318 (class 0 OID 17936)
-- Dependencies: 422
-- Name: movimiento_inventario; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.movimiento_inventario ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4309 (class 0 OID 17790)
-- Dependencies: 404
-- Name: origen_movimiento; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.origen_movimiento ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4314 (class 0 OID 17856)
-- Dependencies: 414
-- Name: prediccion; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.prediccion ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4317 (class 0 OID 17921)
-- Dependencies: 420
-- Name: quimico; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.quimico ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4313 (class 0 OID 17841)
-- Dependencies: 412
-- Name: resumen_diario; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.resumen_diario ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4304 (class 0 OID 17750)
-- Dependencies: 394
-- Name: rol_usuario; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.rol_usuario ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4316 (class 0 OID 17899)
-- Dependencies: 418
-- Name: senal_dosificacion; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.senal_dosificacion ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4308 (class 0 OID 17782)
-- Dependencies: 402
-- Name: tipo_movimiento_inventario; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.tipo_movimiento_inventario ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4307 (class 0 OID 17774)
-- Dependencies: 400
-- Name: tipo_senal; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.tipo_senal ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4310 (class 0 OID 17798)
-- Dependencies: 406
-- Name: usuario; Type: ROW SECURITY; Schema: piscina_lstm3; Owner: -
--

ALTER TABLE piscina_lstm3.usuario ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4337 (class 0 OID 18841)
-- Dependencies: 460
-- Name: aforo_camara; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.aforo_camara ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4336 (class 0 OID 18817)
-- Dependencies: 458
-- Name: aforo_manual; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.aforo_manual ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4332 (class 0 OID 18710)
-- Dependencies: 450
-- Name: dosificacion; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.dosificacion ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4323 (class 0 OID 18606)
-- Dependencies: 432
-- Name: estado_dosificacion; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.estado_dosificacion ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4328 (class 0 OID 18654)
-- Dependencies: 442
-- Name: jornada; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.jornada ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4338 (class 0 OID 18858)
-- Dependencies: 462
-- Name: log_auditoria; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.log_auditoria ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4329 (class 0 OID 18664)
-- Dependencies: 444
-- Name: medicion; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.medicion ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4322 (class 0 OID 18598)
-- Dependencies: 430
-- Name: metodo_dosificacion; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.metodo_dosificacion ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4335 (class 0 OID 18776)
-- Dependencies: 456
-- Name: movimiento_inventario; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.movimiento_inventario ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4326 (class 0 OID 18630)
-- Dependencies: 438
-- Name: origen_movimiento; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.origen_movimiento ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4331 (class 0 OID 18696)
-- Dependencies: 448
-- Name: prediccion; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.prediccion ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4334 (class 0 OID 18761)
-- Dependencies: 454
-- Name: quimico; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.quimico ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4330 (class 0 OID 18681)
-- Dependencies: 446
-- Name: resumen_diario; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.resumen_diario ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4321 (class 0 OID 18590)
-- Dependencies: 428
-- Name: rol_usuario; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.rol_usuario ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4333 (class 0 OID 18739)
-- Dependencies: 452
-- Name: senal_dosificacion; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.senal_dosificacion ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4325 (class 0 OID 18622)
-- Dependencies: 436
-- Name: tipo_movimiento_inventario; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.tipo_movimiento_inventario ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4324 (class 0 OID 18614)
-- Dependencies: 434
-- Name: tipo_senal; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.tipo_senal ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 4327 (class 0 OID 18638)
-- Dependencies: 440
-- Name: usuario; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.usuario ENABLE ROW LEVEL SECURITY;

-- Completed on 2026-11-27 17:44:02 UTC

--
-- PostgreSQL database dump complete
--

\unrestrict Lb0Q3KxC5Z5TGfPfDoNCBMhD7pS5dIXMjRFKTgaPgTBxajUaX0e5jO36K3Lo2qk

