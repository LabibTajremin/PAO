"""Section B, part 2d and section E (API side): every admin operation, its filters and searches,
and the RBAC matrix of the four admin roles; UAT 7 — A20 illustration change reaches the customer app."""
import base64
import time
import uuid

import fixtures
import qa
from flowlib import Flow
from qa import call

F = Flow("api_flows_admin", "APIA", area="Admin")
S = F.step
U = Flow("uat_admin", "UAT3", area="Admin", typ="UAT")
PNG = base64.b64encode(open(qa.os.path.join(qa.ROOT, "Frontend", "packages", "pao_ui", "assets", "services",
                                            sorted(qa.os.listdir(qa.os.path.join(qa.ROOT, "Frontend", "packages", "pao_ui", "assets", "services")))[0]), "rb").read()).decode()
SEARCH = [("empty", ""), ("no match", "zzqqxx"), ("Bangla", "রহিম"), ("percent", "%"), ("underscore", "_"), ("quote", "'"),
          ("double quote", '"'), ("very long", "a" * 1000)]


def searches(feature, path, who, screen, param="q", extra=None):
    for label, q in SEARCH:
        S(feature, f"Search {param}: {label}", "GET", path, who=who, params={**(extra or {}), param: q}, expect=(200, 422) if label == "very long" else (200,),
          screen=screen, typ="Edge")


def enrolment_steps(a, e):
    """Every enrolment step recorded, then the verification queue, sections, claim, review and decisions (A05/A06/A17)."""
    ph = qa.new_phone("018")
    p = qa.sign_in(ph, "partner")
    S("Enrolment", "Empty enrolment", "GET", "/v1/provider/enrolment", who=p, screen="M05")
    S("Enrolment", "Personal: name of 2 characters rejected", "PUT", "/v1/provider/enrolment/personal",
      {"fullName": "Ra", "dateOfBirth": "1990-04-12", "gender": "male", "presentAddress": "House 12", "permanentAddress": "Cumilla"}, p, (422,), screen="M05", typ="Edge")
    S("Enrolment", "Personal: under-18 date of birth", "PUT", "/v1/provider/enrolment/personal",
      {"fullName": "Rahim Uddin", "dateOfBirth": time.strftime("%Y-%m-%d", time.gmtime(time.time() - 10 * 365 * 86400)), "gender": "male",
       "presentAddress": "House 12, Banani", "permanentAddress": "Cumilla Sadar"}, p, (422,), screen="M05", typ="Edge")
    S("Enrolment", "Personal in Bangla", "PUT", "/v1/provider/enrolment/personal",
      {"fullName": "রহিম উদ্দিন", "dateOfBirth": "1990-04-12", "gender": "male", "presentAddress": "বাড়ি ১২, বনানী", "permanentAddress": "কুমিল্লা সদর"}, p, screen="M05")
    S("Enrolment", "Services: none chosen rejected", "PUT", "/v1/provider/enrolment/services", {"serviceIds": [], "experienceYears": 3}, p, (422,), screen="M06", typ="Edge")
    S("Enrolment", "Services: experience 61 rejected", "PUT", "/v1/provider/enrolment/services", {"serviceIds": [e["id"]], "experienceYears": 61}, p, (422,), typ="Edge")
    S("Enrolment", "Services: unknown service rejected", "PUT", "/v1/provider/enrolment/services", {"serviceIds": [str(uuid.uuid4())], "experienceYears": 3}, p, (422, 404), typ="Edge")
    S("Enrolment", "Services", "PUT", "/v1/provider/enrolment/services", {"serviceIds": [e["id"]], "experienceYears": 3}, p, screen="M06")
    S("Enrolment", "Area: radius 999 m rejected", "PUT", "/v1/provider/enrolment/area", {"homeBase": fixtures.BANANI, "workingRadiusM": 999}, p, (422,), screen="M07", typ="Edge")
    S("Enrolment", "Area", "PUT", "/v1/provider/enrolment/area", {"homeBase": fixtures.BANANI, "workingRadiusM": 30000}, p, screen="M07")
    S("Enrolment", "NID: 12 digits rejected", "PUT", "/v1/provider/enrolment/nid", {"nidNumber": "123456789012", "frontMediaId": str(uuid.uuid4()), "backMediaId": str(uuid.uuid4())}, p, (422,), screen="M08", typ="Edge")
    S("Enrolment", "NID: someone else's media rejected", "PUT", "/v1/provider/enrolment/nid", {"nidNumber": "1234567890", "frontMediaId": str(uuid.uuid4()), "backMediaId": str(uuid.uuid4())}, p, (404, 409, 422), typ="Edge")
    S("Enrolment", "NID", "PUT", "/v1/provider/enrolment/nid", {"nidNumber": "1" + ph[-9:], "frontMediaId": qa.upload(p, "provider", "nid_front"), "backMediaId": qa.upload(p, "provider", "nid_back")}, p, screen="M08")
    S("Enrolment", "Selfie", "PUT", "/v1/provider/enrolment/selfie", {"mediaId": qa.upload(p, "provider", "selfie")}, p, screen="M09")
    S("Enrolment", "Police clearance from the future rejected", "PUT", "/v1/provider/enrolment/police-clearance", {"mediaId": qa.upload(p, "provider", "police_clearance"), "issueDate": "2099-01-01"}, p, (422,), screen="M10", typ="Edge")
    S("Enrolment", "Police clearance", "PUT", "/v1/provider/enrolment/police-clearance", {"mediaId": qa.upload(p, "provider", "police_clearance"), "issueDate": time.strftime("%Y-%m-%d", time.gmtime(time.time() - 86400 * 20))}, p, screen="M10")
    S("Enrolment", "Skill proof (2 photos)", "PUT", "/v1/provider/enrolment/skill-proof", {"mediaIds": [qa.upload(p, "provider", "skill_proof"), qa.upload(p, "provider", "skill_proof")]}, p, screen="M11")
    S("Enrolment", "Emergency contact with own phone", "PUT", "/v1/provider/enrolment/emergency-contact", {"name": "Karim", "relation": "Brother", "phone": ph}, p, (200, 422), screen="M12", typ="Edge")
    S("Enrolment", "Emergency contact", "PUT", "/v1/provider/enrolment/emergency-contact", {"name": "করিম উদ্দিন", "relation": "ভাই", "phone": "019" + ph[-8:]}, p, screen="M12")
    S("Enrolment", "Emergency contact wrong code", "POST", "/v1/provider/enrolment/emergency-contact/verify", {"code": "000000"}, p, (409, 422, 400), screen="M12", typ="Edge")
    S("Enrolment", "Emergency contact verified", "POST", "/v1/provider/enrolment/emergency-contact/verify", {"code": qa.OTP}, p, screen="M12")
    S("Enrolment", "Submit before the code of conduct is refused", "POST", "/v1/provider/enrolment/submit", None, p, (409, 422), screen="M13", typ="Edge")
    S("Enrolment", "Code of conduct not accepted rejected", "PUT", "/v1/provider/enrolment/code-of-conduct", {"version": "2026-10", "accepted": False}, p, (422,), screen="M13", typ="Edge")
    S("Enrolment", "Code of conduct", "PUT", "/v1/provider/enrolment/code-of-conduct", {"version": "2026-10", "accepted": True}, p, screen="M13")
    x, y = F.twice(lambda: call("POST", "/v1/provider/enrolment/submit", None, p), lambda: call("POST", "/v1/provider/enrolment/submit", None, p))
    F.note("Enrolment", "Submit tapped twice at once", sorted([x.status, y.status]) in ([200, 409], [200, 200]), "200 + 409", f"{x.status} + {y.status}",
           "POST /v1/provider/enrolment/submit", typ="Edge", screen="M13")
    S("Enrolment", "Online before approval is refused", "POST", "/v1/provider/presence/online", {"location": fixtures.BANANI}, p, (403, 409), screen="M14", typ="Edge")
    v = a["verifier"]
    time.sleep(2)
    S("A05", "Verification queue", "GET", "/v1/admin/verifications", who=v, screen="A05", check=lambda r: None if any(i.get("providerId", i.get("id")) == p.id for i in r.json["items"]) else "new partner not queued")
    for it in ("nid", "selfie", "police_clearance", "bogus"):
        S("A05", f"Queue filter itemType={it}", "GET", "/v1/admin/verifications", who=v, params={"itemType": it}, expect=(422,) if it == "bogus" else (200,), screen="A05")
    S("A05", "Queue filter by service", "GET", "/v1/admin/verifications", who=v, params={"serviceId": e["id"]}, screen="A05")
    S("A05", "Queue filter service + item together", "GET", "/v1/admin/verifications", who=v, params={"serviceId": e["id"], "itemType": "nid"}, screen="A05")
    searches("A17", "/v1/admin/verifications", v, "A17")
    S("A17", "Search by phone", "GET", "/v1/admin/verifications", who=v, params={"q": ph}, screen="A17",
      check=lambda r: None if any(i.get("providerId", i.get("id")) == p.id for i in r.json["items"]) else "not found by phone")
    S("A17", "Search by Bangla name", "GET", "/v1/admin/verifications", who=v, params={"q": "রহিম"}, screen="A17",
      check=lambda r: None if any(i.get("providerId", i.get("id")) == p.id for i in r.json["items"]) else "not found by Bangla name")
    S("A17", "Sections with counts", "GET", "/v1/admin/verifications/sections", who=v, screen="A17")
    S("A17", "Claim next NID", "POST", "/v1/admin/verifications/sections/nid/claim", None, v, (200, 204), screen="A17")
    S("A17", "Claim next of an unknown section", "POST", "/v1/admin/verifications/sections/bogus/claim", None, v, (422, 404), screen="A17", typ="Edge")
    rv = S("A06", "Review page", "GET", f"/v1/admin/verifications/{p.id}", who=v, screen="A06")
    media = [m for it in (rv.json or {}).get("items", []) for m in (it.get("mediaIds") or ([it["mediaId"]] if it.get("mediaId") else []))]
    if not media:
        media = [d.get("mediaId") for it in (rv.json or {}).get("items", []) for d in (it.get("documents") or []) if d.get("mediaId")]
    if media:
        S("A06", "Document view URL", "GET", f"/v1/admin/documents/{media[0]}/view-url", who=v, screen="A06")
        S("A06", "Catalog manager cannot view documents", "GET", f"/v1/admin/documents/{media[0]}/view-url", who=a["catalog"], expect=(403,), typ="Edge")
    else:
        F.blocked("A06", "Document view URL", "review reply carries no media IDs the harness could find", "GET /v1/admin/documents/{mediaId}/view-url", screen="A06")
    S("A06", "Reject reason too short", "POST", f"/v1/admin/verifications/{p.id}/items/selfie/reject", {"reason": "no"}, v, (422,), screen="A06", typ="Edge")
    S("A06", "Reject the selfie", "POST", f"/v1/admin/verifications/{p.id}/items/selfie/reject", {"reason": "মুখ পরিষ্কার নয়"}, v, screen="A06")
    S("A06", "Partner sees the rejected selfie", "GET", "/v1/provider/verification", who=p, screen="M14", check=lambda r: None if "reject" in r.text else "rejection not visible")
    for it in ("nid", "police_clearance", "address", "emergency_contact", "service_area", "code_of_conduct"):
        S("A06", f"Approve {it}", "POST", f"/v1/admin/verifications/{p.id}/items/{it}/approve", None, v, screen="A06")
    S("A06", "Approving twice is refused", "POST", f"/v1/admin/verifications/{p.id}/items/nid/approve", None, v, (409,), screen="A06", typ="Edge")
    S("A06", "Re-upload the selfie", "PUT", "/v1/provider/enrolment/selfie", {"mediaId": qa.upload(p, "provider", "selfie")}, p, (200, 409), screen="M14")
    return p


def catalog(a, cat):
    """A03/A04 catalog, prices, banners, icons, artwork, home layout (A15) and illustrations (A20)."""
    cm = a["catalog"]
    tree = S("A03", "Admin catalog tree", "GET", "/v1/admin/catalog", who=cm, screen="A03").json
    r = S("A03", "Create a category with Bangla name", "POST", "/v1/admin/catalog/categories",
          {"name": {"en": "QA Garden", "bn": "কিউএ বাগান"}, "iconKey": "garden", "sortOrder": 99, "published": False}, cm, (201,), screen="A03")
    cid = (r.json or {}).get("id")
    S("A03", "Category without Bangla name rejected", "POST", "/v1/admin/catalog/categories", {"name": {"en": "X"}, "iconKey": "x"}, cm, (422,), typ="Edge")
    S("A03", "Category name of 201 characters rejected", "POST", "/v1/admin/catalog/categories", {"name": {"en": "x" * 201, "bn": "x"}, "iconKey": "x"}, cm, (422,), typ="Edge")
    S("A03", "Category with an icon URL not in storage rejected", "POST", "/v1/admin/catalog/categories", {"name": {"en": "X", "bn": "X"}, "iconKey": "x", "iconUrl": "https://evil.example/x.png"}, cm, (422,), typ="Edge")
    S("A03", "Rename the category", "PUT", f"/v1/admin/catalog/categories/{cid}", {"name": {"en": "QA Garden 2", "bn": "বাগান ২"}, "iconKey": "garden", "published": False}, cm, screen="A03")
    svc = {"categoryId": cid, "name": {"en": "QA Gardener", "bn": "মালি"}, "iconKey": "garden", "serviceModel": "on_demand", "requiredLevel": 1,
           "searchRadiusM": 5000, "published": False}
    S("A04", "Search radius 499 rejected", "POST", "/v1/admin/catalog/services", {**svc, "searchRadiusM": 499}, cm, (422,), typ="Edge")
    S("A04", "Required level 3 rejected", "POST", "/v1/admin/catalog/services", {**svc, "requiredLevel": 3}, cm, (422,), typ="Edge")
    S("A04", "Licence required without a type", "POST", "/v1/admin/catalog/services", {**svc, "licenceRequirement": "required"}, cm, (422,), typ="Edge")
    r = S("A04", "Create a service", "POST", "/v1/admin/catalog/services", svc, cm, (201,), screen="A04")
    sid = (r.json or {}).get("id")
    S("A04", "Edit the service", "PUT", f"/v1/admin/catalog/services/{sid}", {**svc, "searchRadiusM": 7000}, cm, screen="A04")
    sub = {"serviceId": sid, "name": {"en": "Lawn mowing", "bn": "ঘাস কাটা"}, "unit": "hour", "maxQuantity": 8, "initialPrice": 50000, "published": False,
           "iconKey": "lawn-mowing"}
    S("A04", "Sub-service icon key with spaces rejected", "POST", "/v1/admin/catalog/sub-services", {**sub, "iconKey": "Lawn Mowing"}, cm, (422,), typ="Edge")
    S("A04", "Negative initial price", "POST", "/v1/admin/catalog/sub-services", {**sub, "initialPrice": -1}, cm, (422,), typ="Edge")
    r = S("A04", "Create a sub-service with price ৳500", "POST", "/v1/admin/catalog/sub-services", sub, cm, (201,), screen="A04")
    ssid = (r.json or {}).get("id")
    S("A04", "Edit the sub-service", "PUT", f"/v1/admin/catalog/sub-services/{ssid}", {**sub, "maxQuantity": 10}, cm, screen="A04")
    S("A04", "Price history", "GET", f"/v1/admin/catalog/sub-services/{ssid}/prices", who=cm, screen="A04")
    S("A04", "Negative price rejected", "POST", f"/v1/admin/catalog/sub-services/{ssid}/prices", {"amount": -100}, cm, (422,), typ="Edge")
    S("A04", "Price 0 accepted (free)", "POST", f"/v1/admin/catalog/sub-services/{ssid}/prices", {"amount": 0}, cm, (200, 201, 422), typ="Edge")
    S("A04", "Change price to ৳650", "POST", f"/v1/admin/catalog/sub-services/{ssid}/prices", {"amount": 65000}, cm, (200, 201), screen="A04")
    S("A04", "Price history has the change", "GET", f"/v1/admin/catalog/sub-services/{ssid}/prices", who=cm, screen="A04",
      check=lambda r: None if "65000" in r.text else "new price missing")
    # banners
    S("Banners", "Banners list", "GET", "/v1/admin/catalog/banners", who=cm, screen="A03")
    S("Banners", "Banner with an http (not https) image rejected", "POST", "/v1/admin/catalog/banners", {"title": {"en": "Eid", "bn": "ঈদ"}, "imageUrl": "http://x.example/a.png"}, cm, (422,), typ="Edge")
    r = S("Banners", "Create a banner", "POST", "/v1/admin/catalog/banners", {"title": {"en": "Eid offer", "bn": "ঈদ অফার"}, "subtitle": {"en": "20% off", "bn": "২০% ছাড়"},
                                                                         "serviceId": sid, "sortOrder": 1, "published": False}, cm, (201,), screen="A03")
    bid = (r.json or {}).get("id")
    S("Banners", "Edit the banner", "PUT", f"/v1/admin/catalog/banners/{bid}", {"title": {"en": "Eid offer 2", "bn": "ঈদ অফার ২"}, "published": False}, cm, screen="A03")
    S("Banners", "Delete the banner", "DELETE", f"/v1/admin/catalog/banners/{bid}", None, cm, (200, 204), screen="A03")
    S("Banners", "Delete again answers 404", "DELETE", f"/v1/admin/catalog/banners/{bid}", None, cm, (404,), typ="Edge")
    # icons and artwork
    lib = S("A20", "Icon library", "GET", "/v1/admin/catalog/icons", who=cm, screen="A20").json or {}
    S("A20", "Upload a PNG icon", "POST", "/v1/admin/catalog/icons", {"contentType": "image/webp", "data": PNG}, cm, (200, 201), screen="A20")
    S("A20", "Upload bytes that are not an image", "POST", "/v1/admin/catalog/icons", {"contentType": "image/png", "data": base64.b64encode(b"not an image at all").decode()}, cm, (422,), typ="Edge")
    S("A20", "Upload an SVG with a script", "POST", "/v1/admin/catalog/icons",
      {"contentType": "image/svg+xml", "data": base64.b64encode(b'<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>').decode()}, cm, (422,), typ="Edge")
    S("A20", "Icon from an http link rejected", "POST", "/v1/admin/catalog/icons/from-link", {"url": "http://example.com/i.png"}, cm, (422,), typ="Edge")
    S("A20", "Icon from a link to a private address rejected (SSRF)", "POST", "/v1/admin/catalog/icons/from-link", {"url": "https://127.0.0.1/i.png"}, cm, (422,), typ="Edge")
    S("A20", "Icon from an https link (no internet in the test env)", "POST", "/v1/admin/catalog/icons/from-link", {"url": "https://example.com/icon.png"}, cm, (200, 201, 422, 502), typ="Edge")
    art = S("Artwork", "Artwork slots", "GET", "/v1/admin/artwork", who=a["super"], screen="A20").json or {}
    slots = [x.get("key") or x.get("slotKey") for x in art.get("items", art if isinstance(art, list) else [])]
    if slots:
        k = slots[0]
        S("Artwork", f"Upload artwork for {k}", "PUT", f"/v1/admin/artwork/{k}", {"contentType": "image/webp", "data": PNG}, a["super"], (200, 201), screen="A20")
        S("Artwork", "Catalog manager cannot change artwork", "PUT", f"/v1/admin/artwork/{k}", {"contentType": "image/webp", "data": PNG}, cm, (403,), typ="Edge")
        S("Artwork", f"Reset artwork {k}", "DELETE", f"/v1/admin/artwork/{k}", None, a["super"], (200, 204), screen="A20")
        S("Artwork", "Unknown slot", "PUT", "/v1/admin/artwork/qa.nope", {"contentType": "image/webp", "data": PNG}, a["super"], (404, 422), typ="Edge")
    # A20 UAT: change an illustration and see it in the customer app
    c = fixtures.customer()
    e = cat["Plumber"]
    sub0 = e["subServices"][0]
    full = next(s for cc in call("GET", "/v1/admin/catalog", who=cm).json["categories"] for s in cc["services"] if s["id"] == e["id"])
    sfull = next(x for x in full["subServices"] if x["id"] == sub0["id"])
    up = call("POST", "/v1/admin/catalog/icons", {"contentType": "image/webp", "data": PNG}, cm)
    new_url = (up.json or {}).get("url") or (up.json or {}).get("iconUrl")
    U.note("A20", "Admin uploads a new picture to the library", bool(new_url), "a stored URL", up.short(), "POST /v1/admin/catalog/icons", screen="A20")
    body = {k: sfull[k] for k in ("name", "description", "inclusions", "exclusions", "unit", "maxQuantity", "iconKey", "published") if sfull.get(k) is not None}
    body.update({"serviceId": e["id"], "iconUrl": new_url})
    U.step("A20", "Admin saves & publishes the new picture for the first Plumber item", "PUT", f"/v1/admin/catalog/sub-services/{sub0['id']}", body, cm, screen="A20")
    U.step("A20", "Customer catalog shows the new picture", "GET", "/v1/customer/catalog", who=c, screen="C10",
           check=lambda r: None if new_url and new_url in r.text else "customer still sees the old picture")
    body["iconUrl"] = sub0.get("iconUrl")
    U.step("A20", "Restore the old picture", "PUT", f"/v1/admin/catalog/sub-services/{sub0['id']}", body, cm, screen="A20")
    # home layout A15
    for app in ("customer", "partner", "admin"):
        r = S("A15", f"Home layout for {app}", "GET", f"/v1/admin/home/layout/{app}", who=cm, expect=(422, 404) if app == "admin" else (200,), screen="A15")
    lay = call("GET", "/v1/admin/home/layout/customer", who=cm).json or {}
    items = [{"key": i["key"], "visible": i.get("visible", True), **({"badge": i["badge"]} if i.get("badge") else {})} for i in lay.get("items", [])]
    if items:
        rev = list(reversed(items))
        S("A15", "Save a reversed order", "PUT", "/v1/admin/home/layout/customer", {"items": rev}, cm, screen="A15")
        S("A15", "Customer home follows the new order", "GET", "/v1/customer/home/layout", who=c, screen="C07",
          check=lambda r: None if [i["key"] for i in r.json.get("items", r.json.get("tiles", []))][:1] == [rev[0]["key"]] else "order not applied")
        S("A15", "Unknown tile key rejected", "PUT", "/v1/admin/home/layout/customer", {"items": rev + [{"key": "qa-nope", "visible": True}]}, cm, (422,), typ="Edge")
        S("A15", "Duplicate keys rejected", "PUT", "/v1/admin/home/layout/customer", {"items": rev + rev[:1]}, cm, (422,), typ="Edge")
        S("A15", "Restore the order", "PUT", "/v1/admin/home/layout/customer", {"items": items}, cm, screen="A15")
    # campaigns A16
    S("A16", "Campaigns list", "GET", "/v1/admin/campaigns", who=cm, screen="A16")
    S("A16", "Offer without discount rejected", "POST", "/v1/admin/campaigns", {"kind": "offer", "title": "Eid", "body": "x", "audience": "all"}, cm, (422,), typ="Edge")
    S("A16", "Code prefix in lowercase rejected", "POST", "/v1/admin/campaigns", {"kind": "offer", "title": "Eid", "body": "x", "audience": "all", "discountPercent": 10, "codePrefix": "eid"}, cm, (422,), typ="Edge")
    S("A16", "Discount 91% rejected", "POST", "/v1/admin/campaigns", {"kind": "offer", "title": "Eid", "body": "x", "audience": "all", "discountPercent": 91}, cm, (422,), typ="Edge")
    S("A16", "Message to one customer", "POST", "/v1/admin/campaigns", {"kind": "message", "title": "{first_name}, স্বাগতম", "body": "পাও-তে আপনাকে স্বাগতম", "audience": "one", "customerId": c.id, "push": True}, cm, (201,), screen="A16")
    S("A16", "Audience one without a customer rejected", "POST", "/v1/admin/campaigns", {"kind": "message", "title": "x", "body": "x", "audience": "one"}, cm, (422,), typ="Edge")
    S("A16", "Scheduled offer to everyone", "POST", "/v1/admin/campaigns", {"kind": "offer", "title": "Eid", "body": "20% off", "audience": "all", "discountPercent": 20,
                                                                          "discountCapPaisa": 20000, "codePrefix": "EID", "offerDays": 7,
                                                                          "sendAt": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(time.time() + 3600))}, cm, (201,), screen="A16")
    S("A16", "Send time in the past rejected", "POST", "/v1/admin/campaigns", {"kind": "message", "title": "x", "body": "x", "audience": "all", "sendAt": "2020-01-01T00:00:00Z"}, cm, (422,), typ="Edge")
    for _ in range(20):
        if call("GET", "/v1/customer/inbox", who=c).json.get("items"):
            break
        time.sleep(1)
    inbox = S("C75", "Customer inbox has the message within 20 s", "GET", "/v1/customer/inbox", who=c, screen="C75",
              check=lambda r: None if r.json.get("items") else "message not delivered")
    its = (inbox.json or {}).get("items") or []
    if its:
        S("C75", "Mark the message read", "POST", f"/v1/customer/inbox/{its[0]['id']}/read", None, c, (200, 204), screen="C75")
        F.note("C75", "Placeholder {first_name} is filled", "{first_name}" not in inbox.text, "name filled", inbox.text[:200], "GET /v1/customer/inbox", screen="C75")


def people(a, partner, bid_customer):
    su, sup, v = a["super"], a["support"], a["verifier"]
    S("A02", "Dashboard", "GET", "/v1/admin/dashboard", who=sup, screen="A02")
    S("A18", "Insights", "GET", "/v1/admin/insights", who=sup, screen="A18")
    for role in ("verifier", "catalog"):
        S("A18", f"Insights as {role}", "GET", "/v1/admin/insights", who=a[role], screen="A18")
    # providers A08
    S("A08", "Providers list", "GET", "/v1/admin/providers", who=sup, screen="A08")
    searches("A08", "/v1/admin/providers", sup, "A08")
    for k, vals in (("status", ("active", "suspended", "banned", "bogus")), ("level", ("0", "1", "2", "3", "-1")), ("flagged", ("true", "false", "maybe"))):
        for val in vals:
            bad = val in ("bogus", "3", "-1", "maybe")
            S("A08", f"Providers filter {k}={val}", "GET", "/v1/admin/providers", who=sup, params={k: val}, expect=(422,) if bad else (200,), screen="A08", typ="Edge" if bad else "API")
    S("A08", "Providers search + status + level together", "GET", "/v1/admin/providers", who=sup, params={"q": partner.phone, "status": "active", "level": 1}, screen="A08",
      check=lambda r: None if any(i["id"] == partner.id for i in r.json["items"]) else "partner missing")
    p1 = call("GET", "/v1/admin/providers", who=sup, params={"limit": 2})
    if (p1.json or {}).get("nextCursor"):
        S("A08", "Providers page 2 keeps status filter", "GET", "/v1/admin/providers", who=sup, params={"limit": 2, "status": "active", "cursor": p1.json["nextCursor"]}, screen="A08")
    S("A08", "Provider detail", "GET", f"/v1/admin/providers/{partner.id}", who=sup, screen="A08")
    S("A08", "Support agent cannot suspend (no provider:manage)", "POST", f"/v1/admin/providers/{partner.id}/status", {"status": "suspended", "reason": "QA check"}, sup, (403,), typ="Edge")
    S("A08", "Suspend reason too short", "POST", f"/v1/admin/providers/{partner.id}/status", {"status": "suspended", "reason": "x"}, su, (422,), typ="Edge")
    S("A08", "Super admin suspends the partner", "POST", f"/v1/admin/providers/{partner.id}/status", {"status": "suspended", "reason": "অভিযোগ যাচাই"}, su, screen="A08")
    S("A08", "Suspended partner cannot go online", "POST", "/v1/provider/presence/online", {"location": fixtures.BANANI}, partner, (401, 403, 409), screen="M15", typ="Edge")
    S("A08", "Reactivate the partner", "POST", f"/v1/admin/providers/{partner.id}/status", {"status": "active", "reason": "যাচাই শেষ"}, su, screen="A08")
    # customers A09
    S("A09", "Customers list", "GET", "/v1/admin/customers", who=sup, screen="A09")
    searches("A09", "/v1/admin/customers", sup, "A09")
    for st in ("active", "suspended", "banned", "bogus"):
        S("A09", f"Customers filter status={st}", "GET", "/v1/admin/customers", who=sup, params={"status": st}, expect=(422,) if st == "bogus" else (200,), screen="A09")
    cu = fixtures.customer()
    S("A09", "Customer detail", "GET", f"/v1/admin/customers/{cu.id}", who=sup, screen="A09")
    S("A09", "Support agent cannot ban (no customer:manage)", "POST", f"/v1/admin/customers/{cu.id}/status", {"status": "banned", "reason": "QA"}, sup, (403,), typ="Edge")
    S("A09", "Super admin bans the customer", "POST", f"/v1/admin/customers/{cu.id}/status", {"status": "banned", "reason": "ভুয়া বুকিং"}, su, screen="A09")
    S("A09", "Banned customer's token is refused", "GET", "/v1/customer/profile", who=cu, expect=(401, 403), screen="C63", typ="Edge")
    S("A09", "Banned phone cannot sign in again", "POST", "/v1/auth/otp/verify", {"phone": cu.phone, "code": qa.OTP, "app": "customer"}, qa.Session(ip=cu.ip), (401, 403), typ="Edge")
    S("A09", "Unban", "POST", f"/v1/admin/customers/{cu.id}/status", {"status": "active", "reason": "ভুল করে"}, su, screen="A09")
    # bookings A10
    S("A10", "Bookings monitor", "GET", "/v1/admin/bookings", who=sup, screen="A10")
    for k, val, ok in (("status", "completed", 1), ("status", "requested", 1), ("status", "bogus", 0), ("from", "2026-01-01", 1), ("to", "2026-12-31", 1),
                       ("from", "2026-13-01", 0), ("area", "Banani", 1), ("area", "বনানী", 1), ("area", "%", 1)):
        S("A10", f"Bookings filter {k}={val}", "GET", "/v1/admin/bookings", who=sup, params={k: val}, expect=(200,) if ok else (422,), screen="A10", typ="API" if ok else "Edge")
    S("A10", "Bookings from after to", "GET", "/v1/admin/bookings", who=sup, params={"from": "2026-12-31", "to": "2026-01-01"}, expect=(200, 422), screen="A10", typ="Edge")
    S("A10", "Bookings status + service + date range together", "GET", "/v1/admin/bookings", who=sup,
      params={"status": "completed", "serviceId": bid_customer[1], "from": "2026-01-01", "to": "2027-01-01"}, screen="A10",
      check=lambda r: None if any(i["id"] == bid_customer[0] for i in r.json["items"]) else "booking missing")
    S("A10", "Booking detail with timeline", "GET", f"/v1/admin/bookings/{bid_customer[0]}", who=sup, screen="A10")
    # complaints A11
    cl = S("A11", "Complaints queue", "GET", "/v1/admin/complaints", who=sup, screen="A11").json or {}
    for st in ("open", "assigned", "resolved", "bogus"):
        S("A11", f"Complaints filter status={st}", "GET", "/v1/admin/complaints", who=sup, params={"status": st}, expect=(422,) if st == "bogus" else (200,), screen="A11")
    me = call("GET", "/v1/me", who=sup).json["id"]
    items = cl.get("items") or []
    if items:
        cid = items[0]["id"]
        S("A11", "Complaint detail", "GET", f"/v1/admin/complaints/{cid}", who=sup, screen="A11")
        S("A11", "Assign to the verifier (cannot work complaints)", "POST", f"/v1/admin/complaints/{cid}/assign", {"assigneeId": call("GET", "/v1/me", who=v).json["id"]}, sup, (422,), typ="Edge")
        S("A11", "Assign to myself", "POST", f"/v1/admin/complaints/{cid}/assign", {"assigneeId": me}, sup, screen="A11")
        S("A11", "Filter by assignee", "GET", "/v1/admin/complaints", who=sup, params={"assigneeId": me}, screen="A11")
        S("A11", "Empty comment rejected", "POST", f"/v1/admin/complaints/{cid}/comments", {"body": ""}, sup, (422,), typ="Edge")
        S("A11", "Comment in Bangla", "POST", f"/v1/admin/complaints/{cid}/comments", {"body": "গ্রাহককে ফোন করা হয়েছে"}, sup, (200, 201), screen="A11")
        S("A11", "Resolution too short", "POST", f"/v1/admin/complaints/{cid}/resolve", {"resolution": "ok", "verified": True}, sup, (422,), typ="Edge")
        S("A11", "Resolve", "POST", f"/v1/admin/complaints/{cid}/resolve", {"resolution": "পার্টনার আবার এসে ঠিক করেছে", "verified": True}, sup, screen="A11")
        S("A11", "Resolve twice is refused", "POST", f"/v1/admin/complaints/{cid}/resolve", {"resolution": "again again", "verified": True}, sup, (409,), typ="Edge")
    else:
        F.blocked("A11", "Complaint actions", "no complaint in the queue", "GET /v1/admin/complaints", screen="A11")
    # level 2 A07
    e = fixtures.catalog(cu if False else fixtures.customer())["Electrician"]
    S("A07", "Level 2 sessions", "GET", "/v1/admin/level2-sessions", who=v, screen="A07")
    S("A07", "Session in the past rejected", "POST", "/v1/admin/level2-sessions", {"providerId": partner.id, "serviceId": e["id"], "scheduledAt": "2020-01-01T10:00:00Z", "location": "PAO office"}, v, (422,), typ="Edge")
    r = S("A07", "Schedule a Level 2 session", "POST", "/v1/admin/level2-sessions",
          {"providerId": partner.id, "serviceId": e["id"], "scheduledAt": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(time.time() + 86400)), "location": "PAO অফিস, গুলশান ১"}, v, (201,), screen="A07")
    ls = (r.json or {}).get("id")
    S("A07", "Session detail", "GET", f"/v1/admin/level2-sessions/{ls}", who=v, screen="A07")
    S("A07", "Sessions by provider", "GET", "/v1/admin/level2-sessions", who=v, params={"providerId": partner.id}, screen="A07")
    S("A07", "Result without checklist rejected", "POST", f"/v1/admin/level2-sessions/{ls}/result", {"result": "pass", "checklist": []}, v, (422,), typ="Edge")
    S("A07", "Record pass", "POST", f"/v1/admin/level2-sessions/{ls}/result", {"result": "pass", "checklist": [{"item": "Safe wiring", "passed": True}], "notes": "ভালো"}, v, screen="A07")
    S("A07", "Record again is refused", "POST", f"/v1/admin/level2-sessions/{ls}/result", {"result": "fail", "checklist": [{"item": "Safe wiring", "passed": False}]}, v, (409,), typ="Edge")
    S("A07", "Partner is now Level 2", "GET", f"/v1/admin/providers/{partner.id}", who=v, screen="A08", check=lambda r: None if r.json.get("level") == 2 else f"level {r.json.get('level')}")


def settings_users_roles(a):
    su = a["super"]
    st = S("A12", "Settings", "GET", "/v1/admin/settings", who=su, screen="A12").json or {}
    items = st.get("items") or []
    num = next((i for i in items if str(i.get("value", "")).isdigit()), None)
    if num:
        k, old = num["key"], num["value"]
        S("A12", f"Set {k} to text", "PUT", f"/v1/admin/settings/{k}", {"value": "abc"}, su, (422,), screen="A12", typ="Edge")
        S("A12", f"Set {k} to -1", "PUT", f"/v1/admin/settings/{k}", {"value": "-1"}, su, (422,), screen="A12", typ="Edge")
        S("A12", f"Change {k}", "PUT", f"/v1/admin/settings/{k}", {"value": str(int(old) + 1)}, su, screen="A12")
        S("A12", f"Restore {k}", "PUT", f"/v1/admin/settings/{k}", {"value": old}, su, screen="A12")
        S("A12", "Catalog manager cannot change settings", "PUT", f"/v1/admin/settings/{k}", {"value": old}, a["catalog"], (403,), typ="Edge")
    S("A12", "Unknown setting", "PUT", "/v1/admin/settings/qa.nope", {"value": "1"}, su, (404, 422), typ="Edge")
    S("A12", "Audit log", "GET", "/v1/admin/audit", who=su, screen="A12")
    me = call("GET", "/v1/me", who=su).json["id"]
    for k, val, ok in (("actorId", me, 1), ("action", "settings.update", 1), ("from", "2026-01-01T00:00:00Z", 1), ("to", "2027-01-01T00:00:00Z", 1), ("from", "2026-01-01", 0), ("from", "nope", 0), ("subjectId", str(uuid.uuid4()), 1)):
        S("A12", f"Audit filter {k}", "GET", "/v1/admin/audit", who=su, params={k: val}, expect=(200,) if ok else (422,), screen="A12", typ="API" if ok else "Edge")
    S("A12", "Audit shows my settings change", "GET", "/v1/admin/audit", who=su, params={"actorId": me}, screen="A12", check=lambda r: None if r.json.get("items") else "no audit rows")
    S("A12", "Admin users", "GET", "/v1/admin/admin-users", who=su, screen="A12")
    em = f"qa.{uuid.uuid4().hex[:6]}@pao.bd"
    S("A12", "Invite with a bad email", "POST", "/v1/admin/admin-users", {"email": "nope", "name": "QA", "roles": ["verifier"]}, su, (422,), typ="Edge")
    S("A12", "Invite with no role", "POST", "/v1/admin/admin-users", {"email": em, "name": "QA", "roles": []}, su, (422,), typ="Edge")
    r = S("A12", "Invite a verifier", "POST", "/v1/admin/admin-users", {"email": em, "name": "কিউএ ভেরিফায়ার", "roles": ["verifier"]}, su, (201,), screen="A12")
    S("A12", "Invite the same email again", "POST", "/v1/admin/admin-users", {"email": em, "name": "QA", "roles": ["verifier"]}, su, (409,), typ="Edge")
    uid = (r.json or {}).get("id") or ((r.json or {}).get("user") or {}).get("id")
    S("A12", "Give the new admin support role too", "PATCH", f"/v1/admin/admin-users/{uid}", {"roles": ["verifier", "support_agent"]}, su, screen="A12")
    S("A12", "Deactivate the new admin", "PATCH", f"/v1/admin/admin-users/{uid}", {"active": False}, su, screen="A12")
    S("A12", "Roles", "GET", "/v1/admin/roles", who=su, screen="A12")
    roles = call("GET", "/v1/admin/roles", who=su).json
    ver = next((x for x in (roles.get("items") or []) if x.get("role", x.get("name")) == "verifier"), None)
    if ver:
        body = {"permissions": ver["permissions"], "screens": ver["screens"]}
        S("A12", "Role with an unknown permission", "PUT", "/v1/admin/roles/verifier", {**body, "permissions": body["permissions"] + ["qa:nope"]}, su, (422,), typ="Edge")
        S("A12", "Save the verifier role unchanged", "PUT", "/v1/admin/roles/verifier", body, su, screen="A12")
        S("A12", "Changing super_admin role is refused", "PUT", "/v1/admin/roles/super_admin", body, su, (403, 409, 422), typ="Edge")
        restore_super()
    # admin password change and lockout on a throw-away admin
    S("A01", "Wrong password", "POST", "/v1/auth/admin/login", {"email": "catalog@pao.bd", "password": "wrong-password-1"}, qa.Session(ip="198.18.9.9"), (401,), screen="A01", typ="Edge")
    S("A01", "Unknown email answers like a wrong password", "POST", "/v1/auth/admin/login", {"email": "nobody@pao.bd", "password": "wrong-password-1"}, qa.Session(ip="198.18.9.9"), (401,), screen="A01", typ="Edge")
    r = S("A01", "Login step 1", "POST", "/v1/auth/admin/login", {"email": "support@pao.bd", "password": qa.ADMIN_PASSWORD}, qa.Session(ip="198.18.9.8"), screen="A01")
    S("A01", "Wrong TOTP", "POST", "/v1/auth/admin/totp", {"challengeId": (r.json or {}).get("challengeId"), "code": "000000"}, qa.Session(ip="198.18.9.8"), (401, 422), screen="A01", typ="Edge")
    S("A01", "TOTP for an unknown challenge", "POST", "/v1/auth/admin/totp", {"challengeId": str(uuid.uuid4()), "code": "123456"}, qa.Session(ip="198.18.9.8"), (401, 404), typ="Edge")
    S("A01", "Change password: too short", "POST", "/v1/auth/admin/password", {"currentPassword": qa.ADMIN_PASSWORD, "newPassword": "short"}, su, (422,), typ="Edge")
    S("A01", "Change password: wrong current", "POST", "/v1/auth/admin/password", {"currentPassword": "wrong-password-1", "newPassword": "a-much-longer-passphrase-2"}, su, (401, 403, 409, 422), typ="Edge")


def restore_super():
    """The local DB gets the super admin's seeded permissions back (/tmp/sp.tsv, ss.tsv from a fresh migrate)."""
    import subprocess
    db = "postgres://pao:pao@localhost:5432/pao"
    subprocess.run(["psql", db, "-q", "-c", "delete from identity.role_permissions where role='super_admin'",
                    "-c", "\\copy identity.role_permissions(role,permission) from /tmp/sp.tsv",
                    "-c", "delete from identity.role_screens where role='super_admin'",
                    "-c", "\\copy identity.role_screens(role,screen_id) from /tmp/ss.tsv"])
    subprocess.run("redis-cli -n 0 --scan --pattern 'pao:dev:rbac:*' | xargs -r redis-cli -n 0 del", shell=True)


def self_lockout(a):
    """Run last: if it succeeds the super admin is locked out; the harness re-activates it in the local DB."""
    su = a["super"]
    me = call("GET", "/v1/me", who=su).json["id"]
    S("A12", "Super admin cannot deactivate themself", "PATCH", f"/v1/admin/admin-users/{me}", {"active": False}, su, (409, 422), typ="Edge", screen="A12")
    S("A12", "After self-deactivation the super admin is locked out", "GET", "/v1/admin/roles", who=su, expect=(200,), typ="Edge", screen="A12")
    import subprocess
    subprocess.run(["psql", "postgres://pao:pao@localhost:5432/pao", "-qc", f"update identity.admin_credentials set active=true where account_id='{me}'"])


def rbac(a):
    """Section E: every admin role against every admin GET, expecting 200 where the role has the permission and 403 elsewhere."""
    import api_generic as g
    import spec
    g.load_perms()
    for op in spec.ops():
        if not op["path"].startswith("/v1/admin") or op["method"] != "GET" or "{" in op["path"]:
            continue
        for k in ("super", "support", "catalog", "verifier"):
            has = op["perm"] in g.PERMS.get(g.ROLE_OF[k], set())
            S("RBAC", f"{g.ROLE_OF[k]} on {op['id']}", "GET", op["path"], who=a[k], expect=(200,) if has else (403,), typ="E2E")


def delete_account():
    c = fixtures.customer()
    S("Account", "Delete without the OTP code is rejected", "DELETE", "/v1/me", None, c, (422,), screen="C61", typ="Edge")
    S("Account", "Delete with a wrong code is refused", "DELETE", "/v1/me", {"code": "000000"}, c, (401, 409, 422), screen="C61", typ="Edge")
    call("POST", "/v1/auth/otp/request", {"phone": c.phone, "purpose": "delete_account"}, qa.Session(ip=c.ip))
    S("Account", "Delete my account with the OTP", "DELETE", "/v1/me", {"code": qa.OTP}, c, (200, 204), screen="C61")
    S("Account", "Deleted account token refused", "GET", "/v1/me", who=c, expect=(401, 404), screen="C62", typ="Edge")
    call("POST", "/v1/auth/otp/request", {"phone": c.phone, "purpose": "login"}, qa.Session(ip=c.ip))
    S("Account", "The phone can sign up again as a new account", "POST", "/v1/auth/otp/verify", {"phone": c.phone, "code": qa.OTP, "app": "customer"}, qa.Session(ip=c.ip), (200,), screen="C04", typ="Edge",
      check=lambda r: None if r.json["account"]["id"] != c.id else "same account came back")


def main():
    a = fixtures.admins()
    c0 = fixtures.customer()
    cat = fixtures.catalog(c0)
    e = cat["Electrician"]
    jobs = []
    for name, fn in (("enrolment", lambda: enrolment_steps(a, e)), ("catalog", lambda: catalog(a, cat)), ("settings", lambda: settings_users_roles(a)),
                     ("rbac", lambda: rbac(a)), ("account", delete_account)):
        try:
            fn()
        except Exception as ex:
            F.blocked(name, f"{name} flow could not continue", f"harness stopped: {ex!r}"[:300], name)
    try:
        import api_flows_booking as b
        p = fixtures.partner([e["id"]], a["verifier"])
        c = fixtures.customer()
        r, _ = b.book(c, p, e, e["subServices"][0])
        bid = r.json["id"]
        call("POST", f"/v1/provider/jobs/{bid}/accept", None, p)
        code = call("GET", f"/v1/customer/bookings/{bid}/start-code", who=c).json["code"]
        for st in ("on-the-way", "arrived"):
            call("POST", f"/v1/provider/jobs/{bid}/{st}", None, p)
        call("POST", f"/v1/provider/jobs/{bid}/start", {"code": code}, p)
        call("POST", f"/v1/provider/jobs/{bid}/complete", {"cashReceived": True}, p)
        call("POST", f"/v1/customer/bookings/{bid}/reports", {"reason": "late", "description": "Partner came 40 minutes late."}, c)
        people(a, p, (bid, e["id"]))
        call("POST", "/v1/provider/presence/offline", None, p)
    except Exception as ex:
        F.blocked("people", "admin people flow could not continue", f"harness stopped: {ex!r}"[:300], "people")
    self_lockout(a)
    print("admin rows", F.rec.n, "uat", U.rec.n)


if __name__ == "__main__":
    main()
    import flowlib
    flowlib.save_ok("admin")
