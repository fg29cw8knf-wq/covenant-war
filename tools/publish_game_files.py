#!/usr/bin/env python3
"""Puts a build's chapters (build/game-files/, tools/game_files.py) on the
"game-files" release, where the apps fetch them from: only those that aren't
there already, since a piece's name says what's in it. Run before the app
itself is published, so an app never asks for a file that isn't up yet; a
piece that won't go up fails it, and the app stays unpublished.

The build's list goes up too (mac.json, ios.json; mac-test.json for a trial
from a branch), and pieces that none of the lists on the release names, and
that are more than KEEP days old, come off: an app from an older build that
hasn't fetched everything yet has that long. GH_TOKEN and gh do the talking.

    python3 tools/publish_game_files.py mac [mac-test]
"""
import concurrent.futures
import datetime
import json
import os
import subprocess
import sys
import tempfile
import time

REPO = os.environ.get("GITHUB_REPOSITORY", "fg29cw8knf-wq/covenant-war")
TAG = "game-files"
FROM = "build/game-files"
KEEP = 21


def gh(*args, check=True):
	r = subprocess.run(["gh"] + list(args), capture_output=True, text=True)
	if check and r.returncode != 0:
		raise RuntimeError("gh %s: %s" % (" ".join(args[:4]), r.stderr.strip()[:400]))
	return r


def release():
	for _ in range(4):
		r = gh("api", "repos/%s/releases/tags/%s" % (REPO, TAG), "--jq", ".id", check=False)
		if r.returncode == 0:
			return r.stdout.strip()
		gh("release", "create", TAG, "--repo", REPO, "--latest=false", "--target", "main", "--title", "The game's chapters (fetched by the apps)",
			"--notes", "The Mac and iPhone apps fetch these by themselves the first time they're opened, and after an update only what's changed. There's nothing here to download by hand: the apps are on the mac and iphone releases.", check=False)
		time.sleep(5)
	raise RuntimeError("no %s release, and it couldn't be made" % TAG)


def there(rid):
	out = gh("api", "--paginate", "repos/%s/releases/%s/assets?per_page=100" % (REPO, rid), "--jq",
		".[] | [.name, .size, .state, .id, .created_at, .digest // \"\"] | @tsv").stdout
	return {r[0]: {"size": int(r[1]), "state": r[2], "id": r[3], "made": r[4], "digest": r[5] if len(r) > 5 else ""}
		for r in (line.split("\t") for line in out.splitlines())}


def right(f, a):
	return a is not None and a["state"] == "uploaded" and a["size"] == f["size"] and a["digest"] in ("", "sha256:" + f["sha256"])


def main():
	platform = sys.argv[1]
	label = sys.argv[2] if len(sys.argv) > 2 else platform
	listed = json.load(open(os.path.join(FROM, platform + ".json")))
	files = {f["file"]: f for f in listed["files"]}
	rid = release()
	for tries in range(6):
		have = there(rid)
		want = [f for n, f in files.items() if not right(f, have.get(n))]
		if not want:
			break
		print("publish_game_files: %d of %d to go up (%.0f MB)" % (len(want), len(files), sum(f["size"] for f in want) / 1e6), flush=True)
		if tries:
			time.sleep(30 * tries)

		def up(f):
			a = have.get(f["file"])
			if a is not None:       # (cut short, or not what it says it is)
				gh("api", "-X", "DELETE", "repos/%s/releases/assets/%s" % (REPO, a["id"]), check=False)
			r = gh("release", "upload", TAG, os.path.join(FROM, f["file"]), "--repo", REPO, check=False)
			if r.returncode != 0:
				print("publish_game_files: %s: %s" % (f["file"], r.stderr.strip()[:200]), flush=True)
		with concurrent.futures.ThreadPoolExecutor(3) as pool:
			list(pool.map(up, want))
	else:
		sys.exit("publish_game_files: %d pieces wouldn't go up: the app isn't published" % len(want))
	with tempfile.TemporaryDirectory() as d:
		p = os.path.join(d, label + ".json")
		json.dump(listed, open(p, "w"), indent=1)
		gh("release", "upload", TAG, p, "--repo", REPO, "--clobber")
		print("publish_game_files: all %d pieces of %s are up (%.0f MB)" % (len(files), label, sum(f["size"] for f in files.values()) / 1e6))
		# what no list names any more
		have = there(rid)
		used = set()
		for n in have:
			if n.endswith(".json"):
				gh("release", "download", TAG, "--repo", REPO, "--pattern", n, "--dir", d, "--clobber")
				used |= {f["file"] for f in json.load(open(os.path.join(d, n)))["files"]}
	old = datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(days=KEEP)
	gone = 0
	for n, a in have.items():
		if n.endswith(".json") or n in used or datetime.datetime.fromisoformat(a["made"].replace("Z", "+00:00")) > old:
			continue
		gh("api", "-X", "DELETE", "repos/%s/releases/assets/%s" % (REPO, a["id"]), check=False)
		gone += 1
	print("publish_game_files: %d old pieces taken off; %d on the release" % (gone, len(have) - gone))


if __name__ == "__main__":
	main()
