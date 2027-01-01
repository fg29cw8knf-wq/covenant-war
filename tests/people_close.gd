extends Node
## Where a person's clothes meet, close to, with their arms DOWN (1 January): chest and back,
## standing, walking, talking and sat. What to look for: a shirt through a waistcoat, a brace
## sunk into it, a hole at the armhole. tools/layer_weights.py is what puts those right.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --rendering-method gl_compatibility \
##       --resolution 560x560 --fixed-fps 30 --path . res://tests/people_close.tscn -- <out_dir> <id> [id ...]
var cam: Camera3D


func _ready() -> void:
	_run.call_deferred()


func _still(path: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	RenderingServer.render_loop_enabled = false   # (needs --fixed-fps; no GPU particles here)


func _run() -> void:
	var a := Array(OS.get_cmdline_user_args())
	var out: String = a.pop_front()
	DirAccess.make_dir_recursive_absolute(out)
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.24, 0.25, 0.30)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.7, 0.7, 0.75)
	e.ambient_light_energy = 0.5
	var we := WorldEnvironment.new()
	we.environment = e
	add_child(we)
	for r: Vector3 in [Vector3(-30, 30, 0), Vector3(-25, 200, 0)]:
		var l := DirectionalLight3D.new()
		l.rotation_degrees = r
		l.light_energy = 0.55
		add_child(l)
	cam = Camera3D.new()
	cam.fov = 26
	add_child(cam)
	cam.make_current()
	RenderingServer.render_loop_enabled = false
	var poses: Array = [["idle", 30], ["walk", 12], ["talk", 40]]
	if a[0] == "up":   # (`up` before the names: arms over their heads, for the armholes)
		a.pop_front()
		poses = [["cheer", 36], ["cheer", 20]]
	var bust: bool = a[0] == "bust"   # (`bust` before the names: head and shoulders, one each, to show someone)
	if bust:
		a.pop_front()
		poses = [["idle", 30]]
	for id: String in a:
		var f := Figure3D.new().setup(id) as Figure3D
		add_child(f)
		for i in 3:
			await get_tree().process_frame
		var h: float = f.bone_pos("Head").y
		for p: Array in poses:
			f.act(String(p[0]), 1.0, 0.0)
			for i in int(p[1]):
				await get_tree().process_frame
			for v: Array in ([["bust", 14.0]] if bust else [["front", 0.0], ["side", 65.0], ["back", 180.0]]):
				var d := Vector3(sin(deg_to_rad(v[1])), 0.06, cos(deg_to_rad(v[1])))
				var at := f.global_position + Vector3(0, h * 0.78, 0)
				if bust:
					at = f.global_position + Vector3(0, h * 0.93, 0)
				cam.look_at_from_position(at + d * h * (1.02 if bust else 1.25), at)
				await _still("%s/%s_%s_%s.png" % [out, id, p[0] if poses.size() != 2 else "up%d" % p[1], v[0]])
		f.queue_free()
		await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
	get_tree().quit()
