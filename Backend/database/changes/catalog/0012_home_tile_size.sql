-- +goose Up
-- The admin may pin a home tile's card size (A15); null keeps the size its place gives
-- (1–2 large, 3–4 medium, 5–7 small), so every existing layout looks as before.
ALTER TABLE catalog.home_tiles
    ADD COLUMN size text CHECK (size IN ('large', 'medium', 'small'));

-- +goose Down
ALTER TABLE catalog.home_tiles DROP COLUMN size;
