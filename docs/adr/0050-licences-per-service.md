# ADR-0050: Licences per service

- Status: Accepted
- Date: 2026-12-07
- Source: owner requirements (07-redesign-2026-12.md items 12, 13, 14 and 31), phase P31.

## Context

Some services need a licence (a driver needs a driving licence, an electrician may hold a
trade licence). The admin says per service whether a licence is off, optional or required,
from a list of licence types. Partners add photos, the number and the expiry date. An expired
licence must not stop jobs; customers see a red "Licence expired" badge and a warning before
booking, and the partner is reminded to renew.

## Decision

1. Catalog owns `catalog.licence_types` and two service columns, `licence_requirement`
   (`off` by default) and `licence_type_id`, set with the rest of the service. Anything but
   `off` needs an existing type. A type can be switched off without losing old licences.
2. Verification owns `verification.licences`, one row per partner and service, with 1–5
   `licence` photos (a new upload purpose), the typed number and the last valid day (a Dhaka
   date). Saving puts the licence back to `pending` and resets its reminders; an admin
   approves or rejects it with a reason after matching the typed values with the photos (A13).
   Licences are not verification items, so they never change a partner's level.
3. A partner "has no valid licence" for a service when the licence's date has passed, or when
   the service requires one and none is on file (a rejected one counts as none). Search does
   not filter them out; `ProviderCard.licenceExpired` carries the flag to C10 and C11b. A
   pending licence counts as valid until it is decided.
4. The worker job `verification.licence_reminders` (daily 09:15 Dhaka) sends
   `LicenceExpiring` at 30, 7 and 1 days left, each once, then `LicenceExpired` on the first
   day after the end and every 7 days while it stays expired. Notification turns them into
   inbox entries and account pushes.
   Amended 2026-12-19 (owner): the admin picks the days on A12, stored as
   `verification.licence_reminder_days` (1–8 days from 1 to 365, seed `30,7,1`) and
   `verification.licence_expired_repeat_days` (1–90, seed 7). A changed list applies from the
   next run; a licence already reminded at a day that is no longer listed is reminded at the
   next listed day below it.
5. The licence number and expiry are read from the photo on the device (item 31), the same way
   as the NID (ADR-0048); the server stores what the partner confirmed.

## Consequences

- One more join for the nearby list (one query for all listed partners).
- The rule is per service, not per sub-service. A finer rule would need a new column.
- Needs the owner: whether a required licence should block jobs after some grace period.
