# In-memory S3 stand-in for integration tests in containers that cannot run MinIO
# (no Docker). It keeps objects only while it runs and answers bucket-level requests
# with an empty ACL so the storage start-up check passes. Tests on artwork rules and
# per-app upload rules need real S3 and fail against it; they pass on CI.
# Start: cd /tmp && nohup python3 -I /path/to/infra/dev/fake_s3.py >/tmp/fake_s3.log 2>&1 &
import http.server, sys
store = {}
class H(http.server.BaseHTTPRequestHandler):
    def _key(self): return self.path.split('?')[0]
    def log_message(self, *a): sys.stderr.write(self.command + ' ' + self.path + '\n')
    def do_PUT(self):
        n = int(self.headers.get('Content-Length') or 0)
        if not self._key().endswith('/'): store[self._key()] = (self.rfile.read(n), self.headers.get('Content-Type', 'application/octet-stream'))
        self.send_response(200); self.send_header('ETag', '"x"'); self.send_header('Content-Length', '0'); self.end_headers()
    def _get(self, body):
        k = self._key()
        if k not in store or k.endswith('/'):
            if k.endswith('/') or k.count('/') <= 1:
                xml = b'<?xml version="1.0" encoding="UTF-8"?><AccessControlPolicy><Owner><ID>o</ID></Owner><AccessControlList></AccessControlList></AccessControlPolicy>'
                self.send_response(200); self.send_header('Content-Type','application/xml'); self.send_header('Content-Length', str(len(xml))); self.end_headers()
                if body: self.wfile.write(xml)
                return
            self.send_response(404); self.send_header('Content-Length', '0'); self.end_headers(); return
        data, ct = store[k]
        self.send_response(200); self.send_header('Content-Type', ct); self.send_header('Content-Length', str(len(data))); self.send_header('ETag', '"x"'); self.end_headers()
        if body: self.wfile.write(data)
    def do_GET(self): self._get(True)
    def do_HEAD(self): self._get(False)
    def do_DELETE(self):
        store.pop(self._key(), None); self.send_response(204); self.end_headers()
    def do_POST(self):
        n = int(self.headers.get('Content-Length') or 0); self.rfile.read(n)
        self.send_response(200); self.send_header('Content-Length', '0'); self.end_headers()

http.server.ThreadingHTTPServer(('127.0.0.1', 9000), H).serve_forever()
