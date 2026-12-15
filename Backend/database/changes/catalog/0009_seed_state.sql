-- +goose Up
-- The last reference seed: its fingerprint lets the API seed at start only when the seed files
-- changed (SEED_ON_START), and its time tells a row the seed wrote from one an admin edited
-- since, which a later seed leaves alone (ADR-0056). One row at most.
CREATE TABLE catalog.seed_state (
    id          smallint PRIMARY KEY DEFAULT 1 CHECK (id = 1),
    fingerprint text NOT NULL,
    seeded_at   timestamptz NOT NULL
);

-- +goose Down
DROP TABLE catalog.seed_state;
