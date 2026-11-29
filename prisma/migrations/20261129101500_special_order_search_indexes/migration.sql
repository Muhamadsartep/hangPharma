-- CreateIndex
CREATE INDEX IF NOT EXISTS "special_orders_item_name_trgm_idx" ON "special_orders" USING gin ("item_name" gin_trgm_ops);

-- CreateIndex
CREATE INDEX IF NOT EXISTS "special_orders_notes_trgm_idx" ON "special_orders" USING gin ("notes" gin_trgm_ops);
