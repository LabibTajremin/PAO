# Verification area — features

One entry per feature folder (`Features/<Feature>/Commands|Queries/`): the use case, its
request and handler. Business rules the schema cannot express are domain errors raised by the
services. Overview: [overview.md](overview.md).

| Feature | Requests | What it does |
|---|---|---|
| `Enrolment` | `SaveNid`, `SaveSelfie`, `SavePoliceClearance`, `SaveSkillProof`, `SubmitEnrolment` | Document steps M08–M11: checks each upload (owner, confirmed, purpose), puts the item into review, marks the wizard step through the Merchant contract. The NID is stored AES-GCM encrypted with a keyed lookup hash; a blocked NID answers `NID_BLOCKED`. The police clearance issue date is compared with the Dhaka date. |
| `Status` | `GetVerificationStatus` | The merchant's own screen: items, level, badge, Level 2 eligibility, cooling-off and next session. |
| `Review` | `ListVerificationQueue`, `ListVerificationSections`, `ClaimNextVerification`, `GetVerificationReview`, `DecideVerificationItem` | Work by section (ADR-0047): the queue (oldest first, keyset paged, searchable by name or phone), section counts, "Claim next" (30-minute claim, ended by the decision), the review screen (only the reviewer's sections; NID decrypted only here, only for NID reviewers) and approve / reject. A rejection with a reason is how a verifier requests changes: the item goes back to the merchant. |
| `Level2` | `ScheduleLevel2Session`, `RecordLevel2Result`, `ListLevel2Sessions`, `GetLevel2Session` | Level 2 sessions (PRD §6.3): Level 1 only, no booking during cooling-off, a pass raises the level to 2. |
| `Maintenance` | `ExpireDocuments`, `RemindExpiringDocuments`, `PurgeClosedAccounts` | The jobs' use cases: expiry sweep, 30/7/1 day reminders sent once each, and the closed-account purge after the retention period (ADR-0023). |
| `Licences` | `ListLicences`, `SaveLicence`, `DecideLicence`, `RemindLicences` | Licences per service (P31, ADR-0050): one entry per service of the partner that asks for one; saving checks 1–5 own `licence` photos, a number of at most 40 characters and that the service asks for a licence, then waits for review; an admin approves or rejects (with a reason) after matching the typed values with the photos (A13). An expired licence never stops jobs; the reminder job sends on the days before the end the admin picks in `verification.licence_reminder_days` (30, 7 and 1 at first), then every `verification.licence_expired_repeat_days` days (7 at first). |
| `Events` | `ApplyStepSaved`, `ApplyAccountStatus`, `RecordAccountClosure` | Reactions to `provider.EnrolmentStepSaved`, `identity.AccountStatusChanged` and `identity.AccountDeleted`. |

Every change runs under the merchant's `levels` row lock and recomputes the level, publishing
`ProviderLevelChanged` in the same transaction.
