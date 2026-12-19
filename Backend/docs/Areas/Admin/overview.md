# Admin area — overview

Platform settings (A-10), complaints and reports (C-14, A-07), the dashboard (A-09) and the
provider and customer console with bans and suspensions (A-05). Admin users and roles belong
to Identity; verification documents to Verification; the bookings monitor to Booking (ADR-0026).

Code: `src/PAO.Core/Areas/Admin/`; contracts: `src/PAO.Lib/Areas/Admin/`. Back to the [area index](../README.md).

## Services

| Service | Role |
|---|---|
| `IAdminSharedService` | The only way other areas reach Admin (`Services/Shared/`). |
| `AdminSharedService` | Its implementation: Booking, Customer, Merchant and Verification read the typed settings here. |
| `AdminRules` | setting types (Go's parsing rules), report and resolution rules, the 30-day dashboard window |
| `SettingValues` | values by key cached in Redis under `cache:settings` (10 minutes, dropped on update), typed with defaults for damaged rows |
| `Tagline` | the `brand.tagline` setting: `{en, bn}`, 1–40 characters each, the seed line as fallback |
| `ReminderDays` | the licence reminder settings: `verification.licence_reminder_days` (type `days`, e.g. `30,7,1`: 1–8 distinct days from 1 to 365, read largest first, the seed as fallback) and `verification.licence_expired_repeat_days` (1–90) |
| `ArtworkStore` | checks artwork against its slot and stores it in the public bucket under `artwork/<slot>/` |
| `ComplaintSteps` | the resolved check and cursor pages shared by the queue and the console |
| `AdminPeers` | Merchant, Customer, Verification, Booking, Rating, Identity, Audit, Catalog and Media, resolved on first use; booking parties, complaint photos, who may work complaints |
| `AdminConsole` | provider and customer rows and detail pages, status changes through Identity |
| `AdminStatsSubscriptions` | the dashboard read model (see [events](events.md)) |
| `InsightsBuilder` | turns the Booking and Merchant reads into the insights rows: providers per service, the top ten partners by online time, and areas short of partners (more than three requests a partner) |

## Shared contract

| Method | Contract |
|---|---|
| `GetSettings` | Returns the typed platform settings (A-10), defaults filled in. |
| `CountVerifiedComplaints` | Returns verified complaints against a person; they feed the merchant quality review (PRD §6.4). |

Mapping: `AdminMappingProfile`.
