"""Writes QA-testing/3-uat-improvements.{xlsx,md}: suggestions that need the owner's go-ahead."""
import os

from openpyxl import Workbook
from openpyxl.styles import Alignment, Font, PatternFill

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
QA = os.path.join(REPO, "QA-testing")
COLS = ["ID", "Area", "Screen ID", "Priority", "Suggestion", "Why (what the tester saw)", "Evidence", "Owner decision"]

ITEMS = [
    ("Customer", "C57", "High", "Let the customer rate right after the job is marked done",
     "POST /v1/bookings/{id}/review answered 409 straight after completion; the rating step of the journey stalls",
     "test-results/evidence/log-summaries/api_flows_booking.txt"),
    ("Admin", "A07", "High", "Show a proper 'not found' page with a Back link instead of 'Something went wrong / Try again'",
     "Unknown or malformed IDs in admin detail routes show a retry error; retry can never succeed",
     "test-results/evidence/screens/"),
    ("Admin", "A06", "High", "Show provider and verifier names, not raw IDs, in the Level 2 list",
     "Level 2 rows list UUIDs only, so the verifier cannot tell who is who", "test-results/evidence/tour/"),
    ("Admin", "A01", "Medium", "Keep dashboard KPI cards on one row at 1280 px", "The KPI labels wrap and cards jump to two rows",
     "test-results/evidence/screens/"),
    ("Admin", "A16", "Medium", "Add the inbox preview and segment builder shown in Figma 159:343",
     "Campaign form has no preview and no segment rules", "Figma 159:343"),
    ("Admin", "A03", "Medium", "Show licence requirements on the catalog list (Figma 129:87)",
     "The catalog table has no licence column", "Figma 129:87"),
    ("Admin", "A14", "Low", "Show a count on the Menu photos tab", "Reviewers cannot see how many photos wait", "Figma 150:257"),
    ("Admin", "A19", "Medium", "Keep search and filters after 'Load more' and when coming back from a detail page",
     "Filters had to be set again after navigating back", "test-results/raw/web_admin_lists.jsonl (local)"),
    ("Admin", "A12", "Medium", "Refuse duplicate licence type names with a clear message", "Two licence types with the same name were saved",
     "test-results/evidence/log-summaries/"),
    ("Partner", "M09", "Medium", "Explain a wrong subscription time pattern in words (e.g. 'Use 00:00–23:59')",
     "A 25:00 window answered 500; even after the fix, users need a clear message", "API row in failed-tests"),
    ("All apps", "—", "Medium", "Clearer validation messages that name the field and the rule",
     "Errors read 'Please check the highlighted fields.' even when no field is highlighted (malformed ID)", "test-results/evidence/screens/"),
    ("Customer", "C35", "Medium", "Give every service category its own icon; no wrench fallback",
     "Repairs, Beauty and Driver share the wrench icon; Home salon is blank", "test-results/evidence/tour/"),
    ("Customer/Partner", "—", "Low", "Use Bangla digits and পূর্বাহ্ণ/অপরাহ্ণ in bn mode",
     "Times show Latin digits and AM/PM while the rest is Bangla", "test-results/evidence/tour/"),
    ("Customer/Partner", "—", "Low", "Use transparent illustrations in dark mode, and show them in light mode too",
     "Empty-state art sits on white boxes in dark mode and is missing in light mode", "test-results/evidence/tour/"),
    ("Partner", "M27", "Medium", "Make earnings wording match the totals", "'No earnings yet' is shown next to ৳2,260",
     "test-results/evidence/tour/"),
    ("Customer", "C25", "Low", "Keep the address readable next to the Default chip", "The chip squeezes the address to one cut line",
     "test-results/evidence/tour/"),
    ("Admin", "A20", "Low", "Add a Library tab to Illustrations as in Figma 208:501", "Only per-slot editing exists", "Figma 208:501"),
    ("Admin", "A01", "Low", "Fix plurals ('1 customers')", "Count labels do not change for one item", "test-results/evidence/screens/"),
    ("Admin", "A00", "Low", "Read the TOTP instruction once in screen readers", "The code field label repeats the instruction",
     "test-results/raw/web_admin_forms.jsonl (local)"),
]


def main():
    os.makedirs(QA, exist_ok=True)
    rows = [{"ID": f"UAT-{i:02d}", "Area": a, "Screen ID": s, "Priority": p, "Suggestion": t, "Why (what the tester saw)": w,
             "Evidence": e, "Owner decision": "Pending — do not build until the owner confirms"}
            for i, (a, s, p, t, w, e) in enumerate(ITEMS, 1)]
    wb = Workbook()
    ws = wb.active
    ws.title = "UAT improvements"
    ws.append(COLS)
    for c in ws[1]:
        c.font = Font(bold=True, color="FFFFFF")
        c.fill = PatternFill("solid", fgColor="1F4E78")
    for r in rows:
        ws.append([r[c] for c in COLS])
    for col, w in zip("ABCDEFGH", (9, 16, 9, 9, 60, 60, 40, 30)):
        ws.column_dimensions[col].width = w
    for row in ws.iter_rows(min_row=2):
        for c in row:
            c.alignment = Alignment(wrap_text=True, vertical="top")
    ws.freeze_panes = "B2"
    ws.auto_filter.ref = ws.dimensions
    wb.save(os.path.join(QA, "3-uat-improvements.xlsx"))
    lines = ["# UAT improvement suggestions", "",
             "These are not bugs. Build none of them until the owner marks the row as approved.", "",
             "| " + " | ".join(COLS) + " |", "|" + "---|" * len(COLS)]
    lines += ["| " + " | ".join(r[c].replace("|", "/") for c in COLS) + " |" for r in rows]
    with open(os.path.join(QA, "3-uat-improvements.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(len(rows))


if __name__ == "__main__":
    main()
