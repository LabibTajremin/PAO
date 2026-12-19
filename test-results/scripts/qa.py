"""Shared helpers for the QA/UAT run: HTTP client, actors and the test-case recorder.

Every script appends one JSON line per test case to test-results/raw/<suite>.jsonl;
build_report.py turns those lines into the CSV and XLSX reports.
"""
import json
import os
import time
import uuid
import hashlib
import threading

import requests

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
RAW = os.path.join(ROOT, "test-results", "raw")
EVID = os.path.join(ROOT, "test-results", "evidence")
API = os.environ.get("PAO_QA_API", "http://localhost:8080")
OTP = "123456"
os.makedirs(RAW, exist_ok=True)

_lock = threading.Lock()


import re as _re

_SECRET = _re.compile(r'(eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,})|("(?:refreshToken|accessToken|secret|otpauthUrl|token)"\s*:\s*")[^"]*')


def redact(text):
    """Tokens and TOTP keys never reach the reports, even local throwaway ones."""
    if not isinstance(text, str):
        return text
    return _SECRET.sub(lambda m: "<redacted-jwt>" if m.group(1) else m.group(2) + "<redacted>", text)


class Recorder:
    """Writes test cases for one suite; IDs are <prefix>-0001, <prefix>-0002…"""

    def __init__(self, suite, prefix):
        self.path = os.path.join(RAW, f"{suite}.jsonl")
        self.prefix = prefix
        self.n = 0
        open(self.path, "w").close()

    def add(self, **f):
        self.n += 1
        row = {"ID": f"{self.prefix}-{self.n:04d}"}
        row.update({k: redact(v) for k, v in f.items()})
        with _lock, open(self.path, "a", encoding="utf-8") as fh:
            fh.write(json.dumps(row, ensure_ascii=False) + "\n")
        return row


def device_ip(key):
    h = int(hashlib.sha1(key.encode()).hexdigest(), 16)
    return f"198.18.{(h >> 8) & 0xFF}.{h & 0xFF}"


class Session:
    def __init__(self, token=None, ip=None, sid=None, role="anon", phone=None):
        self.token, self.ip, self.id, self.role, self.phone = token, ip, sid, role, phone

    def headers(self, extra=None):
        h = {"Accept": "application/json"}
        if self.token:
            h["Authorization"] = f"Bearer {self.token}"
        if self.ip:
            h["X-Forwarded-For"] = self.ip
        h.update(extra or {})
        return h


ANON = Session()


class Reply:
    def __init__(self, r, ms):
        self.status = r.status_code
        self.text = r.text
        self.ms = ms
        self.headers = r.headers
        try:
            self.json = r.json()
        except ValueError:
            self.json = None

    def short(self, n=220):
        return f"{self.status} {self.text[:n]}".replace("\n", " ")


def call(method, path, body=None, who=ANON, headers=None, params=None, raw=None, timeout=30):
    """Sends one request; 429 answers are retried after the window the API names."""
    url = path if path.startswith("http") else API + path
    for _ in range(6):
        t = time.time()
        r = requests.request(method, url, json=body if raw is None else None, data=raw,
                             headers=who.headers(headers), params=params, timeout=timeout)
        rep = Reply(r, int((time.time() - t) * 1000))
        if rep.status != 429:
            return rep
        time.sleep(min(int(r.headers.get("Retry-After", "5") or 5), 65))
    return rep


def sign_in(phone, app):
    ip = device_ip(phone)
    who = Session(ip=ip)
    r = call("POST", "/v1/auth/otp/request", {"phone": phone, "purpose": "login"}, who)
    if r.status != 202:
        raise RuntimeError(f"otp request {phone}: {r.short()}")
    r = call("POST", "/v1/auth/otp/verify", {"phone": phone, "code": OTP, "app": app}, who)
    if r.status != 200:
        raise RuntimeError(f"otp verify {phone}: {r.short()}")
    j = r.json
    role = "customer" if app == "customer" else "provider"
    s = Session(j["accessToken"], ip, j["account"]["id"], role, phone)
    s.refresh = j.get("refreshToken")
    return s


def totp(secret, at=None):
    import pyotp
    return pyotp.TOTP(secret).at(at or time.time())


_SECRETS_FILE = "/tmp/qa_admin_secrets.json"  # local-only TOTP keys, never in the repo
_ADMIN_SECRETS = json.load(open(_SECRETS_FILE)) if os.path.exists(_SECRETS_FILE) else {}
ADMIN_PASSWORD = os.environ.get("SEED_ADMIN_PASSWORD", "")


def admin(email, password=None):
    """Password + TOTP sign-in; the enrolment secret is kept in memory only."""
    ip = device_ip(email)
    who = Session(ip=ip)
    r = call("POST", "/v1/auth/admin/login", {"email": email, "password": password or ADMIN_PASSWORD}, who)
    if r.status != 200:
        raise RuntimeError(f"admin login {email}: {r.short()}")
    j = r.json
    if j.get("totpEnrolment"):
        _ADMIN_SECRETS[email] = j["totpEnrolment"]["secret"]
        json.dump(_ADMIN_SECRETS, open(_SECRETS_FILE, "w"))
    secret = _ADMIN_SECRETS[email]
    for _ in range(3):
        r = call("POST", "/v1/auth/admin/totp", {"challengeId": j["challengeId"], "code": totp(secret)}, who)
        if r.status == 200:
            break
        time.sleep(31)
    if r.status != 200:
        raise RuntimeError(f"admin totp {email}: {r.short()}")
    t = r.json
    return Session(t["accessToken"], ip, t.get("account", {}).get("id"), "admin:" + email, email)


def new_phone(prefix="017"):
    return prefix + str(uuid.uuid4().int)[:8]


def upload(s, role, purpose, content=b"\xff\xd8\xff\xe0qa-image", ctype="image/jpeg"):
    r = call("POST", f"/v1/{role}/uploads", {"purpose": purpose, "contentType": ctype, "sizeBytes": len(content)}, s)
    if r.status != 201:
        raise RuntimeError(f"upload ticket {purpose}: {r.short()}")
    t = r.json
    put = requests.put(t["uploadUrl"], data=content, headers=t.get("headers") or {}, timeout=30)
    if put.status_code != 200:
        raise RuntimeError(f"upload put {purpose}: {put.status_code} {put.text[:200]}")
    c = call("POST", f"/v1/{role}/uploads/{t['mediaId']}/confirm", None, s)
    if c.status != 200:
        raise RuntimeError(f"upload confirm {purpose}: {c.short()}")
    return t["mediaId"]
