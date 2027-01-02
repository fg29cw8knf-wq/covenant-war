extends Node
## The children's two cards (CardPick), drawn by themselves: as they come up, with
## the keys on one, and with one picked; at the size given (960x540 by default).
##   godot --path . res://tests/card_pick_peek.tscn -- [out dir]

const DrawHold = preload("res://tests/draw_hold.gd")
var out := "/home/claude/out/pick"


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		out = String(a[0])
	DirAccess.make_dir_recursive_absolute(out)
	var drawn := DisplayServer.get_name() != "headless"
	if drawn:
		DrawHold.start_keys()   # (only the frames kept are drawn: it needs --fixed-fps)
	# something behind it, as the green would be: a daylit picture's worth of colour
	var back := ColorRect.new()
	back.color = Color(0.42, 0.55, 0.36)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(back)
	var p := CardPick.new()
	p.cards = AshfordP1.KIDS_CARDS
	p.title = AshfordP1.KIDS_ASK_TITLE
	p.subtitle = AshfordP1.KIDS_ASK_HOW
	p.theme = UITheme.make()
	layer.add_child(p)
	var got := [""]
	p.picked.connect(func(c: String) -> void: got[0] = c)
	var problems: Array = []
	await get_tree().create_timer(0.2).timeout
	if p.armed():
		problems.append("it takes a pick before it's been up %.2f s" % CardPick.ARMS)
	p.pick(0)
	if p.chosen >= 0:
		problems.append("a pick was taken before it was ready")
	await get_tree().create_timer(0.6).timeout
	if drawn:
		await _shot("a_up")
	for i in p.cards.size():
		var r := p.card_rect(i)
		if not Rect2(Vector2.ZERO, p.size).encloses(r):
			problems.append("card %d is off the screen: %s in %s" % [i, r, p.size])
	if p.card_rect(0).intersects(p.card_rect(1)):
		problems.append("the two cards lie over each other")
	p.at = 1
	if drawn:
		await _shot("b_keys_on_second")
	p.pick(1)
	await get_tree().create_timer(0.3).timeout
	if drawn:
		await _shot("c_picked")
	await get_tree().create_timer(0.6).timeout
	if got[0] != String(p.cards[1]):
		problems.append("picked \"%s\", and it said \"%s\"" % [p.cards[1], got[0]])
	for pr in problems:
		print("  PROBLEM: ", pr)
	print("CARD PICK: ", "ok" if problems.is_empty() else "%d problems" % problems.size())
	RenderingServer.render_loop_enabled = true
	get_tree().quit()


func _shot(name: String) -> void:
	DrawHold.hold()
	for k in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	DrawHold.release()
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])
	print("  still ", name)
