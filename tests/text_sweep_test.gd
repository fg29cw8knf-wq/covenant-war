extends Node
## (29 December) Every word the game can put on the screen, on every screen it's
## played on: a big iPhone (with its Island), a small one, an iPad, a Mac and a
## plain window, each at the three text sizes in the Options.
##   answers   every choice and question in the story, in the talk's box and the films'
##   lines     every line said, in the talk's box
##   letters   every letter, clear of its seal
##   menu      every page of the menu, with a new player's things and a later one's
## No picture needed:
##   godot --headless --path . res://tests/text_sweep_test.tscn -- [answers] [lines] [letters] [menu] [plant]
## Ends "TEXT SWEEP: ok" or the faults. `plant`: faults put in on purpose, which it
## has to find ("PLANTED: found n of n"), or it can't be trusted.
const TextWatch = preload("res://tests/watch/text_watch.gd")
const Ashford := preload("res://scripts/world/areas/ashford.gd")
const SCREENS := [
	["iPhone Pro Max", Vector2i(2868, 1320), Vector4(186, 0, 186, 63)],
	["small iPhone", Vector2i(1334, 750), Vector4.ZERO],
	["iPad", Vector2i(2732, 2048), Vector4(0, 0, 0, 40)],
	["Mac", Vector2i(2560, 1600), Vector4.ZERO],
	["window", Vector2i(1280, 720), Vector4.ZERO],
]
const SIZES := [1.0, 1.15, 1.3]
const STORY := ["res://scripts/world/areas", "res://scripts/story", "res://scripts/world/solhaven", "res://scripts/world"]

var faults := {}      # what: [where, ...]
var looked := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var a := Array(OS.get_cmdline_user_args())
	CardFace.seen = {}
	var parts := a.filter(func(x): return x in ["answers", "lines", "letters", "menu"])
	if parts.is_empty():
		parts = ["answers", "lines", "letters", "menu"]
	Game.new_game("Ash", "")
	Game.player_name = "Bartholomewe"     # (the longest name it lets you have, near enough)
	if a.has("plant"):
		await _plant()
	var sets := _answers()
	var said := _lines()
	print("TEXT SWEEP: %d sets of answers, %d lines" % [sets.size(), said.size()])
	for s: Array in SCREENS:
		get_window().size = s[1]
		SafeArea.simulate(s[2] if s[2] != Vector4.ZERO else null)
		for k: float in SIZES:
			Game.settings["ui_scale"] = k
			SafeArea.refresh()
			var at := "%s at %.2f" % [s[0], k]
			if "answers" in parts:
				await _do_answers(sets, at)
			if "lines" in parts:
				await _do_lines(said, at)
			if "letters" in parts:
				await _do_letters(at)
			if "menu" in parts:
				await _do_menu(at)
	SafeArea.simulate(null)
	print("TEXT SWEEP: %s (%d looked at)" % ["ok" if faults.is_empty() else "%d faults" % faults.size(), looked])
	for f in faults:
		print("  FAULT %s   [%s%s]" % [f, ", ".join((faults[f] as Array).slice(0, 3)), ", +%d" % ((faults[f] as Array).size() - 3) if (faults[f] as Array).size() > 3 else ""])
	get_tree().quit(0 if faults.is_empty() else 1)


func _note(list: Array, at: String) -> void:
	for f in list:
		# (the same words a pixel or two different on another screen are the one fault)
		var key := RegEx.create_from_string(" by \\d+| \\d+ (wide|high)| of \\d+| in \\d+| is \\d+ high").sub(String(f), "", true)
		if not faults.has(key):
			faults[key] = []
		if not at in faults[key]:
			(faults[key] as Array).append(at)


func _settle(n := 2) -> void:
	for k in n:
		await get_tree().process_frame


# ------------------------------------------------------------ what's written ---

func _sources() -> Array:
	var out: Array = []
	for d: String in STORY:
		var da := DirAccess.open(d)
		if da == null:
			continue
		for f in da.get_files():
			if f.ends_with(".gd"):
				out.append(FileAccess.get_file_as_string(d + "/" + f))
	return out


static func _strings(src: String, from: int) -> Array:
	# the strings of the list that opens at `from` ("["), to its own "]"
	var got: Array = []
	var depth := 0
	var i := from
	while i < src.length():
		var ch := src[i]
		if ch == "\"":
			var j := i + 1
			var t := ""
			while j < src.length() and src[j] != "\"":
				if src[j] == "\\":
					t += {"n": "\n", "\"": "\"", "\\": "\\", "'": "'"}.get(src[j + 1], src[j + 1])
					j += 2
				else:
					t += src[j]
					j += 1
			if depth == 1:
				got.append(t)
			i = j
		elif ch == "[" or ch == "(" or ch == "{":
			depth += 1
		elif ch == "]" or ch == ")" or ch == "}":
			depth -= 1
			if depth == 0:
				break
		elif ch == "#":
			while i < src.length() and src[i] != "\n":
				i += 1
		i += 1
	return got


func _answers() -> Array:
	var out: Array = []
	var re := RegEx.create_from_string("(?:\"ask\": |\"choice\": |Cine\\.choose\\(w, |Cine\\.ask\\(w, )\\[")
	var lv := RegEx.create_from_string("\"leave\": \"((?:[^\"\\\\]|\\\\.)*)\"")
	for src: String in _sources():
		for m in re.search_all(src):
			var got := _strings(src, m.get_end() - 1)
			if got.is_empty():
				continue
			if m.get_string().begins_with("\"ask\""):
				var l := lv.search(src, m.get_end())
				if l != null and l.get_start() - m.get_end() < 900:
					got.append(l.get_string(1).c_unescape())
			out.append(got.map(_fmt))
	# (and the ones put together as it's played: a skill learned, in place of any
	# other, which is the very box Gary couldn't read; and a new card's place)
	for cur: String in DuelSkills.SKILLS:
		for id: String in DuelSkills.SKILLS:
			if cur != id:
				out.append(Ashford.skill_answers(cur, id))
	out.append(Ashford.CARD_SAID.values().map(func(c: Array) -> String: return "%s: %s. (You have twelve.)" % c))
	return out


func _fmt(t: String) -> String:
	return t.replace("{name}", Game.player_name).replace("%s", "Bartholomewe").replace("%d", "12")


func _lines() -> Array:
	var out := {}
	var re := RegEx.create_from_string("\"say\": \"((?:[^\"\\\\]|\\\\.)*)\"")
	var who := RegEx.create_from_string("\"who\": \"(\\w*)\"")
	for src: String in _sources():
		for m in re.search_all(src):
			var t := _fmt(m.get_string(1).c_unescape())
			var line := src.substr(maxi(0, src.rfind("\n", m.get_start())), 1200).split("\n")
			var w := who.search(line[1] if line.size() > 1 else "")
			out[t] = w.get_string(1) if w != null else ""
	# (the ones that could be trouble: the longest hundred and fifty)
	var ks := out.keys()
	ks.sort_custom(func(x, y): return String(x).length() > String(y).length())
	return ks.slice(0, 150).map(func(x): return [out[x], x])


# --------------------------------------------------------------- put on screen ---

func _box() -> DialogueBox:
	var layer := CanvasLayer.new()
	add_child(layer)
	var b := DialogueBox.new()
	layer.add_child(b)
	return b


func _do_answers(sets: Array, at: String) -> void:
	var b := _box()
	await _settle()
	var ov := CineOverlay.new()
	add_child(ov)
	await _settle()
	var screen := SafeArea.rect()
	for s: Array in sets:
		b.choose(s)
		ov.choose(s)
		await get_tree().process_frame
		await get_tree().process_frame
		_note(TextWatch.faults(b._choices, screen, "an answer"), at)
		if ov._choices != null:
			_note(TextWatch.faults(ov._choices, screen, "a film's answer"), at)
		looked += s.size()
		b._chosen.emit(0)
		ov._chosen.emit(0)
		await get_tree().process_frame
	b.get_parent().queue_free()
	ov.queue_free()


func _do_lines(said: Array, at: String) -> void:
	var b := _box()
	await _settle()
	var pic: Texture2D = load("res://icon.svg") if ResourceLoader.exists("res://icon.svg") else PlaceholderTexture2D.new()
	for s: Array in said:
		b.say(String(s[0]).capitalize(), pic if s[0] != "" else null, String(s[1]))
		b._text.visible_ratio = 1.0
		await get_tree().process_frame
		await get_tree().process_frame
		_note(TextWatch.faults(b._panel, SafeArea.screen(), "a line"), at)
		looked += 1
		b._advance.emit()
	b.get_parent().queue_free()


func _do_letters(at: String) -> void:
	var scr := SafeArea.screen().size
	var h := minf(scr.y * 0.86, 900.0)
	var w := minf(h * 0.78, scr.x - 80.0)
	for t: String in [LetterView.TAM, LetterView.KRELL, LetterView.CORIN]:
		var lv := LetterView.new()
		lv.body = t
		var px := lv.hand(w, h)
		var down := h * 0.09 + lv._words(CardFace.font("display"), px, w * 0.78, Vector2.INF)
		if down > h * 0.82:
			_note(["a letter: \"%s\" runs under its seal" % t.left(24)], at)
		if px < 18:
			_note(["a letter: \"%s\" is too small to read" % t.left(24)], at)
		looked += 1
		var layer := CanvasLayer.new()
		add_child(layer)
		layer.add_child(lv)
		await _settle(3)
		_note(TextWatch.drawn_over(lv, "a letter"), at)
		if not CardFace.seen.has(lv):
			_note(["a letter: \"%s\" was never drawn" % t.left(24)], at)
		layer.queue_free()
		await _settle()


func _do_menu(at: String) -> void:
	for later in [false, true]:
		Game.new_game("Bartholomewe", "emberstorm" if later else "")
		Game.flags["arrived_ashford"] = true
		if later:
			for f in ["ash_marked", "ash_tam", "ash_tilly", "ash_nell", "ash_won_lantern", "bram_deck", "beat_hunter", "met_bram", "met_corin",
					"met_tam", "met_tilly", "met_nell", "arrived_solhaven", "beat_wren", "met_hob", "met_ned"]:
				Game.flags[f] = true
			Game.v2.shards = 1240
			Game.v2.crowns = 987
			Game.v2.rank = 7
			Game.give_item("hearth_charm")
			Game.shift_standing("solmaris", -2, "you refused him")
			Game.shift_standing("tilly", 2, "you danced")
		var layer := CanvasLayer.new()
		add_child(layer)
		var menu := PauseMenu.new()
		layer.add_child(menu)
		await _settle()
		menu.open("hero")
		await _settle()
		for t in PauseMenu.TABS:
			if not menu.tab_open(t[0]):
				continue
			menu.show_tab(t[0])
			await _settle(3)
			_note(TextWatch.faults(menu, SafeArea.screen(), "%s page" % t[1]), at)
			looked += 1
			if String(t[0]) == "standing":
				for g in menu.find_children("*", "GodsPage", true, false):
					for v in ["tree", "gods", "people"]:
						(g as GodsPage).show_view(v)
						await _settle(3)
						_note(TextWatch.faults(menu, SafeArea.screen(), "Standing, %s" % v), at)
						if v == "tree":
							for id in ["solmaris", "vexa", "ondrel", "vexa"]:
								if Pantheon.ALL.has(id):
									(g as GodsPage).choose(id)
									await _settle(2)
									_note(TextWatch.faults(menu, SafeArea.screen(), "Standing, %s chosen" % id), at)
						looked += 1
					(g as GodsPage).show_view("tree")
		get_tree().paused = false
		layer.queue_free()
		await _settle()


## Faults on purpose: each has to be found.
func _plant() -> void:
	get_window().size = Vector2i(1280, 720)
	var layer := CanvasLayer.new()
	add_child(layer)
	var found := 0
	var tried := 0
	var plants := [
		["an answer off the right", func(l: Node) -> void:
			var b := UITheme.button("Second Wind: once a duel, when you're down to a quarter of your Life, draw two cards.", false, 200)
			l.add_child(b)
			b.position = Vector2(1300, 400)],
		["a line cut off by its box", func(l: Node) -> void:
			var r := RichTextLabel.new()
			r.scroll_active = false
			r.text = "Words and words and words. ".repeat(40)
			l.add_child(r)
			r.size = Vector2(500, 60)],
		["a name trimmed", func(l: Node) -> void:
			var t := Label.new()
			t.text = "The Guild of Notaries at Ironvault"
			t.clip_text = true
			l.add_child(t)
			t.size = Vector2(120, 40)],
		["type too small", func(l: Node) -> void:
			var t := Label.new()
			t.text = "Tap to put it down"
			t.add_theme_font_size_override("font_size", 11)
			l.add_child(t)
			t.position = Vector2(200, 200)],
		["one line written on top of another", func(l: Node) -> void:
			var c := Control.new()
			c.draw.connect(func() -> void:
				CardFace.text(c, CardFace.font("display"), Vector2(200, 300), "To Corin, of Ashford.", 30, Color.WHITE)
				CardFace.text(c, CardFace.font("display"), Vector2(200, 300), "The Guild of Notaries", 30, Color.WHITE))
			l.add_child(c)],
	]
	for p: Array in plants:
		var holder := Control.new()
		holder.theme = UITheme.make()
		layer.add_child(holder)
		(p[1] as Callable).call(holder)
		await _settle(3)
		tried += 1
		if TextWatch.faults(holder, SafeArea.screen()).is_empty():
			_note(["PLANTED and missed: " + String(p[0])], "plant")
		else:
			found += 1
		holder.queue_free()
		await _settle()
	print("PLANTED: found %d of %d" % [found, tried])
	layer.queue_free()
