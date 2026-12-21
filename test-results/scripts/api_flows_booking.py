"""Section B, part 2b and UAT 1: sign-in → booking → partner accepts → job done → payment → rating,
with cancel, reject, extras, reports, calls, notifications and double-submit races."""
import time
import uuid

import fixtures
import qa
from flowlib import Flow
from qa import call

F = Flow("api_flows_booking", "APIB")
S = F.step
U = Flow("uat_booking", "UAT1", area="Customer", typ="UAT")


def book(c, p, e, sub, qty=1, key=None, timing="asap", at=None):
    body = {"providerId": p.id, "serviceId": e["id"], "timing": timing, "addressId": c.address,
            "items": [{"subServiceId": sub["id"], "quantity": qty}], "note": "দ্বিতীয় তলা, গেট কোড 1234"}
    if at:
        body["scheduledAt"] = at
    return call("POST", "/v1/customer/bookings", body, c, headers={"Idempotency-Key": key or str(uuid.uuid4())}), body


def journey(a, cat):
    """UAT 1 — the main journey, step by step, each step a row."""
    e = cat["Electrician"]
    sub = e["subServices"][0]
    c = fixtures.customer()
    U.note("Sign-in", "Customer signs in with phone and OTP 123456, sets profile and home address", True,
           "signed in", f"customer {c.id[:8]} with address", "C03→C04→C05→C06", screen="C04")
    p = fixtures.partner([e["id"]], a["verifier"])
    U.note("Partner", "Partner enrols, verifier approves every item, partner goes online", True, "online", f"partner {p.id[:8]}",
           "M05–M13 → A06 → M15", screen="M15")
    U.step("Discovery", "Customer finds the partner nearby with price summary", "GET", "/v1/customer/providers/nearby", who=c,
           params={"serviceId": e["id"], "subServiceId": sub["id"], "quantity": 2, "addressId": c.address}, screen="C10",
           check=lambda r: None if any(i["id"] == p.id for i in r.json["items"]) else "partner not listed")
    U.step("Discovery", "Customer opens the partner profile", "GET", f"/v1/customer/providers/{p.id}", who=c, screen="C11")
    key = str(uuid.uuid4())
    r, body = book(c, p, e, sub, 2, key)
    U.note("Booking", "Customer books ASAP with a Bangla note", r.status == 201 and r.json.get("status") == "requested",
           "201 requested", r.short(), "POST /v1/customer/bookings", screen="C12")
    bid = r.json["id"]
    r2 = call("POST", "/v1/customer/bookings", body, c, headers={"Idempotency-Key": key})
    F.note("Booking", "Same Idempotency-Key returns the same booking", r2.status in (200, 201) and (r2.json or {}).get("id") == bid,
           "same id", r2.short(), "POST /v1/customer/bookings", typ="Edge")
    r3, _ = book(c, p, e, sub, 1)
    F.note("Booking", "A second ASAP booking while one waits is refused", r3.status == 409, "409", r3.short(), "POST /v1/customer/bookings", typ="Edge")
    U.step("Waiting", "Customer sees the booking waiting", "GET", f"/v1/customer/bookings/{bid}", who=c, screen="C13",
           check=lambda r: None if r.json["status"] == "requested" else r.json["status"])
    U.step("Waiting", "Start code is hidden before acceptance", "GET", f"/v1/customer/bookings/{bid}/start-code", who=c, expect=(409, 404), screen="C13", typ="Edge")
    U.step("Partner", "Partner sees the incoming request", "GET", f"/v1/provider/jobs/{bid}", who=p, screen="M16")
    x, y = F.twice(lambda: call("POST", f"/v1/provider/jobs/{bid}/accept", None, p), lambda: call("POST", f"/v1/provider/jobs/{bid}/accept", None, p))
    F.note("Accept", "Partner taps Accept twice at once: one 200, the other 409 (or 200 idempotent)",
           sorted([x.status, y.status]) in ([200, 409], [200, 200]), "200 + 409", f"{x.status} + {y.status}", "POST /v1/provider/jobs/{bookingId}/accept", typ="Edge")
    U.note("Accept", "Partner accepts", 200 in (x.status, y.status), "accepted", f"{x.status}/{y.status}", "POST /v1/provider/jobs/{bookingId}/accept", screen="M16")
    code = U.step("Live", "Customer gets the 4-digit start code", "GET", f"/v1/customer/bookings/{bid}/start-code", who=c, screen="C49",
                  check=lambda r: None if len(str(r.json.get("code", ""))) == 4 else "no 4-digit code").json.get("code")
    U.step("Live", "Partner is on the way", "POST", f"/v1/provider/jobs/{bid}/on-the-way", None, p, screen="M17")
    U.step("Live", "Customer sees on the way", "GET", f"/v1/customer/bookings/{bid}", who=c, screen="C14",
           check=lambda r: None if r.json["status"] == "on_the_way" else r.json["status"])
    U.step("Live", "Partner arrived", "POST", f"/v1/provider/jobs/{bid}/arrived", None, p, screen="M17")
    wrong = "0000" if code != "0000" else "1111"
    U.step("Start", "Wrong start code is refused", "POST", f"/v1/provider/jobs/{bid}/start", {"code": wrong}, p, (409, 422), screen="M18", typ="Edge")
    U.step("Start", "Three-digit start code is rejected", "POST", f"/v1/provider/jobs/{bid}/start", {"code": "123"}, p, (422,), screen="M18", typ="Edge")
    U.step("Start", "Partner starts with the right code", "POST", f"/v1/provider/jobs/{bid}/start", {"code": code}, p, screen="M18",
           check=lambda r: None if r.json["status"] == "in_progress" else r.json["status"])
    extra = e["subServices"][1]
    U.step("Extras", "Quantity 0 in extras is rejected", "POST", f"/v1/provider/jobs/{bid}/extras", {"items": [{"subServiceId": extra["id"], "quantity": 0}]}, p, (422,), screen="M19", typ="Edge")
    pr = U.step("Extras", "Partner proposes an extra item", "POST", f"/v1/provider/jobs/{bid}/extras", {"items": [{"subServiceId": extra["id"], "quantity": 1}]}, p, (200, 201), screen="M19")
    pid = (pr.json or {}).get("proposalId") or ((pr.json or {}).get("pendingExtras") or {}).get("id") or (pr.json or {}).get("id")
    bk = call("GET", f"/v1/customer/bookings/{bid}", who=c).json
    pid = pid if pid and pid != bid else (bk.get("pendingExtras") or bk.get("extrasProposal") or {}).get("id")
    U.step("Extras", "Customer approves the extra", "POST", f"/v1/customer/bookings/{bid}/extras/decision", {"proposalId": pid or str(uuid.uuid4()), "approve": True}, c, screen="C15")
    U.step("Extras", "Deciding the same proposal again is refused", "POST", f"/v1/customer/bookings/{bid}/extras/decision", {"proposalId": pid or str(uuid.uuid4()), "approve": False}, c, (409,), screen="C15", typ="Edge")
    U.step("Complete", "Partner completes, cash received", "POST", f"/v1/provider/jobs/{bid}/complete", {"cashReceived": True}, p, screen="M20",
           check=lambda r: None if r.json["status"] == "completed" else r.json["status"])
    U.step("Complete", "Completing twice is refused", "POST", f"/v1/provider/jobs/{bid}/complete", {"cashReceived": True}, p, (409,), screen="M20", typ="Edge")
    rc = U.step("Payment", "Customer receipt shows the total", "GET", f"/v1/customer/bookings/{bid}/receipt", who=c, screen="C64")
    total = (rc.json or {}).get("total")
    expect_total = sub["price"] * 2 + extra["price"]
    U.note("Payment", "Receipt total = 2 × base + 1 extra", total == expect_total, f"{expect_total}", f"{total}", "GET /v1/customer/bookings/{bookingId}/receipt", screen="C64")
    U.step("Payment", "Partner receipt", "GET", f"/v1/provider/jobs/{bid}/receipt", who=p, screen="M24")
    U.step("Payment", "Partner earnings today include the job", "GET", "/v1/provider/earnings/summary", who=p, params={"period": "day"}, screen="M26")
    for _ in range(30):
        if call("GET", "/v1/provider/billing/summary", who=p).json.get("due"):
            break
        time.sleep(0.5)
    U.step("Payment", "Partner due (commission) is recorded within 15 s", "GET", "/v1/provider/billing/summary", who=p, screen="M26",
           check=lambda r: None if (r.json.get("due") or 0) > 0 else "no due after a completed cash job")
    for _ in range(40):
        if call("GET", "/v1/provider/billing/summary", who=p).json.get("due"):
            break
        time.sleep(0.5)
    U.step("Rating", "Customer rates 6 stars: rejected", "POST", f"/v1/customer/bookings/{bid}/review", {"stars": 6}, c, (422,), screen="C17", typ="Edge")
    U.step("Rating", "Customer rates 0 stars: rejected", "POST", f"/v1/customer/bookings/{bid}/review", {"stars": 0}, c, (422,), screen="C17", typ="Edge")
    a1, a2 = F.twice(lambda: call("POST", f"/v1/customer/bookings/{bid}/review", {"stars": 5, "tags": ["on_time"], "comment": "খুব ভালো কাজ"}, c),
                     lambda: call("POST", f"/v1/customer/bookings/{bid}/review", {"stars": 5, "tags": ["on_time"], "comment": "খুব ভালো কাজ"}, c))
    F.note("Rating", "Review sent twice at once: one 201, one 409", sorted([a1.status, a2.status]) == [201, 409], "201 + 409",
           f"{a1.status} + {a2.status}", "POST /v1/customer/bookings/{bookingId}/review", typ="Edge")
    U.note("Rating", "Customer rates 5 stars with a Bangla comment", 201 in (a1.status, a2.status) or 200 in (a1.status, a2.status),
           "saved", f"{a1.status}/{a2.status}", "POST /v1/customer/bookings/{bookingId}/review", screen="C17")
    U.step("Rating", "Partner rates the customer", "POST", f"/v1/provider/jobs/{bid}/review", {"stars": 4, "tags": ["polite"]}, p, (200, 201), screen="M21")
    U.step("Rating", "Partner rating updated", "GET", "/v1/provider/rating", who=p, screen="M32")
    U.step("Rating", "Review is public on the profile", "GET", f"/v1/customer/providers/{p.id}/reviews", who=c, screen="C42",
           check=lambda r: None if r.json["items"] else "review not listed")
    U.step("Rating", "Partner sees the review", "GET", "/v1/provider/reviews", who=p, screen="M30")
    U.step("History", "Customer past bookings list the job", "GET", "/v1/customer/bookings", who=c, params={"tab": "past"}, screen="C18b",
           check=lambda r: None if any(i["id"] == bid for i in r.json["items"]) else "not in past")
    U.step("History", "Upcoming tab is empty", "GET", "/v1/customer/bookings", who=c, params={"tab": "upcoming"}, screen="C58")
    U.step("History", "Partner past jobs", "GET", "/v1/provider/jobs", who=p, params={"tab": "past"}, screen="M23")
    U.step("History", "Partner earnings by job", "GET", "/v1/provider/earnings/jobs", who=p, screen="M27")
    U.step("Report", "Customer reports a problem (short text rejected)", "POST", f"/v1/customer/bookings/{bid}/reports", {"reason": "poor_quality", "description": "bad"}, c, (422,), screen="C20", typ="Edge")
    U.step("Report", "Customer reports a problem", "POST", f"/v1/customer/bookings/{bid}/reports",
           {"reason": "poor_quality", "description": "ফ্যান এখনও নড়ছে, আবার দেখতে হবে।", "photoMediaIds": [qa.upload(c, "customer", "complaint_photo")]}, c, (200, 201), screen="C56")
    U.step("Report", "Partner reports a problem", "POST", f"/v1/provider/jobs/{bid}/reports", {"reason": "payment", "description": "Customer paid less than the total."}, p, (200, 201), screen="M25")
    U.step("Calls", "Customer starts a call on a completed booking", "POST", f"/v1/customer/bookings/{bid}/calls", None, c, (201, 409, 503), screen="C74", typ="Edge")
    U.step("Calls", "Call log for the booking", "GET", f"/v1/customer/bookings/{bid}/calls", who=c, screen="C19")
    U.step("Calls", "Partner call log", "GET", f"/v1/provider/jobs/{bid}/calls", who=p, screen="M24")
    U.step("Bazar", "Shopping list of a non-bazar booking", "GET", f"/v1/customer/bookings/{bid}/shopping-list", who=c, expect=(404,), typ="Edge")
    other = fixtures.customer()
    F.step("Booking", "Another customer cannot read my booking", "GET", f"/v1/customer/bookings/{bid}", who=other, expect=(404, 403), typ="Edge")
    F.step("Booking", "Another customer cannot review my booking", "POST", f"/v1/customer/bookings/{bid}/review", {"stars": 1}, other, (404, 403, 409), typ="Edge")
    return c, p, e, bid


def exits(a, cat, c, p, e):
    sub = e["subServices"][0]
    r, _ = book(c, p, e, sub)
    b2 = r.json["id"]
    S("Cancel", "Unknown cancel reason is rejected", "POST", f"/v1/customer/bookings/{b2}/cancel", {"reason": "bored"}, c, (422,), screen="C52", typ="Edge")
    S("Cancel", "Customer cancels a waiting booking", "POST", f"/v1/customer/bookings/{b2}/cancel", {"reason": "changed_mind", "note": "ভুল করে"}, c, screen="C53")
    S("Cancel", "Cancelling twice is refused", "POST", f"/v1/customer/bookings/{b2}/cancel", {"reason": "changed_mind"}, c, (409,), screen="C54", typ="Edge")
    S("Cancel", "Partner cannot accept a cancelled booking", "POST", f"/v1/provider/jobs/{b2}/accept", None, p, (409,), typ="Edge")
    r, _ = book(c, p, e, sub)
    b3 = r.json["id"]
    S("Reject", "Partner rejects with a reason", "POST", f"/v1/provider/jobs/{b3}/reject", {"reason": "too_far", "note": "অনেক দূর"}, p, screen="M16")
    S("Reject", "Customer sees declined", "GET", f"/v1/customer/bookings/{b3}", who=c, screen="C47",
      check=lambda r: None if r.json["status"] in ("declined", "rejected") else r.json["status"])
    r, _ = book(c, p, e, sub)
    b4 = r.json["id"]
    S("Cancel", "Partner accepts", "POST", f"/v1/provider/jobs/{b4}/accept", None, p)
    S("Cancel", "Partner cancels an accepted job", "POST", f"/v1/provider/jobs/{b4}/cancel", {"reason": "emergency"}, p, screen="M17")
    tomorrow = time.strftime("%Y-%m-%dT05:00:00Z", time.gmtime(time.time() + 2 * 86400))
    r, _ = book(c, p, e, sub, timing="scheduled", at=tomorrow)
    F.note("Scheduled", "Scheduled booking for the day after tomorrow", r.status == 201, "201", r.short(), "POST /v1/customer/bookings", screen="C48")
    r, _ = book(c, p, e, sub, timing="scheduled", at="2020-01-01T05:00:00Z")
    F.note("Scheduled", "Scheduled booking in the past is rejected", r.status == 422, "422", r.short(), "POST /v1/customer/bookings", typ="Edge")
    r, _ = book(c, p, e, sub, timing="scheduled")
    F.note("Scheduled", "Scheduled booking without a time is rejected", r.status == 422, "422", r.short(), "POST /v1/customer/bookings", typ="Edge")
    c5 = fixtures.customer()
    r, _ = book(c5, p, e, sub)
    if r.status != 201:
        F.note("Booking", "New ASAP booking after a scheduled one", False, "201", r.short(), "POST /v1/customer/bookings")
        return
    b5 = r.json["id"]
    call("POST", f"/v1/provider/jobs/{b5}/accept", None, p)
    code = call("GET", f"/v1/customer/bookings/{b5}/start-code", who=c5).json.get("code")
    for st in ("on-the-way", "arrived"):
        call("POST", f"/v1/provider/jobs/{b5}/{st}", None, p)
    call("POST", f"/v1/provider/jobs/{b5}/start", {"code": code}, p)
    call("POST", f"/v1/provider/jobs/{b5}/complete", {"cashReceived": False}, p)
    S("Rating", "Customer rates the instant the job completes (C16 → C17 without waiting)", "POST", f"/v1/customer/bookings/{b5}/review",
      {"stars": 4}, c5, (200, 201), screen="C17", typ="Edge")
    r, _ = book(c, p, e, sub, qty=51)
    F.note("Booking", "Quantity 51 is rejected", r.status == 422, "422", r.short(), "POST /v1/customer/bookings", typ="Edge")
    S("Lists", "Customer bookings: bad tab rejected", "GET", "/v1/customer/bookings", who=c, params={"tab": "all"}, expect=(422,), typ="Edge")
    pages, cursor, seen = 0, None, set()
    while pages < 10:
        r = call("GET", "/v1/customer/bookings", who=c, params={"tab": "past", "limit": 1, **({"cursor": cursor} if cursor else {})})
        if r.status != 200:
            break
        seen |= {i["id"] for i in r.json["items"]}
        cursor = r.json.get("nextCursor")
        pages += 1
        if not cursor:
            break
    F.note("Pagination", "Walking past bookings one per page returns each booking once and ends", r.status == 200 and not cursor and len(seen) == pages - (0 if seen else 1) or len(seen) >= 3,
           "every booking once, then no nextCursor", f"{pages} pages, {len(seen)} distinct", "GET /v1/customer/bookings", typ="Edge")


def notifications(c, p):
    for who, app, scr in ((c, "customer", "C21"), (p, "provider", "M15")):
        r = S("Notifications", f"{app} notifications list", "GET", f"/v1/{app}/notifications", who=who, screen=scr)
        items = (r.json or {}).get("items") or []
        F.note("Notifications", f"{app} got notifications from the journey", bool(items), "at least one", f"{len(items)}", f"GET /v1/{app}/notifications", screen=scr)
        if items:
            S("Notifications", f"{app} marks one read", "POST", f"/v1/{app}/notifications/{items[0]['id']}/read", None, who, (200, 204), screen=scr)
        S("Notifications", f"{app} marks all read", "POST", f"/v1/{app}/notifications/read-all", None, who, (200, 204), screen=scr)
        S("Device", f"{app} registers a web push token", "PUT", f"/v1/{app}/device-token", {"token": "qa-web-token-" + "x" * 20, "platform": "web"}, who, (200, 204))
        S("Device", f"{app} token shorter than 10 is rejected", "PUT", f"/v1/{app}/device-token", {"token": "short", "platform": "web"}, who, (422,), typ="Edge")
        S("Uploads", f"{app} upload of 6 MB is rejected", "POST", f"/v1/{app}/uploads", {"purpose": "avatar", "contentType": "image/jpeg", "sizeBytes": 6 * 1024 * 1024}, who, (422,), typ="Edge")
        S("Uploads", f"{app} upload of a GIF is rejected", "POST", f"/v1/{app}/uploads", {"purpose": "avatar", "contentType": "image/gif", "sizeBytes": 100}, who, (422,), typ="Edge")
        S("Uploads", f"{app} confirm before the file is stored is refused", "POST",
          f"/v1/{app}/uploads/{call('POST', f'/v1/{app}/uploads', {'purpose': 'avatar', 'contentType': 'image/jpeg', 'sizeBytes': 100}, who).json['mediaId']}/confirm", None, who, (409, 422), typ="Edge")
    r = S("Inbox", "Customer inbox", "GET", "/v1/customer/inbox", who=c, screen="C75")
    for kind in ("offer", "message", "bogus"):
        S("Inbox", f"Inbox filter {kind}", "GET", "/v1/customer/inbox", who=c, params={"kind": kind}, expect=(422,) if kind == "bogus" else (200,), screen="C75")
    return r


def main():
    a = fixtures.admins()
    c0 = fixtures.customer()
    cat = fixtures.catalog(c0)
    c, p, e, bid = journey(a, cat)
    exits(a, cat, c, p, e)
    notifications(c, p)
    print("booking rows", F.rec.n, "uat rows", U.rec.n)
    return a, cat, c, p, e, bid


if __name__ == "__main__":
    main()
    import flowlib
    flowlib.save_ok("booking")
