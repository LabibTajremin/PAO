-- +goose Up
-- The admin writes a home tile's title and the line under it, so changing either reaches
-- every app at once, without an app update. Null keeps what the app derives: the service
-- name and its first sub-services for customer tiles, and the live counts on the partner's
-- Earnings and Job requests tiles.
ALTER TABLE catalog.home_tiles
    ADD COLUMN title_en    text CHECK (length(title_en) BETWEEN 1 AND 40),
    ADD COLUMN title_bn    text CHECK (length(title_bn) BETWEEN 1 AND 40),
    ADD COLUMN subtitle_en text CHECK (length(subtitle_en) BETWEEN 1 AND 60),
    ADD COLUMN subtitle_bn text CHECK (length(subtitle_bn) BETWEEN 1 AND 60),
    ADD CONSTRAINT home_tiles_title_pair CHECK ((title_en IS NULL) = (title_bn IS NULL)),
    ADD CONSTRAINT home_tiles_subtitle_pair CHECK ((subtitle_en IS NULL) = (subtitle_bn IS NULL));

-- The partner home text of M15; admins change it in A15b.
UPDATE catalog.home_tiles AS h
SET title_en = v.te, title_bn = v.tb, subtitle_en = v.se, subtitle_bn = v.sb
FROM (VALUES
    ('earnings', 'Earnings', 'আয়', NULL, NULL),
    ('jobs', 'Job requests', 'কাজের অনুরোধ', NULL, NULL),
    ('documents', 'Licences', 'লাইসেন্স', 'Keep them up to date', 'হালনাগাদ রাখুন'),
    ('schedule', 'Schedule', 'সময়সূচি', 'Set the hours you work', 'কাজের সময় ঠিক করুন'),
    ('ratings', 'Ratings', 'রেটিং', NULL, NULL),
    ('training', 'Training', 'প্রশিক্ষণ', NULL, NULL),
    ('help', 'Help', 'সাহায্য', NULL, NULL)
) AS v(k, te, tb, se, sb)
WHERE h.app = 'partner' AND h.tile_key = v.k;

-- +goose Down
ALTER TABLE catalog.home_tiles
    DROP COLUMN title_en, DROP COLUMN title_bn, DROP COLUMN subtitle_en, DROP COLUMN subtitle_bn;
