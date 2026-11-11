-- AlterEnum & Overhaul special_orders table
ALTER TABLE "special_orders" ALTER COLUMN "status" DROP DEFAULT;

-- Temporarily convert status to text to update values
ALTER TABLE "special_orders" ALTER COLUMN "status" TYPE TEXT USING "status"::text;

UPDATE "special_orders"
SET "status" = CASE
  WHEN "status" IN ('Pending', 'PENDING') THEN 'PENDING'
  WHEN "status" IN ('Ordered', 'ORDERED') THEN 'ORDERED'
  WHEN "status" IN ('Received', 'RESOLVED') THEN 'RESOLVED'
  WHEN "status" IN ('Cancelled', 'SOURCING') THEN 'SOURCING'
  ELSE 'PENDING'
END;

-- Drop old enum type and create new one with uppercase values
DROP TYPE IF EXISTS "special_order_status";
CREATE TYPE "special_order_status" AS ENUM ('PENDING', 'SOURCING', 'ORDERED', 'RESOLVED');

-- Re-cast status column to new enum
ALTER TABLE "special_orders" ALTER COLUMN "status" TYPE "special_order_status" USING "status"::"special_order_status";
ALTER TABLE "special_orders" ALTER COLUMN "status" SET DEFAULT 'PENDING';

-- Remove legacy columns
ALTER TABLE "special_orders" DROP COLUMN IF EXISTS "trade_or_spec";
ALTER TABLE "special_orders" DROP COLUMN IF EXISTS "quantity";
ALTER TABLE "special_orders" DROP COLUMN IF EXISTS "patient_name";
ALTER TABLE "special_orders" DROP COLUMN IF EXISTS "version";
ALTER TABLE "special_orders" ALTER COLUMN "created_by" DROP NOT NULL;
ALTER TABLE "special_orders" ALTER COLUMN "notes" TYPE TEXT;

