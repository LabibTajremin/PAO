"""Serves one Flutter web build and forwards API paths to the local API, so the app
and the API share an origin (the API's CORS allows only the admin origin).

usage: webserve.py <build/web dir> <port> [api base]
"""
import http.server
import os
import sys
import urllib.error
import urllib.request

ROOT, PORT = sys.argv[1], int(sys.argv[2])
API = sys.argv[3] if len(sys.argv) > 3 else "http://localhost:8080"
API_PREFIXES = ("/v1/", "/healthz", "/readyz", "/metrics")
HOP = {"connection", "keep-alive", "transfer-encoding", "content-length", "host", "content-encoding"}


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **k):
        super().__init__(*a, directory=ROOT, **k)

    def log_message(self, *a):
        pass

    def _proxy(self):
        n = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(n) if n else None
        req = urllib.request.Request(API + self.path, data=body, method=self.command)
        for k, v in self.headers.items():
            if k.lower() not in HOP:
                req.add_header(k, v)
        req.add_header("X-Forwarded-For", f"198.19.{PORT % 250}.{PORT % 200 + 1}")
        try:
            r = urllib.request.urlopen(req, timeout=60)
        except urllib.error.HTTPError as e:
            r = e
        data = r.read()
        self.send_response(r.status if hasattr(r, "status") else r.code)
        for k, v in r.headers.items():
            if k.lower() not in HOP:
                self.send_header(k, v)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def _route(self):
        if self.path.startswith(API_PREFIXES):
            return self._proxy()
        if self.command != "GET":
            self.send_error(405)
            return
        path = self.path.split("?")[0]
        if not os.path.isfile(os.path.join(ROOT, path.lstrip("/"))):
            self.path = "/index.html"
        return super().do_GET()

    do_GET = do_POST = do_PUT = do_PATCH = do_DELETE = _route


http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
