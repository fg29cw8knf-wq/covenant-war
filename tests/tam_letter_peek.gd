extends Node
## Tam's letter changing hands at the mill, as the game plays it (16
## December, Gary: "Player takes letter off tam but there's nothing in their
## hands"; "After you read letter there's medically opening your hands but
## hands are a bit deformed"). The afternoon, the player stood by Tam at his
## mill; his talk is begun and "Is that a notice from Ironvault, Tam?" asked;
## every line is read and tapped on, the letter tapped, read and put down,
## handed back and folded away. A still at each line and every few frames of
## each scene, from the game's own camera and from a close one on the
## player's hands (<dir>/close_*.png).
##
## It also measures, every frame the player has it in both hands: how much of the letter's
## face the game's camera sees (0 edge on, 1 square on), where it is in the
## picture, and how far each of the player's hands is from its side of it.
##
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --rendering-method gl_compatibility \
##       --resolution 1280x720 --fixed-fps 10 --path . res://tests/tam_letter_peek.tscn -- <dir>
##   godot --headless --fixed-fps 10 --path . res://tests/tam_letter_peek.tscn      (the measures alone)

var out := ""
var world: World
var hud
var close_cam: Camera3D
var close_vp: SubViewport
var _n := 0
var _wait := 0
var _last := ""
var _uses := {}
var _done := false
var _frame := 0
var _held_frames := 0
var _face_least := INF
var _face_sum := 0.0
var _gap_most := 0.0
var _off_screen := 0
var _phase := ""
var _fails := 0
const READ := 5
## What the bot's watch says of it as well: hands through the letter, the
## letter going anywhere by itself, hands and arms (tests/things_watch.gd,
## tests/hands_watch.gd, which ask these two of the glitch watch).
var things: Node
var hands_on: Node
var hands = null
func _black() -> bool:
	return false
func _context() -> String:
	return _last.left(50)


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0 and String(a[0]) != "":
		out = String(a[0])
		DirAccess.make_dir_recursive_absolute(out)
	get_tree().root.theme = UITheme.make()
	Game.new_game("Sprout", "")
	Game.settings["first_steps"] = 0
	for f in ["arrived_ashford", "ash_started", "p1_crate_down", "corin_met", "first_deck", "ash_won_lantern"]:
		Game.set_flag(f)
	Game.set_flag("p1_stage", "done")
	world = World.new().setup("ashford", "green")
	add_child(world)
	hud = world.hud
	things = load("res://tests/things_watch.gd").watch(world, self)
	hands_on = load("res://tests/hands_watch.gd").watch(world, self)
	for k in 50:
		await get_tree().process_frame
	close_vp = SubViewport.new()
	close_vp.size = Vector2i(640, 640)
	close_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if out != "" else SubViewport.UPDATE_DISABLED
	close_vp.world_3d = get_viewport().find_world_3d()
	add_child(close_vp)
	close_cam = Camera3D.new()
	close_cam.fov = 32.0
	close_vp.add_child(close_cam)
	close_cam.current = true
	var n = world._npc_by_id("tam")
	if n == null:
		print("tam_letter_peek: FAIL: no Tam")
		get_tree().quit(1)
		return
	var b: Vector3 = n.body.global_position
	# (the mill is a set of its own, away from the village: on Tam's own floor)
	var from := b + Vector3(0.2, 0, 1.0).normalized() * 1.5
	world.player.global_position = Vector3(from.x, b.y, from.z)
	world._focus = world._cam_focus_target()
	world._move_target = null
	for k in 6:
		await get_tree().process_frame
	world._talk(n)


func _shot(label: String) -> void:
	_n += 1
	var k := _n
	if out == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("%03d_%s.png" % [k, label]))
	close_vp.get_texture().get_image().save_png(out.path_join("close_%03d_%s.png" % [k, label]))


func _process(_d: float) -> void:
	_frame += 1
	if world == null or hud == null or _done:
		return
	var pf = world.player_doll
	# the close camera: in front of the player and to their side, on their hands
	if pf is Figure3D and close_cam != null:
		var fig := pf as Figure3D
		var ltr = world.get_meta("tam_letter") if world.has_meta("tam_letter") else null
		var on: Vector3 = (ltr as Node3D).global_position if ltr is Node3D and is_instance_valid(ltr) and (ltr as Node3D).is_inside_tree() else fig.to_world(Vector3(0.0, 1.2, 0.25))
		close_cam.look_at_from_position(on + (world.cam.global_position - on).normalized() * 0.95, on, Vector3.UP)
	# the letter in the player's hands: what the game's camera sees of it
	var l = world.get_meta("tam_letter") if world.has_meta("tam_letter") else null
	if l is Node3D and is_instance_valid(l) and (l as Node3D).is_inside_tree() and pf is Figure3D and (pf as Figure3D).pinching("left") == l:
		var ln := l as Node3D
		var cam := world.cam
		var to_cam := (cam.global_position - ln.global_position).normalized()
		var face: float = absf(ln.global_basis.z.normalized().dot(to_cam))
		_held_frames += 1
		_face_least = minf(_face_least, face)
		_face_sum += face
		var sp := cam.unproject_position(ln.global_position) / get_viewport().get_visible_rect().size
		if cam.is_position_behind(ln.global_position) or sp.x < 0.03 or sp.x > 0.97 or sp.y < 0.03 or sp.y > 0.97:
			_off_screen += 1
		if _held_frames % 6 == 1:
			_shot("held")
		# ("short": the taking and the first moments held, for a quick look)
		if OS.get_cmdline_user_args().has("short") and _held_frames > 14:
			_finish()
	var dlg: DialogueBox = hud.dialogue
	var ov := Cine.overlay(world)
	if OS.get_cmdline_user_args().has("debug") and _frame % 30 == 0:
		print("  [f%d] busy %s cine %s dlg visible %s waiting %s choices %s ov waiting %s; player %s tam %s" % [_frame, world.busy, world.cine, dlg.visible, dlg._waiting, dlg._choices.visible, ov._waiting,
			world.player.global_position.snappedf(0.1), Cine.body(world, "tam").global_position.snappedf(0.1) if Cine.body(world, "tam") != null else Vector3.ZERO])
	if dlg._choices.visible:
		_wait += 1
		if _wait > READ + 2:
			_wait = 0
			# the letter first; once it's read, the way out
			var first := String((dlg._choices.get_child(0) as Button).text)
			if first.begins_with("Is that a notice"):
				dlg._chosen.emit(0)
			else:
				_finish()
	elif ov._waiting and not ov._choices.visible:
		_wait += 1
		if _wait > READ + 1:
			_wait = 0
			ov._next.emit()
	elif dlg._waiting:
		if dlg._typing:
			dlg._tap()
		_wait += 1
		if _wait == READ:
			var t := dlg._text.text
			if t != _last:
				_last = t
				print("  ", (dlg._name.text + ": ") if dlg._name.text != "" else "", t.left(90))
				_shot("line")
		if _wait > READ + 1:
			_wait = 0
			dlg._advance.emit()
	else:
		_wait = 0
		if _frame % 2 == 0 and world.cine:
			_shot("scene")
	for u in world.get_children():
		if u is AshfordP1.Use and not _uses.has(u.get_instance_id()):
			_uses[u.get_instance_id()] = true
			_use(u)
	for c in hud._root.get_children():
		if c is LetterView and not c.has_meta("seen"):
			c.set_meta("seen", true)
			_read(c)


func _use(u) -> void:
	await get_tree().create_timer(0.8, false).timeout
	if not is_instance_valid(u):
		return
	await _shot("use")
	while is_instance_valid(u) and not u._done and Time.get_ticks_msec() - int(u._armed) < 400:
		await get_tree().process_frame
	for k in 12:
		if not is_instance_valid(u) or u._done:
			return
		hud.tapped.emit(world.cam.unproject_position(u.target.global_position))
		await get_tree().create_timer(0.8, false).timeout


func _read(lv: LetterView) -> void:
	await get_tree().create_timer(1.6, false).timeout
	await _shot("letter_up")
	if is_instance_valid(lv):
		lv._t = 10.0
		lv._close()


func _finish() -> void:
	if _done:
		return
	_done = true
	var face_mean := _face_sum / maxf(1.0, float(_held_frames))
	print("tam_letter_peek: the letter in the player's hands for %d frames; its face to the game's camera %.2f at the least, %.2f on the whole (0 edge on, 1 square on); out of the picture in %d of them; shown to the camera %d time(s)" % [
		_held_frames, _face_least if _held_frames > 0 else -1.0, face_mean, _off_screen, AshfordP1.letter_shows])
	for wt: Node in [things, hands_on]:
		for k: String in (wt._found if wt == things else wt.found).keys():
			wt._end(k)
		print("tam_letter_peek: ", wt.summary())
		_fails += wt.said.size()
	if _held_frames < 5:
		_fails += 1
		print("tam_letter_peek: FAIL: the player never held the letter")
	elif face_mean < 0.5 or _off_screen > _held_frames / 4:
		_fails += 1
		print("tam_letter_peek: FAIL: held edge on to the camera, it can't be seen in their hands")
	print("tam_letter_peek: %s (%d stills)" % ["PASS" if _fails == 0 else "FAILED", _n])
	get_tree().quit(0 if _fails == 0 else 1)
