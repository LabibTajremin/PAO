# Booking area — features

One entry per feature folder (`Features/<Feature>/Commands|Queries/`): the use case, its
request, validator and handler. Overview: [overview.md](overview.md).

| Feature | Use case | Kind | Notes |
|---|---|---|---|
| `Requests` | `CreateBooking` | request with its own transaction | snapshots, price lines, idempotency key (a repeat returns the stored booking), DUPLICATE_BOOKING_REQUEST, PROVIDER_UNAVAILABLE, OUTSIDE_SERVICE_AREA, PROFILE_REQUIRED |
| `Respond` | `AcceptBooking`, `RejectBooking`, `CancelBooking` | command | provider and row locks; ACCEPT_DEADLINE_PASSED, ACTIVE_JOB_EXISTS, CANCELLATION_NOT_ALLOWED; reasons stored as `reason: note` |
| `Respond` | `ExpireDueRequests` | request | the `booking.expire_requests` sweep; each request times out in its own transaction |
| `Progress` | `AdvanceJob`, `ProposeExtras`, `DecideExtras`, `CompleteJob` | command | on the way, arrived, catalog extras, cash confirmation (D4) |
| `Progress` | `StartJob` | request with its own transaction | a wrong code is saved before START_CODE_INVALID is reported, so the lockout survives retries |
| `Read` | `GetBooking`, `GetStartCode`, `GetReceipt`, `ListBookings` | query | per side, `reviewedByMe` from Rating for completed bookings; tabs |
| `Monitor` | `MonitorBookings`, `GetSupportBooking` | query | admin filters by status, service, area and Dhaka dates (A-06) |
| `Discovery` | `FindNearbyProviders` | query | the fixed price and verified, online providers (C10) |
| `Earnings` | `GetEarningsSummary`, `ListEarningsJobs` | query | every day of the period; jobs default to this month |
| `Erasure` | `EraseBookingSnapshots` | command | blanks a deleted account's details in bookings and subscriptions (PRD §11) |
| `Subscriptions` | `CreateSubscription` | request with its own transaction | a scheduled-delivery order (ADR-0041): pattern, window and quantity checked against the service's schedule, lead time and cutoff (`booking.lead_time`), idempotency key |
| `Subscriptions` | `SetSubscriptionStatus`, `ChangeDelivery` | command | the customer pauses, resumes or cancels; skips, brings back or changes one date before its cutoff (DELIVERY_CUTOFF_PASSED) |
| `Subscriptions` | `AcceptSubscription`, `DeclineSubscription`, `DeclineDelivery` | command | the merchant answers once (the due limit applies) and may decline single dates before their cutoff |
| `Subscriptions` | `ListSubscriptions`, `GetSubscription`, `ListProviderDeliveries` | query | per side or for support; the next 31 days of dates; the merchant's deliveries over at most 62 days |
| `Subscriptions` | `MaterialiseDeliveries` | request | the `booking.materialise_deliveries` sweep: dates past their cutoff become accepted bookings, one transaction and key per date; the last date finishes the subscription |
| `Shopping` | `CreateBazarOrder`, `GetShoppingList`, `SaveShoppingReceipt` | command/query | Bazar orders (C71, ADR-0051): the booking with the shopper fee, then its list (1–40 items, a ৳100–৳50,000 budget, an optional `bazar_list` photo; a retry with the key stores a missing list); the shopper records the receipt (up to the budget, 1–5 `receipt` photos) while in progress, and the total becomes fee plus receipt |
| `Calls` | `StartCall`, `AnswerCall`, `EndCall`, `ListCalls` | command/query | Free in-app calls (C74, M40, ADR-0053): either side of an accepted-to-in-progress booking rings the other (`booking.call_not_allowed` otherwise), the callee answers, either hangs up (unanswered: missed by the caller, declined by the callee); each party gets a LiveKit token for the call's room only, never the other's number |
| `Discovery` | `FindCaterers`, `GetCaterer` | query | caterers (C72, C73): online, verified partners of the service within 15 km whose setup matches office or party and the day and whose own radius reaches the customer, nearest first, with approved menu photos only |
