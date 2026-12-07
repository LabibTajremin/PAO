-- +goose Up
-- Present and permanent address from profile setup, read off the NID card (item 32). Both
-- optional: older profiles have neither.
ALTER TABLE customer.customers
    ADD COLUMN present_address   text CHECK (length(present_address) <= 300),
    ADD COLUMN permanent_address text CHECK (length(permanent_address) <= 300);

-- +goose Down
ALTER TABLE customer.customers DROP COLUMN present_address, DROP COLUMN permanent_address;
