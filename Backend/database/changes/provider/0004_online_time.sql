-- +goose Up
-- Seconds each partner was online per Dhaka day, for the admin insights (owner request
-- 2026-12-08, ADR-0054). Presence itself lives in Redis and forgets; this keeps the total.
CREATE TABLE provider.online_days (
    provider_id uuid        NOT NULL REFERENCES provider.providers (id) ON DELETE CASCADE,
    day         date        NOT NULL,
    seconds     int         NOT NULL DEFAULT 0 CHECK (seconds >= 0),
    last_seen   timestamptz NOT NULL,
    PRIMARY KEY (provider_id, day)
);
CREATE INDEX online_days_day_idx ON provider.online_days (day, seconds DESC);

-- +goose Down
DROP TABLE provider.online_days;
