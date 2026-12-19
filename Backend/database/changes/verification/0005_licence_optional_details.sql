-- +goose Up
-- A licence keeps no number or end date when its type does not ask for one
-- (catalog/0011); such a licence never expires and gets no reminders.
ALTER TABLE verification.licences
    ALTER COLUMN number DROP NOT NULL,
    ALTER COLUMN expires_on DROP NOT NULL;

-- +goose Down
UPDATE verification.licences SET number = '' WHERE number IS NULL;
UPDATE verification.licences SET expires_on = DATE '9999-12-31' WHERE expires_on IS NULL;
ALTER TABLE verification.licences
    ALTER COLUMN number SET NOT NULL,
    ALTER COLUMN expires_on SET NOT NULL;
