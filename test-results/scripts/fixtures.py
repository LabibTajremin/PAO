"""Actors for the API and UAT runs: customers, approved online partners and every admin role."""
import time

import qa
from qa import call

BANANI = {"lat": 23.7937, "lng": 90.4066}
ITEMS = ["nid", "selfie", "police_clearance", "address", "emergency_contact", "service_area", "code_of_conduct"]
ADMINS = ["super@pao.bd", "support@pao.bd", "catalog@pao.bd", "verifier@pao.bd"]


def catalog(c):
    out = {}
    for cat in call("GET", "/v1/customer/catalog", who=c).json["categories"]:
        for s in cat["services"]:
            out[s["name"]["en"]] = s
    return out


def customer(phone=None, name="Nusrat Jahan"):
    c = qa.sign_in(phone or qa.new_phone("017"), "customer")
    r = call("PUT", "/v1/customer/profile", {"name": name, "language": "en"}, c)
    assert r.status == 200, r.short()
    home = {"label": "home", "line1": "House 12, Road 5, Banani", "location": {"lat": 23.794, "lng": 90.407}, "isDefault": True}
    r = call("POST", "/v1/customer/addresses", home, c)
    assert r.status == 201, r.short()
    c.address = r.json["id"]
    return c


def enrol(phone, service_ids, police=None):
    p = qa.sign_in(phone, "partner")
    contact = "019" + phone[-8:]
    steps = [
        ("personal", {"fullName": "Rahim Uddin", "dateOfBirth": "1990-04-12", "gender": "male",
                      "presentAddress": "House 12, Banani", "permanentAddress": "Cumilla Sadar"}),
        ("services", {"serviceIds": service_ids, "experienceYears": 8}),
        ("area", {"homeBase": BANANI, "workingRadiusM": 8000}),
        ("code-of-conduct", {"version": "2026-10", "accepted": True}),
        ("emergency-contact", {"name": "Karim Uddin", "relation": "Brother", "phone": contact}),
        ("nid", {"nidNumber": "1" + phone[-9:], "frontMediaId": qa.upload(p, "provider", "nid_front"),
                 "backMediaId": qa.upload(p, "provider", "nid_back")}),
        ("selfie", {"mediaId": qa.upload(p, "provider", "selfie")}),
        ("police-clearance", {"mediaId": qa.upload(p, "provider", "police_clearance"),
                              "issueDate": police or time.strftime("%Y-%m-%d", time.gmtime(time.time() - 30 * 86400))}),
    ]
    for step, body in steps:
        r = call("PUT", f"/v1/provider/enrolment/{step}", body, p)
        assert r.status == 200, f"{step}: {r.short()}"
    r = call("POST", "/v1/provider/enrolment/emergency-contact/verify", {"code": qa.OTP}, p)
    assert r.status == 200, r.short()
    r = call("POST", "/v1/provider/enrolment/submit", None, p)
    assert r.status == 200, r.short()
    return p


def approve(p, verifier):
    for _ in range(40):
        st = call("GET", f"/v1/admin/verifications/{p.id}", who=verifier)
        if st.status == 200:
            pending = {i["type"] for i in st.json["items"] if i["status"] == "pending"}
            if set(ITEMS) <= pending:
                break
        time.sleep(0.5)
    for item in ITEMS:
        r = call("POST", f"/v1/admin/verifications/{p.id}/items/{item}/approve", None, verifier)
        assert r.status == 200, f"approve {item}: {r.short()}"


def online(p):
    for _ in range(40):
        r = call("POST", "/v1/provider/presence/online", {"location": BANANI}, p)
        if r.status == 200:
            return r
        time.sleep(0.5)
    raise RuntimeError(f"online: {r.short()}")


def partner(service_ids, verifier, phone=None):
    p = enrol(phone or qa.new_phone("018"), service_ids)
    approve(p, verifier)
    call("PUT", "/v1/provider/device-token", {"token": f"qa-push-{p.phone}-{time.time()}", "platform": "android"}, p)
    online(p)
    return p


def admins():
    return {e.split("@")[0]: qa.admin(e) for e in ADMINS}
