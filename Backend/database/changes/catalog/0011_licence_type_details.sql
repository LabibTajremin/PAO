-- +goose Up
-- A licence type says who issues it and which details partners type in (A12): a Bar
-- Council enrolment has a number but no end date, so the partner form and the expiry
-- reminders follow the type instead of asking every licence for both.
ALTER TABLE catalog.licence_types
    ADD COLUMN issued_by_en text CHECK (length(issued_by_en) BETWEEN 1 AND 80),
    ADD COLUMN issued_by_bn text CHECK (length(issued_by_bn) BETWEEN 1 AND 80),
    ADD COLUMN asks_number  boolean NOT NULL DEFAULT true,
    ADD COLUMN asks_expiry  boolean NOT NULL DEFAULT true,
    ADD CONSTRAINT licence_types_issued_by_pair CHECK ((issued_by_en IS NULL) = (issued_by_bn IS NULL));

-- +goose Down
ALTER TABLE catalog.licence_types
    DROP COLUMN issued_by_en, DROP COLUMN issued_by_bn, DROP COLUMN asks_number, DROP COLUMN asks_expiry;
