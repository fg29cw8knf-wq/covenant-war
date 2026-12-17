extends Node
## The pause menu opened while one of the game's own notes is up (16
## December, Gary: "I tried opening ledger after talking with Tam and you
## can't click anything and Tams letter message is still at bottom"). On the
## green, with Tam's note held and a second behind it: the note comes up and
## waits; the menu key opens the menu over it; then, with real clicks at the
## Ledger tab and at Resume, the Ledger must open and the menu close, and
## nothing of the film's layer may be drawn or take a press while the menu is
## up. The first note is taken as read (opening the menu was its tap) and the
## second is waiting when the menu has gone.
##
##   godot --headless --fixed-fps 30 --path . res://tests/menu_note_test.tscn [-- old]
##
## "old": as it was before (CineOverlay.menu_hides false): must fail.

const NOTE_A := "[i](Tam's letter has gone into Morrowen's Ledger, with every account you open from now on. Open the menu and choose Ledger.)[/i]"
const NOTE_B := "[i](A second note, behind the first.)[/i]"

var _fails := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		print("menu_note_test: FAIL ", what)


func _frames(n: int) -> void:
	for k in n:
		await get_tree().process_frame


func _click(at: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		get_viewport().push_input(e, true)   # (in the picture's own coordinates)
		await _frames(2)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # (the menu stops the game: this goes on under it)
	CineOverlay.menu_hides = not OS.get_cmdline_user_args().has("old")
	get_window().size = Vector2i(1600, 900)
	Game.new_game("Sprout", "")
	Game.set_flag("arrived_ashford")
	Game.set_flag("ash_won_lantern")
	var world := World.new().setup("ashford", "green")
	add_child(world)
	await _frames(40)
	var ov := Cine.overlay(world)
	var menu: PauseMenu = world.hud._menu
	World.held_notes.append(NOTE_A)
	World.held_notes.append(NOTE_B)
	world._held_notes_out()
	await _frames(20)
	_expect(ov.waiting(), "the note isn't up and waiting")
	_expect(ov._line.text.contains("Tam's letter"), "the note up isn't Tam's (%s)" % ov._line.text.left(60))
	# (16 December, late: a note is taken as read by the menu only once it's
	# been up a quarter of a second of real time, CineOverlay.menu_up, and
	# on a quick machine with no screen twenty frames can be less than that:
	# the test failed or passed by how busy the machine was)
	OS.delay_msec(300)
	# the menu key, as he pressed it
	var k := InputEventAction.new()
	k.action = "menu"
	k.pressed = true
	Input.parse_input_event(k)
	await _frames(6)
	_expect(menu.visible and menu.pausing(), "the menu key didn't open the menu over the note")
	if not menu.visible:
		get_tree().quit(1)
		return
	_expect(not ov._root.is_visible_in_tree(), "the film's layer (the note) is still drawn over the menu")
	# a click on the Ledger tab, where it is on the screen
	var tab: Button = menu._tab_btns["ledger"]
	var was := menu.tab
	await _click(tab.get_global_rect().get_center())
	_expect(menu.tab == "ledger", "a click on the Ledger tab did nothing (the tab is still '%s', was '%s')" % [menu.tab, was])
	# and on Resume
	await _click(menu._resume.get_global_rect().get_center())
	await _frames(4)
	_expect(not menu.visible and not get_tree().paused, "a click on Resume didn't close the menu")
	if menu.visible:
		menu.visible = false
		await _frames(4)
	_expect(ov._root.is_visible_in_tree(), "the film's layer didn't come back when the menu went")
	await _frames(20)
	if CineOverlay.menu_hides:
		_expect(ov.waiting() and ov._line.text.contains("second note"), "the second note isn't up once the menu has gone (waiting %s: %s)" % [str(ov.waiting()), ov._line.text.left(50)])
		# and it still goes with a tap
		ov.tap()
		await _frames(20)
		_expect(not ov.waiting(), "the second note didn't go with a tap")
	print("menu_note_test: %s" % ("PASS" if _fails == 0 else "%d FAILED" % _fails))
	get_tree().quit(0 if _fails == 0 else 1)
