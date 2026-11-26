--
-- PostgreSQL database dump
--

\restrict BdImwTbqPYRj6liYHDfqqSIWoPTBUzRyysfFTdFzTQSdwSkTgxt1dhebbWHZYyp

-- Dumped from database version 16.16
-- Dumped by pg_dump version 16.16

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: climbers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.climbers (
    id integer NOT NULL,
    full_name character varying(128) NOT NULL,
    birth_year integer,
    rank character varying(64) NOT NULL
);


--
-- Name: climbers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.climbers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: climbers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.climbers_id_seq OWNED BY public.climbers.id;


--
-- Name: climbing_groups; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.climbing_groups (
    id integer NOT NULL,
    name character varying(128) NOT NULL,
    peak_id integer NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    leader_id integer
);


--
-- Name: climbing_groups_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.climbing_groups_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: climbing_groups_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.climbing_groups_id_seq OWNED BY public.climbing_groups.id;


--
-- Name: group_members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.group_members (
    group_id integer NOT NULL,
    climber_id integer NOT NULL
);


--
-- Name: peaks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.peaks (
    id integer NOT NULL,
    name character varying(128) NOT NULL,
    height integer NOT NULL,
    country character varying(128) NOT NULL,
    region character varying(80)
);


--
-- Name: peaks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.peaks_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: peaks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.peaks_id_seq OWNED BY public.peaks.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    login character varying(64) NOT NULL,
    password_hash character varying(256) NOT NULL,
    full_name character varying(128) NOT NULL,
    role character varying(16) NOT NULL,
    is_approved boolean NOT NULL,
    failed_attempts integer NOT NULL,
    locked_until timestamp without time zone,
    created_at timestamp without time zone NOT NULL
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: climbers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.climbers ALTER COLUMN id SET DEFAULT nextval('public.climbers_id_seq'::regclass);


--
-- Name: climbing_groups id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.climbing_groups ALTER COLUMN id SET DEFAULT nextval('public.climbing_groups_id_seq'::regclass);


--
-- Name: peaks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.peaks ALTER COLUMN id SET DEFAULT nextval('public.peaks_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: climbers climbers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.climbers
    ADD CONSTRAINT climbers_pkey PRIMARY KEY (id);


--
-- Name: climbing_groups climbing_groups_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.climbing_groups
    ADD CONSTRAINT climbing_groups_pkey PRIMARY KEY (id);


--
-- Name: group_members group_members_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.group_members
    ADD CONSTRAINT group_members_pkey PRIMARY KEY (group_id, climber_id);


--
-- Name: peaks peaks_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.peaks
    ADD CONSTRAINT peaks_name_key UNIQUE (name);


--
-- Name: peaks peaks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.peaks
    ADD CONSTRAINT peaks_pkey PRIMARY KEY (id);


--
-- Name: users users_login_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_login_key UNIQUE (login);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: ix_peaks_region; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_peaks_region ON public.peaks USING btree (region);


--
-- Name: climbing_groups climbing_groups_leader_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.climbing_groups
    ADD CONSTRAINT climbing_groups_leader_id_fkey FOREIGN KEY (leader_id) REFERENCES public.users(id);


--
-- Name: climbing_groups climbing_groups_peak_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.climbing_groups
    ADD CONSTRAINT climbing_groups_peak_id_fkey FOREIGN KEY (peak_id) REFERENCES public.peaks(id);


--
-- Name: group_members group_members_climber_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.group_members
    ADD CONSTRAINT group_members_climber_id_fkey FOREIGN KEY (climber_id) REFERENCES public.climbers(id);


--
-- Name: group_members group_members_group_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.group_members
    ADD CONSTRAINT group_members_group_id_fkey FOREIGN KEY (group_id) REFERENCES public.climbing_groups(id);


--
-- PostgreSQL database dump complete
--

\unrestrict BdImwTbqPYRj6liYHDfqqSIWoPTBUzRyysfFTdFzTQSdwSkTgxt1dhebbWHZYyp
