# P32 — Home bento, Activities, Inbox and offers

**Goal:** home, activities and inbox match Figma; admins control home order, badges and personal offers.

**Read first:** `07-redesign-2026-12.md` items 15–19; the Figma screens named there.

## Tasks

1. Home bento grid from `home_ordinal` (1–2 large, 3–4 medium, 5–7 small, All last).
2. Admin A15: drag order, badge per service, show-on-home switch, live preview.
3. Bookings renamed Activities; past grouped by category with chips (C18b).
4. Inbox tab (C75) with offers and messages; bell opens notifications (C21).
5. Admin A16 campaigns: one customer, segment or everyone; placeholders; unique codes; optional push; schedule.
6. Partner home bento (M15, M15b; item 26): tiles Earnings, Job requests, Licences,
   Schedule, Ratings, Training, Help, All; active-job banner; licence warning stays.
7. A15/A15b: app switch (Customer app / Partner app), partner tile order and badges, live
   preview that renders the real tile widgets from the unsaved order.
8. A17 verification by section (item 28): per-section queues with counts and oldest first,
   "Claim next", section permissions per admin (RBAC: `verification.review.<section>`),
   search by name or phone across all queues.

## Definition of done

The screens match Figma in light/dark × en/bn; tests cover the new code at 100%; `./pao ci` green locally and every PR check green.
