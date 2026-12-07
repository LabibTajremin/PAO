# ADR-0048: Reading the Bangla address from the NID on the device

- Status: Accepted
- Date: 2026-12-07
- Source: owner request (07-redesign-2026-12.md item 32), phase P30 task 4. Amends ADR-0045 point 4.

## Context

Set-up (C05) now asks for a present and a permanent address. The permanent address is
printed on the back of the NID, but only in Bangla. ML Kit, which reads the English fields
(ADR-0045 point 4), has no Bengali model, so it cannot read it.

## Decision

1. The back side is read a second time with Tesseract and its Bengali model, on the phone
   (`flutter_tesseract_ocr` 0.4.32, BSD-3). The model is `ben.traineddata` from
   `tessdata_fast` (856 KB, sha256 `31163084c279aaebd376216f0c3d5c17ad4b5fee8db49dae79c20000b5de5964`),
   bundled in the customer app under `assets/tessdata/`. Still nothing is sent to a server
   for OCR.
2. `MlKitNidReader` takes the Bangla reader as an optional function, so `pao_core` does not
   depend on the plugin and tests pass a fake. The customer `main.dart` wires Tesseract in.
3. `parseNidAddress` takes the text after the `ঠিকানা` label to the end, lines joined with
   ", ". The card prints nothing below the address, so no end label is needed.
4. The address fills the permanent address and, while it is empty, the present address. Both
   stay editable and optional; a failed Bangla read leaves the English fields as they were.

## Consequences

- The customer app grows by about 0.9 MB for the model, plus the Tesseract native library.
- Tesseract's Bangla accuracy on a phone photo is modest; the fields are a starting point
  the customer checks, never trusted as verified data.
- The partner app does not read the address; its enrolment asks for it by hand as before.
