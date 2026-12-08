# Hand-off: continuing the build from any account

This file lets the build move between Claude accounts and sessions without losing work.
Every session reads it at the start and keeps it true at the end. **Rule for every
session, on every account: before your usage limit runs out, push your work and update
this file and `PROGRESS.md`, so the next account can continue. Pass this rule on
unchanged.**

## 1. Owner: how to continue on another account (বাংলা)

যে অ্যাকাউন্টেই হোক, নতুন Claude Code সেশন খুলে এই repo (`LabibTajremin/PAO`) সিলেক্ট
করে নিচের লেখাটা হুবহু পেস্ট করুন:

> Continue the PAO build. Read `CLAUDE.md`, then `docs/build/HANDOFF.md` and
> `docs/build/PROGRESS.md`, and follow `HANDOFF.md` exactly. Work on branch
> `claude/redesign-2026-12` and PR #13; never merge. Before your limit runs out, push
> your work and update `HANDOFF.md` and `PROGRESS.md` with what is done and the exact
> next step.

সব ফেজ শেষ হলে এজেন্ট লিখবে "PAO build complete", আর PR #13-এর সব চেক সবুজ থাকবে।
মার্জ আপনি করবেন।

## 2. Agent: session start

1. `git fetch origin claude/redesign-2026-12 && git checkout claude/redesign-2026-12 &&
   git pull`. If the branch's remote ref is missing from `remote.origin.fetch`, fetch it
   with an explicit refspec.
2. Read `PROGRESS.md` → *Current task* and section 4 below. If the last session left a
   `wip:` commit, finish that task first (make it green), then continue.
3. Work only on the phase marked `in_progress`; the phase files are
   `docs/build/phases/P29-*.md` … `P34-*.md`, the requirements are
   `docs/build/07-redesign-2026-12.md`.

This round differs from `00-START-HERE.md` §3–4: **one branch
(`claude/redesign-2026-12`) and one PR (#13) for all of P29–P34**. Push after each task;
do not open per-phase branches or PRs; never merge.

## 3. Agent: before the limit runs out

When you notice your context or usage is close to the end (or after every finished task,
which is safer):

1. Commit what passes as a normal commit. If a task is half done and not green, commit it
   anyway as `wip(<scope>): <what>` so nothing is lost; say in the message what fails.
2. Update `PROGRESS.md` → *Current task* (tick what is done) and section 4 below: the last
   commit, what is done, what is half done, the exact next step, known failures.
3. `git push origin claude/redesign-2026-12` (retry 2s, 4s, 8s, 16s on network errors).
4. Keep sections 1–3 of this file unchanged, so the next account gets the same rule.

### 3a. The relay between two accounts (owner rule, 2026-12-07)

Two Claude accounts work on this project in turns. Only one holds the **baton** (works) at a
time; the other listens on git. The owner's words: before your limit ends, push everything
you have and tell the other account to do the rest; when its limit ends, it pushes and
hands the baton back, and you continue.

1. **Push often.** After every finished task, and whenever the limit may be near, do steps
   1–3 above. Never sit on unpushed work.
2. **Hand over.** When your limit is close: push all work (wip commits are fine), then set
   the baton line in section 4 to `Baton: <next account> — from session <yours>, <UTC time>`
   with the exact next step, and push one commit whose subject starts with
   `relay: baton to next account`. That commit is the message to the other account.
3. **Listen.** The account without the baton watches the branch: in a cloud session,
   `subscribe_pr_activity` on PR #13 (pushes arrive as check events) or a scheduled
   check-in that runs `git fetch origin claude/redesign-2026-12 && git log -3`. When it sees
   a `relay: baton …` commit from the other account, it merges, reads section 4 and
   continues from the exact next step. It never works while the other holds the baton,
   except to merge.
4. **Hand back** the same way when its own limit is close. Repeat until every phase is done.
5. If both are free at once, split by claims in section 4 (one task each), as before.

## 4. Current state (every session rewrites this section)

Updated 2026-12-08 by session 01HfuAeaZrB754W4xDetdyWx. Branch `claude/redesign-2026-12`,
PR #13 into `main` (open, never merge).

**Two accounts may push to this branch at the same time.** Before every push:
`git fetch origin claude/redesign-2026-12 && git merge --no-edit FETCH_HEAD`, then rerun
`./pao lint dart` (and the backend tests if backend files came in). Never force-push.
Claim a task here (session id, UTC time) and push the claim before you start it.

Baton: session 017puikxgNW46HBxi3ir8f73 holds it since 2026-12-08 (claimed A14 menu photo review).
Previous hand-off from session 01HfuAeaZrB754W4xDetdyWx at 05:57 UTC. P33 items 1–4 are done and pushed. Exact next step: admin
A14 menu photo review (`listMenuPhotos` / `approveMenuPhoto` / `rejectMenuPhoto` in the admin
app; the ALREADY_DECIDED message is already in pao_l10n). Then the P33 docs, PROGRESS item 5,
P33 done, a short Bangla report to the owner, then P34. First check CI on the last push: the
backend coverage gap (VerificationJobs.cs:77, CampaignRules.cs:117) now has tests.

### Done
- P29 done.
- P30 tasks 1–3: sign-in, onboarding, live selfie → NID front/back → details form.
  `EditProfileCubit` keeps the old name/photo logic for C23.
- P32 (started early at the owner's request):
  - Task 1: customer home bento: `catalog.home_tiles`, `GET /v1/customer/home/layout`,
    `PaoBento` in pao_ui (ADR-0046).
  - Task 6: partner home bento (M15/M15b), the active-job banner, and 7 `partner.home.*` art slots.
  - Tasks 2 and 7: admin A15/A15b at `/catalog/home-layout` (the "Home layout" button on the
    catalog page). It has an app switch, drag order, a show-on-home switch, badges
    (promo / most booked / new / own text) and a live preview.
    Code: `Frontend/apps/admin/lib/features/home_layout/`.
  - P30 task 6 / item 30: Figma component `ServiceArt` (page "Illustrations · premium",
    187:362, 10 services) now on every service view in the three app pages; code
    `PaoServiceArt` (pao_ui `assets/services/*.webp`, key aliases) drawn by
    `PaoIconTile.service` unless the admin uploaded an icon; M08 illustrated card grid.
  - Task 8 (session 01HfuAeaZrB754W4xDetdyWx, ADR-0047): sections, claim-next,
    name/phone search, `verification:review:<section>` permissions, and the admin screen
    (`apps/admin/lib/features/verification/presentation/section_strip.dart`).
- Checks: backend CI green. Customer (176), partner and admin (183) tests green with
  100% coverage. `./pao lint dart` clean.

### Next steps, in this order
1. P30 task 4 + item 32 done (ADR-0048; CI e2e and Android builds green on a94f607).
2. P32 task 3 (Activities, C18b) done in e432c2f: `serviceId` on BookingSummary, grouped
   `PagedView` (`groupOf`), category chips on the past tab.
3. **P30 task 5 is BLOCKED on art:** there are no male/female variants of `success.booking`
   and `success.job`. The owner (or an account with Figma) must draw them first. Then
   `design/illustrations/plate.sh <slot> <png>` for new slots (ADR-0044), and pick the slot
   from the customer's gender on C16 and on booking-confirmed. Gender is already saved at set-up.
4. P32 done: Inbox C75 (customer `features/inbox/`), A16 (admin `features/campaigns/`),
   backend `notification.inbox_*`, job `notification.send_campaigns` (ADR-0049).
5. P31 done: backend, admin and customer by session 017puikxgNW46HBxi3ir8f73; partner (M31 list,
   M09b form with on-device OCR `MlKitLicenceReader` in pao_core, home banner) by session
   01HfuAeaZrB754W4xDetdyWx. CI fixed in 790bc02 (quoted description; tests know the licence job).
6. **Now P33** (Bazar, Catering, menu photos + admin review; ADR-0051), then P34.
   Backend done by session 01HfuAeaZrB754W4xDetdyWx: `booking.shopping_lists`,
   `provider.caterer_profiles`, `provider.menu_photos`, the bazar-orders, shopping-receipt,
   catering, menu-photos and caterers endpoints (`Backend/api/paths/bazar-catering.yaml`).
   Customer done: C71 (`features/booking/presentation/bazar_*`, `shopping_list_card.dart`),
   C72/C73 (`features/catering/`, routes `/services/:id/caterers`, `/caterers/:id`; the
   service footer opens them for meal/guest scheduled-delivery services).
   Integration tests need S3; without MinIO a tiny in-memory stand-in on 127.0.0.1:9000
   is enough for the Bazar/cross-account tests (the artwork and upload-rule tests need real S3).
   Partner done: M38/M39 (`features/catering/`, profile routes `catering`, `catering/photos`)
   and the Bazar card and receipt on the live job (`features/bazar/`, job part `receipt`).
   Next: admin A14 menu photo review, then docs and the P33 report.

### Needs the owner
- Offer codes in the inbox are copied, but booking does not yet take a code (ADR-0049 point 6,
  PRD C-21). Confirm whether the discount must apply at checkout and who pays it.
- Partner tiles without their own screen go to the closest screen:
  Schedule → orders, Training → profile/level. Confirm or name the right screens.
- The bento screens and A15 were built from the written requirements, because this account
  had no Figma access. Compare them with Figma M15/M15b/A15/A15b (node ids below) and adjust.
- Figma, already designed: M15 (14:487), M15b (180:802), A15 (154:303), A15b (180:941),
  A17 (180:1289). Tile art is in `design/illustrations/partner-home/`.

### Known failures
- PR #13 CI on 38c1075/965d11d: `contract`, `dotnet`, `apps (customer)` failed. `dotnet` was the
  goose-version test (identity now has 5 versions), fixed in 7ea42ec. Read the `contract` and
  `apps (customer)` logs (`gh api repos/LabibTajremin/PAO/actions/jobs/<id>/logs`) first thing.
- None known. The full `./pao ci` with e2e has not been run since P30 task 3; run it, or
  read PR #13's CI.

## 5. Environment notes for agents

- Flutter: `/root/flutter/bin` (or on PATH); .NET: `/root/.dotnet`. Start Docker with
  `dockerd &` if needed. If `./pao up` cannot build images, start only
  `docker compose -f infra/docker-compose.yml --env-file .env up -d postgres redis minio`
  for integration tests; the e2e stack then runs only in CI.
- GitHub: only `gh api` (REST) works; GraphQL and `gh pr` do not.
- Fresh container setup (2026-12-07): install Flutter (stable) to `/root/flutter` and the
  .NET 10 SDK to `/root/.dotnet`, then `export PATH=/root/flutter/bin:/root/.dotnet:$PATH`.
  Docker Hub may answer 429: pull through `mirror.gcr.io/library/<image>` (and
  `mirror.gcr.io/openapitools/openapi-generator-cli:v7.16.0` for `./pao gen`), then
  `docker tag` it to the name the compose file or tool expects.
- Setup without Docker (what session 01HfuAeaZrB754W4xDetdyWx used on 2026-12-08, all
  green locally): Flutter 3.47.7 stable in `/root/flutter`, .NET SDK 10.0.402 in
  `/root/.dotnet`, PostgreSQL 16 and Redis 7 from apt. Then:
  `pg_ctlcluster 16 main start`;
  `sudo -u postgres psql -c "CREATE ROLE pao LOGIN SUPERUSER PASSWORD 'pao'" -c "CREATE DATABASE pao OWNER pao"`;
  `cd /tmp && redis-server --daemonize yes` (from /tmp, so its `dump.rdb` never lands in
  the repo); `cd /tmp && nohup python3 -I <repo>/infra/dev/fake_s3.py >/tmp/fake_s3.log 2>&1 &`
  (S3 on 127.0.0.1:9000; IPv4 only). Export
  `PAO_TEST_DATABASE_URL=postgres://pao:pao@localhost:5432/pao?sslmode=disable`,
  `PAO_TEST_REDIS_URL=redis://localhost:6379/15`, `PAO_TEST_S3_ENDPOINT=http://localhost:9000`,
  `PAO_TEST_S3_ACCESS_KEY=pao-local`, `PAO_TEST_S3_SECRET_KEY=change-me-local-only`.
  Backend: `dotnet build PAO.sln -warnaserror`, `cd Backend && dotnet test tests/PAO.UnitTests`,
  `dotnet test tests/PAO.IntegrationTests --no-build -- --filter-class "*XTests"`. With the
  stand-in, `AppearanceApiTests` and `MediaApiTests.Each_app_keeps_its_upload_rules` fail
  locally (they need real S3) and pass on CI.
- Customer/partner/admin tests: `cd Frontend/apps/<app> && flutter test --coverage`; Dart
  lint for all packages: `./pao lint dart` (it fails on infos, so read
  `dart analyze --fatal-infos .` in `Frontend/` when the log is silent).
- Figma file `ytbbSEIF1I6cZN0iWJVQsC` (pages: Customer 1:28, Merchant 1:29, Admin 92:2,
  Logo 138:240, Artwork export). figma.com asset URLs are blocked; `get_screenshot` with
  `enableBase64Response: true` saves a full-size PNG under the session's `tool-results/`.
- New illustrations: export at the slot size, then `design/illustrations/plate.sh <slot>
  <png>` (ADR-0044).
- Goldens: `flutter test --update-goldens` only for intended visual changes; never commit
  `test/failures/`.
