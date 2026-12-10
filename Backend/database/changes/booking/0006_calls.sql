-- +goose Up
-- Free in-app calls between the two sides of an active booking (P34, ADR-0053). Numbers
-- never leave the server: the apps join a LiveKit room named after the call.
CREATE TABLE booking.calls (
    id          uuid        PRIMARY KEY,
    booking_id  uuid        NOT NULL REFERENCES booking.bookings (id) ON DELETE CASCADE,
    caller_id   uuid        NOT NULL,
    callee_id   uuid        NOT NULL,
    caller_side text        NOT NULL CHECK (caller_side IN ('customer', 'provider')),
    status      text        NOT NULL CHECK (status IN ('ringing', 'answered', 'ended', 'missed', 'declined')),
    started_at  timestamptz NOT NULL,
    answered_at timestamptz,
    ended_at    timestamptz
);

CREATE INDEX calls_booking_started_idx ON booking.calls (booking_id, started_at DESC);

-- +goose Down
DROP TABLE booking.calls;
