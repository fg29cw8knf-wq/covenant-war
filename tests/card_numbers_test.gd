extends Node
## Every card's Health is drawn whole, at every size the game draws a small
## card (30 December: Infernal Warg, 200 Health, said 20 on the Deck page and
## Deepmaw, 220, said 22, because draw_string trims to its width without a word).
## "plant" asks first of the old way of drawing them, which must be caught.
##   godot --headless res://tests/card_numbers_test.tscn -- [plant]
func _ready() -> void:
	var f := CardFace.font("display_bold")
	var bad := 0
	var n := 0
	if OS.get_cmdline_user_args().has("plant"):
		var old := 0
		for px in range(60, 420, 4):
			var s := px / 250.0
			if f.get_string_size("200", HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(46 * s))).x > 84.0 * s:
				old += 1
		print("planted: 200 Health in the old space, cut at %d sizes" % old)
		if old == 0:
			bad += 1
			print("  FAULT  the planted one wasn't seen")
	for id in DuelCards.CARDS:
		var d: Dictionary = DuelCards.CARDS[id]
		if not d.has("hp"):
			continue
		var hp := str(int(d.hp))
		for px in range(60, 420, 4):
			var s := px / 250.0
			var sz := CardFace.fit_size(f, hp, maxi(1, int(round(46 * s))), 130.0 * s)
			n += 1
			if f.get_string_size(hp, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > 130.0 * s:
				bad += 1
				print("  FAULT  %s: %s Health cut on a card %d wide" % [d.name, hp, px])
	print("CARD NUMBERS: ok, %d sizes" % n if bad == 0 else "CARD NUMBERS: %d faults" % bad)
	get_tree().quit(0 if bad == 0 else 1)
