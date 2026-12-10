# ADR-0044: Painted illustration seeds as WebP

- Status: Accepted
- Date: 2026-12-07
- Source: owner redesign in Figma (07-redesign-2026-12.md item 6), phase P29.
- Supersedes: the SVG seed files of ADR-0040 §4 for every mobile slot.

## Context

The owner replaced the flat line drawings with painted illustrations made in Figma. They
are raster images on a cream ground, and several have white subjects (a cat, a cloud, white
clothes) that are the same colour as that ground, so cutting the ground out by colour eats
the subjects. ADR-0040 requires uploaded rasters to have transparency, so they sit on any
page colour.

## Decision

1. Each mobile slot's seed is a WebP at exactly the slot size, exported from the Figma page
   "Artwork export". `design/illustrations/plate.sh` fades its edges out on a soft rounded
   plate: on the light canvas the plate melts away, in dark mode it reads as a lit card. The
   seed therefore has real transparency and passes the same checks as an admin upload.
2. `admin.login.hero` has no painting and keeps its drawn SVG (`draw.py` now writes only the
   slots without a WebP).
3. `SeedArtwork` reads `<slot>.webp`, falling back to `<slot>.svg`; `PaoArtwork.assetFor`
   returns the WebP for every slot but `admin.login.hero`.

## Consequences

- The fifteen seeds weigh about 0.9 MB in each app bundle, against about 0.2 MB before.
- A new painting is added by exporting it from Figma at the slot size and running
  `plate.sh <slot> <export.png>`; the unit tests check the three copies match and fit.
