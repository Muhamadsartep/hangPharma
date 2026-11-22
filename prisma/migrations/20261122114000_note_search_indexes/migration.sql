-- CreateIndex
CREATE INDEX IF NOT EXISTS "notes_text_trgm_idx" ON "notes" USING gin ("text" gin_trgm_ops);
