# In-memory S3 stand-in for integration tests in containers that cannot run MinIO
# (no Docker). It keeps objects only while it runs and answers bucket-level requests
# with an empty ACL so the storage start-up check passes. It reads chunked and SigV4
# streaming uploads, so the stored bytes match what the SDK sent.
# Start: cd /tmp && nohup python3 -I /path/to/infra/dev/fake_s3.py >/tmp/fake_s3.log 2>&1 &
import http.server, sys
store = {}
class H(http.server.BaseHTTPRequestHandler):
    # HTTP/1.1 answers the SDK's `Expect: 100-continue` at once; HTTP/1.0 made each PUT wait a second.
    protocol_version = 'HTTP/1.1'
    def _key(self): return self.path.split('?')[0]
    def log_message(self, *a): sys.stderr.write(self.command + ' ' + self.path + '\n')
    def _chunks(self):
        # Each chunk is `<hex size>[;chunk-signature=...]\r\n<data>\r\n`, ending with size 0.
        data = b''
        while True:
            size = int(self.rfile.readline().split(b';')[0], 16)
            if size == 0:
                while self.rfile.readline() not in (b'\r\n', b'\n', b''): pass
                return data
            data += self.rfile.read(size); self.rfile.readline()
    def _body(self):
        if 'chunked' in (self.headers.get('Transfer-Encoding') or ''): data = self._chunks()
        else: data = self.rfile.read(int(self.headers.get('Content-Length') or 0))
        # SigV4 streaming wraps the object in its own chunk framing inside the HTTP body.
        if self.headers.get('x-amz-decoded-content-length') is None: return data
        out, rest = b'', data
        while rest:
            head, rest = rest.split(b'\r\n', 1); size = int(head.split(b';')[0], 16)
            if size == 0: break
            out += rest[:size]; rest = rest[size + 2:]
        return out
    def do_PUT(self):
        body = self._body()
        if not self._key().endswith('/'): store[self._key()] = (body, self.headers.get('Content-Type', 'application/octet-stream'))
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
        store.pop(self._key(), None); self.send_response(204); self.send_header('Content-Length', '0'); self.end_headers()
    def do_POST(self):
        self._body()
        self.send_response(200); self.send_header('Content-Length', '0'); self.end_headers()

http.server.ThreadingHTTPServer(('127.0.0.1', 9000), H).serve_forever()
