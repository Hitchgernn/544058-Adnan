--
-- PostgreSQL database dump
--


-- Dumped from database version 19.0
-- Dumped by pg_dump version 19.0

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

--
-- Name: dev_delete(character varying); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.dev_delete(_id_dev character varying) RETURNS integer
    LANGUAGE plpgsql
    AS $$
begin
    delete from developer where id_dev = _id_dev;

    if found then
        return 1;
    else
        return 0;
    end if;
end;
$$;


--
-- Name: dev_insert(character varying, character varying, character varying, integer, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.dev_insert(_nama_dev character varying, _id_proyek character varying, _status_kontrak character varying, _fitur_selesai integer, _jumlah_bug integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
begin
    insert into developer (nama_dev, id_proyek, status_kontrak, fitur_selesai, jumlah_bug)
    values (_nama_dev, _id_proyek, _status_kontrak, _fitur_selesai, _jumlah_bug);

    if found then
        return 1;
    else
        return 0;
    end if;
end;
$$;


--
-- Name: dev_select(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.dev_select() RETURNS TABLE(_id_dev character varying, _nama_dev character varying, _id_proyek character varying, _nama_proyek character varying, _budget numeric, _status_kontrak character varying, _fitur_selesai integer, _jumlah_bug integer)
    LANGUAGE plpgsql
    AS $$
begin
    return query
    select d.id_dev, d.nama_dev, d.id_proyek, p.nama_proyek, p.budget,
           d.status_kontrak, d.fitur_selesai, d.jumlah_bug
    from developer d
    inner join proyek p on d.id_proyek = p.id_proyek
    order by d.id_dev;
end;
$$;


--
-- Name: dev_update(character varying, character varying, character varying, character varying, integer, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.dev_update(_id_dev character varying, _nama_dev character varying, _id_proyek character varying, _status_kontrak character varying, _fitur_selesai integer, _jumlah_bug integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
begin
    update developer set
        nama_dev       = _nama_dev,
        id_proyek      = _id_proyek,
        status_kontrak = _status_kontrak,
        fitur_selesai  = _fitur_selesai,
        jumlah_bug     = _jumlah_bug
    where id_dev = _id_dev;

    if found then
        return 1;
    else
        return 0;
    end if;
end;
$$;


--
-- Name: proyek_select(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.proyek_select() RETURNS TABLE(_id_proyek character varying, _nama_proyek character varying, _budget numeric)
    LANGUAGE plpgsql
    AS $$
begin
    return query
    select id_proyek, nama_proyek, budget
    from proyek
    order by id_proyek;
end;
$$;


--
-- Name: dev_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dev_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: developer; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.developer (
    id_dev character varying(10) DEFAULT ('DEV'::text || lpad((nextval('public.dev_seq'::regclass))::text, 3, '0'::text)) NOT NULL,
    nama_dev character varying(50) NOT NULL,
    id_proyek character varying(10) NOT NULL,
    status_kontrak character varying(20) NOT NULL,
    fitur_selesai integer NOT NULL,
    jumlah_bug integer NOT NULL,
    CONSTRAINT developer_fitur_selesai_check CHECK ((fitur_selesai >= 0)),
    CONSTRAINT developer_jumlah_bug_check CHECK ((jumlah_bug >= 0)),
    CONSTRAINT developer_status_kontrak_check CHECK (((status_kontrak)::text = ANY ((ARRAY['full time'::character varying, 'freelance'::character varying])::text[])))
);


--
-- Name: proyek_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.proyek_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: proyek; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.proyek (
    id_proyek character varying(10) DEFAULT ('PRJ'::text || lpad((nextval('public.proyek_seq'::regclass))::text, 3, '0'::text)) NOT NULL,
    nama_proyek character varying(50) NOT NULL,
    client character varying(50) NOT NULL,
    budget numeric(15,2) NOT NULL,
    CONSTRAINT proyek_budget_check CHECK ((budget >= (0)::numeric))
);


--
-- Data for Name: developer; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.developer VALUES ('DEV001', 'Andi', 'PRJ001', 'full time', 5, 2);
INSERT INTO public.developer VALUES ('DEV002', 'Budi', 'PRJ001', 'full time', 4, 1);
INSERT INTO public.developer VALUES ('DEV003', 'Citra', 'PRJ002', 'full time', 6, 3);
INSERT INTO public.developer VALUES ('DEV004', 'Dewi', 'PRJ002', 'freelance', 3, 0);
INSERT INTO public.developer VALUES ('DEV005', 'Eka', 'PRJ003', 'full time', 8, 4);
INSERT INTO public.developer VALUES ('DEV006', 'Fajar', 'PRJ003', 'full time', 7, 2);
INSERT INTO public.developer VALUES ('DEV008', 'Hadi', 'PRJ004', 'freelance', 4, 1);
INSERT INTO public.developer VALUES ('DEV009', 'Intan', 'PRJ005', 'full time', 12, 6);
INSERT INTO public.developer VALUES ('DEV010', 'Joko', 'PRJ005', 'full time', 11, 3);


--
-- Data for Name: proyek; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.proyek VALUES ('PRJ001', 'Web Company Profile', 'CV Sejahtera', 8000000.00);
INSERT INTO public.proyek VALUES ('PRJ002', 'Sistem Parkir QR', 'Dinas Perhubungan', 15000000.00);
INSERT INTO public.proyek VALUES ('PRJ003', 'IoT Agriculture App', 'Tani Maju Indonesia', 25000000.00);
INSERT INTO public.proyek VALUES ('PRJ004', 'E-Commerce Startup', 'PT Maju Mundur', 100000000.00);
INSERT INTO public.proyek VALUES ('PRJ005', 'AI Fraud Detection', 'Unicorn Fintech', 150000000.00);


--
-- Name: dev_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dev_seq', 12, true);


--
-- Name: proyek_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.proyek_seq', 5, true);


--
-- Name: developer developer_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.developer
    ADD CONSTRAINT developer_pkey PRIMARY KEY (id_dev);


--
-- Name: proyek proyek_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proyek
    ADD CONSTRAINT proyek_pkey PRIMARY KEY (id_proyek);


--
-- Name: developer developer_id_proyek_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.developer
    ADD CONSTRAINT developer_id_proyek_fkey FOREIGN KEY (id_proyek) REFERENCES public.proyek(id_proyek);


--
-- PostgreSQL database dump complete
--


