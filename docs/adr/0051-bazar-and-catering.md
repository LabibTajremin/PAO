# ADR-0051: Bazar list orders, caterer setup and menu photos

- Status: Accepted
- Date: 2026-12-08
- Source: owner requirements (07-redesign-2026-12.md items 20–23), phase P33.

## Context

Customers want a shopper to buy their own bazar list (C71) and to find a caterer for an
office lunch or a party (C72, C73). The Bazar charge is a fixed shopper fee set by the admin
plus the receipt amount (07 §2). Caterers say what they cater, on which days, how far they
deliver and their minimum order (M38). Their menu photos reach customers only after an admin
approves them (M39, A14). ADR-0035 and ADR-0041 already seed Catering and Monthly Bazar as
scheduled deliveries with fixed prices; those stay as they are.

## Decision

1. **A new service model, `shopping_list`.** Catalog accepts it like `on_demand`. The seed adds
   the service *Bazar shopping* to the Monthly Bazar category with one sub-service, *Shopper
   fee*. Its price is the fixed fee, so admins change it where they change every other price,
   and a percentage later needs no schema change.
2. **A Bazar order is a booking plus a list.** `POST /v1/customer/bazar-orders` takes the usual
   booking body (the shopper fee as its one item) and the list: 1–40 items (name up to 60
   characters, quantity up to 20), a budget of ৳100–৳50,000 and an optional photo of a
   handwritten list (new upload purpose `bazar_list`). The booking is created first, with its
   idempotency key; the list goes into `booking.shopping_lists` keyed by the booking and is
   inserted with `ON CONFLICT DO NOTHING`. A retry with the same key therefore completes an
   order whose list insert failed. The plain booking endpoint refuses `shopping_list` services,
   so no Bazar booking exists without a list for long.
3. **The receipt.** While the job is in progress, the shopper records the receipt amount
   (৳1 up to the budget) and 1–5 receipt photos (purpose `receipt`) with
   `PUT /v1/provider/jobs/{id}/shopping-receipt`. The booking total becomes the fee plus the receipt.
   It can be recorded again until completion. Completion without a receipt is refused with
   `booking.receipt_missing`. `BookingCompleted` carries `receiptPaisa`. Billing takes its
   commission from the total minus the receipt: the platform earns on the fee, not on the
   groceries.
4. **Caterer setup.** Merchant owns `provider.caterer_profiles`: office and/or party, the days
   (0 = Sunday … 6 = Saturday), a delivery radius of 1–15 km from the home base, and minimum
   boxes and guests. Without a profile, a partner does not appear in catering search.
5. **Menu photos.** Merchant owns `provider.menu_photos`. A partner adds up to 12 photos
   (purpose `menu_photo`); each one waits as `pending` until an admin with
   `verification:review` approves it, or rejects it with a reason (A14). Customers see only
   approved photos. Deleting a photo removes the file.
6. **Catering search.** `GET /v1/customer/caterers` takes a catering service, office or party,
   an optional day and a point or saved address. It lists online, verified partners who offer
   the service, have a matching profile and whose radius reaches the customer, nearest first.
   Each card has the first approved photo; the app shows "from ৳…" from the service's
   catalog prices, which are the same for every caterer.
   `GET /v1/customer/caterers/{id}` adds the minimums and every approved photo. Ordering uses
   the existing subscription flow of ADR-0041 with that partner.

## Consequences

- The list insert is a separate transaction from the booking; the idempotent retry covers the
  gap. Moving the list into the booking row would need changes to every booking query.
- Every caterer offers the same catalog prices (ADR-0035); per-caterer menus are a later step.
- Needs the owner: whether a receipt may go over the budget, for example by 10%, once the
  customer agrees on the phone.
