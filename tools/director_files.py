"""Local file drop for the Director (marketing lane, Studio only; docs/systems/director.md).

    python tools/director_files.py [FOLDER]   (default D:/FlyFightPaper-footage/takes)

Listens on 127.0.0.1:8766. Studio's server side (test copy, HttpEnabled) sends what the Director's client hands it:
POST /NAME?part=I&of=N writes part I of NAME (parts are joined when all N have arrived); GET /NAME reads a saved file
back (a take to replay after a code change or a crash). Names are plain file names; nothing outside FOLDER is touched.
"""
import http.server, re, sys
from pathlib import Path

FOLDER = Path(sys.argv[1] if len(sys.argv) > 1 else "D:/FlyFightPaper-footage/takes")
FOLDER.mkdir(parents=True, exist_ok=True)
SAFE = re.compile(r"^[\w.-]{1,80}$")


class Drop(http.server.BaseHTTPRequestHandler):
    def _name(self):
        path, _, query = self.path.lstrip("/").partition("?")
        args = dict(p.split("=", 1) for p in query.split("&") if "=" in p)
        return (path if SAFE.match(path) else None), args

    def do_POST(self):
        name, args = self._name()
        if not name:
            return self.send_error(400, "bad name")
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        part, of = int(args.get("part", 1)), int(args.get("of", 1))
        (FOLDER / f"{name}.part{part:04d}").write_bytes(body)
        parts = sorted(FOLDER.glob(f"{name}.part*"))
        if len(parts) == of:
            (FOLDER / name).write_bytes(b"".join(p.read_bytes() for p in parts))
            for p in parts:
                p.unlink()
        self.send_response(200); self.end_headers(); self.wfile.write(b"ok")

    def do_GET(self):
        name, args = self._name()
        file = FOLDER / name if name else None
        if not file or not file.exists():
            return self.send_error(404)
        data = file.read_bytes()
        size = int(args.get("size", 0))
        if size:  # one piece of a big file: ?size=S&part=I (1-based)
            i = int(args.get("part", 1))
            data = data[(i - 1) * size:i * size]
        self.send_response(200); self.send_header("Content-Length", str(len(data))); self.end_headers(); self.wfile.write(data)

    def log_message(self, *a):
        pass


if __name__ == "__main__":
    http.server.ThreadingHTTPServer(("127.0.0.1", 8766), Drop).serve_forever()
