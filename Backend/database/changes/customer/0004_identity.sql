-- +goose Up
-- Identity details from profile setup (ADR-0045). All optional: profiles saved before the
-- redesign have none of them.
ALTER TABLE customer.customers
    ADD COLUMN gender             text  CHECK (gender IN ('male', 'female')),
    ADD COLUMN date_of_birth      date,
    ADD COLUMN email              text,
    ADD COLUMN nid_ciphertext     bytea,
    ADD COLUMN selfie_media_id    uuid,
    ADD COLUMN nid_front_media_id uuid,
    ADD COLUMN nid_back_media_id  uuid;

-- +goose Down
ALTER TABLE customer.customers
    DROP COLUMN gender, DROP COLUMN date_of_birth, DROP COLUMN email, DROP COLUMN nid_ciphertext,
    DROP COLUMN selfie_media_id, DROP COLUMN nid_front_media_id, DROP COLUMN nid_back_media_id;
