extends Node
## Says, as a scene plays, each time something is first drawn with a shader
## the picture hasn't used yet, or with a shader it has used but on another
## kind of mesh (22 December, Gary's Mac, the 21 December build: Bram's duel
## "still running slow and glitches"). Each of those is a pipeline the
## machine has to build there and then; on a Mac, a third of a second to
## two seconds apiece on a build's first launch. tests/pipe_watch.gd counts
## the builds themselves but needs the picture drawn (twenty-five minutes
## for the duel on a machine with no graphics card) and can't say what on
## an old node changed. This needs nothing drawn: it reads the tree every
## frame, so the duel is read in half a minute, headless.
##
##   const ShaderWatch = preload("res://tests/shader_watch.gd")
##   var sw := ShaderWatch.start(self, func() -> String: return "where")
##   ... (the making-ahead) ...
##   sw.begin()     # from here on, what's new is printed
##
## Prints "SHADERS [<s>] <where>: NEW SHADER <material> ... on <node>" for a
## shader not yet used, "... MADE AGAIN ..." when its text is the same as
## one already used (a shader built afresh each time something happens: the
## same wait every time), and "... NEW PAIR ..." for a shader already used,
## first seen on this kind of mesh or drawn thing. A total as the tree closes.

const PipeWatch = preload("res://tests/pipe_watch.gd")

var where := Callable()
var quiet := true
var _t := 0.0
var _shaders := {}    # shader key -> true
var _codes := {}      # a written shader's text (hashed) -> how many shaders have had it
var _pairs := {}      # shader key | how it's drawn -> true
var counts := {"new": 0, "again": 0, "pair": 0, "back": 0}
## Built-in kinds on anything in the tree this frame, and the frame before;
## those that had gone from the whole tree (Godot lets a kind's shader go
## when the last material set that way is freed: the next one made builds
## it, and its pipelines, all over again).
var _alive := {}
var _alive_was := {}
var _gone := {}
var _held := {}
var _tex_re: RegEx = null
var _meta_re: RegEx = null
var lines: Array = []
## The built-in kinds first drawn after begin(), each with how it was drawn
## (save_kinds: the list a scene draws ahead, WarmKinds).
var found: Array = []     # [a light copy, how]
var _found_has := {}


static func start(parent: Node, where_fn := Callable()) -> Node:
	var w: Node = load("res://tests/shader_watch.gd").new()
	w.name = "ShaderWatch"
	w.where = where_fn
	w.process_mode = Node.PROCESS_MODE_ALWAYS
	w.process_priority = 1000
	parent.add_child(w)
	return w


## From now on what's new is printed (before it: taken as made ahead).
func begin() -> void:
	quiet = false
	counts = {"new": 0, "again": 0, "pair": 0, "back": 0}
	print("SHADERS: watching from here: %d shaders, %d pairings made ahead" % [_shaders.size(), _pairs.size()])


func _process(delta: float) -> void:
	_t += delta
	_alive = {}
	_sweep(get_tree().root, true)
	for k in _alive_was:
		if not _alive.has(k):
			_gone[k] = _t
	_alive_was = _alive


var _drawn := true

func _sweep(n: Node, drawn: bool) -> void:
	# (while things are being made ahead a picture hidden on the screen is
	# still drawn, for just that: the waiting duel's. Only what's hidden in
	# its own 3D scene counts as not drawn then.)
	if drawn and ((n is Node3D and not (n as Node3D).visible) or (not quiet and n is CanvasItem and not (n as CanvasItem).visible)):
		drawn = false   # (nothing under it is drawn; its materials are alive all the same)
	if n is VisualInstance3D:
		_drawn = drawn
		_look(n as VisualInstance3D)
	for c in n.get_children(true):
		_sweep(c, drawn)


## Which shader `m` draws with: a written one by the Shader itself; a
## built-in material (StandardMaterial3D, ParticleProcessMaterial) by its
## switches (ShaderCensus.kind_of: Godot shares one shader between all the
## materials set alike, for as long as one of them is alive).
func _key(m: Material) -> String:
	if m is ShaderMaterial:
		var sh := (m as ShaderMaterial).shader
		return "S%d" % (sh.get_instance_id() if sh != null else 0)
	var kind := ShaderCensus.kind_of(m)
	# (which class a picture is makes no shader: a kept or listed copy has a
	# stand-in where the game's own material has its picture)
	if _tex_re == null:
		_tex_re = RegEx.create_from_string("=\\w*Texture\\w*")
	# (nor does a note the game has hung on a material: the Hour's glass)
	if _meta_re == null:
		_meta_re = RegEx.create_from_string("\\|metadata/[^|]*")
	var k := "K" + _meta_re.sub(_tex_re.sub(kind, "=T", true), "", true).sha256_text().left(12)
	_alive[k] = true
	# (a copy kept by ShaderKeep: its shader can't have been let go)
	if ShaderKeep.kept.has(kind):
		_held[k] = true
	return k


func _take(m: Material, how: String, n: Node) -> void:
	if m == null:
		return
	var key := _key(m)
	if not _drawn:
		if m.next_pass != null:
			_take(m.next_pass, how, n)
		return
	if _held.has(key):
		_gone.erase(key)
	if _gone.has(key) and _shaders.has(key):
		# (every material set this way had gone from the tree; here's a new one)
		var since := float(_gone[key])
		_gone.erase(key)
		counts["back"] = int(counts["back"]) + 1
		_say("BACK AGAIN (none like it in the tree for %.1f s: rebuilt if none was kept anywhere)" % (_t - since), m, how, n)
	if not _shaders.has(key):
		_shaders[key] = true
		var again := false
		if m is ShaderMaterial and (m as ShaderMaterial).shader != null:
			var h := (m as ShaderMaterial).shader.code.sha256_text()
			again = _codes.has(h)
			_codes[h] = int(_codes.get(h, 0)) + 1
		_pairs[key + "|" + how] = true
		_say("MADE AGAIN" if again else "NEW SHADER", m, how, n)
		counts["again" if again else "new"] = int(counts["again" if again else "new"]) + 1
	elif not _pairs.has(key + "|" + how):
		_pairs[key + "|" + how] = true
		_say("NEW PAIR", m, how, n)
		counts["pair"] = int(counts["pair"]) + 1
	if m.next_pass != null:
		_take(m.next_pass, how, n)


func _say(what: String, m: Material, how: String, n: Node) -> void:
	if quiet:
		return
	var at := String(where.call()) if where.is_valid() else ""
	var path: Array = []
	var up := n
	var steps := 0
	while up != null and steps < 6:
		var nm := String(up.name)
		path.push_front(nm if not nm.begins_with("@") else "@" + up.get_class())
		up = up.get_parent()
		steps += 1
	var line := "SHADERS [%.1f]%s: %s %s as %s on %s" % [_t, (" " + at) if at != "" else "", what, PipeWatch._mat(m), how, "/".join(PackedStringArray(path))]
	lines.append(line)
	print(line)
	# (kept for the list: a built-in kind on a plain mesh, a ribbon or
	# particles; a model's own surfaces are the duel's warm-up's to draw)
	if (m is BaseMaterial3D or m is ParticleProcessMaterial) and not how.contains("skinned") and not how.contains("overlay") \
			and (how.contains("prim") or how.contains("ImmediateMesh") or how.contains("motion")):
		var simple := WarmKinds.simple(how)
		var fk := ShaderCensus.kind_of(m) + "|" + simple
		if not _found_has.has(fk):
			_found_has[fk] = true
			var copy := ShaderCensus.light_copy(m)
			if copy != null:
				found.append([copy, simple])


## How a mesh's surface is put to the shader: what its points carry.
func _fmt(mesh: Mesh, i: int) -> String:
	if mesh is ArrayMesh:
		return "f%x" % int((mesh as ArrayMesh).surface_get_format(i) & 0x1fff)
	if mesh is PrimitiveMesh:
		return "prim"
	return mesh.get_class()


func _mesh(mesh: Mesh, over: Array, whole: Material, how: String, n: Node) -> void:
	if mesh == null:
		return
	for i in mesh.get_surface_count():
		var m: Material = whole
		if m == null and i < over.size():
			m = over[i]
		if m == null:
			m = mesh.surface_get_material(i)
		_take(m, "%s %s" % [how, _fmt(mesh, i)], n)


func _look(n: VisualInstance3D) -> void:
	var shadow := ""
	if n is GeometryInstance3D:
		var g := n as GeometryInstance3D
		shadow = "" if g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF else "+shadow"
		if g.material_overlay != null and n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var mesh0 := (n as MeshInstance3D).mesh
			for i in mesh0.get_surface_count():
				_take(g.material_overlay, "overlay %s" % _fmt(mesh0, i), n)
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var over: Array = []
		for i in mi.get_surface_override_material_count():
			over.append(mi.get_surface_override_material(i))
		_mesh(mi.mesh, over, mi.material_override, "mesh%s%s" % [shadow, " skinned" if mi.skin != null else ""], n)
	elif n is CPUParticles3D:
		_mesh((n as CPUParticles3D).mesh, [], (n as GeometryInstance3D).material_override, "cpu-particles" + shadow, n)
	elif n is GPUParticles3D:
		var p := n as GPUParticles3D
		_take(p.process_material, "particles' motion", n)
		for i in p.draw_passes:
			_mesh(p.get_draw_pass_mesh(i), [], p.material_override, "gpu-particles%s%s" % [shadow, " trail" if p.trail_enabled else ""], n)
	elif n is MultiMeshInstance3D:
		var mm := (n as MultiMeshInstance3D).multimesh
		if mm != null:
			_mesh(mm.mesh, [], (n as GeometryInstance3D).material_override, "multimesh%s%s%s" % [shadow, " col" if mm.use_colors else "", " custom" if mm.use_custom_data else ""], n)
	elif n is SpriteBase3D:
		var sp := n as SpriteBase3D
		var how := "sprite(%s%s%s%s%s bb%d cut%d f%d)" % ["shaded " if sp.shaded else "", "transp " if sp.transparent else "", "2sided " if sp.double_sided else "",
			"nodepth " if sp.no_depth_test else "", "fixed " if sp.fixed_size else "", sp.billboard, sp.alpha_cut, sp.texture_filter]
		if sp.material_override != null:
			_take(sp.material_override, "sprite", n)
		elif _drawn and not _pairs.has(how):
			_pairs[how] = true
			counts["new"] = int(counts["new"]) + 1
			if not quiet:
				var line := "SHADERS [%.1f]%s: NEW SPRITE KIND %s on %s" % [_t, (" " + String(where.call())) if where.is_valid() else "", how, n.get_path()]
				lines.append(line)
				print(line)
	elif n is CSGShape3D:
		_take(n.get("material") as Material, "csg", n)


## Writes the list of kinds found to `path` (a WarmKinds file).
func save_kinds(path: String) -> int:
	var lib := BakedShaders.new()
	# (what an earlier run wrote there is kept: the other Totem's)
	if FileAccess.file_exists(path):
		var was := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as BakedShaders
		if was != null:
			for m0 in was.materials:
				if m0 == null:
					continue
				var fk := ShaderCensus.kind_of(m0) + "|" + String(m0.get_meta("how", "mesh"))
				if not _found_has.has(fk):
					_found_has[fk] = true
					lib.materials.append(m0)
	for e in found:
		var m: Material = e[0]
		m.set_meta("how", String(e[1]))
		lib.materials.append(m)
	var err := ResourceSaver.save(lib, path, ResourceSaver.FLAG_COMPRESS)
	print("SHADERS: %d kinds written to %s (%s)" % [lib.materials.size(), path, "ok" if err == OK else "error %d" % err])
	return lib.materials.size()


func report() -> void:
	print("SHADERS total since watching: %d new shaders, %d made again, %d back again, %d new pairings" % [int(counts["new"]), int(counts["again"]), int(counts["back"]), int(counts["pair"])])


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE or what == NOTIFICATION_WM_CLOSE_REQUEST:
		report()
