-- AlterTable
ALTER TABLE "products" DROP COLUMN IF EXISTS "sku";
ALTER TABLE "products" DROP COLUMN IF EXISTS "unit_price";
ALTER TABLE "products" ADD COLUMN IF NOT EXISTS "bonus" VARCHAR(64);
ALTER TABLE "products" ALTER COLUMN "barcode" DROP NOT NULL;
ALTER TABLE "products" ALTER COLUMN "trade_name" DROP NOT NULL;

-- AlterTable
ALTER TABLE "purchase_order_lines" ALTER COLUMN "sku" DROP NOT NULL;
ALTER TABLE "purchase_order_lines" ALTER COLUMN "barcode" DROP NOT NULL;
ALTER TABLE "purchase_order_lines" ALTER COLUMN "trade_name" DROP NOT NULL;

