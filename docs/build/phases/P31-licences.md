# P31 — Licences per service

**Goal:** admins set licence rules per service; partners upload licences; expiry is visible and reminded.

**Read first:** `07-redesign-2026-12.md` items 12–14; the Figma screens named there.

## Tasks

1. `licence_types`, service `licence_requirement` (Off / Optional / Required) and admin screens A11, A12.
2. Partner licence step M09b: several photos, number, expiry.
3. `licence_expired` on provider results; red badge C10; warning sheet C11b.
4. Daily job: reminders 30, 7 and 1 days before expiry, weekly after; partner banners M15, M15c.
5. Item 31: on-device OCR reads the licence number and expiry date from the photo into the
   M09b fields (editable); A13 shows the typed values next to the photo for the admin to match.

## Definition of done

The screens match Figma in light/dark × en/bn; tests cover the new code at 100%; `./pao ci` green locally and every PR check green.
