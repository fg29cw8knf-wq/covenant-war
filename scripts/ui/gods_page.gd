class_name GodsPage
extends VBoxContainer
## The menu's Standing page (PauseMenu): the gods as a family tree, everyone in
## a list, and the people met.
##
## (29 December, Gary: those after the Throne first, then the other gods,
## demigods and celestial beings, then people; "in fact would it be better to
## have it like a family tree so we can see what god deity etc is connected to
## who or against who".) So the tree is what it opens on: a column to a house,
## a row to what they're after, and a line down each house. Thirty-odd gods with
## every tie drawn at once is a ball of string, so only the chosen one's are
## drawn: gold to kin, blue to friends, red to enemies, everyone else dimmed,
## and beside it who they are, what they want, and how they stand with you. The
## names there can be tapped too, so it can be walked from one to the next.
## The words and the ties are Pantheon's.
##
## (1 January 2027, Gary: "Under standing. You should be able to click to read
## the background and story of each character for those who are interested in
## lore".) Anybody's row, in either list, opens their story (show_story): their
## face, who they are, their page as the story has it so far (LorePages: it
## grows as more is told), what a god wants and who they stand with (each name
## a button to that one's story), and everything that's moved them for or
## against him, not the last thing alone. On the tree a tap still shows who
## stands with whom, with "Their story" under the name. Back goes to where it
## was opened from.

const KIN := Color("ffd873")
const FRIEND := Color("7fc4ff")
const FOE := Color("ff6b6b")
const TIE_COL := {"kin": KIN, "friend": FRIEND, "foe": FOE}

## Which view it opens on, and who's chosen (kept while the game runs).
static var view := "tree"
static var chosen := ""       # (nobody, to begin with: every face lit, and a line saying what a tap does)

## Whose story is open, and the view it was opened from.
static var story_of := ""
static var story_from := "people"

var _views := {}
var _body: Control
var tree: Tree2
var _side: VBoxContainer
var _side_scroll: ScrollContainer


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	add_child(top)
	var head := UITheme.label("STANDING", 36, UITheme.GOLD, "display_bold")
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.clip_text = true
	top.add_child(head)
	for k in [["tree", "Family tree"], ["gods", "The gods"], ["people", "People"]]:
		var b := UITheme.button(k[1], false, 200)
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(200, 72)
		b.add_theme_font_size_override("font_size", 26)
		var key: String = k[0]
		b.pressed.connect(func() -> void: show_view(key))
		top.add_child(b)
		_views[key] = b
	_body = MarginContainer.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_body)
	show_view(view)


func show_view(key: String) -> void:
	view = key
	for k in _views:
		_views[k].button_pressed = k == key
	for c in _body.get_children():
		c.visible = false
		c.queue_free()
	tree = null
	_side = null
	match key:
		"gods": _body.add_child(_scroll(_list()))
		"people": _body.add_child(_scroll(_people()))
		"story": _body.add_child(_story_view())
		_: _body.add_child(_tree_view())


## Somebody's story, over whichever view it was asked from.
func show_story(id: String) -> void:
	if not can_read(id):
		return
	if view != "story":
		story_from = view
	story_of = id
	Sfx.prop("ui_tap", -6.0)
	show_view("story")


## Has this one a story he may read? (A god the story hasn't named yet hasn't.)
static func can_read(id: String) -> bool:
	if not LorePages.has(id):
		return false
	return Pantheon.known(id) if Pantheon.has(id) else Standing.PEOPLE.has(id)


func _scroll(inner: Control) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(inner)
	return sc


static func _words(t: String, px: int, col: Color, font := "body") -> Label:
	var l := UITheme.label(t, px, col, font)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


## Has the Pale Herald named him the Unsworn yet?
static func you_claim() -> bool:
	return LedgerEntries.check("pro_part=taproom,burning,cellar,that_day,reckoning,tunnel | pro_tunnel_done | arrived_thornwood | arrived_solhaven")


# =================================================================== lists ===

func _list() -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.add_child(UITheme.label("AFTER THE THRONE", 34, UITheme.GOLD, "display_bold"))
	v.add_child(_words(Pantheon.RANKS.throne[1] + " What you say and do moves them, and they remember. (Tap any of them to read their story.)", 24, UITheme.TEXT_DIM))
	for id in Pantheon.of_rank("throne"):
		v.add_child(_row(id))
	if you_claim():
		v.add_child(_row("you"))
	v.add_child(_gap(18))
	v.add_child(UITheme.label("OTHER GODS, DEMIGODS AND CELESTIAL BEINGS", 34, UITheme.GOLD, "display_bold"))
	v.add_child(_words("There are hundreds. These are the ones people swear by.", 24, UITheme.TEXT_DIM))
	for rank in Pantheon.RANK_ORDER.slice(1):
		var who := Pantheon.of_rank(rank)
		if who.is_empty():
			continue
		v.add_child(_gap(6))
		v.add_child(_words(Pantheon.RANKS[rank][0], 28, UITheme.TEXT, "display_bold"))
		v.add_child(_words(Pantheon.RANKS[rank][1], 22, UITheme.TEXT_DIM))
		for id in who:
			v.add_child(_row(id))
	return v


func _people() -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.add_child(UITheme.label("PEOPLE", 34, UITheme.GOLD, "display_bold"))
	var met := Standing.people_met()
	v.add_child(_words("Nobody yet. The people you meet will appear here." if met.is_empty() else "How the people you've met feel about you, and why. (Tap anyone to read their story.)", 24, UITheme.TEXT_DIM))
	for p in met:
		v.add_child(_row(p))
	return v


func _gap(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c


## A row of the list; it opens their story. (Until 1 January a god's opened the
## tree on them, and a person's did nothing: the tree's a button on the story now.)
func _row(who: String) -> Control:
	var r := PauseMenu.StandingRow.new()
	r.who = who
	r.custom_minimum_size = Vector2(0, 112)
	if can_read(who):
		r.story = true
		r.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not (r.get_parent().get_parent() as ScrollContainer).get_v_scroll_bar().has_meta("dragging"):
				if r.get_global_rect().has_point(r.get_global_mouse_position()) and r.has_meta("down_at") and (r.get_meta("down_at") as Vector2).distance_to(r.get_global_mouse_position()) < 14.0:
					show_story(who)
			elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				r.set_meta("down_at", r.get_global_mouse_position()))
	return r


# =================================================================== story ===

## Somebody's story: their face and how they stand with him down the left, and
## the page down the right, to be scrolled.
func _story_view() -> Control:
	var id := story_of
	if not can_read(id):
		story_of = ""
		view = story_from if story_from != "story" else "people"
		return _scroll(_people()) if view == "people" else (_scroll(_list()) if view == "gods" else _tree_view())
	var god := Pantheon.has(id)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 26)
	hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# ---- who they are
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(440, 0)
	left.add_theme_constant_override("separation", 10)
	hb.add_child(left)
	var back := UITheme.button("‹  Back", false, 200)
	back.custom_minimum_size = Vector2(200, 72)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.add_theme_font_size_override("font_size", 26)
	back.pressed.connect(func() -> void:
		Sfx.prop("ui_tap", -6.0)
		if god and story_from == "tree":
			chosen = id
		show_view(story_from if story_from != "story" else "people"))
	left.add_child(back)
	var face := Portrait.new()
	face.who = id
	face.custom_minimum_size = Vector2(0, 250)
	left.add_child(face)
	left.add_child(_words(Standing.display_name(id), 44, UITheme.GOLD, "display_bold"))
	if god:
		var t := Pantheon.title(id)
		left.add_child(_words(t.substr(0, 1).to_upper() + t.substr(1), 26, UITheme.TEXT))
		var g: Dictionary = Pantheon.ALL[id]
		var bits: Array = [Lore.element_name(Pantheon.element(id)), String(Pantheon.RANKS[g.rank][0])]
		if g.house != "":
			bits.append(Pantheon.house_name(g.house))
		left.add_child(_words("  ·  ".join(bits), 22, Lore.color(Pantheon.element(id), 0)))
	else:
		left.add_child(_words(String(Standing.PEOPLE[id].role), 24, UITheme.TEXT))
	var m := Meter.new()
	m.who = id
	m.custom_minimum_size = Vector2(0, 74)
	left.add_child(m)
	if god:
		var on_tree := UITheme.button("On the family tree", false, 0)
		on_tree.custom_minimum_size = Vector2(0, 64)
		on_tree.add_theme_font_size_override("font_size", 24)
		on_tree.pressed.connect(func() -> void:
			chosen = id
			Sfx.prop("ui_tap", -6.0)
			show_view("tree"))
		left.add_child(on_tree)
	# ---- their page
	var sc := ScrollContainer.new()
	sc.name = "StoryScroll"
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hb.add_child(sc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(v)
	v.add_child(_words("THEIR STORY", 30, UITheme.GOLD, "display_bold"))
	for para: String in LorePages.page(id):
		v.add_child(_words(para, 27, UITheme.TEXT))
	if LorePages.more(id):
		v.add_child(_words("(There's more to know. It'll be written here as you find it out.)", 23, UITheme.TEXT_DIM))
	if god:
		v.add_child(_gap(4))
		v.add_child(_words("WHAT THEY WANT", 26, UITheme.GOLD, "display_bold"))
		v.add_child(_words(Pantheon.wants(id), 27, UITheme.TEXT))
		for k in [["kin", "Kin"], ["friend", "Stands with"], ["foe", "Stands against"]]:
			var who := Pantheon.ties(id, k[0])
			if who.is_empty():
				continue
			v.add_child(_words(k[1], 24, TIE_COL[k[0]], "display_bold"))
			var flow := HFlowContainer.new()
			flow.add_theme_constant_override("h_separation", 8)
			flow.add_theme_constant_override("v_separation", 8)
			v.add_child(flow)
			for o: String in who:
				var b := UITheme.button(Pantheon.god_name(o), false, 0)
				b.custom_minimum_size = Vector2(0, 62)
				b.add_theme_font_size_override("font_size", 24)
				b.add_theme_color_override("font_color", TIE_COL[k[0]])
				var word := Pantheon.kin_word(id, o)
				if k[0] == "kin" and word != "":
					b.text = "%s: %s" % [word, Pantheon.god_name(o)]
				b.pressed.connect(func() -> void: show_story(o))
				flow.add_child(b)
	else:
		var said := LorePages.ledger_line(id)
		if said != "":
			v.add_child(_gap(4))
			v.add_child(_words("IN MORROWEN'S LEDGER", 26, UITheme.GOLD, "display_bold"))
			v.add_child(_words(said, 27, Color(UITheme.TEXT, 0.86)))
	v.add_child(_gap(4))
	v.add_child(_words("BETWEEN YOU", 26, UITheme.GOLD, "display_bold"))
	var why := Standing.reasons(id)
	if not god and Standing.HOME.has(id):
		why.push_front(Standing.knows(id))
	if why.is_empty():
		v.add_child(_words("Nothing you've done has moved them yet." if god else Standing.knows(id), 25, UITheme.TEXT_DIM))
	for w: String in why:
		v.add_child(_words("·  " + w, 25, UITheme.TEXT))
	v.add_child(_gap(20))
	return hb


## Somebody's face, large: a god's painting or sign, a person's picture.
class Portrait:
	extends Control
	var who := ""

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		mouse_filter = Control.MOUSE_FILTER_PASS

	func _draw() -> void:
		var rad := size.y * 0.47
		var c := Vector2(rad + 6.0, size.y * 0.5)
		if Pantheon.has(who):
			GodsPage.medallion(self, c, rad, who)
			return
		var look := who if DollArt.has_portrait(who) else String(Standing.PEOPLE.get(who, {}).get("look", who))
		DuelArt.rounded(self, Rect2(c - Vector2(rad, rad), Vector2(rad, rad) * 2.0), rad, DollArt.portrait(look))
		draw_arc(c, rad, 0, TAU, 64, Color(UITheme.GOLD, 0.8), 3.0, true)


# ==================================================================== tree ===

func _tree_view() -> Control:
	if chosen != "" and not Pantheon.known(chosen):
		chosen = ""
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 18)
	hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sc := ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hb.add_child(sc)
	tree = Tree2.new()
	tree.picked.connect(func(id: String) -> void: choose(id))
	sc.add_child(tree)
	sc.resized.connect(func() -> void: tree.fit(sc.size))
	_side_scroll = ScrollContainer.new()
	_side_scroll.custom_minimum_size = Vector2(480, 0)
	_side_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_side_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hb.add_child(_side_scroll)
	_side = VBoxContainer.new()
	_side.add_theme_constant_override("separation", 10)
	_side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_side_scroll.add_child(_side)
	_fill_side()
	return hb


func choose(id: String) -> void:
	if not Pantheon.ALL.has(id):
		return
	chosen = id
	Sfx.prop("ui_tap", -6.0)
	if tree != null:
		tree.queue_redraw()
	_fill_side()


func _fill_side() -> void:
	if _side == null:
		return
	for c in _side.get_children():
		c.visible = false
		c.queue_free()
	_side_scroll.scroll_vertical = 0
	var id := chosen
	if id == "":
		_side.add_child(_gap(12))
		_side.add_child(_words("Who stands with whom", 34, UITheme.GOLD, "display_bold"))
		_side.add_child(_words("(Tap a god to see who they stand with, and who against.)", 26, UITheme.TEXT))
		_side.add_child(_gap(6))
		for k in [["Kin", "a thick gold line", KIN], ["Stands with", "a thin blue line", FRIEND], ["Stands against", "a broken red line", FOE]]:
			_side.add_child(_words("%s: %s" % [k[0], k[1]], 23, k[2]))
		return
	var g: Dictionary = Pantheon.ALL[id]
	var face := Face.new()
	face.id = id
	face.custom_minimum_size = Vector2(0, 176)
	_side.add_child(face)
	_side.add_child(_words(Pantheon.god_name(id), 42, UITheme.GOLD, "display_bold"))
	var t := Pantheon.title(id)
	_side.add_child(_words(t.substr(0, 1).to_upper() + t.substr(1), 26, UITheme.TEXT))
	if can_read(id):
		var tale := UITheme.button("Their story  ›", true, 0)
		tale.custom_minimum_size = Vector2(0, 64)
		tale.add_theme_font_size_override("font_size", 25)
		tale.pressed.connect(func() -> void: show_story(id))
		_side.add_child(tale)
	# (how they stand with you, first: a phone shows this much of it)
	var m := Meter.new()
	m.who = id
	m.custom_minimum_size = Vector2(0, 74)
	_side.add_child(m)
	var bits: Array = [Lore.element_name(Pantheon.element(id)), String(Pantheon.RANKS[g.rank][0])]
	if g.house != "":
		bits.append(Pantheon.house_name(g.house))
	_side.add_child(_words("  ·  ".join(bits), 22, Lore.color(Pantheon.element(id), 0)))
	_side.add_child(_words(Pantheon.wants(id), 25, UITheme.TEXT))
	for k in [["kin", "Kin"], ["friend", "Stands with"], ["foe", "Stands against"]]:
		var who := Pantheon.ties(id, k[0])
		if who.is_empty():
			continue
		_side.add_child(_words(k[1], 23, TIE_COL[k[0]], "display_bold"))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 8)
		_side.add_child(flow)
		for o: String in who:
			var b := UITheme.button(Pantheon.god_name(o), false, 0)
			b.custom_minimum_size = Vector2(0, 60)
			b.add_theme_font_size_override("font_size", 23)
			b.add_theme_color_override("font_color", TIE_COL[k[0]])
			b.pressed.connect(func() -> void: choose(o))
			flow.add_child(b)
			var word := Pantheon.kin_word(id, o)
			if k[0] == "kin" and word != "":
				b.text = "%s: %s" % [word, Pantheon.god_name(o)]
	if g.hates.is_empty() and Pantheon.ties(id, "foe").is_empty():
		_side.add_child(_words("Against nobody that anyone knows of.", 22, UITheme.TEXT_DIM))
	_side.add_child(_gap(4))
	var why := Standing.reasons(id)
	_side.add_child(_words(why[-1] if not why.is_empty() else "Nothing you've done has moved them yet.", 22, UITheme.TEXT_DIM))


## A god's face: Gary's painting of them, or their element's sign on its colours.
static func medallion(ci: CanvasItem, c: Vector2, rad: float, id: String, lit := 1.0) -> void:
	var el := Pantheon.element(id)
	var col := Lore.color(el, 0)
	if lit >= 1.0 and DuelArt.god_medallion(ci, c, rad, id, col):
		return
	if lit < 1.0 and DuelArt.god_face(id) != null:
		DuelArt.god_medallion(ci, c, rad, id, Color(col, lit))
		ci.draw_circle(c, rad * 0.98, Color(0.05, 0.05, 0.09, 1.0 - lit))
		return
	var back := Lore.color(el, 2).darkened(0.1)
	ci.draw_circle(c, rad, back.lerp(Color(0.05, 0.05, 0.09), 1.0 - lit), true, -1.0, true)
	Glyphs.draw(ci, el, c, rad * 0.56, Color(col, lit))
	ci.draw_arc(c, rad, 0, TAU, 48, Color(col, lit), maxf(2.0, rad * 0.06), true)


class Face:
	extends Control
	var id := ""

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		mouse_filter = Control.MOUSE_FILTER_PASS

	func _draw() -> void:
		GodsPage.medallion(self, Vector2(size.y * 0.5 + 4, size.y * 0.5), size.y * 0.46, id)


class Meter:
	extends Control
	var who := ""

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS

	func _draw() -> void:
		var v := Standing.value(who)
		CardFace.text(self, CardFace.font("display_bold"), Vector2(0, 26), "With you: " + Standing.level_name(who), 26,
			UITheme.GOLD if v > 1 else (GodsPage.FOE if v < -1 else UITheme.TEXT))
		var mr := Rect2(Vector2(0, 46), Vector2(size.x - 8, 16))
		CardFace.box(self, mr, 8, Color(1, 1, 1, 0.08))
		var mid := mr.get_center().x
		var w := mr.size.x * 0.5 * absf(float(v)) / 10.0
		if v != 0:
			CardFace.box(self, Rect2(Vector2(mid if v > 0 else mid - w, mr.position.y), Vector2(w, 16)), 8, UITheme.GOLD if v > 0 else GodsPage.FOE)
		draw_line(Vector2(mid, mr.position.y - 6), Vector2(mid, mr.end.y + 6), Color(1, 1, 1, 0.5), 2.0)


## The tree itself: laid out once in its own units, drawn at whatever size
## fits, never smaller than LEAST (then it scrolls).
class Tree2:
	extends Control
	signal picked(id: String)
	const UNIT := 100.0          # a place across
	const RAD := 37.0
	const NAME := 23
	const HEAD := 86.0           # the houses' names
	const ROW := {"throne": 122.0, "seat": 122.0, "maker": 122.0, "lesser": 240.0, "demigod": 122.0}
	const ROWS := ["throne", "seat", "maker", "lesser", "demigod"]
	const LABEL := 118.0         # the rows' names, down the left
	const WIDE := {"sun": 2, "forge": 2, "sky": 2, "deep": 2, "veil": 2, "mire": 1, "hearth": 3, "dead": 2}
	const GAP := 10.0
	const LEAST := 0.92          # (0.7 had the names 7 points high on a phone: it slides sideways instead)
	const TALLEST := 1.6         # how far the rows spread to fill a taller screen
	var at := {}                 # id -> its middle, in the tree's own units
	var cols := {}               # house -> Rect2
	var full := Vector2.ZERO
	var k := 1.0
	var _down := Vector2.INF

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_lay_out()

	var tall := 1.0

	func row_h(r: String) -> float:
		return ROW[r] * tall

	func _lay_out() -> void:
		at.clear()
		cols.clear()
		var x := LABEL
		var h := HEAD
		for r in ROWS:
			h += row_h(r)
		for house in Pantheon.HOUSES:
			var key: String = house[0]
			var w: float = WIDE[key] * UNIT
			cols[key] = Rect2(x, 0, w, h)
			var y := HEAD
			for r: String in ROWS:
				var who := Pantheon.of_rank(r).filter(func(id: String) -> bool: return Pantheon.ALL[id].house == key)
				if key == "dead" and r == "lesser":
					who = Pantheon.of_rank("apart")
				var per: int = WIDE[key]
				var lines := ceili(who.size() / float(per))
				for i in who.size():
					var line := i / per
					var on: int = mini(per, who.size() - line * per)
					var cx := x + w * 0.5 + (float(i % per) - (on - 1) * 0.5) * UNIT
					var cy: float = y + row_h(r) * (line + 0.5) / maxi(1, lines) - 12.0
					at[who[i]] = Vector2(cx, cy)
				y += row_h(r)
			x += w + GAP
		full = Vector2(x, h)

	func fit(room: Vector2) -> void:
		tall = 1.0
		_lay_out()
		k = clampf(minf(room.x / full.x, (room.y - 6.0) / full.y), LEAST, 1.35)
		# (a Mac's or a tablet's screen is taller than the tree at that width: the
		# rows are spread down it)
		var rows := full.y - HEAD
		tall = clampf(((room.y - 6.0) / k - HEAD) / rows, 1.0, TALLEST)
		if tall > 1.001:
			_lay_out()
		custom_minimum_size = full * k
		queue_redraw()

	func who_at(p: Vector2) -> String:
		var best := ""
		var near := 62.0
		for id in at:
			var d: float = ((at[id] as Vector2) + Vector2(0, 10)).distance_to(p / k)
			if d < near:
				near = d
				best = id
		return best

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				_down = e.global_position
			elif _down.distance_to(e.global_position) < 16.0:
				var id := who_at(e.position)
				if id != "":
					picked.emit(id)

	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(k, k))
		var me := GodsPage.chosen
		var bold := CardFace.font("display_bold")
		var body := CardFace.font("body")
		# the houses' columns, their names, and the line down each
		for house in Pantheon.HOUSES:
			var key: String = house[0]
			var r: Rect2 = cols[key]
			var mine: bool = me != "" and Pantheon.ALL[me].house == key
			CardFace.box(self, r, 18, Color(1, 1, 1, 0.05 if mine else 0.025), Color(UITheme.GOLD, 0.5 if mine else 0.14), 2)
			var y := 32.0
			var words := String(house[1]).trim_prefix("The ").split(" ")
			var lines := [" ".join(words)] if words.size() < 3 or r.size.x > 260.0 else [" ".join(words.slice(0, 2)), " ".join(words.slice(2))]
			for l in lines:
				CardFace.text(self, bold, Vector2(r.position.x, y), l, 23, UITheme.GOLD if mine else UITheme.TEXT, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
				y += 26.0
			_house_lines(key)
		# what each row is
		var y0 := HEAD
		for row: String in ROWS:
			var t := String(Pantheon.RANKS[row][0])
			_wrapped(body, t, Vector2(4, y0 + row_h(row) * 0.5 - 24.0), LABEL - 14.0, 21, UITheme.TEXT_DIM)
			y0 += row_h(row)
		# (Morrowen and her two aren't old or local gods: they share that row, not its name)
		if cols.has("dead"):
			var dr: Rect2 = cols["dead"]
			CardFace.text(self, body, Vector2(dr.position.x, HEAD + row_h("throne") + row_h("seat") + row_h("maker") + 4.0), String(Pantheon.RANKS.apart[0]), 20, UITheme.TEXT_DIM, HORIZONTAL_ALIGNMENT_CENTER, dr.size.x)
		# the chosen one's ties, under the faces
		for how in (["friend", "foe", "kin"] if me != "" else []):
			for o in Pantheon.ties(me, how):
				if at.has(o):
					_tie(at[me], at[o], GodsPage.TIE_COL[how], how)
		# the faces
		for id in at:
			var how := Pantheon.tie(me, id) if me != "" else ""
			var lit := 1.0 if id == me or how != "" or me == "" else 0.42
			var c: Vector2 = at[id]
			var rad := RAD * (1.16 if id == me else 1.0)
			GodsPage.medallion(self, c, rad, id, lit)
			if id == me:
				draw_arc(c, rad + 6.0, 0, TAU, 56, Color.WHITE, 3.5, true)
			elif how != "":
				draw_arc(c, rad + 4.0, 0, TAU, 56, GodsPage.TIE_COL[how], 4.0, true)
			var nm := Pantheon.god_name(id).trim_prefix("The ")
			if body.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x > UNIT - 4.0:
				nm = nm.get_slice(" ", 0)   # (Sorrel Quickstep: her first name here, all of it beside)
			var px := NAME
			while px > 17 and body.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > UNIT - 4.0:
				px -= 1
			CardFace.text(self, body, Vector2(c.x - UNIT * 0.5, c.y + RAD + 23.0), nm, px,
				Color.WHITE if id == me else (GodsPage.TIE_COL[how] if how != "" else Color(UITheme.TEXT, 0.95 if me == "" else 0.6)), HORIZONTAL_ALIGNMENT_CENTER, UNIT,
				9, Color(0.06, 0.06, 0.1, 0.92))   # (a dark edge: a tie that goes behind a name doesn't strike it out)

	## The line down a house: from each row's middle to the next that has anyone.
	func _house_lines(key: String) -> void:
		var r: Rect2 = cols[key]
		var ys: Array = []
		for id in at:
			if r.has_point(at[id]) and not (at[id] as Vector2).y in ys:
				ys.append((at[id] as Vector2).y)
		ys.sort()
		var cx := r.get_center().x
		var col := Color(UITheme.GOLD, 0.3)
		for i in ys.size():
			var xs: Array = []
			for id in at:
				if r.has_point(at[id]) and (at[id] as Vector2).y == ys[i]:
					xs.append((at[id] as Vector2).x)
			if xs.size() > 1:
				draw_line(Vector2(xs.min(), ys[i]), Vector2(xs.max(), ys[i]), col, 2.0, true)
			if i > 0:
				draw_line(Vector2(cx, ys[i - 1]), Vector2(cx, ys[i]), col, 2.0, true)

	func _tie(a: Vector2, b: Vector2, col: Color, how: String) -> void:
		var d := b - a
		var side := Vector2(-d.y, d.x).normalized()
		var bow := clampf(d.length() * 0.14, 14.0, 70.0) * (1.0 if d.x >= 0.0 else -1.0)
		var pts := PackedVector2Array()
		var from := a + d.normalized() * (RAD * 1.16 + 6.0)
		var to := b - d.normalized() * (RAD + 5.0)
		var mid := (from + to) * 0.5 - side * bow
		for i in 25:
			var u := i / 24.0
			pts.append(from.lerp(mid, u).lerp(mid.lerp(to, u), u))
		if how == "foe":
			# (broken, so it reads without the colour)
			for i in range(0, 24, 2):
				draw_line(pts[i], pts[i + 1], Color(col, 0.9), 4.0, true)
		else:
			draw_polyline(pts, Color(col, 0.9), 5.0 if how == "kin" else 3.0, true)

	func _wrapped(f: Font, t: String, p: Vector2, w: float, px: int, col: Color) -> void:
		var line := ""
		var y := p.y + px
		for word in t.split(" "):
			var trial: String = word if line == "" else line + " " + word
			if f.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > w and line != "":
				CardFace.text(self, f, Vector2(p.x, y), line, px, col)
				y += px * 1.15
				line = word
			else:
				line = trial
		CardFace.text(self, f, Vector2(p.x, y), line, px, col)
