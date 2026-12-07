# P29 — Brand: palette, logo, splash, icon, tagline, illustrations

**Goal:** the apps use the Figma palette, logo, loading screen, icon, tagline and illustrations.

**Read first:** `07-redesign-2026-12.md` items 1–7; the Figma screens named there.

## Tasks

1. Royal accent and Figma base colours (ADR-0043); goldens updated.
2. Logo, app icons and native splash regenerated from `design/brand/svg` (blue, cream).
3. Flutter opening on the same blue as the native splash.
4. Seed tagline "যাহা চাও, তাহা পাও"; receipt PDF keeps Latin taglines only.
5. Figma illustrations exported to the app artwork slots (seed images), old ones removed.
6. Written "PAO" next to the logo removed where the logo already shows (Welcome back, receipt).

## Definition of done

The screens match Figma in light/dark × en/bn; tests cover the new code at 100%; `./pao ci` green locally and every PR check green.
