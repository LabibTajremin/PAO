-- +goose Up
-- Home layout (ADR-0046): the admin orders the home tiles of both apps, hides some and
-- badges others. Customer tiles are services (the key is the service id); partner tiles
-- are fixed screens. The ordinal decides the size: 1–2 large, 3–4 medium, 5–7 small.
CREATE TABLE catalog.home_tiles (
    app           text        NOT NULL CHECK (app IN ('customer', 'partner')),
    tile_key      text        NOT NULL CHECK (length(tile_key) BETWEEN 1 AND 60),
    ordinal       int         NOT NULL CHECK (ordinal >= 1),
    visible       boolean     NOT NULL DEFAULT true,
    badge_kind    text        CHECK (badge_kind IN ('promo', 'most_booked', 'new', 'custom')),
    badge_text_en text,
    badge_text_bn text,
    CHECK ((badge_text_en IS NULL) = (badge_text_bn IS NULL)),
    CHECK ((badge_kind = 'custom') = (badge_text_en IS NOT NULL)),
    updated_at    timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (app, tile_key)
);

-- The partner home of M15, in the owner's order; admins change it in A15b.
INSERT INTO catalog.home_tiles (app, tile_key, ordinal) VALUES
    ('partner', 'earnings', 1), ('partner', 'jobs', 2), ('partner', 'documents', 3),
    ('partner', 'schedule', 4), ('partner', 'ratings', 5), ('partner', 'training', 6),
    ('partner', 'help', 7);

-- +goose Down
DROP TABLE catalog.home_tiles;
