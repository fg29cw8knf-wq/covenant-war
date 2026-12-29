extends Node
## (29 December, Gary: "Before leaving the inn it's gives no indication you need to
## click on the door and no mention about the pause/menu button".) Watches a World
## as somebody who's never played would, while a test plays it:
##   words      every word up on the screen can be read (tests/watch/text_watch.gd)
##   what now   whenever the player's free to move, something on the screen says what
##              to do; and when it's a thing to press, how to press it
##   taught     each button's been explained before the player's out in the world with it
##   prompt     nothing that says "Tap ..." is up while a talk or a film has the screen
##   var pw = preload("res://tests/watch/player_watch.gd").watch(world)   ...   pw.faults
## Each fault is a line starting "NEWCOMER:" as it's found.
const TextWatch = preload("res://tests/watch/text_watch.gd")
const WAIT := 3.0          # how long he may stand there with nothing telling him (s)
const HOW := "(?i)\\b(tap|click|press|hold|drag|walk|use|open|find|go|talk|speak|follow|help|take|carry|hang|light|ask|see|meet|look|give|bring|get|read|wait|finish|play|win|beat|sit|leave|haul|join|choose)\\b"

var w: World
var faults: Array = []
var looked := 0
var free_for := 0.0
var _said := {}
var _was := ""
var _again := 0
var _maybe := {}
var _t := 0.0
var _how := RegEx.create_from_string(HOW)
var last_line := func() -> String: return ""


static func watch(world: World) -> Node:
	var p = load("res://tests/watch/player_watch.gd").new()
	p.w = world
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	world.add_child(p)
	return p


func _fault(key: String, text: String) -> void:
	if _said.has(key):
		return
	_said[key] = true
	faults.append(text)
	print("NEWCOMER: ", text)


func _process(delta: float) -> void:
	if w == null or not is_instance_valid(w) or w.hud == null or not w.is_inside_tree():
		return
	_t -= delta
	var free := not w.busy and not w.cine and not w.hud.menu_open() and not w.hud.dialogue.visible and not get_tree().paused
	free_for = free_for + delta if free else 0.0
	if _t > 0.0:
		return
	_t = 0.25
	_words()
	var line: String = last_line.call()
	if free and free_for > WAIT and w.player != null:
		var says := _telling()
		if says == "":
			_fault("nothing:" + line, "free to move and nothing on the screen says what to do (after \"%s\")" % line.left(60))
		elif _how.search(says) == null:
			_fault("vague:" + says, "\"%s\" doesn't say what to do" % says.left(80))
		# out of doors, with the menu's button on the screen
		if w.area_id == "ashford" and w.player.global_position.y > -10.0 and w.hud._menu_btn.visible and not Game.flag("p1_menu_shown") and Game.flag("p1_stage", "attic") != "attic":
			_fault("menu", "out on the green with the menu's button on the screen and nobody's said what it is")
	if not free and w.hud._hint.visible and w.hud._hint.modulate.a > 0.3 and (w.hud.dialogue.visible or w.cine):
		_fault("hint:" + w.hud._hint_text, "\"%s\" is up over a talk or a film" % w.hud._hint_text.left(60))


## What's up that would tell him: the objective, the hint, a coach's words, a lit thing's label.
func _telling() -> String:
	var out := ""
	if w.hud._objective.visible and w.hud._objective.modulate.a > 0.3:
		out += w.hud._objective.text + " "
	if w.hud._hint.visible and w.hud._hint.modulate.a > 0.3:
		out += w.hud._hint_text
	return out.strip_edges()


func _words() -> void:
	var up := ""
	var roots: Array = [w.hud]
	if w.has_meta("cine_overlay") and is_instance_valid(w.get_meta("cine_overlay")):
		roots.append(w.get_meta("cine_overlay"))
	for r: Node in roots:
		for l in TextWatch.showing(r):
			if l is Label or l is Button:
				up += str(l.get_instance_id()) + String(l.text)
	# (looked at twice, a quarter of a second apart: what's still being laid out
	# the first time isn't a fault)
	if up != _was:
		_was = up
		_again = 2
		_maybe.clear()
	if _again <= 0:
		return
	_again -= 1
	looked += 1
	var now := {}
	for r: Node in roots:
		for f: String in TextWatch.faults(r, SafeArea.screen()):
			var key := "words:" + f.left(50)
			now[key] = true
			if _maybe.has(key):
				_fault(key, f)
	_maybe = now


func summary() -> String:
	return "NEWCOMER: %s (%d screens looked at)" % ["ok" if faults.is_empty() else "%d faults" % faults.size(), looked]
