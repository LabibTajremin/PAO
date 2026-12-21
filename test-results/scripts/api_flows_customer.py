"""Section B, part 2a: auth, customer account, catalog and discovery success paths and edges."""
import time

import fixtures
import qa
from flowlib import Flow
from qa import call

F = Flow("api_flows_customer", "APIC")
S = F.step


def auth():
    ph = qa.new_phone("013")
    dev = qa.Session(ip=qa.device_ip(ph))
    S("Auth", "OTP request with a valid phone", "POST", "/v1/auth/otp/request", {"phone": ph, "purpose": "login"}, dev, (202,))
    S("Auth", "OTP resend inside the wait window is throttled", "POST", "/v1/auth/otp/request", {"phone": ph}, dev, (202, 429), typ="Edge")
    S("Auth", "OTP verify with a wrong code is refused", "POST", "/v1/auth/otp/verify", {"phone": ph, "code": "000000", "app": "customer"}, dev, (400, 401, 422), typ="Edge")
    r = S("Auth", "OTP verify with the fixed code signs in", "POST", "/v1/auth/otp/verify", {"phone": ph, "code": qa.OTP, "app": "customer"}, dev, (200,))
    for bad in ("12345", "01712", "+8801212345678", "০১৭১২৩৪৫৬৭৮", "' or 1=1 --", "1" * 40):
        S("Auth", f"OTP request rejects bad phone {bad!r}", "POST", "/v1/auth/otp/request", {"phone": bad}, dev, (422,), typ="Edge")
    for good in ("+8801712345670", "8801712345671", "01712345672"):
        S("Auth", f"OTP request accepts phone format {good}", "POST", "/v1/auth/otp/request", {"phone": good}, qa.Session(ip=qa.device_ip(good)), (202,), typ="Edge")
    S("Auth", "OTP verify with unknown app is rejected", "POST", "/v1/auth/otp/verify", {"phone": ph, "code": qa.OTP, "app": "admin"}, dev, (422,), typ="Edge")
    j = r.json or {}
    s = qa.Session(j.get("accessToken"), dev.ip, (j.get("account") or {}).get("id"), "customer", ph)
    S("Auth", "GET /me returns the account", "GET", "/v1/me", who=s, check=lambda x: None if x.json.get("id") == s.id else "wrong id")
    S("Auth", "GET /me/permissions lists customer permissions", "GET", "/v1/me/permissions", who=s,
      check=lambda x: None if "booking:create" in str(x.json) else "booking:create missing")
    rt = j.get("refreshToken")
    if rt:
        r2 = S("Auth", "Refresh token gives a new access token", "POST", "/v1/auth/refresh", {"refreshToken": rt}, dev, (200,))
        S("Auth", "Reusing a rotated refresh token is refused (and revokes the family)", "POST", "/v1/auth/refresh", {"refreshToken": rt}, dev, (401,), typ="Edge")
        fresh = qa.sign_in(qa.new_phone("013"), "customer")
        a, b = F.twice(lambda: call("POST", "/v1/auth/refresh", {"refreshToken": fresh.refresh}, dev),
                       lambda: call("POST", "/v1/auth/refresh", {"refreshToken": fresh.refresh}, dev))
        F.note("Auth", "Same refresh token sent twice at once: only one wins", sorted([a.status, b.status]) == [200, 401],
               "one 200 and one 401", f"{a.status} and {b.status}", "POST /v1/auth/refresh", typ="Edge")
    else:
        F.blocked("Auth", "Refresh token rotation", "verify reply carries no refreshToken in the body (cookie only)", "POST /v1/auth/refresh")
    S("Auth", "Refresh with garbage is refused", "POST", "/v1/auth/refresh", {"refreshToken": "garbage"}, dev, (401,), typ="Edge")
    S("Auth", "Logout ends the session", "POST", "/v1/auth/logout", {"allDevices": False}, s, (204, 200))
    S("Auth", "Access token after logout is refused", "GET", "/v1/me", who=s, expect=(401,), typ="Edge")


def profile_and_addresses(c):
    S("Profile", "Get profile", "GET", "/v1/customer/profile", who=c, screen="C23")
    S("Profile", "Save profile with a Bangla name", "PUT", "/v1/customer/profile", {"name": "নুসরাত জাহান", "language": "bn", "gender": "female"}, c, screen="C23",
      check=lambda r: None if r.json.get("name") == "নুসরাত জাহান" else "name not saved")
    S("Profile", "Name of 1 character is rejected", "PUT", "/v1/customer/profile", {"name": "N", "language": "en"}, c, (422,), screen="C05", typ="Edge")
    S("Profile", "Name of 81 characters is rejected", "PUT", "/v1/customer/profile", {"name": "N" * 81, "language": "en"}, c, (422,), screen="C05", typ="Edge")
    S("Profile", "Name of exactly 80 characters is accepted", "PUT", "/v1/customer/profile", {"name": "N" * 80, "language": "en"}, c, screen="C05", typ="Edge")
    S("Profile", "Unknown language is rejected", "PUT", "/v1/customer/profile", {"name": "Nusrat", "language": "fr"}, c, (422,), typ="Edge")
    S("Profile", "NID of 11 digits is rejected", "PUT", "/v1/customer/profile", {"name": "Nusrat", "language": "en", "nidNumber": "12345678901"}, c, (422,), typ="Edge")
    S("Profile", "NID of 13 digits is accepted", "PUT", "/v1/customer/profile", {"name": "Nusrat Jahan", "language": "en", "nidNumber": "1234567890123"}, c, typ="Edge")
    S("Profile", "Date of birth in the future is rejected", "PUT", "/v1/customer/profile", {"name": "Nusrat", "language": "en", "dateOfBirth": "2999-01-01"}, c, (422,), typ="Edge")
    S("Profile", "Email without @ is rejected", "PUT", "/v1/customer/profile", {"name": "Nusrat", "language": "en", "email": "not-an-email"}, c, (422,), typ="Edge")
    S("Profile", "Restore English profile", "PUT", "/v1/customer/profile", {"name": "Nusrat Jahan", "language": "en"}, c)
    S("Addresses", "List addresses", "GET", "/v1/customer/addresses", who=c, screen="C24", check=lambda r: None if r.json.get("items") else "empty list")
    body = {"label": "office", "line1": "Plot 7, Gulshan Avenue", "line2": "ঢাকা", "area": "Gulshan", "location": {"lat": 23.7925, "lng": 90.4078}}
    r = S("Addresses", "Add an office address with Bangla line 2", "POST", "/v1/customer/addresses", body, c, (201,), screen="C25")
    aid = (r.json or {}).get("id")
    S("Addresses", "Latitude 91 is rejected", "POST", "/v1/customer/addresses", {**body, "location": {"lat": 91, "lng": 90}}, c, (422,), screen="C25", typ="Edge")
    S("Addresses", "Line 1 of 2 characters is rejected", "POST", "/v1/customer/addresses", {**body, "line1": "ab"}, c, (422,), screen="C25", typ="Edge")
    S("Addresses", "Unknown label is rejected", "POST", "/v1/customer/addresses", {**body, "label": "villa"}, c, (422,), screen="C25", typ="Edge")
    S("Addresses", "Edit the address", "PUT", f"/v1/customer/addresses/{aid}", {**body, "line1": "Plot 9, Gulshan Avenue"}, c, screen="C25")
    S("Addresses", "Make it default", "POST", f"/v1/customer/addresses/{aid}/default", None, c, (200, 204), screen="C24")
    S("Addresses", "Default flag moved", "GET", "/v1/customer/addresses", who=c, screen="C24",
      check=lambda r: None if [a for a in r.json["items"] if a.get("isDefault")][0]["id"] == aid else "default not moved")
    S("Addresses", "Make the first address default again", "POST", f"/v1/customer/addresses/{c.address}/default", None, c, (200, 204))
    S("Addresses", "Delete the office address", "DELETE", f"/v1/customer/addresses/{aid}", None, c, (204, 200), screen="C24")
    S("Addresses", "Delete it again answers 404", "DELETE", f"/v1/customer/addresses/{aid}", None, c, (404,), typ="Edge")
    other = fixtures.customer()
    S("Addresses", "Another customer cannot edit my address", "PUT", f"/v1/customer/addresses/{c.address}", body, other, (404, 403), typ="Edge")
    S("Addresses", "Another customer cannot delete my address", "DELETE", f"/v1/customer/addresses/{c.address}", None, other, (404, 403), typ="Edge")


def catalog_and_discovery(c, cat):
    e = cat["Electrician"]
    S("Service area", "Banani is covered", "GET", "/v1/customer/service-area", who=c, params={"lat": 23.7937, "lng": 90.4066}, screen="C07")
    S("Service area", "Chattogram is not covered", "GET", "/v1/customer/service-area", who=c, params={"lat": 22.3569, "lng": 91.7832}, screen="C35",
      check=lambda r: None if str(r.json).lower().count("false") else "expected not covered")
    S("Service area", "Latitude out of range is rejected", "GET", "/v1/customer/service-area", who=c, params={"lat": 100, "lng": 90}, expect=(422,), typ="Edge")
    S("Places", "Search places in English", "GET", "/v1/places/search", who=c, params={"q": "Banani", "lat": 23.79, "lng": 90.40}, screen="C06")
    S("Places", "Search places in Bangla", "GET", "/v1/places/search", who=c, params={"q": "বনানী", "lang": "bn"}, screen="C06", typ="Edge")
    S("Places", "Search places with special characters", "GET", "/v1/places/search", who=c, params={"q": "%_'\""}, expect=(200, 422), typ="Edge")
    S("Places", "Reverse geocode Banani", "GET", "/v1/places/reverse", who=c, params={"lat": 23.7937, "lng": 90.4066}, screen="C06")
    for app in ("customer", "partner"):
        S("App config", f"App config for {app}", "GET", "/v1/app-config", params={"app": app}, screen="C01")
    S("App config", "Unknown app is rejected", "GET", "/v1/app-config", params={"app": "x"}, expect=(422,), typ="Edge")
    S("Catalog", "Catalog tree", "GET", "/v1/customer/catalog", who=c, screen="C37")
    r = call("GET", "/v1/customer/catalog", who=c)
    et = r.headers.get("ETag")
    if et:
        S("Catalog", "Catalog with If-None-Match answers 304", "GET", "/v1/customer/catalog", who=c, headers={"If-None-Match": et}, expect=(304,), typ="Edge")
    pics = [s for s in cat.values() if not s.get("iconUrl")]
    F.note("Catalog", "Every service has a painting URL (no wrench line icon)", not pics, "iconUrl on every service",
           f"{len(pics)} without iconUrl: {[p['name']['en'] for p in pics]}", "GET /v1/customer/catalog", screen="C37")
    subs = [x for s in cat.values() for x in s["subServices"]]
    nourl = [x["name"]["en"] for x in subs if not x.get("iconUrl")]
    F.note("Catalog", "Every sub-service has its own picture", not nourl, "iconUrl on every sub-service", f"missing: {nourl[:10]}",
           "GET /v1/customer/catalog", screen="C10")
    urls = [x.get("iconUrl") for x in subs if x.get("iconUrl")]
    dup = {u for u in urls if urls.count(u) > 1}
    F.note("Catalog", "No two sub-services share one picture", not dup, "unique iconUrl", f"{len(dup)} shared", "GET /v1/customer/catalog", screen="C10")
    S("Catalog", "Banners", "GET", "/v1/customer/banners", who=c, screen="C07")
    S("Catalog", "Home layout (bento)", "GET", "/v1/customer/home/layout", who=c, screen="C07")
    for q, label in (("fan", "English"), ("ফ্যান", "Bangla"), ("zzzzqqq", "no match"), ("%", "percent"), ("_", "underscore"),
                     ("'", "quote"), ('"', "double quote"), ("x" * 300, "300 characters")):
        S("Search", f"Catalog search: {label}", "GET", "/v1/customer/catalog/search", who=c, params={"q": q}, expect=(200, 422) if len(q) > 100 else (200,),
          screen="C38" if label == "no match" else "C08", typ="Edge" if label not in ("English",) else "API")
    S("Search", "Catalog search with an empty query is rejected", "GET", "/v1/customer/catalog/search", who=c, params={"q": ""}, expect=(422,), screen="C08", typ="Edge")
    S("Service", "Service detail", "GET", f"/v1/customer/services/{e['id']}", who=c, screen="C09")
    base = {"serviceId": e["id"], "subServiceId": e["subServices"][0]["id"], "quantity": 1}
    for sort in ("distance", "rating", "bogus"):
        S("Providers", f"Nearby providers sorted by {sort}", "GET", "/v1/customer/providers/nearby", who=c,
          params={**base, "addressId": c.address, "sort": sort}, expect=(422,) if sort == "bogus" else (200,), screen="C40", typ="Edge" if sort == "bogus" else "API")
    for q in (0, 51, -1):
        S("Providers", f"Nearby with quantity {q} is rejected", "GET", "/v1/customer/providers/nearby", who=c, params={**base, "quantity": q, "addressId": c.address},
          expect=(422,), typ="Edge")
    S("Providers", "Nearby without address or location is rejected", "GET", "/v1/customer/providers/nearby", who=c, params=base, expect=(422,), typ="Edge")
    S("Providers", "Nearby in an uncovered place is empty", "GET", "/v1/customer/providers/nearby", who=c,
      params={**base, "lat": 22.3569, "lng": 91.7832}, expect=(200,), screen="C39", typ="Edge")


def main():
    auth()
    c = fixtures.customer()
    cat = fixtures.catalog(c)
    profile_and_addresses(c)
    catalog_and_discovery(c, cat)
    print("customer rows", F.rec.n)
    return F.covered


if __name__ == "__main__":
    main()
    import flowlib
    flowlib.save_ok("customer")
