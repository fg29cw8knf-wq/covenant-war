class_name GameFiles
extends Node
## The Mac and iPhone apps' chapters: what isn't in the app itself, fetched
## once and kept (27 December, Gary: the whole game in one download had
## reached GitHub's 2 GB limit for a file).
##
## tools/game_files.py splits the export: the app carries the scripts, the
## shaders, the opening film and the title, and res://game_files.json, the
## list of everything else: which chapter each file's in, its size and its
## sum. They're fetched from the "game-files" release, three at a time, while
## the notice and the opening film play, and the title waits for the chapters
## marked "start" (Packs.ready_to_play); the others come quietly after it, and
## Packs.need() waits for one if the player gets there first. A file's name
## changes only when what's in it does, so a new version of the game fetches
## what's changed and nothing else, and once they're here no connection is
## needed at all.
##
## Everything already here is put into the engine as the game opens, before
## anything else is loaded (Packs._init, the first autoload): from then on the
## game is exactly the one Godot exported. Without the list (the editor, the
## tests, the phone link) none of this does anything.

const LIST := "res://game_files.json"
const AT_ONCE := 3
const STALL := 25.0          # seconds with nothing arriving before a try is given up
const GIVE_UP := 4           # tries in a row with nothing arriving before the player's told
const ROOM := 200_000_000    # bytes to leave free on the device

## The names the game asks for places by (Packs.need), and the chapter each is in.
const CHAPTER_OF := {"solhaven": "chapter1"}

## The films that came with a chapter: {"midnight_1_4k.mp4": where it is}
static var films := {}

var dir := ""
var base := ""
var problem := ""            # why nothing's arriving, in words for the player ("" when all's well)
var _files: Array = []
var _chapters := {}
var _here := {}              # file -> true once it's whole
var _loaded := {}            # chapter -> true once its packs are in the engine
var _queue: Array = []
var _busy := {}              # file -> {"http", "at"}
var _bad := 0                # tries in a row with nothing arriving
var _hurry := 0


## Reads the list, and puts every chapter that's whole on this device into
## the engine. Called before the tree exists.
func setup() -> void:
	if not FileAccess.file_exists(LIST):
		return
	var list = JSON.parse_string(FileAccess.get_file_as_string(LIST))
	if not list is Dictionary:
		push_error("GameFiles: %s can't be read" % LIST)
		return
	_files = list.files
	_chapters = list.chapters
	base = String(list.base)
	# (a phone's Documents go into the owner's iCloud backup, which has no
	# business carrying what can be fetched again: Apple's rule is the caches)
	dir = OS.get_cache_dir().path_join("game_files") if OS.has_feature("ios") else ProjectSettings.globalize_path("user://game_files")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--files-from="):   # (tests: somewhere nearer than GitHub)
			base = a.trim_prefix("--files-from=")
		elif a.begins_with("--files-in="):
			dir = a.trim_prefix("--files-in=")
	DirAccess.make_dir_recursive_absolute(dir)
	for f in _files:
		if _size(_path(f)) == int(f.size):
			_here[f.file] = true
	for c in _chapters:
		if whole(c):
			_load(c)


## Is this a build whose chapters come apart from it?
func split() -> bool:
	return not _files.is_empty()


## The chapters the game can't open without.
func starters() -> Array:
	return _chapters.keys().filter(func(c) -> bool: return _chapters[c].start)


func title_of(chapter: String) -> String:
	return String(_chapters[chapter].title) if _chapters.has(chapter) else chapter


## Is all of a chapter on this device?
func whole(chapter: String) -> bool:
	for f in _files:
		if f.chapter == chapter and not _here.has(f.file):
			return false
	return true


## Is a chapter in the engine, ready to be played?
func loaded(chapter: String) -> bool:
	return _loaded.has(chapter) or not _chapters.has(chapter)


## [bytes here, bytes in all] of what these chapters had to fetch, counting
## what's on its way.
func progress(chapters: Array, already := 0) -> Array:
	var got := 0
	var all := 0
	for f in _files:
		if not f.chapter in chapters:
			continue
		all += int(f.size)
		if _here.has(f.file):
			got += int(f.size)
		elif _busy.has(f.file):
			got += mini(int(f.size), _busy[f.file].at + _coming(_busy[f.file]))
		else:
			got += mini(int(f.size), _size(_path(f) + ".part"))
	return [got - already, all - already]


## Bytes of these chapters that are here already.
func here(chapters: Array) -> int:
	var n := 0
	for f in _files:
		if f.chapter in chapters and _here.has(f.file):
			n += int(f.size)
	return n


## Starts fetching what these chapters are missing, those asked for last
## behind those asked for first. Returns at once.
func fetch(chapters: Array, first := false) -> void:
	var more := []
	for f in _files:
		if f.chapter in chapters and not _here.has(f.file) and not _busy.has(f.file):
			_queue.erase(f)
			more.append(f)
	_queue = more + _queue if first else _queue + more
	_pump()


## The player's pressed Try again: whoever's waiting between tries stops waiting.
func hurry() -> void:
	problem = ""
	_bad = 0
	_hurry += 1
	_pump()


## Puts a chapter's packs into the engine. False if one of them won't go in:
## it's thrown away, to be fetched again.
func put_in(chapter: String) -> bool:
	if loaded(chapter):
		return true
	if not whole(chapter):
		return false
	return _load(chapter)


## Clears out the last version's files, once this one's are all here.
func tidy() -> void:
	for c in _chapters:
		if not whole(c):
			return
	var mine := {}
	for f in _files:
		mine[f.file] = true
	for n in DirAccess.get_files_at(dir):
		if not mine.has(n):
			DirAccess.remove_absolute(dir.path_join(n))


## Where a film is: with its chapter's files, or in the app, where the
## device's own player `p` looks. "" if it's in neither.
static func film(p, file_name: String) -> String:
	if films.has(file_name):
		return films[file_name]
	return String(p.find_file(file_name)) if p != null else ""


func _load(chapter: String) -> bool:
	var ok := true
	for f in _files:
		if f.chapter != chapter:
			continue
		if f.has("film"):
			films[String(f.film)] = _path(f)
		elif not ProjectSettings.load_resource_pack(_path(f)):
			push_warning("GameFiles: %s won't open: fetching it again" % f.file)
			DirAccess.remove_absolute(_path(f))
			_here.erase(f.file)
			ok = false
	if ok:
		_loaded[chapter] = true
	return ok


func _path(f: Dictionary) -> String:
	return dir.path_join(String(f.file))


static func _size(path: String) -> int:
	var f := FileAccess.open(path, FileAccess.READ) if FileAccess.file_exists(path) else null
	return f.get_length() if f != null else 0


static func _coming(b: Dictionary) -> int:
	return b.http.get_downloaded_bytes() if is_instance_valid(b.http) else 0


func _pump() -> void:
	while is_inside_tree() and _busy.size() < AT_ONCE and not _queue.is_empty():
		var f: Dictionary = _queue.pop_front()
		if _here.has(f.file) or _busy.has(f.file):
			continue
		_busy[f.file] = {"http": null, "at": 0}
		_fetch(f)


func _wait(secs: float) -> void:
	var h := _hurry
	var until := Time.get_ticks_msec() + int(secs * 1000.0)
	while Time.get_ticks_msec() < until and h == _hurry:
		await get_tree().process_frame


## One file, until it's here: what's come so far is kept (".part") whatever
## happens to the connection, or to the app, and the next try asks for the rest.
func _fetch(f: Dictionary) -> void:
	var to := _path(f)
	var part := to + ".part"
	var piece := to + ".new"
	var size := int(f.size)
	while not _here.has(f.file):
		_join(part, piece)
		var at := _size(part)
		if at > size:
			DirAccess.remove_absolute(part)
			at = 0
		if at == size:
			# (off the main thread: tens of megabytes to add up)
			var sum := Thread.new()
			sum.start(func() -> String: return FileAccess.get_sha256(part))
			while sum.is_alive():
				await get_tree().process_frame
			if String(sum.wait_to_finish()) == String(f.sha256):
				DirAccess.rename_absolute(part, to)
				_here[f.file] = true
				break
			push_warning("GameFiles: %s came wrong: again from the start" % f.file)
			DirAccess.remove_absolute(part)
			at = 0
			_nothing("The game's files keep arriving damaged")
		var room := DirAccess.open(dir)
		if room != null and room.get_space_left() > 0 and room.get_space_left() < size - at + ROOM:
			problem = "There isn't enough room on this device: it needs about %.1f GB free" % (_left() / 1.0e9 + 0.3)
			await _wait(20.0)
			continue
		var came := await _try(f, piece, at)
		if came > 0:
			_bad = 0
			problem = ""
		else:
			_nothing("The game's files can't be reached")
			await _wait(minf(2.0 * pow(2.0, _bad / float(AT_ONCE)), 30.0))
	_busy.erase(f.file)
	_pump()


func _nothing(why: String) -> void:
	_bad += 1
	if _bad >= GIVE_UP:
		problem = why


func _left() -> int:
	var n := 0
	for f in _files:
		if not _here.has(f.file):
			n += int(f.size)
	return n


## One try at a file from byte `at` on, into `piece`: how much of it came.
func _try(f: Dictionary, piece: String, at: int) -> int:
	var http := HTTPRequest.new()
	http.use_threads = true
	http.download_file = piece
	http.download_chunk_size = 1 << 18
	add_child(http)
	_busy[f.file] = {"http": http, "at": at}
	var end := {"done": false, "code": 0}
	http.request_completed.connect(func(_result: int, code: int, _heads: PackedStringArray, _body: PackedByteArray) -> void:
		end.done = true
		end.code = code)
	var heads := PackedStringArray(["Range: bytes=%d-" % at]) if at > 0 else PackedStringArray()
	if http.request(base + String(f.file), heads) == OK:
		var last := 0
		var since := Time.get_ticks_msec()
		while not end.done:
			await get_tree().process_frame
			var now := http.get_downloaded_bytes()
			if now != last:
				last = now
				since = Time.get_ticks_msec()
			elif Time.get_ticks_msec() - since > int(STALL * 1000.0):
				http.cancel_request()
				break
	_busy[f.file] = {"http": null, "at": at}
	http.queue_free()
	var came := _size(piece)
	if end.code != 0 and not end.code in [200, 206]:
		DirAccess.remove_absolute(piece)   # (a page saying no, not the file)
		return 0
	if end.code == 200 and at > 0:
		DirAccess.remove_absolute(to_part(piece))   # (all of it again, not the rest)
	return came


static func to_part(piece: String) -> String:
	return piece.trim_suffix(".new") + ".part"


## Adds what a try brought to what was here before it.
static func _join(part: String, piece: String) -> void:
	if not FileAccess.file_exists(piece):
		return
	if not FileAccess.file_exists(part):
		DirAccess.rename_absolute(piece, part)
		return
	var from := FileAccess.open(piece, FileAccess.READ)
	var to := FileAccess.open(part, FileAccess.READ_WRITE)
	if from != null and to != null:
		to.seek_end()
		while from.get_position() < from.get_length():
			to.store_buffer(from.get_buffer(1 << 22))
	from = null
	to = null
	DirAccess.remove_absolute(piece)


## `-- --check-files=<list>` (tools/game_files.py writes the list): every file
## of the export read as the game reads it, against its sum. How many are
## missing or different.
static func check(list: String) -> int:
	var wrong := 0
	var n := 0
	for line in FileAccess.get_file_as_string(list).split("\n", false):
		n += 1
		var name := line.substr(33)
		if FileAccess.get_md5("res://" + name) != line.left(32):
			wrong += 1
			if wrong <= 10:
				print("GameFiles: %s is missing or different" % name)
	print("GameFiles: %d files of the export read, %d missing or different" % [n, wrong])
	return wrong if n > 0 else 1
