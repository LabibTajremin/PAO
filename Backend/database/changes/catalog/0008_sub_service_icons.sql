-- +goose Up
-- Each sub-service may show its own painting, named after what it is (a ceiling fan for fan
-- installation), instead of its service's. Without one the apps fall back to the service's
-- icon. icon_url is an admin upload, as for categories and services (ADR-0039, ADR-0052).
ALTER TABLE catalog.sub_services ADD COLUMN icon_key text;
ALTER TABLE catalog.sub_services ADD COLUMN icon_url text CHECK (icon_url IS NULL OR icon_url ~ '^https?://');

-- +goose Down
ALTER TABLE catalog.sub_services DROP COLUMN icon_url;
ALTER TABLE catalog.sub_services DROP COLUMN icon_key;
