extends Node3D
## Prints, for a model standing with its arms drawn in, each point of each
## hand against its measured body and thighs (BodyClear): how far out it is,
## how far out the body reaches there, in each frame.
##   godot --headless --fixed-fps 30 --path . res://tests/clear_debug.tscn -- <model> [walk]

const BodyClear := preload("res://scripts/world/body_clear.gd")


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var m: String = a[0] if a.size() > 0 else "tam"
	var walk := a.has("walk")
	Figure3D.hand_clear = not a.has("noclear")
	var f := Figure3D.make(m, m) as Figure3D
	add_child(f)
	f.snap_face(Vector3.FORWARD)
	if walk:
		f.walking = true
		f.pace = 1.4
	var n := 40
	for x in a:
		if String(x).begins_with("frames="):
			n = int(String(x).substr(7))
	for i in n:
		Figure3D.clear_log = i == n - 1
		await get_tree().process_frame
		if walk:
			f.position.z -= 1.4 / 30.0
	get_tree().quit()
