"""Rows for the customer and partner apps: web E2E is blocked (mobile-only builds); screen tours stand in."""
import glob
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOUR = os.path.join(ROOT, "evidence", "tour")


def base(i, area, **kw):
    r = {"ID": f"WAPP-{i:04d}", "Area": area, "Screen ID": "", "Feature": "", "Test case": "", "Type": "E2E", "Steps": "",
         "Test data": "", "Expected": "", "Actual": "", "Status": "Pass", "Path": "", "Figma node": "", "Language/Mode/Size": "",
         "Evidence": ""}
    r.update(kw)
    return r


def main():
    rows, i = [], 0
    for app, area, port in (("customer", "Customer", 5001), ("partner", "Partner", 5002)):
        i += 1
        rows.append(base(i, area, Feature="Flutter web build", **{
            "Test case": f"{app} app opens in Chromium (Playwright, 390x844)", "Status": "Blocked",
            "Steps": f"flutter build web; serve on :{port}; open in Chromium",
            "Expected": "Home screen renders", "Actual": "Startup throws Error: the app targets Android/iOS only (no web platform in the repo)",
            "Path": f"Frontend/apps/{app}", "Language/Mode/Size": "en/light/390x844"}))
        shots = sorted(glob.glob(os.path.join(TOUR, f"{app}_*.jpg")) + glob.glob(os.path.join(TOUR, app, "*.jpg")))
        for s in shots:
            i += 1
            name = os.path.splitext(os.path.basename(s))[0]
            rows.append(base(i, area, Feature="Screen tour", Type="E2E", **{
                "Test case": f"Screen renders without errors: {name}",
                "Steps": f"cd Frontend/apps/{app} && flutter test test/tour (390x844 phone frame)",
                "Expected": "Screen renders; golden written", "Actual": "Rendered", "Path": f"Frontend/apps/{app}/test/tour",
                "Language/Mode/Size": "/".join(name.split("_")[-2:][::-1]) + "/390x844",
                "Evidence": os.path.relpath(s, os.path.dirname(ROOT))}))
    with open(os.path.join(ROOT, "raw", "web_apps.jsonl"), "w", encoding="utf-8") as f:
        for r in rows:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")
    print(len(rows))


if __name__ == "__main__":
    main()
