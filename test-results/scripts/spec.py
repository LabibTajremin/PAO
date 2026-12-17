"""The bundled OpenAPI document: operations, example bodies and response validation."""
import copy
import os
import random
import string
import uuid

import yaml
from jsonschema import Draft202012Validator

from qa import ROOT

SPEC_PATH = os.path.join(ROOT, "Backend", "src", "PAO.Core", "Spec", "openapi.gen.yaml")
SPEC = yaml.safe_load(open(SPEC_PATH, encoding="utf-8"))
SCHEMAS = SPEC["components"]["schemas"]
PARAMS = SPEC["components"]["parameters"]
METHODS = ("get", "post", "put", "patch", "delete")


def ops():
    out = []
    for path, item in SPEC["paths"].items():
        for m, o in item.items():
            if m not in METHODS:
                continue
            prms = [resolve(p) for p in item.get("parameters", []) + o.get("parameters", [])]
            body = None
            rb = o.get("requestBody")
            if rb:
                body = rb["content"].get("application/json", {}).get("schema")
            out.append({"path": path, "method": m.upper(), "id": o.get("operationId"), "perm": o.get("x-permission"),
                        "public": o.get("x-permission") == "public", "params": prms, "body": body,
                        "body_required": bool(rb and rb.get("required", True)), "responses": o.get("responses", {}),
                        "summary": o.get("summary", "")})
    return out


def resolve(node):
    seen = 0
    while isinstance(node, dict) and "$ref" in node and seen < 20:
        parts = node["$ref"].lstrip("#/").split("/")
        cur = SPEC
        for p in parts:
            cur = cur[p]
        extra = {k: v for k, v in node.items() if k != "$ref"}
        node = {**cur, **extra} if extra else cur
        seen += 1
    return node


def deep(schema, depth=0):
    """Resolves refs and allOf into one plain schema (enough for example bodies)."""
    s = resolve(schema)
    if depth > 8 or not isinstance(s, dict):
        return s
    if "allOf" in s:
        merged = {"type": "object", "properties": {}, "required": []}
        for part in s["allOf"]:
            p = deep(part, depth + 1)
            merged["properties"].update(p.get("properties", {}))
            merged["required"] += p.get("required", [])
        return merged
    return s


def stype(s):
    t = s.get("type")
    if isinstance(t, list):
        t = next((x for x in t if x != "null"), None)
    if not t and "properties" in s:
        t = "object"
    return t


def example(schema, ids=None, depth=0):
    """A valid value for the schema; uuid fields take ids[name] when given."""
    ids = ids or {}
    s = deep(schema)
    if "oneOf" in s or "anyOf" in s:
        return example((s.get("oneOf") or s.get("anyOf"))[0], ids, depth + 1)
    if "example" in s and stype(s) not in ("object", "array"):
        return s["example"]
    if "enum" in s:
        return s["enum"][0]
    t = stype(s)
    if t == "object":
        out = {}
        for k, v in s.get("properties", {}).items():
            if k in s.get("required", []) or depth == 0:
                vv = deep(v)
                if vv.get("format") == "uuid" and k not in ids and k not in s.get("required", []):
                    continue
                out[k] = ids[k] if k in ids else example(v, ids, depth + 1)
        return out
    if t == "array":
        return [example(s.get("items", {}), ids, depth + 1)]
    if t == "integer":
        lo = s.get("minimum", 1)
        return max(lo, min(s.get("maximum", lo), lo))
    if t == "number":
        return s.get("minimum", 1)
    if t == "boolean":
        return True
    if t == "string":
        f = s.get("format")
        if f == "uuid":
            return str(uuid.uuid4())
        if f == "date":
            return "2027-01-15"
        if f == "date-time":
            return "2027-01-15T10:00:00Z"
        if f in ("uri", "url"):
            return "https://example.com/x.png"
        if f == "email":
            return "qa@example.com"
        n = max(s.get("minLength", 1), 3)
        return ("qa" + "x" * n)[: max(n, min(s.get("maxLength", n), n))]
    return None


def string_fields(schema):
    s = deep(schema)
    out = []
    for k, v in s.get("properties", {}).items():
        v = deep(v)
        if stype(v) == "string" and "enum" not in v and not v.get("format") and not v.get("pattern"):
            out.append((k, v))
    return out


def number_fields(schema):
    s = deep(schema)
    out = []
    for k, v in s.get("properties", {}).items():
        v = deep(v)
        if stype(v) in ("integer", "number") and ("minimum" in v or "maximum" in v):
            out.append((k, v))
    return out


def validate(status, body, op):
    """Checks a JSON reply against the documented response schema; returns an error or ''."""
    resp = op["responses"].get(str(status)) or op["responses"].get("default")
    if resp is None:
        return f"status {status} not documented for {op['id']}"
    resp = resolve(resp)
    sch = resp.get("content", {}).get("application/json", {}).get("schema")
    if sch is None or body is None:
        return ""
    root = {"$schema": "https://json-schema.org/draft/2020-12/schema", "components": SPEC["components"], **sch}
    errs = sorted(Draft202012Validator(root).iter_errors(body), key=lambda e: e.path)
    if not errs:
        return ""
    e = errs[0]
    return f"schema: {'/'.join(map(str, e.path))}: {e.message[:160]}"


def rand_text(n, alphabet=string.ascii_letters):
    return "".join(random.choice(alphabet) for _ in range(n))
