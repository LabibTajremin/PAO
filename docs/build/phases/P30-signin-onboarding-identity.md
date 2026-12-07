# P30 — Sign-in, onboarding, selfie first, NID OCR, gender

**Goal:** sign-in, onboarding and profile set-up match Figma C02–C06 and M02–M07.

**Read first:** `07-redesign-2026-12.md` items 8–11; the Figma screens named there.

## Tasks

1. Sign-in hero, "Daily Helper", pill phone field, Send OTP, terms links (C03, M03).
2. Onboarding slides (C02, C31, C32, M02–M02c).
3. Live selfie (camera only) with Retake / OK, then NID front and back.
4. On-device OCR fills name, date of birth and NID number; every field editable; NID number optional.
   Item 32: also present and permanent address (from the card's back) into new address fields.
5. Gender on the customer profile; success illustration follows it.
6. Partner enrolment services step (M08, item 30): replace the `PaoChip` list in
   `apps/partner/lib/features/enrolment/presentation/steps/services_step.dart` with a
   two-column grid of selectable cards, each drawing the service's illustration with
   `PaoIconTile.service(iconKey:, iconUrl:)` exactly as the customer app does
   (`apps/customer/lib/features/home/presentation/services_page.dart`). A picked card gets
   the blue border, tint and check mark; the button reads "Continue · N selected".
   Keep the years-of-experience stepper. Tests at 100%; check against Figma M08.

## Definition of done

The screens match Figma in light/dark × en/bn; tests cover the new code at 100%; `./pao ci` green locally and every PR check green.
