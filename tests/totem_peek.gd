extends Node
## Stills of chosen Totems standing on the 3D field, still (both sides wait
## for a tap, so nothing moves), from the duel's own camera and from close
## up: for checking a new creature model (27 October: Gary's new Brookfin).
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 \
##       res://tests/totem_peek.tscn -- <out_dir> <your ids, comma-separated> <their ids> [arena] [strike]
## strike (12 November): your middle Totem plays its attack clip, a still
## every fifth of a second through it (the Glyph Warden's markings flare);
## strike_theirs: theirs, which faces the camera. move:<i> (30 November):
## its move i's own clip, when DuelField3D.MOVE_CLIPS gives it one.
## where (29 November, Gary: "Middle card in the duel is up in the air"):
## prints where each model stands against its slot (its origin, the middle
## of what's drawn of it, its lowest and highest points: a model whose file
## has turned nodes over its skeleton is lifted by half its length, the
## Infernal Warg's 1.4 m until tools/glb_flatten_rig.py); `parts` lists
## each of its meshes too.

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0] if a.size() > 0 else "user://"
	var mine: PackedStringArray = (a[1] if a.size() > 1 else "brookfin").split(",")
	var theirs: PackedStringArray = (a[2] if a.size() > 2 else "brookfin").split(",")
	var arena: String = a[3] if a.size() > 3 else "ashford"
	get_tree().root.theme = UITheme.make()
	var ds := DuelScreen.new().configure({"decks": ["tidegrove", "tidegrove"], "names": ["You", "Rival"],
		"profiles": [Lore.new_profile("You", "", 4), Lore.new_profile("Rival", "", 4)], "arena": arena,
		"ai": [false, false], "seed": 3, "speed": 1.0, "first": 0, "no_arena_events": true})
	add_child(ds)
	var t := 0.0
	while (ds.game == null or ds.game.turn < 1 or ds.mode != "main") and t < 40.0:
		await get_tree().create_timer(0.2).timeout
		t += 0.2
		if ds.banner_waiting:
			ds.tap_banner()
	var g := ds.game
	var uid := 9500
	for side in 2:
		var ids: PackedStringArray = mine if side == 0 else theirs
		g.players[side].slots = [null, null, null]
		for s in mini(3, ids.size()):
			if ids[s] == "" or ids[s] == "-":
				continue
			uid += 1
			g.players[side].slots[s] = g._new_totem(DuelCard.new(uid, ids[s], side), side, s, 0)
	g.players[0].hand.clear()
	ds._refresh()
	await get_tree().create_timer(2.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/peek_field.png")
	if "where" in a and ds.field != null:
		# (29 November) where each model stands against its slot: its own
		# origin, the middle of what's drawn of it, and its lowest point
		for side in 2:
			for i in 3:
				var sl = ds.field.slots[side][i]
				if sl == null or sl.model == null:
					continue
				var mdl: Node3D = sl.model
				var box := DuelField3D._merged_aabb(mdl)
				var gb: AABB = mdl.global_transform * box
				print("WHERE side %d slot %d %s: slot %s model %s drawn middle %s lowest %.3f highest %.3f" % [side, i, sl.card_id,
					str(ds.field.foot_world(side, i)), str(mdl.global_position), str(gb.get_center()), gb.position.y, gb.end.y])
				if "parts" in a:
					for mi in mdl.find_children("*", "MeshInstance3D", true, false):
						print("    part ", (mi as Node).get_path(), " aabb ", (mi as MeshInstance3D).get_aabb(), " at ", (mi as Node3D).global_position, " scale ", (mi as Node3D).global_transform.basis.get_scale())
	# closer: the camera leans in on their side, then on yours
	if ds.field != null:
		for side in [1, 0]:
			ds.field.cam_focus(ds.field.foot_world(side, 1), 1.0, 0.3)
			await get_tree().create_timer(1.2).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(out + "/peek_close_%s.png" % ("theirs" if side == 1 else "yours"))
	if ds.field != null and ("strike" in a or "strike_theirs" in a):
		var side := 1 if "strike_theirs" in a else 0
		# (the moving camera off and the screen's plates hidden, so the
		# striker fills the still from in front of it)
		ds.field.roam_on = false
		ds.stage.visible = false
		var foot: Vector3 = ds.field.foot_world(side, 1)
		var h: float = ds.field.slots[side][1].creature_h
		var toward := Vector3(0, 0, 1) if side == 1 else Vector3(0, 0, -1)
		ds.field.cam_shot(foot + toward * 3.2 + Vector3(0.6, h + 0.9, 0), foot + Vector3(0, h * 0.5, 0), 0.0, 55.0, true)
		await get_tree().create_timer(1.2).timeout
		# (30 November) `move:<i>`: its move i's own clip when it has one
		# (DuelField3D.MOVE_CLIPS: the Dreamfox's bite and sleep spell)
		var own := ""
		var tag := ""
		for arg in a:
			if String(arg).begins_with("move:"):
				var mi := int(String(arg).substr(5))
				var cid: String = ds.field.slots[side][1].card_id
				var mvs: Array = DuelCards.CARDS.get(cid, {}).get("moves", [])
				if mi < mvs.size():
					own = DuelField3D.move_clip(cid, String(mvs[mi].get("name", "")))
					tag = "m%d_" % mi
					print("TOTEM PEEK: %s's move %d, %s: clip %s" % [cid, mi, String(mvs[mi].get("name", "")), own if own != "" else "attack"])
		var secs := ds.field.play_clip(side, 1, "attack", 1.0, own)
		var n := 0
		while n * 0.2 <= secs + 0.6:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(out + "/peek_strike_%s%02d.png" % [tag, n])
			await get_tree().create_timer(0.2).timeout
			n += 1
	print("TOTEM PEEK: saved")
	get_tree().quit()
