# Billing area — data

Schema `billing`, created by the scripts in `database/changes/billing/` ([database index](../../Database/README.md)).
EF models: `src/PAO.EF/Billing/BillingRecords.cs`.

| Table | Created by |
|---|---|
| `billing.ledger_entries` | `database/changes/billing/0001_init.sql` — `kind` `commission` (with `booking_id`, unique per `(booking_id, kind)`) or `payment` (with a unique `submission_id`); amounts are never negative, the kind gives the sign |
| `billing.payment_submissions` | `database/changes/billing/0001_init.sql` — `status` `pending`/`confirmed`/`rejected`, `reviewer_id`, `reason` (required when rejected), `created_at`, `reviewed_at` |
| `billing.payment_parts` | `database/changes/billing/0002_payment_parts.sql` — one row per (submission, service): the share, its own `status`, `reviewer_id`, `reviewed_at`; the nil service is money beyond every commission (ADR-0055) |
| `billing.ledger_entries.service_id` | `database/changes/billing/0002_payment_parts.sql` — the catalog service of a commission, backfilled from the booking |
| `billing.outbox` | `database/changes/billing/0001_init.sql` |
| `billing.processed_events` | `database/changes/billing/0001_init.sql` |

Other scripts of ADR-0035:

| Script | Change |
|---|---|
| `database/changes/booking/0002_payment_method.sql` | `booking.bookings.payment_method`, default and only value `cash_on_delivery`; shown as `paymentMethod` on booking views and receipts |
| `database/changes/admin/0002_billing_settings.sql` | settings `billing.commission_rate_bp` = 1000 and `billing.due_block_amount` = 50000 |
| `database/changes/identity/0003_billing_permission.sql` | permission `billing:manage` for `support_agent` and `super_admin` |
| `database/seed/catalog.yaml` | the Catering and Monthly Bazar categories with services, sub-services and fixed prices |

| Repository | Role |
|---|---|
| `BillingRepository` | the due totals in one query, the idempotent commission insert, submissions, the pending-only review (`UPDATE … WHERE status = 'pending' RETURNING`), credits and the outbox |
| `PaymentPartsRepository` | the commissions a payment settles, its parts, the per-part confirm, the payment search by merchants, year and section, and the section totals |
