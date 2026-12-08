# Booking area — endpoints

One entry per controller and its operations, with the authorisation attribute that matches
each operation's `x-permission` (see [authorisation](../../Architecture/authorization.md)).
Errors map through `BookingErrorMap`.

| Controller | Operations | Attribute |
|---|---|---|
| `CustomerBookingsController` | `POST /v1/customer/bookings` (201, Idempotency-Key), `GET …`, `GET …/{bookingId}`, `…/start-code`, `POST …/cancel`, `…/extras/decision`, `GET …/receipt` | `[Customer(Permission = "booking:create" / "booking:read:own" / "booking:cancel:own" / "booking:update:own")]` |
| `ProviderJobsController` | `GET /v1/provider/jobs`, `GET …/{bookingId}`, `POST …/accept`, `…/reject`, `…/on-the-way`, `…/arrived`, `…/start`, `…/extras`, `…/complete`, `…/cancel`, `GET …/receipt` | `[Merchant(Permission = "job:read:own" / "job:respond" / "job:progress")]` |
| `DiscoveryControllers` | the file holding the error map and the three controllers below | |
| `NearbyController` | `GET /v1/customer/providers/nearby` | `[Customer(Permission = "provider:browse")]` |
| `AdminBookingsController` | `GET /v1/admin/bookings`, `GET …/{bookingId}` | `[Admin(Permission = "booking:read:any")]` |
| `SubscriptionControllers` | the file holding the three subscription controllers below (ADR-0041) | |
| `CustomerSubscriptionsController` | `POST /v1/customer/subscriptions` (201, Idempotency-Key), `GET …`, `GET …/{subscriptionId}`, `POST …/pause`, `…/resume`, `…/cancel`, `PUT …/deliveries/{date}` | `[Customer(Permission = "booking:create" / "booking:read:own" / "booking:update:own" / "booking:cancel:own")]` |
| `ProviderSubscriptionsController` | `GET /v1/provider/subscriptions`, `GET …/{subscriptionId}`, `POST …/accept`, `…/decline`, `…/deliveries/{date}/decline`, `GET /v1/provider/deliveries` | `[Merchant(Permission = "job:read:own" / "job:respond")]` |
| `AdminSubscriptionsController` | `GET /v1/admin/subscriptions`, `GET …/{subscriptionId}` | `[Admin(Permission = "booking:read:any")]` |
| `EarningsController` | `GET /v1/provider/earnings/summary`, `…/jobs` | `[Merchant(Permission = "earnings:read:own")]` |
| `CustomerShoppingController` | `POST /v1/customer/bazar-orders`, `GET /v1/customer/bookings/{bookingId}/shopping-list` | `[Customer(Permission = "booking:create" / "booking:read:own")]` |
| `ProviderShoppingController` | `GET /v1/provider/jobs/{bookingId}/shopping-list`, `PUT …/shopping-receipt` | `[Merchant(Permission = "job:read:own" / "job:progress")]` |
| `CustomerCallsController` | `POST\|GET /v1/customer/bookings/{bookingId}/calls`, `POST /v1/customer/calls/{callId}/answer\|end` | `[Customer(Permission = "booking:read:own")]` |
| `ProviderCallsController` | `POST\|GET /v1/provider/jobs/{bookingId}/calls`, `POST /v1/provider/calls/{callId}/answer\|end` | `[Merchant(Permission = "job:read:own")]` |
| `CaterersController` | `GET /v1/customer/caterers`, `GET …/{providerId}` | `[Customer(Permission = "provider:browse")]` |

Reviews and reports on bookings belong to Rating and Admin.

Bazar orders and caterer search are in `BazarCateringControllers` (ADR-0051).
In-app calls are in `CallControllers` (ADR-0053).
