extends Node
## The story duels the play-through used to settle by itself, played out on
## the real duel screen (3 December, the story critic's 47, Gary's "apply all
## the critics suggestions"): Tam's and Nell's friendly games, Bram's lesson
## in the shelter, and Solhaven's four sworn side duels (the Sergeant, Fen,
## Pip's runner, Hale's stand-in). The computer plays both sides with each
## duel's rule in force, as the Chapter 1 duels test does; each prints how it
## went and how many turns it took, so the critic can judge the duels too:
##   STORY DUEL <name>: <won|lost> in <n> turns (<why>)
## With a screen (xvfb), stills at 2, 9 and 30 seconds and at the result.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 \
##       res://tests/story_duels_test.tscn -- <out_dir> [tam|nell|lesson|mercy|fen|pip|hale]
##   godot --headless res://tests/story_duels_test.tscn -- <out_dir>     # just the counts
## Ends "STORY DUELS: PASS" (every duel finished) or "STORY DUELS: <n> FAILED".

var out := "user://"
var layer: CanvasLayer
var fails := 0
var n := 0
var Ashford: GDScript
var Side: GDScript

const ALL := ["tam", "nell", "hob", "rematch", "lesson", "mercy", "fen", "pip", "hale"]   # (16 December: Hob's evening game and Corin's rematch)
const NAMES := {"tam": "Tam's friendly game", "nell": "Nell's friendly game", "hob": "Hob's evening game", "rematch": "Corin's rematch by the carts", "lesson": "Bram's lesson in the shelter",
	"mercy": "the Sergeant (Under the Bridge)", "fen": "Fen", "pip": "Pip's errand", "hale": "Hale's stand-in (the barracks yard)"}


var _normal := false
var _own_deck: Array = []
const ASHFORD_FREE := ["tam", "nell", "hob", "rematch"]

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0] if args.size() > 0 else "user://"
	var only := args[1] if args.size() > 1 else ""
	Ashford = load("res://scripts/world/areas/ashford.gd")
	Side = load("res://scripts/world/areas/solhaven/solhaven_side.gd")
	Game.new_game("Rowan", "tidegrove")
	for f in ["ash_marked", "first_deck", "bram_deck", "ash_won_lantern"]:
		Game.set_flag(f)
	Game.settings["duel_3d"] = true
	# (16 December, late: Ashford's four free duels are played with Bram's
	# memories on, as a first-time player meets them: whatever the Lantern
	# Duel teaches is already learned, and each memory shown goes in the
	# record, for the critic and for anyone asking "did that line come up")
	_learn_all(Ashford.LESSON)
	Game.learn("rite", "Rites", "Bram", "")   # (taught as the Bulwark is cast there, not by a step's "learn")
	if not Game.v2.is_empty():
		_own_deck = (Game.v2.get("deck", []) as Array).duplicate()
	# (4 December, the critic's fourth review, 21: "normal" plays them at the
	# Normal battle speed, as a new player has it, for judging the words on
	# the field; stills every 6 s of the first minute then)
	if args.has("normal"):
		Game.settings["duel_speed"] = 1.0
		Game.settings["debug_autoplay_speed"] = 1.0
		_normal = true
	layer = CanvasLayer.new()
	add_child(layer)
	var tally := []
	for which in ALL:
		if only == "" or only == which:
			tally.append(await _one(which))
	print("STORY DUELS: turns %s" % ", ".join(PackedStringArray(tally)))
	print("STORY DUELS: %s" % ("PASS" if fails == 0 else "%d FAILED" % fails))
	get_tree().quit(0 if fails == 0 else 1)


## Everything a lesson teaches by name, learned ("learn": id on a step).
func _learn_all(v) -> void:
	if v is Dictionary:
		if v.has("learn"):
			Game.learn(String(v.learn), "The Lantern Duel", "Bram", String(v.get("say", "")))
		for k in v:
			_learn_all(v[k])
	elif v is Array:
		for x in v:
			_learn_all(x)


func _spec(which: String) -> Dictionary:
	match which:
		"tam":
			Game.area = "ashford"
			return Ashford.duel_spec({"id": "tam_friendly"})
		"nell":
			Game.area = "ashford"
			return Ashford.duel_spec({"id": "nell_friendly"})
		"hob":
			Game.area = "ashford"
			return Ashford.duel_spec({"id": "hob_friendly"})
		"rematch":
			Game.area = "ashford"
			return Ashford.duel_spec({"id": "corin_rematch"})
		"lesson":
			Game.area = "thornwood"
			return Prologue.practice_duel_spec(String(Game.starter))
	Game.area = "solhaven"
	return Side.duel_spec(which)


func _one(which: String) -> String:
	print("--- ", which)
	Game.settings["debug_autoplay"] = true
	# (Ashford's four: Bram's twelve with the Salamander in, and his memories
	# on; every other duel as it always was here, with the deck new_game gave)
	var free := ASHFORD_FREE.has(which)
	Game.settings["debug_autoplay_memories"] = free
	if not Game.v2.is_empty():
		Game.v2["deck"] = (Ashford.AFTERNOON_DECK if free else _own_deck).duplicate()
	var spec := _spec(which)
	var ds := DuelScreen.new().configure(spec)
	layer.add_child(ds)
	var shot_at := [2.0, 9.0, 30.0] if not _normal else [2.0, 8.0, 14.0, 20.0, 26.0, 32.0, 38.0, 44.0, 50.0, 56.0]
	var t := 0.0
	var r := [""]
	ds.finished.connect(func(x: String) -> void: r[0] = x)
	while r[0] == "" and t < 900.0:
		await _wait(0.25)
		t += 0.25
		if ds.banner_waiting:
			ds.tap_banner()
		if ds.tutor != null and ds.tutor.blocking:
			ds.tutor._tapped.emit()
		if not shot_at.is_empty() and t >= shot_at[0]:
			shot_at.pop_front()
			await _shot("%s_%d" % [which, int(t)])
		if ds.game != null and ds.game.over and r[0] == "":
			for b in ds.find_children("*", "Button", true, false):
				var bt := b as Button
				if bt.is_visible_in_tree() and bt.text in ["Continue", "Again", "Try again", "Back to the Lab"]:
					await _shot("%s_result" % which)
					bt.pressed.emit()
					break
	var g: DuelGame = ds.game
	var ok := g != null and g.over
	var how := "unfinished"
	if ok:
		how = "won" if g.winner == 0 else ("a draw" if g.winner == 2 else "lost")
	var line := "STORY DUEL %s: %s in %d turns (%s)" % [NAMES.get(which, which), how, g.turn if g != null else 0, g.win_reason if g != null else ""]
	print(line)
	PlayRecord.note("turns", "", line)
	if not ok:
		print("STORY DUELS FAIL: %s didn't finish" % which)
		fails += 1
	if is_instance_valid(ds):
		ds.queue_free()
	Game.settings["debug_autoplay"] = false
	await _wait(0.3)
	return "%s %d" % [which, g.turn if g != null else 0]


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _shot(label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	n += 1
	get_viewport().get_texture().get_image().save_png(out.path_join("%02d_%s.png" % [n, label]))
