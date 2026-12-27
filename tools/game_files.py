#!/usr/bin/env python3
"""Splits the Mac and iPhone apps into a small app and chapters it fetches.

(27 December, Gary: the whole game in one download was 50 MB under GitHub's
2 GB limit for a release file and "its going to get bigger and bigger as we
add more of the game so we cant keep trimming"; his answer to the choices:
stay with GitHub, in separate files, by chapter.)

Godot exports the app exactly as it always has, everything in one pack. This
then moves files out of that pack into smaller ones, byte for byte, so what
the game sees once they're loaded is the export, no more and no less
(`check` proves it). The app keeps the engine, the scripts, the shaders
(baked ones too), the opening film, the title and the small sounds; the rest
goes into chapters:

    shared     the cards, the creatures, the Summons, the arenas and anyone
               who's in more than one chapter
    prologue   the White Sky, Ashford, Thornwood and their people
    chapter1   Solhaven and its people

A chapter is made of pieces (a 4K creature is one, the small ones share a
few), each named by what's in it: a piece that hasn't changed keeps its name
from one build to the next, so nobody fetches it twice. They go on the
"game-files" release (tools/publish_game_files.sh) and the app's list of
them, game_files.json, goes in its own pack. scripts/game/game_files.gd
fetches and loads them.

Something new that no rule below places stays in the app, where it always
works; the split says how big the app's own pack is, and what's in it that's
large. A new chapter is a new entry in CHAPTERS (and in PLACES).

    python3 tools/game_files.py films-out            # before the export: the films that go
                                                     # with a chapter, out of the app's folder
    python3 tools/game_files.py films-back           # and back again after it
    python3 tools/game_files.py split <pck> <platform> [out folder]
    python3 tools/game_files.py check <whole pck, or the contents list split writes>
                                      <app pck> <folder of pieces>
"""
import collections
import fnmatch
import hashlib
import json
import os
import re
import shutil
import struct
import sys
import zlib

REPO = os.environ.get("GITHUB_REPOSITORY", "fg29cw8knf-wq/covenant-war")
BASE = "https://github.com/%s/releases/download/game-files/" % REPO
LIST = "game_files.json"
OUT = "build/game-files"
FILMS = "addons/native_video/films"
FILMS_OUT = "build/chapter-films"
LIMIT = 2147483648      # GitHub's, for one release file
OWN = 8_000_000         # a creature or a person this big has a piece of its own

# Whose place is whose: assets/models/<place>/, assets/audio/vo/<place>/ and so on
PLACES = {
	"prologue": ["ashford", "whitesky", "thornwood"],
	"chapter1": ["solhaven"],
}
# The people of one chapter alone (anyone else is shared)
PEOPLE = {
	"prologue": ["bram_coat", "shard_hunter", "corin", "corin_mam", "corin_patch", "enforcer", "hob", "ned", "nell", "tam", "tilly", "krell"],
	"chapter1": ["hale", "ysa", "tobin", "sun_guard"],
}
# The music of one chapter alone. The menu's, the duels' and their endings stay
# in the app.
MUSIC = {
	"prologue": ["ashford_*", "bram_theme", "corin_evening", "dask", "dawn_after", "midnight_choice", "nell_waltz",
		"river_farewell", "sigilfall", "tam_mill", "the_marking", "thornwood", "tilly_moth", "white_sky*"],
	"chapter1": ["solhaven_town"],
	"shared": ["arena_*", "summon_*", "solhaven_dawn"],
}
# The films, by the start of their names. The opening stays in the app: it
# plays while the first chapters are being fetched.
FILM_CHAPTERS = [("midnight", "prologue"), ("white_light", "prologue"), ("tams_hand", "prologue"), ("no_roof", "prologue"),
	("ridge", "prologue"), ("herald", "chapter1"), ("reckoning", "chapter1")]

CHAPTERS = collections.OrderedDict([
	("shared", {"title": "the cards and creatures", "start": True}),
	("prologue", {"title": "the Prologue", "start": True}),
	("chapter1", {"title": "Chapter 1", "start": False}),
])


def fits(name, patterns):
	return any(fnmatch.fnmatchcase(name, p) for p in patterns)


def place(src):
	"""(chapter, family, what it's part of) for a project file, or None: it stays in the app."""
	parts = src.split("/")
	if parts[0] != "assets" or len(parts) < 3:
		return None
	stem = parts[-1].split(".")[0]
	where = "/".join(parts[1:-1])
	m = re.match(r"(models|audio/vo|art/movie)/([a-z0-9_]+)", where)
	if m:
		for chapter, places in PLACES.items():
			if m.group(2) in places:
				return chapter, m.group(2), stem
	if where.startswith("models/characters"):
		for chapter, people in PEOPLE.items():
			if any(re.match(r"%s(_(atlas|mr|normal|glow|occlusion|dry)\w*)?$" % re.escape(p), stem) for p in people):
				return chapter, "people", stem
		return "shared", "people", stem
	if where.startswith("models/creatures"):
		return "shared", "creature", stem
	if where.startswith("models/summons") or where == "art/summons":
		return "shared", "summon", stem
	if where == "art/cards":
		return "shared", "cards", stem
	if where in ("art/arenas", "art/mats"):
		return "shared", "arena", re.sub(r"_(mr|normal|patch)$", "", re.sub(r"^(arena|back|mat|ground)_", "", stem))
	if where in ("art/gods", "art/champions", "art/creatures"):
		return "shared", "pictures", where
	if where == "audio/music":
		for chapter, tracks in MUSIC.items():
			if fits(stem, tracks):
				return chapter, "music", stem
		return None
	if where.startswith("bake/"):
		return "prologue", "rooms", where
	if where.startswith("art/movie/"):
		film = parts[3]
		for start, chapter in FILM_CHAPTERS:
			if film.startswith(start):
				return chapter, "film-pictures", film
	return None


# How many pieces the small things of a family share (fixed, so that one of
# them growing doesn't move all the others about)
SHARE = {"creature": 3, "people": 2, "cards": 8, "ashford": 4, "summon": 1, "arena": 1, "music": 2, "pictures": 1}


class Pack:
	"""A Godot 4 .pck: header, files, directory (core/io/file_access_pack.cpp, format 3 and 4)."""

	def __init__(self, path):
		self.path = path
		self.f = open(path, "rb")
		assert self.f.read(4) == b"GDPC", "%s isn't a Godot pack" % path
		self.format, self.major, self.minor, self.patch, self.flags, self.base = struct.unpack("<IIIIIQ", self.f.read(28))
		assert self.format in (3, 4), "a pack of format %d: this knows 3 and 4" % self.format
		assert self.flags == 2, "a pack with flags %d (encrypted, or in loose files): this can't split it" % self.flags
		self.f.seek(struct.unpack("<Q", self.f.read(8))[0])
		self.files = collections.OrderedDict()
		for _ in range(struct.unpack("<I", self.f.read(4))[0]):
			name = self.f.read(struct.unpack("<I", self.f.read(4))[0]).rstrip(b"\0").decode()
			ofs, size = struct.unpack("<QQ", self.f.read(16))
			md5 = self.f.read(16)
			flags = struct.unpack("<I", self.f.read(4))[0]
			assert flags == 0, "%s has flags %d in the pack: this can't move it" % (name, flags)
			self.files[name] = (ofs, size, md5)

	def read(self, name):
		ofs, size, _md5 = self.files[name]
		self.f.seek(self.base + ofs)
		return self.f.read(size)

	def write(self, path, names, extra=None):
		"""A new pack of `names` out of this one, in name order, with `extra` {name: bytes}."""
		extra = extra or {}
		with open(path, "wb") as out:
			out.write(b"GDPC" + struct.pack("<IIIIIQQ", self.format, self.major, self.minor, self.patch, 2, 112, 0) + b"\0" * 64)
			out.write(b"\0" * (112 - out.tell()))
			rows = []
			for name in sorted(list(names) + list(extra)):
				data = extra[name] if name in extra else self.read(name)
				md5 = hashlib.md5(data).digest()
				if name not in extra:
					assert md5 == self.files[name][2], "%s doesn't match its sum in %s" % (name, self.path)
				rows.append((name, out.tell() - 112, len(data), md5))
				out.write(data)
				out.write(b"\0" * (-out.tell() % 16))
			at = out.tell()
			out.write(struct.pack("<I", len(rows)))
			for name, ofs, size, md5 in rows:
				n = name.encode()
				n += b"\0" * (-len(n) % 4)
				out.write(struct.pack("<I", len(n)) + n + struct.pack("<QQ", ofs, size) + md5 + struct.pack("<I", 0))
			out.seek(32)
			out.write(struct.pack("<Q", at))

	def sources(self):
		"""{file in the pack: the project file it comes from}: an imported picture
		is its .import file's, a converted scene its .remap file's."""
		own = {}
		for name in self.files:
			if name.endswith((".import", ".remap")):
				src = name.rsplit(".", 1)[0]
				own[name] = src
				for to in re.findall(r'"res://([^"]+)"', self.read(name).decode("utf-8", "replace")):
					if to in self.files and to != src:
						own[to] = src
		return own


def sha256(path):
	h = hashlib.sha256()
	with open(path, "rb") as f:
		for b in iter(lambda: f.read(1 << 22), b""):
			h.update(b)
	return h.hexdigest()


def pieces(pack):
	"""{(chapter, piece): [files]} and the files that stay."""
	own = pack.sources()
	groups = collections.defaultdict(list)      # (chapter, family, part) -> files
	stay = []
	models = {}                                   # family -> the names of its models, longest first
	for name in pack.files:
		src = own.get(name, name)
		if src.endswith(".glb"):
			p = place(src)
			if p:
				models.setdefault(p[1], set()).add(p[2])
	models = {k: sorted(v, key=lambda s: (-len(s), s)) for k, v in models.items()}
	for name in pack.files:
		p = place(own.get(name, name))
		if p is None:
			stay.append(name)
			continue
		chapter, family, part = p
		# (a model's pictures go with it: blazehound_atlas with blazehound)
		for m in models.get(family, []):
			if part == m or part.startswith(m + "_"):
				part = m
				break
		groups[(chapter, family, part)].append(name)
	out = collections.defaultdict(list)
	for (chapter, family, part), names in groups.items():
		if family != "cards" and sum(pack.files[n][1] for n in names) >= OWN:
			piece = "%s-%s" % (family, re.sub(r"[^a-z0-9_]+", "-", part.lower()))
		else:
			n = SHARE.get(family, 1)
			piece = family if n == 1 else "%s-%d" % (family, zlib.crc32(part.encode()) % n + 1)
		out[(chapter, piece)] += names
	return out, stay


def film_chapter(name):
	stem = name[:-4]
	if stem.startswith("opening"):
		return None
	if stem.endswith(("_full", "_short")):
		return "shared"           # a Summon's clip
	for start, chapter in FILM_CHAPTERS:
		if stem.startswith(start):
			return chapter
	return None


def films_out():
	if not os.path.isdir(FILMS):
		return
	os.makedirs(FILMS_OUT, exist_ok=True)
	for name in sorted(os.listdir(FILMS)):
		if name.endswith(".mp4") and film_chapter(name):
			shutil.move(os.path.join(FILMS, name), os.path.join(FILMS_OUT, name))
			print("game_files: %s goes with %s" % (name, film_chapter(name)))


def films_back():
	if os.path.isdir(FILMS_OUT):
		for name in os.listdir(FILMS_OUT):
			shutil.move(os.path.join(FILMS_OUT, name), os.path.join(FILMS, name))
		os.rmdir(FILMS_OUT)


def split(path, platform, out=OUT):
	pack = Pack(path)
	assert LIST not in pack.files, "%s has been split already" % path
	shutil.rmtree(out, ignore_errors=True)
	os.makedirs(out)
	groups, stay = pieces(pack)
	files = []
	for (chapter, piece), names in sorted(groups.items()):
		tmp = os.path.join(out, "tmp.pck")
		pack.write(tmp, names)
		total = sha256(tmp)
		name = "%s-%s-%s-%s.pck" % (platform, chapter, piece, total[:10])
		os.rename(tmp, os.path.join(out, name))
		files.append({"file": name, "chapter": chapter, "size": os.path.getsize(os.path.join(out, name)), "sha256": total})
	if os.path.isdir(FILMS_OUT):
		for film in sorted(os.listdir(FILMS_OUT)):
			src = os.path.join(FILMS_OUT, film)
			total = sha256(src)
			name = "film-%s-%s.mp4" % (film[:-4], total[:10])
			shutil.copyfile(src, os.path.join(out, name))
			files.append({"file": name, "film": film, "chapter": film_chapter(film), "size": os.path.getsize(src), "sha256": total})
	for f in files:
		assert f["size"] < LIMIT, "%s is over GitHub's limit for a file: give it smaller pieces" % f["file"]
	listed = {"base": BASE, "platform": platform, "chapters": CHAPTERS, "files": files}
	text = json.dumps(listed, indent=1).encode()
	open(os.path.join(out, "%s.json" % platform), "wb").write(text)
	# (every file of the export and its sum, for `check` and for the app's own
	# check on a Mac, --check-files: scripts/game/game_files.gd)
	with open(os.path.join(os.path.dirname(out) or ".", "%s-contents.txt" % platform), "w") as f:
		for name, (_o, _s, md5) in pack.files.items():
			f.write("%s %s\n" % (md5.hex(), name))
	small = path + ".app"
	pack.write(small, stay, {LIST: text})
	whole = os.path.getsize(path)
	report(pack, stay)
	os.replace(small, path)
	for c in CHAPTERS:
		mine = [f for f in files if f["chapter"] == c]
		print("game_files: %-9s %3d pieces %7.1f MB (the largest %.1f MB)" % (c, len(mine), sum(f["size"] for f in mine) / 1e6,
			max([f["size"] for f in mine] + [0]) / 1e6))
	print("game_files: the app's own pack is %.1f MB; it was %.1f MB" % (os.path.getsize(path) / 1e6, whole / 1e6))


def report(pack, stay):
	"""What's large and still in the app: something new that no rule places."""
	own = pack.sources()
	by = collections.Counter()
	for name in stay:
		by[own.get(name, name)] += pack.files[name][1]
	for src, size in by.most_common(400):
		if size > 3_000_000 and src.startswith("assets/"):
			print("game_files: %s stays in the app (%.1f MB): no chapter has it" % (src, size / 1e6))


def check(whole, app, folder):
	"""The app's pack and its pieces hold the whole export between them: every
	file once, every byte the same."""
	if whole.endswith(".txt"):
		want = {line[33:].rstrip("\n"): bytes.fromhex(line[:32]) for line in open(whole)}
	else:
		want = {n: v[2] for n, v in Pack(whole).files.items()}
	have = {}
	listed = json.loads(Pack(app).read(LIST))
	packs = [app] + [os.path.join(folder, f["file"]) for f in listed["files"] if "film" not in f]
	for p in packs:
		k = Pack(p)
		for n in k.files:
			if n == LIST:
				continue
			assert n not in have, "%s is in two packs" % n
			got = hashlib.md5(k.read(n)).digest()
			assert got == k.files[n][2], "%s doesn't match its sum in %s" % (n, p)
			have[n] = got
	for f in listed["files"]:
		p = os.path.join(folder, f["file"])
		assert os.path.getsize(p) == f["size"] and sha256(p) == f["sha256"], "%s isn't what the list says" % p
	missing = sorted(set(want) - set(have))
	extra = sorted(set(have) - set(want))
	wrong = [n for n in want if n in have and want[n] != have[n]]
	assert not (missing or extra or wrong), "missing %s, extra %s, different %s" % (missing[:5], extra[:5], wrong[:5])
	print("game_files: %d files in %d packs, every one the same as the export's" % (len(want), len(packs)))


if __name__ == "__main__":
	a = sys.argv[1:]
	if a == ["films-out"]:
		films_out()
	elif a == ["films-back"]:
		films_back()
	elif len(a) in (3, 4) and a[0] == "split":
		split(*a[1:])
	elif len(a) == 4 and a[0] == "check":
		check(*a[1:])
	else:
		print(__doc__)
		sys.exit(2)
