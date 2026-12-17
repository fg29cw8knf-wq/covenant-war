extends Node
## The file the builds bake the game's code-made shaders from
## (BakedShaders, ShaderCensus.LIB): it loads, every material in it is one
## the census would count as its own kind, and the census tells kinds apart
## by their switches and not by their colours, numbers or which picture they
## hold (those don't change a material's shader). Drawn, every one of them is
## also put in front of a camera for a few frames, so a shader the renderer
## won't take shows as an error:
##   godot --headless --path . res://tests/baked_shaders_check.tscn
##   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a godot --rendering-driver vulkan \
##       --rendering-method forward_plus --resolution 320x180 --path . res://tests/baked_shaders_check.tscn

var _fails := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		print("baked_shaders_check: FAIL ", what)


func _ready() -> void:
	await get_tree().process_frame
	var lib := load(ShaderCensus.LIB) as BakedShaders
	_expect(lib != null and not lib.materials.is_empty(), "the file loads and holds materials")
	if lib == null:
		get_tree().quit(1)
		return
	var kinds := {}
	var big := 0
	for m in lib.materials:
		_expect(m != null, "no empty place in the file")
		if m == null:
			continue
		kinds[ShaderCensus.kind_of(m)] = true
		for p in m.get_property_list():
			if int(p.type) == TYPE_OBJECT and m.get(String(p.name)) is Texture2D and not (m.get(String(p.name)) is PlaceholderTexture2D) \
					and not (m.get(String(p.name)) is CurveTexture or m.get(String(p.name)) is CurveXYZTexture or m.get(String(p.name)) is GradientTexture1D):
				big += 1
	print("  %d materials, %d kinds" % [lib.materials.size(), kinds.size()])
	_expect(kinds.size() == lib.materials.size(), "one of each kind, none twice")
	_expect(big == 0, "no picture of the game's is kept in the file (%d are)" % big)
	# the census's kinds
	var mine := StandardMaterial3D.new()
	mine.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mine.albedo_color = Color(0.3, 0.7, 0.2, 0.5)
	var other := StandardMaterial3D.new()
	other.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	other.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	other.albedo_color = Color(0.9, 0.1, 0.1, 1.0)
	other.roughness = 0.2
	_expect(ShaderCensus.kind_of(other) == ShaderCensus.kind_of(mine), "two that differ only in colours and numbers are one kind")
	var lit := StandardMaterial3D.new()
	lit.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_expect(ShaderCensus.kind_of(lit) != ShaderCensus.kind_of(mine), "a switch set differently is another kind")
	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	var pic := StandardMaterial3D.new()
	pic.albedo_texture = ImageTexture.create_from_image(img)
	var pic_copy := ShaderCensus.light_copy(pic)
	_expect(ShaderCensus.kind_of(pic) != ShaderCensus.kind_of(StandardMaterial3D.new()), "one with a picture is another kind from one without")
	_expect((pic_copy as StandardMaterial3D).albedo_texture is PlaceholderTexture2D, "a copy's picture is the stand-in")
	_expect(ShaderCensus.kind_of(pic_copy) != ShaderCensus.kind_of(StandardMaterial3D.new()), "and it still counts as having one")
	var code := ShaderMaterial.new()
	code.shader = Shader.new()
	code.shader.code = "shader_type spatial;\nvoid fragment() { ALBEDO = vec3(0.2); }\n"
	var code_copy := ShaderCensus.light_copy(code) as ShaderMaterial
	_expect(code_copy.shader.code == code.shader.code, "a shader written in code is kept by its text")
	# drawn: every one of them in front of a camera
	if DisplayServer.get_name() != "headless":
		var cam := Camera3D.new()
		add_child(cam)
		cam.position = Vector3(0, 0, 3)
		var light := DirectionalLight3D.new()
		light.shadow_enabled = true
		add_child(light)
		var env := WorldEnvironment.new()
		env.environment = Environment.new()
		add_child(env)
		var n := 0
		for m in lib.materials:
			n += 1
			if m is ParticleProcessMaterial:
				var gp := GPUParticles3D.new()
				gp.process_material = m
				gp.draw_pass_1 = QuadMesh.new()
				gp.amount = 4
				add_child(gp)
			elif m is ShaderMaterial and (m as ShaderMaterial).shader.code.contains("shader_type canvas_item"):
				var r := ColorRect.new()
				r.size = Vector2(8, 8)
				r.material = m
				add_child(r)
			elif m is CanvasItemMaterial:
				var r2 := ColorRect.new()
				r2.size = Vector2(8, 8)
				r2.material = m
				add_child(r2)
			elif m is ShaderMaterial and (m as ShaderMaterial).shader.code.contains("shader_type sky") or m is ProceduralSkyMaterial:
				var sky := Sky.new()
				sky.sky_material = m
				env.environment.background_mode = Environment.BG_SKY
				env.environment.sky = sky
			elif m is ShaderMaterial and (m as ShaderMaterial).shader.code.contains("shader_type particles"):
				var gp2 := GPUParticles3D.new()
				gp2.process_material = m
				gp2.draw_pass_1 = QuadMesh.new()
				gp2.amount = 4
				add_child(gp2)
			else:
				var mi := MeshInstance3D.new()
				var q := QuadMesh.new()
				q.size = Vector2(0.1, 0.1)
				mi.mesh = q
				mi.material_override = m
				mi.position = Vector3(fmod(n, 14.0) * 0.12 - 0.8, floorf(n / 14.0) * 0.12 - 0.8, 0)
				add_child(mi)
		for k in 6:
			await get_tree().process_frame
		print("  drawn: %d materials in front of the camera for six frames, %d shaders built" % [n, PerfLog.pipes_now()])
	print("baked_shaders_check: %s" % ("PASS" if _fails == 0 else "%d FAILED" % _fails))
	get_tree().quit(1 if _fails > 0 else 0)
