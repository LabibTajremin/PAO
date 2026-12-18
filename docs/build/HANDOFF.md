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

Updated 2026-12-19 by session 01HfuAeaZrB754W4xDetdyWx. Branch `claude/redesign-2026-12`.
PRs #13–#16 are merged; PR #17 is open with the redesign, QA fixes 1–3, partner icon B, the
per-app splash, the 2026-12-18 Figma-matching round (A03/A05/A10/A15/A16/A20), DSN-0006 and the
admin-chosen licence reminder days. Six migrations are not on production yet (verification 5,
catalog 10–12, notification 3, admin 7); they were rehearsed on Neon branch
`migrate-rehearsal-2026-12-18`. The owner's order: finish the code, get CI green, then apply them
to production from the session (Neon MCP `run_sql`, blocks from the bundle in order), then the
owner deploys Render. Until that deploy, the deployed API's campaign endpoints fail (they read the
old `area` column). No seed or Supabase upload is needed this round.
The owner pastes the text below into the next session.

You are continuing work on PAO, a home-services marketplace for Bangladesh.
Repo: labibtajremin/pao. Backend .NET in `Backend/`, Flutter apps (customer, partner/merchant, admin) in `Frontend/`.
Work on branch `claude/redesign-2026-12` (create it from main if missing).

### Standing rules from the owner (always follow)

1. Reply to me in Bengali. Before starting any task, tell me roughly how long it will take and what it covers.
2. Read `CLAUDE.md`, then `docs/build/PROGRESS.md`, before anything else.
3. Any design change goes into Figma first, then code.
   - Mock-ups file: `dKcZVXiiRfJCtRG7nzdsWY`
   - Owner's redesign file: `ytbbSEIF1I6cZN0iWJVQsC`
4. A task is done only when `./pao ci` passes, with 100% test coverage.
   - Never weaken a gate: no skip, no deleting tests, no new coverage exclusions.
   - Add tests for every new case, including production-like start-up cases.
5. File size limits: C# ≤ 250 lines (tests ≤ 400), Dart ≤ 200 lines (tests ≤ 300). Methods ≤ 40 lines.
6. Comments explain why, never what.
7. Never commit secrets. Hand secrets to me only as files in the gitignored `out/`.
8. Update `docs/build/PROGRESS.md` after each finished task, commit and push.
   - Before a push: `git fetch origin claude/redesign-2026-12 && git merge --no-edit FETCH_HEAD`
   - Never force-push. Never merge PRs; I merge them.
9. Open a PR to main for finished work and watch its CI until green.
10. Don't stop until a task is complete.

### Production

| Part | Where |
|---|---|
| Database (Postgres) | Neon (not Supabase). `DATABASE_URL` on Render points to Neon. |
| File storage | Supabase Storage only |
| API | Render free plan, https://pao-1-zbl8.onrender.com |
| Admin web | Vercel, project `pao-admin` |

- OTP is the fixed code `123456` for now (`SMS_VERIFICATION_ENABLED=false`, `SMS_ADAPTER=console`). It must keep working.
- Migrations, either way:
  - Set `MIGRATE_ON_START=true` on Render and redeploy.
  - Or run `Backend/database/changes/bundle/schema.sql` in Neon's SQL editor (database `neondb`). It is idempotent.
- Reference data (catalog, service paintings, artwork): set `SEED_ON_START=true` on Render (ADR-0056).
  The API seeds at start only when `Backend/database/seed/` changed, and keeps admin edits.
  `bundle/seed.sql` writes icon keys only, no paintings.
- App releases:
  - The "release apps" workflow publishes v1.0, v1.1, v1.2, … as GitHub Releases.
  - It needs 4 `PAO_ANDROID_*` secrets.
  - Each new APK installs over the previous one. The old 0.1.0-189 APK must be uninstalled once.

### Done so far (merged)

- Phases P29–P34.
- Production start-up tests.
- MIGRATE_ON_START.
- The release workflow.
- Admin Insights.
- Admin Payments (ADR-0055):
  - search by merchant phone, newest first, with merchant name and phone
  - year filter
  - a section per category; each payment is auto-tagged and split by service, FIFO over the merchant's commissions
  - each section confirms its own part; the last part credits the ledger

Open: PR #17 (README: "Where production runs").

### Open problems to solve now

1. QA batch 4 (design defects), see PROGRESS.md "QA fixes" item 4: the left items need Figma
   first (empty-state art on dark, DSN-0006) or match existing Figma admin frames
   (DSN-0020/21/22/24/27/28/30/31).
2. Owner actions: set Render `S3_PUBLIC_BASE_URL` to the Supabase public bucket URL; APIC-0048
   needs the Dhaka launch polygon; the Neon branch `seed-rehearsal-2026-12-16` can go when the
   owner says so.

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
  `dotnet test tests/PAO.IntegrationTests --no-build -- --filter-class "*XTests"`. The
  stand-in speaks HTTP/1.1 and decodes streaming uploads. Only
  `MediaApiTests.Each_app_keeps_its_upload_rules` fails locally (it needs real S3's presigned
  limits) and passes on CI.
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
