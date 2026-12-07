-- +goose Up
-- Verification by section (ADR-0047): reviewers see and decide only the sections their
-- roles grant; verifiers and super admins keep every section.
INSERT INTO identity.permissions (name, description) VALUES
    ('verification:review:all', 'Review every verification section'),
    ('verification:review:nid', 'Review the NID section'),
    ('verification:review:selfie', 'Review the live selfie section'),
    ('verification:review:police_clearance', 'Review the police clearance section'),
    ('verification:review:address', 'Review the address section'),
    ('verification:review:emergency_contact', 'Review the emergency contact section'),
    ('verification:review:skill_proof', 'Review the skill proof section'),
    ('verification:review:service_area', 'Review the service area section'),
    ('verification:review:code_of_conduct', 'Review the code of conduct section');

INSERT INTO identity.role_permissions (role, permission) VALUES
    ('verifier', 'verification:review:all'),
    ('super_admin', 'verification:review:all');

-- +goose Down
DELETE FROM identity.role_permissions WHERE permission LIKE 'verification:review:%';
DELETE FROM identity.permissions WHERE name LIKE 'verification:review:%';
