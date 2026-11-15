-- AlterTable
ALTER TABLE "products" ADD COLUMN IF NOT EXISTS "has_issue" BOOLEAN NOT NULL DEFAULT false;
