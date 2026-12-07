# ADR-0047: Verification by section, with claims and search

- Status: Accepted
- Date: 2026-12-07
- Source: owner request 2026-12-07 (07-redesign-2026-12.md item 28), Figma A17, phase P32 task 8.

## Context

All verification items of a partner sat in one queue that every verifier worked. With many
partners waiting, the owner wants each kind of check (NID, live selfie, police clearance,
skill proof, address and the rest) to be its own queue, worked by the people assigned to it,
and wants to find a partner quickly by name or phone.

## Decision

1. A section is a verification item type (`ItemType.All`). The driving licence becomes a
   section when P31 adds it as an item type; nothing else changes then.
2. `verification:review` still opens the verification screens. What a reviewer may see and
   decide inside them comes from two new kinds of permission:
   - `verification:review:all`: every section (granted to `verifier` and `super_admin`, so
     existing roles keep working);
   - `verification:review:<item_type>`: that section only.
   A super admin assigns sections by giving roles these permissions in the existing role
   editor (A-10), then gives admins those roles. The colon form follows the other
   permission names, not the dotted form in the phase file.
3. Inside the screens, everything stays in the reviewer's sections:
   - the queue lists only pending items of their sections;
   - the review shows only their sections' items, and the NID number only to NID reviewers;
   - approving or rejecting another section's item is `403 OUT_OF_SECTION`.
4. `GET /v1/admin/verifications/sections` gives, per section the reviewer holds, how many
   partners wait, how many of those nobody has claimed, and the oldest submission.
5. `POST /v1/admin/verifications/sections/{itemType}/claim` ("Claim next") gives the reviewer
   the oldest partner in that section that nobody else holds. A claim lasts 30 minutes and
   ends when the item is decided. It stops two reviewers opening the same item; it does not
   lock the item (an admin with the section can still decide it from search).
   Claims live in `verification.claims`.
6. The queue takes `q`, a name or phone number, matched by the Merchant area's existing
   provider search. The result keeps the section rules above. Queue rows now carry the
   partner's phone.

## Consequences

- Section permissions are data, so a new verifier team needs no deployment.
- An admin with `verification:review` but no section permission sees empty screens; the
  role editor lists the section permissions next to it.
