-- +goose Up
-- Payments split by service (owner, 2026-12-15): a payment settles the merchant's oldest
-- unpaid commissions first, and each commission belongs to the service of its booking, so a
-- payment has one part per service it settles. Each part is confirmed in that service's
-- section; the payment is credited once every part is.
ALTER TABLE billing.ledger_entries ADD COLUMN service_id uuid;

-- Commissions charged before the column existed: their booking still names the service.
-- Billing runs last in modules.json, so booking.bookings exists here.
UPDATE billing.ledger_entries l SET service_id = b.service_id
FROM booking.bookings b
WHERE l.kind = 'commission' AND l.booking_id = b.id AND l.service_id IS NULL;

-- service_id is the nil uuid for money that settles no commission (paid in advance, or
-- submitted before payments were split).
CREATE TABLE billing.payment_parts (
    submission_id uuid        NOT NULL REFERENCES billing.payment_submissions (id),
    service_id    uuid        NOT NULL,
    amount_paisa  bigint      NOT NULL CHECK (amount_paisa > 0),
    status        text        NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'rejected')),
    reviewer_id   uuid,
    reviewed_at   timestamptz,
    PRIMARY KEY (submission_id, service_id),
    CHECK ((status = 'pending') = (reviewed_at IS NULL))
);
-- A service's section lists its parts by status.
CREATE INDEX payment_parts_service_idx ON billing.payment_parts (service_id, status);

INSERT INTO billing.payment_parts (submission_id, service_id, amount_paisa, status, reviewer_id, reviewed_at)
SELECT id, '00000000-0000-0000-0000-000000000000', amount_paisa, status, reviewer_id, reviewed_at
FROM billing.payment_submissions;

-- +goose Down
DROP TABLE billing.payment_parts;
ALTER TABLE billing.ledger_entries DROP COLUMN service_id;
