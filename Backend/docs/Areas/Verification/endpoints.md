# Verification area — endpoints

All in `VerificationControllers` and `LicenceControllers` (see [authorisation](../../Architecture/authorization.md)).
Errors map through `VerificationErrorMap` to the codes existing clients rely on.

| Controller | Operation | Route | Attribute |
|---|---|---|---|
| `EnrolmentDocumentsController` | saveNid, saveSelfie, savePoliceClearance, saveSkillProof | `PUT /v1/provider/enrolment/{nid,selfie,police-clearance,skill-proof}` | `[Merchant(Permission = "provider:manage:own")]` |
| `EnrolmentDocumentsController` | submitEnrolment | `POST /v1/provider/enrolment/submit` | `[Merchant(Permission = "verification:submit")]` |
| `VerificationStatusController` | getVerificationStatus | `GET /v1/provider/verification` | `[Merchant(Permission = "provider:manage:own")]` |
| `VerificationReviewController` | queue (with `q` search), sections, claim next, review, approve, reject | `/v1/admin/verifications…` | `[Admin(Permission = "verification:review")]`; inside, `ReviewScope` limits each call to the sections the roles grant (`verification:review:all` or `verification:review:<item_type>`, ADR-0047), else `403 OUT_OF_SECTION` |
| `ProviderLicencesController` | listMyLicences, saveLicence | `GET /v1/provider/licences`, `PUT /v1/provider/licences/{serviceId}` | `[Merchant(Permission = "provider:manage:own")]` |
| `LicenceReviewController` | listProviderLicences, approveLicence, rejectLicence | `/v1/admin/verifications/{providerId}/licences…` | `[Admin(Permission = "verification:review")]` |
| `Level2SessionsController` | list, schedule (201), get, record result | `/v1/admin/level2-sessions…` | `[Admin(Permission = "level2:manage")]` |
