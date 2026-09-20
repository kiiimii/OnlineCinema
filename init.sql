--
-- PostgreSQL database dump
--

\restrict hsxI3fyiuOMI03I4vco7UrfKfjgoOgPErUdgpfs3uDU9H5czIDcXMa9U9T6VmbX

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
-- Name: buy_cinema_ticket(integer, integer, integer[], text[]); Type: PROCEDURE; Schema: public; Owner: app
--

CREATE PROCEDURE public.buy_cinema_ticket(IN p_client_id integer, IN p_session_id integer, IN p_place_ids integer[], IN p_qrcodes text[])
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_order_id integer;
    v_place_id integer;
    v_index integer;
BEGIN
    IF cardinality(p_place_ids) IS NULL OR cardinality(p_place_ids) = 0 THEN
        RAISE EXCEPTION 'Не выбраны места для бронирования';
    END IF;

    IF cardinality(p_place_ids) <> cardinality(p_qrcodes) THEN
        RAISE EXCEPTION 'Количество QR-кодов не совпадает с количеством мест';
    END IF;

    FOR v_index IN 1..cardinality(p_place_ids) LOOP
        v_place_id := p_place_ids[v_index];

        -- Блокировка делает проверку и создание билета безопасными при
        -- одновременной покупке одного и того же места.
        PERFORM pg_advisory_xact_lock(p_session_id, v_place_id);

        IF EXISTS (
            SELECT 1
            FROM public.ticket
            WHERE session_id = p_session_id
              AND place_id = v_place_id
        ) THEN
            RAISE EXCEPTION 'Место % на сеанс % занято', v_place_id, p_session_id;
        END IF;
    END LOOP;

    INSERT INTO public.orders (client_id, order_date)
    VALUES (p_client_id, CURRENT_DATE)
    RETURNING order_id INTO v_order_id;

    FOR v_index IN 1..cardinality(p_place_ids) LOOP
        INSERT INTO public.ticket (
            order_id, session_id, place_id, ticket_status, ticket_qrcode, ticket_price
        )
        VALUES (
            v_order_id, p_session_id, p_place_ids[v_index], 'booked', p_qrcodes[v_index], 0::money
        );
    END LOOP;
END;
$$;


ALTER PROCEDURE public.buy_cinema_ticket(IN p_client_id integer, IN p_session_id integer, IN p_place_ids integer[], IN p_qrcodes text[]) OWNER TO app;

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
-- Name: maintenance_task; Type: TABLE; Schema: public; Owner: app
--

CREATE TABLE public.maintenance_task (
    task_id integer NOT NULL,
    title character varying(120) NOT NULL,
    description text,
    task_type character varying(30) DEFAULT 'inspection'::character varying NOT NULL,
    priority character varying(15) DEFAULT 'normal'::character varying NOT NULL,
    task_status character varying(20) DEFAULT 'new'::character varying NOT NULL,
    hall_number integer,
    technican_id integer,
    created_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    due_at timestamp(0) without time zone,
    started_at timestamp(0) without time zone,
    completed_at timestamp(0) without time zone,
    completion_note text
);


ALTER TABLE public.maintenance_task OWNER TO app;

--
-- Name: maintenance_task_task_id_seq; Type: SEQUENCE; Schema: public; Owner: app
--

ALTER TABLE public.maintenance_task ALTER COLUMN task_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.maintenance_task_task_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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
    technican_contacts character varying(20),
    technican_email character varying(30) NOT NULL,
    technican_password character varying(250) NOT NULL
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
105	Александр Ко Бз	89004445588	admin@cinema.com	$2y$12$G69cDuF4.cpIRqF/p5VwVOEVJHqBTs8af0OQVTan28kqhGCcynyC2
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
2	Атмосфера Кино	Мастер и Маргарита	Драма	157	18+	2026-12-31	master.jpg	История писателя, оказавшегося в водовороте любви, творчества и мистических событий Москвы 1930-х годов.
4	Централ Партнершип	Чебурашка	Семейный	113	6+	2026-12-31	ch.jpg	Добрая семейная история о необычном зверьке, который меняет жизнь маленького приморского города.
5	Централ Партнершип	Холоп 2	Комедия	119	12+	2026-12-31	xolop.jpg	Продолжение комедии о перевоспитании избалованного человека с помощью тщательно продуманного эксперимента.
7	НМГ Кинопрокат	По щучьему велению	Фэнтези	115	6+	2026-12-31	vel.jpeg	Сказочное приключение Емели, которому предстоит исполнить важное желание и найти любовь.
8	Централ Партнершип	Бременские музыканты	Музыкальный	116	6+	2026-12-31	brem.webp	Музыкальная сказка о Трубадуре и его друзьях, которые отправляются навстречу приключениям.
9	СТВ	Брат	Драма	100	16+	2026-12-31	brat.jpg	История Данилы Багрова, который возвращается домой и ищет своё место в новой жизни.
10	СТВ	Брат 2	Боевик	127	16+	2026-12-31	brat2.webp	Продолжение истории Данилы Багрова: верность друзьям, семейные узы и непростой выбор.
11	Вольга	Три богатыря и Пуп Земли	Анимация	85	6+	2026-12-31	3b.webp	Доброе анимационное приключение богатырей, которым предстоит разгадать древнюю тайну.
12	НМГ Кинопрокат	Летучий корабль	Фэнтези	100	6+	2026-12-31	ship.jpeg	Музыкальная сказка о любви, мечтах и смелости следовать своему сердцу.
13	Централ Партнершип	Вызов	Драма	164	12+	2026-12-31	vyzov.jpeg	История подготовки врача к уникальной миссии, где цена ошибки особенно высока.
14	Атмосфера Кино	Онегин	Драма	141	12+	2026-12-31	onegin.webp	Экранизация классического романа о дружбе, любви и упущенных возможностях.
15	Централ Партнершип	Сто лет тому вперёд	Фантастика	142	12+	2026-12-31	100.png	Приключение школьника из настоящего и девушки из будущего, которым предстоит спасти мир.
16	НМГ Кинопрокат	Лёд 3	Драма	134	6+	2026-12-31	ice3.webp	Тёплая история о семье, спорте и силе мечты.
17	Атмосфера Кино	Кентавр	Триллер	101	18+	2026-12-31	kent.jpg	Ночной город становится местом напряжённой поездки, полной неожиданных поворотов.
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
Атмосфера Кино
Вольга
НМГ Кинопрокат
СТВ
Централ Партнершип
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
-- Data for Name: maintenance_task; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.maintenance_task (task_id, title, description, task_type, priority, task_status, hall_number, technican_id, created_at, due_at, started_at, completed_at, completion_note) FROM stdin;
1	Проверить звук перед вечерним сеансом	Проверьте все каналы и уровень громкости в зале.	inspection	high	assigned	3	4	2026-09-20 17:37:02	2026-09-21 14:30:00	\N	\N	\N
3	Проверить аварийное освещение	Провести плановую проверку перед началом работы зала.	inspection	critical	assigned	4	5	2026-09-20 17:37:02	2026-09-23 19:00:00	\N	\N	\N
4	Осмотреть кресло в VIP-зале	Проверить механизм наклона и подлокотник.	repair	normal	assigned	5	6	2026-09-20 17:37:02	2026-09-23 16:00:00	\N	\N	\N
5	Настроить IMAX-зал	Проверить синхронизацию проектора и аудиосистемы.	setup	high	assigned	2	3	2026-09-20 17:37:02	2026-09-22 18:30:00	\N	\N	\N
2	Профилактика проектора	Очистка оптики и проверка температуры оборудования.	maintenance	normal	done	1	2	2026-09-20 17:37:02	2026-09-22 17:00:00	2026-09-20 17:51:15	2026-09-20 17:51:26	Починил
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
14	27	2026-05-31
15	27	2026-05-31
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
28	1	1	4
29	1	1	5
30	1	1	6
31	1	1	7
32	1	1	8
33	1	1	9
34	1	1	10
35	1	1	11
36	1	1	12
37	1	2	4
38	1	2	5
39	1	2	6
40	1	2	7
41	1	2	8
42	1	2	9
43	1	2	10
44	1	2	11
45	1	2	12
46	1	3	1
47	1	3	2
48	1	3	3
49	1	3	4
50	1	3	5
51	1	3	6
52	1	3	7
53	1	3	8
54	1	3	9
55	1	3	10
56	1	3	11
57	1	3	12
58	1	4	1
59	1	4	2
60	1	4	3
61	1	4	4
62	1	4	5
63	1	4	6
64	1	4	7
65	1	4	8
66	1	4	9
67	1	4	10
68	1	4	11
69	1	4	12
70	1	5	1
71	1	5	2
72	1	5	3
73	1	5	4
74	1	5	5
75	1	5	6
76	1	5	7
77	1	5	8
78	1	5	9
79	1	5	10
80	1	5	11
81	1	5	12
82	1	6	1
83	1	6	2
84	1	6	3
85	1	6	4
86	1	6	5
87	1	6	6
88	1	6	7
89	1	6	8
90	1	6	9
91	1	6	10
92	1	6	11
93	1	6	12
94	1	7	1
95	1	7	2
96	1	7	3
97	1	7	4
98	1	7	5
99	1	7	6
100	1	7	7
101	1	7	8
102	1	7	9
103	1	7	10
104	1	7	11
105	1	7	12
106	1	8	1
107	1	8	2
108	1	8	3
109	1	8	4
110	1	8	5
111	1	8	6
112	1	8	7
113	1	8	8
114	1	8	9
115	1	8	10
116	1	8	11
117	1	8	12
118	1	9	1
119	1	9	2
120	1	9	3
121	1	9	4
122	1	9	5
123	1	9	6
124	1	9	7
125	1	9	8
126	1	9	9
127	1	9	10
128	1	9	11
129	1	9	12
130	1	10	1
131	1	10	2
132	1	10	3
133	1	10	4
134	1	10	5
135	1	10	6
136	1	10	7
137	1	10	8
138	1	10	9
139	1	10	10
140	1	10	11
141	1	10	12
142	2	1	4
143	2	1	5
144	2	1	6
145	2	1	7
146	2	1	8
147	2	1	9
148	2	1	10
149	2	1	11
150	2	1	12
151	2	1	13
152	2	1	14
153	2	1	15
154	2	1	16
155	2	1	17
156	2	1	18
157	2	1	19
158	2	1	20
159	2	1	21
160	2	1	22
161	2	1	23
162	2	1	24
163	2	1	25
164	2	2	3
165	2	2	4
166	2	2	5
167	2	2	6
168	2	2	7
169	2	2	8
170	2	2	9
171	2	2	10
172	2	2	11
173	2	2	12
174	2	2	13
175	2	2	14
176	2	2	15
177	2	2	16
178	2	2	17
179	2	2	18
180	2	2	19
181	2	2	20
182	2	2	21
183	2	2	22
184	2	2	23
185	2	2	24
186	2	2	25
187	2	3	1
188	2	3	2
189	2	3	3
190	2	3	4
191	2	3	5
192	2	3	6
193	2	3	7
194	2	3	8
195	2	3	9
196	2	3	10
197	2	3	11
198	2	3	12
199	2	3	13
200	2	3	14
201	2	3	15
202	2	3	16
203	2	3	17
204	2	3	18
205	2	3	19
206	2	3	20
207	2	3	21
208	2	3	22
209	2	3	23
210	2	3	24
211	2	3	25
212	2	4	1
213	2	4	2
214	2	4	3
215	2	4	4
216	2	4	5
217	2	4	6
218	2	4	7
219	2	4	8
220	2	4	9
221	2	4	10
222	2	4	11
223	2	4	12
224	2	4	13
225	2	4	14
226	2	4	15
227	2	4	16
228	2	4	17
229	2	4	18
230	2	4	19
231	2	4	20
232	2	4	21
233	2	4	22
234	2	4	23
235	2	4	24
236	2	4	25
237	2	5	1
238	2	5	2
239	2	5	3
240	2	5	4
241	2	5	5
242	2	5	6
243	2	5	7
244	2	5	8
245	2	5	9
246	2	5	10
247	2	5	11
248	2	5	12
249	2	5	13
250	2	5	14
251	2	5	15
252	2	5	16
253	2	5	17
254	2	5	18
255	2	5	19
256	2	5	20
257	2	5	21
258	2	5	22
259	2	5	23
260	2	5	24
261	2	5	25
262	2	6	1
263	2	6	2
264	2	6	3
265	2	6	4
266	2	6	5
267	2	6	6
268	2	6	7
269	2	6	8
270	2	6	9
271	2	6	10
272	2	6	11
273	2	6	12
274	2	6	13
275	2	6	14
276	2	6	15
277	2	6	16
278	2	6	17
279	2	6	18
280	2	6	19
281	2	6	20
282	2	6	21
283	2	6	22
284	2	6	23
285	2	6	24
286	2	6	25
287	2	7	1
288	2	7	2
289	2	7	3
290	2	7	4
291	2	7	5
292	2	7	6
293	2	7	7
294	2	7	8
295	2	7	9
296	2	7	10
297	2	7	11
298	2	7	12
299	2	7	13
300	2	7	14
301	2	7	15
302	2	7	16
303	2	7	17
304	2	7	18
305	2	7	19
306	2	7	20
307	2	7	21
308	2	7	22
309	2	7	23
310	2	7	24
311	2	7	25
312	2	8	1
313	2	8	2
314	2	8	3
315	2	8	4
316	2	8	5
317	2	8	6
318	2	8	7
319	2	8	8
320	2	8	9
321	2	8	10
322	2	8	11
323	2	8	12
324	2	8	13
325	2	8	14
326	2	8	15
327	2	8	16
328	2	8	17
329	2	8	18
330	2	8	19
331	2	8	20
332	2	8	21
333	2	8	22
334	2	8	23
335	2	8	24
336	2	8	25
337	2	9	1
338	2	9	2
339	2	9	3
340	2	9	4
341	2	9	5
342	2	9	6
343	2	9	7
344	2	9	8
345	2	9	9
346	2	9	10
347	2	9	11
348	2	9	12
349	2	9	13
350	2	9	14
351	2	9	15
352	2	9	16
353	2	9	17
354	2	9	18
355	2	9	19
356	2	9	20
357	2	9	21
358	2	9	22
359	2	9	23
360	2	9	24
361	2	9	25
362	2	10	1
363	2	10	2
364	2	10	3
365	2	10	4
366	2	10	5
367	2	10	6
368	2	10	7
369	2	10	8
370	2	10	9
371	2	10	10
372	2	10	11
373	2	10	12
374	2	10	13
375	2	10	14
376	2	10	15
377	2	10	16
378	2	10	17
379	2	10	18
380	2	10	19
381	2	10	20
382	2	10	21
383	2	10	22
384	2	10	23
385	2	10	24
386	2	10	25
387	3	1	4
388	3	1	5
389	3	1	6
390	3	1	7
391	3	1	8
392	3	1	9
393	3	1	10
394	3	2	3
395	3	2	4
396	3	2	5
397	3	2	6
398	3	2	7
399	3	2	8
400	3	2	9
401	3	2	10
402	3	3	1
403	3	3	2
404	3	3	3
405	3	3	4
406	3	3	5
407	3	3	6
408	3	3	7
409	3	3	8
410	3	3	9
411	3	3	10
412	4	1	4
413	4	1	5
414	4	1	6
415	4	1	7
416	4	1	8
417	4	1	9
418	4	1	10
419	4	2	3
420	4	2	4
421	4	2	5
422	4	2	6
423	4	2	7
424	4	2	8
425	4	2	9
426	4	2	10
427	4	3	1
428	4	3	2
429	4	3	3
430	4	3	4
431	4	3	5
432	4	3	6
433	4	3	7
434	4	3	8
435	4	3	9
436	4	3	10
437	4	4	1
438	4	4	2
439	4	4	3
440	4	4	4
441	4	4	5
442	4	4	6
443	4	4	7
444	4	4	8
445	4	4	9
446	4	4	10
447	4	5	1
448	4	5	2
449	4	5	3
450	4	5	4
451	4	5	5
452	4	5	6
453	4	5	7
454	4	5	8
455	4	5	9
456	4	5	10
457	4	6	1
458	4	6	2
459	4	6	3
460	4	6	4
461	4	6	5
462	4	6	6
463	4	6	7
464	4	6	8
465	4	6	9
466	4	6	10
467	4	7	1
468	4	7	2
469	4	7	3
470	4	7	4
471	4	7	5
472	4	7	6
473	4	7	7
474	4	7	8
475	4	7	9
476	4	7	10
477	4	8	1
478	4	8	2
479	4	8	3
480	4	8	4
481	4	8	5
482	4	8	6
483	4	8	7
484	4	8	8
485	4	8	9
486	4	8	10
487	4	9	1
488	4	9	2
489	4	9	3
490	4	9	4
491	4	9	5
492	4	9	6
493	4	9	7
494	4	9	8
495	4	9	9
496	4	9	10
497	4	10	1
498	4	10	2
499	4	10	3
500	4	10	4
501	4	10	5
502	4	10	6
503	4	10	7
504	4	10	8
505	4	10	9
506	4	10	10
507	5	1	4
508	5	1	5
509	5	2	3
510	5	2	4
511	5	2	5
512	5	3	1
513	5	3	2
514	5	3	3
515	5	3	4
516	5	3	5
517	5	4	1
518	5	4	2
519	5	4	3
520	5	4	4
521	5	4	5
522	5	5	1
523	5	5	2
524	5	5	3
525	5	5	4
526	5	5	5
\.


--
-- Data for Name: session; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.session (session_id, hall_number, film_id, administrator_id, session_date) FROM stdin;
2	1	2	\N	2026-09-21 12:00:00
7	2	2	\N	2026-09-26 18:30:00
4	3	4	\N	2026-09-21 15:00:00
5	4	5	\N	2026-09-21 18:00:00
8	4	7	\N	2026-09-21 10:30:00
9	5	8	\N	2026-09-21 13:30:00
10	1	9	\N	2026-09-22 19:00:00
11	2	10	\N	2026-09-22 20:00:00
12	3	11	\N	2026-09-22 11:00:00
13	4	12	\N	2026-09-22 14:00:00
14	5	13	\N	2026-09-23 17:00:00
15	1	14	\N	2026-09-23 20:00:00
16	2	15	\N	2026-09-24 16:00:00
17	3	16	\N	2026-09-24 12:00:00
18	4	17	\N	2026-09-24 21:00:00
\.


--
-- Data for Name: technican; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.technican (technican_id, technican_fullname, technican_contacts, technican_email, technican_password) FROM stdin;
2	Зубов Антон Ильич	89501112233	tech2@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
3	Глебов Петр Львович	89502223344	tech3@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
4	Рогов Иван Кузьмич	89503334455	tech4@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
5	Титов Олег Игоревич	89504445566	tech5@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
6	Белов Нил Петрович	89505556677	tech6@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
7	Гусев Ян Павлович	89506667788	tech7@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
8	Ухов Тим Олегович	89507778899	tech8@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
9	Ежов Дан Маркович	89508889900	tech9@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
10	Яров Кир Адамович	89509990011	tech10@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
11	Асов Лев Саввич	89510001122	tech11@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
12	Быков Юра Фомич	89511112233	tech12@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
13	Витов Том Ильич	89512223344	tech13@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
14	Гадов Боб Янович	89513334455	tech14@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
15	Дронов Илья Саввич	89514445566	tech15@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
16	Ерохин Стас Львович	89515556677	tech16@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
17	Жаров Жан Ильич	89516667788	tech17@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
18	Зимин Зот Акимович	89517778899	tech18@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
19	Инин Илья Львович	89518889900	tech19@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
20	Кротов Марк Ильич	89519990011	tech20@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
21	Ломов Лав Глебович	89520001122	tech21@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
22	Мухин Макс Янович	89521112233	tech22@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
23	Норов Нил Саввич	89522223344	tech23@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
24	Олин Олег Петрович	89523334455	tech24@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
25	Панов Пол Игоревич	89524445566	tech25@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
26	Рыков Рем Львович	89525556677	tech26@cinema.local	$2y$12$H1vrQmX0.ztVCrS9tuwRcOyMQxQPoQveePmz/r1uI5rWkZTJfNWMi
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
18	14	\N	2	9	booked	476244e6e99dbe26dc70                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
19	14	\N	2	27	booked	0edfa585891b38e8f2ca                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
20	15	\N	5	9	booked	acbf48d0f1c60555ebcc                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
21	15	\N	5	27	booked	891c867e77a03dfa4ccd                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
22	15	\N	5	21	booked	23896e6527d3a1f9bd34                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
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

SELECT pg_catalog.setval('public.film_film_id_seq', 17, true);


--
-- Name: maintenance_task_task_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.maintenance_task_task_id_seq', 5, true);


--
-- Name: orders_order_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.orders_order_id_seq', 20, true);


--
-- Name: place_place_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.place_place_id_seq', 526, true);


--
-- Name: session_session_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.session_session_id_seq', 18, true);


--
-- Name: technican_technican_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.technican_technican_id_seq', 26, true);


--
-- Name: ticket_ticket_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.ticket_ticket_id_seq', 30, true);


--
-- Name: administrator administrator_administrator_email_key; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.administrator
    ADD CONSTRAINT administrator_administrator_email_key UNIQUE (administrator_email);


--
-- Name: maintenance_task maintenance_task_pkey; Type: CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.maintenance_task
    ADD CONSTRAINT maintenance_task_pkey PRIMARY KEY (task_id);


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
-- Name: place_hall_row_number_unique; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX place_hall_row_number_unique ON public.place USING btree (hall_number, place_row, place_number);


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
-- Name: technican_email_unique; Type: INDEX; Schema: public; Owner: app
--

CREATE UNIQUE INDEX technican_email_unique ON public.technican USING btree (technican_email);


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
-- Name: maintenance_task maintenance_task_hall_fk; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.maintenance_task
    ADD CONSTRAINT maintenance_task_hall_fk FOREIGN KEY (hall_number) REFERENCES public.hall(hall_number) ON DELETE SET NULL;


--
-- Name: maintenance_task maintenance_task_technican_fk; Type: FK CONSTRAINT; Schema: public; Owner: app
--

ALTER TABLE ONLY public.maintenance_task
    ADD CONSTRAINT maintenance_task_technican_fk FOREIGN KEY (technican_id) REFERENCES public.technican(technican_id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict hsxI3fyiuOMI03I4vco7UrfKfjgoOgPErUdgpfs3uDU9H5czIDcXMa9U9T6VmbX

