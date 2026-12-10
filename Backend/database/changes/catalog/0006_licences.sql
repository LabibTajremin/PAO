-- +goose Up
-- Licence rules per service (P31, ADR-0050): the admin names licence types and says per
-- service whether a partner must, may or need not show one.
CREATE TABLE catalog.licence_types (
    id         uuid PRIMARY KEY,
    name_en    text        NOT NULL,
    name_bn    text        NOT NULL,
    active     boolean     NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE catalog.services
    ADD COLUMN licence_requirement text NOT NULL DEFAULT 'off' CHECK (licence_requirement IN ('off', 'optional', 'required')),
    ADD COLUMN licence_type_id uuid REFERENCES catalog.licence_types (id);

-- +goose Down
ALTER TABLE catalog.services DROP COLUMN licence_type_id, DROP COLUMN licence_requirement;
DROP TABLE catalog.licence_types;
