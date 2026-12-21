# ADR-0056: Reference seed at API start, with paintings stored as catalog icons

- Status: Accepted
- Date: 2026-12-15
- Source: owner report (2026-12-15): services show a wrench in production; amends ADR-0040 and ADR-0052.

## Context

Production runs on Render's free plan, which has no pre-deploy command. `MIGRATE_ON_START`
(ADR-0036) brings the schema up to date, but nothing ever ran `migrate seed` there. The
production catalog was still the first seed of 2026-11-06, whose services use the older line-icon
keys (`wrench`, `bolt`, `snowflake`). The apps draw those as line icons and draw unknown keys
as the wrench. The artwork slots were empty too, so none of the illustrations reached the public
bucket. The owner wants the Figma illustrations in the seed, stored in the bucket, visible in all
three apps and replaceable from the admin app.

## Decision

1. **The seed uses painting keys.** `catalog.yaml` names a painting from ADR-0052 for every
   category, service and sub-service. The alias keys (`appliance`, `beauty`, `chef`, `food`,
   `grocery`, `homemade-food`) are replaced by the painting they map to.
2. **Paintings are stored as catalog icons.** The 82 paintings are copied into
   `database/seed/services/`. The seed uploads the ones the catalog uses to
   `catalog-icons/<first 32 hex of SHA-256>.webp` in the public bucket (`SeedPaintings`) and sets
   `icon_url` on each item. The name passes the stored-icon check, so an admin can save an item
   unchanged or replace its icon like any upload. Reseeding the same file writes the same object.
3. **`ReferenceSeed`** (in `PAO.Core.Platform`) loads the catalog with its paintings, then the
   artwork. `migrate seed` always runs it. With **`SEED_ON_START=true`**, the API runs it after
   the start-up migrations, but only when the fingerprint of `database/seed/` (catalog, paintings,
   artwork, names and contents) differs from the one in `catalog.seed_state` (migration
   `catalog/0009`). An unchanged deploy only reads one row.
4. **A reseed keeps admin work.** Each upsert skips a row whose `updated_at` is later than the
   last seed's `seeded_at`. A seed price becomes current only when it differs from the current
   price and the current price was not set by an admin (its version has an author). Before the
   first recorded seed, every seed row is written. That is safe because nothing existed to keep:
   production had no admin edits.

## Consequences

- After this deploy, setting `SEED_ON_START=true` on Render loads the paintings and artwork at
  the next start. No shell or manual SQL is needed.
- An admin's catalog change survives every later seed. To take the seed's values again, the
  admin edits the item back, or an operator deletes the row and reseeds.
- `bundle/seed.sql` still writes keys only, because it has no bucket. A database loaded from it
  shows the shipped paintings by key until the API seeds at start.
