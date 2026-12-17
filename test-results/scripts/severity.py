"""Severity, failure reason and suggested fix area for a failed row.

Severity: Critical = locks people out or breaks security for everyone; High = a main flow
or a security control is broken, or a 5xx; Medium = wrong result a user notices or a
rule not enforced; Low = contract/spec drift, wording, cosmetic.
"""
import re

RULES = [  # (pattern on test case/actual/path, severity, reason, fix area)
    (r"Changing super_admin role", "Critical", "The super_admin role's permissions can be replaced through the API; one call removes the super admin's own access",
     "Backend Identity area: roles command (refuse edits to super_admin) + Backend/api/openapi.yaml 409/422"),
    (r"deactivate themself|self-deactivation", "Critical", "A super admin can deactivate their own account and is locked out; if they are the last super admin nobody can administer PAO",
     "Backend Identity area: admin-users update (refuse self-deactivation / last active super admin)"),
    (r"SVG with a script", "High", "An SVG containing <script> is accepted as a catalog icon and served from the public bucket (stored XSS risk)",
     "Backend Catalog area: icon upload validation (sanitise or reject active SVG content); media content-type rules"),
    (r"Time 25:00", "High", "An impossible time in the delivery window crashes the request with 500 instead of a 422",
     "Backend Subscriptions (scheduled delivery) create validator: parse HH:mm safely"),
    (r"Provider detail page fails|row opens its detail screen.*providers|/providers row link", "High",
     "Admin provider detail shows 'Something went wrong' for providers with bookings: recentBookings items lack serviceId the generated client requires",
     "Backend admin provider detail mapping (recentBookings.serviceId) or openapi.yaml; Frontend/apps/admin/lib/features/providers"),
    (r"refresh token sent twice", "Medium", "Two concurrent refreshes with the same refresh token both succeed; rotation should let only one win",
     "Backend Identity area: RefreshTokenCommand (atomic rotate / reuse detection)"),
    (r"rates the instant|Customer rates", "Medium", "Rating right after completion is refused (409) until the background worker catches up a few seconds later",
     "Backend Ratings: create the reviewable synchronously on completion, or let the app retry"),
    (r"Result without checklist", "Medium", "A Level 2 result is accepted with an empty skill checklist", "Backend Level2 area: result validator"),
    (r"Record pass", "Low", "Follow-on of the empty-checklist acceptance: the session already had a result", "Backend Level2 area (same fix as above)"),
    (r"Expired date", "Medium", "A licence that expired in 2020 is accepted", "Backend Licences area: expiry must be in the future"),
    (r"Send time in the past", "Medium", "A campaign scheduled in the past is accepted", "Backend Campaigns area: sendAt validator"),
    (r"Chattogram|not covered", "Medium", "Every location counts as covered: the seed has no launch area, so the 'area not covered' state (C35) can never show",
     "Backend seed (launch areas) / service-area query"),
    (r"Reverse geocode", "Medium", "Reverse geocoding the Banani centre returns 404", "Backend Places area: reverse lookup radius / data"),
    (r"ledger", "Medium", "An unknown provider's ledger returns 200 with made-up figures instead of 404", "Backend Billing area: ledger query must check the provider exists"),
    (r"Unknown ID answers 404.*(review|reviews)|reviews", "Low", "Unknown ID gets 200/409 instead of 404", "Backend Ratings area: check the booking/provider exists first"),
    (r"Unknown ID answers 404", "Low", "Unknown ID answers 409 ITEM_NOT_PENDING (or 200) instead of 404", "Backend Verification area: load the provider/item first, 404 when missing"),
    (r"level=3|level=-1", "Low", "Out-of-range level filter is accepted (200, empty) instead of 422", "Backend admin providers list query validation"),
    (r"campaign|inbox within", "Medium", "Campaign message did not reach the customer's inbox in time", "Backend Campaigns delivery job"),
]
SCHEMA = re.compile(r"schema: ([\w/]+): None is not of type|is a required property|is not one of")
UNDOC = re.compile(r"not documented")


def _text(r):
    return " ".join([r.get("Test case", ""), r.get("Actual", ""), r.get("Path", ""), r.get("Feature", "")])


def _area_fix(r):
    p = r.get("Path", "")
    m = re.search(r"/v1/(admin|customer|provider|auth|places|me)/?([\w-]*)", p)
    if m:
        return f"Backend {m.group(1)}/{m.group(2)} endpoint + Backend/api/openapi.yaml"
    m = re.search(r"route (/[\w/-]+)", p)
    if m:
        seg = m.group(1).strip("/").split("/")[0] or "app"
        return f"Frontend/apps/admin/lib/features/{seg.replace('-', '_')}"
    return p or "see Path"


def classify(r):
    if r.get("_severity"):
        return r["_severity"], r.get("Path", "")
    t = _text(r)
    for pat, sev, _, fix in RULES:
        if re.search(pat, t, re.I):
            return sev, fix
    a = r.get("Actual", "")
    if re.search(r"\b5\d\d\b", a.split("|")[0]) or "HTTP 5" in a:
        return "High", _area_fix(r)
    if SCHEMA.search(a):
        return "Low", "Backend/api/openapi.yaml: mark the field nullable / add the error code, or fill it in the response (generated clients reject it)"
    if UNDOC.search(a):
        return "Low", "Backend/api/openapi.yaml: document the status this endpoint returns"
    if r.get("Area") == "Admin":
        if "RBAC" in r.get("Feature", "") or "refused" in r.get("Test case", ""):
            return "High", "Frontend/apps/admin/lib/app/router.dart + nav.dart (role screens) and backend permission"
        if "translated" in r.get("Test case", ""):
            return "Low", "Frontend/apps/admin/lib/l10n/admin_bn.arb"
        return "Medium", _area_fix(r)
    if r.get("Area") == "Design" or r.get("Type") == "Design":
        return "Low", _area_fix(r)
    return "Medium", _area_fix(r)


def reason(r):
    t = _text(r)
    for pat, _, why, _ in RULES:
        if re.search(pat, t, re.I):
            return why
    a = r.get("Actual", "")
    m = SCHEMA.search(a)
    if m:
        return f"Response does not match openapi.yaml: {a.split('|')[0].strip()[:200]}"
    if UNDOC.search(a):
        return "Endpoint returns a status code the contract does not list"
    return f"{r.get('Test case', '')}: expected {r.get('Expected', '')[:120]}, got {a[:160]}"
