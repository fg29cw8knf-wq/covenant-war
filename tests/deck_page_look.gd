extends Node
## The Deck page with a full deck of sixty, each of the four, at a phone's shape
## and with the card a tap opens (30 December).
##   xvfb-run ... res://tests/deck_page_look.tscn -- <folder>
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var out: String = OS.get_cmdline_user_args()[0]
	for d in DuelCards.DECKS:
		Game.new_game("Sprout", d)
		Game.area = "solhaven"
		for f in ["bram_deck", "beat_hunter", "met_bram"]:
			Game.flags[f] = true
		var pm := PauseMenu.new()
		add_child(pm)
		await get_tree().process_frame
		pm.open("deck")
		for i in 40:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, d])
		print("deck page: ", d, " ", Game.v2.deck.size(), " ", DuelCards.deck_problems(Game.v2.deck))
		get_tree().paused = false
		pm.queue_free()
		await get_tree().process_frame
	get_tree().quit()
