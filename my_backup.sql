--
-- PostgreSQL database dump
--

\restrict YGvJYK9yMHXSQ7WKAagQVtreSfuBdFXxXvIIvGbEStTSN2c0WyLE8Ish7tZKjTU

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

--
-- Name: procedure(); Type: PROCEDURE; Schema: public; Owner: app
--

CREATE PROCEDURE public.procedure()
    LANGUAGE plpgsql
    AS $$DECLARE
    v_order_id INT;
    v_ticket_exists BOOLEAN;
    v_new_bill_number BIGINT;
BEGIN
    -- Проверяем, не занято ли место
    SELECT EXISTS (
        SELECT 1 
        FROM ticket 
        WHERE session_id = p_session_id 
          AND place_id = p_place_id
    ) INTO v_ticket_exists;

    IF v_ticket_exists THEN
        RAISE EXCEPTION 'Место % на сеанс % занято', 
            p_place_id, p_session_id;
    END IF;

    -- Создаем заказ
    INSERT INTO public.orders (client_id, order_date)
    VALUES (p_client_id, CURRENT_DATE)
    RETURNING order_id INTO v_order_id;

    -- Создаем билет
    -- Цена рассчитается триггером автоматически
    INSERT INTO public.ticket (
        order_id, cashier_id, session_id, place_id, 
        ticket_status, ticket_qrcode, ticket_price
    )
    VALUES (
        v_order_id, p_cashier_id, p_session_id, p_place_id, 
        'Занят', p_qrcode, 0::money
    );

	--Создаем счет

    v_new_bill_number := (EXTRACT(EPOCH FROM NOW()) * 100)::BIGINT; 
    
    INSERT INTO public.bill (bill_number, order_id, bill_issue_date, bill_status)
    VALUES (v_new_bill_number, v_order_id, CURRENT_DATE, 'Оплачен');

    RAISE NOTICE 'Успех! Заказ №%, Билет создан, Счет №%', v_order_id, v_new_bill_number;

EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Ошибка в транзакции: %', SQLERRM;
END;
$$;


ALTER PROCEDURE public.procedure() OWNER TO app;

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
3	Каро Премьер	Мастер и Маргарита	Фэнтези	157	18+	2026-10-31	master.jpg	Экранизация культового романа Михаила Булгакова.
7	Мосфильм	Брат	Драма	99	16+	2026-12-31	brat.jpg	Культовый фильм Алексея Балабанова о Даниле Багрова.
1	Централ Партнершип	Вызов	Драма	164	12+	2026-08-31	vyzov.jpeg	Первый художественный фильм, снятый в космосе на борту МКС.
2	Вольга	Дюна: Часть вторая	Фантастика	166	12+	2026-09-15	duna2.jpg	Продолжение фантастического эпоса Пола Атрейдеса на песчаной планете Арракис.
4	Наше Кино	Летучий корабль	Сказка	100	6+	2026-07-31	ship.jpeg	Музыкальное приключение по мотивам любимой сказки.
5	Атмосфера Кино	Сто лет тому вперед	Фантастика	142	6+	2026-08-15	100.png	Новые приключения Алисы Селезневой и Коли Герасимова.
6	Экспонента Фильм	Кентавр	Триллер	101	18+	2026-06-30	kent.jpg	Ночной таксист оказывается втянут в опасную игру с загадочной пассажиркой.
8	Мосфильм	Брат 2	Боевик	127	16+	2026-12-31	brat2.webp	Продолжение истории Данилы Багрова, отправляющегося в Америку.
9	Централ Партнершип	Холоп	Комедия	109	12+	2026-11-30	xolop.jpg	История об избалованном мажоре, которого отправляют «в прошлое» на перевоспитание.
10	Централ Партнершип	Чебурашка	Семейный	113	6+	2026-10-15	ch.jpg	История о мохнатом непоседливом зверьке из апельсиновой страны.
11	Атмосфера Кино	Онегин	Мелодрама	141	12+	2026-09-01	onegin.webp	Экранизация классического романа в стихах Александра Сергеевича Пушкина.
12	Вольга	Лед 3	Мелодрама	120	6+	2026-08-01	ice3.webp	Финальная часть трогательной спортивной драмы на льду Байкала.
13	Наше Кино	По щучьему велению	Сказка	115	6+	2026-07-15	vel.jpeg	Чудесная история Емели, который поймал говорящую щуку.
14	Наше Кино	Три богатыря и Пуп Земли	Мультфильм	85	6+	2026-06-15	3b.webp	Богатыри отправляются в удивительное путешествие сквозь время.
15	Централ Партнершип	Бременские музыканты	Приключения	116	6+	2026-07-20	brem.webp	Новое прочтение истории о бродячих артистах и Трубадуре.
\.


--
-- Data for Name: filmdistributor; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.filmdistributor (company_name) FROM stdin;
Централ Партнершип
Вольга
Каро Премьер
Наше Кино
Атмосфера Кино
Экспонента Фильм
Мосфильм
\.


--
-- Data for Name: hall; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.hall (hall_number, technican_id, hall_type, hall_capacity, hall_status) FROM stdin;
1	2	Standart	120	Open
2	3	IMAX	250	Busy
3	4	VIP	50	Cleaning
4	5	Standart	120	Open
5	6	VIP	50	Repair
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
20	27	2026-06-01
21	27	2026-06-02
\.


--
-- Data for Name: place; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.place (place_id, hall_number, place_row, place_number) FROM stdin;
1	1	1	1
2	1	1	2
3	1	1	3
4	1	1	4
5	1	1	5
6	1	1	6
7	1	1	7
8	1	1	8
9	1	1	9
10	1	1	10
11	1	2	1
12	1	2	2
13	1	2	3
14	1	2	4
15	1	2	5
16	1	2	6
17	1	2	7
18	1	2	8
19	1	2	9
20	1	2	10
21	1	3	1
22	1	3	2
23	1	3	3
24	1	3	4
25	1	3	5
26	1	3	6
27	1	3	7
28	1	3	8
29	1	3	9
30	1	3	10
31	1	4	1
32	1	4	2
33	1	4	3
34	1	4	4
35	1	4	5
36	1	4	6
37	1	4	7
38	1	4	8
39	1	4	9
40	1	4	10
41	1	5	1
42	1	5	2
43	1	5	3
44	1	5	4
45	1	5	5
46	1	5	6
47	1	5	7
48	1	5	8
49	1	5	9
50	1	5	10
51	1	6	1
52	1	6	2
53	1	6	3
54	1	6	4
55	1	6	5
56	1	6	6
57	1	6	7
58	1	6	8
59	1	6	9
60	1	6	10
61	1	7	1
62	1	7	2
63	1	7	3
64	1	7	4
65	1	7	5
66	1	7	6
67	1	7	7
68	1	7	8
69	1	7	9
70	1	7	10
71	1	8	1
72	1	8	2
73	1	8	3
74	1	8	4
75	1	8	5
76	1	8	6
77	1	8	7
78	1	8	8
79	1	8	9
80	1	8	10
81	1	9	1
82	1	9	2
83	1	9	3
84	1	9	4
85	1	9	5
86	1	9	6
87	1	9	7
88	1	9	8
89	1	9	9
90	1	9	10
91	1	10	1
92	1	10	2
93	1	10	3
94	1	10	4
95	1	10	5
96	1	10	6
97	1	10	7
98	1	10	8
99	1	10	9
100	1	10	10
101	1	11	1
102	1	11	2
103	1	11	3
104	1	11	4
105	1	11	5
106	1	11	6
107	1	11	7
108	1	11	8
109	1	11	9
110	1	11	10
111	1	12	1
112	1	12	2
113	1	12	3
114	1	12	4
115	1	12	5
116	1	12	6
117	1	12	7
118	1	12	8
119	1	12	9
120	1	12	10
121	2	1	1
122	2	1	2
123	2	1	3
124	2	1	4
125	2	1	5
126	2	1	6
127	2	1	7
128	2	1	8
129	2	1	9
130	2	1	10
131	2	2	1
132	2	2	2
133	2	2	3
134	2	2	4
135	2	2	5
136	2	2	6
137	2	2	7
138	2	2	8
139	2	2	9
140	2	2	10
141	2	3	1
142	2	3	2
143	2	3	3
144	2	3	4
145	2	3	5
146	2	3	6
147	2	3	7
148	2	3	8
149	2	3	9
150	2	3	10
151	2	4	1
152	2	4	2
153	2	4	3
154	2	4	4
155	2	4	5
156	2	4	6
157	2	4	7
158	2	4	8
159	2	4	9
160	2	4	10
161	2	5	1
162	2	5	2
163	2	5	3
164	2	5	4
165	2	5	5
166	2	5	6
167	2	5	7
168	2	5	8
169	2	5	9
170	2	5	10
171	2	6	1
172	2	6	2
173	2	6	3
174	2	6	4
175	2	6	5
176	2	6	6
177	2	6	7
178	2	6	8
179	2	6	9
180	2	6	10
181	2	7	1
182	2	7	2
183	2	7	3
184	2	7	4
185	2	7	5
186	2	7	6
187	2	7	7
188	2	7	8
189	2	7	9
190	2	7	10
191	2	8	1
192	2	8	2
193	2	8	3
194	2	8	4
195	2	8	5
196	2	8	6
197	2	8	7
198	2	8	8
199	2	8	9
200	2	8	10
201	2	9	1
202	2	9	2
203	2	9	3
204	2	9	4
205	2	9	5
206	2	9	6
207	2	9	7
208	2	9	8
209	2	9	9
210	2	9	10
211	2	10	1
212	2	10	2
213	2	10	3
214	2	10	4
215	2	10	5
216	2	10	6
217	2	10	7
218	2	10	8
219	2	10	9
220	2	10	10
221	2	11	1
222	2	11	2
223	2	11	3
224	2	11	4
225	2	11	5
226	2	11	6
227	2	11	7
228	2	11	8
229	2	11	9
230	2	11	10
231	2	12	1
232	2	12	2
233	2	12	3
234	2	12	4
235	2	12	5
236	2	12	6
237	2	12	7
238	2	12	8
239	2	12	9
240	2	12	10
241	2	13	1
242	2	13	2
243	2	13	3
244	2	13	4
245	2	13	5
246	2	13	6
247	2	13	7
248	2	13	8
249	2	13	9
250	2	13	10
251	2	14	1
252	2	14	2
253	2	14	3
254	2	14	4
255	2	14	5
256	2	14	6
257	2	14	7
258	2	14	8
259	2	14	9
260	2	14	10
261	2	15	1
262	2	15	2
263	2	15	3
264	2	15	4
265	2	15	5
266	2	15	6
267	2	15	7
268	2	15	8
269	2	15	9
270	2	15	10
271	2	16	1
272	2	16	2
273	2	16	3
274	2	16	4
275	2	16	5
276	2	16	6
277	2	16	7
278	2	16	8
279	2	16	9
280	2	16	10
281	2	17	1
282	2	17	2
283	2	17	3
284	2	17	4
285	2	17	5
286	2	17	6
287	2	17	7
288	2	17	8
289	2	17	9
290	2	17	10
291	2	18	1
292	2	18	2
293	2	18	3
294	2	18	4
295	2	18	5
296	2	18	6
297	2	18	7
298	2	18	8
299	2	18	9
300	2	18	10
301	2	19	1
302	2	19	2
303	2	19	3
304	2	19	4
305	2	19	5
306	2	19	6
307	2	19	7
308	2	19	8
309	2	19	9
310	2	19	10
311	2	20	1
312	2	20	2
313	2	20	3
314	2	20	4
315	2	20	5
316	2	20	6
317	2	20	7
318	2	20	8
319	2	20	9
320	2	20	10
321	2	21	1
322	2	21	2
323	2	21	3
324	2	21	4
325	2	21	5
326	2	21	6
327	2	21	7
328	2	21	8
329	2	21	9
330	2	21	10
331	2	22	1
332	2	22	2
333	2	22	3
334	2	22	4
335	2	22	5
336	2	22	6
337	2	22	7
338	2	22	8
339	2	22	9
340	2	22	10
341	2	23	1
342	2	23	2
343	2	23	3
344	2	23	4
345	2	23	5
346	2	23	6
347	2	23	7
348	2	23	8
349	2	23	9
350	2	23	10
351	2	24	1
352	2	24	2
353	2	24	3
354	2	24	4
355	2	24	5
356	2	24	6
357	2	24	7
358	2	24	8
359	2	24	9
360	2	24	10
361	2	25	1
362	2	25	2
363	2	25	3
364	2	25	4
365	2	25	5
366	2	25	6
367	2	25	7
368	2	25	8
369	2	25	9
370	2	25	10
371	3	1	1
372	3	1	2
373	3	1	3
374	3	1	4
375	3	1	5
376	3	1	6
377	3	1	7
378	3	1	8
379	3	1	9
380	3	1	10
381	3	2	1
382	3	2	2
383	3	2	3
384	3	2	4
385	3	2	5
386	3	2	6
387	3	2	7
388	3	2	8
389	3	2	9
390	3	2	10
391	3	3	1
392	3	3	2
393	3	3	3
394	3	3	4
395	3	3	5
396	3	3	6
397	3	3	7
398	3	3	8
399	3	3	9
400	3	3	10
401	3	4	1
402	3	4	2
403	3	4	3
404	3	4	4
405	3	4	5
406	3	4	6
407	3	4	7
408	3	4	8
409	3	4	9
410	3	4	10
411	3	5	1
412	3	5	2
413	3	5	3
414	3	5	4
415	3	5	5
416	3	5	6
417	3	5	7
418	3	5	8
419	3	5	9
420	3	5	10
421	4	1	1
422	4	1	2
423	4	1	3
424	4	1	4
425	4	1	5
426	4	1	6
427	4	1	7
428	4	1	8
429	4	1	9
430	4	1	10
431	4	2	1
432	4	2	2
433	4	2	3
434	4	2	4
435	4	2	5
436	4	2	6
437	4	2	7
438	4	2	8
439	4	2	9
440	4	2	10
441	4	3	1
442	4	3	2
443	4	3	3
444	4	3	4
445	4	3	5
446	4	3	6
447	4	3	7
448	4	3	8
449	4	3	9
450	4	3	10
451	4	4	1
452	4	4	2
453	4	4	3
454	4	4	4
455	4	4	5
456	4	4	6
457	4	4	7
458	4	4	8
459	4	4	9
460	4	4	10
461	4	5	1
462	4	5	2
463	4	5	3
464	4	5	4
465	4	5	5
466	4	5	6
467	4	5	7
468	4	5	8
469	4	5	9
470	4	5	10
471	4	6	1
472	4	6	2
473	4	6	3
474	4	6	4
475	4	6	5
476	4	6	6
477	4	6	7
478	4	6	8
479	4	6	9
480	4	6	10
481	4	7	1
482	4	7	2
483	4	7	3
484	4	7	4
485	4	7	5
486	4	7	6
487	4	7	7
488	4	7	8
489	4	7	9
490	4	7	10
491	4	8	1
492	4	8	2
493	4	8	3
494	4	8	4
495	4	8	5
496	4	8	6
497	4	8	7
498	4	8	8
499	4	8	9
500	4	8	10
501	4	9	1
502	4	9	2
503	4	9	3
504	4	9	4
505	4	9	5
506	4	9	6
507	4	9	7
508	4	9	8
509	4	9	9
510	4	9	10
511	4	10	1
512	4	10	2
513	4	10	3
514	4	10	4
515	4	10	5
516	4	10	6
517	4	10	7
518	4	10	8
519	4	10	9
520	4	10	10
521	4	11	1
522	4	11	2
523	4	11	3
524	4	11	4
525	4	11	5
526	4	11	6
527	4	11	7
528	4	11	8
529	4	11	9
530	4	11	10
531	4	12	1
532	4	12	2
533	4	12	3
534	4	12	4
535	4	12	5
536	4	12	6
537	4	12	7
538	4	12	8
539	4	12	9
540	4	12	10
541	5	1	1
542	5	1	2
543	5	1	3
544	5	1	4
545	5	1	5
546	5	1	6
547	5	1	7
548	5	1	8
549	5	1	9
550	5	1	10
551	5	2	1
552	5	2	2
553	5	2	3
554	5	2	4
555	5	2	5
556	5	2	6
557	5	2	7
558	5	2	8
559	5	2	9
560	5	2	10
561	5	3	1
562	5	3	2
563	5	3	3
564	5	3	4
565	5	3	5
566	5	3	6
567	5	3	7
568	5	3	8
569	5	3	9
570	5	3	10
571	5	4	1
572	5	4	2
573	5	4	3
574	5	4	4
575	5	4	5
576	5	4	6
577	5	4	7
578	5	4	8
579	5	4	9
580	5	4	10
581	5	5	1
582	5	5	2
583	5	5	3
584	5	5	4
585	5	5	5
586	5	5	6
587	5	5	7
588	5	5	8
589	5	5	9
590	5	5	10
\.


--
-- Data for Name: session; Type: TABLE DATA; Schema: public; Owner: app
--

COPY public.session (session_id, hall_number, film_id, session_date) FROM stdin;
1	2	2	2026-06-05 16:00:00
2	1	3	2026-06-16 16:00:00
3	2	7	2026-06-17 20:00:00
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
1	20	\N	2	55	checked_in	b2a5308450712d14c3e1                                                                                                                                                                                                                                                                                                                                                                                                                                     	$300.00
2	21	\N	3	154	booked	73a076e033419488ccee                                                                                                                                                                                                                                                                                                                                                                                                                                     	$450.00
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

SELECT pg_catalog.setval('public.film_film_id_seq', 1, false);


--
-- Name: orders_order_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.orders_order_id_seq', 21, true);


--
-- Name: place_place_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.place_place_id_seq', 590, true);


--
-- Name: session_session_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.session_session_id_seq', 3, true);


--
-- Name: technican_technican_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.technican_technican_id_seq', 26, true);


--
-- Name: ticket_ticket_id_seq; Type: SEQUENCE SET; Schema: public; Owner: app
--

SELECT pg_catalog.setval('public.ticket_ticket_id_seq', 2, true);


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

\unrestrict YGvJYK9yMHXSQ7WKAagQVtreSfuBdFXxXvIIvGbEStTSN2c0WyLE8Ish7tZKjTU

