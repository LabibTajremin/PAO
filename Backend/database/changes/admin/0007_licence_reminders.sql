-- +goose Up
-- The admin picks the days before a licence ends when its partner is reminded, and how often
-- an ended licence is mentioned again (ADR-0050); the seed keeps the earlier fixed rule.
ALTER TABLE admin.settings DROP CONSTRAINT settings_type_check;
ALTER TABLE admin.settings ADD CONSTRAINT settings_type_check
    CHECK (type IN ('integer', 'number', 'boolean', 'string', 'geojson', 'tagline', 'days'));
INSERT INTO admin.settings (key, value, type, description) VALUES
    ('verification.licence_reminder_days', '30,7,1', 'days',
     'Days before a licence ends when its partner is reminded, 1 to 8 days from 1 to 365'),
    ('verification.licence_expired_repeat_days', '7', 'integer',
     'Days between notices once a licence has ended, 1 to 90')
ON CONFLICT (key) DO NOTHING;

-- +goose Down
DELETE FROM admin.settings
WHERE key IN ('verification.licence_reminder_days', 'verification.licence_expired_repeat_days');
ALTER TABLE admin.settings DROP CONSTRAINT settings_type_check;
ALTER TABLE admin.settings ADD CONSTRAINT settings_type_check
    CHECK (type IN ('integer', 'number', 'boolean', 'string', 'geojson', 'tagline'));
