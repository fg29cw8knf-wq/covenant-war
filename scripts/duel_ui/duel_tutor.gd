class_name DuelTutor
extends RefCounted
## A gated, step-by-step tutorial on the Duel screen (the Lantern Duel). Each
## lesson waits for the player: a line of explanation stays up until they tap,
## and an instruction ("Tap Brookfin") lights up the one thing to tap while
## everything else on the screen is locked. Nothing moves on until it's done.
##
## Every line is a memory of Bram (2 November, Gary: "rather than have
## different people teach different things about cards ... have him say
## 'all the years I've been teaching you about duels, you know how to do
## them, just remember what I taught you'; then any time you encounter
## something new in a duel, or are about to do something new, Bram's memory
## could pop up as a message teaching you how to do it"): the box is headed
## A MEMORY OF BRAM with his face, the words his, as the player remembers
## them, in every duel the story plays, whoever is across the Circle. The
## friendly games no longer teach in Tam's or Nell's words.
##
## spec.tutorial = {
##   "events": {"intro": [step...], "weakness": [step...], ...},   shown once, when the duel reaches them
##   "turns":  [[step...], [step...], ...]                          the player's turns, in order
## }
## A step is {"say": "...", "who": "Bram", "focus": "...", "do": "...", "learn": "..."}.
## Without "do" it's an explanation (tap to go on); with "do" it's an
## instruction, and only that action is allowed:
##   card:<id>  tap that card in your hand     slot:<n>   tap that empty slot
##   totem:<id> tap your Totem                 move:<n>   pick that move (move:any = either)
##   target:<id> | target:life                 end        End Turn
##   die        tap your die (the roll for who goes first)
## focus (optional) spotlights something: hand, card:<id>, slot:<n>, totem:<id>,
## foe:<id>, life, essence, end, move:<n>, detail (the card panel), die. A "do"
## step spotlights its own target. Once the scripted turns run out the duel
## plays freely. "learn" names a lesson the line teaches (so it isn't taught
## again later by lesson()).
##
## Every line is kept, in order, on the pause menu's How to Duel page
## (Game.lessons()). Every other story duel (spec.lessons = true) gets a
## tutor with no script, just for lesson(): the first condition, Ward or
## Ascension is explained the same gated way, once ever, in the words of
## Master Script v3 (FIRST_TIME). spec.tutorial = {"quiet": true} gives a
## duel with no lessons at all.

signal _did_step

var screen   # DuelScreen
var data: Dictionary = {}
var queue: Array = []          # what's left of this turn's lesson
var my_turn := 0
var blocking := false          # an explanation is up: everything waits for a tap
var focus := ""
var group := "The Lantern Duel"   # the How to Duel heading the scripted lines go under
var event_step: Dictionary = {}   # an instruction inside an event (tap the die), waiting to be done
var _shown := {}
var _shown_at := 0
var _said := 0
var root: Control
var catcher: Control
var spot: Spotlight
var design: Control
var box: PanelContainer
var who_label: Label
var text_label: Label
var foot_label: Label
var portrait: TextureRect


func setup(p_screen, p_data: Dictionary, p_group: String = "The Lantern Duel") -> DuelTutor:
	screen = p_screen
	data = p_data
	group = p_group
	root = Control.new()
	root.name = "Tutorial"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.z_index = 120
	screen.add_child(root)
	spot = Spotlight.new()
	spot.tutor = self
	spot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(spot)
	catcher = Control.new()
	catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	catcher.mouse_filter = Control.MOUSE_FILTER_IGNORE
	catcher.gui_input.connect(func(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
			tap())
	root.add_child(catcher)
	# the speech box lives in the duel's 1920 x 1080 design space
	design = Control.new()
	design.mouse_filter = Control.MOUSE_FILTER_IGNORE
	design.size = Vector2(1920, 1080)
	root.add_child(design)
	box = PanelContainer.new()
	box.add_theme_stylebox_override("panel", UITheme.sb(Color(0.035, 0.04, 0.08, 0.96), UITheme.GOLD, 20, 3, 24))
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.visible = false
	design.add_child(box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(row)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(124, 124)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # (the faces are 1024 square)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(portrait)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col)
	who_label = UITheme.label("", 24, UITheme.GOLD, "bold")
	col.add_child(who_label)
	text_label = UITheme.label("", 31, UITheme.TEXT)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.custom_minimum_size = Vector2(720, 0)
	col.add_child(text_label)
	foot_label = UITheme.label("", 22, UITheme.GOLD, "bold")
	foot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	col.add_child(foot_label)
	return self


## The player's turn has begun: load its lesson.
func begin_turn() -> void:
	my_turn += 1
	_prompts = 0
	var turns: Array = data.get("turns", [])
	queue = (turns[my_turn - 1] as Array).duplicate() if my_turn <= turns.size() else []


## Called before the player may act: explanations first, then the instruction;
## and a memory that had to wait its turn (the critic's 28), if it's a new turn.
func at_main(watching := false) -> void:
	await _continue()
	_idle_hint()   # (not waited for: it only speaks if the player doesn't)
	# (17 December, the critic's review of the day, 15: "one box a turn means
	# one". The night before, a memory that had waited stopped counting
	# against its turn, so that what had just happened could still be said at
	# once; and the one that waited, the turn's own and Dawn's then came back
	# to back, 78 words before the player could touch a card. Now: one memory
	# for each turn of the player's (his own turn and the rival's after it),
	# and never a second until he's been handed the table since the last.
	# What has just happened goes first; one that waited comes the second
	# time the table is his in a turn that has had none, so anything his
	# first play brings is ahead of it.)
	_prompts += 1
	if (_prompts >= 2 or watching) and _box_round != my_turn:
		_chance = true
		while not _later.is_empty():
			var l: Array = _later.pop_front()
			if Game.learned(String(l[0])):
				continue
			await lesson(String(l[0]), l[1], String(l[2]), "", String(l[3]) if l.size() > 3 else WHO)
			break
	_chance = true


## The duel's own player, when the computer has his seat (the story duels
## test), has just played: the table was his, as it is a player's at
## at_main().
func acted() -> void:
	await at_main(_prompts >= 1)


## The game's own hint when a turn the lesson leaves to the player sits
## untouched (16 December, the critic's 33: "You know the rest." assumes the
## player knows to tap Corin's Life, and they've never tapped a duellist's
## Life): data.idle_hint = {"turn": n, "after": secs, "say": "(...)"}. Once,
## on that turn, after that long with nothing pressed; a tap puts it away.
var idle_said := false

func _idle_hint() -> void:
	var h: Dictionary = data.get("idle_hint", {})
	if h.is_empty() or idle_said or int(h.get("turn", 0)) != my_turn:
		return
	var turn_was := _turn_no()
	var idle := 0.0
	var touched: int = screen.touches
	while is_instance_valid(screen) and screen.is_inside_tree() and screen.game != null and not screen.game.over and _turn_no() == turn_was and my_turn == int(h.turn):
		await screen.get_tree().process_frame
		if not is_instance_valid(screen) or not screen.is_inside_tree():
			return
		if screen.touches != touched or blocking:
			touched = screen.touches
			idle = 0.0
			continue
		idle += screen.get_process_delta_time()
		if idle >= float(h.get("after", 6.0)):
			idle_said = true
			await _explain({"say": String(h.say), "who": "", "keep": false})
			_show_head()
			return


## Memories waiting their turn: [id, text, group].
var _later: Array = []
## The player's turn (my_turn) in which a memory was last shown.
var _box_round := -1
## Whether the table has been the player's since the last memory.
var _chance := true
## How many times this turn the table has been handed to him.
var _prompts := 0


## The duel's turn, for the memories' pacing.
func _turn_no() -> int:
	if screen != null and screen.game != null:
		return int(screen.game.turn)
	return 0


## A moment in the duel (the rival calls, a weakness lands, a knockout...).
## Its lines show once, and the duel waits while they're up; a "do" step in
## it (tap the die) waits until it's done.
func event(name: String) -> void:
	if _shown.has(name):
		return
	var lines: Array = data.get("events", {}).get(name, [])
	# (outside the Lantern Duel, a line that teaches something already learned
	# isn't said again: Dask's stakes on every retry, the critic found)
	if not data.has("turns"):
		lines = lines.filter(func(st) -> bool:
			return not ((st as Dictionary).has("learn") and Game.learned(String(st.learn))))
	if lines.is_empty():
		return
	_shown[name] = true
	await _rival_done()
	for step in lines:
		if (step as Dictionary).has("do"):
			await _instruct(step)
		else:
			await _explain(step)
	_show_head()


## Bram lets the rival's line be read before he speaks (both at once, his box
## lay over theirs).
func _rival_done() -> void:
	if screen != null and screen.has_method("_bark_gone"):
		await screen._bark_gone()


## A one-off lesson for something seen for the first time (a condition, a
## Ward, Ascension): one gated line (or a few in turn, `text` an Array)
## remembered of Bram, kept on the How to Duel page, never taught twice.
## `focus` spotlights what it's about.
func lesson(id: String, text, p_group: String, p_focus: String = "", p_who: String = WHO) -> void:
	if Game.learned(id) or bool(data.get("quiet", false)):
		return
	# (3 December, the critic's 6: a duel can leave a lesson for later, unlearned:
	# the Lantern Duel leaves stances and the Fate bands for Bram's lesson)
	if (data.get("skip", []) as Array).has(id):
		return
	# (16 December: or the duel's own list, where someone at the table says
	# it instead: Nell, of her Ward springing)
	if screen != null and screen.spec is Dictionary and (screen.spec.get("lesson_skip", []) as Array).has(id):
		return
	# (3 December, the critic's 28: outside the Lantern Duel, one new memory a
	# turn at most; the rest wait their turn, oldest first, and come as the
	# player's next turn starts: five in one duel, three in a second, was a pile)
	var paced := not data.has("turns")
	if paced:
		if _box_round == my_turn or not _chance:
			for l in _later:
				if l[0] == id:
					return
			_later.append([id, text, p_group, p_who])
			return
		_box_round = my_turn
		_chance = false
	var said: Array = (text as Array).duplicate() if text is Array else first_time_lines(id, String(text))
	# (4 December, the critic's fourth review, 16: a card named by its name
	# before the comma, "That Thalassa's a Demigod", not "That Thalassa, the
	# Deep Mother's a Demigod", which reads as belonging to the Deep Mother)
	for i in said.size():
		said[i] = short_names(String(said[i]))
	# (16 December, the critic's 6, t: "at your Dawn" is on cards and in these
	# memories and was said nowhere. The first memory that leans on the word
	# says what it is first.)
	# (17 December, 15: "and Dawn is never a second box". Where memories are
	# rationed, Dawn's own is this turn's, and the one that leans on the word
	# waits for the next, at the head of the queue. In the Lantern Duel,
	# where every step is the lesson's, it's still said in front.)
	if id != "dawn" and not Game.learned("dawn"):
		for line in said:
			if String(line).contains("Dawn"):
				if paced:
					_later.push_front([id, text, p_group, p_who])
					p_who = WHO
					id = "dawn"
					p_group = "The turn"
					p_focus = ""
					said = [DAWN]
				else:
					said.push_front(DAWN)
					Game.learn("dawn", "The turn", WHO, DAWN)
				break
	# (17 December, the critic's 20: a box can be the hero's own thought,
	# p_who "player": his Gift is the one thing in a duel Bram never taught
	# him, so it can't be a memory of Bram's)
	var who := Game.player_name if p_who == "player" else p_who
	Game.learn(id, p_group, who, " ".join(PackedStringArray(said)))
	await _rival_done()
	for line in said:
		await _explain({"say": String(line), "who": who, "look": "player" if p_who == "player" else "", "focus": p_focus, "keep": false})
	_show_head()


## What Dawn is, said before the first memory that uses the word.
const DAWN := "Dawn's the start of your turn, before you draw. Anything that says 'at your Dawn' happens then, by itself."

## Whose words every lesson is: Bram's, remembered.
const WHO := "Bram"
## The box's heading over his face (2 November).
const HEAD := "A MEMORY OF BRAM"


## Bram's first-time lines in Master Script v3's words ("Bram, the first time
## each thing appears"), by lesson id, filled out a little (2 November, Gary:
## "make the descriptions more descriptive"). The Duel screen asks for each
## lesson with its own (older) wording and the cards it's about filled in;
## where v3 rewrote the line, this gives v3's, with the same cards. They're
## memories now, so none of them says "my": whoever is across the Circle,
## the words are what Bram taught, years ago.
const FIRST_TIME := {
	"fate": "That's a Fate roll. Some moves don't say what they'll do: they ask the die. High, and the move hits hard; low, and it does nothing at all. The die doesn't care who you are, so don't lean on a Fate move when a plain one would do the job.",
	# (16 December, the critic's 28 and table, p: said once, as it's set)
	"ward_set": "A Ward. It lies face down and waits for one thing: a Totem called, a Rite cast, a blow coming in. Then it springs by itself, once, and it's spent.",
	"ward_mine": "Yours is down. It'll spring on its own when its moment comes, and your rival can't see what it is. Set them early, while they're cheap, and let the other side walk into them.",
	"ward_spring": "There it goes. A Ward springs once and then it's spent: into the discard with it. Next time one's lying face down, think what it's waiting for, and don't give it that.",
	# (3 December, the critic's third review, 22: one box)
	"summon": "That was a Summon: a piece of something far bigger, called for one great blow, then gone. It costs a fortune in Essence. Save yours for when it counts.",
	# (4 December, the critic's fourth review, 13: two boxes, not 55 words in
	# one, and no "half its Life": Life is the duellists')
	"ascend": ["That %s's an Ascension: %s, grown up. Play it on your %s and it takes the same slot, bigger, keeping its wounds, its conditions and its place.",
		"It costs Essence, so pick your moment. Grow a Totem that's half dead and it's still half dead."],
}


## The lines of a first-time memory: v3's (FIRST_TIME) where there are some,
## with the cards from the Duel screen's own wording filled in.
static func first_time_lines(id: String, text: String) -> Array:
	match id:
		"fate", "ward_mine", "ward_spring", "ward_set", "summon":
			return [FIRST_TIME[id]]
		"ascend":
			var m := RegEx.create_from_string("^That (.+) is an Ascension: (.+), grown up\\.").search(text)
			if m != null:
				var two: Array = FIRST_TIME.ascend
				return [String(two[0]) % [m.get_string(1), m.get_string(2), m.get_string(2)], two[1]]
	return [text]


## Every card's full name that has a comma in it ("Thalassa, the Deep
## Mother"), longest first, with its name before the comma.
static var _comma_names: Array = []

## `line` with every card named in it by its name before the comma.
static func short_names(line: String) -> String:
	if _comma_names.is_empty():
		for id in DuelCards.CARDS:
			var n := String((DuelCards.CARDS[id] as Dictionary).get("name", ""))
			if n.contains(", "):
				_comma_names.append(n)
		_comma_names.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
		if _comma_names.is_empty():
			_comma_names.append("")
	for n: String in _comma_names:
		if n != "" and line.contains(n):
			line = line.replace(n, n.get_slice(", ", 0))
	return line


## True while an instruction is waiting to be carried out.
func gating() -> bool:
	return blocking or not event_step.is_empty() or (not queue.is_empty() and (queue[0] as Dictionary).has("do"))


## The instruction the player must carry out now, or {}.
func _current_do() -> Dictionary:
	if not event_step.is_empty():
		return event_step
	if not queue.is_empty() and (queue[0] as Dictionary).has("do"):
		return queue[0]
	return {}


## May the player do this right now? kind: card, slot, totem, move, target, end, die, button, other.
func allows(kind: String, what = null) -> bool:
	if blocking:
		return false
	var step := _current_do()
	if step.is_empty():
		return true
	var d := String(step.do)
	var want := d.get_slice(":", 0)
	var arg := d.get_slice(":", 1) if d.contains(":") else ""
	match kind:
		"card":
			return want == "card" and what is DuelCard and (what as DuelCard).id == arg
		"slot":
			return want == "slot" and (arg == "" or int(arg) == int(what))
		"totem":
			return want == "totem" and what is DuelTotem and (what as DuelTotem).id() == arg
		"move":
			return want == "move" and (arg == "any" or int(arg) == int(what))
		"button":
			return want == "move" and String(what).begins_with("move:") and (arg == "any" or String(what) == "move:" + arg)
		"target":
			if want != "target":
				return false
			if arg == "life":
				return what is String and what == DuelGame.LIFE
			return what is DuelTotem and (what as DuelTotem).id() == arg
		"end":
			return want == "end"
		"die":
			return want == "die"
	return false


## The player did what was asked (call after allows() said yes). Any
## explanations queued behind it show now, before the next instruction;
## except after a step the duel then plays out (an attack or a Rite on its
## target, a Totem called into its slot): those wait until the duel comes
## back to the player (at_main()), so a line the play itself brings (Bram's
## "See that?" as the hit lands on a weakness, "Out it goes" at a knockout)
## comes first, in the script's order, not behind the next one.
func did(kind: String, what = null) -> void:
	if _current_do().is_empty() or not allows(kind, what):
		return
	if not event_step.is_empty():
		event_step = {}
		_hide()
		_did_step.emit()
		return
	queue.pop_front()
	if kind in ["target", "slot"]:
		if not _line_up:
			_hide()
		return
	_continue()


## Shows the explanations at the front of the queue, then the next instruction.
## One run at a time: asked again while it's running (the duel coming back
## to the main phase while a line is still up), it waits for that run to
## finish instead of starting a second over the same lines, which would
## take two lines away with one tap.
func _continue() -> void:
	if _continuing:
		await _continued
		return
	_continuing = true
	while not queue.is_empty() and not (queue[0] as Dictionary).has("do"):
		var step: Dictionary = queue[0]
		await _explain(step)
		if not queue.is_empty() and is_same(queue[0], step):
			queue.pop_front()
	_continuing = false
	_show_head()
	_continued.emit()


signal _continued
var _continuing := false


## Something else was tapped: shake the instruction so the eye finds it.
func nudge() -> void:
	if screen.sfx != null:
		screen.sfx.play("ui_error")
	if box.visible:
		var x := box.position.x
		var tw := box.create_tween()
		for k in 4:
			tw.tween_property(box, "position:x", x + (14.0 if k % 2 == 0 else -14.0), 0.05)
		tw.tween_property(box, "position:x", x, 0.05)
	spot.pulse = 1.0


## The duel is over: everything goes.
func finish() -> void:
	queue.clear()
	event_step = {}
	_line_up = false
	_waiting.clear()
	_continuing = false
	blocking = false
	catcher.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hide()


func tap() -> void:
	if blocking and Time.get_ticks_msec() - _shown_at > 350:
		_tapped.emit()


# ------------------------------------------------------------------ drawing ---

## An explanation, up until the player taps. Lines take turns: one that
## comes while another is up (Bram's "See that?" as the hit lands, while the
## line queued behind the attack is showing) waits until that one has been
## tapped, so a single tap never carries two lines away.
func _explain(step: Dictionary) -> void:
	if _line_up:
		var turn := Turn.new()
		_waiting.append(turn)
		await turn.go   # (handed the box by the line before, still marked up)
	_line_up = true
	_put_up(step)
	await _tapped
	if screen.sfx != null:
		screen.sfx.play("ui_tap")
	blocking = false
	catcher.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _waiting.is_empty():
		_line_up = false
	else:
		# (next frame: not from inside this tap, which it mustn't also take)
		var nxt: Turn = _waiting.pop_front()
		nxt.go.emit.call_deferred()


signal _tapped
var _line_up := false
## Lines waiting for the box, first come first shown.
var _waiting: Array = []


class Turn:
	extends RefCounted
	signal go


func _put_up(step: Dictionary) -> void:
	blocking = true
	catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_show_box(step, "TAP TO CONTINUE  ▸")
	focus = String(step.get("focus", ""))
	spot.dim = 0.42 if focus == "" else 0.55
	_shown_at = Time.get_ticks_msec()


## An instruction inside an event: up until the player does it.
func _instruct(step: Dictionary) -> void:
	event_step = step
	_show_box(step, "YOUR MOVE  ▸")
	focus = String(step.get("focus", step.do))
	spot.dim = 0.5
	await _did_step


func _show_head() -> void:
	if _line_up:
		return   # a line is still up (or waiting): the head shows when it's done
	if queue.is_empty() or not (queue[0] as Dictionary).has("do"):
		_hide()
		return
	var step: Dictionary = queue[0]
	_show_box(step, "YOUR MOVE  ▸")
	focus = String(step.get("focus", step.do))
	spot.dim = 0.5


func _show_box(step: Dictionary, footer: String) -> void:
	var who := String(step.get("who", WHO))
	# (every line a memory of Bram: his face and the heading; a step with
	# "who": "" is the game's own words, in brackets, with neither)
	if PlayRecord.on():
		PlayRecord.note("duel lesson", who, str(step.get("say", "")), {"footer": footer} if footer != "" else {})
	who_label.text = HEAD if who == WHO else who.to_upper()
	who_label.visible = who != ""
	text_label.text = said_here(String(step.get("say", "")))
	foot_label.text = footer
	var look := String(step.get("look", "")) if String(step.get("look", "")) != "" else who.to_lower()
	portrait.texture = DollArt.portrait(look) if who != "" and (DollArt.has_portrait(look) or DollArt.LOOKS.has(look)) else null
	portrait.visible = portrait.texture != null
	# (a remembered face: a little faded, warm, like an old picture)
	portrait.modulate = Color(0.92, 0.86, 0.76, 0.9) if who == WHO else Color.WHITE
	var was := box.visible
	box.visible = true
	box.reset_size()
	if not was:
		box.modulate.a = 0.0
		box.create_tween().tween_property(box, "modulate:a", 1.0, 0.2)
	else:
		box.modulate.a = 0.4
		box.create_tween().tween_property(box, "modulate:a", 1.0, 0.18)
	_place_box()
	_keep(step, who)


## The bracketed instructions in the words of the device in hand: "Tap" on a
## phone or tablet, "Click" on a computer (the critic found the Lantern Duel
## saying "Tap" on the Mac, where the White Sky says "Click").
static func said_here(text: String) -> String:
	if DisplayServer.is_touchscreen_available():
		return text
	return text.replace("(Tap ", "(Click ").replace(", then tap ", ", then click ")


## Every scripted line goes on the How to Duel page, in the order it was said.
func _keep(step: Dictionary, who: String) -> void:
	if not bool(step.get("keep", true)) or who == "":
		return
	_said += 1
	Game.learn("%s:%d" % [group, _said], group, who, String(step.get("say", "")))
	if step.has("learn"):
		Game.learn(String(step.learn), group, who, String(step.get("say", "")))


func _hide() -> void:
	box.visible = false
	focus = ""
	spot.dim = 0.0


## Top centre, unless that would cover what's being pointed at.
func _place_box() -> void:
	# drawn at the player's text size (Options: Text and buttons size)
	var k := SafeArea.ui_scale()
	box.scale = Vector2(k, k)
	box.size = box.get_combined_minimum_size()
	var sz := box.size * k
	var x := (1920.0 - sz.x) * 0.5
	var f: Rect2 = screen.tutor_rect(focus) if focus != "" else Rect2()
	var spots := [Vector2(x, 92), Vector2(x, 470 - sz.y * 0.5), Vector2(x, 600)]
	var best: Vector2 = spots[0]
	for p in spots:
		if not Rect2(p, sz).grow(16).intersects(f):
			best = p
			break
	box.position = best


## Dims the screen around what to tap, rings it in gold and points at it.
class Spotlight:
	extends Control
	var tutor: DuelTutor
	var dim := 0.0
	var _dim_now := 0.0
	var pulse := 0.0
	var _t := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		_t += delta
		_dim_now = move_toward(_dim_now, dim, delta * 2.5)
		pulse = move_toward(pulse, 0.0, delta * 2.0)
		var s = tutor.screen
		tutor.design.position = s._stage_base
		tutor.design.scale = Vector2(s._base_k, s._base_k)
		if tutor.box.visible and tutor.focus != "":
			tutor._place_box()
		queue_redraw()

	func _draw() -> void:
		if _dim_now <= 0.005:
			return
		var s = tutor.screen
		var full := Rect2(Vector2.ZERO, size)
		var f: Rect2 = s.tutor_rect(tutor.focus) if tutor.focus != "" else Rect2()
		var shade := Color(0, 0, 0, _dim_now)
		if f.size == Vector2.ZERO:
			draw_rect(full, shade)
			return
		var k: float = s._base_k
		var r := Rect2(s._stage_base + f.position * k, f.size * k).grow(10.0 * k)
		# four bands round the hole
		draw_rect(Rect2(0, 0, size.x, r.position.y), shade)
		draw_rect(Rect2(0, r.end.y, size.x, size.y - r.end.y), shade)
		draw_rect(Rect2(0, r.position.y, r.position.x, r.size.y), shade)
		draw_rect(Rect2(r.end.x, r.position.y, size.x - r.end.x, r.size.y), shade)
		var glow := 0.55 + 0.45 * sin(_t * 5.0)
		var gold := Color(UITheme.GOLD, 0.6 + 0.4 * glow)
		draw_rect(r, gold, false, (4.0 + 4.0 * pulse) * k + 2.0)
		draw_rect(r.grow(8.0 * k), Color(UITheme.GOLD, 0.18 * glow), false, 6.0 * k)
		if tutor.blocking:
			return
		# a bouncing arrow above (or below, near the top of the screen)
		var bob := sin(_t * 6.0) * 12.0 * k
		var c := Vector2(r.get_center().x, 0)
		var w := 34.0 * k
		var h := 40.0 * k
		if r.position.y > 120.0 * k:
			var tip := Vector2(c.x, r.position.y - 14.0 * k - bob)
			draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-w, -h), tip + Vector2(w, -h)]), UITheme.GOLD)
		else:
			var tip2 := Vector2(c.x, r.end.y + 14.0 * k + bob)
			draw_colored_polygon(PackedVector2Array([tip2, tip2 + Vector2(-w, h), tip2 + Vector2(w, h)]), UITheme.GOLD)
