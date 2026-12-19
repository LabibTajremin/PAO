"""Writes test-results/README.md from summary.json."""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

NOT_TESTED = """\
| What | Why | What stands in for it |
|---|---|---|
| Customer and partner apps in a browser (Playwright) | Both apps are built for Android/iOS only. The web build throws at startup, so the web E2E rows are `Blocked`. | 96 screen-tour renders (390×844, en/bn, light/dark: `evidence/tour/`), the Flutter widget tests (100% coverage), and the API UAT journeys (booking, partner, catering, delivery, licence, A20). |
| Flutter app journeys (`./pao test e2e`, `Frontend/e2e`) | The Linux desktop run needs a display session and a keyring that the container cannot start. The admin Chrome journey needs port 5000, which the QA web server holds. | API e2e 14/14, the UAT API journeys, and the Playwright admin suite. |
| `MediaApiTests.Each_app_keeps_its_upload_rules` | The local S3 stand-in does not enforce presigned size limits. HANDOFF §5 says this test passes on CI. | — |
| Real phones, push notifications, SMS, payment gateway | Not available in the container (SMS off, OTP 123456). | Push and SMS adapters run as log/console. |
| Google Sheets upload | No Google Drive connector for the owner's account in this session. | The xlsx files open directly in Google Sheets (File → Import). |
"""


def main():
    s = json.load(open(os.path.join(ROOT, "summary.json")))
    area = "\n".join(f"| {a} | {v['Pass']} | {v['Fail']} | {v['Blocked']} |" for a, v in s["by_area"].items())
    sev = s["severity"]
    text = f"""# QA + UAT results: branch `claude/redesign-2026-12` (2026-12-16)

Test-only run: no app or backend code was changed. Fixes belong to a separate session (see `../QA-testing/README.md`).

## Totals

| Total | Pass | Fail | Blocked |
|---|---|---|---|
| {s['total']} | {s['Pass']} | {s['Fail']} | {s['Blocked']} |

Failed rows by severity: Critical {sev['Critical']} · High {sev['High']} · Medium {sev['Medium']} · Low {sev['Low']}.

| Area | Pass | Fail | Blocked |
|---|---|---|---|
{area}

## Files

| File | What it holds |
|---|---|
| `all-test-cases.xlsx` / `.csv` | Every test case (Pass, Fail, Blocked), with the 15 requested columns. |
| `failed-tests.xlsx` / `.csv` | Failures and design defects only: severity, reason, where it fails, steps, and the area to fix. |
| `summary.json` | The counts above. |
| `evidence/screens/` | Playwright screenshots of the admin web: every route × en/bn × light/dark × 1280/1920, the lists, roles and forms. |
| `evidence/tour/` | Screen-tour renders of all three apps (en/bn × light/dark). |
| `evidence/log-summaries/` | Short, redacted excerpts of each stage log. Raw logs stay local, because they hold test tokens that gitleaks flags. |
| `scripts/` | Every script used. Nothing in the repo outside `test-results/` was changed. |

## What was covered

- **A. CI stages:** lint (dotnet, dart, sizes, shell), gen --check, unit, integration, smoke, API e2e, coverage (backend 100%, Dart 100% in all 7 packages), ops, perf and security (gitleaks, osv-scanner, trivy). Each stage is a row, and each failed test case is a row of its own.
- **B. API:** every operation in `Backend/api/openapi.yaml` was checked for success, 401, 403, 404, 422, 409 and boundary values (0, negative, maximum, very long text, Bangla), plus pagination and requests sent twice at once. Flow scripts cover the customer, booking, partner and admin journeys.
- **C. UAT journeys (API-level):**
  - sign-in → booking → partner accepts → done → payment → rating
  - Bazar list → receipt
  - catering setup → menu photos → admin review
  - scheduled delivery
  - licence check
  - admin A20 illustration change → seen by the customer app
- **D. Design:** compared with Figma `ytbbSEIF1I6cZN0iWJVQsC` (Customer 1:28, Merchant 1:29, Admin 92:2) using `get_screenshot`. Each defect is a `Design` row. Figma AI was not used.
- **E. Admin:**
  - 100% Flutter coverage.
  - Every route in `lib/app/routes.dart`: opened from the side menu, with browser back, by direct URL, and with missing or malformed IDs.
  - Every list's search, filters, sort, date ranges and Load more, with edge inputs.
  - RBAC for super admin, support, catalog and verifier.
  - Forms and dialogs on both the success and the failure path.

## Not tested, and why

{NOT_TESTED}
## How to rerun

1. Set up the environment as in `docs/build/HANDOFF.md` §5: Postgres 16, Redis (started from `/tmp`), `infra/dev/fake_s3.py`, migrations and seed, `SMS_VERIFICATION_ENABLED=false` (OTP 123456). Then export the `PAO_TEST_*` variables.
2. Start the API (`HTTP_ADDR=:8080`) and the worker (`HTTP_ADDR=:8081 METRICS_ADDR=:9091`).
3. CI stages:
   - `scripts/run_backend.sh`
   - `scripts/run_dart.sh`
   - `scripts/run_stages_rest2.sh`: needs promtool, osv-scanner, the trivy image, and `PAO_EXTRA_CA_FILE` behind a TLS proxy.
   - `scripts/gen_check_jar.sh`: use it when Docker Hub rate-limits the generator image.
4. API:
   - `python3 scripts/api_generic.py`
   - `python3 scripts/api_flows_customer.py`
   - `python3 scripts/api_flows_booking.py`
   - `python3 scripts/api_flows_partner.py`
   - `python3 scripts/api_flows_admin.py`
5. Admin web:
   - Build `Frontend/apps/admin` with `flutter build web --release --no-tree-shake-icons --dart-define=PAO_API_BASE_URL=http://localhost:5000`.
   - Serve it with `python3 scripts/webserve.py <build/web> 5000 http://localhost:8080`.
   - Then, in `scripts/web/`, run `node admin_routes.js`, `node admin_lists.js`, `node admin_roles.js` and `node admin_forms.js`.
   - The admin TOTP secrets are read from a local file and are never committed.
6. Design and reports:
   - `python3 scripts/design_review.py`
   - `python3 scripts/web_apps_status.py`
   - `python3 scripts/build_report.py`
   - `python3 scripts/uat_improvements.py`
   - `python3 scripts/write_readme.py`
7. Before any push, run `gitleaks git` and `gitleaks dir test-results QA-testing`.
"""
    open(os.path.join(ROOT, "README.md"), "w", encoding="utf-8").write(text)


if __name__ == "__main__":
    main()
