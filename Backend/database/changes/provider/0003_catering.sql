-- +goose Up
-- What, when and how far a caterer delivers, and their menu photos (P33, ADR-0051).
CREATE TABLE provider.caterer_profiles (
    provider_id uuid        PRIMARY KEY REFERENCES provider.providers (id) ON DELETE CASCADE,
    office      boolean     NOT NULL,
    party       boolean     NOT NULL,
    days        smallint[]  NOT NULL,
    radius_km   int         NOT NULL CHECK (radius_km BETWEEN 1 AND 15),
    min_boxes   int         NOT NULL CHECK (min_boxes > 0),
    min_guests  int         NOT NULL CHECK (min_guests > 0),
    updated_at  timestamptz NOT NULL DEFAULT now(),
    CHECK (office OR party)
);

-- Customers see a photo only once an admin approved it.
CREATE TABLE provider.menu_photos (
    id               uuid        PRIMARY KEY,
    provider_id      uuid        NOT NULL REFERENCES provider.providers (id) ON DELETE CASCADE,
    media_id         uuid        NOT NULL UNIQUE,
    status           text        NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    rejection_reason text,
    created_at       timestamptz NOT NULL DEFAULT now(),
    decided_at       timestamptz
);
CREATE INDEX menu_photos_provider_idx ON provider.menu_photos (provider_id, created_at);
CREATE INDEX menu_photos_status_idx ON provider.menu_photos (status, created_at);

-- +goose Down
DROP TABLE provider.menu_photos;
DROP TABLE provider.caterer_profiles;
