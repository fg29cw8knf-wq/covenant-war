extends Node
## A story duel's rule as the player reads it: the banner that waits for a tap, and
## Dask's hounds said over the field as they build (30 December).
##   xvfb-run ... res://tests/rule_banner_look.tscn -- <folder> [dask,aldric]
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0]
	for d in (String(a[1]) if a.size() > 1 else "dask,aldric").split(","):
		Game.new_game("Sprout", "tidegrove")
		Game.area = "thornwood" if d == "dask" else "solhaven"
		var spec: Dictionary = Prologue.road_duel_spec() if d == "dask" else load("res://scripts/world/solhaven/duels.gd").aldric_spec()
		spec.erase("tutorial")   # (Bram's word on stakes would sit over the hounds' warning here)
		var ds := DuelScreen.new()
		ds.spec = spec
		add_child(ds)
		var seen := 0
		for i in 1500:
			await get_tree().process_frame
			if ds.banner_waiting:
				seen += 1
				if seen == 25:
					await _shot(out, d + "_banner")
					ds.tap_banner()
					break
		for i in 90:
			await get_tree().process_frame
		if d == "dask":
			for t in [13, 17]:
				ds.game.turn = t
				ds.game._run_turn()
				for i in 22:
					await get_tree().process_frame
				await _shot(out, "dask_hounds_%d" % t)
				for i in 60:
					await get_tree().process_frame
		print("rule banner: ", d, " seen ", seen, " hands ", ds.game.players[0].hand.size(), " and ", ds.game.players[1].hand.size())
		ds.queue_free()
		await get_tree().process_frame
	get_tree().quit()


func _shot(out: String, n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
