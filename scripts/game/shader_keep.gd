class_name ShaderKeep
extends Node
## Keeps one material of every kind a duel or the White Sky has drawn, for
## as long as the game runs, so a shader that's been built stays built.
##
## (22 December, Gary, from his Mac, the 21 December build: "Brams battle
## still running slow and glitches", after five weeks of drawing things
## ahead. tests/shader_watch.gd found why the drawing ahead didn't hold.
## Godot shares one shader between all the built-in materials set alike
## (StandardMaterial3D, a particle material), and lets that shader and
## everything built for it go the moment the last material set that way is
## freed. This game makes nearly all its materials in code as they're
## wanted: a strike's sparks make theirs, play for a second and are freed,
## and their shader is freed with them; the next strike builds it again.
## The warm-up pits had the same fault: each drew its things once under the
## floor and was freed, and what it had built went with it unless something
## else alive happened to be set the same way. In Bram's duel the same
## sparks' shader was built eleven times, and the Unspent Hour's glowing
## copy of its glass every 3.7 seconds for as long as it stood.)
##
## While a scene is in its care (scope), each drawn thing that joins it is
## looked at a frame later and again a little after, and for every built-in
## material on it of a kind not yet kept, a light copy is kept (its switches
## the same, its pictures swapped for a tiny stand-in: ShaderCensus's, the
## same copy the builds bake from). A copy alive is enough: Godot keeps the
## shader. Kept until the game closes; a few dozen kinds, a few numbers each.
##
## A shader written as text (ShaderMaterial) isn't kept here: it lives as
## long as its Shader does, and the code holds those in statics (the two
## that didn't, a shaft of light's and the Hour's sand, do now).
##   ShaderKeep.scope(world)     # the duel's world, the snow's set
## `on` false: as it was (the tests' before).

static var on := true
## kind (ShaderCensus.kind_of) -> Material (a light copy)
static var kept := {}
static var _me: ShaderKeep = null
static var _roots := {}   # instance id of a scene in its care -> true

var _frame := 0
var _late: Array = []     # [frame to look at, instance id]
const LATER := 8          # (a material set, or switched, a moment after it joined)


## Takes `root` and everything that joins it from now on into its care.
static func scope(root: Node) -> void:
	if not on or root == null:
		return
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	if _me == null or not is_instance_valid(_me):
		_me = ShaderKeep.new()
		_me.name = "ShaderKeep"
		_me.process_mode = Node.PROCESS_MODE_ALWAYS
		tree.root.add_child.call_deferred(_me)
		tree.node_added.connect(_me._on_node_added)
	_roots[root.get_instance_id()] = true
	sweep(root)


## True when `n` is in a scene in its care.
static func _in_care(n: Node) -> bool:
	var up := n
	var steps := 0
	while up != null and steps < 40:
		if _roots.has(up.get_instance_id()):
			return true
		up = up.get_parent()
		steps += 1
	return false


func _on_node_added(n: Node) -> void:
	if not on or _roots.is_empty() or not (n is VisualInstance3D):
		return
	if not _in_care(n):
		return
	var id := n.get_instance_id()
	_late.append([_frame + 1, id])
	_late.append([_frame + LATER, id])


func _process(_delta: float) -> void:
	_frame += 1
	if _late.is_empty():
		return
	var keep: Array = []
	for e in _late:
		if int(e[0]) > _frame:
			keep.append(e)
			continue
		var o := instance_from_id(int(e[1]))
		if o != null and is_instance_valid(o) and o is Node:
			look(o as Node)
	_late = keep
	# (scenes that have gone)
	if _frame % 600 == 0:
		for id in _roots.keys():
			var r := instance_from_id(int(id))
			if r == null or not is_instance_valid(r):
				_roots.erase(id)


## Everything under `root`, looked at now.
static func sweep(root: Node) -> void:
	if not on or root == null:
		return
	look(root)
	for c in root.get_children(true):
		sweep(c)


## Every material `n` draws with.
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


static func _mesh(m: Mesh) -> void:
	if m == null:
		return
	for i in m.get_surface_count():
		take(m.surface_get_material(i))


## Keeps a copy of `m` (and of what it draws after itself) if it's a
## built-in material of a kind not kept yet.
static func take(m: Material) -> void:
	if not on or m == null:
		return
	if m.next_pass != null:
		take(m.next_pass)
	if not (m is BaseMaterial3D or m is ParticleProcessMaterial):
		return
	var kind := ShaderCensus.kind_of(m)
	if kept.has(kind):
		return
	var copy := ShaderCensus.light_copy(m)
	if copy != null:
		kept[kind] = copy


## True when a material set as `m` is has a copy kept (the tests').
static func has(m: Material) -> bool:
	return m != null and kept.has(ShaderCensus.kind_of(m))
