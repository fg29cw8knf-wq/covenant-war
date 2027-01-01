extends Node3D
## Renders a head-and-shoulders portrait of each 3D character for the
## dialogue box, from their model, into assets/art/characters/<id>_portrait.png
## (DollArt.portrait picks those up in place of the drawn cut-out faces).
##
##   xvfb-run -a -s "-screen 0 1024x1024x24" godot --rendering-driver opengl3 \
##       --resolution 1024x1024 res://tools/render_portraits.tscn -- [ids...]
##
## (5 November: 1024 square, twice what they were. The dialogue box's frame
## is 220 points, 660 pixels on a 3x phone, so 512 was soft; the framing is
## the same, only the pixels doubled. They're imported with mipmaps and drawn
## with the mipmapped filter wherever a face is shown, so they stay smooth
## small too.)

## (1 November, Gary: "Tilly's picture is the old one, it's not the new
## model": Tilly has been Gary's brown-haired girl, child_c, since 24 October
## (Figure3D.MODELS); her portrait was still rendered from the first, blonde
## model, which is a girl in the crowd now)
const MODELS := {"bram": "bram", "corin": "corin", "player": "player_a", "player_a": "player_a", "player_b": "player_b",
	"player_c": "player_c", "player_d": "player_d", "tam": "tam", "tilly": "child_c", "nell": "nell", "ned": "ned", "hob": "hob",
	# (2 November: Gary's Warden Hale and Sun Guard models; the gate warden wears the Sun Guard's)
	"hale": "hale", "gate_warden": "sun_guard",
	# the costume faces already rendered from their models (anyone in that
	# look without a face of their own), and Tobin, Ysa's boy (5 November;
	# the Ledger's People page shows him). Not the refugee, Krell, Corin's
	# mam or Aldric: theirs are painted, from Gary's sheets.
	"child_b": "child_b", "child_c": "child_c", "elder": "elder", "tobin": "tobin",
	# Ysa, his mother (12 November: her own model, so her own face)
	"ysa": "ysa",
	# people whose figure is one of Gary's models but who had no face of their
	# own (the box and the Ledger showed a blank): Wren and Dask wear Player C
	# and B (Figure3D.MODELS), Pip the boy's (child_b). (Not Tamsin: the
	# merchant she stands in is a bearded man, and she's a woman.)
	"wren": "player_c", "dask": "player_b", "pip": "child_b",
	# (1 January 2027, Gary: the hero with his collar done up "doesn't match his
	# picture": his picture with it done up, which the box shows while it's worn,
	# DollArt.portrait)
	"player_collar": "player_a"}
## Whose picture is taken with their collar done up (CollarUp).
const COLLAR_UP := ["player_collar"]
## A child's head is smaller: the camera comes in closer so it fills the
## frame like everyone else's (and stands back for Tam's, big and capped).
const CLOSER := {"tilly": 0.88, "tam": 1.08, "gate_warden": 1.08, "hale": 1.04}
## Whose head bone sits low in the skull (AssetFurnace's rigs: the player's,
## Corin's, Tam's, Tilly's, Nell's): the camera aims this much higher (m) so
## the face sits like the others'.
## (26 November: Player A's Smart Mesh body has Tripo's rig, whose Head bone
## is at the base of the skull, 6.6 cm higher than the fitted one he had: his
## camera comes down 1.6 cm where it went up 5, so his face sits where it did.)
## (31 December: Corin's and the Sun Guard's too: his 1.8 cm lower, the guard's 5.4.)
const RAISE := {"player": -0.016, "player_a": -0.016, "player_collar": -0.016, "player_b": 0.05, "player_c": 0.05, "player_d": 0.05, "corin": 0.032,
	"tam": 0.08, "tilly": 0.06, "nell": 0.05, "bram": 0.05, "hob": 0.05, "ned": 0.05,
	"hale": 0.045, "gate_warden": 0.006, "wren": 0.05, "dask": 0.05}
const OUT := "res://assets/art/characters/"
const SIZE := 1024

var _cam: Camera3D


func _ready() -> void:
	get_window().size = Vector2i(SIZE, SIZE)
	var ids: Array = OS.get_cmdline_user_args()
	if ids.is_empty():
		ids = MODELS.keys()
	_stage()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for id in ids:
		await _render(String(id))
	get_tree().quit()


func _stage() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("1a1f33")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55, 0.58, 0.72)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)
	# a warm key from the front left, like lantern light
	var key := DirectionalLight3D.new()
	key.light_color = Color(1.0, 0.82, 0.62)
	key.light_energy = 1.5
	key.rotation_degrees = Vector3(-24, -32, 0)
	add_child(key)
	# a cool rim from behind on the right, to lift them off the background
	var rim := DirectionalLight3D.new()
	rim.light_color = Color(0.6, 0.72, 1.0)
	rim.light_energy = 1.3
	rim.rotation_degrees = Vector3(-12, 150, 0)
	add_child(rim)
	_cam = Camera3D.new()
	_cam.fov = 24.0
	add_child(_cam)
	_cam.make_current()


func _render(id: String) -> void:
	var path := "res://assets/models/characters/%s.glb" % MODELS.get(id, id)
	if not ResourceLoader.exists(path):
		push_warning("no model for " + id)
		return
	var model: Node3D = null
	var fig: Figure3D = null
	if COLLAR_UP.has(id):
		# (as the game dresses him: the cloth is put on a figure of him, not on the bare model)
		Figure3D.idle_glance = false
		fig = Figure3D.new().setup(String(MODELS[id])) as Figure3D
		fig.looking = false
		add_child(fig)
		for i in 3:
			await get_tree().process_frame
		CollarUp.put(fig, 1.0)
		model = fig.model
	else:
		model = load(path).instantiate()
		Figure3D.dress_normal_map(model, String(MODELS.get(id, id)))
		add_child(model)
	var ap := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap != null:
		var clip := "idle" if ap.has_animation("idle") else ""
		if clip != "":
			ap.play(clip)
			ap.seek(0.35, true)
			ap.pause()
	for i in 4:
		await get_tree().process_frame
	var head := Vector3(0, 1.6, 0)
	var sk := model.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk != null:
		var hb := sk.find_bone("Head")
		if hb >= 0:
			head = sk.global_transform * sk.get_bone_global_pose(hb).origin
	var k: float = CLOSER.get(id, 1.0)
	var aim := head + Vector3(0, -0.06, 0) * k + Vector3(0, float(RAISE.get(id, 0.0)), 0)
	_cam.global_position = aim + Vector3(0.42, 0.06, 1.25) * k
	_cam.look_at(aim, Vector3.UP)
	for i in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
	img.save_png(ProjectSettings.globalize_path(OUT + id + "_portrait.png"))
	print("PORTRAIT ", id, " head at ", head)
	if fig != null:
		fig.queue_free()
	else:
		model.queue_free()
	await get_tree().process_frame
