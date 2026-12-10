# PAO — agent rules

You are building PAO, a home-services marketplace for Bangladesh: .NET backend (`Backend/`), Flutter apps (`Frontend/`).
These rules apply to every session. Read them fully; they are short on purpose.

## Where things are

| Need | File |
|---|---|
| How the build runs, phase order, git flow, resume | `docs/build/00-START-HERE.md` |
| Current state — **read this first, every session** | `docs/build/PROGRESS.md` |
| Moving the build between accounts, limit rule | `docs/build/HANDOFF.md` |
| Code rules (size limits, comments, naming) | `docs/build/01-conventions.md` |
| Architecture, Redis, RBAC, security | `docs/build/02-architecture.md` |
| Test strategy, coverage gates, `pao` CLI | `docs/build/03-testing.md` |
| Decisions on PRD open questions | `docs/build/04-decisions.md` |
| Screen list mapped to Figma | `docs/build/05-screens.md` |
| Update round 2026-11: owner requirements and decisions (P18–P28) | `docs/build/06-update-2026-11.md` |
| Redesign round 2026-12: owner requirements and decisions (P29–P34) | `docs/build/07-redesign-2026-12.md` |
| Brand assets, illustrations, icons, owner references | `design/` |
| The phase you are working on | `docs/build/phases/PNN-*.md` |
| Product requirements (plain text) | `docs/prd/PAO-PRD.txt` |
| Backend rules and layout (.NET, read before touching `Backend/`) | `Backend/docs/conventions.md` |
| Backend reference (areas, config, database, operations, testing) | `Backend/docs/` |
| API contract | `Backend/api/openapi.yaml` |
| The `pao` CLI internals, hooks, CLI tests | `tools/` |
| Compose stack, e2e stack, monitoring, scanner configs | `infra/` |
| Handover, release, deployment and other guides | `docs/HANDOVER.md`, `docs/guides/` |

## Non-negotiables

1. Work only on the phase marked `in_progress` in `PROGRESS.md`. Never skip ahead.
2. A task is done only when `./pao ci` passes locally: lint, architecture rules, unit,
   integration and e2e tests, and 100% coverage of hand-written code.
3. Never weaken a gate to get green: no deleting tests, no `//nolint` without a reason,
   no new coverage exclusions, no `skip`. Fix the code instead.
4. Never commit secrets. Configuration comes from environment variables only.
5. Update `PROGRESS.md` after every completed task, then commit. It is how the next
   session resumes. Before a usage limit runs out, push your work and update
   `docs/build/HANDOFF.md` §4, so another account can continue.
6. Keep files small (C# ≤ 250 lines, Dart ≤ 200 lines, methods ≤ 40 lines). Split
   instead of growing.
7. Comments explain *why*, never *what*. No AI narration ("Here we…", "Step 1").
8. When the PRD and these docs disagree, the PRD wins for behaviour and these docs win
   for engineering. If both are silent, use `04-decisions.md`, then record a new ADR.

## Token discipline

- Read only what the current task needs: its phase file, the PRD section it cites and the
  area docs (`Backend/docs/Areas/<Area>/`). Do not re-read files you have already read in this session.
- Search with `rg` or Grep before opening files; open line ranges, not whole files.
- Prefer generators (the OpenAPI bundle, the OpenAPI Dart client, l10n) over hand-written
  boilerplate.
- Do not paste long command output into your notes. Summarise failures in one line.

## Working with the owner

- Before starting any task, tell the user roughly how long it will take and what it covers, then start.
- Any design change goes into Figma first, so the owner can see it, and is coded only after.
