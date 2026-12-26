extends Node
## One screenshot of the title screen after it has settled.
##   ... res://tests/title_shot.tscn -- <dir> [seen | fresh] [save]
## (26 December) `seen`: as on a device that has seen the snow through, where
## New Game opens on the waking and "New Game from the snow" is down in the
## corner (Game.new_game_at_waking); `fresh`: as on one that never has;
## `save`: with a game to continue (the column at its tallest).
func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "user://"
	if "seen" in OS.get_cmdline_user_args():
		Game.settings["seen_white_sky"] = true
	elif "fresh" in OS.get_cmdline_user_args():
		Game.settings["seen_white_sky"] = false
	if "save" in OS.get_cmdline_user_args():
		Game.new_game("Sprout", "")
		Game.area = "ashford"
		Game.spawn = "green"
		Game.save_game()
	elif "seen" in OS.get_cmdline_user_args() or "fresh" in OS.get_cmdline_user_args():
		if FileAccess.file_exists(Game.SAVE_PATH):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.SAVE_PATH))
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(4.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/title.png")
	# press the first menu button and catch the push-in halfway
	for b in main.find_children("*", "Button", true, false):
		if b.is_visible_in_tree():
			b.pressed.emit()
			break
	await get_tree().create_timer(0.9).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/title_leave.png")
	await get_tree().create_timer(4.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/title_after.png")
	print("TITLE SHOT: saved")
	get_tree().quit()
