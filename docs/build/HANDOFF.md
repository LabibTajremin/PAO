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

## 4. Current state (every session rewrites this section)

- Branch `claude/redesign-2026-12`, PR #13 into `main` (open, never merge).
- P29 done (CI green on 17993a7). P30 in progress: tasks 1 (sign-in) and 2 (onboarding) done.
- Next step: P30 task 3, live selfie then NID front/back (Figma C05 123:2, M05 13:337,
  M06 13:307, M07 13:67).
- Known failures: none.

## 5. Environment notes for agents

- Flutter: `/root/flutter/bin` (or on PATH); .NET: `/root/.dotnet`. Start Docker with
  `dockerd &` if needed. If `./pao up` cannot build images, start only
  `docker compose -f infra/docker-compose.yml --env-file .env up -d postgres redis minio`
  for integration tests; the e2e stack then runs only in CI.
- GitHub: only `gh api` (REST) works; GraphQL and `gh pr` do not.
- Figma file `ytbbSEIF1I6cZN0iWJVQsC` (pages: Customer 1:28, Merchant 1:29, Admin 92:2,
  Logo 138:240, Artwork export). figma.com asset URLs are blocked; `get_screenshot` with
  `enableBase64Response: true` saves a full-size PNG under the session's `tool-results/`.
- New illustrations: export at the slot size, then `design/illustrations/plate.sh <slot>
  <png>` (ADR-0044).
- Goldens: `flutter test --update-goldens` only for intended visual changes; never commit
  `test/failures/`.
