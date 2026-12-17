"""Step recorder for the success-path API flows and UAT journeys."""
import concurrent.futures as cf
import json
import os

import qa
import spec
from qa import call

OPS = {(o["method"], o["path"]): o for o in spec.ops()}
_TEMPLATES = []
for (m, p), o in OPS.items():
    import re
    _TEMPLATES.append((m, re.compile("^" + re.sub(r"\{\w+\}", r"[^/]+", p) + "$"), o))


def op_for(method, path):
    path = path.split("?")[0]
    for m, rx, o in _TEMPLATES:
        if m == method and rx.match(path):
            return o
    return None


ok_ops = set()


def save_ok(name):
    path = os.path.join(qa.RAW, f"ok_ops_{name}.json")
    json.dump(sorted(ok_ops), open(path, "w"))


class Flow:
    def __init__(self, suite, prefix, area="API", typ="API"):
        self.rec = qa.Recorder(suite, prefix)
        self.area, self.typ = area, typ
        self.covered = set()
        self.log = os.path.join(qa.EVID, "api", f"{suite}.log")
        os.makedirs(os.path.dirname(self.log), exist_ok=True)
        open(self.log, "w").close()

    def row(self, feature, case, steps, data, expected, actual, status, path, screen="", typ=None, area=None, evidence=""):
        return self.rec.add(Area=area or self.area, **{"Screen ID": screen, "Feature": feature, "Test case": case,
                                                       "Type": typ or self.typ, "Steps": steps, "Test data": data[:300],
                                                       "Expected": expected, "Actual": actual[:400], "Status": status,
                                                       "Path": path, "Figma node": "", "Language/Mode/Size": "",
                                                       "Evidence": evidence or os.path.relpath(self.log, qa.ROOT)})

    def step(self, feature, case, method, path, body=None, who=qa.ANON, expect=(200,), params=None, headers=None,
             screen="", typ=None, check=None, data=None):
        """One request with its expected status, a schema check of the reply and an optional predicate."""
        r = call(method, path, body, who, headers=headers, params=params)
        o = op_for(method, path)
        problems = []
        if r.status not in expect:
            problems.append(f"expected HTTP {'/'.join(map(str, expect))}")
        if o is not None:
            self.covered.add(o["id"])
            if r.status < 300 and r.status in expect:
                ok_ops.add(o["id"])
            if r.status < 500:
                err = spec.validate(r.status, r.json, o)
                if err:
                    problems.append(err)
        if check and not problems:
            try:
                msg = check(r)
            except Exception as e:  # a missing field is a failed expectation
                msg = f"check raised {e!r}"
            if msg:
                problems.append(msg)
        status = "Fail" if problems else "Pass"
        actual = r.short(260)
        if problems:
            actual = "; ".join(problems) + " | " + actual
        tpath = f"{method} {o['path'] if o else path}"
        with open(self.log, "a", encoding="utf-8") as fh:
            fh.write(qa.redact(f"[{status}] {tpath} {case} -> {r.status} {r.ms}ms {r.text[:300]}") + "\n")
        self.row(feature, case, f"{method} {path}" + (f" ?{params}" if params else ""),
                 data if data is not None else json.dumps(body, ensure_ascii=False)[:300] if body else "",
                 f"HTTP {'/'.join(map(str, expect))}" + (" and the reply matches the spec" if o else ""), actual, status,
                 tpath, screen, typ)
        return r

    def note(self, feature, case, ok, expected, actual, path, typ=None, screen=""):
        self.row(feature, case, case, "", expected, actual, "Pass" if ok else "Fail", path, screen, typ)
        return ok

    def blocked(self, feature, case, reason, path, typ=None, screen=""):
        self.row(feature, case, case, "", "runs", reason, "Blocked", path, screen, typ)

    def twice(self, fn_a, fn_b):
        with cf.ThreadPoolExecutor(2) as ex:
            fa, fb = ex.submit(fn_a), ex.submit(fn_b)
            return fa.result(), fb.result()
