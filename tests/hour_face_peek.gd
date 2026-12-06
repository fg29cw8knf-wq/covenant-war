extends Node
## The glass Unspent Hour's face, close, as the Night of the White Sky's
## "Buy me some time." shot frames it (WhiteSky._hour_face, its first
## angle), on a duel's field with its spectral side set (so
## DuelField3D._hour_glass dresses it for the snow; the arena's own light,
## not the White Sky's), one still per variant: for the critic's sign-off
## review's 18 (6 December), the ladder of pale diamonds by the mouth.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan \
##       --rendering-method forward_plus --resolution 1280x720 \
##       res://tests/hour_face_peek.tscn -- <out_dir> [variants...] [shot=<i>]
## Variants (each its own still, in the order given; with none, "as_is"):
##   as_is       as the game draws it
##   no_sheen    without the snow's sheen pass
##   no_glow     without its glow map (emission texture)
##   no_normal   without its normal map
##   no_albedo   without its colour map
##   no_vcol     without the wing mask (vertex colour)
##   opaque      solid, not see-through
##   front_only  its near faces only
##   clean       as the close-up draws it (DuelField3D.hour_face_clean)
## Each variant is laid on top of the ones before it unless "reset" comes
## between them.

var _ds: DuelScreen


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0] if a.size() > 0 else "user://"
	var shot := 0
	var wants: Array = []
	for i in range(1, a.size()):
		var s := String(a[i])
		if s.begins_with("shot="):
			shot = int(s.substr(5))
		else:
			wants.append(s)
	if wants.is_empty():
		wants = ["as_is"]
	get_tree().root.theme = UITheme.make()
	_ds = DuelScreen.new().configure({"decks": ["tidegrove", "tidegrove"], "names": ["You", "Rival"],
		"profiles": [Lore.new_profile("You", "", 4), Lore.new_profile("Rival", "", 4)], "arena": "ironstone",
		"ai": [false, false], "seed": 3, "speed": 1.0, "first": 0, "no_arena_events": true, "spectral_side": 1})
	add_child(_ds)
	# (the snow's dressing for the glass, as the Night of the White Sky's duel
	# has it: DuelScreen sets it only for a filmed duel)
	if _ds.field != null:
		_ds.field.spectral_side = 1
	var t := 0.0
	while (_ds.game == null or _ds.game.turn < 1 or _ds.mode != "main") and t < 40.0:
		await get_tree().create_timer(0.2).timeout
		t += 0.2
		if _ds.banner_waiting:
			_ds.tap_banner()
	var g := _ds.game
	g.players[0].slots = [null, g._new_totem(DuelCard.new(9501, "unspent_hour", 0), 0, 1, 0), null]
	g.players[1].slots = [null, null, null]
	g.players[0].hand.clear()
	_ds._refresh()
	await get_tree().create_timer(2.0).timeout
	var f := _ds.field
	var s = f.slots[0][1]
	if s == null or s.model == null:
		print("HOUR FACE PEEK: no Hour on the field")
		get_tree().quit(1)
		return
	f.roam_on = false
	_ds.stage.visible = false
	var sk := (s.model as Node).find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var bi := sk.find_bone(DuelField3D.HOUR_NECK_BONE)
	var by := sk.global_transform * (sk.get_bone_global_pose(bi) * sk.get_bone_global_rest(bi).affine_inverse())
	var face: Vector3 = by * WhiteSky.HOUR_FACE
	var mid: Vector3 = by * WhiteSky.HOUR_UPPER
	var outw := face - mid
	outw.y = 0.0
	outw = outw.normalized()
	var c: Array = WhiteSky.HOUR_FACE_SHOTS[clampi(shot, 0, WhiteSky.HOUR_FACE_SHOTS.size() - 1)]
	var dir := outw.rotated(Vector3.UP, deg_to_rad(float(c[0])))
	var pos: Vector3 = face + dir * float(c[1]) - Vector3(0, float(c[2]), 0)
	var look: Vector3 = face.lerp(mid, 0.35) - Vector3(0, WhiteSky.HOUR_FACE_DROP, 0)
	# (the shot's creep in, where it ends)
	f.cam_shot(pos.lerp(look, 0.12), look, 0.0, float(c[3]) - 2.0, true)
	await get_tree().create_timer(1.0).timeout
	for w in wants:
		_apply(s, String(w))
		await get_tree().create_timer(0.6).timeout
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out + "/face_%s.png" % w)
		print("HOUR FACE PEEK: ", w)
	print("HOUR FACE PEEK: saved")
	get_tree().quit()


## Every material the Hour draws with: its base, the tint's copy of it, and
## (for "no_sheen") its passes.
func _mats(s) -> Array:
	var out: Array = []
	for mi in (s.model as Node).find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		for i in m.mesh.get_surface_count():
			if m.has_meta("_base_%d" % i):
				out.append(m.get_meta("_base_%d" % i))
			var ov := m.get_surface_override_material(i)
			if ov != null:
				out.append(ov)
			var sm := m.mesh.surface_get_material(i)
			if sm != null:
				out.append(sm)
	return out


func _apply(s, w: String) -> void:
	if w == "clean":
		_ds.field.hour_face_clean(true)
		print("HOUR FACE PEEK: clean on: ", _ds.field.hour_face_cleaned)
		return
	match w:
		"no_sheen":
			DuelField3D.hour_sheen_kept = false
			DuelField3D._hour_sheen.set_shader_parameter("edge_k", 0.0)
			DuelField3D._hour_sheen.set_shader_parameter("wing_k", 0.0)
			for m in _mats(s):
				var sh = (m as Material).get_meta("_hour_sheen") if (m as Material).has_meta("_hour_sheen") else null
				if sh is ShaderMaterial:
					sh.set_shader_parameter("edge_k", 0.0)
					sh.set_shader_parameter("wing_k", 0.0)
	for m in _mats(s):
		if not m is BaseMaterial3D:
			continue
		var b := m as BaseMaterial3D
		match w:
			"no_glow":
				b.emission_texture = null
			"no_normal":
				b.normal_enabled = false
			"no_albedo":
				b.albedo_texture = null
			"no_vcol":
				b.vertex_color_use_as_albedo = false
			"opaque":
				b.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
				b.albedo_color.a = 1.0
			"front_only":
				b.cull_mode = BaseMaterial3D.CULL_BACK
