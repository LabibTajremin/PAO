-- +goose Up
-- A16: a segment names up to five areas (any matches), and a campaign can wait as a draft
-- until the admin schedules or sends it.
ALTER TABLE notification.inbox_campaigns ADD COLUMN areas text[] NOT NULL DEFAULT '{}';
UPDATE notification.inbox_campaigns SET areas = ARRAY[area] WHERE area IS NOT NULL AND area <> '';
ALTER TABLE notification.inbox_campaigns DROP COLUMN area;
ALTER TABLE notification.inbox_campaigns ADD CONSTRAINT inbox_campaigns_areas_check
    CHECK (cardinality(areas) <= 5);
ALTER TABLE notification.inbox_campaigns DROP CONSTRAINT inbox_campaigns_status_check;
ALTER TABLE notification.inbox_campaigns ADD CONSTRAINT inbox_campaigns_status_check
    CHECK (status IN ('draft', 'scheduled', 'sent'));

-- +goose Down
-- Drafts have no older meaning; they are dropped, and only a segment's first area survives.
DELETE FROM notification.inbox_campaigns WHERE status = 'draft';
ALTER TABLE notification.inbox_campaigns DROP CONSTRAINT inbox_campaigns_status_check;
ALTER TABLE notification.inbox_campaigns ADD CONSTRAINT inbox_campaigns_status_check
    CHECK (status IN ('scheduled', 'sent'));
ALTER TABLE notification.inbox_campaigns ADD COLUMN area text;
UPDATE notification.inbox_campaigns SET area = areas[1] WHERE cardinality(areas) > 0;
ALTER TABLE notification.inbox_campaigns DROP CONSTRAINT inbox_campaigns_areas_check;
ALTER TABLE notification.inbox_campaigns DROP COLUMN areas;
