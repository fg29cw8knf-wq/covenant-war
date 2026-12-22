extends Node3D
## The stairs between the attic and the taproom, drawn without the village
## (22 December, Gary: "Stairs down from attic don't look right"): the attic
## with its hatch, from where the walk to it is seen, and the taproom's
## flight along its south wall, from the table, the door and its foot.
##   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 1280x720x24" \
##       godot --rendering-driver vulkan --resolution 960x540 --path . res://tests/stairs_peek.tscn -- <dir> [old] [attic|eve]
## `old`: as they were (InnRooms.stairs_old), for a before.

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out := String(a[0]) if a.size() > 0 else "/tmp/stairs"
	DirAccess.make_dir_recursive_absolute(out)
	var old := a.has("old")
	InnRooms.stairs_old = old
	Game.new_game("Sprout", "")
	var v := AshfordVillage.new()
	v.spread = true   # (in the tree, but nothing of the village built)
	add_child(v)
	v.make_materials()
	var env := WorldEnvironment.new()
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color(0.05, 0.05, 0.07)
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color(0.75, 0.66, 0.55)
	en.ambient_light_energy = 0.4
	en.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = en
	add_child(env)
	var cam := Camera3D.new()
	cam.fov = 50
	add_child(cam)
	cam.current = true
	var tag := "_before" if old else ""
	if not a.has("eve"):
		var at: Dictionary = InnRooms.attic(v)
		var root: Node3D = at.root
		var me := Figure3D.make("player")
		root.add_child(me)
		me.position = Vector3(1.35, 0, 0.75)
		if me is Figure3D:
			(me as Figure3D).snap_face(Vector3(0.7, 0, 0.6))
		for k in 20:
			await get_tree().process_frame
		var views := {
			# (the walk's own camera after the mirror, from the east end; from
			# the room's middle; from the bed)
			"attic_walk": [Vector3(2.72, 1.66, -0.9), Vector3(1.6, 0.6, 1.3), 55.0],
			"attic_room": [Vector3(-0.6, 1.62, 0.6), Vector3(2.0, 0.3, 1.35), 50.0],
			"attic_bed": [Vector3(-0.9, 1.5, -1.2), Vector3(2.0, 0.4, 1.35), 45.0],
		}
		if a.has("down"):
			# (the walk down it, AshfordP1._down_the_stairs: its own picture,
			# him at the head of the flight, part way and where the black comes)
			views = {}
			for st in [["down_0_head", 0.0], ["down_1", 1.5], ["down_2", 2.6], ["down_3_black", InnRooms.STAIR_WALKED]]:
				var along: float = float(st[1]) * InnRooms.STAIR_RUN
				me.position = InnRooms.STAIR_HEAD + Vector3((InnRooms.STAIR_HOLE.position.x - InnRooms.STAIR_HEAD.x) * minf(1.0, float(st[1])) + along, -InnRooms.stair_drop(along), 0.0)
				if me is Figure3D:
					(me as Figure3D).snap_face(Vector3(1, 0, 0))
					(me as Figure3D).walking = float(st[1]) > 0.0
					(me as Figure3D).pace = AshfordP1.DOWN_PACE
				for k in 5:
					await get_tree().process_frame
				cam.global_position = root.to_global(AshfordP1.DOWN_CAM)
				cam.look_at(root.to_global(AshfordP1.DOWN_LOOK), Vector3.UP)
				cam.fov = AshfordP1.DOWN_LENS
				for f in 4:
					await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/%s%s.png" % [out, st[0], tag])
				print("STAIRS PEEK: ", st[0])
		if a.has("look"):
			# (the look round the attic, AshfordP1.look_round: its first and
			# last pictures and the bed's, him stood at the glass and turned)
			me.position = Vector3(2.16, 0, 0.55)
			if me is Figure3D:
				(me as Figure3D).snap_face(Vector3(-1.2, 0, 0.1) - Vector3(2.16, 0, 0.55))
			for k in 6:
				await get_tree().process_frame
			views = {
				"look_a": [AshfordP1.LOOK_CAM[0], AshfordP1.LOOK_AT[0], AshfordP1.LOOK_LENS],
				"look_mid": [AshfordP1.LOOK_CAM[0].lerp(AshfordP1.LOOK_CAM[1], 0.5), AshfordP1.LOOK_AT[0].lerp(AshfordP1.LOOK_AT[1], 0.5), AshfordP1.LOOK_LENS],
				"look_b": [AshfordP1.LOOK_CAM[1], AshfordP1.LOOK_AT[1], AshfordP1.LOOK_LENS],
				"look_bed": [AshfordP1.LOOK_BED[0], AshfordP1.LOOK_BED[1], AshfordP1.LOOK_BED_LENS],
			}
		for k in views:
			cam.global_position = root.to_global(views[k][0])
			cam.look_at(root.to_global(views[k][1]), Vector3.UP)
			cam.fov = views[k][2]
			for f in 4:
				await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s%s.png" % [out, k, tag])
			print("STAIRS PEEK: ", k)
		root.visible = false
	if not a.has("attic"):
		var e: Dictionary = InnRooms.eve(v)
		var root2: Node3D = e.root
		var me2 := Figure3D.make("player")
		root2.add_child(me2)
		me2.global_position = e.stairs_foot
		if me2 is Figure3D:
			(me2 as Figure3D).snap_face(Vector3(0.3, 0, -1))
		for k in 20:
			await get_tree().process_frame
		var views2 := {
			"eve_table": [Vector3(1.6, 1.7, -0.6), Vector3(-1.6, 1.3, 3.0), 50.0],
			"eve_door": [Vector3(2.2, 1.65, -2.6), Vector3(-1.2, 1.2, 3.0), 50.0],
			"eve_foot": [Vector3(1.4, 1.5, 2.2), Vector3(-2.0, 1.6, 3.0), 55.0],
			"eve_bar": [Vector3(-2.6, 1.7, -0.4), Vector3(-1.2, 1.2, 3.0), 55.0],
		}
		for k in views2:
			cam.global_position = root2.to_global(views2[k][0])
			cam.look_at(root2.to_global(views2[k][1]), Vector3.UP)
			cam.fov = views2[k][2]
			for f in 4:
				await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s%s.png" % [out, k, tag])
			print("STAIRS PEEK: ", k)
	print("STAIRS PEEK: done")
	get_tree().quit()
