-- +goose Up
-- Inbox (C75) and campaigns (A16): personal offers and messages from the PAO team, apart
-- from the event notifications behind the bell (ADR-0049).
CREATE TABLE notification.inbox_campaigns (
    id                 uuid PRIMARY KEY,
    kind               text        NOT NULL CHECK (kind IN ('offer', 'message')),
    title              text        NOT NULL,
    body               text        NOT NULL,
    discount_percent   int         CHECK (discount_percent BETWEEN 1 AND 90),
    discount_cap_paisa bigint      CHECK (discount_cap_paisa > 0),
    code_prefix        text,
    offer_days         int         CHECK (offer_days BETWEEN 1 AND 365),
    audience           text        NOT NULL CHECK (audience IN ('one', 'segment', 'all')),
    customer_id        uuid,
    service_id         uuid,
    area               text,
    idle_days          int         CHECK (idle_days BETWEEN 1 AND 3650),
    push               boolean     NOT NULL DEFAULT false,
    send_at            timestamptz NOT NULL,
    status             text        NOT NULL DEFAULT 'scheduled' CHECK (status IN ('scheduled', 'sent')),
    recipients         int         NOT NULL DEFAULT 0,
    created_by         uuid        NOT NULL,
    created_at         timestamptz NOT NULL DEFAULT now(),
    sent_at            timestamptz
);
CREATE INDEX inbox_campaigns_due_idx ON notification.inbox_campaigns (send_at) WHERE status = 'scheduled';
CREATE INDEX inbox_campaigns_list_idx ON notification.inbox_campaigns (created_at DESC, id DESC);

-- One row per recipient: placeholders are already filled in and each offer has its own
-- single-use code.
CREATE TABLE notification.inbox_messages (
    id                 uuid PRIMARY KEY,
    recipient_id       uuid        NOT NULL,
    campaign_id        uuid        NOT NULL REFERENCES notification.inbox_campaigns (id) ON DELETE CASCADE,
    kind               text        NOT NULL CHECK (kind IN ('offer', 'message')),
    title              text        NOT NULL,
    body               text        NOT NULL,
    code               text UNIQUE,
    discount_percent   int,
    discount_cap_paisa bigint,
    expires_at         timestamptz,
    used_at            timestamptz,
    read_at            timestamptz,
    created_at         timestamptz NOT NULL DEFAULT now(),
    UNIQUE (campaign_id, recipient_id)
);
CREATE INDEX inbox_messages_list_idx ON notification.inbox_messages (recipient_id, created_at DESC, id DESC);
CREATE INDEX inbox_messages_unread_idx ON notification.inbox_messages (recipient_id) WHERE read_at IS NULL;

-- +goose Down
DROP TABLE notification.inbox_messages;
DROP TABLE notification.inbox_campaigns;
