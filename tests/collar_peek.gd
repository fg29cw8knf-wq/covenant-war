extends Node
## Stills of the hero doing his collar up at the attic's glass (26 December,
## Gary: "When player is looking in mirror and talking about collar he should
## actually do up his collar"): stood at the glass with the frost wiped, the
## picture in the oval as the reflection hub has it (AshfordP1._glass_shot,
## the mask), the mark on his neck; then AshfordP1.collar_up, a still every
## `every` s of it, and a few from round his neck without the oval, for
## looking at the cloth and his hands.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 20 \
##       res://tests/collar_peek.tscn -- <out_dir> [every=0.2] [before] [round] [nomask]
## `before`: nothing done, the neck and collar as they are; `worn`: done up
## already, the cloth alone from the glass and from round him; `round`: the
## stills from round his neck as well, at the start, the middle and the end;
## `nomask`: the glass's picture without the oval over it; `bar`: as he does it
## at the counter when Bram tells him to (no hand smoothing it after).

var out := "/tmp/collar"
var every := 0.2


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
	# (past the opening, so it doesn't run and take the player off to bed)
	for f in ["ash_started", "ash_won_lantern", "first_deck", "corin_met"]:
		Game.set_flag(f)
	var world := World.new().setup("ashford", "green")
	add_child(world)
	await _wait(4.0)
	var v: AshfordVillage = AshfordP1.village(world)
	var a := InnRooms.attic(v)
	AshfordP1.go_inside(v)
	world.cine = true
	world.hud.visible = false
	Cine.overlay(world).visible = false
	var glass_at: Vector3 = a.mirror
	Cine.place(world, "player", a.mirror_stand, glass_at)
	Cine.look(world, "player", glass_at)
	var fig := world.player_doll as Figure3D
	if fig != null:
		fig.stand(0.0)
	(a.fog_mat as StandardMaterial3D).albedo_color.a = 0.12
	await _wait(1.0)
	var face := Cine.head(world, "player") - Vector3(0, 0.08, 0)
	if not args.has("nomask"):
		AshfordP1.mirror_mask(world, true)
	AshfordP1._glass_shot(world, glass_at, face)
	SealMark.show_on(world, true)
	await _still("glass_00_start")
	if args.has("round"):
		await _round(world, face, "start")
	if args.has("before"):
		get_tree().quit()
		return
	if args.has("worn"):
		# (done up, as he wears it after: no hands, the cloth alone)
		CollarUp.put(fig, 1.0)
		SealMark.show_on(world, false)
		await _still("glass_worn")
		await _round(world, face, "worn")
		print("COLLAR PEEK: worn, cloth made %d" % CollarUp.made)
		get_tree().quit()
		return
	var n := 0
	# (as the glass's choice has it: up, his hand left on the collar; then
	# down again, a second after)
	var held := [{}]
	var up := func() -> void:
		held[0] = await AshfordP1.collar_up(world, not args.has("bar"))
		await get_tree().create_timer(1.0).timeout
		await AshfordP1.collar_settle(world, held[0])
	up.call()
	# (a still every `every` s while he does it up, and after)
	var t := 0.0
	while t < AshfordP1.COLLAR_SECS + AshfordP1.COLLAR_PRESS + 2.2:
		await _wait(every)
		t += every
		n += 1
		await _still("glass_%02d" % n)
	if args.has("round"):
		await _round(world, face, "end")
	# (and the mark showing itself opens it again, as at midnight)
	var was := CollarUp.amount(fig)
	SealMark.blaze(world, 1.0, 0.2)
	await _still("glass_opened")
	print("COLLAR PEEK: done up %.2f, then the mark blazes: across %.2f, worn %s, the mark seen %s" % [was, CollarUp.amount(fig), CollarUp.worn(), SealMark.on_hero(world).visible])
	print("COLLAR PEEK: %d stills in %s; done up %d, the mark covered %.2f" % [n, out, AshfordP1.collar_did, AshfordP1.collar_covers])
	get_tree().quit()


## Game time gone by with nothing drawn (this machine draws on its processor:
## a frame drawn is seconds, one not drawn is nothing). It needs --fixed-fps;
## the pictures are drawn again for each still (_still).
func _wait(secs: float) -> void:
	RenderingServer.render_loop_enabled = false
	await get_tree().create_timer(secs).timeout
	RenderingServer.render_loop_enabled = true


func _still(label: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, label])


## From round his neck, the oval off: his right side (the mark's), in front
## and a little to each side, and from behind.
func _round(world: World, face: Vector3, tag: String) -> void:
	var fig := world.player_doll as Figure3D
	var had := world.has_meta("mirror_mask")
	AshfordP1.mirror_mask(world, false)
	var cam := world.cam
	var at := cam.global_position
	var fov := cam.fov
	var near := cam.near
	var fwd := fig.facing() if fig != null else Vector3.FORWARD
	fwd.y = 0.0
	fwd = fwd.normalized()
	var right := fwd.cross(Vector3.UP).normalized()
	var neck := face + Vector3(0, -0.1, 0)
	var views := {
		"front": fwd * 0.6 + Vector3(0, 0.02, 0),
		"right": right * 0.6 + fwd * 0.12,
		"right_front": (right + fwd).normalized() * 0.6,
		"left_front": (-right + fwd).normalized() * 0.6,
		"left": -right * 0.6 + fwd * 0.12,
		"back": -fwd * 0.6 + Vector3(0, 0.1, 0),
	}
	for k in views:
		Cine.shot(world, neck + views[k], neck, 40.0)
		cam.near = 0.05
		await _still("round_%s_%s" % [tag, k])
	Cine.shot(world, at, face, fov)
	cam.near = near
	if had:
		AshfordP1.mirror_mask(world, true)
