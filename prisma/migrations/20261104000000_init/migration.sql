-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateExtension
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- CreateEnum
CREATE TYPE "user_role" AS ENUM ('Admin', 'Pharmacist', 'DataEntry');

-- CreateEnum
CREATE TYPE "order_sheet_status" AS ENUM ('pending', 'invoiced');

-- CreateEnum
CREATE TYPE "special_order_status" AS ENUM ('Pending', 'Ordered', 'Received', 'Cancelled');

-- CreateEnum
CREATE TYPE "purchase_request_status" AS ENUM ('Pending', 'Ordered', 'Cancelled');

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "email" VARCHAR(254) NOT NULL,
    "password_hash" TEXT NOT NULL,
    "role" "user_role" NOT NULL DEFAULT 'DataEntry',
    "version" INTEGER NOT NULL DEFAULT 1,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "products" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "sku" VARCHAR(64) NOT NULL,
    "barcode" VARCHAR(64) NOT NULL,
    "item_name" VARCHAR(255) NOT NULL,
    "trade_name" VARCHAR(255) NOT NULL,
    "unit_price" DECIMAL(15,2) NOT NULL,
    "stock" DECIMAL(15,2) NOT NULL DEFAULT 0,
    "version" INTEGER NOT NULL DEFAULT 1,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "products_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "products_unit_price_nonneg" CHECK ("products"."unit_price" >= 0),
    CONSTRAINT "products_stock_nonneg" CHECK ("products"."stock" >= 0),
    CONSTRAINT "products_barcode_nonempty" CHECK (char_length(btrim("products"."barcode")) > 0),
    CONSTRAINT "products_item_name_nonempty" CHECK (char_length(btrim("products"."item_name")) > 0),
    CONSTRAINT "products_trade_name_nonempty" CHECK (char_length(btrim("products"."trade_name")) > 0)
);

-- CreateTable
CREATE TABLE "invoice_sequences" (
    "series" VARCHAR(16) NOT NULL,
    "counter" BIGINT NOT NULL DEFAULT 0,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "invoice_sequences_pkey" PRIMARY KEY ("series"),
    CONSTRAINT "invoice_sequences_counter_nonneg" CHECK ("invoice_sequences"."counter" >= 0)
);

-- CreateTable
CREATE TABLE "invoices" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "series" VARCHAR(16) NOT NULL,
    "invoice_number" BIGINT NOT NULL,
    "total" DECIMAL(15,2) NOT NULL,
    "line_count" INTEGER NOT NULL,
    "created_by" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "invoices_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "invoices_number_pos" CHECK ("invoices"."invoice_number" > 0),
    CONSTRAINT "invoices_total_nonneg" CHECK ("invoices"."total" >= 0),
    CONSTRAINT "invoices_line_count_pos" CHECK ("invoices"."line_count" > 0)
);

-- CreateTable
CREATE TABLE "order_sheets" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "product_id" UUID NOT NULL,
    "quantity" DECIMAL(15,2) NOT NULL,
    "unit_price" DECIMAL(15,2) NOT NULL,
    "stock_snapshot" DECIMAL(15,2) NOT NULL,
    "line_total" DECIMAL(15,2) GENERATED ALWAYS AS (round((quantity * unit_price), 2)) STORED NOT NULL,
    "status" "order_sheet_status" NOT NULL DEFAULT 'pending',
    "notes" VARCHAR(2000),
    "invoice_id" UUID,
    "created_by" UUID NOT NULL,
    "version" INTEGER NOT NULL DEFAULT 1,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "order_sheets_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "order_sheets_quantity_pos" CHECK ("order_sheets"."quantity" > 0),
    CONSTRAINT "order_sheets_unit_price_nonneg" CHECK ("order_sheets"."unit_price" >= 0),
    CONSTRAINT "order_sheets_invoice_consistency" CHECK (("order_sheets"."status" = 'invoiced') = ("order_sheets"."invoice_id" IS NOT NULL)),
    CONSTRAINT "order_sheets_invoiced_not_deleted" CHECK (NOT ("order_sheets"."status" = 'invoiced' AND "order_sheets"."deleted_at" IS NOT NULL))
);

-- CreateTable
CREATE TABLE "special_orders" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "item_name" VARCHAR(255) NOT NULL,
    "trade_or_spec" VARCHAR(255),
    "quantity" INTEGER NOT NULL,
    "patient_name" VARCHAR(255),
    "notes" VARCHAR(2000),
    "status" "special_order_status" NOT NULL DEFAULT 'Pending',
    "created_by" UUID NOT NULL,
    "version" INTEGER NOT NULL DEFAULT 1,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "special_orders_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "special_orders_quantity_pos" CHECK ("special_orders"."quantity" > 0),
    CONSTRAINT "special_orders_item_name_nonempty" CHECK (char_length(btrim("special_orders"."item_name")) > 0)
);

-- CreateTable
CREATE TABLE "suppliers" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" VARCHAR(255) NOT NULL,
    "contact_info" VARCHAR(255),
    "address" VARCHAR(500),
    "version" INTEGER NOT NULL DEFAULT 1,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "suppliers_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "suppliers_name_nonempty" CHECK (char_length(btrim("suppliers"."name")) > 0)
);

-- CreateTable
CREATE TABLE "purchase_orders" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "series" VARCHAR(16) NOT NULL,
    "po_sequence" BIGINT NOT NULL,
    "po_number" VARCHAR(40) GENERATED ALWAYS AS ((series || '-' || CASE WHEN (po_sequence < 1000000) THEN lpad((po_sequence)::text, 6, '0') ELSE (po_sequence)::text END)) STORED NOT NULL,
    "supplier_id" UUID NOT NULL,
    "supplier_name" VARCHAR(255) NOT NULL,
    "supplier_contact" VARCHAR(255),
    "supplier_address" VARCHAR(500),
    "notes" VARCHAR(2000),
    "line_count" INTEGER NOT NULL,
    "created_by" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "purchase_orders_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "purchase_orders_sequence_pos" CHECK ("purchase_orders"."po_sequence" > 0),
    CONSTRAINT "purchase_orders_line_count_pos" CHECK ("purchase_orders"."line_count" > 0)
);

-- CreateTable
CREATE TABLE "purchase_requests" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "product_id" UUID NOT NULL,
    "quantity" DECIMAL(15,2) NOT NULL,
    "notes" VARCHAR(2000),
    "status" "purchase_request_status" NOT NULL DEFAULT 'Pending',
    "requested_by" UUID NOT NULL,
    "purchase_order_id" UUID,
    "version" INTEGER NOT NULL DEFAULT 1,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "purchase_requests_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "purchase_requests_quantity_pos" CHECK ("purchase_requests"."quantity" > 0),
    CONSTRAINT "purchase_requests_po_consistency" CHECK (("purchase_requests"."status" = 'Ordered') = ("purchase_requests"."purchase_order_id" IS NOT NULL))
);

-- CreateTable
CREATE TABLE "purchase_order_lines" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "purchase_order_id" UUID NOT NULL,
    "item_id" UUID NOT NULL,
    "sku" VARCHAR(64) NOT NULL,
    "barcode" VARCHAR(64) NOT NULL,
    "item_name" VARCHAR(255) NOT NULL,
    "trade_name" VARCHAR(255) NOT NULL,
    "quantity" DECIMAL(15,2) NOT NULL,
    "request_count" INTEGER NOT NULL,

    CONSTRAINT "purchase_order_lines_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "purchase_order_lines_quantity_pos" CHECK ("purchase_order_lines"."quantity" > 0),
    CONSTRAINT "purchase_order_lines_request_count_pos" CHECK ("purchase_order_lines"."request_count" > 0)
);

-- CreateTable
CREATE TABLE "refresh_tokens" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "family_id" UUID NOT NULL,
    "token_hash" CHAR(64) NOT NULL,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "session_expires_at" TIMESTAMPTZ(6) NOT NULL,
    "revoked_at" TIMESTAMPTZ(6),
    "revoked_reason" VARCHAR(16),
    "replaced_by_id" UUID,
    "user_agent" VARCHAR(512),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "refresh_tokens_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "refresh_tokens_expiry_bounded" CHECK ("refresh_tokens"."expires_at" <= "refresh_tokens"."session_expires_at"),
    CONSTRAINT "refresh_tokens_revocation_consistency" CHECK (("refresh_tokens"."revoked_at" IS NULL) = ("refresh_tokens"."revoked_reason" IS NULL))
);

-- CreateTable
CREATE TABLE "idempotency_keys" (
    "user_id" UUID NOT NULL,
    "key" VARCHAR(128) NOT NULL,
    "scope" VARCHAR(64) NOT NULL,
    "request_hash" CHAR(64) NOT NULL,
    "response_status" SMALLINT,
    "response_body" JSONB,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "idempotency_keys_user_id_key_pk" PRIMARY KEY ("user_id","key")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_email_active_uq" ON "users" (lower("email")) WHERE "users"."deleted_at" IS NULL;

-- CreateIndex
CREATE UNIQUE INDEX "products_sku_active_uq" ON "products"("sku") WHERE "products"."deleted_at" IS NULL;

-- CreateIndex
CREATE INDEX "products_barcode_idx" ON "products"("barcode") WHERE "products"."deleted_at" IS NULL;

-- CreateIndex
CREATE INDEX "products_keyset_idx" ON "products"("created_at", "id") WHERE "products"."deleted_at" IS NULL;

-- CreateIndex
CREATE INDEX "products_item_name_trgm_idx" ON "products" USING gin ("item_name" gin_trgm_ops);

-- CreateIndex
CREATE INDEX "products_trade_name_trgm_idx" ON "products" USING gin ("trade_name" gin_trgm_ops);

-- CreateIndex
CREATE INDEX "invoices_keyset_idx" ON "invoices"("created_at", "id");

-- CreateIndex
CREATE INDEX "invoices_created_by_idx" ON "invoices"("created_by", "created_at", "id");

-- CreateIndex
CREATE UNIQUE INDEX "invoices_series_number_uq" ON "invoices"("series", "invoice_number");

-- CreateIndex
CREATE INDEX "order_sheets_pending_queue_idx" ON "order_sheets"("created_at", "id") WHERE "order_sheets"."status" = 'pending' AND "order_sheets"."deleted_at" IS NULL;

-- CreateIndex
CREATE INDEX "order_sheets_keyset_idx" ON "order_sheets"("created_at", "id") WHERE "order_sheets"."deleted_at" IS NULL;

-- CreateIndex
CREATE INDEX "order_sheets_created_by_idx" ON "order_sheets"("created_by", "created_at", "id");

-- CreateIndex
CREATE INDEX "order_sheets_invoice_idx" ON "order_sheets"("invoice_id");

-- CreateIndex
CREATE INDEX "order_sheets_product_idx" ON "order_sheets"("product_id");

-- CreateIndex
CREATE INDEX "special_orders_keyset_idx" ON "special_orders"("created_at", "id");

-- CreateIndex
CREATE INDEX "special_orders_created_by_idx" ON "special_orders"("created_by", "created_at", "id");

-- CreateIndex
CREATE INDEX "special_orders_status_idx" ON "special_orders"("status", "created_at", "id");

-- CreateIndex
CREATE UNIQUE INDEX "suppliers_name_active_uq" ON "suppliers" (lower("name")) WHERE "suppliers"."deleted_at" IS NULL;

-- CreateIndex
CREATE INDEX "suppliers_name_trgm_idx" ON "suppliers" USING gin ("name" gin_trgm_ops);

-- CreateIndex
CREATE INDEX "purchase_orders_keyset_idx" ON "purchase_orders"("created_at", "id");

-- CreateIndex
CREATE INDEX "purchase_orders_supplier_idx" ON "purchase_orders"("supplier_id");

-- CreateIndex
CREATE UNIQUE INDEX "purchase_orders_series_sequence_uq" ON "purchase_orders"("series", "po_sequence");

-- CreateIndex
CREATE UNIQUE INDEX "purchase_orders_po_number_uq" ON "purchase_orders"("po_number");

-- CreateIndex
CREATE UNIQUE INDEX "purchase_requests_open_uq" ON "purchase_requests"("product_id", "requested_by") WHERE "purchase_requests"."status" = 'Pending';

-- CreateIndex
CREATE INDEX "purchase_requests_keyset_idx" ON "purchase_requests"("created_at", "id");

-- CreateIndex
CREATE INDEX "purchase_requests_status_idx" ON "purchase_requests"("status", "created_at", "id");

-- CreateIndex
CREATE INDEX "purchase_requests_requested_by_idx" ON "purchase_requests"("requested_by", "created_at", "id");

-- CreateIndex
CREATE INDEX "purchase_requests_po_idx" ON "purchase_requests"("purchase_order_id");

-- CreateIndex
CREATE INDEX "purchase_order_lines_item_idx" ON "purchase_order_lines"("item_id");

-- CreateIndex
CREATE UNIQUE INDEX "purchase_order_lines_po_item_uq" ON "purchase_order_lines"("purchase_order_id", "item_id");

-- CreateIndex
CREATE UNIQUE INDEX "refresh_tokens_hash_uq" ON "refresh_tokens"("token_hash");

-- CreateIndex
CREATE INDEX "refresh_tokens_family_idx" ON "refresh_tokens"("family_id");

-- CreateIndex
CREATE INDEX "refresh_tokens_user_idx" ON "refresh_tokens"("user_id");

-- CreateIndex
CREATE INDEX "refresh_tokens_expires_idx" ON "refresh_tokens"("expires_at");

-- CreateIndex
CREATE INDEX "idempotency_keys_created_at_idx" ON "idempotency_keys"("created_at");

-- AddForeignKey
ALTER TABLE "invoices" ADD CONSTRAINT "invoices_series_invoice_sequences_series_fk" FOREIGN KEY ("series") REFERENCES "invoice_sequences"("series") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "invoices" ADD CONSTRAINT "invoices_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "order_sheets" ADD CONSTRAINT "order_sheets_product_id_products_id_fk" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "order_sheets" ADD CONSTRAINT "order_sheets_invoice_id_invoices_id_fk" FOREIGN KEY ("invoice_id") REFERENCES "invoices"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "order_sheets" ADD CONSTRAINT "order_sheets_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "special_orders" ADD CONSTRAINT "special_orders_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "purchase_orders" ADD CONSTRAINT "purchase_orders_series_invoice_sequences_series_fk" FOREIGN KEY ("series") REFERENCES "invoice_sequences"("series") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "purchase_orders" ADD CONSTRAINT "purchase_orders_supplier_id_suppliers_id_fk" FOREIGN KEY ("supplier_id") REFERENCES "suppliers"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "purchase_orders" ADD CONSTRAINT "purchase_orders_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "purchase_requests" ADD CONSTRAINT "purchase_requests_product_id_products_id_fk" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "purchase_requests" ADD CONSTRAINT "purchase_requests_requested_by_users_id_fk" FOREIGN KEY ("requested_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "purchase_requests" ADD CONSTRAINT "purchase_requests_purchase_order_id_purchase_orders_id_fk" FOREIGN KEY ("purchase_order_id") REFERENCES "purchase_orders"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "purchase_order_lines" ADD CONSTRAINT "purchase_order_lines_purchase_order_id_purchase_orders_id_fk" FOREIGN KEY ("purchase_order_id") REFERENCES "purchase_orders"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "purchase_order_lines" ADD CONSTRAINT "purchase_order_lines_item_id_products_id_fk" FOREIGN KEY ("item_id") REFERENCES "products"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "refresh_tokens" ADD CONSTRAINT "refresh_tokens_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "idempotency_keys" ADD CONSTRAINT "idempotency_keys_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- Seed default invoice series
INSERT INTO "invoice_sequences" ("series", "counter") VALUES ('INV', 0) ON CONFLICT ("series") DO NOTHING;
INSERT INTO "invoice_sequences" ("series", "counter") VALUES ('PO', 0) ON CONFLICT ("series") DO NOTHING;

-- Immutability triggers on invoices (gapless financial compliance)
CREATE OR REPLACE FUNCTION "invoices_immutable"() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'invoices are immutable (gapless numbering)' USING ERRCODE = '55000';
END;
$$;

CREATE TRIGGER "invoices_no_update_delete" BEFORE UPDATE OR DELETE ON "invoices"
  FOR EACH ROW EXECUTE FUNCTION "invoices_immutable"();

CREATE TRIGGER "invoices_no_truncate" BEFORE TRUNCATE ON "invoices"
  FOR EACH STATEMENT EXECUTE FUNCTION "invoices_immutable"();
