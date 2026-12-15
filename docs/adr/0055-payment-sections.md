# ADR-0055: Payment sections by service

- Status: Accepted
- Date: 2026-12-15
- Source: owner request 2026-12-15 (admin payments), screen A19.

## Context

The owner wants to find a merchant's payments from the merchant's phone, newest first, and
to see payments sorted into sections per category (Electrical, Plumbing, …). A merchant
sends one amount that may settle commissions from several categories, so one payment can
belong to two or three sections. Each section's part is confirmed in its own section.

## Decision

1. **The tag is the catalog service** whose job earned the commission, as in ADR-0054. Each
   commission keeps its `service_id` (`billing/0002_payment_parts.sql`; older rows are
   backfilled from the booking).
2. **Automatic split.** When a merchant submits a payment, it is split FIFO over the
   merchant's commissions, oldest first, after skipping what earlier non-rejected payments
   already cover. Shares of the same service are merged. Money beyond every commission goes
   to the nil service id and shows as "Other". The parts are stored in
   `billing.payment_parts`, one row per (payment, service).
3. **Confirming per section.** `POST …/payments/{id}/parts/{serviceId}/confirm` confirms one
   part. The payment stays `pending` while any part waits. The last part confirms the whole
   payment: the ledger is credited once, for the full amount, and `billing.PaymentConfirmed`
   is published as before.
4. **Whole-payment decisions.** Confirm and reject still act on the whole payment and settle
   every part still waiting. Rejecting is all or nothing, because the merchant sent one
   amount.
5. **Finding payments.** `GET /v1/admin/billing/payments` takes `phone` (digits contained in
   the merchant's phone, through Merchant's shared search), `year` (Dhaka time) and
   `serviceId` (a section; `status` then filters that part). `GET …/payments/sections` gives
   each section's payment count, non-rejected total and waiting parts, busiest first.
   Payments carry the merchant's name and phone and their parts.

## Consequences

- Payments made before this release have a single "Other" part with their own status.
- The split is fixed when the payment is sent. A later rejection does not move other
  payments' parts.
