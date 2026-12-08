-- +goose Up
-- Bazar list orders (P33, ADR-0051): a shopper buys the customer's own list.
ALTER TABLE catalog.services DROP CONSTRAINT services_service_model_check;
ALTER TABLE catalog.services ADD CONSTRAINT services_service_model_check
    CHECK (service_model IN ('on_demand', 'duration_hire', 'listing', 'partner_referral', 'scheduled_delivery', 'shopping_list'));

-- +goose Down
ALTER TABLE catalog.services DROP CONSTRAINT services_service_model_check;
ALTER TABLE catalog.services ADD CONSTRAINT services_service_model_check
    CHECK (service_model IN ('on_demand', 'duration_hire', 'listing', 'partner_referral', 'scheduled_delivery'));
