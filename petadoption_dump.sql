--
-- PostgreSQL database dump
--

\restrict IpNgsgiLwBopKJECXbKFM6IT2aoCLU49vbp27btkqfafnVui3SYsCeG0V1kLh8C

-- Dumped from database version 18.3 (Homebrew)
-- Dumped by pg_dump version 18.3 (Homebrew)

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: adoptions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.adoptions (
    adoption_id integer NOT NULL,
    username character varying(50),
    pet_id integer,
    adoption_date date DEFAULT CURRENT_DATE
);


ALTER TABLE public.adoptions OWNER TO postgres;

--
-- Name: adoptions_adoption_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.adoptions_adoption_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.adoptions_adoption_id_seq OWNER TO postgres;

--
-- Name: adoptions_adoption_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.adoptions_adoption_id_seq OWNED BY public.adoptions.adoption_id;


--
-- Name: pet_types; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pet_types (
    type_id integer NOT NULL,
    name character varying(50) NOT NULL
);


ALTER TABLE public.pet_types OWNER TO postgres;

--
-- Name: pet_types_type_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.pet_types_type_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pet_types_type_id_seq OWNER TO postgres;

--
-- Name: pet_types_type_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.pet_types_type_id_seq OWNED BY public.pet_types.type_id;


--
-- Name: pets; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pets (
    pet_id integer NOT NULL,
    name character varying(20) NOT NULL,
    age integer,
    gender character varying(8) NOT NULL,
    breed character varying(50),
    type_id integer,
    adoption_status character varying(20) DEFAULT 'Available'::character varying
);


ALTER TABLE public.pets OWNER TO postgres;

--
-- Name: pets_pet_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.pets_pet_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pets_pet_id_seq OWNER TO postgres;

--
-- Name: pets_pet_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.pets_pet_id_seq OWNED BY public.pets.pet_id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    user_id integer NOT NULL,
    username character varying(25) NOT NULL,
    password text NOT NULL,
    email character varying(50) NOT NULL,
    phone character varying(12) NOT NULL
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_user_id_seq OWNER TO postgres;

--
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- Name: adoptions adoption_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.adoptions ALTER COLUMN adoption_id SET DEFAULT nextval('public.adoptions_adoption_id_seq'::regclass);


--
-- Name: pet_types type_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pet_types ALTER COLUMN type_id SET DEFAULT nextval('public.pet_types_type_id_seq'::regclass);


--
-- Name: pets pet_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pets ALTER COLUMN pet_id SET DEFAULT nextval('public.pets_pet_id_seq'::regclass);


--
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- Data for Name: adoptions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.adoptions (adoption_id, username, pet_id, adoption_date) FROM stdin;
1	gdawg	2	2026-04-10
2	Frank	3	2026-04-10
3	Gracie	1	2026-04-10
4	Ally	4	2026-04-10
\.


--
-- Data for Name: pet_types; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.pet_types (type_id, name) FROM stdin;
1	Cat
2	Dog
\.


--
-- Data for Name: pets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.pets (pet_id, name, age, gender, breed, type_id, adoption_status) FROM stdin;
5	Oliver	4	Male	Maine Coon	1	Available
6	Bella	3	Female	Persian	1	Available
7	Shadow	5	Male	Black Shorthair	1	Available
8	Misty	2	Female	Russian Blue	1	Available
9	Rex	3	Male	German Shepherd	2	Available
10	Daisy	2	Female	Golden Retriever	2	Available
11	Cooper	5	Male	Beagle	2	Available
12	Lola	1	Female	French Bulldog	2	Available
13	Bear	4	Male	Labrador	2	Available
14	Ruby	3	Female	Australian Shepherd	2	Available
2	Tigger	9	Male	Short-hair	1	Adopted
3	Whiskers	2	Male	Tabby	1	Adopted
1	Roxy	17	Female	Lab	2	Adopted
4	Luna	1	Female	Siamese	1	Adopted
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (user_id, username, password, email, phone) FROM stdin;
6	gdawg	test1234	gdawg@gmail.com	903-244-4356
7	catlover99	meow123	jane@example.com	555-0101
8	dog_dad_pete	woof456	pete@mail.com	555-0202
9	adopt_dont_shop	rescue789	sarah@web.org	555-0303
10	admin_test	admin123	admin@petcenter.com	555-0000
11	furryfriend	petsrock	alex@provider.net	555-0404
12	Gracie	test1234	gracie@gmail.com	903-111-1234
13	Test	test1234	test@gmail.com	903-200-1234
14	Demo	test1234	demo@gmail.com	903-200-1002
15	Adopter	test1234	adopter@gmail.com	903-102-1029
16	Mac	test1234	mac@gmail.com	903-200-0101
17	Frank	gracie	frank@gmail.com	903-200-0892
18	Ally	test1234	ally@gmail.com	903-201-3830
\.


--
-- Name: adoptions_adoption_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.adoptions_adoption_id_seq', 4, true);


--
-- Name: pet_types_type_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.pet_types_type_id_seq', 2, true);


--
-- Name: pets_pet_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.pets_pet_id_seq', 14, true);


--
-- Name: users_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_user_id_seq', 18, true);


--
-- Name: adoptions adoptions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.adoptions
    ADD CONSTRAINT adoptions_pkey PRIMARY KEY (adoption_id);


--
-- Name: pet_types pet_types_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pet_types
    ADD CONSTRAINT pet_types_name_key UNIQUE (name);


--
-- Name: pet_types pet_types_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pet_types
    ADD CONSTRAINT pet_types_pkey PRIMARY KEY (type_id);


--
-- Name: pets pets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pets
    ADD CONSTRAINT pets_pkey PRIMARY KEY (pet_id);


--
-- Name: users unique_email; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT unique_email UNIQUE (email);


--
-- Name: users unique_phone; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT unique_phone UNIQUE (phone);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_phone_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_phone_key UNIQUE (phone);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: adoptions adoptions_pet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.adoptions
    ADD CONSTRAINT adoptions_pet_id_fkey FOREIGN KEY (pet_id) REFERENCES public.pets(pet_id);


--
-- Name: adoptions adoptions_username_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.adoptions
    ADD CONSTRAINT adoptions_username_fkey FOREIGN KEY (username) REFERENCES public.users(username);


--
-- Name: pets pets_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pets
    ADD CONSTRAINT pets_type_id_fkey FOREIGN KEY (type_id) REFERENCES public.pet_types(type_id);


--
-- PostgreSQL database dump complete
--

\unrestrict IpNgsgiLwBopKJECXbKFM6IT2aoCLU49vbp27btkqfafnVui3SYsCeG0V1kLh8C

