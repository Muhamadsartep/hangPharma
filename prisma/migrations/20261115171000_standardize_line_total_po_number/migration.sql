-- Drop generated expressions and standardize line_total and po_number columns
ALTER TABLE "order_sheets" ADD COLUMN IF NOT EXISTS "po_number" VARCHAR(64);
ALTER TABLE "order_sheets" ALTER COLUMN "line_total" DROP EXPRESSION IF EXISTS;
ALTER TABLE "order_sheets" ALTER COLUMN "line_total" SET DEFAULT 0;
ALTER TABLE "purchase_orders" ALTER COLUMN "po_number" DROP EXPRESSION IF EXISTS;
