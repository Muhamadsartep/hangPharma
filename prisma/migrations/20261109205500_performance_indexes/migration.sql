-- CreateIndex
CREATE INDEX IF NOT EXISTS "products_deleted_at_idx" ON "products"("deleted_at");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "products_deleted_created_idx" ON "products"("deleted_at", "created_at" DESC, "id" DESC);

-- CreateIndex
CREATE INDEX IF NOT EXISTS "suppliers_deleted_at_idx" ON "suppliers"("deleted_at");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "suppliers_keyset_idx" ON "suppliers"("created_at" DESC, "id" DESC);

-- CreateIndex
CREATE INDEX IF NOT EXISTS "purchase_orders_status_created_idx" ON "purchase_orders"("status", "created_at" DESC, "id" DESC);

-- CreateIndex
CREATE INDEX IF NOT EXISTS "purchase_orders_supplier_created_idx" ON "purchase_orders"("supplier_id", "created_at" DESC, "id" DESC);

-- CreateIndex
CREATE INDEX IF NOT EXISTS "purchase_order_lines_po_idx" ON "purchase_order_lines"("purchase_order_id");
