#!/usr/bin/env python3
"""Local dev server for sito/ with auto reload. Standard library only.

    python3 tools/serve.py            # http://localhost:5500
    python3 tools/serve.py 8080

Serves sito/ (following its symlinks to riferimenti/ and viewer/).
HTML pages get a small script that polls /__changed and reloads the
page when any file under sito/ changes.
"""
import http.server, os, sys, time, json, threading

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sito")
ROOT = os.path.realpath(ROOT)
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 5500

SNIPPET = b"""<script>/* dev reload */(()=>{let t=null;async function p(){try{const r=await fetch('/__changed',{cache:'no-store'});const j=await r.json();if(t!==null&&j.t!==t)location.reload();t=j.t}catch(e){}setTimeout(p,700)}p()})();</script>"""


def stamp():
    newest = 0.0
    for d, dirs, files in os.walk(ROOT, followlinks=True):
        for f in files:
            if f.startswith("."):
                continue
            try:
                newest = max(newest, os.stat(os.path.join(d, f)).st_mtime)
            except OSError:
                pass
    return newest


class H(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **k):
        super().__init__(*a, directory=ROOT, **k)

    def log_message(self, fmt, *args):
        if "/__changed" not in (str(args[0]) if args else ""):
            sys.stderr.write("%s\n" % (fmt % args))

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def do_GET(self):
        if self.path.startswith("/__changed"):
            body = json.dumps({"t": stamp()}).encode()
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
            return
        path = self.translate_path(self.path.split("?")[0].split("#")[0])
        if os.path.isdir(path):
            path = os.path.join(path, "index.html")
        if path.endswith(".html") and os.path.isfile(path):
            with open(path, "rb") as f:
                html = f.read()
            i = html.rfind(b"</body>")
            html = html[:i] + SNIPPET + html[i:] if i >= 0 else html + SNIPPET
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(html)))
            self.end_headers()
            self.wfile.write(html)
            return
        super().do_GET()


if __name__ == "__main__":
    srv = http.server.ThreadingHTTPServer(("127.0.0.1", PORT), H)
    print(f"Serving {ROOT} at http://localhost:{PORT}  (Ctrl+C to stop)")
    srv.serve_forever()
