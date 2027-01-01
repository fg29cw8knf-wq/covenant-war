class_name PauseMenu
extends Control
## The pause menu over the walkable world: the player's stats (Hero), the story
## so far and everyone met (Morrowen's Ledger, Ledger), how the
## gods and people see them (Standing), their deck, the card collection
## (Codex), equipment and items, the controls for phone, tablet and
## computer, and the options. Emits action("resume" | "save" | "title").
##
## Deck edits are made on a copy and only become the real deck when they make
## a legal deck; leaving with an unfinished deck asks first.
##
## Deck and Codex only appear once the story opens them (Game.unlock(), when
## Bram hands over the first deck). Bram's 12-card Spark deck is shown but
## can't be edited; his 30-card deck from the cellar can.

signal action(what: String)

const TABS := [["hero", "Hero"], ["ledger", "Ledger"], ["standing", "Standing"], ["deck", "Deck"], ["codex", "Codex"],
	["items", "Items"], ["howto", "How to Duel"], ["controls", "Controls"], ["options", "Options"]]
## Tabs that only appear once Game.unlocked() says so.
const LOCKED_TABS := ["deck", "codex"]

## What each attribute does in a duel, and its 7+ perk (see DuelRules).
const ATTR_TEXT := {
	"might": "Raw power. At 7: your Strikes deal +10 damage.",
	"resolve": "Staying power. At 7: every Totem you call has +10 HP.",
	"swiftness": "Speed. Helps you win the roll to go first. At 7: Shifting is free, twice a turn.",
	"cunning": "Traps and tricks. At 7: you get one more Ward slot.",
	"insight": "Reading the duel. At 7: look at your top card each Dawn, and +1 on Fate rolls.",
	"intellect": "Planning. At 7: one more card in your opening hand.",
	"presence": "Command. At 7: the first Totem you call each turn costs 1 less.",
}

var tab := "hero"
var _panel: PanelContainer
var _content: MarginContainer
var _tab_btns := {}
var _deck_work: Array = []
var _overlay: Control = null
var _toast: Label
var _tab_bar: HBoxContainer
var _resume: Button
var _pausing := false   # the game is paused for this menu


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UITheme.make()
	visible = false
	# The game stops while the menu is up (Gary, 23 October: "when you go to
	# the menu screen the game needs to pause, not carry on"): the whole tree
	# is paused (the world, its people and films, the voices, the dialogue),
	# and only this menu, the pack tour over it, the music and the loading
	# screens keep running (PROCESS_MODE_ALWAYS). The world's own waits are
	# timers that stop with the tree (create_timer(..., false)); tweens made
	# from a world node stop with it.
	process_mode = Node.PROCESS_MODE_ALWAYS
	visibility_changed.connect(_on_visibility)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.01, 0.03, 0.8)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", UITheme.sb(Color(0.04, 0.05, 0.09, 0.97), UITheme.PANEL_EDGE, 22, 2, 22))
	add_child(_panel)
	SafeArea.fit(_panel, Vector2(28, 24), true)   # clear of a phone's Dynamic Island and home bar, at the text size chosen
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	_panel.add_child(col)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	col.add_child(bar)
	_tab_bar = bar
	for t in TABS:
		var b := UITheme.button(t[1], false, 0)
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 84)
		b.add_theme_font_size_override("font_size", 28)
		var key: String = t[0]
		b.pressed.connect(func() -> void: show_tab(key))
		bar.add_child(b)
		_tab_btns[key] = b
	var resume := UITheme.button("Resume", true, 210)
	resume.custom_minimum_size = Vector2(210, 84)
	resume.pressed.connect(request_close)
	bar.add_child(resume)
	_resume = resume
	_panel.resized.connect(_fit_tabs)
	_content = MarginContainer.new()
	_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("margin_left", 8)
	_content.add_theme_constant_override("margin_right", 8)
	col.add_child(_content)
	_toast = UITheme.label("", 30, UITheme.GOLD, "display_bold", 10)
	_toast.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast.offset_left = -800
	_toast.offset_right = 800
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate.a = 0.0
	add_child(_toast)
	SafeArea.watch(_toast, func() -> void:
		var b := SafeArea.insets().w
		_toast.offset_top = -110 - b
		_toast.offset_bottom = -60 - b)


func open(at_tab: String = "") -> void:
	_deck_work = Array(Game.v2.get("deck", [])).duplicate()
	visible = true
	show_tab(at_tab if at_tab != "" else tab)


## Pauses the game while the menu can be seen, and lets it go the moment it
## can't (closed, hidden under a duel, or gone with its world).
func _on_visibility() -> void:
	_set_paused(is_visible_in_tree())


func _set_paused(on: bool) -> void:
	if _pausing == on:
		return
	_pausing = on
	var t := get_tree()
	if t != null:
		t.paused = on
		# (16 December: a film's layer is drawn over this menu and a line
		# waiting on it takes every press; it's put away while the menu's
		# up, CineOverlay.menu_up)
		for o in t.get_nodes_in_group("cine_overlay"):
			if is_instance_valid(o) and o.has_method("menu_up"):
				o.call("menu_up", on)


func _exit_tree() -> void:
	_set_paused(false)


## Is the game paused for this menu? (the tests)
func pausing() -> bool:
	return _pausing


## Is this tab in the bar yet? (Deck and Codex wait for Game.unlock().)
static func tab_open(key: String) -> bool:
	return not LOCKED_TABS.has(key) or Game.unlocked(key)


## Shows only the tabs the story has opened.
func _refresh_tabs() -> void:
	for k in _tab_btns:
		_tab_btns[k].visible = tab_open(k)
	_fit_tabs()


## Keeps the tab bar inside the panel at any text size (a phone held
## sideways at Largest): the tabs' padding, then their words, get a little
## smaller until the whole bar fits.
func _fit_tabs() -> void:
	if _tab_bar == null:
		return
	# the width SafeArea.fit() gives the panel (it grows past that if the bar won't fit)
	var m := SafeArea.insets()
	var room := (SafeArea.screen().size.x - maxf(m.x, 28.0) - maxf(m.z, 28.0)) / SafeArea.ui_scale() - 44.0
	for step in [[28, 18], [28, 12], [26, 10], [24, 8], [22, 8], [20, 6]]:
		var need := 0.0
		for b: Button in _tab_bar.get_children():
			if b != _resume:
				b.add_theme_font_size_override("font_size", step[0])
				for st in ["normal", "hover", "pressed", "disabled", "focus"]:
					var s := b.get_theme_stylebox(st).duplicate() as StyleBox
					s.content_margin_left = step[1]
					s.content_margin_right = step[1]
					b.add_theme_stylebox_override(st, s)
			if b.visible:
				need += b.get_combined_minimum_size().x + 8.0
		if need - 8.0 <= room:
			break
	_refit_panel()


## Brings the panel back in to the width SafeArea.fit() gave it, once the
## tabs have been made to fit that. (25 November: at Larger and Largest the
## menu ran off the right of the screen, Resume and every switch cut short.
## fit() had asked for the right width while the tabs were still full size,
## so the panel was held wider by them, and a Control doesn't come back in
## by itself when what's inside it gets smaller.)
func _refit_panel() -> void:
	if _panel == null:
		return
	var m := SafeArea.insets()
	var want := (SafeArea.screen().size.x - maxf(m.x, 28.0) - maxf(m.z, 28.0)) / SafeArea.ui_scale()
	if _panel.size.x > want + 0.5:
		_panel.size.x = want   # (no narrower than what's in it: Godot sees to that)


## Resume: commits a changed deck if it's legal, or asks what to do.
func request_close() -> void:
	if _overlay != null:
		return
	if _deck_changed():
		var probs := DuelCards.deck_problems(_deck_work)
		if probs.is_empty():
			Game.v2.deck = _deck_work.duplicate()
			Game.save_game()
		else:
			_confirm("Your deck isn't ready", "%s\nLeave without saving the changes to your deck?" % probs[0],
				"Keep editing", "Leave, undo changes", func(leave: bool) -> void:
					if leave:
						_deck_work = Array(Game.v2.get("deck", [])).duplicate()
						_close())
			return
	_close()


func _close() -> void:
	visible = false
	_clear()
	action.emit("resume")


func _deck_changed() -> bool:
	var a := _deck_work.duplicate()
	var b := Array(Game.v2.get("deck", [])).duplicate()
	a.sort()
	b.sort()
	return a != b


func toast(t: String) -> void:
	_toast.text = t
	var tw := create_tween()
	tw.tween_property(_toast, "modulate:a", 1.0, 0.2)
	tw.tween_interval(1.8)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.4)


## Esc, Tab or a pad's Start closes what's on top: a card's detail or a
## question, else the menu. Caught in _input, before the buttons see it: a
## tab button clicked with the mouse keeps the keyboard focus, and Godot
## would use Tab to move that focus instead.
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or not e.is_action_pressed("menu"):
		return
	get_viewport().set_input_as_handled()
	if _overlay != null:
		if _overlay.has_signal("closed"):
			_overlay.emit_signal("closed")   # a card's detail tidies itself away
		else:
			_overlay.queue_free()
			_overlay = null
	else:
		request_close()


func _clear() -> void:
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null
	for c in _content.get_children():
		# (hidden as well as freed: it's only gone at the frame's end, and until
		# then a wide page, the Deck's at Largest, would still hold the panel
		# as wide as itself under the page that follows it: _refit_panel)
		if c is CanvasItem:
			(c as CanvasItem).visible = false
		c.queue_free()


func show_tab(key: String) -> void:
	_refresh_tabs()
	if not tab_open(key) or not _tab_btns.has(key):
		key = "hero"
	tab = key
	for k in _tab_btns:
		_tab_btns[k].button_pressed = k == key
	_clear()
	var page: Control
	match key:
		"hero": page = _hero()
		"ledger": page = Ledger.new()   # Morrowen's Ledger: the story so far, and everyone met
		"standing": page = _standing()
		"deck": page = _deck()
		"codex": page = _codex()
		"items": page = _items()
		"howto": page = _howto()
		"controls": page = _controls()
		_: page = _options()
	_content.add_child(page)
	_refit_panel()   # (back in, if the page before this one had held it wider)


# ================================================================== hero ===

func _hero() -> Control:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 44)
	# --- left: who you are
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(520 if SafeArea.ui_scale() < 1.25 else 440, 0)   # (at the largest text the page ran off the right)
	left.add_theme_constant_override("separation", 12)
	hb.add_child(left)
	var pic := Portrait.new()
	pic.tex = DollArt.portrait("player")
	pic.custom_minimum_size = Vector2(300, 300)
	pic.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	left.add_child(pic)
	left.add_child(UITheme.label(Game.player_name, 58, UITheme.GOLD, "display_bold"))
	var patron := String(Game.profile.get("patron", ""))
	var gift_id := Lore.UNSWORN_GIFT if patron == "" else String(Lore.GODS[patron].gift)
	var sworn := "Unsworn: kneels to no god (+1 to every attribute)" if patron == "" else "Sworn to %s, %s (+3 %s)" % [Lore.GODS[patron].name, Lore.GODS[patron].title, Lore.ATTRIBUTE_NAMES[Lore.GODS[patron].attribute]]
	left.add_child(_wrap(sworn, 28, UITheme.TEXT))
	left.add_child(_wrap("Divine Gift: [b]%s[/b]. %s Once per duel." % [Lore.GIFTS[gift_id].name, DuelCards.gift_text(gift_id)], 26, UITheme.TEXT_DIM, true))
	var mins := int(Game.play_seconds / 60.0)
	left.add_child(UITheme.label("%s  ·  played %dh %02dm" % [_area_name(), mins / 60, mins % 60], 24, UITheme.TEXT_DIM))
	# --- right: rank, attributes, Resonance
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	hb.add_child(right)
	var v: Dictionary = Game.v2
	var rank := int(v.get("rank", 1))
	var rk := HBoxContainer.new()
	rk.add_theme_constant_override("separation", 20)
	right.add_child(rk)
	rk.add_child(UITheme.label("SIGIL RANK %d" % rank, 40, UITheme.GOLD, "display_bold"))
	var xb := Meter.new()
	xb.value = float(v.get("xp", 0)) / float(DuelRewards.xp_to_next(rank))
	xb.text = "%d / %d to Rank %d" % [int(v.get("xp", 0)), DuelRewards.xp_to_next(rank), rank + 1]
	xb.custom_minimum_size = Vector2(300, 44)
	xb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	xb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rk.add_child(xb)
	var seals: Array = v.get("seals", [])
	right.add_child(_wrap("Seals %d of 7  ·  your Rank can climb to %d (each kingdom's Seal raises it)  ·  cards up to %s answer you" % [
		seals.size(), Game.rank_cap(), Lore.TIER_NAMES[DuelRewards.tier_cap(rank)]], 24, UITheme.TEXT_DIM))
	var pts := int(v.get("points", 0))
	var head := HBoxContainer.new()
	right.add_child(head)
	head.add_child(UITheme.label("ATTRIBUTES", 32, UITheme.GOLD, "display_bold"))
	var pl := UITheme.label("   %d point%s to place: tap +" % [pts, "" if pts == 1 else "s"] if pts > 0 else "   Rank up to earn points to place", 26, UITheme.GOLD if pts > 0 else UITheme.TEXT_DIM)
	head.add_child(pl)
	right.add_child(_wrap("Each point adds %d Life in a duel and helps the Fate rolls of cards that draw on it." % DuelRules.life_per_attribute, 22, UITheme.TEXT_DIM))
	var gear := Items.gear_bonus(Game.equipped)
	for a in Lore.ATTRIBUTES:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		right.add_child(row)
		var g := GlyphIcon.new()
		g.glyph = a
		g.custom_minimum_size = Vector2(54, 64)
		row.add_child(g)
		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", -2)
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(tv)
		tv.add_child(UITheme.label(Lore.ATTRIBUTE_NAMES[a], 28, UITheme.TEXT, "display_bold"))
		var desc := UITheme.label(ATTR_TEXT[a], 21, UITheme.TEXT_DIM)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(desc)
		var p := Pips.new()
		p.base = int(Game.profile.get("base", {}).get(a, 3))
		p.total = int(Game.profile.get("attributes", {}).get(a, 3))
		p.gear = int(gear.get(a, 0))
		p.custom_minimum_size = Vector2(330, 40)
		p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(p)
		var val := UITheme.label(str(p.total), 34, UITheme.GOLD if p.total >= DuelRules.perk_level else UITheme.TEXT, "display_bold")
		val.custom_minimum_size = Vector2(46, 0)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(val)
		var plus := UITheme.button("+", true, 72)
		plus.custom_minimum_size = Vector2(72, 64)
		plus.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		plus.visible = pts > 0
		plus.disabled = p.base >= 10
		var attr: String = a
		plus.pressed.connect(func() -> void:
			if Game.spend_point(attr):
				Game.save_game()
				show_tab("hero"))
		row.add_child(plus)
	var tgt := String(v.get("target", ""))
	var codex := tab_open("codex")
	var res := "Your wins build Resonance towards [b]%s[/b]: %d / %d.%s" % [DuelCards.CARDS[tgt].name, int(v.get("banked", {}).get(tgt, 0)), DuelRewards.card_cost(tgt), " Change it in the Codex." if codex else ""] if tgt != "" and DuelCards.CARDS.has(tgt) \
		else ("Your wins make Resonance. Pick a card in the Codex to build it towards." if codex else "Your wins make Resonance, and Resonance makes new cards.")
	var sh := int(v.get("shards", 0))
	var sh_t := ("  Shards: %d, to forge cards yourself in the Codex." % sh) if sh > 0 and codex else ""
	# the purse, beside the Shards (once the Prologue's done: duels pay crowns from then)
	var cr := Game.crowns()
	var cr_t := ("  Purse: %d crown%s." % [cr, "" if cr == 1 else "s"]) if cr > 0 or Game.flag("beat_hunter") else ""
	right.add_child(_wrap(res + "  Attunement pool: %d." % int(v.get("pool", 0)) + sh_t + cr_t, 24, UITheme.TEXT_DIM, true))
	return _scroll(hb)


func _area_name() -> String:
	match Game.area:
		"ashford": return "Ashford"
		"solhaven": return "Solhaven"
	return Game.area.capitalize()


# ============================================================== standing ===

## (29 December, Gary: the gods after the Throne, then the rest, then people,
## and a family tree of who's with whom: GodsPage, from Pantheon's data)
func _standing() -> Control:
	return GodsPage.new()


# ================================================================== deck ===

func _deck() -> Control:
	if not Game.has_deck():
		if _deck_work.is_empty():
			return _empty_page("No deck yet", "Bram keeps his old decks in the cellar of the Crooked Lantern. You'll have one of your own before long.")
		return _first_deck()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 20)
	v.add_child(top)
	top.add_child(UITheme.label("YOUR DECK  %d / %d" % [_deck_work.size(), DuelRules.deck_size], 38, UITheme.GOLD, "display_bold"))
	var way := DuelArchetypes.of_cards(_deck_work)   # (the way it leans to, Phase E)
	var comp := UITheme.label(_deck_makeup(_deck_work) + ("  ·  Way: %s" % DuelArchetypes.arch_name(way) if way != "" else ""), 26, UITheme.TEXT_DIM)
	comp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	comp.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# (it wraps where the row is short of room, at Larger and Largest: unwrapped,
	# the row was as wide as its words whatever the panel was, and the Deck
	# page ran off the right of the screen. Two lines fit the row's height.)
	comp.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	comp.custom_minimum_size = Vector2(260, 0)
	top.add_child(comp)
	var add := UITheme.button("Add cards from the Codex", false, 0)
	add.custom_minimum_size = Vector2(0, 76)
	add.add_theme_font_size_override("font_size", 26)
	add.pressed.connect(func() -> void: show_tab("codex"))
	top.add_child(add)
	var probs := DuelCards.deck_problems(_deck_work)
	var st := UITheme.label(("Ready to duel." if not _deck_changed() else "Ready. Your changes are saved when you leave the menu.") if probs.is_empty() else "Not ready: " + probs[0],
		26, Color("8fe0a0") if probs.is_empty() else Color("ff8a80"))
	st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(st)
	v.add_child(_skill_row())
	var ids := []
	for id in Codex.all_ids():
		if _deck_work.has(id):
			ids.append(id)
	var grid := Codex.Grid.new()
	grid.show_filters = false
	grid.only = ids
	grid.deck = _deck_work
	grid.counts_from_deck = true
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.card_tapped.connect(func(id: String) -> void: _open_card(id))
	v.add_child(grid)
	return v


## The duel skill the player takes into their duels (27 October): one of
## those they know (DuelSkills.known: the starters, and any learned by
## beating their owner), with what it does under the buttons.
func _skill_row() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var l := UITheme.label("Duel skill", 28, UITheme.TEXT, "bold")
	l.custom_minimum_size = Vector2(170, 0)
	row.add_child(l)
	var words := UITheme.label("", 24, UITheme.TEXT_DIM)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var btns := []
	var cur := DuelSkills.chosen()
	for id in DuelSkills.known():
		var b := UITheme.button(DuelSkills.skill_name(id), false, 0)
		b.toggle_mode = true
		b.button_pressed = id == cur
		b.custom_minimum_size = Vector2(0, 60)
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(func() -> void:
			DuelSkills.choose(id)
			for o in btns:
				(o as Button).button_pressed = o == b
			words.text = _skill_words(id))
		btns.append(b)
		row.add_child(b)
	words.text = _skill_words(cur)
	box.add_child(words)
	return box


static func _skill_words(id: String) -> String:
	var from := String(DuelSkills.SKILLS.get(id, {}).get("from", ""))
	return "%s%s Works once a duel, by itself." % [DuelSkills.text(id), (" (Learned from %s.)" % from) if from != "" else ""]


## "1 Totem  ·  11 Rites"
static func _deck_makeup(cards: Array) -> String:
	var counts := {}
	for id in cards:
		var k: String = DuelCards.CARDS[id].kind
		counts[k] = int(counts.get(k, 0)) + 1
	var parts := []
	for k in ["totem", "rite", "ward", "summon"]:
		if counts.has(k):
			parts.append("%d %s%s" % [counts[k], k.capitalize(), "" if int(counts[k]) == 1 else "s"])
	return "  ·  ".join(parts)


## Bram's Spark deck, before the player has a full deck of their own: shown
## card by card (tap one to read it), but it can't be changed.
func _first_deck() -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 20)
	v.add_child(top)
	var head := "BRAM'S SPARK DECK" if Game.flag("first_deck") else "YOUR FIRST DECK"
	top.add_child(UITheme.label("%s  ·  %d CARDS" % [head, _deck_work.size()], 38, UITheme.GOLD, "display_bold"))
	var comp := UITheme.label(_deck_makeup(_deck_work), 26, UITheme.TEXT_DIM)
	comp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	comp.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# (it wraps where the row is short of room, at Larger and Largest: unwrapped,
	# the row was as wide as its words whatever the panel was, and the Deck
	# page ran off the right of the screen. Two lines fit the row's height.)
	comp.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	comp.custom_minimum_size = Vector2(260, 0)
	top.add_child(comp)
	v.add_child(_wrap("A first deck. A full deck is %d cards, and you'll build your own later from the cards you collect. Tap a card to read it." % DuelRules.deck_size,
		26, UITheme.TEXT))
	var ids := []
	for id in Codex.all_ids():
		if _deck_work.has(id):
			ids.append(id)
	var grid := Codex.Grid.new()
	grid.show_filters = false
	grid.only = ids
	grid.deck = _deck_work
	grid.counts_from_deck = true
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.card_tapped.connect(func(id: String) -> void: _open_card(id))
	v.add_child(grid)
	return v


# ================================================================= codex ===

func _codex() -> Control:
	var grid := Codex.Grid.new()
	grid.deck = _deck_work
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.card_tapped.connect(func(id: String) -> void: _open_card(id))
	return grid


func _open_card(id: String) -> void:
	var d := Codex.Detail.new()
	d.id = id
	d.deck = _deck_work if Game.has_deck() else null
	d.closed.connect(func() -> void:
		d.queue_free()
		_overlay = null
		show_tab(tab))
	d.changed.connect(func() -> void: Game.save_game())
	add_child(d)
	_overlay = d


## The card whose detail is open, or "".
func open_card_id() -> String:
	return (_overlay as Codex.Detail).id if _overlay is Codex.Detail else ""


## Closes an open card detail (as its Close button does).
func close_card() -> void:
	if _overlay is Codex.Detail:
		(_overlay as Codex.Detail).closed.emit()


# ============================================================ pack tour ===

## Where something in the menu is on screen, for Bram's pack tour (PackTour):
## tab:<key>, tabs, resume, deck_grid / codex_grid / card (the cards in view),
## card:<id>, detail (an open card's face), close (its Close button). Empty
## if it isn't showing.
func tour_rect(what: String) -> Rect2:
	if not visible:
		return Rect2()
	if what.begins_with("tab:"):
		var b: Button = _tab_btns.get(what.substr(4))
		return b.get_global_rect() if b != null and b.visible else Rect2()
	match what:
		"tabs":
			return _tab_bar.get_global_rect()
		"resume":
			return _resume.get_global_rect()
		"detail":
			return (_overlay as Codex.Detail).focus_rect() if _overlay is Codex.Detail else Rect2()
		"close":
			return (_overlay as Codex.Detail).close_rect() if _overlay is Codex.Detail else Rect2()
		"deck_grid", "codex_grid", "card":
			var g := _page_grid()
			return g.cells_rect() if g != null else Rect2()
	if what.begins_with("card:"):
		var g2 := _page_grid()
		return g2.cells_rect(what.substr(5)) if g2 != null else Rect2()
	return Rect2()


## The card grid on the page showing now, if it has one.
func _page_grid() -> Codex.Grid:
	var todo: Array = _content.get_children()
	while not todo.is_empty():
		var n: Node = todo.pop_front()
		if n.is_queued_for_deletion():
			continue
		if n is Codex.Grid:
			return n
		todo.append_array(n.get_children())
	return null


# ================================================================= items ===

func _items() -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.add_child(UITheme.label("EQUIPMENT", 34, UITheme.GOLD, "display_bold"))
	v.add_child(_wrap("Charms are found and earned on your journey. Each one you wear lifts an attribute, and counts in every duel.", 24, UITheme.TEXT_DIM))
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 20)
	v.add_child(slots)
	var owned := Items.gear_owned()
	for s in Items.SLOTS:
		var box := PanelContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_theme_stylebox_override("panel", UITheme.sb(Color(0.07, 0.08, 0.13, 0.95), Color(UITheme.GOLD_DIM, 0.6), 16, 2, 22))
		slots.add_child(box)
		var bv := VBoxContainer.new()
		bv.add_theme_constant_override("separation", 6)
		box.add_child(bv)
		bv.add_child(UITheme.label(Items.SLOT_NAMES[s].to_upper(), 24, UITheme.GOLD_DIM, "bold"))
		var worn := String(Game.equipped.get(s, ""))
		if worn != "":
			bv.add_child(UITheme.label(Items.ITEMS[worn].name, 32, UITheme.GOLD, "display_bold"))
			bv.add_child(UITheme.label(Items.bonus_text(worn), 26, UITheme.TEXT))
		else:
			bv.add_child(UITheme.label("Empty", 32, Color(1, 1, 1, 0.35), "display_bold"))
			bv.add_child(UITheme.label(Items.SLOT_HINTS[s], 22, UITheme.TEXT_DIM))
		for id in owned:
			if String(Items.ITEMS[id].slot) != s:
				continue
			var wearing: bool = worn == id
			var b := UITheme.button(("Take off " if wearing else "Wear ") + String(Items.ITEMS[id].name), false, 0)
			b.custom_minimum_size = Vector2(0, 72)
			b.add_theme_font_size_override("font_size", 24)
			var slot: String = s
			var item: String = id
			b.pressed.connect(func() -> void:
				Game.equip(slot, "" if wearing else item)
				show_tab("items"))
			bv.add_child(b)
	v.add_child(_gap(10))
	v.add_child(UITheme.label("CARRIED", 34, UITheme.GOLD, "display_bold"))
	var carried := Items.story_items()
	if carried.is_empty():
		v.add_child(_wrap("Nothing yet.", 24, UITheme.TEXT_DIM))
	for id in carried:
		var d: Dictionary = Items.ITEMS[id]
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 2)
		row.add_child(UITheme.label(d.name, 30, UITheme.TEXT, "display_bold"))
		row.add_child(_wrap(d.text, 24, UITheme.TEXT_DIM))
		v.add_child(row)
	return _scroll(v)


# ============================================================== controls ===

## "phone", "tablet" or "computer", from the device the game is running on.
## (DisplayServer.is_touchscreen_available() can't be used: the project
## emulates touch from the mouse, which makes it true everywhere.)
static func device_kind() -> String:
	var touch := OS.has_feature("mobile")
	if OS.has_feature("web"):
		touch = OS.has_feature("web_ios") or OS.has_feature("web_android")
		if not touch:
			# an iPad's Safari says it's a Mac; touch points give it away
			var mt = JavaScriptBridge.eval("navigator.maxTouchPoints || 0", true)
			touch = mt != null and int(mt) > 1
	if not touch:
		return "computer"
	var s := DisplayServer.window_get_size()
	var r := float(maxi(s.x, s.y)) / float(maxi(1, mini(s.x, s.y)))
	return "tablet" if r < 1.6 else "phone"


const CONTROLS := {
	"phone": {
		"name": "Phone",
		"note": "Turn your phone sideways. In Safari, Share > Add to Home Screen gives you a full-screen app.",
		"explore": [
			["Walk", "Drag anywhere on the screen: a joystick appears under your thumb."],
			["Walk to a spot", "Tap the ground."],
			["Talk or duel", "Walk up to someone and tap the round button (bottom right), or tap them."],
			["Next line", "Tap the conversation box."],
			["Answer", "Tap the answer you want."],
			["Zoom", "Pinch with two fingers, or tap + or − at the right."],
			["Pause menu", "Tap ☰ at the top right."],
		],
		"duel": [
			["Look at a card", "Tap it in your hand to see the whole card."],
			["Call a Totem", "Tap it in your hand, then tap an empty slot."],
			["Attack", "Tap your Totem, choose a move, then tap the target."],
			["Rite or Ward", "Tap the card, then the button that appears (or its target)."],
			["Your god's Gift", "Tap the medallion beside End Turn (once a duel)."],
			["End your turn", "Tap the big emblem, bottom right."],
			["Change your mind", "Tap Cancel, or tap an empty part of the board."],
			["Zoom the field", "Pinch with two fingers (a little in or out)."],
			["Duel menu", "Tap ☰ at the top right: speed, the duel log, restart."],
		],
	},
	"tablet": {
		"name": "iPad / tablet",
		"note": "Everything works the same as on a phone, with more room. Hold it sideways. A keyboard case works too: the computer keys apply.",
		"explore": [
			["Walk", "Drag anywhere on the screen, or tap the ground to walk there."],
			["Talk or duel", "Tap the round button (bottom right) when it appears, or tap the person."],
			["Next line", "Tap the conversation box."],
			["Answer", "Tap the answer you want."],
			["Zoom", "Pinch with two fingers, or tap + or − at the right."],
			["Pause menu", "Tap ☰ at the top right."],
		],
		"duel": [
			["Look at a card", "Tap it in your hand."],
			["Call a Totem", "Tap it in your hand, then tap an empty slot."],
			["Attack", "Tap your Totem, choose a move, then tap the target."],
			["Rite or Ward", "Tap the card, then the button that appears (or its target)."],
			["Your god's Gift", "Tap the medallion beside End Turn."],
			["End your turn", "Tap the big emblem, bottom right."],
			["Change your mind", "Tap Cancel."],
			["Zoom the field", "Pinch with two fingers (a little in or out)."],
			["Duel menu", "Tap ☰ at the top right."],
		],
	},
	"computer": {
		"name": "Laptop / computer",
		"note": "Mouse or trackpad: click wherever the phone version says tap.",
		"explore": [
			["Walk", "W A S D or the arrow keys."],
			["Walk to a spot", "Click the ground."],
			["Talk or duel", "E, Space or Enter when the round button shows, or click the person."],
			["Next line", "Click, or E / Space / Enter."],
			["Answer", "Click it, or pick it with the arrow keys and press Enter (or E)."],
			["Zoom", "Mouse wheel, pinch on a trackpad, the + and − keys, or click + or −."],
			["Pause menu", "Esc or Tab."],
		],
		"duel": [
			["Look at a card", "Click it in your hand."],
			["Call a Totem", "Click it, then click an empty slot."],
			["Attack", "Click your Totem, choose a move, then click the target."],
			["Rite or Ward", "Click the card, then the button that appears (or its target)."],
			["Your god's Gift", "Click the medallion beside End Turn."],
			["End your turn", "Space (with nothing selected), or click the big emblem."],
			["Change your mind", "Esc or right-click."],
			["Zoom the field", "Mouse wheel, or pinch on a trackpad (a little in or out)."],
			["Duel menu", "Esc with nothing selected, or click ☰."],
			["Bram's lessons", "Click, or E / Space / Enter, to go on."],
		],
	},
	"controller": {
		"name": "Controller",
		"note": "Xbox, PlayStation and MFi controllers work while exploring. Duels need taps or the mouse for now.",
		"explore": [
			["Walk", "Left stick."],
			["Talk or duel", "A (Cross on PlayStation)."],
			["Next line", "A (Cross)."],
			["Answer", "Left stick or d-pad to choose, then A (Cross)."],
			["Zoom", "Right stick up (closer) and down (further)."],
			["Pause menu", "Start (Options)."],
		],
		"duel": [
			["Duels", "Use touch or the mouse for now. Full controller duels come later."],
			["Bram's lessons", "A (Cross) moves his explanations on. When he says tap, use touch or the mouse."],
		],
	},
}


func _controls() -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	var here := device_kind()
	var body := VBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var btns := {}
	var fill := func(kind: String) -> void:
		for c in body.get_children():
			c.queue_free()
		for k in btns:
			btns[k].button_pressed = k == kind
		var d: Dictionary = CONTROLS[kind]
		var note := _wrap(d.note, 24, UITheme.TEXT_DIM)
		body.add_child(note)
		var cols := HBoxContainer.new()
		cols.add_theme_constant_override("separation", 40)
		cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
		body.add_child(cols)
		for part in [["EXPLORING", d.explore], ["DUELLING", d.duel]]:
			var c := VBoxContainer.new()
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			c.add_theme_constant_override("separation", 8)
			cols.add_child(c)
			c.add_child(UITheme.label(part[0], 30, UITheme.GOLD, "display_bold"))
			for line in part[1]:
				var r := HBoxContainer.new()
				r.add_theme_constant_override("separation", 16)
				var a := UITheme.label(line[0], 25, UITheme.TEXT, "bold")
				a.custom_minimum_size = Vector2(230, 0)
				r.add_child(a)
				var how := UITheme.label(line[1], 25, Color(UITheme.TEXT, 0.85))
				how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				how.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				r.add_child(how)
				c.add_child(r)
	for k in ["phone", "tablet", "computer", "controller"]:
		var label: String = CONTROLS[k].name + ("  (this device)" if k == here else "")
		var b := UITheme.button(label, false, 0)
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(0, 72)
		b.add_theme_font_size_override("font_size", 25)
		var kind: String = k
		b.pressed.connect(func() -> void: fill.call(kind))
		row.add_child(b)
		btns[k] = b
	v.add_child(_scroll(body))
	fill.call(here)
	return v


# =========================================================== how to duel ===

## The manual (DuelManual): a chapter for everything the game has taught so
## far, in plain words, with the element chart once it's been shown. (Until
## 25 October this page listed Bram's lines as he'd said them; Gary: "it
## needs to be a proper easy-to-read manual".)
func _howto() -> Control:
	var secs: Array = DuelManual.sections()
	if secs.is_empty():
		return _empty_page("How to Duel", "Nothing to read yet. Once you've a deck in your hands, everything you're shown about duelling is set down here, chapter by chapter, so you can read it again.")
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.add_child(_wrap("Everything you've been shown about duelling so far, set out plainly. New chapters appear as you learn more.", 24, UITheme.TEXT_DIM))
	for s in secs:
		v.add_child(_gap(16))
		v.add_child(UITheme.label(String(s.title).to_upper(), 30, UITheme.GOLD, "display_bold"))
		for item in s.body:
			if item is Dictionary and (item as Dictionary).has("bullets"):
				for b in item.bullets:
					var r := HBoxContainer.new()
					r.add_theme_constant_override("separation", 14)
					var dot := UITheme.label("•", 25, UITheme.GOLD_DIM, "bold")
					dot.custom_minimum_size = Vector2(24, 0)
					r.add_child(dot)
					var say := UITheme.label(String(b), 25, UITheme.TEXT)
					say.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					say.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					r.add_child(say)
					v.add_child(r)
			else:
				var p := UITheme.label(String(item), 25, UITheme.TEXT)
				p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				v.add_child(p)
		if bool(s.get("chart", false)):
			var chart := ElementChart.new()
			chart.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			v.add_child(chart)
	v.add_child(_gap(20))
	return _scroll(v)


# =============================================================== options ===

## The Options. (25 November, Gary's yes to "Put the Options page in two
## columns so nothing needs scrolling.": it was one column of some 25 rows,
## two screens tall, the duel's rows and both speed buttons below the fold.)
## With room for it (OPT_TWO_ROOM: a Mac, or a phone held sideways, at the
## Normal text size) it's two columns, each a screen tall and no taller:
## sound and picture on the left, duels on the right, saving and the small
## print under the duels. Narrower names, buttons and sliders than the one
## column has, rows 64 high for its 72 and 96, and a row's note under it and
## not beside it. At Larger and Largest, or on a narrow screen, it's one
## column that scrolls, in the same order (left's rows, then right's).
const OPT_TWO_ROOM := 1760.0     # the panel's width, in the menu's own units, from which there are two columns
var _opt_two := false
var _opt_name_w := 300           # a row's name...
var _opt_btn_w := 200            # ...each of its choices...
var _opt_gap := 24               # ...and the gap between them


## How wide the panel is, in the menu's own units (as _fit_tabs works it out).
func _options_room() -> float:
	var m := SafeArea.insets()
	return (SafeArea.screen().size.x - maxf(m.x, 28.0) - maxf(m.z, 28.0)) / SafeArea.ui_scale() - 44.0


func _options() -> Control:
	_opt_two = _options_room() >= OPT_TWO_ROOM
	_opt_name_w = 264 if _opt_two else 300   # (264: "Background sounds", the longest of them)
	_opt_btn_w = 176 if _opt_two else 200
	_opt_gap = 16 if _opt_two else 24
	var sep := 6 if _opt_two else 16
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", sep)
	var right := left
	if _opt_two:
		right = VBoxContainer.new()
		right.add_theme_constant_override("separation", sep)

	# ---- sound and picture
	left.add_child(_slider("Music", "music", 0.8, func() -> void: Music.apply_volume()))
	left.add_child(_slider("Sound effects", "sfx", 0.9, func() -> void: pass))
	# (12 November, Gary: "Yes re the slider") each place's own quiet sound,
	# apart from the other effects: Ambience reads it as it plays
	left.add_child(_slider("Background sounds", Ambience.SETTING, Ambience.SETTING_DEFAULT, func() -> void: pass))
	left.add_child(_slider("Text speed", "text_speed", 1.0, func() -> void: pass, 0.5, 2.5))
	# the walking camera: left is further out, right closer in (World eases to it)
	var zoom := _slider("Camera zoom", "cam_zoom", 1.0, func() -> void: pass, World.ZOOM_MIN, World.ZOOM_MAX)
	var zs: HSlider = zoom.get_child(1)
	var reset := UITheme.button("Reset", false, 150 if _opt_two else 170)
	reset.custom_minimum_size = Vector2(150 if _opt_two else 170, 56 if _opt_two else 64)
	reset.add_theme_font_size_override("font_size", 26)
	reset.pressed.connect(func() -> void: zs.value = 1.0)
	zoom.add_child(reset)
	left.add_child(zoom)
	# bigger words and buttons in the world, its menus and films, for a small phone (SafeArea.ui_scale())
	var size_opts := []
	for nm in SafeArea.UI_SCALES:
		size_opts.append([float(SafeArea.UI_SCALES[nm]), String(nm)])
	left.add_child(_choice_row("Text and buttons size" if not _opt_two else "Text size", size_opts,
		func(val) -> bool: return is_equal_approx(SafeArea.ui_scale(), float(val)),
		func(val) -> void:
			Game.settings["ui_scale"] = float(val)
			Game.save_settings()
			SafeArea.refresh()))
	if Gfx.is_phone():
		left.add_child(_check_noted("Smooth graphics", "recommended on a phone; off is the Mac's full settings",
			"Smooth graphics (recommended on a phone; off = the Mac's full settings)", not Gfx.full(), func(on: bool) -> void:
				Game.settings["graphics"] = "smooth" if on else "full"
				Gfx.setup(get_tree())
				toast("Fully applies the next time a place loads")))
	else:
		# (11 November) the frame-rate guard on a Mac or PC (Gfx.Guard)
		left.add_child(_check_noted("Keep the frame rate smooth", "draws fewer of the 3D's pixels, only while this computer can't keep up",
			"Keep the frame rate smooth (draws fewer of the 3D's pixels and rebuilds the rest, only while this computer can't keep up)", Gfx.Guard.on(), func(on: bool) -> void:
				Game.settings["smooth_auto"] = on
				Gfx.setup(get_tree())))
		# (14 November) the sharpest picture a Mac or PC can be asked for (Gfx.Best)
		left.add_child(_check_noted("Best picture", "sharper edges and finer shadows; all the light is kept whatever the frame rate",
			"Best picture (sharper edges and finer shadows; all the light is kept whatever the frame rate)", Gfx.Best.on(), func(on: bool) -> void:
				Game.settings["best_picture"] = on
				Gfx.setup(get_tree())
				toast("Best picture on" if on else "Best picture off")))
	# (14 November) the phone shaking in the hand on a big blow (Haptics); only
	# where there's a motor to shake
	if Haptics.can():
		left.add_child(_check_noted("Vibration", "the phone shakes on the biggest blows",
			"Vibration (the phone shakes on the biggest blows)", Haptics.on(), func(on: bool) -> void:
				Game.settings["vibration"] = on
				if on:
					Haptics.kind(Haptics.BLOW)))
	left.add_child(_check("Show frame rate", bool(Game.settings.get("show_fps", false)), func(on: bool) -> void:
		Game.settings["show_fps"] = on
		Gfx.FpsMeter.show_on(get_tree(), on)))
	if not OS.has_feature("web"):
		# (18 November) what the picture costs this computer, timed where the
		# player stands (SpeedTest): the menu steps aside while it runs
		var st := _opt_button("Test this computer's speed (about a minute)" if not _opt_two else "Test speed (about a minute)", 640)
		st.pressed.connect(func() -> void:
			if not SpeedTest.running:
				SpeedTest.run(get_tree(), self, _area_name()))
		# (24 November) the game's own record of how fast each part ran this
		# time and the time before (PerfLog), to paste to a session
		var pl := _opt_button("Copy the speed log (how fast each part of the game ran)" if not _opt_two else "Copy the speed log", 640)
		pl.pressed.connect(func() -> void:
			DisplayServer.clipboard_set(PerfLog.everything())
			toast("Speed log copied: paste it to Claude"))
		if _opt_two:
			# (side by side in a column: a row saved, which is what lets the page end on the screen)
			var speed := HBoxContainer.new()
			speed.add_theme_constant_override("separation", 12)
			speed.add_child(st)
			speed.add_child(pl)
			left.add_child(speed)
		else:
			left.add_child(st)
			left.add_child(pl)
	left.add_child(_check("Show advert placeholders (this early build only)", bool(Game.settings.get("ad_previews", true)), func(on: bool) -> void:
		Game.settings["ad_previews"] = on))

	# ---- duels
	# how fast a duel plays out (27 October; the duel's own Speed button too)
	right.add_child(_choice_row("Battle speed", [[1.0, "Normal"], [2.0, "Fast"], [4.0, "Fastest"]],
		func(val) -> bool: return is_equal_approx(float(Game.settings.get("duel_speed", 1.0)), float(val)),
		func(val) -> void:
			Game.settings["duel_speed"] = float(val)
			Game.save_settings()))
	# the duel's camera (8 November; the duel's own Camera button too):
	# travelling round the board, or locked where it always was
	right.add_child(_choice_row("Duel camera", [["moving", "Moving"], ["locked", "Locked"]],
		func(val) -> bool: return DuelField3D.camera_moving() == (String(val) == "moving"),
		func(val) -> void:
			Game.settings["duel_camera"] = String(val)
			Game.save_settings(),
		"moving travels round the board between your choices"))
	# the camera cutting in when a Totem attacks (25 November, Gary's yes to "A
	# switch in the duel's options to turn the attack shots off"; the duel's
	# own Menu has it too): DuelScreen.attack_shots
	right.add_child(_choice_row("Attack shots", [[true, "On"], [false, "Off"]],
		func(val) -> bool: return DuelScreen.attack_shots() == bool(val),
		func(val) -> void: DuelScreen.set_attack_shots(bool(val)),
		"off keeps the camera still when Totems attack"))
	# how long the words in a duel stay up (29 October, Gary: "The text in the
	# battles goes by very quickly"; DuelReading): Normal is the new, longer default
	var read_opts := []
	for k in DuelReading.ORDER:
		read_opts.append([String(k), String(DuelReading.LEVELS[k].name)])
	right.add_child(_choice_row("Reading time", read_opts,
		func(val) -> bool: return DuelReading.key() == String(val),
		func(val) -> void: DuelReading.set_level(String(val)),
		"how long the words in a duel stay up"))
	# the response window in a duel (Phase A): ask whenever an answer is held,
	# only when one can be paid for, or never (the action goes ahead)
	right.add_child(_choice_row("Ask me to respond", [["always", "Always"], ["can", "Only when I can"], ["never", "Never"]],
		func(val) -> bool: return String(Game.settings.get("respond", "can")) == String(val),
		func(val) -> void:
			Game.settings["respond"] = String(val)
			Game.save_settings(),
		"", 24, [150, 240, 150] if _opt_two else []))
	# Gary's Summon clips in a duel (SummonVideo; 12 November: "a button in
	# the game setting for summons play full video or 3 second intro"): the
	# whole film every time, the three-second cut every time, the whole film
	# once and the cut after (as it was), or none; what the choice does in a
	# line under the buttons
	var video_words := UITheme.label(String(SummonVideo.MODE_WORDS[SummonVideo.mode()]), 22 if _opt_two else 24, UITheme.TEXT_DIM)
	video_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var video_opts := []
	for m in SummonVideo.MODES:
		video_opts.append([String(m), String(SummonVideo.MODE_NAMES[m])])
	var videos := _choice_row("Summon videos", video_opts,
		func(val) -> bool: return SummonVideo.mode() == String(val),
		func(val) -> void:
			SummonVideo.set_mode(String(val))
			video_words.text = String(SummonVideo.MODE_WORDS[String(val)]),
		"", 26, [], _opt_two)
	right.add_child(videos)
	var video_row := HBoxContainer.new()
	var video_gap := Control.new()
	video_gap.custom_minimum_size = Vector2(0 if _opt_two else 324, 0)
	video_row.add_child(video_gap)
	video_words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	video_row.add_child(video_words)
	right.add_child(video_row)
	right.add_child(_check("3D duel field", bool(Game.settings.get("duel_3d", true)), func(on: bool) -> void:
		Game.settings["duel_3d"] = on))

	# ---- saving, and the small print
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20 if not _opt_two else 12)
	right.add_child(row)
	var save := _opt_button("Save game", 360 if not _opt_two else 300)
	save.pressed.connect(func() -> void:
		if Game.save_game():
			toast("Game saved"))
	row.add_child(save)
	var title := _opt_button("Save and quit to title", 460 if not _opt_two else 420)
	title.pressed.connect(func() -> void:
		_confirm("Quit to the title screen?", "Your game is saved first.", "Stay", "Quit to title", func(yes: bool) -> void:
			if yes:
				visible = false
				_clear()
				action.emit("title")))
	row.add_child(title)
	if not _opt_two:
		right.add_child(_gap(10))
	var small := 20 if _opt_two else 22
	var prints := [
		"The Covenant War: Throne of Ages  ·  made by Gary Mannion  ·  early build %s" % Packs.build_label(),
		NoticeScreen.COPYRIGHT,
		# where to send what's wrong (the notice's second page says the same)
		"Found something that doesn't work or look right? Tell Gary: %s" % NoticeScreen.CONTACT]
	for i in prints.size():
		var pl2 := UITheme.label(String(prints[i]), small, UITheme.TEXT_DIM)
		if _opt_two:
			pl2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# (in two columns the last of them is the left's foot: the left is the shorter)
		(left if _opt_two and i == 2 else right).add_child(pl2)
	# where the last launch got to, for a phone that stuck (LaunchLog)
	var ll: Label = null
	if LaunchLog.last() != "":
		ll = UITheme.label("Last launch: %s" % LaunchLog.last(), 18 if _opt_two else 20, UITheme.TEXT_DIM)
		ll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var page: Control = left
	if not _opt_two:
		if ll != null:
			right.add_child(ll)
	else:
		var cols := HBoxContainer.new()
		cols.add_theme_constant_override("separation", 40)
		left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cols.add_child(left)
		cols.add_child(right)
		page = cols
		if ll != null:
			# (the last launch: one faint line the page's whole width, under both columns)
			page = VBoxContainer.new()
			page.add_theme_constant_override("separation", sep)
			page.add_child(cols)
			page.add_child(ll)
	var sc := _scroll(page)
	# a new text size, or the window pulled to another shape, while the page
	# is up: laid out again if it's now the other number of columns (two
	# columns left up at Larger ran off the panel's side and its foot)
	SafeArea.watch(sc, func() -> void:
		if tab == "options" and visible and (_options_room() >= OPT_TWO_ROOM) != _opt_two:
			show_tab.call_deferred("options"))
	return sc


## One of the Options' rows of choices: its name, a button for each of `opts`
## ([value, words]), the one `is_on` says is the setting lit, `pick` called
## with the value of the one pressed. `note`: small words after the buttons
## (one column) or under them (two). `widths`: the buttons' own, if not the
## page's. `above`: the name on a line of its own over the buttons (a row of
## four in a column).
func _choice_row(title: String, opts: Array, is_on: Callable, pick: Callable, note := "", font := 26, widths: Array = [], above := false) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", _opt_gap)
	var l := UITheme.label(title, 30, UITheme.TEXT, "bold")
	if not above:
		l.custom_minimum_size = Vector2(_opt_name_w, 0)
		row.add_child(l)
	var btns := []
	for i in opts.size():
		var o: Array = opts[i]
		var w := int(widths[i]) if i < widths.size() else _opt_btn_w
		var b := UITheme.button(String(o[1]), false, w)
		b.toggle_mode = true
		b.button_pressed = bool(is_on.call(o[0]))
		b.custom_minimum_size = Vector2(w, 64)
		b.add_theme_font_size_override("font_size", font)
		b.pressed.connect(func() -> void:
			pick.call(o[0])
			for x in btns:
				(x as Button).button_pressed = x == b)
		btns.append(b)
		row.add_child(b)
	if above:
		var over := VBoxContainer.new()
		over.add_theme_constant_override("separation", 2)
		over.add_child(l)
		over.add_child(row)
		return over
	if note == "":
		return row
	var n := UITheme.label(note, 22 if not _opt_two else 20, UITheme.TEXT_DIM)
	if not _opt_two:
		n.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(n)
		return row
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.add_child(row)
	var under := HBoxContainer.new()
	var g := Control.new()
	g.custom_minimum_size = Vector2(_opt_name_w + _opt_gap, 0)
	under.add_child(g)
	under.add_child(n)
	box.add_child(under)
	return box


## A switch whose words are too long for a column: `short` with `note` under
## it in small words there, `long` on one line where the page is one column
## and wide enough for it (OPT_LONG_ROOM: narrower than that, at Larger on a
## Mac, the longest of them made the whole page scroll sideways).
const OPT_LONG_ROOM := 1640.0
func _check_noted(short: String, note: String, long: String, on: bool, f: Callable) -> Control:
	if not _opt_two and _options_room() >= OPT_LONG_ROOM:
		return _check(long, on, f)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.add_child(_check(short, on, f))
	var n := UITheme.label(note, 20 if _opt_two else 22, UITheme.TEXT_DIM)
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(n)
	return box


## One of the Options' plain buttons: as tall as a thumb wants in one column
## (UITheme.TOUCH), a row's height in two, and no wider than its words.
func _opt_button(text: String, min_w: int) -> Button:
	var b := UITheme.button(text, false, min_w)
	if _opt_two:
		b.custom_minimum_size = Vector2(0, 64)
		b.add_theme_font_size_override("font_size", 26)
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return b


func _slider(label: String, key: String, def: float, after: Callable, lo := 0.0, hi := 1.0) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", _opt_gap)
	var l := UITheme.label(label, 30, UITheme.TEXT, "bold")
	l.custom_minimum_size = Vector2(_opt_name_w, 0)
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = 0.05
	s.value = float(Game.settings.get(key, def))
	s.custom_minimum_size = Vector2(700, 64)
	if _opt_two:
		# (25 November: in a column it's as wide as the column leaves it, and a little lower)
		s.custom_minimum_size = Vector2(380, 56)
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_theme_icon_override("grabber", _grabber())
	s.add_theme_icon_override("grabber_highlight", _grabber())
	s.add_theme_stylebox_override("slider", UITheme.sb(Color(1, 1, 1, 0.12), Color(0, 0, 0, 0), 8, 0, 4))
	s.add_theme_stylebox_override("grabber_area", UITheme.sb(Color(UITheme.GOLD, 0.6), Color(0, 0, 0, 0), 8, 0, 4))
	s.add_theme_stylebox_override("grabber_area_highlight", UITheme.sb(UITheme.GOLD, Color(0, 0, 0, 0), 8, 0, 4))
	s.value_changed.connect(func(x: float) -> void:
		Game.settings[key] = x
		Game.save_settings()
		after.call())
	row.add_child(s)
	return row


static var _switch_tex := {}


## A big on/off switch for the options, easy to hit with a thumb.
static func _switch(on: bool) -> Texture2D:
	if _switch_tex.has(on):
		return _switch_tex[on]
	var w := 96
	var h := 52
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var track := Color(UITheme.GOLD, 0.9) if on else Color(1, 1, 1, 0.18)
	var knob_x := w - h * 0.5 if on else h * 0.5
	for y in h:
		for x in w:
			var cx := clampf(float(x), h * 0.5, w - h * 0.5)
			var d := Vector2(x + 0.5 - cx, y + 0.5 - h * 0.5).length()
			var a := clampf(h * 0.5 - d, 0.0, 1.0)
			var c := Color(track, track.a * a)
			var dk := Vector2(x + 0.5 - knob_x, y + 0.5 - h * 0.5).length()
			var ka := clampf(h * 0.5 - 5.0 - dk, 0.0, 1.0)
			if ka > 0.0:
				c = c.lerp(Color(1, 1, 1, 1) if on else Color("c9c6d6"), ka)
				c.a = maxf(c.a, ka)
			img.set_pixel(x, y, c)
	_switch_tex[on] = ImageTexture.create_from_image(img)
	return _switch_tex[on]


static var _grab_tex: Texture2D


static func _grabber() -> Texture2D:
	if _grab_tex == null:
		var img := Image.create(40, 40, false, Image.FORMAT_RGBA8)
		for y in 40:
			for x in 40:
				var d := Vector2(x - 19.5, y - 19.5).length()
				var a := clampf(19.0 - d, 0.0, 1.0)
				var c := UITheme.GOLD if d < 15.0 else Color("1a2036")
				img.set_pixel(x, y, Color(c, a))
		_grab_tex = ImageTexture.create_from_image(img)
	return _grab_tex


func _check(label: String, on: bool, f: Callable) -> Control:
	var c := CheckButton.new()
	c.text = label
	c.button_pressed = on
	c.add_theme_font_size_override("font_size", 28)
	c.custom_minimum_size = Vector2(0, 72)
	if _opt_two:
		# (in a column it's as low as its switch lets it be: 60 for 72)
		# (its box is the theme's, which it only has once it's in the tree)
		c.custom_minimum_size = Vector2(0, 60)
		c.ready.connect(func() -> void:
			for st in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
				if c.has_theme_stylebox(st):
					var box := c.get_theme_stylebox(st).duplicate() as StyleBox
					box.content_margin_top = 4
					box.content_margin_bottom = 4
					c.add_theme_stylebox_override(st, box))
	c.add_theme_icon_override("checked", _switch(true))
	c.add_theme_icon_override("unchecked", _switch(false))
	c.add_theme_icon_override("checked_disabled", _switch(true))
	c.add_theme_icon_override("unchecked_disabled", _switch(false))
	c.toggled.connect(func(x: bool) -> void:
		f.call(x)
		Game.save_settings())
	return c


# ================================================================ helpers ===

func _wrap(t: String, fs: int, c: Color, bb := false) -> Control:
	if bb:
		var r := RichTextLabel.new()
		r.bbcode_enabled = true
		r.fit_content = true
		r.scroll_active = false
		r.text = t
		r.add_theme_font_size_override("normal_font_size", fs)
		r.add_theme_font_size_override("bold_font_size", fs)
		r.add_theme_color_override("default_color", c)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return r
	var l := UITheme.label(t, fs, c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _gap(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c


func _scroll(inner: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	# a page too wide for the panel (a big text size on a small screen) scrolls
	# sideways rather than pushing the menu off the screen
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(inner)
	return s


func _empty_page(head: String, body: String) -> Control:
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	var h := UITheme.label(head, 44, UITheme.GOLD, "display_bold")
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(h)
	var b := UITheme.label(body, 28, UITheme.TEXT_DIM)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(b)
	return v


## A yes/no box over the menu. done(yes) is called with the answer.
func _confirm(head: String, body: String, no_text: String, yes_text: String, done: Callable) -> void:
	var o := Control.new()
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(o)
	_overlay = o
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.add_child(dim)
	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.offset_left = -520
	p.offset_right = 520
	p.offset_top = -200
	p.offset_bottom = 200
	o.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 20)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(v)
	var h := UITheme.label(head, 40, UITheme.GOLD, "display_bold")
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(h)
	var b := UITheme.label(body, 28, UITheme.TEXT)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(b)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	v.add_child(row)
	var no := UITheme.button(no_text, true, 360)
	var yes := UITheme.button(yes_text, false, 360)
	row.add_child(no)
	row.add_child(yes)
	var finish := func(ans: bool) -> void:
		o.queue_free()
		_overlay = null
		done.call(ans)
	no.pressed.connect(func() -> void: finish.call(false))
	yes.pressed.connect(func() -> void: finish.call(true))
	no.grab_focus.call_deferred()


# ================================================================ widgets ===

class Portrait:
	extends Control
	var tex: Texture2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # (a 1024 face, smooth when small)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		CardFace.box(self, r, 22, Color("10142a"), Color(UITheme.GOLD, 0.8), 3)
		if tex != null:
			DuelArt.rounded(self, r.grow(-6), 18, tex)


class GlyphIcon:
	extends Control
	var glyph := "might"

	func _draw() -> void:
		var c := size * 0.5
		draw_circle(c, 26, Color(UITheme.GOLD, 0.12))
		Glyphs.draw(self, glyph, c, 17, UITheme.GOLD)


## Ten pips: earned (gold), blessing (pale) and equipment (blue).
class Pips:
	extends Control
	var base := 3
	var total := 3
	var gear := 0

	func _draw() -> void:
		var n := 10
		var gap := 6.0
		var w := (size.x - gap * (n - 1)) / n
		var bless_to := total - gear
		for i in n:
			var r := Rect2(Vector2(i * (w + gap), 4), Vector2(w, size.y - 8))
			var col := Color(1, 1, 1, 0.08)
			if i < base:
				col = UITheme.GOLD
			elif i < bless_to:
				col = Color("fff2cf")
			elif i < total:
				col = Color("8fd0ff")
			CardFace.box(self, r, 5, col)
			if i == DuelRules.perk_level - 1:
				draw_line(r.position + Vector2(r.size.x + gap * 0.5, -4), r.position + Vector2(r.size.x + gap * 0.5, r.size.y + 4), Color(1, 1, 1, 0.35), 2.0)


## A progress bar with words on it.
class Meter:
	extends Control
	var value := 0.0
	var text := ""

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		CardFace.box(self, r, size.y * 0.5, Color(1, 1, 1, 0.08), Color(UITheme.GOLD, 0.5), 2)
		var k := clampf(value, 0.0, 1.0)
		if k > 0.0:
			CardFace.box(self, Rect2(r.position, Vector2(maxf(size.y, r.size.x * k), r.size.y)), size.y * 0.5, Color(UITheme.GOLD, 0.75))
		CardFace.text_in(self, CardFace.font("bold"), r, text, 22, Color.WHITE)


## One god or person: picture, name, a meter from -10 to +10 and why.
class StandingRow:
	extends Control
	var who := ""
	## It opens their story when it's tapped (GodsPage._row): a mark at its end says so.
	var story := false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # (the faces are 1024 square)

	func _draw() -> void:
		var h := size.y
		var r := Rect2(Vector2.ZERO, size)
		CardFace.box(self, r.grow(-2), 16, Color(1, 1, 1, 0.035))
		var c := Vector2(h * 0.5 + 8, h * 0.5)
		var rad := h * 0.4
		var god := Standing.is_god(who)
		# (the player himself, once the Herald has named him: he's after it too)
		var you := who == "you"
		if god:
			GodsPage.medallion(self, c, rad, who)
		elif you:
			DuelArt.rounded(self, Rect2(c - Vector2(rad, rad), Vector2(rad, rad) * 2.0), rad, DollArt.portrait("player"))
			draw_arc(c, rad, 0, TAU, 48, Color(UITheme.GOLD, 0.9), 3.0, true)
		else:
			var tex := DollArt.portrait(who if DollArt.has_portrait(who) else String(Standing.PEOPLE[who].look))
			DuelArt.rounded(self, Rect2(c - Vector2(rad, rad), Vector2(rad, rad) * 2.0), rad, tex)
			draw_arc(c, rad, 0, TAU, 48, Color(UITheme.GOLD, 0.7), 2.0, true)
		var x := h + 30.0
		var name := Standing.display_name(who) if not you else Game.player_name
		var sub: String = "the Unsworn: the eighth Seat" if you else (Pantheon.title(who) if god else String(Standing.PEOPLE[who].role))
		if god and String(Pantheon.ALL[who].house) != "":
			sub += "  ·  " + Pantheon.house_name(String(Pantheon.ALL[who].house))
		CardFace.text(self, CardFace.font("display_bold"), Vector2(x, h * 0.36), name, 32, UITheme.TEXT)
		CardFace.text(self, CardFace.font("body"), Vector2(x, h * 0.62), sub, 22, UITheme.TEXT_DIM)
		var why := Standing.reasons(who) if not you else []
		var last: String = why[-1] if not why.is_empty() else (Standing.knows(who) if not god else Pantheon.wants(who))
		if you:
			last = "Knelt to nobody, and named by the Covenant itself. Every god alive has heard of it."
		# (kept clear of the meter, cut at a word)
		var room := size.x - x - (0.0 if you else minf(520.0, size.x * 0.32) + (90.0 if story else 54.0))
		var bf := CardFace.font("body")
		if bf.get_string_size(last, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x > room:
			while last.contains(" ") and bf.get_string_size(last + "...", HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x > room:
				last = last.rsplit(" ", true, 1)[0]
			last = last.rstrip(".,") + "..."
		CardFace.text(self, bf, Vector2(x, h * 0.88), last, 21, Color(UITheme.TEXT, 0.7))
		if you:
			return
		# the meter
		var v := Standing.value(who)
		var mw := minf(520.0, size.x * 0.32)
		var mr := Rect2(Vector2(size.x - mw - (66.0 if story else 30.0), h * 0.5 - 8), Vector2(mw, 16))
		CardFace.box(self, mr, 8, Color(1, 1, 1, 0.08))
		var mid := mr.position.x + mr.size.x * 0.5
		var k := float(v) / 10.0
		if v > 0:
			CardFace.box(self, Rect2(Vector2(mid, mr.position.y), Vector2(mr.size.x * 0.5 * k, mr.size.y)), 8, UITheme.GOLD)
		elif v < 0:
			var w := mr.size.x * 0.5 * -k
			CardFace.box(self, Rect2(Vector2(mid - w, mr.position.y), Vector2(w, mr.size.y)), 8, Color("e0606a"))
		draw_line(Vector2(mid, mr.position.y - 6), Vector2(mid, mr.end.y + 6), Color(1, 1, 1, 0.5), 2.0)
		if story:
			CardFace.text(self, CardFace.font("display_bold"), Vector2(size.x - 26.0, h * 0.5 + 16.0), "›", 44, Color(UITheme.GOLD, 0.85))
		var word := Standing.level_name(who)
		CardFace.text(self, CardFace.font("display_bold"), Vector2(mr.position.x, mr.position.y - 14), word, 26,
			UITheme.GOLD if v > 1 else (Color("ff8a80") if v < -1 else UITheme.TEXT), HORIZONTAL_ALIGNMENT_CENTER, mr.size.x)
		CardFace.text(self, CardFace.font("bold"), Vector2(mr.position.x, mr.end.y + 26), "%+d" % v if v != 0 else "0", 20,
			UITheme.TEXT_DIM, HORIZONTAL_ALIGNMENT_CENTER, mr.size.x)
