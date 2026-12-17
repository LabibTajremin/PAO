"""Section B, part 1: the checks every operation of the spec gets.

401 without a token, 403 with a role that lacks the permission, 404 for unknown IDs, 422 for
empty and out-of-range bodies, malformed IDs, page-size and cursor edges, long, Bangla and
special-character text. Success cases with real data live in api_flows.py.
"""
import json
import re
import uuid

import fixtures
import qa
import spec
from qa import call

rec = qa.Recorder("api_generic", "API")
PERMS = {}
TOKENS = {}


def load_perms():
    import subprocess
    out = subprocess.run(["psql", "postgres://pao:pao@localhost:5432/pao", "-Atc",
                          "select role, permission from identity.role_permissions"], capture_output=True, text=True).stdout
    for line in out.splitlines():
        r, p = line.split("|")
        PERMS.setdefault(r, set()).add(p)


ROLE_OF = {"customer": "customer", "provider": "provider", "super": "super_admin", "support": "support_agent",
           "catalog": "catalog_manager", "verifier": "verifier"}


def holder(perm):
    """A token whose role has the permission, preferring the narrowest role."""
    if perm in (None, "public", "authenticated"):
        return "customer"
    for k in ("customer", "provider", "verifier", "catalog", "support", "super"):
        if perm in PERMS.get(ROLE_OF[k], set()):
            return k
    return "super"


def lackers(perm):
    if perm in (None, "public", "authenticated"):
        return []
    return [k for k in ROLE_OF if perm not in PERMS.get(ROLE_OF[k], set())]


def fill(path, ids=None):
    ids = ids or {}

    def sub(m):
        name = m.group(1)
        if name in ids:
            return ids[name]
        if name == "date":
            return "2027-01-15"
        if name == "app":
            return "customer"
        if name in ("itemType",):
            return "nid"
        if name in ("slotKey",):
            return "qa.unknown.slot"
        if name in ("key",):
            return "qa_unknown_setting"
        if name in ("role",):
            return "qa_no_role"
        return str(uuid.uuid4())
    return re.sub(r"\{(\w+)\}", sub, path)


def row(op, case, typ, data, expected, actual, status, evidence=""):
    rec.add(Area="API", **{"Screen ID": "", "Feature": op["id"], "Test case": case, "Type": typ,
                           "Steps": f"{op['method']} {op['path']} — {case}", "Test data": data[:300],
                           "Expected": expected, "Actual": actual[:300], "Status": status,
                           "Path": f"{op['method']} {op['path']}", "Figma node": "", "Language/Mode/Size": "",
                           "Evidence": evidence})


def check(op, case, typ, data, ok_codes, rep, extra_ok=True, note=""):
    st = "Pass" if rep.status in ok_codes and extra_ok else "Fail"
    actual = rep.short()
    documented = str(rep.status) in op["responses"] or "default" in op["responses"]
    if st == "Pass" and not documented and rep.status not in (401, 403, 429, 400):
        st, actual = "Fail", f"status {rep.status} is not documented in openapi.yaml; " + actual
    row(op, case, typ, data, f"HTTP {'/'.join(map(str, ok_codes))}{note}", actual, st)
    return st


REAL = {}


def body_for(op):
    if not op["body"]:
        return None
    b = spec.example(op["body"], REAL)
    if isinstance(b, dict):
        for k in ("iconUrl", "imageUrl", "sendAt", "scheduledAt", "licenceTypeId", "customerId", "schedule"):
            b.pop(k, None)
    return b


def run_op(op):
    path = fill(op["path"])
    body = body_for(op)
    m = op["method"]
    # 401: no token
    if not op["public"]:
        r = call(m, path, body, qa.ANON)
        check(op, "No token is refused", "API", "no Authorization header", [401], r)
        r = call(m, path, body, qa.Session(token="not-a-jwt"))
        check(op, "Malformed bearer token is refused", "Edge", "Authorization: Bearer not-a-jwt", [401], r)
    # 403: every role that lacks the permission
    for who in lackers(op["perm"]):
        r = call(m, path, body, TOKENS[who])
        check(op, f"Role {ROLE_OF[who]} without {op['perm']} is refused", "API", f"token of {ROLE_OF[who]}", [403], r)
    own = TOKENS[holder(op["perm"])]
    ids_in_path = re.findall(r"\{(\w+)\}", op["path"])
    uuid_ids = [n for n in ids_in_path if n.endswith("Id")]
    # 404: unknown IDs with the right role
    if uuid_ids:
        r = call(m, fill(op["path"]), body, own, params=required_query(op) or None)
        check(op, "Unknown ID answers 404", "API", "random UUIDv4 in " + ",".join(uuid_ids), [404], r)
        r = call(m, fill(op["path"], {n: "not-a-uuid" for n in uuid_ids}), body, own)
        check(op, "Malformed ID is rejected (not 500)", "Edge", "id=not-a-uuid", [400, 404, 422], r)
    # 422: bodies
    if op["body"] and m in ("POST", "PUT", "PATCH"):
        b = spec.deep(op["body"])
        if b.get("required"):
            r = call(m, path, {}, own)
            check(op, "Empty JSON body is rejected", "API", "{}", [422], r)
        r = call(m, path, None, own, headers={"Content-Type": "application/json"}, raw="{not json")
        check(op, "Malformed JSON is rejected (not 500)", "Edge", "{not json", [400, 422], r)
        for k, v in spec.string_fields(op["body"])[:3]:
            if "maxLength" in v and isinstance(body, dict):
                bb = dict(body)
                bb[k] = "x" * (v["maxLength"] + 1)
                r = call(m, path, bb, own)
                check(op, f"{k} longer than {v['maxLength']} is rejected", "Edge", f"{k}=x*{v['maxLength'] + 1}",
                      [404, 422] if uuid_ids else [422], r)
        for k, v in spec.number_fields(op["body"])[:3]:
            if not isinstance(body, dict):
                break
            if "minimum" in v:
                bb = dict(body)
                bb[k] = v["minimum"] - 1
                r = call(m, path, bb, own)
                check(op, f"{k} below minimum {v['minimum']} is rejected", "Edge", f"{k}={v['minimum'] - 1}",
                      [404, 422] if uuid_ids else [422], r)
                bb[k] = -999999
                r = call(m, path, bb, own)
                check(op, f"{k} negative is rejected", "Edge", f"{k}=-999999", [404, 422] if uuid_ids else [422], r)
            if "maximum" in v:
                bb = dict(body)
                bb[k] = v["maximum"] + 1
                r = call(m, path, bb, own)
                check(op, f"{k} above maximum {v['maximum']} is rejected", "Edge", f"{k}={v['maximum'] + 1}",
                      [404, 422] if uuid_ids else [422], r)
    # pagination and query edges on list operations
    names = {p.get("name") for p in op["params"]}
    if m == "GET" and not uuid_ids:
        q = required_query(op)
        if "limit" in names:
            for lim, codes in ((0, [422]), (-1, [422]), (101, [422]), (100, [200]), (1, [200]), ("abc", [400, 422])):
                r = call(m, path, None, own, params={**q, "limit": lim})
                check(op, f"Page size limit={lim}", "Edge", f"limit={lim}", codes, r)
        if "cursor" in names:
            r = call(m, path, None, own, params={**q, "cursor": "garbage!!"})
            check(op, "Garbage cursor is rejected or ignored (not 500)", "Edge", "cursor=garbage!!", [200, 400, 422], r)
            r = call(m, path, None, own, params={**q, "cursor": "x" * 201})
            check(op, "Cursor longer than 200 is rejected", "Edge", "cursor=x*201", [400, 422], r)
        for qn in ("q", "phone"):
            if qn in names:
                for label, val in (("Bangla text", "ইলেকট্রিশিয়ান"), ("special chars", "%_'\"\\;--"),
                                   ("very long text", "a" * 5000), ("empty", "")):
                    r = call(m, path, None, own, params={**q, qn: val})
                    check(op, f"Search {qn} with {label} does not fail", "Edge", f"{qn}={val[:40]}", [200, 400, 422], r)


def required_query(op):
    q = {}
    for p in op["params"]:
        if p.get("in") == "query" and p.get("required"):
            q[p["name"]] = spec.example(p.get("schema", {}))
    if "lat" in q or any(p.get("name") == "lat" for p in op["params"]):
        q["lat"], q["lng"] = 23.7937, 90.4066
    for k in ("serviceId", "subServiceId"):
        if k in q and k in REAL:
            q[k] = REAL[k]
    return q


def find_category(su, service_id):
    for c in call("GET", "/v1/admin/catalog", who=su).json["categories"]:
        if any(x["id"] == service_id for x in c["services"]):
            return c["id"]


def main():
    load_perms()
    a = fixtures.admins()
    TOKENS.update(a)
    TOKENS["customer"] = fixtures.customer()
    TOKENS["provider"] = qa.sign_in(qa.new_phone("018"), "partner")
    cat = fixtures.catalog(TOKENS["customer"])
    e = cat["Electrician"]
    sup = call("GET", "/v1/me", who=a["support"]).json
    REAL.update({"serviceId": e["id"], "subServiceId": e["subServices"][0]["id"], "categoryId": find_category(a["super"], e["id"]),
                 "assigneeId": (sup.get("account") or sup).get("id") or sup.get("id"), "addressId": TOKENS["customer"].address})
    for op in spec.ops():
        try:
            run_op(op)
        except Exception as e:  # a crash in the harness is a blocked case, not a silent gap
            row(op, "Generic checks", "API", "", "checks run", f"harness error: {e}", "Blocked")
    print("generic rows", rec.n)


if __name__ == "__main__":
    main()
