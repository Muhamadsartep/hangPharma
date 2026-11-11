-- CreateIndex
CREATE INDEX IF NOT EXISTS "products_item_name_idx" ON "products"("item_name") WHERE (deleted_at IS NULL);

-- CreateIndex
CREATE INDEX IF NOT EXISTS "products_trade_name_idx" ON "products"("trade_name") WHERE (deleted_at IS NULL);

