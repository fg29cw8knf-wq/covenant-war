class_name WarmKinds
extends RefCounted
## Draws, once and out of sight, one small thing of every kind of material a
## scene is known to make as it plays, so none of them is first built in
## the middle of it (22 December, Gary's Mac: "Brams battle still running
## slow and glitches").
##
## The list is a file (a BakedShaders: light copies, each with how it's
## drawn noted on it), written by tests/shader_watch.gd from a headless
## play-through of the scene: every built-in kind that was first drawn after
## the scene's own making-ahead. The White Sky's:
##   godot --headless --fixed-fps 10 --path . res://tests/white_sky_test.tscn -- /tmp/x 1.5 ahead duel shaders kinds
##   (twice, once with "serpent": the two Totems the player can call)
## What's drawn here is kept built by ShaderKeep when `into` is in its care.
##   await WarmKinds.draw(world, WarmKinds.WHITE_SKY, at)
## A scene that changes what it makes just builds the new thing when it's
## first wanted, as before, until the list is written again.

const WHITE_SKY := "res://assets/baked/white_sky_kinds.res"
## Frames each pit is drawn.
const FRAMES := 3
static var on := true
## (the tests: how many things the last pit held)
static var drawn := 0


## How a thing is drawn, in the few ways a pit can copy: "mesh", "ribbon"
## (an ImmediateMesh), "cpu-particles", "gpu-particles", "motion" (a particle
## material), with "+shadow" when it casts one.
static func simple(how: String) -> String:
	var out := "mesh"
	if how.contains("motion"):
		return "motion"
	if how.contains("ImmediateMesh"):
		out = "ribbon"
	elif how.begins_with("cpu-particles"):
		out = "cpu-particles"
	elif how.begins_with("gpu-particles"):
		out = "gpu-particles"
	return out + ("+shadow" if how.contains("+shadow") else "")


## A pit of them under `into`, at `at` (its own space), drawn FRAMES frames
## and then gone. Nothing if the file isn't there.
static func draw(into: Node3D, file: String, at: Vector3, size := 0.02) -> void:
	drawn = 0
	if not on or into == null or not is_instance_valid(into) or not into.is_inside_tree() or not ResourceLoader.exists(file):
		return
	var lib := load(file) as BakedShaders
	if lib == null:
		return
	var pit := Node3D.new()
	pit.name = "WarmKinds"
	pit.position = at
	into.add_child(pit)
	var i := 0
	for m in lib.materials:
		if m == null:
			continue
		var n := _thing(m, String(m.get_meta("how", "mesh")), size)
		if n == null:
			continue
		n.position = Vector3((i % 8) * size * 1.5, (i / 8) * size * 1.5, 0.0)
		pit.add_child(n)
		i += 1
	drawn = i
	for k in FRAMES:
		if not is_instance_valid(pit) or not pit.is_inside_tree():
			return
		await pit.get_tree().process_frame
	if is_instance_valid(pit):
		pit.queue_free()


static func _thing(m: Material, how: String, size: float) -> Node3D:
	var shadow := GeometryInstance3D.SHADOW_CASTING_SETTING_ON if how.ends_with("+shadow") else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	if how == "motion":
		if not (m is ParticleProcessMaterial):
			return null
		var p := GPUParticles3D.new()
		p.amount = 1
		p.lifetime = 0.5
		p.process_material = m
		p.draw_pass_1 = q
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.emitting = true
		return p
	if how.begins_with("ribbon"):
		var im := ImmediateMesh.new()
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, m)
		for k in 4:
			im.surface_set_color(Color.WHITE)
			im.surface_set_uv(Vector2(float(k / 2), float(k % 2)))
			im.surface_add_vertex(Vector3(float(k / 2) * size, float(k % 2) * size, 0.0))
		im.surface_end()
		var rb := MeshInstance3D.new()
		rb.mesh = im
		rb.cast_shadow = shadow
		return rb
	q.material = m
	if how.begins_with("cpu-particles"):
		var c := CPUParticles3D.new()
		c.amount = 1
		c.lifetime = 0.5
		c.mesh = q
		c.gravity = Vector3.ZERO
		c.cast_shadow = shadow
		c.emitting = true
		return c
	if how.begins_with("gpu-particles"):
		var g := GPUParticles3D.new()
		g.amount = 1
		g.lifetime = 0.5
		var pm := ParticleProcessMaterial.new()
		pm.gravity = Vector3.ZERO
		g.process_material = pm
		g.draw_pass_1 = q
		g.cast_shadow = shadow
		g.emitting = true
		return g
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.cast_shadow = shadow
	return mi
