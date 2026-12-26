extends Node
## Stills of Corin putting the hero's collar straight on the mill-race wall
## (27 December, Gary's yes: AshfordDay.corin_collar, corin_collar_off): the
## two of them sat as the evening's film leaves them, his collar done up, in
## the game's own picture, one every `every` s; and how near Corin's fingers
## come to the collar, and that his hand's back on the wall after.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 960x540 --fixed-fps 20 \
##       res://tests/corin_collar_peek.tscn -- <out_dir> [every=0.3]

var out := "/tmp/corin_collar"
var every := 0.3
var world: World


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	for a in args.slice(1):
		if String(a).begins_with("every="):
			every = float(String(a).substr(6))
	DirAccess.make_dir_recursive_absolute(out)
	Game.new_game("Sprout", "")
	Game.settings["first_steps"] = 0
	# (arrived_ashford: past the opening, which would run behind this and put his collar back)
	for f in ["arrived_ashford", "ash_started", "p1_crate_down", "corin_met", "first_deck", "ash_won_lantern", "ash_tam", "ash_tilly", "ash_nell", "ash_evening", "tilly_thanks", "collar_done", "collar_up"]:
		Game.set_flag(f)
	Game.set_flag("p1_stage", "done")
	Sfx.listen = true
	world = World.new().setup("ashford", "green")
	add_child(world)
	await _wait(4.0)
	var v: AshfordVillage = AshfordP1.village(world)
	MillSet.build(v)
	world.busy = true
	world.cine = true
	world.hud.set_controls_visible(false)
	world.hud.visible = false
	MillSet.enter(world)
	MillSet.lamps(v, true)
	var cb := Cine.body(world, "corin")
	if not AshfordDay.at_mill(cb.global_position):
		AshfordDay._to_spot(world, "corin")
	AshfordDay._sit_corin(world)
	(world.player_doll as Figure3D).hands_off([AshfordDay._wall_box()])
	AshfordP1.sit_down(world, "player", cb.global_position + Vector3.BACK * 0.78, Vector3.LEFT, 0.5, 0.0, true)
	await _wait(1.0)
	var done := [false]
	var play := func() -> void:
		await AshfordDay.corin_collar(world)
		await get_tree().create_timer(1.5).timeout   # ("...You'll have noticed I never ask.")
		await AshfordDay.corin_collar_off(world)
		await get_tree().create_timer(0.6).timeout
		done[0] = true
	play.call()
	var n := 0
	while not done[0]:
		await _wait(every)
		n += 1
		await _still("set_%02d" % n)
	var corin := Cine.fig(world, "corin") as Figure3D
	var heard := []
	for h in Sfx.heard:
		if String(h[1]).begins_with("cloth"):
			heard.append(h[1])
	print("CORIN COLLAR PEEK: %d stills in %s; set straight %d, his fingertip %.1f cm from the collar's point; the hero's collar %.2f across; heard %s; his left palm back %.2f m up" % [
		n, out, AshfordDay.collar_set, AshfordDay.collar_gap * 100.0, CollarUp.amount(world.player_doll as Figure3D), heard, corin.palm_frame("left").origin.y - cb.global_position.y])
	get_tree().quit()


## Game time gone by with nothing drawn (needs --fixed-fps); each still draws its own.
func _wait(secs: float) -> void:
	RenderingServer.render_loop_enabled = false
	await get_tree().create_timer(secs).timeout
	RenderingServer.render_loop_enabled = true


func _still(label: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, label])
