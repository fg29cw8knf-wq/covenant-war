extends Node
## A person's new body put through what the game asks of everyone (30 December, Corin's,
## Krell's and the Sun Guard's Smart Mesh bodies; tests/clips_check.gd is a --script run and
## can't compile now Figure3D names Game): every clip the story asks for is there, hips on the
## bench and feet on the floor sitting and talking, and stills: standing, walking, talking,
## sat, and the face plain, mouth open, smiling, blinking, worried.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --rendering-method gl_compatibility \
##       --resolution 480x480 --fixed-fps 30 --path . res://tests/people_check.tscn -- <out_dir> [model ...]
## With --headless it only checks. Ends "PEOPLE: ok" or how many faults.
const BENCH := 0.45
const CLIPS := ["idle", "walk", "run", "talk", "cheer", "dance", "victory", "defeat", "play_card", "look_up", "fall", "lift", "wave", "duel_idle"]
var out := "/tmp/people"
var cam: Camera3D


func _ready() -> void:
	_run.call_deferred()


func _still(nm: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	# (drawn only for the stills: needs --fixed-fps, so the time between still passes; no GPU particles here)
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(nm + ".png"))
	RenderingServer.render_loop_enabled = false


func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _run() -> void:
	var names := Array(OS.get_cmdline_user_args())
	if not names.is_empty():
		out = names.pop_front()
	if names.is_empty():
		names = ["corin", "krell", "sun_guard"]
	DirAccess.make_dir_recursive_absolute(out)
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.30, 0.31, 0.36)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.62, 0.62, 0.68)
	e.ambient_light_energy = 0.45
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = e
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 25, 0)
	sun.light_energy = 0.9
	sun.shadow_enabled = true
	add_child(sun)
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(12, 12)
	fl.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.34, 0.32, 0.29)
	fl.material_override = fm
	add_child(fl)
	var seat := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.2, BENCH, 0.4)
	seat.mesh = bm
	seat.position = Vector3(0, BENCH * 0.5, -0.08)
	seat.visible = false
	add_child(seat)
	cam = Camera3D.new()
	cam.fov = 28
	add_child(cam)
	cam.make_current()
	var bad := 0
	if DisplayServer.get_name() != "headless":
		RenderingServer.render_loop_enabled = false
	for id: String in names:
		var f := Figure3D.new().setup(id) as Figure3D
		add_child(f)
		await _wait(2)
		var line := "%s (hips %.3f):" % [id, f._hips]
		for c: String in CLIPS:
			var own: bool = f.anim.has_animation(c)
			var ok: bool = f._ensure(c)
			if not ok:
				bad += 1
			line += " " + c + ("" if own else ("*" if ok else "!MISSING"))
		print(line)
		print("   walk %.2f run %.2f m/s, mouth %s, lids %s" % [f._gait_pace("walk"), f._gait_pace("run"), f.has_mouth(), f.has_lids()])
		cam.look_at_from_position(Vector3(1.6, 1.25, 4.2), Vector3(0, 0.92, 0))
		for p: Array in [["idle", 30], ["walk", 12], ["walk", 9], ["run", 8], ["talk", 40], ["cheer", 36], ["duel_idle", 30], ["play_card", 24]]:
			f.act(String(p[0]), 1.0, 0.0)
			await _wait(int(p[1]))
			await _still("%s_%s_%d" % [id, p[0], int(p[1])])
		seat.visible = true
		for talk: bool in [false, true]:
			f.talking = talk
			f.sit(BENCH, 0.0)
			await _wait(8)
			var hips := f.bone_pos("Hips").y
			var want := BENCH + Figure3D.SEAT_PAD * f.stature()
			var foot := minf(f.bone_pos("LeftFoot").y, f.bone_pos("RightFoot").y)
			var ankle := f._skel.get_bone_global_rest(f._skel.find_bone("LeftFoot")).origin.y
			var ok: bool = absf(hips - want) < 0.03 and foot < ankle + 0.03
			if not ok:
				bad += 1
			print("   sat%s: hips %.3f (wants %.3f), feet %.3f (ankles %.3f)%s" % [" talking" if talk else "", hips, want, foot, ankle, "" if ok else "  !WRONG"])
			await _still("%s_sat%d" % [id, int(talk)])
		seat.visible = false
		f.talking = false
		f.queue_free()
		await _wait(2)
		# the face, on a fresh one stood as it was made
		f = Figure3D.new().setup(id) as Figure3D
		add_child(f)
		await _wait(2)
		f.anim.stop()
		f._skel.reset_bone_poses()
		await _wait(2)
		var h := f._skel.global_transform * f._skel.get_bone_global_pose(f._skel.find_bone("Head"))
		var mid := h.origin + Vector3(0, 0.045, 0.05)
		cam.look_at_from_position(mid + Vector3(0.18, 0.02, 0.72), mid)
		for l: Array in [["0plain", 0.0, 0.0, 0.0, 0.0, 0.0], ["1open", 0.6, 0.0, 0.0, 0.0, 0.0], ["2smile", 0.0, 1.0, 0.0, 0.0, 0.0], ["3blink", 0.0, 0.0, 1.0, 0.0, 0.0], ["4worried", 0.15, 0.0, 0.0, 0.2, 1.0]]:
			f.jaw(float(l[1]))
			f.smile(float(l[2]))
			f.eyes_shut(float(l[3]))
			f.brows(float(l[4]), float(l[5]), 0.0)
			f._set_jaw()
			await _wait(1)
			await _still("%s_face%s" % [id, l[0]])
		f.queue_free()
		await _wait(2)
	RenderingServer.render_loop_enabled = true
	print("PEOPLE: ok" if bad == 0 else "PEOPLE: %d wrong" % bad)
	get_tree().quit(0 if bad == 0 else 1)
