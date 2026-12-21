# QA testing results (2026-12-16)

The QA + UAT run for branch `claude/redesign-2026-12`. Nothing in the app or the backend was changed by that run.

| File | What it holds |
|---|---|
| `1-all-test-cases.xlsx` | Every test case: Pass, Fail and Blocked. The same data is in `test-results/all-test-cases.csv`. |
| `2-failed-tests-bugs.xlsx` | Failures and design defects only: severity, reason, where it fails (file:line, route, endpoint, Figma node), steps, the expected and actual results, and the area to fix. The same data is in `test-results/failed-tests.csv` and `failed-tests.json`. |
| `3-uat-improvements.xlsx` / `.md` | UAT suggestions. They are **not** bugs, and they wait for the owner's approval. |

The details are in `test-results/README.md`: totals, what was not tested and why, and how to rerun.

## For the session that fixes the bugs

1. Work only from `2-failed-tests-bugs.xlsx`, or from `failed-tests.json`, which has the same rows and is easier to parse. Start with Critical, then High, Medium and Low.
2. Each fix follows `CLAUDE.md`:
   - `./pao ci` stays green.
   - Coverage stays at 100%.
   - No test is deleted or skipped.
   - No gate is weakened, and no gitleaks allowance is added.
3. Rows marked `Blocked` are limits of the test environment, not bugs. Do not "fix" them in the code.
4. Do **not** build anything from `3-uat-improvements` until the owner marks that row approved.
5. Rows with Type=Design follow the rule "Figma first": a change to the layout or a visual is shown in Figma before it is coded.
6. A fix can be checked again with the scripts in `test-results/scripts/`. `test-results/README.md` explains how to run them.
