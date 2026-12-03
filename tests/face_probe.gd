extends Node
## The hero's face and hair read off his mesh in the mouth's frame (the frame
## jaw.gdshaderinc's sweat, lids and jaw work in: Figure3D._set_jaw), as he
## stands: each vertex near the head, where it is, which way it faces, and
## its colour in the atlas, written to a CSV for tools to fit things to (3
## December, night: the forehead under the wet hair, the path a drop of
## sweat runs down).
##   VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a godot --rendering-driver vulkan \
##       --rendering-method forward_plus --path . res://tests/face_probe.tscn -- <out.csv> [model]

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := String(args[0]) if args.size() > 0 else "/tmp/face_probe.csv"
	var nm := String(args[1]) if args.size() > 1 else "player_a"
	var f := Figure3D.new().setup(nm) as Figure3D
	add_child(f)
	for i in 6:
		await get_tree().process_frame
	f.sweat(0.0)   # (its own materials, and the lips' place)
	var skel := f._skel
	var hb := skel.find_bone("Head")
	var head := skel.global_transform * skel.get_bone_global_pose(hb)
	var at := Transform3D(head.basis.orthonormalized(), head * f._jaw_lips)
	var size := f._mouth_size()
	var to_h := Transform3D(Basis().scaled(Vector3.ONE / size), Vector3.ZERO) * at.affine_inverse()
	var poses := []
	for b in skel.get_bone_count():
		poses.append(skel.global_transform * skel.get_bone_global_pose(b))
	var fl := FileAccess.open(out, FileAccess.WRITE)
	fl.store_line("mesh,surf,vi,hx,hy,hz,nx,ny,nz,r,g,b,u,v,head_w")
	var imgs := {}
	var n := 0
	for mi: MeshInstance3D in f.model.find_children("*", "MeshInstance3D", true, false):
		var mesh := mi.mesh
		var skin := mi.skin
		if mesh == null or skin == null:
			continue
		var bb_of := []
		for i in skin.get_bind_count():
			var bb := skin.get_bind_bone(i)
			if bb < 0:
				bb = skel.find_bone(skin.get_bind_name(i))
			bb_of.append(bb)
		for s in mesh.get_surface_count():
			var mat := mi.get_active_material(s)
			var tex: Texture2D = null
			if mat is ShaderMaterial:
				tex = (mat as ShaderMaterial).get_shader_parameter("albedo_tex")
			elif mat is StandardMaterial3D:
				tex = (mat as StandardMaterial3D).albedo_texture
			print("face_probe: ", mi.name, " surface ", s, " ", mat.get_class() if mat else "none", " ", tex.resource_path if tex else "-",
				" transp ", (mat as StandardMaterial3D).transparency if mat is StandardMaterial3D else -1)
			var img: Image = null
			if tex != null:
				var p := tex.resource_path
				if not imgs.has(p):
					var im := Image.load_from_file(p) if p.ends_with(".png") else null
					if im == null:
						im = tex.get_image()
						if im != null and im.is_compressed():
							im.decompress()
					imgs[p] = im
				img = imgs[p]
			var arr := mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var ns: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
			var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
			var bo = arr[Mesh.ARRAY_BONES]
			var we = arr[Mesh.ARRAY_WEIGHTS]
			if bo == null or we == null:
				continue
			var per := (bo.size() / vs.size()) as int
			print("face_probe: vertices ", vs.size(), " bones per ", per)
			for vi in vs.size():
				var p := Vector3.ZERO
				var nn := Vector3.ZERO
				var hw := 0.0
				var tw := 0.0
				for j in per:
					var w: float = we[vi * per + j]
					if w <= 0.0:
						continue
					var bb: int = bb_of[bo[vi * per + j]]
					if bb < 0:
						continue
					var xf: Transform3D = (poses[bb] as Transform3D) * skin.get_bind_pose(bo[vi * per + j])
					p += (xf * vs[vi]) * w
					nn += (xf.basis * ns[vi]) * w
					tw += w
					if skel.get_bone_name(bb).begins_with("Head"):
						hw += w
				if tw <= 0.0:
					continue
				var h := to_h * (p / tw)
				if h.length() > 0.4:
					continue
				var hn := (to_h.basis * nn).normalized()
				var c := Color(0, 0, 0)
				if img != null and uvs.size() > vi:
					var uv := uvs[vi]
					var x := clampi(int(fposmod(uv.x, 1.0) * img.get_width()), 0, img.get_width() - 1)
					var y := clampi(int(fposmod(uv.y, 1.0) * img.get_height()), 0, img.get_height() - 1)
					c = img.get_pixel(x, y)
				fl.store_line("%s,%d,%d,%.5f,%.5f,%.5f,%.3f,%.3f,%.3f,%.4f,%.4f,%.4f,%.5f,%.5f,%.2f" % [mi.name, s, vi, h.x, h.y, h.z, hn.x, hn.y, hn.z, c.r, c.g, c.b, uvs[vi].x if uvs.size() > vi else 0.0, uvs[vi].y if uvs.size() > vi else 0.0, hw / tw])
				n += 1
	fl.close()
	print("face_probe: ", n, " points to ", out)
	get_tree().quit()
