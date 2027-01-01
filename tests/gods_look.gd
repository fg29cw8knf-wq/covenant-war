extends Node
## The menu's Standing page drawn (29 December): the tree with a few of the gods
## chosen, the list and the people, on a phone's shape and a Mac's, and
## Pantheon's own check of its ties, and (1 January) four stories opened with
## LorePages' check of its pages. Ends "GODS LOOK: ok" or the problems.
##   xvfb-run -a -s "-screen 0 1600x900x24" godot --rendering-driver opengl3 --rendering-method gl_compatibility --path . res://tests/gods_look.tscn -- <out_dir>


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var a := OS.get_cmdline_user_args()
	var out := a[0] if a.size() > 0 else "/tmp/draw/gods"
	DirAccess.make_dir_recursive_absolute(out)
	Game.new_game("Rowan", "emberstorm")
	for f in ["arrived_ashford", "ash_marked", "ash_won_lantern", "met_bram", "met_corin", "met_tam", "met_tilly", "met_nell", "met_hob", "bram_deck", "beat_hunter", "arrived_solhaven"]:
		Game.flags[f] = true
	Game.shift_standing("solmaris", -2, "You refused him")
	Game.shift_standing("vexa", 1, "You kept her secret")
	Game.shift_standing("tilly", 2, "You danced with her")
	var probs: Array = Pantheon.problems() + LorePages.problems()
	var story := ["bram", "corin", "solmaris", "maud"]
	for f in ["corin_letter", "corin_sheet", "corin_truth", "corin_ice", "nell_bram_night", "first_deck", "ash_tilly"]:
		Game.flags[f] = true
	for shape in [["mac", Vector2i(1280, 800), 1.0], ["phone", Vector2i(1300, 598), 1.15]]:
		get_window().size = shape[1]
		Game.settings["ui_scale"] = shape[2]
		SafeArea.refresh()
		var layer := CanvasLayer.new()
		add_child(layer)
		var bg := ColorRect.new()
		bg.color = Color(0.03, 0.03, 0.06)
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		layer.add_child(bg)
		var menu := PauseMenu.new()
		layer.add_child(menu)
		await _wait(3)
		menu.open("standing")
		await _wait(6)
		var g: GodsPage = null
		for x in menu.find_children("*", "GodsPage", true, false):
			g = x
		if g == null:
			g = _find(menu)
		for v in ["tree", "gods", "people"]:
			g.show_view(v)
			for who in (["solmaris", "vexa", "maerith"] if v == "tree" else [""]):
				if who != "":
					g.choose(who)
				await _wait(6)
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/%s_%s_%s.png" % [out, shape[0], v, who])
		# (1 January: somebody's story, a person's and a god's, and a row's mark for it)
		for who in story:
			g.show_story(who)
			await _wait(6)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_story_%s.png" % [out, shape[0], who])
			if g.view != "story" or GodsPage.story_of != who:
				probs.append("%s's story didn't open" % who)
		get_tree().paused = false
		layer.queue_free()
		await _wait(2)
	print("GODS LOOK: ", "ok" if probs.is_empty() else "%d problems" % probs.size())
	for p in probs:
		print("  ", p)
	get_tree().quit()


func _find(n: Node) -> GodsPage:
	if n is GodsPage:
		return n
	for c in n.get_children():
		var r := _find(c)
		if r != null:
			return r
	return null


func _wait(n: int) -> void:
	for k in n:
		await get_tree().process_frame
