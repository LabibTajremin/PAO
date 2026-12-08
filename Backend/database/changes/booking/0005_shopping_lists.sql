-- +goose Up
-- The list, budget and receipt of a Bazar order (P33, ADR-0051). The booking row keeps the
-- total (the shopper fee, plus the receipt once recorded).
CREATE TABLE booking.shopping_lists (
    booking_id        uuid        PRIMARY KEY REFERENCES booking.bookings (id) ON DELETE CASCADE,
    items             jsonb       NOT NULL,
    budget_paisa      bigint      NOT NULL CHECK (budget_paisa > 0),
    list_media_id     uuid,
    receipt_paisa     bigint      CHECK (receipt_paisa > 0),
    receipt_media_ids uuid[]      NOT NULL DEFAULT '{}',
    created_at        timestamptz NOT NULL DEFAULT now(),
    updated_at        timestamptz NOT NULL DEFAULT now()
);

-- +goose Down
DROP TABLE booking.shopping_lists;
