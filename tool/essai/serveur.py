"""Serveur de l'essai TV (T12) : `direct.ts` comme une chaîne (sans taille
annoncée, au débit réel, avec quelques secondes d'avance), le reste comme des
fichiers, reprise par plage d'octets comprise.

Usage : serveur.py <dossier> <port>
"""

import re
import sys
import time
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(sys.argv[1])
LIVE_SECONDS = 120
AHEAD = 5


class Handler(SimpleHTTPRequestHandler):
    def do_GET(self):
        path = ROOT / self.path.lstrip("/").split("?")[0]
        if path.parent != ROOT or not path.is_file():
            return self.send_error(404)
        if path.name == "direct.ts":
            return self.live(path)
        size = path.stat().st_size
        start, end = 0, size - 1
        asked = re.fullmatch(r"bytes=(\d+)-(\d*)", self.headers.get("Range", ""))
        if asked:
            start = int(asked[1])
            end = min(int(asked[2] or end), end)
            if start >= size:
                return self.send_error(416)
            self.send_response(206)
            self.send_header("Content-Range", f"bytes {start}-{end}/{size}")
        else:
            self.send_response(200)
        self.send_header("Accept-Ranges", "bytes")
        self.send_header("Content-Length", str(end - start + 1))
        self.end_headers()
        with path.open("rb") as file:
            file.seek(start)
            left = end - start + 1
            while left > 0 and (chunk := file.read(min(65536, left))):
                self.wfile.write(chunk)
                left -= len(chunk)

    def live(self, path):
        self.send_response(200)
        self.send_header("Content-Type", "video/mp2t")
        self.end_headers()
        rate = path.stat().st_size / LIVE_SECONDS
        begun, sent = time.monotonic(), 0
        with path.open("rb") as file:
            while chunk := file.read(188 * 100):
                self.wfile.write(chunk)
                sent += len(chunk)
                wait = sent / rate - AHEAD - (time.monotonic() - begun)
                if wait > 0:
                    time.sleep(wait)


ThreadingHTTPServer(("", int(sys.argv[2])), Handler).serve_forever()
