extends Node3D
## The storm's flakes turned back and turned again (WhiteSky._snow_turns,
## the critic's 21), drawn on black and measured: run it drawn,
##   godot --path . --fixed-fps 30 res://tests/snow_turn_probe.tscn -- <dir>
## It makes the walk's storm about a still camera, lets it settle, and then
## pulls it as _snow_turns does (the same two functions), keeping every
## frame: "snow_NN.png", a thirtieth of a second apart. The pull begins at
## frame 30. tools: compare the flakes' drift frame to frame (they go down
## and left; turned, up and right; and then as before).
var _dir := "/tmp/snow_turn"
var _n := 0
var _storm := {}
var _sets: Array = []
var _flip := 0.25
var _t := 0.0
var _phase := 0
var _pull := true

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_dir = args[0]
	DirAccess.make_dir_recursive_absolute(_dir)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color.BLACK
	add_child(env)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.6, 6)
	cam.fov = 50.0
	add_child(cam)
	cam.look_at(Vector3(0, 1.6, 0))
	cam.current = true
	_storm = ShardSet.storm(self, 1)
	ShardSet.place_storm(_storm, cam.global_position, Vector3(0, 0, -1), 0.0)
	# ("only=<fall|near|blown|mist>": that set alone drawn; "nopull": left to blow)
	for a in args:
		if String(a).begins_with("only="):
			for key in _storm:
				(_storm[key] as Node3D).visible = String(key) == String(a).substr(5)
		if String(a) == "nopull":
			_pull = false
	for key in _storm:
		var p := _storm[key] as GPUParticles3D
		var pm := p.process_material as ParticleProcessMaterial
		print("SNOW TURN: %s: speed %s to %s along %s, gravity %s, speed_scale %s, fixed_fps %d, local %s, life %s, turbulence %s" % [key, pm.initial_velocity_min, pm.initial_velocity_max, pm.direction, pm.gravity, p.speed_scale, p.fixed_fps, p.local_coords, p.lifetime, pm.turbulence_enabled])
	var got: Array = WhiteSky.storm_turn_sets(_storm)
	_sets = got[0]
	_flip = got[1]
	print("SNOW TURN: %d sets, a turn takes %.2f s" % [_sets.size(), _flip])
	_run()


func _run() -> void:
	# (settle: the storm fills by itself, preprocess; a second to be sure)
	for i in 30:
		await RenderingServer.frame_post_draw
	for i in 75:
		if i == 30 and _pull:
			for e: Array in _sets:
				(e[0] as GPUParticles3D).emitting = false
			WhiteSky.storm_pull(_sets, 1.0, _flip)
			var tw := create_tween()
			tw.tween_interval(_flip)
			tw.tween_callback(func() -> void: WhiteSky.storm_pull(_sets, 0.0, _flip))
			tw.tween_interval(maxf(0.05, WhiteSky.SNOW_TURN - _flip))
			tw.tween_callback(func() -> void: WhiteSky.storm_pull(_sets, -1.0, _flip))
			tw.tween_interval(_flip)
			tw.tween_callback(func() -> void:
				WhiteSky.storm_pull(_sets, 0.0, _flip)
				for e: Array in _sets:
					(e[0] as GPUParticles3D).emitting = true)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(_dir.path_join("snow_%02d.png" % i))
	print("SNOW TURN: frames kept in ", _dir)
	get_tree().quit()
