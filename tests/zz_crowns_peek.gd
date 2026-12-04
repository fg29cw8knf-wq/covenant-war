extends Node3D
## (temporary) the crowns memory's two hands, posed, for tuning
var n := 0
var cam: Camera3D
var bram: Figure3D
var aurex: Figure3D
var a: Array
func _ready() -> void:
	a = OS.get_cmdline_user_args()
	var we := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.9, 0.9, 0.93)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.8, 0.8, 0.85); e.ambient_light_energy = 0.5
	we.environment = e; add_child(we)
	var lamp := OmniLight3D.new(); lamp.light_energy = 2.2; lamp.omni_range = 6.0; lamp.position = Vector3(-0.8, 2.2, 1.2); lamp.shadow_enabled = true; add_child(lamp)
	var t := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(1.3, 0.05, 0.62); t.mesh = bm; t.position = Vector3(0, 0.78, 0)
	var wm := StandardMaterial3D.new(); wm.albedo_color = Color(0.36, 0.26, 0.18); t.material_override = wm; add_child(t)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(8, 8); fl.mesh = pm; add_child(fl)
	var bpos := str_to_var(a[1]) as Vector3
	var apos := str_to_var(a[2]) as Vector3
	var bt := str_to_var(a[3]) as Vector3
	var at := str_to_var(a[4]) as Vector3
	var bb := Node3D.new(); add_child(bb); bb.position = bpos
	bram = Figure3D.make(a[10], a[10]) as Figure3D; bb.add_child(bram)
	bram.snap_face((Vector3(bt.x, 0, bt.z) - bpos).normalized())
	var ab := Node3D.new(); add_child(ab); ab.position = apos
	aurex = Figure3D.make(a[11], a[11]) as Figure3D; ab.add_child(aurex)
	aurex.snap_face((Vector3(at.x, 0, at.z) - apos).normalized())
	for i in 10:
		var c := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.021; cy.bottom_radius = 0.021; cy.height = 0.04; c.mesh = cy
		c.position = Vector3(-0.2 + (i % 5) * 0.058, 0.825, 0.03 + (i / 5) * 0.062); add_child(c)
	cam = Camera3D.new(); add_child(cam)
	cam.position = str_to_var(a[5]) as Vector3
	cam.look_at(str_to_var(a[6]) as Vector3); cam.fov = float(a[7])
func _process(_d: float) -> void:
	n += 1
	if n == 20:
		var h1 := Node3D.new(); add_child(h1); h1.position = str_to_var(a[3])
		var h2 := Node3D.new(); add_child(h2); h2.position = str_to_var(a[4])
		bram.bend_over(float(a[8]), 0.3); aurex.bend_over(float(a[9]), 0.3)
		bram.reach(null, h1, 0.3); bram.palm("right", Vector3(1.0, -0.35, 0.0).normalized(), 0.3)
		aurex.reach(null, h2, 0.3); aurex.palm("right", Vector3.DOWN, 0.3); aurex.curl("right", 0.6, 0.3)
	if n == 44:
		print("bram ik ", bram._ik.keys(), " skel ", bram._skel != null, " hand ", bram.bone_pos("RightHand"), " target ", str_to_var(a[3]))
		if bram._ik.has("right"):
			var ik := bram._ik["right"] as TwoBoneIK3D
			print(" infl ", ik.influence, " active ", ik.active, " same skel ", bram._skel == bram.model.find_child("Skeleton3D", true, false), " parent ", ik.get_parent().name, " target ", ik.get_target_node(0), " -> ", ik.get_node_or_null(ik.get_target_node(0)), " root bone ", ik.get_root_bone_name(0), " ", bram._skel.find_bone(ik.get_root_bone_name(0)), " skel cb ", bram._skel.modifier_callback_mode_process, " children ", bram._skel.get_children().map(func(c): return c.name))
		print("aurex ik ", aurex._ik.keys(), " hand ", aurex.bone_pos("RightHand"), " bones ", aurex._skel.find_bone("RightArm"), aurex._skel.find_bone("RightForeArm"))
	if n == 45:
		get_viewport().get_texture().get_image().save_png(a[0])
		cam.position = Vector3(0.0, 1.6, 2.2); cam.look_at(Vector3(0, 0.9, 0)); cam.fov = 50
	if n == 48:
		get_viewport().get_texture().get_image().save_png(String(a[0]).replace(".png", "_wide.png"))
		get_tree().quit()
