-- Drop the non-negative stock check constraint to allow negative stock / backorders
ALTER TABLE "products" DROP CONSTRAINT IF EXISTS "products_stock_nonneg";

