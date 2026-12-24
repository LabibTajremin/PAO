RUNNING

# Build progress

The agent updates this file in the same commit as each finished task. A new session reads
it first and continues from **Current task**. Moving between accounts: `HANDOFF.md`.

## Status

| Phase | Status | PR | Notes |
|---|---|---|---|
| P00 Bootstrap | done | — | single-branch build, see ADR-0009 |
| P01 Contracts | done | — | OpenAPI 3.1 (121 ops), contracts, migrations |
| P02 Backend platform | done | — | |
| P03 Identity & access | done | — | |
| P04 Catalog, media, audit, settings | done | — | |
| P05 Customer | done | — | |
| P06 Provider & verification | done | — | |
| P07 Discovery & booking | done | — | |
| P08 Rating, notification, complaints | done | — | |
| P09 Admin API | done | — | ADR-0026 |
| P10 Flutter foundation | done | — | ADR-0027 |
| P11 Partner app | done | — | ADR-0028 |
| P12 Customer app | done | — | ADR-0029 |
| P13 Admin web | done | — | ADR-0030 |
| P14 End-to-end | done | — | ADR-0031 |
| P15 Interim backend | done | — | ADR-0032 |
| P16 Hardening & handover | done | — | ADR-0023, ADR-0032 |
| P17 .NET backend, COD & merchant dues | done | — | ADR-0034, ADR-0035 |
| P18 Notifications pop up | done | #12 | real-device check is owner action |
| P19 Repo layout & docs | done | #12 | |
| P20 Palette, type & theme | done | #12 | ADR-0038 |
| P21 Logo & app icons | done | #12 | update round 2026-11 |
| P22 Service icons | done | #12 | update round 2026-11 |
| P23 Artwork & tagline | done | #12 | update round 2026-11 |
| P24 Illustrations, welcome & sign-in | done | — | update round 2026-11 |
| P25 Scheduled delivery | done | — | update round 2026-11 |
| P26 Free Dhaka map | done | — | update round 2026-11 |
| P27 Motion | done | — | update round 2026-11 |
| P28 Design polish & handover | done | — | update round 2026-11 |
| P29 Brand (redesign) | done | 17993a7 | redesign 2026-12, ADR-0043, ADR-0044 |
| P30 Sign-in, onboarding, identity | in_review | — | redesign 2026-12 |
| P31 Licences | done | — | redesign 2026-12, ADR-0050 |
| P32 Home, Activities, Inbox | done | — | redesign 2026-12 (owner priority), ADR-0046, 0047, 0049 |
| P33 Bazar & Catering | done | — | redesign 2026-12 |
| P34 Calls & heads-up | in_review | — | redesign 2026-12 |

Status values: `todo` → `in_progress` → `in_review` (PR open) → `done` (merged).

## Current task

Redesign round 2026-12 (P29–P34): make the apps match the owner's Figma redesign.
Requirements and decisions: `docs/build/07-redesign-2026-12.md`; owner-facing list:
`docs/build/redesign-2026-12-features.md`.

Branch `claude/redesign-2026-12` (from `claude/update-2026-11`, whose PR #12 is still open);
one PR into `main`. The agent never merges.

P34 progress (ADR-0053):
- [x] 1 Backend: `booking.calls`, LiveKit token per active booking, call log, `call_from_*` push on `pao_calls`
- [x] 2 Apps: call button (no numbers), C74 call screen, M40 incoming call, call log on the booking/job
  (`pao_core/lib/src/calls/`); mic and full-screen-intent permissions
- [x] 3 Heads-up: `PushService.headsUp()`, C60b/M37 guide (`HeadsUpPage`) from the inbox strip

P33 progress (ADR-0051):
- [x] 1 Backend: shopping lists + receipt, caterer profiles, menu photos + review, caterer search
- [x] 2 Customer C71 Bazar list (items, budget, list photo; list and receipt on the booking)
- [x] 3 Customer C72 caterer search (office/party, day) and C73 caterer profile with Order
- [x] 4 Partner M38 caterer setup, M39 menu photos, Bazar list and receipt on the job
- [x] 5 Admin A14 menu photo review (`apps/admin/lib/features/menu_photos/`, `/menu-photos` from the queue); docs

Owner request 2026-12-08, illustration icons (ADR-0052):
- [x] 82 service paintings in `pao_ui/assets/services/`, picked first in the admin icon picker
- [x] Sub-service `iconKey`/`iconUrl` (`catalog/0008`), seeded for all 36; shown on C10 and search
- [x] Opaque PNG/WebP uploads accepted (shown on a white plate); mock-ups in Figma `dKcZVXiiRfJCtRG7nzdsWY`
- [x] Admin insights A18 at `/insights` (ADR-0054): providers per category, today, missed
  requests, online time (`provider.online_days`), busy hours, area supply vs demand;
  Figma frame 5:91, `apps/admin/lib/features/insights/`

Owner request 2026-12-24, test every path and API (customer, partner, admin):
- [x] Local: 739 unit + 181 integration tests, 100% coverage; the 15 C# journeys against a
  host-run stack; every GET for each role answers without a server error
- [x] Production (test customer +8801700000001, test partner +8801700000002, code 123456):
  login, profile, address, catalog, every service page and nearby search, partner enrolment
  with five uploads to Supabase, submit; admin web proxy and CORS answer
- [x] YamlDotNet 18.1.0 → 18.1.2: a new high advisory (GHSA-r5w3-c3gf-w53h) turned restore into
  an error (NU1903), which would fail every build, the Render deploy included
- [ ] Owner/ops: Render free plan sleeps; first request after idle takes ~150 s, the apps give up
  at 30 s (the generic sign-in error); `customer.places` is empty in production, so address
  search finds nothing (`tools/places/build.sh` + `migrate import-places`, docs/guides/places.md)

Owner fix 2026-12-15, wrench instead of service pictures in production (ADR-0056):
- [x] Cause confirmed on Neon (`neondb`): the catalog is the first seed of 2026-11-06 with
  line-icon keys (`wrench`, `bolt`…) and `migrate seed` never ran, so no painting or artwork
  ever reached the bucket (`admin.artwork_slots` empty)
- [x] Seed keys are painting keys; 82 paintings in `database/seed/services/`, uploaded as
  `catalog-icons/<hash>.webp` and set as `icon_url` (`SeedPaintings`), replaceable in the admin app
- [x] `ReferenceSeed` + `SEED_ON_START` (API seeds when `database/seed/` changed, `catalog.seed_state`,
  `catalog/0009`); a reseed keeps rows and prices an admin changed
- [ ] Owner: set `SEED_ON_START=true` on Render after the PR is merged and deployed

Owner request 2026-12-16, blue-theme illustrations and A20 (ADR-0052):
- [x] 88 semi-realistic paintings made with Figma AI (own colours, containers and tools pulled to
  royal blue); replaced in place on every Figma screen, page `Illustrations · premium` re-laid out
- [x] Every sub-service row in Figma has its own picture; six new keys (`fan-repair`,
  `exhaust-fan`, `office-lunch`, `party-food`, `party-biryani`, `personal-shopper`) so no two
  seed items share one; `pao_ui` painting list in `service_paintings.dart`
- [x] Admin A20 `/catalog/illustrations`: every category, service and sub-service with its live
  picture, library/upload/link pick, current vs new, customer-app preview, Save & publish;
  Figma frame 208:501, `apps/admin/lib/features/illustrations/`
- [x] Eight category paintings (`electrical`, `plumbing-home`, `appliances`, `beauty`,
  `transport`, `catering-events`, `homemade-food`, `monthly-bazar`), so no category repeats a
  service's picture; library grid in Figma now 96
- [x] Production seeded from a session, not SEED_ON_START (owner's call, 2026-12-16): `migrate seed`
  run locally with prod settings and `S3_PUBLIC_BASE_URL=https://pdohyfrrafxoxghcakzk.supabase.co/storage/v1/object/public/pao-prod-public`;
  its 79 objects (54 catalog icons, 25 artwork) uploaded to Supabase `pao-prod-public` (now a
  public bucket) and its rows applied to Neon in one transaction (catalog 0009, 8 categories,
  10 services, 36 sub-services, 5 new prices, 25 artwork slots, version 3, seed_state with the
  `0520682` fingerprint, so a SEED_ON_START deploy of that tree skips). Rehearsed on Neon branch
  `seed-rehearsal-2026-12-16`; backup branch `backup-before-seed-2026-12-16`. Owner: set Render's
  `S3_PUBLIC_BASE_URL` to the value above so admin uploads get readable URLs too

QA fixes from `QA-testing/` (2026-12-17, 149 failed rows; UAT improvements wait for the owner):
- [x] 1 Critical/High: super_admin role fixed (409), no self-deactivation or losing the last active
  super admin (409), SVG with script or event handlers refused (422), `serviceId` on recent bookings
  (provider detail crash), impossible delivery-window time gives 422 not 500 (window times are methods
  so model validation never parses them)
- [x] 2 API: responses omit absent fields instead of sending null (the contract has no nullable field);
  404/422 documented on every operation with an ID in its path; ALREADY_DECIDED and CALL_NOT_ALLOWED in
  the error enum; unknown provider gives 404 on ledger, reviews and verification decisions; unknown
  booking gives 404 on review; a review sent the moment a job completes is accepted (Rating asks Booking
  before the event arrives); level filter 0–2; past campaign send time, a Level 2 pass without a
  checklist and an already-expired licence give 422; racing refreshes of one token rotate once
  (Redis compare-and-set); reverse lookup falls back to the nearest area within 1.5 km.
  Left for the owner: APIC-0048 needs a Dhaka launch-area polygon (D5) in the settings
- [x] 3 Admin web: denied screens read "No access" with a way home; a link with a malformed ID shows
  "Not found" without calling the API (providers, customers, bookings, orders, complaints, verification
  review, ledger); API 403/404 failures get those headings in every app; a search that finds nothing
  says so (verification, illustrations); search boxes are cut to the API's limit (80, phone 20) so long
  text searches instead of failing. Checked, no change: audit actor ID and both bad date ranges are
  already refused with a message (now under test); WLST-0114 is by design (the list opens on
  "Pending", "Any" shows every status); WADM-0015 was the batch-1 provider crash
- [ ] 4 Design defects (Figma first where layout changes). Done: Bangla digits everywhere (every int ARB
  placeholder formats with the locale, ratings `formatRating`, Bangla AM/PM), "1 customer" plural, admin
  language saved across reloads (`savedLocale`), earnings job list reloads with the period, duplicate
  licence type names refused (422), A14 "Pending · n", A02 five KPIs in one row at 1280, code field's
  screen-reader name. No change: DSN-0008/9/10 are tour fixture numbers, DSN-0013 fixed by the new
  tile art, DSN-0014 is the owner's tagline, DSN-0016/0017 fixed in batches 1 and 3, icons
  (DSN-0001/2/3/23) by the production seed. Left: empty-state art on dark (DSN-0011/12/07, Figma
  first), DSN-0006 Default chip, DSN-0011/12/07 empty-state and offline art cut out to transparent (owner chose "Remove background"; Figma 231:58), seed rows record the real file type; DSN-0021 order rows show the pattern and drop empty parts; DSN-0030 queue time fits one line; A03/A10/A15/A16/A20 Figma-matching done 2026-12-18 (see below)

Owner request 2026-12-18 (new APIs where the Figma frames needed them, 100% tests, e2e):
- [x] A03/A12 licence types: issuer, asks number / asks expiry, services that use them, on/off
  switch in the table (`catalog/0011`, `verification/0005`); partner form hides what a type does not ask
- [x] A05 section cards name their assigned reviewers; Partners/Customers switch (agent branch, merged)
- [x] A15 card size per tile (`catalog/0012`), Reset and Publish order under the preview
- [x] A16 campaigns: up to 5 areas, `{first_name}` `{months_since_last}` `{area}`, live "≈ N match"
  and "What X sees in Inbox" preview, drafts that reopen, change and delete (`notification/0003`,
  `POST preview`, `PUT`/`DELETE /v1/admin/campaigns/{id}`); `CampaignJourney` e2e
- [x] A20 Catalog and Library tabs with a level filter
- [x] A10 scheduled orders as a table; A01 menu adds Photo review, renames Activities and Inbox & offers
  (Insights kept so no section is lost)
- [x] DSN-0006: the Default chip sits beside the address label (C24 as in Figma)
- [x] Licence reminder days chosen by the admin (owner 2026-12-19): A12 "Renewal reminders" card
  (Figma 232:913), settings `verification.licence_reminder_days` / `..._expired_repeat_days`
  (`admin/0007`), ADR-0050 amended
- [x] Partner Jobs screen (M23) shows new requests (owner report 2026-12-21): a "New requests" tab
  comes first and opens by default, a request opens its accept/reject page and the list reloads on
  return; before, requests showed only under Home
- [x] PR #17 QA (owner 2026-12-21): a campaign segment skipped suspended customers only for "all" and
  "one", now for segments too; a licence type that stops asking for an end date no longer
  lapses or reminds partners who gave one earlier
- [ ] Production: rehearsed the six migrations (verification 5, catalog 10-12, notification 3,
  admin 7) on Neon branch `migrate-rehearsal-2026-12-18` (owner: delete it 2026-12-19 10:45 Dhaka);
  apply to production once all code is done and CI is green, then the owner deploys Render

Owner request 2026-12-17:
- [x] Splash: the PAO letters pop again after a short rest while a slow load runs (reduced motion stays still)
- [x] Splash per app in its icon's colours, the skyline option dropped: customer cream PAO on blue, partner
  blue PAO + "Partner" on the owner's Ground cream `#F4F1EA` (also the partner icon's cream); native splash
  (`splash.sh`) and Flutter `PaoSplash.customer`/`.partner` match, pop loop and loading line on both
- [x] Home bento (C07 and M15, owner approved): bigger plate-less art, white cards, rows 184/96/112,
  bold title with a line under it, filled "All" tile (`pao_ui` `bento*.dart`); 96 service paintings and
  the 7 partner tiles re-exported at full quality from Figma (new Figma AI art for every partner tile)
- [x] Tile text from the API, so a change needs no app update: `catalog/0010_home_tile_text.sql` adds the
  admin's own title and line (both languages, seeded for the partner home); A15/A15b edit them in the
  "Tile text" dialog (Figma A15c); customer tiles fall back to the service name and its sub-services,
  partner Earnings and Job requests to their live counts
- [x] Production seed run from the session (before merge): 61 new images in Supabase, Neon catalog and
  partner tile art updated; the tile-text migration goes live with the Render deploy after merge
- [x] Partner app icon (owner picked option B, Figma Logo page): blue PAO on cream with a "PARTNER"
  ribbon replaces the orange wrench badge; `design/brand/app-icons/partner/make.sh`, cream adaptive background

Owner request 2026-12-15, admin payments A19 (ADR-0055):
- [x] Search by merchant phone (newest first), year filter (Dhaka), merchant name and phone shown
- [x] Each payment split FIFO over the merchant's commissions by service (`billing/0002_payment_parts.sql`);
  section chips per service, a payment shows in every section it pays; old payments are "Other"
- [x] Each section confirms its own part; the last part credits the ledger; reject covers all parts;
  Figma frame 9:95, `apps/admin/lib/features/billing/`

P32 progress (started ahead of order at the owner's request, 2026-12-07):
- [x] 1 Home bento grid (customer): `catalog.home_tiles`, `GET /v1/customer/home/layout`, `PaoBento`
- [x] 2 Admin A15 at `/catalog/home-layout`: drag order, show-on-home switch, badges, live preview
- [x] 3 Activities: tab and title renamed; past grouped by category with chips (`serviceId` on `BookingSummary`)
- [x] 4 Inbox tab (C75: all/offers/messages, unread badge, Use offer copies the code); bell opens C21
- [x] 5 Admin A16 offers and messages: one / segment / all, now or scheduled, push (ADR-0049)
- [x] 6 Partner home bento (M15/M15b), active-job banner, 7 `partner.home.*` art slots
- [x] 7 A15/A15b app switch (Customer app / Partner app); preview draws `PaoBento` from the unsaved order
- [x] 8 A17 verification by section (ADR-0047; section cards, claim next, name/phone search)

P31 progress:
- [x] 1 Backend: `catalog.licence_types`, service `licence_requirement` + `licence_type_id`, admin licence types API (ADR-0050)
- [x] 2 Backend: `verification.licences`, partner `GET/PUT /v1/provider/licences`, review (A13) approve/reject
- [x] 3 Backend: `licenceExpired` on `ProviderCard` (expired, or missing where required)
- [x] 4 Backend: job `verification.licence_reminders` (30/7/1 days, then weekly) and notifications
- [x] 5 Admin: licence types page (`/catalog/licence-types`), the rule on the service form, licences on the review page (A13)
- [x] 6 Partner: licences on M31, licence form M09b (several photos, number, expiry, on-device OCR via `MlKitLicenceReader`), home banner M15/M15c
- [x] 7 Customer: red badge on C10, warning sheet C11b ("Book anyway" / "Choose another partner")

P30 progress:
- [x] 1 Sign-in: blue hero, logo, brand line, tagline, pill phone field, Send OTP, terms links
- [x] 2 Onboarding slides (C02, C31, C32, M02–M02c)
- [x] 3 Live selfie (camera only) with Retake / OK, then NID front and back
- [x] 4 On-device OCR fills name, date of birth, NID number, present and permanent address (item 32); all editable; NID optional (Bangla address via Tesseract, ADR-0048; CI e2e green on a94f607)
- [x] 5 Gender on the customer profile; success illustration follows it (`success.booking.female`,
  `success.job.female` painted in Figma `dKcZVXiiRfJCtRG7nzdsWY`; `ProviderProfile.gender`)
- [x] 6 Item 30: service paintings everywhere (`PaoServiceArt` via `PaoIconTile.service`, Figma `ServiceArt`); M08 illustrated cards

P29 progress (done, CI green on 17993a7):
- [x] 1 Royal accent and base colours, goldens
- [x] 2 Logo, app icons, native splash (solid blue, Option A)
- [x] 3 Flutter opening on the splash blue
- [x] 4 Seed tagline "যাহা চাও, তাহা পাও"
- [x] 5 Figma illustrations into the artwork slots (WebP seeds, ADR-0044)
- [x] 6 Logo instead of the written "PAO" (Welcome back shows the logo; receipts already did)

Previous round: P18–P28 all done in PR #12, waiting for the owner to merge.

## Environment notes

- Run the full `./pao ci` in the background and one heavy job at a time: two parallel .NET
  builds overload the 4-CPU container. .NET 10 SDK installs to `/root/.dotnet`.
- .NET 10 SDK (`Backend/global.json`), Flutter 3.47.7; Node.js only for `npx` (Redocly bundle).
- Local S3 is RustFS (ADR-0007); MinIO images are no longer published.
- Docker Hub rate-limits pulls here; `mirror.gcr.io/library/<image>` works as a mirror.
- Docker builds behind the sandbox proxy need `PAO_EXTRA_CA_FILE=/root/.ccr/ca-bundle.crt`
  in `.env` (build secret `extra_ca`).
- No Android SDK in the build container: APK builds run only in CI (`frontend.yml`).
- Backend integration tests (`Backend/tests/PAO.IntegrationTests`) need the compose
  Postgres/Redis/RustFS (ADR-0008); each spec file gets a private database and key prefix.
- `./pao gen` bundles the spec with redocly (npx) and builds `pao_api` with the
  `openapitools/openapi-generator-cli:v7.16.0` Docker image (Maven Central rate-limits).
- Every controller action carries an authorisation attribute matching the spec's
  `x-permission`; `AuthorizationTests` and the RBAC contract tests fail on any drift.
- Cross-area calls go through `I<Area>SharedService`, resolved by each area's peers on first use.
- Request timeouts run as a 15 s periodic sweep (`booking.expire_requests`) rather than a
  job per booking, so a missed run catches up on the next one.
- `./pao perf` needs only the .NET SDK (the load test is `Backend/tests/PAO.LoadTests`).
- Flutter tests that await real I/O (http_mock_adapter) inside `testWidgets` must use
  `tester.runAsync`, or they hang in fake async.
- `Backend/tests/PAO.TestKit` has the test environment, private databases and fakes.
- E2E: `infra/e2e/stack.sh` (separate compose project), `./pao test e2e` runs API and app
  journeys. Locally the admin web journey needs `CHROMEDRIVER`/`CHROME_EXECUTABLE`
  matching the installed Chromium (chromedriver 141 for Playwright's Chromium 141).

## Blockers

None.

## Log

- 2026-12-21 Fix: partner Jobs screen lists new requests (`JobsTab.requests`, `tab=requests` on
  `GET /v1/provider/jobs`, which the API already served for Home).
- 2026-12-15 Fix: service pictures in production (ADR-0056). Production showed line icons and
  the wrench because the API only migrated: nothing seeded the paintings or artwork. The seed now
  stores its paintings in the public bucket as catalog icons, and the API seeds at start when
  the seed files changed (`SEED_ON_START`), keeping admin edits. The local S3 stand-in now
  speaks HTTP/1.1 and decodes streaming uploads, so every storage test passes locally.
- 2026-11-26 P28 Design polish & handover: screen tours in all three apps
  (`test/tour/`) check every main screen in light/dark × en/bn on every test run and write
  `docs/screenshots/` (124 images) with `--update-goldens`. Fixes found by the tours: chips
  stretched to the full row in a Wrap (admin filters, order status); the partner Account tab
  opened a page titled "Profile"; "1 services" in the admin catalog. `brand.md` now covers
  palette, type, illustration slots and sizes, icons and motion; `05-screens.md` points to the
  current look; HANDOVER lists the screenshots and the CI release artifacts. The e2e customer
  services now use the PAO places adapter (the sign-up search journey needs it). Owner actions:
  run the motion perf test on a low-end phone; store screenshots at store sizes from
  `docs/screenshots/`.
- 2026-11-26 P27 Motion: `PaoMotion` tokens (`./pao lint dart` rejects raw milliseconds and
  curves), shared-axis push/pop (Cupertino on iOS, fade on the web), tab fade-through,
  `showPaoSheet`/`showPaoDialog` motion, the cold-start `PaoOpening` (splash-identical first
  frame, letters settle, routing starts once the session has loaded), heroes, press scale with a
  light haptic, skeleton cross-fade, first-load list stagger, stepper fill, success check with a
  dot burst, dashboard count-up. Light motion set for reduced motion, low-RAM Android
  (`isLowEndDevice`) and `prefers-reduced-motion` on the admin web. Impeller on; avatars decode
  at display size. Device perf test `integration_test/perf/` + `test_driver/perf_driver.dart`
  (budgets in `docs/guides/motion.md`). Owner action: run it on the reference low-end phone.
  Deviations: battery saver is not read (battery_plus conflicts with connectivity_plus over
  dbus); admin "panels slide" is covered by the route fade only.
- 2026-11-25 P26 Free Dhaka map (ADR-0042): `customer.places` (pg_trgm + PostGIS) holds Dhaka's
  OpenStreetMap areas, streets, places and addresses; `tools/places/build.sh` makes the file and
  `migrate import-places FILE` replaces the table in one transaction (guide
  `docs/guides/places.md`); dev/e2e seed a sample. `GET /v1/places/search` (English, Bangla,
  Bangla digits; areas first, nearest among equals) and `GET /v1/places/reverse` (300 m, launch
  area only), cached a day. The customer app's `ApiPlacesService` replaces Google;
  `PAO_MAPS_API_KEY` is gone from the app, scripts, CI and docs. Every map frame credits
  "© OpenStreetMap contributors". Deviation: drawing PMTiles with MapLibre is left to the owner
  (native plugin the widget tests and Linux journeys cannot run); `tools/places/tiles.sh` builds
  and uploads the tiles, and the apps keep the pin frame.
- 2026-11-25 P24 + P25 complete: every PR check green on f1c3d56.
- 2026-11-25 P25 Scheduled delivery (ADR-0041): `scheduled_delivery` services carry an admin-set
  schedule (patterns, windows, lead hours, cutoff, unit, quantity range). Customers order a
  subscription from one merchant; dates are computed in Asia/Dhaka (month ends, holidays from
  `booking.delivery_holidays`, counts) and only exceptions are stored. The five-minute sweep
  `booking.materialise_deliveries` makes each date past its cutoff an accepted booking, so COD,
  receipts, the commission debit and the job screens work per delivery. Customer: order form,
  orders list and detail (skip, pause, resume, cancel). Partner: new orders (accept/decline with
  a reason), this week's deliveries, declining a date. Admin: schedule editor on the service form
  and scheduled orders in the bookings monitor. Seeds Homemade food (Office lunch, Party food) and
  moves Catering and Monthly Bazar to the model. Tests: calendar units, integration journey and
  refusals, IDOR cases, e2e `DeliveryJourney` via `/__test/booking/deliveries`.
- 2026-11-25 P24.2–5 Sign-in per the demo in both apps: `PaoSignInLayout` (hero slot in the top 55%,
  ivory wordmark and the admin tagline over it, rounded sheet with "Welcome to PAO" / "Welcome to
  PAO Partner", the +880 field and "Send OTP", terms line; no social sign-in). The +880 prefix now
  shows before the field is focused. Onboarding uses `PaoOnboardingSlide` with the three slots of
  each app; the language chooser stays. `LookScope` hands the look to shared views: network
  failures in `ViewStateView` and `PagedView` show the `offline` scene, bookings and the partner
  feed show their empty scenes, booking confirmed and rate-the-customer show the success scenes.
  Goldens of the sign-in and welcome slide at 393 × 852 in light/dark × en/bn. Heroes keep their
  top-left clear for the wordmark; the scenes stand on a rounded mound so they sit on any page.
- 2026-11-25 P24.1 The 16 seed illustrations, drawn by `design/illustrations/draw.py` (motifs) and
  `scenes.py` (one scene per slot): navy heroes with ivory line art over a Dhaka skyline with
  Sangsad Bhaban, transparent scenes outlined in Primary elsewhere (rickshaw, tiffin, jute bag,
  tea cup, sleeping cat, paper boat, marigold garland); no text. The script copies every file
  to the backend seed and the `pao_ui` bundle so the copy test stays true.
- 2026-11-22 P23.4–5 Admin: Settings › Brand (tagline in both languages, live preview on the
  wordmark, the §6 suggestion chips) and Appearance › Illustrations (`/settings/appearance/
  illustrations`: every slot with size, status, light/dark preview, safe-area overlay, upload,
  reset; refusals name the expected size). Apps: `AppLookService` (pao_core) fetches
  `/v1/app-config` with its ETag, caches config and images in the app support folder, works
  offline; `PaoArtwork` (pao_ui) shows the bundled seed until the server image is cached, in a
  fixed-ratio box; empty notifications, search and jobs show their slot; receipts use the tagline.

- 2026-11-22 P23.1–3 Admin-managed artwork (ADR-0040): `admin.artwork_slots`, the 16 slots of §5
  in code, `GET /v1/admin/artwork`, `PUT|DELETE /v1/admin/artwork/{slotKey}` (size, ratio ±2%,
  alpha, SVG sanitised; refusals name the expected size), audited as `admin.ArtworkChanged`; files
  in the public bucket under `artwork/`. Public `GET /v1/app-config?app=` returns the tagline and
  the app's artwork with an ETag (304 on match). Setting `brand.tagline` (type `tagline`).
  `migrate seed` uploads `database/seed/artwork/*.svg` (placeholders from `design/illustrations/`
  until P24) and keeps slots an admin replaced. SVG and PNG/WebP checks moved to
  `PAO.Infrastructure/Images`.

- 2026-11-22 P22.4–5 `PaoServiceIcon` and `PaoIconTile.service` in `pao_ui` (library SVGs or the
  uploaded icon as a one-colour mask, tools icon as fallback) replace `catalogIcon()` in the customer
  and admin apps. Admin `IconField`: key field, light and dark previews, rules, and a picker with
  Library (search), Upload (`file_selector`) and From link tabs; refusals shown by reason.

- 2026-11-21 P22.2–3 Icons on the backend (ADR-0039): `iconUrl` on categories and services
  (`catalog/0003_icon_urls.sql`), only pointing at our public bucket's `catalog-icons/`;
  `GET|POST /v1/admin/catalog/icons` and `POST .../icons/from-link` (SVG sanitised, PNG/WebP square
  ≥ 96 px with alpha, links fetched once over https to public addresses only); `IconAdded` audited;
  start-up sets an anonymous-read policy on that folder (`S3_PUBLIC_READ_POLICY`, `S3_PUBLIC_BASE_URL`).
  Seeded categories and services use library keys. Integration tests run on CI only (no Docker here).

- 2026-11-21 P21 done: all PR checks green on 5cb0104.

- 2026-11-21 P22.1 Service icon library: 40 SVGs (24 px grid, 1.75 stroke, round caps,
  `currentColor`) generated by `design/icons/icons.py` into `design/icons/` and
  `pao_ui/assets/icons/`. Plumbing is pipe + tap + drop, homemade food a tiffin carrier, catering a
  handi, bazar a jute bag; carpentry is a hammer because a saw read as a key at 24 px.

- 2026-11-21 P21.6 Tests were already in tasks 1 and 4 (logo in both brightnesses, watermark layer
  in the PDF). `docs/guides/brand.md` explains the brand assets and regeneration, with preview sheets
  drawn by `tools/brand/preview.sh` from the generated icons and splash screens (no devices here, so
  the installed-build check is the owner's).

- 2026-11-21 P21.5 Two apps, two names: `tools/build-release.sh` copies each APK/AAB to
  `build/release/pao-<app>-<flavour>-<x.y.z-n>.<ext>` (`tools/lib/release_name.sh`, bats-tested);
  CI artifacts are `pao-<app>-<flavour>-android` and `pao-<app>-prod-ios`; documented in
  `docs/guides/release.md`.

- 2026-11-21 P21.4 Receipts carry the brand: logo tile header, `PaoWatermark` behind the items
  (ivory on dark) and the "Ask for it. PAO it." footer, on the customer receipt page and PDF and
  the partner receipt sheet.

- 2026-11-21 P21.3 Native splash via `tools/brand/splash.sh` (flutter_native_splash would need the
  same blocked dependency): Android pre-12 layer-list and 12+ SplashScreen API, light and night;
  iOS launch image and `LaunchBackground` colour with dark variants.

- 2026-11-21 P21.2 Launcher icons from `design/brand` via `tools/brand/app-icons.sh` (ImageMagick;
  flutter_launcher_icons cannot resolve beside melos): Android legacy + adaptive + monochrome,
  iOS single-size light/dark/tinted, admin favicon/PWA icons and manifest colours. The partner
  icons carry a tool badge (`design/brand/app-icons/partner/make.sh`).

- 2026-11-21 P21.1 `PaoLogo` (tile/wordmark from the brand SVGs via flutter_svg; ivory inverse
  on dark). Admin login and sidebar use it; the old admin PNG is gone; goldens show it.

- 2026-11-21 P20 complete: every PR check green on 98c1907 (goldens match on CI).

- 2026-11-21 P20.6 ADR-0038 (palette, type, light default, surfaces).

- 2026-11-21 P20.5 Goldens of the component gallery in light/dark × en/bn with the real Inter
  and Noto fonts (`pao_ui/test/goldens/`); the gallery takes `dark:` and follows a Bangla locale.

- 2026-11-21 P20.4 Even corners (cards 16, small 12, sheet tops 24; the leaf tip is gone);
  `PaoCard` is white with the navy shadow in light, an edged navy surface in dark.

- 2026-11-21 P20.3 Light by default (`ThemeModeController`, nothing saved = light). Appearance
  is its own page: Account › Appearance (customer), Profile › Appearance (partner); a Dark mode
  switch in the admin sidebar, saved in the browser.

- 2026-11-21 P20.2 Inter + Noto Sans Bengali bundled, system font on iOS (`PaoFonts.latinOn`);
  Fraunces and Plus Jakarta Sans removed; one scale (28/22/18/16/14/12), headings w600–700
  at -0.2. Fixed what the larger body text exposed: the home search hint overflowed narrow
  phones; the admin provider search clipped its retry button.

- 2026-11-21 P20.1 `PaoColors` on the §2 palette (light canvas F6F4EC, white cards, Ground
  wells; dark navy-ink 0E1322/151B2D/1B2338), new `elevated`, `sunken`, `spark`, `sparkInk`,
  `actionStrong`, `cardShadow`; `AccentPreset.navy` first and the default. AA tests extended.

- 2026-11-21 P19 complete: every PR check green on e319ed7 (Android builds included).

- 2026-11-21 CI: Android builds failed on 429s from Maven Central reached through the Gradle
  Plugin Portal; `.github/gradle/maven-mirror.gradle` now puts Google's Central mirror first in
  build-script repositories (checked with a local Gradle build).

- 2026-11-21 P19.4 READMEs for the root, `Backend`, `Frontend`, `infra`, `tools`, `docs` and every
  .NET project; `docs/guides/getting-started.md`; `Backend/docs/conventions.md` retitled.
  `appsettings.Local.example.json` stays in `Backend/`: every `config/*.json` is loaded at run time.

- 2026-11-21 P19.3 `Frontend/test/e2e` → `Frontend/e2e`; `PAO.code-workspace`, `.vscode/`
  (extensions, launch: API, Worker, Migrator, three apps; tasks: build, pao up/down/ci/test);
  only `.vscode/settings.local.json` is ignored.

- 2026-11-21 P19.2 `Backend/api`, `config`, `database/changes` (was "DB Changes"),
  `database/seed`, `docs` (+ `conventions.md` from PAO.AI); `Logs` untracked. Runtime paths
  (`PaoPaths`, `MigrationFiles`, seed), the image, gates and `pao` scripts follow. Deployments
  that set `PAO_HOME` by hand need the new folder names (`config/`, `database/`).

- 2026-11-21 P19.1 .NET projects in `Backend/src`, `Backend/tests`, `Backend/tools`; `PAO.sln` at
  the root. `PaoPaths` finds the backend by `Directory.Packages.props`; gates, `.editorconfig`,
  scripts, Dockerfile and docs follow.

- 2026-11-21 P18 complete: every PR check green on 9de597f.

- 2026-11-21 P18.5 `docs/guides/push-testing.md`; Notifications pages show "Notifications are
  off" with a settings shortcut (`PushOffNotice`, `PushService.allowed/openSettings`).

- 2026-11-21 P18.4 iOS: `Runner.entitlements` (aps-environment, time-sensitive) on all 12
  Runner configurations of both apps, `UIBackgroundModes` remote-notification. The App IDs and
  provisioning profiles need Push Notifications and Time Sensitive enabled (owner action).

- 2026-11-21 P18.1 permission reason sheet (`showPushReason`, en/bn) before the first
  permission prompt, after sign-in; `PushService.permissionUndecided`. flutter_local_notifications
  pinned to 22.x: 23.x needs compileSdk 37.

- 2026-11-20 P18.1/3 `LocalNotifier` (flutter_local_notifications) creates the three
  high-importance channels and shows foreground messages on Android; iOS foreground
  banners via presentation options; local and launch taps join `PushService.opened`;
  core library desugaring enabled in both apps.

- 2026-11-20 P18.2 FCM payload asks for heads-up: `PushChannels` maps every template to
  `pao_bookings` / `pao_account` / `pao_general`; Android channel_id + PRIORITY_HIGH, APNs
  priority 10, alert push type, time-sensitive for booking events.

Newest first. One line per finished task: `YYYY-MM-DD P00.1 short description (commit sha)`.

- 2026-11-14 Dark mode (System/Light/Dark in the customer and partner apps, admin follows
  the browser), theme-aware colours everywhere, Bangla theme wired to the locale, admin Home
  banners page (ADR-0037).
- 2026-11-14 Home banners API: `catalog.banners` with a seeded demo banner, admin CRUD at
  `/v1/admin/catalog/banners`, published list at `/v1/customer/banners` (ADR-0037 §2).
- 2026-11-14 Bangla type: Noto Sans Bengali replaces Hind Siliguri, larger size and line
  height when the app is in Bangla, so vowel signs are not clipped (ADR-0037).
- 2026-11-14 Sign-in fix from live logs: a repeat OTP request inside the resend minute with a
  live code answers 202 (no resend), so an app timing out on Render's cold start is not stuck
  on 429; the client IP skips private X-Forwarded-For hops (all users shared Render's 10.x).

- 2026-11-08 CI downloads retried: the Android NDK step, release files and image pulls in
  `tooling` (gitleaks, osv-scanner and promtool from their pinned images: GitHub kept answering
  release downloads with 504) and apt; main went red on these downloads, never on a test.

- 2026-11-07 MVP deployed: API on Render free (`https://pao-1-zbl8.onrender.com`,
  `JOBS_IN_API=true`), Neon set up from `database/changes/bundle` (68 tables, catalog seeded);
  the three apps' `config/prod.json` point at that host until `api.pao.com.bd` exists.

- 2026-11-06 MVP launch: `JOBS_IN_API` (default false) lets the API run the worker's relay
  and jobs through the same `AddBackgroundJobs` (`AddBackgroundJobsInApi`), for Render's
  free plan without a worker; start-up line `background jobs: in api|in worker`.

- 2026-11-06 MVP launch: `SMS_VERIFICATION_ENABLED`/`SMS_FIXED_CODE` (no SMS, fixed code,
  limits unchanged; prod starts without sslwireless), `Docs/Database/schema.md` with the
  index review (5 indexes in identity/0004, booking/0003, admin/0003),
  `database/changes/bundle/{schema,seed}.sql` from `migrate bundle`, checked in CI.

- 2026-10-25 P17 follow-up: last NestJS/JavaScript traces removed. k6 replaced by the C#
  load test `Backend/tests/PAO.LoadTests` (`./pao perf`, CI perf job without k6);
  `LegacyEnvironment` → `EnvironmentVariables`; comments, test names and docs neutral;
  security checklist evidence re-mapped to C# tests (3 tests added); PRD PDF regenerated.
- 2026-10-24 P17.8 cut-over: journeys ported to C# (13/13), k6 to Backend/tests/Load,
  NestJS backend and tooling deleted, ADR-0034 layout applied (Backend, Frontend, infra,
  tools, docs/guides, out/), CLI, hooks, workflows and docs switched.
- 2026-10-24 P17.6 apps for ADR-0035: partner due banner, 409 MERCHANT_DUE_LIMIT pay link,
  billing (ledger, payments) and pay screens; admin payments queue, merchant ledger,
  billing settings validation; customer cash on delivery; failure codes mapped; journeys
  added (7b8a0ff, d0e6902).
- 2026-10-17 P17.1 .NET foundation in Backend/: solution and projects, area skeletons
  and Shared contracts, config/Serilog/EF/migrator, mediator, mapper, auth, HTTP edge,
  Redis, outbox, jobs, storage, SMS, push, metrics, registration layout, Docs + gates
  (see git log for the sha).
- 2026-10-12 P15.6–7 cut-over: `./pao`, hooks and CI run the NestJS gates; API journeys
  ported to TypeScript (13/13); Go backend and Go tooling deleted, `backend/` is NestJS;
  CLAUDE.md, build docs and PRD describe NestJS; `./pao ci` green (5f2bcee).
- 2026-10-12 P15.5 parity: all 13 Go API journeys, partner/customer/admin app journeys
  and k6 nearby search (p95 125 ms at 50 rps) pass against the NestJS stack; fixed
  production route ordering and the perf seeder (20e33cd).
- 2026-10-12 P15.1–4 NestJS backend in `backend-nest/` (ADR-0032): platform (config, pino,
  metrics, pg + goose-compatible migrator, Redis keys/limiter/locks/idempotency, EdDSA
  JWT, argon2id, TOTP, AES-GCM, RBAC cache, spec-driven HTTP edge with RBAC decorators,
  outbox relay, advisory-lock scheduler, S3, health), sqlc TypeScript queries, all eleven
  modules with every Go test ported; 740 Jest tests at 100%. Go fixes on the way:
  Dhaka calendar dates for clearance issue date and 18th birthday, CA for the Go build.

- 2026-10-10 P11 partner app: sign-in, onboarding, resumable enrolment wizard with
  uploads, verification gate, home with presence heartbeat, requests with countdown,
  job flow (start code, extras, cash, rating), jobs, earnings, profile and push
  routing; 144 tests at 100%; dates generated as strings; journeys move to P14.
- 2026-10-09 P10 Flutter foundation: pao_core (Dio client, AppFailure, sessions with
  single-flight refresh, permissions, route guard + verification gate, connectivity,
  photo compression), pao_ui (10 accents, tokens, bundled fonts, 25 components, gallery,
  a11y tests), pao_l10n (en/bn ARB, every API error code, money/count/Dhaka-date
  formatters); the three apps boot with theme, language switch and a guarded route.
- 2026-10-09 P09 admin API: dashboard read model from events (cached 60 s), provider
  and customer search/detail/status via owners' contracts (ADR-0026), bookings monitor
  with filters, per-role RBAC table test over every protected route.
- 2026-10-09 P08.3 complaints: either party reports a booking (reason, description,
  ≤ 5 confirmed photos), TCK ticket numbers, admin queue with filters and cursor,
  assign/comment/resolve; `ComplaintResolved` notifies the reporter, is audited and a
  verified one flags the provider.
- 2026-10-09 P08.2 notification: bilingual templates for booking and verification
  events, inbox with read state, device tokens, FCM HTTP v1 push (capture adapter in
  dev/test), invalid tokens dropped, deduped per event; events for unknown bookings skip.
- 2026-10-09 P08.1 rating: reviews of completed bookings once per side with tags,
  incremental aggregates with distribution, public review lists, provider public
  profile; `testkit.CompletedJob` and `PAO_TEST_LOG=1` for server logs in tests.
- 2026-10-09 P07 perf: `./pao perf` seeds 2,000 online providers (`migrate perf-seed`)
  and runs `Backend/tests/Load/nearby.js`; nearby search p95 14 ms locally (limit 300 ms).
- 2026-10-09 P07.1–9 booking: state machine per booking-states.md, idempotent create with
  price/name snapshots, accept under provider + row locks (one active ASAP job), reject,
  timeout sweep, start code with lockout, catalog-only extras, cancel rules, lists,
  receipts, Dhaka earnings, nearby search with price summary, address/phone privacy;
  backend error codes now checked against the spec's ErrorCode enum.
- 2026-10-09 P06.3–6 verification: document steps with encrypted NID and block list,
  per-item review with reasons, levels recomputed under a row lock, Level 2 sessions
  with cooling-off, expiry and 30/7/1-day reminder jobs, audit of every decision,
  customer-schema privacy test; identity's provider gate now reads real levels.
- 2026-10-09 P06.1/2/7/8/9 provider: resumable enrolment wizard (profile steps, emergency
  contact OTP), profile with avatar, Redis GEO presence with heartbeat reaper,
  FindNearby (Level 2 first, women-only, working radius), read-model and quality flags.
- 2026-10-09 P05 customer: profile with verified avatar, up to 10 addresses with PostGIS
  pins inside Bangladesh, default switching and promotion on delete, launch-area check
  from the service_area setting, erase on AccountDeleted.
- 2026-10-09 P04 catalog, media, audit, settings: versioned prices with cached published
  tree and BN/EN trigram search, idempotent YAML seed (`./pao seed`), presigned uploads
  with per-purpose rules and audited 5-minute document views, orphan purge job,
  append-only audit log fed by events, typed admin settings with cache invalidation.
- 2026-10-09 P03 identity: phone OTP sign-in with rate limits and lockout, rotating
  refresh families with reuse detection, admin password + TOTP with cookie refresh,
  /v1/me*, account deletion, status changes with phone block, admin users and role
  editor, RBAC source, spec-wide 403 table test; test kit for full-API tests.
- 2026-10-09 P02 platform: config, logx, metrics, db (pool, tx, migrator), redisx (rate
  limiter, lock, idempotency, denylist), httpx (errors, cursors, spec validation,
  middleware chain, router, server), auth (EdDSA JWT, argon2id, TOTP), rbac cache,
  eventbus + outbox relay, River jobs, S3 storage, health, internal/app wiring.
- 2026-10-09 P01 contracts: OpenAPI spec + bundle, Go strict server and Dart client
  generation, 11 module contracts and READMEs, per-module migrations with RBAC seed,
  migration runner + test kit, booking state spec, catalog seed.
- 2026-10-09 P00 bootstrap: skeleton, Go module + healthz, Flutter workspace, Docker
  stack, `pao` CLI + bats tests, hooks, coverage gate, CI workflows, docs and ADRs.
