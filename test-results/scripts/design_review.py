"""Design rows from the visual review of the screen-tour screenshots (customer and partner
apps, 393×852, light/dark × en/bn) and the admin web screenshots, against the Figma file.

Each finding was checked by eye on the screenshot named in Evidence; passes are the
screens reviewed with nothing to report. Rerun: python3 design_review.py
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T = "test-results/evidence/tour/"
S = "test-results/evidence/screens/"
FIGMA_C, FIGMA_M, FIGMA_A = "1:28 (Customer)", "1:29 (Merchant)", "92:2 (Admin)"

FAIL = [
    ("Customer", "C35", "Home services grid", "Two different categories show the same wrench icon",
     "Repairs and Beauty tiles both use the wrench icon; Beauty should have its own icon", T + "customer_home_light_en.jpg",
     FIGMA_C + " 8:673", "Medium", "Frontend/packages/pao_ui (service icon fallback) / catalog icon keys"),
    ("Customer", "C37", "All services list", "Driver shows a wrench icon; Home salon shows an empty circle",
     "Driver row uses the repair wrench; Home salon has a blank placeholder instead of an icon", T + "customer_services_light_en.jpg",
     FIGMA_C + " 25:767", "Medium", "Frontend/packages/pao_ui icon fallback; catalog iconKey per service"),
    ("Customer", "C44", "Service page", "Sub-service rows: one has a wrench, the next an empty circle",
     "Fan repair shows a wrench, Switch repair an empty circle (en) or a keyboard-like picture (bn): inconsistent", T + "customer_service_light_en.jpg",
     FIGMA_C + " 25:1224", "Low", "Frontend/apps/customer service item artwork"),
    ("Customer", "C57", "Booking details", "Bangla mode keeps AM/PM and Latin digits in places",
     "Times show '১০:০০ AM'; provider rating and review count use Latin digits '4.8', '132টি' next to Bangla digits", T + "customer_booking_light_bn.jpg",
     FIGMA_C + " 9:378", "Low", "pao_l10n date/number formatting (bn locale)"),
    ("Customer", "C42", "Provider profile", "Rating summary uses Latin digits in Bangla mode",
     "'4.8' and star counts stay in Latin digits while the rest of the screen uses Bangla digits", T + "customer_provider_light_bn.jpg",
     FIGMA_C + " 25:767", "Low", "pao_l10n number formatting"),
    ("Customer", "C25", "Saved addresses", "Default chip squeezes the address text",
     "The 'Default' chip sits inside the address line, so the address wraps into three short lines", T + "customer_addresses_light_en.jpg",
     FIGMA_C + " 11:363", "Low", "Frontend/apps/customer addresses list tile layout"),
    ("Customer", "C58", "Scheduled orders (empty)", "Empty state has no illustration in light mode",
     "Light mode shows only the text 'No scheduled orders yet'; dark mode shows the illustration", T + "customer_subscriptions_light_en.jpg",
     FIGMA_C + " 89:8", "Low", "Empty-state illustration loading in customer subscriptions"),
    ("Partner", "M27", "Earnings", "Earnings screen contradicts itself",
     "Summary says ৳2,260 from 3 jobs with per-day rows, but 'By job' says 'No earnings yet'", T + "partner_earnings_light_en.jpg",
     FIGMA_M + " 15:767", "Medium", "Frontend/apps/partner earnings by-job section"),
    ("Partner", "M27", "Earnings", "Day rows do not add up",
     "Thu 1 job ৳1,130 and Fri 2 jobs ৳1,130 total 3 jobs ৳2,260: two jobs on Friday show one job's amount", T + "partner_earnings_light_en.jpg",
     FIGMA_M + " 15:767", "Low", "Partner earnings grouping (check against API data; may be tour fixture)"),
    ("Partner", "M24", "Job details", "Item lines and total disagree",
     "Ceiling fan ×2 ৳1,000 + Regulator ×2 ৳1,000 but Total ৳1,130; the customer app shows Total ৳2,000 for the same booking", T + "partner_job_light_en.jpg",
     FIGMA_M + " 14:698", "Low", "Totals in job details (may be tour fixture data)"),
    ("Partner", "M23", "Delivery orders (empty)", "Illustration sits on a white box in dark mode",
     "Empty-state illustration keeps a white/light rectangle behind it on the dark background", T + "partner_orders_dark_bn.jpg",
     FIGMA_M + " 91:7", "Medium", "Empty-state illustration assets (transparent background / dark variant)"),
    ("Customer", "C58", "Scheduled orders (empty)", "Illustration sits on a white box in dark mode",
     "Same white rectangle behind the empty-state illustration in dark mode", T + "customer_subscriptions_dark_bn.jpg",
     FIGMA_C + " 89:8", "Medium", "Empty-state illustration assets"),
    ("Partner", "M15b", "Home tiles", "3D tile icons carry light squares in dark mode",
     "Earnings and Job requests tile pictures show light rounded squares on the dark tiles", T + "partner_home_dark_bn.jpg",
     FIGMA_M + " 180:802", "Low", "Partner home tile artwork (dark variants)"),
    ("Customer", "C03", "Sign-in", "Brand line under the logo says 'Daily Helper'",
     "The customer sign-in shows 'Daily Helper' under the PAO logo while the partner app shows 'Partner'; check the intended name", T + "customer_sign_in_light_en.jpg",
     FIGMA_C + " 7:297", "Low", "Customer sign-in copy (customer l10n)"),
    ("Admin", "A08", "Provider detail", "Provider detail page fails for providers with bookings",
     "'Something went wrong' instead of the profile; API item recentBookings lacks serviceId the client requires", "test-results/evidence/screens/adm_detail_providers.png",
     FIGMA_A, "High", "Backend admin provider detail (recentBookings.serviceId) / admin client parsing"),
    ("Admin", "A07", "Level 2 sessions", "List shows raw ID fragments instead of names",
     "Rows show '01a2805a / 36dab175' for provider and service instead of the provider name and service name", "test-results/evidence/screens/adm__level2_en_light_1280.jpg",
     FIGMA_A, "Medium", "Frontend/apps/admin/lib/features/level2 list row"),
    ("Admin", "A01", "Not-found detail", "Unknown ID says 'Something went wrong' with 'Try again'",
     "A missing record is shown as an error with a retry button; retrying can never succeed", "test-results/evidence/screens/adm_missing_providers_unknownUUID.png",
     FIGMA_A, "Low", "Admin shared error view: distinguish 404 from failures"),
    ("Admin", "A01", "Authenticator step", "Screen-reader label repeats the instruction",
     "The code field's label reads the instruction sentence twice", "test-results/evidence/screens/frm_login_rightpasswordmovestocodestep.png",
     FIGMA_A, "Low", "Frontend/apps/admin/lib/features/auth/presentation/totp_step.dart semantics"),
    ("Admin", "A02", "Dashboard", "KPI cards wrap to a second row at 1280 px",
     "Figma puts the five KPI cards in one row; the app shows four, pushes 'Active providers' to a second row and wraps short labels", S + "adm__dashboard_en_light_1280.jpg",
     FIGMA_A + " 92:40", "Medium", "Frontend/apps/admin/lib/features/dashboard KPI grid (5 columns ≥1280)"),
    ("Admin", "A01", "Side menu", "Menu items differ from Figma",
     "Figma: Photo review, Inbox & offers, Activities; app: Insights, Offers, Bookings and no Photo review entry", S + "adm__dashboard_en_light_1280.jpg",
     FIGMA_A + " 92:3", "Low", "Frontend/apps/admin/lib/app/nav.dart (labels/order) or update Figma"),
    ("Admin", "A10", "Scheduled orders", "List instead of the designed table; pattern missing",
     "Figma shows a table (Order, Service, Customer, Merchant, Pattern, Status); the app shows plain rows ending in a dangling '·' where the pattern should be", S + "adm__orders_en_light_1280.jpg",
     FIGMA_A + " 92:167", "Medium", "Frontend/apps/admin/lib/features/orders list"),
    ("Admin", "A03", "Catalog", "Licence requirement per service is not on the catalog screen",
     "Figma A11 shows Licence (Off/Optional/Required) and Licence type columns with an edit panel; the app catalog tree has neither", S + "adm__catalog_en_light_1280.jpg",
     FIGMA_A + " 129:87", "Medium", "Frontend/apps/admin/lib/features/catalog"),
    ("Admin", "A03", "Catalog", "Categories without an icon fall back to a wrench",
     "QA Garden category and QA Gardener service show the wrench icon (same fallback as the customer app)", S + "adm__catalog_en_light_1280.jpg",
     FIGMA_A + " 129:87", "Low", "pao_ui icon fallback"),
    ("Admin", "A03", "Licence types", "Licence types list lacks the designed columns",
     "Figma: Issued by, Number, Expiry, Used by, Enabled toggle; app: only the name and an 'In use' chip", S + "adm__catalog_licence_types_en_light_1280.jpg",
     FIGMA_A + " 129:244", "Medium", "Frontend/apps/admin/lib/features/licences"),
    ("Admin", "A03", "Licence types", "The same licence name can be created more than once",
     "Three identical 'QA electrical licence 2' entries were accepted", S + "adm__catalog_licence_types_en_light_1280.jpg",
     FIGMA_A + " 129:244", "Low", "Backend Licences area: unique name"),
    ("Admin", "A14", "Menu photos", "Pending tab has no count",
     "Figma shows 'Pending · 12'; the app tab has no count", S + "adm__menu_photos_en_light_1280.jpg",
     FIGMA_A + " 150:257", "Low", "Frontend/apps/admin/lib/features/menu_photos"),
    ("Admin", "A15", "Home layout", "Card size column and preview subtitles missing",
     "Figma shows a Card size column (Large/Medium/Small/Under All), Reset and Publish order; the app has no card size and a single Save", S + "adm__catalog_home_layout_en_light_1280.jpg",
     FIGMA_A + " 154:303", "Medium", "Frontend/apps/admin/lib/features/home_layout"),
    ("Admin", "A16", "Offers and messages", "No live inbox preview or segment rules",
     "Figma shows 'What <name> sees in Inbox', segment rule chips with a match count and Save draft; the app has none of these", S + "adm__campaigns_en_light_1280.jpg",
     FIGMA_A + " 159:343", "Medium", "Frontend/apps/admin/lib/features/campaigns"),
    ("Admin", "A16", "Offers and messages", "'1 customers' plural",
     "History rows read '1 customers'", S + "adm__campaigns_en_light_1280.jpg",
     FIGMA_A + " 159:343", "Low", "admin l10n plural (ICU plural for customers)"),
    ("Admin", "A05", "Verification queue", "Queue cards wrap the time and lack assignees",
     "'Oldest: 17 Dec 2026, 1:24 / AM' breaks onto two lines; Figma shows a compact count with the assignee and a Partners/Customers switch", S + "adm__verification_en_light_1280.jpg",
     FIGMA_A + " 180:1289", "Low", "Frontend/apps/admin/lib/features/verification queue cards"),
    ("Admin", "A20", "Illustrations", "Library tab and level filter missing",
     "Figma has Catalog/Library tabs and an 'All levels' filter; the app has only the catalog list and a search", S + "adm__catalog_illustrations_en_light_1280.jpg",
     FIGMA_A + " 208:501", "Low", "Frontend/apps/admin/lib/features/illustrations"),
    ("Admin", "A01", "Language switch", "The chosen language is forgotten after a reload",
     "Pick বাংলা, then reload or open any URL directly: the panel is back in English (LocaleController starts at English and is not saved)",
     S + "adm__bookings_bn_light_1280.jpg", FIGMA_A, "Low", "Frontend/apps/admin/lib/main.dart:32 (LocaleController not persisted in Prefs)"),
    ("Admin", "A05", "Verification queue (bn)", "Bangla mode mixes Latin and Bangla digits",
     "Counts read '3 জন অপেক্ষায়' (Latin 3) while dates read '১৭ ডিসে ২০২৬, ১:২৪ AM' (Bangla digits, Latin AM)",
     S + "adm__verification_bn_dark_1920.jpg", FIGMA_A + " 180:1289", "Low", "admin l10n: plural/count messages and time format (use bn number and AM/PM forms)"),
]

PASS = [
    ("Customer", "C32", "Onboarding", T + "customer_onboarding_light_en.jpg"), ("Customer", "C35", "Home (dark, bn)", T + "customer_home_dark_bn.jpg"),
    ("Customer", "C58", "Activities", T + "customer_bookings_light_en.jpg"), ("Customer", "C22", "Account", T + "customer_account_light_en.jpg"),
    ("Customer", "C60", "Inbox", T + "customer_inbox_light_en.jpg"), ("Customer", "C60", "Notifications", T + "customer_notifications_light_en.jpg"),
    ("Customer", "C26", "Language", T + "customer_language_light_en.jpg"), ("Customer", "C40", "Providers near you (empty)", T + "customer_providers_light_en.jpg"),
    ("Partner", "M04", "Sign-in", T + "partner_sign_in_light_en.jpg"), ("Partner", "M02", "Onboarding", T + "partner_onboarding_light_en.jpg"),
    ("Partner", "M15b", "Home", T + "partner_home_light_en.jpg"), ("Partner", "M23", "Jobs", T + "partner_jobs_light_en.jpg"),
    ("Partner", "M28", "Account", T + "partner_profile_light_en.jpg"), ("Partner", "M24", "Job details (dark, bn)", T + "partner_job_dark_bn.jpg"),
]


def main():
    out = os.path.join(ROOT, "raw", "design_review.jsonl")
    n = 0
    with open(out, "w") as f:
        for area, sid, feat, case, actual, ev, node, sev, fix in FAIL:
            n += 1
            f.write(json.dumps({"ID": f"DSN-{n:04d}", "Area": "Design", "Screen ID": sid, "Feature": f"{area}: {feat}", "Test case": case,
                "Type": "Design", "Steps": "Open the screen; compare with the Figma frame and with the other language/mode",
                "Test data": "", "Expected": "Matches Figma: distinct correct icons, consistent totals, localised digits, no white boxes in dark mode",
                "Actual": actual, "Status": "Fail", "Path": fix, "Figma node": node,
                "Language/Mode/Size": "390×844 mobile" if area != "Admin" else "1280×800", "Evidence": ev, "_severity": sev}, ensure_ascii=False) + "\n")
        for area, sid, feat, ev in PASS:
            n += 1
            f.write(json.dumps({"ID": f"DSN-{n:04d}", "Area": "Design", "Screen ID": sid, "Feature": f"{area}: {feat}", "Test case": "Visual review against Figma",
                "Type": "Design", "Steps": "Open the screen; compare colours, type, spacing, icons, clipping, overlap, translation",
                "Test data": "", "Expected": "No visual defect", "Actual": "No defect seen", "Status": "Pass", "Path": "",
                "Figma node": FIGMA_C if area == "Customer" else FIGMA_M, "Language/Mode/Size": "390×844 mobile", "Evidence": ev}, ensure_ascii=False) + "\n")
    print("rows", n)


if __name__ == "__main__":
    main()
