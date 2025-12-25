-- Flyway migration: add is_favorite column to saved_careers
-- Uses PostgreSQL boolean type
ALTER TABLE saved_careers
ADD COLUMN IF NOT EXISTS is_favorite boolean DEFAULT false NOT NULL;
