# Booking area — overview

Bookings and their state machine (PRD §5, docs/guides/booking-states.md): discovery with the fixed
price, requests with every snapshot copied in, acceptance, start codes, extras, completion,
cancellation, the timeout sweep, earnings and the admin bookings monitor.

Code: `src/PAO.Core/Areas/Booking/`; contracts: `src/PAO.Lib/Areas/Booking/`. Back to the [area index](../README.md).

## Services

| Service | Role |
|---|---|
| `IBookingSharedService` | The only way other areas reach Booking (`Services/Shared/`). |
| `BookingSharedService` | Its implementation. |
| `BookingStates` | the state table, tabs, who may cancel, when contacts are shared, line pricing, start codes (CSPRNG) |
| `BookingTransitions` | the moves (accept, reject, time out, cancel, advance, start, propose, decide, complete) with `Stamp` and `CodeLimits` |
| `BookingAccess` | loads and changes bookings for one party (others' bookings are not found) and fills the fields every event carries; `Side` |
| `BookingPricing` | bookable services, prices from one catalog read, the launch area, both sides' eligibility |
| `ShoppingLists` | Bazar lists (ADR-0051): checks and stores the list, shows it with signed photo links, records the receipt with the new total in one transaction, and refuses completing a Bazar job without one (`booking.receipt_missing`) |
| `Calls` | In-app calls (ADR-0053): rings the other side of an active booking with `CallStarted`, answers, hangs up (`CallMissed` when the caller gives up), lists the call log, and signs LiveKit tokens per call room through `LiveKitTokens` |
| `BookingPeers` | Catalog, Customer, Identity, Merchant, Verification, Media, Admin, Rating and Billing, resolved on first use; `EnsureCanAccept` is the one place Billing's due limit is checked before an accept (ADR-0035 §3) |
| `BookingSides` | what each side sees: the provider gets the exact address and either side the other's phone only after acceptance; support sees all |
| `BookingPaging` | keyset pages over (time, id) with one look-ahead row |
| `DeliveryCalendar` | a subscription's dates from its pattern in Asia/Dhaka (month ends fall on the last day, holidays left out, the count kept), cutoffs and windows as instants (ADR-0041) |
| `SubscriptionAccess` | loads and changes subscriptions for one party (others' are not found), stamps subscription events, reads the holidays setting and the next 31 days; the same file holds `DeliverySweepHook`, the `/__test/booking/deliveries` hook |
| `SubscriptionDays` | merges planned dates with stored exceptions and derives each date's status, from the booking once the sweep made one |
| `SubscriptionSides` | what each side sees of a subscription: phones and the exact address once accepted |
| `EarningsCalendar` | Asia/Dhaka days, Saturday weeks and months (P-08) |
| `BookingSubscriptions` | erasure on `identity.AccountDeleted` (see [events](events.md)) |

## Shared contract

| Method | Contract |
|---|---|
| `GetBooking` | Returns a booking with its parties and snapshots, or throws `booking.not_found`. |
| `CountActiveJobs` | Returns how many accepted-but-unfinished jobs the merchant has; the MVP allows one active ASAP job at a time (PRD §5). |
| `GetMerchantStats` | Returns completed jobs and recent merchant cancellations, for search cards and quality thresholds (D13). |
| `ListRecentBookings` | Returns a party's latest bookings for admin detail pages. |
| `FindCustomers` | Returns the customers a segment of bookings selects (service, any of up to five areas, idle days), with their latest such booking (A16). |
| `LatestBookings` | Returns given customers' latest booking (when and where), for campaign placeholders (A16). |

Mapping: `BookingMappingProfile`, `BookingRecordProfile`. Jobs: `BookingExpiryJob`, `MaterialiseDeliveriesJob` ([jobs](../../Operations/jobs.md)).

## Billing seams (P17 task 5)

- Accept: `AcceptBookingHandler` calls `BookingPeers.EnsureCanAccept` before the transition;
  while no `IBillingSharedService` is registered there is nothing to check.
- Completion: `booking.BookingCompleted` carries the merchant (`providerId`) and the final
  `totalPaisa`, which is what Billing debits its commission from (ADR-0035 §2).
- Bazar: `BookingCompleted` also carries `receiptPaisa`; Billing takes its commission from
  the total minus the receipt, so the groceries earn no commission (ADR-0051).
