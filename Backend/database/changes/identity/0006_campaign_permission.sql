-- +goose Up
-- Personal offers and messages to customers: the Inbox (C75) and A16 (ADR-0049).
INSERT INTO identity.permissions (name, description) VALUES
    ('campaign:manage', 'Send offers and messages to customers');

INSERT INTO identity.role_permissions (role, permission) VALUES
    ('super_admin', 'campaign:manage'),
    ('catalog_manager', 'campaign:manage');

INSERT INTO identity.screens (id, app, name) VALUES
    ('C75', 'customer', 'Inbox: offers and messages'),
    ('A16', 'admin', 'Offers and messages');

INSERT INTO identity.role_screens (role, screen_id) VALUES
    ('customer', 'C75'),
    ('super_admin', 'A16'),
    ('catalog_manager', 'A16');

-- +goose Down
DELETE FROM identity.role_screens WHERE screen_id IN ('C75', 'A16');
DELETE FROM identity.screens WHERE id IN ('C75', 'A16');
DELETE FROM identity.role_permissions WHERE permission = 'campaign:manage';
DELETE FROM identity.permissions WHERE name = 'campaign:manage';
