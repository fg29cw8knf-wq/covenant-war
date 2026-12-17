class_name PerfLog
extends Node
## The game's own record of how fast it ran, kept while it's played (24
## November, Gary: "Game taking a very long time to start", "running slow when
## Morrowen is talking", "really glitchy through Bram's battle", "sluggish and
## slow to respond to movement after Bram's bit"). Nothing here has a graphics
## card, so the frame rate on his Mac has never been seen from here, and the
## one-minute speed test (SpeedTest) has to be gone and run. This needs
## nothing run: every part of the game says where it is (PerfLog.at), and for
## each part the log keeps how long was spent there, the frame rate over it,
## the slowest second, every catch (a frame over CATCH s) and what size the
## frame-rate guard had the 3D at. It's written to user://speed_log.txt as the
## game goes (so a game that's closed, or dies, leaves it behind), the session
## before it is kept beside it (speed_log_last.txt), and Options has "Copy the
## speed log": pasted to a session, it says which part was slow, how slow, and
## on what machine.
##
##   PerfLog.at("snow: the walk")     # where the game is, from now
##   PerfLog.report()                 # the log so far, as text
##
## It costs a handful of sums a frame and one small file every SAVE_EVERY s.
##
## (9 December: Gary's first log from his iPhone. Its long catches all came
## where something was first drawn, but a log couldn't say so. Now each part
## and each catch says how many of the phone's shaders and pipelines were
## built then (RenderingServer's counts of pipeline compilations): a catch
## with "12 shaders built" is the phone building what it draws, one with none
## is the game's own work.)

const FILE := "user://speed_log.txt"
const LAST := "user://speed_log_last.txt"
## A frame longer than this is a catch (s), and is listed with where it came.
const CATCH := 0.12
const CATCHES_KEPT := 60
const SAVE_EVERY := 15.0

static var _me: PerfLog = null
static var place := "starting"
## place -> {secs, frames, low, worst, catches, size, loads}; `order`: as met.
static var parts := {}
static var order: Array = []
static var catches: Array = []     # ["<place>: <ms> ms at <s> s", ...], the last CATCHES_KEPT
## What the game is busy with, named by the work itself (busy()) and written
## after a catch as "(during: ...)" (16 December, Gary's Mac: "the game still
## keeps freezing and glitching"; the log had catches of 8 to 22 seconds
## under the title and in Bram's duel and nothing to say what they were).
## `doing` is what's going on now; `_doing_seen` everything named since the
## last frame was counted, since a step that starts and ends inside one
## frame is gone again by the time that frame is measured.
static var doing := ""
static var _doing_seen: Array = []
static var started_usec := 0

var _last_usec := 0
var _sec_t := 0.0
var _sec_frames := 0
var _save_t := 0.0
## (frames straight after a change of place are that place being made:
## counted as its load, not as its frame rate)
var _settle := 0
var _pipes_was := -1
## (16 December, Gary's log of the 02:17 build: fifteen catches in play, each
## "N shaders built" and nothing to say what they were, or which of the N
## held the picture up. Godot counts five kinds apart, and only some stop a
## frame; and what's being built is whatever came into the picture just
## before. Both are written with a catch now.)
var _kinds_was: Array = []
var _settle_kinds: Array = [0, 0, 0, 0, 0]
var _settle_from := 0


## Shaders and pipelines built so far this session (all kinds).
static func pipes_now() -> int:
	var n := 0
	for v in kinds_now():
		n += int(v)
	return n


## The same, each kind apart, in KINDS' order.
static func kinds_now() -> Array:
	var out: Array = []
	for k in [RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE,
			RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS,
			RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION]:
		out.append(int(RenderingServer.get_rendering_info(k)))
	return out


## What each kind is, as the log says it. The first three hold a frame up:
## built as a thing is first drawn, as it first comes into the scene, as its
## model loads. The flat pictures' are quick. The last is Godot tidying up
## behind the picture and stops nothing.
const KINDS := ["as it was drawn", "for something new in the scene", "for a model loading", "for flat pictures", "in the background"]


## "39 shaders built (6 as it was drawn, 2 for something new in the scene, 31
## in the background)"; "" for none.
static func built_text(kinds: Array) -> String:
	var n := 0
	var bits: Array = []
	for i in mini(kinds.size(), KINDS.size()):
		n += int(kinds[i])
		if int(kinds[i]) > 0:
			bits.append("%d %s" % [int(kinds[i]), KINDS[i]])
	if n <= 0:
		return ""
	return "%d shaders built (%s)" % [n, ", ".join(PackedStringArray(bits))]


## What came into the picture lately: [usec, instance id, name as it was].
## Every drawn thing as it joins the scene and as it's shown (a thing made
## ahead and hidden builds nothing until it's seen). NEW_KEPT of them.
static var _new: Array = []
const NEW_KEPT := 600
## How far back before a catch's frame "lately" goes (s), and how many are named.
const NEW_BEFORE := 1.5
const NEW_NAMED := 6
## `names` false: the catches as they were, with nothing named (a test's before).
static var names := true


func _on_node_added(n: Node) -> void:
	if not names or not (n is VisualInstance3D):
		return
	if (n as Node3D).is_visible_in_tree():
		_note(n)
	if not n.visibility_changed.is_connected(_on_shown.bind(n)):
		n.visibility_changed.connect(_on_shown.bind(n))


func _on_shown(n: Node) -> void:
	if is_instance_valid(n) and n.is_inside_tree() and (n as Node3D).is_visible_in_tree():
		_note(n)


static func _note(n: Node) -> void:
	_new.append([Time.get_ticks_usec(), n.get_instance_id(), String(n.name)])
	if _new.size() > NEW_KEPT:
		_new = _new.slice(NEW_KEPT / 3)


## A drawn thing's name for the log: what it is, and the first thing above it
## that the code gave a name to ("MeshInstance3D in TinyHand", "OmniLight3D
## HearthGlow"). Godot's own names for the unnamed ("@MeshInstance3D@41") say
## nothing.
static func _called(id: int, was: String) -> String:
	var o := instance_from_id(id)
	if o == null or not is_instance_valid(o) or not (o is Node):
		return "" if was.begins_with("@") else was
	var n := o as Node
	var kind := n.get_class()
	var own := String(n.name)
	if not own.begins_with("@"):
		return "%s %s" % [kind, own]
	var up := n.get_parent()
	var steps := 0
	while up != null and steps < 6:
		if not String(up.name).begins_with("@"):
			return "%s in %s" % [kind, String(up.name)]
		up = up.get_parent()
		steps += 1
	return kind


## What joined the picture or was shown from NEW_BEFORE s before `from_usec`
## until now: ", new: A, B, C and 12 more"; "" for nothing.
static func new_text(from_usec: int) -> String:
	if not names:
		return ""
	var since := from_usec - int(NEW_BEFORE * 1000000.0)
	var seen := {}
	var out: Array = []
	var more := 0
	for i in range(_new.size() - 1, -1, -1):
		var e: Array = _new[i]
		if int(e[0]) < since:
			break
		var what := _called(int(e[1]), String(e[2]))
		if what == "" or seen.has(what):
			continue
		seen[what] = true
		if out.size() < NEW_NAMED:
			out.append(what)
		else:
			more += 1
	if out.is_empty():
		return ""
	out.reverse()
	return ", new: " + ", ".join(PackedStringArray(out)) + ((" and %d more" % more) if more > 0 else "")


## Starts the log (Gfx.setup, once): the session before becomes LAST.
static func start(tree: SceneTree) -> void:
	if _me != null and is_instance_valid(_me):
		return
	if tree == null or OS.has_feature("web"):
		return
	started_usec = Time.get_ticks_usec()
	if FileAccess.file_exists(FILE):
		var was := FileAccess.get_file_as_string(FILE)
		var f := FileAccess.open(LAST, FileAccess.WRITE)
		if f != null:
			f.store_string(was)
			f.close()
	_me = PerfLog.new()
	_me.name = "PerfLog"
	_me.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child.call_deferred(_me)
	tree.node_added.connect(_me._on_node_added)


## Where the game is from now on ("snow: the walk", "attic", "duel").
static func at(where: String) -> void:
	if where == "" or where == place:
		return
	place = where
	Gfx.Guard.place(where)   # (each place has its own size for the 3D: the frame-rate guard's)
	if _me != null and is_instance_valid(_me):
		_me._settle = 3


## Names what the game is doing from now on ("making Ashford: its people",
## "Summon film orlanthe_full: opening"); "" when it's done.
static func busy(what: String) -> void:
	doing = what
	if what != "" and not _doing_seen.has(what):
		_doing_seen.append(what)
		if _doing_seen.size() > 4:
			_doing_seen.pop_front()


## What a catch is put down to: what was named in its frame, and what's going on.
static func _during() -> String:
	var all: Array = _doing_seen.duplicate()
	if doing != "" and not all.has(doing):
		all.append(doing)
	return "" if all.is_empty() else " (during: %s)" % "; ".join(PackedStringArray(all))


static func _part(where: String) -> Dictionary:
	if not parts.has(where):
		parts[where] = {"secs": 0.0, "frames": 0, "low": INF, "worst": 0.0, "catches": 0, "size": 0.0, "load": 0.0, "pipes": 0}
		order.append(where)
	return parts[where]


func _process(_delta: float) -> void:
	# (by the clock: slow motion and a test's set frame rate aren't the machine)
	var now := Time.get_ticks_usec()
	var real := (now - _last_usec) / 1000000.0 if _last_usec > 0 else 0.0
	_last_usec = now
	if real <= 0.0 or real > 30.0:
		return
	# (not while the window's in the background, where macOS slows it on purpose)
	if DisplayServer.get_name() != "headless" and not DisplayServer.window_is_focused():
		_sec_t = 0.0
		_sec_frames = 0
		return
	var p := _part(place)
	var kn := kinds_now()
	var kinds: Array = [0, 0, 0, 0, 0]
	var built := 0
	if _kinds_was.size() == kn.size():
		for i in kn.size():
			kinds[i] = int(kn[i]) - int(_kinds_was[i])
			built += int(kinds[i])
	_kinds_was = kn
	_pipes_was = pipes_now()
	p.pipes = int(p.get("pipes", 0)) + built
	var during := _during()
	_doing_seen.clear()
	var frame_from := now - int(real * 1000000.0)
	if _settle > 0:
		# (a place coming up is a wait too: the taproom's was 5.5 s on Gary's
		# Mac, in no list. Once it's up, a long one is put with the catches,
		# with what was built in it and what was new.)
		if _settle_from == 0:
			_settle_from = frame_from
			_settle_kinds = [0, 0, 0, 0, 0]
		for i in kinds.size():
			_settle_kinds[i] = int(_settle_kinds[i]) + int(kinds[i])
		_settle -= 1
		p.load += real
		if _settle == 0:
			if float(p.load) > COME_UP:
				var bt := built_text(_settle_kinds)
				_catch("%s: %.1f s to come up%s%s%s" % [place, float(p.load), (", " + bt) if bt != "" else "", during, new_text(_settle_from)])
			_settle_from = 0
		return
	p.secs += real
	p.frames += 1
	p.worst = maxf(float(p.worst), real)
	p.size += Gfx.Guard.scale_now() * real
	if real > CATCH:
		p.catches += 1
		var bt := built_text(kinds)
		_catch("%s: %d ms at %d s%s%s%s" % [place, roundi(real * 1000.0), roundi((now - started_usec) / 1000000.0),
			(", " + bt) if bt != "" else "", during, new_text(frame_from) if built > 0 or real > NAMED_OVER else ""])
	_sec_t += real
	_sec_frames += 1
	if _sec_t >= 1.0:
		p.low = minf(float(p.low), _sec_frames / _sec_t)
		_sec_t = 0.0
		_sec_frames = 0
	_save_t += real
	if _save_t >= SAVE_EVERY:
		_save_t = 0.0
		save()


## A place that takes longer than this to come up is listed with the catches (s).
const COME_UP := 0.5
## A catch with nothing built names what was new only if it's this long (s):
## the short ones are the game's own work, and the list is long enough.
const NAMED_OVER := 0.5


static func _catch(line: String) -> void:
	catches.append(line)
	if catches.size() > CATCHES_KEPT:
		catches.pop_front()


func _notification(what: int) -> void:
	# (as the window's closed, and as a phone puts the game away)
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		save()


static func save() -> void:
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f != null:
		f.store_string(report())
		f.close()


## The machine, in a line or two: what it is, what it's drawing on and at
## what size, and how the picture's set.
static func machine() -> String:
	var mem: Dictionary = OS.get_memory_info()
	var gb := float(mem.get("physical", 0)) / 1073741824.0
	var free := float(mem.get("available", mem.get("free", 0))) / 1073741824.0
	var screen := DisplayServer.screen_get_size() if DisplayServer.get_name() != "headless" else Vector2i.ZERO
	var win := DisplayServer.window_get_size() if DisplayServer.get_name() != "headless" else Vector2i.ZERO
	var out := "%s %s · %s (%d cores) · %s · memory %.0f GB (%.1f free)" % [OS.get_name(), OS.get_version(), OS.get_processor_name(),
		OS.get_processor_count(), RenderingServer.get_video_adapter_name(), gb, free]
	out += "\nscreen %dx%d, window %dx%d, %s" % [screen.x, screen.y, win.x, win.y, RenderingServer.get_current_rendering_method()]
	out += " · smoothing %s · Best picture %s · 3D at %d%%%s" % ["on" if Gfx.Guard.on() else "off", "on" if Gfx.Best.on() else "off",
		roundi(Gfx.Guard.scale_now() * 100.0), ", no bounce light" if Gfx.Guard.lean else ""]
	var tex := float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)) / 1048576.0
	var vid := float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)) / 1048576.0
	out += "\npictures held %d MB, graphics memory %d MB, the game's own %d MB" % [roundi(tex), roundi(vid), roundi(OS.get_static_memory_usage() / 1048576.0)]
	return out


## The whole log as text: the build, the machine, the launch, then a line a
## part of the game in the order they were met, and the catches.
static func report() -> String:
	var lines: Array = []
	lines.append("The Covenant War speed log · build %s · %s" % [Packs.build_label(), Time.get_datetime_string_from_system(false, true)])
	lines.append(machine())
	var marks: Array = Game.settings.get(LaunchLog.MARKS, [])
	if not marks.is_empty():
		lines.append("launch: " + " · ".join(PackedStringArray(marks)))
	lines.append("")
	for where in order:
		var p: Dictionary = parts[where]
		if float(p.secs) < 0.5:
			continue
		var fps := float(p.frames) / maxf(0.001, float(p.secs))
		var low := float(p.low) if float(p.low) < INF else fps
		var line := "%s: %d s at %d fps (slowest second %d), 3D at %d%%" % [where, roundi(float(p.secs)), roundi(fps), roundi(low),
			roundi(float(p.size) / maxf(0.001, float(p.secs)) * 100.0)]
		if int(p.catches) > 0:
			line += ", %d catches (longest %d ms)" % [int(p.catches), roundi(float(p.worst) * 1000.0)]
		if float(p.load) > 0.25:
			line += ", %.1f s to come up" % float(p.load)
		if int(p.get("pipes", 0)) > 0:
			line += ", %d shaders built" % int(p.pipes)
		lines.append(line)
	if not catches.is_empty():
		lines.append("")
		# (a line each since 16 December: each says what was built and what was new)
		lines.append("catches:")
		for c in catches:
			lines.append("  " + String(c))
	return "\n".join(PackedStringArray(lines)) + "\n"


## This session's log and the one before it, and the speed test's last result
## if there is one: what "Copy the speed log" puts on the clipboard.
static func everything() -> String:
	var out := report()
	if FileAccess.file_exists(LAST):
		out += "\n--- the time before ---\n" + FileAccess.get_file_as_string(LAST)
	if FileAccess.file_exists(SpeedTest.FILE):
		out += "\n--- the speed test ---\n" + FileAccess.get_file_as_string(SpeedTest.FILE)
	return out
