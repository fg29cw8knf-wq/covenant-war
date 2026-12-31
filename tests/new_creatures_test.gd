extends Node
## The creatures with moves of their own (31 December, the 27 new ones), each
## stood on the real duel field and made to use every move on its card. Checks
## that it has a model with every clip the duel asks for, that its body isn't
## off the floor or through it, that each attack plays the clip it's meant to
## (DuelField3D.MOVE_CLIPS, or `attack`), that a blow that crosses the Circle
## crosses it in the creature's own leap (LEAP_CLIPS), and that it's back in
## its place and idling after. Stills through each attack, if an out folder is
## given.
##   xvfb-run -a godot --audio-driver Dummy --rendering-driver opengl3 --resolution 960x540 --fixed-fps 60 \
##       res://tests/new_creatures_test.tscn -- <out_dir or none> [ids,comma,separated] [every_s] [moving]
## (The drawing is off but for the stills, so it needs --fixed-fps.)
## With `moving` it follows each creature's head through the attack's shots
## and says how much of the time it was out of the top of the picture.

const WANTS := ["idle", "run", "attack", "hit", "ko", "summon", "victory", "guard", "rest"]

## The rival's hand hangs over this much of the top of the picture.
const HEAD_TOP := 0.06

var out := ""
var ds: DuelScreen
var problems: Array = []
var watch: DuelField3D.Slot = null
var seen: Array = []
var moving := false
var head := -1          # the bone its head is on, and how far over it the top of the head is (m)
var head_up := 0.0
var head_seen := {}     # shot: [frames, frames with the head out of the top, the highest it went (share of the picture)]
var shot_name := ""
var tried := 0   # (attacks really seen through to the end)


func _process(_d: float) -> void:
	if watch != null and watch.anim != null:
		var now := String(watch.anim.current_animation)
		if now != "" and (seen.is_empty() or seen[-1] != now):
			seen.append(now)
	if watch != null and shot_name != "" and head >= 0:
		var sk := watch.model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var at: Vector3 = sk.global_transform * sk.get_bone_global_pose(head).origin + Vector3(0, head_up, 0)
		var cam := ds.field.cam
		if not cam.is_position_behind(at):
			var y := cam.unproject_position(at).y / cam.get_viewport().get_visible_rect().size.y
			var r: Array = head_seen.get_or_add(shot_name, [0, 0, 1.0])
			r[0] += 1
			if y < HEAD_TOP:
				r[1] += 1
			r[2] = minf(r[2], y)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0] if args.size() > 0 and args[0] != "none" else ""
	var ids: Array = Array(args[1].split(",")) if args.size() > 1 and args[1] != "all" else []
	if ids.is_empty():
		for id in DuelField3D.LEAP_CLIPS:
			ids.append(id)
	var every := float(args[2]) if args.size() > 2 and args[2].is_valid_float() else 0.2
	moving = "moving" in args
	get_tree().root.theme = UITheme.make()
	Game.new_game("Sprout", "tidegrove")
	Game.settings["duel_3d"] = true
	Game.settings["duel_camera"] = "moving" if "moving" in args else "locked"
	SummonVideo.set_mode("off")
	RenderingServer.render_loop_enabled = false
	ds = DuelScreen.new().configure({"decks": ["emberstorm", "tidegrove"], "names": ["You", "Rival"],
		"profiles": [Lore.new_profile("You", "", 4), Lore.new_profile("Rival", "", 4)], "arena": "ironstone",
		"ai": [false, false], "seed": 7, "speed": 1.0, "first": 0, "no_arena_events": true, "field3d": true})
	add_child(ds)
	var t := 0.0
	while (ds.game == null or ds.game.turn < 1 or ds.mode != "main") and t < 40.0:
		await _wait(0.2)
		t += 0.2
		if ds.banner_waiting:
			ds.tap_banner()
	for id in ids:
		await _one(String(id), every)
	RenderingServer.render_loop_enabled = true
	if tried < ids.size() * 2:
		problems.append("only %d attacks were seen through, for %d creatures with two or more each" % [tried, ids.size()])
	for p in problems:
		print("FAIL ", p)
	print("NEW CREATURES: %d looked at, %d attacks, %s" % [ids.size(), tried, "PASS" if problems.is_empty() else "%d problems" % problems.size()])
	get_tree().quit(1 if not problems.is_empty() else 0)


func _one(id: String, every: float) -> void:
	watch = null
	var g := ds.game
	var made: Array = []
	for side in 2:
		g.players[side].slots = [null, null, null]
		var tt := g._new_totem(DuelCard.new(9500 + side, id if side == 0 else "cinderpup", side), side, 1, 0)
		tt.bonus_hp = 900
		g.players[side].slots[1] = tt
		made.append(tt)
	g._changed()
	ds._refresh()
	ds.mode = "busy"
	if ds.hint != null:
		ds.hint.visible = false
	await _wait(1.6)
	var f := ds.field
	var s: DuelField3D.Slot = f.slots[0][1]
	if s.model == null or s.anim == null:
		problems.append("%s: no model, or none of its clips" % id)
		return
	for w in WANTS:
		if f.play_clip(0, 1, w) <= 0.0:
			problems.append("%s: no clip for %s" % [id, w])
	f.play_clip(0, 1, "idle")
	# its size and where its feet are, in the field's metres, as it stands
	var k: float = s.creature_h * 1.05 / maxf(0.01, s.model_h)
	if absf(s.model_floor * k) > 0.12 and not s.fly:
		problems.append("%s: its lowest point is %.2f m from its own floor" % [id, s.model_floor * k])
	var line := "%s: stands %.2f m, floor %.2f" % [id, s.creature_h, s.model_floor * k]
	head = -1
	if moving:
		var sk := s.model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var best := -INF
		for b in sk.get_bone_count():
			var by: float = (sk.global_transform * sk.get_bone_global_pose(b).origin).y + (100.0 if sk.get_bone_name(b).to_lower().begins_with("head") else 0.0)
			if by > best:
				best = by
				head = b
		best = best if best < 50.0 else best - 100.0
		var tall := DuelField3D._merged_aabb(s.model).size.y * k
		head_up = clampf(f.foot_world(0, 1).y + tall - best, 0.0, tall * 0.22)
	var att: DuelTotem = made[0]
	for i in att.moves().size():
		var mv := att.move(i)
		var name := String(mv.get("name", ""))
		var want := DuelField3D.move_clip(id, name)
		if want == "":
			want = "attack"
		elif not s.anim.has_animation(want):
			problems.append("%s: %s wants the clip %s, and it has none" % [id, name, want])
		await _wait(0.8)
		seen = []
		watch = s
		var st := {"done": false}
		head_seen = {}
		shot_name = "gather" if moving else ""
		var tg: DuelTotem = made[1]
		var runner := func() -> void:
			await ds.fx_attack(att, i, tg)
			shot_name = "cross" if moving else ""
			tg.damage += 10
			ds.fx_totem_hit(tg, 10, {"attacker": att, "element": att.element()})
			st.done = true
		runner.call()
		var melee: bool = bool(ds._strike.get("melee", false))
		var secs := 0.0
		var n := 0
		while secs < 3.2:
			await _wait(every)
			secs += every
			if secs > 1.6:
				shot_name = ""
			if out != "":
				await _shot("%s_%d_%02d" % [id, i, n])
			n += 1
		if not st.done:
			problems.append("%s: %s never landed" % [id, name])
		ds._strike = {}
		await _wait(1.2)
		if not (want in seen):
			problems.append("%s: %s played %s, wanted %s" % [id, name, seen, want])
		if melee and not ("pounce" in seen or "run" in seen):
			problems.append("%s: %s crossed without its leap: %s" % [id, name, seen])
		if not melee and "pounce" in seen:
			problems.append("%s: %s was cut short by a leap, and it doesn't cross: %s" % [id, name, seen])
		if f.lunging != 0 or absf(s.lunge.x) + absf(s.lunge.z) > 0.02:
			problems.append("%s: not back in its place after %s" % [id, name])
		if String(s.anim.current_animation) != "idle":
			problems.append("%s: left in %s after %s" % [id, s.anim.current_animation, name])
		for sh in head_seen:
			var r: Array = head_seen[sh]
			line += " <%s %d%% out, top %.2f>" % [sh, roundi(100.0 * r[1] / maxf(1.0, r[0])), r[2]]
			if r[1] > r[0] * 0.5:   # (a moment at the top of a leap is let go)
				problems.append("%s: %s, its head is out of the picture for %d%% of the %s" % [id, name, roundi(100.0 * r[1] / r[0]), sh])
		tried += 1
		line += " | %s%s: %s" % [name, " (crosses)" if melee else "", " ".join(seen)]
	watch = null
	print(line)


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _shot(name: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 2:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])
	RenderingServer.render_loop_enabled = false
