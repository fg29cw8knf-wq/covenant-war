# Dumps bram_coat.glb's vertices, UVs and triangles to /tmp/coatuv/mesh.json
# for tools/coat_dry.py.
extends SceneTree
func _init() -> void:
	var ps: PackedScene = load("res://assets/models/characters/bram_coat.glb")
	var inst := ps.instantiate()
	var out := {"meshes": []}
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		var m: Mesh = (mi as MeshInstance3D).mesh
		for si in m.get_surface_count():
			var a := m.surface_get_arrays(si)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var uvs: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
			var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			var vl := []
			for v in vs: vl.append([v.x, v.y, v.z])
			var ul := []
			for u in uvs: ul.append([u.x, u.y])
			out.meshes.append({"name": String(mi.name), "v": vl, "uv": ul, "i": Array(idx)})
	var f := FileAccess.open("/tmp/coatuv/mesh.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	print("DUMPED ", out.meshes.size())
	quit()
