class_name CardPick
extends Control
## A card to choose out of a few held up side by side (2 January 2027: the
## children's game on the green, "His Cinderpup's out. Which one?", Gary's
## "yes for 1-7"). The village shows through behind. A tap on a card picks it;
## or left and right, then E / Space / Enter.
##
##   var p := CardPick.new(); p.cards = ["brookfin", "mossling"]
##   p.title = "His Cinderpup's out. Which one?"; layer.add_child(p)
##   var card: String = await p.picked

signal picked(card: String)

var cards: Array = []
var title := ""
var subtitle := ""
## Which one the keys are on (-1: none yet), and which was picked.
var at := -1
var chosen := -1
var _t := 0.0
var _picked_at := -1.0
## How long it's up before it'll take a pick, and how long the picked card's
## held up before it's over (s).
const ARMS := 0.45
const HOLDS := 0.55


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _process(delta: float) -> void:
	_t += delta
	if chosen >= 0 and _picked_at >= 0.0 and _t - _picked_at >= HOLDS:
		_picked_at = -1.0
		picked.emit(String(cards[chosen]))
	queue_redraw()


## Is it taking a pick yet?
func armed() -> bool:
	return chosen < 0 and _t >= ARMS


## Where card `i` is drawn (this control's own space).
func card_rect(i: int) -> Rect2:
	var n := maxi(1, cards.size())
	var ch := minf(size.y * 0.54, 660.0)
	var cw := ch * 0.72
	var gap := cw * 0.22
	var total := n * cw + (n - 1) * gap
	# (a little below the middle: the question's over them)
	var top := size.y * 0.5 - ch * 0.5 + size.y * 0.07
	return Rect2(Vector2((size.x - total) * 0.5 + i * (cw + gap), top), Vector2(cw, ch))


func pick(i: int) -> void:
	if not armed() or i < 0 or i >= cards.size():
		return
	chosen = i
	at = i
	_picked_at = _t
	Sfx.shared().play("ui_tap")


func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed):
		for i in cards.size():
			# (a thumb's width of grace round each)
			if card_rect(i).grow(18.0).has_point(e.position):
				pick(i)
				break
		accept_event()
	elif e is InputEventMouseMotion and chosen < 0:
		for i in cards.size():
			if card_rect(i).has_point((e as InputEventMouseMotion).position):
				at = i


func _unhandled_input(e: InputEvent) -> void:
	if chosen >= 0 or cards.is_empty():
		return
	if e.is_action_pressed("ui_left") or e.is_action_pressed("move_left"):
		at = maxi(0, (at if at >= 0 else 1) - 1)
		get_viewport().set_input_as_handled()
	elif e.is_action_pressed("ui_right") or e.is_action_pressed("move_right"):
		at = mini(cards.size() - 1, (at if at >= 0 else -1) + 1)
		get_viewport().set_input_as_handled()
	elif e.is_action_pressed("interact") or e.is_action_pressed("ui_accept"):
		if at >= 0:
			pick(at)
		else:
			at = 0
		get_viewport().set_input_as_handled()


func _draw() -> void:
	var k := clampf(_t / 0.35, 0.0, 1.0)
	var ease := 1.0 - pow(1.0 - k, 3.0)
	# the green dimmed behind, not shut out: the children are still stood there
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.01, 0.03, 0.55 * ease))
	var top_y := size.y
	for i in cards.size():
		var r := card_rect(i)
		top_y = minf(top_y, r.position.y)
		var lift := 0.0
		var sc := 0.86 + 0.14 * ease
		var dim := 1.0
		if chosen >= 0:
			var u := clampf((_t - maxf(_picked_at, 0.0)) / 0.25, 0.0, 1.0) if _picked_at >= 0.0 else 1.0
			if i == chosen:
				lift = -r.size.y * 0.05 * u
				sc *= 1.0 + 0.05 * u
			else:
				dim = 1.0 - 0.6 * u
		elif i == at:
			lift = -r.size.y * 0.02
		var c := r.get_center() + Vector2(0, lift + (1.0 - ease) * 90.0)
		var rr := Rect2(c - r.size * 0.5 * sc, r.size * sc)
		if i == at or i == chosen:
			# a gold edge round the one the keys (or the pick) is on
			for g in 5:
				draw_rect(rr.grow(4.0 + g * 3.0), Color(UITheme.GOLD, (0.5 if i == chosen else 0.32) * ease * (1.0 - g / 5.0)), false, 3.0)
		DuelCardFace.draw_card(self, rr, String(cards[i]), {"compact": false})
		if dim < 1.0:
			draw_rect(rr, Color(0.01, 0.01, 0.03, (1.0 - dim) * 0.85))
	var f := CardFace.font("display_bold")
	var line := top_y - (92.0 if subtitle != "" else 44.0)
	if title != "":
		CardFace.text(self, f, Vector2(0, line), title, 46, Color(1, 1, 1, ease), HORIZONTAL_ALIGNMENT_CENTER, size.x, 10, Color(0, 0, 0, 0.9 * ease))
	# (what to do, until it's done)
	if subtitle != "" and chosen < 0:
		CardFace.text(self, CardFace.font("body"), Vector2(0, top_y - 36.0), subtitle, 30, Color(UITheme.GOLD, (0.75 + 0.2 * sin(_t * 4.0)) * ease), HORIZONTAL_ALIGNMENT_CENTER, size.x, 6, Color(0, 0, 0, 0.8 * ease))
