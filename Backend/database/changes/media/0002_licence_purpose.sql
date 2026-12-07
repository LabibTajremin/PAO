-- +goose Up
-- Licence photos (P31, ADR-0050).
ALTER TABLE media.objects DROP CONSTRAINT objects_purpose_check;
ALTER TABLE media.objects ADD CONSTRAINT objects_purpose_check CHECK (purpose IN ('avatar', 'nid_front', 'nid_back', 'selfie',
    'police_clearance', 'skill_proof', 'address_proof', 'complaint_photo', 'level2_photo', 'licence'));

-- +goose Down
ALTER TABLE media.objects DROP CONSTRAINT objects_purpose_check;
ALTER TABLE media.objects ADD CONSTRAINT objects_purpose_check CHECK (purpose IN ('avatar', 'nid_front', 'nid_back', 'selfie',
    'police_clearance', 'skill_proof', 'address_proof', 'complaint_photo', 'level2_photo'));
