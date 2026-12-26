extends Node
## Stills of the attic opening as it plays (the dream, the sleeper, the
## get-up), one every `every` seconds of game time, for looking at.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 960x540 --fixed-fps 10 \
##       res://tests/attic_peek.tscn -- <out_dir> [seconds=18] [every=0.5] [tap] [woken | fromwaking] [stage=taproom]
## `tap` (8 November): every line and caption is tapped on as soon as it
## waits, as tests/bed_probe.gd does, so the stills are of the rise and not
## of Morrowen's line held for its recording.

var out := "/tmp/attic"
var secs := 18.0
var every := 0.5
var tap := false


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	for a in args.slice(1):
		if String(a).begins_with("seconds="):
			secs = float(String(a).substr(8))
		elif String(a).begins_with("every="):
			every = float(String(a).substr(6))
		elif String(a) == "tap":
			tap = true
		elif String(a) == "woken":
			# (2 December, evening) woken on the mark as after the memory, the
			# memory itself not played
			AshfordP1.test_memory = true
			AshfordP1.test_no_snow = true
	DirAccess.make_dir_recursive_absolute(out)
	Game.new_game("Sprout", "")
	# (26 December) `fromwaking`: New Game from the waking, the tester's start
	# (AshfordP1.FROM_WAKING): the child's mark coming up lit on the black,
	# the caption under it, and the attic's first picture
	if "fromwaking" in args:
		AshfordP1.test_memory = true
		Game.set_flag(AshfordP1.FROM_WAKING)
	Game.settings["first_steps"] = 0
	# (26 December) `stage=taproom` (or street, green): the morning picked up
	# there, as a game closed part-way is (AshfordP1.STAGES)
	for a in args.slice(1):
		if String(a).begins_with("stage="):
			Game.set_flag("p1_stage", String(a).substr(6))
	var world := World.new().setup("ashford", "green")
	add_child(world)
	var t := 0.0
	var n := 0
	var ov := Cine.overlay(world)
	while t < secs:
		var left := every
		while left > 0.0001:
			var step := minf(left, 0.1)
			await get_tree().create_timer(step).timeout
			left -= step
			if tap and ov._waiting:
				ov._next.emit()
		t += every
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/attic_%05.1f.png" % [out, t])
		n += 1
	print("ATTIC PEEK: %d stills in %s" % [n, out])
	get_tree().quit()
