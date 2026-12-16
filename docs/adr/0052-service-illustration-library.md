# ADR-0052: Service illustration library and sub-service icons

- Status: Accepted
- Date: 2026-12-08
- Source: owner request (2026-12-08); amends ADR-0039.

## Context

The customer home shows painted, illustration-style service pictures, but admins could only
upload one-colour icons, and ADR-0039 refused PNG and WebP files without transparency.
Sub-services showed no picture at all, so *Ceiling fan installation* looked the same as every
other electrical job. The owner wants a picture that matches each name, a ready set for
services that are likely to open later, and admin uploads of the same kind of picture.

## Decision

1. **A shipped painting library.** 82 paintings (192 px WebP, opaque on white), grouped as
   electrical, plumbing, appliances, beauty, food, bazar, home and people, live in
   `design/illustrations/services/` and `pao_ui/assets/services/`. `paoServicePaintings`
   lists their keys, named after what they show (`ceiling-fan`, `tap`, `ac-gas`). Older keys
   map to a painting through `paoServiceArtAliases`. The mock-ups are in the Figma file
   *PAO service illustrations library* (`dKcZVXiiRfJCtRG7nzdsWY`).
2. **Sub-services have their own icon.** `catalog.sub_services` gains `icon_key` and
   `icon_url` (migration `catalog/0008`), with the same rules as services: a key is 1–40
   characters of `a-z`, `0-9` and `-`, and a URL must point at our public bucket. A sub-service
   with neither shows its service's icon. The seed gives all 36 sub-services a key.
3. **Opaque uploads are accepted.** PNG and WebP icons must still be square and at least
   96 × 96, but no longer need transparency: apps draw a raster icon as a painting on a white
   circle, and an SVG stays one colour in the accent colour. The `icon_opaque` reason is
   removed. Artwork slots (ADR-0040) keep their own transparency rule.
4. **The admin picker** lists the paintings first, then the line icons. The sub-service dialog
   has the same icon field as the service editor.

## Consequences

- Customers see what a job is at a glance on the service page and in search.
- A painting that fails to load falls back to the shipped painting for its key, then to nothing,
  so a broken link never breaks a row.

## Update 2026-12-16: blue theme, one picture per item, A20

- The 88 service paintings (96 with the eight category ones) were redrawn semi-realistic with Figma AI: each object keeps its own colours,
  while containers, tools and accents use the royal blue palette, so food and goods never turn blue.
- No two seeded items share a key; the six keys added for that are listed in PROGRESS.
- Admin screen A20 (`/catalog/illustrations`) edits the picture of any category, service or
  sub-service through the normal catalog update calls, which replace a whole item, so it resends
  the other fields as loaded. The new pick shows in a preview and goes live only on publish.
