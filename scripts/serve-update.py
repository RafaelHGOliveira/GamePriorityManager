"""Answers like GitHub with one release, on this PC alone, for "Try an update" in docs/release.md.

python -I scripts/serve-update.py <exe> <version> [slow | wrong | cut]

slow: the download takes about 15 s. wrong: its last byte is another one. cut: the line drops halfway.
Ctrl+C ends it.
"""
import hashlib
import http.server
import json
import pathlib
import sys
import time

REPOSITORY = "Rafaelh9siX/GamePriorityManager"
exe = pathlib.Path(sys.argv[1]).read_bytes()
tag = "v" + sys.argv[2]
mode = sys.argv[3] if len(sys.argv) > 3 else ""
if mode not in ("", "slow", "wrong", "cut"):
    sys.exit(__doc__)

latest = f"/repos/{REPOSITORY}/releases/latest"
download = f"/{REPOSITORY}/releases/download/{tag}/GPM.exe"
release = json.dumps({
    "tag_name": tag,
    "html_url": f"https://github.com/{REPOSITORY}/releases/tag/{tag}",
    "assets": [{
        "name": "GPM.exe",
        "size": len(exe),
        "digest": "sha256:" + hashlib.sha256(exe).hexdigest(),
        "browser_download_url": "https://github.com" + download,
    }],
}).encode()
if mode == "wrong":
    exe = exe[:-1] + bytes([exe[-1] ^ 1])


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = {latest: release, download: exe}.get(self.path)
        if body is None:
            self.send_error(404)
            return
        self.send_response(200)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        if body is release or mode in ("", "wrong"):
            self.wfile.write(body)
        elif mode == "cut":
            self.wfile.write(body[: len(body) // 2])
        else:
            step = len(body) // 60 + 1
            for at in range(0, len(body), step):
                self.wfile.write(body[at : at + step])
                time.sleep(0.25)


http.server.ThreadingHTTPServer(("127.0.0.1", 8787), Handler).serve_forever()
