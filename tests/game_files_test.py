#!/usr/bin/env python3
"""The apps' chapters (tools/game_files.py, scripts/game/game_files.gd), end
to end, on a pack Godot has exported (the .pck out of an app built with
WHOLE_GAME=1, or `godot --export-pack`): split it, serve the pieces from
here, and have the app's pack fetch them and read every file of the export
back against its sum:

    a good connection; a bad one (a third of the downloads cut short, some
    refused, some damaged); closed part-way and opened again; no connection,
    once it's all here; and a piece damaged on the device

    python3 tests/game_files_test.py <whole pck> --godot <Godot 4.7.2> [--dir <somewhere with 4 GB>]
"""
import argparse
import http.server
import os
import random
import re
import shutil
import socketserver
import subprocess
import sys
import threading

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
import game_files  # noqa: E402


def serve(folder, how):
	dice = random.Random(3)
	asked = []

	class Handler(http.server.BaseHTTPRequestHandler):
		def log_message(self, *a):
			pass

		def do_GET(self):
			path = os.path.join(folder, os.path.basename(self.path))
			r = dice.random() if how == "bad" else 1.0
			asked.append(os.path.basename(path))
			if r < 0.12:
				self.send_error(503)
				return
			size = os.path.getsize(path)
			m = re.match(r"bytes=(\d+)-", self.headers.get("Range", ""))
			at = int(m.group(1)) if m else 0
			self.send_response(206 if m else 200)
			self.send_header("Content-Length", str(size - at))
			self.end_headers()
			left = int((size - at) * dice.random()) if r < 0.45 else size - at
			spoil = 0.45 <= r < 0.5
			with open(path, "rb") as f:
				f.seek(at)
				while left > 0:
					b = f.read(min(left, 1 << 18))
					left -= len(b)
					try:
						self.wfile.write(b"\0" * len(b) if spoil else b)
					except OSError:
						return
					spoil = False
					if how == "slow":
						threading.Event().wait(0.02)
			self.close_connection = True

	class Server(socketserver.ThreadingMixIn, http.server.HTTPServer):
		daemon_threads = True

	s = Server(("127.0.0.1", 0), Handler)
	threading.Thread(target=s.serve_forever, daemon=True).start()
	return "http://127.0.0.1:%d/" % s.server_port, asked


def main():
	ap = argparse.ArgumentParser()
	ap.add_argument("pck")
	ap.add_argument("--godot", required=True)
	ap.add_argument("--dir", default="/tmp/game_files_test")
	a = ap.parse_args()
	pck = os.path.abspath(a.pck)
	shutil.rmtree(a.dir, ignore_errors=True)
	os.makedirs(os.path.join(a.dir, "empty"))
	app = os.path.join(a.dir, "app.pck")
	pieces = os.path.join(a.dir, "pieces")
	contents = os.path.join(a.dir, "mac-contents.txt")
	shutil.copyfile(pck, app)
	os.chdir(ROOT)
	game_files.split(app, "mac", pieces)
	game_files.check(contents, app, pieces)
	env = {k: v for k, v in os.environ.items() if not k.lower().endswith("_proxy")}
	bad = 0

	def run(what, base, home, secs=400, cut=False):
		nonlocal bad
		for k, v in (("DATA", ""), ("CONFIG", "c"), ("CACHE", "k")):
			env["XDG_%s_HOME" % k] = os.path.join(a.dir, home, v)
		out = ""
		try:
			r = subprocess.run([a.godot, "--headless", "--main-pack", app, "--", "--files-from=" + base, "--check-files=" + contents],
				cwd=os.path.join(a.dir, "empty"), env=env, capture_output=True, text=True, timeout=secs)
			out = r.stdout + r.stderr
		except subprocess.TimeoutExpired:
			if cut:
				return
		ok = " 0 missing or different" in out and "SCRIPT ERROR" not in out
		bad += not ok
		print("%s: %s" % ("PASS" if ok else "FAIL", what), flush=True)
		if not ok:
			print(out[-3000:])

	good, asked = serve(pieces, "good")
	run("a good connection", good, "good")
	run("no connection, everything here", "http://127.0.0.1:1/", "good", 120)
	device = next(d for d, _s, f in os.walk(os.path.join(a.dir, "good")) if d.endswith("game_files"))
	some = sorted(n for n in os.listdir(device) if n.endswith(".pck"))
	with open(os.path.join(device, some[3]), "r+b") as f:
		f.write(b"XXXX")
	os.truncate(os.path.join(device, some[8]), 1000)
	asked.clear()
	run("two pieces damaged on the device", good, "good")
	if sorted(set(asked)) != sorted([some[3], some[8]]):
		bad += 1
		print("FAIL: it fetched %s, not the two" % sorted(set(asked)))
	run("a bad connection", serve(pieces, "bad")[0], "bad")
	run("", serve(pieces, "slow")[0], "half", 12, cut=True)
	run("closed part-way, opened again", good, "half")
	shutil.rmtree(a.dir, ignore_errors=True)
	print("GAME FILES: %s" % ("PASS" if bad == 0 else "%d FAILED" % bad))
	sys.exit(1 if bad else 0)


if __name__ == "__main__":
	main()
