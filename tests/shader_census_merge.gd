extends Node
## Puts every census run's materials together into the file the builds bake
## from (ShaderCensus, BakedShaders; tools/shader_census.sh).
##
##   godot --headless --path . res://tests/shader_census_merge.tscn -- <folder> [keep] [check]
##
## <folder>: where the runs wrote their <process id>.res files. Kinds already
## in the file are kept unless "fresh" is given (a census that didn't reach a
## part of the game mustn't drop what an earlier one found there). "check":
## writes nothing, and fails if the runs found a kind the file hasn't got.
## Prints how many of each class there are.


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.is_empty():
		print("shader_census_merge: which folder?")
		get_tree().quit(2)
		return
	var dir := String(a[0])
	var fresh := a.has("fresh")
	var check := a.has("check")
	var all := {}
	var had := 0
	if not fresh and ResourceLoader.exists(ShaderCensus.LIB):
		var lib := ResourceLoader.load(ShaderCensus.LIB, "", ResourceLoader.CACHE_MODE_IGNORE) as BakedShaders
		if lib != null:
			for m in lib.materials:
				if m != null:
					all[ShaderCensus.kind_of(m)] = m
			had = all.size()
	var runs := 0
	var missing: Array = []
	var d := DirAccess.open(dir)
	if d != null:
		for f in d.get_files():
			if not f.ends_with(".res"):
				continue
			var lib := ResourceLoader.load(dir.path_join(f), "", ResourceLoader.CACHE_MODE_IGNORE) as BakedShaders
			if lib == null:
				continue
			runs += 1
			for m in lib.materials:
				if m == null:
					continue
				var k := ShaderCensus.kind_of(m)
				if not all.has(k):
					all[k] = m
					missing.append(k)
	var by := {}
	for k in all:
		var c := (all[k] as Material).get_class()
		if all[k] is ShaderMaterial:
			var code := ((all[k] as ShaderMaterial).shader.code as String)
			var m := RegEx.create_from_string("shader_type\\s+(\\w+)").search(code)
			c = "a shader written in code (%s)" % (m.get_string(1) if m != null else "?")
		by[c] = int(by.get(c, 0)) + 1
	var names: Array = by.keys()
	names.sort()
	for n in names:
		print("  %4d  %s" % [by[n], n])
	print("shader_census_merge: %d kinds from %d runs (%d were in the file, %d new)" % [all.size(), runs, had, missing.size()])
	if check:
		for k in missing:
			print("  not in the file: ", String(k).left(160))
		print("shader_census_merge: %s" % ("PASS" if missing.is_empty() else "%d kinds are not in %s: run tools/shader_census.sh" % [missing.size(), ShaderCensus.LIB]))
		get_tree().quit(0 if missing.is_empty() else 1)
		return
	var out := BakedShaders.new()
	var kinds: Array = all.keys()
	kinds.sort()
	for k in kinds:
		out.materials.append(all[k])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ShaderCensus.LIB.get_base_dir()))
	var err := ResourceSaver.save(out, ShaderCensus.LIB, ResourceSaver.FLAG_COMPRESS)
	print("shader_census_merge: %s written (%s)" % [ShaderCensus.LIB, "ok" if err == OK else "error %d" % err])
	get_tree().quit(0 if err == OK else 1)
