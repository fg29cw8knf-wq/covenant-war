extends Node
## Says, frame by frame, when shaders and pipelines were built and what had
## just joined the picture (22 December, Gary's Mac, the 21 December build:
## Bram's duel "still running slow and glitches"; its speed log had 73 built
## in the duel and a 6 s stop as the walk out began). The speed log
## (PerfLog) only lists frames that held the picture up on the machine it
## ran on; on a machine with no graphics card every frame does. This lists
## every frame anything was built in, with its kinds (Godot's five counts)
## and the drawn things that were new in the second and a half before it:
## the same builds a Mac makes, at the same moments, whatever the frame took.
##
##   const PipeWatch = preload("res://tests/pipe_watch.gd")
##   PipeWatch.start(self, func() -> String: return "where the test is")
##
## Prints "PIPES [<game s>] <place> (<where>): N shaders built (...), new: ..."
## and, as the tree closes, a total for each place.

var where := Callable()
## "full": every new drawn thing set out in a line of its own under the PIPES
## line (what it is, where it hangs, its mesh and each material's kind), to
## find what in the code made it. (the second run of 22 December: the names
## alone were mostly "MeshInstance3D, CPUParticles3D, OmniLight3D")
var full := false
var _mine: Array = []    # [usec, instance id, what it was as it joined]
var _was: Array = []
var _t := 0.0
var _last_usec := 0
var _by_place := {}
var _order: Array = []


static func start(parent: Node, where_fn := Callable()) -> Node:
	var w: Node = load("res://tests/pipe_watch.gd").new()
	w.name = "PipeWatch"
	w.where = where_fn
	w.process_mode = Node.PROCESS_MODE_ALWAYS
	w.process_priority = 1000
	PerfLog.start(parent.get_tree())
	parent.add_child(w)
	parent.get_tree().node_added.connect(w._joined)
	return w


func _joined(n: Node) -> void:
	if not full or not (n is VisualInstance3D):
		return
	_mine.append([Time.get_ticks_usec(), n.get_instance_id(), _what(n)])
	if _mine.size() > 3000:
		_mine = _mine.slice(1000)
	if not n.visibility_changed.is_connected(_shown.bind(n)):
		n.visibility_changed.connect(_shown.bind(n))


func _shown(n: Node) -> void:
	if full and is_instance_valid(n) and n.is_inside_tree() and (n as Node3D).is_visible_in_tree():
		_mine.append([Time.get_ticks_usec(), n.get_instance_id(), _what(n)])


## A material in a few words: its class and what of it picks a shader.
static func _mat(m: Material) -> String:
	if m == null:
		return "-"
	var out := ""
	if m is ShaderMaterial:
		var sh := (m as ShaderMaterial).shader
		var code := sh.code if sh != null else ""
		var mode := ""
		for l in code.split("\n"):
			if l.strip_edges().begins_with("render_mode"):
				mode = l.strip_edges().trim_prefix("render_mode").strip_edges().trim_suffix(";")
				break
		out = "Shader#%s%s[%s]" % [code.sha256_text().left(6), (" " + sh.resource_path.get_file()) if sh != null and sh.resource_path != "" else "", mode]
	elif m is BaseMaterial3D:
		var b := m as BaseMaterial3D
		var bits: Array = []
		bits.append(["opaque", "alpha", "scissor", "hash", "depthpre"][b.transparency])
		if b.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
			bits.append("unshaded")
		if b.blend_mode != BaseMaterial3D.BLEND_MODE_MIX:
			bits.append(["mix", "add", "sub", "mul", "premul"][b.blend_mode])
		if b.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED:
			bits.append("bb%d" % b.billboard_mode)
		if b.cull_mode != BaseMaterial3D.CULL_BACK:
			bits.append("cull%d" % b.cull_mode)
		if b.no_depth_test:
			bits.append("nodepth")
		if b.emission_enabled:
			bits.append("emis")
		if b.normal_enabled:
			bits.append("nrm")
		if b.vertex_color_use_as_albedo:
			bits.append("vcol")
		if b.albedo_texture != null:
			bits.append("tex")
		if b.rim_enabled or b.clearcoat_enabled or b.refraction_enabled or b.subsurf_scatter_enabled or b.backlight_enabled:
			bits.append("extra")
		if b.disable_fog:
			bits.append("nofog")
		if b.disable_receive_shadows:
			bits.append("noshadow")
		if b.proximity_fade_enabled or b.distance_fade_mode != BaseMaterial3D.DISTANCE_FADE_DISABLED:
			bits.append("fade")
		if b.grow:
			bits.append("grow")
		if b.use_particle_trails:
			bits.append("trails")
		out = "%s(%s)%s" % ["Std" if m is StandardMaterial3D else "ORM", ",".join(PackedStringArray(bits)), (" " + m.resource_path.get_file()) if m.resource_path != "" else ""]
	else:
		out = m.get_class()
	if m.next_pass != null:
		out += " then " + _mat(m.next_pass)
	return out


static func _mesh(mesh: Mesh, over: Array = []) -> String:
	if mesh == null:
		return "no mesh"
	var bits: Array = []
	for i in mesh.get_surface_count():
		var m: Material = over[i] if i < over.size() and over[i] != null else mesh.surface_get_material(i)
		var fmt := ""
		if mesh is ArrayMesh:
			fmt = " f%x" % int((mesh as ArrayMesh).surface_get_format(i) & 0x1fff)
		bits.append(_mat(m) + fmt)
	var from := (" " + mesh.resource_path.get_file()) if mesh.resource_path != "" else ""
	return "%s%s {%s}" % [mesh.get_class(), from, "; ".join(PackedStringArray(bits))]


## What `n` is, for a line of the list.
static func _what(n: Node) -> String:
	var path: Array = []
	var up := n
	var steps := 0
	while up != null and steps < 5:
		var nm := String(up.name)
		path.push_front(nm if not nm.begins_with("@") else "@" + up.get_class())
		up = up.get_parent()
		steps += 1
	var out := "%s  %s" % [n.get_class(), "/".join(PackedStringArray(path))]
	if n.get_script() != null:
		out += " <%s>" % String((n.get_script() as Script).resource_path).get_file()
	if n is GeometryInstance3D:
		var g := n as GeometryInstance3D
		if g.material_override != null:
			out += " over=" + _mat(g.material_override)
		if g.material_overlay != null:
			out += " overlay=" + _mat(g.material_overlay)
		if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
			out += " shadow%d" % g.cast_shadow
		if g.transparency > 0.0:
			out += " transp"
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var over: Array = []
		for i in mi.get_surface_override_material_count():
			over.append(mi.get_surface_override_material(i))
		out += " " + _mesh(mi.mesh, over)
		if mi.skin != null or mi.skeleton != NodePath(""):
			out += " skinned" if mi.skin != null else ""
	elif n is CPUParticles3D:
		out += " " + _mesh((n as CPUParticles3D).mesh)
	elif n is GPUParticles3D:
		var p := n as GPUParticles3D
		out += " proc=" + _mat(p.process_material) + (" trail" if p.trail_enabled else "")
		for i in p.draw_passes:
			out += " " + _mesh(p.get_draw_pass_mesh(i))
	elif n is MultiMeshInstance3D:
		var mm := (n as MultiMeshInstance3D).multimesh
		out += " " + (_mesh(mm.mesh) if mm != null else "no multimesh")
	elif n is SpriteBase3D:
		var sp := n as SpriteBase3D
		out += " sprite(%s%s%s%s%s bb%d cut%d)" % ["shaded " if sp.shaded else "", "transp " if sp.transparent else "", "2sided " if sp.double_sided else "",
			"nodepth " if sp.no_depth_test else "", "fixed " if sp.fixed_size else "", sp.billboard, sp.alpha_cut]
	elif n is Light3D:
		var l := n as Light3D
		out += " light(%s%s%s)" % ["shadow " if l.shadow_enabled else "", "proj " if l.light_projector != null else "", "size " if l.light_size > 0.0 else ""]
	elif n is Decal:
		out += " decal"
	return out


func _process(delta: float) -> void:
	_t += delta
	var now := Time.get_ticks_usec()
	# (what's new is counted from the last frame anything was built in: a
	# test that draws only some frames builds a stretch's worth at once)
	var from := _last_usec if _last_usec > 0 else now
	var kn := PerfLog.kinds_now()
	if _was.size() != kn.size():
		_was = kn
		return
	var kinds: Array = []
	var built := 0
	for i in kn.size():
		kinds.append(int(kn[i]) - int(_was[i]))
		built += int(kinds[i])
	_was = kn
	if built <= 0:
		# (nothing built in a frame that was drawn: the stretch starts again)
		if RenderingServer.render_loop_enabled:
			_last_usec = now
		return
	_last_usec = now
	var place := PerfLog.place
	if not _by_place.has(place):
		_by_place[place] = [0, 0, 0, 0, 0]
		_order.append(place)
	for i in kinds.size():
		_by_place[place][i] = int(_by_place[place][i]) + int(kinds[i])
	var at := String(where.call()) if where.is_valid() else ""
	print("PIPES [%.1f] %s%s: %s%s%s" % [_t, place, (" (" + at + ")") if at != "" else "", PerfLog.built_text(kinds),
		PerfLog._during(), PerfLog.new_text(from + int(PerfLog.NEW_BEFORE * 1000000.0))])
	if full:
		var since := from - int(PerfLog.NEW_BEFORE * 1000000.0)
		var seen := {}
		var order: Array = []
		for e: Array in _mine:
			if int(e[0]) < since:
				continue
			var o := instance_from_id(int(e[1]))
			var what := _what(o as Node) if o != null and is_instance_valid(o) and o is Node and (o as Node).is_inside_tree() else String(e[2])
			if not seen.has(what):
				order.append(what)
			seen[what] = int(seen.get(what, 0)) + 1
		for what: String in order:
			print("PIPES      + %s%s" % [what, (" x%d" % int(seen[what])) if int(seen[what]) > 1 else ""])
		# (kept: a thing may build nothing until it's first drawn, frames later)
		var keep: Array = []
		for e: Array in _mine:
			if int(e[0]) >= now - 4000000:
				keep.append(e)
		_mine = keep


func report() -> void:
	print("PIPES by place:")
	for p in _order:
		print("PIPES   %s: %s" % [p, PerfLog.built_text(_by_place[p])])


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE or what == NOTIFICATION_WM_CLOSE_REQUEST:
		report()
