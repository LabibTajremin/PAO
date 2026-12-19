# Notification area — overview

Templates, the inbox, device tokens and delivery by push and SMS; subscribes to booking and verification events.

Code: `src/PAO.Core/Areas/Notification/`; contracts: `src/PAO.Lib/Areas/Notification/`. Back to the [area index](../README.md).

## Services

| Service | Role |
|---|---|
| `INotificationSharedService` | The only way other areas reach Notification (`Services/Shared/`); implemented by `NotificationSharedService`. Inbox and push are always used; SMS stays with Identity's one-time codes. |
| `NotificationTemplates` | Every message in English and Bangla; any language but `en` reads as Bangla. |
| `NotificationSender` | Stores once per (recipient, dedupe key), then pushes to the newest ten devices; dead tokens are dropped, other push failures logged (FCM or the capture adapter, `PUSH_ADAPTER`). |
| `NotificationPeers` | Languages from the Customer and Merchant profiles (Bangla without one) and booking text, resolved on first use. |
| `NotificationEventNotes`, `BookingNotes`, `BillingNotes`, `SubscriptionNotes` | Who hears about each booking, subscription (ADR-0041), verification, billing and complaint event, with dedupe keys `<event id>[:<template>]`; events for an unknown booking are logged and dropped. |
| `NotificationEventSubscriptions` | Subscribes the notes and erasure (`identity.AccountDeleted`) to the bus. |

- `CampaignRules`: validates a campaign (kind, lengths, offer fields, audience rules, up to five
  segment areas), fills `{first_name}`, `{months_since_last}` and `{area}` from the customer's
  latest booking, makes each customer's code (`PREFIX-` + 8 letters without 0/O/1/I) and the
  14-day default expiry (A16, ADR-0049).
- `CampaignGuards`: the refusals the commands share: invalid input or a past send time
  (`notification.invalid`), and a campaign that is no longer a draft or waiting
  (`notification.campaign_sent`).
- `CampaignSender`: sends due campaigns: the audience comes from Booking (`FindCustomers`, a
  segment matching any of its areas) or Customer (`SearchCustomers`, one or all active
  customers, 500 a page, with `LatestBookings` for the placeholders); one copy per customer (a
  retried send skips who has it) and an optional push. The preview uses the same audience.

Mapping: `NotificationMappingProfile`.

## Shared contract

| Method | Contract |
|---|---|
| `Send` | Renders a template in the recipient's language and delivers it on the requested channels; idempotent per (recipient, template, dedupe key). |
