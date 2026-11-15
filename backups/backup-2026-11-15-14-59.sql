--
-- PostgreSQL database dump
--

-- Dumped from database version 17.5
-- Dumped by pg_dump version 17.5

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

ALTER TABLE IF EXISTS ONLY public.special_orders DROP CONSTRAINT IF EXISTS special_orders_created_by_users_id_fk;
ALTER TABLE IF EXISTS ONLY public.refresh_tokens DROP CONSTRAINT IF EXISTS refresh_tokens_user_id_users_id_fk;
ALTER TABLE IF EXISTS ONLY public.purchase_requests DROP CONSTRAINT IF EXISTS purchase_requests_requested_by_users_id_fk;
ALTER TABLE IF EXISTS ONLY public.purchase_requests DROP CONSTRAINT IF EXISTS purchase_requests_purchase_order_id_purchase_orders_id_fk;
ALTER TABLE IF EXISTS ONLY public.purchase_requests DROP CONSTRAINT IF EXISTS purchase_requests_product_id_products_id_fk;
ALTER TABLE IF EXISTS ONLY public.purchase_orders DROP CONSTRAINT IF EXISTS purchase_orders_supplier_id_suppliers_id_fk;
ALTER TABLE IF EXISTS ONLY public.purchase_orders DROP CONSTRAINT IF EXISTS purchase_orders_series_invoice_sequences_series_fk;
ALTER TABLE IF EXISTS ONLY public.purchase_orders DROP CONSTRAINT IF EXISTS purchase_orders_created_by_users_id_fk;
ALTER TABLE IF EXISTS ONLY public.purchase_order_lines DROP CONSTRAINT IF EXISTS purchase_order_lines_purchase_order_id_purchase_orders_id_fk;
ALTER TABLE IF EXISTS ONLY public.purchase_order_lines DROP CONSTRAINT IF EXISTS purchase_order_lines_item_id_products_id_fk;
ALTER TABLE IF EXISTS ONLY public.order_sheets DROP CONSTRAINT IF EXISTS order_sheets_product_id_products_id_fk;
ALTER TABLE IF EXISTS ONLY public.order_sheets DROP CONSTRAINT IF EXISTS order_sheets_invoice_id_invoices_id_fk;
ALTER TABLE IF EXISTS ONLY public.order_sheets DROP CONSTRAINT IF EXISTS order_sheets_created_by_users_id_fk;
ALTER TABLE IF EXISTS ONLY public.notes DROP CONSTRAINT IF EXISTS notes_user_id_users_id_fk;
ALTER TABLE IF EXISTS ONLY public.invoices DROP CONSTRAINT IF EXISTS invoices_series_invoice_sequences_series_fk;
ALTER TABLE IF EXISTS ONLY public.invoices DROP CONSTRAINT IF EXISTS invoices_created_by_users_id_fk;
ALTER TABLE IF EXISTS ONLY public.idempotency_keys DROP CONSTRAINT IF EXISTS idempotency_keys_user_id_users_id_fk;
DROP INDEX IF EXISTS public.users_email_active_uq;
DROP INDEX IF EXISTS public.suppliers_name_trgm_idx;
DROP INDEX IF EXISTS public.suppliers_name_active_uq;
DROP INDEX IF EXISTS public.suppliers_keyset_idx;
DROP INDEX IF EXISTS public.suppliers_deleted_at_idx;
DROP INDEX IF EXISTS public.special_orders_status_idx;
DROP INDEX IF EXISTS public.special_orders_keyset_idx;
DROP INDEX IF EXISTS public.refresh_tokens_user_idx;
DROP INDEX IF EXISTS public.refresh_tokens_hash_uq;
DROP INDEX IF EXISTS public.refresh_tokens_family_idx;
DROP INDEX IF EXISTS public.refresh_tokens_expires_idx;
DROP INDEX IF EXISTS public.purchase_requests_status_idx;
DROP INDEX IF EXISTS public.purchase_requests_requested_by_idx;
DROP INDEX IF EXISTS public.purchase_requests_po_idx;
DROP INDEX IF EXISTS public.purchase_requests_open_uq;
DROP INDEX IF EXISTS public.purchase_requests_keyset_idx;
DROP INDEX IF EXISTS public.purchase_orders_supplier_idx;
DROP INDEX IF EXISTS public.purchase_orders_supplier_created_idx;
DROP INDEX IF EXISTS public.purchase_orders_status_idx;
DROP INDEX IF EXISTS public.purchase_orders_status_created_idx;
DROP INDEX IF EXISTS public.purchase_orders_series_sequence_uq;
DROP INDEX IF EXISTS public.purchase_orders_po_number_uq;
DROP INDEX IF EXISTS public.purchase_orders_keyset_idx;
DROP INDEX IF EXISTS public.purchase_order_lines_po_item_uq;
DROP INDEX IF EXISTS public.purchase_order_lines_po_idx;
DROP INDEX IF EXISTS public.purchase_order_lines_item_idx;
DROP INDEX IF EXISTS public.products_trade_name_trgm_idx;
DROP INDEX IF EXISTS public.products_trade_name_idx;
DROP INDEX IF EXISTS public.products_keyset_idx;
DROP INDEX IF EXISTS public.products_item_name_trgm_idx;
DROP INDEX IF EXISTS public.products_item_name_idx;
DROP INDEX IF EXISTS public.products_deleted_created_idx;
DROP INDEX IF EXISTS public.products_deleted_at_idx;
DROP INDEX IF EXISTS public.products_barcode_idx;
DROP INDEX IF EXISTS public.order_sheets_product_idx;
DROP INDEX IF EXISTS public.order_sheets_pending_queue_idx;
DROP INDEX IF EXISTS public.order_sheets_keyset_idx;
DROP INDEX IF EXISTS public.order_sheets_invoice_idx;
DROP INDEX IF EXISTS public.order_sheets_created_by_idx;
DROP INDEX IF EXISTS public.notes_user_status_idx;
DROP INDEX IF EXISTS public.notes_created_at_idx;
DROP INDEX IF EXISTS public.invoices_series_number_uq;
DROP INDEX IF EXISTS public.invoices_keyset_idx;
DROP INDEX IF EXISTS public.invoices_created_by_idx;
DROP INDEX IF EXISTS public.idempotency_keys_created_at_idx;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.suppliers DROP CONSTRAINT IF EXISTS suppliers_pkey;
ALTER TABLE IF EXISTS ONLY public.special_orders DROP CONSTRAINT IF EXISTS special_orders_pkey;
ALTER TABLE IF EXISTS ONLY public.refresh_tokens DROP CONSTRAINT IF EXISTS refresh_tokens_pkey;
ALTER TABLE IF EXISTS ONLY public.purchase_requests DROP CONSTRAINT IF EXISTS purchase_requests_pkey;
ALTER TABLE IF EXISTS ONLY public.purchase_orders DROP CONSTRAINT IF EXISTS purchase_orders_pkey;
ALTER TABLE IF EXISTS ONLY public.purchase_order_lines DROP CONSTRAINT IF EXISTS purchase_order_lines_pkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_pkey;
ALTER TABLE IF EXISTS ONLY public.order_sheets DROP CONSTRAINT IF EXISTS order_sheets_pkey;
ALTER TABLE IF EXISTS ONLY public.notes DROP CONSTRAINT IF EXISTS notes_pkey;
ALTER TABLE IF EXISTS ONLY public.invoices DROP CONSTRAINT IF EXISTS invoices_pkey;
ALTER TABLE IF EXISTS ONLY public.invoice_sequences DROP CONSTRAINT IF EXISTS invoice_sequences_pkey;
ALTER TABLE IF EXISTS ONLY public.idempotency_keys DROP CONSTRAINT IF EXISTS idempotency_keys_user_id_key_pk;
ALTER TABLE IF EXISTS ONLY public._prisma_migrations DROP CONSTRAINT IF EXISTS _prisma_migrations_pkey;
ALTER TABLE IF EXISTS ONLY drizzle.__drizzle_migrations DROP CONSTRAINT IF EXISTS __drizzle_migrations_pkey;
ALTER TABLE IF EXISTS drizzle.__drizzle_migrations ALTER COLUMN id DROP DEFAULT;
DROP TABLE IF EXISTS public.users;
DROP TABLE IF EXISTS public.suppliers;
DROP TABLE IF EXISTS public.special_orders;
DROP TABLE IF EXISTS public.refresh_tokens;
DROP TABLE IF EXISTS public.purchase_requests;
DROP TABLE IF EXISTS public.purchase_orders;
DROP TABLE IF EXISTS public.purchase_order_lines;
DROP TABLE IF EXISTS public.products;
DROP TABLE IF EXISTS public.order_sheets;
DROP TABLE IF EXISTS public.notes;
DROP TABLE IF EXISTS public.invoices;
DROP TABLE IF EXISTS public.invoice_sequences;
DROP TABLE IF EXISTS public.idempotency_keys;
DROP TABLE IF EXISTS public._prisma_migrations;
DROP SEQUENCE IF EXISTS drizzle.__drizzle_migrations_id_seq;
DROP TABLE IF EXISTS drizzle.__drizzle_migrations;
DROP TYPE IF EXISTS public.user_role;
DROP TYPE IF EXISTS public.special_order_status;
DROP TYPE IF EXISTS public.purchase_request_status;
DROP TYPE IF EXISTS public.po_status;
DROP TYPE IF EXISTS public.order_sheet_status;
DROP EXTENSION IF EXISTS pg_trgm;
DROP SCHEMA IF EXISTS drizzle;
--
-- Name: drizzle; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA drizzle;


--
-- Name: pg_trgm; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;


--
-- Name: EXTENSION pg_trgm; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_trgm IS 'text similarity measurement and index searching based on trigrams';


--
-- Name: order_sheet_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.order_sheet_status AS ENUM (
    'pending',
    'invoiced',
    'shortage'
);


--
-- Name: po_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.po_status AS ENUM (
    'PENDING',
    'PARTIAL',
    'COMPLETED'
);


--
-- Name: purchase_request_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.purchase_request_status AS ENUM (
    'Pending',
    'Ordered',
    'Cancelled'
);


--
-- Name: special_order_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.special_order_status AS ENUM (
    'PENDING',
    'SOURCING',
    'ORDERED',
    'RESOLVED'
);


--
-- Name: user_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_role AS ENUM (
    'Admin',
    'Pharmacist',
    'DataEntry'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: __drizzle_migrations; Type: TABLE; Schema: drizzle; Owner: -
--

CREATE TABLE drizzle.__drizzle_migrations (
    id integer NOT NULL,
    hash text NOT NULL,
    created_at bigint
);


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE; Schema: drizzle; Owner: -
--

CREATE SEQUENCE drizzle.__drizzle_migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: drizzle; Owner: -
--

ALTER SEQUENCE drizzle.__drizzle_migrations_id_seq OWNED BY drizzle.__drizzle_migrations.id;


--
-- Name: _prisma_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public._prisma_migrations (
    id character varying(36) NOT NULL,
    checksum character varying(64) NOT NULL,
    finished_at timestamp with time zone,
    migration_name character varying(255) NOT NULL,
    logs text,
    rolled_back_at timestamp with time zone,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    applied_steps_count integer DEFAULT 0 NOT NULL
);


--
-- Name: idempotency_keys; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.idempotency_keys (
    user_id uuid NOT NULL,
    key character varying(128) NOT NULL,
    scope character varying(64) NOT NULL,
    request_hash character(64) NOT NULL,
    response_status smallint,
    response_body jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: invoice_sequences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.invoice_sequences (
    series character varying(16) NOT NULL,
    counter bigint DEFAULT 0 NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT invoice_sequences_counter_nonneg CHECK ((counter >= 0))
);


--
-- Name: invoices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.invoices (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    series character varying(16) NOT NULL,
    invoice_number bigint NOT NULL,
    total numeric(15,2) NOT NULL,
    line_count integer NOT NULL,
    created_by uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT invoices_line_count_pos CHECK ((line_count > 0)),
    CONSTRAINT invoices_number_pos CHECK ((invoice_number > 0)),
    CONSTRAINT invoices_total_nonneg CHECK ((total >= (0)::numeric))
);


--
-- Name: notes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notes (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    text text NOT NULL,
    is_completed boolean DEFAULT false NOT NULL,
    user_id uuid NOT NULL,
    created_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: order_sheets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_sheets (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    product_id uuid NOT NULL,
    quantity numeric(15,2) NOT NULL,
    unit_price numeric(15,2) NOT NULL,
    stock_snapshot numeric(15,2) NOT NULL,
    status public.order_sheet_status DEFAULT 'pending'::public.order_sheet_status NOT NULL,
    notes character varying(2000),
    invoice_id uuid,
    created_by uuid NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    line_total numeric(15,2) GENERATED ALWAYS AS (round((quantity * unit_price), 2)) STORED NOT NULL,
    CONSTRAINT order_sheets_invoice_consistency CHECK (((status = 'invoiced'::public.order_sheet_status) = (invoice_id IS NOT NULL))),
    CONSTRAINT order_sheets_invoiced_not_deleted CHECK ((NOT ((status = 'invoiced'::public.order_sheet_status) AND (deleted_at IS NOT NULL)))),
    CONSTRAINT order_sheets_quantity_pos CHECK ((quantity > (0)::numeric)),
    CONSTRAINT order_sheets_unit_price_nonneg CHECK ((unit_price >= (0)::numeric))
);


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    item_name character varying(255) NOT NULL,
    stock numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    barcode character varying(64),
    trade_name character varying(255),
    bonus character varying(64),
    CONSTRAINT products_barcode_nonempty CHECK ((char_length(btrim((barcode)::text)) > 0)),
    CONSTRAINT products_trade_name_nonempty CHECK ((char_length(btrim((trade_name)::text)) > 0))
);


--
-- Name: purchase_order_lines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.purchase_order_lines (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    purchase_order_id uuid NOT NULL,
    item_id uuid NOT NULL,
    sku character varying(64),
    barcode character varying(64),
    item_name character varying(255) NOT NULL,
    trade_name character varying(255),
    quantity numeric(15,2) NOT NULL,
    request_count integer NOT NULL,
    is_received boolean DEFAULT false NOT NULL,
    CONSTRAINT purchase_order_lines_quantity_pos CHECK ((quantity > (0)::numeric)),
    CONSTRAINT purchase_order_lines_request_count_pos CHECK ((request_count > 0))
);


--
-- Name: purchase_orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.purchase_orders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    series character varying(16) NOT NULL,
    supplier_id uuid NOT NULL,
    supplier_name character varying(255) NOT NULL,
    supplier_contact character varying(255),
    notes character varying(2000),
    line_count integer NOT NULL,
    created_by uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    supplier_address character varying(500),
    po_sequence bigint NOT NULL,
    po_number character varying(40) GENERATED ALWAYS AS ((((series)::text || '-'::text) ||
CASE
    WHEN (po_sequence < 1000000) THEN lpad((po_sequence)::text, 6, '0'::text)
    ELSE (po_sequence)::text
END)) STORED NOT NULL,
    status public.po_status DEFAULT 'PENDING'::public.po_status NOT NULL,
    receipt_image_url character varying(500),
    source_receipt_no character varying(100),
    CONSTRAINT purchase_orders_line_count_pos CHECK ((line_count > 0))
);


--
-- Name: purchase_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.purchase_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    product_id uuid NOT NULL,
    quantity numeric(15,2) NOT NULL,
    notes character varying(2000),
    status public.purchase_request_status DEFAULT 'Pending'::public.purchase_request_status NOT NULL,
    requested_by uuid NOT NULL,
    purchase_order_id uuid,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT purchase_requests_po_consistency CHECK (((status = 'Ordered'::public.purchase_request_status) = (purchase_order_id IS NOT NULL))),
    CONSTRAINT purchase_requests_quantity_pos CHECK ((quantity > (0)::numeric))
);


--
-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.refresh_tokens (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    family_id uuid NOT NULL,
    token_hash character(64) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    session_expires_at timestamp with time zone NOT NULL,
    revoked_at timestamp with time zone,
    revoked_reason character varying(16),
    replaced_by_id uuid,
    user_agent character varying(512),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT refresh_tokens_expiry_bounded CHECK ((expires_at <= session_expires_at)),
    CONSTRAINT refresh_tokens_revocation_consistency CHECK (((revoked_at IS NULL) = (revoked_reason IS NULL)))
);


--
-- Name: special_orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.special_orders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    item_name character varying(255) NOT NULL,
    notes text,
    status public.special_order_status DEFAULT 'PENDING'::public.special_order_status NOT NULL,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT special_orders_item_name_nonempty CHECK ((char_length(btrim((item_name)::text)) > 0))
);


--
-- Name: suppliers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.suppliers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(255) NOT NULL,
    contact_info character varying(255),
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    address character varying(500),
    CONSTRAINT suppliers_name_nonempty CHECK ((char_length(btrim((name)::text)) > 0))
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    email character varying(254) NOT NULL,
    password_hash text NOT NULL,
    role public.user_role DEFAULT 'DataEntry'::public.user_role NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    version integer DEFAULT 1 NOT NULL,
    permissions text[] DEFAULT ARRAY[]::text[]
);


--
-- Name: __drizzle_migrations id; Type: DEFAULT; Schema: drizzle; Owner: -
--

ALTER TABLE ONLY drizzle.__drizzle_migrations ALTER COLUMN id SET DEFAULT nextval('drizzle.__drizzle_migrations_id_seq'::regclass);


--
-- Data for Name: __drizzle_migrations; Type: TABLE DATA; Schema: drizzle; Owner: -
--

COPY drizzle.__drizzle_migrations (id, hash, created_at) FROM stdin;
\.


--
-- Data for Name: _prisma_migrations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public._prisma_migrations (id, checksum, finished_at, migration_name, logs, rolled_back_at, started_at, applied_steps_count) FROM stdin;
00d5bf5f-3911-4cca-9596-906af40f1a4a	6cdb2e981ff4b797571e90e8c2e24c6147333e519851cf5978d1aaf83c1f4e19	2026-11-05 09:27:08.85304+03	20261104000000_init		\N	2026-11-05 09:27:08.85304+03	0
f59eddec-70ed-424e-a6df-127abf4e6e17	122d743a0403e77ad7e0ed9447f5b8826f2fbdbc55612d936eff004dd13c2eec	2026-11-05 09:48:06.990034+03	20261105064630_sync	\N	\N	2026-11-05 09:48:06.925695+03	1
aed1b87e-1ef3-4bdf-a374-8ab91f4936e0	4e05f5cf86a42ec4757acbcc86810405c37b5bdad3cf0fb2ba20f1ddb760bf3a	2026-11-05 10:28:12.525948+03	20261105100000_order_sheet_shortage	\N	\N	2026-11-05 10:28:12.513005+03	1
10c0b265-783f-48a3-80a8-ee3274d2fc53	9609cea8292d465868d3379f014357a00585ed17340c973b4996b5d53c2cdee6	\N	20261108100000_create_notes	A migration failed to apply. New migrations cannot be applied before the error is recovered from. Read more about how to resolve migration issues in a production database: https://pris.ly/d/migrate-resolve\n\nMigration name: 20261108100000_create_notes\n\nDatabase error code: 42P07\n\nDatabase error:\nERROR: relation "notes" already exists\n\nDbError { severity: "ERROR", parsed_severity: Some(Error), code: SqlState(E42P07), message: "relation \\"notes\\" already exists", detail: None, hint: None, position: None, where_: None, schema: None, table: None, column: None, datatype: None, constraint: None, file: Some("heap.c"), line: Some(1162), routine: Some("heap_create_with_catalog") }\n\n   0: sql_schema_connector::apply_migration::apply_script\n           with migration_name="20261108100000_create_notes"\n             at schema-engine\\connectors\\sql-schema-connector\\src\\apply_migration.rs:113\n   1: schema_commands::commands::apply_migrations::Applying migration\n           with migration_name="20261108100000_create_notes"\n             at schema-engine\\commands\\src\\commands\\apply_migrations.rs:95\n   2: schema_core::state::ApplyMigrations\n             at schema-engine\\core\\src\\state.rs:255	\N	2026-11-11 11:15:14.610122+03	0
\.


--
-- Data for Name: idempotency_keys; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.idempotency_keys (user_id, key, scope, request_hash, response_status, response_body, created_at) FROM stdin;
f2292402-cc74-4126-9627-99ef1fbd14ca	shortage_b88991f5-6ab5-4ada-bb8f-9e709d08c1f7_1	order_sheets.move_to_shortage	190a3f456a1bbb8c1395601ae95b0075d2fb9311ab4e1b76317f33d16b66dfb1	200	{"orderSheet": {"id": "b88991f5-6ab5-4ada-bb8f-9e709d08c1f7", "notes": null, "status": "shortage", "version": 2, "quantity": "1.00", "createdAt": "2026-11-15T08:48:55.127Z", "createdBy": {"id": "f2292402-cc74-4126-9627-99ef1fbd14ca", "role": "Admin", "email": "admin@admin.com"}, "invoiceId": null, "lineTotal": "0.00", "productId": "fff3063e-48aa-45c5-b3e2-337d6eea529e", "unitPrice": "0.00", "updatedAt": "2026-11-15T08:49:16.285Z", "productSku": "3504105024932", "stockSnapshot": "18.00", "productBarcode": "3504105024932", "productItemName": "medical supply", "productTradeName": "Vtamin Barrier Cream enfant 100ml  (Mustela)"}, "purchaseRequest": {"id": "ce8a7fe4-3c0e-4017-83ee-5791a7f2c58b", "notes": null, "status": "Pending", "version": 1, "quantity": "1.00", "createdAt": "2026-11-15T11:49:16.276Z", "productId": "fff3063e-48aa-45c5-b3e2-337d6eea529e", "updatedAt": "2026-11-15T11:49:16.276Z", "productSku": "3504105024932", "requestedBy": {"id": "f2292402-cc74-4126-9627-99ef1fbd14ca", "role": "Admin", "email": "admin@admin.com"}, "productBonus": "15", "productStock": "18.00", "productBarcode": "3504105024932", "productItemName": "medical supply", "purchaseOrderId": null, "productTradeName": "Vtamin Barrier Cream enfant 100ml  (Mustela)"}}	2026-11-15 08:49:16.28+03
f2292402-cc74-4126-9627-99ef1fbd14ca	5336189a-2c76-4cbc-9166-cd3516d65887	purchase_orders.create	7b9d87958a237760a2c074a3dd3a4c65b5877638448e2e734f980de29616cd25	201	{"id": "5f33f57f-2b24-4f5c-975e-010903a44fd3", "lines": [{"id": "0826636e-12b8-4e07-a179-62f6a2c159d0", "sku": "3504105024932", "bonus": "15", "barcode": "3504105024932", "itemName": "medical supply", "quantity": "1.00", "productId": "fff3063e-48aa-45c5-b3e2-337d6eea529e", "tradeName": "Vtamin Barrier Cream enfant 100ml  (Mustela)", "isReceived": false, "requestCount": 1}], "notes": null, "series": "PO", "status": "PENDING", "poNumber": "PO-000012", "sequence": 12, "createdAt": "2026-11-15T08:55:16.777Z", "createdBy": {"id": "f2292402-cc74-4126-9627-99ef1fbd14ca", "role": "Admin", "email": "admin@admin.com"}, "lineCount": 1, "requestIds": ["ce8a7fe4-3c0e-4017-83ee-5791a7f2c58b"], "supplierId": "6dd4e96d-717e-4d03-af15-9fd001f49c88", "supplierName": "A.M.A KOGAY AHMAD", "receiptImageUrl": null, "sourceReceiptNo": null, "supplierAddress": null, "supplierContact": null}	2026-11-15 08:55:16.746+03
f2292402-cc74-4126-9627-99ef1fbd14ca	a2da53b4-df48-4725-8ae2-b168d799ece5	order_sheets.create_batch	9741f681cdb7977a437a711da38b95e48003a6723d4e4e13dfa8c4a8f37a9613	201	{"items": [{"id": "b88991f5-6ab5-4ada-bb8f-9e709d08c1f7", "notes": null, "status": "pending", "version": 1, "quantity": "1.00", "createdAt": "2026-11-15T08:48:55.127Z", "createdBy": {"id": "f2292402-cc74-4126-9627-99ef1fbd14ca", "role": "Admin", "email": "admin@admin.com"}, "invoiceId": null, "lineTotal": "0.00", "productId": "fff3063e-48aa-45c5-b3e2-337d6eea529e", "unitPrice": "0.00", "updatedAt": "2026-11-15T08:48:55.127Z", "productSku": "3504105024932", "stockSnapshot": "18.00", "productBarcode": "3504105024932", "productItemName": "medical supply", "productTradeName": "Vtamin Barrier Cream enfant 100ml  (Mustela)"}]}	2026-11-15 08:48:55.112+03
\.


--
-- Data for Name: invoice_sequences; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.invoice_sequences (series, counter, updated_at) FROM stdin;
INV	0	2026-11-04 12:21:41.299417+03
PO	12	2026-11-15 08:55:16.761+03
\.


--
-- Data for Name: invoices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.invoices (id, series, invoice_number, total, line_count, created_by, created_at) FROM stdin;
\.


--
-- Data for Name: notes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.notes (id, text, is_completed, user_id, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: order_sheets; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_sheets (id, product_id, quantity, unit_price, stock_snapshot, status, notes, invoice_id, created_by, version, created_at, updated_at, deleted_at) FROM stdin;
9bb2a361-4d5a-48a1-af1c-5612fb0cdaa2	6fdfaa5f-6545-4cb8-a4b5-cf8aa0da02b8	1.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-04 14:28:08.775202+03	2026-11-05 07:32:13.605+03	\N
e52f194d-21de-47ac-8ddc-065eb6837185	fc7d746a-ed47-49da-8cc7-3edd3215e45f	2.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 06:36:00.517+03	2026-11-07 06:36:49.086+03	\N
4d14af90-e360-4f97-ada0-880b3c7b3a6c	dc9230e5-b424-4f2c-9171-349cb9ea40ac	1.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 06:36:00.517+03	2026-11-07 06:36:50.754+03	\N
11bc640b-600a-405a-ba77-010414fd94de	dd5513d7-d4ee-4927-a580-c103d0165bc1	1.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 06:36:00.517+03	2026-11-07 06:36:52.045+03	\N
c9dc6b40-169a-48b9-990b-8d3da47924ac	fd0faefd-e2bb-44a1-80df-69a919df01f3	1.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 06:34:12.7+03	2026-11-07 06:36:53.494+03	\N
47b56020-1b6d-48aa-90a2-efde52240f57	ffa8dec4-5734-416d-b7f9-f2dfb0d2fa59	45.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-04 14:25:13.734331+03	2026-11-07 06:36:54.895+03	\N
1bc10e90-010e-4037-ada4-9b216a47177b	fff3063e-48aa-45c5-b3e2-337d6eea529e	1.00	0.00	0.00	pending	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 06:51:23.418+03	2026-11-07 07:44:17.701+03	2026-11-07 07:44:17.701+03
7217b9c7-faf1-4b15-b849-8cd35c92de16	fff3063e-48aa-45c5-b3e2-337d6eea529e	1.00	0.00	0.00	pending	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 07:46:16.132+03	2026-11-07 07:46:20.271+03	2026-11-07 07:46:20.271+03
49aa1fd4-58e2-4a39-a216-7fab1fc94744	fdf054b6-e283-46a5-904a-540c2d47bc1b	1.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 07:49:16.804+03	2026-11-07 07:49:32.384+03	\N
29c76329-b3e2-4b1f-9a22-7e88e83cbd6c	fbae52e0-59f4-4f32-95f5-b32b15a938d8	1.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 07:49:16.804+03	2026-11-07 07:49:33.476+03	\N
d1a98c36-460b-4f3d-a57e-30d2804ca0ab	dff39a72-1c7f-4d1f-8306-8ef65c345493	1.00	0.00	15.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 08:30:47.005+03	2026-11-07 08:31:00.851+03	\N
650800df-aac1-497e-a832-374e474d44d0	e1dcc980-03c0-4967-87b2-fb217ca504f0	1.00	0.00	12.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 08:30:47.005+03	2026-11-07 08:31:02.827+03	\N
566adba3-b1ac-4519-851e-114e93af3330	e16d3ecd-3284-49a8-bd9c-4caaf819c18f	1.00	0.00	12.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 08:30:47.005+03	2026-11-07 08:31:03.523+03	\N
c97a0fa0-8696-493a-a848-747e6c04c671	f0254e9a-e8d7-4147-b84a-5ffe99be5281	1.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 08:30:23.069+03	2026-11-07 08:31:04.277+03	\N
48d1ca43-882e-435a-aa8b-4b03628a024b	f9d0b433-2841-42f9-95c2-24afb2a1d0eb	1.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 08:30:23.069+03	2026-11-07 08:31:05.019+03	\N
22127ca4-b364-46fc-b4ee-4a679315ac1d	fc7d746a-ed47-49da-8cc7-3edd3215e45f	1.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 08:30:23.069+03	2026-11-07 08:31:05.808+03	\N
8882578b-0d28-4ba2-967f-541429a271ec	fc7d746a-ed47-49da-8cc7-3edd3215e45f	1.00	0.00	2155.00	shortage	zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 09:29:58.007+03	2026-11-07 09:30:19.939+03	\N
d4f87994-7293-4240-b183-7e388d5124bc	d59bb045-1e3a-419f-93ad-15725dcd8328	25.00	0.00	14.00	shortage	test	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 12:31:09.809+03	2026-11-07 12:32:39.395+03	\N
97b08b8c-6e2d-4829-a2f5-b00170cea9db	ffa8dec4-5734-416d-b7f9-f2dfb0d2fa59	1.00	0.00	0.00	pending	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 08:45:15.635+03	2026-11-07 12:41:39.809+03	2026-11-07 12:41:39.809+03
856bfdb5-e18b-4a08-8dda-b6275b39d6aa	f27f7fac-4a5b-4708-a58d-f98c45af1301	14.00	0.00	52.00	pending	asdasdasdasdasd	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 09:01:44.902+03	2026-11-07 12:41:42.117+03	2026-11-07 12:41:42.117+03
fd663400-095b-4e2c-bf18-362ebbdaab08	f9d0b433-2841-42f9-95c2-24afb2a1d0eb	1.00	0.00	32.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 12:41:29.227+03	2026-11-07 12:41:44.328+03	\N
5169f26b-dd86-4ef8-b245-c7267fb5f384	ffa8dec4-5734-416d-b7f9-f2dfb0d2fa59	10.00	0.00	15.00	shortage	just for test	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 13:45:07.143+03	2026-11-07 13:45:52.958+03	\N
20fbd3bf-af2a-400c-bdf0-858ae4e35b6f	be105a6c-7ed8-4fe7-a8d7-4f1fb265285d	5.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 13:45:07.143+03	2026-11-07 13:45:55.148+03	\N
ebf224fa-f40e-41f3-a53f-652be7a9a3ed	fc0ff31e-29e9-474c-9432-5eff56c87095	1.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 13:50:23.429+03	2026-11-07 13:50:31.054+03	\N
9fb2cfb0-5f2f-46a6-b863-fb0fc74877a7	fcf11bf5-1c98-481e-8f1f-982308c5d4d7	1.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 13:50:23.429+03	2026-11-07 13:50:33.151+03	\N
9d9f17c3-095e-4ace-92e2-c6a02825f061	fd4d745a-184b-4b04-aa01-b6c885a53158	1.00	0.00	0.00	pending	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 13:50:23.429+03	2026-11-07 13:50:45.844+03	2026-11-07 13:50:45.844+03
c7944838-7a37-4281-9cbd-39bed905594c	d5a6e7a1-fa7b-4fd3-a173-968c8d8ae036	1.00	0.00	0.00	pending	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-07 13:53:50.392+03	2026-11-07 14:01:52.759+03	2026-11-07 14:01:52.759+03
6bf7e7e4-ef7b-4f4f-8c3a-f7925f4afb2d	fff3063e-48aa-45c5-b3e2-337d6eea529e	1.00	0.00	16.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-10 13:42:33.648+03	2026-11-10 13:44:45.207+03	\N
d5bec9d2-c3b0-444f-a1e3-21f6759c00b5	5c8a6f77-a3de-490b-8eb9-c7616842c24f	1.00	0.00	0.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-11 08:43:33.593+03	2026-11-11 08:43:43.391+03	\N
54eec90a-1d60-45ba-8673-184ed6bf3ab1	fff3063e-48aa-45c5-b3e2-337d6eea529e	1.00	0.00	17.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-11 08:43:33.593+03	2026-11-11 08:43:47.337+03	\N
d8b5efa6-d4cf-4096-a7e9-20b77aa7799c	3cebff4c-375a-462c-a562-c6925628f641	1.00	0.00	0.00	pending	\N	\N	29a5cc48-0bdb-4e5a-adb9-4c2f1178f8eb	2	2026-11-11 08:46:12.839+03	2026-11-11 08:46:52.03+03	2026-11-11 08:46:52.03+03
2e30af44-0b5a-432d-84e0-755b3cbf4dad	5c8a6f77-a3de-490b-8eb9-c7616842c24f	1.00	0.00	1.00	pending	\N	\N	29a5cc48-0bdb-4e5a-adb9-4c2f1178f8eb	2	2026-11-11 08:46:12.839+03	2026-11-11 08:46:53.403+03	2026-11-11 08:46:53.403+03
b88991f5-6ab5-4ada-bb8f-9e709d08c1f7	fff3063e-48aa-45c5-b3e2-337d6eea529e	1.00	0.00	18.00	shortage	\N	\N	f2292402-cc74-4126-9627-99ef1fbd14ca	2	2026-11-15 08:48:55.127+03	2026-11-15 08:49:16.285+03	\N
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.products (id, item_name, stock, version, created_at, updated_at, deleted_at, barcode, trade_name, bonus) FROM stdin;
e16d3ecd-3284-49a8-bd9c-4caaf819c18f	fusidic acid	13.00	4	2026-11-04 13:52:55.322142+03	2026-11-07 08:30:37.322+03	\N	121540	SODIUM FUSIDATE 15G OINT (DIJLA PHARMA )	\N
5c8a6f77-a3de-490b-8eb9-c7616842c24f	Pregabalin , Methylcobalamin and Etoricoxib	1.00	7	2026-11-04 13:52:55.322142+03	2026-11-11 08:46:53.406+03	\N	5061003690563	NEUROXIB TAB(AANYA )	\N
dff39a72-1c7f-4d1f-8306-8ef65c345493	Amoxicillin+clavulanate	16.00	4	2026-11-04 13:52:55.322142+03	2026-11-07 08:30:34.736+03	\N	8435232356649	CLAVUNOR 875MG/125MG 10TAB (NORMON)	\N
fff3063e-48aa-45c5-b3e2-337d6eea529e	medical supply	19.00	12	2026-11-04 13:52:55.322142+03	2026-11-15 08:49:16.29+03	\N	3504105024932	Vtamin Barrier Cream enfant 100ml  (Mustela)	15
f27f7fac-4a5b-4708-a58d-f98c45af1301	Multivitamin +Cyproheptadin HCL	52.00	3	2026-11-04 13:52:55.322142+03	2026-11-07 09:01:39.052+03	\N	4260297470122	Vitarix liquid 200ml e (approved)	\N
3cebff4c-375a-462c-a562-c6925628f641	dexamethasone	0.00	4	2026-11-04 13:52:55.322142+03	2026-11-11 08:46:52.034+03	\N	122606	ASDOXEN 0.5MG/5ML 100ML SYRUP(ASWAR AL KHALEJ)	\N
fc7d746a-ed47-49da-8cc7-3edd3215e45f	empagliflozin	2156.00	4	2026-11-04 13:52:55.322142+03	2026-11-07 09:29:49.447+03	\N	123324	EMEL 25/5 MG TAB (HELIX)	\N
fdf054b6-e283-46a5-904a-540c2d47bc1b	Mometasone	1.00	3	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281263095352	elica cream 30g 0.1% w/w (jamjoom pharma)	\N
d59bb045-1e3a-419f-93ad-15725dcd8328	montelukast+levocetrizin	39.00	4	2026-11-04 13:52:55.322142+03	2026-11-07 12:30:54.855+03	\N	8906122281094	AIRWELL 14 TABLETS(FITWEL)	\N
ffa8dec4-5734-416d-b7f9-f2dfb0d2fa59	Valproic acid	25.00	4	2026-11-04 13:52:55.322142+03	2026-11-07 13:41:57.014+03	\N	3664798021899	Depakine Tab 500mg (Sanofi) France	\N
d06f283b-34dc-4f0e-8fd2-7409a4184234	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	44	latex foley balloon catheter	\N
1a66ce95-a4db-4b20-85cc-5737f4e154a9	insuline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	BH85	HUMULIN N 100 UNITS(LILLY)	\N
83ddd8b2-f27d-4b22-97d2-30a221a4600c	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	115780	BANDAGE 10CM	\N
f8ef4817-0774-4e8b-b519-7394c61bc383	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	102137	d5	\N
8ae42915-fe71-4fd9-add1-6df92f39794d	Risperidone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5906720536858	RISPERON 1MG TAN(LEKAM)	\N
a2b39cb7-8e5a-4cbd-97e7-f013d9aa3780	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118173	DIBASE 300000 IU AMP (ABIOGEN)	\N
1745d258-222b-4369-bd5a-24fcf76fd7a2	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107930	tepe awe	\N
62ed2b82-e0f0-4e54-96b4-d41a24490511	Sertraline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118555	PRELOFT 50MG 30TAB (HELIX)	\N
cc8450d8-32c8-480f-9e4e-bacefee6cd4e	levonorgestrel+ethinyl estradiol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6118000170563	diane- 35 mg tablet (bayer) france	\N
2b602fc7-adf9-4300-b2d9-c8693520cdb5	magnesium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	111791	Magnesium sulfate 15% AMP	\N
0223e64c-e13c-4f52-ac55-8ff0e4d13d82	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5906323004884	COENZYME Q10 30ML SERUM(AVA)	\N
8ed80a54-2e4a-48c7-94a4-4de4a1755742	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8698712457551	baby enema early childhood 3 bottles (turkey)	\N
77fddf92-927d-4bb8-9b26-bc87c15b4062	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8427426055889	VITIS ANTICARIES 100ML TOOTH PASTE	\N
28345511-d23a-4828-833a-0e3877403f65	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437011329233	BABE HYDRO 24H REACTIVE SKIN CREAM(BABE)	\N
f6571083-201f-4229-bd02-ce8bf84b1374	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260602100902	HALLUX VALGUS SPLINT 10 100	\N
328911ef-94e1-42ba-a64a-5a7909532e50	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060072086710	FLUORODINE ULTRA ACTIVE TOOTH PASTE	\N
cd817550-f636-40e5-8ba8-820e9f3ea0ed	bisacodyl	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820014490095	Bisacodyl Supp 10mg (Lekhim)	\N
7aa8491a-50c8-4965-ac9f-8e77c12a0aa1	dexamethasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	SDI-06EOO008	DEXON 100ML SYRUP (SDI)	\N
ee10dd8d-a4ac-40a6-b8cd-c168e4f83a4b	SHAMPOO	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8013134009490	FOLTENE CONDITIONER HAIR BEAUTIFIER 180ML (FOLTENE)	\N
ff023971-89fb-4e37-894e-d27590f22a0e	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683210950055	CLEANSE Alovera	\N
6f2e6de0-a236-451a-9542-0a796d4af7ba	condom	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9556564800040	CAREX Powershot delay 12 pieces	\N
363624b2-15f8-4ef2-970e-860bc3126fa8	clobetasol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8902399003575	DERMORAN OINTMENT 25G OINT (BRAWN)	\N
5eb93132-de35-4fbd-b955-2ad652d4ed08	heparin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	119976	HEPARINOL 5000 IU /ML 5ML(AIN MEDICARE)	\N
eb12fb23-e3c5-4d28-b564-02789fa8c10b	NEFOPAM	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6192012111516	NEFOMED 20MG/2ML 5 AMP (UNIMED)	\N
01e95f21-4e6a-4cef-9283-7b6d18e9e245	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4011200243902	DENTAGRAD COLGATE 100ML TOOTH PASTE	\N
3851dc44-7a74-4bd4-9289-e30d0bedd4ac	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699680590028	vitamin D3 400iu puff (well care)	\N
3a9f787a-2602-40a6-8f29-1f9e9b48a1a2	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105581	qalam CD(SCHNEIDER)	\N
395d014f-5efa-4444-8752-855dab6170b1	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3337872411083	EFFACLAR (MOUSSANT PURIFIANT) foaming gel(la roche)	\N
0be8e064-dfe9-45d2-b934-cf92cd1018d8	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	109830	Lip Balm Vitamin C (LEW)	\N
7e78ce80-eab4-49a2-9d82-639163b6f211	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7501043162227	SensiLacer toothpast gingival	\N
8ec873d7-d123-43ba-9745-619c7c70530f	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6262445300945	Bonex Condom	\N
cdfd0f93-ab4b-4fa5-9382-cff0ad9e6417	paracetamol,pseudoephdrine,chlorpheniramine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906103770623	REO COLD TAB 500/4/10 MG (INDIA)	\N
2dac8e4f-e8bf-47df-b8f2-4b707479339f	acetaminophen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5028763008076	Tongue Cleaner Wisdom	\N
a6ed3d48-a846-4fef-83dc-d796a995f4bb	Gentamicin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906109638071	Gentanova-20mg/2ml amp (Novatra PHarma)	\N
786e325e-c67b-4ad2-b7f4-542620eae983	Diclofenac Potasium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7603587452694	Potafast 50MG -30SACHET (MIpharma)	\N
99ca814e-8227-4e5b-8bbb-8c3e2b601b84	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	724087789336	Diclinov 75mg/3ml -Novale Pharma	\N
22528c0b-9177-4a99-9d8d-149b0f4ae13f	progesterone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251617000240	Diane 35 tablet (BAYER)	\N
dd49a6c6-62c6-49fc-abf4-95773276b942	metronidazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221094503329	ENTOPHAR 500MG 5 SUPP(PHARAONIA)	\N
0fb3b874-7fe5-440b-a4f1-a9fe79500c39	Imipramine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	89023990037181	TOFRA-BRAN 25MG 50TAB (BRAWN)	\N
d4521601-0bcf-47f8-98ee-6e61f7789a9b	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	119982	VITAMION D3 50000 IU 8 CAP (VITA THRIVE)	\N
29ced597-acec-442e-a6ae-7eaf4b22aaf3	plant extract	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4009932922936	RIBOSAN 100ml cough syrup (Doppel herz aktiv)germany	\N
63e7d663-8f51-4eea-a608-89db6cb52822	calcium&vitamin D	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107921	D3 Plan 10,000IU (Planta Pharma)	\N
f3bc6ba1-d7f3-425e-a972-1c0415c6e5c3	urea	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3401399521799	Urelia Baume 50% (isispharma)	\N
ce1b3009-255d-43bd-83d4-8f9046d18005	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	103265	QALAM JAF	\N
32eeecf3-bd70-4a98-9890-b037f9b7155a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	103308	guedel airway	\N
a6797f63-d4db-4dd6-8f12-3ada0ede2617	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	nebuli	nebulizer mask	\N
c6d22131-8a00-4a09-8807-e0d9fdbbfeaa	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118507	RIEBAL-D 10 TAB (SAMARA)	\N
d6af9ef7-ded0-4510-a252-4357b616b58f	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3700281703443	topicrem HYDRA+(ULTRA-MOISTURIZING)SERUM	\N
638237fa-e322-418d-92b9-8b95a2c082fc	Amoxicillin+clavulanate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6921875004501	AMOXICILLIN+CLAVULONIC ACID 1G 1 VIAL (REYOUNG)	\N
32473d15-fa00-4fdf-83be-fe81f5cdfd3d	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	1010	easy medical 10*10 cm 50pcs	\N
606f3553-df07-4f3c-b50f-e85f8fe52a23	Letrozole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002232073	LETROMARA 2.5mg tablet (farmak)	\N
669644c3-b5a7-4dee-9c31-ad8ab276b0d2	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	103756	lastek	\N
6486069b-69bd-42e7-8713-c3a04624680d	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5012617013613	Glyceryl Trinitrate 500micro-g 100tab (Accord)	\N
295c4fb8-368d-4c26-a4b1-718a6cbbcb98	Valsartan+Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253014201275	Vampress 160/5mg (Sana Pharma)	\N
4f3ede02-12a9-4c29-8961-13d7623a8f5c	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6973519930462	Gwara KUN KEDN (GOOD PIERCE)	\N
c3e9a3b9-c34a-4710-b932-2f61e74e40d5	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4010439201400	LACALUT SENSTIVE TOOTH PASTE	\N
99762974-b3a2-4b4d-bc84-8ba2c3667539	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8413400011743	Advanced Booster vitamin C (Bella Aurora)	\N
8ebc1f97-f89f-4644-9337-e7d134c021a5	condom	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	coronet	coronet gold condom	\N
cc1d7de4-7b45-49a7-b8bd-ea0c31d133a2	Prednisolone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221076180227	XILONER 5MG/5ML 100ML (EUROPEN)	\N
9d699e58-6523-4815-a11d-da4cb2ad5c9a	hydrocortisone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	33-65503-01001	HYDROC 100MG  VIAL (ENOLA)	\N
8d3280de-e7b2-46d4-a730-f0b282f9cb64	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8017331054345	biorepair plus parodontgel 75ml tooth paste	\N
40b8d8f2-e199-4ed9-93e2-5ea6ca1cb9a3	pantoprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680760040014	pantactive 20mg tablet (pharmactive)	\N
adef9166-158b-4245-9333-4586873b4835	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5391523057219	similac gold HMO1 milk (abbott)	\N
82199f3a-838b-47ad-8028-a97658e994a9	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8059796190176	SUB V.D3 5000 IU 30SUBLINGUAL TAB(PHARMILANO)	\N
05050457-8780-4014-92f8-b6029ec9971a	Aciclovir	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211377107122	VIRAMED 3% EYE ointment (syria)	\N
df4c8a0b-1b64-49fc-a89d-6ffe5239bdb9	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	m30	paha polypropylene mesh 30*30	\N
28a3c5d0-f199-4f09-9cc3-8274d9d9a70f	Fluoxetine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060292740195	Fluoxetine Capsules 20mg 30 capsule(medreich)	\N
843badaf-92e8-4b0d-b1b5-b98de72ecb6a	permethrin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906103241079	permacare 5% cream	\N
57055c70-2250-4e21-bfd8-cdce4fcde43c	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	115753	D.J 3	\N
a1ff4593-8baf-4f62-8b18-62746daa1cb3	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251060005199	DICLOLIFE 12.5MG 60SUPP(RALIFE)	\N
e16651a1-adcf-409e-b338-14eceb6d241f	Mefenamic Acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9557892102479	Pontalon 500Mg Tab (ysp)	\N
9e271c3e-4bc2-425a-8d62-fa65451ea9c6	calcium gluconate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	116645	CALCIUM GLUCONATE 10% 10ML VIAL (PIONEER)	\N
ce1d98da-c691-4962-bc57-bd03ef1d5f65	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640144122751	Redormin FORTE -30TAB (LABATEC)	\N
d6673089-5f05-4e5a-901d-870a653a5a08	metronidazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6192402812412	vagilen 500mg supp (opalia pharma(	\N
2606377d-d0d8-4008-9821-4c2cc0232d26	fluticasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7796285287191	Rinisona 120doses nasal spray (ELEA)	\N
dbbf62e9-ccf0-4c85-bcc6-305d7c2c1998	clotrimazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	110454	AS-fugidin 25g(aswar)	\N
669e134c-f0a6-46b1-9574-f455c247fb4d	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055748842636	FERTIPRO GEL 6 APPLICATORS 5ML (SIERRA HEALTHCARE)	\N
70e694ff-1973-498c-97bd-843eb482722f	pioglitazone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8961100971398	PIOZER 15MG  28 TAB (HILTON)	\N
4878b339-e9ad-43b5-8de4-da1f23ef9571	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7546046211084	FEROPLUS 30SOFT GEL CAP (MSP)	\N
137091e5-6308-4792-b153-7de07d070703	RH	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101383	rhophylac 300 anti-D (csl behring)	\N
41b1a829-fe4b-4f88-9752-a24d5db7f199	caffien	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	sitaf	Sitafein 20mg/ml 10amp (vem)	\N
eda408ca-4ddd-4ae1-8ed7-60c1f20d204a	Levofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100428	NEXQUIN 500Mg Tablet (Mylan)	\N
cb06ba75-5573-424e-8d72-0900f90d93c6	torasemide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4031571068850	Toras-Denk 5mg 30 tab (Denk pharma)	\N
6a52af65-5956-4e46-a904-b8a91626aa5f	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435080010601	Acuaiss Wipes(disposable)	\N
4c71f7dc-76e2-4f78-9d0e-17ff43081a40	Drospirenone+Ethinylestradiol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9501100942371	ZAHRA 21 TABLETS (ZYNOVA)*	\N
e2e1ab70-f3ad-4bd2-8195-f2c059a390eb	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904250200918	WEPROLDOL 500MG/5ML 5 AMP(WAVE )	\N
09c89f21-7855-4544-96b6-1baa1d4ed071	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3337871324001	Vichy stress resist 50ml	\N
f053a4a4-c0ef-4021-b7de-e8da043fae84	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684302536720	Nybi D3 300,000IU - YENI PHARMA	\N
527edf63-dce6-478a-aae9-2fdb681fc3e2	Topiramate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7891317035754	Amato 25MG-60TAB (EUROFARMA)	\N
d6e89677-6324-43ec-b47f-8e62d487d93d	metronidazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221075000052	AMRIZOLE 500MG- 5 SUPP (AMRIYA)	\N
4ecaf4da-cf01-4416-8174-d919430e7fe6	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251060005182	Diclolife 25 mg Suppositories - Ralife	\N
4ab048f7-408b-444c-a928-68b300ced8a4	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	115182	NEBULIZER MASK BCHUK	\N
3bc430ff-e52d-4fa6-9442-f38f62afa9e7	ANTI MARK	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3401397588275	ISIS PHARMA BODYTONE WHITE 100ML (ISIS PHARMA)	\N
d95c048e-8b44-499a-9963-4806656d49b5	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6971476852346	Paraffin Gauze pad 10cm (Vansunmed)	\N
a3cc1fe9-4f03-4383-ba12-2a0aedab1de2	plaster	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8697950640503	KURTPLAST PLASTER	\N
3d1bd311-d858-431c-8c0e-063d74d4db8c	Meloxicam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5310090008400	Meloxilek 7.5Mg Tablet (ReplekFarm-Macedonia)	\N
3adfa391-3bc0-4223-9954-b9b89d76b7e0	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640202650080	Swisslac stage 3 premium 1-3 years  (Pharmalys laboratories)	\N
55415378-f445-458c-be50-dcafa937fe86	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060337727181	CLEAR&SIMPLE PREGNANCY TEST STICKS 2 TESTS(HEALTH POINT)	\N
ce2d1ac4-42c0-420c-913f-45d08578986a	Acetazolamide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6118000013259	Diamox 250 mg 24 tablets (cooper)	\N
63f6a991-f146-40ef-bca0-33fd47203dd0	sildenafil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111175118	KAMAGRA 100MG TABLET (AJANTA)	\N
47351990-6a02-463b-af86-a143f4c9f7e9	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200415201183	anivacene shmpoo for dandruff (aniva)	\N
7f76d56a-ac34-44ee-aa75-cef107826567	Folic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060409581529	nutrigen folic acid syrup B9 for kids (uk)	\N
d21a8164-506d-4413-ac71-468e0a893247	flubiprofen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699536090115	Majezik 100mg 15 tab (sanovel)	\N
d1beb43b-ec00-4d70-a66a-771182bc1e3e	Amoxicillin+clavulanate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684051918471	amoxicillin&clavulanic acid 1.2g vial (ALIDO)	\N
5ac52aad-8de4-4649-959d-b3e0783d1128	Folic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7649991224335	FOLID ACID -30TAB (NEWBURY)	\N
81d26e64-13d0-4e6a-b51f-03e5f9bebd93	Chlorphinramin+Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684302536676	RUMIX 10SACHETS (BEYZA)	\N
a2cb3a7e-088b-49b7-9e85-018300b6cd8e	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120629	MENA VPLUS MULTIVITAMIN	\N
143cd6b4-cc1e-4050-a47a-605c789dc922	methyl ergonovine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121673	methylergometrine maleate sterop 0.2mg/1ml (sterop)	\N
f078d708-53ad-48fe-ba48-93814b0ffb7c	dexamethasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906143684416	DETASONE AMP (ANG)	\N
cc9a3791-3730-4af8-b039-c31c5188375d	Cefalexin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906044903302	Leximark 500mg 10cap (marksan pharma)	\N
b3dd9150-0f16-4928-afea-9df56714030b	tetracycline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111256121	apcycline 250mg capsule (ajanta)	\N
cb186601-0baa-4f7d-b26a-3f2fb88c488a	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437025458028	APPETONE WESER 200ML SYRUP (WESER MEDIC)	\N
ab7864ca-183b-4a01-9eaa-2d5c44efae07	LULICONAZOL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111086346	LICOBA 30G CREAM (AJANTA)	\N
353a5cb5-c716-4dd2-a1e4-be5301405d8d	Dextromethorphan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121880	sediphar 100ml syrup (dubai)	\N
c56868bb-3be5-4a13-9e88-337a450ae304	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3701426800348	Vitalae Milk LF	\N
c99ac90c-8c46-4f8b-a914-aa735348189b	acetaminophen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118156	Perfume Spray	\N
166eb877-bae4-4a63-8fb6-7fec1a0eb421	Imipramine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105820	Tofranil 10mg 60 coated tablets (NOVARTIS)	\N
1ccdc679-96bb-4393-94d6-c209f852fd48	pantoprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232309348	pantoprazole normon 40mg (madrid spain)	\N
6e810f1c-6099-4d2b-8026-3610327648a6	Candesartan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5000456059688	atacand 16mg tablet ( astraZENICA SWEED)*	\N
d789371b-5c96-49f7-baae-d6ae68db875d	pethidine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	111417	Petisel 100mg/2ml amp (Haver)	\N
fd080153-f151-4616-ae88-0ccf2e9167d9	Baby Cream	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8682325890171	Lanolin Cream (Feel Care)	\N
017b3ce0-445f-4a51-b794-4eed5821d930	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8681212061175	Organic Cleanse 50 pcs	\N
40d8cf3f-47a8-4a28-9628-84ffb827f32a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118342	Aloe Vera Soap 100% Organic	\N
b4f6ff1b-3160-4452-9138-c25e99d59193	metronidazole+miconazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699525907332	Novo-vulotran fortel 750mg/200mg/100mg(DEVA )	\N
24982f83-cd63-4310-93bb-b56ac6cee966	Melatonin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7546046218281	Sleep well drop -30ML(MSP CANADA)	\N
3b0e3d73-65d0-4129-b159-29d0986a1ab0	TAMSULOSIN+SULFINACIN	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8902297026904	AntiProst 0.4mg/0.5mg -30cap (saga)	\N
1e3e2da0-b1cd-403d-a4d4-508a78f2a22b	Aceclofenac Sodium + Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5285007350821	VENTODAD SOLUTION - WPC	\N
c037acc8-7052-4b84-918f-149b59e7cfb6	ALFACALCIDOL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251158710004	osteo-alfa 0.25ug 30soft gelatin capsule (united)	\N
a557627a-161b-436c-b9f4-bfe3546aa949	vancomycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820147511964	Vancomex 500mg 1vial(pharmex group)	\N
a15d7fe0-a701-482e-a70a-53ab0bf2d824	chloramphenicol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906045949620	CHLORAMPHENICOL EYE OINT 1% 3G (LABORATE)	\N
eb384582-bec1-452d-a396-2e9e8a9b7dbc	enoxaparin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699717950047	ENOX 6000 2prefilled sterile filled syring (atabay)	\N
d6e0fc4a-3d6b-4dfb-a947-9fcccd1e2515	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9558011171796	BETACETOL 500MG/5ML 10 AMP (DUOPHARMA)	\N
3b316ca7-ee08-4932-b0ba-b5fad1de442f	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8050714250040	OVUDEX 120CAP (MANDEX)	\N
813e247d-2645-4669-b839-6712b8d48704	Morphine amp 10mg/1ml(fresnius kabi)	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	115341	MORFIN HIDROKLORUR 0.0 1G/1ML 10AMP (OSEL)	\N
bcc32b8c-1944-493c-856c-1fb6f279dce2	herbal for improve sex	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	VRS6M5	SPERMACT 45 TAB (ERBOZETA)	\N
503e9299-4f24-42af-9cd6-cee674e85f8c	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8050444852804	neo VIDERM SKIN EMULSION 100ML (GANASSNI)	\N
cf4fff59-55a1-43dd-8113-1b39684b9387	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904398600854	VOLTAMARK 50GM (MARKSANS)	\N
f01cda92-83b0-4237-98ad-6541c9d81bec	budesonide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680741521358	BUDELIZER 1MG/2ML 2ML 20AMP (UEU TEC)	\N
b2d6a20d-724a-419d-b20f-f1a870af4c07	lansoprazole,tinidazole,clarithromycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901117253223	pylo kit (cipla)	\N
106d13fc-932b-440e-a0ee-66c2c0a22576	thymoleptic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101572	Tofranil 25mg tablet 50 (novartis)	\N
cc8f31f9-ef28-4906-b9d5-1cebc84f442e	Amoxicillin+clavulanate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065019412	AMOCLAN BID 600mg/42.9mg/5ml	\N
68b6d3f0-6e28-4626-a346-cdab1162ddd6	herbal for cough	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	109950	Coquelusedal nourrission 10 suppositories (ELERTE)	\N
0968deea-f4b8-4f1f-8741-46435f211681	efedrin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	efedr	Efedrin hidroklorur 0.05g/1ml (osel)	\N
e5cd8924-3bee-4585-b71b-5860ad7aebf1	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3337871323622	vichy ideal soleil spf50 face fluid dry touch	\N
f5e8068c-87b1-404c-a5cf-46b282228542	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3282770098938	Avene Cream SPF+ 50 For Dry sensitive Skin	\N
14157738-d6a1-42e1-90b3-ef0126031e57	aripeprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3872679005917	Aryzad 15 mg 30tab (zada pharmaceutical)	\N
1638912c-cc91-451a-8147-ef55af5e8a2a	Desloratadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8697929090049	DELODAY 5MG 20TAB (NEUTEC)	\N
c66b0d0c-eed5-47ae-b854-30141b8301aa	acetaminophen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	sss	paracetamol 500mg tab (samara)	\N
dc8897d0-c941-4547-bb34-6fb633447d1e	Propranolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5012617009913	propranolol 40mg tablet (actavis)*	\N
14209d3a-2c48-4dff-90af-f2473989df4c	Rivaroxaban	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875003632	CLOBAXAN 20MG TAB (PIONEER)	\N
a9e76ed5-5365-4027-8f2c-3b72b48b9e99	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8436571631978	Babe Super Fluid Depigment + Spf 50 / Babe Laboratorios	\N
a89401f7-e3bf-4e6f-8dc3-0cd1e2db4906	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8413400000846	Anti-manchas/SPF15- Hand CREAM (Bella Aurora)	\N
1bacac55-09af-4ada-acec-0fe001de9e8d	Escitalopram	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260759770067	OLIPRAM 20MG 28 TAB (OLIRIN)	\N
db7dee7d-0660-4a70-a0fe-cc2c2b63c732	Vildagliptin+Metformin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200403002563	Vildafix Plus 50mg/100mg-60 tab(medicair)	\N
3917f90a-5bac-4d24-b313-f0d8975e7f92	HAIR PRODUCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200415201206	Anivacene hair mask 125 ml (anivagene)	\N
0955e669-2993-4504-afc2-f93f6ffef517	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118333	D3PLAN 10000 IU 30 GELATIN CAP(PLANTE PHARMA)	\N
1f5ed1f1-61d3-4029-8985-af18d2cc8f74	Tadalafil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3872679005252	DUCLICK 5MG 30TAB (ZADA)	\N
17e0bf95-62db-4c2a-ad07-872aa5226735	xylometazoline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906176620054	OTRINOVA 0.1% 15ML (NOVATRA PHARMA)	\N
8958cca1-09d0-4ecf-b0f6-c321e7d98822	Trimetazidine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680881034053	TRIAMAX MR 35MG 60TAB (NEUTEC)	\N
deb459cb-73a2-401a-80de-9ea1fbcac931	aminophylline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684051918518	AMINOPHYLINE 250MG/10ML 10AMP (ALIDO)	\N
9e093472-72ac-436f-993c-3a761b28201a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105760	adhesive eyes plaster 50pcs with absorbent pad	\N
fc33cf97-f43e-4e2f-ba6e-55e7099bc3cd	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	666	CANULA BLUE	\N
19baba6e-a742-4da2-a2a9-03dc4dbcbdfd	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3254551017797	Dovelac dovelax 0-12 months	\N
4c9ed0ba-e5d5-42b0-a12d-57931976e1c9	fusidic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904250201335	FIXIWAV 2% 15G CREAM (WAVE)	\N
32d027d8-8bc5-41f2-9d17-77ed86029f1b	ofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100062	floxedol 10ml eye drop (edol)	\N
195b5fed-b77e-4752-a3dc-0b0b09aac351	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3337871324445	vichy ideal soleil spf50 cream normal to dry skin	\N
4c80a231-0011-4424-ad03-3ceb1715c4ee	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107113	aldine 100mg per 2 ml (vem)	\N
e4f07fe0-5e9c-45a1-9ce3-b6c1bc4dc12f	betahistine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002237580	vestinorm 8mg tablet (farmak) 30 tablet*	\N
699e847e-03e7-4bfb-8134-08c1e535ca10	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	110371	Kurt plast lazgay psht	\N
8a08a359-a5e8-461f-9207-561852e64f0d	aripeprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251870086005	Arina 10mg tab (Tq pharma)	\N
3fb344a0-630e-485f-ac5e-6613310defc7	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8682190810090	ISORB ISUTURE  0	\N
a52fdf64-93a1-47c7-aa2b-04128c813f7b	Multivitamin +Cyproheptadin HCL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680131750504	appetite plus syrup (vefa)	\N
4becc345-b71d-4e52-8651-2f38170c7a8f	Aceclofenac Sodium + Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253506972294	Gavera Oral Gel Sachet - Bt Pharma	\N
24fc72c4-3239-4c71-9494-d489abb0caa2	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8961100973095	Xenglu-met 12.5l1000mg tab	\N
c0ca2747-f5e2-4776-b63e-b621e80ef41e	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4009932951554	Iron kinder drop 30ml (aktiv)	\N
5e9bedd0-b5e9-409f-8a96-870b297d9c19	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	003	silicon foly catheter all size	\N
913b4f11-f91c-4f9f-a0c8-45bc7d09a3ba	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8719925750786	swisslac AR 0-12 MONTHS	\N
57e9a5dc-cf88-4363-906c-13b01db86ac5	metoclopramide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063981855	PERILIN 10MG 100TAB (LINCOLIN)	\N
40505704-6c64-457d-a174-5f2d1b2511b0	Acetylsalicylic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683391113812	AHA BHA PEELING SOLUTION 50ML (ROOX BEAUTY)	\N
9368f16f-a912-4b7d-83be-0019ee26dcc0	progesterone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	18904103335221	DYDROBOON 10MG 20TAB (MANKIND)	\N
7e2fd51b-8125-472a-9ffd-ffe4d422d2ba	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900168352513	BIOVITA DROP 30ML (BIOACTIVE)	\N
db17e4a9-a469-4478-beff-636ddec572dc	Propranolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8905887002067	INDILOL 10MG 30TAB (MASCOT)	\N
4a73dcc5-f7f3-4984-89bd-bc937ab5079e	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3337875797719	LA ROCHE-POSSAY ANTHELIOS UVMUNE 400 SPF50+ HYDRATING CREAM	\N
69d2a0fe-267c-4485-bd0c-21105ff5d630	glucosamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5902891179771	MEDISTAV REBULID 30 SACHET	\N
e8316a12-50f3-4bcd-8ba0-186eab00515e	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	745687238963	DOVAMIL LF 350G 0-12 MONTHS	\N
8f4a5f82-e7bd-45bb-9d6f-834e28002e6e	hyoscine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875000679	piocine 5mg/5ml syrup (pioneer)	\N
43b0b77f-4862-4f95-ae88-6fd6b46200a1	combination	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6565	foot arch support	\N
88f3d1a9-c78d-4666-8d2a-eeff65ed592c	Citicoline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002239485	lira 30ml oral solution (farmak) ukrain	\N
7f1445f4-e146-42fe-9108-4b6d7bc0d23f	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482540133	soothing SENSI-RED redness relife 50ml cream(neu derm)	\N
406daac5-8477-488a-a052-30c1a4716cb1	BECLOMETASONE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901117084605	Beclate 50mcg/dose inhalation (Cipla)	\N
7d130985-4c74-4395-8520-6e299a48ecea	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006432748857	Thiopro 30cap (A.B.M)	\N
ebbf3739-aaf5-458d-987d-e154c5cb6ada	zinc	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8053259620231	Nausyl Drop (A.B.M)	\N
6528c754-133f-4944-a04e-05ab6eb7112c	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7501043162296	Gingi Lacer Mouth Wash (lacer)	\N
58cfcbcc-6d66-41ff-ac0a-2f9bc34b0e54	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8430340060631	LACER toothbrush ortho (lacer)	\N
612695b3-be68-48de-a8b3-bba816f6289d	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6261934000229	Sivand Sulfur 5% soap	\N
bb0a3f44-402d-43cb-aa5d-eb97f75b2a45	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6261934000229	Sivand Sulfur 2% soap	\N
7e0f1efe-6e0d-4b9f-8f3f-a754a535d4e4	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8682851130017	Biosar Acnemed gel 150ml	\N
297dba87-e5c6-4f2f-8359-c34d4f2a5552	calcium&vitamin D	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8053259620682	BONICAL 200ML SYRUP (A.B.M)	\N
4938cfca-eae4-4967-b173-fd86d7002685	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8682851130383	BIOSAR SENSIMED ANTI-REDNESS MASK 50ML	\N
a7c8754b-237f-4923-a714-1f1acad2320b	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482525222	NEU DERM HIGHILY PROTECTIVE SUNSCREEN noramal to dry skin CREAM 50+SPF 50ML (NEU DERM)	\N
3665ed87-1b2a-4c35-8c46-1b27d858c49f	chloramphenicol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063982081	ALLPHENICOL 1% 3G EYE OINT (LINCOLIN)	\N
3b72ee13-944a-4af1-ae99-edae1100b2cc	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684198200392	BIOSAR cleansing foaming gel 200ml	\N
88ed5ca5-2319-433c-ae96-745040801c83	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5028763012707	wisdom active whitening instant bright 75mltooth paste	\N
f45fccc1-9c7a-485e-ba0c-5d1093edb550	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4994372126894	face mask	\N
9d307234-a7c2-4e5b-95f1-676948d90f36	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	102238	cervical collar	\N
d6a5559a-2860-4f1a-a264-2442ee009426	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3282770207774	Avene Cleanance Gel 400ml	\N
baba66fd-a878-494b-8aba-f47efb478b86	combination	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699089063918	Cysticlear 10 sachets (devaco)	\N
409b4794-abd4-4eb1-a2dd-ace525e63f76	dexamethasone+chlorpheniramine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221025004833	apidone syrup (egypt)	\N
2497b90e-0aad-4434-a4c0-b4cfcaccbac4	Azithromycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8608808147457	zitro 500mg tablet (bioactive)	\N
bdea864f-34c2-46a0-b136-85ff7f14a935	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	30400	finger splint	\N
ade2972a-7fcd-424b-84e9-929e1731aefd	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2132410243460043	KNEE IMMOBILIZER navid 151	\N
a32c827c-f7e2-492c-a61b-a15bb0dc3703	MANITOL 20% INFUSION 500ML (PIONEER)	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	99	manitol 20%  500ml	\N
7c893ba7-8587-4bcb-9dde-f7a88ce70103	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	art-	Fiber glass 2	\N
432b7f12-c3da-49c9-9d79-ba7c8b7aba26	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	151515	face mask 50 pcs china	\N
e0e28d52-ac98-4008-8fc0-e6ca6eff9f2f	vitamine k	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221025046956	Haemokion 10mg ampule (egypt)	\N
b11302fa-fa5e-42dd-8934-b5246763d11b	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105617	waraqae note	\N
dc0808a3-03dd-431e-b191-fc4fad8abd71	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3700281702682	topicrem CICA cream 40ml	\N
8bc780b4-fce7-43ea-a29c-95ed0c4973cc	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105937	cotton care loka	\N
4797fead-5ac4-422b-9544-d9f31f1910bc	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107208	corrugated drainage (Supa)	\N
fbbd4125-686e-4122-ba42-bc46f093936d	chloral hydrate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107777	CHLORAL HYDRATE 0.5GM POWDER	\N
04757d51-7d2e-45af-a93b-c2e38f19efc7	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107998	CERVICAL COLAR 906  (NEOPRENE)	\N
2fa1c7f9-81c9-44b7-b937-2d775dc31894	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	108096	Sunex china حزام	\N
5247dee8-c3b0-4ea1-8582-6833e4c28b8d	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	108390	little fish healthy protection feeding bottle	\N
a8132b94-c954-4918-82c8-a47b2431b3aa	ANTI MARK	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269770867	GLYCO-A MEDIUM PEELING 30 ML CREAM	\N
f7b1cd25-bb9a-4e2c-b294-183d8bfd513b	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	108642	littile fish healthy protection 150ml bottle	\N
f8af2393-2e9a-4814-aaba-5d01fe182724	Levofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6192019291723	levofor 500mg 10tab (saiph)	\N
d0dbf2ff-22fb-4303-b7a3-cf2abb3ab3bf	Telmisartan+Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680881012884	Telmodip 80mg/5mg tablet(neutec)*	\N
df83afa6-931a-43f7-b5f4-fbb6e09ded35	amiodarone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3664798006117	Cordaron 200mg 30tab(sanofi)*	\N
953a0dd9-04d4-4181-80de-d904f453d09c	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5555	Medical back belt (Belt)	\N
56ce310e-c026-4d79-92d3-a2b806ad53cd	tranexamic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	110136	CYCLONOON 500MG 20TAB (NOON)	\N
b4188793-107f-4b06-ab2d-6b9d95327513	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055748842025	alfaXon 60 Cap (PJ Pharma)	\N
bde9e65c-36fc-4871-a6a8-467d57c6c55d	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	110607	stapler  5 pices (beybi)	\N
c3201f74-c19c-4c8c-8eff-39b577932e98	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	111264	Oksimax qalb lut	\N
65c51adc-0553-4a81-b64d-53ce359a5e5e	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	662948282193	Chiccoa 60ml botl om+	\N
b8f8d9ac-1d3f-48aa-b521-fb58ed9083c7	calamine+zinc oxide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118060	CALAMINE LOTION 100ML (LABORATE)	\N
e9f3da2f-9efc-4a80-9d9f-bf6c094502a9	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8714789971926	COLGATE ULTRA WEISS TOOTH PASTE (COLGATE)	\N
59c59390-5e3c-4d06-bf59-a150c975dcd3	plaster	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	1646346681337	SHIFA HOT CAPSICUM PLASTER 24 PCS (SHIFA HOT)	\N
2b0badc8-d4dd-4253-9de5-4d92c89495ac	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	41500	Knee stabilizer irani	\N
507280e0-57b6-4b7e-add0-4ac6566e075e	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437011329073	BABE NIPPLE CARE CREAM 30ML CREAM (BABE)	\N
fbaf76c8-e89d-41a4-a560-f4578bb3f61a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	112515	Heel pad paksama	\N
16dbf3db-c07a-4161-91ac-3f6c1da14814	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6932951807695	PATELLA BRACE 769 (NEOPRENE)	\N
7584df60-852d-45ae-939e-882ee8e60e2e	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2132734060210009	EMERGENCY ANKLE SPLINT 30630 (TEB&SANAT)	\N
aaf73273-0e64-454e-a925-e7ea20a7f6f9	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5025912163310	SLIMN LIFT SLIMMING SHIRT FOR MEN	\N
82c1d0e4-4bc0-4025-92cc-8cf856ea448a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6932951809057	CERVICAL COLAR 905 (YC)	\N
c01690bd-2db5-46fa-bc84-4a1fceceb593	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6945493700010	MAX CARE COMFORT HEEL	\N
7e4bdf35-371d-4456-8bb0-a43c2120b3d3	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3282770202854	Avene Cleanance Comedomed 30ml	\N
0d41ee95-b8ff-48f2-a617-401c56fc1bbd	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	114516	DISPOSABLE SPINAL NEEDLE 27G	\N
cfe24f5e-d198-40bd-93c7-4ee3dc9cf798	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	114515	DISPOSABLE SPINAL NEEDLE G22	\N
df55dac4-f427-409e-a376-9d90841aa766	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	115146	CHEST BOTTLE	\N
b5e862b8-ad0b-4af9-b738-fc278454818f	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	115189	DARZE KABESA	\N
8443ad8d-29c5-4cd9-9425-6cb135515759	Valsartan+Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232354966	ValNor plus 160/12.5mg 28 Tab (Normon)	\N
dfc2b38e-b941-43af-896b-d7e4f0939f32	vaginal antiseptic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8428749831204	Hidratante Interno Deligyn gel-crema 30ml (Cumlaude lab)	\N
6088f115-d4fc-4392-b557-e9f4e1f40b6e	Clindamycin Phasphate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8905013000714	CLINDALIN 1% 30ML (LINCOLIN)	\N
ae774703-55c4-4919-b6f3-dbfe5bd40237	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6860221917983	W-KESE TOOTH BRUSH	\N
47fd23fc-cda6-4d94-b615-7cd4fdecda37	magnisum+almnium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6295120041390	gaviscon 32 chewable tab	\N
55cd5db2-6b0c-4c5e-be8f-a3821d23596f	Escitalopram	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003193072	ESTAR 10MG 28 TAB (PHARMEVO)	\N
8c18764e-33ad-4ebc-a5d7-212da8d36ce1	Escitalopram	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003193089	ESTAR 20 MG 28 TAB (PHARMEVO)	\N
a46be310-8654-413d-8ca2-6e6c035ebebc	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117380	JEHAZ 7UQNA ENEMA	\N
b73c1a0a-c15c-48e4-99fa-482f18e476e0	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117390	POP MAX MAMA	\N
0a99a342-319c-4b45-9876-69e044bd3731	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8430340060532	LACER DENT TOOTH BRUSH SOFT	\N
bb225b3a-8d12-4d4f-90cd-9997a7837c38	Gliclazide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683429642000	Anti-Lice Shampoo / ULU PHARMA	\N
231f9f85-fd56-4bb0-bf99-8c8906d915d9	Rivaroxaban	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213013011879	Rioxaban 10mg -30tab (ultra Medic)	\N
9f8d1f01-d27c-4644-b27b-c02ecfd8c5fc	FEBUXOSTAT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6291103842213	Xostat 80MG-30tab(NABI PHARMA )	\N
78c599f4-1422-4848-8e5c-60c1b59c6543	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6954842276595	CHOFN CHILDREN TOOTH BRUSH	\N
091aa26e-d1af-41c7-a2e6-0a41d09762f2	herbal for cough	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3770010885115	OROSEDAL 20ML MOUTH SPRAY (ELERTE)	\N
bb69bfc7-2b73-4eab-bef0-c1d2a020ce6a	sodium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683229600996	SINUS A 25ML NASAL SPRAY (TURKUAZ)	\N
28d846a7-0e7f-4321-bc37-a74e2393d499	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8697449845044	YARA BABY  PACIFIER	\N
016f7dcc-b16a-4b9e-ae3a-7870874e9467	allopurinol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875002826	PILORIC 300MG-30TAB (PIONEER)	\N
138d28b9-1346-4936-a78b-1a8021680c2a	metronidazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211962062577	oubargyl 500mg supp(oubari pharma)	\N
6ca968a3-780d-4ddd-b65f-a9a0c55adbaf	Tamsulosin Hydrochloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065055410	Vulga XR 80MG - 30TAB (HIKMA)	\N
ebeaf28c-1f53-4be0-890c-f9d95a23eba6	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	119703	INFUSION PUMP DISPOSABLE DOUBLE CONTROL	\N
a165a4fb-bdd5-4596-b405-13d0c4cf338e	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	119704	TABLE COVER 1	\N
1e7a08b8-8af0-4080-acd7-07bf1712b48f	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906109640067	TANAAV 60CAP (R MAX)	\N
627c1e23-17da-4b6a-8f23-e8abd08dbc33	Sertraline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7891317030131	Sertrina 50MG-30TAB (EUROFARMA)	\N
6f8aee81-19b7-449c-b5fe-a452101f7f68	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	MMM	SILICONE NASAL SEPTAL SPLINT QALB LUT	\N
9d95a023-3440-40e2-b257-5d7e64864886	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9337213007184	conceive+plus women 120 cap(sasmar)	\N
28a33fe8-7c36-4acd-8b5d-ec63e10cf83d	Clonazepam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120577	Clonazepam - sobhan sobhan Darou	\N
d150ecc1-bccb-4ae5-aa13-031cf852b564	enoxaparin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6192405005569	ENOXA 6000 UI (MEDIS)	\N
62708961-3bcf-4a56-b774-7b2aceaf0663	pantoprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8979007121130	ODIPAN-D 30CAP (LIGHT PHARMA)	\N
2dffaeb2-9327-4047-8582-a5e78c824fbc	fluconazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120938	Onabet Cream - Glenmark	\N
047fc4d2-c1f2-438f-8c6a-6ea21ce2a865	Cream Jey	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3282770140453	Ducray Dexyane Med Cream 100ml - Avene	\N
ab292378-bd47-4d5b-b3c1-ba916d238e7b	meropenem	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200106670151	MEROPENIL 1G VIAL(BROS LTD(	\N
611fbdcd-61b5-4218-a892-e4414720bb64	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	608786019614	GASTROCELL 60CAP (CIBI MED)	\N
0e5d6fd2-1367-4da0-be7f-6c1e680a25aa	dobutamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121778	DOBCARD 50MG/20ML 20ML 10AMP (VEM)	\N
aeef0841-7deb-4bc4-aa03-d00cb623e0da	Amoxicillin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6921875004044	VITACILLIN  500MG VIAL (VITAPOL)	\N
02da8139-332d-48e2-b5ba-acba439846b8	Telmisartan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901302210987	REVISART-40MG 30T6AB (MICRO)	\N
4acc3d7d-aeb5-4538-a28c-9a1af4ab193d	isotretinoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904398600106	BETAMARK 20MG 30TAB (MARKSANS PHARMA)	\N
26143b39-c4fe-40f6-b7aa-733fabd45b2c	ketoconazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063985129	KONAZOL 100ML SHAMPOO	\N
095d7b66-791a-4146-88af-86565ab8a031	tranexamic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221025047946	KAPRON 500MG /5ML 6 AMP (AMOUN)	\N
11ff900c-00dc-460a-8061-61bd31282fb1	Gabapentin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5055565788912	GABAPENTIN 300MG ACCORD-UK 100 CAP(ACCORD)	\N
eff24879-a0a8-4173-9ce8-171a1335b779	herbal for urinary system	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8057592479686	uro-vita sachets	\N
7163ed74-9d32-44f2-bca0-2fbd0b7f4377	Diclofenac Potasium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543711665	BARFAST 50MG 30SACHETS (BARFA PHARMA)	\N
49c1a077-70af-451c-88b5-c97ca51aeec5	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123221	POLYPROPYLENE 4/0 SUTURE	\N
5d43cd6f-9d30-4a93-bc47-7026801a26ee	metoclopramide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6210860043398	ANTIMID 10MG/2ML 5AMP (DOMINA)	\N
11b90f7f-76c7-4add-811a-bb064a445ae8	terbinafine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002237931	lamicon 1% cream 15g (esb group)	\N
7b00cb32-023b-4c8d-8032-159341675819	sacubitril+valsartan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213008141871	SACOPLUS 24/26 30TAB (ULTRA MEDICA)	\N
72f3c057-8aa9-4eb8-9ff3-4b882d6213fe	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	116394	NASAL OXYGEN CANNULA ADULT	\N
5a41ce53-6e16-42d2-a8d7-ab8ab5bddffc	Aciclovir	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002249224	lipster 200mg 20tab (farmak)	\N
47c86392-7286-4deb-b0ca-e65ae3dc62c5	Cefalexin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875003229	PIOLEXINE 125MG/5ML 100ML SYRUP(PIONEER)	\N
0c21c1c3-6c91-48dc-86e7-0e78ccaad8a6	DULOXETINE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	754025700017	PLACERA DR 60MG 30CAP (MACKENZIE)	\N
951ca0a2-f317-4e77-b8c2-32b84d09e01d	dobutamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	046558	dobutamine 250mg/20ml inj(mylan)	\N
e4ac73f4-0d33-4016-85dd-74bd37f6bc5e	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060214560474	COLEVIT D3 10000 IU 30CAP (STERLING)	\N
9580af72-e6d5-41eb-8fd5-8ed226bd9f25	sodium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3770010885139	RHINOSEDAL NASAL SPRAY(ELERTE)	\N
78fe5c07-c833-4acd-94ec-facc93c404a2	donepezil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251870078109	Donex 5mg 30tab (tq)	\N
aaa69628-9e44-4ed7-9816-7871d954dae9	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	000	pharmacy bag bchwk	\N
67a5efe9-ba1a-4c0d-b6c2-b112b1f255e7	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	116657	heel that pain	\N
1f61b98c-ef7b-4513-8bcd-28bb01eb6cba	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105751	bandage 15cm	\N
e91ca85a-53f2-490f-ad67-69c9a2241720	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640202650646	swisslac AR 0-12 MONTHS	\N
207da6bd-fb3d-4618-90da-3efc0ea85e40	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	masmed	mas med (enama medical supply)	\N
749e0d91-28df-4714-81d9-ec63ac2be36b	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105802	pshty naw otombel	\N
4f7393ba-c6f4-44ab-b0dc-0f3ff7644e9e	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105803	pshty tuby	\N
28c6a525-91cf-47bb-9912-8e8384d06c41	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3701426801093	Vitalae Milk No 1	\N
ff433c2b-868e-4991-a93a-4270ffcb6fe6	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	102158	S10	\N
2ce2e137-e5ff-41b0-8c38-fae52357baa1	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6957902018852	cihoco 3m+ 250ml bottle	\N
7e8f5ba6-9050-4360-8217-72b38088ff02	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9413000046922	CONFY LAC stage 1	\N
c752a1e8-9b28-490f-ab0f-7712abc87267	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640202650042	Swisslac stage 2 premium 6-12 month (Pharmalys laboratories)	\N
f90399ff-6b97-4efd-a05c-c98df2090b6e	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8697888802516	lumbosacral corset paksama	\N
63b49ca1-d039-4ebb-b2ff-52ba4b0631a6	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640202650004	Swisslac stage 1 premium 0-6 month (Pharmalys Laboratories)	\N
92da6498-3d18-47e4-a9d7-5b31b1745706	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8719925750908	SWISSLAC LF 0-12 MONTHS	\N
6fdfaa5f-6545-4cb8-a4b5-cf8aa0da02b8	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	151516	art-cast fiberglass 5	\N
f1a933c0-6813-456a-a4c4-70737ae67db9	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3254551025723	Dovamil premium stage 2(usa)	\N
486d29f5-625d-4705-92f8-4fe6fc4ca9b7	lidocaine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211902014673	Obarcaine lidocaine vial 2% 50ml	\N
441ae3f1-334a-4386-a5a8-d5c1990290bf	Cefixime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065020005	SUPRAX D 400Mg Tablet (Hikma)	\N
7a2941be-0de1-4952-822e-6b7e49d52356	Trimethoprim+Sulfamethoxazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5310090006949	Trimoksazol 480Mg Tablet (ReplekFarm)	\N
3cb8c00f-8aca-4aa6-a616-de1514c86c1b	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900168352247	Biogesic Gel 10mg/gram (Bio Active)	\N
58b8406f-e986-4c33-89d4-c68a6f7b4491	Mometasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944728000483	MOME-NASAL 0.05% NASAL SPRAY (ROMANIA)	\N
c5349d4a-477d-46a5-8b3a-26692f257433	isotretinoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101660	Acretin 0.025% cream (jamjoom pharma)	\N
f3df5d54-c293-48c2-beea-9cd7d53fd37a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3030	insulin syring	\N
35dacd33-ba1b-4c3b-b940-022459c377d4	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253344200351	delice solution 50ml (derma)	\N
f12f12da-37ef-4a95-9271-a064995af2e1	Levetiracetam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251870000100	seizam 500mg (TQ)	\N
89a9c82a-8d57-4747-9fd4-9d9ddfbe4caf	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6971233886133	smart baby portable manual breast pump	\N
e94e447a-9dc9-44d5-a322-6fdfd31f31c6	enoxaparin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820147512930	Emex Injection 0.4ml (Pharmex)	\N
728c504e-0947-4e89-8964-1874f9cb5213	Vitamin C	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482525178	vitamin c PLUS 50ML (NEU DERM)	\N
60d5d11d-1104-45df-839e-4072ef1d370a	Triamcinolone+Neomycin+Nystatina	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4031571069741	Triam-DENK 40MG AMP (Denl-pharma)	\N
6f718333-afef-4cd2-b831-5f984f61f01e	OTILONIUM BROMIDE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680760090569	Nospactive 40mg 30tab (Pharmactive)	\N
fd099090-f4b4-4bdf-bc21-8adc88f5fe32	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	151517	sterile gauz sponge pack	\N
3d3cabb7-d22a-465e-9f25-a3575fe211fb	Amoxicillin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8608808138912	Bioxicillin 500mg 16cap (Galenika)	\N
214bb97b-d737-4e68-889c-3433f5db6646	Amoxicillin+clavulanate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6192019295035	Clavor 625mg 20tab (Saiph)	\N
65b3043e-68b8-4d79-948d-37b3cb370b85	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	705632636817	gentmax 30cap (valkyri )	\N
81f62969-8159-4a77-b6fa-6a2b49aaf802	Rivaroxaban	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117685	CLOXABAN 20MG 28 TAB (PIONEER)	\N
ea95faca-50b0-42d1-8eec-c19ede08de52	bisoprolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232357196	BisNor 5MG-30TAB(NORMON)	\N
e4739644-4f31-4316-9915-7abce642647e	etoricoxib	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8032452426826	ETOXAR 90MG-150MG (BRONCELLO)	\N
c94caef6-21b1-41a9-a63d-1d4dfc241dee	acetaminophen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3700822602518	Navi Nacl 5% Eye Drop - Novax	\N
70ff6456-832a-4a7a-a9f3-420095658a3c	herbal for scar	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8007756493621	Procto all -10 supp (A.B.M)	\N
b09751d0-359e-4da8-943e-09fbd44215d4	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8470003369336	Lacer Seda Dental	\N
342244f9-a4ce-421d-b35b-da5b46852270	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8436026216101	KIN Baby Teething Gel - Kin	\N
03aadf2b-517e-4cc5-8fa8-6152f92ee8ec	piroxicam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3807746358252	Pidexa12 IM Inject - Biox	\N
0fd55f10-fc14-4dc0-af3e-6ab2f1ed0bce	mebeverine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680199174359	Duskonal Retard 200mg Tab - World Medicine	\N
037b8398-e979-413e-b3c3-ec94bf8630dc	magnesium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875001997	Magnesium Sulphate 50% amp - Pioneer	\N
27ffec82-3719-460b-90b9-b52c1842f037	mupirocin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253014200605	Bactronex OINT - Sana Pharma	\N
8adb7ae6-0b39-4443-a535-4688ed13ea6e	Venlafaskin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820022242211	VENLEK 75MG 30TAB (LEKHIM)	\N
1a82eecd-8ec8-4894-9d22-10383c88f2b9	Azithromycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221079000232	ZITHRORIV 250mg-6 cap(RIVA PHARMA)	\N
0870d570-8583-44e8-b9c9-5f16c7aed14f	Levofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8806472049231	LEVOTACIN 500MG 10TAB (HANKOOK KORUS)	\N
b1ccd866-403c-432b-a704-2ce45991c13c	Vaseline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260374101657	Vaslina  with vit A .E.B5 100g (naran)	\N
3c7011c6-381e-41a2-b689-041213e34f3f	Melatonin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820142439850	MELA PLAN 10mg (Planta Pharma)	\N
00d8fa18-0654-4c7f-afc9-c4679da9af29	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437011329882	BABE micellar gel cleanses senstive skin syndet 245ml	\N
beeb51ca-ef69-434d-9173-d3afd1227e1a	SHAMPOO	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5902082210184	RADICAL MED ANTI-DANDRUFF 300ML SHAMPOO (IDEE PHARM)	\N
4ecf9167-3a29-42f3-94ec-5246ce59cd94	collagen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900168352421	DIABETIC BIOFLEX SUGER FREE EFFERVESCENT TABLET 60 (BIO ACTIVE)	\N
a987f6e6-215a-4238-99b9-37e13ec77ee7	Aciclovir	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906176621280	NOVAVIR CREAM 5% 15 G (NOVATRA)	\N
70b608ef-b75e-460d-ae6b-115611daaffd	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680199012538	Parovanc Infusion -100ml (ADVANCE)	\N
fba56b08-3619-4ca6-a43a-2a998ab780c1	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056992031203	PERLA 150ML VAGAINAL FOAM (A.B.M)	\N
c46d7270-b67c-4c83-b5b3-5f8f1ab4b52a	NEFOPAM	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	1234567890111	BENZOPAM 50MG/500MG 30TAB (ROYALLY PHARMA)	\N
bd5558c3-620f-4232-ba97-c628bbe70e9e	Cefixime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211926331718	obarcif 400mg 6 tab (oubari)	\N
ea36e4f7-a4a0-4505-8020-8d4bc73a70b2	lidocaine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063982098	ALLCAINE 2% 30GM (LINCOLIN)	\N
0489ee92-045b-45db-86ee-5aec00b6aff2	herbal for improve sex	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5012345624921	LOVER 50MG 4 TAB(CORBAN PHARMA)	\N
c8362e63-c122-4464-9737-0c4a96650add	Diclofenac Potasium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9504000014667	DICLOFENAC -K AWA 50MG 20TAB (AWA MEDICA)	\N
13b6943d-f618-4311-8b72-bd8a9725be03	herbal for colic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8194440145413	COLON CLEANSE 25TAB (ONNIT)	\N
0e5e9664-f1a7-4333-97b0-2f0ea7154822	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8410885095176	Neocarbon capsul -30 (marnys)	\N
5ea249cf-1233-453c-89b2-258703df5ecb	cabergoline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7551123579520	PROLACTASTOP 0.5MG 8 TAB (PHARMAKON )	\N
76bf95aa-7bdd-4994-8a95-07010f70b8fb	Desloratadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211047043798	ALLERGITINE 0.5MG/1ML SYRUP(BAHRI PHARMA)	\N
134786cc-9343-4f68-8c31-ffebc045a954	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6975294280299	Baby Teether	\N
14aa4e2a-2935-493e-b6aa-e5da9dfa3c74	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	116938	tornica	\N
f5fb7228-9322-4901-80e8-b433b9344f24	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	A4	A4	\N
6892d514-9dc4-4c2e-bd28-04ebb5d7b7db	Probiotic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	VWNWZY	INFLORAN BIO PLUS ZINC 7 VIAL (DESMA)	\N
b197a742-806b-40db-987d-a28897efcce9	LERCANIDIPINE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002253641	LERCANIA 20MG 30TAB (FARMAK)	\N
350e6be5-aced-4bb6-b166-0fff9db9e740	atropin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6192012110779	ATROPINE UNIMED 1% (UNIMED)	\N
700cfd24-1f7e-4d06-b8b8-7981dfebd125	Desloratadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680199579888	Eslotin 2.5mg/5ml 100ml (world medicine)	\N
cd11f6b5-8423-4c9a-a474-7c8f208eb25f	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8682851130116	BIOSAR hydraderm 60ml	\N
2b920e9d-c41d-4d73-80ab-f19a33cdd79f	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4022679126573	EYE LUTEIN 30CAP (SUNLIFE)	\N
ef9d494c-2d99-4236-8751-b92830d69f1e	adrenalin amp (Darnista)	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823006408870	ADREN-DARNISTA 1MG/ML 10AMP (DARNISTA)	\N
a8a5c62b-1f43-4a54-a6c0-c0dd68b9ebd4	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6954842276571	Chofen Tooth Brush Baby	\N
43163336-7cb2-4563-b954-7d96935b7b89	levonorgestrel+ethinyl estradiol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5948912000891	diane- 35 mg tablet (bayer) france	\N
553e4a37-0e30-41ab-b2a2-de617a0ac0cf	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	patre	patre wasat	\N
83f1effb-bde4-41fc-b2eb-bde0a0de1acd	Valsartan+Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	1010	exforge 10mg/160mg tablet (novartis)	\N
951e312a-e9ad-4c8c-b94f-60f38001eb47	Moxifloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251870029019	Muxava 400Mg (1*7)Tablet (TQ PHARMA)	\N
b13a518b-3d88-4e15-b8ef-a748a8260502	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111002711	Aquasoft Soap (ajanta)	\N
a66be787-b251-4615-881d-7198f4413df5	combination	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101212	salabid 6mg tablet (samara)	\N
487d68db-4cea-4a06-9ae5-03606a53a29e	Mefenamic Acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875000099	PIOSTAN 250 MG Capsules (PiONEER)	\N
08ec5a56-5bca-4904-bd55-7de59772e999	betamethasone+salicylic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5310090010311	betasalek ointment 30g (replekfarm)	\N
e50bb37b-ac56-4271-97db-ab34b9cda73f	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105670	red vag 16F	\N
62f2f199-06c9-4eaf-8ca8-9876c2ae243b	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105669	red vag 14F	\N
944a06b0-29c9-4d1a-8f46-1027ef3bf482	lubricant	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8032668871366	Hydramed night sensitive(farmigea)	\N
9a092271-1914-454f-b7d2-75ab3a0b2409	Carvedilol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232335316	Carvedilol NORMON 6.25mg 28tab	\N
da8e329b-1f13-41ca-b066-22357452305b	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251160110090	Diclosal 100mg supp (Mid Pharma)	\N
7b8133f1-6975-4b12-a3fa-901a5f9400f7	LACTASE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4005292010382	LACTASE JUNIOR 4,500 40TAB (HANSAL)	\N
bebbf8de-517d-4c51-b9a7-c70a64ca5207	herbal for improve sex	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	VRWF1G	Spermfast 30 sachet (pharmaluce)	\N
a88736da-e751-4376-919f-d6fa00989eec	Chlorphinramin+Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699578572211	NOGRIPPIN 100ML (BIOPHARMA)	\N
3cdc93f7-2c54-440a-9aa9-164104b3b765	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	111384	TONGUE DEPRESSOR	\N
5f73de92-b8a5-4488-b8be-2390752b36eb	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213019141877	DIACOL 25MG 30TAB (ULTRA MEDICA)	\N
a1467aa6-6dcc-4e3b-b135-e51f6ed19825	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117233	chest tube	\N
bd5cd86d-e75b-4233-8454-4f4f2a575e24	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111080443	Aquasoft baby cream 100g (AJANTA)	\N
1b8c301a-f526-4b15-a66d-79e47e6a55a8	Acetazolamide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002250473	UROPRES NASAL SPRAY (FARMAK)	\N
fb5f98e5-4b0d-481f-b9e7-50140cd38ab3	Levofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5012727900254	Levocin 500mg - 10TAB (BRITIWELL)	\N
e622d78a-410f-4393-b9be-e6a74634dda1	BISMUTH SUBCITRSTE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251068000417	Peptoz susp -240ml (Sukhtan Pharma)	\N
5c03061b-2e57-4249-a61c-4ee73c9899f4	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3400930249710	ENERDY 200000 IU 1 AMP (LA COLINA)	\N
65833c31-eff0-46e9-b067-c01a8c9ed0bc	Simeticone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9008732006780	ANTIFLAT oral susp-30ml(GEROT)	\N
3fbb230b-60be-4cb7-91ac-f4b099da7a72	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900168352520	Biogrow Advanced Syrup / BioactiveT	\N
280a66c8-7ae3-492a-9808-557c41bb1748	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8682851130291	BIOSAR tranexamic acid serum 30ML	\N
ecdd9ec0-fdf3-4017-9af1-9788a59513ab	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8436571632135	SUPER FLUID PEDIATRIC SPF 50(BABE)	\N
9705e5c8-fa1a-493d-b618-4b8d779f8940	Folic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8682076394690	FOLIC ACID 30ML DROP (PHP)	\N
767a5b05-2fcc-4895-9d36-2d9de0edf2b1	vitamin B6	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7649991224151	vitamin b6 amp(newbury)	\N
3297d515-c342-448f-b890-87a176f5340d	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8194440145888	VITAMIN D3 50000 IU 20SOFT GEL(ONNIT)	\N
b69cfa6e-25cf-4c4c-9055-ec9a55ca7e6d	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221042401622	Rheumarene 75mg/3ml AMP (SEDICO)	\N
4ee9344e-7565-4dbd-814b-45edda7a285c	Sitagliptin+Metformin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8961100971725	Sitaglu Met 50/500mg Tab - Hilton	\N
022ecc4b-b4be-4032-846d-a1c56c933f43	chloramphenicol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122997	Optachlor 0.5% eye drop (remington)	\N
0e499fd8-f5da-4ef8-90d4-a3f479dcc94f	Risperidone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5906720536872	RISPERON 3MG 20TAB (LEKAM)	\N
a33cf458-96d5-41d9-83fa-71fc77f99d62	Quetapine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117557	FUSERO 25MG 30TAB (FUTURE)	\N
fd636caf-dd35-4b49-8235-6a5243814cf8	pantoprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8908013842308	CELE-PANTOPRAZOLE 40MG 30TAB (CELEPHARMA)	\N
1292c3fb-f9ce-4020-91bd-f5aba0ac2233	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8058269400514	ACTAMARIN 30CAP (ACTA-PLANTA)	\N
e94443f4-bfa4-45a9-9964-530faecd08b2	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684172691178	PHP IRON 30ML DROP (PHP)	\N
289ac90d-e0d4-4d81-8654-c379c91fd7dd	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	119680	gvsoft for adult 5  supp bliss gvs	\N
d18f48cc-e5de-43de-b304-b4a65d5815fe	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8058269400590	ACTA DIFOL syrup -30ml (ACTA PLANTA)	\N
6c523ac7-ac28-4abc-8b41-093c949a2aaf	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7546046218670	vita d 400iu 10ml drop (msp)	\N
62de2d4a-05c1-4cfd-97f3-0de085dcf86f	methyl prednisolone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906113370288	METHYLPREDNISOLONE ACETATE 80MG/2ML VIAL (OCEAN)	\N
251d2c6d-bc29-4f17-a898-67b0640a1671	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122134	FERICOSE 100MG/5ML  5AMP (VEM)	\N
523e6a0e-9bf4-4d11-82a6-07830d75d1f9	enoxaparin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6192012111790	ENOXAMED 6000 IU (UNIMED)	\N
ac4730b4-c54a-42b5-bd19-2d9abf56d516	vitamine B12	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055515901726	VIT B12 25MCG 10 VIAL (ERBOZETA)	\N
894ae5aa-d069-435f-883d-253467664243	omeprazol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683411849554	OMEPRELLO 40MG 14 CAP(TOJURA ILAC)	\N
bad268ff-bafb-4d2c-a275-e0ae3934089f	apixaban	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123065	APIXWESER 5MG 30TAB (WESER)	\N
5569d6ba-233d-4896-a5ec-fae062b28f7e	cabergoline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6192405004692	CABERGOL 0.5MG 8 TAB (MEDIS)	\N
fd0faefd-e2bb-44a1-80df-69a919df01f3	Tamsulosin Hydrochloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251106808104	TERUFLU 0.4MG 30TAB (PHARMA INTERNATIONAL)	\N
69dc8b9c-fcc7-49bb-b86d-6e9086192301	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	119586	ALAGAY SHERE	\N
4895b8eb-d336-49c4-ba2f-3f1fbb26dd08	Triprolidine+Pseudoephehdrine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	286002800102013	KINDIFED 20TAB (AL-KINDI)	\N
9353e897-136b-483f-a292-9b5e4ed972de	Sitagliptin+Metformin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875001676	sitavia plus 50/500 tablet (pioneer)	\N
10b536b6-bdd3-496f-83d2-bde03dceef36	cyanocobalamin( B12)	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260586490428	MADDOVIT B12 7 AMPOULES(MADDOX PHARMA)	\N
ca5b6c0f-3a47-4d78-9761-85b7339a0b6c	levothyroxine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002253351	THYROMAX 100MCG 50 TAB (FARMAK)	\N
d700f1bf-1c2b-48cd-8002-2a47d724d0cd	hyaluronic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683249494889	HYALURONIC ACID SERUM  50ML (ROOX BEAUTY)	\N
1b89e21f-d627-4d27-bc41-b093afd5f2c2	pregabalin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875002727	pregafix 50mg capsul (pioneer)	\N
ce6e6637-0036-4e9c-a33d-2ae4a657ae2e	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3838988396337	BIOVITA omega3 with honey syrup (bioactive T)	\N
b4e51758-9f58-4b6f-9306-d5416d42d02a	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3701426800188	Vitalae Milk AR	\N
6d4bb674-c428-41d6-ba39-2a75d36c8a47	Carbidopa+Levodopa	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100503	Sinemet tab (MSD)	\N
c9650b14-e42b-4475-901a-2548544d1e83	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	334	lokay fiber glass 10cm	\N
30b660c8-56bd-4a5b-8af1-d0f1a6d16450	Chlorphinramin+Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	300549260010	COLDIN 100 ml syrup (samara SDI iraq)	\N
3ce73e11-fd41-474f-a918-ba3ddb0db298	Nitrofurantoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699578703424	FURANTIL 25mg/5ml oral suspension (bioactive)	\N
f33f3479-8f40-43cb-996f-77800cd79eab	plant extract	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901138713799	cystone 100ml syrup (HIMALAYA)	\N
f7c88139-eb01-41be-9b65-4d484120f978	plant extract	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901138140625	Mentat 100ml syrup (Himalaya)	\N
c34be22d-2be5-4b9a-8e08-8beb07e4b6ea	salmeterol & fluticasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901117284913	seroflo 250 inhaler (cipla)	\N
2433f4cb-54fb-4697-b6ec-58db747ff13f	levothyroxine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3705421030007	Euthyrox 25mg tablet aslly(Merck)	\N
52e8236e-fd93-4163-b69d-f9dcb5f0b04a	enoxaparin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002229523	flenox 0.2ml ampul (farmak)	\N
9ccd0858-7368-424c-ab42-9632256091a6	DIPHENOXYLATE+ATROPIN	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	ENTERO	ENTERO-STOP TAB (SAMARA)	\N
39fd9d55-fbdd-49e4-ad84-347946939c51	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6971233881015	smart baby mamay sheer 60 ml	\N
c276b0a9-3e38-4c35-93f4-71164c0169f4	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6945449301704	fish mamay sheer glass 60ml	\N
9aaf3e90-52ca-45c2-9c60-130f9e0d3678	ketoprofen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105673	FASTUM gel 2.5% (ITALY) MINARINI	\N
af382aa7-44f6-430e-940e-cf6f63ca2f1f	sodium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	09	0.9% isotonic normal saline  100ml(osel)	\N
d3c9c19c-67ee-4a96-9e66-a60bea4fcb94	Ringer	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	077	Osel Ringer injection 500ml (Biofleks)	\N
e23ad0a4-137e-4df7-929d-4031b5d3b263	donepezil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6192019291396	BRAVAL 5MG 30TABLETS (SAIPH)*	\N
ec92c232-ca01-4ca1-8cdb-4a41e0137980	Risperidone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5310090006833	Respolek 1mg tablet (replek farm)*	\N
e184699c-57df-4137-94c3-4c109e4d5b0e	tetracycline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063982050	TETRUS 1%3GEYE OINT (LINCOLIN)	\N
713f9eca-5000-46ab-aea5-705071a0ebbd	esomeprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3006051254291	NEXIDOM 40MG/30MG 30CAP(ARIANA)	\N
90c78e30-b28f-4143-96fa-e611f5886f01	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063984962	Diclolink 0.1% drop (Lincoln)	\N
79e6e82e-6de6-4c54-87ca-60c54ccae5ed	sodium hyaluronate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8588000227068	OCUHYL C EYE COMFORT 10ML (UNIMED)	\N
8888054a-624b-4829-914a-1a05824521b6	esomeprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8961100970575	Esorid 40mg 28 Tab (Hilton)	\N
90fcd207-0e39-4022-897b-d6aa8f01a0ea	DULOXETINE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435080012582	Acuaiss Moisturising Preservative FREE	\N
26a7cd31-ea08-4e21-8356-7ce2a199f1d7	etoricoxib	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232350746	ETORICOXIB 120 MG 7 TAB (NORMON)	\N
7dc92826-23fe-455a-9b16-5e7993b7e473	Gabapentin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5055565788929	GABAPENTIN ACCORD-UK 100MG 100 CAP (ACCORD)	\N
44263247-213a-4916-bfc0-1d7f4e128746	Levofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120118	CELE-LEVOCIN 500mg-10tab (CELEPHARMA)	\N
2c87671d-a57f-466a-bc10-860a12297fa3	insuline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120776	GLUCAGEN PEN	\N
db93fa94-3e8d-40ae-954d-065b5b0efff9	Baby Cream	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260756570639	Baby Cleansing Milk -- Germany	\N
237a6132-e6b4-4ae9-84f2-178848a5a4ce	Azithromycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111045718	ZAHA 200MG/5ML SUSP -AJANTA	\N
eec7b7e3-bfad-411b-96d7-92ee63bc6a69	Meloxicam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964004241185	zafon fast tab 8mg(getz)	\N
57b687f5-1d2c-4841-980d-5a3418807f26	dopamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121887	Domin Dopamin 200mg/5ml	\N
82c32196-4195-433e-b01d-7e94d46fcc19	ondansetron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5096091330480	ONDAGIN AMP 8MG(LONDON MEDICALS)	\N
9c861e81-90e4-4a9b-bce7-d376577d0e78	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5901785309843	CHIRO NEMIA 30TAB (POLAND)	\N
ceb7bdb4-f1a1-4d87-8560-93ec77e0c325	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906176620917	Novalido 25gm gel -Novatra	\N
eb4c1d30-1b39-4b18-bdd7-eeac9cdf922e	chlorpheniramine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699570570147	a-ferin 100ml PLUS syrup (turkey)	\N
9fb3ba94-db74-4f42-9ab3-82ac0042596c	Risperidone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200403002167	belasperdal-s 2mg tab(medicar)	\N
bf3b31ea-2b7e-49a5-8eb3-f21ac4568cd3	ondansetron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904092910372	Vomi off 4mg/5ml oral syrup ( india)	\N
8372953b-a86a-47b3-a35f-a1871a6e0089	PANTHENOL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3337875816809	CICAPLAST BAUME B5(PANTHENOL)	\N
63fea678-7f82-4e7b-ba43-ff8f73b1191a	calcium gluconate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4030539189767	calcium gluconate 10% 10ml 20 amp (b-braun)	\N
8e2b8c01-48e9-4a95-94c7-34b6cea250a3	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3031500311652	SECALIA DS 40ML CREAM (ISISPHARMA)	\N
adb03dee-4500-4eaa-b80e-2563c2359e53	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213019291879	DIACOLIN MAX XR 10/5/1000 30TAB (ULTRA MEDICA)	\N
6a5f1d30-287d-4d63-82a1-56125e31b367	flurometholone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251151001383	FLUORON EYE DROP 10ML (API)	\N
c93bc41a-1d3f-4436-aeb9-7777becdccd0	vitamine k	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221508171618	PHYTOVIT MM 10MG/1ML IV INJECTION (MUP)	\N
82bf9d0c-49b0-4484-b977-6e5a101ea19d	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3282770138801	AVENE TOLEANCE CONTROL 40ML CREAM (AVENE)	\N
ab5ceccf-2699-4d52-a77b-459d87a5941a	drotaverin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823006408740	DROTADAR-DARNISTA 40MG 30TAB(DARNISTA)	\N
6af8e16a-92a5-4726-91a9-b240a329dcde	ADALIMUMAB	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123182	CINNORA 40MG 2 SYRINGES (CINNAGEN)	\N
b0dbb9e5-1c68-42fb-890e-ce062bfcb0c6	ceftriaxone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699569270058	FORSEF 500MG 1 VIAL(BILIM)	\N
006597bd-a327-4b06-93e3-85443afba47a	ferrosalfate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699591150298	FERROZINC 20CAP (BERKO)	\N
1f5a9488-3b40-4257-a79d-8bbb9071fdf6	enoxaparin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820147512916	Emex 6000 iu 2 pre-filled syringes (pharmex group)	\N
8e91d8dd-70eb-4d46-9ec9-704e9ab9fad5	Lamotrigine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002249286	EEPILEPTAL 50MG 30TAB (FARMAK)	\N
a0da1138-1858-433f-acc4-e098c0be1e56	itraconazol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002249088	ITRAMAK 100MG 6CAP (FARMAK)	\N
02841eba-802a-4290-80c4-4562f67bd004	Nitrofurantoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699578013493	PIYELOSEPTYL 100MG 30TAB (BIOFARMA)	\N
2d901473-459f-43e5-b1bd-b76d9104cfa9	betahistine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253016811205	Betaride 16 MG -60TAB	\N
607415a5-a2b6-4cba-b3da-d1fb21fc6ffd	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3701426800690	Vitalae Milk PDF	\N
83127ccb-ea30-4e38-b056-4bcee14b4177	herbal for scar	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5902205535323	hemocure gel 100ml(nutralic)	\N
b31b28c7-b726-400d-a81b-8abb19af55aa	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281007041997	EVOLAC LF-AD 0-12MONTHS 400G	\N
58a312d2-ca06-476e-81a5-a9476e0211a8	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	676194962815	parovit plus 20 tablet (bioactive t)	\N
93885d60-a35f-4544-8518-35bb01f779a2	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	1030	easy medical 10*30 cm 50pcs	\N
52b297d4-2f61-4fee-8c6a-9447d9f9faed	dapagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065050118	Divinus 5MG -30 TAB (HIKMA)	\N
9cf6370f-79ea-4b8c-9a08-568a7a51b8be	plant extract	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901138500771	Renalka 100ml syrup (Himalaya)	\N
f0f6b91c-e35f-4c35-b362-7d745f44cbf5	clobetasol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101101	DERMODIN OINT 25G (SAMARA)	\N
77f5d033-c2ce-44e0-b1db-cf50a0b7902b	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5016003716300	Contour Sugar Test (Bayer)	\N
a45827b7-1768-455b-80ad-ca7b82feb9dc	Candesartan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251159026944	BLOPRESS 16mg tabl;et(APM JORDAN)	\N
05b0ddb8-6ba3-4714-9a89-012d652e9e4d	plant extract	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4104480705465	PROSPAN cough syrup 100ml (germany)	\N
5e62ac0a-89d1-42b4-9526-d01fe7cd55b1	elementary iron+iron lll	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699569570226	FERiMAX SYRUP 50mg/5ml (bilim)	\N
719d2a2a-351a-4a1f-b7d2-62867ebbbf05	Orlistat	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065034071	Onlefit 120Mg capsule (HIKMA-Jordan)	\N
88a96525-10ae-42ea-8265-369a48325e53	fluconazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680881150241	Candimax 200mg (neutec)	\N
9f8338fb-935e-4df0-ae74-80b96e7ea151	Procyclidine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6215139010101	cyclidin 30tablet (syria)	\N
6ca3b500-bf8d-4428-9717-ebfc0af7d3de	Meloxicam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699578012663	MEXICAM 7.5mg 10tab (bioactive)	\N
85468fb1-eafa-481e-bc08-e88256f038a1	herbal for urinary system	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906003639877	uralka syrup (surya)	\N
c9d50cda-3af9-4213-b798-81bbab371031	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5997367703444	vital cure food supplement 24tablet (prevent)	\N
c8041fb6-01fd-46c0-b6c1-22333ad617dd	Quetapine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251870048003	Quel 25mg 60tab (taqaddom)	\N
d64f6b6c-87c6-48bd-8eed-f03445903259	minoxidil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060214560795	recoup for women hair spray (uk)	\N
5f880e24-0216-4222-9cd7-82756d577151	Metoprolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8600097420310	presolol 5mg/5ml ampule (hemofarm)	\N
583e7f57-bf57-423b-a77e-01f1e5503174	Paracetamol and Tramadol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107706	Zaldiar tab (Stada)	\N
eae7f24a-891c-42a9-9b4d-1120cbbfade6	mitrazapine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9323610009845	azavan 30mg Tablet (Mylan)*	\N
74f9534b-de86-4629-84ae-6706d2f3d9db	ketoconazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260216991356	KETOVIT 150ML  SHAMPOO (CALELIN)	\N
77eb5316-aee9-4dfc-8737-3763cfdc24f2	clomipramin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	111653	Fuana 75mg 30tab (Future)	\N
ae35b806-4e0f-4bc8-bc72-7383103388fe	Amitriptyline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820022240606	Amitrilek 25mg 50tab (Lekhim)	\N
0b2e3034-975e-457f-ae0a-fbdd6ad34427	glucosamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3800230170804	Glufast plus 30sachet(Santo pharma)	\N
4aef92a2-e7e5-40bb-a3ca-e401ec67f010	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5023049408816	Growth plus 120 chewable tablets (ultra pure)	\N
af402130-490f-4487-9826-f2669b520962	Valsartan+Amlodipine+HCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213007041875	Tri-pland 5/160/12.5 tab (Ultra medica)	\N
77856ddd-9fb4-48bd-9ac4-3a5585f8b505	cetrizine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9557892108907	CERITEC 10MG 20TAB (Y.S.P)	\N
c6adf3be-794a-42cd-8635-284b981a0d60	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213019231875	Diacolin 10/5mg 30 Tab (Ultra Medica )	\N
dc24456f-e461-4430-bc0f-3ddc54335c24	Probiotic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	VWPMDR	INFLORAN BIO PLUS 25 TAB (DSEMA)	\N
fbae52e0-59f4-4f32-95f5-b32b15a938d8	tamsulosin+dtasterid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8905887002036	TAMSTERIDE 0.4/0.5MG 30TAB (HASCOT)	\N
95b3562b-f771-401c-8a4a-e902d272250a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117393	BARUM-TIE MAMA	\N
1e2e52af-b305-4d21-b2fc-fc315ede3a7f	sodium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684127689786	NASAL SPRAY ADULT (BAFRA)	\N
e8d79c73-07a3-4409-a7b1-b4155ee3d05a	ondansetron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3665051000026	ZOLINA 8MG 30TAB (LA COLINA)	\N
ed069c37-6d1a-403b-a180-aa1b11410e87	Cefalexin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906014105194	Cefa SAN 500MG-10CAP(SANJIVANI)	\N
5e1ecbea-f96c-4573-aec9-569fb2211840	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	119990	jarasy control	\N
4d5c7576-1494-45f9-852f-cd4f6c819f2f	Salbutamol+Bromhexin+Guaifenesin+Menthol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437026063078	Hola Growth & Appetite + Probiotic 60 Gummy	\N
ea5dc8b2-7169-4fe7-aa0c-f2e3a2def38d	baby shampoo	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260756570646	MAMA AURA Baby Shampoo -(MAMA AURA)	\N
ac446e60-cbfe-4809-b076-09e9f5170b23	cranberry	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260586492385	CRANBERRY PLUS 30CAP (MADOX)	\N
52e436c5-1a44-47cb-b762-7a198876998b	SHAMPOO	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3282770053029	Ducray Dexyane Gel 400ml	\N
2d69a565-d41a-45e8-9883-3e5bccfa73ea	etoricoxib	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683845774804	mevcoxib 60mg -20tab (meiva)	\N
a7e11d97-5230-4052-bdaf-712fa53ab22e	hydrocortisone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121649	hydrocortizon-d cream Sdi	\N
ac008e2c-7d80-4f06-b0a1-e72babc5c6cd	sodium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121890	Hypertonic Sodium Chloride 3% Bioflex	\N
31546c0f-b498-4896-b5f8-8ca1d0e7d800	Verapamil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122673	isoptin 5mg/2ml ampule (VIATRIS)	\N
57d3593f-3e9e-4022-8661-943465d34ab1	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683744497903	Mir Grow Syrup -200ml (mirlife)	\N
02642518-41ff-4835-8b58-ce96c1bac9a8	Quetapine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	113545	FUSERO XR 300MG 30TAB (FUTURE)	\N
273f7896-2f55-4305-a043-05c5694b0807	hydralazin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906143232334	HYDRALAZINE HYDROCHLORIDE INJECTION 20MG/ML(JOHN LEE)	\N
f40bdd36-cfe5-4bfe-9253-499a73cb17e4	sacubitril+valsartan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213008151870	SACOPLUS 49/51 30TAB (ULTRA MEDICA)	\N
f50f1e8c-0f0f-444c-8dcc-dd9c29c8941c	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6950239218018	mamay intelligence baby 60ml (china)	\N
95ac4cbf-6d00-48d3-9be7-05a0d2e60549	L-Carnitine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060288391233	L-CARNITINE LIQUID 500ML (TRUE VIT)	\N
d600f5f4-a215-4444-8e38-ca383ca85b40	Risperidone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5906720536889	RISPERON 4MG 20 TAB (LEKAM)	\N
e8e54a47-885d-4dda-aced-80711671c4ba	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4022679002501	multi-vitamin 20 effervescent tab (sunlife)	\N
87e17aaf-d41b-4aaf-9d87-5e0a3c2420af	etoricoxib	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683845774811	MEVCOXIB 90MG 20TAB (MEIVA)	\N
0a7a7c9f-196a-4e76-92ea-6ead3e38b134	FSH	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906004260858	EUVIFOL-HP 75 MG IU 1VIAL (SA SAMARTH)	\N
93b0f794-3897-4c89-95ef-39d49f7159b9	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	08961102260872	EMGLIF-M 12.5/1000MG 60TAB (GENIX)	\N
3f33ea36-f81e-45f3-a09d-4ae5d6994de0	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5021265222605	VOSIONACE ORGINAL 30TAB (VITABIOTICS)	\N
d14b4178-f44e-440f-981b-26dee3624fca	NEPAFENAC	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944728006683	NEPROM 1MG/ML 5ML (RAM PHARMA)	\N
b039532a-0b5f-4e78-8c72-7057e5530d01	L-Carnitine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906003632816	RELEAN 30CAP	\N
57e96b43-bd09-4a1d-95b4-f1304ad672cc	Montelukast	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200403001696	SINGUMENT-S 5MG 30TAB(MEDICARE)	\N
09a2ad26-c22e-485c-9d3c-80aa705ae77c	zinc	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055515901764	ZINC DEP 20ML DROP(XENO FARMA)	\N
6dd4d227-3718-4f89-a608-681e47fcf2f1	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3031500311614	uveblock 50+  tinted fluid(isis pharma)	\N
30014b15-6be8-4615-ace9-a5c98d68a3cb	Lamotrigine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002249309	epileptal 100mg 30tab (farmak)	\N
724cc3c7-9be0-4c62-b3c0-11694d83c297	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117574	LAZGA la JEGAY taqal	\N
6dc062d4-3b79-45ed-a534-72e531fc94a2	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117577	Rossmax BP MONITOR	\N
fbc3607b-962f-4bb5-b631-7fd3d8840ac7	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117578	Top Jalda	\N
9355e2a2-fdd8-458c-8b1e-c3945a71a03e	xylometazoline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002238693	farmazoline 10ml nasal drop 0.05% (farmek)	\N
a8e69436-4579-4f67-9886-cd71248702e6	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680199900132	Clodifen supp 12.5mg (World medicine)	\N
54706a87-89c4-4861-b386-57963b5cae87	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	214064807107	OXY WATCH FINGERTIP PULSE OXIMETER (CHOICEMMED)	\N
ddb82bac-2f35-4238-9a16-7b2664f83b47	FEBUXOSTAT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003535612	ZURIG 80MG 20 TAB (GETZ PHARMA)	\N
1242d8c2-fe40-474d-8138-e9c587d7f682	solifenacin succinate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6285147004973	Urilax 5mg Tablet (Tabuk)	\N
2f113c2f-c343-44fd-a066-64f60ff2851c	herbal for digestion	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8059796190077	RIFLUSSAN PRO 30TAB (PHARMILANO)	\N
1dbd01f4-aa08-4d48-929b-23a08a0ab8be	sodium hyaluronate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435080004747	Acuaiss ultra eye drop 10ml (espana)	\N
853640d1-2b26-4b10-a80f-3adafae30e3c	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3665084000055	STEROGYL-H-600000 IU Ampul (DESMA)	\N
8ab64639-616b-4101-a428-ed7482549773	Indometacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906103240553	indocap-100mg suppository (india)	\N
32c2ca12-74e4-4ec5-ba3a-70c6f9da1a58	betamethasone.	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699828750406	Cales 3mg/ml+3mg/ml 1amp (kochak pharma)	\N
ef2a3845-455b-41cf-80b2-a68f6ceb526f	fosfomycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056147650099	vigafos 3g adults  1sachet (vigapharma) italy	\N
3ba483a1-d81c-4232-aa2d-87f972377ea4	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	063935028396	energex to go 5ampule (adrien gagnon)	\N
75a024a5-a415-470e-8199-be8ab238bc53	Furosemide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221094060013	LASIPHAR 20mg 3amp (pharo pharma)	\N
23f10563-4759-4036-8828-ccd0345c1b6b	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437014389449	Babe super fluid 50spf (sun creeen)	\N
23f7b7e4-5d5e-4878-86c5-4b0c5c4f7e1c	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269770010	NEOTONE GEL 150ML (ISIS PHARM)	\N
3a773c4a-0531-4655-a64e-c34e954b986b	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	110771	roll paper	\N
646b3d86-a0db-4557-b05e-6d341bfca10f	zinc	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	110782	zinc-it 150ml syrup (xenofarma)	\N
f5d28449-f1f4-4187-8536-af1a19471725	betamethasone.	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063984870	Beta 0.1% drop 5ml (Lincolin)	\N
8111d097-7b98-47d5-a145-5eb37d6c67fe	Valsartan+Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232354959	ValNor plus 160/25mg 28 Tab (Normon)	\N
d54c1a9a-8930-4e78-96df-614c01990757	Valsatan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232354928	VALNOR 80MG 28 TAB (NORMON)	\N
d6a4da5b-1507-4dc0-88f8-3d024fde4f84	Meloxicam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232335651	MELOXICAM 7.5MG 20TAB (NORMON)	\N
bedef27a-044d-4925-8b80-f39b68741c2a	SHAMPOO	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482525000	NUTRISOL ARGAN SHAMPOO (NEW DERM)	\N
a6824a03-7c3f-407d-ae70-febc034a9d16	enoxaparin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684302536591	Proca Forte Spray (VITA Forte)	\N
19eda364-aab7-42f6-9a02-f6363b4480ba	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117934	DIBASE 2000IU 30CAP (ABIOGEN)	\N
8d32b054-4f25-44c6-aa4b-eacdfbe1b360	acetaminophen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5017123055232	Paracetamol 500mg  32 Tab / CRESENT	\N
7f956f97-594c-4d4c-b1eb-fc4327ed584f	progesterone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063989332	next 72 1.5mg tab (lincolin)	\N
39a58337-f791-49e5-83a0-776dbc03c7f1	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8413400018964	Bio 10 Forte Night - Bella Aurora	\N
d0aa9b60-8793-41cd-b289-6430237ff54a	Baby Cream	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260756570103	MAMA AURA Baby Oil - Germany	\N
f07ae419-b213-4291-bc4f-10aefa0fcfbe	Probiotic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8054956421916	ROVALAC 20 CAPSULE - VALUE MED	\N
233331c5-22d3-4679-adcd-5c5a9ea6cebf	norethisterone acetate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121270	PREMOUNT - N 5MG Tab - Century Drugs	\N
06311a85-1bb8-4df8-b8a4-c67a1c81b27f	phenytoin sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121452	Epitoin 250mg/5ml - vem	\N
54f330ad-5e55-4c1f-b244-e39f402b53e8	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437026063276	hola ultra Hierro+ - Hola	\N
8cd6597f-d42e-4437-ba5f-278a201c7658	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437026063160	HOLA COMPLETE WOMENS GUMMY(HOLLA)	\N
745e8d59-6739-45ea-997a-e9d3c404ce24	Amoxicillin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8720053240704	Vanamoxyl 250mg/5ml - VAN PHARMA	\N
9943bb1e-2b16-4aff-9d39-1df7f558bacd	calamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906159950727	calamine lotion (aqualab)	\N
a4d5560e-b3d3-4a87-9e88-1afd97d19230	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123328	DIBASE 25000IU/2.5ML (ABIOGEN)	\N
345fcedc-008a-46b7-b7ea-69f8279b59d4	Montelukast	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875000457	montix 4mg 28 tab (pioneer)	\N
d7494bf7-91b7-4a6f-a464-cbe9264a1795	Candesartan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260747723211	Atacand 8mg 28 tablet (AstraZeneca )	\N
d7ef9862-b315-42f5-8a48-8162eb1ca34e	Captopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5290931000087	rilcapton 50mg tablet (medochmie) cyprus	\N
82883ead-3c3a-4a65-b3d2-ace1ef6c08da	Clotrimazol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063982142	CLOTROLIN 1% 30ML (LINCOLIN)	\N
35cf39c9-d698-48cb-a80a-427444fd5efe	Mometasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111046074	MOMADERM 0.1% 30G CREAM (AJANTA)	\N
dcd1e47e-e4e2-4a19-8805-8c4b73d3c80a	Salbutamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221151000891	FARCOLIN respirator solution 20ml (pharco)	\N
166b632b-3d74-41b4-8540-38ac6c1b157b	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760095250021	VITIX ACM GEL 50ML (ACM)	\N
ea519c4c-b72b-4bb1-a90b-5c8059ac62c6	Metformin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3596540050171	Glucophage 1000mg tablet 30( merck)*	\N
128f8ab1-1412-445f-bcb8-c8012ac94008	Risperidone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200403002136	BELASPERDAL-s1mg/ml 100ml SYRUP (medicar)	\N
deccf6d2-12c8-4d6c-b61e-4a28c3971bf5	HAIR PRODUCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482540140	NUTRISOL ARGAN HAIR SERUM 100ML (NEU DERM)	\N
e281e7a7-be64-4849-b1a1-4e86b5cebfea	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5065014101797	MILK THISTLE 100MG 30TAB (BRISTOL HEALTH)	\N
1abec479-00b4-461d-b851-4519864a9529	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900168352445	BIOSLEEP DROP 30ML (BIO ACTIVE)	\N
f2754c11-4a75-4d45-885f-5bab10c70a83	Clarithromycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8400033904443	vidaclear 500mg 10tab (vida)	\N
f9568b11-2d7f-4954-992c-e3f484e2ae9c	pregabalin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8400044891541	PREG-AIM 75 MG 30TAB (AIM)	\N
ac1901d1-9886-47d1-bfc3-976f4b47580c	Gentamicin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823006410750	GENTADAR 40MG/ML 2ML 10AMP(DARNISTA)	\N
d762597c-72ba-4f18-98ab-bd038633eb68	tamsulosin+dtasterid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3808746337230	DUOPROST 0.5MG/0.4MG 30TAB (BIOX LIFE SCIENCE)	\N
7462ae95-3567-4826-9e3b-80bdc25ca5ca	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437026063269	HOLA ULTRA ENERGY 60GUMMY (HOLA)	\N
bf2bcb74-7d13-4c1f-a1d6-98f003807060	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211363308083	LIGO BABY OIL 250ML	\N
d234ae68-f2d8-4cee-99b3-3bf20a82ed3e	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437026063191	HOLA ULTRA ACV 60GUMMIERS(HOLA)	\N
6ab85c21-2e19-491f-9d69-d8ec9d8dc720	metoclopramide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122584	METOSWISS 5MG/ML 2ML 10AMP (GMP)	\N
3804c316-4dfc-4bfa-8081-4a518a76f230	Captopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032110428	CAPTOPRIL 50MG 20TAB (EIPICO)	\N
c8cf6a6b-5619-4b96-b6de-4adde77318d3	Telmisartan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8961100976812	HILSAN 40MG 28 TAB (HILTON)	\N
0ddf16fd-0157-41ea-962f-010558f46671	Gentamicin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122978	LYRAMYCIN 80MG/2ML 10AMP (LYKA)	\N
6a3ae4cb-d503-47a1-9bd3-22aa997127cf	mesalazine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8905887003583	MESAZINE-DR 500MG 30TAB (MASCOT)	\N
24360426-8dc7-4d06-af0d-44e548e5841d	dexamethasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944728000193	DEXA Tobrom 1/3 mg eye drop (pure pharma)	\N
6237c338-61f1-4e46-a875-e0f68f0c8bff	Triprolidine+Pseudoephehdrine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	113041	DR-ACTIFEEDZ 100ML SYRUP (SDI)	\N
d367d5ec-2a0c-4532-9cfe-656c7c989d26	esomeprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875001041	ESOPRAZ 40MG 14 CAPSULE (PIONEER)	\N
f145aaa7-7a4c-494e-9362-6f045c02d628	IPRATROPIUM	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4048846000286	ATROVENT 20MCG 10ML 200 DOSES(BOEHRINGER)	\N
0ddfd2a1-6556-4e39-b62d-520c14aa4420	rabeprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3804756362842	GASTROX  CAPSULE(BIOX)	\N
e0a2a131-9a59-4375-a0cc-88d89285e1d1	adenosine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	104980	adozin 3mg/ml ampule (vem turkey)	\N
2604be67-61cc-46bc-bbc8-8e16fef770af	Levofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120661	PYLERA -120cap (JUVISE)	\N
f84c330b-fd20-49bf-80c6-5a20733efbc8	latanoprost	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6192012111608	LATANOCOL 0.0 15MG/0.3ML EYE DROP (UNIMED)	\N
b3736e05-d6ca-421f-8aae-3759c9b06cee	Ibuprofen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5310090005492	Rebol 200Mg Tablet (ReplekFarm-Macedonia)	\N
90d914a3-d7a9-4a8b-a1bc-fa6b746ae1ca	GINKGO BILOBA	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3800230170743	Brain grow 100ml syrup (Sant pharma)	\N
c403e36c-52bf-4dc8-b681-83f6ed8c1866	Amoxicillin+clavulanate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065015377	AMOCLAN BID 200mg/5ml (70ml suspension) HIKMA	\N
4264e98e-07ac-4243-9feb-1d55367d1273	indapamide + perindopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3664898116662	coversyl 10mg tablet (servier)	\N
1e57bd8d-9761-43c8-af5f-11db2a7d4ef6	Sitagliptin+Metformin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875001683	SITAVIA plus 50/1000 (pioneer)	\N
813bb922-6891-496c-817a-c9fbee45feb6	Ciprofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6214426094855	ciprocort 10ml suspension (syria)	\N
74581ec3-d1f7-4ed5-9acc-c17934c5d1a4	levocetrizine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9501100942081	l-cet 20tablet 5mg (zynova)	\N
3ced3213-0f66-4a55-b508-6534aaba06c2	alprazolam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	xani	Xanised 0.5mg 100tab  (sobhan darou)	\N
c5aa9473-82f9-436b-9aab-b02b3e109103	dutasterid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251870090002	dutamax 0.5mg softgels (TQ)	\N
30b4524f-7c09-4da8-856a-6d9038514c30	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437014389296	BABE STOP AKN REPAIRING MOISTURIZER 50ML CREAM(BABE	\N
541c99be-05c4-49b1-80ee-81da1a4b4ef9	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	nnn	nasal splints singles soft form thermoplastic (beligum)	\N
1869f627-8a21-4239-a2b4-d2228923291a	cranberry	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260675340078	CRANOSEPT 1000mg 30 sachet (hoffen)	\N
3cbcc558-193d-4561-a611-3081b7c74805	dorzolamide +timolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680199019797	Dorzaspot 5ml eye drops (world medicine)	\N
3177f90d-44cb-4bf4-af6b-e44bcbec3e4c	sodium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	03000	Sodium chloride 0.9% 3000ml (Osel)	\N
08cabb78-dcca-4827-85f5-29eb20739cca	adrenalin amp (Darnista)	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	111785	Cardenor 4mg/4ml amp (Vem)	\N
9b2142a4-c95a-49a2-972e-9d070fd6523b	levocetrizine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9501100943071	L-CET 0.5MG/ML 100ML (ZYNOVA)	\N
5f1a42db-aa59-418c-a2bb-76cb8109e4e4	Olanzapine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5213008080546	Olanzin 5mg 28tab (Kleva)	\N
c1cd5bd4-d577-48fc-baa8-61cb08feefd7	Olanzapine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5213008080539	Olanzin 10mg Tab (Kleva)	\N
5071d169-4b93-48ca-86cd-1d4452c0eda1	Carbamazepine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9504000088422	Carbezapin awa 400MG 30TAB(AWA MDICA)	\N
ad90e5e8-7b97-4f1a-8fe7-ae6e600ad92f	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8057639340047	FERTAL M POWER 30SACHET (ITAL PHARMA)	\N
2b7f081e-d390-4ecd-bebd-d3be26a8ffac	atropin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906017461754	myatro atropine eye drop 1%(ensight)	\N
0a72a456-eb84-4d60-be04-a4df3432880e	Levofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9501100942975	ADVAQUIN 500MG 7 TAB (ZYNOVA)	\N
e969817b-5116-4bc6-987e-722d78e2100e	BROMFENAC	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118154	BROFIX 5ML EYE DROP (JAMJOOM PHARMA)	\N
29ea9a87-f5ef-4b1f-86a7-674030cee32e	vortioxetine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003194338	OXIVORT 5MG 28 TAB (PHARMAC VO)	\N
8a770d04-bee3-416c-9c33-13888d011fdb	vitamine B12	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904187810471	BKWIX 12 1000MCG -IM AMP	\N
e230bc0b-55dc-43bc-b5da-cb1818909f9b	LABETALOL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121729	LabSet-100mg -30tab (sanjivani)	\N
16a40d2c-3546-446c-b852-fd952b324e0d	Bromhexine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9555025107797	Couvent Syrup 100ml (KC.K)	\N
02016e7c-6d6a-45af-9c80-244807deeb58	Albendazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9504000087869	Albenzol-S AWA Susp - Awamedica	\N
bc7d7e83-ae6e-44e6-bd22-bdb015d8aa5e	clobetasol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211072025356	Clobetasol cream (bahri)	\N
1b51a8d2-f599-48f9-8acd-416b8536dc78	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964001924876	Elinjec 500mg/10ml - Sami Pharmaceutical	\N
51d82c04-dfb7-4e3d-ab92-7c126236ff17	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123404	art-cast fiber glass 4	\N
421e332b-ae04-4005-9bfc-674585c62b33	Aceclofenac Sodium + Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680881010071	EZUFIX 10MG TAB - NEUTEC	\N
7d94cf90-b9d9-495d-bc31-8b3b3362cc8e	Levetiracetam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875001935	LEVEMAX 100mg/ml 100ml syrup(pioneer)	\N
b288b5fe-ecb7-491d-bacf-d4b0d6b76942	Captopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032110411	CAPOTRIL 25MG 20TAB (EIPICO)	\N
155d5018-35cb-4287-a05c-c40164747c79	vortioxetine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003194345	OXIVORT 15MG 28TAB (PHARM  EVO)	\N
1bfb43db-cbd4-4736-97eb-31b185eed8c6	Chlorphinramin+Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211004010108	GESIDROL 20TAB (BAHRI)	\N
47d16455-7793-40c8-962c-590a35428dc7	isotretinoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683391113874	RETINOL SERUM 50ML (ROOX BEAUTY)	\N
6b083182-5483-475a-aa20-ab396cb5b788	methyl prednisolone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944728007581	SOLU-ROM 500MG VIAL (ROMPHARM)	\N
b52568b7-e7bd-4476-90e5-3008f6385f3b	metoclopramide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9504000086060	MetoPramid Aw 10mg 30tab (awa medica)	\N
1a15bd75-5d60-4972-9ea4-d98fcd445e78	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107985	Astralen/Polyester Tape (shrit rabt)	\N
52ff7ed0-4f13-49b4-a603-dc29d211ad29	ketorolac tromethamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944728005570	KETOROM 0.5%5ML (PURE PHARMA)	\N
0309f325-fbfd-4549-a253-309f0734f1e3	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437011329240	BABE LIP CARE STICK 20SPF (BABE)	\N
d6ac7afc-ec85-4feb-984d-f86a65174e13	ANTI MARK	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437011329059	ANTI-STRETCH MARK 200ML CREAM (BABE)	\N
18a5a94d-4f88-4bcb-a07d-5ca727be0be8	herbal for cough	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8005473387322	PLERASAN 150ML SYRUP(A.B.M)	\N
65b91bc1-0643-4493-8b7a-4b1743d347d0	paroxetin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118804	PEXOT 20MG 30TAB (HELIX PHARMA)	\N
4f5e4b14-0692-4533-b598-876ca50c37a5	haloperidol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	-00276759	HALOPERIDOL-NEURAXPHARM 5MG 50TAB (NEURAX PHARM)	\N
534805b5-12fc-42f1-9966-c7677735828f	ceftriaxone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3104444258748	TRISUL 1.5MG 1 VIAL (AVOTI)	\N
b14d9a9b-cf2a-433b-9104-553104acb6b1	Ibuprofen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5285006160353	FEBRIDEX 100MG/5ML 125ML (PHARMADEX)	\N
f79eae09-2887-4713-b2e5-312739dc9441	Mometasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211072056558	CORTACON 0.1%20G OINT (BAHRI)	\N
d596c7c6-0b6e-43e1-afae-9d33a135ff58	zolmitriptan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8406332	ZOLOCAST-X 8 TAB (CASTILLO)	\N
1d744562-a768-4f93-b366-78b87cd6669c	Dompridone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251148140415	MOTILAT 10MG 30TAB (RAM PHARMA)	\N
0f59e032-672e-4f18-b64c-43fc589fd1c0	clobetasol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211072016583	CLOBETASOL BAHRI 30G OINT(BAHRI)	\N
7babff5b-9a87-4db5-916b-1838f998c9e8	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8961100973590	XENGLU-LIN 25/5M 28TAB (HILTON)	\N
fa886be4-c60e-47ca-abd0-eb8b952a1f1c	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906161742853	PACIFEROL-D3 300000 IU /ML(HIGHTECH HEALTH CARE)	\N
0ef565cc-89d1-4ded-b41e-be6709e2d087	bisacodyl	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906103240539	BISOX-5 5 SUPP(PHARMACHEM)	\N
4028d7c1-82ac-420f-af75-458a07c3815c	bisacodyl	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906103240546	BISOX-10MG 5 SUPP(PHARMACHEM)	\N
e68ef597-1022-451b-a455-8c301f9a4a11	calcium&vitamin D	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	204000610164	CALCIVYTE 90TAB (VITANES NATURE)	\N
c8ceaee0-8d7c-4066-822c-7fb3b9937152	naproxen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232350777	NAPROXEN 500MG 40TAB (NORMON )	\N
1d484e0f-db76-41cf-b0db-5977c5ca2ef3	meropenem	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	634158758645	MEROPENENM 500Mg 10VIAL (BIOMEDICS)	\N
04290950-e6c4-43c8-8686-165b015726d6	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900168352056	OSTEOVITAM Syrup 200 ml (BioActiveT)	\N
24bf7c9c-05a3-4583-950e-00b827bef2ef	Telmisartan+Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680881012891	Telmodip 80mg/10mg tablet(neutec)	\N
4b36bf08-2635-4102-b4ab-64a44be8c095	ketorolac tromethamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100104	Occular 10ml eye drop (edol)	\N
75cd8a39-c6f6-483f-a95b-c7b70a942dfd	chlorpheniramine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101175	Libraxam 7.5mg tablet (samara)	\N
5baa5490-cfec-468a-b1ea-c29b86d4c09d	collagen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	608786010031	Artigen Hydrolyzed Collagen 60 CAPSULES (RENOVIA)	\N
2a79f843-72f3-48d1-bdd0-669f7703784f	herbal for digestion	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901138500573	Bonnisan 120ml syrup (Himalaya)	\N
b4dd42c1-df00-4da9-852e-255a59463935	Amoxicillin+clavulanate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065015391	amoclan BID 400mg/5ml (hikma)	\N
2c65fea8-f801-4909-b78a-a9d634441a47	Azithromycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065015100	zomax 500mg tablet (hikma)	\N
eeeadaae-b7ac-4ce6-8f82-9a1c5c967216	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3337875546430	ANTHELIOS XL SPF 50+(ANTI SHINE) gel-cream (la roche)	\N
5308b877-1cb3-49d6-b93e-72db4981898a	herbal for digestion	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5026143996234	BN-FiberPLUS 60 CAP(BASIC NUTRITION)	\N
78638143-1d66-41dd-addb-390d06042b2b	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6291100080045	adol 250mg 10 supositories (julphar)	\N
8c4171ea-fa71-453e-b477-9c242816ad36	vitamins B1,B6,B12	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640153087874	Neurorubin-forte Tablet (acino)*	\N
f33f1f2e-0135-4fcd-8124-3a7e235fbc7a	Cefpodoxime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699525097019	Seftech 200mg 20 tab (deva)	\N
6c323339-4b92-4e2f-87e0-667da8a62c7a	metronidazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901150000426	Metronidazole injecttion 500mg/100ml (Ahlcon)	\N
15d2b660-5f8d-4ce4-9c34-2ecc3c02eaf3	Moxifloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	111845	Moxedol 0.5% drop 5ml (Edol)	\N
c33e4c23-9645-42bd-a998-36938df97934	Amoxicillin+clavulanate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5993863267411	CLAVOREX 1000MG 10TABLETS (REX PHARMA)	\N
81ff7075-b3fb-4d94-acb9-c8cb7bbe7681	LINEZOLIDE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964001921493	ecasil linezolid 600mg 12 tab (sami pharmaceuticals)	\N
7339bc1d-1d96-49fe-8f7a-4b74570a39b2	Sitagliptin+Metformin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213019211778	METAGLIPTIN XR 100/1000MG 30TAB (ULTRA MEDICA)	\N
c2e0eeac-8d36-41c9-a470-479f4c2410d4	Escitalopram	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251870043305	Exopex 20mg Tab (TQ Pharma)	\N
ccf41acf-dd6b-4f58-979b-32576b1b4e75	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	116723	SYNTHALIN MESH 15*15	\N
c29866cb-eaee-479b-8e13-752fc3c91cf1	vortioxetine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003193942	oxivort 10MG -28TAB (pharmevo)	\N
42d5fde2-d617-4415-88fa-4b049eb27911	fluconazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032131539	LAZO 150MG TAB(EIPICO)	\N
8d1e3da6-639e-4775-8074-ec3c965bf762	misoprostol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6291103841759	MISOTOLE 200MCG-10TAB	\N
ed1ed062-4612-461d-99c4-ff26288e87bf	Tamsulosin Hydrochloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065055403	Vulga XR 55MG -30TAB (HIKMA)	\N
ff041b5f-0daa-4f72-a96a-c30419bef3fe	potassium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251159062065	Edarbcylor 40mg/25mg tab (HIKMA)	\N
b02c1e56-375c-4096-a068-4798deceeaeb	Valsatan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251106000195	Diostar 80MG -30TAB	\N
82ac6bb6-6ed1-43bd-8f5d-33946263fb57	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253870429	Pharma - VIT 30TAB (PHARMA)	\N
841f867c-7326-4cc2-a353-c7aa54d633de	Valsartan+Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251106806087	Newstar 160MG/5MG -28TAB (PHARMA INTERNATIONAL)	\N
685c9a71-3050-4fee-a745-a879ca5242a1	Other	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683429642444	KIVO OSTEO-FLEX GEL 75G (KIEVO PHARMA)	\N
c483790b-eb57-4669-afcf-099d568c61a7	carboxy methyl cellilose	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8961100973446	Fercari 500mg/10ml vial (hilton)	\N
4af22963-7ef4-4e46-b4a9-a96462fe9db7	Rosuvastatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	08961101773465	LOSTER-EZ TAB (HCLIX PHARMA)	\N
ceae0be6-5e9f-4647-9c72-747ae55b0600	carbimazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065063149	Reagila 4.5 MG -28CAP (HIKMA)	\N
d5a6e7a1-fa7b-4fd3-a173-968c8d8ae036	Olanzapine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6291103842503	Onzip 2.5MG - 30TAB (QN PHARMA)	\N
7c46c2a1-eb85-4b1b-9004-0506fd5cad1e	vitamin E	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5070002560005	Vitamin  E 400 I.U -30 soft gels (HOFFEN PHARMA )	\N
0da8f593-a691-4e52-8edc-48edbe44f4a2	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123120	AQUASOFT DIAPER CREAM 50G (AJANTA)	\N
56cc60c4-eb0c-4a38-9218-8a3caf8a681e	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123343	Ginkobin Plus Tab - pag pharmaceutical	\N
355ca6d0-1def-42f9-a537-d10cfcf4230e	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123403	art-cast fiber glass 3	\N
66c19258-e56b-4484-a8b2-d7626fcbf544	fLUOROURACIL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4019338609638	Efudix 5%cream 20g (meda)	\N
0c60d99b-6e94-4ff2-a74f-07ea5c66ac69	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213019191872	diacol plus 12.5/1000 mg 30tab (ultra medica)	\N
32723d35-fbf4-4cba-8074-b146ee619b8f	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4009932922400	KINDER Multivitamin syrup	\N
521740de-7b2d-498f-9edf-9cada528e002	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820142437610	PHARM-D3 5000 IU 36CAP (PHARM-D)	\N
7f8e5341-d3ad-423e-925c-df1fa90274b4	Nystatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032222091	NYSTATIN 30ML ORAL SUSPENSION (EIPICO)	\N
67f5c2b0-6517-4373-977d-09165d86bb62	permethrin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063989875	ESCRAB 5% 30G CREAM (LINCOLIN)	\N
12f2f868-6fc3-48f8-94a9-8c27ecc8e398	pantoprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7557721321448	PANTOFAST 40MG 14 TAB (CITRO PHARMA)	\N
8416dbd1-c8e5-4c5a-a268-a5877c542a89	Risperidone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5906720536865	RISPERON 2MG 20TAB (LEKAM)	\N
9012bfd8-b439-400f-83d5-929f2ddc35c9	Other	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8681990380635	DR.TINNITUS 60CAP (WELL PURE)	\N
df2363e0-1986-4153-a71c-eb7478c8bd6f	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120715	ALFEN 75MG/3ML 10AMP (ALBORZ)	\N
40b3c91e-2ae4-4438-bbf5-13102ae90f41	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8714207500431	ACTIGEL MULTI GYNE 50ML	\N
3ac6cf9e-ff58-4fcd-b516-54a163bd85cf	zinc	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260606990235	ZINCWESER 200ML SYRUP(WESER MEDIC)	\N
88aa1445-dc1d-483e-b686-5e2459ea5c07	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6007218001496	BENNETTS BABY BATH DROPS 200ML	\N
da8111a6-e2f8-41e9-8449-576d507d92c0	Tadalafil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111046234	KAMAGRA 100MG 7  ORAL JELLY (AJANTA)	\N
3660e050-22c8-4e20-818b-e126d48634d2	betamethasone.	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8594177490587	BETADERM 50G CREAM(VH PHARMA)	\N
9cfc0dd3-a95a-4bc4-8c01-aa6cf14e363d	mesalazine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640180263449	PENTASA 1G 28 SUPP(FERRING)	\N
4b591586-74ea-4371-b586-b21f9b04e351	CARBETOCIN	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640180263142	PABAL RTS 100MCG/ML 5 AMP (FERRINGS)	\N
dcaf3c1d-d927-4224-adec-2538af324399	herbal for urinary system	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221094061126	Detronin syrup (120ml) Egypt	\N
824a6796-985d-4605-8b57-eb05dbaeb2e5	lubricant	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8698712453249	Strowberry lubricant gel joy drops	\N
a6d90b77-8593-4270-abe3-ae1eabca9a07	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281007060721	INFALAC AR 400G MILK (0-12)	\N
81168b5a-3a2b-44ea-a7a8-0451609ef792	Ibuprofen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251158670308	TASKINE 400MG 20CAP (UNITED PHARMACEUTICAL)	\N
cd308575-e2a6-436b-b88e-76e8a8395009	Levofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118721	LEVOWESER FORTE 750MG (WESERMEDIC)	\N
1e3aee53-3218-4aa1-a157-154d8c9805d2	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3337872414152	pigmentclar eyes antidark circle 15ml crem (france)	\N
48ec2580-b956-4960-8bd3-13aaf1240d87	vitamins B1,B6,B12	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260675340108	NEVOPLEX SR 30CAP (HOFFEN)	\N
b8919aaf-43d5-46de-82af-f3a4d9480529	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281007042000	EVOLAC PRE 400G	\N
c7fbe324-f486-461b-a1ce-d3ef3ef21944	lubricant	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8698712453256	Cherry lubricant gel joy drops	\N
cca3ad27-79ce-4b04-8349-f83d85640868	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8720165057030	confy lac milk LF (dubai)	\N
d8fc490a-3a2f-4db1-835c-a2476e65a845	silicon	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253014200018	Scarmed Silicon Gel 15g (Sana)	\N
c4bd0ddb-93b9-43d7-8fc2-70788f7257c6	dorzolamide +timolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100133	Protizol 5ml eye drop (edol)	\N
66e5f059-805c-4370-9b1b-1c301b08f2b8	gatifloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281269065083	TYMER EYE drop 5ml (jamjoom pharma)	\N
35ec4c80-51fa-496b-8195-5474a09fc1e7	Neurobin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002223972	Vitaxon Amp IM (Farmak)	\N
12b0a176-47eb-4f73-b3e5-4bd032feb4ae	Saxagliptin+Metformin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5000456065283	kombiglyze XR 5/1000 mg (astrazenica)	\N
af77b157-8cd2-4740-b989-a754d840184d	adrenalin amp (Darnista)	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	465	adrenalin 1mg ampul( osel)	\N
5c4fe65a-7be0-4a9c-baf6-e10060fee506	Gabapentin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251106000188	nurona 100mg capsule (pharma international jordan)	\N
1ab4d39a-05e7-411c-8f4a-ac05417a416f	metronidazole+miconazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251159037308	dentagyl 20tablet (hikma)	\N
2ffee888-c896-43e6-babb-aa51da946fbe	Montelukast	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5310090013169	MONTEKAST 10mg 30tab (replek pharm)	\N
7a752416-2b79-433f-8635-189ac381e76a	memantine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251870085039	EDRAK 10mg 30tablet (tq)	\N
4f6653a5-2743-4bcf-ae08-ea48eb48a45c	Drospirenone+Ethinylestradiol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	108984	YASMIN 21TABLETS (BAYER)*	\N
79cfc0d0-bb51-484f-a991-304a1390a77f	budesonide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5000456010887	Pulmicort (budosonide) 20*2mg/ml (Astrazeneca)	\N
95b9b4ad-0776-4755-b1fc-0f3766215984	sodium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	10001000	ISOTONIC SODIUM CHLORIDE 0.9% 1000ML IV FLUID	\N
427b349b-e251-49b7-a775-ab4b47647e77	Metformin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7709416493071	Metfor vitae 850mg 50tab (Galenicum)	\N
2b3b83fb-f1d1-4bee-bdd2-e64ce2bdc016	tamsulosin+dtasterid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7796285289553	Linus Duo 30cap (ELEA)	\N
e4ac3ce2-147e-4960-b206-e56bf1665039	valsartan+HCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232354942	VALNOR PLUS 80MG/12.5MG 28 TAB (NORMON)	\N
1dc68284-7334-4a6a-9c5e-c021de77c0ac	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032250339	epifenac 25mg 5 supp (eipico)	\N
7dd92da3-8a8a-496e-828b-48eed1f1c496	Amoxicillin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901040688208	AMOXICILLIN 500MG 20CAP (MEDREICH)	\N
16c65f64-936b-4a14-a7f5-cb37292ee4cf	levothyroxine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002253337	Thyromax 50mcg -50TAB (ESB GROUP)	\N
1586df83-1cf1-4521-bac0-03e46ecc9881	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640144122768	Remotiv -30tab (LABATEC)	\N
cc685507-7b24-4631-a88c-b46f6dcc2b12	pethidine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118780	Petholan 100mg / 2ml / Masis	\N
5518d902-9f48-4ea0-ace1-c2b10bb80c44	meropenem	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065050361	Meropa 1000mg Vial - Hikma	\N
6eba5056-6095-4d82-9bc9-e82a2c9c2894	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8436571632463	BABE sunscreen super fluid Mineral -50ml	\N
bc88f310-ec4d-4cc1-a33c-ddecbe475c91	herbal for scar	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253810390623	MERO Scar 30g cream	\N
2a6e03a9-498b-4d0a-b996-c0f53f8e28f0	baby shampoo	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684225890633	thalia tiny toes baby shampoo - akten	\N
b4973bbc-ff5d-4221-9bb6-8184fdc4b606	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906012842770	VANT Baby diaper rash cream 50g	\N
ea94389f-567c-42d4-8bf2-abd61e951ba6	Lactulose	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8002660031754	Duphalac 667 g/l -abbot	\N
b3ee1f1d-beaf-4951-a7a0-24ff79d90045	RANOLAZIN	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002261417	Ranozin 500 mg -60 tab (farmak)	\N
28b7892b-d1f0-46e2-89db-b57bd872f8e0	dimenhydrinate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260164710021	Dimenhydrinate 50mg (iran)	\N
4670b224-10a8-44bb-ba90-0f5bcf41b41c	naphazoline+phenylephrine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032330994	NAPHCOZOLE 10ML EYE DROP (EPICO)	\N
191c065f-f5b3-4586-933a-1db9be5e2f6c	sodium bicarbonate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5000158071674	GAVISCON INFANTS 30 SACHETS	\N
31d71139-4cb3-43e6-91b1-617add4fdb7b	ETODOLAK	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680760091832	Etotac SR 600mg 10tab (pharmactive)	\N
d202d8f3-1780-4f11-a4cf-0dba7dcb03d1	fluconazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944728005693	FLUROM 5ML 0.3% EYE DROP (PURE PHARMA)	\N
479c9761-aa14-41fe-85c6-ed241afbc8db	dexamethasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032233813	dexatobrin 5ml eye drop (eipico)	\N
5ca7944a-642c-4f3e-8271-45d905717505	colchicine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8470006541302	colchicine seid 1 mg 40 tab (seidlab)barcelona	\N
f2444d75-ecdc-4a02-a474-e7ffc4a7f54d	vitamin A	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5023049407468	Vitamin A 1000iu 30cap (FRNA)	\N
561bac0f-4b4f-4772-bab0-50c092ab80dc	Amoxicillin+clavulanate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699525272904	Amoklavin 1.2g vial (deva)	\N
dfab5ef9-330f-4609-889a-d3c2f09f2709	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6923364600553	BABY LOVE  50ML MILK BOTTLE (CHINA)	\N
da15e64e-67a6-479d-b2b9-56600918a9aa	dexamethasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032353115	DEXATOBRIN EYE OINT 5G (EIPICO)	\N
3895f831-715b-45b0-a295-337ac9824194	torasemide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200707330164	TRAMED-S 10MG 30TAB (MEDICARE)	\N
d32edd70-896c-4521-9321-f9def758e3ad	torasemide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200707330157	TRAMED-S 5MG 30TAB (MEDICARE)	\N
b7e34f49-63c8-4c20-9f40-e1deaef55205	calcium&vitamin D	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253874472	osteokid 100ml syrup	\N
66b78720-4d63-4d22-a32f-4fdf8e1c4121	magnesium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4009932922837	MAGNESIUM DIRECT 20SACHETS (DOPPLE HERZ)	\N
f0254e9a-e8d7-4147-b84a-5ffe99be5281	Amoxicillin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121027	imicil weser 500mg vial (weser medic)	\N
4102ae9d-2e01-4435-9edf-7579e75b08d5	LABETALOL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121170	LABETALOL 100 5MG/ML 20ML 1 VIAL (EXIR)	\N
d7eb0b99-bcf6-4426-b711-c9c4bec4be83	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684225890626	thalia tiny toes baby lotion 200ml	\N
9c9fa7a7-6584-485d-b058-784f45aa5521	Folic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4022679126535	FOLIODINE 30TAB (SUNLIFE)	\N
34f36d0a-a522-418a-96d2-eef7e423ff9a	vitamine B12	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683400273162	FINES B12 60GUMMIES (FINE)	\N
bf12e2cf-3678-4fc9-a2a2-239b9be80420	calcium&vitamin D	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8470002013490	OSTEOHELP COMPLET ER 60CAP (MARNYS)	\N
37c0e3ea-6e39-4764-b5ff-9033230cdd21	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6007218003032	BENNETTS BABY MOISTURIZING CREM 500ML	\N
f1a86158-8123-4f0e-bd73-89a1b9897c6a	pantoprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699540047822	PULCET40MG 1 VIAL (NOBEL)	\N
a483d081-01bb-4054-a6b4-544f389535c1	paracetamol,pseudoephdrine,chlorpheniramine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221094503862	TRIPHED 120ML SYRUP (PHARONIA)	\N
474de33e-53ea-43cd-a060-59ab2f46d8f5	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8057639340009	DEVITAL 400IU 50ML (DEFO MED)	\N
dd5513d7-d4ee-4927-a580-c103d0165bc1	alprazolam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123188	XANISED 1MG 100TAB (SOBHAN DAROU)	\N
3f0f97fe-c2ae-4da7-92d0-d5a5cf564269	Menthol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684051918174	BARVAG SPRAY 30ML (BARFA)	\N
231eaa38-e544-4462-8ecb-89344c8ab00b	betamethasone.	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6223005181503	SUNNYMETHASONE AMP(SUNNY PHARMA)	\N
b7e24117-2dbb-4c89-b5fe-0539cea17ca6	sodium bicarbonate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543711580	BARUCOL 60SACHETS (BARFA PHARMA)	\N
ad5182cd-985c-4e4d-9da5-3540795b0b73	herbal for colic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5902205535712	NUTRACOLIC 30ML DROP (NUTRALIC )	\N
e3435a1e-05fd-4fa5-8efd-1d334fff830d	ramipril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5909990478217	tritace 2.5mg tablet (sanofi)	\N
8fe7442e-f262-4874-acce-219039b229db	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281007060578	INFALAC STAGE 3 1-3 YEARS	\N
654ee096-1eec-48d2-a5e4-62cce869dd87	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3701426801086	Vitalae Milk No 3	\N
9c74e4a1-6c26-4108-a756-30b4523ec186	Salbutamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100166	Ventolin Evohaler 100ug (gsk)	\N
2f2a90df-b0d6-40f4-b7fe-c7ba575f1ad2	Fenofibrate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251599004366	trigless 200mg capsule (joswe)	\N
1a693c01-575e-481d-9ea4-e2d9503f9bb5	betamethasone.	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101124	Betnosam oint 15g (Samaraa-Iraq)	\N
9f414d6f-eee8-4505-aa54-7319a9e8cc19	naloxone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	456	Naloxon 0.4mg amp (iran)	\N
1f598f28-a159-4290-abd9-916db3ecc5f2	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260227710012	JEY cream for hand&foot(iran)	\N
a26bfb5d-9ef5-41c1-8420-77c6fcf7cd22	Ticagrelor	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7321837523177	BRILINTA 90Mg film coated tablet (astrazeneca)	\N
07a1c042-1e3d-46d7-bf3f-a91b419276c5	combination	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055515901207	Logus Flor Sachet (logus Pharma)	\N
21bdd48d-ec66-4217-b317-eee79af3b652	Mometasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3400930186749	LacoNEX 50mg/dose spray (LaColina) france	\N
62b3aadb-f2b1-4c8b-a302-103b7784b034	Nitrofurantoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699578153410	FURANTIL 50mg 30capsules(bio active)*	\N
46cec754-f372-4882-9649-ee20cf2998df	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8427426056312	VITIS WHITENING 100ML (VITIS)	\N
b47a951f-f4ea-4fa9-8cc8-c36e2f5afd39	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482525208	NEW DERM HIGHLY PROTECTIVE SUNSCREEN oil free CREAM 50+50ML(neu derm)	\N
66462b85-7130-4030-8894-db3360f87af7	Candesartan+HCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251159023851	BLOPRESS 8 plus 28tab (apm jordan)	\N
54fa46ec-2094-46a3-a461-5928618a4ec9	Celecoxib	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8436043013226	Brexel 200mg 30cap (exeltis)	\N
0eafe188-6676-43d2-8cae-cd607942702f	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281007034296	EVOLAC STAGE 1 400G	\N
71a5a1e0-8928-4220-a7ea-fa5aa4e3b8a4	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8436571631572	BABE SUPER FLUID MATTIFYING SUNSCREEN 50SPF 50ML (BABE)	\N
89cac306-a676-480a-8d99-f06c454348ba	Rosuvastatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5298001810239	EKLIPO 20mg/10mg (Medicair)	\N
c45c2c40-e1b8-42f1-bb91-4ad3ba3f2a49	carboxy methyl cellilose	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118181	Ozempic 1mg Injection /Novo Nordisk	\N
71bd628e-ff7e-488f-b5ad-8a657572fdad	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118620	HAPPY VITAMIN LOLLY POP	\N
e0f115b7-8b20-4866-8108-eebac2eef2e7	ivabridin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699606776192	Brimadeks 200mg/2ml / Polifarma	\N
6ab855ce-7d2f-489d-a415-a5889a4f4438	Clotrimazol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4840456003240	Clotrimazol 500mg Supp - Pefarmaprim	\N
c829d16c-25fd-4388-850b-17fb348f80f7	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6945449339004	BOTTLE SHER 60ML (FISH)	\N
9e0ddd19-aa42-477f-9b7c-a7a5bfa6049f	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3254551020063	DOVELAC DOVEGER AR 400G MILK	\N
32ff6220-c5f0-47d4-a96e-3289e56ccf80	Celecoxib	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200707330539	Celecair 200mg Tab - Medicair	\N
720ccee6-3695-4c4b-ac06-e5077f326562	omega 3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684127689618	Cronmega 3 Gummy - Vegan	\N
f5f4d2cd-1274-46dd-a853-3a48d79fbdef	acetaminophine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8054956421930	Forkids Vitality Syrup - Valumed	\N
4e548c04-2558-4c86-9b88-942026573623	Meloxicam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906127145582	MELFORT B 3ML 6AMP (AENOVA)	\N
0d3d5783-a174-4f76-b7d1-0c4b76555df0	acetaminophine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251159060108	Edarbi 40mg Tab - Hikma	\N
45dc3f20-b713-4958-84b0-1b1031c4435b	herbal for scar	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251665000179	Procto Max cream (motakadema)	\N
5cdf858c-e91f-453b-b59e-36f4b07a8664	Gliclazide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699536030234	Efikas MR 60mg Tab - Sanovel	\N
3a120e1d-56f6-427e-8f2e-e8d874b6a7c5	Azithromycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123015	AZI-ONCE 250MG TAB - Jamjoom	\N
46d62f7b-8dbd-4b49-af86-a43a10cc5e07	Metformin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123336	Glucare 500mg - 50 TAB (JPI)	\N
eaba87ce-b0ba-4fbc-8fd9-b76ae9ba0cd3	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437015942360	MartiDerm eye correct	\N
4b720bdc-7795-4286-8e0e-56ef0493243b	zinc	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063980964	jink zinc sulfate 20mg 30tab (lincolin)	\N
eecde710-e738-4a75-ab1d-61aabaeb5de9	trifluoperazin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	110484	Fulazine 1mg 30tab (future)	\N
204cea6c-1438-496b-b49b-73b1a9113a05	DIPHENHYDRAMINE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	104229	As-Alermen 25mg tab (aswar alkhaleej)	\N
cc6f43d2-438c-4ea6-b3e3-ef8b85e4d8e8	Paracetamol + Ibuprofen +Caffiene	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6118000191032	Rhumix 10 sachets(GALENICA)	\N
a082c1db-6334-45f3-83de-2a953f4ec573	Valproic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120049	FUDEPAK 500MG 30 TAB (FUTURE)	\N
e0407c52-ee36-437e-8b7d-957852b2edbe	Atorvastatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200403002471	atorux 20mg 28 tab (medicare)	\N
52a1d763-a155-4d08-a837-f7be4803eb7b	Carbamazepine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5290931001312	Taver 200mg 50 tablets (MEDOCHEMIE)	\N
f8302530-f8c6-4360-9b44-89b22f0062a7	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	general	general pack TECHNO SET (iran)	\N
20bb0736-92ed-4a93-9a3e-b6fa22a0e227	HAIR PRODUCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482540157	NEU DERM NUTRISOL ARGAN HAIR MASK 150ML (NEU DERM)	\N
6e7e6039-7b3e-4eac-9fe0-0d8da9f395dd	ANTI MARK	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269770362	NEOTONE SERUM 30ML (ISISPHARMA)	\N
cbc3f97b-2e11-4ef7-bf9f-e8e4e94f1191	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6963922742028	VASELIN ROSY LIPS BALM THERAPY 25G(UNILEVER)	\N
09372309-3917-46e8-bba1-783deaf05956	Cefpodoxime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901175302215	AUROPODOX 200MG 10TAB (AUROBINDO)	\N
37b3a436-13c2-4879-9d74-f9a9ecf7849a	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5903240495511	neuro glow syrup 200ml (ethifarm)	\N
fcb6a84f-09d4-4e37-99d2-382bba43ef14	famotidine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100697100011	FAMOSAM 40MG 30TAB (SDI)	\N
541e3d60-0990-4092-acee-b78da4f667e5	mebeverine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437020074704	COLOWEST 30TAB (SUNWEST)	\N
6f9c584a-476c-4941-9f36-998a5062228e	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6007218000598	BENNETTS BABY BUM CREME 75 G	\N
e9b610be-9dca-4a9f-915a-7a7f3e3512e5	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820135585410	DICLOCAINE 2ML 10AMP (ZDOROVYE)	\N
133aa318-5d40-4e5a-b26b-186528575d86	Prednisolone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760245850903	prednaben 5mg 30tab (pharma development)	\N
efffcc50-e039-44e6-be36-8c68570bf870	Prednisolone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122675	REMIPRED 1% 5ML EYE DROP (REMINGTON)	\N
b07f7035-aac4-4f65-9095-9305c008c2f8	lidocaine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906176621068	NOVALIDO 5% 25G OINT(NOVATRA)	\N
dd35c016-9c7c-452b-aa66-c8b5da3dfedf	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3282779416139	AVENE CICALFATE HAND CREAM 100ML	\N
cc9c1b6b-61db-46cd-8365-c91c284e3012	Cyproheptadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8905013004491	CYPRODINE 100ML (LINCOLIN)	\N
2e18f5c7-60b5-408a-994e-63c03d762b65	methylergonovine maleate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123087	METHYLERGONOVINE 0.2MG/ML 5 AMP (PSYCHOTROPICS)	\N
6ee70718-c56b-4750-8829-4da8c050ffcd	betamethasone+salicylic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6223002146215	KERELLA LOTION 30ML (GNP)	\N
0b6b743d-d75f-4688-89c4-5d0bb46afc2f	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211335073056	ULTRAMOL 125MG 10SUPP(MEDICO)	\N
625a27ff-91da-4a5c-9463-e0cd6ecb1ed1	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211335063057	ULTRAMOL 250MG 10SUPP(MEDICO)	\N
c14182b9-c088-49a2-af9f-450ada7560fd	pregabalin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251106161278	ZEGA 75MG 14 CAP (PHARMA INTERNATIONAL)	\N
74ea6900-27ab-484c-b070-352817a53610	Nitrofurantoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699578703448	PIYELOSEPTYL 25MG/5ML ORAL SUSPENSION100ML (BIOFARMA)	\N
c1d509af-26b6-4140-9bcf-119ebe58c61b	chloramphenicol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906176621198	ChloraNova EYE drop 0.5%w/v (NOVATRA)	\N
138ba4c4-8372-41d8-afed-ae64f17d1471	cefotaxime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	ldp	cefotaxime 0.5g vial (LDP) spain	\N
08d507a4-7405-4dc2-9002-16e58d2faf85	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055748841677	quatrefol 40ug orosoluble tablet (italy)	\N
f5a63cb6-4812-4155-8c64-34ac3b105687	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640153080622	Olfen 100Mg Capsule (acino-switzerland)	\N
56f25119-7be7-443e-84cb-071a1ce5456a	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281007060738	INFALAC PRE STAGE 0-12 M	\N
0be9ea04-1807-4745-a4b3-e31881314fc0	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9647602329935229	ethyl alcohol 70%	\N
881a8192-3b18-481e-ae6f-57031e42e2b3	bisoprolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100270	concor cor 2.5mg film coated tablet(Merck Serono)	\N
b69fe683-30e9-4317-a54c-4f6ff1506b9c	Valsartan+Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251599001495	POTENZA 160/10 mg tablet (JOSWE)	\N
02f9afd9-36fd-4d20-a62c-c9161732f3c5	ENALAPRIL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211108020102	Enapril 10mg 20 Tablet (ASIA)	\N
3c2f8ec1-7f1b-4e19-989b-4c7deb7613c9	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	34	goshay daneshtn	\N
d3fa56d5-4fd1-404e-b2d5-56847411c15d	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101	infusion set.	\N
cd2c5b01-b3a0-4d03-8345-867cc9b62164	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100069	FERPLEX 40mg Oral Solution (Versalya)	\N
1b654204-091c-42e3-96cb-97a40e0202f3	levothyroxine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3705421020008	Euthyrox 50ug tablet (Merck serono)	\N
c43cbf4a-4704-428a-9ba4-6969b9a69b04	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4009932926149	Active Memory&Omega3 capsul (Doppel herz)	\N
4eb382fb-4e0c-4c5c-9e05-cf35d330b3ab	desloratadine/montelukast	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8697927091604	Aircomb tablet 5/10 mg (neutec)	\N
75a2c585-f170-4d1e-9a9f-4db9f560dca7	mupirocin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680760380011	Dextrocin 2% 15g	\N
fc6b77c3-7900-4179-981e-c4033407091d	Fenofibrate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6192019290269	antilip 200mg capsule (jordan)	\N
85a84e15-73bc-45b1-9ccb-9b541af9cb86	ursodeoxycholic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875002345	ursocholin 300mg tablet (pioneer)	\N
235f34a7-b543-4dd2-a9e1-4d52622be2ee	Erythromycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253344200375	spotex 30g gel (erythromycin 4%) (derma) jordan	\N
a75bbc95-b68d-4ef8-92ce-f06447bf939b	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	111	colar (PLASTIC)	\N
47588a55-ecd5-4a19-9099-40e611694b24	acetyl salcylic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	108985	ASPIRIN 100MG 20 TABLETS (BAYER)	\N
e1dd55f5-68f8-4276-bd49-9d4ce02aebc5	Dompridone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002233933	Domidon 10mg tablet (esb group)*	\N
222c848c-e408-47f6-8bce-3c94fa25b8a9	Spironolactone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823006408634	Spirtsa-Darnista tab 25mg (Darnitsa)	\N
a0121fc1-7603-47bb-85e2-a948c49be184	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9337213007092	Conceive +plus men 60caps (sasmar)	\N
fa4d1136-25fd-4bd7-9cdc-4bcd4c1379eb	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8003522375849	Triogastro 30cap (A.B.M)	\N
4469923f-0d3a-4e4d-879c-b43d4454f37f	vaginal antiseptic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8428749877400	Intimate Hygiene Deligyn gel 200ml (Cumlaude lab)	\N
a09879d9-c275-4f3e-91d4-ca8af56ff525	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8427426043008	VITIS Gingival Tooth Paste	\N
54b88a05-940d-4a61-a40a-f7db5da01303	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8430340060495	LACER JUNIOR 75ML TOTT PASTE (LACER)	\N
4521375d-6db0-4dd9-8d2f-d05c138f712e	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3504105039851	MUSTELA STELATOPIA+ 150ML CREM (MUSTELA)	\N
f169750d-4aa3-4c2c-9528-8ea29af255d7	ondansetron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3665051000019	ZOLINA 4MG 30TAB (LA COLINA)	\N
3d313372-5f10-40ba-a5c3-8077be6b21e0	lidocaine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904398601028	Lidomark 5% oint (Marksans Pharma Ltd)	\N
19308185-3089-441e-a9cd-e8110e6a0fb0	atropin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117614	Atropin Sulphate Osel 1mg/1ml (Osel)	\N
11d0648c-d6bb-43a9-abcc-09efb6f8c7a1	Amoxicillin+clavulanate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6921875050546	Amoxicillin & Clavulanic Acid 600mg (Avo Care)	\N
c8405739-00dc-4394-b37e-ee4c285b0fb5	chlorpheniramine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118556	Chlorapheniramine 10mg/1ml IM/IV(ALBORZ DAROU)	\N
12a17509-f457-4d56-a28e-065eb4c178d0	Aceclofenac Sodium + Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060642020083	Iopidine 5mg/ml / Novartis	\N
24eec558-2527-4cd2-a2fc-9b95d8b6b030	clomipramin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906014104968	SANCLOM 25MG-30TAB(SANJIVANI)	\N
fcf11bf5-1c98-481e-8f1f-982308c5d4d7	Folic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	680660803472	Quatrefoli Mars - Mars pharma	\N
a25d08a0-32c2-4113-8603-ecf60840d110	Olanzapine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9501100940803	OLANZ-5 28 TAB (ZYNOVA)	\N
108579bd-b90d-4363-972b-0a82281f71e9	bisoprolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683498330129	Biopral 5mg Tab - ADVANCE	\N
855088d1-a4dd-4dba-b3ae-85a1115fe0f4	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253872850	Mindset-30 TAB (BIOREEN)	\N
c304917b-6dae-4ff2-9336-41285d245d30	citric acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5903240495474	DELAPIS 30 EFFERVESCEBT TABS( ETHIFARM)	\N
dd3400c9-0ee1-4812-874b-3ec54d8598be	FEBUXOSTAT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003535605	ZURIG 40MG - 20TAB (GETZ PHARMA )	\N
627fd666-f663-4539-84da-bb2ba6c2d67f	fluocinolone+lidocaine+bismuth+mentholo	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253872904	Mindset Syrup -biofeen	\N
7f73e506-41c3-4673-b43f-56456dc83e6e	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	793573264893	leballa ultra plus pads	\N
e06b9772-a847-4373-b226-a656de861663	NEPAFENAC	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680199009620	APFECTO 0.1% 5ML EYE DROP (WORLD MEDICINE)	\N
117a9ae5-1de2-4bd1-bc0f-91ca7cf050ff	glucosamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121653	samerim syrup - iraqi	\N
274e30a8-f874-4ecb-9a56-a3f0d16245ac	prochlorperazine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699586750137	Largactil 25mg amp - Eczacibasi	\N
686c9d64-33fa-497b-814f-d4c2c941a74f	Methotrexate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122365	Methotrexate Tablet IP 2.5MG (STERIS)	\N
ac21c200-d899-4be5-be35-33ad5794721e	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8961100974092	TRI-XENGLU XR 12.5/2.5/1000(HILTON)	\N
c03e7fcf-b00e-4e16-935a-1ac7ae90b474	hyoscine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906044907706	Buscomark 10mg Tab - Marksans	\N
86a79c87-bf3d-4e53-9fde-612766605282	Tadalafil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8902297027055	Time plus 5mg -28tab (saga )	\N
eaac651e-0b6e-4fda-a5fd-9c2462470e0a	cranberry	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3800212716495	TOP CLEAR 30 SACHETS (VITAVIU)	\N
c27fe3a0-ac7a-4217-9604-cc590ebd3a4a	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	004	latex foly catheter all size	\N
e273eeff-852c-4437-8909-22e049b6f960	ketoconazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200707400072	BOTADERM 2% 120ML SHAMPOO (MEDICAIR)	\N
6467737c-8561-4bac-a9c8-7d77a1b9c59b	Amoxicillin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032310637	E-MOX 1g for iv or im (eipico)	\N
18ad9b63-d34b-44d6-be68-9c3542cfda44	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3254551026812	Dovelac follow up formula stage 2 (france)	\N
7b63c53f-02ad-418f-b87b-9091a4493a1b	esomeprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5000456060479	nexium 20mg tablet (aslly )	\N
03245079-cab8-4334-a788-b03bfbc90b4c	bisacodyl	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211361013057	Laxamid supp 5mg (Syria)	\N
bb6e00dd-fcec-4655-af14-67c8a5852605	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3254551026805	Dovelac infant formula stage 1(france)	\N
4835c50d-bfa2-4dd3-8eea-897bda8e96b1	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482540096	HONEY SHEA HAND CREAM 50ML (NEU DERM)	\N
5f9b5680-d667-4bc3-bfc2-8b0fbd09236c	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055510241964	RILASTIL AQUA INTENSE 72 H 40ML CREAM (RILASTIL)	\N
ef7f79e9-e4d8-413f-a841-7273d7756bd5	omeprazol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906103240324	OMEZIK 20MG 14 CAP (PHARMACHEM BIOTECH)	\N
46bc109e-8d31-41a5-9e2a-53f322f3f3a0	Melatonin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8013710509352	PRO MELATON BEST DROP 30ML (PRO-BIO)	\N
4427e2f0-c15a-402a-87de-f9774bbc76e5	Atorvastatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699578090463	CHOLVAST 40MG 30TAB (BIOFARMA)	\N
876da0a3-d31d-4d3c-aa00-a08ec45ef40d	aminophylline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906113372046	AMINOCEN 225 MG 30TAB (OCEAN)	\N
28026be9-c53d-49ee-9b6c-e1a4d76c0a74	Clotrimazol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906044908925	CLOTRIMARK 100MG 6 VAGAINAL TAB(MARKSANS)	\N
d09bcc87-2e61-4494-8e22-a58f3ef2f37f	bisacodyl	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6223005780843	RAZYDYL 5MG 100 TAB (ELRAZY PHARMA)	\N
8b0975a8-eb07-433b-a495-fc9b7b629f9e	paracetamol+nefopan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6295151969021	NEFOSUN 30TAB (BIOSUN)	\N
c3790dad-b78a-45b1-9aee-d5256581a1b4	Dompridone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906103241451	DOMPEX 10MG/10ML 100ML (PHARMACHEM)	\N
6ef394f2-8289-4a4c-846b-c7e01cd520d1	ofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875002222	PIOFLOX 0.3% 5ML EYE DROP(PIONEER)	\N
d811987e-34db-468f-ae50-ec208150e9ef	carbimazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065063125	Reagila 1.5 MG -28CAP (HIKMA)	\N
538abfad-8e80-4714-ac3d-4aa1c6cff4c7	Lisnopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111005781	LISNOP-20MG 28 TAB(AJANTA)	\N
1d7c2c5a-6c6d-4f08-b2f4-ee020441aad7	magnesium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875002741	MAGNESIUM SULPHATE 230% 20AMP (PIONEER)	\N
d6d672f7-a0c4-4e3f-b573-21f77d8e0688	naproxen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906113371803	FLEXPROX 20TAB (GAVIOTA)	\N
88d2e4fa-3194-4726-af9f-4acd116654d0	TOLPERISONER HCL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5901117765439	TOLPLEX 30TAB (VELORA)	\N
610ae7c7-039e-40be-b4e9-b3edc82f4cb6	loperamide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906176621099	LOPERAMIDE2MG NOVATRA 100TAB (NOVATRA)	\N
a43af3c6-2ebc-48d9-a039-c419a428c6d8	Cefdinir	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251107425386	AZORD 300MG 10CAP(DAR ALDAWA)	\N
d65a2b26-791b-4972-bea1-268180a7c4f7	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056977648617	VAGI-RESTORE 10SUPP (MEDICAL DEVICE)	\N
b57f67e8-bbe5-4af8-af61-3ecd7803d63d	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056977648600	M2-GYNOGUARD 10SUPP(MEDICAL DEVICE)	\N
0591f2c9-921f-4d91-870f-4a48dfad4aca	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	pppp	philadilphia colar.	\N
70b71f15-4638-425e-a551-341f43c72672	cetrimide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	celavex	celavex cream 0.5% (sdi samara)	\N
9d193815-8857-468c-ab06-bd32cb134ac1	plant extract	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4009932922950	THYMEPECT cough syrup (dopple herz) aktiv germany	\N
b8e2bd6b-713d-4d88-abae-6a8514b9d9a4	combination	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3594456400011	daflon 500mg tablet (france)	\N
1eabc0b2-bbe3-4b46-b6cf-b8de97b9d5e5	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3701426800379	Vitalae Milk PE	\N
5b405945-ff33-4df0-b97e-0975d64598f3	Prednisolone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032102416	EPICOPRED 5MG 10TAB (EIPICO)	\N
7d67be19-6c24-4744-abc0-79c6975087d5	metronidazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121489	METRONIDAZOL 250MG 100 TAB (ALBORZ DAROU)	\N
d1dec9ee-e87b-4943-9d78-a91ac89a8915	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260122412112	German Vitamin C 20effervescent tablet(T&D)	\N
d05d629f-7059-427e-aaaa-02671777e640	lisinopril+HCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5310090011721	Lisolek PLUS 10mg/12.5mg tablet (replek farm)	\N
05a3fe36-47a2-4fe9-ab10-438b0351dba7	levothyroxine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3705421040006	Euthyrox 100ug tablet (merck serono)	\N
5776f33c-b21c-4bbb-9115-b8a06f6aed2f	loperamide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5290931002739	Vacontil 2mg 10tab (medochemie)	\N
32a9e63a-2ddd-4307-8da0-0fcd00a28789	Sitagliptin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875001669	SITAVIA 50MG 28 TABLETS (PIONEER)	\N
bf985505-7b0e-4662-94e3-7a9a99636926	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100100	plaster 10cm	\N
810fd4a3-de40-4627-b2ed-fa4ed8bc1b7d	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	109946	Picoprep 2 sachet orange (Ferring)	\N
a485d4af-d7d1-433c-a454-a6b7acadd608	Citicoline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8005911158798	Memoria 150ml syrup (advanced biomedical)	\N
b8b8c561-ddf0-4d52-a75a-d23408a5438a	fluconazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5065013748238	PROFLUC 150MG 1TAB (PRONEX)	\N
4efa99ea-f119-4df8-a1bb-8a0f027e08a6	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482523693	SCHON HERBAL ORIGIN ALMOND OIL150ML  (SCHON)	\N
b481f4cc-836a-49a8-b5dd-13bab51b9f38	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944736023832	PARACETAMOL ATB 250MG 6 SUPP (ANTIBIOTIC)	\N
53197f9e-3817-43b0-9a01-2eb14cd3c963	Salbutamol+Bromhexin+Guaifenesin+Menthol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5310090013107	BROVOLEK 100ML SYRUP (REPLEK FARM)	\N
4449891d-caaa-4090-8ab9-2b1229e3cb0a	Cefdinir	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253336800095	Iconir 125mg/5ml syrup (Retaj)	\N
ae3b3243-057c-4275-b938-799d64e00803	Escitalopram	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251870043107	EXOPEX 10MG 30TAB (TQ)	\N
eee74f60-4952-41a2-8ebc-bbcfa1032cb7	Melatonin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906003631963	EASE SLEEP 40 Tab	\N
763ebd29-a632-48ff-9efc-aece6012fbc7	FEBUXOSTAT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003193119	GOURIC 80MG 30TAB (PHARM EVO)	\N
7d354568-dc22-4ede-8654-ec5cbac38c02	NEFOPAM	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906014105040	Nefosan 20mg/2ml / Sanjivani	\N
392909d6-d959-4cd3-85c3-7fc844d0c982	Ciprofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8908022379031	CIPRODAZ 500MG/500MG 10TAB (RAJSON)	\N
08230070-e6a3-41be-81b6-d3026e26ee37	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5023049408144	Fertilhelp For men - 60 cap (ultra)	\N
7f73caf8-1d26-4fa2-813d-6ef4fd14ebf9	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944708137543	Biominerals HAIR&NAILS Pantokera - 60tab(BIOSUNLINE)	\N
9b44a8b7-0c45-44a5-b05c-a14bb3b6d427	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543711849	vitamin d3 1000iu-60gummies(kids)	\N
a0f67b22-c830-4ff7-8588-f3ef510fbae0	Amoxicillin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5096091330374	ACIAMOX-INJ 500MG VIAL - LONDON MEDICAL	\N
59cecad2-4d55-48d5-801d-fdfc55bd1a96	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260756570165	MAMA AURA Baby Moisturizing Cream -(MAMA AURA)	\N
d561e5a4-e5e8-4894-a8da-7b68c70ee626	Meloxicam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6295151969007	Melosun Amp - Biosun	\N
8445f934-18e3-4d58-82d8-dcc5f869b838	cefepime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4860001793495	PRIMACEF 1G 1 VIAL (AVERSI-RATIONAL)	\N
0d14300d-2a6b-4e7d-8e32-c0759f384604	vitamin B6	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5903794148628	vitamin B6-50MG-30TAB (PHARMACY)	\N
ca5c1a03-5073-4fa9-a7a1-503561cee5e1	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	103501	Fiber glass 5	\N
82476c23-4e1b-4efd-8e2f-8ece0ec42323	herbs for constipation	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906003630706	EASE CONSTIP 10 SACHET (SURYA HERBAL)	\N
4b8a2fc1-43e0-489a-9c71-32698c9f7cd6	Drospirenone+Ethinylestradiol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060098730284	KATYA 30/75  3*21 TAB (STRAGEN)	\N
c7d0597e-b249-48a5-b20d-583ca2b6e78a	Flupentixol+Melitracen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8902297028007	AnxiStop 10mg (SAGA LIFESCIENCES)	\N
4da50a56-de2e-43eb-9361-101a94cdd865	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437014389814	babe lip repairing cream	\N
4996e935-84af-42a6-aeef-910777794c6f	tacrolimus	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111963128	talimus 0.1% 10g ointment (ajanta)	\N
f3acd62d-20fd-4d18-b142-25864b03b6a1	Cyproheptadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063981282	cyprodine 4mg 20tab (lincolin)	\N
94d4460d-8f7c-4f30-bf14-1b9fb47dcb24	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5065014101773	EVENING PRIMROSE 1000MG SOFT GEL (BRISTOL HEALTH)	\N
07a6fec8-d8a4-49b7-82a1-6cdc7739b1f9	meropenem	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8720053240223	Merovan 1gm vial / Van pharma	\N
0e1deb09-09f2-4c33-9198-cc9175dc9bed	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	V14UTN	ERGON 10vial (biotrading)	\N
a9c337b9-8c79-4f5b-80ab-77241f7caf6c	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680131750429	eurofar 150ml syrup (vefa)	\N
795f4f9f-2bff-4cad-8957-c9a30ddd54b0	Rosuvastatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5298001810246	EKLIPO 40MG/10MG 30TAB (MEDICARE)	\N
59d4220e-26d7-4303-be31-716587c54fce	Rosuvastatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5298001810222	EKLIPO 10MG/10MG 30TAB (MEDICARE)	\N
183a2f3d-c265-4a8b-b453-bf920663dbdb	Montelukast	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6295151969014	MONTILASUN 30TAB (BIOSUN)	\N
0ae8c87e-c53e-4864-b44c-4ee1b7691064	Folic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8698751003399	osi folic 30tab (osi pharma)	\N
6a69e922-ce7d-4382-925a-58084afd3746	herbal for urinary system	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906109639993	lithomax syrup	\N
f75ef6df-f9fa-45d2-bda4-bc9d66fea25e	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8606020484985	PRO NERV FORTE 30CAP (MAX MEDICA)	\N
19ebfb0c-5b79-465f-b9df-0d52fd03cb6e	Valsartan+Amlodipine+HCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823006404636	TIARA TRIO 5/12.5/160MG 28 TAB (DARNISTA)	\N
b4d4f69e-cc67-4a47-baef-fed28c791c24	vancomycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4860001794584	VANCOR 1G 1 VIAL (AVERSI)	\N
38dde89b-6ca7-4c57-acad-3a8ff200edca	Cyproheptadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906003630690	BON-APPETI-UP 200ML (SURYA HERBAL)	\N
fb9a70c2-544a-4b67-b00e-fb194b3401df	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900168199491	SPERAPLAN 60CAP (PLANTE PHARMA)	\N
083ca19a-afd9-47a3-9c19-d3069d64f1e4	iodine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680525625036	alle batiqonix povidon spray 10% (turkey)	\N
2817010b-93e1-4358-8736-1a482c209bf9	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281007060561	INFALAC  STAGE 2 6-12 M	\N
da5ff9e1-ee41-44eb-add2-42d2d2b8b9b7	Dextrose sodium chloride 500ml (markasans)	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260156850339	dextrose hypertonic 50% infusion 50ml (iran)	\N
4f4f9828-7f85-472b-8358-012446e43c84	Metformin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3596540040158	Glucophage 500mg tab (Merck)	\N
b18b4402-d9af-4d6b-bb4a-6d1aa5997cbe	Ketotifen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9504000087111	KotifenAWA syrup (awamedica)	\N
5705e3bd-baae-4a8b-b5fc-555029042a4b	ofloxacin + prednisolone +tetrahydrozoline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281269055084	Loxtra eye drop 5ml (jamjoom pharma)	\N
b1586939-d8d2-4f10-99c7-2f174f5f04a9	Dexpanthenol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002233940	Viziloton eye drop 10ml (farmak)	\N
275cd8cd-0349-4134-9933-4e9baec817f7	sodium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	01	Sodium Chloride N/S 500CC 0.9% (marksans)	\N
a48abff7-500d-45cf-a833-e2911c1e4951	combination	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055515902105	cistidep 16 bustine (erbozeta)	\N
55b741ef-dbf2-44f4-9df7-f746a5d2c995	Amoxicillin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232335217	Amoxicillin Normon 250mg/5ml suspension	\N
e8e1fa56-5cef-4369-bd28-6139eb596aa2	hydroxyde de potassium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760095253299	molutrex 10ml solution (acm)	\N
080e2712-dd72-4672-b9be-3a9272c6e5a1	amiodarone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875002642	AMIOCORD 150mg/3ml 5amp (pioneer)	\N
e379598e-6dfa-4c2c-9e5d-4094f1bf89d4	rifampicin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944736011952	sinerdol 300mg capsules (romania)	\N
25619ace-65e4-4b22-b1cd-6b7398d3cf8e	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105072	eye set	\N
bb6b4e6f-4adb-4581-9cc1-9adc5a7be2c3	Cefuroxime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6285147005864	ZINOXIMOR 500MG TABLET (TABUK)	\N
6b9c5360-f22e-4fdc-9cae-d18c1c0900e7	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3700281702583	TOPICREM DA(EMOLLIENT)BALM 200ML	\N
c2030959-e2c3-4b52-97b9-9960c8011adc	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900168352209	bioginko plus 30tablet (bioactive t)	\N
7534f234-cf37-47a8-9e6d-d03613177e4b	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8436571632272	BABE STOP AKN purifying cleansing gel 200ml	\N
1c71007a-3919-419e-96f8-68688afedb6d	Imipramine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699708121517	Tofranil tab 25mg turkey (ASSOS)	\N
211cf522-6a60-4d94-9ef1-a74ec4d00e3e	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107729	blanket	\N
2f9273ab-5ec1-4d23-9f06-ee1471cb6588	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107730	jly 5 parcha	\N
2309230e-d397-4381-9dc0-23b06b4c70bf	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107778	Tube for chloral hydrate	\N
6bbb5665-296f-443b-9daa-2c47a56353c2	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269771338	isispharma TEEN DERM HYDRA CREM 40ML	\N
3b37d1e2-4c8f-487d-961f-2d0ce2557fe2	Valsartan+Amlodipine+HCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251107425065	angiosar-plus 160/5/25mg (Darl dawa)	\N
df83a0e8-0f76-4758-a5aa-6cef13b7ab47	Medroxyprogestrone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6629384637158	avent milk suction bottle	\N
42975b18-99ea-41b2-aac6-7d89d1e0d121	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6971233888014	ROSE MILK BOTTLE 60ML	\N
0ee515d0-fc2b-414e-91d3-0b61bcf66406	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8436571631268	BABE ROLL-ON DEODORANT 50ML (BABE)	\N
60182c2d-c28f-4ee9-ae50-b5df682c054a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260028032047	NAVID ORTHO VARICOSE STOCKING (NAVID)	\N
6bc5d506-db57-46c7-9e9e-eab43a25cd08	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7317400000817	TEPE SELECT SOFT TOOTH BRUSH (TEPE)	\N
36d05f7b-c52f-4c9b-b8ba-9d8ec2ce8dc5	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8430340056689	LACER BLANC 75ML TOOTH PASTE (LACER)	\N
a361dc1f-20dd-499a-8343-90aa80617c05	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	111524	BREAST PADS 60PCS	\N
73608986-0501-4f26-bd59-15e4afb5bc3b	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8691506756014	SUPER DUPER KIDS VITAMINS AND MINERAL LOLLIPOPS	\N
b0b9bb3a-fad6-4209-a282-28284a60f627	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	111555	on call strips	\N
f24d9320-92d6-4ffc-9fa0-44a934b215e9	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	114156	Anti snoring device (Bpa free) qalb lut	\N
132e7da8-b3fe-490e-bd53-e08d0629fb9e	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8682276650008	Spirit ethanol 70% 250ml (Dermosept)	\N
261bbea6-7c89-4265-b9bf-ab2fe84341df	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	114985	arm sling navid zard	\N
701098c5-5868-44e8-a788-a8653edcc698	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	115034	UNDER PAD	\N
9c6e0b9d-cee2-493c-b33f-370413a06db5	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	115181	BANDAGE 7.5CM	\N
681b4d91-3a51-44f8-a73b-b2fb1bd61bd1	hyaluronic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8053259620941	FEMINA 10VAGAINAL SUPP (A.B.M)	\N
50a6d872-b503-44ca-b5ed-be08e8bd671b	BECLOMETASONE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251159062041	Dexilant 60mg Tab (Hikma)	\N
bc014924-00b0-4e2c-8fda-d5848920f47b	lubricant	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8428749535805	Mucus gel 30ml (Cumlaude lab)	\N
fba80213-ee82-4937-9dfd-711ac9391988	Clopidogrel	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200403003256	CLOPAIR 75MG 28 TAB (MEDICARE)	\N
3921e43d-ac3c-408e-8161-443040b368c1	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6972857290603	FINE-JECT PEN NEEDLES 6MM 100 NEEDLS	\N
383fda37-3a34-4099-9182-9b9cc66c7ef6	betamethasone.	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	116893	BETAMETHASONE LA 3MG/ML 10AMP (ALBORZ DAROU)	\N
c5caed4f-d36b-4e17-841e-2cc5e09e59d1	mometasone+salsalic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117443	WHI-FELZ OINT 25MG (SAMARA)	\N
8d9c4de5-aff7-4d83-8543-daaf4d3b552d	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117552	T.U.R DRAPE SET	\N
373519a3-9a15-4801-a523-8faccb980b21	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4015672112247	OMRON AUTOMATIC UPPER ARM BLOOD PRESSURE MONITURE	\N
28f7220a-e669-4c9a-80c2-e8bfcd88d5ef	etoricoxib	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4262360150153	Alfaxib 90MG-14TAB (ALFA pharma)	\N
f0aa874d-8955-4e0b-b39e-e8e92e12dc2b	Melatonin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8682076393105	Melatonin 5mg-30tab(PHP)	\N
0fa1fee8-d329-445d-9190-5cd972451eb8	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118477	ORYL910 SUTURE 2-0 (ORION SUTURE)	\N
dc1bb743-67d7-4c81-9fe8-03d5da2952e7	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118917	SYNTHALIN 30*30 CM	\N
6afff62b-c3ee-4800-bf91-f074cc764af5	ALFACALCIDOL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6291103842190	BIOALFA 0.25MCG 30TAB (NABIQASIM PHARMA)	\N
21df9a22-8182-4a54-b590-27a0d17bbbb0	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5076817393487	Children toothpaste (UOUOSO)	\N
53e64fb1-af1f-48e9-9e23-af9c45e49e73	REGONAT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904037415771	REGORAFENIB 40MG 28 TAB (NATCO)	\N
bd72981f-9b53-4011-bf84-219497ed294c	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6937266901021	BABY BOADA 60ML GLASS	\N
497ee3d3-87b2-40d8-9b17-6c8f10c5a646	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	119329	baby arm sling (navid )	\N
4507cb95-fb9d-4598-8f91-92b2de8379da	hyoscine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	119550	HYOSCINE-N-BUTYLBROMIDE 20MG/ML 10AMP (ALBORZ)	\N
a589d718-d04a-432c-af6f-8a4eb43c72d2	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	119971	JLY MNDAL	\N
3f70f955-28e2-421a-aa07-2af24fe4d5e9	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200707330249	CONTRESOL-3 AMP (MEDICARE)	\N
066b34f5-1b89-4239-8e75-536c1ab2bf26	rabeprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055748842599	3-OFF GASTRO-20 ORAL GEL (LYLA MEDICAL )	\N
a62cbbab-1c02-432d-ba44-716d871d7a2e	boric acid +terpinen + aloevera	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8007641443281	procto all cream (A.B.M)	\N
70857e66-4381-42db-8e47-79baaaf7c583	Letrozole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964001726937	LETSBE 2.5MG 10TAB (DAVIS)	\N
b6760b67-b29c-40c1-816a-9a6e6921c69f	GINKGO BILOBA	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8681990380451	neuro health 30sachets(nutri-health)	\N
d926509a-0e34-44f5-b228-f3f8e79df479	FINERENONE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213091051873	KERNI 10MG 30TAB (ULTRA MEDICA)	\N
bdabb456-632b-441b-9c1b-b7d7138ef6aa	FINERENONE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213091061872	KERNI 20 MG 30TAB (ULTRA MEDICA)	\N
e59d2a48-5f35-4314-86e0-b06a7c2b8d55	Cefpodoxime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9501100942968	Cefpo-200mg Tab - Zynova	\N
a6511855-f5b0-4322-82bc-164fbaa74e7b	Citalopram	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964001726784	Davipram 20mg Tab -Davis	\N
47b2a1f0-239e-41b9-a304-155eca037fb4	DULOXETINE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964001726920	Dexetine 30mg Tab - Davis	\N
a720e394-466c-401b-a839-d10734521f6c	Amitriptyline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964001726999	Entrip 25mg Tab - Davis	\N
8b95b0cd-4cae-41b6-a8b1-be5f480a7878	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120836	MQAST	\N
35382117-cbf8-4269-ac44-18cd871501d2	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8436571632289	BABE stopakn Mattifying Fluid-50ml	\N
b69c85a5-131b-4a1e-b742-3bad5cb5e05f	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8470001894731	LACER NATUR 100ML TOOTH PASTE	\N
85eee4e3-b8b2-483f-98d0-9271cbf562c0	Fluoxetine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964001727019	DAVIXETIN 20MG 30TAB (DAVIS)	\N
9b79449d-cb39-4dc4-ab54-793877c877d9	lisinopril+HCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5056227207635	ZESTRIL 10MG 28 TAB (ATNAHS)	\N
3003dff3-38cd-40d3-b352-5f9388c1d2c4	ferrosalfate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6930186215360	ferrous sulphatte -30tab (alido pharma)	\N
80404d8f-8909-44a7-b20d-9f1c7a15010b	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906109640005	fopt syrup	\N
999efe69-3248-48ec-b5cb-46345251b5e0	Cough	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121102	CoughAway syrup oral syrup 100ml(almansour)	\N
03eec5e5-ddd8-46fa-b1f4-2d054b855ecd	Lisnopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5056227207659	zestril 5mg -28tab (astraZenica)	\N
4a4f813f-a686-4973-8d6f-05df7c60596b	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8681990380727	ovapure for women 30sachets (nutri-health)	\N
5d9dc88e-5a36-4d6a-ac4e-639bbd02fb2f	LULICONAZOL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906159955685	LULIZOLE 1% CREAM 20GM (LABORATE)	\N
1434eecc-9fc5-4bee-ab3a-3f20e93ab769	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699591576326	CUCA 20% Syrup - BERKO	\N
0440a941-b711-4e59-8231-8f3046c8505f	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121396	ANKLE BRACE NAVID	\N
af4c338c-54dd-4dbc-961d-250d29aacc20	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121397	NAVID ANKLE SUPPORT 114	\N
771cfb5f-6805-48d6-92e0-675d4cea290e	etoricoxib	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4680136229955	VYLOXIA 90MG 14 TAB (VEL PHARM)	\N
76545dee-abbe-4066-b255-be7754edb521	herbal for cough	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906109640012	DIBREATH COUGH 100ML SYRUP (SHREE BAIDYANATH)	\N
cfe2c693-18d8-446a-a17a-c0313d35fd84	carbimazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964001726777	DAVIMERCAZOL 5MG TAB (DAVIS)	\N
3b4a2a1d-6757-4216-a752-95ff9a512a65	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906003631994	LIBISPARK 30CAP (HERB ROOT)	\N
8b02fcca-0a85-44ea-ae27-b925903fbb70	hydrocortisone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5903137540133	HYDROCORTISONE VILA 100MG(VITAROL)	\N
8db98f85-3261-4783-84fe-e2b2b483d714	clomifene citrate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964001726852	CLOMAIN 50MG 10 TAB (DAVIS)	\N
842f954e-02e7-437e-b21d-c89299a82d92	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8924001866255	KOUMD EARPLUGS 2PAIR	\N
cad88c8b-7012-4d84-a53c-d5ace3fec438	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6269214300403	TESKANO PINK SENT	\N
4815b72b-f920-480e-962a-7ddb0bcc4363	fexofenadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904187831964	RHINOFIX 120 MG 10TAB(INDIA)	\N
cb86d1e2-17a4-48c8-a4e7-34dbb91a5caa	solifenacin succinate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122325	DEVESOL 10MG 30TAB (DAVIS)	\N
698c4119-13c7-4655-ac53-eae22e90602a	Other	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122373	PURGOTEC-A -6 supp (PHARMA BIOMATEK)	\N
b2418be5-7da1-4846-a62a-dad907c45a47	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8057592479730	D-FAST 800IU 20ML SPRAY(S.I.I.T)	\N
ad544095-fcee-4ccb-9c0b-92899d67c294	Paracetamol + Ibuprofen +Caffiene	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122483	ALGESIC TAB (SDI)	\N
4d8fa14d-7eb8-4c1f-8bf5-c48643625dd2	sodium hyaluronate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260607560291	Occu Shield EYE Drop -10ml	\N
cc935088-49cd-4973-9062-f2d773b70250	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6932503562751	HEMATO CLIP -MICRO-TECH	\N
b60b6a29-1c2c-48e4-a43a-238d8a6e89d8	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122577	MERCURIAL SPHYGMO MANOMETER	\N
efc8609e-2de9-4db1-a159-64921981da8a	Venlafaskin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122658	fufexor xr 150mg  tab (future)	\N
c68ff55f-bc26-4337-95fc-c4a9e2cfc89c	Olanzapine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5310090013695	REPRANAZ 2.5MG 30TAB (REPLEK)	\N
ace9d9de-c391-437f-827e-5e2698c51144	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122785	CORN REMOVAL PLASTER 6 PCS	\N
0d1a6688-3594-409c-8407-e1fa0bd27d74	plaster	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5707283990107	NEON WATER PROOF PLASTERS	\N
e1dcc980-03c0-4967-87b2-fb217ca504f0	LACOSAMIDE	13.00	4	2026-11-04 13:52:55.322142+03	2026-11-07 08:30:46.888+03	\N	121765	LAXIMIDE 100MG 28 TAB (DAVIS)	\N
b0b271a7-8fdb-42a5-8af4-f86b3fbbae3e	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5903240495573	SUPRA APPETITE KIDS 150ML SYRUP(ETHIFARM)	\N
b6727f32-dba8-4741-b422-18b6d1731013	adapalene	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906159955722	ADAPALIN 0.1% 30G GEL (LABORATE)	\N
2f2717d4-b853-4335-a80b-05448c9c3096	tamsulosin+dtasterid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4262360150108	TAM-D 0.4MG+0.5MG 30CAP (POM )	\N
c51150fb-6496-4e80-93de-54f46421fb7a	Clopidogrel	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964001726975	CLODOGRIL 75MG 30TAB (DAVIS)	\N
b9ac78c5-68d2-4f80-8a2e-914646956609	nebivolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123100	DEVELOL 5MG 30TAB (DAVIS)	\N
d7a4cc42-8f22-4ff3-8ae3-216835955852	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123223	POLYPROPYLENE 3/0 SUTURE	\N
16c09ab0-af2f-4004-a718-3836af745935	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123220	POLYPROPYLENE 2/0 SUTURE	\N
bde4a5d6-156d-4b8d-bdd2-8d730c3b95a7	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123224	POLYPROPYLENE 5/0 SUTURE	\N
e0a51feb-1d5b-4359-a7f6-20335c88460f	lansoprazol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964001725824	ZOLARD 30MG 28 TAB (ZOLARD)	\N
cdf38c87-4f5e-4381-b7d6-19b78e222660	Simeticone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7791010202043	TRICONIZ 20 TAB (RAVO)	\N
d8964ff4-d289-4108-8596-de1bec468682	Moxifloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906159952660	MOXI-D 10ML EYE DROP (LABORATE)	\N
6159767d-eff0-4539-9bbe-17734bd68fdd	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6971764950860	KALIYA BEAUTY LIP BALM	\N
b4f9497d-23f3-4cca-8577-3eccaf4397dd	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482520159	SCHON HERBAL ORIGIN AVOCADO OIL HAND AND FACE CREAM	\N
f39b5438-3e30-45ec-8919-7f28fd4df216	Triamcinolone+Neomycin+Nystatina	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213072083169	TRIALOG DENTAL PASTE	\N
32bc0a8c-45a6-4737-8abe-1d7e31c99c51	aripeprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6291103841674	ARIZONE 15MG 30TAB (NABI QASM)	\N
06061ee0-6e19-44da-b791-82f495c4cadb	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6805699956058	SENSODYNE RAPID ACTION TOOTH BRUSH	\N
475194b7-3a1d-4619-84cf-26641a98a5a2	montelukast+levocetrizin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906161742402	MEDKAST-LC 30TAB (MEDCELL)	\N
b0ca66f4-5c18-4ecb-ac83-da47e46fce5f	AMBROXOL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232341645	MUCIBRON 3MG/ML 200ML SYRUP(NORMON)	\N
3def9bc6-474e-4cf6-b9f4-85a23710fb39	sodium hyaluronate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875004233	pio fresh 0.2% 10ml (pioneer)	\N
c2f8d5b7-81c3-4a1d-a5ea-ad886b7e8c41	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4004675112033	schneider qallam magic	\N
5ec39a15-8144-48a5-8072-6962b3858757	alfuzosin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3582910009313	Xatral SR5mg 56tab (sanofi aventis)	\N
c1a7b6cb-052f-4b89-8134-056e2cb39281	magnesium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055748842926	LIPO12 60TAB (LYLA)	\N
5e6a5e42-348a-47e9-beb4-5505a48f61af	isoconazole+diflucortolone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251161010276	VOCORT 150G CREAM (PHILADELPHIA)	\N
61ad862a-cbeb-49bf-ac3f-7cabf3235f9e	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121129	STELLA FACE WASH FOR OILY SKIN 150ML	\N
7b0ac128-c09b-4f12-bc3f-beebc9c3eceb	Aciclovir	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5012617004277	ACICLOVIR 800MG TABLET (ACCORD)	\N
e9738b34-df59-4dac-b16e-45250b136cf0	Dextrose sodium chloride 500ml (markasans)	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	044	Medisol Eurocap G/W 5% infusion	\N
3a331d1f-7a85-4f5f-a81d-884577cfd7f7	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201379657	STELLA SUNSCREEN SPF 50+ FOR DRY SKIN 50ML	\N
2134af75-be74-4a99-8098-64a080b5a213	Nystatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101709	nystacort cream ( samara)	\N
c0815e81-9acc-4485-9cbe-286ef47d1907	tartrate de brimonidine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281280055087	BRimo 5ml eye solution (jamjoom pharma)	\N
1c8f658e-68e9-43f0-b32a-2e081bea9fd8	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	777	CANULA YELLOW	\N
4650b4f6-2123-4027-81f3-92a862113fdd	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	1060	blue gloves	\N
b2a22c7a-8db4-4f19-b528-f839d6b0545a	vitamine B12	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232338140	OPTOVITE B12 AMPULE NORMON	\N
f024a92d-bc9e-4617-b276-b7b50068d554	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	102262	SDF LOOLAB	\N
566369df-d0a1-4daf-bf94-7d16300c9ed6	alendronate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251599000115	ALENDO MAX 70mg caplet 4 (joswe)*	\N
8489ce67-fe18-44b4-8372-30a24995dc2b	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5011025014373	Sudocrem 125g (Ireland)	\N
9bedb426-7a61-4596-a7b3-1084147b6937	indapamide + perindopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5391189240413	coveram 10mg/5mg tablet (servier)	\N
3e27f3e3-f86a-438f-bab8-7e25be9ef531	combination	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5012748111011	Movicol 13.8g Sachet (NORGINE)	\N
e8af14e0-404f-4f1e-a9c9-ad64d9554017	esomeprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5000456060448	nexium 40mg tablet (aslly)	\N
fc0ff31e-29e9-474c-9432-5eff56c87095	combination	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	VZGYD1	FBM vagainal ovules 10 ovules(biotrading)	\N
3f3a7fec-ae7b-40cc-9584-d58fd834c727	Amoxicillin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111214121	apmox-250mg capsule (ajanta)	\N
a78ba390-f914-4e13-aea3-dbc5c1ee61e9	Desloratadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002239959	Edem 5mg 10tablet (farmak)	\N
54ad5351-8ce6-4f5e-ad0d-13cf28cff61b	ketoprofen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	14XVCB	solket 80mg (30sachet)italy	\N
2a5c2dc2-d83d-4af3-a43c-daffd5c0c08e	cetrizine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063981091	Satrin 5mg/5ml 60ml syrup(lincolin)	\N
7410c2c3-aef5-4c7c-aa9a-a1bd2e7848de	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482540027	GENTLE PURIFIER face wash gel FOR DRY SKIN 200ml (neu derm)	\N
5ca9badf-c134-409b-9a1c-65834bd4c0af	heparin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820147512183	Heparex vial 25000iu/5ml  (Pharmex)	\N
9d37b5da-9b13-4b8d-9e0c-f68fc03d0bce	herbal for scar	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906003631093	PILESCURE CREAM 30G (SURYA HERBAL LIMITED)	\N
9ccd5647-414d-4fdd-862c-d23323d57108	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3337875543248	Vichy Mineral 89% 50ml (Vichy)	\N
5214820a-8ac4-4b52-810f-e0c344325f21	Cefixime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5994707755149	UREEM 400MG 6CAP (REX PHARMA)	\N
8f757ce9-43bf-4afe-b437-7e57586bb972	acetylcysteine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699570750020	Asist 300mg/3ml amp (BILIM)	\N
7a97b60a-54e1-41f6-9649-499e4c54bebd	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8016887000226	Otosan Fortuss Syrup - Otosan	\N
ba87269f-3e2f-48e1-bb96-4a1cbaa8f059	herbal for scar	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5904870471241	BELLA pro emulsion 150ml	\N
6e2b7a22-7ba6-4a3c-9a71-5c1346cf5e92	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944708137338	Chitolax -30tab (BIOSUNLINE)	\N
7a26acee-a564-42e2-a8c0-3e1a56491623	Folic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8388780162890	PREGNA SITOL TAB -45TAB	\N
f4ee27f3-5bdc-4142-884f-cb54bda3ecc5	Folic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8388780162883	PREGNA 2 DUE -60TAB	\N
f045af7e-ba55-4556-802f-7e05bf3fdb8b	Cough	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906109640036	BREATH COUGH SYRUP (RMAX)	\N
60d21cd0-b49c-44e0-93a2-a17646a6cc91	herbal for colic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	V04HVV	LAXODEP CAPSULE(ERBOZETA)	\N
d736583a-4fb6-4205-bee3-65f51e591150	Probiotic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8388780162906	Probio Plus 10 Sachets - ITALY	\N
4a0d8b77-ac50-481a-b427-4de9ae9860c5	hydrocortisone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122727	HYDROCORTISONE 100MG 5ML 1 VIAL (VITAPOL)	\N
05aa0fbb-d77f-4027-8c7d-38bd3778d632	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8059796190138	Microlano 30 tab (italy)	\N
4bba1e08-9060-486b-a99e-f28c8ba9f7e4	dimetindene	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	400841290040	FENISTIL KIDS DROP (SDI)	\N
ae535814-d2a2-404a-9db9-5d0bb8f387ae	tetracaine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904187898424	TERACAINE 0.5% W/V 10ML	\N
0c138ae2-d866-44af-bf5a-ce7457eb8406	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8470001848345	LACER MUCOREPAIR 30ML TOOTH PASTE	\N
5d12ec51-7638-48d9-8920-d48a1128f790	Clindamycin Phasphate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251060000699	CLINDACID-T GEL 30G GEL(G PHARMA)	\N
e3e1fcb9-db8d-497a-b02a-8745a323df78	paroxetin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122070	furoxe 20mg 30tab (future)	\N
cb1fd5de-b5cd-4b57-ba84-b02ee9300571	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543712372	VITA D3 400 IU 30ML DROP (TURKEY)	\N
e938f94f-b681-4960-90c9-5cd20f689878	Valsatan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8719244901296	EXART 160MG 30TAB (MADDOX)	\N
aa04d7af-1650-485f-a43d-b1c323d70278	triamcinolone+neomycin+nystatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6210872077206	DENTI-CORT 10G PASTE (DOMINA)	\N
1740b574-0c75-4b90-9d3b-0e6abf53f2f0	TAMSULOSIN+SULFINACIN	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900411012539	SOLI-TAMS ADAMED 6MG/0.4MG 30TAB (ADAMED)	\N
e447afa9-1f75-44b9-a7c4-bc028e146ba4	Tamsulosin Hydrochloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3872679003814	TAZIN 0.4MG TAB(ZADA)	\N
aab87060-d9e6-409a-8602-6d4b7e27f22e	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543713409	CALVITA 150ML SYRUP(BILGE ILAC)	\N
1c9f75e3-556e-4ffb-8a98-b809fded3174	isotretinoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123361	REDUCAR 10MG 30TAB (GAP)	\N
5c251eef-401e-4c76-b8ca-cf1f968e0dc8	isotretinoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123362	REDUCAR 20MG 30TAB (GAP)	\N
f23cf4eb-3048-441c-b2f1-976c06c9fbb6	nebivolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680199031348	NEBIWORLD 5MG 28 TAB(WORLD MEDICINE)	\N
3d6fe869-9f06-40d6-a8f4-5e320bd4229d	Paracetamol and Caffeine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123579	SAMADOL EXTRA 20TAB (SDI)	\N
fc70ecf5-1088-4643-ad9a-8cc44bafb769	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3701426801109	VITALAE STAGE 2	\N
00f85b53-ec9f-4ff2-b890-5934cc9a621d	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213019301875	DIACOLIN MAX XR 12.5/2.5/1000 MG 30TAB ( ULTRA MEDICA)	\N
c2900eb4-543f-4876-b551-91441e850fb6	Cyproheptadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906045940054	HUNGER 2MG/5ML SYRUP (LABORATE)	\N
4948e0ab-82a5-4b57-a4f6-26f528b0b6e7	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3254551026829	Dovamil Complete Plus 1 Year - 10 Year	\N
222f5132-f12d-45f5-b208-88b29771490d	Diclofenac Potasium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760245851993	Dolflam 50mg 30 sachet (pharma development)	\N
9b2a0e77-b1e4-4ba2-be86-317a6a6a30e7	mebeverine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4154187800130	coloprid 20tablet (sp)germany	\N
12bffd41-1b23-4061-954d-c0e58bd52281	propiltiourasil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	109034	PROPYCIL 50MG 20TABLETS (RECORDATI ILACH)	\N
e0edbfe5-ac6d-47c7-8a04-b6e653ae2ace	caster oil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5280270036977	CASTOR OIL	\N
5a78c95a-1107-43e6-bb44-40f707f0c05d	haloperidol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107815	FuPeridol 5mg 30tab (future)	\N
d0b435c6-9bd1-4879-b36f-d32c634f3b11	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4009932924060	Iron DIRECT 20 SACHET(DOPPPEL HERZ)	\N
32668593-60c8-44a9-9b44-8fa87cbf0ca3	ANTI-RABIES	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904012480336	RABIES EQUIRAB(BHARAT )	\N
84708538-bf14-4b4a-b8b2-14efa4c9626c	methyldopa	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101115	ALDOSAM 250mg tablet (Samara-Iraq)	\N
31e67d65-ddaa-4c57-accb-3f2f288615f5	ketoprofen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056147650051	vigafen 80mg 30sachets adult (vigapharma)	\N
2a0d583d-7b1f-42a6-9045-a37cb285d2b3	Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640153080325	Lofral-10 mg tablet (acino)	\N
b3f51eda-b843-4ee7-8f3d-b6908a88b1cc	dexamethasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	300884270019	DEXON SYRUP (SAMARA SDI IRAQ)	\N
ea553819-0952-4a10-a7ea-0762266e41ff	olopatadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281247075080	OLOPAT 5ml eye drop (jamjoom pharma)	\N
f60b2e88-ac4a-49e8-b29b-6941c1c1be7c	Rosuvastatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5000456056168	crestor 20mg tablet (astrazenica)	\N
914cac5a-440a-4090-9a78-575684a1752c	Amoxicillin+clavulanate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065033005	Amoclan 1g BID 14 tablets (hikma)	\N
bb429fa9-6483-4b60-974f-bcbafb72c91e	xylometazoline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002238709	Farmazoline 0.1% 10ml nasal drop (Farmak)	\N
3345b385-05be-4b6c-9fb3-e4b6e7e38e07	miconazole nitrate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8608808141431	daktanol 2% oral gel (serbia)	\N
3ac168c2-74c6-48d7-a45e-4bf7082bfa0d	miconazole nitrate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8608808138400	daktanol 2% cream dermal use (galenika)	\N
36f06dd7-1c81-4649-9247-31c9df2ab09d	potassium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875001898	Potassium chloride 15%10ml 20amp(pioneer)	\N
a7ef553d-4f7e-4498-98be-b789d668df2b	Fertility	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055748841622	tautol sachets (italy)	\N
c1c1da38-69ff-452a-b5ae-1e6ae3aa51cd	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5012341276094	RIAFLEX B12 amp (ria generic)uk	\N
b0e40b38-cd83-4d26-84b1-337820e2898c	bisoprolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	108980	Concor 5mg 30tablets (MERCK)	\N
66571306-3cdf-4a13-8a73-e70934637c5e	betahistine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002237597	VESTINORM 16Mg 30tablet (farmak)*	\N
718bb0cb-4038-428c-9871-e9d85ac8322d	bisacodyl	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4009932928099	castolax 20 capsul (doppel herz)*	\N
2c195f61-64ac-4af9-a2e5-ef5e92d555d0	Tamsulosin Hydrochloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8718692510135	Omnic Ocas 0.4mg Tab (Astellas)netherlands*	\N
af616b93-7f79-40e7-a277-bb1ed7d88ec2	Digoxin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5012617004529	Digoxin 125micro gram tablet (actavis)*	\N
83a3bba8-d9b4-44ee-b7ff-443304fba939	Telmisartan+HCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8697929010276	Tenvia Plus 80mg/12.5mg tablet(neutec)*	\N
71ea07b9-283c-4f87-bf74-00fef02b7a13	miconazole nitrate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251151001222	Mycoderm-v vagainal cream 40gm(api)	\N
06c33f0a-f115-4297-9e80-b58b01a6b856	hyaluronic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435080012599	Acuaiss Dual Gel 20 monodose (Disop)	\N
bc51e354-464d-4cfd-bdc8-c2b41ac16911	Folic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056992030596	FOLIPRO 150ML SYRUP(ABM)	\N
d54e7bbe-a022-4edd-944a-d2b19bb50d69	Valsartan+Amlodipine+HCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213007051874	Tri-pland 10/160/12.5 tab (Ultra medica)	\N
f11ef7dc-398f-47d8-ae99-027c1a9eda68	Chlorphinramin+Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699570090164	A-Ferin Tab Forte (Bilim)	\N
0cbb9d35-f693-45da-bc3e-3929ba49e4da	Clotrimazol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	803908	CLOTRIMAZOLE GENERIS 10MG /G 20G (GENERIS)	\N
ed56956e-062e-4eb5-a014-ea4eeef3e60e	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437014389470	BABE HYDRO 24H CREME-GELL(BABE)	\N
5a972106-de91-44eb-aa17-c975d9a1a47a	herbal for urinary system	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906109640074	LITHOMAX 60TAB (BRUSSLES LABORATE)	\N
d50641fc-cbcc-4e83-ba70-6632bcddb128	carbimazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8902297027093	carbix 5 MG-50TAB (SAGA LIEESCIENCES )	\N
1f7bf03d-41c2-488a-ba9f-d9fd2fc4607e	albumin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120791	UMAN ALBUMIN 200g/L Infusion -KEDRION	\N
faf00f65-b54c-4aa0-9710-a7788bfc5fc2	desloratadine/montelukast	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4150001111109	AIRX TAB (AENOVA)	\N
53a51c2b-bcc4-4e48-837f-38972dffa468	metronidazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121107	Asmodazin 500mg	\N
e1f37382-173c-4136-9377-a5b37c4ca358	piroxicam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6295151969205	Pirosun 10mg Tabl - Biosun	\N
bfcdf689-b92f-4b7e-af16-38685e97a880	TOLPERISONER HCL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8905887006362	Bio-Myocalm 150mg Tab - Poland	\N
5ff85638-9128-4845-8ea2-a4ee6b89ed7b	ceftazidime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6210526304672	ALPHACEF 1GM VIAL - ALPHA	\N
278244e6-f88e-4b0e-baa6-4128e92422c3	NOREPINEFRIN	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123112	norepine 1mg/ml - Oterop	\N
b1d25932-4fa1-4e37-843f-05a39ed6b43b	propiltiourasil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640144123185	Mictonorm 5mg-28tab (labatec)	\N
681ace1b-5c7b-47ee-870a-d684aa72202b	Rivaroxaban	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213013021878	RIOXABAN 15MG 30TAB (ULTRA MEDICA)	\N
5778aa4d-a5fc-4687-a87a-02a10f34442d	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	50953349	Sudocrem 60g (Ireland)	\N
1da87564-b2fd-465a-a50b-c5a4b8007569	acetyl salcylic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	WHITE	WHITEFIELDS 25g ointment (SDI )Samara	\N
bed781d6-8feb-4655-9360-a66588bcdec7	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8714100597347	VASELINE LIP THERAPY 20G	\N
c9d59264-c8cb-4b1f-9113-a11bbee47786	Gabapentin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251106800481	nurona 300mg 50cap (pharma internatioanl)	\N
9079584c-0a9b-4c6d-b2b4-149eaead88d8	Digoxin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699708751813	DIGOXIN-ASSOS 0.5MG/2ML  5 AMP (ASSOS)	\N
00ae8bc9-fb40-4038-a5eb-46bd7fa86f3d	Cefdinir	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253336800149	ICONIR 300MG 10 CAP (RETAJ)	\N
31a59557-af22-4630-91a5-a3ef1fa1bd4a	SHAMPOO	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201379770	STELLA ANTI-DANDRUFF SHAMPOO 300ML	\N
5a8240c4-d25b-4033-b522-64fbacfb668d	SHAMPOO	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201379763	STELLA HAIR GROW SHAMPOO 300ML	\N
50494558-6aa7-4d31-baeb-6e743c9b8d59	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121127	STELLA WHITENING FACE WASH 150ML	\N
07d4d1dd-6dbc-42c8-9047-5459f4e467c2	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201379688	STELLA FOOT CREAM 50ML	\N
8cee4441-7080-4efc-9680-1969c0c7cba6	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201379671	STELLA HAND CREAM 50ML	\N
ee3e8ef4-ac54-47b1-9887-867ef78d92a9	calcium&vitamin D	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	676194974054	CALCI-VIT PLUS 30 CAP (BETA)	\N
81c5e8b0-4392-440b-a4cd-a24d3aa607e2	cranberry	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8013710510846	ERBI FLOW 30 LIQUID SACHETS (EBIZA PHARMA)	\N
e284e215-b9a1-4def-9b97-c7653db2d2ca	Moxifloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9501100942838	MOXIQUIN 400MG 7 TAB(ZYNOVA)	\N
69e6f508-9f91-4ffd-92e8-2226178ddfb8	Ibuprofen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213036242632	DAM IBUPROFEN 125MG 10SUPP (ULTRA MEDICA)	\N
c118ee3e-9002-4861-a268-32dfebddabb5	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3282770155105	AVENE XERACALM 500ML CLANSING GEL (AVENE)	\N
be999722-9c56-4a63-b9b2-11c0462a6c6c	etoricoxib	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232355765	ETORICOXIB NORMON 90MG 14 TAB(NORMON)	\N
06ba69d8-b610-465e-ab61-9596dcb55941	SHAMPOO	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543713423	ANTI-LICE 200ML SHAMPOO(BARFA PHARMA)	\N
9f0914cd-e41d-45b0-8c4f-8a9b01fa4e1d	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	676194975396	VISION 2020 60TAB (BETA)	\N
65095fe4-df15-4a0c-9431-c903967ae14e	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260607560307	LACRIVAL 20 SINGLE EYE DROPS	\N
14dd8304-e6f2-426b-8974-a6de60baef8b	metronidazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4810201003597	METRONIDAZOL 250MG 20TAB (BORISOVSKY)	\N
a01e5f99-c5d8-4bda-a33b-b7dac5fea1fa	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213019311874	DIACOLIN MAX XR 25/5/1000 MG 30 TAB (ULTRA MEDICA)	\N
c73742da-4a1e-4f5e-aa2d-b4ee2107363b	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9421905543033	CONFY LAC stage 3	\N
c20b6772-8915-4825-8696-bb62dafbf4f2	apixaban	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213013051912	flactor 2.5mg 30mg (ultra medica)	\N
fac9876e-87fc-46b1-baf0-932cc1c531cf	Paracetamol and Ibuprofen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5310090015781	ADOLAR PRO 20TAB (REPLEK)	\N
ab9dfbc2-6bfb-4856-837d-19dc56350d50	Trimethoprim+Sulfamethoxazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699717010048	Trimoks 960Mg Tablet (ATABAY-Turkey)	\N
eb86d321-dfaf-42a8-83c5-c17d19ee71b0	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	335	lokay fiber glass 15cm	\N
65caf3e0-d851-4129-a509-e1775de5e817	feminine wash	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	ddd	DENIZ Vaginal Wash 255ml (Deniz)	\N
3f4a71ef-27cf-4fdf-b73a-47c6425702ec	Metoprolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7321839720185	Betaloc Zoc 50mg tablet(astrazeneca)	\N
ed5e5ecc-0860-436c-819e-829789c61367	tartrate de brimonidine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100026	bglau 5ml eye drop (edol)	\N
27d8674a-0cf2-4570-9f1e-ddaba89a55dd	Metoprolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7321839720154	Betaloc ZOK 100mg tablet (Aastrazeneca)	\N
d877feb5-641f-4aa4-a6f1-687b285abe72	Rosuvastatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5000456056175	crestor 40mg tablet (astrazenica)	\N
6332ba15-5e55-40a8-bed0-774c022cf2f6	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260675340115	soft iron SR 60capsul (lekam)	\N
99243b8b-eeff-4132-a018-5de25e9ecf75	naproxen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065010570	nopain D.S (hikma) tablet naproxen 500mg	\N
676586d1-131c-4e0c-8c8b-31beb2ff77e8	alfuzosin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3582910077077	xatral XL 10mg tablet (sanofi france)	\N
564d6241-3401-4133-be14-def32640e8ff	calcium&vitamin D	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260122412327	german calcium+D3 (t&d)	\N
971043f4-443d-487a-a2c4-917509859a15	HCG	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904012481418	Hucog-5000 HP vial (bharat serums)	\N
4e0a0cac-5ca2-4af0-a0d7-64c28dd40cd2	Quetapine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251870048119	quel 100mg tablet (tq)*	\N
6fb146ec-a4aa-40f9-b7b8-3698548fc493	sodium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002222982	NO-SOL 0.65%NASAL DROPS 10ML for children	\N
765b1449-3ab3-4f97-bdf7-90700e95a0c1	RH	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	110017	Immunorho 300microg 1.500iu amp (Kedrion)	\N
ab4e862b-fa85-451e-8a95-dbece7c69337	donepezil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699536090429	Doenza 5mg 28tab (Sanovel)	\N
09899e9e-8015-44b8-a428-b6a66cf69195	vitamin B1	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683391113805	NIACINAMIDE SERUM 50ML (ROOX BEAUTY)	\N
ab5921f3-c06b-4f54-ba56-769edd351c96	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111045398	AQUASOFT MAX INTENSIVE CREAM (AJANTA)	\N
34934b1c-5511-4a07-bb63-25e236dfbce9	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8053259620651	FOR FERRO 200ML SYRUP(A.B.M)	\N
fad9b9e4-2fc3-45ad-87b9-e23997f65015	nitroglycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251161030243	Retrosin 4mg/g oint (Philadelphia)	\N
f4c30fde-1f9a-42e9-970f-b86ce66bce52	herbs for constipation	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055515902136	GASDEP 30CAP (ERBOZETA)	\N
232f492d-2602-4aa2-8709-d5cc2d5830f0	DIOSMIN	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120795	PHELBODIA 600MG 15 TAB (INNOTHERA)	\N
d55e117c-6bd8-4972-93f7-73a6c59854f6	Baby Cream	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760141876472	GAMARDE CREME CHANGE (BIO)	\N
40437bc9-dced-49e8-9877-f764efc62bbc	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435100882003	MASTER MEMORY 150ML SYRUP (PLAMECA)	\N
4f3c5a0f-8e6d-4e59-9174-164f9654e3b0	acetaminophine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118490	Methergin 0.125mg Tab / Novartis	\N
879aa5b9-639a-4b2c-b41c-ce9a6d860d92	whitening	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269770348	SUAVIGEL GEL / ISIS PHARMA	\N
28ea0455-62c7-4a6c-9a90-e5cf328a2648	lidocaine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	501520431012018	Xylocane 5% skin oint -15gm	\N
8b75e06a-7393-443c-990b-921106d7ad79	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944708136348	Feminine Tonic -30tab (BIOSUNLINE)	\N
e41d2ce1-064c-4660-846e-609497ecb77b	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5996889824231	Renacetol 1000MG-20TAB (REX PHARMA )	\N
ebfef0dc-d0a1-4479-bb9c-fe9993fe6396	Vitamin C	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5065014101605	Vitamin C 500MG -30TAB (BRISTOL)	\N
8fe2bb5d-1a65-494f-afdc-38b3cd8fa881	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056992031531	For Ferro 15 Single Oral Vial - A.B.M	\N
8d7387aa-398b-462a-9d2a-adf7783d5cef	herbal for scar	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	806812803675	silver care cream(italy)	\N
466f1972-7e85-4051-9e55-d60d0a4e824c	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122173	cleans sar mez	\N
52c4a063-1965-4d87-aece-c8ff1068de82	Multivitamin +Cyproheptadin HCL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683229235457	GHR GROWTH UP SYRUP(AVO(	\N
5c585297-8af7-4e69-9fc1-a59b43d44610	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5903293785355	FIONNA  400 mcg - 30 tab (pharmacy)	\N
4ae17bf3-f31f-4a2c-b14e-d8eda34999a8	eplerenone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5055565721810	EPLERENONE 25MG TAB (ACCORD)	\N
637193c6-f51b-4212-874a-3be67eab387d	Simeticone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260297476025	colic EZ drop (germany)	\N
ffadd419-afbc-463e-818b-84aae050cc25	zinc	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5065014101759	Zinc 50mg Tab / Bristol Health	\N
a4a2ebd0-3981-4845-b24d-10754cd35662	Sitagliptin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875001645	SITAVIA 100MG 28 TAB (PIONEER)	\N
e0b32095-41a9-48b4-9d26-6aff920faa3f	Paracetamol and Caffeine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875001447	Piodol Extra 565mg 20tab (Pioneer)	\N
c3083703-de9c-4f33-842e-d16f153b5926	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117388	SILK BLUE 0.8 SUTURE	\N
43b08049-683c-4af5-96f4-f199d10de2f8	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8194440145802	VITAMIN D3 25000 IU 20SOFT GEL (ONNIT)	\N
78d4df93-ab95-444d-bc37-8358fa302264	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543714079	VITA COLIC DROP 30ML	\N
7caefcc0-53f8-42b0-8663-42fe36d6e881	isotretinoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904398601721	RETAMARK 0.05% 20G CREAM (MARKSANS PHARMA)	\N
d1dd872f-d17f-4ecb-b339-0b2f23f59102	GINKGO BILOBA	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055515902228	TINNIDEP 30CAP (ERBOZETA)	\N
4b259afe-7e95-4dd0-ae7f-d147101c03f3	ETODOLAK	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8905887005693	PAINOLAC 400MG 30 TAB (MAH)	\N
9cb1a945-df65-42b0-8077-3eea88e03f36	collagen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8053259620705	ARTI JOINT 30TAB (A.B.M)	\N
14b11f20-9ce8-4059-88f9-99bfaddcf45a	TOLPERISONER HCL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122540	RELAXWESER 150MG 30TAB (WEAER MEDIC)	\N
0b403551-20f4-47a3-a3fe-16f10d176567	Cefuroxime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122544	CEFRUX WESER 750MG 10VIAL (WESER)	\N
c1e024f1-fd6c-4434-81aa-e975d87cc6fb	rabeprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3403189080226	RAVEY 30CAP (VALERY)	\N
70b0ed03-1fc5-49f0-80b9-8d3d41db5a9e	Gentamicin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906176621266	GENTANOVA 3G EYE OINT (NOVATRA PHARMA)	\N
1a229efa-c555-475f-8f7f-a74a37dc5d4e	tranexamic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906176621358	TRANEXAMIC ACID NOVATRA 5 AMP (NOVATRA)	\N
5fb53081-7f1b-45fe-b0c8-908719d9d94f	Metformin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901302212530	MELMET-500SR 30TAB (MICRO)	\N
db23c310-fbfd-439f-92b4-50f47eb1a92a	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8057639340054	IROSOM 30CAP (DEFO MED)	\N
3e2a3d4c-c949-4315-b1df-470be67c500b	omeprazol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123416	OMEPRAVI 40MG 1 VIAL (AVITR FARMICA)	\N
1989d2bb-d5b6-4a9a-b74e-a31e409b881c	Prednisolone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200403002143	prelocortil 5mg 30tab(medicare)	\N
c5947abd-f0d7-4e5a-9571-14f25ed2dd52	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683229235747	AVOFERRO 200ML SYRUP(AVO CARE)	\N
98c491cd-267e-41ac-b1ca-d85016c92319	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	654	parol 10mg/ml 100ml solution for infusion (attabay)	\N
88ebd934-961b-494f-80e6-2ff6ab2d1659	paracetamol+codeine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9501100943569	PRODEIN PLUS 20TAB (ZYNOVA)	\N
a9362f9d-f8bb-4cd8-9ab6-2377d79147ef	meropenem	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	647168303569	MEROVALIE 500MG 10 (NOVALIE)	\N
82222ae2-4571-4042-989f-b9764a24d479	omega 3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	676194983810	UPSY DAISY KIDS OMEGA 3 90GUMMIES (UPSY DAISY)	\N
0530f234-006c-4f4b-9eb8-06c69e61150b	isoconazole+diflucortolone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699569350040	TRAVAZOL 15 G CREAM(BILIM)	\N
4ad609e5-1615-4617-a3be-06cb98ad26ee	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8004637264479	MEMORIA 30CAP (A.B.M)	\N
8e293703-6804-4c4d-9f0b-330fe60df2f5	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760141876496	CAMARDE SOIN NOURISSANT 100ML CREAM	\N
dae2d3d7-7d42-4721-8d72-2cf4c3606a27	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683400273155	sleep well fines 60 (fine health group)	\N
649f992d-29a2-4aec-a363-e82aed3bedd4	fluphenazine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	104452	monasan injection 1ml 10 amp (ccm)	\N
e12480ed-2ac4-44a4-9be8-c1b7f851f0e8	Vitamin C	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201379626	STELLA VITAMIN C SERUM 30ML	\N
254116a7-bab2-4f4a-8235-c4d56395b0fe	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7070	gauz	\N
96ed0950-4379-47f4-a426-127c40d6dd30	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	1020	easy medical 10*20 cm 50pcs	\N
16e19584-2c7f-43a9-a42b-aa133e06f960	Probiotic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101148	PROIBS sachet (Xenofarma)	\N
a781ad17-1e6e-4a27-9f06-1370bdbb8709	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7610994463595	SWISSLAC COMFORT 0-12	\N
49ef36aa-ff73-4570-b8cb-8a4c2a301b1c	Metformin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3596540010205	Glucophage 850mg tablet (Merck)	\N
b9144cb5-e0d8-47b5-a53c-e050382c0814	Potassium citrate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260139090174	KALINOR 1.56g K/2.5g citrate effervescent tablets(desma)	\N
99db809d-5260-49b1-b396-26272a6f2a14	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900168352001	biody Vitamin D 10 000 I.U (BioActiveT)	\N
452f02de-9bd5-47b4-aac3-1399f688b908	Paracetamol +Codeine Phosphate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9501100942401	Prodein 8/500 mg Eff (Zynova)	\N
73b01218-75b1-4e69-b961-c9ef09fa325c	Gentamicin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100073	Gentex eye ointment 3g (iran)	\N
c41eb537-7705-4921-a32a-0a2b153a5e6f	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8903209309955	D.J 4.7	\N
c1732923-dd68-4b95-88ab-e197ad10af25	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101545	D.J 6	\N
34ede39c-e7c6-4b79-804b-eaef18aeaac3	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101544	D.J 5	\N
5e8ca932-0913-4473-befb-6cd8907e9bf7	Mometasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699569480037	Momecon lotion 0.1% (billim)	\N
764ce3e1-bf3f-403b-8c98-8e34a7de4743	Paracetamol + Ibuprofen +Caffiene	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4031571073397	dologan Denk 20tablet (denk pharma)	\N
1c72dafd-4b30-42bd-89ef-760f6d7cc0a3	zinc oxide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105324	ZINC OXIDE OINT  25g (hayat)	\N
592b6baf-5216-4704-87f5-df403f5b045d	testosterone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	852510005323	natural testosterone booster 60capsule (usa)	\N
b16b56b7-cda2-4685-b0b1-43be149ceafc	Gentamicin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032320469	EPIGENT 20MG/2ML AMP GENTAMYCIN(E.I.P.CO)	\N
765083df-7150-46e0-94a6-494869e68a8d	DIPHENHYDRAMINE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	300860040025	Allermine syrup (SDI)	\N
099a9c77-000c-4bb7-a19a-bf448e4a904b	PANTHENOL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8595610404314	Heal Fast silver gel 7% (Dr.muller Pharma)	\N
53960104-10ea-4e4c-8510-d366b0fb17d6	Trimethoprim+Sulfamethoxazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	sep	septrin 480mg 20 tablet (ASPEN)*	\N
c0290a1e-8ed3-4792-a418-09ded5fba2f0	Dextromethorphan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	301038050051	Sedilar syrup 100ml (SDI)	\N
84e366d8-b47f-43b6-babc-433c3a356df4	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	110766	red vag 18F	\N
2a535488-fb90-483f-8dde-108ac2e74bfe	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8053259620613	Omivit 30cap (ABM)	\N
7d3994a6-465a-4f5b-bbad-b8d4d945c856	Folic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056992031258	QUATREPLUS 400MCG 60TAB (A.B.M)	\N
6b77fc57-7be5-45e4-941a-b151384e8138	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9369999053215	VITAMIN D 5000 IU 60CAP (LOMEVA)	\N
77223b19-d6f6-489c-ad9d-9a7cd0340a68	herbal for urinary system	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8053259620637	Floracyst 8 sachet (A.B.M)	\N
d92d20e6-2109-4928-be1c-af038302cd6c	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281007042024	EVOLAC COMFORT-HA 400G	\N
4ef15f62-bb4e-4c59-869c-df2c58b507b0	progesterone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060589200050	Cyclogest 400mg 15pssaries (Ldcollins)	\N
c3c2fa58-c9a8-4872-84bb-f7ccb7f4db07	donepezil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251870078000	Donex 10mg Tab (TQ)	\N
a69a9d3b-2d0d-4d98-a194-0094e4ae6ad7	fusidic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9644488555563	ASWARFOCEN OINT B15G (ASWAR AL KHALEEJ)	\N
13fd726e-f086-4e68-913f-43506e4edd25	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	676194983520	RELAX-IN 30CAP (BIOTONICS)	\N
ab1c7348-717d-46e3-a573-17915ded6816	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683429642246	SPEAK AVO+D SMOOTH 250ML SYRUP(AVO CARE)	\N
a502b11a-78c0-4f05-9632-2037546d2526	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055515901115	Lipo-Fol DROPS (ERBOZETA)	\N
6675da58-592b-4b5f-8a1e-38f8fa2e9b77	calcium&vitamin D	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8053259620699	Bonical -30tab (A.B.M)	\N
5bd40fdd-1de7-483d-ac9f-5b4fc4fd18e1	Amoxicillin+clavulanate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8902297009433	DamoClav 1G-10TAB (SAGA LIFESCIENCES )	\N
b8072755-14bd-4f4f-a0b2-71fda9633535	elementary iron+iron lll	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2500308710109	UTIGENE 16 SACHET - LILYASSA	\N
ed50a428-4c46-4c4b-be0a-51667706526a	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2500308710161	IROMOL 200ML SYRUP (LILYASSA)	\N
0307e6da-e286-400c-832d-e5a20c78941b	valsartan+HCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4262422540083	Angioval 80MG-30TAB (SALUTEM)	\N
c1efe50c-8bca-44dc-965f-44b15a3ea56d	cranberry	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200403001627	UROCAIR TAB-MEDICAIRE	\N
e7a3e4cd-9a24-4c8b-98bb-e7cd941b9d05	Cefpodoxime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5065013748030	Tinidoxim 200/500mg Tab - ProNex	\N
da762708-e5fd-4bd1-8c8d-d3599ab04f3c	ceftriaxone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4262422540342	SALIXON 1G VIAL(SALUTEM)	\N
fd54ba04-286a-47d8-9ecd-140f0a4753b2	Loratadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251651000053	Lorax Syrup 5mg /5ml (FPL)	\N
3c78970e-0af3-42b9-b762-e7408b313775	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7501043162326	GingiLacer 98mg tooth paste (lacer)	\N
0f58ea18-c584-4420-97ea-3f50e47a02e1	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683229235464	GHR growth up children 30tab (Avo)	\N
8643bb07-887f-4409-b33d-5aa9a9546a8e	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260675340122	FEMNIVIT SR +(HOFFEN)	\N
2a3e3024-3553-4d60-98c4-26b1bc527402	Nitrofurantoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640153080783	Uvamin 100Mg Capsule (acino-Switzerland)	\N
3faaa04c-f204-4b11-ae35-471bb905da3d	Melatonin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543713881	SWEET DREAM 5MG 30TAB(MEIVA)	\N
af38ad24-9331-403a-89cc-754ab1fe2111	Probiotic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543713720	PRO LACTAZE 30ML DROP(MEIVA)	\N
84cbed48-b98c-424d-af0a-ea7e6aec3530	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	11	GHR GROWTH UP 200 ML SYRUP (AVO CARE)	\N
a0f6cfd3-e741-49fc-b754-35d541ec9446	Prednisolone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875002116	PREDNICORT 20MG 20TAB (PIONEER)	\N
93be6e68-4fbb-4307-9ad2-9e741229128d	Vitamin C	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260606990174	Vit C Weser 240mg (Wm)	\N
84fee651-7713-43c4-b518-7fc15fb3eb7b	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	116393	NASAL OXYGEN CANNULA INFANT	\N
3c1fd22c-3f42-4a8e-9711-2a1cde1a0028	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	116999	DIBASE 100000 IU/ML 6AMP (ABIOGEN)	\N
c5edad4a-97af-4bcc-86f3-2a6ce6b3d041	isotretinoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906056980858	ELENEON 0.025% 20G CREAM (ELEGANT)	\N
8c8b9fb4-76f0-4caf-a6b7-609d0749faa2	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4010439201288	LACALUT AKTIV 75ML	\N
5b6a5592-2fbd-4298-b57c-00b9f77ea5ff	zinc	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683143887367	ZINCOROY 30ML DROPS (ROYVIT)	\N
62f55cf3-6064-4050-9cfe-c768bac48480	Nystatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	401780150512019	NYSTATIN VAGAINAL CREAM 40GM (HAYAT)	\N
4a55c258-ee1b-4eca-8562-8d48151bc74d	Probiotic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543712914	BIOLACTAN 10SACHET (TURKEY)	\N
237b6dfd-4b44-45e1-9871-6882e9ef10d3	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253873604	ARGINEX 200ML SYRUP (BEAUTY AND HEALTH)	\N
8bdc67b8-a246-48b6-8298-5157dac969a9	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684225890619	THALIA BABY OIL 200ML( NATURAL BEAUTY)	\N
799816f1-42e9-4ab6-936e-a8a23377ad98	Metformin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4031571075599	METFORMIN DENK 500MG 30TAB (DENK PHARMA)	\N
7f1f302b-9469-4a23-a9d5-db5d3e272c43	tamsulosin+dtasterid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253016811335	TAMSORIDE 0.4/0.5MG 30TAB (ADVANCED PHARMA)	\N
201255aa-8ba0-4c1f-bd3f-2a4535759e73	glucosamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200403001603	ARTHROCARE 60TAB (VITAMIN AIR)	\N
09bfb773-55a7-4eb9-9016-d6c98305ebc4	taurine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002222999	TAUFON TAURIN 40MG/ML 10ML EYE DROP(FARMAK)	\N
026517e0-d570-4c6c-9782-d2ff313bd52e	Vitamin C	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684051910000	EVA URINE 16 SACHETS (HADI PHARMA)	\N
676b4d75-0ad5-4653-a266-34ced6a07674	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906109639641	ROMAX 10SACHETS(SHAREZ COMPANY)	\N
0345b57d-29b0-45c5-b712-4c27657f9ea2	Amoxicillin+clavulanate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8902297017742	DAMOCLAV 625MG TAB(SAGA)	\N
192ee8f2-c9f2-4037-bc4a-0d308c338201	zinc	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543713973	AVOZINC 50MG 30TAB (AVO CARE)	\N
9fd1256a-4d6d-415f-8ca1-2ccec9caabef	Gentamicin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8600097300582	GENTAMICIN 80MG/2ML 2ML 10AMP (HEMOFARM)	\N
5ca2bee4-0b15-4975-be94-62a21a0f852a	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4009932927146	ACTIVE-MEMORY OMEGA-30CAP (DOPPEL HERZ)	\N
52996038-a896-4473-9b40-dc77bef029bc	acetaminophen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5028763006430	Dental Tape /Wisdom	\N
2dbd2adc-1ef5-478d-8447-1a6f5c925c76	sodium bicarbonate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253813220590	Femme Care Baking Soda -150ML(UIP)	\N
792bf6a3-9c95-4d14-8455-7930a39d9dc6	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	676194983506	MIGRAVEN 30CAP (BIOTONICS)	\N
0700927a-79da-4eaf-a685-5f6746961cfe	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8054956421893	Imuforte syrup 150ml (valuemed)	\N
5cfe25fc-1dbf-44c2-93cb-2b8c0f50368e	ketorolac tromethamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4650099781944	KETOROLAC VELPHARM 30MG 10AMP (VELPHARM)	\N
4eacb587-c812-4d4f-80fb-adea06e14117	Trimethoprim+Sulfamethoxazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875002154	piotrim 100ml oral suspension (pioneer)	\N
931aacd2-ebcf-4f78-88ec-e19b345b15ea	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5026800135792	heel anti-crack sets	\N
b438cce9-3bff-4152-86a9-c8785690c871	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684127689601	Croniron Gummies -60 gummies (turky)	\N
00ca694d-c3b4-4070-8436-5eb7d74a4b95	Vitamin C	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8936098965834	SMART KID SYRUP(HANOI CPC1)	\N
51807133-d629-41ad-8dc3-c73ee559e75d	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2500308710178	Sweet Dreams -30tab (LILYASA)	\N
b46e1d66-732c-429e-8aa6-b90adc51f7cd	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543713874	Kaopect Syrup 200ml (meiva)	\N
1c9cbf58-dce4-4aff-893f-240472bb893a	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111080122	Aquasoft 50g CREAM (ajenta)	\N
ecb4469e-a1fd-4aa1-84e5-6fc6374e5831	Cefuroxime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9501100940919	Cefovex 500Mg Tablet (Zynova)	\N
f3667285-4e9a-4814-9e43-ec13aa2ea52c	glucosamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900168352285	Bioflex plus capcul (BioActiveT)	\N
0e9d1ce2-1ed4-4e5a-a4f7-db9743ec439f	dioctyl sodium sulphosuccinate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251151000331	DEWAX 10ml ear drop (API)	\N
825c67d0-a7a3-430d-a307-2d34b7f644a7	Erythromycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2222	erythrolidine 0.5g ointment (irani)	\N
30bcf16d-986f-4a74-9171-8451888271ab	Amoxicillin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699569280194	largopen 125mg 100ml suspension (bilim)	\N
e01aed08-a1ca-4002-b453-a9c7c2628f8c	cefotaxime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	105454	CEFOTAXIME IV 1gm vial (LDP)ESPAIN	\N
f1918fb4-25a3-4d88-9b8f-ea8de051a553	clomipramin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699529120027	Anafranil tab 25mg (Teofarma)	\N
45f955e6-8333-479d-a49f-1def5f314848	Amitriptyline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5012617009289	Amitriptyline 10mg tablet (accord)*	\N
b34f61fa-240c-4ff8-abc1-10172445abef	Risperidone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5310090006864	Respolek Tab 4mg(Replek Farm)*	\N
64172d3f-7544-4573-b8e4-80a0025d56f8	Venlafaskin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699680170039	venladep XR 75mg capsul (ilko)*	\N
2f56ef67-186d-41d0-b50a-56c8e14ae0be	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482525161	Optimol Hydrosense B5&E Cream 50 ml (Neu derm)	\N
d0cab72e-8dbe-4220-8152-a4dda2b0660c	Vitamin C	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683391113898	C VITAMIN SERUM50ML (ROOX BEAUTY)	\N
be105a6c-7ed8-4fe7-a8d7-4f1fb265285d	Fertility	5.00	3	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2500308710130	Ovasitol Plus 30 Sachet - Lilyassa	\N
00b1ef2d-32cc-442c-a9bd-68318b9e6776	Valsartan+Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232354973	Valnor combi 5/160 28tab (Normon)	\N
0784ba93-6fa1-40af-8fe5-bb44bbbb7670	FEBUXOSTAT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003193102	GOURIC 40MG 30TAB (PHARM COV)	\N
55d60b50-6209-4c40-bb32-f77dfa2b9dd9	Carbamazepine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9008732011807	Neurotop 200mg-50mg(GEROT LANNACH)	\N
037ff2f9-516f-4225-a38d-f2ef59e42697	BEMIPARIN	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118681	HIBOR 3500 IU/2ML SYRINGE (HIKMA)	\N
3bf7ae8c-ea64-4a82-bbc0-9a555f5d4e63	vitamine B12	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640154981768	VITAMIN B12 10VIALS (MERATRUM )	\N
5edc3be2-7b58-48b9-9f2d-9ca51441bec4	tramadol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8600097420990	TRODON 100MG/2ML (HEMOFARM)	\N
2420ccb0-e1d2-4316-8f68-64a782255a5a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6923364681125	POPMAX BABY	\N
72afd9b4-3ac7-4bbd-b8d0-b2277e883bff	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8470001629746	LACER toothbrush medium	\N
67172109-38c8-4c85-846a-fdfeba629b0c	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8430340060556	LACER toothbrush hard	\N
4d0efafa-be90-435e-a051-3af732825981	DIACERIN	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8979007121132	ATROCERIN 50MG 30CAP (LIGHT PHARMA)	\N
afc26d0e-1d6b-4342-8d1f-f7e2ad372d85	memantine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253873673	Procoline Oral drop - Beauty Avo Health	\N
953f67bb-50c4-460f-86df-5b06307dd423	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056893390232	Benforal Max 30 Tab - Innovation	\N
7d9505c8-4deb-4db3-8947-fc8e5377d446	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056893390218	BromoHeal 30 Cap - Dr.Marco	\N
4d44b267-f782-4443-b52c-af8d061d0870	metronidazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8905887000193	MetroBonn oral susp 200mg -100ml(bonn)	\N
e013ed64-438b-4688-875b-abdbf169597b	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200707330294	Contresol 10,000IU Oral Drop - Medicair	\N
0270890b-810d-4422-abe4-e0f9eeb4313c	tranexamic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8905887003620	Tranexa 500 MG -30TAB (INDIA)	\N
66af753e-a246-436a-ad00-f6ccaeb9e130	Aceclofenac Sodium + Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123255	Amgydex eye drop - Remington	\N
eb4e7e20-15db-4547-a0ae-59e4eec58b0b	betamethasone+salicylic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906159951892	auqabetasal lotion (aqualb)	\N
bc2ccd73-d9d8-47e6-9329-6ea3e0e6d220	Aciclovir	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906044909366	MARKVIR 5% W/W CREAM (INDIA)	\N
d0b3e23a-fa9a-4c75-bc6a-2a05d9113aad	Multivitamin +Cyproheptadin HCL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683400273070	appetite booster 60 gummies(fine)	\N
79dda5df-b97f-4218-9f77-420bf4b66419	SHAMPOO	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482540010	NUTRISOL ARGAN CONDISIONER 300ML (NEU DERM)	\N
578f475d-fa60-45a7-b1b4-e850375bfeb1	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6262177602317	ABTIN GLYCERIN SOAP	\N
b636b76e-9696-4bb7-b849-3583e41f2d72	loperamide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	113657	DR-INTERSTOPZ 2MG TAB (DIJLA)	\N
1b6f9a53-ca30-4d70-a93b-427003ea6a20	metronidazole+miconazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699584900817	NEO-PENTORAN FORTE 750MG/200MG 7 OVULE (EXELTIS)	\N
3cc56fde-8c1b-401d-83c3-0d07912163bd	aripeprazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253014201817	ARIZONE 10MG 30TAB SANA PHAMA	\N
d304e477-2344-48a0-b8d0-5ff79e3e17b8	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8436571632562	BABE LIP&CHEEK COLOR BALM RED	\N
332544f7-fa27-4819-9266-9530851f7207	vitamin b3+b6	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904187876750	NEURON 5AMP 2ML IM.IV (KWALITY)	\N
62628f14-4eb5-4fdd-b702-6a29192446f3	Valsartan+Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8719244901654	DIOZART 5MG/160MG 28 TAB(MADOX)	\N
64c7528d-177c-4741-b976-e714998c7754	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8058269400682	ACTA THYROL 30TAB (ACTA-PLANTA)	\N
0ef6dd62-a06c-4d5b-9923-7d57bbf882bf	calcium&vitamin D	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253873611	CALVEX 200ML (BEAUTY AND HEALTH)	\N
9c508f5f-8ac0-4958-8e60-d10d6645cb7c	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8058269400774	farma power 60tab (farma planta)	\N
c18330aa-8f67-4bd9-b5ad-aaf722b3e6f9	Melatonin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253873680	somnexa drop 30ml (beauty &health)	\N
da69f785-2913-44a5-a3ca-04f313e31df6	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8905887000216	PARABON 250MG 100ML (BONN)	\N
a36e98e3-d40b-4f69-b745-50e18689efdc	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056893390140	DCOLEEASY D3 6 BOTTLE (DR MACRO)	\N
6f1e1f67-6ac2-4665-89f2-e48d23a179d6	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5070002085041	ORTHO UP 60TAB (TOPCURE)	\N
eb963878-875e-4452-b6e3-fe5958a88f3f	Cinnarizine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906176620382	STUGENOVA 25MG 50TAB (NOVATRA PHARMA)	\N
15c1c155-3cb2-474f-8c19-2851810d98a1	hyaluronic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3870132002879	PHARMAGYNE FORTE 10 SUPP (PHARMAMED)	\N
3672f95e-8dc0-4aa6-9950-6b323c5ea413	Folic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032112699	FOLIC ACID 5MG 20TAB (EIPICO)	\N
065781f2-ec21-4157-a739-7431a6fd7aeb	Loratadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232363234	LORANOR 10MG 20TAB (NORMON)	\N
1a8840e7-a0b9-46e0-ba3e-cc4e017bd753	Albendazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123574	STALBEN-400 1 TAB (STALLION)	\N
90dd1aff-82a7-4e52-b428-dc5035fa4556	indapamide + perindopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3664898120812	coversyl plus 5/1.25mg tablet (servier)	\N
708469c7-12e0-474d-9db2-372349a61c09	apixaban	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213013041913	flactor 5mg 60tab (ultra medica)	\N
ccd24ea2-207c-4d02-bbb9-0cf6df7342f0	DIOSMIN	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002255102	AVENUE 500MG 30TAB (FARMAK)	\N
056deeea-6360-4204-8d9d-73d6e406aa5f	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	cesarean	cesarean set irq	\N
0bd8ed1c-cbea-40a7-aab1-168e0d88cccf	LACTASE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056893390188	LACTNEZ 30CAP (PLANTS SRL ARTIGIANA)	\N
8f0b8fb3-ca30-4dca-9fa6-361e004ac13b	strptomycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121902	streptomycin sulphate 1gm (troge)	\N
a6323201-c18c-4225-80bd-74a97ca16d9b	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	199000666382	ADVA-FER MAX 30CAP (ADVA LIFE)	\N
7501ebe5-40d3-4804-bd4e-e65348779250	CA+D3+K2	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683400273087	k2+ca+d3 bone gammy(fines)	\N
b97cfb74-ee60-4b0c-b49c-fba499183e8a	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2500308710260	MAX MEMORY PLUS 30CAP (SANVISTA)	\N
748d68ad-17eb-4b94-be96-553066fc1ad4	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2500308710277	MIGRAMERE  CAPSULE (SANVISTA)	\N
4a4f0a0c-02ae-4430-92d4-f82ecfcca35f	calcium&vitamin D	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260675340146	vibon 50000iu tab (hoffen)	\N
0f0bb8ff-f386-4340-a743-d85abad4dc10	vitamins B1,B6,B12	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056893390195	URIDINE MAX 30CAP(LABORATORI PLANTS )	\N
8ab734c1-c547-414c-91a1-4f7ad3585c0e	Cyproheptadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251651000596	CYPRODAD 100ml syrup 2mg/5ml (iraq)	\N
75ada6c8-26fb-4990-b691-687e2e14db02	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6285147006175	Divido 75mg 20 capsules (Tabuk)	\N
4a9d93ad-4a81-4515-a66e-729f33e8ef2d	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260297471600	Vitane oral drop 30ml (VITANE)	\N
abb32041-af94-4539-96a4-2da19e3656e3	Azithromycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065013632	zomax 15ml 200mg suspension (hikma)	\N
c4dd0a33-c93e-4681-811a-2a9b5b36e284	Prednisolone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	edol	predol 3.5g eye ointment (edol)	\N
3d47a8b0-952c-451d-bccc-d4f3cfe4bdc4	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820142437320	fol-d plan dietary supplement (poland)	\N
ff3752fe-2f9d-4351-8173-1ef258a3450f	herbal for diarrhea	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820142438013	Diarrhea Plan 100ml syrup (plant pharma)	\N
5fa3088b-8e9b-43a6-b8f6-39ab84bf5736	herbal for scar	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5903794148413	B-cure 75 ml ointment(pharmacy)	\N
4d06b6a6-9b14-4f8a-8b1c-4d835917cbcd	Acetazolamide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	CARBIN	Carbinib tab 250mg (edol)*	\N
6291f995-1875-4fc6-88d4-8ddcc5b2ef1f	indapamide + perindopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3664898116655	COVERSYL 5mg 30 tab (servier)	\N
9f121ccf-02c5-44d6-87a5-8bb218d16b16	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5022339133018	Targofer 30ml drops (mediver)	\N
7b085e3b-6331-4168-8dea-781e2b9193a0	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3504105036126	Gentle Shampoo 200ml (Mustela)	\N
efd5ff3d-73fa-48a2-a665-9db706902b07	lubricant	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055748841479	XY AQUAGEL6 APPLICATORS 5ML (PJ PHARMA)	\N
e4d1c42d-56be-4598-89f2-59b5d8a51fa0	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683744497842	Mir-speak smooth syrup (mir-life)	\N
420d75eb-1aa3-4e62-b5da-78ac92848a81	MIRABEGRON	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003535629	MIBEGA 25MG 30TAB (GETZ PHARMA)	\N
288d759f-c7c2-46b0-8a08-566e8ad9dfcf	Sertraline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118554	PRELOFT 100MG 20 tab (helix)	\N
15a8e190-8e6f-406d-93f3-99e0faae17e2	BEMIPARIN	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118680	HIBOR 2500 IU /0.2ML (HIKMA)	\N
ee4a3f4f-6c96-4895-b46e-d51ed5270fb3	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120381	YUWELL JEHAZ ZAXT	\N
2d33033c-8442-4570-a6b1-b3b5ac10e21a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6261934000212	SIVAND zero acne Soap	\N
97b6e172-da19-4585-bac2-e7ca95b6910a	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900168199866	IRONAB 30CAP (AB CARE)	\N
28d3dbc6-af8a-4049-8c2b-6f1e471b6c24	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253874199	Glibi Vita Drops - Beauty and Health	\N
827229d1-9dba-4b73-8764-90d49f95593a	Amitriptyline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6210545011872	ALPHA-TRIPTYLINE 10MG TAB(ALPHA)	\N
909fdfed-63ac-42ff-99fa-149c6fe79082	bisacodyl	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906044903395	Laxomark 10mg Suppository-Marksans Pharma	\N
9b2af0e1-ed08-49f9-834a-823dd6a8dac4	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	103719	ETHYLEALCOHOL 70%	\N
42e57cec-b8c3-41a8-8d22-e810ace71244	olopatadine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122761	OGATE EYE DROP(HCLIX)	\N
09001460-9e3b-46d4-baef-dc92f9b6009e	tobramycin+dexamethasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122762	TOBRACIN-D EYE DROP(HCLIX)	\N
5f52e2cf-7c33-4dcb-861c-80d1a51f3df8	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123421	em-fera 10mg tab(helix)	\N
09d179f6-5ec1-4c29-80c9-27b94b496008	betamethasone+gentamicin+clioquinol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906044900325	QUADRIMARK CREAM (MARKSANS PHARMA)	\N
4755102d-cac0-45fe-816d-b781d3f12cfd	Rosuvastatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5000456056151	Crestor 10mg tablrt (Astrazeneca-UK)	\N
46240509-e4d9-4df3-ba04-e86c7dde24b9	Oxybutynin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699828570097	uropan 5mg/5ml syrup (kocak farma)	\N
9e71638d-34f4-4962-91de-27662576c7ce	amikasin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232335118	AMIKACIN 500MG/2ML VIAL (NORMON)	\N
cc0b0226-5f5e-466d-9463-4565e38d8b2f	bisacodyl	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906014105507	SANCOLAX 100TAB (SANJIVANI)	\N
ca3d94e2-a1ad-4e45-aea8-5253561433cc	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683400273056	SUPER IMMUNE BOOSTER 60GUMMIES (FINES)	\N
35039601-09c2-41f5-a509-0f7877e08734	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482520258	SCHON HERBAL ORIGIN ALMOND OIL150ML (SCHON)	\N
2e8c532c-cbb1-4e07-b5aa-7d74807eea2c	VONOPRAZAN	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	119237	VONOPRAZAN VPN-10 MG 28 TAB (HELIX)	\N
50eadeda-01c2-40a0-9446-27255a79e8d3	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8436571632555	BABE LIP&CHEEK COLOR BALM NUDE	\N
4221f997-3be9-43a3-a384-e603bf65fab2	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8436571632548	BABE LIP&CHEEK COLOR BALM PINK	\N
8f675413-e042-49d6-9d11-719b5e4e20fe	minoxidil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8698712455427	MINOXIDIL PLUS 5% (TURKUAZ)	\N
32e71532-c2ab-4308-8fdd-a60d5077e818	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253874427	BIOGUARD+ 60CAP(BEAUTY AND HEALTH)	\N
4cd3b9e9-ce2e-403e-94f1-955e83e72ac5	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253874489	HEMA GENIX  30CAP (BEAUTY AND HEALTH)	\N
0fd88942-f84f-4f72-af20-51c7dbde218e	lidocaine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6223005180520	LIDOCAINE HYDROCHLORIDE- 2% 50ML (SUNNY PHARMA)	\N
44c6874f-f212-4806-9374-32c2e47e0096	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900168199873	PREGNAB 30CAP (AB CARE)	\N
809f7f44-5e6c-49df-a7a1-7c1b69cdd2a0	Folic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900168199859	FOLAB 30CAP (AB CARE)	\N
64e5b08b-3750-40f8-97fd-df5644033d6e	Lamotrigine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8961100976997	lamohil 25mg 30 tab (hilton)	\N
9e5b1aea-4249-4e50-b66b-aeb7a9931e1b	vitamin B6	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253874212	ANTI VOMITUS DROP 30ML (BEAUTY AND HEALTH)	\N
00becb49-cfad-497a-b020-4108e000e7fe	nitroglycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253014203835	CURAGEN 0.4%OINTMENT (CURES)	\N
b8ccc585-5787-488a-a23c-adbb1da6f978	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060288391882	HEALTHY KID 200ML (NUTRO CARE)	\N
f9d0b433-2841-42f9-95c2-24afb2a1d0eb	VONOPRAZAN	32.00	3	2026-11-04 13:52:55.322142+03	2026-11-07 12:41:29.186+03	\N	120321	VPN-20MG VONOPRAZAN 28 TAB (HELIX PHARMA)	\N
fd4d745a-184b-4b04-aa01-b6c885a53158	Ciprofloxacin	12.00	4	2026-11-04 13:52:55.322142+03	2026-11-10 13:41:26.431+03	\N	8435232316476	Estecina 500MG -10TAB (NORMON)	\N
5f3d2d05-06e9-4776-a78b-51b354cfb571	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122864	PARA-NC 600MG/5ML 10AMP(NCPC)	\N
5920f2e0-90f6-44fc-b923-1c1d72e50222	Vitamin C	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200403001634	AGIOBITA 30TAB (VITAMINAIR)	\N
93e78bae-2cd9-44f7-bbd8-7d917088479b	betahistine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065049389	BILAXTEN 20MG 20TAB(HIKMA)	\N
6777e553-150b-43d6-b827-d96f40e51b8e	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4016369546147	LACALUT EXTRA SENSITIVE  TOOTH PASTE	\N
aa10afe8-d53a-4d05-8de3-71ebe1786da7	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253874373	ABFERR 200ML SYRUP (AB CARE)	\N
32f9e0be-47a0-458b-a133-ddf93d0f9ac2	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123262	ELM XR 25MG+5MG+1000MG 30TAB (HELIX)	\N
44721a82-bbf2-4742-94bf-3378340bc1f8	ondansetron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904187827837	OESET 2MG/ML 5 AMP 4ML (KWALITY)	\N
47043117-17b1-416a-82d5-3adf41bef2a8	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060288392551	HEALTHY BABY 30ML DROP (NUTRO CARE)	\N
5d370d7c-e82c-44d4-9cda-17e039a8bec0	Tenoxicam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8428255953117	Reutenox  20mg 20tab (Rubio)	\N
6a5e311a-d268-47c5-99e6-287793fca07d	anti scorpion	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	119592	ANTISCORP-PREMIUM	\N
27b8d620-2a4e-4097-9174-1090ef8a3647	permethrin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120548	SCABII 5% CREAM 30G (MARKSANS)	\N
654f3220-48d0-4158-b642-dcfd0876a245	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683400273100	sleep aid 60 gummies (fine) usa	\N
515a53cd-8a04-49a9-b6cc-fd3a1ab4cb05	Menthol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5704132011013	PEROZIN 100ML CREAM (PEROZIN)	\N
cbb298ad-ec1a-48a3-a746-6a971e89f109	glucosamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6286127000237	Flexal Forte Joint Health 60 Cap - Italy	\N
0830cd85-eef5-4114-8b40-fb74e0a05c69	vitamins B1,B6,B12	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5350252000224	BMAX 10BOTTLES ORAL VIAL(ITALY)	\N
4cd18ca2-e8c2-4992-ab5f-d281ba751df2	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107143	oxygen mask	\N
aa3f6a08-37c1-49e8-9efc-bacf3919ceca	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101635	D10	\N
217b62dc-2ad6-4a08-8b3e-97228d26482b	Diphenhydramine+Ammonium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6215167033790	CALMEX cough syrup 100ml   (syria)	\N
4fda5a3f-7712-4b8d-9fcc-f3e6b171a056	Losartan+HCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8608808143435	LOSARTES PLUS 50mg/12.5mg(bioactiveT)	\N
53a99809-c447-4344-84f2-d85339358a25	omega 3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260122412167	GEM OMEGA3 Capsul (T&D)	\N
6c9a53d6-6830-4ecc-9b4c-9ca7da73c5ec	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5997367703383	benfoplex tablet 30tab (prevent)	\N
5ebf8626-4288-4908-9809-8b478e2c26a9	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060288390915	Neuro-All 30tab (Truevit)	\N
3997eb53-d1aa-4cf5-b66f-884fd0c5d786	diazepam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	400	zepadic 10mg/2ml (iran)	\N
36916d6c-da11-46c2-91e8-0d77b3232683	Potassium citrate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4019338607757	Uralyt-U granule(madaus)	\N
20eaa30b-6907-4c70-94bf-5e1c5233201e	betamethasone.	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211272053357	Betacort IM 2ML (SYRIA)	\N
667e9c84-416f-4655-81b2-8a6ec5eafc8d	Chlorphinramin+Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101151	Flu-out tablet (samara)	\N
30c471b6-11ec-4b0b-85af-1c969774a46c	toliperisone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640144122362	Mydocalm 150mg Tab (labatec)	\N
b2d522dc-d324-408d-9bd1-f5eea66dd84c	oxytocin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6222003702499	OXYTOCIN 10 iu (minapharm)	\N
4093bb0d-f723-4599-98bd-2cf99ace0978	HUMAN TETANUS IG	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	HUMAN	HUMAN TETANUS IMMUNOGLOBULIN 250 IU PRE-FILLED SYRINGE(KEDRION)	\N
3f07aa70-9bc6-4809-b5c6-468fd65e7010	ANTI MARK	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3700281705003	TOPICREM MELA SERUM 30ML	\N
286ae93d-d870-4558-afda-89d422445564	Sodium Chloride and Glucose Saline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	033	MEDISOL SODIUM CHLORIDE AND DEXTROSE 500ML	\N
56d05edc-f7de-458f-b7f8-164ca6655e93	sildenafil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111174111	KAMAGRA 50mg tablet (ajanta)	\N
57ee32ad-74a0-439f-a966-54a8423af5b4	SHAMPOO	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3700281702835	TOPICREM DA(ULTRA RICH CLENSING GEL)500ml	\N
b6551b08-f11f-4b69-a4c8-8310bb7b765f	Doxycycline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4031571052163	Doxy-Denk 100 20tablet (denk pharma)*	\N
6315269b-0d42-455c-9493-ffe82ed6f7a7	Sodium Picosulfate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032230157	PICOLAX LAXATIVE 15ML ORAL DROPS (EIPICO)	\N
9d2868c9-6c82-4535-b78e-7254d2836da2	glucosamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683555370396	HONOFLEX 60EFFERVESCENT TABLETS (HONOR)	\N
1ba2aad4-f291-44f5-9785-f81babf740b0	heparin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6192405006467	Heparin medis 25000iu/5ml vial (Medis)	\N
5b06e48d-1f55-440d-acf8-0ef02f2d5e1e	DULOXETINE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251653510000	Solixa 60mg (United Pharma)	\N
69b12f07-443f-45f4-a2ed-60d94718a90c	levothyroxine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699808010094	euthyrox 125mcg 50tab (merk turkey)	\N
b2647ecf-1e0f-4e86-8b79-87021abbd694	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6986042884485	Hearing Amplifier	\N
5b2d0a4f-4a1a-4673-b3a6-2229955bccea	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6986042884553	Hearing Aid	\N
e44f46a6-1926-4c3f-ba36-de12069c3ce0	metronidazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6215131022942	Flagyraz supp (1*3)	\N
900d43c1-30a8-430f-a663-cf35e9ae9d17	Tadalafil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	84006610	Tada Crest MAX -4 TAB (CRISTTO PHARMA )	\N
72cee377-ab16-46c1-82ef-6c1d47ce0a60	Lamotrigine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906014104982	lamosan 50 mg tab (sanjivani)	\N
dc8c015e-6d98-4fe6-90be-944a720b963c	Glucose Saline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201606715	Stella retinol cream	\N
7f1f5b22-c6f6-493a-87c3-f55c68a89454	Aceclofenac Sodium + Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201606739	STELLA GENTLE COLLAGEN	\N
300d6907-efa9-4fbf-9166-b0aadb875b36	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201606722	DAY DEFENCE CREAM-PURAGE	\N
93e975a8-82ef-4a41-80fb-4e6582883a18	betamethasone.	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032241115	BETADERM OINTMENT(EIPICO)	\N
534ee6c8-f27e-4cb2-9bfa-c6c6ee89889e	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2000578690496	GENTLE CARE BABY WET WIPES	\N
e7ffed47-16a6-45d9-8011-b611771bd46c	ALFACALCIDOL	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6291103846969	BIOALFA 1 MCG 30TAB (NABIQASIM PHARMA)	\N
baf44b7a-fe9d-4539-aa5d-3cb8f3f091c5	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543715038	barvit drop(barfa phara)	\N
9f3da317-6a2c-4c9e-b9d0-414430b4486e	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260147730336	HYDRODERM MOISTURIZING CREAM	\N
d9cc167c-410a-4be9-8330-3115ed995a09	fusidic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	111285	FUCIDIC-ACID15 G CREAM (DIJLA PHARMACEUTICALS)	\N
4f58d475-cb27-4322-b891-7a66d501458e	Carvedilol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260108282296	CARVE TAD 12.5MG 30TAB ( TAD PHARM)	\N
8f6a51f1-6007-4151-be8f-c12fa9e133f7	Bromhexine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8905887006416	BRONCHOHEXIME SYRUP (INDIA)	\N
0d572a22-8482-485e-8e14-31ad78f46d8b	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213019151876	DIACOL 10MG 30TAB (ULTRA MEDICA) SYRIA	\N
23eb23ca-f84b-424a-b03c-afdd7f196f40	zolmitriptan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002245905	ZOLMIGREN 2.5MG 10TAB (FARMAK)	\N
7ddd48b1-0883-44c1-83c9-2d2c017c8466	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	0106970776494027172808241020230818001	ultrasound anesthesia needle 25 pcs	\N
5ca8a115-f39d-4046-9f12-498e30fabb26	Lamotrigine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906014104999	LAMOSAN 100MG 30TAB (SANJIVANI)	\N
63f16aa8-ce64-4bea-bd45-8be5840d1c54	SHAMPOO	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260303787822	TESKANO BABY HAIR SHAMPOO	\N
bb02ffd0-3322-485b-b8a0-d0a7f83016f5	magnesium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253506972546	MAGFORT 710MG 30TAB (BT PHARMA)	\N
1afa0768-c3d3-461e-b4c3-47d516d6a5de	Ibuprofen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213036252631	DAM PROFEN 60 10SUPP (ULTRAMEDICA)	\N
1c14ae01-b50e-4eda-b4c8-e0f2797fc62e	allopurinol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875002833	PILORIC 100MG 30TAB (PIONEER)	\N
9c31a418-dd5b-405d-9b93-b75f7f204c25	isotretinoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201606616	STELLA RETINOL SERUM 40ML	\N
460705ee-b02d-4a14-ba34-8125dfae4483	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201606746	STELLA ACNE OFF MASK	\N
39fa6ad7-2762-4dcf-869a-57efee4604db	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201606685	STELLA PURI CLEAR OIL CLEANSING 100 ML	\N
0c5f01dd-a535-4b46-ae57-db00392c112f	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201606623	STELLA AFTER LASER CREAM	\N
40cf70e6-52b5-4d8e-9631-d4df58f2bb49	Lamotrigine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8961100977000	LAMOHIL 50MG 30TAB (HILTON )	\N
fa24610c-d286-4a5d-a551-ebca504ac413	Lamotrigine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8961100977017	LAMOHIL 100MG 30TAB (HILTON )	\N
c0e25608-0809-4877-bf39-1ef921f9de26	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5902020885016	INNOFER 20 100ML (XENO FARMA)	\N
c09cb2b4-f204-4454-a39c-4112dd71c0f7	Ibuprofen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6285147003426	PROF 100MG/5ML 100ML (TABUK)	\N
dc9230e5-b424-4f2c-9171-349cb9ea40ac	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123592	HEMA GEL PROCTO 10 SUPP(VIT PHARMA)	\N
1b37f4e0-d26c-44c0-a2d1-43b2bb0cd388	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4016369546215	LACALUT BLACK & WHITE TOOTH PASTE	\N
c24c434c-57e6-4f2a-9999-551d4c1e0b3b	MIRABEGRON	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003535261	MIBEGA 50MG 30TAB (GETZ PHARM)	\N
dbc4ccf8-bf10-49f1-9047-8a36f69196d0	L-Carnitine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5026143994681	l-carnitine 500mg tablet (uk)	\N
d080e58c-82f2-4769-a650-6d55768b781d	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	745687238758	Dovamil PERMIUM plus STAGE 1 (DOVAPHARMA)	\N
00a0a2c8-0fa3-4416-97ad-e66ef849a08e	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101483	F.D FORTE drop	\N
1259b798-e25a-4fa6-a18a-6ff6b666a397	vitamin E	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	705632983195	hemoheal plus cream (italy)	\N
26029f08-872c-447b-b76b-4899f009605b	tetracaine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	155157	anestocaine 0.5% eye drop( irani)	\N
b13fc6ab-d6fb-413a-be70-867669a6f03e	cefditoren	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6285147002344	meiact 200mg  20tablet (tabuk)	\N
57e0a474-9c52-41d7-801b-f7c0ce64e251	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4009932926552	active men boost (doppel herz)	\N
79b31792-acc0-42d4-888b-7a669210b8be	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4010439201387	LACALUT WHITE 75ML TOOTH PASTE	\N
f0f8055f-fc7e-48d7-a651-bf966312105d	BISMUTH SUBCITRSTE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251068000073	Peptoz bismuth 262mg/Tab (Sukhtan Pharma)	\N
e5f75f77-8e8b-4166-82f7-e72ff56ac02a	acetaminophen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	118696	Piodol 500mg Tab / Pioneer	\N
2ecde5a7-1cd5-4858-98ce-d43e30950dc8	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8013710509987	MAX MOOD 30 CAPS (EBIZA PHARMA)	\N
a59aa251-e4b6-43bf-98db-de234ae36cb7	magnesium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8013710509949	BENE MOVE CAPSULES - EBIZA PHARMA	\N
6dc9030f-f807-45cf-8311-a423600984e7	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8470001629821	LACER Toothbrush soft (LACER)	\N
0276c6fa-c510-41d8-98e3-7e25798893b0	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120770	DARAJ 4 PARCHA	\N
5cf519f4-3d5d-4fc0-8556-5793dcffe461	Other	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8430340065261	LACER kids 75ML TOTT PASTE (LACER)	\N
1113ef5a-7f85-4c9d-94ff-3b15a95956ec	anti scorpion	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3282770153200	Avene Hyaluron Activ B3 Nuit 40ml -Avene	\N
a0bff279-03cc-4c04-a7b7-a3550e276fb7	Sodium Chloride and Glucose Saline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8436571632203	Babe Renew Serum, 30ml-Babe	\N
d1eeebbe-783f-43d0-8b0f-c8d4cd6cf2ec	omeprazol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122034	OMEPOL 40MG VIAL - VITAPOL	\N
211ec3ee-e7bd-4c06-a85a-b1e0861a9f75	Methotrexate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906002407361	Plastomet methotrexate injection 50MG/2ML	\N
48bba007-4110-424a-a8a3-b73d0c1e7658	Aciclovir	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122721	VIROREM 3% EYE OINTMENT - REMINGTON	\N
a0275948-a8ec-445b-a0e9-a9d1589a2245	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	444	Paracetamol infusion 1G/100ML	\N
4b5d8d34-041a-4173-9d7b-ab6094781550	Aceclofenac Sodium + Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5902020885481	Neuro Pain - XENO PHARMA	\N
d4b7f783-98fc-4535-8c29-97970c71200d	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8430340064455	Lacer Orto Toothpaste - Lacer	\N
71a3ed20-71d6-40af-9934-bb6986294900	nebivolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003193652	ByVas 2.5 mg -28tab (PHARMA EVO)	\N
d52145e1-29e0-47ca-9ba5-2499418d6e16	CALCIUM CHLORIDE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2500308710116	CALCI Juice Syrup - LILYASSA	\N
e127a038-17d9-4473-9748-7a23853358e8	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5902989934763	EliBeauty -30cap (eliavit)	\N
3de3c0d3-9784-4825-98d5-96f68d8faf26	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904187840744	paracetamol bottle (kwality)	\N
73df3cd5-2f6d-4006-b197-6fcc95208e75	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6953186100016	FRESH UP MINT DENTAL FLOSS 50M	\N
70381000-0e72-4666-b72b-a784fcdfd215	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8058269400552	Acta Viton -120ml (ACTA-PLANTA)	\N
34d9c6b2-92ec-45a2-ab8f-aadc4550d4f0	Valproic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3664798019735	depakine 200mg tablet (sanofi)	\N
5f268fa8-b6cd-43c4-b35b-48ff0f743c42	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055515901504	APIGROW 10ORAL VIAL (ERBOZETA)	\N
04538b79-646c-4a21-af3f-3401272ca7ef	ceftriaxone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6921875006185	CEFTRIAXONE SODIUM 1G VIAL (REYOUNFG)	\N
9f0da27a-0f87-45b9-91b6-1629480c44ff	collagen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201606692	ADVANCE FIRMING SERUM 30ML CREAM (STELLA)	\N
d231136b-8e70-40c9-ad1f-fc898e1b14a6	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4250991604930	calmivenal 40g gel (lab botanic)	\N
4f0549c2-abc0-4d41-bf27-8f313f118251	triamcinolone+neomycin+nystatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	964202103436	QUDERM 15G CREAM (DIJLA)	\N
b08f5834-9882-42fe-ba9b-176d7152bc48	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3337875941143	L HA RICHE 40MLYDRAPHASE CREAM	\N
ab0dfb8f-7b27-444f-90b0-4e9b9cd7cd92	paracetamol+nefopan	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123411	NEFOPREX 30 TAB (ASTRAMEDICA)	\N
29ea85a2-4758-4afc-a5c0-305eb1195eea	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	W341U6	ginfast prl 30tab (erbozeta)	\N
867dc31b-9fcd-427f-acfd-1d904332d61b	enoxaparin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699717950023	ENOX 4000 anti- Xa (atabay)	\N
a4053414-6b23-4565-8d84-0b366521f435	glucosamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260607560093	VALOSTEO 3*20 EFFERVESCENT TAB (VALKYRIE KOSMETIKA)	\N
e3718455-f3c6-4932-980f-70cecd8e4fe7	TAMSULOSIN+SULFINACIN	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003535414	TAMSOLIN-S 0.4MG+6MG 30TAB(GETZ PHARMA)	\N
76362967-7582-4451-9435-652700a1a56b	Azithromycin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111000861	ZAHA 500Mg Tablet (ajenta-India)	\N
2ca10a4b-ec68-442e-97fc-396a5eb45396	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4009932921885	Zincodin Tablet (Doppel herz)	\N
376e2c36-38e8-4ad1-9415-af0ef9c506a1	HPMC	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100077	hidrocil filac eye drop 10ml (edol)	\N
34324aa4-4209-4819-a7d6-11b5dfee9e5a	Escitalopram	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699569090830	Losiram 20mg film coated tablet (bilim)	\N
4fcba091-9263-488a-9e0e-f5d9f41f47d7	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	W30L4K	memo B kids syrup (xeno farma)	\N
9aaaf70d-f5a4-48fe-98a4-cda4c2e25349	ondansetron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875001607	NO-VOMIT 4mg/5ml (pioneer)	\N
94c25132-6281-4fae-9755-2955cba16fb1	Bromhexine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875001201	Mucosolve 100ml syrup (pioneer)	\N
e3818a7b-3087-4e4f-b0d5-9a3e6bda1e65	Meloxicam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699569750185	Zeloxim 15mg/1.5ml Inject (Bilim)	\N
1e7ce31b-d013-47b3-b570-2f0ab9d792b7	colchicine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	119719	Colchicum-Dispert 0.5 MG -50 tab (RECORDATI ILAC)	\N
e2d4bdf3-9c43-45b0-83ee-3f077629cfd7	Tadalafil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8719244901692	TELDANA 5MG TAB(MADDOX)	\N
b0031403-b443-4657-999d-8a357ac21e43	metoclopramide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4680136222994	Metoclopramide 2ml amp	\N
0ad4e195-b138-4ec3-959e-da1f6a4ff724	vitamin B6	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964001726678	Davivom 10/10 mg -30tab (DAVIS )	\N
36fede53-bdd5-4c99-b662-44f6eabb4475	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	199000662445	KIDS GROWTH FORMULA 60GUMMIES (ADVA LIFE)	\N
ac129ff6-22ed-4958-a93d-b59c0e66c988	Doxycycline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8806472006852	KORUS DOXYCYCLIN 100MG 100  TAB(HANKOOK)	\N
13f796f3-5ac8-46a5-a4ee-7b41c0430223	metronidazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904187837133	METRODONE 500MG/100ML 100ML	\N
607b95c2-e194-429a-8888-97e3e2c1a721	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	30	3M 1530 micropore nasal plaster	\N
50cc7517-b225-4ffa-8ab2-8326143a8b77	hydrocortisone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	115021	HYDROCORTISONE 1% 15G OINT (IRAN DAROU)	\N
77a16ebd-c7e6-455c-a825-f6514a43d43c	progesterone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260164604290	FERTIGEST 50MG AMP (ABURAIHAN)	\N
29ad0ee8-e46c-4f1b-976e-6e3fa58b77ef	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684172691161	D3 liquid vitamin 400iu 30ml (PHP)	\N
51a979eb-e2a7-4f03-963d-be6e9a9a8d97	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683229235693	D3 400IU 30ML DROPS (AVOCARE)	\N
17979592-a979-4c97-b57a-d7252c7d6035	Levofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4031571076619	Levo-Denk 500 mg - 10TAB (DENK PHARMA)	\N
f12bc567-2989-48b5-be9b-9a715f465f4e	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	W3WLQR	allerdep 30ml nasal spray (erbozita)	\N
e7b75352-0567-431f-a0c6-c5cf01746dcf	tranexamic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3400930311141	CLOTINA 1000MG 12 SACHETS (LA COLINA)	\N
06416b81-4b69-4318-8a3d-2473d6b5e988	Furosemide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5055565789124	FUROSEMIDE 40MG 28 TAB ( ACCORD)	\N
2aad6be5-14fe-4319-bde3-84b0ac5dca71	pioglitazone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8964003535582	ZOLID 15MG 28 TAB (GETZ PHARMA)	\N
1e80f634-1739-48eb-bf2c-1bbd6039f257	Levofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904187840522	LEVODONE 500MG/100ML (LIFE COMPANY)	\N
f31b6d45-d2a0-4dba-8333-e9e4fe52c5f8	miconazole nitrate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	001	mycoyat vaginal cream (hayat)	\N
37bf7c9d-95d4-4383-980b-460ef486a842	Moxifloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680199010763	BIVOXA 0.5% EYE drop (woeld medicine)	\N
90ae9e85-2e9b-49a6-8752-87d734864769	Citalopram	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	-05028138	CITALOPRAM aristo 20mg tablet (aristo)	\N
4d9eb358-93b8-4a77-8254-130a6128398d	sodium bicarbonate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699788750676	molar sodium bicarbonate 8.4% (osel)	\N
51f01fdd-0dff-4bfb-830b-f27d5c34518f	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120994	NEXTRO NET WET WIPES	\N
bd7cc239-c6ef-4856-8482-e7b365056af8	metronidazole+miconazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7796285276409	Ovumix Vaginal Ovules (ELEA)	\N
34a159a9-751a-4f16-bba4-842bd81a91a9	b-sitosterol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6291100082711	Mebo 0.25w/w Ointment (Julphar)	\N
1a7840e7-3928-4226-b3dd-9435542247eb	dimetindene	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251060001375	Newstil oral drop 30ml (jordan)	\N
5b028150-357a-4d79-bdd6-3c7680434811	vitamins B1,B6,B12	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8005656998949	Nevril 30tab (life pharma)	\N
7bdb4962-d980-498d-963e-568faaf141a8	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6920951900027	Dream Women Lipstike	\N
c90f693a-9f7f-4537-98d9-3b64dae29f8e	Quetapine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251870048218	QUEL 200MG 30TAB (TQ)	\N
a3394f41-361e-48b8-a916-de398fed345a	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260482524416	GENTLE PURIFIER FACE WASH FOR OILY SKIN (NEU DEREM)	\N
c4581ec1-6701-48bf-8848-ef80ee13fc97	Glimepiride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251599000801	Glemax 6mg caplet (JOSWE)*	\N
7a67e74e-9e50-4e2b-bb46-a02c2785a818	Piracetam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002241167	Evrizam 60cap (farmak)	\N
be48a97e-f1ff-4f76-8302-4b6706f900c3	etoricoxib	4.00	3	2026-11-04 13:52:55.322142+03	2026-11-10 13:43:34.856+03	\N	123249	ETROSONE 30TAB (GLYN)	\N
800c245d-b071-4880-a6b8-b2929e37f83e	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683143887565	Royargin syrup kids (Royvit pharma)	\N
3d86473a-393c-4bd5-8d92-e50819b68565	eplerenone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680881093883	EPILMAX 25MG TAB (NEUTEC)	\N
a1213cbb-dfb4-47d9-afb2-ca07fb6d29a6	levothyroxine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	0R8Q4V	EUTHYROX 150 MCG 50TAB ROMA (MERK)	\N
73215df7-3f40-408a-a0ef-3d124cebf00c	plaster	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6938056200065	BANG-ZE Plaster	\N
ab8908e2-0554-4ea7-a4ce-5e05011a024b	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6971476852414	Wound Drainage System	\N
543c297a-b554-4c98-ae1b-daa37f65c4b0	miconazole nitrate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906176620030	Miconova Flavored Gel 2% -20g (novatra )	\N
6f423064-2c4a-438a-b226-912d0e9aebec	Levetiracetam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122400	Brivesta 50mg Tab - Lacolina	\N
9456d8ea-d4e0-4700-994e-1d287b0b71da	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699569010012	Antepsin Tablet - Bilim	\N
e14bb504-0c7d-4db6-b855-f043dabf34a6	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8909280102324	Becozet IM.IV.IV infusion -5 AMP (INDIA)	\N
3f3bfc69-a8a4-4904-8650-cf01e7fbeb14	Valsartan+Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8902297031885	tri-press 5/160/12.5 mg tab(saga)	\N
bbd9f2cb-7155-4aac-9a78-4c365ac7b74f	Valsartan+Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8902297031724	tri-press 10/160/12.5 mg tab (saga(	\N
9e76a161-2d7c-4db0-bf34-3190718aa8da	Montelukast	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680881240560	Airfix 4mg 28 sachets (neutec)	\N
62c365a2-e1a7-49e1-bad5-c5b382401094	NEFOPAM	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107764	Nefopam medisol 20mg/2ml (medisol)	\N
3c2b1db9-703b-4c13-aea9-01a96996c73d	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8470002075221	SESDERMA DRYSES MEN DEODORANT	\N
60152cdf-53c0-4e05-b900-b18acad1d072	ampicillin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032310934	EPICOCILLIN 500mg vial (eipico)	\N
971fb214-0736-42c2-91f4-d908b33a35f2	vitamins B1,B6,B12	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	818423027883	Think-rite advanced 30capsules	\N
e3786002-3a31-4363-80d1-cf7923658961	herbal for eczema	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906003631376	ECZAREL 30G CREAM (SURYA HERBAL)	\N
ca156925-fee7-426b-b2e3-e4a4ab93600b	triamcinolone+gramicidin+neomycin+nystatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	SDI-13DOO044	Nystacort oint 15g (SDI)	\N
f5e8045c-b0bc-4f5e-96fa-4ebe763238e2	baby shampoo	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281053211900	NUNU BABY SHAMPOO 200ML	\N
a03f4dfc-85b3-43eb-b71e-e355f3d91598	desloratadine/montelukast	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3804489556310	MONTERAL 10MG/5MG 30TAB (BIOX)	\N
5296c0b1-81c0-4305-89c7-1bc6ef18e752	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944736022880	CLAFEN 100MG 6 RECTAL SUPP (ANTIBIOTIC)	\N
98d8c032-a840-49ad-b5c5-4ccda11acb5a	herbs for constipation	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906003632755	ease constio premium 10 sachet(surya herbal)	\N
e156dec8-b3f8-455e-b970-3e9d3290a00b	milk	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906003632786	OPTILACTO 30TAB (SURYA HERBAL)	\N
a6548e53-1609-41c2-b09a-502a4f027b07	Menthol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	300841220019	SAMILIN SYRUP 100ML (SDI)	\N
5337acf6-0770-4390-9100-ae8fd6dd1e69	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6269682800900	ALPHA DENT KIDS TOOTH PASTE	\N
379db7e9-ef50-49ee-8a87-6143a78162a5	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6974122727715	ZEENO-WHITE 75 ML TOOTH PASTE	\N
55225ba3-0b50-454e-917d-57efddedbac6	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6974122727722	ZEENO-ACTIVE 100ML TOOTH PASTE	\N
3efc6293-c07b-4af7-a127-d9ef5d304ac1	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6974122727708	ZENO-SENSITIVE 100ML TOOTH PASTE	\N
a38217f0-06f6-4be5-9101-0e8ec47e1142	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906003632830	ENERGEX 30CAP(SURYA HERBAL)	\N
e2744a56-b6f7-41d7-914a-c0609904af33	vitamine B12	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5065014101681	VITAMIN B12 1000 MCG (BRISTOL)	\N
775167eb-9679-4fae-9100-80f4480d523d	Cefixime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065019856	SUPRAX 100mg 30ml syrup (HIKMA)	\N
9c78ae72-1f3b-45db-bcf7-04a99b1a87cc	acetyl salcylic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8697927020055	alles 600mg effervescent tab (neutec)	\N
2629e60d-8cf7-4f11-848c-e110b1ecb786	Clopidogrel	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3582910074236	Plavix 75mg film coated tablet (sanofi)	\N
e018dda7-fb12-4537-9dea-6526ff87e0ca	dequalinium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8433042002169	Anginovag 10ml aerosol solution buccal spray (ferrer)	\N
cf0c10b0-4528-4af7-a99d-5c7b6fda1572	drotaverin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820014490583	NO-H- sha	\N
20e77188-29b6-4eed-8262-47e0234f38ce	Gentamicin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906063982067	L-GENTA 3gm eye oint(LINCOLIN)	\N
2b363a5f-b2f6-42c1-a941-1786a509f19d	herbal for scar	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6291100086894	mebo scar ointment 30g (julphar)	\N
ab1bda60-8994-4869-b9fd-8f713bed289f	terbinafine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4823002237900	Lamicon 0.25g 14 tablet (farmak)	\N
4024c930-57bb-4f9f-b0d9-c3271acda523	Glucose Saline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	107628	Dextrose 50%hypertonic 50ml vial (shahid ghazi)	\N
1ec62e72-cea6-4865-9b99-af10f48056ab	Probiotic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8013710506504	ENTERONORM PROBITIC 10VIAL ((PRO-BIO)	\N
5457eb53-10cc-4c94-8827-0bb36ee1d02f	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8470003335836	LACER toothbrush ortho (lacer)	\N
d9af8a30-de89-4696-9e7f-883f864cbd0c	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201379695	STELLA FACE WSH GEL FOR NORMAL TO DRY SKIN 150ML	\N
7b6dbfdc-f456-4a51-849f-2423f49f5239	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006201379664	STELLA SUNSCREEN CREAM SPF50+FOR OILY SKIN 50ML	\N
9ab59dcc-f063-4258-80e4-210599c9ec4b	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8013710509963	META RICH 125ML SYRUP (EBIZA PHARMA)	\N
b0f58842-f71e-47e9-99f5-4ecf476184f7	iron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2500308710208	Nexiferr 30 Capsule - Lilyassa	\N
0c294962-238d-4523-ba26-08a96066be6c	cranberry	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2500308710062	UROAID 120GM LEMON FLAVOR - LILYASSA	\N
2b670d2a-a74c-40a9-9703-20f1e060bd32	mesalazine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9504000087005	AWASALAZIN-SR500MG(AWAMEDICA)	\N
17054c48-41e1-4b1a-8e89-f2c8b63e2252	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8033219751724	Fulcin 500mg -10tab (DESMA)	\N
0ac63997-1e50-4387-93d5-31d5895d8f76	indapamide + perindopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8902297032042	tricardia 5/10/2.5 mg tab (saga)	\N
b90c6e06-308c-4127-9678-94170abfd43e	indapamide + perindopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8902297032035	tricardia 5/5/1.25 mg tab(saga)	\N
deeb6435-15c4-4586-91ee-73e10474d6f0	indapamide + perindopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8902297032059	tricardia 10/10/2.5 mg tab(saga_	\N
85bba9b8-7a1b-4001-a0bf-4e54cf532524	vitamin E	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5065014101346	VITAMIN E 400IU 30 SOFT GEL(BRISTOL)	\N
b2b881bb-f8c1-4b58-87b1-07b04104e60f	sodium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8016887000325	nasal spray baby 20ml (otosan)	\N
6642597f-394a-4c69-ae27-7d0d60595db7	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	806812803668	SILVER CARE-P SPRAY 125ML (RES)	\N
207a0b3a-4d6d-431c-8f38-9d972e02a324	tropicamide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680199036480	midax 1% 10ml eye drop (word medicine )	\N
9046e796-784f-460e-8f17-8546f56a32af	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8437014389456	BABE PEDIATRIC FACIAL BALM 3 6 9 50ML CREAM(BABE)	\N
62450d78-1b3b-49fc-b914-440b90569ecd	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5907650226758	profert 60 tablet (pharmacy)	\N
0834b675-32de-464c-ae23-774f256282b7	magnesium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260122410781	Magnesium AIWA 375mg (T&D)	\N
f4d7c607-f94b-4d8a-8673-c3de986bf6e1	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060409582663	NUTRIGEN D-NEO 400IU 20ML (NUTRIGEN)	\N
391af099-18af-47ae-a7f6-4803feb98385	dexamethasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123042	DEXAMETHASON SODIUM PHOSPHATE AMP(VINCERA LIFE)	\N
30449e13-08d7-4c8d-9648-20b79f543e78	cetrizine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820022241962	ALERGOLIK 5MG 30TAB (LEKHIM)	\N
f461c3d5-f4a3-4d14-b265-362d32916168	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8013710510525	MULTI POWER 60GUMMIEDS (RMP PHARMA)	\N
536730a8-7fa2-43b4-a4d0-d0952fe73dcb	Ketotifen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	300991040093	SAMATIFEN 1MG 30TAB (SDI)	\N
65f4c1a4-0834-46e0-8f95-96a615515a6b	Clotrimazol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904091100118	CANDIO 20G CREAM (GLENMARK)	\N
9d9c33f0-5f64-47cf-9f11-cee89d94978c	Probiotic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	2500308710154	BIOMORE 10 SACHET (LILYASSA)	\N
ef8fb085-9167-4f23-9bfa-9fcb6d04a1ae	selenium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8431081402391	TYRO-GUARD FORMULA 30CAP(BESCROP)	\N
9894fe26-6be8-4272-a38e-80cbc62a67c4	levofloxacin+orindazol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	50035107	LEVOX-OZ 250MG/500MG 10 TAB(AVON PHARMA)	\N
47776248-03f1-4d83-b674-bf4a4eef2a15	etoricoxib	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8435232367096	ETONOR 90MG 14 TAB (NORMON)	\N
ef0a6d29-4379-4b11-8512-eb2ba5bd9b82	Cefalexin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	SDI-05ABO015	CEPHALEXIN 250MG/100ML SYRUP(SDI)	\N
0a66e767-0791-4b70-a92d-85f0bdadb0e2	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4005808369881	NIVEA LIP BALM	\N
5bbf1196-4c00-4a97-b580-ea086cc627d3	Sodium Picosulfate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251161020428	Philax 15ml drop (philadelphia)	\N
c94b0e64-f087-459a-8a2d-de61eb08f14f	magnesium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680131750139	Euromag B6 30tab (Vefa)	\N
b7a9d057-e52f-4af8-96f5-20e877269ff3	sodium cromoglicate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6281263035082	Fluca eye drop (jamjoom pharma)	\N
c124010d-fdd9-4de4-b6c3-50620859787f	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	102135	S5	\N
c23b28b5-3c6d-4541-8330-c6834e2fca4a	pregabalin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875001560	pregafix 150mg tab(pioneer)	\N
292d8fc6-806f-4f37-b650-ad91f149598a	adapalene	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111952115	Adacin 15ggel (ajanta)	\N
8d6b39d8-d471-4939-93cc-d9b37fe3fb8f	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	eeee	Eye pads 50 pic (Octacare)	\N
b13c39dd-97a7-4211-82d5-6f3151c49577	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3700281704464	Topicrem mela body lithtening&Ultra-moisturizing melk	\N
e6b0fc8c-0452-47a6-9a09-67b97c61c068	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	115462	Gooral toothbrush new	\N
923e682f-6278-481d-8885-cff429e7e2ec	herbal for digestion	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3400934312908	ACTICARBINE 84TAB (ELERTE)	\N
90655acb-142c-468b-a485-7c0ff2e4c2e4	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8006432748857	SWADDLE BABY   PACIFIER MAMA	\N
1baedc29-2f23-48a2-9acc-71e16fab1f6a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8470001629906	LACER EXTRA SOFT TOOTH BRUSH	\N
1e2997dd-36b3-44c9-acce-6e87aca2df41	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8428749001225	cumlaude lab daily intimate hygiene gel 500ml	\N
928c1343-ff69-45ca-9bb7-0e89e1d09aca	progesterone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	121291	IMPLANON NXT 68MG ASLY(ORGANON)	\N
c0e4d0f2-e1b2-4a5a-9a8a-24328899b017	condom	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122076	CROWNET GOLD CONDOM	\N
6a1662c6-63ef-44dd-9e7c-8d03c7276d7e	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122085	VITAMIN SOFT CANDY 50PCS	\N
4128b5b1-4800-43f1-8369-c4a09091764b	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122209	NEBULIZER DEVICE	\N
26b64e8f-3ef2-4692-8488-9746ec60b062	baby shampoo	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6269214301509	TESKANO SENT BABY BODY SHAMPOO	\N
cd6f23b4-c658-4fac-86f3-3d77f1a89623	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5906395837069	ATOPIS INTENSIVE CREAM 100ML (NOVA CLEAR)	\N
5572d1e0-5ba4-407b-a5ee-4ea5fb122d50	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5900779383821	ATOPS NAPPY CREAM 50ML (NOVACLEAR)	\N
a0707694-6288-4a4b-9bd0-c85adccacb28	Meloxicam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699569010333	ZELOXIM 15MG 10TAB (BILIM)	\N
e10e3da3-8330-466d-8809-705b53f21106	Metoprolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901117244078	METOLAR 5ML 5 AMP (CIPLA)	\N
62aea513-d44d-476f-b7b3-ceacbe71185a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6970485848272	ZENOMED TENDER SOFT TOOTH BRUSH	\N
4666d732-f5e5-404e-b3c3-ee257c885b5a	Clonazepam	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4260095689733	RIVOTRIL 0.5MG 50TAB (CHEPLA PHARM)	\N
cb62f6c5-c547-44b6-9889-725b210864ce	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269770263	CICAPRO LIPS 15ML (ISIS PHARM)	\N
cd67c8d0-88b7-4035-8705-a9e4f07e824b	mitrazapine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5035559003207	MIRTAZAPINE 30MG 28 TAB(MANX HEALTH CARE)	\N
84f25598-bab2-4f84-9673-18bc12124385	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5906720537312	DICLOFENAC SODIUM 75MG 3ML 10AMP (VITAPOL)	\N
f4a7847f-6cdb-4c0f-82e9-37762eba470e	glycerin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6211661027624	GLYCERIN EMESSA 5 SUPP (EMESSA)	\N
6d984bdb-5f62-47e1-9d91-d6110a833c2c	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6906564565648	BABY WATERPROOF EAR STICKER 30PCS (PIPAL TREE)	\N
6918cfd2-e5e5-45a3-be02-5470863e52ed	dexamethasone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221508171922	DEXAMETHASONE-MUP 8MG/2ML 5 AMP (MUP)	\N
058eaa05-38cb-4100-b2f0-883cd9e608b9	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269771062	ISIS PHARMA UV BLOCK 50+ LIGHT TINTED 40ML	\N
7abcc342-0f36-494a-8ae2-2ee61fc8859b	metronidazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251065032091	NIDAZOL 200mg 100ml suspension (HIKMA)	\N
684bc05c-eb43-416d-b836-80fef8adf6aa	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	80096123813129	STELLA 50SPF SUNSCREEN FOR DRY SKIN REFLORA	\N
b7131ceb-94b8-4411-af35-a13b17b41003	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	80096123813120	STELLA 50 SPF SUNSCREEN FOR OILY SKIN REFLORA	\N
ba4cdf01-799d-468b-ab53-9cc27778a30f	Estradiol+Northisterone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251605000870	Trisequens coated tab (novo nordisk)	\N
c51c4266-4d43-4c40-8d50-d1a3b9e9b5f3	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699570570062	a-ferin 100ml pediatric syrup (turkey)	\N
6ffacea2-2ce1-4e6f-ab42-0e97b643edd0	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269770508	UVEBLOCK 50+ DRY TOUCH ULTRA FLUIDSUN BLOCK 40ML (ISIS)	\N
cea4af33-fdc1-4ecb-8635-1d0e6d6dd418	Menthol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8055748842056	ANUVASIN 75ML HEMORRHOEDAL CREAM (PJ PHARMA)	\N
eee80c21-8f01-4e8f-8d4c-c6fe2c241a7a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8681823005100	Silky KISS long night condom	\N
320ed974-9fe6-431c-b959-743ee01682da	condom	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9556564339007	condom carex (powdershot delay)	\N
234d53d4-4fd5-4e4b-bf25-63506b45f251	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8681823005124	SILKY KISS MAXIMUM CONDOM	\N
4f0c3fbf-fc23-4c32-a5f4-cdabb7185b22	Spironolactone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213014051843	SPIRDACTON 50MG 20TAB (ULTRA-MEDICA)	\N
63360bc9-1854-4127-8355-95818e672185	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904187888753	AVODOL 1000MG 10TAB(AVO CARE)	\N
a6678e4b-e64f-49cd-b2b5-bcabba228671	ondansetron	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6251875001614	NO-VOMIT 8TABLET (PIONEER)	\N
ce5d4795-2c3e-4e98-881d-9feb3ebc021f	SHAMPOO	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200415201169	Anivacene for man shampoo( fortifying&energizing)	\N
0902a57e-a37a-4baa-8964-b94d8e4b3af1	SHAMPOO	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200415201176	Anivacene for women (fortifying &energizing)shampoo	\N
4a46914a-fc92-4545-91c0-407a9dee6915	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5903968145514	LEVEREN 60TAB (PHARMACY LAB )	\N
c5878731-3ee7-4896-9c08-92ea5a76bd41	leracanidipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5391519923986	ZANIDIP 10MG 28 TAB (RECORDATI)	\N
11069278-30a0-4a42-8d08-f80e4921fab7	Paracetamol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032230201	cetal 100mg/ml oral drop (epico) misr	\N
622e3b4d-1e26-474e-ad58-e98649231aa4	Lactulose	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5060214560764	ACTON lactulose 3.3g/5ml (UK)	\N
c2cdd2e5-3d1e-49a6-9df3-594ad46a6eef	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4009932924855	Active-Meno 30tablet (doppel herz)	\N
db0e14a6-bfda-461c-ad98-74230ef0219a	ETODOLAK	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699578090883	Esodax tab 400mg (Biofarma)	\N
50522db5-9f78-4e85-b411-17f6f946acbd	empagliflozin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6213019221876	Diacolin 25/5mg 30 Tab (Ultra Medica)	\N
737656d5-73b9-4c62-91eb-7d82d29531e8	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269771109	Secalia Face Cream - 40ml (ISISPHARMA)	\N
019be19c-91e4-4945-9c68-cb3490607566	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8017331064092	biorepair advanced intensive night 75ml tooth paste	\N
dc8bc661-84b5-4d5c-90d9-d725accd6141	AZATHIOPRINE	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8013710510792	Prodase Cap - EBIZA Pharma	\N
c2db9fdc-89a8-4632-8ae6-8878da3c3624	glucosamine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8013710510785	COMB BONE SACHETS	\N
45c8e0f4-9475-4dbe-bf8d-8e6d73724f21	inositol + acide flique	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5903293785386	LA FERT X 30 SACHETS (PHARMACY LAB)	\N
020d027a-4b05-42bc-a0c6-50e8c4ea190e	xylometazoline	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8904398601660	XYLOSANS 0.10% 10ML ADULT NASAL DROP  (MARKSANS)	\N
bbd8352e-3308-4296-915b-8c9efa725a5a	ANTI MARK	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3700281704730	TOPICREM Mela cream 40ml	\N
db303bd3-2236-4699-be12-a49233df257a	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5903794148789	B-MAG 30TAB (PHARMACY)	\N
e6edd548-d80d-479d-91a7-66f4376f9fd7	vitamins B1,B6,B12	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5907650226864	Ginkgo Biloba tablet (PHARMACY)	\N
eed76e04-7be0-4da6-b0fa-97e724303ce5	CA+D3+K2	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944708138977	VITAMIN D3+K2 30 CHEWABLE TAB (BIOSUNLINE)	\N
2071756c-6d9a-4356-8d87-936c64bbb15c	vaginal antiseptic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8428749884309	Ovulos CLX OVULOS VAGINALES (CUMLAUDE LAB)	\N
7cf52c69-8d39-4fb6-b2b1-2dad83b69be2	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120999	NEOPRENE HINGED KNEE BRACE	\N
49ea93fa-a341-4cdb-9e7f-a7b47267aede	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	710535162073	TOOTHBRUSH SOFT (969)	\N
e96e1c75-12de-4549-b3c2-3b8585a72225	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	122322	TRACTORS FOR CERVICAL SPINE	\N
055bc574-4efb-4820-b5f6-d6a7fb934f8f	HAIR PRODUCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200415201244	ANIVACENE HAIR TONIC FOR WOMEN LOTION	\N
98d7ace3-9052-4d51-b3ec-f5c24e860eab	tooth paste	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6269682800450	ALPHA DENT KIDS TOOTH PASTE STRAWBERY	\N
e4d9b160-c18d-4e44-94d1-12b26182db5e	Aciclovir	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	-06434254	ACICLOVIR 400MG  35TAB(ARISTO)	\N
e75a1c5f-ea93-48b6-8ad4-a9579dea1909	DHEA	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5903794148611	DHEA 50mg Tab - Pharmacy	\N
4014bd35-aeba-439e-8023-1c0d82017b27	gliseril trinitrate	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	000	PERLINGANIT 10mg/10ml ampule (german)	\N
36ef6a55-f536-416e-a783-8fa5fab6a0fb	Dextrose sodium chloride 500ml (markasans)	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221094010421	ORS 10SACHETS (PHARO PHARMA)	\N
5ff8044e-b8db-4234-ae95-897468c956a8	Hydroxyprogesterone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8608808141462	Progestron Depo 250mg ampul (Galenika)	\N
80b373aa-1fc0-4f14-8ec2-d228a5bbb9b3	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	117	wrist splint (navid)	\N
81cc29b2-4cae-42d5-9aeb-037fb2a69ab1	Procyclidine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5290931037496	Procyclidine Tab 5mg (Medochemie)*	\N
ada08f48-8c24-47db-bfbe-ab9c20104bd8	calcium&vitamin D	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543714611	Vitamin D3 gummies adult (VITALAB)	\N
be1c2af8-d43e-46e0-aff0-e64b5849867d	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	123418	PHARMED cooling Mouthwash 400ml	\N
c8a5b5d7-f12a-4c76-aabe-771d08c949d3	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3401396191032	Unitone 4 White  CREM  (ISIS PHARMA)	\N
5fab4b82-572d-4a02-8f95-9f5c1a68b164	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269770515	UVEBLOCK 50+DRY TOUCH LIGHT ULTRA FLUID TINTED 40ML (ISIS)	\N
251c74d5-0b22-4ddb-8f18-0ed81b3c9177	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3401320283277	Vitiskin hydrogel 50ml (Isispharma)	\N
0d263b84-053c-4ef3-9c1b-400c80a0fcf1	HAIR PRODUCT	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5200415201275	ANIVACENE HAIR TONIC FOR MEN LOTION	\N
74c35ed5-56bf-46fc-8b11-6ed86297dcae	Diclofenac Sodium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	7640153080653	Olfen 50Mg Tablet (acino-switzerland)*	\N
154ee092-efea-4a74-a814-f6d6822d3395	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	109785	growmed-Andro (Shepard with wire)	\N
abbfbdb8-8132-4d8b-b66c-e5efe02465f4	permethrin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8681116613067	permethrin 2.5%cream 30ml (alpha pharma)	\N
6a9f0a91-f193-4862-aa7d-675548f49a6e	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120272	m3tar eivl	\N
9ec280b8-7ecf-46a5-8e95-9b8558fc2dd3	condom	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	115109	Condom With Catheter (Condom Naxosh)	\N
df6b0ce4-4954-4156-bfff-f767ce3bd275	zinc	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5903794148758	ZINC 50MG 60TAB (PHARMACY)	\N
ef4005e5-91ef-4571-91e2-bb9f087b6ab6	D3	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253876285	duo rise d3+k2	\N
667de27f-2847-43c7-ba3c-e1487af7365c	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4820253876315	PROMENT PLUS SYRUP 200ML	\N
e2a624e2-3a31-415d-a65e-1b58aec7e62c	progesterone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683280337299	NEXPLANON 68mg implant MSD	\N
27916fff-14e2-4193-8ce7-40a8b085cf0e	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	1111	EPIDURAL SET	\N
103645e5-dd20-4551-a163-162064f73d5e	hydralazin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8428255226402	Hydrapres 50mg 30 tablets (rubio)	\N
2271633c-26ac-4b65-aefb-980c67bde255	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3282770204667	Avene Cicalfate + Repairing Cream 40ml	\N
c61520b4-6825-4335-88f6-19fc5dafffd1	SHAMPOO	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3504105035778	Gentle cleansing Gel (Muatela)	\N
6e5c080f-70f2-4f5d-b436-4521ce26647a	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	10627843349140	AWEZA ANION 7 PADS	\N
31ce5e3a-f94b-4fe8-bc9b-a895e85fcbe8	allopurinol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100567	Zyloric 300mg tablet (aspen)	\N
624a82e4-b280-4762-a6bf-295636285649	sodium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683229235655	SEA WATER 30ML SOLUTION NASAL SPRAY(AVO CARE)	\N
df99a187-681d-4d20-bf7f-97a5c90e94a8	sodium chloride	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8683229235648	SEA WATER ISOTONIC SOLUTION CHILD NASAL SPRAY(AVO CARE)	\N
4fffdf2b-19f3-475e-b0d2-6991bdcf3dd5	Ketotifen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	4810201003047	ketotifen 1mg 30tab (joint stock company)	\N
b73fa6ef-0235-4304-9735-518a4229576e	ANTI MARK	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269770386	NEOTONE BODY 100ML CREAM (ISISPHARMA)	\N
c39ab687-5693-4edd-8792-aad009446226	herbal for colic	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9120005550490	eucarbon 30tablet (f.trenka)	\N
bd4c025b-c22c-4994-8d26-dbd4e23aa8a2	cefepime	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6285147001576	protec 1g vial (tabuk)	\N
f3e262ea-2a5f-4f05-a8c6-1f3f5f1feb9b	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6971764950839	MAGIC LIP BALM (KALIYA BEAUTY)	\N
59f18c18-6da1-4913-ade0-a47b24ba6ac9	magnisum+almnium	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101096	Rennie tablet (BAYER)	\N
8a3e242c-b615-4371-b6a3-a23e0a8c53d9	Lisnopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111572115	Lisnop-10mm tab (Ajanta)	\N
2d4bd0ba-2dd0-4f73-9a27-03894057a645	Fluoxetine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	9008732007602	Fluoxetine 20mg 28 tablets (GEROT)*	\N
e9bf1876-1779-46b2-ab76-065d33ce1b02	Dydrogestrone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8002660030214	DUPHASTON 10MG TABLET (aabbott)	\N
01d559e0-c956-45f6-8cc8-a29c1003380f	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	120765	lastic para	\N
834ce873-342c-463c-941f-13a560733b04	Uveblook	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3031500311607	UVEBLOCK 50spf invisibile fluid (ISIS PHARMA)	\N
af4ea34c-1c6c-4212-8a34-1538cc198d77	sun block	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3401575243675	NEOTONE RADIANCE SPF 50+ CREAM 30ML (ISIS PHARMA)	\N
1058925f-3755-4133-8c1f-691c46202d22	Rosuvastatin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5298001810079	ROSUVANOX 20MG 30TAB (MEDICARE)	\N
625b13b7-be91-4b72-b683-7361db32c949	zinc oxide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269771093	Secalia ATO Balm Gel /ISIS PHARMA	\N
b9669547-2b8a-411f-baf6-3d9816cf20f2	Vitamin C	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8016887000301	IMMUNIX 3 CHILDREN 150ML (OTOSAN)	\N
bc4a816c-15fe-4ab9-b144-888ebf975e50	Propranolol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032102232	PROLOL 10MG 30TAB (EIPICO)	\N
a83714e3-0dba-4b7d-a2d3-5c55ea45cbc1	Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5944736015912	ALMACOR 5MG 30TAB (ANTIBIOTICS)	\N
0c737c87-70d5-45cc-986c-0ede4438183f	collagen	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	016185129009	NEOCELL COLLAGEN CAPSULE (IGEN)	\N
3dbfee09-1265-48bc-97ce-31e8b5411e70	phenobarbital	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6260113730308	Phenobarbital 15mg 100tab (pars darou)	\N
ee18aa09-e384-40e3-bb8a-37b539da3044	Lisnopril	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8901111570111	lisnop 5mg tablet (ajanta)	\N
d35f75a9-c186-4996-aebf-59da0ff7efa1	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	uuu	urine bag	\N
7b0999f0-23d9-44ed-9f28-97b69c880444	Levofloxacin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699680090023	ILFLOX 750MG 7 TAB (ILKO)	\N
cbe0f465-2a8e-4c11-b4fb-cdd2d6a9b3c2	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6253810390616	mero cream 30g (awtad  cosmetic)	\N
6513dc6f-c9eb-4d37-82d9-8fb246bfcc8e	Prednisolone	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6221032312167	EPIZOLONE-DEPOT 80MG /2ML (EIPICO)	\N
a0d0ef10-39a7-4d2d-8644-8f5924db75c2	minoxidil	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	80069123812974	STELLA HAIR GROW SPRAY 60ML (STELLA)	\N
c60294bb-24ce-434b-b05a-f3bc521e3dab	allopurinol	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	6091403201594	ZYLORIC 100MG TABLET 100TAB (ASPEN)	\N
64b1f995-87d5-4a1a-9c1d-91c65cca1503	goserelin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5000455018204	zoladex 3.6mg inj. (astrazeneca)	\N
2889bd45-5039-4cbd-9997-8d67f2bec0eb	herbal for calming	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8431081402261	MIGRANIX 30CAP (BESCORP HEALTH)	\N
6ec170bb-99a5-42b1-a854-a695acffd7ea	Gliclazide	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3594452600521	DIAMICRON MR 60mg tablet (SERVIER France)	\N
195fb39b-e80a-40dd-b5c4-9a740c262b95	Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8608808147464	AMIPIN 5mg tablet(bioactive T)	\N
22c04bda-da15-4ca7-9b41-850afaaa97d2	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	103757	clensk	\N
72071836-aacf-4ceb-ab66-14c478a362da	iodine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680525625067	alle batiqonix povidon spray 4% (turkey)	\N
3bc00bfd-75c2-4977-b5f5-b84d49baa4bb	4048846000781	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	113413	DAST KESH JUT	\N
8f5326ef-b1e6-4b5b-945a-7284280f3f6b	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	115186	NASAL O2 CANULA/P	\N
38b48759-e57b-446b-9190-3a2c59a7dbc2	Collar naw sayara	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	19971997	COLLAR NAW SAYARA	\N
d805f649-a5f0-43c2-9860-0937aaf44e41	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	116712	chofen kids brush	\N
a8ae5977-f7fa-4c29-b4f8-ac0abe603f14	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	5404020012428	vigryl xit	\N
a6159e0e-88ec-4827-84f1-cc82080eaba8	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101531	pharmacy bag wasat	\N
5d46fa9a-bf36-4088-b9c5-b9b95b68c558	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	1002	THORACO Lumbo sacral	\N
bba264b9-d212-4ac4-b4dd-ddb77790ac42	Estradiol+Norgestrel	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	100433	PROGYLUTON Tablet (BAYER)	\N
e645ab93-3aeb-4b2d-8fad-7e82e3eb2435	pregnancy test	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	101146	Mamma Perfet PT TEST	\N
792c545b-7820-4c73-ab83-9005bc77d2c8	CLEANCER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269771390	TEEN DERM GEL SENSITIVE 250ML FACE WASH (ISIS PHARM)	\N
eb6a9cfe-92e7-4cf8-8ff4-7f26e77ee22b	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3401397588794	SENSYLIA 24H CREAM40ML (ISISPHARMA)	\N
cfe1281b-a9d2-4a4c-a041-97fb1424933c	urea	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3401399521621	urelia 10 (isispharma)	\N
d2c86452-f890-4340-b4e2-eb0206b5d98c	herbal for scar	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8056893390768	optiscar silicone scar gel(italy)	\N
029c5e3b-8a3e-405a-bc44-b187d0647328	isotretinoin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	301870394368	RETIN-A soap(cilag)	\N
c3efafd3-7ce2-4afe-ba01-318fe2193dc9	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269770126	SENSYLIA 24H LEGERE 40ML CREAM (ISIS PHARMA)	\N
a21f094b-a334-47ad-9152-264bf0edeb8c	HCG	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8906166111289	HCGCAN 5000 IU VIAL (AMERICAN REMEDIES)	\N
5ffa683a-cd89-4601-afa3-92beafba1f5c	multivitamin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8684543715625	O.R.S 10SACHET (BARFA PHARMA)	\N
e07b57d0-3975-4cd9-8214-90e2daaff0cc	Trimethoprim+Sulfamethoxazole	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8699717700055	Trimoks 240mg/5ml 100ml syrup(atabay)	\N
6ba1cd24-4f46-4295-9483-736694b1d492	skin product	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	3760269770942	Teen derm A.Z 30ml (Isis pharma)	\N
288e7ed1-a7ac-4137-9d5c-ba5d4c131024	azelaic acid	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	109248	Skinoren 20% cream (leo)	\N
14cfa699-fb56-40ce-aaa2-688b22fb4ad7	MOISTURIZER	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8680525625135	MENA CORN SOLUTION 10ML	\N
c1bd692a-1cd3-4ba1-8679-c71aeae8f754	biotin	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8682851130369	BIOSAR EYE BROW AND LASH SDERUM	\N
01fbe911-18aa-46ba-a37a-1ae6f6262f5b	Amlodipine	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	8608808147471	AMIPIN 10mg tablet (bioactiveT)	\N
c453573d-1a86-438c-bfef-03c91af16dc0	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	106949	daftar	\N
6d3d3849-b256-4774-a211-aeeab49561de	medical supply	0.00	2	2026-11-04 13:52:55.322142+03	2026-11-07 09:41:36.96621+03	\N	115110	FEEDING TUBE (NG TUBE)	\N
\.


--
-- Data for Name: purchase_order_lines; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.purchase_order_lines (id, purchase_order_id, item_id, sku, barcode, item_name, trade_name, quantity, request_count, is_received) FROM stdin;
37bb025d-390a-4ef9-8c3e-104589c2e75c	ae5016c4-a58b-4423-a104-bb5bda10631e	ffa8dec4-5734-416d-b7f9-f2dfb0d2fa59	3664798021899	3664798021899	Valproic acid	Depakine Tab 500mg (Sanofi) France	45.00	1	f
fff99154-5a84-49bf-a1a5-2b8b271cd22d	8587488c-e5c1-41f7-9ded-0ba0a7de09b2	fd0faefd-e2bb-44a1-80df-69a919df01f3	6251106808104	6251106808104	Tamsulosin Hydrochloride	TERUFLU 0.4MG 30TAB (PHARMA INTERNATIONAL)	1.00	1	f
8995fdad-4a92-4ccb-aaf9-0c1321680ac1	440b4c3b-e46c-4169-973b-8b0d23cc00d0	dd5513d7-d4ee-4927-a580-c103d0165bc1	123188	123188	alprazolam	XANISED 1MG 100TAB (SOBHAN DAROU)	1.00	1	f
10bca41a-89c7-4b1d-9a56-986a511904bc	0c6f79c3-6830-4683-a566-a45b9fcc2b26	fc7d746a-ed47-49da-8cc7-3edd3215e45f	123324	123324	empagliflozin	EMEL 25/5 MG TAB (HELIX)	2.00	1	f
9a0231be-944a-4874-bee4-5858c4ba9d6a	0c6f79c3-6830-4683-a566-a45b9fcc2b26	dc9230e5-b424-4f2c-9171-349cb9ea40ac	123592	123592	herbal for calming	HEMA GEL PROCTO 10 SUPP(VIT PHARMA)	1.00	1	f
082079e7-61ba-4e53-bbd9-78d3e64b1b07	0c6f79c3-6830-4683-a566-a45b9fcc2b26	6fdfaa5f-6545-4cb8-a4b5-cf8aa0da02b8	151516	151516	medical supply	art-cast fiberglass 5	1.00	1	f
00294e28-377d-4918-b1d2-62d1ff6dc133	7757e95a-a2b8-48ff-9e3e-5ee8aa6b3bb3	be105a6c-7ed8-4fe7-a8d7-4f1fb265285d	2500308710130	2500308710130	Fertility	Ovasitol Plus 30 Sachet - Lilyassa	5.00	1	t
82cb2e2c-3e46-43db-a6d9-c142e9b1154d	7757e95a-a2b8-48ff-9e3e-5ee8aa6b3bb3	ffa8dec4-5734-416d-b7f9-f2dfb0d2fa59	3664798021899	3664798021899	Valproic acid	Depakine Tab 500mg (Sanofi) France	10.00	1	t
fb73d27b-10cb-4e2c-9328-f936c49ef540	58cd7d80-4571-4bd6-89b5-cb7be81be57b	fc7d746a-ed47-49da-8cc7-3edd3215e45f	123324	123324	empagliflozin	EMEL 25/5 MG TAB (HELIX)	1.00	1	t
a2e6ad9d-03d6-488e-9db3-eaf5d4ef253e	58cd7d80-4571-4bd6-89b5-cb7be81be57b	d59bb045-1e3a-419f-93ad-15725dcd8328	8906122281094	8906122281094	montelukast+levocetrizin	AIRWELL 14 TABLETS(FITWEL)	25.00	1	t
35a696d8-13ad-4b93-8284-cfc3e3e69f42	d8faf823-eac9-4a80-b8a2-bed21af6ba15	e16d3ecd-3284-49a8-bd9c-4caaf819c18f	121540	121540	fusidic acid	SODIUM FUSIDATE 15G OINT (DIJLA PHARMA )	1.00	1	t
8ccbb77d-7875-4171-9099-72466c4564d6	b471617a-2d3b-4365-8ca6-aa243f0bb5fa	fff3063e-48aa-45c5-b3e2-337d6eea529e	3504105024932	3504105024932	medical supply	Vtamin Barrier Cream enfant 100ml  (Mustela)	1.00	1	t
46a8dc93-2802-45bf-9499-ba920bdf68a9	01f61c24-3a72-41e9-8b3b-dd049d1aab60	5c8a6f77-a3de-490b-8eb9-c7616842c24f	5061003690563	5061003690563	Pregabalin , Methylcobalamin and Etoricoxib	NEUROXIB TAB(AANYA )	1.00	1	t
8e08dc87-f81c-41be-9115-6bcfdba21954	ac9ecb5e-174e-4be2-b11c-a72b357bfa20	fff3063e-48aa-45c5-b3e2-337d6eea529e	3504105024932	3504105024932	medical supply	Vtamin Barrier Cream enfant 100ml  (Mustela)	1.00	1	t
9e2f20ad-cd30-4494-8657-11a72228add7	2262bc6f-91de-424e-9119-a566473c7f15	dff39a72-1c7f-4d1f-8306-8ef65c345493	8435232356649	8435232356649	Amoxicillin+clavulanate	CLAVUNOR 875MG/125MG 10TAB (NORMON)	1.00	1	t
7f137bfa-4b88-467e-9a7b-1f43727a02d6	2262bc6f-91de-424e-9119-a566473c7f15	e1dcc980-03c0-4967-87b2-fb217ca504f0	121765	121765	LACOSAMIDE	LAXIMIDE 100MG 28 TAB (DAVIS)	1.00	1	t
68fbac72-2459-45e2-96b3-e6ebb20f4ab2	2262bc6f-91de-424e-9119-a566473c7f15	fdf054b6-e283-46a5-904a-540c2d47bc1b	6281263095352	6281263095352	Mometasone	elica cream 30g 0.1% w/w (jamjoom pharma)	1.00	1	t
0826636e-12b8-4e07-a179-62f6a2c159d0	5f33f57f-2b24-4f5c-975e-010903a44fd3	fff3063e-48aa-45c5-b3e2-337d6eea529e	3504105024932	3504105024932	medical supply	Vtamin Barrier Cream enfant 100ml  (Mustela)	1.00	1	t
\.


--
-- Data for Name: purchase_orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.purchase_orders (id, series, supplier_id, supplier_name, supplier_contact, notes, line_count, created_by, created_at, supplier_address, po_sequence, status, receipt_image_url, source_receipt_no) FROM stdin;
ae5016c4-a58b-4423-a104-bb5bda10631e	PO	789a62ae-9b7c-4f7d-bd27-1a1d4ec01718	abdulla mylan mandub	\N	\N	1	f2292402-cc74-4126-9627-99ef1fbd14ca	2026-11-07 06:44:36.102+03	\N	1	PENDING	\N	\N
8587488c-e5c1-41f7-9ded-0ba0a7de09b2	PO	763085e5-21a2-40a2-a41f-d1342783882f	Accord Healthcare	\N	\N	1	f2292402-cc74-4126-9627-99ef1fbd14ca	2026-11-07 06:44:39.117+03	\N	2	PENDING	\N	\N
440b4c3b-e46c-4169-973b-8b0d23cc00d0	PO	763085e5-21a2-40a2-a41f-d1342783882f	Accord Healthcare	\N	\N	1	f2292402-cc74-4126-9627-99ef1fbd14ca	2026-11-07 06:48:38.927+03	\N	3	PENDING	\N	\N
0c6f79c3-6830-4683-a566-a45b9fcc2b26	PO	83418f53-8593-4f8c-9fe1-8f2fb65d610a	ACTIVE REMEDY COMPANY	\N	\N	3	f2292402-cc74-4126-9627-99ef1fbd14ca	2026-11-07 06:49:01.914+03	\N	4	PENDING	\N	\N
7757e95a-a2b8-48ff-9e3e-5ee8aa6b3bb3	PO	d062a7a9-87b4-4360-a063-3504e74489e8	HAMRIN DRUG STORE DINAR	\N	\N	2	f2292402-cc74-4126-9627-99ef1fbd14ca	2026-11-07 13:47:15.666+03	\N	8	COMPLETED	/uploads/receipts/1794134406364-969d7e533a81.png	\N
58cd7d80-4571-4bd6-89b5-cb7be81be57b	PO	6dd4e96d-717e-4d03-af15-9fd001f49c88	A.M.A KOGAY AHMAD	\N	\N	2	f2292402-cc74-4126-9627-99ef1fbd14ca	2026-11-07 12:33:59.874+03	\N	7	COMPLETED	/uploads/receipts/1794134807073-59e97f443ebc.jpeg	\N
d8faf823-eac9-4a80-b8a2-bed21af6ba15	PO	685b69b0-5fc1-42e6-8d6c-029a542d1393	brand pharma company	\N	\N	1	f2292402-cc74-4126-9627-99ef1fbd14ca	2026-11-07 08:58:48.858+03	\N	6	COMPLETED	\N	\N
b471617a-2d3b-4365-8ca6-aa243f0bb5fa	PO	9b188fbb-9f04-4d1b-8e28-7d386c11e3b2	hamren	07701234567	sdfghjkkjhgfzghjlkjhgfdfjkkjhgf	1	f2292402-cc74-4126-9627-99ef1fbd14ca	2026-11-10 13:51:14.359+03	kalar	9	COMPLETED	/uploads/receipts/1794318776177-79319d5db49da288.png	141414
01f61c24-3a72-41e9-8b3b-dd049d1aab60	PO	789a62ae-9b7c-4f7d-bd27-1a1d4ec01718	abdulla mylan mandub	\N	\N	1	f2292402-cc74-4126-9627-99ef1fbd14ca	2026-11-11 08:44:41.564+03	\N	11	COMPLETED	\N	\N
ac9ecb5e-174e-4be2-b11c-a72b357bfa20	PO	6dd4e96d-717e-4d03-af15-9fd001f49c88	A.M.A KOGAY AHMAD	\N	\N	1	f2292402-cc74-4126-9627-99ef1fbd14ca	2026-11-11 08:44:40.45+03	\N	10	COMPLETED	\N	\N
2262bc6f-91de-424e-9119-a566473c7f15	PO	1ac3332c-2add-4f74-b641-4f678110eb40	BAHARI KAR	\N	\N	3	f2292402-cc74-4126-9627-99ef1fbd14ca	2026-11-07 08:42:05.757+03	\N	5	COMPLETED	\N	\N
5f33f57f-2b24-4f5c-975e-010903a44fd3	PO	6dd4e96d-717e-4d03-af15-9fd001f49c88	A.M.A KOGAY AHMAD	\N	\N	1	f2292402-cc74-4126-9627-99ef1fbd14ca	2026-11-15 08:55:16.777+03	\N	12	COMPLETED	/uploads/receipts/1794733199816-c4f436401f24362f.png	\N
\.


--
-- Data for Name: purchase_requests; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.purchase_requests (id, product_id, quantity, notes, status, requested_by, purchase_order_id, version, created_at, updated_at) FROM stdin;
522f40f1-4be5-4870-b40b-0142f99648a1	ffa8dec4-5734-416d-b7f9-f2dfb0d2fa59	45.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	ae5016c4-a58b-4423-a104-bb5bda10631e	2	2026-11-07 09:36:54.890227+03	2026-11-07 06:44:36.144+03
09ddfc51-a1dc-469c-ad73-90ddc8661138	fd0faefd-e2bb-44a1-80df-69a919df01f3	1.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	8587488c-e5c1-41f7-9ded-0ba0a7de09b2	2	2026-11-07 09:36:53.487095+03	2026-11-07 06:44:39.141+03
b6ad4c89-04f7-46f8-b7db-6babd32d2451	dd5513d7-d4ee-4927-a580-c103d0165bc1	1.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	440b4c3b-e46c-4169-973b-8b0d23cc00d0	2	2026-11-07 09:36:52.037903+03	2026-11-07 06:48:38.934+03
d1904f5e-a274-4d5b-80e1-0f19d3d5ecf6	6fdfaa5f-6545-4cb8-a4b5-cf8aa0da02b8	1.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	0c6f79c3-6830-4683-a566-a45b9fcc2b26	2	2026-11-05 10:32:13.59581+03	2026-11-07 06:49:01.921+03
50c3c765-7cf5-4a05-b12f-73e2539b7760	fc7d746a-ed47-49da-8cc7-3edd3215e45f	2.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	0c6f79c3-6830-4683-a566-a45b9fcc2b26	2	2026-11-07 09:36:49.067604+03	2026-11-07 06:49:01.921+03
42234954-e62d-41e4-b704-12cc195cda5f	dc9230e5-b424-4f2c-9171-349cb9ea40ac	1.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	0c6f79c3-6830-4683-a566-a45b9fcc2b26	2	2026-11-07 09:36:50.746932+03	2026-11-07 06:49:01.921+03
866622dd-ebfe-45d0-a843-738058c701af	fbae52e0-59f4-4f32-95f5-b32b15a938d8	1.00	\N	Cancelled	f2292402-cc74-4126-9627-99ef1fbd14ca	\N	2	2026-11-07 10:49:33.469418+03	2026-11-07 07:49:44.862+03
8b5dc819-707d-408d-b6c2-4e5c6b630ecb	fdf054b6-e283-46a5-904a-540c2d47bc1b	1.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	2262bc6f-91de-424e-9119-a566473c7f15	2	2026-11-07 10:49:32.374438+03	2026-11-07 08:42:05.772+03
d0fb4132-df5e-4fce-8296-6f0936e4cecc	dff39a72-1c7f-4d1f-8306-8ef65c345493	1.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	2262bc6f-91de-424e-9119-a566473c7f15	2	2026-11-07 11:31:00.847625+03	2026-11-07 08:42:05.772+03
f7048f53-1695-4188-840a-52d40099d927	e1dcc980-03c0-4967-87b2-fb217ca504f0	1.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	2262bc6f-91de-424e-9119-a566473c7f15	2	2026-11-07 11:31:02.825326+03	2026-11-07 08:42:05.772+03
7273be24-65c8-4658-9165-46b8c2ed6700	e16d3ecd-3284-49a8-bd9c-4caaf819c18f	1.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	d8faf823-eac9-4a80-b8a2-bed21af6ba15	2	2026-11-07 11:31:03.520277+03	2026-11-07 08:58:48.861+03
93324a32-9f71-4807-ae18-993b967147cf	fc7d746a-ed47-49da-8cc7-3edd3215e45f	1.00	\N	Cancelled	f2292402-cc74-4126-9627-99ef1fbd14ca	\N	2	2026-11-07 11:31:05.804804+03	2026-11-07 08:59:09.53+03
90fbfbb1-8f3a-4260-84da-4ecc5a9ffa27	f9d0b433-2841-42f9-95c2-24afb2a1d0eb	1.00	\N	Cancelled	f2292402-cc74-4126-9627-99ef1fbd14ca	\N	2	2026-11-07 11:31:05.016689+03	2026-11-07 08:59:10.418+03
435c5b7d-1912-48dc-a8b8-7a41621c2d5b	f0254e9a-e8d7-4147-b84a-5ffe99be5281	1.00	\N	Cancelled	f2292402-cc74-4126-9627-99ef1fbd14ca	\N	2	2026-11-07 11:31:04.274561+03	2026-11-07 08:59:12.101+03
0523903d-bf1b-492c-b417-6ae574389840	fc7d746a-ed47-49da-8cc7-3edd3215e45f	1.00	zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	58cd7d80-4571-4bd6-89b5-cb7be81be57b	2	2026-11-07 12:30:19.935152+03	2026-11-07 12:33:59.891+03
049de069-4f22-4c00-a9b8-06088af65858	d59bb045-1e3a-419f-93ad-15725dcd8328	25.00	test	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	58cd7d80-4571-4bd6-89b5-cb7be81be57b	2	2026-11-07 15:32:39.391973+03	2026-11-07 12:33:59.891+03
e62bc561-e1dc-431b-90e2-4d7965c90c5d	f9d0b433-2841-42f9-95c2-24afb2a1d0eb	1.00	\N	Cancelled	f2292402-cc74-4126-9627-99ef1fbd14ca	\N	2	2026-11-07 15:41:44.325532+03	2026-11-07 13:03:04.286+03
f4173233-e90c-43fc-b338-852ce307c6fd	ffa8dec4-5734-416d-b7f9-f2dfb0d2fa59	10.00	just for test	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	7757e95a-a2b8-48ff-9e3e-5ee8aa6b3bb3	2	2026-11-07 16:45:52.949386+03	2026-11-07 13:47:15.677+03
effa6308-e9b2-43fb-a711-dddc8841f1d3	be105a6c-7ed8-4fe7-a8d7-4f1fb265285d	5.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	7757e95a-a2b8-48ff-9e3e-5ee8aa6b3bb3	2	2026-11-07 16:45:55.141747+03	2026-11-07 13:47:15.677+03
23eb96e1-7453-4759-9178-edb85225a655	fcf11bf5-1c98-481e-8f1f-982308c5d4d7	1.00	\N	Cancelled	f2292402-cc74-4126-9627-99ef1fbd14ca	\N	2	2026-11-07 16:50:33.144451+03	2026-11-08 06:10:24.806+03
1436efa4-9a91-4400-9be1-6a63ae342fa3	fc0ff31e-29e9-474c-9432-5eff56c87095	1.00	\N	Cancelled	f2292402-cc74-4126-9627-99ef1fbd14ca	\N	2	2026-11-07 16:50:31.047751+03	2026-11-08 06:10:25.178+03
e27d1ef3-26ac-401f-8779-fc4321b786c4	fff3063e-48aa-45c5-b3e2-337d6eea529e	1.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	b471617a-2d3b-4365-8ca6-aa243f0bb5fa	2	2026-11-10 16:44:45.196234+03	2026-11-10 13:51:14.403+03
752092a7-e8c2-4173-b792-b6da007ad42f	fff3063e-48aa-45c5-b3e2-337d6eea529e	1.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	ac9ecb5e-174e-4be2-b11c-a72b357bfa20	2	2026-11-11 11:43:47.32905+03	2026-11-11 08:44:40.485+03
1fe67c9b-8b58-437c-b6b0-777e84497948	5c8a6f77-a3de-490b-8eb9-c7616842c24f	1.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	01f61c24-3a72-41e9-8b3b-dd049d1aab60	2	2026-11-11 11:43:43.382228+03	2026-11-11 08:44:41.571+03
ce8a7fe4-3c0e-4017-83ee-5791a7f2c58b	fff3063e-48aa-45c5-b3e2-337d6eea529e	1.00	\N	Ordered	f2292402-cc74-4126-9627-99ef1fbd14ca	5f33f57f-2b24-4f5c-975e-010903a44fd3	2	2026-11-15 11:49:16.276247+03	2026-11-15 08:55:16.786+03
\.


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.refresh_tokens (id, user_id, family_id, token_hash, expires_at, session_expires_at, revoked_at, revoked_reason, replaced_by_id, user_agent, created_at) FROM stdin;
e9b494b3-4f30-46cc-9e3a-c94b97cdd89f	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	e0acf4ed6e2d8d570b58892a77bc6863a48b86f98de1f74c6c5fcdc0086d13b6	2026-11-15 06:08:03.982+03	2026-12-07 12:29:07.131+03	2026-11-08 06:23:53.813+03	rotated	ce387a83-6622-4b56-95fb-151b1479d2e0	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 06:08:04.069+03
ce387a83-6622-4b56-95fb-151b1479d2e0	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	f33149fc1c61dd19b78be26f5dd8c89e13691c0a35c43124e6bbf15c4a58a6a2	2026-11-15 06:23:53.696+03	2026-12-07 12:29:07.131+03	2026-11-08 06:41:10.423+03	rotated	d9412e4d-1d37-4089-87cb-d1d3a3566822	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 06:23:53.765+03
d9412e4d-1d37-4089-87cb-d1d3a3566822	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	dd31b0064335cb8e4d223f725de72b8d6ab03016296f4ab3f8a8dd6ee8f6c087	2026-11-15 06:41:10.344+03	2026-12-07 12:29:07.131+03	2026-11-08 06:55:11.446+03	rotated	4296bd02-de30-49f6-88e0-da9adc28c9b0	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 06:41:10.415+03
4296bd02-de30-49f6-88e0-da9adc28c9b0	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	cd62b2c028741bc26546c37adbfd597dc9525e444400b11e946e7c80d06c91ab	2026-11-15 06:55:11.412+03	2026-12-07 12:29:07.131+03	2026-11-08 06:57:34.902+03	rotated	21ccb564-7920-446b-b88e-5f20f7cd6ed4	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 06:55:11.439+03
21ccb564-7920-446b-b88e-5f20f7cd6ed4	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	66fd5a20d9f8e398c8428e5f8c7df292bc0d2551e1d3c7051a1d1bc8efa4cd02	2026-11-15 06:57:34.866+03	2026-12-07 12:29:07.131+03	2026-11-08 07:11:35.483+03	rotated	735f0988-c076-4275-a715-a4776a687b8d	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 06:57:34.898+03
735f0988-c076-4275-a715-a4776a687b8d	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	95870f4bdbb45143774267013d8259cfda964f7011e86c31f5465ebbc7dcf01e	2026-11-15 07:11:35.45+03	2026-12-07 12:29:07.131+03	2026-11-08 07:15:12.497+03	rotated	4a68072a-9e1c-4e03-bd5a-3fd44e1215e5	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 07:11:35.48+03
4a68072a-9e1c-4e03-bd5a-3fd44e1215e5	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	53f15215d735bb64c3ec012be2e7e4963ed878bd5527b9e0121fbbd9f5809ee5	2026-11-15 07:15:12.495+03	2026-12-07 12:29:07.131+03	2026-11-08 07:16:33.806+03	rotated	8453172b-08c2-425c-88df-8113d035f434	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 07:15:12.495+03
8453172b-08c2-425c-88df-8113d035f434	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	17ae623e9d4daab7bc78a4e1c52f6c3e0e8ac0ac7a2914e2a9a3087b260696df	2026-11-15 07:16:33.773+03	2026-12-07 12:29:07.131+03	2026-11-08 08:09:11.721+03	rotated	61e0deda-aee9-4879-92c0-e79154924b33	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 07:16:33.803+03
61e0deda-aee9-4879-92c0-e79154924b33	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	00b737ca3cfd6dea77874244b1f25a71c1d0edacd78e547adf43b72c4d1b847b	2026-11-15 08:09:11.621+03	2026-12-07 12:29:07.131+03	2026-11-08 08:24:51.696+03	rotated	53b70193-69f4-4192-b424-aacdaf248265	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 08:09:11.712+03
53b70193-69f4-4192-b424-aacdaf248265	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	bdf144854a4d12c76bf40e0443f734b0ff92e5000ef447ff1613ed4999bcfb94	2026-11-15 08:24:51.605+03	2026-12-07 12:29:07.131+03	2026-11-08 08:35:25.888+03	rotated	f1ded043-6152-4808-845f-e248f716b9eb	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 08:24:51.688+03
f1ded043-6152-4808-845f-e248f716b9eb	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	72c8cff35b850eda0cffe9ee765fbb4bb5e60078063ae0d1e70395f3cb191e2c	2026-11-15 08:35:25.808+03	2026-12-07 12:29:07.131+03	2026-11-08 09:22:27.475+03	rotated	bcb83f0a-d6a1-4a44-af90-daadec7f0222	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 08:35:25.879+03
bcb83f0a-d6a1-4a44-af90-daadec7f0222	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	9082cf8da18724a2cc9f9c0d0c96cce1102671c6bb457d57095254adf26448b1	2026-11-15 09:22:27.382+03	2026-12-07 12:29:07.131+03	2026-11-08 09:36:28.379+03	rotated	7cdf22ff-1bad-4a5b-92f1-72072aec04bb	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 09:22:27.464+03
7cdf22ff-1bad-4a5b-92f1-72072aec04bb	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	5188399a9984cded318a3a32e02a1dc85d34d6876ff9fda4d87528b123653161	2026-11-15 09:36:28.375+03	2026-12-07 12:29:07.131+03	2026-11-08 09:50:28.55+03	rotated	46657686-dd87-40b9-94bb-3870501ef6bb	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-08 09:36:28.376+03
46657686-dd87-40b9-94bb-3870501ef6bb	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	bd968d381bb0b6d8f6d99ec6ab67de26e5820f620927a1007a5d711a34a2ddb4	2026-11-15 09:50:28.547+03	2026-12-07 12:29:07.131+03	2026-11-08 10:06:10.563+03	rotated	535db756-604d-49ce-acc6-024154c6239d	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-08 09:50:28.547+03
535db756-604d-49ce-acc6-024154c6239d	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	c3137ab840158fb736e932071641a8fbbe56923935ac6324e824e57a48833ce0	2026-11-15 10:06:10.477+03	2026-12-07 12:29:07.131+03	2026-11-08 10:20:10.727+03	rotated	9ec44fed-e60e-41ec-8cac-dc7321d6e6e3	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-08 10:06:10.554+03
9ec44fed-e60e-41ec-8cac-dc7321d6e6e3	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	a262f28d105049533e0d6fca5e23afeac9d314705965d2b853a21f09332058f9	2026-11-15 10:20:10.725+03	2026-12-07 12:29:07.131+03	2026-11-08 10:21:53.022+03	rotated	18290b30-fea2-4089-ac0e-9d55787515e7	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 10:20:10.726+03
18290b30-fea2-4089-ac0e-9d55787515e7	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	1301bcd90bf0ff78fe5a78c062eb1cf2a16f35e5b393ae01029fe4aeace32e07	2026-11-15 10:21:52.989+03	2026-12-07 12:29:07.131+03	2026-11-08 10:35:53.34+03	rotated	0373e8a7-2453-4fb5-9614-fa7bb767fdcc	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 10:21:53.019+03
602b964c-37ba-4f1c-882f-d63e4d73416b	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	a606184ba7267aa7c00a2381d55f9e8c4973fc3dc0fa6937612e9f62139f8b48	2026-11-15 10:39:04.609+03	2026-12-07 12:29:07.131+03	2026-11-08 10:40:43.154+03	rotated	0fad49e8-52f5-4755-a602-5dea382d612c	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 10:39:04.65+03
0373e8a7-2453-4fb5-9614-fa7bb767fdcc	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	55af2dfdcfab01ec969fa40fbd56d134331e0c551713e4ad9ce0bafc593beace	2026-11-15 10:35:53.323+03	2026-12-07 12:29:07.131+03	2026-11-08 10:39:04.654+03	rotated	602b964c-37ba-4f1c-882f-d63e4d73416b	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 10:35:53.323+03
0fad49e8-52f5-4755-a602-5dea382d612c	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	4f0c659cb010b510a90a15bc921398b1bf75ca3ab3b57cdf245c49b0f6642831	2026-11-15 10:40:43.152+03	2026-12-07 12:29:07.131+03	2026-11-08 12:07:55.992+03	rotated	67295026-3afc-4bb7-a2a5-650e2a11a487	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-08 10:40:43.153+03
67295026-3afc-4bb7-a2a5-650e2a11a487	f2292402-cc74-4126-9627-99ef1fbd14ca	58dd3813-a407-4b1c-ae54-82486be68cbc	1655383ea319857d9ec94cf859bb480bb1b6c925cbfcd89e95a7c90953c53b1a	2026-11-15 12:07:55.955+03	2026-12-07 12:29:07.131+03	2026-11-08 12:08:42.13+03	logout	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 12:07:55.988+03
4e9d795d-ec12-495d-8f8b-20e81a14d597	f2292402-cc74-4126-9627-99ef1fbd14ca	933f6251-aa37-4af2-9534-5b87b348715d	4f5f042863ef7dbe12cb18533c222d3498155f51ab29d68efd5dfc3821f2b4d1	2026-11-15 12:44:02.655+03	2026-12-08 12:44:02.647+03	2026-11-08 12:44:08.09+03	logout	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-08 12:44:02.674+03
e8520321-44c2-4980-b2dc-9de842d49317	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	63bf2d9f005a3d24be23c8a8fe26b2fcd3d74985532e6ebcad3f02c5cabbac17	2026-11-16 11:41:18.229+03	2026-12-09 11:41:18.224+03	2026-11-09 12:16:03.253+03	rotated	15fe4068-4665-44dd-a773-10b0ae5f52bf	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-09 11:41:18.235+03
15fe4068-4665-44dd-a773-10b0ae5f52bf	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	df4d52f2af85cbaae9c9e6f21edb5032d71a6a0ad4c068276b3fba918b782fcf	2026-11-16 12:16:03.21+03	2026-12-09 11:41:18.224+03	2026-11-09 12:30:03.358+03	rotated	bfb7e63e-7119-49b3-b4e1-cb9fe6be9628	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-09 12:16:03.25+03
bfb7e63e-7119-49b3-b4e1-cb9fe6be9628	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	0a4d2145620de5c6b10726e05b3f2189b017dc408f98a3ab0e4a108cf3cdafec	2026-11-16 12:30:03.357+03	2026-12-09 11:41:18.224+03	2026-11-09 12:44:04.47+03	rotated	e093c901-315b-4524-a75d-e90980a13852	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-09 12:30:03.357+03
e093c901-315b-4524-a75d-e90980a13852	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	5a16001d1da8f3c5396107a283a65907d7fe3fe61d03685cb3e818d6bda7c778	2026-11-16 12:44:04.467+03	2026-12-09 11:41:18.224+03	2026-11-09 19:58:36.232+03	rotated	1525b44e-e703-4b5f-98a7-b456472dee31	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-09 12:44:04.468+03
1525b44e-e703-4b5f-98a7-b456472dee31	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	2dace53c969c3dc0974dc7cec0ec2c112de91ab26b16582621e728b7defefd33	2026-11-16 19:58:36.14+03	2026-12-09 11:41:18.224+03	2026-11-09 20:12:36.76+03	rotated	f726e061-175f-4561-a09e-fcffc9d33e2c	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-09 19:58:36.223+03
f726e061-175f-4561-a09e-fcffc9d33e2c	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	11e08860f746b2e959ece94697857d20242b92a90aa9d4233d494c256d26d9ac	2026-11-16 20:12:36.751+03	2026-12-09 11:41:18.224+03	2026-11-09 20:26:37.808+03	rotated	161723c2-8311-47f4-8c25-210f63e37421	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-09 20:12:36.751+03
2a99dee8-8df8-4762-8286-18c83927af33	f2292402-cc74-4126-9627-99ef1fbd14ca	e9b8e646-b88c-42a7-acd4-6364b6600c78	8cee764eabc1eac6ad3a5be81ad4ccd51cb3fe8bf771ebc061d8c9e911a9351a	2026-11-17 06:43:46.344+03	2026-12-10 06:43:46.336+03	\N	\N	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 06:43:46.354+03
161723c2-8311-47f4-8c25-210f63e37421	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	8c370336abc5db99b18f4a87e4cf41b31d677f3b622d47022e20ea890c764bf4	2026-11-16 20:26:37.736+03	2026-12-09 11:41:18.224+03	2026-11-10 06:50:06.704+03	rotated	b491688f-9374-4b6c-a931-781cd4140fcf	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-09 20:26:37.802+03
b491688f-9374-4b6c-a931-781cd4140fcf	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	f29913e366a9569a1835151876007c1c02199479e523331c5ae782cdaa327fca	2026-11-17 06:50:06.696+03	2026-12-09 11:41:18.224+03	2026-11-10 06:50:14.623+03	rotated	5ba3ee73-7651-4e01-be78-4eb48865da38	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 06:50:06.697+03
5ba3ee73-7651-4e01-be78-4eb48865da38	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	a67bb8b88d9e2a7c28e33571a29d0c0bbd1c151e521e82d90545f5a7e31e984f	2026-11-17 06:50:14.62+03	2026-12-09 11:41:18.224+03	2026-11-10 06:50:31.612+03	rotated	33222b3d-499d-4853-a826-d059cc4d3f49	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 06:50:14.621+03
33222b3d-499d-4853-a826-d059cc4d3f49	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	4c60ea82c26cbf3880d4ec3b49d8beae18bbe48637a486f5022bef3918f7aebb	2026-11-17 06:50:31.577+03	2026-12-09 11:41:18.224+03	2026-11-10 06:50:37.498+03	rotated	d629ed03-2a7e-4718-a4a6-353aee03af3e	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 06:50:31.608+03
d629ed03-2a7e-4718-a4a6-353aee03af3e	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	fe6e587a2ceccbe34ed2a88082149987f98fc7979fe0d73003ba7cbdd44769cb	2026-11-17 06:50:37.492+03	2026-12-09 11:41:18.224+03	2026-11-10 06:50:38.928+03	rotated	163b90c6-bd51-4ff1-af21-95ac679d64cd	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 06:50:37.492+03
163b90c6-bd51-4ff1-af21-95ac679d64cd	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	5cf630f6d3128f1c18d1e2c50dca14b9c489043b5407e81dffbf28fbcfea73da	2026-11-17 06:50:38.926+03	2026-12-09 11:41:18.224+03	2026-11-10 06:59:37.866+03	rotated	477e9d5d-be72-4599-9b09-27720ad502fc	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 06:50:38.927+03
477e9d5d-be72-4599-9b09-27720ad502fc	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	1c47ee4660ee8d5e4969a300cf65d63e6ad5629374056b8b07e4cbf4ada7ca27	2026-11-17 06:59:37.818+03	2026-12-09 11:41:18.224+03	2026-11-10 07:12:20.301+03	rotated	cf2e5cd0-ae4a-445e-96c7-120207871828	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 06:59:37.861+03
cf2e5cd0-ae4a-445e-96c7-120207871828	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	3084fa53d3c4a2986e317b376fb2e46479e560f93133a514da9e553befd714c3	2026-11-17 07:12:20.253+03	2026-12-09 11:41:18.224+03	2026-11-10 08:08:44.142+03	rotated	04ad0884-33c9-4287-813d-3c23856c0f60	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 07:12:20.296+03
04ad0884-33c9-4287-813d-3c23856c0f60	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	b21e6847983b8ebc83b89c334ec76d2ee268e7943d7b4d664ac25d02e5072c98	2026-11-17 08:08:44.139+03	2026-12-09 11:41:18.224+03	2026-11-10 08:22:44.328+03	rotated	5324b756-9cd2-4d0e-88ae-d5339b239e7c	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 08:08:44.14+03
5324b756-9cd2-4d0e-88ae-d5339b239e7c	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	837d6341af9d5b2a18f816c26b4fbe9fb3be77d30c6b106854791e486ded62c2	2026-11-17 08:22:44.326+03	2026-12-09 11:41:18.224+03	2026-11-10 09:05:11.627+03	rotated	4650780f-f498-4ebd-86a0-f9130f4562aa	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 08:22:44.327+03
4650780f-f498-4ebd-86a0-f9130f4562aa	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	39ed23b4f65ae289799510e3b791afd530ea1b3bf5d2d6dc6a53aa8eab7763ea	2026-11-17 09:05:11.513+03	2026-12-09 11:41:18.224+03	2026-11-10 09:19:12.406+03	rotated	46db4ce0-45f1-464c-971a-aef174c47d5d	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 09:05:11.597+03
3786079f-80b7-470c-8b87-5afd5f1e9d75	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	ce133fc7580590454f3ae10356d4c2610843961ed59296e8aa496c12be7eb183	2026-11-17 09:24:44.752+03	2026-12-09 11:41:18.224+03	2026-11-10 09:33:13.368+03	rotated	55f04f21-a3cc-4de2-8553-856f6668cca3	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 09:24:44.848+03
46db4ce0-45f1-464c-971a-aef174c47d5d	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	691e7eee07126b448d4a23072b206f986caa2fcdddb8739d2c3ab582dcfca66a	2026-11-17 09:19:12.384+03	2026-12-09 11:41:18.224+03	2026-11-10 09:24:44.856+03	rotated	3786079f-80b7-470c-8b87-5afd5f1e9d75	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 09:19:12.402+03
55f04f21-a3cc-4de2-8553-856f6668cca3	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	cfe59ac3f5dd42951d1113890686988de124d86a5b100916a7f1b940e1926ebe	2026-11-17 09:33:13.365+03	2026-12-09 11:41:18.224+03	2026-11-10 09:38:45.415+03	rotated	ffd8620f-3db6-45e0-8e34-ff25d830db1e	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 09:33:13.365+03
ffd8620f-3db6-45e0-8e34-ff25d830db1e	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	2c42d6eaa46835bce643f75907c63cfc7a6f3f1c9cc2ab909a4ab46f830b94d7	2026-11-17 09:38:45.41+03	2026-12-09 11:41:18.224+03	2026-11-10 09:47:15.189+03	rotated	ebb304de-4d04-4e16-ac2e-35fbf0efae38	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 09:38:45.412+03
ebb304de-4d04-4e16-ac2e-35fbf0efae38	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	bd6084d1f90754b1022038c1013d35d8d54541e0b67fcf937d1de87edd7e4dc7	2026-11-17 09:47:15.184+03	2026-12-09 11:41:18.224+03	2026-11-10 09:52:46.553+03	rotated	8f6c38c6-a70a-4de5-a1b6-2161e04aac40	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 09:47:15.185+03
8f6c38c6-a70a-4de5-a1b6-2161e04aac40	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	8eda88db36a90ed91abd315e99b06fd4bbeabfc2a79df2be677009785bb668c0	2026-11-17 09:52:46.55+03	2026-12-09 11:41:18.224+03	2026-11-10 10:01:15.371+03	rotated	2d36bc38-f264-4d0a-9aca-4a9c848ee6db	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 09:52:46.551+03
2d36bc38-f264-4d0a-9aca-4a9c848ee6db	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	d1f934cbae8b1f206fe069ab5cc52de43eaff13391e4f61d570ad54ba8055e9a	2026-11-17 10:01:15.367+03	2026-12-09 11:41:18.224+03	2026-11-10 10:06:47.421+03	rotated	7cb9a46e-c742-4b11-8750-6d1184ba028f	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 10:01:15.368+03
7cb9a46e-c742-4b11-8750-6d1184ba028f	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	6e63e574a419b749e0a2dd18406a7593e123460be492261fef5561254856aa5f	2026-11-17 10:06:47.417+03	2026-12-09 11:41:18.224+03	2026-11-10 10:15:16.389+03	rotated	c968a3bb-6394-4a4e-b754-2dca170c4d1f	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 10:06:47.418+03
c968a3bb-6394-4a4e-b754-2dca170c4d1f	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	1505de354ba98dd3e1e3339fe4584982edcc20b5c62533ae2179e3bffe441466	2026-11-17 10:15:16.386+03	2026-12-09 11:41:18.224+03	2026-11-10 10:20:48.377+03	rotated	995fca0e-f21d-4458-b9c5-6d4a225989bf	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 10:15:16.387+03
995fca0e-f21d-4458-b9c5-6d4a225989bf	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	1a35fcd483d91947ce6a328e47ad6ead3ccfbbab9cd528d50433727fe6cea9d4	2026-11-17 10:20:48.373+03	2026-12-09 11:41:18.224+03	2026-11-10 10:21:15.116+03	rotated	e9781301-d33c-4c68-a69a-cc2436e92782	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 10:20:48.374+03
e9781301-d33c-4c68-a69a-cc2436e92782	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	29ff9a41b02d0d5588740a5de5ee1049190af04a9ec8146a7ef859cd6860b866	2026-11-17 10:21:15.113+03	2026-12-09 11:41:18.224+03	2026-11-10 13:42:20.482+03	rotated	5c30464c-c85b-4ab5-aedb-3de114e03b8d	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 10:21:15.114+03
cfc88d1c-a76c-46cb-9dc7-4b44f0cdce7f	f2292402-cc74-4126-9627-99ef1fbd14ca	02178bfd-bf1b-4f7a-9afd-656ed59dd2ae	5c686bc34114b5ae67733fe38300b178ccf9dd674e489ad143b18f60937f85d6	2026-11-17 13:38:41.742+03	2026-12-10 13:38:41.735+03	2026-11-10 13:52:42.129+03	rotated	0b4c9094-0e3f-4fc8-aa21-6affc97d3ce6	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 13:38:41.76+03
5c30464c-c85b-4ab5-aedb-3de114e03b8d	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	4bee706e6f2aa2cb4e648a69d092e9e451457ebd96fb9e472f246c6ad6f69379	2026-11-17 13:42:20.39+03	2026-12-09 11:41:18.224+03	2026-11-10 13:56:20.621+03	rotated	e7b12183-d881-4176-a532-a630bc2e5446	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 13:42:20.473+03
0b4c9094-0e3f-4fc8-aa21-6affc97d3ce6	f2292402-cc74-4126-9627-99ef1fbd14ca	02178bfd-bf1b-4f7a-9afd-656ed59dd2ae	5a25851d8a50856becd419f0917583f5265dea0cd4047f19ddf834d7bb461c44	2026-11-17 13:52:42.126+03	2026-12-10 13:38:41.735+03	2026-11-10 14:06:43.189+03	rotated	b3bdc08b-a970-445d-bbd1-726efedf89e2	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 13:52:42.127+03
e7b12183-d881-4176-a532-a630bc2e5446	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	85a188686ee6afcd3c799ec548bc35e506bb62412d702e5b93d5c1a4b636db9d	2026-11-17 13:56:20.618+03	2026-12-09 11:41:18.224+03	2026-11-10 14:10:20.738+03	rotated	3414bf58-2aa8-477f-83fd-0d5c8cef2fd3	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 13:56:20.619+03
b3bdc08b-a970-445d-bbd1-726efedf89e2	f2292402-cc74-4126-9627-99ef1fbd14ca	02178bfd-bf1b-4f7a-9afd-656ed59dd2ae	66bcde3aaf3559d60be13fc1aea5ecc1fa366d96b62346eb204ac9dced394126	2026-11-17 14:06:43.185+03	2026-12-10 13:38:41.735+03	2026-11-10 14:20:44.199+03	rotated	45e66437-bf91-4f93-989a-4c99e5c7ba28	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 14:06:43.186+03
3414bf58-2aa8-477f-83fd-0d5c8cef2fd3	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	b38282cc7b94c00cf4423ba820680e0be76c9855c029ec4088c7f82869155e7c	2026-11-17 14:10:20.735+03	2026-12-09 11:41:18.224+03	2026-11-10 14:24:20.924+03	rotated	935304ce-4e5d-4bee-ac97-72ee41d30768	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 14:10:20.736+03
45e66437-bf91-4f93-989a-4c99e5c7ba28	f2292402-cc74-4126-9627-99ef1fbd14ca	02178bfd-bf1b-4f7a-9afd-656ed59dd2ae	58dd9f357cf88cba757d60ebfc8157da6359b71007a36d238fcc8ad34ab1172b	2026-11-17 14:20:44.196+03	2026-12-10 13:38:41.735+03	2026-11-10 14:34:45.202+03	rotated	a96c5468-fb66-4c96-894e-94d83d1b2835	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 14:20:44.196+03
935304ce-4e5d-4bee-ac97-72ee41d30768	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	3c3c8d54667d5a938c9155ac5888f6707f0fb45723e8b61c552f4474f15e81a9	2026-11-17 14:24:20.921+03	2026-12-09 11:41:18.224+03	2026-11-10 14:38:21.088+03	rotated	301b454a-a3aa-4c9f-b77e-f4c4e9992026	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 14:24:20.922+03
a96c5468-fb66-4c96-894e-94d83d1b2835	f2292402-cc74-4126-9627-99ef1fbd14ca	02178bfd-bf1b-4f7a-9afd-656ed59dd2ae	3c4ff651064c07c9a853c550b9304ef4d9058e0c39d9cfb39ed1e5ecf7f68d51	2026-11-17 14:34:45.199+03	2026-12-10 13:38:41.735+03	2026-11-10 14:48:46.188+03	rotated	b501a056-2576-4311-8a18-ff2d7376d8aa	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 14:34:45.199+03
301b454a-a3aa-4c9f-b77e-f4c4e9992026	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	b8cf7ff9790bf654ee1667e1ffd96fee85131c3d6dce9942c73f02daf0b32115	2026-11-17 14:38:21.085+03	2026-12-09 11:41:18.224+03	2026-11-10 14:52:21.308+03	rotated	7e50f2fc-5faf-4eca-b841-23a5330e70a9	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 14:38:21.086+03
b501a056-2576-4311-8a18-ff2d7376d8aa	f2292402-cc74-4126-9627-99ef1fbd14ca	02178bfd-bf1b-4f7a-9afd-656ed59dd2ae	ae371b9eef01cc50dd938288e4a4b292418131d2473403531cd60e5a554a274e	2026-11-17 14:48:46.185+03	2026-12-10 13:38:41.735+03	2026-11-10 15:02:47.19+03	rotated	0da23d47-5fcc-4ef9-9c31-b57306640e78	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 14:48:46.185+03
7e50f2fc-5faf-4eca-b841-23a5330e70a9	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	df8945dea2f2ee2db1a4900a4b1e561d84b76f9d0f28f89816ea5ac539e0f1ef	2026-11-17 14:52:21.306+03	2026-12-09 11:41:18.224+03	2026-11-10 15:06:21.47+03	rotated	ba272c66-ff6c-4ee7-8933-3ed8da3a4c0e	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 14:52:21.306+03
ba272c66-ff6c-4ee7-8933-3ed8da3a4c0e	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	e8ab3161059bee0f758f841240ab55d1e16e290b76cb9e33c489b2f05e91bb91	2026-11-17 15:06:21.467+03	2026-12-09 11:41:18.224+03	2026-11-10 15:20:21.631+03	rotated	fd4c9417-af1a-4530-bc9f-30062cb4267a	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 15:06:21.467+03
0da23d47-5fcc-4ef9-9c31-b57306640e78	f2292402-cc74-4126-9627-99ef1fbd14ca	02178bfd-bf1b-4f7a-9afd-656ed59dd2ae	1b3dcceabac4a1c3b41d86137eedfb7e434b1d6dc930f78f63d96e67206fc5b6	2026-11-17 15:02:47.187+03	2026-12-10 13:38:41.735+03	2026-11-10 15:16:48.291+03	rotated	9863a2a3-9fcf-4057-89ba-a286eece553a	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 15:02:47.188+03
9863a2a3-9fcf-4057-89ba-a286eece553a	f2292402-cc74-4126-9627-99ef1fbd14ca	02178bfd-bf1b-4f7a-9afd-656ed59dd2ae	b4154c6d479cbf46c5d864d1e75fbe9a3628ee2ddd776d822cb7213c73d9a214	2026-11-17 15:16:48.288+03	2026-12-10 13:38:41.735+03	2026-11-10 15:25:47.748+03	rotated	ba95e3f9-8db0-4a37-b684-86f941f33bad	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 15:16:48.289+03
cce1e6f9-7430-4512-935a-fe2171658427	f2292402-cc74-4126-9627-99ef1fbd14ca	02178bfd-bf1b-4f7a-9afd-656ed59dd2ae	aab6bde37fdf72e4d5785d6dbd4bb3cd3a253d2d46f33ef2fe13099d3d40b210	2026-11-18 07:56:35.342+03	2026-12-10 13:38:41.735+03	\N	\N	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-11 07:56:35.382+03
ba95e3f9-8db0-4a37-b684-86f941f33bad	f2292402-cc74-4126-9627-99ef1fbd14ca	02178bfd-bf1b-4f7a-9afd-656ed59dd2ae	43c4fe889ec4a757f187ff966a28c2ab819b5a3a0170c188dd0e2adfeb74db4c	2026-11-17 15:25:47.744+03	2026-12-10 13:38:41.735+03	2026-11-11 07:56:35.391+03	rotated	cce1e6f9-7430-4512-935a-fe2171658427	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-10 15:25:47.745+03
fd4c9417-af1a-4530-bc9f-30062cb4267a	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	c63a7859024fe15555a4e31cb456f7a7d4cbbb7ca2ec770846c8dd76069e98b7	2026-11-17 15:20:21.628+03	2026-12-09 11:41:18.224+03	2026-11-11 08:43:20.664+03	rotated	44c725d5-6003-4c3a-86a4-40a24c0bb414	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-10 15:20:21.628+03
44c725d5-6003-4c3a-86a4-40a24c0bb414	f2292402-cc74-4126-9627-99ef1fbd14ca	0b1aa98c-0e2e-4caf-aed8-66dd2dd18a0e	2beb123957e8a3173aa2cdee4edf9ab86e13df2efa91f73c48c7e4b6d991da54	2026-11-18 08:43:20.568+03	2026-12-09 11:41:18.224+03	2026-11-11 08:45:43.499+03	logout	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-11 08:43:20.654+03
507e5ddb-c8b0-4370-bbf7-14f65cdb7a05	29a5cc48-0bdb-4e5a-adb9-4c2f1178f8eb	3f748e4a-bc1a-49b2-9336-32bf40a4164b	d79f7557aeee3c96316dbf6abe409d7a453d31280d14040ec024ec6c19856825	2026-11-18 08:45:50.216+03	2026-12-11 08:45:50.212+03	2026-11-11 08:46:36.738+03	logout	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-11 08:45:50.217+03
7438a55a-7e02-4dc7-bf39-af8bdcdfda83	f2292402-cc74-4126-9627-99ef1fbd14ca	b903fc4d-ab5a-4c4c-941e-10122789641c	1773ad3e3cf7eaa6fc78411a6c9c327592514827d78325bae0d63fe0abbe29d4	2026-11-18 08:46:44.328+03	2026-12-11 08:46:44.324+03	2026-11-11 08:47:42.976+03	logout	\N	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-11 08:46:44.329+03
c72fa2a3-fcab-4ee7-b376-afa3fdbe0f6a	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	7ba623ce57f4870582c65d760ff2258e8a037baa93bcddfc9127fa115544bd11	2026-11-22 07:22:52.382+03	2026-12-15 07:22:52.379+03	2026-11-15 07:39:31.683+03	rotated	69dab2c9-cfbe-4c0e-a62f-ffbce40d86e4	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-15 07:22:52.39+03
69dab2c9-cfbe-4c0e-a62f-ffbce40d86e4	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	0d3f710fd1a678494571a32abbae269efce1ba5b17be35c481762ddb3d2df76c	2026-11-22 07:39:31.648+03	2026-12-15 07:22:52.379+03	2026-11-15 07:53:32.713+03	rotated	17450e51-4c60-4517-b0dc-e01387e511a0	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-15 07:39:31.68+03
17450e51-4c60-4517-b0dc-e01387e511a0	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	00a1a813825fb3b9853f1a3e98d854499671f7d9cde62f79ffcffee2cf05d265	2026-11-22 07:53:32.71+03	2026-12-15 07:22:52.379+03	2026-11-15 08:07:33.714+03	rotated	bcdddbb8-8450-4432-ad88-38868329fec1	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 07:53:32.711+03
bcdddbb8-8450-4432-ad88-38868329fec1	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	16c30222a5229cd55517ab20ba5b19764542dc215052c837d0193875f797256c	2026-11-22 08:07:33.713+03	2026-12-15 07:22:52.379+03	2026-11-15 08:12:12.711+03	rotated	c7dc34db-a9cf-4e80-817a-1c08b8ebc607	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 08:07:33.713+03
c7dc34db-a9cf-4e80-817a-1c08b8ebc607	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	c454465112707ba88b1c0926d9e68859498219ee862d35ddc020b8d00592acb2	2026-11-22 08:12:12.709+03	2026-12-15 07:22:52.379+03	2026-11-15 08:26:13.768+03	rotated	57ec308b-0304-4bf5-80fd-9c8f46cac0f8	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 08:12:12.709+03
57ec308b-0304-4bf5-80fd-9c8f46cac0f8	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	1048f1df38f8251017e86e214571620fa4cf1e74e57637820d85acfd36ea8e9d	2026-11-22 08:26:13.738+03	2026-12-15 07:22:52.379+03	2026-11-15 08:27:12.886+03	rotated	504d76fc-12f2-4594-9683-3f9634065704	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 08:26:13.765+03
504d76fc-12f2-4594-9683-3f9634065704	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	9aef9ed8d06dd348b3d77c7520ac50c0a1e4a58301afbb3d5b3db0a980046255	2026-11-22 08:27:12.884+03	2026-12-15 07:22:52.379+03	2026-11-15 08:48:48.067+03	rotated	35f73d4b-62b0-4655-84c1-cb57ec4c4e89	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 08:27:12.885+03
35f73d4b-62b0-4655-84c1-cb57ec4c4e89	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	0a7d4c9452caae139902362d900453d8a9c48d7322562312192e9bbac4f45ced	2026-11-22 08:48:47.967+03	2026-12-15 07:22:52.379+03	2026-11-15 08:55:12.427+03	rotated	e07836fa-33ff-4000-94e9-4e3670e2c4df	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 08:48:48.059+03
e07836fa-33ff-4000-94e9-4e3670e2c4df	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	d98dfe38989284029995adee819b26545054fc5dd4f0ef403ddf45e9a7f00e58	2026-11-22 08:55:12.328+03	2026-12-15 07:22:52.379+03	2026-11-15 09:09:12.769+03	rotated	27379165-bbf8-4f6f-a332-9021e502aded	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 08:55:12.418+03
27379165-bbf8-4f6f-a332-9021e502aded	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	7a98098df42fffd3113a3c85c9caab50044a7913a9334a24cc1ba3afb4d1361d	2026-11-22 09:09:12.766+03	2026-12-15 07:22:52.379+03	2026-11-15 09:23:13.761+03	rotated	9bcc619b-7dc0-4c5f-81d5-fc489a9bc5b2	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 09:09:12.767+03
9bcc619b-7dc0-4c5f-81d5-fc489a9bc5b2	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	a36bd2593cb90dc3bf2169bf6cb59bddffab289d8d2f47fe554c80260d337b66	2026-11-22 09:23:13.758+03	2026-12-15 07:22:52.379+03	2026-11-15 09:37:14.77+03	rotated	04724862-91ea-4898-8970-5f97190b800e	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 09:23:13.758+03
04724862-91ea-4898-8970-5f97190b800e	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	8b68a6f4a0c683cb7f91ed40c2a471028b39ca5e952bb97b1ec731bddcc797c2	2026-11-22 09:37:14.766+03	2026-12-15 07:22:52.379+03	2026-11-15 09:51:15.766+03	rotated	f5863ae9-d5f0-43ca-8abe-ec40ccb8bcab	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 09:37:14.767+03
f5863ae9-d5f0-43ca-8abe-ec40ccb8bcab	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	831607b51b79854c90d86c82988306e59a7bab5391e1c9d860bb26cabd297f41	2026-11-22 09:51:15.763+03	2026-12-15 07:22:52.379+03	2026-11-15 10:05:16.764+03	rotated	fabe4bf0-e04c-4389-a574-3d32d955f2b8	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 09:51:15.764+03
fabe4bf0-e04c-4389-a574-3d32d955f2b8	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	98bc71aa60101db99954890424e2b45a3b63f07f0339063424e0f52a73418b72	2026-11-22 10:05:16.762+03	2026-12-15 07:22:52.379+03	2026-11-15 10:19:17.757+03	rotated	5bfc5ec7-d0f4-4f24-88bb-c06947395c5d	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 10:05:16.762+03
dc2fed3e-a673-46ac-8352-364228584c2f	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	ff8abe6921165c9a822bd262aa17907b28bbca8db5c78c90e10bb27c901f1983	2026-11-22 10:33:18.757+03	2026-12-15 07:22:52.379+03	2026-11-15 10:35:27.228+03	rotated	97a0d329-b73a-4b42-b8ac-7eb4f45ea36c	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 10:33:18.757+03
5bfc5ec7-d0f4-4f24-88bb-c06947395c5d	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	ac2ea9e699b2d6fda7d07fb560a147cca1d0fac6a12d7ab332f9a6ef113f8b3f	2026-11-22 10:19:17.754+03	2026-12-15 07:22:52.379+03	2026-11-15 10:33:18.759+03	rotated	dc2fed3e-a673-46ac-8352-364228584c2f	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 10:19:17.755+03
97a0d329-b73a-4b42-b8ac-7eb4f45ea36c	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	662733b444eb25617eee984ded7561b9039243fb6b6aa409e480b1c85f2105d3	2026-11-22 10:35:27.227+03	2026-12-15 07:22:52.379+03	2026-11-15 10:49:27.773+03	rotated	4da38647-5a9e-435f-a095-941965f9555d	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 10:35:27.227+03
4da38647-5a9e-435f-a095-941965f9555d	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	1a6455fd2382b65238429d71746f66bda00bcc64d4600bde24753b73c9c4b6e4	2026-11-22 10:49:27.77+03	2026-12-15 07:22:52.379+03	2026-11-15 10:51:06.029+03	rotated	630c60e2-037c-4dc4-a633-4436d93088c9	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 10:49:27.771+03
630c60e2-037c-4dc4-a633-4436d93088c9	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	50a1a356cfde10ecc05f6b010d91dca503ff12776f978b4d74313c725846b9c7	2026-11-22 10:51:06.025+03	2026-12-15 07:22:52.379+03	2026-11-15 11:12:43.834+03	rotated	a18e4a91-7b2a-4cc1-b4ba-372534c63d7a	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 10:51:06.026+03
a18e4a91-7b2a-4cc1-b4ba-372534c63d7a	f2292402-cc74-4126-9627-99ef1fbd14ca	2f99af0c-357e-4f2c-8326-b38ea2bb383f	ccc4744055d9afed898fbca1c638c0b93c63aada466406d5fd509db3fe6df488	2026-11-22 11:12:43.829+03	2026-12-15 07:22:52.379+03	2026-11-15 11:13:14.01+03	reuse	\N	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 11:12:43.83+03
773a4a8c-3d55-494c-83b6-3fc377af13f1	f2292402-cc74-4126-9627-99ef1fbd14ca	0b116705-9f7a-4ba0-9732-392fad5ddf4f	5786755943d279524fcd1481c5accd0f29f09b8d327ce559ccbe67ac6aa1a434	2026-11-22 11:32:56.527+03	2026-12-15 11:32:56.524+03	2026-11-15 11:51:25.153+03	rotated	31c62e66-538f-4080-916a-20fc16c865d1	Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1	2026-11-15 11:32:56.535+03
2fd6be87-c1da-4ec5-862d-c2217b864959	f2292402-cc74-4126-9627-99ef1fbd14ca	0b116705-9f7a-4ba0-9732-392fad5ddf4f	19587d598ffb81b63746b427fd21ee954f0e88acaaf42694c66bcbb76fde7247	2026-11-22 11:59:26.693+03	2026-12-15 11:32:56.524+03	\N	\N	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-15 11:59:26.734+03
31c62e66-538f-4080-916a-20fc16c865d1	f2292402-cc74-4126-9627-99ef1fbd14ca	0b116705-9f7a-4ba0-9732-392fad5ddf4f	237a8f2eec1527012286be9ad06efea3d257536de7f0740cc5145b5c8644e50f	2026-11-22 11:51:25.12+03	2026-12-15 11:32:56.524+03	2026-11-15 11:59:26.738+03	rotated	2fd6be87-c1da-4ec5-862d-c2217b864959	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36	2026-11-15 11:51:25.15+03
\.


--
-- Data for Name: special_orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.special_orders (id, item_name, notes, status, created_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: suppliers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.suppliers (id, name, contact_info, version, created_at, updated_at, deleted_at, address) FROM stdin;
a99ba743-d2a6-41bf-b96d-e565a1684da6	past hamrin drug store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
e4e18eac-e426-473f-9e8e-6a8d5cc8859c	past sarezh cosmotic	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
38bb605c-2c78-42a3-a098-d3ea69d582aa	Hawbir Cosmotic	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
864834a6-9cba-45f7-8667-d19cb4d6e40e	Q center	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
0b175730-1538-48f1-8ca0-ab3adebb11cd	BH-PHARMACIA	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
1dfa637c-3e54-4580-93f8-1719497a1f30	EMERGENCY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
8cb84354-3d3a-4b66-9f48-50de94ec24f1	Nutri Holland	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
7e0c6cec-ec86-4937-a480-6a0d416bd07c	dr razhan mandub	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
4feb10dd-d665-4e5f-b52d-772314b8b201	Crystal Sintific Drug Bureau	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
335db22f-c129-46e6-aae3-8ebdef577055	dr.dara	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
0e367448-7a41-48ff-b40c-fd0508cc2de0	bamo company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
9f846656-0f2c-427b-a7f7-181947581cfd	Silver Stone Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
303b785a-e1c3-41ad-a27e-0fffddc532a5	past hamrin drug store (dolar)	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
2fd05955-0a09-432b-93d5-4dd3312ad298	Q-center drug store (dolar)	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
516ed384-087e-4932-a9a4-7bc8d7550d4d	past general store-pharmacy	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
6b5d101d-10fd-425c-8ee5-7f0d628bd2df	dr zaman	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
25529c1a-e1f4-498a-bdbf-9053dfdb80bb	Dr rozhina	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
fc6c6afb-c28d-404a-9449-39dda2863117	past garmyan drug store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
b6d5c7a6-2e64-4dc9-9978-4a5fafaac0a6	sabah salim mandub	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
483b849b-946a-41c3-bdc8-83ad134914c3	sarwat gobany	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
2d93de56-1381-4737-9e6c-ab0b85b95fc8	peshangay daroon	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
c4385e87-0903-4fae-af9a-1169e0e102be	redoz company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
cd55681e-4c6c-4771-bb5b-123ff0f2e97e	crystal sintific drugs bureau	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
75a116b2-4351-40aa-aad7-a0c4b5be4114	dr hawkar	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
70fe8ffb-ae60-427f-828e-7a4263bf0f48	numulac milk	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
3dcdafd8-1884-42d3-89be-32d4b387d134	said qasm	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
7752756f-7e0a-4fa4-a85a-ee25deef1b5d	primalac	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
21205698-b47b-4739-98ea-d0df25fa7d97	past garrmian store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
5e609748-8f1a-4a91-be0b-cb3b2ec106ad	gegr mandub	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
65de238e-b08e-481c-9df5-1bc443d5dc27	hasan	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
789a62ae-9b7c-4f7d-bd27-1a1d4ec01718	abdulla mylan mandub	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
f822ac31-91cc-4c00-b42b-8d6c9b2df241	vip company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
148523dd-c165-4314-842a-862fca14c1b6	Q-center Dniester	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
67752337-7e31-44cf-8172-c9310f74835a	PAST Biotech-Q center	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
8f2b11ea-9b3d-42d9-9c60-f5738a87a95d	CASH	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
28772dbe-5ce9-40ca-9fbd-1d16bd52fdb5	extra BONUS	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
ccd9dc5e-4b6c-4348-b2b7-d61f76828d2a	roza show Q-center	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
e5a1a945-cd8e-4b22-808d-43fb24f71f40	sarkawt clinical	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
96ad13c0-d070-465f-a821-2421e8bea4cd	BIG RIVER PHARMA	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
12419419-f627-4f78-970b-ac3b861d960d	shakar ph	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
5845e231-c3d0-422b-8aab-1fff6a481aeb	ASA MEDICAL EQUIPMENT	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
6f166864-dd6c-4ad0-ab32-795e0a6c9377	Al-ehsan company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
9bfda54c-f8cd-4603-af3b-84f071bfc81e	Med land Q-Center	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
b454e16f-7521-46a0-a377-3a729cff94c9	Balactan Nutrition	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
c979bfa8-32b7-4dd7-9993-f54da2f1d4ac	Kaso Q-Center	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
19bb252d-c1ab-4500-bce4-b9704720981c	Q-Plus	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
144509ce-1d10-4644-8c72-4f28df42a0b9	past FROSHGAY GARMIAN	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
3aa16f5c-83ef-4776-bb8e-a88f6313211f	bwer Q-Center	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
a34e7239-4036-4a76-a04a-d7a11f584dbd	chwesa Q-Center	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
214a71a9-627c-4ee3-9ecd-f9f52bd93305	point Q-Center	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
8209b97f-f122-40fd-a290-b3abeeea87f2	cash q center	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
af3b7b31-73db-4687-b785-d19bd6c9bfb1	cash -Q-Center	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
9d8c785b-549a-4d95-84d8-8fa1cdc1b42e	halmat co	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
cf1a6f0f-0ac7-4f6c-b6c8-f0c36bdbccb8	Quality Drug Store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
2fe293f7-99fe-4663-b606-320d8be44fdb	dawan show	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
a9aa46f0-e095-420d-8e1f-2698fb0fb0c2	qasser al-shafaa	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
d752d99b-271e-44df-b012-ba29b23c58bf	NOLANA COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
bbb6be4f-fe3e-4a89-b93b-01ca82d4767e	past general store-hawkar brzo pharmacy	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
6b36282e-6d31-4c36-8e92-78527bcb2516	Daro pharmacy	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
f4d8b640-a404-4a65-9e00-ee9b5d4b003e	MARKET	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
f37aa117-58ed-4a03-a8ad-79a3d79e6db7	dr ari	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
6dd4e96d-717e-4d03-af15-9fd001f49c88	A.M.A KOGAY AHMAD	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
7d56ef6a-914a-4684-a99a-41c85051811e	AL-jawhara	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
2b89cc31-483b-4b7c-a219-e180d99e9cfa	Holland star	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
6dda97ba-6a24-4b1d-a732-7b2b9276fc68	life pharmacy	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
11ed7c60-3dee-484f-934d-eda67047b032	Kogay Hiwa	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
83dcaddb-6cd8-41f4-8fc4-2b98c908c592	dniester company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
e1e0151f-2f97-49c9-9983-0e494147ea77	peshangay lana	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
2af2e08e-0394-42a4-84c6-eec45dfcba7c	SARDAM PHARMACY KALAR	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
49727f71-f2cf-453e-a62b-509fe43c3eec	menalac company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
8ff2f6be-d58e-419f-9e87-a05f53979e77	ELA SHOW	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
8d6b83fe-1d5f-4a07-bbe5-1be6c1436d41	BIOTECH-CASH	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
58990675-a87a-4568-ad36-ca924d97a1ee	Kaso-Cash	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
b8b8db88-3b77-479c-ac87-6754df4d33be	Garmyan drug Store (DINAR)	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
79ea89ea-1907-4b8f-8932-ab55dbba3302	Rud company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
8ad75cf5-077d-48b1-ae7d-1368a8023faa	Media drug store (Dolar)	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
38c55d12-3e9b-4f30-85d4-dc0b403614e5	Media drug stor (Dinar)	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
1ac3332c-2add-4f74-b641-4f678110eb40	BAHARI KAR	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
b23c03e1-a8e6-4ad2-a47d-39f0de8381a4	past Kalyan Dinar	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
8cab5204-a457-4ab0-9158-a081663cf525	past Kalyan Dolar	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
02af0cdc-9506-40ce-8ba5-073370772cf4	past Kalyan Cash-Dolar	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
034adcab-7787-47f8-8a54-40266dac0084	Kalyan Cash-Dinar	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
ab742323-aa7b-41f9-995e-e5a91b2d7e02	froshgay garmian dinar	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
4bac69a4-6b9b-4375-863b-82ddb274253d	Anwar sheikha - CASH	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
d062a7a9-87b4-4360-a063-3504e74489e8	HAMRIN DRUG STORE DINAR	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
c3623d62-8b77-49ff-b5ac-63c894114472	GENERAL STORE GMC HAWKAR/PHARMACY DINAR	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
87eb6115-197c-4349-9c6a-832fa88f6a29	GENERAL STORE PHARMACY DINAR	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
ff5f612c-84f9-403e-8cae-04d6e0934db1	PESHANGAY PZESHKY SAREZH DINAR	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
c6315808-4046-47f5-a55c-90d09f6dd793	Med land Cash	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
44dd4986-cc5d-423a-a0ab-18d0042e81f4	Operation	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
6eb12c21-7bac-4fd3-82f8-98016ab33f29	HOLLAND STAR DINAR	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
dcb5c59c-1135-4a9d-bf6f-77e505d759a2	EKLEEL Z.	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
bf492707-35a6-4343-a86b-a5068209186c	diagnostic way company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
5ea523f4-d58c-4042-a95e-576ff274cc23	triscom holland	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
58042fe6-145a-4c4f-b7ab-2874a53f3242	KOGAY ASEEL	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
b2a953f4-968e-47df-bfad-4228f1e6ee67	BAHARY KAR COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
471c7977-b64c-46fb-9eb3-1f17faf1f2b7	QUALITY DRUG STORE CASH DOLAR	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
07b0f7c1-4727-417f-8f6c-f6a638819b59	quality drug store dinar	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
8189dce5-6279-488d-97f1-0e3628ecdab9	Ampule Drug Store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
5d75962d-fa12-428a-8913-1e8ff70ceebe	NAWAZA PHARMACY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
f50c8418-7902-4434-b92d-af610580ef57	Dawa Store.	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
59a9dcc9-4804-44e4-8d56-735c85c42be0	MORA VIT	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
1a798323-f873-441a-8617-97b16ce6805e	BELAD COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
400d987e-56b7-4015-b256-864b066416c8	Dawa Store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
5bd53b14-48dd-403f-8823-72bde34b38ef	MD Pharma	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
18c5c125-9155-4f2b-a1d3-e10e2b04323a	Win & Finance	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
623255c5-fc4e-4932-a3ad-549ceb1dddb1	Maktab Farman	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
9545931e-ac69-4d87-b297-db90b0776c4d	shamalk medical	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
9a528efe-351f-4c70-bade-8acc41a7088a	Cumlaude Mucus LAB_Biotech	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
46f0ed9f-ff83-4213-811b-1e9592deacaf	KING MIL COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
e076f047-170b-46ae-940f-39b3170bd372	Med Time Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
beff9098-cd9b-4c3b-8e00-9d119a1daff6	velmed drug store-Dr Renas	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
d679a079-b01b-4cc7-bc1c-504e9cbd9dee	XORY AZMAR	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
22f33084-b4ff-4f7a-b5cc-fe112b07ec47	Farnam Medical Pharmaceutical	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
c4eed007-ba87-49b5-a319-42d4c8650e9e	FRNAM COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
c58b17ca-6fa4-4a9c-b825-87a739ae9297	Doctor Pharma	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
4aac4df9-309c-4163-bd89-03c99c5776dc	Sawa Pharmaceutical	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
dcc63e13-572f-4231-be9c-848be5bd9c14	grand pharma company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
82bbbdfc-0ae5-4a87-8e87-9bb234497b8d	Zhoren Drug Store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
24e265a3-b52f-410d-93d9-7f272e0e167e	Lazord Company-Soran 10%	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
c3ffb443-2c8c-4fd7-b2e2-5f0fd7cee85f	ASIL Store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
9c8c5136-a8ef-4da4-9273-5e4373f37810	GOIZHA DRUG STORE	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
be9bcb24-eded-4501-b262-586d7aa8b976	SARINAZ CO	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
1a716a0a-45b7-423f-9e30-941bf92f9aa6	ORCA Pharmaceutical Co	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
8d85fa5c-dfe9-4055-9ad1-26c23d3080b6	velmed drug store-Rebin	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
38215ea6-2197-4ba8-a84d-ac056b368991	HAWARI SLEMANI	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
6a7b4515-d305-4fe8-bc33-fef9be2fb655	BIOTECH CASH DINAR	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
8155f242-920d-4cdc-b6fe-e8e9857e5f2c	ashty drug store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
202143fd-02c3-49eb-909b-5b2eafcfba55	ROSES HOLDING	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
f5f2a8df-6c9f-48f7-b4af-5d4183471aa2	velmed Ds - Ayub 5%	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
bef759fb-9f58-4618-9b32-720552aafc9c	ORINDA	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
f6e774d1-bff7-4c6b-a9ef-65cef2843b89	biocure pahrma	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
fba668d3-0874-48b3-8d88-16248477b07e	Hale pharma 4%	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
088e51ca-3d2a-4a6f-be32-d02a5586a5ea	Pharma Art- Sabah	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
1530713d-e91f-4775-8132-998c594c9ba1	Shaqam Ds 10%	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
8b5a5918-483f-4e55-b959-447683f5d72b	technomed company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
ff2d316c-534f-46d5-b9a8-379ef770db7e	prepartion of human needs	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
bf7738ec-34da-45b7-8b5c-e0cc5f0e154a	Bandaw DS	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
a6b480b2-f0a9-48bd-900b-fc79ed118c37	Splended Co	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
595edeb4-0edc-422a-906a-eb65cc684284	MEADENT COMP 10%	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
d0846b3d-5044-4bee-be80-3d2c1e753c94	Labatec Group 10%	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
5365038e-41eb-4f0f-884a-2e449dfca86a	Global Care	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
71cee724-7c66-4d66-b3d7-989a8c0706d0	help Man Co	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
4a83af31-d036-4d43-b808-350fff096c25	HELP MAN COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
4e31aaa8-75f0-4a6d-9c2b-014e223acd89	Luminary Comp	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
95b3c374-fbce-49b2-9e70-a509135ebf47	GAYLAN GROUP	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
bcfe39d4-3c2b-4fcd-a1a8-191c1e9c4bc2	DANGEEN COMPANY B	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
697eeffb-29a1-4b66-92a0-9d1f15d2d407	marvelous pharma	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
56ef94ab-5c25-4924-aa91-3f75a7c0b41a	SAMA AL AJIAD CO.	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
4811c1bf-0485-4449-bf4b-edc6abb18e98	FPK Garmyan Ds	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
523676b1-81de-4442-bb5e-7b7b85b97593	high impulse medica	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
f5bda2a7-01c2-428f-b747-a85e15124d30	Heroz Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
f18f5983-a1bd-4b76-b547-209fb0964a1b	medical home	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
bfcf18ba-4fe9-447a-a165-18decfd7915d	CDC Pharmaceutical Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
33ed228b-dc9d-4290-bdae-eb64e16be7cc	vita life drug store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
28d2a5aa-dcee-4802-a62e-b3cd162c2887	Maktab Moon Scientific	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
7f78b113-f42a-47d6-a243-a1f80986ada7	MSP GROUP Pharmaceutical	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
4806b1b8-30bf-4259-b774-865cd4445e21	Farmagea Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
2265ec59-2513-4041-822c-0dfdb68c221c	Kargay Poshia	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
6875cba9-260d-4f9c-9103-0868bcce9ae2	Talent PHARMA	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
d620aaa6-2f7a-44a7-a2c1-2285c1c4ea19	Ufuq Zada - Comp	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
0cd1932a-03a5-460f-86a8-b3c81c89ed0a	Kosan Company 8%	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
1e1ee911-37fa-4e94-a04b-88b2f93b42c2	Top medical	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
34f02efa-6e48-4d4e-9018-3b5eeb8e37ff	Company Medbrain	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
6bb8203d-d9aa-4ff0-9dcd-7de08d1b176f	Ufuq Kurdistan Comp	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
64cd1ccb-d020-47e3-a02e-3e0521775271	Medical Line Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
b59b647b-8188-4ddf-acf2-36377045df3e	AQUA MED CO	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
7b7c5f3e-0e99-4647-8da6-5e49ea3be8b3	SCIENTIFIC EXPERTS COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
d4c8f74f-961e-46d1-aec9-b38366c7f1fd	NATRU VITA COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
33854f25-d025-4ab2-8067-c3f1286b268a	BIOREEN.IQ	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
72bce1ff-50f4-4d86-afbd-07484b514939	HAWKARY COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
fa4770e3-c47e-4d33-b5e9-0ec6dfe948b3	PIONEER COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
92b6824b-0811-437a-8237-c21e00436689	KOGAY HELYA	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
aa65a471-1cd7-4d98-b38d-04691a1d73d7	HEXAGON COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
9222ccca-a264-4901-8ab9-418e4e97d8ea	AL-MAA AL-MAEEN	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
2b39450f-e4cc-4ff9-abdc-ff84f4858444	Brand Pharma For Medical Products	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
df3078e3-3e72-4b4b-8a34-ed4fc7487bd7	Al-Turuk Tashkis Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
1a34b873-98d1-4ff8-92f2-efef7e1b81b8	Diamond Scientfic Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
4825425f-d282-4e9c-9ca4-07cb54d7772e	Msar Al-Qima Iraq	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
ed64497f-d57d-4a72-825f-38abcd4992df	HQM pharma	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
004f57e0-c35f-43b1-b0c3-24d6d8f0bbf7	V pharma	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
053fb507-3121-44a8-bfe1-41e516c8d811	Lavlakh - Duhok Branch	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
53a89a34-c456-47d3-a460-201687aa8f5e	Arista Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
048feca4-be53-4248-857c-515e2bf14c2c	NARP-HOLA	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
c86f7c2f-8898-4f7b-a0e5-402f471328dd	Tama pharma company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
5cd22c76-c618-46ad-b4c5-aa4f396e11ec	New Hazha Drug Store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
457107f0-6160-4896-a921-02e559a1babf	Lawand Kurdistan Ds	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
a8258d1b-dc2c-4909-9c9a-2928431ec57b	Alhayba Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
d4f619cf-0048-4a80-8089-c915b963ebc8	Kalar Medical Supplies	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
752f6afc-6273-4874-9b4b-bb3cc7a38637	Predict Pharma Ds	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
cd3d7c37-35a0-48f3-acd4-1a8ae2e2d2e3	Al-adma Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
2db4694e-d12a-42ae-9412-eb7c37f63589	CASTLE MEDICAL SUPPLIES	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
ea5b1e3a-3019-4824-913d-b4a08e243d8c	Deo Health Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
ca847452-06df-43d5-ab4f-5167b1027834	Audit	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
685b69b0-5fc1-42e6-8d6c-029a542d1393	brand pharma company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
5d31ba7e-93b0-46cd-a5c6-9777fc69666f	Peshangay Pzishki Yara	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
2f77cb99-041a-4cca-85fd-11d765ce6a06	Advance Medicine DS	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
83418f53-8593-4f8c-9fe1-8f2fb65d610a	ACTIVE REMEDY COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
309727ca-b30c-4e7f-b3d0-648a9e1eadb4	Zrgon Medical Supply	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
8d831194-bb3c-4341-b29e-8c42f5ccd44d	Turuq AL-TASHKIS	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
73b5d88a-19b1-45d1-a0a3-87b6b7f5d28a	KHZMAT Medical City	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
763085e5-21a2-40a2-a41f-d1342783882f	Accord Healthcare	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
414e90aa-65ad-4716-a844-6948500ce50b	life drops co	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
f627f827-d1e9-4d1d-b499-f202c0b7756e	Laylakh company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
a10f56f9-3b7e-4259-a401-7a86624d1960	lawani kurdistan drug store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
fc499a2e-a9da-4a38-b8a3-a41b0f51c011	company danst pharma	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
160d058a-e8e0-42ef-b281-76d7ea43ab30	Alwan Medical Supplies	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
457d6aff-f7ed-4557-86b2-7ac05d621321	Hawler Gold	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
a965be2f-b547-481a-b608-ff85295d9c91	AL RAWD COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
05f1431a-7cd7-4b72-9bd1-42ae8f09b29a	BARANY KURDISTAN DRUG STORE	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
47f30050-017b-49f7-bfe5-0bf343c42c20	Anji Scietific Bureu Pharma	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
f7b7f12f-6c40-4c30-a949-ad135a976f8b	Generis Pharmaceutical Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
a19e0877-398b-4218-9b61-abf59cf91950	MI.CA MEDICAL	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
6bca6502-e130-46ba-ada9-8750424ac607	at lifetime drug store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
26c7a462-e818-4017-b761-06b9d3bfc266	RETAJPHARMA	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
46921d08-229b-47e1-8f4c-50fea596c50a	Giant Pharma Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
ac416b12-1806-46b8-a1ac-8c0c57e1e944	Bilim Pharmaceutical Co	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
9d51750e-f9b8-4b00-b053-8ee2e040968a	J&A pharma	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
49474f5e-8299-4e0f-b691-d3620f658a1c	danst pharma	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
41aac08e-2bec-4c0e-9e4e-3111d2f9bc8e	life pharma	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
79071dc3-8b7d-4bdf-9f0e-86d5c918637d	ASAL AL-JABAL COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
6f8b5bed-f339-416f-869c-c5c29881c5ea	Derma - Line	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
33f65eac-2d1a-40da-91b4-aabeefb8248a	GULAN DRUG STORE	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
47bc7239-5a35-482c-849f-1a0d834a761e	SLC Scientific Bureau	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
472b3a48-83cc-4d9f-a1c2-f0143306b321	SALE ETHIFARM	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
99de1698-b211-4b92-956a-5818e567543c	THALIA NUTURAL BEAUTY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
16b8946b-701b-4e53-a608-5bad8168b1f4	hajei company medical supplay	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
7ec331d2-d5fc-4365-962a-dc09fa1a57aa	WARTE DRUG STORE	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
507d46e7-fa59-4751-9f8b-663ef887033f	PESHANGAY QALAY PZESHKY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
66e40c37-0b5e-494f-80f7-6dff892b5cff	RAHAM DRUG STORE	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
7570f7e2-89cc-4ad7-b98d-300042e07a46	PROTEOME COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
a9cf19c3-8c5f-40da-b079-8a81e3bae72f	PENJWEN GREEN COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
152dc45d-5869-4bfc-a0ca-475a74b216d4	AL-MAA AL-MAEEEN	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
6e6af9b5-337f-4458-b79d-d4ffae670fc0	FROSHGAY BRAYATE	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
b605dcee-aa1d-4f5d-b0b1-b804997584cd	MEDICAL INNOVATION VISION	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
4253b7e5-26af-4564-8859-1a6dfa6906bb	ENT Zone Comp	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
7a406be2-dcd8-4951-9910-aaa748f59cfe	Shnrwe Drug Store	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
35ce5852-d2b2-4f07-9574-1e95465f7839	CMC ENDOSCOPY UNIT	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
2ba025fd-9c4b-4729-8aae-3e79b8d901f7	Khaldar Medical Co.	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
0a90cb49-1a88-4ab6-8368-51d20d9e9ce9	Taer Nutrition Company	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
718a2224-eef7-47c5-ae43-ed67c80985b4	Moon Sciettific Bureau	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
29238d45-db95-4897-80ba-48ba393d66a6	bawaza plus	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
d0632453-8f68-42b2-94a8-1d2bd998b7ab	ALEILAJ ALNASHIT	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
9119b94e-df41-47d7-909f-960ad32d7cde	ACTIVE SHIELD COMPANY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
a6815105-faca-41e8-9ac0-0bcf61c8ba86	POINT HEALTH PHARMACEUTICAL	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
f1843dc6-35c0-4845-ac23-a065a29fe136	KALLE DRUG STORE	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
1d0170dc-fa6e-4393-b120-da7d502ca743	GOLDEN SINDYAN CO.	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
da261ad6-a8a5-4cfb-ae20-cfab6460283c	FROSHGAY XAWEN	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
613f6ee5-5194-463c-8265-314cdf901c4c	TURAB AL-SHEEMAL CO	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
b1848868-1cac-43a4-949e-81eab85189e5	PHARMACEUTICAL SUPPLY	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
93546419-2cb5-421f-a5cc-4ce06ea602db	BAKUR	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
72294c81-958a-4be6-a042-830badbd8bac	KOGAY DARMANI KOKAL	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
6f048d96-0b0d-4df1-a195-69e0f86adea9	ELIAVIT SUPRALIC	\N	1	2026-11-05 07:21:30.253+03	2026-11-05 07:21:30.253+03	\N	\N
9b188fbb-9f04-4d1b-8e28-7d386c11e3b2	hamren	07701234567	2	2026-11-10 13:46:24.158+03	2026-11-11 08:47:27.302+03	2026-11-11 08:47:27.302+03	kalar
bf2f69e9-785f-4105-9b50-9cd1c897b42a	Dr.Arkan . Hamren Ds 12%	\N	2	2026-11-05 07:21:30.253+03	2026-11-11 08:47:28.825+03	2026-11-11 08:47:28.825+03	\N
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, email, password_hash, role, created_at, updated_at, deleted_at, version, permissions) FROM stdin;
f2292402-cc74-4126-9627-99ef1fbd14ca	admin@admin.com	$argon2id$v=19$m=19456,t=2,p=1$Lttesb1IRyjF644NltrOGQ$QMczJnCDRMZM5KMsTyg2HWsPzarwahWYlJv2cC0fwsQ	Admin	2026-11-04 12:21:41.299417+03	2026-11-04 12:21:41.299417+03	\N	1	{}
29a5cc48-0bdb-4e5a-adb9-4c2f1178f8eb	test@test.com	$argon2id$v=19$m=19456,t=3,p=1$ZdNQMRnGmHsnHGJsEzfaIg$wGEmmljtGsvmh6eV5840/PVjkOHhSGxCTo9J2hjnEk0	Pharmacist	2026-11-10 09:25:41.042+03	2026-11-11 08:45:39.567+03	\N	4	{ACCESS_ORDERS,ACCESS_NOTEBOOK}
\.


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE SET; Schema: drizzle; Owner: -
--

SELECT pg_catalog.setval('drizzle.__drizzle_migrations_id_seq', 1, false);


--
-- Name: __drizzle_migrations __drizzle_migrations_pkey; Type: CONSTRAINT; Schema: drizzle; Owner: -
--

ALTER TABLE ONLY drizzle.__drizzle_migrations
    ADD CONSTRAINT __drizzle_migrations_pkey PRIMARY KEY (id);


--
-- Name: _prisma_migrations _prisma_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public._prisma_migrations
    ADD CONSTRAINT _prisma_migrations_pkey PRIMARY KEY (id);


--
-- Name: idempotency_keys idempotency_keys_user_id_key_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.idempotency_keys
    ADD CONSTRAINT idempotency_keys_user_id_key_pk PRIMARY KEY (user_id, key);


--
-- Name: invoice_sequences invoice_sequences_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoice_sequences
    ADD CONSTRAINT invoice_sequences_pkey PRIMARY KEY (series);


--
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- Name: notes notes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notes
    ADD CONSTRAINT notes_pkey PRIMARY KEY (id);


--
-- Name: order_sheets order_sheets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_sheets
    ADD CONSTRAINT order_sheets_pkey PRIMARY KEY (id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: purchase_order_lines purchase_order_lines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_order_lines
    ADD CONSTRAINT purchase_order_lines_pkey PRIMARY KEY (id);


--
-- Name: purchase_orders purchase_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_pkey PRIMARY KEY (id);


--
-- Name: purchase_requests purchase_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_requests
    ADD CONSTRAINT purchase_requests_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: special_orders special_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.special_orders
    ADD CONSTRAINT special_orders_pkey PRIMARY KEY (id);


--
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: idempotency_keys_created_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idempotency_keys_created_at_idx ON public.idempotency_keys USING btree (created_at);


--
-- Name: invoices_created_by_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX invoices_created_by_idx ON public.invoices USING btree (created_by, created_at, id);


--
-- Name: invoices_keyset_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX invoices_keyset_idx ON public.invoices USING btree (created_at, id);


--
-- Name: invoices_series_number_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX invoices_series_number_uq ON public.invoices USING btree (series, invoice_number);


--
-- Name: notes_created_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX notes_created_at_idx ON public.notes USING btree (created_at);


--
-- Name: notes_user_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX notes_user_status_idx ON public.notes USING btree (user_id, is_completed, created_at);


--
-- Name: order_sheets_created_by_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX order_sheets_created_by_idx ON public.order_sheets USING btree (created_by, created_at, id);


--
-- Name: order_sheets_invoice_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX order_sheets_invoice_idx ON public.order_sheets USING btree (invoice_id);


--
-- Name: order_sheets_keyset_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX order_sheets_keyset_idx ON public.order_sheets USING btree (created_at, id) WHERE (deleted_at IS NULL);


--
-- Name: order_sheets_pending_queue_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX order_sheets_pending_queue_idx ON public.order_sheets USING btree (created_at, id) WHERE ((status = 'pending'::public.order_sheet_status) AND (deleted_at IS NULL));


--
-- Name: order_sheets_product_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX order_sheets_product_idx ON public.order_sheets USING btree (product_id);


--
-- Name: products_barcode_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_barcode_idx ON public.products USING btree (barcode) WHERE (deleted_at IS NULL);


--
-- Name: products_deleted_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_deleted_at_idx ON public.products USING btree (deleted_at);


--
-- Name: products_deleted_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_deleted_created_idx ON public.products USING btree (deleted_at, created_at, id);


--
-- Name: products_item_name_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_item_name_idx ON public.products USING btree (item_name) WHERE (deleted_at IS NULL);


--
-- Name: products_item_name_trgm_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_item_name_trgm_idx ON public.products USING gin (item_name public.gin_trgm_ops);


--
-- Name: products_keyset_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_keyset_idx ON public.products USING btree (created_at, id) WHERE (deleted_at IS NULL);


--
-- Name: products_trade_name_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_trade_name_idx ON public.products USING btree (trade_name) WHERE (deleted_at IS NULL);


--
-- Name: products_trade_name_trgm_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_trade_name_trgm_idx ON public.products USING gin (trade_name public.gin_trgm_ops);


--
-- Name: purchase_order_lines_item_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_order_lines_item_idx ON public.purchase_order_lines USING btree (item_id);


--
-- Name: purchase_order_lines_po_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_order_lines_po_idx ON public.purchase_order_lines USING btree (purchase_order_id);


--
-- Name: purchase_order_lines_po_item_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX purchase_order_lines_po_item_uq ON public.purchase_order_lines USING btree (purchase_order_id, item_id);


--
-- Name: purchase_orders_keyset_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_orders_keyset_idx ON public.purchase_orders USING btree (created_at, id);


--
-- Name: purchase_orders_po_number_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX purchase_orders_po_number_uq ON public.purchase_orders USING btree (po_number);


--
-- Name: purchase_orders_series_sequence_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX purchase_orders_series_sequence_uq ON public.purchase_orders USING btree (series, po_sequence);


--
-- Name: purchase_orders_status_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_orders_status_created_idx ON public.purchase_orders USING btree (status, created_at, id);


--
-- Name: purchase_orders_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_orders_status_idx ON public.purchase_orders USING btree (status);


--
-- Name: purchase_orders_supplier_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_orders_supplier_created_idx ON public.purchase_orders USING btree (supplier_id, created_at, id);


--
-- Name: purchase_orders_supplier_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_orders_supplier_idx ON public.purchase_orders USING btree (supplier_id);


--
-- Name: purchase_requests_keyset_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_requests_keyset_idx ON public.purchase_requests USING btree (created_at, id);


--
-- Name: purchase_requests_open_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX purchase_requests_open_uq ON public.purchase_requests USING btree (product_id, requested_by) WHERE (status = 'Pending'::public.purchase_request_status);


--
-- Name: purchase_requests_po_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_requests_po_idx ON public.purchase_requests USING btree (purchase_order_id);


--
-- Name: purchase_requests_requested_by_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_requests_requested_by_idx ON public.purchase_requests USING btree (requested_by, created_at, id);


--
-- Name: purchase_requests_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_requests_status_idx ON public.purchase_requests USING btree (status, created_at, id);


--
-- Name: refresh_tokens_expires_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX refresh_tokens_expires_idx ON public.refresh_tokens USING btree (expires_at);


--
-- Name: refresh_tokens_family_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX refresh_tokens_family_idx ON public.refresh_tokens USING btree (family_id);


--
-- Name: refresh_tokens_hash_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX refresh_tokens_hash_uq ON public.refresh_tokens USING btree (token_hash);


--
-- Name: refresh_tokens_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX refresh_tokens_user_idx ON public.refresh_tokens USING btree (user_id);


--
-- Name: special_orders_keyset_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX special_orders_keyset_idx ON public.special_orders USING btree (created_at, id);


--
-- Name: special_orders_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX special_orders_status_idx ON public.special_orders USING btree (status, created_at, id);


--
-- Name: suppliers_deleted_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX suppliers_deleted_at_idx ON public.suppliers USING btree (deleted_at);


--
-- Name: suppliers_keyset_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX suppliers_keyset_idx ON public.suppliers USING btree (created_at, id);


--
-- Name: suppliers_name_active_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX suppliers_name_active_uq ON public.suppliers USING btree (lower((name)::text)) WHERE (deleted_at IS NULL);


--
-- Name: suppliers_name_trgm_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX suppliers_name_trgm_idx ON public.suppliers USING gin (name public.gin_trgm_ops);


--
-- Name: users_email_active_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_email_active_uq ON public.users USING btree (lower((email)::text)) WHERE (deleted_at IS NULL);


--
-- Name: idempotency_keys idempotency_keys_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.idempotency_keys
    ADD CONSTRAINT idempotency_keys_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: invoices invoices_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: invoices invoices_series_invoice_sequences_series_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_series_invoice_sequences_series_fk FOREIGN KEY (series) REFERENCES public.invoice_sequences(series) ON DELETE RESTRICT;


--
-- Name: notes notes_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notes
    ADD CONSTRAINT notes_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: order_sheets order_sheets_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_sheets
    ADD CONSTRAINT order_sheets_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: order_sheets order_sheets_invoice_id_invoices_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_sheets
    ADD CONSTRAINT order_sheets_invoice_id_invoices_id_fk FOREIGN KEY (invoice_id) REFERENCES public.invoices(id) ON DELETE RESTRICT;


--
-- Name: order_sheets order_sheets_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_sheets
    ADD CONSTRAINT order_sheets_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE RESTRICT;


--
-- Name: purchase_order_lines purchase_order_lines_item_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_order_lines
    ADD CONSTRAINT purchase_order_lines_item_id_products_id_fk FOREIGN KEY (item_id) REFERENCES public.products(id) ON DELETE RESTRICT;


--
-- Name: purchase_order_lines purchase_order_lines_purchase_order_id_purchase_orders_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_order_lines
    ADD CONSTRAINT purchase_order_lines_purchase_order_id_purchase_orders_id_fk FOREIGN KEY (purchase_order_id) REFERENCES public.purchase_orders(id) ON DELETE CASCADE;


--
-- Name: purchase_orders purchase_orders_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: purchase_orders purchase_orders_series_invoice_sequences_series_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_series_invoice_sequences_series_fk FOREIGN KEY (series) REFERENCES public.invoice_sequences(series) ON DELETE RESTRICT;


--
-- Name: purchase_orders purchase_orders_supplier_id_suppliers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_supplier_id_suppliers_id_fk FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id) ON DELETE RESTRICT;


--
-- Name: purchase_requests purchase_requests_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_requests
    ADD CONSTRAINT purchase_requests_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE RESTRICT;


--
-- Name: purchase_requests purchase_requests_purchase_order_id_purchase_orders_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_requests
    ADD CONSTRAINT purchase_requests_purchase_order_id_purchase_orders_id_fk FOREIGN KEY (purchase_order_id) REFERENCES public.purchase_orders(id) ON DELETE RESTRICT;


--
-- Name: purchase_requests purchase_requests_requested_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_requests
    ADD CONSTRAINT purchase_requests_requested_by_users_id_fk FOREIGN KEY (requested_by) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: refresh_tokens refresh_tokens_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: special_orders special_orders_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.special_orders
    ADD CONSTRAINT special_orders_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

