# Merchant area — data

Schema `provider` (kept so existing databases carry over), created by `database/changes/provider/` ([database index](../../Database/README.md)).
EF models: `src/PAO.EF/Merchant/MerchantRecords.cs`.

| Table | Created by |
|---|---|
| `provider.providers` | `database/changes/provider/0001_init.sql` |
| `provider.provider_services` | `database/changes/provider/0001_init.sql` |
| `provider.cancellations` | `database/changes/provider/0002_quality.sql` |
| `provider.caterer_profiles` | `database/changes/provider/0003_catering.sql` |
| `provider.menu_photos` | `database/changes/provider/0003_catering.sql` |
| `provider.outbox` | `database/changes/provider/0001_init.sql` |
| `provider.processed_events` | `database/changes/provider/0001_init.sql` |

| Repository | Role |
|---|---|
| `MerchantRepository` | profile and services (batch-loaded), saves with their event in one transaction, candidates, admin search |
| `CateringRepository` | `provider.caterer_profiles` upsert and batch reads; `provider.menu_photos` per caterer or review state, add, remove and the pending-only decision (ADR-0051) |
| `MerchantActivity` | `provider.online_days`: adds the seconds since the last heartbeat (capped at two beats) per Dhaka day; offers per service, online time per day, partners whose working radius covers a point (ADR-0054) |
| `RedisPresence` | `presence:svc:{serviceId}` GEO sets, `presence:hb:{id}` (90 s), `presence:online`; positions exist only while online (PRD §11); online checks are batched |
