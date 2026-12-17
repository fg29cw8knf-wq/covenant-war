class_name ShaderCensus
extends Node
## Finds every kind of material the game makes in its code, as it's played,
## so they can be written to a file for the export to bake (BakedShaders;
## 16 December, Gary's log of the 02:17 build: the Mac app's shaders were
## baked in that morning, and its first launch still built 783 and held the
## title for three minutes, the same as the day before: where the shaders
## were files, Ashford's, the long frames were a third shorter; where they
## were written in code, the White Sky's, no shorter at all).
##
## Off unless the game is started with COVENANT_CENSUS=<folder> set (the
## playtest bot's runs, tools/shader_census.sh). Then every drawn thing is
## looked at as it joins the scene and again a little later, and the whole
## scene every SWEEP_EVERY frames, for materials with no file of their own;
## one of each kind is kept (kinds differ by what's switched on in them, not
## by their colours or numbers: those don't change the shader), its pictures
## swapped for a tiny stand-in, and the lot is written to
## <folder>/<process id>.res as the game goes and as it closes.
## tests/shader_census_merge.tscn puts every run's together into LIB.

const LIB := "res://assets/baked/code_shaders.res"
const SWEEP_EVERY := 90
const SAVE_EVERY := 900

static var _me: ShaderCensus = null
static var dir := ""
## kind -> Material (a light copy)
static var found := {}
static var _stand_in: PlaceholderTexture2D = null

var _frame := 0
var _late: Array = []    # [frame to look at, instance id]
var _dirty := false


static func start(tree: SceneTree) -> void:
	if _me != null and is_instance_valid(_me):
		return
	dir = OS.get_environment("COVENANT_CENSUS")
	if dir == "" or tree == null:
		return
	DirAccess.make_dir_recursive_absolute(dir)
	_me = ShaderCensus.new()
	_me.name = "ShaderCensus"
	_me.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child.call_deferred(_me)
	tree.node_added.connect(_me._on_node_added)


func _on_node_added(n: Node) -> void:
	if n is VisualInstance3D or n is CanvasItem or n is WorldEnvironment or n is Camera3D:
		_late.append([_frame + 1, n.get_instance_id()])
		_late.append([_frame + 12, n.get_instance_id()])


func _process(_delta: float) -> void:
	_frame += 1
	var keep: Array = []
	for e in _late:
		if int(e[0]) > _frame:
			keep.append(e)
			continue
		var o := instance_from_id(int(e[1]))
		if o != null and is_instance_valid(o) and o is Node:
			look(o as Node)
	_late = keep
	if _frame % SWEEP_EVERY == 0:
		sweep(get_tree().root)
	if _dirty and _frame % SAVE_EVERY == 0:
		save()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_EXIT_TREE:
		if is_inside_tree():
			sweep(get_tree().root)
		save()


## Everything under `root`, looked at.
static func sweep(root: Node) -> void:
	if root == null:
		return
	look(root)
	for c in root.get_children(true):
		sweep(c)


## Every material `n` draws with, taken if it's a new kind.
static func look(n: Node) -> void:
	if n is GeometryInstance3D:
		var g := n as GeometryInstance3D
		take(g.material_override)
		take(g.material_overlay)
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		for i in mi.get_surface_override_material_count():
			take(mi.get_surface_override_material(i))
		_mesh(mi.mesh)
	elif n is MultiMeshInstance3D:
		var mm := (n as MultiMeshInstance3D).multimesh
		if mm != null:
			_mesh(mm.mesh)
	elif n is GPUParticles3D:
		var p := n as GPUParticles3D
		take(p.process_material)
		for i in p.draw_passes:
			_mesh(p.get_draw_pass_mesh(i))
	elif n is CPUParticles3D:
		_mesh((n as CPUParticles3D).mesh)
	elif n is CSGPrimitive3D:
		take(n.get("material") as Material)
	elif n is FogVolume:
		take((n as FogVolume).material)
	elif n is CanvasItem:
		take((n as CanvasItem).material)
		if n is GPUParticles2D:
			take((n as GPUParticles2D).process_material)
	elif n is WorldEnvironment:
		_env((n as WorldEnvironment).environment)
	elif n is Camera3D:
		_env((n as Camera3D).environment)


static func _mesh(m: Mesh) -> void:
	if m == null:
		return
	for i in m.get_surface_count():
		take(m.surface_get_material(i))


static func _env(e: Environment) -> void:
	if e != null and e.sky != null:
		take(e.sky.sky_material)


## True for a material (or shader) that lives in one of the project's files:
## the export bakes those already.
static func _filed(r: Resource) -> bool:
	return r != null and r.resource_path != ""


## What kind `m` is: its class and everything in it that's a switch, a
## choice or a picture's being there (numbers, colours and which picture
## don't change its shader); a shader written as text by its text.
static func kind_of(m: Material) -> String:
	if m is ShaderMaterial:
		var sh := (m as ShaderMaterial).shader
		return "shader:" + (sh.code.sha256_text() if sh != null else "")
	var bits: Array = [m.get_class()]
	for p in m.get_property_list():
		if (int(p.usage) & PROPERTY_USAGE_STORAGE) == 0:
			continue
		var name := String(p.name)
		if name == "resource_local_to_scene" or name == "resource_name" or name == "render_priority" or name == "script" or name == "next_pass":
			continue
		match int(p.type):
			TYPE_BOOL, TYPE_INT:
				bits.append("%s=%s" % [name, str(m.get(name))])
			TYPE_OBJECT:
				var v = m.get(name)
				if v != null:
					bits.append("%s=%s" % [name, (v as Object).get_class()])
	return "|".join(PackedStringArray(bits))


## Takes `m` (and whatever it draws after itself) if it's made in code and a
## kind not yet found.
static func take(m: Material) -> void:
	if m == null:
		return
	if m.next_pass != null:
		take(m.next_pass)
	if _filed(m):
		return
	if m is ShaderMaterial:
		var sh := (m as ShaderMaterial).shader
		if sh == null or _filed(sh) or sh.code.strip_edges() == "":
			return
	var kind := kind_of(m)
	if found.has(kind):
		return
	var copy := light_copy(m)
	if copy == null:
		return
	found[kind] = copy
	if _me != null and is_instance_valid(_me):
		_me._dirty = true


## A copy of `m` fit to keep in a file: the same switches, its pictures
## swapped for a tiny stand-in (a material's own may be 4K, or drawn by the
## game as it runs), nothing after it.
static func light_copy(m: Material) -> Material:
	if m is ShaderMaterial:
		var sm := ShaderMaterial.new()
		var sh := Shader.new()
		sh.code = (m as ShaderMaterial).shader.code
		sm.shader = sh
		return sm
	var copy := m.duplicate() as Material
	if copy == null:
		return null
	copy.next_pass = null
	copy.resource_name = ""
	if _stand_in == null:
		_stand_in = PlaceholderTexture2D.new()
		_stand_in.size = Vector2(4, 4)
	for p in copy.get_property_list():
		if int(p.type) != TYPE_OBJECT or (int(p.usage) & PROPERTY_USAGE_STORAGE) == 0:
			continue
		var name := String(p.name)
		var v = copy.get(name)
		if v == null or not (v is Texture):
			continue
		# (a particle material's curves and colour ramps are a few numbers
		# each and are kept, each a copy of its own; any other picture is
		# swapped)
		if v is CurveTexture or v is CurveXYZTexture or v is GradientTexture1D:
			copy.set(name, (v as Resource).duplicate(true))
		elif v is Texture2D:
			copy.set(name, _stand_in)
		else:
			copy.set(name, null)
	return copy


## Writes what's been found to <dir>/<process id>.res.
static func save() -> void:
	if dir == "" or found.is_empty():
		return
	var lib := BakedShaders.new()
	var kinds: Array = found.keys()
	kinds.sort()
	for k in kinds:
		lib.materials.append(found[k])
	ResourceSaver.save(lib, dir.path_join("%d.res" % OS.get_process_id()))
	if _me != null and is_instance_valid(_me):
		_me._dirty = false
