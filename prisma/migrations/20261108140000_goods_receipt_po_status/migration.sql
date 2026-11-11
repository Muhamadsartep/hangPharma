-- CreateEnum
CREATE TYPE "po_status" AS ENUM ('PENDING', 'PARTIAL', 'COMPLETED');

-- AlterTable
ALTER TABLE "purchase_orders" ADD COLUMN "status" "po_status" NOT NULL DEFAULT 'PENDING';

-- AlterTable
ALTER TABLE "purchase_order_lines" ADD COLUMN "is_received" BOOLEAN NOT NULL DEFAULT false;

-- CreateIndex
CREATE INDEX "purchase_orders_status_idx" ON "purchase_orders"("status");

