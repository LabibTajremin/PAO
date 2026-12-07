-- +goose Up
-- Personal offers and messages to customers (A16, ADR-0049).
INSERT INTO identity.permissions (name, description) VALUES
    ('campaign:manage', 'Send offers and messages to customers');

INSERT INTO identity.role_permissions (role, permission) VALUES
    ('super_admin', 'campaign:manage'),
    ('catalog_manager', 'campaign:manage');

-- +goose Down
DELETE FROM identity.role_permissions WHERE permission = 'campaign:manage';
DELETE FROM identity.permissions WHERE name = 'campaign:manage';
