# ADR-0045: Customer identity on the profile: selfie, NID, read on the device

- Status: Accepted; point 4 amended by ADR-0048 (Bangla address)
- Date: 2026-12-07
- Source: owner redesign in Figma (07-redesign-2026-12.md, screens C05, C05b, C05c, M05–M07), phase P30.

## Context

The redesign makes profile setup start with a live selfie (camera only), then both sides
of the NID card. The app reads the name, date of birth and NID number from the card and
fills the form; every field stays editable and the NID number is optional. The customer
also picks a gender, used for women-only services and to choose illustrations.
Until now the customer profile held only a name, a language and an avatar.

## Decision

1. `customer.customers` gains `gender` (`male` or `female`), `date_of_birth`, `email`,
   `nid_ciphertext` and the media ids of the selfie and the two NID sides. The NID number is
   encrypted with `DataCipher`, as the partner NID is, and
   `migrate reencrypt` rewrites it on key rotation.
2. `CustomerProfileUpdate` takes these as optional fields; a missing field keeps the stored
   value, so older apps and the plain name edit do not wipe them. An empty `email` or
   `nidNumber` clears it. Each photo must be the customer's own confirmed upload with the
   matching purpose (`selfie`, `nid_front`, `nid_back`).
3. `CustomerProfile` returns `gender`, `dateOfBirth` and `email` only. The NID number and the
   photos are never returned: customer answers carry no verification documents (the
   `Customer_answers_never_carry_verification_documents` gate).
4. Reading the card happens on the device with ML Kit's Latin text recognition (the NID
   prints the English name, the date of birth and the number in Latin script). The app talks
   to it through a `NidReader` port in `pao_core`, so tests use a fake and the parser is
   plain Dart. Nothing is sent to a server for OCR.
5. Customers are not reviewed: the photos are stored for disputes and support (PRD §11),
   unlike the partner enrolment, which a verifier reviews.

## Consequences

- The selfie being camera-only is enforced by the app (`PhotoSource.capture`); the API
  cannot tell a camera photo from a gallery one.
- A badly read card only pre-fills fields; the customer corrects them before saving.
