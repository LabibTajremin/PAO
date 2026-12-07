-- +goose Up
-- The owner's tagline "যাহা চাও, তাহা পাও" in both languages (07-redesign-2026-12 item 5).
-- A tagline the admin already changed is kept.
UPDATE admin.settings SET value = '{"en":"যাহা চাও, তাহা পাও","bn":"যাহা চাও, তাহা পাও"}'
WHERE key = 'brand.tagline' AND value = '{"en":"Ask for it. PAO it.","bn":"যা চাও, তাই PAO"}';

-- +goose Down
UPDATE admin.settings SET value = '{"en":"Ask for it. PAO it.","bn":"যা চাও, তাই PAO"}'
WHERE key = 'brand.tagline' AND value = '{"en":"যাহা চাও, তাহা পাও","bn":"যাহা চাও, তাহা পাও"}';
