extends Node
## Every script of the game loaded, with the autoloads there (a `--script` run has
## none, so a script that names Game can't be checked that way): a slip in one is
## said here in seconds, not found an hour into a play-through.
##   godot --headless res://tests/compile_check.tscn [-- <folder under res://scripts> ...]
## Ends "COMPILE CHECK: ok (<n> scripts)" or names each that wouldn't load.


func _ready() -> void:
	var roots: Array = Array(OS.get_cmdline_user_args())
	if roots.is_empty():
		roots = ["scripts"]
	var bad: Array = []
	var n := 0
	for r: String in roots:
		for f in _scripts("res://" + r.trim_prefix("res://")):
			n += 1
			var s = ResourceLoader.load(f, "", ResourceLoader.CACHE_MODE_IGNORE)
			if s == null or not (s is GDScript) or not (s as GDScript).can_instantiate():
				bad.append(f)
	for f in bad:
		print("COMPILE CHECK: won't load: ", f)
	print("COMPILE CHECK: %s (%d scripts)" % ["ok" if bad.is_empty() else "%d FAILED" % bad.size(), n])
	get_tree().quit(0 if bad.is_empty() else 1)


func _scripts(dir: String) -> Array:
	var out: Array = []
	var d := DirAccess.open(dir)
	if d == null:
		return out
	for f in d.get_files():
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for sub in d.get_directories():
		out.append_array(_scripts(dir.path_join(sub)))
	return out
