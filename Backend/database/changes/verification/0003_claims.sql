-- +goose Up
-- "Claim next" (ADR-0047): who is working which partner's item in a section, until when.
CREATE TABLE verification.claims (
    provider_id uuid NOT NULL,
    item_type text NOT NULL,
    admin_id uuid NOT NULL,
    expires_at timestamptz NOT NULL,
    PRIMARY KEY (provider_id, item_type)
);

CREATE INDEX claims_admin_idx ON verification.claims (admin_id);

-- +goose Down
DROP TABLE verification.claims;
