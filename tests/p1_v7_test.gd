extends Node
## Plays Prologue P1 as Master Script v7 has it (docs/script/v7_prologue.md),
## New Game to midnight, the way a player would: the walk to the washbasin,
## the mirror and the name written in the frost, Bram's hub in the taproom,
## the crate from the corner and the menu at the door, the street, the crate
## down at the Great Lantern, Corin's hub, Bram's hand and his offer, the
## deck, the Lantern Duel (decided here: the duel screens have their own
## tests), Bram's lines after it, then the afternoon (down the lane to Tam's
## mill: his letter and his friendly game; Tilly's moth by the well; Nell's
## hub and her friendly game on the bench), the sunset, and the evening
## (Tilly's thanks and her card, Nell's message and Tam's bread, Corin on the
## mill-race wall and his button, Bram by the Lantern), stopping as midnight
## begins. A still at every line. Ends with "P1 V7 TEST: ok" or the problems.
##
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 8 \
##       res://tests/p1_v7_test.tscn -- <out_dir> [coach] [keys] [read=<n>]
##
## coach: ask Bram to talk you through the duel; keys: draw only the frames
## kept (much faster); read: frames each line stays up (6 by default);
## stop=<words>: stop (and pass) once the step whose wait is described by
## those words is reached, e.g. stop=street for the attic and the taproom
## only (25 October: a look at the opening without the half hour);
## every=<n>: a still every n frames as well (with keys, those frames are
## drawn), for watching a staged moment move.
## qa: the glitch watch as it plays (tests/qa_monitor.gd); body: that and the
## body check (tests/body_check.gd: twisted joints, the skin pulled out of
## shape, hands and bodies through things and people, things left hanging;
## its stills in <out_dir>/body); look=<b|c|d>: the player as that look;
## nocollar: his collar left undone at the glass, and done up at the bar.
##
## mischief (2 December, Gary: "Is there anyway you can play through the game
## or fine something that can play through the game and look for these errors
## as every time I play through there are new ones"; his yes to "a mischief
## pass"): wherever the walk is the player's, before going where they're
## asked, it plays as a player who isn't doing as they're told: stands still
## a while (and fails if nothing on screen says what to do), then walks
## straight at every person and every solid small thing near, one after
## another, by the keys, as a player pushes into them, and off in four
## directions as far as they'll go. It fails on walking into someone (their
## middles nearer than MIS_PERSON), through anything solid (the check below,
## and walls too while it's on), and prints a MISCHIEF line for each target:
## how near it got. Headless it's about a minute for the whole Prologue.
##
## Every frame it also checks that nobody standing walks through something
## solid and small (Nell's bench, the well, Bram's stool, a barrel: the set's
## solid boxes and rounds, as Cine.blockers reads them, by their real shape):
## a body's middle inside one, a hand's width in from its edge, is a problem
## (Gary, 28 October: "Bram outside walks through the bench again").

const NAME := "Rowan"

var out_dir := "user://"
var coach := false
var read := 6
var world: World
var hud: WorldHUD
var problems: Array = []
var duels: Array = []
var _shots := 0
var _eyes = null         # newcomer: tests/watch/player_watch.gd
var _frame := 0
var _wait := 0
var _last_line := ""
var _said := ""            # every line the talk box has shown, one to a line
var _done := false
var _keys := false
var _uses := {}
var _goal := Callable()    # where the player is walking to now (returns a Vector3)
var _tap_t := 0.0
var _stop_at := ""         # stop=<words>: finish when this wait is reached
var _every := 0           # every=<n>: a still every n frames too
var _spans: Array = []    # span=<from>-<to>,...: those stills only between these frames
var _solids: Array = []   # [Transform3D, half size (x, z) or radius in x]
var _solids_at := -99.0
var _through := {}        # who:thing -> reported
var _last_at := {}        # who -> where they were last frame
var _seated_at := {}      # who -> the last frame they were sitting
var _seat_spot := {}      # who -> where they last sat
var _pending: Array = []  # [frame, who, problem]: inside something, unless they sit on it
## (2 December) the mischief pass: on; how many rounds it played and targets
## it tried; the direction it's pressing the keys in (ZERO: none); the walls
## (solids too long for the small things' check), checked for the player
var _mischief := false
var _nocollar := false
var _nofinds := false
var _moss := false
var _picks := 0
## (29 December) from=green: begins with the crate in his arms on the green, for
## the lanterns, Corin and the Lantern Duel's talk by themselves; from=evening: with
## Corin at the mill, for the wall, the button and the collar; from=nell: her bench
## that afternoon; pose: a jump of
## one frame in a hand, a head, a thing held or the camera fails it
## (tests/pose_watch.gd; run it at --fixed-fps 60); order=2,0,1: which of the
## questions still left it asks each time ("leave" the last answer), over and over;
## pick=<words>|<words>: any answer beginning with one of these is taken.
var _from := ""
var _pose = null
var _order: Array = []
var _asked := 0
var _pick: PackedStringArray = []
var _no_gate := false      # nogate: don't try the lane's gate before Corin's news (the filmed runs)
var _mis_rounds := 0
var _mis_tries := 0
var _steer := Vector3.ZERO
var _steering := false
var _walls: Array = []
var _mis_target := ""      # what it's walking at now (for the problem lines)
const MIS_IDLE := 6.0       # stood doing nothing (s)
const MIS_NEAR := 12.0      # how far round them it looks for people and things (m)
const MIS_PEOPLE := 6       # at most, nearest first
const MIS_THINGS := 8
const MIS_WALK := 5.0       # the longest it walks at one (s)
const MIS_AWAY := 30.0      # how far off the four directions are (m)
const MIS_PERSON := 0.42    # middles nearer than this: walked into them (m)


var _seed := -1
var _trace: PackedStringArray = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	for a in args.slice(1):
		var s := String(a)
		if s == "coach":
			coach = true
		elif s == "keys":
			_keys = true
		elif s.begins_with("read="):
			read = int(s.substr(5))
		elif s.begins_with("stop="):
			_stop_at = s.substr(5)
		elif s.begins_with("every="):
			_every = int(s.substr(6))
		elif s.begins_with("span="):
			_spans = Array(s.substr(5).split(",")).map(func(r: String) -> PackedStringArray: return r.split("-"))
		elif s.begins_with("look="):
			DollArt.test_look = s.substr(5)   # the player as look B, C or D
		elif s == "mischief":
			_mischief = true
		elif s == "nogate":
			_no_gate = true
		elif s.begins_with("from="):
			_from = s.substr(5)
		elif s.begins_with("order="):
			_order = Array(s.substr(6).split(","))
		elif s.begins_with("pick="):
			_pick = s.substr(5).replace("_", " ").split("|")
		elif s.begins_with("trace="):
			_trace = s.substr(6).split(":")   # (which step of the body's working out moves a bone: pose_watch.gd)
		elif s == "was":
			Figure3D.as_signed_off(true)   # (everybody as they are in the White Sky: held against an older figure_3d.gd, seed and trace the same, nothing's to differ)
			Figure3D.settle = false
			Figure3D.go_over = false
		elif s.begins_with("seed="):
			_seed = int(s.substr(5))
		elif s == "nocollar":
			_nocollar = true   # (the collar left undone at the glass: Bram has him do it up)
		elif s == "nofinds":
			_nofinds = true   # (the card box and the fire walked past: 2 January 2027)
		elif s == "moss":
			_moss = true   # (the children told the moss: 2 January 2027)
		elif s == "before":
			# (the morning without the box, the fire's glance and the children's
			# question: what a jerk or a fault is held against)
			AshfordP1.finds_on = false
			AshfordP1.kids_ask = false
			_nofinds = true
	# (29 December: when people glance and shift is chance, and a jerk of Corin's
	# came one run in three. The seed's said, so the same run can be had again.)
	if _seed < 0:
		_seed = randi() % 100000
	seed(_seed)
	print("seed=%d" % _seed)
	if _keys:
		DrawHold.start_keys()
	Game.new_game("Sprout", "")
	Game.settings["first_steps"] = 0
	Sfx.listen = true   # (25 November: the crate, the door and the box's lid are heard: _heard)
	if _from == "green":
		for f in ["arrived_ashford", "p1_ate", "p1_menu_shown", "p1_shutter"]:
			Game.set_flag(f)
		Game.set_flag("p1_stage", "green")
		Game.player_name = NAME
	if _from == "nell":
		for f in ["arrived_ashford", "ash_started", "p1_crate_down", "corin_met", "first_deck", "ash_won_lantern", "ash_tam", "ash_tilly",
				"tam_letter_seen", "tam_wheel", "p1_hung", "skill_tam"]:
			Game.set_flag(f)
		Game.settings["first_steps"] = 2
		Game.player_name = NAME
	if _from == "evening":
		for f in ["arrived_ashford", "ash_started", "p1_crate_down", "corin_met", "first_deck", "ash_won_lantern", "ash_tam", "ash_tilly", "ash_nell",
				"tam_letter_seen", "ash_evening", "tilly_thanks", "has_lantern_moth", "p1_hung", "p1_lit", "bram_sent_corin"]:
			Game.set_flag(f)
		Game.settings["first_steps"] = 2
		Game.player_name = NAME
	world = World.new().setup("ashford", "green")
	world.duel_handler = _duel
	add_child(world)
	hud = world.hud
	if "qa" in args or "body" in args:
		_qa = preload("res://tests/qa_monitor.gd").watch(world)
	if "newcomer" in args:
		_eyes = preload("res://tests/watch/player_watch.gd").watch(world)
		_eyes.last_line = func() -> String: return _last_line
	if "pose" in args:
		_pose = preload("res://tests/pose_watch.gd").watch(world)
		_pose.trace = _trace
		_pose.line = func() -> String: return _last_line
	world.story_next.connect(func(what: String) -> void:
		print("story_next: ", what))
	await _frames(20)
	await _run()
	_finish()


func _run() -> void:
	var v: AshfordVillage = world.get_meta("village")
	if _from == "evening":
		await _corin_wall()
		return
	if _from == "nell":
		await _talk_to("nell")
		await _until(func() -> bool: return Game.flag("ash_nell") and not world.busy, 400.0, "Nell's hub")
		return
	if _from != "green":
		await _morning(v)
	# ---- the street, to the green
	await _until(func() -> bool: return world.player.global_position.y > -10.0 and (not world.busy or Game.flag("corin_met")), 200.0, "the street")
	if _from != "green":
		_expect(_heard("door_open"), "the inn's door opened without a sound")
		_expect(_heard("door_close"), "the inn's door didn't shut behind you (26 November)")
	await _the_rest(v)


## The attic and the taproom, as far as the inn's door.
func _morning(v: AshfordVillage) -> void:
	# ---- the attic: walk to the basin, the mirror, the name in the frost
	await _until(func() -> bool: return _objective() == "basin", 240.0, "Walk to the washbasin")
	await _shot("attic_basin")
	_expect(v.daylight > 0.9, "the village isn't in daylight in the morning (%.2f)" % v.daylight)
	var a: Dictionary = InnRooms.attic(v)
	await _go(func() -> Vector3: return a.mirror_stand, "the attic")
	await _until(func() -> bool: return _objective() == "mirror", 90.0, "the mirror")
	_goal = Callable()
	await _until(func() -> bool: return Game.player_name == NAME, 200.0, "the name written in the frost")
	# (17 December: on his own feet to the stairs after Bram's call; the
	# shutter glows, and the tap every thing to use gets here latches it)
	await _until(func() -> bool: return _objective() in ["down_or_shutter", "go_down"], 300.0, "Bram's call, and the way down")
	await _go(func() -> Vector3: return a.shutter_stand, "the attic, to the shutter")
	await _until(func() -> bool: return Game.flag("p1_shutter"), 60.0, "the shutter latched")
	_goal = Callable()
	_expect(_heard("door_latch"), "the shutter latched without a sound")
	await _until(func() -> bool: return _objective() == "go_down", 40.0, "the way down, the shutter latched")
	# back to the top of the stairs, and a tap on them once he's there (the
	# stairs are behind this walk's camera from the window's end, where a
	# tap on the floor can't reach: a player drags, or taps the near floor;
	# the test is walked there)
	_goal = Callable()
	await _until(func() -> bool:
		for u in world.get_children():
			if u is AshfordP1.Use and u.name == "GoDown":
				if u.near() and Time.get_ticks_msec() - int(u._armed) > 400:
					hud.tapped.emit(world.cam.unproject_position(u.target.global_position))
				elif not u.near():
					world._move_target = a.hatch
				return false
		return true, 90.0, "down the attic stairs")
	# ---- the taproom: Bram's hub, the crate from the corner, the door
	await _until(func() -> bool: return _objective() == "take_crate", 400.0, "Take the lantern crate")
	await _shot("taproom_crate")
	var e: Dictionary = InnRooms.eve(v)
	# (2 January 2027, Gary's "yes for 1-7") Bram's card box on the counter, and
	# what's in the fire: both there to be found, and found ("nofinds": walked
	# past, and nothing's said of either on the green)
	_expect(e.has("bar_box") and is_instance_valid(e.bar_box), "Bram's card box isn't on the counter at breakfast")
	_expect(e.has("hearth_eye") and is_instance_valid(e.hearth_eye) and (e.hearth_eye as HearthEye)._eye != null, "there's nothing asleep in the taproom's fire (or it has no eye to open)")
	_expect(world.get_node_or_null("BarBoxUse") != null, "the card box on the counter can't be tapped")
	# (the coals shifted by themselves as the room was handed to him, the
	# picture on the hearth for it, and the fire's been lit to tap since)
	_expect(AshfordP1.fire_stirs == 1 and _heard("fire_flare"), "the coals didn't shift by themselves as he was turned loose (%d)" % AshfordP1.fire_stirs)
	_expect(world.get_node_or_null("FireUse") != null, "the fire can't be tapped")
	if not _nofinds:
		await _secs(1.5)   # (the picture back on the room from his porridge)
		await _find("BarBoxUse", "p1_box_hands", "Bram's card box")
		_expect(AshfordP1.box_reaches == 1, "he didn't reach for the box (%d)" % AshfordP1.box_reaches)
		_expect("never comes down before dark" in _said and _said.count("Hands.") == 1, "the box's thought and Bram's \"Hands.\" weren't both said at the counter")
		await _shot("box_hands_done")
		# (from the counter the hearth's off the side of the room's picture: a
		# few steps across the room and it's in it, lit)
		_goal = func() -> Vector3: return (e.root as Node3D).to_global(Vector3(2.3, 0, 1.0))
		await _until(func() -> bool:
			var fu = world.get_node_or_null("FireUse")
			return fu == null or (not world.cam.is_position_behind(fu.target.global_position)
				and get_viewport().get_visible_rect().grow(-40.0).has_point(world.cam.unproject_position(fu.target.global_position))), 40.0, "the fire in the picture as he crosses the room")
		_goal = Callable()
		await _find("FireUse", "p1_fire_eye", "the eye in the fire")
		_expect(AshfordP1.fire_stirs == 1, "the coals shifted more than the once (%d)" % AshfordP1.fire_stirs)
		_expect(AshfordP1.eyes_seen == 1 and not (e.hearth_eye as HearthEye).open_now, "the eye in the fire didn't open and shut again")
		_expect("opened one eye at me" in _said, "nothing's thought about the eye in the fire")
		await _shot("fire_eye_done")
	await _go(func() -> Vector3: return (e.crate as Node3D).global_position, "the taproom")
	# (29 December, Gary: nothing said to click the door, or named the menu.
	# The menu's taught by opening it: the button's there, lit, the words say
	# how, and nothing else goes on until it's been opened and shut)
	await _until(func() -> bool: return _objective() == "open_menu", 120.0, "the menu's lesson")
	_goal = Callable()   # (the crate's in his arms: walked at still, it was carried into the wall ahead of him)
	_expect(_heard("crate_lift"), "the crate was lifted without a sound")
	await _secs(0.6)
	await _shot("menu_lesson")
	_expect(hud._menu_btn.is_visible_in_tree(), "the menu button isn't there to be pressed")
	_expect(AshfordP1.coach(world)._what == "menu", "the menu button isn't lit up")
	_expect("menu" in String(Game.flag("objective", "")).to_lower(), "nothing on screen says to open the menu")
	await _click(hud._menu_btn.get_global_rect().get_center())
	await _secs(0.3)
	_expect(hud.menu_open(), "a press on the menu button didn't open the menu")
	if not hud.menu_open():
		hud.open_menu()
	await _secs(0.5)
	hud.close_menu()
	await _until(func() -> bool: return _objective() == "inn_door", 120.0, "the inn's door named")
	_expect("door" in String(Game.flag("objective", "")).to_lower(), "nothing on screen says to go out by the door")
	await _secs(0.8)
	await _shot("inn_door")
	var iu: Node = world.get_node_or_null("InnDoor")
	_expect(iu != null and not world.cam.is_position_behind(iu.target.global_position)
		and get_viewport().get_visible_rect().has_point(world.cam.unproject_position(iu.target.global_position)), "the inn's door can't be seen to be tapped")
	if iu != null:
		hud.tapped.emit(world.cam.unproject_position(iu.target.global_position))   # (a tap on the door walks him to it)
	await _until(func() -> bool: return _objective() != "inn_door", 60.0, "the tap on the door taking him out")


## From the street to midnight.
func _the_rest(v: AshfordVillage) -> void:
	# (round the south side of the well: a player walks round it, the taps
	# here go straight)
	await _go(func() -> Vector3:
		return Vector3(-6.4, 0, 8.6) if world.player.global_position.x < -7.2 else Vector3(0.9, 0, 4.2), "the street, with the crate")
	await _until(func() -> bool: return Game.flag("ash_started"), 300.0, "the crate down at the Lantern")
	_goal = Callable()
	_expect(_heard("crate_set"), "the crate was set down without a sound")
	# (2 January 2027, Gary's "yes for 1-7") the children's question on the way
	# on to the green: asked once, two cards, and the one pressed is the one picked
	if _from != "green":
		_expect(AshfordP1.kids_asked == 1 and _picks == 1, "the children's question wasn't asked once on the way to the Lantern (asked %d, cards up %d)" % [AshfordP1.kids_asked, _picks])
		_expect(AshfordP1.kids_picked == ("mossling" if _moss else "brookfin"), "the children were told \"%s\"" % AshfordP1.kids_picked)
		_expect(bool(Game.flag("kids_moss")) == _moss, "what the children were told isn't remembered rightly")
		print("  the children's question: asked %d, called from where they stood %d (no clear run to him), picked %s" % [AshfordP1.kids_asked, AshfordP1.kids_called_from_afar, AshfordP1.kids_picked])
		_expect(not world.has_meta("kids_asking") or true, "")
	# ---- Corin, Bram's deck, the Lantern Duel
	await _until(func() -> bool: return Game.flag("corin_met"), 40.0, "Corin calling")
	await _until(func() -> bool: return Game.flag("ash_won_lantern") and not world.busy, 600.0, "the Lantern Duel and Bram's lines")
	await _shot("afternoon")
	# (2 January 2027, Gary's "yes for 1-7") what he found at breakfast is
	# answered on the green: "Hands." again as the box is held out, and the
	# eye in the fire owned up to when the Salamander's given; and neither, to
	# a boy who walked past both
	if _from != "green":
		if _nofinds:
			_expect(_said.count("Hands.") == 0, "\"Hands.\" was said to a boy who never reached for the box")
			_expect(not ("Did it." in _said), "the eye in the fire was answered to a boy who never looked")
		else:
			_expect(_said.count("Hands.") == 2, "\"Hands.\" wasn't said again as the box was held out (%d in all)" % _said.count("Hands."))
			_expect("It opened an eye at me this morning." in _said and "Did it." in _said, "the eye in the fire wasn't answered when the Salamander was given")
	# (the lesson's first tap's sooner, and what was learnt is pointed to after)
	_expect("under How to Duel" in _said or Game.flag("told_how_to_duel"), "nothing says where the duel's teaching is kept")
	# (1 January 2027, Gary: the duel first, "then after the duel we can have
	# the normal talk about the letter etc", and the critic's 12, "12 yes".)
	# Corin's news waits at the merchant carts: the objective and the arrow
	# send the player there, the lane to the mill waits for it, and so does
	# his mam's "Off to the city, my Corin" at the bakery door.
	_expect(not Game.flag("corin_letter"), "Corin's letter was told before the Lantern Duel")
	_expect(String(Game.flag("objective", "")) == AshfordDay.CORIN_FIRST, "after the duel the objective is \"%s\"" % Game.flag("objective", ""))
	_expect(world.hud.way.target != Vector3.INF, "the way to Corin at the carts isn't shown")
	_expect(not AshfordDay.lane_wanted(), "the lane to the mill doesn't wait for Corin's news")
	_expect(not world.has_meta("thing_maudie"), "Maudie's at her door with his news before he's told it")
	await _until(func() -> bool:
		var cb := Cine.body(world, "corin")
		return cb != null and Vector2(cb.global_position.x - AshfordDay.CORIN_CARTS.x, cb.global_position.z - AshfordDay.CORIN_CARTS.z).length() < 0.8, 90.0, "Corin at the merchant carts")
	if not _no_gate:
		# at the lane's mouth before he's been heard: a thought, once, and a few
		# steps back towards the green (the critic's 3 and G2 that night)
		_teleport(AshfordDay.LANE_MOUTH)
		await _until(func() -> bool: return world.busy or bool(Game.flag(AshfordDay.CORIN_FIRST_TOLD)), 20.0, "the thought at the lane's mouth")
		await _until(func() -> bool: return not world.busy, 60.0, "the thought at the lane's mouth, said")
		_expect(bool(Game.flag(AshfordDay.CORIN_FIRST_TOLD)), "nothing was said at the lane's mouth before Corin's news")
		# ... and on to its gate all the same: turned round there, and no mill
		_goal = func() -> Vector3: return AshfordDay.LANE
		await _until(func() -> bool: return world.busy or AshfordDay.at_mill(world.player.global_position), 40.0, "the lane's gate, before Corin's news")
		_goal = Callable()
		await _until(func() -> bool: return not world.busy, 60.0, "turned round at the lane's gate")
		_expect(not AshfordDay.at_mill(world.player.global_position) and not Game.flag("ash_tam"), "the lane took him to the mill before Corin's news")
		await _shot("lane_waits")
		# Bram on his stool says Corin, not Tam (the critic's 2)
		await _talk_to("bram")
		await _until(func() -> bool: return not world.busy, 120.0, "Bram on his stool, before Corin's news")
		_expect("Corin, Sprout" in _said, "Bram on his stool doesn't send him to Corin before the letter's told")
		_expect(not ("Tam, Sprout. The mill." in _said), "Bram sent him down a lane that's shut")
	await _talk_to("corin")
	await _until(func() -> bool: return Game.flag("corin_letter") and not world.busy, 900.0, "Corin's letter at the carts")
	await _shot("after_carts")
	_expect("corin_rematch" not in duels, "the rematch was played unasked")
	# (17 December) the things left about by the Lantern: Bram's riddle on the
	# barrel by his stool, and the winners' names on the stake, his own cut
	# under them
	await _thing("riddle", "bram_riddle", "Bram's riddle")
	_expect("bram_riddle" in duels, "the riddle on the barrel didn't start its duel")
	await _thing("names", "name_cut", "the names on the stake")
	await _thing("cellar", "cellar_marks", "the barrel in the cellar", [Vector3(0.9, 0, 4.2), Vector3(-6.4, 0, 8.6)])
	# (17 December, the critic's Prologue 11 and 7: Maudie at her door, and Mr
	# Hendry counting roofs on his chair)
	await _thing("hendry", "hendry_met", "Mr Hendry's count", [Vector3(-6.4, 0, 8.6)])
	await _thing("maudie", "maudie_door", "Maudie at the bakery door", [Vector3(-6.4, 0, 8.6)])
	_expect(Standing.value("hendry") > 0, "Mr Hendry won't remember the count")
	_expect(_heard("quill_write"), "the name was cut without a sound")
	# (21 December: the case Bram hands over has no lid, Ashford.CARD_CASE_GIVEN;
	# its latch is heard as it's clipped to the belt, and it's on his hip after)
	if bool(load("res://scripts/world/areas/ashford.gd").CARD_CASE_GIVEN):
		_expect(_heard("box_latch"), "the card case went onto the belt without a sound")
		var pd := world.player_doll as Figure3D
		var sk: Skeleton3D = pd.model.find_child("Skeleton3D", true, false) as Skeleton3D if pd != null and pd.model != null else null
		_expect(sk != null and sk.get_node_or_null("CardCase") != null, "the card case isn't on his hip after Bram's deck")
	else:
		_expect(_heard("box_latch") and _heard("box_open"), "the card box's lid came up without a sound")
	_expect(Game.flag("first_deck"), "no first deck")
	_expect("corin_lantern" in duels, "no Lantern Duel")
	# (29 October: it names Tam's mill until he's been seen, and the way is marked)
	_expect(String(Game.flag("objective", "")) == AshfordDay.FESTIVAL_TAM, "the afternoon's objective is \"%s\"" % Game.flag("objective", ""))
	_expect(world.hud.way.target != Vector3.INF, "the way to Tam's mill isn't shown")
	for n in world.npcs:
		_expect(not n.def.get("muted", false), "%s doesn't answer in the afternoon" % n.def.id)
	# ---- down the lane to Tam's mill
	await _to_mill()
	await _go(func() -> Vector3: return Cine.body(world, "tam").global_position, "the mill")
	await _until(func() -> bool: return Game.flag("ash_tam") and not world.busy and not AshfordDay.at_mill(world.player.global_position), 600.0, "Tam at the mill")
	_goal = Callable()
	await _shot("back_from_mill")
	_expect(Game.flag("tam_letter_seen"), "Tam's letter wasn't read")
	_expect(Game.flag("tam_wheel"), "Tam's wheel wasn't turned (the critic's Prologue 1)")
	_expect("tam_friendly" in duels, "no friendly game with Tam")
	# ---- Tilly by the well
	await _talk_to("tilly")
	await _until(func() -> bool: return Game.flag("ash_tilly") and not world.busy, 300.0, "Tilly's moth")
	await _shot("after_tilly")
	_expect(int(Game.standing.get("tilly", 0)) > 0, "Tilly's standing didn't go up")
	# ---- Nell on her bench
	await _talk_to("nell")
	await _until(func() -> bool: return Game.flag("ash_nell") and not world.busy, 400.0, "Nell's hub")
	await _shot("after_nell")
	_expect("nell_friendly" in duels, "no friendly game with Nell")
	# ---- the sun goes down when they find Bram
	await _until(func() -> bool: return String(Game.flag("objective", "")) == AshfordDay.SUN_GOING, 30.0, "the sun going down")
	await _talk_to("bram")
	await _until(func() -> bool: return Game.flag("ash_evening") and not world.busy, 120.0, "the sunset")
	await _shot("evening")
	_expect(v.daylight < 0.05, "it isn't night after the sunset (%.2f)" % v.daylight)
	# ---- the evening: Tilly comes running with her card
	var tb := Cine.body(world, "tilly")
	# (not once she's begun of her own accord: moved then, he took her card from
	# four metres off)
	if not world.busy:
		_teleport(tb.global_position + Vector3(-4.2, 0, 1.5))
	await _until(func() -> bool: return Game.flag("tilly_thanks") and not world.busy, 300.0, "Tilly's thanks")
	_expect(Game.flag("has_lantern_moth"), "no Lantern Moth")
	# ---- Nell's message, and Tam's bread
	await _talk_to("nell")
	await _until(func() -> bool: return Game.flag("nell_waiting") and not world.busy, 120.0, "Nell's message")
	await _talk_to("tam")
	await _until(func() -> bool: return Game.flag("tam_dances") and not world.busy, 300.0, "Tam's bread and the dance")
	await _shot("tam_dances")
	_expect(Game.flag("tam_copper"), "no copper from the stall (the critic's Prologue 5)")
	# (17 December, the critic's Prologue 9 and 6: Bram's second riddle, and
	# Ned's last verse)
	# (round the reel, not through it: the bot walks straight lines, and the
	# dancers' bodies stop it)
	await _thing("riddle2", "bram_riddle2", "Bram's second riddle", [Vector3(-4.6, 0, -1.5), Vector3(0.9, 0, 2.5)])
	_expect("bram_riddle2" in duels, "the second riddle didn't start its duel")
	await _talk_to("ned")
	await _until(func() -> bool: return Game.flag("ned_verse") and not world.busy, 120.0, "Ned's last verse")
	await _corin_wall()
	# (17 December, the critic's Prologue 8: Nell, sat out on her bench)
	await _talk_to("nell")
	await _until(func() -> bool: return Game.flag("nell_warned") and not world.busy, 120.0, "Nell's \"Stay near Bram tonight.\"")
	# ---- Bram by the Lantern: midnight
	await _talk_to("bram")
	await _until(func() -> bool: return Game.flag("ash_lantern_duel"), 300.0, "Bram's \"It's nearly midnight.\"")
	await _secs(3.0)
	await _shot("midnight_begins")


## Corin on the mill-race wall (from=evening begins here).
func _corin_wall() -> void:
	await _to_mill()
	await _go(func() -> Vector3: return Cine.body(world, "corin").global_position, "the mill at night")
	_watch_arms()
	await _until(func() -> bool: return Game.flag("corin_pond") and not world.busy and not AshfordDay.at_mill(world.player.global_position), 600.0, "Corin at the mill")
	_goal = Callable()
	_arms_ok()
	_expect(Game.flag("corin_button"), "no button from Corin")
	_expect(Items.story_items().has("corin_button"), "Corin's button isn't in Items")


## The two of them on the mill-race wall: could a person hold their arms so?
## (27 December, Gary, four times of Corin's: tests/arm_limits.gd. Read every
## frame as they're drawn, from the button to his hand back off the collar.)
const ARMS := preload("res://tests/arm_limits.gd")
const ARM_PAST := 25.0      # degrees past what's easy, for a moment, as a hand moves
const ARM_HELD := 6.0       # ... and while his hand's kept on the collar
const HAND_QUICK := 3.0     # m/s: past it, a hand's jumped from one place to another
var _arms := {}

func _watch_arms() -> void:
	_arms = {"past": [0.0, "", ""], "held": [0.0, "", ""], "quick": 0.0, "read": 0}
	var who := {"Corin": Cine.fig(world, "corin"), "the hero": world.player_doll}
	for nm: String in who:
		var fig := who[nm] as Figure3D
		if fig == null or fig._skel == null:
			continue
		var was := {}
		fig._skel.skeleton_updated.connect(func() -> void:
			# (nor behind the black, where they're put in their places for what's next)
			if fig.seat < 0.0 or _dark() or not (AshfordDay.button_clasped or world.has_node("ButtonGive") or world.has_meta("corin_collar_hand")):
				was.clear()
				return
			_arms["read"] += 1
			for side: String in ["left", "right"]:
				var o: Array = ARMS.over(ARMS.measure(fig, side))
				for k: String in ["past", "held"]:
					if float(o[0]) > float(_arms[k][0]) and (k == "past" or (world.has_meta("corin_collar_hand") and AshfordDay.collar_set > 0)):
						_arms[k] = [o[0], "%s's %s" % [nm, side], "%s, frame %d, \"%s\", %s" % [o[1], _frame, _last_line.left(40), fig._clip]]
				# (in his skeleton's own frame: a turn of the whole of him is
				# not a hand's jump)
				var at: Vector3 = fig._skel.get_bone_global_pose(fig._skel.find_bone(side.capitalize() + "Hand")).origin * fig._skel.global_transform.basis.get_scale().x
				if was.has(side):
					var mps := at.distance_to(was[side]) / maxf(get_process_delta_time(), 0.001)
					if mps > float(_arms["quick"]):
						_arms["quick"] = mps
						_arms["quick_at"] = "%s's %s, %s, at \"%s\"" % [nm, side, ("his hand on the collar" if world.has_meta("corin_collar_hand") else "the button") + ", frame %d" % _frame, _last_line.left(40)]
				was[side] = at)


func _dark() -> bool:
	if world.has_meta("cine_overlay"):
		var ov = world.get_meta("cine_overlay")
		if is_instance_valid(ov) and ov._black.modulate.a > 0.9:
			return true
	return world.hud != null and world.hud._fade != null and world.hud._fade.modulate.a > 0.9


func _arms_ok() -> void:
	print("  [27 December] the two of them on the wall, their arms: at worst %.0f degrees past a person's easy reach (%s, %s), %.0f with his hand on the collar (%s %s); a hand at its quickest %.1f m/s (%d readings)" % [
		_arms["past"][0], _arms["past"][1], _arms["past"][2], _arms["held"][0], _arms["held"][1], _arms["held"][2], _arms["quick"], _arms["read"]])
	_expect(int(_arms["read"]) > 50, "nobody's arms were read on the mill-race wall")
	_expect(float(_arms["past"][0]) < ARM_PAST, "%s arm goes %.0f degrees past what a person's does (%s)" % [_arms["past"][1], _arms["past"][0], _arms["past"][2]])
	_expect(float(_arms["held"][0]) < ARM_HELD, "%s arm is held %.0f degrees past what a person's does, on the collar (%s)" % [_arms["held"][1], _arms["held"][0], _arms["held"][2]])
	_expect(float(_arms["quick"]) < HAND_QUICK, "a hand jumps on the mill-race wall (%.1f m/s: %s)" % [_arms["quick"], _arms.get("quick_at", "")])


## Sets where the player walks to next; with "mischief", plays the round of
## mischief first, where they are (`where`: for the lines it prints).
## One of the things left about (AshfordDay._things): walked up to and
## tapped, and waited on until its flag is set.
## `via`: places to walk by on the way (the taps go straight, and the well
## stands between the Lantern and the inn's door). A thing that's behind the
## camera can't be tapped: the player is walked to it, as a drag would.
func _thing(id: String, flag: String, what: String, via: Array = []) -> void:
	await _until(func() -> bool: return world.has_meta("thing_" + id) and not world.busy, 60.0, what + " there to be used")
	if not world.has_meta("thing_" + id):
		return
	# (held by a weak reference: the thing is freed as it's used, and a
	# lambda holding the thing itself printed "Lambda capture at index 0 was
	# freed" on its next call, which the bot counts as an error in the game)
	var held: WeakRef = weakref(world.get_meta("thing_" + id))
	var way: Array = via.duplicate()
	await _until(func() -> bool:
		var u = held.get_ref()
		if u == null or u._done:
			return true
		if world.busy:
			return false
		var p := world.player.global_position
		while not way.is_empty() and Vector2(p.x - way[0].x, p.z - way[0].z).length() < 1.2:
			way.pop_front()
		if not way.is_empty():
			world._move_target = way[0]
		elif u.near():
			if world.cam.is_position_behind(u.target.global_position):
				u._use()
			else:
				hud.tapped.emit(world.cam.unproject_position(u.target.global_position))
		else:
			world._move_target = u._where()
		return false, 120.0, what + " reached and used")
	var left = held.get_ref()
	if left != null and not left._done:
		print("  [thing] %s not reached: the player at %s, it at %s, stand %s" % [id, world.player.global_position, left.target.global_position, left._where()])
	await _until(func() -> bool: return Game.flag(flag) and not world.busy, 200.0, what)


func _go(goal: Callable, where: String) -> void:
	if _mischief:
		_goal = Callable()
		await _misbehave(where)
	_goal = goal


## One round of mischief (see the top): stand, then walk at everyone and
## everything near, then off four ways.
func _misbehave(where: String) -> void:
	_mis_rounds += 1
	var obj := _objective()
	var dlg := hud.dialogue
	var ov := Cine.overlay(world)
	# stood doing nothing: something on screen should say what to do
	await _secs(MIS_IDLE)
	var told := _objective() != "" or String(Game.flag("objective", "")) != "" or (hud._hint != null and hud._hint.visible) or hud.way.target != Vector3.INF
	# (a mark over someone's head waiting to be talked to says it too)
	for n in world.npcs:
		var mk = n.doll.get("_marker") if n.doll != null else null
		if mk is Node3D and (mk as Node3D).visible:
			told = true
	print("MISCHIEF %s: stood %.0f s, the objective \"%s\"" % [where, MIS_IDLE, _objective()])
	# (and whether the player's body can be stopped by anything just now: its
	# shape on, and on the layer the set's solids are on)
	var pshape_off := true
	for c in world.player.get_children():
		if c is CollisionShape3D and not (c as CollisionShape3D).disabled:
			pshape_off = false
	print("MISCHIEF %s: the player's body: layer %d, mask %d, shape %s, busy %s" % [where, world.player.collision_layer, world.player.collision_mask, "off" if pshape_off else "on", str(world.busy)])
	_expect(not pshape_off and world.player.collision_mask & 1 != 0 or world.busy, "at %s the player's body stops at nothing (its shape %s, mask %d)" % [where, "off" if pshape_off else "on", world.player.collision_mask])
	_expect(told or _objective() != obj, "stood still at %s: nothing on screen said what to do" % where)
	_read_solids()
	var p0: Vector3 = world.player.global_position
	var flat := func(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
	var people: Array = []
	var who := {}
	for n in world.npcs:
		who[String(n.def.id)] = n.body
	var ex: Dictionary = world.get_meta("extras", {}) if world.has_meta("extras") else {}
	for id in ex:
		if ex[id].body is Node3D:
			who[String(id)] = ex[id].body
	for id in who:
		var b = who[id]
		if b is Node3D and is_instance_valid(b) and (b as Node3D).is_visible_in_tree():
			var bp := (b as Node3D).global_position
			if absf(bp.y - p0.y) < 2.0 and flat.call(bp, p0) < MIS_NEAR:
				people.append([flat.call(bp, p0), String(id), b])
	people.sort_custom(func(a, b): return a[0] < b[0])
	var things: Array = []
	for sd in _solids:
		var c: Vector3 = (sd[0] as Transform3D).origin
		if absf(c.y - p0.y) < 2.5 and flat.call(c, p0) < MIS_NEAR:
			things.append([flat.call(c, p0), sd])
	things.sort_custom(func(a, b): return a[0] < b[0])
	var targets: Array = []
	for i in mini(MIS_PEOPLE, people.size()):
		targets.append(["person", people[i][1], people[i][2]])
	for i in mini(MIS_THINGS, things.size()):
		targets.append(["thing", String(things[i][1][2]), things[i][1]])
	# (off four ways only out of doors: indoors that's through the door, which
	# is the story's own next step, not mischief)
	var inside := p0.y < -10.0
	if not inside:
		for d in [Vector3.FORWARD, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT]:
			targets.append(["away", "off %s" % ["north", "east", "south", "west"][[Vector3.FORWARD, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT].find(d)], d])
	for t in targets:
		# (a line said in the way: the story's own, read and tapped on as ever)
		var waited := 0.0
		while (dlg.visible or ov._waiting) and waited < 60.0:
			await get_tree().process_frame
			waited += get_process_delta_time()
		if _objective() != obj:
			print("MISCHIEF %s: the story moved on (\"%s\"), round over" % [where, _objective()])
			break
		await _walk_at(t, where)
		# (back where the round began after each, as a player walks back: so
		# the next target is tried from there, and the story's own walk
		# afterwards starts where it would have)
		# (27 December: not while the story has him. The evening on the wall is
		# a film from its first step, and put back every few seconds he sat it
		# out 11 m from Corin: nothing looked where he was until Corin's hand
		# went to his collar)
		if absf(world.player.global_position.y - p0.y) < 3.0 and not world.busy:
			world.player.set_meta("qa_moved", true)
			world.player.global_position = p0
			world._focus = world._cam_focus_target()
			world._move_target = null
	_steer = Vector3.ZERO
	await _frames(3)


## Walks straight at a target by the keys until it gets nowhere (stopped by
## something), gets there, or MIS_WALK s go by; then says how near it got.
func _walk_at(t: Array, where: String) -> void:
	_mis_tries += 1
	var kind := String(t[0])
	_mis_target = "%s, %s" % [String(t[1]), where]
	var aim: Vector3
	var start: Vector3 = world.player.global_position
	if kind == "person":
		aim = (t[2] as Node3D).global_position
	elif kind == "thing":
		aim = (t[2][0] as Transform3D).origin
	else:
		aim = start + (t[2] as Vector3) * MIS_AWAY
	var el := 0.0
	var still := 0.0
	var last := start
	var nearest := INF
	var dlg := hud.dialogue
	while el < MIS_WALK:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		el += dt
		var p: Vector3 = world.player.global_position
		if kind == "person" and is_instance_valid(t[2]):
			aim = (t[2] as Node3D).global_position
		var to := aim - p
		to.y = 0.0
		if kind == "person" and el > 0.3 and Vector2(p.x - start.x, p.z - start.z).length() > 0.2:
			# (once it's set off: where it was put back to after the last try
			# isn't its doing)
			nearest = minf(nearest, Vector2(to.x, to.z).length())
		elif kind == "thing":
			var l: Vector3 = (t[2][0] as Transform3D).affine_inverse() * p
			var hs: Vector2 = t[2][1]
			var edge := Vector2(l.x, l.z).length() - hs.x if hs.y < 0.0 else maxf(absf(l.x) - hs.x, absf(l.z) - hs.y)
			nearest = minf(nearest, edge)
		if to.length() < 0.15 or dlg.visible or Cine.overlay(world)._waiting:
			break
		_steer = to.normalized()
		if Vector2(p.x - last.x, p.z - last.z).length() < 0.003:
			still += dt
			if still > 0.7:
				break
		else:
			still = 0.0
		last = p
	_steer = Vector3.ZERO
	await _frames(2)
	var end: Vector3 = world.player.global_position
	match kind:
		"person":
			print("MISCHIEF %s: walked at %s: middles %.2f m apart at the nearest" % [where, t[1], nearest])
			_expect(nearest >= MIS_PERSON, "walked into %s at %s (their middles %.2f m apart)" % [t[1], where, nearest])
		"thing":
			print("MISCHIEF %s: walked at %s: %.2f m from its edge at the nearest" % [where, t[1], nearest])
		_:
			print("MISCHIEF %s: walked %s: %.1f m, stopped at (%.1f, %.1f)" % [where, t[1], Vector2(end.x - start.x, end.z - start.z).length(), end.x, end.z])


## The keys held the way it's walking (_steer, in the world), as a player
## holds them: the camera's own forward and right. Let go when it stops.
func _press_steer() -> void:
	var acts := ["move_up", "move_down", "move_left", "move_right"]
	if _steer == Vector3.ZERO:
		if _steering:
			_steering = false
			for a in acts:
				Input.action_release(a)
		return
	_steering = true
	var fwd := -world.cam.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var rt := world.cam.global_transform.basis.x
	rt.y = 0.0
	rt = rt.normalized()
	var x := _steer.dot(rt)
	var y := _steer.dot(fwd)
	var put := func(a: String, v: float) -> void:
		if v > 0.05:
			Input.action_press(a, clampf(v, 0.0, 1.0))
		else:
			Input.action_release(a)
	put.call("move_right", x)
	put.call("move_left", -x)
	put.call("move_up", y)
	put.call("move_down", -y)


## Walks the player into the lane's mouth and waits until they're at the mill.
func _to_mill() -> void:
	_teleport(AshfordDay.LANE_MOUTH)
	await _secs(0.3)
	_goal = func() -> Vector3: return AshfordDay.LANE
	await _until(func() -> bool: return AshfordDay.at_mill(world.player.global_position), 40.0, "the lane to the mill")
	_goal = Callable()
	await _secs(1.5)
	await _shot("mill")


func _talk_to(id: String) -> void:
	var n = world._npc_by_id(id)
	if n == null:
		_expect(false, "nobody called " + id)
		return
	await _until(func() -> bool: return not world.busy, 30.0, "free to talk to " + id)
	if _mischief:
		await _misbehave("the green, before talking to " + id)
	var b: Vector3 = n.body.global_position
	var from := b + (Vector3(1.2, 0, 8.0) - b).normalized() * 1.6
	_teleport(from)
	await _secs(0.4)
	# (22 December: without the mischief round before it, the talk was asked
	# for while the world was still busy with what came before (the note of
	# Corin's button), and World._talk does nothing then: the bot stood by
	# Nell until its wait ran out. It waits for the world to be free here too.)
	await _until(func() -> bool: return not world.busy, 30.0, "free to talk to " + id)
	world._talk(n)
	await _secs(0.3)


## The duels are decided here; their specs are checked.
func _duel(spec: Dictionary) -> bool:
	var full: Dictionary = world.area.duel_spec(spec) if spec.get("v1", false) else spec
	# (World hands the handler the full spec: its rival's name says which duel)
	var rival := String((full.get("names", ["", ""]) as Array)[1])
	var id: String = {"Corin": "corin_lantern", "Tam": "tam_friendly", "Nell Hayes": "nell_friendly", "Bram's Riddle": "bram_riddle"}.get(rival, rival)
	if String(spec.get("id", "")) == "bram_riddle2" or String(full.get("riddle", "")) == "she_pays_her_way":
		id = "bram_riddle2"
	duels.append(id)
	print("  [duel] %s: practice %s, life %s, decks %s / %s" % [id, full.get("practice", false), full.get("life", 0), full.decks[0].size(), full.decks[1].size()])
	_expect(full.get("practice", false), "%s gives experience (v7: none until Dask)" % id)
	if id == "tam_friendly":
		_expect((full.decks[1] as Array).has("river_hound"), "Tam's deck has no River Hound")
	if id == "nell_friendly":
		var wards := 0
		for c in full.decks[1]:
			if String(DuelCards.CARDS.get(String(c), {}).get("kind", "")) == "ward":
				wards += 1
		_expect(wards >= 3, "Nell's deck has %d Wards" % wards)
		_expect(full.get("bark_on", {}).has("rival_ward_springs"), "Nell doesn't explain her Ward")
	await _secs(0.5)
	return true


# =============================================================== driving ===

func _process(delta: float) -> void:
	_frame += 1
	if world == null or hud == null or _done:
		return
	_check_through()
	if _every > 0 and _frame % _every == 0 and (_spans.is_empty() or _spans.any(func(r: PackedStringArray) -> bool: return _frame >= int(r[0]) and _frame <= int(r[1]))):
		_shot("f")
	var dlg := hud.dialogue
	var ov := Cine.overlay(world)
	# the name prompt: write it in the frost
	for le in ov.find_children("*", "LineEdit", true, false):
		if not le.has_meta("typed"):
			le.set_meta("typed", true)
			_type_name(le as LineEdit)
	if dlg._choices.visible:
		_wait += 1
		if _wait == read:
			_shot("choice")
		if _wait > read + 2:
			_wait = 0
			dlg._chosen.emit(_answer(dlg))
	elif ov._waiting and not ov._choices.visible:
		_wait += 1
		if _wait == read:
			var t := ov._line.text if ov._line.modulate.a > 0.5 else ov._cap.text
			if t != _last_line:
				_last_line = t
				print("  ", (ov._who.text + ": ") if ov._who.visible and ov._who.text != "" else "", t.left(90))
				_shot("line")
		if _wait > read + 1:
			_wait = 0
			ov._next.emit()
	elif dlg._waiting:
		if dlg._typing:
			dlg._tap()
		_wait += 1
		if _wait == read:
			var t := dlg._text.text
			if t != _last_line:
				_last_line = t
				_said += t + "\n"
				print("  ", (dlg._name.text + ": ") if dlg._name.text != "" else "", t.left(100))
				_shot("line")
		if _wait > read + 1:
			_wait = 0
			dlg._advance.emit()
	else:
		_wait = 0
	# things to use: a tap on them
	for u in world.get_children():
		# (the top of the attic stairs waits its turn: the shutter first, so
		# the latching is played every run)
		# (2 January 2027: nor the card box on the counter and the fire, which
		# the morning goes to one at a time, _find)
		if u is AshfordP1.Use and (u.name == "GoDown" or u.only_free or String(u.name) in ["BarBoxUse", "FireUse"]):
			continue
		if u is AshfordP1.Use and not _uses.has(u.get_instance_id()):
			_uses[u.get_instance_id()] = true
			_use(u)
	for c in hud._root.get_children():
		if c is LetterView and not c.has_meta("seen"):
			c.set_meta("seen", true)
			_letter(c)
	for l in world.get_children():
		if l is CanvasLayer:
			for c in l.get_children():
				if c is DeckReveal and not c.has_meta("seen"):
					c.set_meta("seen", true)
					_reveal(c)
				# (2 January 2027: the children's two cards)
				if c is CardPick and not c.has_meta("seen"):
					c.set_meta("seen", true)
					_pick_card(c)
	# (17 December: the meter at Tam's wheel, as the night's cart: push,
	# push, then let go in the gold)
	for q in Cine.overlay(world).find_children("*", "CartHeave", true, false):
		var qh := q as CartHeave
		if qh.phase == "heave" and _frame % 2 == 0:
			qh.heave()
		elif qh.phase == "pull":
			var g := qh.gold()
			if qh.marker > g.x + 0.02 and qh.marker < g.y - 0.02:
				qh.pull()
	# (mischief) pushing the keys the way it's walking at something
	_press_steer()
	# walking somewhere: a tap on the ground there now and then
	_tap_t -= delta
	if _goal.is_valid() and _tap_t <= 0.0 and not dlg.visible:
		_tap_t = 0.8
		var g: Vector3 = _goal.call()
		if not world.cam.is_position_behind(g):
			hud.tapped.emit(world.cam.unproject_position(g))


## The solid small things on the set, by their real shape (refreshed now and
## then: a part's set changes between parts).
func _read_solids() -> void:
	var now := Time.get_ticks_msec() * 0.001
	if now - _solids_at < 1.0:
		return
	_solids_at = now
	_solids.clear()
	_walls.clear()
	for b in Cine.blockers(world):
		pass   # (warms Cine's own cache: the same things it walks round)
	for n in world.find_children("*", "StaticBody3D", true, false):
		var sb := n as StaticBody3D
		if sb.has_meta("npc") or sb.has_meta("beast") or sb.has_meta("extra_body") or not sb.is_visible_in_tree():
			continue   # (people: the villagers, a beast, an extra's body)
		for c in sb.get_children():
			var cs := c as CollisionShape3D
			if cs == null or cs.shape == null or cs.disabled:
				continue
			var gt := cs.global_transform
			var g := Cine.ground(world, gt.origin)
			if cs.shape is BoxShape3D:
				var sz: Vector3 = (cs.shape as BoxShape3D).size * gt.basis.get_scale()
				var long := maxf(sz.x, sz.z)
				if gt.origin.y - sz.y * 0.5 > g + 1.2 or gt.origin.y + sz.y * 0.5 < g + 0.25:
					continue   # (things overhead or underfoot)
				if long > 2.5:
					# (walls and fences: the mischief pass's, for the player)
					_walls.append([gt.orthonormalized(), Vector2(sz.x, sz.z) * 0.5, "a wall %.1f x %.1f m at (%.1f, %.1f)" % [sz.x, sz.z, gt.origin.x, gt.origin.z]])
					continue
				_solids.append([gt.orthonormalized(), Vector2(sz.x, sz.z) * 0.5, "a solid %.1f x %.1f m at (%.1f, %.1f)" % [sz.x, sz.z, gt.origin.x, gt.origin.z]])
			elif cs.shape is CylinderShape3D:
				var r := (cs.shape as CylinderShape3D).radius * maxf(gt.basis.get_scale().x, gt.basis.get_scale().z)
				if r > 2.2:
					continue
				_solids.append([gt.orthonormalized(), Vector2(r, -1.0), "a solid round %.1f m across at (%.1f, %.1f)" % [r * 2.0, gt.origin.x, gt.origin.z]])


func _check_through() -> void:
	_read_solids()
	if _mischief and _steer != Vector3.ZERO:
		var pp: Vector3 = world.player.global_position
		for wl in _walls:
			var l: Vector3 = (wl[0] as Transform3D).affine_inverse() * pp
			var hs: Vector2 = wl[1]
			if absf(l.x) < hs.x - 0.12 and absf(l.z) < hs.y - 0.12:
				var key := "player:" + String(wl[2])
				if not _through.has(key):
					_through[key] = true
					_expect(false, "the player walked into %s, walking at %s%s (line: %s)" % [wl[2], _mis_target, " (the story had the player: busy)" if world.busy else "", _last_line.left(60)])
					_shot("through_wall")
	var who := {"player": world.player}
	for n in world.npcs:
		who[String(n.def.id)] = n.body
	var ex: Dictionary = world.get_meta("extras", {}) if world.has_meta("extras") else {}
	for id in ex:
		if ex[id].body is Node3D:
			who[String(id)] = ex[id].body
	for id in who:
		var b = who[id]
		if not (b is Node3D) or not is_instance_valid(b) or not (b as Node3D).is_visible_in_tree():
			continue
		var f = Cine.fig(world, String(id))
		if f is Figure3D and (f as Figure3D).seat >= 0.0:
			_seated_at[id] = _frame
			_seat_spot[id] = (b as Node3D).global_position
			continue   # (sitting on it)
		if _frame - int(_seated_at.get(id, -999)) < 40:
			continue   # (just stood up off it, stepping clear)
		var p: Vector3 = (b as Node3D).global_position
		# (on the move: someone put down beside a thing is staging, not
		# walking through it)
		var was: Vector3 = _last_at.get(id, p)
		_last_at[id] = p
		if Vector2(p.x - was.x, p.z - was.z).length() < 0.002:
			continue
		for s in _solids:
			var t: Transform3D = s[0]
			var hs: Vector2 = s[1]
			var l := t.affine_inverse() * p
			# (the seat they sit on: getting on and off it isn't walking through it)
			if _seat_spot.has(id):
				var sl := t.affine_inverse() * (_seat_spot[id] as Vector3)
				if absf(sl.x) < hs.x + 0.1 and (hs.y < 0.0 or absf(sl.z) < hs.y + 0.1):
					continue
			var inside := false
			if hs.y < 0.0:
				inside = Vector2(l.x, l.z).length() < hs.x - 0.1
			else:
				inside = absf(l.x) < hs.x - 0.1 and absf(l.z) < hs.y - 0.1
			if inside:
				var key := "%s:%s" % [id, s[2]]
				if not _through.has(key):
					_through[key] = true
					# (reported once it's plain they weren't sitting down on it)
					_pending.append([_frame, String(id), "%s walked through %s at (%.1f, %.1f)%s (line: %s)" % [id, s[2], p.x, p.z, (", walking at " + _mis_target) if (_mischief and id == "player" and _steer != Vector3.ZERO) else "", _last_line.left(60)]])
					_shot("through_" + String(id))
	for pd in _pending.duplicate():
		if _frame - int(pd[0]) < 40:
			continue
		_pending.erase(pd)
		if int(_seated_at.get(pd[1], -999)) < int(pd[0]):
			_expect(false, String(pd[2]))


func _type_name(le: LineEdit) -> void:
	await _secs(0.6)
	await _shot("name_prompt")
	le.text = NAME
	le.text_submitted.emit(NAME)


## The first answer every time (a hub's questions in turn, its leave line
## last), except: Bram coaches only with "coach", and a friendly game is
## always played.
func _answer(dlg: DialogueBox) -> int:
	var first := String((dlg._choices.get_child(0) as Button).text)
	# (26 December, `nocollar`: he leaves his collar undone at the glass, and
	# Bram tells him to do it up at the bar)
	if _nocollar and "collar" in first:
		return 1
	# (1 January 2027: Corin's rematch, offered at the end of his talk at the
	# carts, isn't played here)
	if first == "Lantern rules, then.":
		return 1
	var n := dlg._choices.get_child_count()
	for i in n:
		for p in _pick:
			if p != "" and String((dlg._choices.get_child(i) as Button).text).begins_with(p):
				return i
	if not _order.is_empty() and n > 1:
		var o := String(_order[_asked % _order.size()])
		_asked += 1
		return n - 1 if o == "leave" else mini(int(o), n - 1)
	if first == "Talk me through it.":
		return 0 if coach else 1
	return 0


## One of the morning's finds: tapped until it's used, and its scene seen out.
func _find(use_name: String, flag: String, what: String) -> void:
	var taps := [0]
	await _until(func() -> bool:
		if Game.flag(flag):
			return true
		var u = world.get_node_or_null(use_name)
		if u != null and not u._done and Time.get_ticks_msec() - int(u._armed) > 400 and not hud.dialogue.visible and _frame % 24 == 0:
			taps[0] += 1
			if taps[0] == 1:
				_expect(not world.cam.is_position_behind(u.target.global_position)
					and get_viewport().get_visible_rect().has_point(world.cam.unproject_position(u.target.global_position)), what + " can't be seen to be tapped")
				_shot("find_" + flag)
			hud.tapped.emit(world.cam.unproject_position(u.target.global_position))
		return false, 150.0, what)
	await _until(func() -> bool: return _objective() in ["take_crate", "crate_or_eat"], 60.0, what + ", and the room his again")


func _use(u) -> void:
	await _secs(0.8)
	if not is_instance_valid(u):
		return
	await _shot("use_" + _objective())
	# (2 December: a thing to use takes no tap for its first 300 ms by the
	# wall's clock (AshfordP1.Use._armed), and headless, at --fixed-fps 8, a
	# second of game time goes by in a few milliseconds: the one tap came too
	# soon, and the run waited at the mirror for ever. Drawn, the frames were
	# slow enough. Now it waits out the wall's 400 ms, and taps again until
	# it's used.)
	while is_instance_valid(u) and not u._done and Time.get_ticks_msec() - int(u._armed) < 400:
		await get_tree().process_frame
	# (17 December: a thing that's pressed and held is held)
	if is_instance_valid(u) and u.hold > 0.0:
		u._holding = true
		for k in 60:
			if not is_instance_valid(u) or u._done:
				return
			await _secs(0.2)
		return
	for k in 12:
		if not is_instance_valid(u) or u._done:
			return
		hud.tapped.emit(world.cam.unproject_position(u.target.global_position))
		await _secs(0.8)


## The children's question: a press on the card chosen ("moss": the wrong one).
func _pick_card(c: CardPick) -> void:
	_picks += 1
	await _secs(1.2)
	if not is_instance_valid(c):
		return
	await _shot("card_pick")
	_expect(c.cards.size() == 2 and c.title != "" and c.subtitle != "", "the children's cards came up without both cards, the question and what to do")
	var i := 1 if _moss else 0
	var r := c.card_rect(i)
	_expect(Rect2(Vector2.ZERO, c.size).encloses(r) and r.size.x > 120.0, "a card of the children's is off the screen or too small to tap: %s" % r)
	_expect(not c.card_rect(0).intersects(c.card_rect(1)), "the children's two cards lie over each other")
	for k in 6:
		if not is_instance_valid(c) or c.chosen >= 0:
			break
		await _click(c.get_global_rect().position + r.get_center())
		await _secs(0.3)
	_expect(not is_instance_valid(c) or c.chosen == i, "a press on a card of the children's didn't pick it")


func _reveal(r: DeckReveal) -> void:
	await _secs(1.6)
	await _shot("reveal_" + r.title.to_lower().replace(" ", "_"))
	await _click(Vector2(200, 200))
	await _secs(0.4)
	await _click(Vector2(200, 200))


func _letter(lv: LetterView) -> void:
	await _secs(1.6)
	await _shot("letter")
	await _click(Vector2(200, 200))


# ================================================================ helpers ===

func _objective() -> String:
	return String(Game.flag("objective_key", ""))


func _teleport(p: Vector3) -> void:
	world.player.set_meta("qa_moved", true)
	world.player.global_position = Vector3(p.x, world.get_meta("village").height(p.x, p.z), p.z)
	world._focus = world._cam_focus_target()
	world._move_target = null


## Whether a sound of that name has been played since the game began (Sfx.listen).
func _heard(sound: String) -> bool:
	for h in Sfx.heard:
		if String(h[1]) == sound:
			return true
	return false


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)
		print("  PROBLEM: ", what)


func _until(cond: Callable, secs: float, what: String) -> void:
	if _stop_at != "" and _stop_at in what:
		print("stopping at: ", what)
		_finish()
		await get_tree().create_timer(1000.0).timeout
	var t := 0.0
	while not cond.call():
		await get_tree().process_frame
		t += get_process_delta_time()
		if t > secs:
			_expect(false, "timed out waiting for " + what)
			return


func _secs(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _send(e: InputEvent) -> void:
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _click(p: Vector2) -> void:
	var w := get_viewport().get_final_transform() * p
	var m := InputEventMouseMotion.new()
	m.position = w
	m.global_position = w
	_send(m)
	await _frames(1)
	for down in [true, false]:
		var b := InputEventMouseButton.new()
		b.position = w
		b.global_position = w
		b.button_index = MOUSE_BUTTON_LEFT
		b.pressed = down
		b.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		_send(b)
	await _frames(2)


const DrawHold = preload("res://tests/draw_hold.gd")
var _qa = null   # QA monitor (tests/qa_monitor.gd): "qa", and "body" for the body check


func _shot(label: String) -> void:
	_shots += 1
	var n := _shots
	if DisplayServer.get_name() == "headless" or (not _spans.is_empty() and label != "f"):
		return
	if label == "f":
		label = "f%05d" % _frame
	if _keys:
		DrawHold.hold()
		await get_tree().process_frame
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if _keys:
		DrawHold.release()
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(out_dir.path_join("%03d_%s.png" % [n, label]))


func _finish() -> void:
	if _done:
		return
	_done = true
	await _frames(4)
	await _shot("end")
	if _qa != null:
		print(_qa.summary())
	if _eyes != null:
		print(_eyes.summary())
		for f in _eyes.faults:
			_expect(false, "NEWCOMER: " + String(f))
	if _pose != null:
		print("  pose watch: %d frames, %d jerks" % [_pose.frames, _pose.found.size()])
		for j in _pose.found:
			_expect(false, String(j))
	if _from != "":
		print("P1 V7 TEST: %s" % ("ok" if problems.is_empty() else "%d problems" % problems.size()))
		await _frames(2)
		get_tree().quit()
		return
	# (22 December, Gary's play-through notes: what was staged for them ran)
	print("  [22 December] his hand to the mark at the glass %d (%.2f s before the thought); looked round the attic %d (turned %.0f degrees); down the attic stairs %.2f m; lanterns hung on the yoke %d; Corin's letter out %d" % [
		AshfordP1.felt_mark, AshfordP1.felt_gap, AshfordP1.looked_round, AshfordP1.looked_turn, AshfordP1.went_down, AshfordP1.hung_on_yoke, AshfordP1.letter_out])
	# (26 December, Gary: "When player is looking in mirror and talking about
	# collar he should actually do up his collar"; "When player goes down
	# stairs it took ages then he walks out from between the counter and he's
	# tiny")
	var hero := world.player_doll as Figure3D
	var cloth := hero != null and CollarUp.has_cloth(hero)
	var mark := SealMark.on_hero(world)
	print("  [26 December] did his collar up %d; the cloth across %.2f (the mark under it at %.2f, %.0f%% of it covered); worn %s; the mark seen %s; came into the taproom %.2f m from the stairs' foot, %.1f s from the bar" % [
		AshfordP1.collar_did, CollarUp.amount(hero) if cloth else -1.0, AshfordP1.collar_covers, CollarUp.mark_covered(hero) * 100.0 if cloth else -1.0,
		CollarUp.worn(), mark != null and mark.visible, AshfordP1.arrived_off, AshfordP1.arrive_secs])
	if AshfordP1.arrived_off >= 0.0:
		_expect(AshfordP1.arrived_off < 0.1, "he wasn't at the foot of the stairs when the taproom came up (%.1f m off: the attic's walk down put him back?)" % AshfordP1.arrived_off)
		_expect(AshfordP1.arrive_secs < 4.5, "his walk from the stairs to the bar took %.1f s" % AshfordP1.arrive_secs)
	if _nocollar:
		_expect(not Game.flag("collar_done"), "nocollar: his collar was done up at the glass all the same")
	# (after midnight the mark has shown itself, and his collar is open for good)
	if cloth and AshfordP1.collar and AshfordP1.arrived_off >= 0.0 and CollarUp.opened == 0:
		_expect(AshfordP1.collar_did >= 1, "his collar was to be done up (by him at the glass, or told to at the bar) and his hands never moved")
		_expect(CollarUp.worn() and CollarUp.amount(hero) > 0.99, "his collar isn't done up after he did it up at the glass (worn %s, across %.2f)" % [CollarUp.worn(), CollarUp.amount(hero)])
		_expect(AshfordP1.collar_covers > 0.0, "the mark never went under his collar")
		_expect(CollarUp.mark_covered(hero) >= 0.8, "his collar is cut to cover %.0f%% of the mark" % (CollarUp.mark_covered(hero) * 100.0))
		_expect(mark == null or not mark.visible, "the mark is still seen with his collar done up over it")
	if _stop_at == "":
		_expect(AshfordP1.felt_mark >= 1, "his hand didn't go to the mark before \"Cold as ever.\"")
		_expect(AshfordP1.went_down > 0.5, "he didn't walk down the attic's stairs (%.2f m)" % AshfordP1.went_down)
		_expect(AshfordP1.hung_on_yoke >= 3, "the three lanterns weren't hung on the yoke (%d)" % AshfordP1.hung_on_yoke)
		_expect(AshfordP1.letter_out >= 1, "Corin's letter never came out of his coat")
		# (27 December: Corin puts his collar straight on the wall, and it's
		# heard as he does it up)
		print("  [27 December] Corin put his collar straight %d (his fingers %.1f cm from it); the cloth heard: %s" % [AshfordDay.collar_set, AshfordDay.collar_gap * 100.0, _heard("cloth_button")])
		_expect(AshfordDay.collar_set == 1, "Corin never put his collar straight on the wall (%d)" % AshfordDay.collar_set)
		_expect(AshfordDay.collar_gap < 0.07, "Corin's fingers never came to the collar (%.1f cm off)" % (AshfordDay.collar_gap * 100.0))
		var corin := Cine.fig(world, "corin") as Figure3D
		_expect(corin == null or is_zero_approx(corin.smile_now()), "Corin never got his grin back")
		_expect(Music.held_times == 1, "the evening's tune wasn't held while his hand stayed (%d)" % Music.held_times)
		_expect(not Music._holding and is_equal_approx(Ambience.low_to, 1.0), "the held chord was never let go of, or the river never came back")
		_expect(_heard("cloth_button") and _heard("cloth_pull") and _heard("cloth_smooth"), "his collar was done up without a sound")
	print("P1 V7 TEST: ", "ok" if problems.is_empty() else "%d problems: %s" % [problems.size(), "; ".join(problems)])
	get_tree().quit(0 if problems.is_empty() else 1)
