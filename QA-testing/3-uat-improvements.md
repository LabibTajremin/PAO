# UAT improvement suggestions

These are not bugs. Build none of them until the owner marks the row as approved.

| ID | Area | Screen ID | Priority | Suggestion | Why (what the tester saw) | Evidence | Owner decision |
|---|---|---|---|---|---|---|---|
| UAT-01 | Customer | C57 | High | Let the customer rate right after the job is marked done | POST /v1/bookings/{id}/review answered 409 straight after completion; the rating step of the journey stalls | test-results/evidence/log-summaries/api_flows_booking.txt | Pending — do not build until the owner confirms |
| UAT-02 | Admin | A07 | High | Show a proper 'not found' page with a Back link instead of 'Something went wrong / Try again' | Unknown or malformed IDs in admin detail routes show a retry error; retry can never succeed | test-results/evidence/screens/ | Pending — do not build until the owner confirms |
| UAT-03 | Admin | A06 | High | Show provider and verifier names, not raw IDs, in the Level 2 list | Level 2 rows list UUIDs only, so the verifier cannot tell who is who | test-results/evidence/tour/ | Pending — do not build until the owner confirms |
| UAT-04 | Admin | A01 | Medium | Keep dashboard KPI cards on one row at 1280 px | The KPI labels wrap and cards jump to two rows | test-results/evidence/screens/ | Pending — do not build until the owner confirms |
| UAT-05 | Admin | A16 | Medium | Add the inbox preview and segment builder shown in Figma 159:343 | Campaign form has no preview and no segment rules | Figma 159:343 | Pending — do not build until the owner confirms |
| UAT-06 | Admin | A03 | Medium | Show licence requirements on the catalog list (Figma 129:87) | The catalog table has no licence column | Figma 129:87 | Pending — do not build until the owner confirms |
| UAT-07 | Admin | A14 | Low | Show a count on the Menu photos tab | Reviewers cannot see how many photos wait | Figma 150:257 | Pending — do not build until the owner confirms |
| UAT-08 | Admin | A19 | Medium | Keep search and filters after 'Load more' and when coming back from a detail page | Filters had to be set again after navigating back | test-results/raw/web_admin_lists.jsonl (local) | Pending — do not build until the owner confirms |
| UAT-09 | Admin | A12 | Medium | Refuse duplicate licence type names with a clear message | Two licence types with the same name were saved | test-results/evidence/log-summaries/ | Pending — do not build until the owner confirms |
| UAT-10 | Partner | M09 | Medium | Explain a wrong subscription time pattern in words (e.g. 'Use 00:00–23:59') | A 25:00 window answered 500; even after the fix, users need a clear message | API row in failed-tests | Pending — do not build until the owner confirms |
| UAT-11 | All apps | — | Medium | Clearer validation messages that name the field and the rule | Errors read 'Please check the highlighted fields.' even when no field is highlighted (malformed ID) | test-results/evidence/screens/ | Pending — do not build until the owner confirms |
| UAT-12 | Customer | C35 | Medium | Give every service category its own icon; no wrench fallback | Repairs, Beauty and Driver share the wrench icon; Home salon is blank | test-results/evidence/tour/ | Pending — do not build until the owner confirms |
| UAT-13 | Customer/Partner | — | Low | Use Bangla digits and পূর্বাহ্ণ/অপরাহ্ণ in bn mode | Times show Latin digits and AM/PM while the rest is Bangla | test-results/evidence/tour/ | Pending — do not build until the owner confirms |
| UAT-14 | Customer/Partner | — | Low | Use transparent illustrations in dark mode, and show them in light mode too | Empty-state art sits on white boxes in dark mode and is missing in light mode | test-results/evidence/tour/ | Pending — do not build until the owner confirms |
| UAT-15 | Partner | M27 | Medium | Make earnings wording match the totals | 'No earnings yet' is shown next to ৳2,260 | test-results/evidence/tour/ | Pending — do not build until the owner confirms |
| UAT-16 | Customer | C25 | Low | Keep the address readable next to the Default chip | The chip squeezes the address to one cut line | test-results/evidence/tour/ | Pending — do not build until the owner confirms |
| UAT-17 | Admin | A20 | Low | Add a Library tab to Illustrations as in Figma 208:501 | Only per-slot editing exists | Figma 208:501 | Pending — do not build until the owner confirms |
| UAT-18 | Admin | A01 | Low | Fix plurals ('1 customers') | Count labels do not change for one item | test-results/evidence/screens/ | Pending — do not build until the owner confirms |
| UAT-19 | Admin | A00 | Low | Read the TOTP instruction once in screen readers | The code field label repeats the instruction | test-results/raw/web_admin_forms.jsonl (local) | Pending — do not build until the owner confirms |
