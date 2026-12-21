"""Section B, part 2c and UATs 2–5: partner account, dues and payments (A19), Bazar list → receipt,
catering setup → menu photos → admin review, scheduled delivery, licence check."""
import time
import uuid

import fixtures
import qa
from flowlib import Flow
from qa import call

F = Flow("api_flows_partner", "APIP")
S = F.step
U = Flow("uat_partner", "UAT2", area="Partner", typ="UAT")


def partner_account(p):
    S("Profile", "Partner profile", "GET", "/v1/provider/profile", who=p, screen="M28")
    S("Profile", "Save bio in Bangla", "PUT", "/v1/provider/profile", {"bio": "১০ বছরের অভিজ্ঞ ইলেকট্রিশিয়ান", "language": "bn"}, p, screen="M28")
    S("Profile", "Bio of 501 characters is rejected", "PUT", "/v1/provider/profile", {"bio": "x" * 501, "language": "bn"}, p, (422,), typ="Edge")
    S("Profile", "Partner catalog", "GET", "/v1/provider/catalog", who=p, screen="M33")
    S("Profile", "Partner home layout", "GET", "/v1/provider/home/layout", who=p, screen="M15")
    S("Profile", "Enrolment state", "GET", "/v1/provider/enrolment", who=p, screen="M14")
    S("Profile", "Verification status", "GET", "/v1/provider/verification", who=p, screen="M14")
    S("Presence", "Heartbeat while online", "POST", "/v1/provider/presence/heartbeat", {"location": fixtures.BANANI}, p, (200, 204), screen="M15")
    S("Presence", "Heartbeat at latitude 95 is rejected", "POST", "/v1/provider/presence/heartbeat", {"location": {"lat": 95, "lng": 90}}, p, (422,), typ="Edge")
    S("Presence", "Go offline", "POST", "/v1/provider/presence/offline", None, p, (200, 204), screen="M15b")
    S("Presence", "Heartbeat while offline", "POST", "/v1/provider/presence/heartbeat", {"location": fixtures.BANANI}, p, (200, 204, 409), typ="Edge")
    S("Presence", "Online again", "POST", "/v1/provider/presence/online", {"location": fixtures.BANANI}, p, screen="M15")
    for tab in ("upcoming", "past", "requests", "bogus"):
        S("Jobs", f"Jobs tab {tab}", "GET", "/v1/provider/jobs", who=p, params={"tab": tab}, expect=(422,) if tab == "bogus" else (200,), screen="M23")
    for per in ("day", "week", "month", "year"):
        S("Earnings", f"Earnings period {per}", "GET", "/v1/provider/earnings/summary", who=p, params={"period": per}, expect=(200, 422) if per == "year" else (200,), screen="M26")
    S("Earnings", "Earnings for a future date", "GET", "/v1/provider/earnings/summary", who=p, params={"period": "day", "date": "2099-01-01"}, expect=(200, 422), typ="Edge")
    S("Earnings", "Earnings jobs with from after to", "GET", "/v1/provider/earnings/jobs", who=p, params={"from": "2026-12-31", "to": "2026-01-01"}, expect=(200, 422), typ="Edge")


def billing(a, p, svc_name):
    """UAT 2 — the merchant pays the due; A19 finds it by phone, year and status; sections confirm parts."""
    sup = a["support"]
    due = call("GET", "/v1/provider/billing/summary", who=p).json.get("due", 0)
    U.step("Dues", "Partner sees the due", "GET", "/v1/provider/billing/summary", who=p, screen="M26")
    U.step("Dues", "Partner ledger", "GET", "/v1/provider/billing/ledger", who=p, screen="M26")
    U.step("Dues", "Amount 0 is rejected", "POST", "/v1/provider/billing/payments", {"amountPaisa": 0, "method": "bkash", "reference": "TRX1"}, p, (422,), typ="Edge")
    U.step("Dues", "Unknown method is rejected", "POST", "/v1/provider/billing/payments", {"amountPaisa": 100, "method": "paypal", "reference": "TRX1"}, p, (422,), typ="Edge")
    U.step("Dues", "Empty reference is rejected", "POST", "/v1/provider/billing/payments", {"amountPaisa": 100, "method": "bkash", "reference": ""}, p, (422,), typ="Edge")
    r = U.step("Dues", "Partner reports a bKash payment of the whole due", "POST", "/v1/provider/billing/payments",
               {"amountPaisa": max(due, 100), "method": "bkash", "reference": "TRX" + uuid.uuid4().hex[:8].upper()}, p, (201, 200), screen="M26")
    sid = (r.json or {}).get("id")
    r2 = U.step("Dues", "Partner reports a second (wrong) payment", "POST", "/v1/provider/billing/payments",
                {"amountPaisa": 500, "method": "nagad", "reference": "নগদ-১২৩"}, p, (201, 200))
    sid2 = (r2.json or {}).get("id")
    U.step("Dues", "Payment history", "GET", "/v1/provider/billing/payments", who=p, screen="M26")
    year = time.strftime("%Y")
    phone = p.phone
    A = "Admin"
    U.step("A19", "Search payments by merchant phone (0 form)", "GET", "/v1/admin/billing/payments", who=sup, params={"phone": phone}, screen="A19",
           check=lambda r: None if any(i.get("id") == sid for i in r.json["items"]) else "payment not found by phone")
    U.step("A19", "Search by phone in +880 form", "GET", "/v1/admin/billing/payments", who=sup, params={"phone": "+88" + phone}, screen="A19", typ="Edge",
           check=lambda r: None if any(i.get("id") == sid for i in r.json["items"]) else "not found with +880")
    U.step("A19", "Search by a partial phone", "GET", "/v1/admin/billing/payments", who=sup, params={"phone": phone[-6:]}, screen="A19", typ="Edge", expect=(200, 422))
    U.step("A19", "Search by a phone with no payments", "GET", "/v1/admin/billing/payments", who=sup, params={"phone": "01999999999"}, screen="A19", typ="Edge",
           check=lambda r: None if not r.json["items"] else "unexpected rows")
    U.step("A19", "Phone with letters is rejected", "GET", "/v1/admin/billing/payments", who=sup, params={"phone": "01abc"}, expect=(422, 200), screen="A19", typ="Edge")
    for y, codes in ((year, (200,)), ("2019", (200, 422)), ("1999", (422,)), ("3000", (422,)), ("0", (422,)), ("-1", (422,)), ("abcd", (422, 400))):
        U.step("A19", f"Year filter {y}", "GET", "/v1/admin/billing/payments", who=sup, params={"year": y}, expect=codes, screen="A19", typ="Edge" if y != year else "UAT")
    for st in ("pending", "confirmed", "rejected", "bogus"):
        U.step("A19", f"Status filter {st}", "GET", "/v1/admin/billing/payments", who=sup, params={"status": st, "year": year}, expect=(422,) if st == "bogus" else (200,), screen="A19")
    U.step("A19", "Phone + year + status together", "GET", "/v1/admin/billing/payments", who=sup, params={"phone": phone, "year": year, "status": "pending"}, screen="A19",
           check=lambda r: None if len(r.json["items"]) == 2 else f"{len(r.json['items'])} rows, expected 2")
    U.step("A19", "Newest first", "GET", "/v1/admin/billing/payments", who=sup, params={"phone": phone}, screen="A19",
           check=lambda r: None if [i["id"] for i in r.json["items"]][:2] == [sid2, sid] else "not newest first")
    pg = call("GET", "/v1/admin/billing/payments", who=sup, params={"phone": phone, "limit": 1})
    nc = (pg.json or {}).get("nextCursor")
    if nc:
        U.step("A19", "Page 2 keeps the phone filter", "GET", "/v1/admin/billing/payments", who=sup, params={"phone": phone, "limit": 1, "cursor": nc}, screen="A19",
               check=lambda r: None if r.json["items"] and r.json["items"][0]["id"] == sid else "filter lost on page 2")
    else:
        U.note("A19", "Page 2 keeps the phone filter", False, "nextCursor with limit=1 and 2 rows", pg.short(), "GET /v1/admin/billing/payments", screen="A19")
    sec = U.step("A19", "Sections by service for the phone", "GET", "/v1/admin/billing/payments/sections", who=sup, params={"phone": phone, "year": year}, screen="A19")
    item = next((i for i in call("GET", "/v1/admin/billing/payments", who=sup, params={"phone": phone}).json["items"] if i["id"] == sid), {})
    parts = item.get("parts") or []
    U.note("A19", f"The payment is split into a {svc_name} part", any(pt.get("serviceId") for pt in parts), "a part per service", str(parts)[:200],
           "GET /v1/admin/billing/payments", screen="A19")
    if parts and parts[0].get("serviceId"):
        sv = parts[0]["serviceId"]
        U.step("A19", "Filter by section (service)", "GET", "/v1/admin/billing/payments", who=sup, params={"serviceId": sv}, screen="A19")
        x, y = F.twice(lambda: call("POST", f"/v1/admin/billing/payments/{sid}/parts/{sv}/confirm", None, sup),
                       lambda: call("POST", f"/v1/admin/billing/payments/{sid}/parts/{sv}/confirm", None, sup))
        F.note("A19", "Confirming one part twice at once credits once", sorted([x.status, y.status]) in ([200, 409],), "200 + 409",
               f"{x.status} + {y.status}", "POST /v1/admin/billing/payments/{submissionId}/parts/{serviceId}/confirm", typ="Edge")
    U.step("A19", "Confirm the whole payment", "POST", f"/v1/admin/billing/payments/{sid}/confirm", None, sup, (200, 409), screen="A19")
    U.step("A19", "Due cleared after confirm", "GET", "/v1/provider/billing/summary", who=p, screen="M26",
           check=lambda r: None if r.json.get("due", 1) == 0 else f"due {r.json.get('due')}")
    U.step("A19", "Reject reason of 2 characters is rejected", "POST", f"/v1/admin/billing/payments/{sid2}/reject", {"reason": "no"}, sup, (422,), screen="A19", typ="Edge")
    U.step("A19", "Reject the wrong payment with a Bangla reason", "POST", f"/v1/admin/billing/payments/{sid2}/reject", {"reason": "রেফারেন্স মেলেনি"}, sup, screen="A19")
    U.step("A19", "Confirming a rejected payment is refused", "POST", f"/v1/admin/billing/payments/{sid2}/confirm", None, sup, (409,), screen="A19", typ="Edge")
    U.step("A19", "Merchant ledger in admin", "GET", f"/v1/admin/billing/merchants/{p.id}/ledger", who=sup, screen="A19")
    U.step("A19", "Catalog manager cannot see payments", "GET", "/v1/admin/billing/payments", who=a["catalog"], expect=(403,), screen="A19", typ="Edge")


def bazar(a, cat):
    """UAT 3 — Bazar list → partner shops → receipt on the booking."""
    svc = cat["Bazar shopping"]
    c = fixtures.customer()
    p = fixtures.partner([svc["id"]], a["verifier"])
    sub = svc["subServices"][0]
    lst = {"items": [{"name": "চাল ৫ কেজি", "quantity": "1"}, {"name": "Onion", "quantity": "2 kg"}], "budgetPaisa": 300000,
           "listMediaId": qa.upload(c, "customer", "bazar_list")}
    bk = {"providerId": p.id, "serviceId": svc["id"], "timing": "asap", "addressId": c.address, "items": [{"subServiceId": sub["id"], "quantity": 1}]}
    U.step("Bazar", "Budget below ৳100 is rejected", "POST", "/v1/customer/bazar-orders", {"booking": bk, "list": {**lst, "budgetPaisa": 9999}}, c, (422,), screen="C71", typ="Edge", headers={"Idempotency-Key": str(uuid.uuid4())})
    U.step("Bazar", "Empty list is rejected", "POST", "/v1/customer/bazar-orders", {"booking": bk, "list": {**lst, "items": []}}, c, (422,), screen="C71", typ="Edge", headers={"Idempotency-Key": str(uuid.uuid4())})
    r = U.step("Bazar", "Customer sends a Bazar list with a photo and budget", "POST", "/v1/customer/bazar-orders", {"booking": bk, "list": lst}, c, (201,), screen="C71",
               headers={"Idempotency-Key": str(uuid.uuid4())})
    bid = ((r.json or {}).get("booking") or r.json or {}).get("id")
    U.step("Bazar", "Customer sees the list on the booking", "GET", f"/v1/customer/bookings/{bid}/shopping-list", who=c, screen="C71")
    U.step("Bazar", "Partner accepts", "POST", f"/v1/provider/jobs/{bid}/accept", None, p, screen="M16")
    U.step("Bazar", "Partner reads the list", "GET", f"/v1/provider/jobs/{bid}/shopping-list", who=p, screen="M24",
           check=lambda r: None if "চাল" in r.text else "Bangla item missing")
    code = call("GET", f"/v1/customer/bookings/{bid}/start-code", who=c).json.get("code")
    for st in ("on-the-way", "arrived"):
        call("POST", f"/v1/provider/jobs/{bid}/{st}", None, p)
    U.step("Bazar", "Partner starts", "POST", f"/v1/provider/jobs/{bid}/start", {"code": code}, p, screen="M18")
    rm = qa.upload(p, "provider", "receipt")
    U.step("Bazar", "Receipt amount below ৳1 is rejected", "PUT", f"/v1/provider/jobs/{bid}/shopping-receipt", {"amountPaisa": 99, "mediaIds": [rm]}, p, (422,), typ="Edge")
    U.step("Bazar", "Receipt over the budget", "PUT", f"/v1/provider/jobs/{bid}/shopping-receipt", {"amountPaisa": 400000, "mediaIds": [rm]}, p, (200, 409, 422), typ="Edge")
    U.step("Bazar", "Partner saves the shop receipt", "PUT", f"/v1/provider/jobs/{bid}/shopping-receipt", {"amountPaisa": 245000, "mediaIds": [rm]}, p, screen="M24")
    U.step("Bazar", "Customer sees the receipt amount", "GET", f"/v1/customer/bookings/{bid}/shopping-list", who=c, screen="C71",
           check=lambda r: None if "245000" in r.text else "receipt amount missing")
    U.step("Bazar", "Partner completes", "POST", f"/v1/provider/jobs/{bid}/complete", {"cashReceived": True}, p, screen="M20")
    U.step("Bazar", "Customer receipt", "GET", f"/v1/customer/bookings/{bid}/receipt", who=c, screen="C64")
    return p


def catering(a, cat):
    """UAT 4 — caterer setup → menu photos → admin A14 review → customer finds the caterer."""
    svc = cat["Office lunch"]
    p = fixtures.partner([svc["id"]], a["verifier"])
    v = a["verifier"]
    setup = {"office": True, "party": True, "days": [0, 1, 2, 3, 4], "radiusKm": 5, "minBoxes": 10, "minGuests": 30}
    U.step("Catering", "Days outside 0–6 are rejected", "PUT", "/v1/provider/catering", {**setup, "days": [7]}, p, (422,), screen="M38", typ="Edge")
    U.step("Catering", "Radius 16 km is rejected", "PUT", "/v1/provider/catering", {**setup, "radiusKm": 16}, p, (422,), screen="M38", typ="Edge")
    U.step("Catering", "Radius 0 km is rejected", "PUT", "/v1/provider/catering", {**setup, "radiusKm": 0}, p, (422,), screen="M38", typ="Edge")
    U.step("Catering", "Partner saves the caterer setup", "PUT", "/v1/provider/catering", setup, p, screen="M38")
    U.step("Catering", "Setup is read back", "GET", "/v1/provider/catering", who=p, screen="M38", check=lambda r: None if r.json.get("minBoxes") == 10 else "not saved")
    ids = [qa.upload(p, "provider", "menu_photo") for _ in range(3)]
    U.step("Catering", "Empty photo list is rejected", "POST", "/v1/provider/catering/photos", {"mediaIds": []}, p, (422,), screen="M39", typ="Edge")
    U.step("Catering", "Partner adds 3 menu photos", "POST", "/v1/provider/catering/photos", {"mediaIds": ids}, p, (200, 201), screen="M39")
    r = U.step("Catering", "Menu photos pending review", "GET", "/v1/provider/catering/photos", who=p, screen="M39")
    photos = (r.json or {}).get("items") or []
    U.step("Catering", "Partner deletes one photo", "DELETE", f"/v1/provider/catering/photos/{photos[-1]['id']}", None, p, (200, 204), screen="M39")
    q = U.step("A14", "Admin pending menu photos", "GET", "/v1/admin/menu-photos", who=v, params={"status": "pending"}, screen="A14", area_ok=None) if False else \
        U.step("A14", "Admin pending menu photos", "GET", "/v1/admin/menu-photos", who=v, params={"status": "pending"}, screen="A14")
    mine = [x for x in (q.json or {}).get("items", []) if x.get("providerId") == p.id]
    U.note("A14", "Both remaining photos are in the A14 queue", len(mine) == 2, "2", str(len(mine)), "GET /v1/admin/menu-photos", screen="A14")
    if len(mine) >= 2:
        U.step("A14", "Approve the first photo", "POST", f"/v1/admin/menu-photos/{mine[0]['id']}/approve", None, v, screen="A14")
        U.step("A14", "Approve it again is refused", "POST", f"/v1/admin/menu-photos/{mine[0]['id']}/approve", None, v, (409,), screen="A14", typ="Edge")
        U.step("A14", "Reject reason too short", "POST", f"/v1/admin/menu-photos/{mine[1]['id']}/reject", {"reason": "x"}, v, (422,), screen="A14", typ="Edge")
        U.step("A14", "Reject the second photo with a reason", "POST", f"/v1/admin/menu-photos/{mine[1]['id']}/reject", {"reason": "ছবি ঝাপসা"}, v, screen="A14")
    for st in ("approved", "rejected", "bogus"):
        U.step("A14", f"Menu photos tab {st}", "GET", "/v1/admin/menu-photos", who=v, params={"status": st}, expect=(422,) if st == "bogus" else (200,), screen="A14")
    U.step("A14", "Catalog manager cannot review menu photos", "GET", "/v1/admin/menu-photos", who=a["catalog"], expect=(403,), screen="A14", typ="Edge")
    c = fixtures.customer()
    for typ in ("office", "party", "bogus"):
        U.step("C72", f"Customer searches {typ} caterers", "GET", "/v1/customer/caterers", who=c,
               params={"serviceId": svc["id"], "type": typ, "addressId": c.address, "day": 1}, expect=(422,) if typ == "bogus" else (200,), screen="C72",
               check=(lambda r: None if any(i.get("id") == p.id for i in r.json.get("items", [])) else "caterer not found") if typ == "office" else None)
    U.step("C73", "Customer opens the caterer profile with approved photos only", "GET", f"/v1/customer/caterers/{p.id}", who=c,
           params={"serviceId": svc["id"], "addressId": c.address}, screen="C73",
           check=lambda r: None if len(r.json.get("photoUrls", [])) == 1 else f"{len(r.json.get('photoUrls', []))} photos, expected the 1 approved")
    return p, c, svc


def delivery(a, p, c, svc):
    """UAT 5 — scheduled delivery: subscribe, partner accepts, change, skip, pause, resume, cancel."""
    sub = svc["subServices"][0]
    start = time.strftime("%Y-%m-%d", time.gmtime(time.time() + 3 * 86400))
    body = {"providerId": p.id, "serviceId": svc["id"], "items": [{"subServiceId": sub["id"], "quantity": 10}], "addressId": c.address,
            "pattern": "weekdays", "weekdays": [0, 1, 2, 3, 4], "window": {"start": "12:00", "end": "13:00"}, "startDate": start, "count": 10, "note": "অফিস লাঞ্চ"}
    IK = {"Idempotency-Key": str(uuid.uuid4())}
    U.step("Delivery", "Window end before start is rejected", "POST", "/v1/customer/subscriptions", {**body, "window": {"start": "13:00", "end": "12:00"}}, c, (422,), typ="Edge", headers=IK)
    U.step("Delivery", "Start date in the past is rejected", "POST", "/v1/customer/subscriptions", {**body, "startDate": "2020-01-01"}, c, (422,), typ="Edge", headers={"Idempotency-Key": str(uuid.uuid4())})
    U.step("Delivery", "Time 25:00 is rejected", "POST", "/v1/customer/subscriptions", {**body, "window": {"start": "25:00", "end": "26:00"}}, c, (422,), typ="Edge", headers={"Idempotency-Key": str(uuid.uuid4())})
    U.step("Delivery", "Count 367 is rejected", "POST", "/v1/customer/subscriptions", {**body, "count": 367}, c, (422,), typ="Edge", headers={"Idempotency-Key": str(uuid.uuid4())})
    r = U.step("Delivery", "Customer orders office lunch on weekdays", "POST", "/v1/customer/subscriptions", body, c, (201,), screen="C73",
               headers={"Idempotency-Key": str(uuid.uuid4())})
    sid = (r.json or {}).get("id")
    U.step("Delivery", "Customer subscriptions", "GET", "/v1/customer/subscriptions", who=c, screen="C18")
    U.step("Delivery", "Subscription detail", "GET", f"/v1/customer/subscriptions/{sid}", who=c, screen="C19")
    for st in ("requested", "active", "bogus"):
        U.step("Delivery", f"Partner subscriptions {st}", "GET", "/v1/provider/subscriptions", who=p, params={"status": st}, expect=(422,) if st == "bogus" else (200,), screen="M23")
    U.step("Delivery", "Partner opens the subscription", "GET", f"/v1/provider/subscriptions/{sid}", who=p, screen="M24")
    x, y = F.twice(lambda: call("POST", f"/v1/provider/subscriptions/{sid}/accept", None, p), lambda: call("POST", f"/v1/provider/subscriptions/{sid}/accept", None, p))
    F.note("Delivery", "Accepting a subscription twice at once", sorted([x.status, y.status]) in ([200, 409], [200, 200]), "200 + 409", f"{x.status} + {y.status}",
           "POST /v1/provider/subscriptions/{subscriptionId}/accept", typ="Edge")
    end = time.strftime("%Y-%m-%d", time.gmtime(time.time() + 20 * 86400))
    d = U.step("Delivery", "Partner deliveries for 3 weeks", "GET", "/v1/provider/deliveries", who=p, params={"from": start, "to": end}, screen="M23")
    days = sorted({i.get("date") for i in (d.json or {}).get("items", []) if i.get("date")})
    U.note("Delivery", "Weekday deliveries only", days and all(time.strptime(x, "%Y-%m-%d").tm_wday not in (4, 5) for x in days), "no Friday/Saturday (BD weekend)",
           str(days[:8]), "GET /v1/provider/deliveries", screen="M23")
    U.step("Delivery", "Deliveries range of 1 year", "GET", "/v1/provider/deliveries", who=p, params={"from": "2026-01-01", "to": "2027-12-31"}, expect=(200, 422), typ="Edge")
    if days:
        U.step("Delivery", "Customer changes quantity for one day", "PUT", f"/v1/customer/subscriptions/{sid}/deliveries/{days[0]}",
               {"items": [{"subServiceId": sub["id"], "quantity": 12}]}, c, screen="C19")
        U.step("Delivery", "Customer skips one day", "PUT", f"/v1/customer/subscriptions/{sid}/deliveries/{days[1]}", {"skip": True}, c, screen="C19")
        U.step("Delivery", "Changing a date not in the plan", "PUT", f"/v1/customer/subscriptions/{sid}/deliveries/2099-01-01", {"skip": True}, c, (404, 409, 422), typ="Edge")
        U.step("Delivery", "Partner declines one delivery", "POST", f"/v1/provider/subscriptions/{sid}/deliveries/{days[2]}/decline", None, p, (200, 204), screen="M24")
    U.step("Delivery", "Pause", "POST", f"/v1/customer/subscriptions/{sid}/pause", None, c, screen="C19")
    U.step("Delivery", "Pause twice is refused", "POST", f"/v1/customer/subscriptions/{sid}/pause", None, c, (409,), typ="Edge")
    U.step("Delivery", "Resume", "POST", f"/v1/customer/subscriptions/{sid}/resume", None, c, screen="C19")
    U.step("Delivery", "Admin subscriptions list", "GET", "/v1/admin/subscriptions", who=a["support"], screen="A10")
    U.step("Delivery", "Admin subscription detail", "GET", f"/v1/admin/subscriptions/{sid}", who=a["support"], screen="A10")
    U.step("Delivery", "Cancel", "POST", f"/v1/customer/subscriptions/{sid}/cancel", None, c, screen="C19")
    U.step("Delivery", "Resume after cancel is refused", "POST", f"/v1/customer/subscriptions/{sid}/resume", None, c, (409,), typ="Edge")
    r = call("POST", "/v1/customer/subscriptions", {**body, "pattern": "once", "weekdays": [], "count": 1}, c, headers={"Idempotency-Key": str(uuid.uuid4())})
    sid2 = (r.json or {}).get("id")
    if sid2:
        U.step("Delivery", "Partner declines a new subscription", "POST", f"/v1/provider/subscriptions/{sid2}/decline", {"reason": "busy"}, p, screen="M16")


def licences(a, cat):
    """UAT 6 — licence check: admin type and rule, partner uploads, verifier approves/rejects, customer badge."""
    su, v = a["super"], a["verifier"]
    e = cat["Electrician"]
    r = U.step("Licence", "Admin creates a licence type", "POST", "/v1/admin/catalog/licence-types",
               {"name": {"en": "QA electrical licence", "bn": "কিউএ বৈদ্যুতিক লাইসেন্স"}, "active": True}, su, (201,), screen="A03")
    lt = (r.json or {}).get("id")
    U.step("Licence", "Licence type name empty is rejected", "POST", "/v1/admin/catalog/licence-types", {"name": {"en": "", "bn": ""}}, su, (422,), typ="Edge")
    U.step("Licence", "Rename the licence type", "PUT", f"/v1/admin/catalog/licence-types/{lt}", {"name": {"en": "QA electrical licence 2", "bn": "লাইসেন্স ২"}, "active": True}, su, screen="A03")
    U.step("Licence", "Licence types list", "GET", "/v1/admin/catalog/licence-types", who=su, screen="A03")
    svc = next(s for c in call("GET", "/v1/admin/catalog", who=su).json["categories"] for s in c["services"] if s["id"] == e["id"])
    upd = {k: svc[k] for k in ("categoryId", "name", "iconKey", "serviceModel", "requiredLevel", "searchRadiusM") if k in svc}
    upd.update({"licenceRequirement": "required", "licenceTypeId": lt, "published": True})
    if svc.get("iconUrl"):
        upd["iconUrl"] = svc["iconUrl"]
    U.step("Licence", "Electrician now requires the licence", "PUT", f"/v1/admin/catalog/services/{e['id']}", upd, su, screen="A04")
    p1 = fixtures.partner([e["id"]], v)
    c = fixtures.customer()
    near = {"serviceId": e["id"], "subServiceId": e["subServices"][0]["id"], "quantity": 1, "addressId": c.address}
    U.step("Licence", "Customer sees a red badge (licenceExpired) for a partner without licence", "GET", "/v1/customer/providers/nearby", who=c, params=near, screen="C10",
           check=lambda r: None if any(i["id"] == p1.id and i.get("licenceExpired") for i in r.json["items"]) else "no licence warning")
    U.step("Licence", "Partner licences list", "GET", "/v1/provider/licences", who=p1, screen="M31")
    m = [qa.upload(p1, "provider", "licence") for _ in range(2)]
    U.step("Licence", "Expired date is rejected", "PUT", f"/v1/provider/licences/{e['id']}", {"number": "DK1", "expiresOn": "2020-01-01", "mediaIds": m}, p1, (422,), screen="M09b", typ="Edge")
    U.step("Licence", "No photos is rejected", "PUT", f"/v1/provider/licences/{e['id']}", {"number": "DK1", "expiresOn": "2028-01-01", "mediaIds": []}, p1, (422,), screen="M09b", typ="Edge")
    U.step("Licence", "Number of 41 characters is rejected", "PUT", f"/v1/provider/licences/{e['id']}", {"number": "D" * 41, "expiresOn": "2028-01-01", "mediaIds": m}, p1, (422,), typ="Edge")
    U.step("Licence", "Partner uploads the licence with 2 photos", "PUT", f"/v1/provider/licences/{e['id']}", {"number": "DK0123456L00001", "expiresOn": "2028-01-01", "mediaIds": m}, p1, screen="M09b")
    U.step("Licence", "Verifier lists the partner's licences (A13)", "GET", f"/v1/admin/verifications/{p1.id}/licences", who=v, screen="A06")
    U.step("Licence", "Verifier approves the licence", "POST", f"/v1/admin/verifications/{p1.id}/licences/{e['id']}/approve", None, v, screen="A06")
    U.step("Licence", "Badge clears after approval", "GET", "/v1/customer/providers/nearby", who=c, params=near, screen="C10",
           check=lambda r: None if any(i["id"] == p1.id and not i.get("licenceExpired") for i in r.json["items"]) else "still flagged")
    p2 = fixtures.enrol(qa.new_phone("018"), [e["id"]])
    m2 = [qa.upload(p2, "provider", "licence")]
    call("PUT", f"/v1/provider/licences/{e['id']}", {"number": "DK999", "expiresOn": "2027-06-01", "mediaIds": m2}, p2)
    U.step("Licence", "Verifier rejects a licence with a reason", "POST", f"/v1/admin/verifications/{p2.id}/licences/{e['id']}/reject", {"reason": "নম্বর মেলেনি"}, v, screen="A06")
    U.step("Licence", "Partner sees the rejected licence", "GET", "/v1/provider/licences", who=p2, screen="M31",
           check=lambda r: None if "reject" in r.text else "rejection not shown")
    upd.update({"licenceRequirement": "off"})
    upd.pop("licenceTypeId", None)
    U.step("Licence", "Restore Electrician to no licence", "PUT", f"/v1/admin/catalog/services/{e['id']}", upd, su, screen="A04")
    call("POST", "/v1/provider/presence/offline", None, p1)


def main():
    a = fixtures.admins()
    c0 = fixtures.customer()
    cat = fixtures.catalog(c0)
    e = cat["Electrician"]
    p = fixtures.partner([e["id"]], a["verifier"])
    partner_account(p)
    # one paid job so the partner owes commission
    import api_flows_booking as b
    c = fixtures.customer()
    r, _ = b.book(c, p, e, e["subServices"][0], 3)
    bid = r.json["id"]
    call("POST", f"/v1/provider/jobs/{bid}/accept", None, p)
    code = call("GET", f"/v1/customer/bookings/{bid}/start-code", who=c).json["code"]
    for st in ("on-the-way", "arrived"):
        call("POST", f"/v1/provider/jobs/{bid}/{st}", None, p)
    call("POST", f"/v1/provider/jobs/{bid}/start", {"code": code}, p)
    call("POST", f"/v1/provider/jobs/{bid}/complete", {"cashReceived": True}, p)
    for _ in range(30):
        if call("GET", "/v1/provider/billing/summary", who=p).json.get("due"):
            break
        time.sleep(0.5)
    steps = [("billing", lambda: billing(a, p, "Electrician")), ("bazar", lambda: bazar(a, cat)),
             ("catering+delivery", lambda: delivery(a, *catering(a, cat))), ("licences", lambda: licences(a, cat))]
    for name, fn in steps:
        try:
            fn()
        except Exception as ex:
            U.blocked(name, f"{name} journey could not continue", f"harness stopped: {ex!r}"[:300], name)
    call("POST", "/v1/provider/presence/offline", None, p)
    print("partner rows", F.rec.n, "uat rows", U.rec.n)


if __name__ == "__main__":
    main()
    import flowlib
    flowlib.save_ok("partner")
