extends Node
## Screenshots of the opening notice, to look at: the page a game opened from
## inside its download's disk image shows first (NoticeScreen.DISK_IMAGE_PAGE,
## 21 December), then Gary's note after "Play from here anyway".
##   xvfb-run -a -s "-screen 0 1600x900x24" godot --rendering-driver opengl3 --resolution 1280x720 res://tests/notice_shot.tscn -- <folder that exists>
func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "user://"
	var n := NoticeScreen.new()
	n.from_disk_image = true
	n.quit_on_close = false
	add_child(n)
	await get_tree().create_timer(NoticeScreen.MIN_SECONDS + 1.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/notice_disk_image.png")
	n._continue.pressed.emit()
	await get_tree().create_timer(NoticeScreen.MIN_SECONDS + 1.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/notice_note.png")
	print("NOTICE SHOT: saved")
	get_tree().quit()
