--
-- PostgreSQL database dump
--

\restrict sRDszNl4UMQ2kEOfVoVNIPUR6kjslKBh40cliWa9SOL1EyQu0nnTy5Url6www9d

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

ALTER TABLE IF EXISTS ONLY public.user_favorites DROP CONSTRAINT IF EXISTS user_favorites_user_id_foreign;
ALTER TABLE IF EXISTS ONLY public.trusted_devices DROP CONSTRAINT IF EXISTS trusted_devices_user_id_foreign;
ALTER TABLE IF EXISTS ONLY public.temporary_permissions DROP CONSTRAINT IF EXISTS temporary_permissions_user_id_foreign;
ALTER TABLE IF EXISTS ONLY public.temporary_permissions DROP CONSTRAINT IF EXISTS temporary_permissions_granted_by_foreign;
ALTER TABLE IF EXISTS ONLY public.stock_reservations DROP CONSTRAINT IF EXISTS stock_reservations_reserved_by_foreign;
ALTER TABLE IF EXISTS ONLY public.stock_reservations DROP CONSTRAINT IF EXISTS stock_reservations_product_id_foreign;
ALTER TABLE IF EXISTS ONLY public.stock_movements DROP CONSTRAINT IF EXISTS stock_movements_warehouse_id_foreign;
ALTER TABLE IF EXISTS ONLY public.stock_movements DROP CONSTRAINT IF EXISTS stock_movements_recorded_by_foreign;
ALTER TABLE IF EXISTS ONLY public.stock_movements DROP CONSTRAINT IF EXISTS stock_movements_product_id_foreign;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_warehouse_id_foreign;
ALTER TABLE IF EXISTS ONLY public.product_versions DROP CONSTRAINT IF EXISTS product_versions_product_id_foreign;
ALTER TABLE IF EXISTS ONLY public.product_versions DROP CONSTRAINT IF EXISTS product_versions_changed_by_foreign;
ALTER TABLE IF EXISTS ONLY public.permission_change_requests DROP CONSTRAINT IF EXISTS permission_change_requests_user_id_foreign;
ALTER TABLE IF EXISTS ONLY public.permission_change_requests DROP CONSTRAINT IF EXISTS permission_change_requests_reviewed_by_foreign;
ALTER TABLE IF EXISTS ONLY public.permission_change_requests DROP CONSTRAINT IF EXISTS permission_change_requests_requested_by_foreign;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_warehouse_id_foreign;
ALTER TABLE IF EXISTS ONLY public.idempotency_keys DROP CONSTRAINT IF EXISTS idempotency_keys_user_id_foreign;
ALTER TABLE IF EXISTS ONLY public.external_identities DROP CONSTRAINT IF EXISTS external_identities_user_id_foreign;
ALTER TABLE IF EXISTS ONLY public.audit_logs DROP CONSTRAINT IF EXISTS audit_logs_actor_id_foreign;
ALTER TABLE IF EXISTS ONLY public.approval_requests DROP CONSTRAINT IF EXISTS approval_requests_warehouse_id_foreign;
ALTER TABLE IF EXISTS ONLY public.approval_requests DROP CONSTRAINT IF EXISTS approval_requests_requested_by_foreign;
ALTER TABLE IF EXISTS ONLY public.approval_requests DROP CONSTRAINT IF EXISTS approval_requests_approved_by_foreign;
ALTER TABLE IF EXISTS ONLY public.approval_comments DROP CONSTRAINT IF EXISTS approval_comments_user_id_foreign;
ALTER TABLE IF EXISTS ONLY public.approval_comments DROP CONSTRAINT IF EXISTS approval_comments_approval_request_id_foreign;
ALTER TABLE IF EXISTS ONLY public.accounting_periods DROP CONSTRAINT IF EXISTS accounting_periods_closed_by_foreign;
ALTER TABLE IF EXISTS ONLY public.access_reviews DROP CONSTRAINT IF EXISTS access_reviews_reviewer_id_foreign;
DROP TRIGGER IF EXISTS trg_products_row_audit ON public.products;
DROP TRIGGER IF EXISTS trg_payments_row_audit ON public.payments;
DROP TRIGGER IF EXISTS trg_payments_auto_status ON public.payments;
DROP TRIGGER IF EXISTS trg_audit_logs_immutable ON public.audit_logs;
DROP TRIGGER IF EXISTS trg_approvals_row_audit ON public.approval_requests;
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
DROP INDEX IF EXISTS public.magic_link_tokens_email_index;
DROP INDEX IF EXISTS public.jobs_queue_index;
DROP INDEX IF EXISTS public.idx_products_fts;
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
ALTER TABLE IF EXISTS ONLY public.webhook_logs DROP CONSTRAINT IF EXISTS webhook_logs_pkey;
ALTER TABLE IF EXISTS ONLY public.warehouses DROP CONSTRAINT IF EXISTS warehouses_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_email_unique;
ALTER TABLE IF EXISTS ONLY public.user_favorites DROP CONSTRAINT IF EXISTS user_favorites_pkey;
ALTER TABLE IF EXISTS ONLY public.trusted_devices DROP CONSTRAINT IF EXISTS trusted_devices_pkey;
ALTER TABLE IF EXISTS ONLY public.temporary_permissions DROP CONSTRAINT IF EXISTS temporary_permissions_pkey;
ALTER TABLE IF EXISTS ONLY public.stock_reservations DROP CONSTRAINT IF EXISTS stock_reservations_pkey;
ALTER TABLE IF EXISTS ONLY public.stock_movements DROP CONSTRAINT IF EXISTS stock_movements_reference_no_unique;
ALTER TABLE IF EXISTS ONLY public.stock_movements DROP CONSTRAINT IF EXISTS stock_movements_pkey;
ALTER TABLE IF EXISTS ONLY public.slow_query_logs DROP CONSTRAINT IF EXISTS slow_query_logs_pkey;
ALTER TABLE IF EXISTS ONLY public.sessions DROP CONSTRAINT IF EXISTS sessions_pkey;
ALTER TABLE IF EXISTS ONLY public.reference_units DROP CONSTRAINT IF EXISTS reference_units_pkey;
ALTER TABLE IF EXISTS ONLY public.reference_units DROP CONSTRAINT IF EXISTS reference_units_name_unique;
ALTER TABLE IF EXISTS ONLY public.reference_units DROP CONSTRAINT IF EXISTS reference_units_code_unique;
ALTER TABLE IF EXISTS ONLY public.reference_categories DROP CONSTRAINT IF EXISTS reference_categories_pkey;
ALTER TABLE IF EXISTS ONLY public.reference_categories DROP CONSTRAINT IF EXISTS reference_categories_name_unique;
ALTER TABLE IF EXISTS ONLY public.reference_categories DROP CONSTRAINT IF EXISTS reference_categories_code_unique;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_sku_unique;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_pkey;
ALTER TABLE IF EXISTS ONLY public.product_versions DROP CONSTRAINT IF EXISTS product_versions_pkey;
ALTER TABLE IF EXISTS ONLY public.personal_access_tokens DROP CONSTRAINT IF EXISTS personal_access_tokens_token_unique;
ALTER TABLE IF EXISTS ONLY public.personal_access_tokens DROP CONSTRAINT IF EXISTS personal_access_tokens_pkey;
ALTER TABLE IF EXISTS ONLY public.permission_change_requests DROP CONSTRAINT IF EXISTS permission_change_requests_pkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_pkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_invoice_no_unique;
ALTER TABLE IF EXISTS ONLY public.password_reset_tokens DROP CONSTRAINT IF EXISTS password_reset_tokens_pkey;
ALTER TABLE IF EXISTS ONLY public.migrations DROP CONSTRAINT IF EXISTS migrations_pkey;
ALTER TABLE IF EXISTS ONLY public.magic_link_tokens DROP CONSTRAINT IF EXISTS magic_link_tokens_token_hash_unique;
ALTER TABLE IF EXISTS ONLY public.magic_link_tokens DROP CONSTRAINT IF EXISTS magic_link_tokens_pkey;
ALTER TABLE IF EXISTS ONLY public.jobs DROP CONSTRAINT IF EXISTS jobs_pkey;
ALTER TABLE IF EXISTS ONLY public.job_batches DROP CONSTRAINT IF EXISTS job_batches_pkey;
ALTER TABLE IF EXISTS ONLY public.idempotency_keys DROP CONSTRAINT IF EXISTS idempotency_keys_pkey;
ALTER TABLE IF EXISTS ONLY public.idempotency_keys DROP CONSTRAINT IF EXISTS idempotency_keys_key_user_id_endpoint_unique;
ALTER TABLE IF EXISTS ONLY public.failed_jobs DROP CONSTRAINT IF EXISTS failed_jobs_uuid_unique;
ALTER TABLE IF EXISTS ONLY public.failed_jobs DROP CONSTRAINT IF EXISTS failed_jobs_pkey;
ALTER TABLE IF EXISTS ONLY public.external_identities DROP CONSTRAINT IF EXISTS external_identities_provider_provider_user_id_unique;
ALTER TABLE IF EXISTS ONLY public.external_identities DROP CONSTRAINT IF EXISTS external_identities_pkey;
ALTER TABLE IF EXISTS ONLY public.error_logs DROP CONSTRAINT IF EXISTS error_logs_pkey;
ALTER TABLE IF EXISTS ONLY public.entity_audit_triggers DROP CONSTRAINT IF EXISTS entity_audit_triggers_pkey;
ALTER TABLE IF EXISTS ONLY public.email_outbox DROP CONSTRAINT IF EXISTS email_outbox_pkey;
ALTER TABLE IF EXISTS ONLY public.discount_rules DROP CONSTRAINT IF EXISTS discount_rules_pkey;
ALTER TABLE IF EXISTS ONLY public.discount_rules DROP CONSTRAINT IF EXISTS discount_rules_code_unique;
ALTER TABLE IF EXISTS ONLY public.daily_stock_summaries DROP CONSTRAINT IF EXISTS daily_stock_summaries_summary_date_warehouse_id_unique;
ALTER TABLE IF EXISTS ONLY public.daily_stock_summaries DROP CONSTRAINT IF EXISTS daily_stock_summaries_pkey;
ALTER TABLE IF EXISTS ONLY public.cache DROP CONSTRAINT IF EXISTS cache_pkey;
ALTER TABLE IF EXISTS ONLY public.cache_locks DROP CONSTRAINT IF EXISTS cache_locks_pkey;
ALTER TABLE IF EXISTS ONLY public.audit_logs DROP CONSTRAINT IF EXISTS audit_logs_sequence_no_unique;
ALTER TABLE IF EXISTS ONLY public.audit_logs DROP CONSTRAINT IF EXISTS audit_logs_record_hash_unique;
ALTER TABLE IF EXISTS ONLY public.audit_logs DROP CONSTRAINT IF EXISTS audit_logs_pkey;
ALTER TABLE IF EXISTS ONLY public.audit_logs_archive DROP CONSTRAINT IF EXISTS audit_logs_archive_pkey;
ALTER TABLE IF EXISTS ONLY public.approval_requests DROP CONSTRAINT IF EXISTS approval_requests_pkey;
ALTER TABLE IF EXISTS ONLY public.approval_requests DROP CONSTRAINT IF EXISTS approval_requests_code_unique;
ALTER TABLE IF EXISTS ONLY public.approval_comments DROP CONSTRAINT IF EXISTS approval_comments_pkey;
ALTER TABLE IF EXISTS ONLY public.activity_metrics_2027_01 DROP CONSTRAINT IF EXISTS activity_metrics_2027_01_pkey;
ALTER TABLE IF EXISTS ONLY public.activity_metrics_2026_12 DROP CONSTRAINT IF EXISTS activity_metrics_2026_12_pkey;
ALTER TABLE IF EXISTS ONLY public.activity_metrics_partitioned DROP CONSTRAINT IF EXISTS activity_metrics_partitioned_pkey;
ALTER TABLE IF EXISTS ONLY public.accounting_periods DROP CONSTRAINT IF EXISTS accounting_periods_pkey;
ALTER TABLE IF EXISTS ONLY public.accounting_periods DROP CONSTRAINT IF EXISTS accounting_periods_period_ym_unique;
ALTER TABLE IF EXISTS ONLY public.access_reviews DROP CONSTRAINT IF EXISTS access_reviews_pkey;
ALTER TABLE IF EXISTS public.webhook_logs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.users ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.user_favorites ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.trusted_devices ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.temporary_permissions ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.stock_reservations ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.stock_movements ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.slow_query_logs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.reference_units ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.reference_categories ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.products ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.product_versions ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.personal_access_tokens ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.permission_change_requests ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.payments ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.migrations ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.magic_link_tokens ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.jobs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.idempotency_keys ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.failed_jobs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.external_identities ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.error_logs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.entity_audit_triggers ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.email_outbox ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.discount_rules ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.daily_stock_summaries ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.audit_logs_archive ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.audit_logs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.approval_requests ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.approval_comments ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.activity_metrics_partitioned ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.accounting_periods ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.access_reviews ALTER COLUMN id DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.webhook_logs_id_seq;
DROP TABLE IF EXISTS public.webhook_logs;
DROP VIEW IF EXISTS public.v_warehouse_stock_summary;
DROP TABLE IF EXISTS public.warehouses;
DROP VIEW IF EXISTS public.v_outstanding_payments;
DROP SEQUENCE IF EXISTS public.users_id_seq;
DROP TABLE IF EXISTS public.users;
DROP SEQUENCE IF EXISTS public.user_favorites_id_seq;
DROP TABLE IF EXISTS public.user_favorites;
DROP SEQUENCE IF EXISTS public.trusted_devices_id_seq;
DROP TABLE IF EXISTS public.trusted_devices;
DROP SEQUENCE IF EXISTS public.temporary_permissions_id_seq;
DROP TABLE IF EXISTS public.temporary_permissions;
DROP SEQUENCE IF EXISTS public.stock_reservations_id_seq;
DROP TABLE IF EXISTS public.stock_reservations;
DROP SEQUENCE IF EXISTS public.stock_movements_id_seq;
DROP TABLE IF EXISTS public.stock_movements;
DROP SEQUENCE IF EXISTS public.slow_query_logs_id_seq;
DROP TABLE IF EXISTS public.slow_query_logs;
DROP TABLE IF EXISTS public.sessions;
DROP SEQUENCE IF EXISTS public.reference_units_id_seq;
DROP TABLE IF EXISTS public.reference_units;
DROP SEQUENCE IF EXISTS public.reference_categories_id_seq;
DROP TABLE IF EXISTS public.reference_categories;
DROP SEQUENCE IF EXISTS public.products_id_seq;
DROP TABLE IF EXISTS public.products;
DROP SEQUENCE IF EXISTS public.product_versions_id_seq;
DROP TABLE IF EXISTS public.product_versions;
DROP SEQUENCE IF EXISTS public.personal_access_tokens_id_seq;
DROP TABLE IF EXISTS public.personal_access_tokens;
DROP SEQUENCE IF EXISTS public.permission_change_requests_id_seq;
DROP TABLE IF EXISTS public.permission_change_requests;
DROP SEQUENCE IF EXISTS public.payments_id_seq;
DROP TABLE IF EXISTS public.payments;
DROP TABLE IF EXISTS public.password_reset_tokens;
DROP SEQUENCE IF EXISTS public.migrations_id_seq;
DROP TABLE IF EXISTS public.migrations;
DROP SEQUENCE IF EXISTS public.magic_link_tokens_id_seq;
DROP TABLE IF EXISTS public.magic_link_tokens;
DROP SEQUENCE IF EXISTS public.jobs_id_seq;
DROP TABLE IF EXISTS public.jobs;
DROP TABLE IF EXISTS public.job_batches;
DROP SEQUENCE IF EXISTS public.idempotency_keys_id_seq;
DROP TABLE IF EXISTS public.idempotency_keys;
DROP SEQUENCE IF EXISTS public.failed_jobs_id_seq;
DROP TABLE IF EXISTS public.failed_jobs;
DROP SEQUENCE IF EXISTS public.external_identities_id_seq;
DROP TABLE IF EXISTS public.external_identities;
DROP SEQUENCE IF EXISTS public.error_logs_id_seq;
DROP TABLE IF EXISTS public.error_logs;
DROP SEQUENCE IF EXISTS public.entity_audit_triggers_id_seq;
DROP TABLE IF EXISTS public.entity_audit_triggers;
DROP SEQUENCE IF EXISTS public.email_outbox_id_seq;
DROP TABLE IF EXISTS public.email_outbox;
DROP SEQUENCE IF EXISTS public.discount_rules_id_seq;
DROP TABLE IF EXISTS public.discount_rules;
DROP SEQUENCE IF EXISTS public.daily_stock_summaries_id_seq;
DROP TABLE IF EXISTS public.daily_stock_summaries;
DROP TABLE IF EXISTS public.cache_locks;
DROP TABLE IF EXISTS public.cache;
DROP SEQUENCE IF EXISTS public.audit_logs_id_seq;
DROP SEQUENCE IF EXISTS public.audit_logs_archive_id_seq;
DROP TABLE IF EXISTS public.audit_logs_archive;
DROP TABLE IF EXISTS public.audit_logs;
DROP SEQUENCE IF EXISTS public.approval_requests_id_seq;
DROP TABLE IF EXISTS public.approval_requests;
DROP SEQUENCE IF EXISTS public.approval_comments_id_seq;
DROP TABLE IF EXISTS public.approval_comments;
DROP TABLE IF EXISTS public.activity_metrics_2027_01;
DROP TABLE IF EXISTS public.activity_metrics_2026_12;
DROP SEQUENCE IF EXISTS public.activity_metrics_partitioned_id_seq;
DROP TABLE IF EXISTS public.activity_metrics_partitioned;
DROP SEQUENCE IF EXISTS public.accounting_periods_id_seq;
DROP TABLE IF EXISTS public.accounting_periods;
DROP SEQUENCE IF EXISTS public.access_reviews_id_seq;
DROP TABLE IF EXISTS public.access_reviews;
DROP PROCEDURE IF EXISTS public.sp_refresh_daily_summary_cursor();
DROP PROCEDURE IF EXISTS public.sp_mark_overdue_invoices();
DROP PROCEDURE IF EXISTS public.sp_get_warehouse_kpi_out(IN p_warehouse_id text, OUT o_sku_count integer, OUT o_total_units bigint, OUT o_stock_value numeric);
DROP FUNCTION IF EXISTS public.prevent_audit_log_mutation();
DROP FUNCTION IF EXISTS public.fn_validate_sku_code(p_sku text);
DROP FUNCTION IF EXISTS public.fn_sync_payment_status();
DROP FUNCTION IF EXISTS public.fn_stock_health_status(p_stock integer, p_min integer);
DROP FUNCTION IF EXISTS public.fn_record_row_audit();
--
-- Name: fn_record_row_audit(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_record_row_audit() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
    DECLARE
        v_record_id TEXT;
    BEGIN
        IF TG_OP = 'DELETE' THEN
            v_record_id := OLD.id::TEXT;
            INSERT INTO entity_audit_triggers (table_name, operation, record_id, old_data, new_data, changed_at)
            VALUES (TG_TABLE_NAME, TG_OP, v_record_id, to_jsonb(OLD), NULL, NOW());
            RETURN OLD;
        ELSIF TG_OP = 'UPDATE' THEN
            v_record_id := NEW.id::TEXT;
            INSERT INTO entity_audit_triggers (table_name, operation, record_id, old_data, new_data, changed_at)
            VALUES (TG_TABLE_NAME, TG_OP, v_record_id, to_jsonb(OLD), to_jsonb(NEW), NOW());
            RETURN NEW;
        ELSE
            v_record_id := NEW.id::TEXT;
            INSERT INTO entity_audit_triggers (table_name, operation, record_id, old_data, new_data, changed_at)
            VALUES (TG_TABLE_NAME, TG_OP, v_record_id, NULL, to_jsonb(NEW), NOW());
            RETURN NEW;
        END IF;
    END;
    $$;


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
-- Name: fn_validate_sku_code(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_validate_sku_code(p_sku text) RETURNS boolean
    LANGUAGE plpgsql IMMUTABLE
    AS $_$
    BEGIN
        IF p_sku IS NULL THEN
            RETURN FALSE;
        END IF;
        RETURN p_sku ~ '^SKU-[0-9]{3,6}$';
    END;
    $_$;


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
-- Name: sp_get_warehouse_kpi_out(text); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_get_warehouse_kpi_out(IN p_warehouse_id text, OUT o_sku_count integer, OUT o_total_units bigint, OUT o_stock_value numeric)
    LANGUAGE plpgsql
    AS $$
    BEGIN
        SELECT
            COUNT(*)::INT,
            COALESCE(SUM(stock_qty), 0)::BIGINT,
            COALESCE(SUM(stock_qty * unit_price), 0)::NUMERIC
        INTO o_sku_count, o_total_units, o_stock_value
        FROM products
        WHERE warehouse_id = p_warehouse_id AND deleted_at IS NULL;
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


--
-- Name: sp_refresh_daily_summary_cursor(); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_refresh_daily_summary_cursor()
    LANGUAGE plpgsql
    AS $$
    DECLARE
        cur_wh CURSOR FOR SELECT id FROM warehouses;
        v_wh_id VARCHAR(32);
        v_sku INT;
        v_units BIGINT;
        v_val NUMERIC;
        v_low INT;
    BEGIN
        OPEN cur_wh;
        LOOP
            FETCH cur_wh INTO v_wh_id;
            EXIT WHEN NOT FOUND;

            SELECT
                COUNT(*)::INT,
                COALESCE(SUM(stock_qty), 0)::BIGINT,
                COALESCE(SUM(stock_qty * unit_price), 0)::NUMERIC,
                COALESCE(SUM(CASE WHEN stock_qty <= min_stock THEN 1 ELSE 0 END), 0)::INT
            INTO v_sku, v_units, v_val, v_low
            FROM products
            WHERE warehouse_id = v_wh_id AND deleted_at IS NULL;

            INSERT INTO daily_stock_summaries (
                summary_date, warehouse_id, sku_count, total_units, stock_value, low_stock_count, generated_at
            ) VALUES (
                CURRENT_DATE, v_wh_id, v_sku, v_units, v_val, v_low, NOW()
            )
            ON CONFLICT (summary_date, warehouse_id) DO UPDATE SET
                sku_count = EXCLUDED.sku_count,
                total_units = EXCLUDED.total_units,
                stock_value = EXCLUDED.stock_value,
                low_stock_count = EXCLUDED.low_stock_count,
                generated_at = NOW();
        END LOOP;
        CLOSE cur_wh;
    END;
    $$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: access_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.access_reviews (
    id bigint NOT NULL,
    reviewer_id bigint NOT NULL,
    total_users_reviewed integer DEFAULT 0 NOT NULL,
    notes character varying(255),
    reviewed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: access_reviews_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.access_reviews_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: access_reviews_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.access_reviews_id_seq OWNED BY public.access_reviews.id;


--
-- Name: accounting_periods; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.accounting_periods (
    id bigint NOT NULL,
    period_ym character varying(7) NOT NULL,
    is_closed boolean DEFAULT false NOT NULL,
    closed_by bigint,
    closed_at timestamp(0) without time zone,
    notes character varying(255),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: accounting_periods_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.accounting_periods_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: accounting_periods_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.accounting_periods_id_seq OWNED BY public.accounting_periods.id;


--
-- Name: activity_metrics_partitioned; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.activity_metrics_partitioned (
    id bigint NOT NULL,
    metric_date date NOT NULL,
    module character varying(40) NOT NULL,
    hit_count integer DEFAULT 1 NOT NULL
)
PARTITION BY RANGE (metric_date);


--
-- Name: activity_metrics_partitioned_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.activity_metrics_partitioned_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: activity_metrics_partitioned_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.activity_metrics_partitioned_id_seq OWNED BY public.activity_metrics_partitioned.id;


--
-- Name: activity_metrics_2026_12; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.activity_metrics_2026_12 (
    id bigint DEFAULT nextval('public.activity_metrics_partitioned_id_seq'::regclass) NOT NULL,
    metric_date date NOT NULL,
    module character varying(40) NOT NULL,
    hit_count integer DEFAULT 1 NOT NULL
);


--
-- Name: activity_metrics_2027_01; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.activity_metrics_2027_01 (
    id bigint DEFAULT nextval('public.activity_metrics_partitioned_id_seq'::regclass) NOT NULL,
    metric_date date NOT NULL,
    module character varying(40) NOT NULL,
    hit_count integer DEFAULT 1 NOT NULL
);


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
    attachment_path character varying(255),
    attachment_name character varying(160),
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
-- Name: audit_logs_archive; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logs_archive (
    id bigint NOT NULL,
    original_sequence_no bigint NOT NULL,
    event_type character varying(100) NOT NULL,
    module character varying(60) NOT NULL,
    actor_email character varying(160),
    payload jsonb,
    record_hash character varying(64) NOT NULL,
    archived_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: audit_logs_archive_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.audit_logs_archive_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: audit_logs_archive_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.audit_logs_archive_id_seq OWNED BY public.audit_logs_archive.id;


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
-- Name: daily_stock_summaries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.daily_stock_summaries (
    id bigint NOT NULL,
    summary_date date NOT NULL,
    warehouse_id character varying(32) NOT NULL,
    sku_count integer DEFAULT 0 NOT NULL,
    total_units bigint DEFAULT '0'::bigint NOT NULL,
    stock_value numeric(18,2) DEFAULT '0'::numeric NOT NULL,
    low_stock_count integer DEFAULT 0 NOT NULL,
    generated_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: daily_stock_summaries_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.daily_stock_summaries_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: daily_stock_summaries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.daily_stock_summaries_id_seq OWNED BY public.daily_stock_summaries.id;


--
-- Name: discount_rules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.discount_rules (
    id bigint NOT NULL,
    code character varying(32) NOT NULL,
    name character varying(120) NOT NULL,
    discount_percent numeric(5,2) NOT NULL,
    min_amount numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    starts_at timestamp(0) without time zone,
    ends_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: discount_rules_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.discount_rules_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: discount_rules_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.discount_rules_id_seq OWNED BY public.discount_rules.id;


--
-- Name: email_outbox; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_outbox (
    id bigint NOT NULL,
    recipient character varying(160) NOT NULL,
    subject character varying(200) NOT NULL,
    body text NOT NULL,
    status character varying(24) DEFAULT 'queued'::character varying NOT NULL,
    sent_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: email_outbox_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_outbox_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: email_outbox_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_outbox_id_seq OWNED BY public.email_outbox.id;


--
-- Name: entity_audit_triggers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.entity_audit_triggers (
    id bigint NOT NULL,
    table_name character varying(60) NOT NULL,
    operation character varying(16) NOT NULL,
    record_id character varying(64),
    old_data jsonb,
    new_data jsonb,
    changed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: entity_audit_triggers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.entity_audit_triggers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: entity_audit_triggers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.entity_audit_triggers_id_seq OWNED BY public.entity_audit_triggers.id;


--
-- Name: error_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.error_logs (
    id bigint NOT NULL,
    level character varying(20) DEFAULT 'error'::character varying NOT NULL,
    context character varying(120),
    message text NOT NULL,
    meta jsonb,
    created_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: error_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.error_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: error_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.error_logs_id_seq OWNED BY public.error_logs.id;


--
-- Name: external_identities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.external_identities (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    provider character varying(32) NOT NULL,
    provider_user_id character varying(120) NOT NULL,
    provider_email character varying(160) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: external_identities_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.external_identities_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: external_identities_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.external_identities_id_seq OWNED BY public.external_identities.id;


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
-- Name: idempotency_keys; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.idempotency_keys (
    id bigint NOT NULL,
    key character varying(120) NOT NULL,
    user_id bigint NOT NULL,
    endpoint character varying(120) NOT NULL,
    status_code integer DEFAULT 201 NOT NULL,
    response_json jsonb NOT NULL,
    expires_at timestamp(0) without time zone NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: idempotency_keys_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.idempotency_keys_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: idempotency_keys_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.idempotency_keys_id_seq OWNED BY public.idempotency_keys.id;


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
-- Name: magic_link_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.magic_link_tokens (
    id bigint NOT NULL,
    email character varying(160) NOT NULL,
    token_hash character varying(64) NOT NULL,
    expires_at timestamp(0) without time zone NOT NULL,
    used_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: magic_link_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.magic_link_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: magic_link_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.magic_link_tokens_id_seq OWNED BY public.magic_link_tokens.id;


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
-- Name: permission_change_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.permission_change_requests (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    requested_role character varying(40) NOT NULL,
    reason character varying(255) NOT NULL,
    status character varying(24) DEFAULT 'pending'::character varying NOT NULL,
    requested_by bigint NOT NULL,
    reviewed_by bigint,
    reviewed_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: permission_change_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.permission_change_requests_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: permission_change_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.permission_change_requests_id_seq OWNED BY public.permission_change_requests.id;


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
-- Name: product_versions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_versions (
    id bigint NOT NULL,
    product_id bigint NOT NULL,
    version_no integer NOT NULL,
    snapshot_json jsonb NOT NULL,
    changed_by bigint,
    created_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: product_versions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_versions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_versions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_versions_id_seq OWNED BY public.product_versions.id;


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
-- Name: reference_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reference_categories (
    id bigint NOT NULL,
    code character varying(32) NOT NULL,
    name character varying(80) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: reference_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.reference_categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: reference_categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.reference_categories_id_seq OWNED BY public.reference_categories.id;


--
-- Name: reference_units; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reference_units (
    id bigint NOT NULL,
    code character varying(24) NOT NULL,
    name character varying(40) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: reference_units_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.reference_units_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: reference_units_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.reference_units_id_seq OWNED BY public.reference_units.id;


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
-- Name: slow_query_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.slow_query_logs (
    id bigint NOT NULL,
    sql_text text NOT NULL,
    duration_ms numeric(10,2) NOT NULL,
    recorded_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: slow_query_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.slow_query_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: slow_query_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.slow_query_logs_id_seq OWNED BY public.slow_query_logs.id;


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
-- Name: stock_reservations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stock_reservations (
    id bigint NOT NULL,
    product_id bigint NOT NULL,
    warehouse_id character varying(32) NOT NULL,
    qty integer NOT NULL,
    reserved_by bigint NOT NULL,
    expires_at timestamp(0) without time zone NOT NULL,
    status character varying(20) DEFAULT 'active'::character varying NOT NULL,
    notes character varying(200),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: stock_reservations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stock_reservations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stock_reservations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stock_reservations_id_seq OWNED BY public.stock_reservations.id;


--
-- Name: temporary_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.temporary_permissions (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    module character varying(40) NOT NULL,
    access_level character varying(16) NOT NULL,
    expires_at timestamp(0) without time zone NOT NULL,
    granted_by bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: temporary_permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.temporary_permissions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: temporary_permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.temporary_permissions_id_seq OWNED BY public.temporary_permissions.id;


--
-- Name: trusted_devices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trusted_devices (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    device_name character varying(120) NOT NULL,
    ip_address character varying(45),
    last_seen_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    revoked_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: trusted_devices_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.trusted_devices_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: trusted_devices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.trusted_devices_id_seq OWNED BY public.trusted_devices.id;


--
-- Name: user_favorites; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_favorites (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    name character varying(100) NOT NULL,
    module character varying(40) DEFAULT 'reports'::character varying NOT NULL,
    filters_json jsonb NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: user_favorites_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_favorites_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_favorites_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_favorites_id_seq OWNED BY public.user_favorites.id;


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
    two_factor_enabled boolean DEFAULT false NOT NULL,
    notification_prefs jsonb,
    notifications_read_at timestamp(0) without time zone,
    encrypted_identity_note text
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
    updated_at timestamp(0) without time zone,
    parent_warehouse_id character varying(32)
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
-- Name: webhook_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.webhook_logs (
    id bigint NOT NULL,
    event_type character varying(80) NOT NULL,
    target_url character varying(255) NOT NULL,
    payload jsonb NOT NULL,
    signature character varying(128) NOT NULL,
    status character varying(32) DEFAULT 'dispatched'::character varying NOT NULL,
    attempts integer DEFAULT 1 NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: webhook_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.webhook_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: webhook_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.webhook_logs_id_seq OWNED BY public.webhook_logs.id;


--
-- Name: activity_metrics_2026_12; Type: TABLE ATTACH; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activity_metrics_partitioned ATTACH PARTITION public.activity_metrics_2026_12 FOR VALUES FROM ('2026-12-01') TO ('2027-01-01');


--
-- Name: activity_metrics_2027_01; Type: TABLE ATTACH; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activity_metrics_partitioned ATTACH PARTITION public.activity_metrics_2027_01 FOR VALUES FROM ('2027-01-01') TO ('2027-02-01');


--
-- Name: access_reviews id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_reviews ALTER COLUMN id SET DEFAULT nextval('public.access_reviews_id_seq'::regclass);


--
-- Name: accounting_periods id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accounting_periods ALTER COLUMN id SET DEFAULT nextval('public.accounting_periods_id_seq'::regclass);


--
-- Name: activity_metrics_partitioned id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activity_metrics_partitioned ALTER COLUMN id SET DEFAULT nextval('public.activity_metrics_partitioned_id_seq'::regclass);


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
-- Name: audit_logs_archive id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs_archive ALTER COLUMN id SET DEFAULT nextval('public.audit_logs_archive_id_seq'::regclass);


--
-- Name: daily_stock_summaries id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_stock_summaries ALTER COLUMN id SET DEFAULT nextval('public.daily_stock_summaries_id_seq'::regclass);


--
-- Name: discount_rules id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discount_rules ALTER COLUMN id SET DEFAULT nextval('public.discount_rules_id_seq'::regclass);


--
-- Name: email_outbox id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_outbox ALTER COLUMN id SET DEFAULT nextval('public.email_outbox_id_seq'::regclass);


--
-- Name: entity_audit_triggers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entity_audit_triggers ALTER COLUMN id SET DEFAULT nextval('public.entity_audit_triggers_id_seq'::regclass);


--
-- Name: error_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.error_logs ALTER COLUMN id SET DEFAULT nextval('public.error_logs_id_seq'::regclass);


--
-- Name: external_identities id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.external_identities ALTER COLUMN id SET DEFAULT nextval('public.external_identities_id_seq'::regclass);


--
-- Name: failed_jobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.failed_jobs ALTER COLUMN id SET DEFAULT nextval('public.failed_jobs_id_seq'::regclass);


--
-- Name: idempotency_keys id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.idempotency_keys ALTER COLUMN id SET DEFAULT nextval('public.idempotency_keys_id_seq'::regclass);


--
-- Name: jobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobs ALTER COLUMN id SET DEFAULT nextval('public.jobs_id_seq'::regclass);


--
-- Name: magic_link_tokens id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.magic_link_tokens ALTER COLUMN id SET DEFAULT nextval('public.magic_link_tokens_id_seq'::regclass);


--
-- Name: migrations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations ALTER COLUMN id SET DEFAULT nextval('public.migrations_id_seq'::regclass);


--
-- Name: payments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments ALTER COLUMN id SET DEFAULT nextval('public.payments_id_seq'::regclass);


--
-- Name: permission_change_requests id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permission_change_requests ALTER COLUMN id SET DEFAULT nextval('public.permission_change_requests_id_seq'::regclass);


--
-- Name: personal_access_tokens id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.personal_access_tokens ALTER COLUMN id SET DEFAULT nextval('public.personal_access_tokens_id_seq'::regclass);


--
-- Name: product_versions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_versions ALTER COLUMN id SET DEFAULT nextval('public.product_versions_id_seq'::regclass);


--
-- Name: products id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products ALTER COLUMN id SET DEFAULT nextval('public.products_id_seq'::regclass);


--
-- Name: reference_categories id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reference_categories ALTER COLUMN id SET DEFAULT nextval('public.reference_categories_id_seq'::regclass);


--
-- Name: reference_units id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reference_units ALTER COLUMN id SET DEFAULT nextval('public.reference_units_id_seq'::regclass);


--
-- Name: slow_query_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.slow_query_logs ALTER COLUMN id SET DEFAULT nextval('public.slow_query_logs_id_seq'::regclass);


--
-- Name: stock_movements id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements ALTER COLUMN id SET DEFAULT nextval('public.stock_movements_id_seq'::regclass);


--
-- Name: stock_reservations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_reservations ALTER COLUMN id SET DEFAULT nextval('public.stock_reservations_id_seq'::regclass);


--
-- Name: temporary_permissions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.temporary_permissions ALTER COLUMN id SET DEFAULT nextval('public.temporary_permissions_id_seq'::regclass);


--
-- Name: trusted_devices id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trusted_devices ALTER COLUMN id SET DEFAULT nextval('public.trusted_devices_id_seq'::regclass);


--
-- Name: user_favorites id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_favorites ALTER COLUMN id SET DEFAULT nextval('public.user_favorites_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: webhook_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhook_logs ALTER COLUMN id SET DEFAULT nextval('public.webhook_logs_id_seq'::regclass);


--
-- Data for Name: access_reviews; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.access_reviews (id, reviewer_id, total_users_reviewed, notes, reviewed_at, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: accounting_periods; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.accounting_periods (id, period_ym, is_closed, closed_by, closed_at, notes, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: activity_metrics_2026_12; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.activity_metrics_2026_12 (id, metric_date, module, hit_count) FROM stdin;
\.


--
-- Data for Name: activity_metrics_2027_01; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.activity_metrics_2027_01 (id, metric_date, module, hit_count) FROM stdin;
\.


--
-- Data for Name: approval_comments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.approval_comments (id, approval_request_id, user_id, comment, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: approval_requests; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.approval_requests (id, code, type, title, partner_name, warehouse_id, amount, units, status, notes, requested_by, submitted_at, approved_by, reviewed_at, review_note, created_at, updated_at, deleted_at, attachment_path, attachment_name) FROM stdin;
5	PO-202612-005	po	Pengadaan Deterjen & Pembersih Lantai	PT Wings Surya	cikarang	67300000.00	510	approved	\N	4	2026-12-11 01:59:01	2	2026-12-11 12:59:01	Disetujui sesuai anggaran.	2026-12-11 13:59:01	2026-12-11 13:59:01	\N	\N	\N
6	TRF-202612-006	transfer	Penyeimbangan Stok Biskuit Kaleng Surabaya	Hub Cikarang -> Surabaya	surabaya	41800000.00	310	approved	\N	3	2026-12-09 17:59:01	1	2026-12-11 12:59:01	Disetujui sesuai anggaran.	2026-12-11 13:59:01	2026-12-11 13:59:01	\N	\N	\N
7	PO-202612-007	po	Draft Pengadaan Saus & Kecap Manis	PT Unilever Indonesia Tbk	bandung	28900000.00	190	draft	\N	4	\N	\N	\N	\N	2026-12-11 13:59:01	2026-12-11 13:59:01	\N	\N	\N
8	RET-202612-008	retur	Klaim Retur Kedaluwarsa Batch B2	Minimarket Sejahtera	surabaya	5400000.00	30	rejected	\N	5	2026-12-11 07:59:01	2	2026-12-11 12:59:01	Bukti foto batch belum lengkap.	2026-12-11 13:59:01	2026-12-11 13:59:01	\N	\N	\N
4	RET-202612-004	retur	Retur Kemasan Rusak Pengiriman Medan	Toko Makmur Jaya Medan	medan	8750000.00	45	approved	\N	5	2026-12-11 11:59:01	2	2026-12-11 14:23:00	Disetujui melalui StockFlow Enterprise.	2026-12-11 13:59:01	2026-12-11 14:23:00	\N	\N	\N
3	TRF-202612-003	transfer	Relokasi Stok Minuman Kemasan ke Bandung	Hub Cikarang -> Bandung	bandung	34200000.00	280	rejected	\N	3	2026-12-11 06:59:01	2	2026-12-11 14:23:09	Ditolak saat peninjauan.	2026-12-11 13:59:01	2026-12-11 14:23:09	\N	\N	\N
2	PO-202612-002	po	Pengadaan Susu UHT & Nutrisi Balita	PT Sarihusada Generasi Mahardhika	surabaya	92400000.00	420	rejected	\N	4	2026-12-10 02:59:01	2	2026-12-11 14:23:26	Ditolak saat peninjauan.	2026-12-11 13:59:01	2026-12-11 14:23:26	\N	\N	\N
1	PO-202612-001	po	Restock Beras Premium & Minyak Goreng Q4	PT Indofood Sukses Makmur	cikarang	148500000.00	650	rejected	\N	4	2026-12-11 06:59:01	2	2026-12-11 14:23:28	Ditolak saat peninjauan.	2026-12-11 13:59:01	2026-12-11 14:23:28	\N	\N	\N
9	PO-202612-9T7UJ	po	TES	SNA	cikarang	25000000.00	100	pending_approval	\N	4	2026-12-13 13:58:52	\N	\N	\N	2026-12-13 13:58:52	2026-12-13 13:58:52	\N	\N	\N
10	PO-202612-8CWTI	po	TES	SNA	cikarang	25000000.00	100	pending_approval	\N	4	2026-12-13 13:58:52	\N	\N	\N	2026-12-13 13:58:52	2026-12-13 13:58:52	\N	\N	\N
11	RET-202612-009	retur	Klaim Retur Produk Susu Kemasan Penyok	Toko Grosir Sumber Rejeki	cikarang	6250000.00	35	approved	\N	5	2026-12-13 21:24:57	6	2026-12-13 14:26:01	Disetujui melalui StockFlow Enterprise.	2026-12-13 21:24:57	2026-12-13 14:26:01	\N	\N	\N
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
70	70	2	direktur@stockflow.id	owner	auth.login.success	auth	User	2	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{"role": "owner"}	e65df0c7b76aec75349f0400986cc218d4f8f41687397852b8447c130f6e0402	112578acaea6873ecf2a384404a5804372a6f415ca0561eb51b5eee51f6fa2cc	2026-12-18 03:07:20.961951
71	71	2	direktur@stockflow.id	owner	auth.logout	auth	User	2	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	[]	112578acaea6873ecf2a384404a5804372a6f415ca0561eb51b5eee51f6fa2cc	485f303ccee257f4cac12e9d5d65dd216d8984f7306d25c07083a471c7fb00f5	2026-12-18 03:07:43.743904
\.


--
-- Data for Name: audit_logs_archive; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.audit_logs_archive (id, original_sequence_no, event_type, module, actor_email, payload, record_hash, archived_at) FROM stdin;
\.


--
-- Data for Name: cache; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cache (key, value, expiration) FROM stdin;
laravel-cache-ac3478d69a3c81fa62e60f5c3696165a4e5e6ac4:timer	i:1797176337;	1797176337
laravel-cache-ac3478d69a3c81fa62e60f5c3696165a4e5e6ac4	i:2;	1797176337
laravel-cache-dashboard_summary_cikarang	YToxNTp7czo5OiJ0b3RhbF9za3UiO2k6MzA7czoxMToidG90YWxfdW5pdHMiO2k6NDY4NjtzOjE3OiJ0b3RhbF9zdG9ja192YWx1ZSI7ZDoxMzI0MzM1MDAwO3M6MTU6Imxvd19zdG9ja19jb3VudCI7aTo0O3M6OToiYXBwcm92YWxzIjthOjQ6e3M6NToiZHJhZnQiO2k6MDtzOjE2OiJwZW5kaW5nX2FwcHJvdmFsIjtpOjI7czo4OiJhcHByb3ZlZCI7aToyO3M6ODoicmVqZWN0ZWQiO2k6MTt9czoxOToid2FyZWhvdXNlX2FwcHJvdmFscyI7YToyOntzOjE2OiJwZW5kaW5nX2FwcHJvdmFsIjtpOjA7czo4OiJhcHByb3ZlZCI7aToxO31zOjEyOiJwb19hcHByb3ZhbHMiO2E6Mjp7czoxNjoicGVuZGluZ19hcHByb3ZhbCI7aToyO3M6ODoiYXBwcm92ZWQiO2k6MTt9czoxNToicmV0dXJfYXBwcm92YWxzIjthOjI6e3M6MTY6InBlbmRpbmdfYXBwcm92YWwiO2k6MDtzOjg6ImFwcHJvdmVkIjtpOjE7fXM6MTk6InBheWFibGVfb3V0c3RhbmRpbmciO2Q6MTQ4NTAwMDAwO3M6MjI6InJlY2VpdmFibGVfb3V0c3RhbmRpbmciO2Q6MDtzOjE5OiJvdmVyZHVlX291dHN0YW5kaW5nIjtkOjA7czoxNToiYXVkaXRfbG9nX2NvdW50IjtpOjc7czoxMjoiYmFja3VwX2NvdW50IjtpOjI7czoxMDoid2FyZWhvdXNlcyI7TzozOToiSWxsdW1pbmF0ZVxEYXRhYmFzZVxFbG9xdWVudFxDb2xsZWN0aW9uIjoyOntzOjg6IgAqAGl0ZW1zIjthOjQ6e2k6MDtPOjIwOiJBcHBcTW9kZWxzXFdhcmVob3VzZSI6MzM6e3M6MTM6IgAqAGNvbm5lY3Rpb24iO3M6NToicGdzcWwiO3M6ODoiACoAdGFibGUiO3M6MTA6IndhcmVob3VzZXMiO3M6MTM6IgAqAHByaW1hcnlLZXkiO3M6MjoiaWQiO3M6MTA6IgAqAGtleVR5cGUiO3M6Njoic3RyaW5nIjtzOjEyOiJpbmNyZW1lbnRpbmciO2I6MDtzOjc6IgAqAHdpdGgiO2E6MDp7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	1797173070
laravel-cache-356a192b7913b04c54574d18c28d46e6395428ab	i:10;	1797225288
laravel-cache-5c785c036466adea360111aa28563bfd556b5fba:timer	i:1797563299;	1797563299
laravel-cache-5c785c036466adea360111aa28563bfd556b5fba	i:1;	1797563299
laravel-cache-da4b9237bacccdf19c0760cab7aec4a8359010b0:timer	i:1797563302;	1797563302
laravel-cache-da4b9237bacccdf19c0760cab7aec4a8359010b0	i:2;	1797563302
laravel-cache-dashboard_summary_all	YToxNTp7czo5OiJ0b3RhbF9za3UiO2k6MTIwO3M6MTE6InRvdGFsX3VuaXRzIjtpOjE5MDY4O3M6MTc6InRvdGFsX3N0b2NrX3ZhbHVlIjtkOjU0NjIzMzAwMDA7czoxNToibG93X3N0b2NrX2NvdW50IjtpOjE3O3M6OToiYXBwcm92YWxzIjthOjQ6e3M6NToiZHJhZnQiO2k6MTtzOjE2OiJwZW5kaW5nX2FwcHJvdmFsIjtpOjI7czo4OiJhcHByb3ZlZCI7aTo0O3M6ODoicmVqZWN0ZWQiO2k6NDt9czoxOToid2FyZWhvdXNlX2FwcHJvdmFscyI7YToyOntzOjE2OiJwZW5kaW5nX2FwcHJvdmFsIjtpOjA7czo4OiJhcHByb3ZlZCI7aTozO31zOjEyOiJwb19hcHByb3ZhbHMiO2E6Mjp7czoxNjoicGVuZGluZ19hcHByb3ZhbCI7aToyO3M6ODoiYXBwcm92ZWQiO2k6MTt9czoxNToicmV0dXJfYXBwcm92YWxzIjthOjI6e3M6MTY6InBlbmRpbmdfYXBwcm92YWwiO2k6MDtzOjg6ImFwcHJvdmVkIjtpOjI7fXM6MTk6InBheWFibGVfb3V0c3RhbmRpbmciO2Q6MjUwNDAwMDAwO3M6MjI6InJlY2VpdmFibGVfb3V0c3RhbmRpbmciO2Q6NjM4MDAwMDA7czoxOToib3ZlcmR1ZV9vdXRzdGFuZGluZyI7ZDo3MjQwMDAwMDtzOjE1OiJhdWRpdF9sb2dfY291bnQiO2k6NzA7czoxMjoiYmFja3VwX2NvdW50IjtpOjI7czoxMDoid2FyZWhvdXNlcyI7TzozOToiSWxsdW1pbmF0ZVxEYXRhYmFzZVxFbG9xdWVudFxDb2xsZWN0aW9uIjoyOntzOjg6IgAqAGl0ZW1zIjthOjQ6e2k6MDtPOjIwOiJBcHBcTW9kZWxzXFdhcmVob3VzZSI6MzM6e3M6MTM6IgAqAGNvbm5lY3Rpb24iO3M6NToicGdzcWwiO3M6ODoiACoAdGFibGUiO3M6MTA6IndhcmVob3VzZXMiO3M6MTM6IgAqAHByaW1hcnlLZXkiO3M6MjoiaWQiO3M6MTA6IgAqAGtleVR5cGUiO3M6Njoic3RyaW5nIjtzOjEyOiJpbmNyZW1lbnRpbmciO2I6MDtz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	1797563304
laravel-cache-c1dfd96eea8cc2b62785275bca38ac261256e278:timer	i:1797176486;	1797176486
laravel-cache-executive_report_summary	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	1797175511
laravel-cache-c1dfd96eea8cc2b62785275bca38ac261256e278	i:6;	1797176486
laravel-cache-1b6453892473a467d07372d45eb05abc2031647a:timer	i:1797176214;	1797176214
laravel-cache-77de68daecd823babbb58edb1c8e14d7106e83bb:timer	i:1797175591;	1797175591
laravel-cache-1b6453892473a467d07372d45eb05abc2031647a	i:6;	1797176214
laravel-cache-77de68daecd823babbb58edb1c8e14d7106e83bb	i:4;	1797175591
laravel-cache-356a192b7913b04c54574d18c28d46e6395428ab:timer	i:1797225288;	1797225288
\.


--
-- Data for Name: cache_locks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cache_locks (key, owner, expiration) FROM stdin;
\.


--
-- Data for Name: daily_stock_summaries; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.daily_stock_summaries (id, summary_date, warehouse_id, sku_count, total_units, stock_value, low_stock_count, generated_at) FROM stdin;
\.


--
-- Data for Name: discount_rules; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.discount_rules (id, code, name, discount_percent, min_amount, is_active, starts_at, ends_at, created_at, updated_at) FROM stdin;
1	GROSIR5	Diskon Pembelian Grosir 5%	5.00	10000000.00	t	2026-12-17 03:36:14	2027-06-18 03:36:14	2026-12-18 03:36:14	2026-12-18 03:36:14
2	PROMO10	Promo Mitra Distributor 10%	10.00	50000000.00	t	2026-12-17 03:36:14	2027-06-18 03:36:14	2026-12-18 03:36:14	2026-12-18 03:36:14
\.


--
-- Data for Name: email_outbox; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.email_outbox (id, recipient, subject, body, status, sent_at, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: entity_audit_triggers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.entity_audit_triggers (id, table_name, operation, record_id, old_data, new_data, changed_at) FROM stdin;
\.


--
-- Data for Name: error_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.error_logs (id, level, context, message, meta, created_at) FROM stdin;
\.


--
-- Data for Name: external_identities; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.external_identities (id, user_id, provider, provider_user_id, provider_email, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: failed_jobs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.failed_jobs (id, uuid, connection, queue, payload, exception, failed_at) FROM stdin;
\.


--
-- Data for Name: idempotency_keys; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.idempotency_keys (id, key, user_id, endpoint, status_code, response_json, expires_at, created_at, updated_at) FROM stdin;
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
-- Data for Name: magic_link_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.magic_link_tokens (id, email, token_hash, expires_at, used_at, created_at, updated_at) FROM stdin;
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
14	2026_12_18_100001_add_advanced_pbd_logic	8
15	2026_12_18_100002_add_enterprise_workflow_tables	8
16	2026_12_18_120001_add_zero_gap_tables	9
17	2026_12_18_130001_add_reservations_and_discounts	10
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
-- Data for Name: permission_change_requests; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.permission_change_requests (id, user_id, requested_role, reason, status, requested_by, reviewed_by, reviewed_at, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: personal_access_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.personal_access_tokens (id, tokenable_type, tokenable_id, name, token, abilities, last_used_at, expires_at, created_at, updated_at) FROM stdin;
16	App\\Models\\User	6	stockflow-web	ac92cafbe84e65a8cb3d5c40de4e64d8145b2e0531d15b28571000500256cc1c	["role:finance"]	2026-12-13 15:40:58	2026-12-14 03:38:18	2026-12-13 15:38:18	2026-12-13 15:40:58
\.


--
-- Data for Name: product_versions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_versions (id, product_id, version_no, snapshot_json, changed_by, created_at) FROM stdin;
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
-- Data for Name: reference_categories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.reference_categories (id, code, name, created_at, updated_at) FROM stdin;
1	SEMBAKO	Sembako & Bahan Pokok	2026-12-18 03:21:28	2026-12-18 03:21:28
2	MINUMAN	Minuman Kemasan	2026-12-18 03:21:28	2026-12-18 03:21:28
3	SNACK	Makanan Ringan	2026-12-18 03:21:28	2026-12-18 03:21:28
4	ATK	Perlengkapan & Kebersihan	2026-12-18 03:21:28	2026-12-18 03:21:28
\.


--
-- Data for Name: reference_units; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.reference_units (id, code, name, created_at, updated_at) FROM stdin;
1	KTN	Karton	2026-12-18 03:21:28	2026-12-18 03:21:28
2	SAK	Sak	2026-12-18 03:21:28	2026-12-18 03:21:28
3	PCS	Pcs	2026-12-18 03:21:28	2026-12-18 03:21:28
4	BOX	Box	2026-12-18 03:21:28	2026-12-18 03:21:28
\.


--
-- Data for Name: sessions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.sessions (id, user_id, ip_address, user_agent, payload, last_activity) FROM stdin;
ynuscO4PfSgbCs4WVsOOoJjeCxPTJJp81Wxe8vZv	\N	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	YTozOntzOjY6Il90b2tlbiI7czo0MDoib3lXUlpndUQwa1pSMkl4ZmhKdFBNRVc3Qk9DdjYwN01ENDkxVVc3WiI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjE6Imh0dHA6Ly8xMjcuMC4wLjE6ODAwMCI7czo1OiJyb3V0ZSI7Tjt9czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319fQ==	1796997811
\.


--
-- Data for Name: slow_query_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.slow_query_logs (id, sql_text, duration_ms, recorded_at) FROM stdin;
1	select exists (select 1 from pg_class c, pg_namespace n where n.nspname = current_schema() and c.relname = 'migrations' and c.relkind in ('r', 'p') and n.oid = c.relnamespace)	153.99	2026-12-18 03:36:14
\.


--
-- Data for Name: stock_movements; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.stock_movements (id, reference_no, movement_type, product_id, warehouse_id, qty_before, qty_change, qty_after, notes, recorded_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: stock_reservations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.stock_reservations (id, product_id, warehouse_id, qty, reserved_by, expires_at, status, notes, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: temporary_permissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.temporary_permissions (id, user_id, module, access_level, expires_at, granted_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: trusted_devices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.trusted_devices (id, user_id, device_name, ip_address, last_seen_at, revoked_at, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: user_favorites; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_favorites (id, user_id, name, module, filters_json, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, name, email, email_verified_at, password, remember_token, created_at, updated_at, role, role_label, department, initials, is_active, failed_login_attempts, locked_until, last_login_at, two_factor_enabled, notification_prefs, notifications_read_at, encrypted_identity_note) FROM stdin;
1	Raka Pratama	admin@stockflow.id	\N	$2y$12$8tY7lbd.XdzKSqlKAnNuNO45bxooKLFLNm9/I2dm/J4QZaG39KJPa	\N	2026-12-11 13:59:00	2026-12-14 05:14:12	super_admin	Super Admin	Sistem & Operasional TI	RP	t	0	\N	2026-12-14 05:14:12	f	\N	\N	\N
2	Hendra Wijaya	direktur@stockflow.id	\N	$2y$12$8tY7lbd.XdzKSqlKAnNuNO45bxooKLFLNm9/I2dm/J4QZaG39KJPa	\N	2026-12-11 13:59:00	2026-12-18 03:07:20	owner	Owner / Director	Direksi Eksekutif	HW	t	0	\N	2026-12-18 03:07:20	f	\N	\N	\N
3	Budi Santoso	gudang@stockflow.id	\N	$2y$12$8tY7lbd.XdzKSqlKAnNuNO45bxooKLFLNm9/I2dm/J4QZaG39KJPa	\N	2026-12-11 13:59:00	2026-12-13 15:25:30	admin_gudang	Admin Gudang	Logistik & Pergudangan	BS	t	0	\N	2026-12-13 15:25:30	f	\N	\N	\N
4	Siti Rahmawati	purchasing@stockflow.id	\N	$2y$12$8tY7lbd.XdzKSqlKAnNuNO45bxooKLFLNm9/I2dm/J4QZaG39KJPa	\N	2026-12-11 13:59:00	2026-12-13 15:26:05	purchasing	Purchasing	Pengadaan & Relasi Supplier	SR	t	0	\N	2026-12-13 15:26:05	f	\N	\N	\N
5	Dimas Kusuma	sales@stockflow.id	\N	$2y$12$8tY7lbd.XdzKSqlKAnNuNO45bxooKLFLNm9/I2dm/J4QZaG39KJPa	\N	2026-12-11 13:59:00	2026-12-13 15:36:42	sales	Sales	Penjualan Grosir & B2B	DK	t	0	\N	2026-12-13 15:36:42	f	\N	\N	\N
6	Ratna Dewi	finance@stockflow.id	\N	$2y$12$8tY7lbd.XdzKSqlKAnNuNO45bxooKLFLNm9/I2dm/J4QZaG39KJPa	\N	2026-12-11 13:59:00	2026-12-13 15:38:18	finance	Finance	Keuangan & Akuntansi	RD	t	0	\N	2026-12-13 15:38:18	f	\N	\N	\N
\.


--
-- Data for Name: warehouses; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.warehouses (id, name, city, capacity_units, created_at, updated_at, parent_warehouse_id) FROM stdin;
cikarang	Gudang Pusat Cikarang	Bekasi	60000	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
surabaya	Gudang Regional Surabaya	Surabaya	45000	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
bandung	Gudang Cabang Bandung	Bandung	30000	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
medan	Gudang Cabang Medan	Medan	25000	2026-12-11 13:59:00	2026-12-11 13:59:00	\N
\.


--
-- Data for Name: webhook_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.webhook_logs (id, event_type, target_url, payload, signature, status, attempts, created_at, updated_at) FROM stdin;
\.


--
-- Name: access_reviews_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.access_reviews_id_seq', 1, false);


--
-- Name: accounting_periods_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.accounting_periods_id_seq', 1, false);


--
-- Name: activity_metrics_partitioned_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.activity_metrics_partitioned_id_seq', 1, false);


--
-- Name: approval_comments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.approval_comments_id_seq', 1, false);


--
-- Name: approval_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.approval_requests_id_seq', 11, true);


--
-- Name: audit_logs_archive_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.audit_logs_archive_id_seq', 1, false);


--
-- Name: audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.audit_logs_id_seq', 71, true);


--
-- Name: daily_stock_summaries_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.daily_stock_summaries_id_seq', 1, false);


--
-- Name: discount_rules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.discount_rules_id_seq', 2, true);


--
-- Name: email_outbox_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.email_outbox_id_seq', 1, false);


--
-- Name: entity_audit_triggers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.entity_audit_triggers_id_seq', 1, false);


--
-- Name: error_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.error_logs_id_seq', 1, false);


--
-- Name: external_identities_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.external_identities_id_seq', 1, false);


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.failed_jobs_id_seq', 1, false);


--
-- Name: idempotency_keys_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.idempotency_keys_id_seq', 1, false);


--
-- Name: jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.jobs_id_seq', 1, false);


--
-- Name: magic_link_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.magic_link_tokens_id_seq', 1, false);


--
-- Name: migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.migrations_id_seq', 17, true);


--
-- Name: payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.payments_id_seq', 8, true);


--
-- Name: permission_change_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.permission_change_requests_id_seq', 1, false);


--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.personal_access_tokens_id_seq', 20, true);


--
-- Name: product_versions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_versions_id_seq', 1, false);


--
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.products_id_seq', 120, true);


--
-- Name: reference_categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.reference_categories_id_seq', 4, true);


--
-- Name: reference_units_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.reference_units_id_seq', 4, true);


--
-- Name: slow_query_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.slow_query_logs_id_seq', 1, true);


--
-- Name: stock_movements_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.stock_movements_id_seq', 1, false);


--
-- Name: stock_reservations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.stock_reservations_id_seq', 1, false);


--
-- Name: temporary_permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.temporary_permissions_id_seq', 1, false);


--
-- Name: trusted_devices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.trusted_devices_id_seq', 1, false);


--
-- Name: user_favorites_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_favorites_id_seq', 1, false);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 6, true);


--
-- Name: webhook_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.webhook_logs_id_seq', 1, false);


--
-- Name: access_reviews access_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_reviews
    ADD CONSTRAINT access_reviews_pkey PRIMARY KEY (id);


--
-- Name: accounting_periods accounting_periods_period_ym_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accounting_periods
    ADD CONSTRAINT accounting_periods_period_ym_unique UNIQUE (period_ym);


--
-- Name: accounting_periods accounting_periods_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accounting_periods
    ADD CONSTRAINT accounting_periods_pkey PRIMARY KEY (id);


--
-- Name: activity_metrics_partitioned activity_metrics_partitioned_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activity_metrics_partitioned
    ADD CONSTRAINT activity_metrics_partitioned_pkey PRIMARY KEY (id, metric_date);


--
-- Name: activity_metrics_2026_12 activity_metrics_2026_12_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activity_metrics_2026_12
    ADD CONSTRAINT activity_metrics_2026_12_pkey PRIMARY KEY (id, metric_date);


--
-- Name: activity_metrics_2027_01 activity_metrics_2027_01_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activity_metrics_2027_01
    ADD CONSTRAINT activity_metrics_2027_01_pkey PRIMARY KEY (id, metric_date);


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
-- Name: audit_logs_archive audit_logs_archive_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs_archive
    ADD CONSTRAINT audit_logs_archive_pkey PRIMARY KEY (id);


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
-- Name: daily_stock_summaries daily_stock_summaries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_stock_summaries
    ADD CONSTRAINT daily_stock_summaries_pkey PRIMARY KEY (id);


--
-- Name: daily_stock_summaries daily_stock_summaries_summary_date_warehouse_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_stock_summaries
    ADD CONSTRAINT daily_stock_summaries_summary_date_warehouse_id_unique UNIQUE (summary_date, warehouse_id);


--
-- Name: discount_rules discount_rules_code_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discount_rules
    ADD CONSTRAINT discount_rules_code_unique UNIQUE (code);


--
-- Name: discount_rules discount_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discount_rules
    ADD CONSTRAINT discount_rules_pkey PRIMARY KEY (id);


--
-- Name: email_outbox email_outbox_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_outbox
    ADD CONSTRAINT email_outbox_pkey PRIMARY KEY (id);


--
-- Name: entity_audit_triggers entity_audit_triggers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entity_audit_triggers
    ADD CONSTRAINT entity_audit_triggers_pkey PRIMARY KEY (id);


--
-- Name: error_logs error_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.error_logs
    ADD CONSTRAINT error_logs_pkey PRIMARY KEY (id);


--
-- Name: external_identities external_identities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.external_identities
    ADD CONSTRAINT external_identities_pkey PRIMARY KEY (id);


--
-- Name: external_identities external_identities_provider_provider_user_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.external_identities
    ADD CONSTRAINT external_identities_provider_provider_user_id_unique UNIQUE (provider, provider_user_id);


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
-- Name: idempotency_keys idempotency_keys_key_user_id_endpoint_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.idempotency_keys
    ADD CONSTRAINT idempotency_keys_key_user_id_endpoint_unique UNIQUE (key, user_id, endpoint);


--
-- Name: idempotency_keys idempotency_keys_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.idempotency_keys
    ADD CONSTRAINT idempotency_keys_pkey PRIMARY KEY (id);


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
-- Name: magic_link_tokens magic_link_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.magic_link_tokens
    ADD CONSTRAINT magic_link_tokens_pkey PRIMARY KEY (id);


--
-- Name: magic_link_tokens magic_link_tokens_token_hash_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.magic_link_tokens
    ADD CONSTRAINT magic_link_tokens_token_hash_unique UNIQUE (token_hash);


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
-- Name: permission_change_requests permission_change_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permission_change_requests
    ADD CONSTRAINT permission_change_requests_pkey PRIMARY KEY (id);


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
-- Name: product_versions product_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_versions
    ADD CONSTRAINT product_versions_pkey PRIMARY KEY (id);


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
-- Name: reference_categories reference_categories_code_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reference_categories
    ADD CONSTRAINT reference_categories_code_unique UNIQUE (code);


--
-- Name: reference_categories reference_categories_name_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reference_categories
    ADD CONSTRAINT reference_categories_name_unique UNIQUE (name);


--
-- Name: reference_categories reference_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reference_categories
    ADD CONSTRAINT reference_categories_pkey PRIMARY KEY (id);


--
-- Name: reference_units reference_units_code_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reference_units
    ADD CONSTRAINT reference_units_code_unique UNIQUE (code);


--
-- Name: reference_units reference_units_name_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reference_units
    ADD CONSTRAINT reference_units_name_unique UNIQUE (name);


--
-- Name: reference_units reference_units_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reference_units
    ADD CONSTRAINT reference_units_pkey PRIMARY KEY (id);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: slow_query_logs slow_query_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.slow_query_logs
    ADD CONSTRAINT slow_query_logs_pkey PRIMARY KEY (id);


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
-- Name: stock_reservations stock_reservations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_reservations
    ADD CONSTRAINT stock_reservations_pkey PRIMARY KEY (id);


--
-- Name: temporary_permissions temporary_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.temporary_permissions
    ADD CONSTRAINT temporary_permissions_pkey PRIMARY KEY (id);


--
-- Name: trusted_devices trusted_devices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trusted_devices
    ADD CONSTRAINT trusted_devices_pkey PRIMARY KEY (id);


--
-- Name: user_favorites user_favorites_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_favorites
    ADD CONSTRAINT user_favorites_pkey PRIMARY KEY (id);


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
-- Name: webhook_logs webhook_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhook_logs
    ADD CONSTRAINT webhook_logs_pkey PRIMARY KEY (id);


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
-- Name: idx_products_fts; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_fts ON public.products USING gin (to_tsvector('simple'::regconfig, (((((((COALESCE(sku, ''::character varying))::text || ' '::text) || (COALESCE(name, ''::character varying))::text) || ' '::text) || (COALESCE(category, ''::character varying))::text) || ' '::text) || (COALESCE(supplier_name, ''::character varying))::text)));


--
-- Name: jobs_queue_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX jobs_queue_index ON public.jobs USING btree (queue);


--
-- Name: magic_link_tokens_email_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX magic_link_tokens_email_index ON public.magic_link_tokens USING btree (email);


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
-- Name: activity_metrics_2026_12_pkey; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.activity_metrics_partitioned_pkey ATTACH PARTITION public.activity_metrics_2026_12_pkey;


--
-- Name: activity_metrics_2027_01_pkey; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.activity_metrics_partitioned_pkey ATTACH PARTITION public.activity_metrics_2027_01_pkey;


--
-- Name: approval_requests trg_approvals_row_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_approvals_row_audit AFTER INSERT OR DELETE OR UPDATE ON public.approval_requests FOR EACH ROW EXECUTE FUNCTION public.fn_record_row_audit();


--
-- Name: audit_logs trg_audit_logs_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_audit_logs_immutable BEFORE DELETE OR UPDATE ON public.audit_logs FOR EACH ROW EXECUTE FUNCTION public.prevent_audit_log_mutation();


--
-- Name: payments trg_payments_auto_status; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_payments_auto_status BEFORE INSERT OR UPDATE ON public.payments FOR EACH ROW EXECUTE FUNCTION public.fn_sync_payment_status();


--
-- Name: payments trg_payments_row_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_payments_row_audit AFTER INSERT OR DELETE OR UPDATE ON public.payments FOR EACH ROW EXECUTE FUNCTION public.fn_record_row_audit();


--
-- Name: products trg_products_row_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_products_row_audit AFTER INSERT OR DELETE OR UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION public.fn_record_row_audit();


--
-- Name: access_reviews access_reviews_reviewer_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_reviews
    ADD CONSTRAINT access_reviews_reviewer_id_foreign FOREIGN KEY (reviewer_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: accounting_periods accounting_periods_closed_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accounting_periods
    ADD CONSTRAINT accounting_periods_closed_by_foreign FOREIGN KEY (closed_by) REFERENCES public.users(id) ON DELETE SET NULL;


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
-- Name: external_identities external_identities_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.external_identities
    ADD CONSTRAINT external_identities_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: idempotency_keys idempotency_keys_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.idempotency_keys
    ADD CONSTRAINT idempotency_keys_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: payments payments_warehouse_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_warehouse_id_foreign FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(id) ON DELETE RESTRICT;


--
-- Name: permission_change_requests permission_change_requests_requested_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permission_change_requests
    ADD CONSTRAINT permission_change_requests_requested_by_foreign FOREIGN KEY (requested_by) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: permission_change_requests permission_change_requests_reviewed_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permission_change_requests
    ADD CONSTRAINT permission_change_requests_reviewed_by_foreign FOREIGN KEY (reviewed_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: permission_change_requests permission_change_requests_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permission_change_requests
    ADD CONSTRAINT permission_change_requests_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: product_versions product_versions_changed_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_versions
    ADD CONSTRAINT product_versions_changed_by_foreign FOREIGN KEY (changed_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: product_versions product_versions_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_versions
    ADD CONSTRAINT product_versions_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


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
-- Name: stock_reservations stock_reservations_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_reservations
    ADD CONSTRAINT stock_reservations_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: stock_reservations stock_reservations_reserved_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_reservations
    ADD CONSTRAINT stock_reservations_reserved_by_foreign FOREIGN KEY (reserved_by) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: temporary_permissions temporary_permissions_granted_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.temporary_permissions
    ADD CONSTRAINT temporary_permissions_granted_by_foreign FOREIGN KEY (granted_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: temporary_permissions temporary_permissions_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.temporary_permissions
    ADD CONSTRAINT temporary_permissions_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: trusted_devices trusted_devices_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trusted_devices
    ADD CONSTRAINT trusted_devices_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_favorites user_favorites_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_favorites
    ADD CONSTRAINT user_favorites_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict sRDszNl4UMQ2kEOfVoVNIPUR6kjslKBh40cliWa9SOL1EyQu0nnTy5Url6www9d

