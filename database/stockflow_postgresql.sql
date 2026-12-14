--
-- PostgreSQL database dump
--

\restrict jWpbKujUhHLcDBYlYhGOEpG1Hs4vqtfarZcxhZZlUhX7iknW8jtanbkbJiJ2qHj

-- Dumped from database version 17.11
-- Dumped by pg_dump version 17.11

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

ALTER TABLE IF EXISTS ONLY public.stock_movements DROP CONSTRAINT IF EXISTS stock_movements_warehouse_id_foreign;
ALTER TABLE IF EXISTS ONLY public.stock_movements DROP CONSTRAINT IF EXISTS stock_movements_recorded_by_foreign;
ALTER TABLE IF EXISTS ONLY public.stock_movements DROP CONSTRAINT IF EXISTS stock_movements_product_id_foreign;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_warehouse_id_foreign;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_warehouse_id_foreign;
ALTER TABLE IF EXISTS ONLY public.audit_logs DROP CONSTRAINT IF EXISTS audit_logs_actor_id_foreign;
ALTER TABLE IF EXISTS ONLY public.approval_requests DROP CONSTRAINT IF EXISTS approval_requests_warehouse_id_foreign;
ALTER TABLE IF EXISTS ONLY public.approval_requests DROP CONSTRAINT IF EXISTS approval_requests_requested_by_foreign;
ALTER TABLE IF EXISTS ONLY public.approval_requests DROP CONSTRAINT IF EXISTS approval_requests_approved_by_foreign;
ALTER TABLE IF EXISTS ONLY public.approval_comments DROP CONSTRAINT IF EXISTS approval_comments_user_id_foreign;
ALTER TABLE IF EXISTS ONLY public.approval_comments DROP CONSTRAINT IF EXISTS approval_comments_approval_request_id_foreign;
DROP TRIGGER IF EXISTS trg_payments_auto_status ON public.payments;
DROP TRIGGER IF EXISTS trg_audit_logs_immutable ON public.audit_logs;
DROP INDEX IF EXISTS public.users_role_index;
DROP INDEX IF EXISTS public.users_is_active_index;
DROP INDEX IF EXISTS public.stock_movements_warehouse_id_movement_type_created_at_index;
DROP INDEX IF EXISTS public.stock_movements_warehouse_id_index;
DROP INDEX IF EXISTS public.stock_movements_movement_type_index;
DROP INDEX IF EXISTS public.sessions_user_id_index;
DROP INDEX IF EXISTS public.sessions_last_activity_index;
DROP INDEX IF EXISTS public.products_warehouse_id_stock_qty_index;
DROP INDEX IF EXISTS public.products_warehouse_id_index;
DROP INDEX IF EXISTS public.products_warehouse_id_category_index;
DROP INDEX IF EXISTS public.products_name_index;
DROP INDEX IF EXISTS public.products_category_index;
DROP INDEX IF EXISTS public.personal_access_tokens_tokenable_type_tokenable_id_index;
DROP INDEX IF EXISTS public.personal_access_tokens_expires_at_index;
DROP INDEX IF EXISTS public.payments_warehouse_id_index;
DROP INDEX IF EXISTS public.payments_status_index;
DROP INDEX IF EXISTS public.payments_due_date_index;
DROP INDEX IF EXISTS public.payments_direction_status_due_date_index;
DROP INDEX IF EXISTS public.payments_direction_index;
DROP INDEX IF EXISTS public.jobs_queue_index;
DROP INDEX IF EXISTS public.cache_locks_expiration_index;
DROP INDEX IF EXISTS public.cache_expiration_index;
DROP INDEX IF EXISTS public.audit_logs_module_index;
DROP INDEX IF EXISTS public.audit_logs_module_created_at_index;
DROP INDEX IF EXISTS public.audit_logs_event_type_index;
DROP INDEX IF EXISTS public.audit_logs_event_type_created_at_index;
DROP INDEX IF EXISTS public.audit_logs_entity_type_entity_id_index;
DROP INDEX IF EXISTS public.audit_logs_actor_role_index;
DROP INDEX IF EXISTS public.audit_logs_actor_email_index;
DROP INDEX IF EXISTS public.approval_requests_warehouse_id_index;
DROP INDEX IF EXISTS public.approval_requests_type_index;
DROP INDEX IF EXISTS public.approval_requests_status_type_created_at_index;
DROP INDEX IF EXISTS public.approval_requests_status_index;
DROP INDEX IF EXISTS public.approval_requests_requested_by_status_index;
DROP INDEX IF EXISTS public.approval_comments_approval_request_id_created_at_index;
ALTER TABLE IF EXISTS ONLY public.warehouses DROP CONSTRAINT IF EXISTS warehouses_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_email_unique;
ALTER TABLE IF EXISTS ONLY public.stock_movements DROP CONSTRAINT IF EXISTS stock_movements_reference_no_unique;
ALTER TABLE IF EXISTS ONLY public.stock_movements DROP CONSTRAINT IF EXISTS stock_movements_pkey;
ALTER TABLE IF EXISTS ONLY public.sessions DROP CONSTRAINT IF EXISTS sessions_pkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_sku_unique;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_pkey;
ALTER TABLE IF EXISTS ONLY public.personal_access_tokens DROP CONSTRAINT IF EXISTS personal_access_tokens_token_unique;
ALTER TABLE IF EXISTS ONLY public.personal_access_tokens DROP CONSTRAINT IF EXISTS personal_access_tokens_pkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_pkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_invoice_no_unique;
ALTER TABLE IF EXISTS ONLY public.password_reset_tokens DROP CONSTRAINT IF EXISTS password_reset_tokens_pkey;
ALTER TABLE IF EXISTS ONLY public.migrations DROP CONSTRAINT IF EXISTS migrations_pkey;
ALTER TABLE IF EXISTS ONLY public.jobs DROP CONSTRAINT IF EXISTS jobs_pkey;
ALTER TABLE IF EXISTS ONLY public.job_batches DROP CONSTRAINT IF EXISTS job_batches_pkey;
ALTER TABLE IF EXISTS ONLY public.failed_jobs DROP CONSTRAINT IF EXISTS failed_jobs_uuid_unique;
ALTER TABLE IF EXISTS ONLY public.failed_jobs DROP CONSTRAINT IF EXISTS failed_jobs_pkey;
ALTER TABLE IF EXISTS ONLY public.cache DROP CONSTRAINT IF EXISTS cache_pkey;
ALTER TABLE IF EXISTS ONLY public.cache_locks DROP CONSTRAINT IF EXISTS cache_locks_pkey;
ALTER TABLE IF EXISTS ONLY public.audit_logs DROP CONSTRAINT IF EXISTS audit_logs_sequence_no_unique;
ALTER TABLE IF EXISTS ONLY public.audit_logs DROP CONSTRAINT IF EXISTS audit_logs_record_hash_unique;
ALTER TABLE IF EXISTS ONLY public.audit_logs DROP CONSTRAINT IF EXISTS audit_logs_pkey;
ALTER TABLE IF EXISTS ONLY public.approval_requests DROP CONSTRAINT IF EXISTS approval_requests_pkey;
ALTER TABLE IF EXISTS ONLY public.approval_requests DROP CONSTRAINT IF EXISTS approval_requests_code_unique;
ALTER TABLE IF EXISTS ONLY public.approval_comments DROP CONSTRAINT IF EXISTS approval_comments_pkey;
ALTER TABLE IF EXISTS public.users ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.stock_movements ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.products ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.personal_access_tokens ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.payments ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.migrations ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.jobs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.failed_jobs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.audit_logs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.approval_requests ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.approval_comments ALTER COLUMN id DROP DEFAULT;
DROP VIEW IF EXISTS public.v_warehouse_stock_summary;
DROP TABLE IF EXISTS public.warehouses;
DROP VIEW IF EXISTS public.v_outstanding_payments;
DROP SEQUENCE IF EXISTS public.users_id_seq;
DROP TABLE IF EXISTS public.users;
DROP SEQUENCE IF EXISTS public.stock_movements_id_seq;
DROP TABLE IF EXISTS public.stock_movements;
DROP TABLE IF EXISTS public.sessions;
DROP SEQUENCE IF EXISTS public.products_id_seq;
DROP TABLE IF EXISTS public.products;
DROP SEQUENCE IF EXISTS public.personal_access_tokens_id_seq;
DROP TABLE IF EXISTS public.personal_access_tokens;
DROP SEQUENCE IF EXISTS public.payments_id_seq;
DROP TABLE IF EXISTS public.payments;
DROP TABLE IF EXISTS public.password_reset_tokens;
DROP SEQUENCE IF EXISTS public.migrations_id_seq;
DROP TABLE IF EXISTS public.migrations;
DROP SEQUENCE IF EXISTS public.jobs_id_seq;
DROP TABLE IF EXISTS public.jobs;
DROP TABLE IF EXISTS public.job_batches;
DROP SEQUENCE IF EXISTS public.failed_jobs_id_seq;
DROP TABLE IF EXISTS public.failed_jobs;
DROP TABLE IF EXISTS public.cache_locks;
DROP TABLE IF EXISTS public.cache;
DROP SEQUENCE IF EXISTS public.audit_logs_id_seq;
DROP TABLE IF EXISTS public.audit_logs;
DROP SEQUENCE IF EXISTS public.approval_requests_id_seq;
DROP TABLE IF EXISTS public.approval_requests;
DROP SEQUENCE IF EXISTS public.approval_comments_id_seq;
DROP TABLE IF EXISTS public.approval_comments;
DROP PROCEDURE IF EXISTS public.sp_mark_overdue_invoices();
DROP FUNCTION IF EXISTS public.prevent_audit_log_mutation();
DROP FUNCTION IF EXISTS public.fn_sync_payment_status();
DROP FUNCTION IF EXISTS public.fn_stock_health_status(p_stock integer, p_min integer);
--
-- Name: fn_stock_health_status(integer, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_stock_health_status(p_stock integer, p_min integer) RETURNS text
    LANGUAGE plpgsql IMMUTABLE
    AS $$
    BEGIN
        IF p_stock <= GREATEST(5, p_min / 2) THEN
            RETURN 'Kritis';
        ELSIF p_stock <= p_min THEN
            RETURN 'Menipis';
        ELSE
            RETURN 'Aman';
        END IF;
    END;
    $$;


--
-- Name: fn_sync_payment_status(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_sync_payment_status() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
    BEGIN
        IF NEW.paid_amount >= NEW.total_amount THEN
            NEW.status := 'paid';
            IF NEW.paid_at IS NULL THEN
                NEW.paid_at := NOW();
            END IF;
        ELSIF NEW.paid_amount > 0 AND NEW.status = 'unpaid' THEN
            NEW.status := 'partial';
        END IF;
        RETURN NEW;
    END;
    $$;


--
-- Name: prevent_audit_log_mutation(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.prevent_audit_log_mutation() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
    BEGIN
        RAISE EXCEPTION 'audit_logs is immutable: % operations are forbidden', TG_OP;
    END;
    $$;


--
-- Name: sp_mark_overdue_invoices(); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_mark_overdue_invoices()
    LANGUAGE plpgsql
    AS $$
    BEGIN
        UPDATE payments
        SET status = 'overdue', updated_at = NOW()
        WHERE deleted_at IS NULL
          AND status IN ('unpaid', 'partial')
          AND due_date < CURRENT_DATE;
    END;
    $$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: approval_comments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.approval_comments (
    id bigint NOT NULL,
    approval_request_id bigint NOT NULL,
    user_id bigint NOT NULL,
    comment text NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: approval_comments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.approval_comments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: approval_comments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.approval_comments_id_seq OWNED BY public.approval_comments.id;


--
-- Name: approval_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.approval_requests (
    id bigint NOT NULL,
    code character varying(40) NOT NULL,
    type character varying(32) NOT NULL,
    title character varying(200) NOT NULL,
    partner_name character varying(140) NOT NULL,
    warehouse_id character varying(32) NOT NULL,
    amount numeric(16,2) DEFAULT '0'::numeric NOT NULL,
    units integer DEFAULT 0 NOT NULL,
    status character varying(32) DEFAULT 'draft'::character varying NOT NULL,
    notes text,
    requested_by bigint NOT NULL,
    submitted_at timestamp(0) without time zone,
    approved_by bigint,
    reviewed_at timestamp(0) without time zone,
    review_note text,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    CONSTRAINT chk_approvals_amount_nonneg CHECK ((amount >= (0)::numeric)),
    CONSTRAINT chk_approvals_units_pos CHECK ((units >= 1))
);


--
-- Name: approval_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.approval_requests_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: approval_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.approval_requests_id_seq OWNED BY public.approval_requests.id;


--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logs (
    id bigint NOT NULL,
    sequence_no bigint NOT NULL,
    actor_id bigint,
    actor_email character varying(160),
    actor_role character varying(32),
    event_type character varying(80) NOT NULL,
    module character varying(40) NOT NULL,
    entity_type character varying(80),
    entity_id character varying(64),
    ip_address character varying(45),
    user_agent text,
    payload jsonb,
    prev_hash character(64) NOT NULL,
    record_hash character(64) NOT NULL,
    created_at timestamp(6) without time zone NOT NULL
);


--
-- Name: audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.audit_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: audit_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.audit_logs_id_seq OWNED BY public.audit_logs.id;


--
-- Name: cache; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cache (
    key character varying(255) NOT NULL,
    value text NOT NULL,
    expiration integer NOT NULL
);


--
-- Name: cache_locks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cache_locks (
    key character varying(255) NOT NULL,
    owner character varying(255) NOT NULL,
    expiration integer NOT NULL
);


--
-- Name: failed_jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.failed_jobs (
    id bigint NOT NULL,
    uuid character varying(255) NOT NULL,
    connection text NOT NULL,
    queue text NOT NULL,
    payload text NOT NULL,
    exception text NOT NULL,
    failed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.failed_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.failed_jobs_id_seq OWNED BY public.failed_jobs.id;


--
-- Name: job_batches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_batches (
    id character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    total_jobs integer NOT NULL,
    pending_jobs integer NOT NULL,
    failed_jobs integer NOT NULL,
    failed_job_ids text NOT NULL,
    options text,
    cancelled_at integer,
    created_at integer NOT NULL,
    finished_at integer
);


--
-- Name: jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.jobs (
    id bigint NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    attempts smallint NOT NULL,
    reserved_at integer,
    available_at integer NOT NULL,
    created_at integer NOT NULL
);


--
-- Name: jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.jobs_id_seq OWNED BY public.jobs.id;


--
-- Name: migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.migrations (
    id integer NOT NULL,
    migration character varying(255) NOT NULL,
    batch integer NOT NULL
);


--
-- Name: migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.migrations_id_seq OWNED BY public.migrations.id;


--
-- Name: password_reset_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.password_reset_tokens (
    email character varying(255) NOT NULL,
    token character varying(255) NOT NULL,
    created_at timestamp(0) without time zone
);


--
-- Name: payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payments (
    id bigint NOT NULL,
    invoice_no character varying(40) NOT NULL,
    direction character varying(16) NOT NULL,
    party_name character varying(140) NOT NULL,
    warehouse_id character varying(32) NOT NULL,
    total_amount numeric(16,2) NOT NULL,
    paid_amount numeric(16,2) DEFAULT '0'::numeric NOT NULL,
    due_date date NOT NULL,
    status character varying(24) DEFAULT 'unpaid'::character varying NOT NULL,
    payment_method character varying(40),
    paid_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    CONSTRAINT chk_payments_paid_range CHECK (((paid_amount >= (0)::numeric) AND (paid_amount <= total_amount))),
    CONSTRAINT chk_payments_total_pos CHECK ((total_amount > (0)::numeric))
);


--
-- Name: payments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.payments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: payments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.payments_id_seq OWNED BY public.payments.id;


--
-- Name: personal_access_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.personal_access_tokens (
    id bigint NOT NULL,
    tokenable_type character varying(255) NOT NULL,
    tokenable_id bigint NOT NULL,
    name text NOT NULL,
    token character varying(64) NOT NULL,
    abilities text,
    last_used_at timestamp(0) without time zone,
    expires_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.personal_access_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.personal_access_tokens_id_seq OWNED BY public.personal_access_tokens.id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id bigint NOT NULL,
    sku character varying(40) NOT NULL,
    name character varying(180) NOT NULL,
    category character varying(80) NOT NULL,
    warehouse_id character varying(32) NOT NULL,
    stock_qty integer DEFAULT 0 NOT NULL,
    min_stock integer DEFAULT 20 NOT NULL,
    unit character varying(24) DEFAULT 'Karton'::character varying NOT NULL,
    unit_price numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    supplier_name character varying(140),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    CONSTRAINT chk_products_min_nonneg CHECK ((min_stock >= 0)),
    CONSTRAINT chk_products_price_nonneg CHECK ((unit_price >= (0)::numeric)),
    CONSTRAINT chk_products_stock_nonneg CHECK ((stock_qty >= 0))
);


--
-- Name: products_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.products_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.products_id_seq OWNED BY public.products.id;


--
-- Name: sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sessions (
    id character varying(255) NOT NULL,
    user_id bigint,
    ip_address character varying(45),
    user_agent text,
    payload text NOT NULL,
    last_activity integer NOT NULL
);


--
-- Name: stock_movements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stock_movements (
    id bigint NOT NULL,
    reference_no character varying(40) NOT NULL,
    movement_type character varying(24) NOT NULL,
    product_id bigint NOT NULL,
    warehouse_id character varying(32) NOT NULL,
    qty_before integer NOT NULL,
    qty_change integer NOT NULL,
    qty_after integer NOT NULL,
    notes text,
    recorded_by bigint NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: stock_movements_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stock_movements_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stock_movements_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stock_movements_id_seq OWNED BY public.stock_movements.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    email_verified_at timestamp(0) without time zone,
    password character varying(255) NOT NULL,
    remember_token character varying(100),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    role character varying(32) DEFAULT 'sales'::character varying NOT NULL,
    role_label character varying(64) DEFAULT 'Sales'::character varying NOT NULL,
    department character varying(100) DEFAULT 'Operasional'::character varying NOT NULL,
    initials character varying(8) DEFAULT 'US'::character varying NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    failed_login_attempts smallint DEFAULT '0'::smallint NOT NULL,
    locked_until timestamp(0) without time zone,
    last_login_at timestamp(0) without time zone,
    two_factor_enabled boolean DEFAULT false NOT NULL
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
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
-- Name: v_outstanding_payments; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_outstanding_payments AS
 SELECT id,
    invoice_no,
    direction,
    party_name,
    warehouse_id,
    total_amount,
    paid_amount,
    (total_amount - paid_amount) AS remaining_amount,
    due_date,
    status
   FROM public.payments
  WHERE ((deleted_at IS NULL) AND ((status)::text <> 'paid'::text));


--
-- Name: warehouses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.warehouses (
    id character varying(32) NOT NULL,
    name character varying(120) NOT NULL,
    city character varying(80) NOT NULL,
    capacity_units integer DEFAULT 10000 NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: v_warehouse_stock_summary; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_warehouse_stock_summary AS
 SELECT w.id AS warehouse_id,
    w.name AS warehouse_name,
    w.city,
    w.capacity_units,
    count(p.id) AS sku_count,
    COALESCE(sum(p.stock_qty), (0)::bigint) AS total_units,
    COALESCE(sum(((p.stock_qty)::numeric * p.unit_price)), (0)::numeric) AS stock_value,
    sum(
        CASE
            WHEN (p.stock_qty <= p.min_stock) THEN 1
            ELSE 0
        END) AS low_stock_count
   FROM (public.warehouses w
     LEFT JOIN public.products p ON ((((p.warehouse_id)::text = (w.id)::text) AND (p.deleted_at IS NULL))))
  GROUP BY w.id, w.name, w.city, w.capacity_units;


--
-- Name: approval_comments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.approval_comments ALTER COLUMN id SET DEFAULT nextval('public.approval_comments_id_seq'::regclass);


--
-- Name: approval_requests id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.approval_requests ALTER COLUMN id SET DEFAULT nextval('public.approval_requests_id_seq'::regclass);


--
-- Name: audit_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs ALTER COLUMN id SET DEFAULT nextval('public.audit_logs_id_seq'::regclass);


--
-- Name: failed_jobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.failed_jobs ALTER COLUMN id SET DEFAULT nextval('public.failed_jobs_id_seq'::regclass);


--
-- Name: jobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobs ALTER COLUMN id SET DEFAULT nextval('public.jobs_id_seq'::regclass);


--
-- Name: migrations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations ALTER COLUMN id SET DEFAULT nextval('public.migrations_id_seq'::regclass);


--
-- Name: payments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments ALTER COLUMN id SET DEFAULT nextval('public.payments_id_seq'::regclass);


--
-- Name: personal_access_tokens id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.personal_access_tokens ALTER COLUMN id SET DEFAULT nextval('public.personal_access_tokens_id_seq'::regclass);


--
-- Name: products id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products ALTER COLUMN id SET DEFAULT nextval('public.products_id_seq'::regclass);


--
-- Name: stock_movements id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements ALTER COLUMN id SET DEFAULT nextval('public.stock_movements_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: approval_comments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.approval_comments (id, approval_request_id, user_id, comment, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: approval_requests; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.approval_requests (id, code, type, title, partner_name, warehouse_id, amount, units, status, notes, requested_by, submitted_at, approved_by, reviewed_at, review_note, created_at, updated_at, deleted_at) FROM stdin;
5	PO-202612-005	po	Pengadaan Deterjen & Pembersih Lantai	PT Wings Surya	cikarang	67300000.00	510	approved	\N	4	2026-12-11 01:59:01	2	2026-12-11 12:59:01	Disetujui sesuai anggaran.	2026-12-11 13:59:01	2026-12-11 13:59:01	\N
6	TRF-202612-006	transfer	Penyeimbangan Stok Biskuit Kaleng Surabaya	Hub Cikarang -> Surabaya	surabaya	41800000.00	310	approved	\N	3	2026-12-09 17:59:01	1	2026-12-11 12:59:01	Disetujui sesuai anggaran.	2026-12-11 13:59:01	2026-12-11 13:59:01	\N
7	PO-202612-007	po	Draft Pengadaan Saus & Kecap Manis	PT Unilever Indonesia Tbk	bandung	28900000.00	190	draft	\N	4	\N	\N	\N	\N	2026-12-11 13:59:01	2026-12-11 13:59:01	\N
8	RET-202612-008	retur	Klaim Retur Kedaluwarsa Batch B2	Minimarket Sejahtera	surabaya	5400000.00	30	rejected	\N	5	2026-12-11 07:59:01	2	2026-12-11 12:59:01	Bukti foto batch belum lengkap.	2026-12-11 13:59:01	2026-12-11 13:59:01	\N
4	RET-202612-004	retur	Retur Kemasan Rusak Pengiriman Medan	Toko Makmur Jaya Medan	medan	8750000.00	45	approved	\N	5	2026-12-11 11:59:01	2	2026-12-11 14:23:00	Disetujui melalui StockFlow Enterprise.	2026-12-11 13:59:01	2026-12-11 14:23:00	\N
3	TRF-202612-003	transfer	Relokasi Stok Minuman Kemasan ke Bandung	Hub Cikarang -> Bandung	bandung	34200000.00	280	rejected	\N	3	2026-12-11 06:59:01	2	2026-12-11 14:23:09	Ditolak saat peninjauan.	2026-12-11 13:59:01	2026-12-11 14:23:09	\N
2	PO-202612-002	po	Pengadaan Susu UHT & Nutrisi Balita	PT Sarihusada Generasi Mahardhika	surabaya	92400000.00	420	rejected	\N	4	2026-12-10 02:59:01	2	2026-12-11 14:23:26	Ditolak saat peninjauan.	2026-12-11 13:59:01	2026-12-11 14:23:26	\N
1	PO-202612-001	po	Restock Beras Premium & Minyak Goreng Q4	PT Indofood Sukses Makmur	cikarang	148500000.00	650	rejected	\N	4	2026-12-11 06:59:01	2	2026-12-11 14:23:28	Ditolak saat peninjauan.	2026-12-11 13:59:01	2026-12-11 14:23:28	\N
9	PO-202612-9T7UJ	po	TES	SNA	cikarang	25000000.00	100	pending_approval	\N	4	2026-12-13 13:58:52	\N	\N	\N	2026-12-13 13:58:52	2026-12-13 13:58:52	\N
10	PO-202612-8CWTI	po	TES	SNA	cikarang	25000000.00	100	pending_approval	\N	4	2026-12-13 13:58:52	\N	\N	\N	2026-12-13 13:58:52	2026-12-13 13:58:52	\N
11	RET-202612-009	retur	Klaim Retur Produk Susu Kemasan Penyok	Toko Grosir Sumber Rejeki	cikarang	6250000.00	35	approved	\N	5	2026-12-13 21:24:57	6	2026-12-13 14:26:01	Disetujui melalui StockFlow Enterprise.	2026-12-13 21:24:57	2026-12-13 14:26:01	\N
\.


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.audit_logs (id, sequence_no, actor_id, actor_email, actor_role, event_type, module, entity_type, entity_id, ip_address, user_agent, payload, prev_hash, record_hash, created_at) FROM stdin;
1	1	1	admin@stockflow.id	super_admin	system.seeded	audit	System	stockflow-enterprise	\N	\N	{"products": 120, "approvals": 11, "warehouses": 4}	0000000000000000000000000000000000000000000000000000000000000000	76ef22b5b1816edb913a9b3538bde1887492704c3cf66ee6d363827eac51e0d9	2026-12-13 14:31:25.736372
2	2	6	finance@stockflow.id	finance	payment.settled	pembayaran	Payment	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"status": "paid", "paid_now": 84500000, "direction": "receivable", "invoice_no": "INV-AR-2026-101", "total_paid": 124500000, "payment_method": "Transfer BCA"}	76ef22b5b1816edb913a9b3538bde1887492704c3cf66ee6d363827eac51e0d9	ad82d12ab4537fd71037f7b0ae9fe85cdde8387a968f1e32c14ae46559748a21	2026-12-13 14:32:48.467906
3	3	6	finance@stockflow.id	finance	report.executive.viewed	laporan	Report	executive	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	ad82d12ab4537fd71037f7b0ae9fe85cdde8387a968f1e32c14ae46559748a21	20cc2cc37b45d6432a2163ec91228016ba85f25ac2f3c3083c5fedd12298bbea	2026-12-13 14:32:52.280274
4	4	6	finance@stockflow.id	finance	auth.logout	auth	User	6	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	20cc2cc37b45d6432a2163ec91228016ba85f25ac2f3c3083c5fedd12298bbea	c89e3a48dd1f9b5c2c21503e0fe6268d7079af1303619f8a207cfba7655e045a	2026-12-13 14:32:56.966138
5	5	1	admin@stockflow.id	super_admin	auth.login.success	auth	User	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"role": "super_admin"}	c89e3a48dd1f9b5c2c21503e0fe6268d7079af1303619f8a207cfba7655e045a	775ac96a9c7b623c293f146649dd1431077034330ae69f38e5632f85df758c9b	2026-12-13 14:33:45.050071
6	6	\N	\N	\N	backup.created	backup	Backup	stockflow_pg_20261213_143733.sql	\N	\N	{"sha256": "0db1c5ce65f948e94b9751a638b90dccf28bb24536e2c02a1360d827231991fc", "filename": "stockflow_pg_20261213_143733.sql", "created_at": "2026-12-13T14:37:34+00:00", "size_bytes": 127871}	775ac96a9c7b623c293f146649dd1431077034330ae69f38e5632f85df758c9b	1cc33018e3622788d2b317856653ddd0a31e8027909065a8f731af06e8188eb3	2026-12-13 14:37:34.65881
7	7	1	admin@stockflow.id	super_admin	report.executive.viewed	laporan	Report	executive	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	1cc33018e3622788d2b317856653ddd0a31e8027909065a8f731af06e8188eb3	7ef21523596311c3958aa9f665bbc7a37a184a55d9d3d6dd4bb3b3ab5cdd04e7	2026-12-13 14:39:41.509583
8	8	1	admin@stockflow.id	super_admin	report.executive.viewed	laporan	Report	executive	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	7ef21523596311c3958aa9f665bbc7a37a184a55d9d3d6dd4bb3b3ab5cdd04e7	6086fcc1d150b55101fb3edfd43790e336745cb32fcf9dd9f487d63fbeb2113c	2026-12-13 14:43:40.398149
9	9	1	admin@stockflow.id	super_admin	auth.logout	auth	User	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	6086fcc1d150b55101fb3edfd43790e336745cb32fcf9dd9f487d63fbeb2113c	52f70dc82fa73c46b9bf8ac361efa8ccc8020e0d99be8f4a46dc2a93046c1431	2026-12-13 14:44:06.142584
10	10	1	admin@stockflow.id	super_admin	auth.login.success	auth	User	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"role": "super_admin"}	52f70dc82fa73c46b9bf8ac361efa8ccc8020e0d99be8f4a46dc2a93046c1431	e6f4f866e1e95875407431f4fe0fecd388d5318b7b30b3b6a6eb94f39055d9c7	2026-12-13 15:05:27.041754
11	11	1	admin@stockflow.id	super_admin	auth.logout	auth	User	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	e6f4f866e1e95875407431f4fe0fecd388d5318b7b30b3b6a6eb94f39055d9c7	709dd73e7b9bc3920c07adeeb439006113eb46d130a76b540f9e28883fe47c04	2026-12-13 15:05:41.957903
12	12	1	admin@stockflow.id	super_admin	auth.login.success	auth	User	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"role": "super_admin"}	709dd73e7b9bc3920c07adeeb439006113eb46d130a76b540f9e28883fe47c04	d19754b5ae9b4c670c6e6f71df00e1e3adc36f3e710474a786d57d9677c2e1cf	2026-12-13 15:09:48.759577
13	13	1	admin@stockflow.id	super_admin	ai.query	ai	AiAssistant	super_admin	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "postgresql-grounded", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "Bagaimana status antrean persetujuan?"}	d19754b5ae9b4c670c6e6f71df00e1e3adc36f3e710474a786d57d9677c2e1cf	dc2506d83acf2ac21d7d15f7c56dace97ab891798606a6bcdecc7fc2c764bb94	2026-12-13 15:10:05.38774
14	14	1	admin@stockflow.id	super_admin	ai.query	ai	AiAssistant	super_admin	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "postgresql-grounded", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "SKU apa saja yang stoknya menipis?"}	dc2506d83acf2ac21d7d15f7c56dace97ab891798606a6bcdecc7fc2c764bb94	7bf515b646313a3f7851db7cdae650986777e0b9c42a86f6402b952baa736fce	2026-12-13 15:10:13.87879
15	15	1	admin@stockflow.id	super_admin	ai.query	ai	AiAssistant	super_admin	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "postgresql-grounded", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "saya bisa menanyakan hal lain?"}	7bf515b646313a3f7851db7cdae650986777e0b9c42a86f6402b952baa736fce	028700dfacd0084251707a6b6dc488596b98a38f841d125f547f40fbf39e6699	2026-12-13 15:10:21.504375
16	16	1	admin@stockflow.id	super_admin	ai.query	ai	AiAssistant	super_admin	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "postgresql-grounded", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "saya mau tanya hal lain bisa?"}	028700dfacd0084251707a6b6dc488596b98a38f841d125f547f40fbf39e6699	e000baa16048c48c2568d11045375862eca1956afbea8bf3cba64d64952a262e	2026-12-13 15:15:48.35662
17	17	1	admin@stockflow.id	super_admin	ai.query	ai	AiAssistant	super_admin	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "saya mau bertanya yang lain"}	e000baa16048c48c2568d11045375862eca1956afbea8bf3cba64d64952a262e	2a7c74a552389d5db73dcd308c5bb6f5ef8eada5d2ef01e7ac55d9bbe378f6bc	2026-12-13 15:21:48.44245
18	18	1	admin@stockflow.id	super_admin	ai.query	ai	AiAssistant	super_admin	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "saya disini bertugas sebagai apa?"}	2a7c74a552389d5db73dcd308c5bb6f5ef8eada5d2ef01e7ac55d9bbe378f6bc	04bf5fff5e4af7d0a211fb2038f2dd91ebb4c7417736991a23a9a16e6a75a2e9	2026-12-13 15:22:05.371924
19	19	1	admin@stockflow.id	super_admin	ai.query	ai	AiAssistant	super_admin	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "SKU apa saja yang stoknya menipis?"}	04bf5fff5e4af7d0a211fb2038f2dd91ebb4c7417736991a23a9a16e6a75a2e9	531d93ee60507299493f61354d4b03d827a79e490bf18127f6325e52a1f2585d	2026-12-13 15:22:24.268697
20	20	1	admin@stockflow.id	super_admin	ai.query	ai	AiAssistant	super_admin	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "saya berarti bisa membuatkan akun ya?"}	531d93ee60507299493f61354d4b03d827a79e490bf18127f6325e52a1f2585d	ef470f73597c8026f4e8708c4ee4748e09ccc8a7a97e44757eef1c611945bb05	2026-12-13 15:22:45.15299
21	21	1	admin@stockflow.id	super_admin	ai.query	ai	AiAssistant	super_admin	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "oke"}	ef470f73597c8026f4e8708c4ee4748e09ccc8a7a97e44757eef1c611945bb05	99ab965496531b2ceec9aa51790b6b55b7b304c65e89ad25dac8ad5892953ab1	2026-12-13 15:22:52.946692
22	22	1	admin@stockflow.id	super_admin	auth.logout	auth	User	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	99ab965496531b2ceec9aa51790b6b55b7b304c65e89ad25dac8ad5892953ab1	81bb0d4bc738d402cc195699d77a190c35e0f5b7aa90d857beefacd7183bedbe	2026-12-13 15:22:59.604763
23	23	2	direktur@stockflow.id	owner	auth.login.success	auth	User	2	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"role": "owner"}	81bb0d4bc738d402cc195699d77a190c35e0f5b7aa90d857beefacd7183bedbe	023dba03d6defc3ed62c0513c4fb152949ca581b4f8261672fea1699ab0e9cf6	2026-12-13 15:23:06.002785
24	24	2	direktur@stockflow.id	owner	ai.query	ai	AiAssistant	owner	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "saya ingin bertanya, berapa omset tahun ini"}	023dba03d6defc3ed62c0513c4fb152949ca581b4f8261672fea1699ab0e9cf6	ad7b8ea7ae447a2a563d4e8c0419069971c5022a24835cef7b6dd6e91e8907c2	2026-12-13 15:23:27.738129
25	25	2	direktur@stockflow.id	owner	ai.query	ai	AiAssistant	owner	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "untung tahun ini?"}	ad7b8ea7ae447a2a563d4e8c0419069971c5022a24835cef7b6dd6e91e8907c2	95a128dd0e81cdb3802cffb09ab69da245101931a067a0ff5cfcb76582f35d24	2026-12-13 15:23:44.42795
26	26	2	direktur@stockflow.id	owner	ai.query	ai	AiAssistant	owner	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "lalu itu peran siapa?"}	95a128dd0e81cdb3802cffb09ab69da245101931a067a0ff5cfcb76582f35d24	d89b250274d826ae5788fedc5eb5fa65c4bc0715303676d2d22ac94c6937a41b	2026-12-13 15:23:57.003683
27	27	2	direktur@stockflow.id	owner	report.executive.viewed	laporan	Report	executive	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	d89b250274d826ae5788fedc5eb5fa65c4bc0715303676d2d22ac94c6937a41b	f91f7bc7510d1dd3e3196469c74f26049134e29386176cef9e3988658bb8b5a4	2026-12-13 15:24:11.781377
28	28	2	direktur@stockflow.id	owner	ai.query	ai	AiAssistant	owner	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "dibagian laporan itu untuk apa?"}	f91f7bc7510d1dd3e3196469c74f26049134e29386176cef9e3988658bb8b5a4	c7bd5bf6a2b3566d56eb931aacf04494493b14bba33e0a680ffc32a42219eea2	2026-12-13 15:24:27.051264
29	29	2	direktur@stockflow.id	owner	ai.query	ai	AiAssistant	owner	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "SKU apa saja yang stoknya menipis?"}	c7bd5bf6a2b3566d56eb931aacf04494493b14bba33e0a680ffc32a42219eea2	5278a87cbb10344a191bfddf1ead244889cd6e78f9121136545b6ece42648a4d	2026-12-13 15:25:13.715403
30	30	2	direktur@stockflow.id	owner	auth.logout	auth	User	2	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	5278a87cbb10344a191bfddf1ead244889cd6e78f9121136545b6ece42648a4d	24cbfe87eb7d18a2eef7974e43e1c1c26f877c125b1c972fff1e6f37fffa5361	2026-12-13 15:25:20.23611
31	31	3	gudang@stockflow.id	admin_gudang	auth.login.success	auth	User	3	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"role": "admin_gudang"}	24cbfe87eb7d18a2eef7974e43e1c1c26f877c125b1c972fff1e6f37fffa5361	b143a3bc631de46463d13defbc31ea75d413c45b286b350aed6173e46af3fc84	2026-12-13 15:25:30.73726
32	32	3	gudang@stockflow.id	admin_gudang	ai.query	ai	AiAssistant	admin_gudang	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals"], "question_preview": "saya disini sebagai siapa dan jobdesk saya apa"}	b143a3bc631de46463d13defbc31ea75d413c45b286b350aed6173e46af3fc84	696f2a86ec48b3065d9f585e1d7dedf7fd46494cf603eef500f592b31a390e6d	2026-12-13 15:25:50.24436
33	33	3	gudang@stockflow.id	admin_gudang	auth.logout	auth	User	3	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	696f2a86ec48b3065d9f585e1d7dedf7fd46494cf603eef500f592b31a390e6d	b3a199b288bbbea34177d28a876f2297e7ded61165b6675955fe2234d56664c0	2026-12-13 15:25:57.99126
34	34	4	purchasing@stockflow.id	purchasing	auth.login.success	auth	User	4	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"role": "purchasing"}	b3a199b288bbbea34177d28a876f2297e7ded61165b6675955fe2234d56664c0	4301cf1cb34fce75c2d8706af0fcb3bcc7634f9082dfb7e31edf497ce26f188d	2026-12-13 15:26:05.208778
35	35	4	purchasing@stockflow.id	purchasing	ai.query	ai	AiAssistant	purchasing	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "adakah hutang?"}	4301cf1cb34fce75c2d8706af0fcb3bcc7634f9082dfb7e31edf497ce26f188d	098bf9725d73da3f78c0cb44e5409fc447e737fabdbebc84cedeef817c2804ef	2026-12-13 15:26:20.237496
36	36	4	purchasing@stockflow.id	purchasing	ai.query	ai	AiAssistant	purchasing	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "kalau piutang?"}	098bf9725d73da3f78c0cb44e5409fc447e737fabdbebc84cedeef817c2804ef	bd32b25a0fe4b75593f99c87d1715fed96b619ddd9bdffba1abe1d5b99e614e6	2026-12-13 15:26:32.106903
37	37	4	purchasing@stockflow.id	purchasing	ai.query	ai	AiAssistant	purchasing	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "lalu tugas saya disini apa/"}	bd32b25a0fe4b75593f99c87d1715fed96b619ddd9bdffba1abe1d5b99e614e6	0f8cc4907ef5b56b63bc89a689aa4d840cece1ddf94e94856e79154c512b5fe0	2026-12-13 15:26:46.036254
38	38	4	purchasing@stockflow.id	purchasing	ai.query	ai	AiAssistant	purchasing	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "saya juga kan bisa order kan?"}	0f8cc4907ef5b56b63bc89a689aa4d840cece1ddf94e94856e79154c512b5fe0	35383cbdd845c772d0e67a1e2b3e9a07b4d362973d1c58cfe736c0574e1a0081	2026-12-13 15:27:12.760655
39	39	4	purchasing@stockflow.id	purchasing	ai.query	ai	AiAssistant	purchasing	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "saya bisa melakukan PURCHASING ORDER"}	35383cbdd845c772d0e67a1e2b3e9a07b4d362973d1c58cfe736c0574e1a0081	3cfe454c0061012058723f4ff466bb6d080df4672a52f4d911caa5ba42350867	2026-12-13 15:27:35.935791
40	40	4	purchasing@stockflow.id	purchasing	ai.query	ai	AiAssistant	purchasing	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "apakha saya bisa melakukan order?"}	3cfe454c0061012058723f4ff466bb6d080df4672a52f4d911caa5ba42350867	f4eac77a7e0b4e2f3d8f6d2fb3b2bc5cb5137bd14f4b5dceb5a77955f89f654d	2026-12-13 15:31:55.507124
41	41	4	purchasing@stockflow.id	purchasing	ai.query	ai	AiAssistant	purchasing	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "berarti saya hanya bisa melakukan PURCHASING ORDER saja/"}	f4eac77a7e0b4e2f3d8f6d2fb3b2bc5cb5137bd14f4b5dceb5a77955f89f654d	f124078498dd9c7e3f329a1a7538d9e9b5faeca34b7e868aa3b7533033989caf	2026-12-13 15:32:16.979195
42	42	4	purchasing@stockflow.id	purchasing	ai.query	ai	AiAssistant	purchasing	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "Bagaimana status antrean persetujuan?"}	f124078498dd9c7e3f329a1a7538d9e9b5faeca34b7e868aa3b7533033989caf	c9afff8fffbe901fe44f5e177734a19476e711478c3c1b605b98a202881b7095	2026-12-13 15:34:57.314409
43	43	4	purchasing@stockflow.id	purchasing	ai.query	ai	AiAssistant	purchasing	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "saya hanya bisa melakuka PURCHASIN ORDER saja ya?"}	c9afff8fffbe901fe44f5e177734a19476e711478c3c1b605b98a202881b7095	9a00bf1b16e4e4bc9fa4db9513206d9b745738db02f96b44901eca6a3ea97a25	2026-12-13 15:35:18.037443
44	44	4	purchasing@stockflow.id	purchasing	ai.query	ai	AiAssistant	purchasing	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "saya bisa melakukan pembayaran tidak?"}	9a00bf1b16e4e4bc9fa4db9513206d9b745738db02f96b44901eca6a3ea97a25	d8ae6f16f3f8cc836877da4d0286ace5c2e15d1c32ebd50a14ac6ba7c7f24bd3	2026-12-13 15:35:40.434545
45	45	4	purchasing@stockflow.id	purchasing	ai.query	ai	AiAssistant	purchasing	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "kalau membayar?"}	d8ae6f16f3f8cc836877da4d0286ace5c2e15d1c32ebd50a14ac6ba7c7f24bd3	539335fb99f27f15a6b10fbbc21722355de751ab6419d1261c84aebbda4a1806	2026-12-13 15:35:56.421645
46	46	4	purchasing@stockflow.id	purchasing	ai.query	ai	AiAssistant	purchasing	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "berarti intinya saya hanya bisa ORDER saja ya?"}	539335fb99f27f15a6b10fbbc21722355de751ab6419d1261c84aebbda4a1806	f5d571c6a408291e5a2a98c987eaa1764b7e0734833cb58c75fdc13c87318f94	2026-12-13 15:36:14.943626
47	47	4	purchasing@stockflow.id	purchasing	ai.query	ai	AiAssistant	purchasing	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "oke deh"}	f5d571c6a408291e5a2a98c987eaa1764b7e0734833cb58c75fdc13c87318f94	b229a5ff987ae76575f05e6498415480a68637096e389a5bc37239e4a28edb07	2026-12-13 15:36:24.443511
48	48	4	purchasing@stockflow.id	purchasing	auth.logout	auth	User	4	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	b229a5ff987ae76575f05e6498415480a68637096e389a5bc37239e4a28edb07	2249b67651e57a4eb530d12b32967bdfff8518afb9a3867e342badc9c92e3b7f	2026-12-13 15:36:33.157231
49	49	5	sales@stockflow.id	sales	auth.login.success	auth	User	5	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"role": "sales"}	2249b67651e57a4eb530d12b32967bdfff8518afb9a3867e342badc9c92e3b7f	b73a0da42116e218f767c9faf6eeb4ce671491369d38a1741111f55c352d2e08	2026-12-13 15:36:42.080891
50	50	5	sales@stockflow.id	sales	ai.query	ai	AiAssistant	sales	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "ada berapa yang retur?"}	b73a0da42116e218f767c9faf6eeb4ce671491369d38a1741111f55c352d2e08	15d3ef9e45ea554c2dd1bd1eb204444d8a636e0864483b22306eea84ca306e7b	2026-12-13 15:36:56.065942
51	51	5	sales@stockflow.id	sales	ai.query	ai	AiAssistant	sales	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "produk apa saja yang sudah menipis?"}	15d3ef9e45ea554c2dd1bd1eb204444d8a636e0864483b22306eea84ca306e7b	36fb21342a0db6220f417333ada467e751b722be13eb0754c42a1000da6ac084	2026-12-13 15:37:12.020989
52	52	5	sales@stockflow.id	sales	ai.query	ai	AiAssistant	sales	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "bagaimana analisis penjualan bulanan?"}	36fb21342a0db6220f417333ada467e751b722be13eb0754c42a1000da6ac084	ed6f70d40512c9bac80ad9bb5b6fc1ec17eaf670f659008845675d9331d8e103	2026-12-13 15:37:37.313735
53	53	5	sales@stockflow.id	sales	ai.query	ai	AiAssistant	sales	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "approvals"], "question_preview": "lalu tugas saya disini apa saja?"}	ed6f70d40512c9bac80ad9bb5b6fc1ec17eaf670f659008845675d9331d8e103	c057e93ce6e5118476cf7425d0902d1207816a81e05aa490c2d06c4195ced97a	2026-12-13 15:37:59.543928
54	54	5	sales@stockflow.id	sales	auth.logout	auth	User	5	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	c057e93ce6e5118476cf7425d0902d1207816a81e05aa490c2d06c4195ced97a	cf872a121989aa94fe1894c4e43ef0446f29cb3413110fd303abbb2620d484c4	2026-12-13 15:38:10.750169
55	55	6	finance@stockflow.id	finance	auth.login.success	auth	User	6	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"role": "finance"}	cf872a121989aa94fe1894c4e43ef0446f29cb3413110fd303abbb2620d484c4	3cf3048713f8a07c199eeee20daeae13300d8ef7a5bb6e599bde8b70bbc932d7	2026-12-13 15:38:18.490377
56	56	6	finance@stockflow.id	finance	ai.query	ai	AiAssistant	finance	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "approvals", "overdue_invoices"], "question_preview": "apakah saat ini untung atau rugi?"}	3cf3048713f8a07c199eeee20daeae13300d8ef7a5bb6e599bde8b70bbc932d7	ef85ee66beab677a32602656d6fc901efa1a0c41b85545bbc1fb3dcfbf789808	2026-12-13 15:38:36.84721
57	57	6	finance@stockflow.id	finance	ai.query	ai	AiAssistant	finance	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "approvals", "overdue_invoices"], "question_preview": "persetujuan apa saja yang sudah saya lakukan"}	ef85ee66beab677a32602656d6fc901efa1a0c41b85545bbc1fb3dcfbf789808	0dbac97c2948b624d73399a40d3c4fe376050ac570b46a5f556b2e90829a7202	2026-12-13 15:39:09.12715
58	58	6	finance@stockflow.id	finance	ai.query	ai	AiAssistant	finance	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "approvals", "overdue_invoices"], "question_preview": "persetujuan apa itu?"}	0dbac97c2948b624d73399a40d3c4fe376050ac570b46a5f556b2e90829a7202	2efeee325e1c9b7b7e2f64c2b9b48e576f5c8acf5b12bd887ea0848d3372ed13	2026-12-13 15:39:24.736697
59	59	6	finance@stockflow.id	finance	ai.query	ai	AiAssistant	finance	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "approvals", "overdue_invoices"], "question_preview": "ya yang d setujui apa?"}	2efeee325e1c9b7b7e2f64c2b9b48e576f5c8acf5b12bd887ea0848d3372ed13	3682f7a5ab45c1343291e214a3bea86bd96af3dd8441aef335cc4b2932d8644d	2026-12-13 15:39:46.615775
60	60	6	finance@stockflow.id	finance	ai.query	ai	AiAssistant	finance	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "approvals", "overdue_invoices"], "question_preview": "siapa pemohon yang sering mengajukan persetujuan?"}	3682f7a5ab45c1343291e214a3bea86bd96af3dd8441aef335cc4b2932d8644d	26196876dd2441cc1f65c4d03b6a1c6694e9b65b12afbba134e56afe192c89fe	2026-12-13 15:40:28.594897
61	61	6	finance@stockflow.id	finance	ai.query	ai	AiAssistant	finance	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "approvals", "overdue_invoices"], "question_preview": "pembayaran hutang kurang berapa lagi?"}	26196876dd2441cc1f65c4d03b6a1c6694e9b65b12afbba134e56afe192c89fe	e6f017e781fc9a35931896319ded92608aecbf99ab4ba21c90f962781e227a33	2026-12-13 15:41:00.078809
62	62	1	admin@stockflow.id	super_admin	auth.login.success	auth	User	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"role": "super_admin"}	e6f017e781fc9a35931896319ded92608aecbf99ab4ba21c90f962781e227a33	63032be5fd51b50d486e3e0fcb3252303e6b992c42ed63a13865d305e0316525	2026-12-14 04:56:59.272148
63	63	1	admin@stockflow.id	super_admin	auth.logout	auth	User	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	63032be5fd51b50d486e3e0fcb3252303e6b992c42ed63a13865d305e0316525	84eb597ab9440748a23087150a4448bb5421c17b399209d15f7d23e093778468	2026-12-14 04:57:12.55812
64	64	1	admin@stockflow.id	super_admin	auth.login.success	auth	User	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"role": "super_admin"}	84eb597ab9440748a23087150a4448bb5421c17b399209d15f7d23e093778468	5cc7d410f7250f5a81763298419e54d73b1cd36f19183d486fcded79a17ab8d1	2026-12-14 05:13:47.548818
65	65	1	admin@stockflow.id	super_admin	auth.logout	auth	User	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	5cc7d410f7250f5a81763298419e54d73b1cd36f19183d486fcded79a17ab8d1	2dada712ed9ac2f3b63610985052f0a7d397ab26769c6a7e11d3ce23a6018423	2026-12-14 05:14:07.029609
66	66	1	admin@stockflow.id	super_admin	auth.login.success	auth	User	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"role": "super_admin"}	2dada712ed9ac2f3b63610985052f0a7d397ab26769c6a7e11d3ce23a6018423	df64472af2efab7531821f09df5c34d2fa194c34ffbdfb43c6c7506126dd0efb	2026-12-14 05:14:12.8405
67	67	1	admin@stockflow.id	super_admin	ai.query	ai	AiAssistant	super_admin	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "SKU apa saja yang stoknya menipis?"}	df64472af2efab7531821f09df5c34d2fa194c34ffbdfb43c6c7506126dd0efb	1b70567b8cbf9994714fa2147b7fcdbe55ba10c4db46eadca8131446e4ace7cb	2026-12-14 05:14:25.176797
68	68	1	admin@stockflow.id	super_admin	ai.query	ai	AiAssistant	super_admin	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"engine": "gemini-3.5-flash-lite", "context_keys": ["role", "role_code", "allowed_modules", "approval_authority", "generated_at_utc", "total_active_sku", "total_stock_units", "low_stock_skus", "warehouses", "approvals", "overdue_invoices"], "question_preview": "tugas saya apa ya?"}	1b70567b8cbf9994714fa2147b7fcdbe55ba10c4db46eadca8131446e4ace7cb	8681b9ea80d9582f61e61204e635ab1c019b36cafb096a125f5bab903537ad25	2026-12-14 05:14:40.134837
69	69	1	admin@stockflow.id	super_admin	auth.logout	auth	User	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	8681b9ea80d9582f61e61204e635ab1c019b36cafb096a125f5bab903537ad25	e65df0c7b76aec75349f0400986cc218d4f8f41687397852b8447c130f6e0402	2026-12-14 05:14:53.414499
\.


--
-- Data for Name: cache; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cache (key, value, expiration) FROM stdin;
laravel-cache-5c785c036466adea360111aa28563bfd556b5fba	i:2;	1797225286
laravel-cache-ac3478d69a3c81fa62e60f5c3696165a4e5e6ac4:timer	i:1797176337;	1797176337
laravel-cache-ac3478d69a3c81fa62e60f5c3696165a4e5e6ac4	i:2;	1797176337
laravel-cache-dashboard_summary_cikarang	YToxNTp7czo5OiJ0b3RhbF9za3UiO2k6MzA7czoxMToidG90YWxfdW5pdHMiO2k6NDY4NjtzOjE3OiJ0b3RhbF9zdG9ja192YWx1ZSI7ZDoxMzI0MzM1MDAwO3M6MTU6Imxvd19zdG9ja19jb3VudCI7aTo0O3M6OToiYXBwcm92YWxzIjthOjQ6e3M6NToiZHJhZnQiO2k6MDtzOjE2OiJwZW5kaW5nX2FwcHJvdmFsIjtpOjI7czo4OiJhcHByb3ZlZCI7aToyO3M6ODoicmVqZWN0ZWQiO2k6MTt9czoxOToid2FyZWhvdXNlX2FwcHJvdmFscyI7YToyOntzOjE2OiJwZW5kaW5nX2FwcHJvdmFsIjtpOjA7czo4OiJhcHByb3ZlZCI7aToxO31zOjEyOiJwb19hcHByb3ZhbHMiO2E6Mjp7czoxNjoicGVuZGluZ19hcHByb3ZhbCI7aToyO3M6ODoiYXBwcm92ZWQiO2k6MTt9czoxNToicmV0dXJfYXBwcm92YWxzIjthOjI6e3M6MTY6InBlbmRpbmdfYXBwcm92YWwiO2k6MDtzOjg6ImFwcHJvdmVkIjtpOjE7fXM6MTk6InBheWFibGVfb3V0c3RhbmRpbmciO2Q6MTQ4NTAwMDAwO3M6MjI6InJlY2VpdmFibGVfb3V0c3RhbmRpbmciO2Q6MDtzOjE5OiJvdmVyZHVlX291dHN0YW5kaW5nIjtkOjA7czoxNToiYXVkaXRfbG9nX2NvdW50IjtpOjc7czoxMjoiYmFja3VwX2NvdW50IjtpOjI7czoxMDoid2FyZWhvdXNlcyI7TzozOToiSWxsdW1pbmF0ZVxEYXRhYmFzZVxFbG9xdWVudFxDb2xsZWN0aW9uIjoyOntzOjg6IgAqAGl0ZW1zIjthOjQ6e2k6MDtPOjIwOiJBcHBcTW9kZWxzXFdhcmVob3VzZSI6MzM6e3M6MTM6IgAqAGNvbm5lY3Rpb24iO3M6NToicGdzcWwiO3M6ODoiACoAdGFibGUiO3M6MTA6IndhcmVob3VzZXMiO3M6MTM6IgAqAHByaW1hcnlLZXkiO3M6MjoiaWQiO3M6MTA6IgAqAGtleVR5cGUiO3M6Njoic3RyaW5nIjtzOjEyOiJpbmNyZW1lbnRpbmciO2I6MDtzOjc6IgAqAHdpdGgiO2E6MDp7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	1797173070
laravel-cache-356a192b7913b04c54574d18c28d46e6395428ab	i:10;	1797225288
laravel-cache-c1dfd96eea8cc2b62785275bca38ac261256e278:timer	i:1797176486;	1797176486
laravel-cache-executive_report_summary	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	1797175511
laravel-cache-c1dfd96eea8cc2b62785275bca38ac261256e278	i:6;	1797176486
laravel-cache-1b6453892473a467d07372d45eb05abc2031647a:timer	i:1797176214;	1797176214
laravel-cache-da4b9237bacccdf19c0760cab7aec4a8359010b0:timer	i:1797175567;	1797175567
laravel-cache-da4b9237bacccdf19c0760cab7aec4a8359010b0	i:4;	1797175567
laravel-cache-77de68daecd823babbb58edb1c8e14d7106e83bb:timer	i:1797175591;	1797175591
laravel-cache-1b6453892473a467d07372d45eb05abc2031647a	i:6;	1797176214
laravel-cache-77de68daecd823babbb58edb1c8e14d7106e83bb	i:4;	1797175591
laravel-cache-5c785c036466adea360111aa28563bfd556b5fba:timer	i:1797225286;	1797225286
laravel-cache-356a192b7913b04c54574d18c28d46e6395428ab:timer	i:1797225288;	1797225288
laravel-cache-dashboard_summary_all	YToxNTp7czo5OiJ0b3RhbF9za3UiO2k6MTIwO3M6MTE6InRvdGFsX3VuaXRzIjtpOjE5MDY4O3M6MTc6InRvdGFsX3N0b2NrX3ZhbHVlIjtkOjU0NjIzMzAwMDA7czoxNToibG93X3N0b2NrX2NvdW50IjtpOjE3O3M6OToiYXBwcm92YWxzIjthOjQ6e3M6NToiZHJhZnQiO2k6MTtzOjE2OiJwZW5kaW5nX2FwcHJvdmFsIjtpOjI7czo4OiJhcHByb3ZlZCI7aTo0O3M6ODoicmVqZWN0ZWQiO2k6NDt9czoxOToid2FyZWhvdXNlX2FwcHJvdmFscyI7YToyOntzOjE2OiJwZW5kaW5nX2FwcHJvdmFsIjtpOjA7czo4OiJhcHByb3ZlZCI7aTozO31zOjEyOiJwb19hcHByb3ZhbHMiO2E6Mjp7czoxNjoicGVuZGluZ19hcHByb3ZhbCI7aToyO3M6ODoiYXBwcm92ZWQiO2k6MTt9czoxNToicmV0dXJfYXBwcm92YWxzIjthOjI6e3M6MTY6InBlbmRpbmdfYXBwcm92YWwiO2k6MDtzOjg6ImFwcHJvdmVkIjtpOjI7fXM6MTk6InBheWFibGVfb3V0c3RhbmRpbmciO2Q6MjUwNDAwMDAwO3M6MjI6InJlY2VpdmFibGVfb3V0c3RhbmRpbmciO2Q6NjM4MDAwMDA7czoxOToib3ZlcmR1ZV9vdXRzdGFuZGluZyI7ZDo3MjQwMDAwMDtzOjE1OiJhdWRpdF9sb2dfY291bnQiO2k6NjQ7czoxMjoiYmFja3VwX2NvdW50IjtpOjI7czoxMDoid2FyZWhvdXNlcyI7TzozOToiSWxsdW1pbmF0ZVxEYXRhYmFzZVxFbG9xdWVudFxDb2xsZWN0aW9uIjoyOntzOjg6IgAqAGl0ZW1zIjthOjQ6e2k6MDtPOjIwOiJBcHBcTW9kZWxzXFdhcmVob3VzZSI6MzM6e3M6MTM6IgAqAGNvbm5lY3Rpb24iO3M6NToicGdzcWwiO3M6ODoiACoAdGFibGUiO3M6MTA6IndhcmVob3VzZXMiO3M6MTM6IgAqAHByaW1hcnlLZXkiO3M6MjoiaWQiO3M6MTA6IgAqAGtleVR5cGUiO3M6Njoic3RyaW5nIjtzOjEyOiJpbmNyZW1lbnRpbmciO2I6MDtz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	1797225289
\.


--
-- Data for Name: cache_locks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cache_locks (key, owner, expiration) FROM stdin;
\.


--
-- Data for Name: failed_jobs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.failed_jobs (id, uuid, connection, queue, payload, exception, failed_at) FROM stdin;
\.


--
-- Data for Name: job_batches; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.job_batches (id, name, total_jobs, pending_jobs, failed_jobs, failed_job_ids, options, cancelled_at, created_at, finished_at) FROM stdin;
\.


--
-- Data for Name: jobs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.jobs (id, queue, payload, attempts, reserved_at, available_at, created_at) FROM stdin;
\.


--
-- Data for Name: migrations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.migrations (id, migration, batch) FROM stdin;
1	0001_01_01_000000_create_users_table	1
2	0001_01_01_000001_create_cache_table	1
3	0001_01_01_000002_create_jobs_table	1
4	2026_12_11_135623_create_personal_access_tokens_table	1
5	2026_12_11_140001_add_enterprise_fields_to_users_table	2
6	2026_12_11_140002_create_warehouses_and_products_tables	2
7	2026_12_11_140003_create_approval_requests_table	2
8	2026_12_11_140004_create_audit_logs_table	2
9	2026_12_11_150001_create_payments_table	3
10	2026_12_13_140001_create_stock_movements_table	4
11	2026_12_13_150001_add_database_logic_to_postgresql	5
12	2026_12_14_120001_add_stored_procedure_and_comments	6
13	2026_12_14_130001_add_two_factor_to_users	7
\.


--
-- Data for Name: password_reset_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.password_reset_tokens (email, token, created_at) FROM stdin;
\.


--
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payments (id, invoice_no, direction, party_name, warehouse_id, total_amount, paid_amount, due_date, status, payment_method, paid_at, created_at, updated_at, deleted_at) FROM stdin;
3	INV-AR-2026-103	receivable	Koperasi Niaga Bandung	bandung	54000000.00	54000000.00	2026-12-09	paid	Virtual Account Mandiri	2026-12-10 14:13:49	2026-12-11 14:13:49	2026-12-11 14:13:49	\N
4	INV-AR-2026-104	receivable	Toko Makmur Jaya Medan	medan	63800000.00	0.00	2026-12-25	unpaid	\N	\N	2026-12-11 14:13:49	2026-12-11 14:13:49	\N
5	INV-AP-2026-201	payable	PT Indofood Sukses Makmur	cikarang	148500000.00	0.00	2026-12-18	unpaid	\N	\N	2026-12-11 14:13:49	2026-12-11 14:13:49	\N
6	INV-AP-2026-202	payable	PT Unilever Indonesia Tbk	cikarang	91000000.00	91000000.00	2026-12-06	paid	RTGS Bank Mandiri	2026-12-10 14:13:49	2026-12-11 14:13:49	2026-12-11 14:13:49	\N
7	INV-AP-2026-203	payable	PT Sarihusada Generasi Mahardhika	surabaya	72400000.00	0.00	2026-12-09	overdue	\N	\N	2026-12-11 14:13:49	2026-12-11 14:13:49	\N
8	INV-AP-2026-204	payable	PT Wings Surya	bandung	49500000.00	20000000.00	2026-12-23	partial	Transfer BNI	\N	2026-12-11 14:13:49	2026-12-11 14:13:49	\N
2	INV-AR-2026-102	receivable	Minimarket Sejahtera Surabaya	surabaya	86200000.00	86200000.00	2026-12-07	paid	Transfer Bank	2026-12-13 14:17:13	2026-12-11 14:13:49	2026-12-13 14:17:13	\N
1	INV-AR-2026-101	receivable	Toko Grosir Sumber Rejeki	cikarang	124500000.00	124500000.00	2026-12-21	paid	Transfer BCA	2026-12-13 14:32:48	2026-12-11 14:13:49	2026-12-13 14:32:48	\N
\.


--
-- Data for Name: personal_access_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.personal_access_tokens (id, tokenable_type, tokenable_id, name, token, abilities, last_used_at, expires_at, created_at, updated_at) FROM stdin;
16	App\\Models\\User	6	stockflow-web	ac92cafbe84e65a8cb3d5c40de4e64d8145b2e0531d15b28571000500256cc1c	["role:finance"]	2026-12-13 15:40:58	2026-12-14 03:38:18	2026-12-13 15:38:18	2026-12-13 15:40:58
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.products (id, sku, name, category, warehouse_id, stock_qty, min_stock, unit, unit_price, supplier_name, created_at, updated_at, deleted_at) FROM stdin;
1	SKU-0001	Sembako & Bahan Pokok Varian 001	Sembako & Bahan Pokok	cikarang	77	30	Karton	97500.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
2	SKU-0002	Minuman Kemasan Varian 002	Minuman Kemasan	surabaya	99	35	Karton	110000.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
3	SKU-0003	Makanan Ringan Varian 003	Makanan Ringan	bandung	121	40	Sak	122500.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
4	SKU-0004	Perawatan Rumah Tangga Varian 004	Perawatan Rumah Tangga	medan	143	45	Karton	135000.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
5	SKU-0005	Produk Susu & Nutrisi Varian 005	Produk Susu & Nutrisi	cikarang	165	50	Karton	147500.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
6	SKU-0006	Bumbu & Saus Varian 006	Bumbu & Saus	surabaya	187	55	Sak	160000.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
7	SKU-0007	Sembako & Bahan Pokok Varian 007	Sembako & Bahan Pokok	bandung	45	60	Karton	172500.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
8	SKU-0008	Minuman Kemasan Varian 008	Minuman Kemasan	medan	191	25	Karton	185000.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
9	SKU-0009	Makanan Ringan Varian 009	Makanan Ringan	cikarang	213	30	Sak	197500.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
10	SKU-0010	Perawatan Rumah Tangga Varian 010	Perawatan Rumah Tangga	surabaya	235	35	Karton	210000.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
11	SKU-0011	Produk Susu & Nutrisi Varian 011	Produk Susu & Nutrisi	bandung	257	40	Karton	222500.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
12	SKU-0012	Bumbu & Saus Varian 012	Bumbu & Saus	medan	279	45	Sak	235000.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
13	SKU-0013	Sembako & Bahan Pokok Varian 013	Sembako & Bahan Pokok	cikarang	301	50	Karton	247500.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
14	SKU-0014	Minuman Kemasan Varian 014	Minuman Kemasan	surabaya	40	55	Karton	260000.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
15	SKU-0015	Makanan Ringan Varian 015	Makanan Ringan	bandung	105	60	Sak	272500.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
16	SKU-0016	Perawatan Rumah Tangga Varian 016	Perawatan Rumah Tangga	medan	87	25	Karton	285000.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
17	SKU-0017	Produk Susu & Nutrisi Varian 017	Produk Susu & Nutrisi	cikarang	109	30	Karton	297500.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
18	SKU-0018	Bumbu & Saus Varian 018	Bumbu & Saus	surabaya	131	35	Sak	310000.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
19	SKU-0019	Sembako & Bahan Pokok Varian 019	Sembako & Bahan Pokok	bandung	153	40	Karton	322500.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
20	SKU-0020	Minuman Kemasan Varian 020	Minuman Kemasan	medan	175	45	Karton	335000.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
21	SKU-0021	Makanan Ringan Varian 021	Makanan Ringan	cikarang	35	50	Sak	347500.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
22	SKU-0022	Perawatan Rumah Tangga Varian 022	Perawatan Rumah Tangga	surabaya	219	55	Karton	360000.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
23	SKU-0023	Produk Susu & Nutrisi Varian 023	Produk Susu & Nutrisi	bandung	241	60	Karton	372500.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
24	SKU-0024	Bumbu & Saus Varian 024	Bumbu & Saus	medan	223	25	Sak	385000.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
25	SKU-0025	Sembako & Bahan Pokok Varian 025	Sembako & Bahan Pokok	cikarang	245	30	Karton	397500.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
26	SKU-0026	Minuman Kemasan Varian 026	Minuman Kemasan	surabaya	267	35	Karton	410000.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
27	SKU-0027	Makanan Ringan Varian 027	Makanan Ringan	bandung	289	40	Sak	422500.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
28	SKU-0028	Perawatan Rumah Tangga Varian 028	Perawatan Rumah Tangga	medan	30	45	Karton	435000.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
29	SKU-0029	Produk Susu & Nutrisi Varian 029	Produk Susu & Nutrisi	cikarang	93	50	Karton	447500.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
30	SKU-0030	Bumbu & Saus Varian 030	Bumbu & Saus	surabaya	115	55	Sak	460000.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
31	SKU-0031	Sembako & Bahan Pokok Varian 031	Sembako & Bahan Pokok	bandung	137	60	Karton	472500.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
32	SKU-0032	Minuman Kemasan Varian 032	Minuman Kemasan	medan	119	25	Karton	485000.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
33	SKU-0033	Makanan Ringan Varian 033	Makanan Ringan	cikarang	141	30	Sak	497500.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
34	SKU-0034	Perawatan Rumah Tangga Varian 034	Perawatan Rumah Tangga	surabaya	163	35	Karton	510000.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
35	SKU-0035	Produk Susu & Nutrisi Varian 035	Produk Susu & Nutrisi	bandung	25	40	Karton	522500.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
36	SKU-0036	Bumbu & Saus Varian 036	Bumbu & Saus	medan	207	45	Sak	85000.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
37	SKU-0037	Sembako & Bahan Pokok Varian 037	Sembako & Bahan Pokok	cikarang	229	50	Karton	97500.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
38	SKU-0038	Minuman Kemasan Varian 038	Minuman Kemasan	surabaya	251	55	Karton	110000.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
39	SKU-0039	Makanan Ringan Varian 039	Makanan Ringan	bandung	273	60	Sak	122500.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
40	SKU-0040	Perawatan Rumah Tangga Varian 040	Perawatan Rumah Tangga	medan	255	25	Karton	135000.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
41	SKU-0041	Produk Susu & Nutrisi Varian 041	Produk Susu & Nutrisi	cikarang	277	30	Karton	147500.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
42	SKU-0042	Bumbu & Saus Varian 042	Bumbu & Saus	surabaya	20	35	Sak	160000.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
43	SKU-0043	Sembako & Bahan Pokok Varian 043	Sembako & Bahan Pokok	bandung	81	40	Karton	172500.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
44	SKU-0044	Minuman Kemasan Varian 044	Minuman Kemasan	medan	103	45	Karton	185000.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
45	SKU-0045	Makanan Ringan Varian 045	Makanan Ringan	cikarang	125	50	Sak	197500.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
46	SKU-0046	Perawatan Rumah Tangga Varian 046	Perawatan Rumah Tangga	surabaya	147	55	Karton	210000.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
47	SKU-0047	Produk Susu & Nutrisi Varian 047	Produk Susu & Nutrisi	bandung	169	60	Karton	222500.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
48	SKU-0048	Bumbu & Saus Varian 048	Bumbu & Saus	medan	151	25	Sak	235000.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
49	SKU-0049	Sembako & Bahan Pokok Varian 049	Sembako & Bahan Pokok	cikarang	15	30	Karton	247500.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
50	SKU-0050	Minuman Kemasan Varian 050	Minuman Kemasan	surabaya	195	35	Karton	260000.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
51	SKU-0051	Makanan Ringan Varian 051	Makanan Ringan	bandung	217	40	Sak	272500.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
52	SKU-0052	Perawatan Rumah Tangga Varian 052	Perawatan Rumah Tangga	medan	239	45	Karton	285000.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
53	SKU-0053	Produk Susu & Nutrisi Varian 053	Produk Susu & Nutrisi	cikarang	261	50	Karton	297500.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
54	SKU-0054	Bumbu & Saus Varian 054	Bumbu & Saus	surabaya	283	55	Sak	310000.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
55	SKU-0055	Sembako & Bahan Pokok Varian 055	Sembako & Bahan Pokok	bandung	305	60	Karton	322500.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
56	SKU-0056	Minuman Kemasan Varian 056	Minuman Kemasan	medan	10	25	Karton	335000.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
57	SKU-0057	Makanan Ringan Varian 057	Makanan Ringan	cikarang	69	30	Sak	347500.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
58	SKU-0058	Perawatan Rumah Tangga Varian 058	Perawatan Rumah Tangga	surabaya	91	35	Karton	360000.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
59	SKU-0059	Produk Susu & Nutrisi Varian 059	Produk Susu & Nutrisi	bandung	113	40	Karton	372500.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
60	SKU-0060	Bumbu & Saus Varian 060	Bumbu & Saus	medan	135	45	Sak	385000.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
61	SKU-0061	Sembako & Bahan Pokok Varian 061	Sembako & Bahan Pokok	cikarang	157	50	Karton	397500.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
62	SKU-0062	Minuman Kemasan Varian 062	Minuman Kemasan	surabaya	179	55	Karton	410000.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
63	SKU-0063	Makanan Ringan Varian 063	Makanan Ringan	bandung	45	60	Sak	422500.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
64	SKU-0064	Perawatan Rumah Tangga Varian 064	Perawatan Rumah Tangga	medan	183	25	Karton	435000.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
65	SKU-0065	Produk Susu & Nutrisi Varian 065	Produk Susu & Nutrisi	cikarang	205	30	Karton	447500.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
66	SKU-0066	Bumbu & Saus Varian 066	Bumbu & Saus	surabaya	227	35	Sak	460000.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
67	SKU-0067	Sembako & Bahan Pokok Varian 067	Sembako & Bahan Pokok	bandung	249	40	Karton	472500.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
68	SKU-0068	Minuman Kemasan Varian 068	Minuman Kemasan	medan	271	45	Karton	485000.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
69	SKU-0069	Makanan Ringan Varian 069	Makanan Ringan	cikarang	293	50	Sak	497500.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
70	SKU-0070	Perawatan Rumah Tangga Varian 070	Perawatan Rumah Tangga	surabaya	40	55	Karton	510000.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
71	SKU-0071	Produk Susu & Nutrisi Varian 071	Produk Susu & Nutrisi	bandung	97	60	Karton	522500.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
72	SKU-0072	Bumbu & Saus Varian 072	Bumbu & Saus	medan	79	25	Sak	85000.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
73	SKU-0073	Sembako & Bahan Pokok Varian 073	Sembako & Bahan Pokok	cikarang	101	30	Karton	97500.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
74	SKU-0074	Minuman Kemasan Varian 074	Minuman Kemasan	surabaya	123	35	Karton	110000.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
75	SKU-0075	Makanan Ringan Varian 075	Makanan Ringan	bandung	145	40	Sak	122500.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
76	SKU-0076	Perawatan Rumah Tangga Varian 076	Perawatan Rumah Tangga	medan	167	45	Karton	135000.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
77	SKU-0077	Produk Susu & Nutrisi Varian 077	Produk Susu & Nutrisi	cikarang	35	50	Karton	147500.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
78	SKU-0078	Bumbu & Saus Varian 078	Bumbu & Saus	surabaya	211	55	Sak	160000.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
79	SKU-0079	Sembako & Bahan Pokok Varian 079	Sembako & Bahan Pokok	bandung	233	60	Karton	172500.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
80	SKU-0080	Minuman Kemasan Varian 080	Minuman Kemasan	medan	215	25	Karton	185000.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
81	SKU-0081	Makanan Ringan Varian 081	Makanan Ringan	cikarang	237	30	Sak	197500.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
82	SKU-0082	Perawatan Rumah Tangga Varian 082	Perawatan Rumah Tangga	surabaya	259	35	Karton	210000.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
83	SKU-0083	Produk Susu & Nutrisi Varian 083	Produk Susu & Nutrisi	bandung	281	40	Karton	222500.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
84	SKU-0084	Bumbu & Saus Varian 084	Bumbu & Saus	medan	30	45	Sak	235000.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
85	SKU-0085	Sembako & Bahan Pokok Varian 085	Sembako & Bahan Pokok	cikarang	85	50	Karton	247500.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
86	SKU-0086	Minuman Kemasan Varian 086	Minuman Kemasan	surabaya	107	55	Karton	260000.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
87	SKU-0087	Makanan Ringan Varian 087	Makanan Ringan	bandung	129	60	Sak	272500.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
88	SKU-0088	Perawatan Rumah Tangga Varian 088	Perawatan Rumah Tangga	medan	111	25	Karton	285000.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
89	SKU-0089	Produk Susu & Nutrisi Varian 089	Produk Susu & Nutrisi	cikarang	133	30	Karton	297500.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
90	SKU-0090	Bumbu & Saus Varian 090	Bumbu & Saus	surabaya	155	35	Sak	310000.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
91	SKU-0091	Sembako & Bahan Pokok Varian 091	Sembako & Bahan Pokok	bandung	25	40	Karton	322500.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
92	SKU-0092	Minuman Kemasan Varian 092	Minuman Kemasan	medan	199	45	Karton	335000.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
93	SKU-0093	Makanan Ringan Varian 093	Makanan Ringan	cikarang	221	50	Sak	347500.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
94	SKU-0094	Perawatan Rumah Tangga Varian 094	Perawatan Rumah Tangga	surabaya	243	55	Karton	360000.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
95	SKU-0095	Produk Susu & Nutrisi Varian 095	Produk Susu & Nutrisi	bandung	265	60	Karton	372500.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
96	SKU-0096	Bumbu & Saus Varian 096	Bumbu & Saus	medan	247	25	Sak	385000.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
97	SKU-0097	Sembako & Bahan Pokok Varian 097	Sembako & Bahan Pokok	cikarang	269	30	Karton	397500.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
98	SKU-0098	Minuman Kemasan Varian 098	Minuman Kemasan	surabaya	20	35	Karton	410000.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
99	SKU-0099	Makanan Ringan Varian 099	Makanan Ringan	bandung	73	40	Sak	422500.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
100	SKU-0100	Perawatan Rumah Tangga Varian 100	Perawatan Rumah Tangga	medan	95	45	Karton	435000.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
101	SKU-0101	Produk Susu & Nutrisi Varian 101	Produk Susu & Nutrisi	cikarang	117	50	Karton	447500.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
102	SKU-0102	Bumbu & Saus Varian 102	Bumbu & Saus	surabaya	139	55	Sak	460000.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
103	SKU-0103	Sembako & Bahan Pokok Varian 103	Sembako & Bahan Pokok	bandung	161	60	Karton	472500.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
104	SKU-0104	Minuman Kemasan Varian 104	Minuman Kemasan	medan	143	25	Karton	485000.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
105	SKU-0105	Makanan Ringan Varian 105	Makanan Ringan	cikarang	15	30	Sak	497500.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
106	SKU-0106	Perawatan Rumah Tangga Varian 106	Perawatan Rumah Tangga	surabaya	187	35	Karton	510000.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
107	SKU-0107	Produk Susu & Nutrisi Varian 107	Produk Susu & Nutrisi	bandung	209	40	Karton	522500.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
108	SKU-0108	Bumbu & Saus Varian 108	Bumbu & Saus	medan	231	45	Sak	85000.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
109	SKU-0109	Sembako & Bahan Pokok Varian 109	Sembako & Bahan Pokok	cikarang	253	50	Karton	97500.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
110	SKU-0110	Minuman Kemasan Varian 110	Minuman Kemasan	surabaya	275	55	Karton	110000.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
111	SKU-0111	Makanan Ringan Varian 111	Makanan Ringan	bandung	297	60	Sak	122500.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
112	SKU-0112	Perawatan Rumah Tangga Varian 112	Perawatan Rumah Tangga	medan	10	25	Karton	135000.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
113	SKU-0113	Produk Susu & Nutrisi Varian 113	Produk Susu & Nutrisi	cikarang	61	30	Karton	147500.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
114	SKU-0114	Bumbu & Saus Varian 114	Bumbu & Saus	surabaya	83	35	Sak	160000.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
115	SKU-0115	Sembako & Bahan Pokok Varian 115	Sembako & Bahan Pokok	bandung	105	40	Karton	172500.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
116	SKU-0116	Minuman Kemasan Varian 116	Minuman Kemasan	medan	127	45	Karton	185000.00	PT Indofood Sukses Makmur	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
117	SKU-0117	Makanan Ringan Varian 117	Makanan Ringan	cikarang	149	50	Sak	197500.00	PT Unilever Indonesia Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
118	SKU-0118	Perawatan Rumah Tangga Varian 118	Perawatan Rumah Tangga	surabaya	171	55	Karton	210000.00	PT Mayora Indah Tbk	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
119	SKU-0119	Produk Susu & Nutrisi Varian 119	Produk Susu & Nutrisi	bandung	45	60	Karton	222500.00	PT Wings Surya	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
120	SKU-0120	Bumbu & Saus Varian 120	Bumbu & Saus	medan	175	25	Sak	235000.00	PT Sarihusada Generasi Mahardhika	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
\.


--
-- Data for Name: sessions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.sessions (id, user_id, ip_address, user_agent, payload, last_activity) FROM stdin;
ynuscO4PfSgbCs4WVsOOoJjeCxPTJJp81Wxe8vZv	\N	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	YTozOntzOjY6Il90b2tlbiI7czo0MDoib3lXUlpndUQwa1pSMkl4ZmhKdFBNRVc3Qk9DdjYwN01ENDkxVVc3WiI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjE6Imh0dHA6Ly8xMjcuMC4wLjE6ODAwMCI7czo1OiJyb3V0ZSI7Tjt9czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319fQ==	1796997811
\.


--
-- Data for Name: stock_movements; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.stock_movements (id, reference_no, movement_type, product_id, warehouse_id, qty_before, qty_change, qty_after, notes, recorded_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, name, email, email_verified_at, password, remember_token, created_at, updated_at, role, role_label, department, initials, is_active, failed_login_attempts, locked_until, last_login_at, two_factor_enabled) FROM stdin;
1	Raka Pratama	admin@stockflow.id	\N	$2y$12$8tY7lbd.XdzKSqlKAnNuNO45bxooKLFLNm9/I2dm/J4QZaG39KJPa	\N	2026-12-11 13:59:00	2026-12-14 05:14:12	super_admin	Super Admin	Sistem & Operasional TI	RP	t	0	\N	2026-12-14 05:14:12	f
2	Hendra Wijaya	direktur@stockflow.id	\N	$2y$12$8tY7lbd.XdzKSqlKAnNuNO45bxooKLFLNm9/I2dm/J4QZaG39KJPa	\N	2026-12-11 13:59:00	2026-12-13 15:23:05	owner	Owner / Director	Direksi Eksekutif	HW	t	0	\N	2026-12-13 15:23:05	f
3	Budi Santoso	gudang@stockflow.id	\N	$2y$12$8tY7lbd.XdzKSqlKAnNuNO45bxooKLFLNm9/I2dm/J4QZaG39KJPa	\N	2026-12-11 13:59:00	2026-12-13 15:25:30	admin_gudang	Admin Gudang	Logistik & Pergudangan	BS	t	0	\N	2026-12-13 15:25:30	f
4	Siti Rahmawati	purchasing@stockflow.id	\N	$2y$12$8tY7lbd.XdzKSqlKAnNuNO45bxooKLFLNm9/I2dm/J4QZaG39KJPa	\N	2026-12-11 13:59:00	2026-12-13 15:26:05	purchasing	Purchasing	Pengadaan & Relasi Supplier	SR	t	0	\N	2026-12-13 15:26:05	f
5	Dimas Kusuma	sales@stockflow.id	\N	$2y$12$8tY7lbd.XdzKSqlKAnNuNO45bxooKLFLNm9/I2dm/J4QZaG39KJPa	\N	2026-12-11 13:59:00	2026-12-13 15:36:42	sales	Sales	Penjualan Grosir & B2B	DK	t	0	\N	2026-12-13 15:36:42	f
6	Ratna Dewi	finance@stockflow.id	\N	$2y$12$8tY7lbd.XdzKSqlKAnNuNO45bxooKLFLNm9/I2dm/J4QZaG39KJPa	\N	2026-12-11 13:59:00	2026-12-13 15:38:18	finance	Finance	Keuangan & Akuntansi	RD	t	0	\N	2026-12-13 15:38:18	f
\.


--
-- Data for Name: warehouses; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.warehouses (id, name, city, capacity_units, created_at, updated_at) FROM stdin;
cikarang	Gudang Pusat Cikarang	Bekasi	60000	2026-12-11 13:59:00	2026-12-11 13:59:00
surabaya	Gudang Regional Surabaya	Surabaya	45000	2026-12-11 13:59:00	2026-12-11 13:59:00
bandung	Gudang Cabang Bandung	Bandung	30000	2026-12-11 13:59:00	2026-12-11 13:59:00
medan	Gudang Cabang Medan	Medan	25000	2026-12-11 13:59:00	2026-12-11 13:59:00
\.


--
-- Name: approval_comments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.approval_comments_id_seq', 1, false);


--
-- Name: approval_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.approval_requests_id_seq', 11, true);


--
-- Name: audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.audit_logs_id_seq', 69, true);


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.failed_jobs_id_seq', 1, false);


--
-- Name: jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.jobs_id_seq', 1, false);


--
-- Name: migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.migrations_id_seq', 13, true);


--
-- Name: payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.payments_id_seq', 8, true);


--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.personal_access_tokens_id_seq', 19, true);


--
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.products_id_seq', 120, true);


--
-- Name: stock_movements_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.stock_movements_id_seq', 1, false);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 6, true);


--
-- Name: approval_comments approval_comments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.approval_comments
    ADD CONSTRAINT approval_comments_pkey PRIMARY KEY (id);


--
-- Name: approval_requests approval_requests_code_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.approval_requests
    ADD CONSTRAINT approval_requests_code_unique UNIQUE (code);


--
-- Name: approval_requests approval_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.approval_requests
    ADD CONSTRAINT approval_requests_pkey PRIMARY KEY (id);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: audit_logs audit_logs_record_hash_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_record_hash_unique UNIQUE (record_hash);


--
-- Name: audit_logs audit_logs_sequence_no_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_sequence_no_unique UNIQUE (sequence_no);


--
-- Name: cache_locks cache_locks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache_locks
    ADD CONSTRAINT cache_locks_pkey PRIMARY KEY (key);


--
-- Name: cache cache_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache
    ADD CONSTRAINT cache_pkey PRIMARY KEY (key);


--
-- Name: failed_jobs failed_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_pkey PRIMARY KEY (id);


--
-- Name: failed_jobs failed_jobs_uuid_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_uuid_unique UNIQUE (uuid);


--
-- Name: job_batches job_batches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_batches
    ADD CONSTRAINT job_batches_pkey PRIMARY KEY (id);


--
-- Name: jobs jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (id);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (email);


--
-- Name: payments payments_invoice_no_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_invoice_no_unique UNIQUE (invoice_no);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- Name: personal_access_tokens personal_access_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_pkey PRIMARY KEY (id);


--
-- Name: personal_access_tokens personal_access_tokens_token_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_token_unique UNIQUE (token);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: products products_sku_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_sku_unique UNIQUE (sku);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: stock_movements stock_movements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_pkey PRIMARY KEY (id);


--
-- Name: stock_movements stock_movements_reference_no_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_reference_no_unique UNIQUE (reference_no);


--
-- Name: users users_email_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_unique UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: warehouses warehouses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.warehouses
    ADD CONSTRAINT warehouses_pkey PRIMARY KEY (id);


--
-- Name: approval_comments_approval_request_id_created_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX approval_comments_approval_request_id_created_at_index ON public.approval_comments USING btree (approval_request_id, created_at);


--
-- Name: approval_requests_requested_by_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX approval_requests_requested_by_status_index ON public.approval_requests USING btree (requested_by, status);


--
-- Name: approval_requests_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX approval_requests_status_index ON public.approval_requests USING btree (status);


--
-- Name: approval_requests_status_type_created_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX approval_requests_status_type_created_at_index ON public.approval_requests USING btree (status, type, created_at);


--
-- Name: approval_requests_type_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX approval_requests_type_index ON public.approval_requests USING btree (type);


--
-- Name: approval_requests_warehouse_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX approval_requests_warehouse_id_index ON public.approval_requests USING btree (warehouse_id);


--
-- Name: audit_logs_actor_email_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_actor_email_index ON public.audit_logs USING btree (actor_email);


--
-- Name: audit_logs_actor_role_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_actor_role_index ON public.audit_logs USING btree (actor_role);


--
-- Name: audit_logs_entity_type_entity_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_entity_type_entity_id_index ON public.audit_logs USING btree (entity_type, entity_id);


--
-- Name: audit_logs_event_type_created_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_event_type_created_at_index ON public.audit_logs USING btree (event_type, created_at);


--
-- Name: audit_logs_event_type_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_event_type_index ON public.audit_logs USING btree (event_type);


--
-- Name: audit_logs_module_created_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_module_created_at_index ON public.audit_logs USING btree (module, created_at);


--
-- Name: audit_logs_module_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_module_index ON public.audit_logs USING btree (module);


--
-- Name: cache_expiration_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cache_expiration_index ON public.cache USING btree (expiration);


--
-- Name: cache_locks_expiration_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cache_locks_expiration_index ON public.cache_locks USING btree (expiration);


--
-- Name: jobs_queue_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX jobs_queue_index ON public.jobs USING btree (queue);


--
-- Name: payments_direction_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX payments_direction_index ON public.payments USING btree (direction);


--
-- Name: payments_direction_status_due_date_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX payments_direction_status_due_date_index ON public.payments USING btree (direction, status, due_date);


--
-- Name: payments_due_date_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX payments_due_date_index ON public.payments USING btree (due_date);


--
-- Name: payments_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX payments_status_index ON public.payments USING btree (status);


--
-- Name: payments_warehouse_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX payments_warehouse_id_index ON public.payments USING btree (warehouse_id);


--
-- Name: personal_access_tokens_expires_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX personal_access_tokens_expires_at_index ON public.personal_access_tokens USING btree (expires_at);


--
-- Name: personal_access_tokens_tokenable_type_tokenable_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX personal_access_tokens_tokenable_type_tokenable_id_index ON public.personal_access_tokens USING btree (tokenable_type, tokenable_id);


--
-- Name: products_category_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_category_index ON public.products USING btree (category);


--
-- Name: products_name_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_name_index ON public.products USING btree (name);


--
-- Name: products_warehouse_id_category_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_warehouse_id_category_index ON public.products USING btree (warehouse_id, category);


--
-- Name: products_warehouse_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_warehouse_id_index ON public.products USING btree (warehouse_id);


--
-- Name: products_warehouse_id_stock_qty_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_warehouse_id_stock_qty_index ON public.products USING btree (warehouse_id, stock_qty);


--
-- Name: sessions_last_activity_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sessions_last_activity_index ON public.sessions USING btree (last_activity);


--
-- Name: sessions_user_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sessions_user_id_index ON public.sessions USING btree (user_id);


--
-- Name: stock_movements_movement_type_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stock_movements_movement_type_index ON public.stock_movements USING btree (movement_type);


--
-- Name: stock_movements_warehouse_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stock_movements_warehouse_id_index ON public.stock_movements USING btree (warehouse_id);


--
-- Name: stock_movements_warehouse_id_movement_type_created_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stock_movements_warehouse_id_movement_type_created_at_index ON public.stock_movements USING btree (warehouse_id, movement_type, created_at);


--
-- Name: users_is_active_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_is_active_index ON public.users USING btree (is_active);


--
-- Name: users_role_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_role_index ON public.users USING btree (role);


--
-- Name: audit_logs trg_audit_logs_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_audit_logs_immutable BEFORE DELETE OR UPDATE ON public.audit_logs FOR EACH ROW EXECUTE FUNCTION public.prevent_audit_log_mutation();


--
-- Name: payments trg_payments_auto_status; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_payments_auto_status BEFORE INSERT OR UPDATE ON public.payments FOR EACH ROW EXECUTE FUNCTION public.fn_sync_payment_status();


--
-- Name: approval_comments approval_comments_approval_request_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.approval_comments
    ADD CONSTRAINT approval_comments_approval_request_id_foreign FOREIGN KEY (approval_request_id) REFERENCES public.approval_requests(id) ON DELETE CASCADE;


--
-- Name: approval_comments approval_comments_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.approval_comments
    ADD CONSTRAINT approval_comments_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: approval_requests approval_requests_approved_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.approval_requests
    ADD CONSTRAINT approval_requests_approved_by_foreign FOREIGN KEY (approved_by) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: approval_requests approval_requests_requested_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.approval_requests
    ADD CONSTRAINT approval_requests_requested_by_foreign FOREIGN KEY (requested_by) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: approval_requests approval_requests_warehouse_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.approval_requests
    ADD CONSTRAINT approval_requests_warehouse_id_foreign FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(id) ON DELETE RESTRICT;


--
-- Name: audit_logs audit_logs_actor_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_actor_id_foreign FOREIGN KEY (actor_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: payments payments_warehouse_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_warehouse_id_foreign FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(id) ON DELETE RESTRICT;


--
-- Name: products products_warehouse_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_warehouse_id_foreign FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(id) ON DELETE RESTRICT;


--
-- Name: stock_movements stock_movements_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE RESTRICT;


--
-- Name: stock_movements stock_movements_recorded_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_recorded_by_foreign FOREIGN KEY (recorded_by) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: stock_movements stock_movements_warehouse_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_warehouse_id_foreign FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(id) ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict jWpbKujUhHLcDBYlYhGOEpG1Hs4vqtfarZcxhZZlUhX7iknW8jtanbkbJiJ2qHj

