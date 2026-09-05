--
-- PostgreSQL database dump
--

\restrict khkMyGhuweXLD5E7jEdLcFUYQEqk7naWBASaiW5615RCrotV7aOuRu5eboUTbK1

-- Dumped from database version 17.10
-- Dumped by pg_dump version 17.10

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
-- Name: calculate_ticket_price(); Type: FUNCTION; Schema: public; Owner: app
--

CREATE FUNCTION public.calculate_ticket_price() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    hall_type VARCHAR(15);
    base_price NUMERIC := 300;
    final_price NUMERIC := 300;
BEGIN
    -- Берём тип зала
    SELECT h.hall_type
    INTO hall_type
    FROM Session s
    JOIN Hall h ON s.hall_number = h.hall_number
    WHERE s.session_id = NEW.session_id;

    -- Определяем коэффициент
    IF hall_type = 'IMAX' THEN
        final_price := base_price * 1.5;
    ELSIF hall_type = 'VIP' THEN
        final_price := base_price * 2;
    ELSE
        final_price := base_price; -- Standart
    END IF;

    -- Записываем цену в поле
    NEW.ticket_price := final_price;

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.calculate_ticket_price() OWNER TO app;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: administrator; Type: TABLE; Schema: public; Owner: app
--

CREATE TABLE public.administrator (
    administrator_id integer NOT NULL,
    administrator_fullname character varying(30) NOT NULL,
    administrator_contacts character varying(20),
    administrator_email character varying(30),
    administrator_password character varying(250)
);


ALTER TABLE public.administrator OWNER TO app;

--
-- Name: administrator_administrator_id_seq; Type: SEQUENCE; Schema: public; Owner: app
--

CREATE SEQUENCE public.administrator_administrator_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.administrator_administrator_id_seq OWNER TO app;

--
-- Name: administrator_administrator_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: app
--

ALTER SEQUENCE public.administrator_administrator_id_seq OWNED BY public.administrator.administrator_id;


--
-- Name: bill; Type: TABLE; Schema: public; Owner: app
--

CREATE TABLE public.bill (
    bill_number bigint NOT NULL,
    order_id integer NOT NULL,
    bill_issue_date date NOT NULL,
    bill_status character varying(15) NOT NULL
);


ALTER TABLE public.bill OWNER TO app;

--
-- Name: cashier; Type: TABLE; Schema: public; Owner: app
--

CREATE TABLE public.cashier (
    cashier_fullname character varying(30) NOT NULL,
    cashier_contacts character varying(20),
    cashier_id integer NOT NULL
);


ALTER TABLE public.cashier OWNER TO app;

--
-- Name: cashier_cashier_id_seq; Type: SEQUENCE; Schema: public; Owner: app
--

CREATE SEQUENCE public.cashier_cashier_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cashier_cashier_id_seq OWNER TO app;

--
-- Name: cashier_cashier_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: app
--

ALTER SEQUENCE public.cashier_cashier_id_seq OWNED BY public.cashier.cashier_id;


--
-- Name: client; Type: TABLE; Schema: public; Owner: app
--

CREATE TABLE public.client (
    client_id integer NOT NULL,
    client_fullname character varying(30) NOT NULL,
    client_email character varying(30) NOT NULL,
    client_password character varying(250) DEFAULT 12345 NOT NULL
);


ALTER TABLE public.client OWNER TO app;

--
-- Name: client_client_id_seq; Type: SEQUENCE; Schema: public; Owner: app
--

CREATE SEQUENCE public.client_client_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.client_client_id_seq OWNER TO app;

--
-- Name: client_client_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: app
--

ALTER SEQUENCE public.client_client_id_seq OWNED BY public.client.client_id;


--
-- Name: film; Type: TABLE; Schema: public; Owner: app
--

CREATE TABLE public.film (
    film_id integer NOT NULL,
    company_name character varying(30),
    film_name character varying(30) NOT NULL,
    film_genre character varying(20),
    film_duration integer NOT NULL,
    film_restriction character varying(20) NOT NULL,
    film_rental_period date NOT NULL,
    film_poster character varying(255),
    film_description text
);


ALTER TABLE public.film OWNER TO app;

--
-- Name: film_film_id_seq; Type: SEQUENCE; Schema: public; Owner: app
--

CREATE SEQUENCE public.film_film_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.film_film_id_seq OWNER TO app;

--
-- Name: film_film_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: app
--

ALTER SEQUENCE public.film_film_id_seq OWNED BY public.film.film_id;


--
-- Name: filmdistributor; Type: TABLE; Schema: public; Owner: app
--

CREATE TABLE public.filmdistributor (
    company_name character varying(30) NOT NULL
);


ALTER TABLE public.filmdistributor OWNER TO app;

--
-- Name: hall; Type: TABLE; Schema: public; Owner: app
--

CREATE TABLE public.hall (
    hall_number integer NOT NULL,
    technican_id integer,
    hall_type character varying(15) NOT NULL,
    hall_capacity integer NOT NULL,
    hall_status character varying(10) NOT NULL
);


ALTER TABLE public.hall OWNER TO app;

--
-- Name: orders; Type: TABLE; Schema: public; Owner: app
--

CREATE TABLE public.orders (
    order_id integer NOT NULL,
    client_id integer NOT NULL,
    order_date date NOT NULL
);


ALTER TABLE public.orders OWNER TO app;

--
-- Name: orders_order_id_seq; Type: SEQUENCE; Schema: public; Owner: app
--

CREATE SEQUENCE public.orders_order_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.orders_order_id_seq OWNER TO app;

--
-- Name: orders_order_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: app
--

ALTER SEQUENCE public.orders_order_id_seq OWNED BY public.orders.order_id;


--
-- Name: place; Type: TABLE; Schema: public; Owner: app
--

CREATE TABLE public.place (
    place_id integer NOT NULL,
    hall_number integer NOT NULL,
    place_row integer NOT NULL,
    place_number integer NOT NULL
);


ALTER TABLE public.place OWNER TO app;

--
-- Name: place_place_id_seq; Type: SEQUENCE; Schema: public; Owner: app
--

CREATE SEQUENCE public.place_place_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.place_place_id_seq OWNER TO app;

--
-- Name: place_place_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: app
--

ALTER SEQUENCE public.place_place_id_seq OWNED BY public.place.place_id;


--
-- Name: session; Type: TABLE; Schema: public; Owner: app
--

CREATE TABLE public.session (
    session_id integer NOT NULL,
    hall_number integer,
    film_id integer NOT NULL,
    administrator_id integer,
    session_date timestamp without time zone NOT NULL
);


ALTER TABLE public.session OWNER TO app;

--
-- Name: session_session_id_seq; Type: SEQUENCE; Schema: public; Owner: app
--

CREATE SEQUENCE public.session_session_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.session_session_id_seq OWNER TO app;

--
-- Name: session_session_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: app
--

ALTER SEQUENCE public.session_session_id_seq OWNED BY public.session.session_id;


--
-- Name: technican; Type: TABLE; Schema: public; Owner: app
--

CREATE TABLE public.technican (
    technican_id integer NOT NULL,
    technican_fullname character varying(30) NOT NULL,
    technican_contacts character varying(20)
);


ALTER TABLE public.technican OWNER TO app;

--
-- Name: technican_technican_id_seq; Type: SEQUENCE; Schema: public; Owner: app
--

CREATE SEQUENCE public.technican_technican_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.technican_technican_id_seq OWNER TO app;

--
-- Name: technican_technican_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: app
--

ALTER SEQUENCE public.technican_technican_id_seq OWNED BY public.technican.technican_id;


--
-- Name: ticket; Type: TABLE; Schema: public; Owner: app
--

CREATE TABLE public.ticket (
    ticket_id integer NOT NULL,
    order_id integer,
    cashier_id integer,
    session_id integer NOT NULL,
    place_id integer,
    ticket_status character varying(10) NOT NULL,
    ticket_qrcode character(441) NOT NULL,
    ticket_price money NOT NULL
);


ALTER TABLE public.ticket OWNER TO app;

--
-- Name: ticket_ticket_id_seq; Type: SEQUENCE; Schema: public; Owner: app
--

CREATE SEQUENCE public.ticket_ticket_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.ticket_ticket_id_seq OWNER TO app;

--
-- Name: ticket_ticket_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: app
--

ALTER SEQUENCE public.ticket_ticket_id_seq OWNED BY public.ticket.ticket_id;


--
-- Name: administrator administrator_id; Type: DEFAULT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.administrator ALTER COLUMN administrator_id SET DEFAULT nextval('public.administrator_administrator_id_seq'::regclass);


--
-- Name: cashier cashier_id; Type: DEFAULT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.cashier ALTER COLUMN cashier_id SET DEFAULT nextval('public.cashier_cashier_id_seq'::regclass);


--
-- Name: client client_id; Type: DEFAULT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.client ALTER COLUMN client_id SET DEFAULT nextval('public.client_client_id_seq'::regclass);


--
-- Name: film film_id; Type: DEFAULT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.film ALTER COLUMN film_id SET DEFAULT nextval('public.film_film_id_seq'::regclass);


--
-- Name: orders order_id; Type: DEFAULT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.orders ALTER COLUMN order_id SET DEFAULT nextval('public.orders_order_id_seq'::regclass);


--
-- Name: place place_id; Type: DEFAULT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.place ALTER COLUMN place_id SET DEFAULT nextval('public.place_place_id_seq'::regclass);


--
-- Name: session session_id; Type: DEFAULT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.session ALTER COLUMN session_id SET DEFAULT nextval('public.session_session_id_seq'::regclass);


--
-- Name: technican technican_id; Type: DEFAULT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.technican ALTER COLUMN technican_id SET DEFAULT nextval('public.technican_technican_id_seq'::regclass);


--
-- Name: ticket ticket_id; Type: DEFAULT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.ticket ALTER COLUMN ticket_id SET DEFAULT nextval('public.ticket_ticket_id_seq'::regclass);


--
-- Data for Name: administrator; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.administrator (administrator_id, administrator_fullname, administrator_contacts, administrator_email, administrator_password) FROM stdin;
103	Зуев Нил Маратович	89002223366	\N	\N
104	Жуков Илья Иванович	89003334477	\N	\N
106	Лукин Марк Юрьевич	89005556699	\N	\N
105	Александр Ко Бз	89004445588	admin@cinema.com	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
\.


--
-- Data for Name: bill; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.bill (bill_number, order_id, bill_issue_date, bill_status) FROM stdin;
1	2	2024-10-03	Paid
2	3	2024-10-05	Paid
4	5	2024-10-12	Paid
5	6	2024-10-13	Cancelled
3	4	2024-10-08	Paiding
\.


--
-- Data for Name: cashier; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.cashier (cashier_fullname, cashier_contacts, cashier_id) FROM stdin;
Иванов Иван Иванович	89001112233	27
Петров Петр Петрович	89012223344	28
Сидоров Сидор Сидорович	89023334455	29
Смирнова Анна Сергеевна	89034445566	30
Кузнецов Алексей Юрьевич	89045556677	31
Попов Дмитрий Олегович	89056667788	32
Соколова Елена Игоревна	89067778899	33
Лебедев Максим Львович	89078889900	34
Козлова Ольга Владимировна	89089990011	35
Новиков Андрей Викторович	89090001122	36
Морозова Мария Павловна	89101234567	37
Волков Сергей Николаевич	89112345678	38
Алексеева Яна Ильинична	89123456789	39
Семенов Артем Валерьевич	89134567890	40
Егорова Нина Романовна	89145678901	41
Павлов Кирилл Андреевич	89156789012	42
Богданова Юлия Евгеньевна	89167890123	43
Воробьев Никита Антонович	89178901234	44
Федорова Зоя Тимуровна	89189012345	45
Михайлов Роман Глебович	89190123456	46
Беляева Ирина Денисовна	89201112244	47
Тарасов Влад Егорович	89212223355	48
Григорьева Дарья Вадимовна	89223334466	49
Комаров Павел Станиславович	89234445577	50
Орлова Ксения Леонидовна	89245556688	51
\.


--
-- Data for Name: client; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.client (client_id, client_fullname, client_email, client_password) FROM stdin;
28	Басов Олег Игоревич	fl4g8h@gmail.com	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
29	Вилин Илья Сергеевич	m9k2p1@yandex.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
30	Громов Антон Львович	asd1234@bk.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
31	Демин Егор Кузьмич	qwerty99@list.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
32	Елин Петр Иванович	zxcvbn@mail.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
33	Жуков Марк Юрьевич	lkj765@gmail.com	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
34	Зорин Глеб Олегович	poi432@yandex.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
35	Ивлева Яна Павловна	mnb876@bk.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
36	Котов Лев Антонович	uyt543@list.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
37	Лосев Ким Ефимович	rewq12@mail.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
38	Монин Ян Никитич	fds654@gmail.com	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
39	Носов Тит Яковлевич	vcx987@yandex.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
40	Орлов Тим Адамович	hgf321@bk.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
41	Попов Нил Осипович	jkl098@list.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
42	Рудин Макс Саввич	yuiop1@mail.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
43	Седов Дан Ильевич	trewq2@gmail.com	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
44	Титов Кир Владович	gfdsa3@yandex.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
45	Усов Юра Игоревич	bvcxz4@bk.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
46	Фокин Борис Ильич	nbvc55@list.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
47	Харитонов Ян Ильич	cxzl66@mail.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
48	Царев Иван Львович	kjhg77@gmail.com	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
49	Чернов Петр Фомич	poiu88@yandex.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
50	Шилов Егор Саввич	trew99@bk.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
51	Яковлев Лев Ильич	uytr00@list.ru	$2y$10$9ruOL7x2T2Utejl96Mp2MOh2xQB/I2R/R0SMp3G55LokeoWGjpuR2
27	Авдеев Иван Петрович	x7z9q2@mail.ru	$2y$13$rUVpVSE1GSDaaTmXVygAk.vC6ioCZvf1Yf6O8QmaZSwmWZEJ6dt.m
52	Ебланов Еблан	eblam@mail.ru	$2y$13$1/hIR2YZHxHuXIn83nptGuKTHiOwC135FUP6LmtqChnnTeJr14hiW
\.


--
-- Data for Name: film; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.film (film_id, company_name, film_name, film_genre, film_duration, film_restriction, film_rental_period, film_poster, film_description) FROM stdin;
4	Paramount Pictures	Mission: Impossible 7	Action	163	12+	2025-01-15	mission.jpeg	Захватывающий фильм «Mission: Impossible 7» (жанр: Action) приглашает вас в незабываемое кинематографическое путешествие. Потрясающий визуальный стиль, глубокий сюжет и великолепная актерская игра не оставят вас равнодушными. Рекомендуется к просмотру на большом экране нашего кинотеатра!
5	Sony Pictures	Spider-Man: No Way Home	Adventure	148	12+	2024-12-01	spider.jpg	Захватывающий фильм «Spider-Man: No Way Home» (жанр: Adventure) приглашает вас в незабываемое кинематографическое путешествие. Потрясающий визуальный стиль, глубокий сюжет и великолепная актерская игра не оставят вас равнодушными. Рекомендуется к просмотру на большом экране нашего кинотеатра!
2	Warner Bros.	Dune: Part Two	Sci-Fi	166	12+	2024-12-31	dune.jpg	Сможет ли герцог остановить грядущую войну? Тимоте Шаламе в эпическом сай-фай по роману Фрэнка Герберта
6	Mosfilm	Green Elefant	Documentary	161	18+	2025-05-20	green_el.jpeg	Два младших офицера, сидя в одной камере на гауптвахте, вынуждены решать острые социальные и психологические вопросы в небольшом пространстве.
3	Universal Pictures	Сиськи полины	Порно	180	18+	2024-11-30	polina.jpg	Крутые парни опустошают яйца пока полина лижет по каждому яйцу у двух парней опегеймер
\.


--
-- Data for Name: filmdistributor; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.filmdistributor (company_name) FROM stdin;
Warner Bros.
Universal Pictures
Paramount Pictures
Sony Pictures
Mosfilm
\.


--
-- Data for Name: hall; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.hall (hall_number, technican_id, hall_type, hall_capacity, hall_status) FROM stdin;
1	2	Standart	120	Open
2	3	IMAX	250	Busy
3	4	VIP	30	Cleaning
4	5	Standart	100	Open
5	6	VIP	25	Repair
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.orders (order_id, client_id, order_date) FROM stdin;
2	27	2024-10-01
3	28	2024-10-03
4	29	2024-10-05
5	30	2024-10-08
6	31	2024-10-12
7	27	2026-05-27
8	27	2026-05-27
9	27	2026-05-30
10	27	2026-05-31
11	27	2026-05-31
12	27	2026-05-31
13	27	2026-05-31
14	27	2026-05-31
15	27	2026-05-31
16	27	2026-05-31
17	27	2026-05-31
18	27	2026-05-31
19	27	2026-05-31
\.


--
-- Data for Name: place; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.place (place_id, hall_number, place_row, place_number) FROM stdin;
2	1	1	1
3	1	1	2
4	1	1	3
5	1	2	1
6	1	2	2
7	2	1	1
8	2	1	2
9	2	1	3
10	2	2	1
11	2	2	2
12	3	1	1
13	3	1	2
14	3	1	3
15	3	2	1
16	3	2	2
17	4	1	1
18	4	1	2
19	4	1	3
20	4	2	1
21	4	2	2
22	5	1	1
23	5	1	2
24	5	1	3
25	5	2	1
26	5	2	2
27	1	2	3
\.


--
-- Data for Name: session; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.session (session_id, hall_number, film_id, administrator_id, session_date) FROM stdin;
2	1	2	\N	2024-10-20 10:00:00
7	2	2	\N	2024-11-20 00:00:00
3	2	3	\N	2024-10-20 12:30:00
4	3	4	\N	2024-10-20 15:00:00
5	4	5	\N	2024-10-20 18:00:00
6	5	6	\N	2024-10-20 20:30:00
\.


--
-- Data for Name: technican; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.technican (technican_id, technican_fullname, technican_contacts) FROM stdin;
2	Зубов Антон Ильич	89501112233
3	Глебов Петр Львович	89502223344
4	Рогов Иван Кузьмич	89503334455
5	Титов Олег Игоревич	89504445566
6	Белов Нил Петрович	89505556677
7	Гусев Ян Павлович	89506667788
8	Ухов Тим Олегович	89507778899
9	Ежов Дан Маркович	89508889900
10	Яров Кир Адамович	89509990011
11	Асов Лев Саввич	89510001122
12	Быков Юра Фомич	89511112233
13	Витов Том Ильич	89512223344
14	Гадов Боб Янович	89513334455
15	Дронов Илья Саввич	89514445566
16	Ерохин Стас Львович	89515556677
17	Жаров Жан Ильич	89516667788
18	Зимин Зот Акимович	89517778899
19	Инин Илья Львович	89518889900
20	Кротов Марк Ильич	89519990011
21	Ломов Лав Глебович	89520001122
22	Мухин Макс Янович	89521112233
23	Норов Нил Саввич	89522223344
24	Олин Олег Петрович	89523334455
25	Панов Пол Игоревич	89524445566
26	Рыков Рем Львович	89525556677
\.


--
-- Data for Name: ticket; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.ticket (ticket_id, order_id, cashier_id, session_id, place_id, ticket_status, ticket_qrcode, ticket_price) FROM stdin;
7	2	27	2	2	paid	22222                                                                                                                                                                                                                                                                                                                                                                                                                                                    	$300.00
8	7	\N	2	3	booked	665cc80dd5b00fd2c95c                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
9	8	\N	5	3	booked	706ae7beb969b1cd09ae                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
10	8	\N	5	17	booked	086f8f1f4ccffea75366                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
11	9	\N	4	12	booked	2ec1aee61588d80dddac                                                                                                                                                                                                                                                                                                                                                                                                                                     	$600.00
12	10	\N	4	15	booked	10d2c13b96680152379c                                                                                                                                                                                                                                                                                                                                                                                                                                     	$600.00
13	11	\N	3	7	booked	979dbe4f435429801db8                                                                                                                                                                                                                                                                                                                                                                                                                                     	$450.00
14	11	\N	3	8	booked	ed45b63cf347f3f1e9a7                                                                                                                                                                                                                                                                                                                                                                                                                                     	$450.00
15	12	\N	3	11	booked	f71436103733505952fb                                                                                                                                                                                                                                                                                                                                                                                                                                     	$450.00
16	12	\N	3	10	booked	f10a6ec66b25a4ec1311                                                                                                                                                                                                                                                                                                                                                                                                                                     	$450.00
17	13	\N	3	9	booked	ba534c62703b5102277b                                                                                                                                                                                                                                                                                                                                                                                                                                     	$450.00
18	14	\N	2	9	booked	476244e6e99dbe26dc70                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
19	14	\N	2	27	booked	0edfa585891b38e8f2ca                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
20	15	\N	5	9	booked	acbf48d0f1c60555ebcc                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
21	15	\N	5	27	booked	891c867e77a03dfa4ccd                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
22	15	\N	5	21	booked	23896e6527d3a1f9bd34                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
23	16	\N	6	23	booked	be7fdc6ed4ad3a843048                                                                                                                                                                                                                                                                                                                                                                                                                                     	$600.00
24	17	\N	6	23	booked	959336b4fd0e374817d1                                                                                                                                                                                                                                                                                                                                                                                                                                     	$600.00
25	17	\N	6	24	booked	c618825ea087d3f429dc                                                                                                                                                                                                                                                                                                                                                                                                                                     	$600.00
26	18	\N	2	4	booked	6214b231ef9a79d7c594                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
27	19	\N	5	4	booked	72e2b11d7706ee25bd72                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
28	19	\N	5	19	booked	2b69877aa455f1f8b26d                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
29	19	\N	5	18	booked	87ba9179391fce76d4af                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
\.


--
-- Name: administrator_administrator_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.administrator_administrator_id_seq', 106, true);


--
-- Name: cashier_cashier_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.cashier_cashier_id_seq', 51, true);


--
-- Name: client_client_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.client_client_id_seq', 52, true);


--
-- Name: film_film_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.film_film_id_seq', 6, true);


--
-- Name: orders_order_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.orders_order_id_seq', 19, true);


--
-- Name: place_place_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.place_place_id_seq', 27, true);


--
-- Name: session_session_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.session_session_id_seq', 7, true);


--
-- Name: technican_technican_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.technican_technican_id_seq', 26, true);


--
-- Name: ticket_ticket_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.ticket_ticket_id_seq', 29, true);


--
-- Name: administrator administrator_administrator_email_key; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.administrator
    ADD CONSTRAINT administrator_administrator_email_key UNIQUE (administrator_email);


--
-- Name: administrator pk_administrator; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.administrator
    ADD CONSTRAINT pk_administrator PRIMARY KEY (administrator_id);


--
-- Name: bill pk_bill; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.bill
    ADD CONSTRAINT pk_bill PRIMARY KEY (bill_number);


--
-- Name: cashier pk_cashier; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.cashier
    ADD CONSTRAINT pk_cashier PRIMARY KEY (cashier_id);


--
-- Name: client pk_client; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT pk_client PRIMARY KEY (client_id);


--
-- Name: film pk_film; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.film
    ADD CONSTRAINT pk_film PRIMARY KEY (film_id);


--
-- Name: filmdistributor pk_filmdistributor; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.filmdistributor
    ADD CONSTRAINT pk_filmdistributor PRIMARY KEY (company_name);


--
-- Name: hall pk_hall; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.hall
    ADD CONSTRAINT pk_hall PRIMARY KEY (hall_number);


--
-- Name: orders pk_orders; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT pk_orders PRIMARY KEY (order_id);


--
-- Name: place pk_place; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.place
    ADD CONSTRAINT pk_place PRIMARY KEY (place_id);


--
-- Name: session pk_session; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.session
    ADD CONSTRAINT pk_session PRIMARY KEY (session_id);


--
-- Name: technican pk_technican; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.technican
    ADD CONSTRAINT pk_technican PRIMARY KEY (technican_id);


--
-- Name: ticket pk_ticket; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.ticket
    ADD CONSTRAINT pk_ticket PRIMARY KEY (ticket_id);


--
-- Name: administrator_pk; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX administrator_pk ON public.administrator USING btree (administrator_id);


--
-- Name: appoints_fk; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX appoints_fk ON public.session USING btree (administrator_id);


--
-- Name: bill_pk; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX bill_pk ON public.bill USING btree (bill_number);


--
-- Name: booked_fk; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX booked_fk ON public.ticket USING btree (place_id);


--
-- Name: cashier_pk; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX cashier_pk ON public.cashier USING btree (cashier_id);


--
-- Name: client_pk; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX client_pk ON public.client USING btree (client_id);


--
-- Name: conducted_fk; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX conducted_fk ON public.session USING btree (hall_number);


--
-- Name: contain_fk; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX contain_fk ON public.place USING btree (hall_number);


--
-- Name: contains_fk; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX contains_fk ON public.ticket USING btree (order_id);


--
-- Name: delivers_fk; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX delivers_fk ON public.film USING btree (company_name);


--
-- Name: do_fk; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX do_fk ON public.orders USING btree (client_id);


--
-- Name: exhibited_fk; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX exhibited_fk ON public.bill USING btree (order_id);


--
-- Name: film_pk; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX film_pk ON public.film USING btree (film_id);


--
-- Name: filmdistributor_pk; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX filmdistributor_pk ON public.filmdistributor USING btree (company_name);


--
-- Name: hall_pk; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX hall_pk ON public.hall USING btree (hall_number);


--
-- Name: idx_seances_film_date; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX idx_seances_film_date ON public.session USING btree (session_date, film_id);


--
-- Name: idx_ticket_session_status; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX idx_ticket_session_status ON public.ticket USING btree (session_id, ticket_status);


--
-- Name: issued_fk; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX issued_fk ON public.ticket USING btree (session_id);


--
-- Name: orders_pk; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX orders_pk ON public.orders USING btree (order_id);


--
-- Name: place_pk; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX place_pk ON public.place USING btree (place_id);


--
-- Name: procces_fk; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX procces_fk ON public.ticket USING btree (cashier_id);


--
-- Name: serv_fk; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX serv_fk ON public.hall USING btree (technican_id);


--
-- Name: session_pk; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX session_pk ON public.session USING btree (session_id);


--
-- Name: showed_fk; Type: INDEX; Schema: public; Owner: app
--

CREATE INDEX showed_fk ON public.session USING btree (film_id);


--
-- Name: technican_pk; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX technican_pk ON public.technican USING btree (technican_id);


--
-- Name: ticket_pk; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX ticket_pk ON public.ticket USING btree (ticket_id);


--
-- Name: ticket trg_set_ticket_price; Type: TRIGGER; Schema: public; Owner: app
--

CREATE TRIGGER trg_set_ticket_price BEFORE INSERT ON public.ticket FOR EACH ROW EXECUTE FUNCTION public.calculate_ticket_price();


--
-- Name: bill fk_bill_exhibited_orders; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.bill
    ADD CONSTRAINT fk_bill_exhibited_orders FOREIGN KEY (order_id) REFERENCES public.orders(order_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: film fk_film_delivers_filmdist; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.film
    ADD CONSTRAINT fk_film_delivers_filmdist FOREIGN KEY (company_name) REFERENCES public.filmdistributor(company_name) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: hall fk_hall_serv_technica; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.hall
    ADD CONSTRAINT fk_hall_serv_technica FOREIGN KEY (technican_id) REFERENCES public.technican(technican_id) ON UPDATE RESTRICT ON DELETE SET NULL;


--
-- Name: orders fk_orders_do_client; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT fk_orders_do_client FOREIGN KEY (client_id) REFERENCES public.client(client_id) ON UPDATE RESTRICT ON DELETE CASCADE;


--
-- Name: place fk_place_contain_hall; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.place
    ADD CONSTRAINT fk_place_contain_hall FOREIGN KEY (hall_number) REFERENCES public.hall(hall_number) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: session fk_session_appoints_administ; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.session
    ADD CONSTRAINT fk_session_appoints_administ FOREIGN KEY (administrator_id) REFERENCES public.administrator(administrator_id) ON UPDATE RESTRICT ON DELETE SET NULL;


--
-- Name: session fk_session_conducted_hall; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.session
    ADD CONSTRAINT fk_session_conducted_hall FOREIGN KEY (hall_number) REFERENCES public.hall(hall_number) ON UPDATE RESTRICT ON DELETE SET NULL;


--
-- Name: session fk_session_showed_film; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.session
    ADD CONSTRAINT fk_session_showed_film FOREIGN KEY (film_id) REFERENCES public.film(film_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: ticket fk_ticket_booked_place; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.ticket
    ADD CONSTRAINT fk_ticket_booked_place FOREIGN KEY (place_id) REFERENCES public.place(place_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: ticket fk_ticket_contains_orders; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.ticket
    ADD CONSTRAINT fk_ticket_contains_orders FOREIGN KEY (order_id) REFERENCES public.orders(order_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: ticket fk_ticket_issued_session; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.ticket
    ADD CONSTRAINT fk_ticket_issued_session FOREIGN KEY (session_id) REFERENCES public.session(session_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: ticket fk_ticket_procces_cashier; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.ticket
    ADD CONSTRAINT fk_ticket_procces_cashier FOREIGN KEY (cashier_id) REFERENCES public.cashier(cashier_id) ON UPDATE RESTRICT ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict khkMyGhuweXLD5E7jEdLcFUYQEqk7naWBASaiW5615RCrotV7aOuRu5eboUTbK1

