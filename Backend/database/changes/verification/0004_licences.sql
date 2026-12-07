-- +goose Up
-- A partner's licence for one service (P31, ADR-0050). An expired licence does not stop
-- jobs; customers see it and the partner is reminded until it is renewed.
CREATE TABLE verification.licences (
    provider_id      uuid        NOT NULL,
    service_id       uuid        NOT NULL,
    licence_type_id  uuid        NOT NULL,
    number           text        NOT NULL,
    expires_on       date        NOT NULL,
    media_ids        uuid[]      NOT NULL,
    status           text        NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    rejection_reason text,
    reminded_days    int,
    reminded_on      date,
    created_at       timestamptz NOT NULL DEFAULT now(),
    updated_at       timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (provider_id, service_id)
);
CREATE INDEX licences_expiry_idx ON verification.licences (expires_on);
CREATE INDEX licences_service_idx ON verification.licences (service_id);

-- +goose Down
DROP TABLE verification.licences;
