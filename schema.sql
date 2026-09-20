--
-- PostgreSQL database dump
--

\restrict MRIzHn5QLAdIchf1RyuynRSP5eD0o9ys5MMVReFycIoaVRvPYZFzNdt1nBcMwLS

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

\unrestrict MRIzHn5QLAdIchf1RyuynRSP5eD0o9ys5MMVReFycIoaVRvPYZFzNdt1nBcMwLS

