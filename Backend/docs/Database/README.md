# Database

`database/changes/` holds goose-format SQL scripts, one folder and one Postgres schema per
module, the only schema source (ADR-0034); EF Core maps to it without migrations. The
migrator (`PAO.Migrator up`) applies pending scripts in `modules.json` order and records
versions in `goose_<module>` tables, exactly as goose does, so existing
databases carry over.

| Page or file | Use it to |
|---|---|
| [schema](schema.md) | look up a table, column, key or index per module, why each index exists, and the queries to find a person, booking, ledger, … |
| [migrations](migrations.md) | add a script: format, versioning, how `migrate up` applies it |
| [`bundle/schema.sql`](../../database/changes/bundle/schema.sql), [`bundle/seed.sql`](../../database/changes/bundle/seed.sql) | set a database up by hand in one paste (below) |

## Which one to use

- **A deployed environment with the image:** `/app/migrate up`, then `/app/migrate seed`
  (`docs/guides/deployment.md` §3.5). This stays the normal path.
- **No place to run the image yet, or a quick look in Neon:** paste `bundle/schema.sql`,
  then `bundle/seed.sql`, into Neon's SQL editor (or `psql -v ON_ERROR_STOP=1 -f`). The
  result is the same database `migrate up` + `migrate seed` produce, version rows included,
  so switching to the image later is seamless: `migrate up` finds nothing pending.
- **Reading or querying:** [schema](schema.md).

## Single-file scripts (bundle)

`database/changes/bundle/` holds two generated files; never edit them by hand.

- `schema.sql`: every migration in `modules.json` order. Each runs in its own `DO` block
  only when its version is missing from `goose_<module>`, then records it there, so the
  script is idempotent (empty, partly migrated or fully migrated database alike) and
  refuses out-of-order scripts as the migrator does. It holds the migrator's advisory lock
  while it runs. Scripts marked `NO TRANSACTION` cannot run in a `DO` block; the generator
  refuses them, so such a script must be applied with `migrate up`.
- `seed.sql`: the catalog `migrate seed` loads from `database/seed/catalog.yaml` (categories incl.
  Catering and Monthly Bazar, services, sub-services, prices), the same ids, upserts and
  price rule, in one transaction; like `migrate seed` each run bumps the catalog version and
  writes a `catalog.CatalogChanged` event. The demo admins are not included; create the first
  admin with `/app/migrate create-admin`.

Regenerate both after changing a migration or the seed file, and commit them:

```sh
Backend/scripts/gen-db-bundle.sh      # or: ./pao gen; or: dotnet run --project Backend/src/PAO.Migrator -- bundle
```

`scripts/gen-db-bundle.sh --check` (run by `scripts/ci.sh spec` and `./pao gen --check`)
fails when they are stale, and the integration test `DatabaseBundleTests` applies both to
an empty database and compares schema, version rows and catalog with `migrate up` and
`migrate seed`.

## Scripts

| Script | Purpose |
|---|---|
| `identity/0001_init.sql` | Identity: accounts, admin credentials, roles, permissions and screen permissions. |
| `identity/0002_seed_rbac.sql` | RBAC seed from docs/build/02-architecture.md §6 and docs/build/05-screens.md. |
| `identity/0003_billing_permission.sql` | `billing:manage` for support agents and super admins (ADR-0035 §4). |
| `identity/0004_admin_email_index.sql` | `accounts_email_lower_idx`: admin sign-in by `lower(email)` without a full scan. |
| `identity/0005_verification_sections.sql` | Section permissions `verification:review:all` and `verification:review:<item_type>` (ADR-0047). |
| `identity/0006_campaign_permission.sql` | `campaign:manage` and the screens C75 (customers) and A16 (super admins, catalog managers), ADR-0049. |
| `customer/0001_init.sql` | Customer: profiles and saved addresses (C-01, C-02). |
| `customer/0002_admin.sql` | Copies kept current for the admin customer list (A-05, PRD §9.3 rule 4). |
| `customer/0003_places.sql` | OpenStreetMap places for Dhaka with a trigram and a spatial index (ADR-0042); needs `pg_trgm`. |
| `customer/0004_identity.sql` | Gender, date of birth, email, the encrypted NID number and the selfie and NID photo ids from profile setup (ADR-0045). |
| `customer/0005_identity_addresses.sql` | Present and permanent address from profile setup, read off the NID card (item 32). |
| `provider/0001_init.sql` | Provider: enrolment profile, services offered and read-model copies used for search. |
| `provider/0002_quality.sql` | Provider cancellations after acceptance, counted over 30 days for the quality review |
| `provider/0003_catering.sql` | `provider.caterer_profiles` and `provider.menu_photos`: what, when and how far a caterer delivers, and menu photos waiting for review (ADR-0051). |
| `provider/0004_online_time.sql` | `provider.online_days`: seconds each partner was online per Dhaka day, for admin insights (ADR-0054). |
| `verification/0001_init.sql` | Verification: items, documents, levels, Level 2 sessions and the NID block list. |
| `verification/0002_closures.sql` | Accounts closed by their owners: their verification records and documents stay for |
| `verification/0004_licences.sql` | `verification.licences`: a partner's licence per service with its photos, number, expiry and reminder marks (ADR-0050). |
| `verification/0005_licence_optional_details.sql` | `verification.licences.number` and `expires_on` may be empty when the licence type does not ask for them; such a licence never expires. |
| `verification/0003_claims.sql` | `verification.claims`: who holds a partner's item in a section after "Claim next" (ADR-0047). |
| `catalog/0001_init.sql` | Catalog: Category → Service → Sub-service with immutable price versions (PRD §4). |
| `catalog/0002_banners.sql` | Home banners managed in the admin panel, with one seeded demo banner (ADR-0037 §2). |
| `catalog/0003_icon_urls.sql` | `icon_url` on categories and services: an uploaded or linked icon in the public bucket, shown instead of the library `icon_key` (ADR-0039). |
| `catalog/0006_licences.sql` | `catalog.licence_types` and the licence rule of a service (`licence_requirement`, `licence_type_id`, ADR-0050). |
| `catalog/0005_home_layout.sql` | `catalog.home_tiles`: the admin's order, switches and badges for both apps' home tiles, with the partner tiles of M15 seeded (ADR-0046). |
| `catalog/0004_service_schedule.sql` | The `scheduled_delivery` service model and `services.schedule`, the ordering rules an admin sets (ADR-0041). |
| `catalog/0007_shopping_list.sql` | The `shopping_list` service model: a shopper buys the customer's own bazar list (ADR-0051). |
| `catalog/0008_sub_service_icons.sql` | A sub-service's own painting (`icon_key`) or uploaded icon (`icon_url`), shown instead of its service's (ADR-0052). |
| `catalog/0009_seed_state.sql` | `catalog.seed_state`: the last reference seed's fingerprint and time, so SEED_ON_START seeds only changed files and a reseed keeps admin edits (ADR-0056). |
| `catalog/0010_home_tile_text.sql` | `catalog.home_tiles` gains the admin's own title and line under it in both languages, so tile text reaches every app without an update; seeds the partner home text of M15. |
| `catalog/0011_licence_type_details.sql` | `catalog.licence_types` gains who issues it and whether partners type its number and end date (A12). |
| `catalog/0012_home_tile_size.sql` | `catalog.home_tiles.size`: the card size the admin pinned (A15); null keeps the size the tile's place gives. |
| `booking/0001_init.sql` | Booking: lifecycle, snapshots, items, extras and the timeline (PRD §5). |
| `booking/0002_payment_method.sql` | `payment_method`, only `cash_on_delivery` in the first release (ADR-0035 §1). |
| `booking/0003_lookup_indexes.sql` | Indexes for the expiry sweep, the admin monitor and proposals by booking ([schema](schema.md#index-review)). |
| `booking/0004_subscriptions.sql` | `booking.subscriptions` and `booking.subscription_dates` for scheduled delivery; dates are computed, only exceptions are stored (ADR-0041). |
| `booking/0005_shopping_lists.sql` | `booking.shopping_lists`: the list, budget and receipt of a Bazar order (ADR-0051). |
| `booking/0006_calls.sql` | `booking.calls`: free in-app calls between the two sides of an active booking (ADR-0053). |
| `rating/0001_init.sql` | Rating: two-way reviews and incrementally updated aggregates (C-11, P-09). |
| `notification/0001_init.sql` | Notification: in-app inbox and device tokens (C-13, P-12). |
| `notification/0002_inbox.sql` | Inbox of offers and messages (C75) and the campaigns that fill it (A16, ADR-0049). |
| `notification/0003_campaign_segments.sql` | A16 segments name up to five areas; campaigns can be saved as drafts. |
| `media/0002_licence_purpose.sql` | The `licence` upload purpose (ADR-0050). |
| `media/0003_bazar_and_menu_purposes.sql` | The `bazar_list`, `receipt` and `menu_photo` upload purposes (ADR-0051). |
| `media/0001_init.sql` | Media: metadata for objects uploaded directly to private storage (PRD §6.6). |
| `admin/0001_init.sql` | Admin: platform settings, complaints and the dashboard read model. |
| `admin/0002_billing_settings.sql` | Settings `billing.commission_rate_bp` and `billing.due_block_amount` (ADR-0035). |
| `admin/0003_complaints_against_index.sql` | `complaints_against_all_idx`: every complaint against a person, for the admin person view. |
| `admin/0004_artwork_and_tagline.sql` | `admin.artwork_slots` for admin-managed illustrations and the `brand.tagline` setting (ADR-0040). |
| `admin/0005_delivery_holidays.sql` | The `booking.delivery_holidays` setting: dates without scheduled deliveries. |
| `admin/0006_bangla_tagline.sql` | The seed tagline becomes "যাহা চাও, তাহা পাও" in both languages, unless the admin changed it. |
| `admin/0007_licence_reminders.sql` | Setting type `days`; settings `verification.licence_reminder_days` = `30,7,1` and `verification.licence_expired_repeat_days` = 7 (ADR-0050). |
| `audit/0001_init.sql` | Audit: the append-only trail of decisions and status changes (PRD §6.4, A-08). |
| `billing/0001_init.sql` | Billing: the merchant ledger, payment submissions, outbox (ADR-0035). |
| `billing/0002_payment_parts.sql` | `billing.payment_parts` and `ledger_entries.service_id`: payments split by service, confirmed per section (ADR-0055). |
| `bundle/schema.sql` | Generated: every script above in one idempotent file (`migrate bundle`). |
| `bundle/seed.sql` | Generated: the `migrate seed` catalog in one idempotent file (`migrate bundle`). |
