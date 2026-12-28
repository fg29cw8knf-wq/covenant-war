class_name AshfordNight
extends RefCounted
## Prologue P3 and P4 as Master Script v7 has them (docs/script/v7_prologue.md),
## from after the Sigilfall to the hill above Ashford: the awakening in the
## attic before sunrise (Bram's confession, the player's own feeling, the two
## hubs), That Day in the cellar (twenty-two Ward marks), the Reckoning at
## dusk (Krell hours early, Tam's challenge, the cellar, the tunnel, Tam's
## duel to the death, the restraint magic on the green) and the look back from
## the hill (Gary's moment: Ashford still standing, the bell, Nell, Bram's
## hand, Corin's farewell). The dawn and the Pale Herald stay in ashford.gd
## (_dawn), changed to v7 there.
##
## Every part is a film: the words are subtitles between the bars and every
## line waits for a tap (Cine). The tunnel and the look back are walked.

const TUNNEL_AT := Vector3(60.0, -40.0, 0.0)
const TUNNEL_LEN := 24.0
## The tunnel's mouth on the hill above Ashford, under the thorn trees (on the
## far side of the rise south-west of the village), and where the village
## lies from there.
const MOUTH := Vector3(-41.0, 0, 43.0)
const VILLAGE_LOOK := Vector3(-2.0, 2.0, 2.0)
## How long the player can stand at the look back before he steps down on his
## own (s), and how far down the hill counts as walking towards the village.
const LOOK_WAIT := 11.0
const LOOK_STEP := 1.4
## The greys on the green while Ashford is held (pairs walking; the rest at
## the well and the inn) and the kneeling line by the well.
const GREYS := [
	["g1", Vector3(-3.0, 0, 6.0), Vector3(4.0, 0, 6.5)], ["g2", Vector3(-2.2, 0, 6.8), Vector3(4.6, 0, 7.4)],
	["g3", Vector3(6.0, 0, -4.0), Vector3(-5.0, 0, -5.0)], ["g4", Vector3(6.6, 0, -3.2), Vector3(-4.4, 0, -4.2)],
]
const KNEELING := [Vector3(-8.0, 0, 6.2), Vector3(-7.0, 0, 6.6), Vector3(-6.0, 0, 6.9), Vector3(-5.0, 0, 7.0)]


static func village(w: World) -> AshfordVillage:
	return w.get_meta("village") as AshfordVillage


static func _area(w: World) -> Object:
	return w.area


## One of ashford.gd's constants (the area is a script, not an instance).
static func _c(w: World, name: String) -> Variant:
	return (w.area as Script).get_script_constant_map().get(name)


# ========================================================== the awakening ===

## Where the player sits on the bed's edge, from the bed's own spot
## (`edge_at`), a little towards its head, and how far along it from them
## Bram sits (hip to hip: room for his shoulders and his arm); how much of a
## head turn he takes sat there (Figure3D.look_turn).
const WAKE_EDGE := Vector3(-0.18, 0, 0)
const WAKE_BESIDE := 0.72
const WAKE_LOOK_TURN := 0.3
## Where his reaching arm's elbow is drawn to, sat there (his own frame: x
## to his left, y up from the floor, z ahead; Figure3D.elbow): back and down,
## so his arm goes round behind them and his hand comes down on the shoulder
## from behind, palm flat on its top, the fingers forward over its front
## (8 November, Gary: "When Bram puts his hand on player shoulder it goes
## through it when you're both sitting on the bed": with the elbow in front
## the hand came up on its edge from the side to a point inside the
## shoulder, the fingers pointing into their neck).
const WAKE_ELBOW := Vector3(-0.3, 0.8, -0.35)
## How far his palm on their shoulder is rolled in towards their neck (the
## palm facing down and a little inwards: the pinky's edge up off the slope
## to the neck, the thumb's edge down over the outside; laid flat, the
## pinky's knuckle was 3 cm in the slope).
const WAKE_ROLL := deg_to_rad(25.0)
const SHOULDER_CURL := 0.6
const WIN_LIFT := 0.035
const WAKE_LIFT := 0.014    # (his fingers were 1.3 cm into it as they settled)
## And stood at the window, turned to them: down and in front, the hand
## coming up onto the shoulder from the front, the fingers over its top.
const WIN_ELBOW := Vector3(-0.25, 1.0, 0.3)
## How far apart the two of them stand at the window (hip to hip, m): shoulder
## to shoulder, so that turned to them his hand reaches their near shoulder
## with his arm bent (8 November, Gary: "After it mentions about the Herald,
## Bram's arm distorts": they stood 0.64 m apart, and the shoulder picked for
## his hand before either had turned was the far one, 0.67 m from his own
## against an arm of 0.57: it locked straight and twisted to point at it).
## Turned square to each other their near shoulders (his right, their left)
## are still further apart than their hips, by 0.12 (both idles hold the
## shoulders back of the hips): 0.63 m against his arm's 0.56. So as he
## turns he steps in to them WIN_STEP, and turns WIN_OPEN past them to his
## left (his right shoulder swings forward to them, his eyes stay on their
## face): the shoulder 0.41 m from his, the elbow bent.
const WIN_APART := 0.46
const WIN_STEP := 0.12
const WIN_OPEN := deg_to_rad(30.0)


## Bram's hand off the player's shoulder (or the timber), the arm given back
## to his clip: the reach and the elbow first, the hand's turn only once the
## arm is mostly back (let go together, the hand turned back to the clip's
## while the reach still held it close, and the fingers swung into what it
## had been on: 8 November, the cellar's timber).
static func _bram_hand_back(f: Figure3D) -> void:
	f.let_go(0.4)
	f.elbow("right", Vector3.INF, 0.4)
	if f.is_inside_tree():
		await f.get_tree().create_timer(0.3).timeout
	if is_instance_valid(f):
		f.palm("right", Vector3.ZERO, 0.3)


## P3 · The Awakening (v7): the attic, the sun not quite up; Bram on a stool
## beside the cot with a damp cloth. "Thank the Courts." His confession; how
## the player takes it (remembered: temper_angry / temper_afraid /
## temper_resolved); the Betrayal and the Artifact hubs; the mark; the bell,
## and the mist: a Herald.
static func awakening(w: World) -> void:
	var v := village(w)
	var a := InnRooms.attic(v)
	await Cine.begin(w)
	await Cine.fade(w, 1.0, 0.01)
	AshfordP1.undress(w)
	AshfordP1.go_inside(v)
	# before sunrise: the window grey-blue and low, the candle burning down
	InnRooms.attic_awakening(a)   # (18 November: shared with the bake, its baked light with it)
	if a.has("fog_mat"):
		(a.fog_mat as StandardMaterial3D).albedo_color.a = 0.6
	if a.has("writing"):
		(a.writing as Label3D).modulate.a = 0.0
	AshfordP1.asleep(w)
	var root: Node3D = a.root
	# (1 November, Gary: "the whole conversation between Bram and the player
	# after passing out needs redoing and animating so it's a movie, not just
	# a conversation", "characters going through the items", and Bram's eyes
	# "look mental" when you wake). The same words, staged: Bram watching
	# over the bed on his stool, the player sitting up, then on the bed's
	# edge; Bram on his feet and at the window with his back to them for the
	# hard part, turning to face them for the rest; the bell, the two of
	# them at the window together, his hand on their shoulder, and down the
	# hatch. Every shot moves a little; nothing is shot from the pillow up
	# into his face; nobody's walk crosses the bed, the crate, the desk or
	# the stool (each walk's points are picked clear of them).
	var lie: Vector3 = a.lie_at
	var fy := (a.bed_side as Vector3).y
	var stool := lie + Vector3(0.15, 0, 1.0)
	stool.y = fy
	var st: Node3D = AshfordP1.meta(v, "wake_stool")
	if st == null:
		st = Node3D.new()
		st.name = "WakeStool"
		v.add_child(st)
		v.cyl(st, 0.19, 0.16, 0.44, Vector3(0, 0.22, 0), v.mats.wood, 12)
		v.set_meta("wake_stool", st)
	st.global_position = stool
	Cine.place(w, "bram", stool + Vector3(0, 0, 0.0001), lie)
	AshfordP1.sit_down(w, "bram", stool, (lie - stool).normalized(), 0.46, 0.0)
	var cloth := Node3D.new()
	var cm := StandardMaterial3D.new()
	cm.albedo_color = Color(0.82, 0.8, 0.74)
	cm.roughness = 1.0
	# (28 December: it was a brick of a thing 2 cm thick. Two folds of linen,
	# under his hand on his knee)
	v.box(cloth, Vector3(0.14, 0.007, 0.1), Vector3.ZERO, cm)
	v.box(cloth, Vector3(0.105, 0.006, 0.092), Vector3(-0.012, 0.0065, 0.003), cm, Vector3(0, 0.1, 0))
	cloth.set_meta("p1_prop", true)
	cloth.set_meta("cloth", true)
	w.add_child(cloth)
	var bf = Cine.fig(w, "bram")
	var pf = w.player_doll
	if bf is Figure3D:
		(bf as Figure3D).attach(cloth, "palm", "right", 0.009)
	Music.play(["dawn_after"], 2.0, true)
	# the window: where Bram stands to look out (clear of the candle's crate
	# and the desk), and where the player comes to stand beside him
	var win: Vector3 = a.window
	var me_win := root.to_global(Vector3(-2.15, 0, 0.3))
	var bram_win := root.to_global(Vector3(-2.15, 0, 0.3) + Vector3(-0.2, 0, -0.6).normalized() * WIN_APART)
	bram_win.y = fy
	me_win.y = fy
	var into := (lie - stool).normalized()
	var side := into.cross(Vector3.UP)
	# the beams overhead, as his eyes open (twice: a blink, then awake)
	var up := lie + Vector3(0, 0.55, 0)
	Cine.shot(w, up, up + Vector3(0.3, 1.0, -0.2), 60.0)
	await Cine.fade(w, 0.35, 0.8)
	await Cine.fade(w, 0.9, 0.4)
	await Cine.fade(w, 0.0, 1.1)
	await Cine.wait(w, 0.6)
	# from the foot of the bed: the sleeper, and Bram bent forward on his
	# stool, elbows on his knees, the cloth in his hands; a slow push in
	var bh := Cine.head(w, "bram")
	var foot_a := lie + Vector3(2.0, 1.15, 0.85)
	Cine.drift(w, foot_a, foot_a + Vector3(-0.45, -0.08, -0.12), (bh + lie + Vector3(0, 0.6, 0)) * 0.5, bh + Vector3(0, -0.08, 0), 5.0, 40.0)
	await Cine.say(w, "bram", "Thank the Courts. I've sat here counting your breaths since midnight.")
	# the blanket thrown back (his own hand takes its hem and throws it to
	# the wall), and up onto an elbow, sat up in the bed, Bram leaning in
	# (6 November, Gary: "When you wake up in bed after the white card you're
	# not under the covers, your body is half way through them": he sat up,
	# and later swung his legs out, through a blanket that never moved)
	if pf is Figure3D:
		var bhand := Node3D.new()
		bhand.name = "WakeHand"
		w.add_child(bhand)
		await AshfordP1.throw_blanket(w, pf as Figure3D, a, bhand, 0.7)
		(pf as Figure3D).let_go(0.4)
		(pf as Figure3D).sit_long(a.lie_top, 1.2)
		# (12 November, Gary's yes to fixing the sitting in the attic: the
		# clip's arms hung straight down at their sides, sat up in bed and on
		# its edge, and the hands went 4 to 17 cm into the mattress; now the
		# palms rest on it beside the hips, and the mattress is a solid for
		# them as well)
		(pf as Figure3D).hands_off(a.get("hand_solids", []))
		bhand.queue_free()
		await Cine.wait(w, 0.5)
		_hands_on_bed(w, pf as Figure3D, fy + HANDS_IN_BED, -0.08, true)
	await Cine.wait(w, 1.0)
	var mid := (lie + stool) * 0.5
	Cine.drift(w, mid + side * 2.0 + Vector3(0, 1.2, 0), mid + side * 1.75 + Vector3(0.0, 1.15, 0) - into * 0.1, mid + Vector3(0, 0.85, 0), mid + Vector3(0, 0.88, 0), 7.0, 40.0)
	if bf is Figure3D:
		(bf as Figure3D).act("talk", 0.6)
	# (28 November, Gary's yes to Bram's new speech: it was "Listen to me
	# carefully. I wanted to break this to you slowly, but the turning of the
	# Age just tore up that timeline.", "I'm not who you think I am, and you
	# aren't who you think you are." and "Everything I've done has been to
	# protect you. To protect what you are... and what you're going to
	# become.": the one stock speech in the Prologue, and "timeline" a word of
	# ours. Now in his own plain terms, and tied to the mirror's "he found me
	# in the snow".)
	await Cine.say(w, "bram", "Listen to me. I meant to tell you this a bit at a time, a winter at a time. Last night spent all the winters at once.")
	# he gets up off the stool (it scrapes back) and goes to the window
	if bf is Figure3D:
		(bf as Figure3D).detach(cloth)
	if is_instance_valid(cloth):
		cloth.queue_free()
	await AshfordP1.stand_up(w, "bram", 0.5)
	var push := w.create_tween()
	push.tween_property(st, "global_position", stool + side * 0.7 + into * -0.3, 0.5).set_trans(Tween.TRANS_SINE)
	Cine.drift(w, lie + Vector3(1.2, 1.3, 1.6), lie + Vector3(0.9, 1.35, 1.9), (stool + bram_win) * 0.5 + Vector3(0, 1.3, 0), bram_win + Vector3(0, 1.45, 0), 3.4, 44.0)
	await Cine.path(w, "bram", [root.to_global(Vector3(-1.4, 0, -0.55)), bram_win], 1.05)
	Cine.look(w, "bram", win)
	# his back to the room, the grey light on him
	Cine.drift(w, root.to_global(Vector3(-1.05, 1.6, 0.85)), root.to_global(Vector3(-1.25, 1.62, 0.6)), bram_win + Vector3(0, 1.55, 0), bram_win + Vector3(0, 1.5, 0), 6.5, 36.0)
	await Cine.say(w, "bram", "Twenty years I've told you I found you in the snow. That's true. It just isn't all of it.")
	# the player swings their legs out and sits on the bed's edge
	if pf is Figure3D:
		var fig := pf as Figure3D
		_hands_up(w, fig)
		await fig.shift_seat(a.edge_at + WAKE_EDGE, Vector3.BACK, 0.9, 0.05)
		fig.sit(a.edge_top, 0.6)
		await Cine.wait(w, 0.4)
		fig.look_toward(bram_win, w.cam)
		_hands_on_bed(w, fig, fy + HANDS_ON_EDGE, HANDS_BACK)
	await Cine.say(w, "bram", "The collar. The cellar. Keep your head down. None of that was manners, Sprout. It was so nobody would ever come looking for you.")
	# how the player takes it (v7, Gary's note: the protagonist's own feeling):
	# close on them, sat on the bed's edge, from the hatch side
	var ph := Cine.head(w, "player")
	Cine.drift(w, ph + Vector3(1.3, -0.05, 0.75), ph + Vector3(1.15, -0.03, 0.62), ph + Vector3(0, -0.05, 0), ph + Vector3(0, -0.04, 0), 6.0, 34.0)
	var feel := await Cine.choose(w, ["Twenty years, Bram. You lied to me for twenty years.", "What's happening to me?", "Then stop protecting me and tell me what I'm up against."])
	# he turns from the window to them
	Cine.look(w, "bram", w.player.global_position)
	var bh2 := Cine.head(w, "bram")
	match feel:
		0:
			Game.set_flag("temper_angry")
			Game.set_flag("temper_now", "angry")   # (the latest, for the ridge: Thornwood._ridge_vow)
			Cine.drift(w, (ph + bh2) * 0.5 + side * 1.6 + Vector3(0, 0.1, 0), (ph + bh2) * 0.5 + side * 1.45 + Vector3(0, 0.12, 0), bh2, bh2 + Vector3(0, -0.05, 0), 5.0, 38.0)
			await Cine.say(w, "bram", "Every day of them. Be as angry as you like. Just be angry and listening.")
		1:
			Game.set_flag("temper_afraid")
			Game.set_flag("temper_now", "afraid")   # (the latest, for the ridge: Thornwood._ridge_vow)
			# he comes across and takes your wrist, the way he did when you
			# were small and had a fever
			var by := w.player.global_position + Vector3(-0.45, 0, 0.6)
			by.y = fy
			await Cine.path(w, "bram", [root.to_global(Vector3(-1.6, 0, 0.1)), by], 1.1)
			Cine.look(w, "bram", w.player.global_position)
			if bf is Figure3D and pf is Figure3D:
				var wrist := Node3D.new()
				w.add_child(wrist)
				wrist.global_position = (pf as Figure3D).bone_pos("LeftHand")
				(bf as Figure3D).reach(null, wrist, 0.5)
				await Cine.wait(w, 0.6)
				wrist.set_meta("p1_prop", true)
				w.set_meta("wake_wrist", wrist)
			var mm := (w.player.global_position + by) * 0.5
			Cine.drift(w, mm + Vector3(0.9, 1.25, 1.5), mm + Vector3(0.75, 1.2, 1.35), mm + Vector3(0, 0.9, 0), mm + Vector3(0, 0.95, 0), 5.0, 38.0)
			await Cine.say(w, "bram", "Nothing I'll let finish you. Breathe.")
		_:
			Game.set_flag("temper_resolved")
			Game.set_flag("temper_now", "resolved")   # (the latest, for the ridge: Thornwood._ridge_vow)
			Cine.drift(w, (ph + bh2) * 0.5 + side * 1.6 + Vector3(0, 0.1, 0), (ph + bh2) * 0.5 + side * 1.45 + Vector3(0, 0.12, 0), bh2, bh2 + Vector3(0, -0.05, 0), 5.0, 38.0)
			await Cine.say(w, "bram", "Twenty years I've waited to hear you say something like that. I'd hoped it'd be about the inn.")
	if bf is Figure3D:
		(bf as Figure3D).let_go(0.4)
	var wr = AshfordP1.meta(w, "wake_wrist")
	if wr != null and is_instance_valid(wr):
		(wr as Node).queue_free()
	# the Betrayal: the player, on the bed's edge, over Bram's shoulder
	var bp := Cine.body(w, "bram").global_position
	var to_me := w.player.global_position - bp
	to_me.y = 0.0
	to_me = to_me.normalized()
	var across := to_me.cross(Vector3.UP)
	var over := bp + to_me * 0.35 + across * 0.75 + Vector3(0, 1.55, 0)
	Cine.drift(w, over, over + to_me * 0.15, ph + Vector3(0, -0.05, 0), ph, 7.0, 36.0)
	await Cine.say(w, "player", "Looking for me. Who'd come looking for me?")
	# Bram, from behind the player's shoulder, the window's grey light on him
	bh2 = Cine.head(w, "bram")
	# (2 December: 0.85 back, not 0.5: nearer, the lens was in the hero's
	# hair, which showed as black strands down the left of the picture)
	var behind := w.player.global_position + (w.player.global_position - bp).normalized() * 0.85 + Vector3(0, 1.32, 0) - side * 0.45
	Cine.drift(w, behind, behind + (bp - w.player.global_position).normalized() * 0.15, bh2 + Vector3(0, -0.06, 0), bh2 + Vector3(0, -0.04, 0), 8.0, 34.0)
	await Cine.say(w, "bram", "Innkeeping was a coat I put on. So's the name. But keeping you safe... that was the truest thing I've ever done.")
	await Cine.say(w, "bram", "I can't tell you all of it yet. The powers I served burned kingdoms. I wanted to stop. And I wanted you to just be a boy.")
	# he looks down at his scarred hands
	if bf is Figure3D:
		(bf as Figure3D).pose("play_card", 0.35, 0.5)
	var hands := (bf as Figure3D).bone_pos("RightHand") if bf is Figure3D else bp + Vector3(0, 1.0, 0)
	Cine.drift(w, hands + side * 0.75 + Vector3(0, 0.22, 0) + (w.player.global_position - bp).normalized() * 0.35, hands + side * 0.65 + Vector3(0, 0.26, 0) + (w.player.global_position - bp).normalized() * 0.3,
		hands, (hands + Cine.head(w, "bram")) * 0.5, 2.4, 32.0)
	await Cine.wait(w, 1.6)
	if bf is Figure3D:
		(bf as Figure3D).release(0.5)
	# he comes back to the bed and sits on its end, by them: a body's width
	# off (6 November, Gary: "When Bram sits down on the bed his arm goes
	# through the player and his eyes are weird": he sat 0.62 m from them,
	# his talking arm in their lap, and turned his head half round to them,
	# where his painted eyes read as smears from the side)
	var bed_end := w.player.global_position + Vector3(WAKE_BESIDE, 0, 0.0)
	bed_end.y = fy
	var end_way := root.to_global(Vector3(-1.2, 0, 0.1))
	var two := (w.player.global_position + bed_end) * 0.5
	Cine.drift(w, two + side * 2.3 + Vector3(0, 1.3, 0) + into * -0.4, two + side * 2.0 + Vector3(0, 1.22, 0) + into * -0.3, two + Vector3(0, 0.95, 0), two + Vector3(0, 0.9, 0), 8.0, 40.0)
	if Cine.body(w, "bram").global_position.distance_to(bed_end) > 0.3:
		await Cine.path(w, "bram", [end_way, bed_end + Vector3(0, 0, 0.35)], 1.05)
	await AshfordP1.sit_down(w, "bram", bed_end, Vector3.BACK, a.edge_top, 0.5)
	# his face kept to the room (a glance their way, not his head turned
	# round to them), and his near hand comes to rest on their shoulder
	if bf is Figure3D:
		(bf as Figure3D).look_turn = WAKE_LOOK_TURN
	var bed_sh = w.area.call("_shoulder_point", w, "player", Cine.body(w, "bram").global_position, "", "bram", "right")
	if bf is Figure3D and bed_sh != null:
		# (his arm round behind them, the elbow back and down: WAKE_ELBOW)
		(bf as Figure3D).elbow("right", WAKE_ELBOW * (bf as Figure3D).stature(), 0.01)
		(bed_sh as Node3D).set_meta("lift", WAKE_LIFT)
		(bf as Figure3D).reach(null, bed_sh, 0.6)
		# palm flat on top of the shoulder, the fingers forward over its front
		# (8 November: left along the forearm they pointed into their neck)
		var fwd_p: Vector3 = (pf as Figure3D).facing() if pf is Figure3D else Vector3.BACK
		var out_p := Vector3.UP.cross(fwd_p).normalized()   # (their left: the shoulder's outer side, his side)
		(bf as Figure3D).palm("right", (Vector3.DOWN * cos(WAKE_ROLL) - out_p * sin(WAKE_ROLL)).normalized(), 0.6, 0.2, false, fwd_p)
		(bf as Figure3D).curl("right", SHOULDER_CURL, 0.6)   # (over the shoulder, not laid out flat above it)
	await Cine.say(w, "bram", "I kept you away from magic because magic [i]wants[/i] you. A deck in the cellar, Sparks so spent they'd barely answer, and my hand over yours. Never the deep draw.")
	await Cine.say(w, "bram", "Channelling Essence properly would wake you up and light a beacon for every god in Veyl.")
	# side by side on the bed's edge, from in front, a slow drift
	var front := two + Vector3(0, 0, 1.0)
	Cine.drift(w, front + Vector3(0.2, 1.05, 0.95), front + Vector3(-0.1, 1.08, 0.75), two + Vector3(0, 0.95, 0), two + Vector3(0, 0.98, 0), 9.0, 40.0)
	# (17 December, the critic's Prologue 23, Gary's "add all": said plainly,
	# and the master tied to the night of the finding, unnamed)
	await Cine.say(w, "bram", "Then the dreams came back. A master I'd not heard from since the night I found you. I meant to teach you slowly. That card didn't wait.")
	# the Artifact
	# (3 December, the critic's 20: a choice with one answer isn't one; it's
	# the hero's own line now)
	var asked := [true]
	await Cine.say(w, "player", "What exactly did I catch out there? What is that card?")
	var bh3 := Cine.head(w, "bram")
	Cine.drift(w, bh3 + Vector3(-0.35, -0.05, 1.25), bh3 + Vector3(-0.3, -0.04, 1.1), bh3, bh3, 6.0, 34.0)
	await Cine.say(w, "bram", "The most dangerous thing in Veyl. A blank space at the bottom of the Covenant. The Last Seal.")
	await Cine.say(w, "bram", "The gods didn't make this world. They borrowed it. The Covenant's the loan.")
	if asked[0]:
		var more := await Cine.choose(w, ["And what does a blank space at the bottom of a loan do?", "But the mark burned like fire. I thought it was going to kill me."])
		if more == 0:
			# he looks at you a moment too long (sat as he is, his hand on
			# their shoulder: turning his whole body round to them on the
			# bed took his hand off it and left his arm held out in the air)
			await Cine.wait(w, 1.2)
			await Cine.say(w, "bram", "Enough that every god in Veyl will want it, and every bank that lends to them. That's all you need tonight.")
			Game.set_flag("bram_holds_back")
			await Cine.note(w, "[i](Morrowen's Ledger has a new account: the Last Seal.)[/i]")
			await Cine.say(w, "player", "But the mark burned like fire. I thought it was going to kill me.")
	else:
		await Cine.say(w, "player", "But the mark burned like fire. I thought it was going to kill me.")
	Cine.drift(w, front + Vector3(0.2, 1.05, 0.95), front + Vector3(0.35, 1.0, 0.85), two + Vector3(0, 0.95, 0), two + Vector3(0, 0.95, 0), 6.0, 40.0)
	await Cine.say(w, "bram", "I thought so too. That card should have stopped your heart, but it didn't. Tell me, how do you feel now? Is the mark burning?")
	await Cine.say(w, "player", "No... I feel fine. Actually... I feel better than I ever have.")
	# they look at their hands: the exhaustion gone, a strange vitality, the
	# mark on their neck (his hand comes off their shoulder, up and out
	# the way it came, back to his knee, as they lean forward over their
	# hands)
	if bed_sh != null:
		w.area.call("_shoulder_leave", bed_sh)
		await Cine.wait(w, 0.45)
	if bf is Figure3D:
		_bram_hand_back(bf as Figure3D)
	if pf is Figure3D:
		_hands_up(w, pf as Figure3D)
		(pf as Figure3D).pose("play_card", 0.4, 0.6)
	var neck: Vector3 = (pf as Figure3D).bone_pos("Neck") if pf is Figure3D else w.player.global_position + Vector3(0, 1.0, 0)
	# (15 November: the mark's on his neck now, not his collarbone: the shot
	# looks at it there, from in front of him and out on its side)
	var mk = SealMark.close_shot(w, 0.78, (pf as Figure3D).facing() if pf is Figure3D else Vector3.BACK, 0.5)
	if mk != null:
		var mp: Vector3 = mk[0]
		var ml: Vector3 = mk[1]
		Cine.drift(w, mp, ml + (mp - ml) * 0.82, ml + Vector3(0, -0.01, 0), ml + Vector3(0, -0.03, 0), 3.0, 32.0)
	else:
		Cine.drift(w, neck + Vector3(0.15, 0.05, 0.75), neck + Vector3(0.1, 0.0, 0.6), neck + Vector3(0, 0.02, 0), neck + Vector3(0, 0.0, 0), 3.0, 32.0)
	SealMark.show_on(w, true)
	await Cine.wait(w, 2.0)
	if pf is Figure3D:
		(pf as Figure3D).release(0.5)
		_hands_on_bed(w, pf as Figure3D, fy + HANDS_ON_EDGE, HANDS_BACK)
	# (from in front of the two of them, a little to his side: from along
	# the bed's edge he hid the player and showed his painted eyes side on)
	Cine.drift(w, two + Vector3(0.55, 1.12, 2.05), two + Vector3(0.35, 1.08, 1.85), two + Vector3(0, 0.95, 0), two + Vector3(0, 0.93, 0), 6.0, 40.0)
	await Cine.say(w, "bram", "I was afraid of that. The seal isn't just a piece of paper, Sprout. It's a lock. And last night something turned the key.")
	# the chapel bell, frantic, through the cold morning air: both up, and to
	# the window
	Music.stop(1.0)
	w.area.call("_bell", w, 6)
	if bf is Figure3D:
		_bram_hand_back(bf as Figure3D)
		(bf as Figure3D).look_turn = 1.0
	if bed_sh != null:
		w.area.call("_free_tracker", bed_sh)
	await Cine.wait(w, 0.6)
	Cine.look(w, "bram", win)
	Cine.look(w, "player", win)
	await AshfordP1.stand_up(w, "bram", 0.45)
	if pf is Figure3D:
		_hands_up(w, pf as Figure3D)
	await AshfordP1.stand_up(w, "player", 0.45)
	Cine.drift(w, root.to_global(Vector3(0.6, 1.7, 1.3)), root.to_global(Vector3(0.2, 1.65, 1.0)), (bram_win + me_win) * 0.5 + Vector3(0, 1.4, 0), win, 4.0, 46.0)
	Cine.path(w, "bram", [root.to_global(Vector3(-1.5, 0, -0.2)), bram_win], 1.3)
	await Cine.path(w, "player", [root.to_global(Vector3(-1.3, 0, 0.45)), me_win], 1.2)
	Cine.look(w, "bram", win)
	Cine.look(w, "player", win)
	# the two of them at the little window, the grey light on their faces
	var wm := (bram_win + me_win) * 0.5 + Vector3(0, 1.5, 0)
	Cine.drift(w, wm + Vector3(1.25, 0.0, 0.35), wm + Vector3(1.05, 0.02, 0.25), wm + Vector3(-0.4, 0.0, 0.0), wm + Vector3(-0.5, 0.0, 0.0), 6.0, 38.0)
	# (17 December, the critic's Prologue 22: nobody in Ashford has seen a
	# Herald, so the voice outside doesn't name it; Bram does, at the window)
	await Cine.say(w, "hob", "Bram! Bram, get out here. There's something stood in the mist.")
	# he turns to them, and once he has, his hand comes up onto their near
	# shoulder (8 November, Gary: "After it mentions about the Herald, Bram's
	# arm distorts": the shoulder was picked before either had turned, the
	# far one, and out of his reach: see WIN_APART)
	var bb := Cine.body(w, "bram")
	var to_them := w.player.global_position - bb.global_position
	to_them.y = 0.0
	to_them = to_them.normalized()
	# (he turns WIN_OPEN past them to his left, and steps in WIN_STEP as he
	# turns: his right shoulder comes forward to their left one; his eyes on
	# their face)
	Cine.look(w, "bram", bb.global_position + to_them.rotated(Vector3.UP, WIN_OPEN) * 2.0)
	Cine.look(w, "player", bb.global_position)
	if bf is Figure3D:
		(bf as Figure3D).eyes_on(Cine.head(w, "player"))
	var step := w.create_tween()
	step.tween_property(bb, "global_position", bb.global_position + to_them * WIN_STEP, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var bh4 := Cine.head(w, "bram")
	# (2 December: from beside the pair, square to the line between their
	# faces, on the room's side, so both faces are seen; it was a fixed
	# offset that could put the hero's head over Bram's face)
	var ph4 := Cine.head(w, "player")
	var mid4 := (bh4 + ph4) * 0.5
	var perp := (ph4 - bh4)
	perp.y = 0.0
	perp = perp.normalized().cross(Vector3.UP)
	if perp.dot(Vector3(1.0, 0.0, 0.9)) < 0.0:
		perp = -perp
	Cine.drift(w, mid4 + perp * 1.45 + Vector3(0, -0.05, 0), mid4 + perp * 1.3 + Vector3(0, -0.04, 0), mid4, mid4, 5.0, 38.0)
	await Cine.wait(w, 0.45)
	# (face to face, his right hand goes to their left shoulder)
	var sh = w.area.call("_shoulder_point", w, "player", Vector3.INF, "left", "bram", "right")
	if bf is Figure3D and sh != null:
		(sh as Node3D).set_meta("lift", WIN_LIFT)
		(bf as Figure3D).elbow("right", WIN_ELBOW * (bf as Figure3D).stature(), 0.01)
		(bf as Figure3D).reach(null, sh, 0.5)
		var out_w := Vector3.UP.cross((pf as Figure3D).facing()).normalized() if pf is Figure3D else Vector3.RIGHT
		(bf as Figure3D).palm("right", (Vector3.DOWN * cos(WAKE_ROLL) - out_w * sin(WAKE_ROLL)).normalized(), 0.5, 0.2)
		(bf as Figure3D).curl("right", SHOULDER_CURL, 0.5)
	await Cine.say(w, "bram", "We're out of time. Keep your head down, and whatever happens out there, do not draw your deck.")
	SealMark.show_on(w, false)
	# down the hatch: his hand off their shoulder, his arm his own again, and
	# then he goes first (walked with the hand still coming off, the arm
	# bent to a point that was going)
	if sh != null:
		w.area.call("_shoulder_leave", sh)
		await Cine.wait(w, 0.45)
	if bf is Figure3D:
		_bram_hand_back(bf as Figure3D)
		(bf as Figure3D).eyes_on(null)
		await Cine.wait(w, 0.45)
	if sh != null:
		w.area.call("_free_tracker", sh)
	var hatch: Vector3 = a.hatch
	hatch.y = fy
	# (22 December: the hatch is a stairwell now, InnRooms._attic_stairs: to
	# the head of its flight, on the boards, not a step out over the hole)
	var head: Vector3 = a.get("stairs_head", hatch + Vector3(-0.3, 0, 0))
	head.y = fy
	Cine.path(w, "bram", [root.to_global(Vector3(-0.6, 0, 0.6)), root.to_global(Vector3(1.2, 0, 0.75)), head], 1.4)
	await Cine.wait(w, 0.8)
	Cine.path(w, "player", [root.to_global(Vector3(-0.9, 0, 0.9)), root.to_global(Vector3(1.0, 0, 0.95))], 1.3)
	await Cine.wait(w, 0.6)
	await Cine.fade(w, 1.0, 1.0)
	if bf is Figure3D:
		(bf as Figure3D).stand(0.0)
	if pf is Figure3D:
		(pf as Figure3D).stand(0.0)
		(pf as Figure3D).hands_off([])
	if is_instance_valid(st):
		st.global_position = Vector3(0, -200, 0)
	InnRooms.outside(v)
	Game.set_flag("ash_woke")


# ============================================================== that day ===

## That Day's places (8 November, Gary: "his body is going through the
## stairs"). The cellar's `stairs` point is the middle of the staircase (its
## steps run across the room's x 2.1 to 3.2, the point at 2.65), and the
## player packed 0.5 m west of it: at x 2.15, stood in the bottom two steps,
## the satchel under the third. From that point now: where the player
## kneels to pack, beside the steps' foot and clear of them (on their knees
## their feet lie 0.85 m out behind them: at 1.1 m west the left foot was in
## the bottom step, at 1.3 the toes), and the satchel in front of them. From `marks_at` (the timber's foot by the
## cask): where Bram kneels to the marks, on both knees (Figure3D.kneel with
## `both`: v7 has him "on his knees at the back wall"; the one-knee kneel
## plants a foot a stride ahead, into the timber, and a squat 0.6 m off put
## the marks at his arm's full length), beside the cask, his knees a hand
## off the timber and his shoulders a forearm's length from it, among the
## marks (he knelt a metre off the marks with the cask between, and reached
## for them through it; kneeling 0.42 m off the timber his shoulder was
## still 0.52 m off the marks, the nearest 0.50 to 0.63 m from it); how far
## he leans to them; how many marks he presses before the line, the last
## one kept for after it (the nearest to his hand: 0.32 to 0.44 m from his
## shoulder; kneeling nearer, his face was on the timber); and
## how far round he turns on his knees for "Twenty-two
## marks" (to his right, towards the camera in the north-west corner: his
## feet, out behind him on the floor, swung into the timber when he turned
## right round to the player).
const MARKS_TURN := deg_to_rad(45.0)
## The staircase, from the cellar's `stairs` point (the flight's middle, on
## the floor): eight open treads 1.1 m wide climbing north up the east wall
## (InnRooms.cellar), so it covers STEPS_HALF either side of the point and
## from STEPS_NORTH to STEPS_SOUTH of it; the k-th tread is 0.3 m thick with
## its top 0.3 (k + 1) up. Nobody stands inside that (11 November). The floor
## in front of the bottom step, where someone about to go up stands
## (STAIRS_FOOT), and the camera up the flight looking back down at it
## (STAIRS_CAM: over the fifth tread, under the beams).
const STEPS_HALF := 0.55
const STEPS_NORTH := -1.9
const STEPS_SOUTH := 0.66
const STAIRS_FOOT := Vector3(-0.2, 0, 1.0)
const STAIRS_CAM := Vector3(0.12, 1.95, -0.75)
## Where the two of them stand and go in the Reckoning's two cellar scenes,
## from the same point (tests/after_midnight_shot.gd's cellar part checks
## each, and the ways between, against the steps): hoofbeats overhead (Bram,
## the player); then the player for the stairs (where they start, the way
## round the flight's open side, STAIRS_FOOT) and Bram after them (where he
## starts, where he catches their arm).
const RK_BRAM_1 := Vector3(-0.95, 0, -0.6)
const RK_PLAYER_1 := Vector3(-2.4, 0, -0.45)
const RK_PLAYER_2 := Vector3(-1.0, 0, 0.0)
const RK_BRAM_2 := Vector3(-1.8, 0, -0.5)
const RK_RUN_VIA := Vector3(-0.95, 0, 0.9)
const RK_BRAM_CATCH := Vector3(-0.82, 0, 0.82)
## (3 December, evening: kneeling upright at the bench, their feet reach
## back 0.7 m; at x -1.33 their toes were 5 cm into the steps' side)
const PACK_AT := Vector3(-1.45, 0, 0.25)
const SATCHEL_AT := Vector3(-1.92, 0, 0.25)
## Packing: the player on both knees at the bench the satchel's on
## (Figure3D.kneel with `both`), leaning to it PACK_LEAN (_pack_satchel: a
## hand to each thing). (3 December, evening: on the floor they bent double
## over it, their face hidden and the things out of reach.)
const PACK_LEAN := 0.4
## The bench by the steps (satchel(): under the bag, its top BENCH_H up).
const BENCH_H := 0.42
const MARKS_KNEEL := Vector3(-0.17, 0, 0.61)
## The player at the last mark (the critic's 19): kneeling on the cask's other
## side from Bram, the mark nearest a kneeling shoulder's height there theirs;
## the shot that sees the two of them at the timber.
const MARK_MINE_KNEEL := Vector3(-0.12, 0, -0.62)
const MARK_MINE_CAM := Vector3(2.6, 1.3, -1.6)
const MARK_MINE_LOOK := Vector3(0.2, 0.72, 0.0)
## The mark that's theirs: between them and the cask, level with the cask's
## lamp. (3 December, evening: it was the one over the cask's top, a hand
## above a kneeling shoulder, and the arm went up to it as if to wave.)
const MARK_MINE_AT := Vector3(-0.35, 0.88, -0.28)
## (3 December, the critic's third review, 13) The choice after "Sundown":
## the two of them on their knees turned to each other across the cask and
## its lamp, a pace out from the timber, and the camera from the room's side
## on them both.
const TALK_BRAM := Vector3(0.22, 0, 0.74)
const TALK_PLAYER := Vector3(0.22, 0, -0.74)
const TALK_CAM := Vector3(2.1, 1.1, 0.0)
const TALK_LOOK := Vector3(0.15, 0.9, 0.0)
const TALK_LENS := 40.0
const MARKS_LEAN := 0.25
const MARKS_PRESSED := 3
## His hand at the marks (11 November, Gary: "When Bram opens his vault after
## the hearald his arms distort in weird ways"). Until now his palm was laid
## flat on the timber at each mark, from a shoulder 0.3 m off it: the forearm
## came in level and the hand stood up off the end of it at a right angle,
## bent back like a hand held up to stop someone, the elbow folded to 32
## degrees to fit; and a wrist that only bends as far as a wrist does (the
## same day) put the fingertips 3 cm into the timber instead. Nobody presses
## a mark on a wall a forearm away like that. Now his fingers go to it, the
## wrist straight: the upper arm hangs at his side, the forearm comes up and
## forward from the elbow to the mark and the hand goes on along it, the
## fingertips on the mark and the heel of the hand off the timber.
##   Worked out each frame (_aim_hand) from where his shoulder is drawn: the
## elbow where an arm of his upper arm's length and his forearm-and-hand's
## reaches the fingertips' point, bent the way MARKS_ELBOW_WAY says (his own
## frame: straight down under the shoulder and a little back. Out to his
## right, where an elbow would sooner go, is the cask: 9 cm into it); the
## reach's point on that line; the fingers on along it and the palm the
## nearest it can face to MARKS_PALM_WAY (his own frame: down, and a little
## to his left, as a hand held out lies).
##   Which marks (_marks_for): the nearest to where his hand works,
## MARKS_WORK under his right shoulder (the mark at his shoulder's own
## height, a forearm off, folded the arm up under his chin); not the ones
## the cask stands in front of (lower than its top and MARKS_CASK beside
## its middle along the timber, or nearer), nor the ones his face is in
## front of (above his shoulder, within MARKS_FACE of his middle). The
## nearest of all is kept for after the line.
##   MARKS_OFF: the fingertips' end off the mark (m; the marks are 1 cm off
## the timber's face). The fingertips start for the first mark from where
## his hand hangs, and go back there when he's done (_marks_home; MARKS_IN,
## MARKS_DROP: from his right shoulder, if that can't be read).
## MARKS_LIFT: how far off the timber they lift between two marks.
## MARKS_BLEND: the reach blended in over this at most. MARKS_SETTLE: the
## hand held on each mark (s). The fingertips are kept on what's asked by
## where they were drawn (_marks_glide; his fingers rest a little curled, so
## they end a little to the palm's side of the hand's line), MARKS_CORR_MAX
## at most. FINGER_END: a fingertip past its last joint (m, a grown-up's).
const MARKS_ELBOW_WAY := Vector3(0.0, -1.0, -0.15)
const MARKS_PALM_WAY := Vector3(0.25, -1.0, 0.0)
const MARKS_WORK := 0.2
const MARKS_CASK := 0.36
const MARKS_FACE := 0.26
const MARKS_OFF := 0.004
const MARKS_IN := 0.1
const MARKS_DROP := 0.47
const MARKS_LIFT := 0.07
const MARKS_BLEND := 0.3
const MARKS_SETTLE := 0.25
const MARKS_CORR_MAX := 0.12
const MARKS_CORR_GAIN := 0.5
const FINGER_END := 0.023


## His right arm as drawn each frame: [0] the shoulder, [1] the elbow, [2]
## the end of his middle finger (Vector3.INF until the reach is fully on, or
## when it's off), [5] the same whether he's reaching or not; read as the
## skeleton finishes its frame, the reach and the hand's turn included
## (between frames a bone has only the clip's pose). _arm_unwatch() stops it.
static func _arm_watch(f: Figure3D) -> Array:
	var seen := [Vector3.INF, Vector3.INF, Vector3.INF, null, null, Vector3.INF]
	if f == null or f._skel == null:
		return seen
	var sk: Skeleton3D = f._skel
	var sh := sk.find_bone("RightArm")
	var el := sk.find_bone("RightForeArm")
	var m3 := sk.find_bone("RightHandMiddle3")
	var m2 := sk.find_bone("RightHandMiddle2")
	var watch := func() -> void:
		if not is_instance_valid(f) or f._skel == null or sh < 0 or el < 0:
			return
		var xf := sk.global_transform
		seen[0] = xf * sk.get_bone_global_pose(sh).origin
		seen[1] = xf * sk.get_bone_global_pose(el).origin
		seen[2] = Vector3.INF
		if m3 < 0 or m2 < 0:
			return
		var p3 := xf * sk.get_bone_global_pose(m3).origin
		var p2 := xf * sk.get_bone_global_pose(m2).origin
		seen[5] = p3 + (p3 - p2).normalized() * FINGER_END * f.stature()
		var ik = f._ik.get("right")
		if ik != null and is_instance_valid(ik) and (ik as TwoBoneIK3D).active and (ik as TwoBoneIK3D).influence > 0.95:
			seen[2] = seen[5]
	sk.skeleton_updated.connect(watch)
	seen[3] = sk
	seen[4] = watch
	return seen


static func _arm_unwatch(seen: Array) -> void:
	if seen.size() > 4 and seen[3] is Skeleton3D and is_instance_valid(seen[3]) and seen[4] is Callable:
		var sk: Skeleton3D = seen[3]
		if sk.skeleton_updated.is_connected(seen[4]):
			sk.skeleton_updated.disconnect(seen[4])


## His right arm's lengths as it's drawn (m): [0] shoulder to elbow, [1]
## elbow to wrist, [2] wrist to the end of the middle finger, the hand as it
## was made (the fingers at rest: a flat hand's), [3] how far past the wrist
## the reach's point is (Figure3D._reach: it reaches with the palm).
static func _arm_lengths(f: Figure3D) -> Array:
	var out := [0.29, 0.27, 0.19, 0.075]
	if f == null or f._skel == null:
		return out
	var sk: Skeleton3D = f._skel
	var xf := sk.global_transform
	var pts: Array = []
	for bn in ["RightArm", "RightForeArm", "RightHand", "RightHandMiddle2", "RightHandMiddle3"]:
		var b := sk.find_bone(bn)
		pts.append(xf * sk.get_bone_global_rest(b).origin if b >= 0 else Vector3.INF)
	out[3] = 0.075 * f.stature()
	if pts[0] == Vector3.INF or pts[1] == Vector3.INF or pts[2] == Vector3.INF:
		return out
	out[0] = (pts[0] as Vector3).distance_to(pts[1])
	out[1] = (pts[1] as Vector3).distance_to(pts[2])
	if pts[3] != Vector3.INF and pts[4] != Vector3.INF:
		var end: Vector3 = (pts[4] as Vector3) + ((pts[4] as Vector3) - (pts[3] as Vector3)).normalized() * FINGER_END * f.stature()
		out[2] = (pts[2] as Vector3).distance_to(end)
	return out


## His arm for the fingertips at `tip` (world), `out` the way out of the
## timber there: the elbow, the reach's point (`to`) and the hand's turn, as
## the note over MARKS_ELBOW_WAY has it. `corr` moves the reach's point (the
## fingertips brought onto a mark by where they were drawn). `turn_in`: the
## hand's turn eased in (the first frame of a reach), not put on at once.
## False when `tip` is further off than his arm goes, or nearer than it
## folds: the arm does what it can.
static func _aim_hand(f: Figure3D, seen: Array, arm: Array, tip: Vector3, out: Vector3, to: Node3D, corr: Vector3, turn_in := false) -> bool:
	var s: Vector3 = seen[0] if seen[0] != Vector3.INF else f.bone_pos("RightArm")
	var l1: float = arm[0]
	var l2: float = float(arm[1]) + float(arm[2])
	var d0 := s.distance_to(tip)
	if d0 < 0.001:
		return false
	var dir := (tip - s) / d0
	var d := clampf(d0, absf(l2 - l1) + 0.01, l1 + l2 - 0.01)
	var hint := (f.to_world(MARKS_ELBOW_WAY) - f.to_world(Vector3.ZERO)).normalized()
	var perp := hint - dir * hint.dot(dir)
	if perp.length() < 0.05:
		perp = Vector3.DOWN - dir * Vector3.DOWN.dot(dir)
	perp = perp.normalized()
	var x := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var e := s + dir * x + perp * sqrt(maxf(l1 * l1 - x * x, 0.0))
	var a := (s + dir * d - e).normalized()   # (the forearm's way, and the hand's)
	to.global_position = e + a * (float(arm[1]) + float(arm[3])) + corr
	f.elbow_to("right", e + perp * 0.3)
	# the palm: down and a little to his left, square to the hand's way (up
	# the timber, that's towards it)
	var pw := (f.to_world(MARKS_PALM_WAY) - f.to_world(Vector3.ZERO)).normalized()
	var pd := pw - a * pw.dot(a)
	if pd.length() < 0.05:
		pd = -out - a * (-out).dot(a)
	if turn_in:
		f.palm("right", pd, MARKS_BLEND, 1.0, false, a)
	else:
		f.palm_to("right", pd, a)
	return is_equal_approx(d, d0)


## His fingertips from `from` to `goal` (world) over `secs`, the arm worked
## out every frame on the way (_aim_hand), lifting `lift` off the timber
## between; then held `settle`. All the way, the reach's point is moved by
## how far the fingertips were drawn from where they were asked the frame
## before (MARKS_CORR_GAIN of it a frame, the sum kept from mark to mark,
## "mark_corr"): put right only once they'd stopped on a mark, what had put
## them right on the last mark took them 1.6 cm into the timber on the way
## to the next.
static func _marks_glide(w: World, f: Figure3D, from: Vector3, goal: Vector3, out: Vector3, secs: float, settle: float, lift: float) -> void:
	var to: Node3D = w.get_meta("mark_hand") if w.has_meta("mark_hand") else null
	var corr: Vector3 = w.get_meta("mark_corr") if w.has_meta("mark_corr") else Vector3.ZERO
	var seen := _arm_watch(f)
	var arm := _arm_lengths(f)
	if to == null or not is_instance_valid(to):
		to = Node3D.new()
		w.add_child(to)
		w.set_meta("mark_hand", to)
		_aim_hand(f, seen, arm, from, out, to, corr, true)
		f.reach(null, to, minf(secs, MARKS_BLEND))
	var t := 0.0
	var asked := Vector3.INF   # (where the fingertips were asked last frame, if his arm goes there)
	while t < secs + settle and is_instance_valid(to) and is_instance_valid(f):
		await w.get_tree().process_frame
		if not is_instance_valid(to) or not is_instance_valid(f):
			break
		t += w.get_process_delta_time()
		var k := clampf(t / maxf(secs, 0.01), 0.0, 1.0)
		k = 0.5 - 0.5 * cos(k * PI)
		if asked != Vector3.INF and seen[2] != Vector3.INF:
			corr = (corr + (asked - (seen[2] as Vector3)) * MARKS_CORR_GAIN).limit_length(MARKS_CORR_MAX)
		var at := from.lerp(goal, k) + out * lift * sin(k * PI)
		asked = at if _aim_hand(f, seen, arm, at, out, to, corr) else Vector3.INF
	_arm_unwatch(seen)
	w.set_meta("mark_corr", corr)
	w.set_meta("mark_tip", goal)
	w.set_meta("mark_out", out)


## The marks he presses, the easiest first (the note over MARKS_ELBOW_WAY):
## [0] is the one kept for after the line.
static func _marks_for(f: Figure3D, marks: Array, cask: Node3D) -> Array:
	var sh := f.bone_pos("RightArm")
	var work := sh + Vector3.DOWN * MARKS_WORK * f.stature()
	var picked: Array = []
	for m: MeshInstance3D in marks:
		var p := m.global_position
		var along := m.global_transform.basis.z.cross(Vector3.UP).normalized()   # (along the timber)
		if cask != null and is_instance_valid(cask) and p.y < cask.global_position.y + AshfordVillage.BARREL_HALF + 0.05 \
				and absf((p - cask.global_position).dot(along)) < MARKS_CASK:
			continue
		if p.y > sh.y + 0.05 and absf((p - f.global_position).dot(along)) < MARKS_FACE:
			continue
		picked.append(m)
	picked.sort_custom(func(a: MeshInstance3D, b: MeshInstance3D) -> bool:
		return a.global_position.distance_to(work) < b.global_position.distance_to(work))
	return picked


## Where his fingertips start from for the first mark and go back to after
## the last: where his hand hangs in his clip, as it's drawn (so the reach
## comes on with his hand where it already is, and lets go of it there: from
## a point of its own in front of his ribs, a hand's length from his
## shoulder, the arm folded shut to get there and the elbow stood out a
## forearm behind his back). Kept under the world's "mark_home". If it can't
## be read: under his shoulder, MARKS_IN towards the timber and MARKS_DROP
## down.
static func _marks_home(w: World, f: Figure3D, out: Vector3) -> Vector3:
	if w.has_meta("mark_home"):
		return w.get_meta("mark_home")
	var seen := _arm_watch(f)
	for k in 2:   # (a frame drawn with the watch on)
		await w.get_tree().process_frame
	var home: Vector3 = seen[5]
	_arm_unwatch(seen)
	if home == Vector3.INF and is_instance_valid(f):
		home = f.bone_pos("RightArm") - out * MARKS_IN * f.stature() + Vector3.DOWN * MARKS_DROP * f.stature()
	w.set_meta("mark_home", home)
	return home


## His fingers to a mark: from where his hand hangs for the first
## (_marks_home), from the last mark for the next, lifted off the timber
## between. _marks_done() takes his hand back.
static func _press_mark(w: World, f: Figure3D, m: MeshInstance3D, secs: float) -> void:
	var out := m.global_transform.basis.z.normalized()   # (the marks face out of the timber)
	var goal := m.global_position + out * MARKS_OFF
	var first := not w.has_meta("mark_tip")
	var from: Vector3 = await _marks_home(w, f, out) if first else w.get_meta("mark_tip")
	if not is_instance_valid(f):
		return
	await _marks_glide(w, f, from, goal, out, secs, MARKS_SETTLE, 0.0 if first else MARKS_LIFT)


## His hand off the marks (the fingertips back off the timber the way they
## came, his arm with them, so it goes back to the clip from clear of it),
## his arm his own again, and the point gone once it's off.
static func _marks_done(w: World, f: Figure3D) -> void:
	var old = w.get_meta("mark_hand") if w.has_meta("mark_hand") else null
	if old != null and is_instance_valid(old) and w.has_meta("mark_tip"):
		var tip: Vector3 = w.get_meta("mark_tip")
		var out: Vector3 = w.get_meta("mark_out") if w.has_meta("mark_out") else Vector3.RIGHT
		await _marks_glide(w, f, tip, await _marks_home(w, f, out), out, 0.4, 0.0, 0.0)
	_bram_hand_back(f)
	await Cine.wait(w, 0.45)
	if old != null and is_instance_valid(old):
		(old as Node).queue_free()
	for k in ["mark_hand", "mark_corr", "mark_tip", "mark_out", "mark_home"]:
		if w.has_meta(k):
			w.remove_meta(k)


## P3b · That Day (v7): the cellar, the lamp low. Bram at the back wall behind
## the ale casks, cutting marks into the old timber and pressing his thumb
## into each (each glows and goes dark); the player packing a satchel by the
## steps: bread, a flint, a spare shirt, the white card in a handkerchief.
static func that_day(w: World) -> void:
	knife_stopped = false
	var v := village(w)
	await Cine.begin(w)
	await Cine.fade(w, 1.0, 0.01)
	var r := cellar(v)
	InnRooms.inside(v)
	_only(w, ["bram", "player"])
	var wall: Vector3 = r.marks_at
	# (8 November, Gary: "his body is going through the stairs": the
	# cellar's `stairs` point is the staircase's middle, and the player
	# packed half a metre west of it, stood in its bottom steps. PACK_AT,
	# SATCHEL_AT: beside the steps' foot. And Bram: at the timber beside the
	# cask, MARKS_KNEEL, not a metre off the marks with the cask between.)
	var kneel_at := wall + MARKS_KNEEL
	Cine.place(w, "bram", kneel_at, kneel_at + Vector3(-1, 0, 0))
	var pack: Vector3 = (r.stairs as Vector3) + PACK_AT
	Cine.place(w, "player", pack, pack + Vector3(-1, 0, 0))
	# down on his knees at the wall (both knees: MARKS_KNEEL), behind the
	# caption's black
	var bf = Cine.fig(w, "bram")
	var held: Array = []   # (what's put in their hands for the scene, taken back at its end)
	if bf is Figure3D:
		(bf as Figure3D).kneel(0.8, MARKS_LEAN, true)
		# (3 December, the critic's third review, 13: the script's knife, in
		# his left hand; his right thumb presses each mark)
		held.append(_in_hand(bf as Figure3D, _knife(), "left", KNIFE_IN_PALM))
		(bf as Figure3D).close_hand("left", 0.75, 0.01)
	# the lamp down on the cask's head, lit
	var lamp := r.get("lamp") as Node3D
	if lamp != null:
		lamp.visible = true
	# (Bram in his old coat, made now behind the black and kept hidden on him
	# till the apron comes off: made as it went on, the model's loading
	# stopped the picture for 1.7 s on the bot's machine)
	if Figure3D.has_model("bram_coat") and not Figure3D.bram_in_coat():
		var cd := Figure3D.new().setup("bram_coat")
		cd.set_meta("is_bram", true)
		cd.visible = false
		Cine.body(w, "bram").add_child(cd)
		r["coat_doll"] = cd
	await Cine.caption(w, "That day")
	# (18 December, the afternoon check's 5, Gary's yes: it opens on the old
	# coat on its peg by the cask, unworn, so the coat That Day's end takes
	# down is one the player has seen; the stairs shot it set was replaced
	# the same frame, never seen)
	# (19 December, the night check's suggestion 1, Gary's yes: about 3 s, 2 of
	# them at full light, with a slow push-in; it was 1 s at full light)
	coat_seen(w, r)
	Cine.fade(w, 0.0, 0.8)
	await Cine.wait(w, 3.0)
	var marks: Array = r.marks
	# from the north-west corner, down the timber past the cask: Bram at the
	# marks side on, his face and his hand on them (from the north-east the
	# cask hid him; from behind, all you saw was his back)
	Cine.shot(w, wall + Vector3(-0.15, 1.3, -1.15), wall + Vector3(-0.3, 1.0, 0.5), 42.0)
	await Cine.wait(w, 1.1)   # (down on his knees: where his shoulder is then)
	# the marks nearest his hand (MARKS_PRESSED), pressed in turn, his
	# fingers to each (8 November: he reached for the last five cut, a metre
	# off, through the cask, his arm locked straight at them; 11 November:
	# his fingers, not his palm laid flat, the note over MARKS_ELBOW_WAY).
	# (the player's own mark, the last, chosen first and kept out of his:
	# 3 December, evening, he had taken the one level with the lamp on their
	# side of the cask, and theirs went up to the one over it)
	var mine := _mark_nearest(marks, wall + MARK_MINE_AT, [])
	var press: Array = marks.slice(0, MARKS_PRESSED)
	var last: MeshInstance3D = marks[marks.size() - 1]   # (pressed after the line)
	if bf is Figure3D:
		var easy := _marks_for(bf as Figure3D, marks, r.get("cask") as Node3D)
		easy.erase(mine)
		if easy.size() > MARKS_PRESSED:
			last = easy[0]
			press = easy.slice(1, 1 + MARKS_PRESSED)
	var first := true
	for m: MeshInstance3D in press:
		if bf is Figure3D:
			await _press_mark(w, bf as Figure3D, m, 0.7 if first else 0.45)
		first = false
		_mark_glow(w, m, 0.9)
		await Cine.wait(w, 0.5)
	if bf is Figure3D:
		await _marks_done(w, bf as Figure3D)
	# the satchel by the steps (3 December, the critic's third review, 13):
	# the player down on both knees over it, bent to it, its flap thrown
	# back; the bread, the flint and the shirt laid out beside it, and the
	# white card in its handkerchief. Each is tapped and their hand goes to
	# it and puts it in (_pack_satchel); the card goes into the inside pocket
	# of their coat. From the south, low, the two of them and the steps'
	# foot behind.
	var sat := satchel(v)
	sat.global_position = r.stairs + SATCHEL_AT + Vector3(0, BENCH_H, 0)
	# (lying across in front of them, its hinge on their side, so the flap
	# opens towards them and the camera across the bench sees into its mouth;
	# turned the other way the open flap stood up between them)
	sat.rotation = Vector3(0, -PI * 0.5, 0)
	sat.visible = true
	_flap(w, sat, true, 0.01)
	var things := _pack_things(v, sat)
	Cine.shot(w, sat.global_position + PACK_CAM, sat.global_position + PACK_LOOK, PACK_LENS)
	var pf = w.player_doll
	if pf is Figure3D:
		(pf as Figure3D).kneel(0.6, PACK_LEAN, true)
	await Cine.wait(w, 1.2)
	await _pack_satchel(w, sat, things)
	await Cine.say(w, "", "[i]The white card last, wrapped in a handkerchief, buttoned into the inside pocket.[/i]")

	if pf is Figure3D:
		(pf as Figure3D).release(0.5)
	# he turns on his knees from the timber for it, MARKS_TURN to his right,
	# and the camera in the north-west corner, past the cask, has his face
	# (from the middle of the room, or behind or beside him, the cask hid it
	# all; turned right round to the player, his feet went into the timber)
	Cine.look(w, "bram", kneel_at + Vector3(-1, 0, 0).rotated(Vector3.UP, -MARKS_TURN))
	Cine.shot(w, wall + Vector3(-0.15, 1.3, -1.3), kneel_at + Vector3(0, 0.9, 0), 36.0)
	# (3 December, the critic's 21: the twenty-two mean something: a mark for
	# every roof in Ashford, which Krell's twenty-two notes echo at dusk)
	# (17 December, the critic's 19: he shut the door on it at sunset; if the
	# player found the marks then, he answers now without being asked)
	if Game.flag("cellar_marks"):
		await Cine.say(w, "bram", String(w.area.MARKS_COUNTED.say))
	await Cine.say(w, "bram", "Twenty-two marks. One for every roof in Ashford. I cut them the year we came, and I've never once had to use them.")
	# (3 December, the critic's 19: the last mark is the player's: it glows
	# until tapped, then they go over and kneel beside him at the timber and
	# press it themselves, on the cask's other side from him)
	Cine.look(w, "bram", kneel_at + Vector3(-1, 0, 0))
	var mine_at := wall + MARK_MINE_KNEEL
	# (theirs, chosen before his: by the cask on their side, level with its lamp)
	Cine.shot(w, wall + MARK_MINE_CAM, wall + MARK_MINE_LOOK, 36.0)
	await AshfordP1.use(w, mine, "ward_mark", 0.0, Vector3.INF, 0.3)
	if pf is Figure3D:
		# (round the bench's end, not through it)
		await Cine.path(w, "player", [pack + Vector3(0.0, 0, -0.75), mine_at], 1.1)
		Cine.look(w, "player", mine_at + Vector3(-1, 0, 0))
		await Cine.wait(w, 0.3)
		var fig := pf as Figure3D
		fig.kneel(0.6, MARKS_LEAN, true)
		await Cine.wait(w, 0.5)
		var tip := Node3D.new()
		mine.get_parent().add_child(tip)
		tip.global_position = mine.global_position + mine.global_transform.basis.z.normalized() * MARKS_OFF
		# (their left hand: the mark is on Bram's side of them)
		fig.reach(tip, null, 0.6)
		fig.palm("left", (mine.global_position - tip.global_position).normalized(), 0.6, 0.6, false, Vector3.UP)
		await Cine.wait(w, 0.65)
		_mark_glow(w, mine, 1.6)
		# (3 December, the critic's third review, 13: and all twenty-two
		# glow together for a breath, one small light for every roof, then
		# go dark)
		await Cine.wait(w, 0.35)
		_marks_breathe(w, r)
		await Cine.wait(w, BREATHE_UP + BREATHE_HOLD + 0.3)
		fig.let_go(0.4)
		fig.palm("left", Vector3.ZERO, 0.4)
		await Cine.wait(w, 0.4)
		tip.queue_free()
		# (and stays down on their knees beside him through his line)
	else:
		_mark_glow(w, mine, 1.2)
		await Cine.wait(w, 0.35)
		_marks_breathe(w, r)
		await Cine.wait(w, BREATHE_UP + BREATHE_HOLD + 0.3)
	await Cine.say(w, "bram", "Sundown. We go at sundown.")
	# (3 December, the critic's third review, 13: the choice as a two-shot
	# from the side, both faces in the lamplight: the two of them on their
	# knees turned to each other, the cask and its lamp between them; Bram
	# at a peg with his knife as he waits for what the player will ask)
	var whittle: Tween = null
	var talk_b := wall + TALK_BRAM
	var talk_p := wall + TALK_PLAYER
	Cine.place(w, "bram", talk_b, talk_p)
	Cine.place(w, "player", talk_p, talk_b)
	Cine.shot(w, wall + TALK_CAM, wall + TALK_LOOK, TALK_LENS)
	if bf is Figure3D:
		whittle = _whittle(w, bf as Figure3D, held)
	await Cine.wait(w, 0.8)
	# (17 December, the build check's 8: both questions can be asked, as
	# questions come back everywhere; the basket's knock comes after both,
	# so it answers "They'll be all right.")
	await Cine.ask(w, ["Where does it come out?", "Will they be all right? Tam, Nell, Tilly..."], func(c: int) -> void:
		if c == 0:
			await Cine.say(w, "bram", "The far side of the hill, under the thorn trees. Nobody's walked that bank in a generation.")
		else:
			# the knife stops
			if whittle != null and whittle.is_valid():
				whittle.kill()
			knife_stopped = true
			if bf is Figure3D:
				(bf as Figure3D).eyes_on(w.player.global_position + Vector3(0, 0.9, 0))
			await Cine.wait(w, 0.9)
			await Cine.say(w, "bram", "Ironvault wants roofs and a card. It doesn't want a village full of corpses: corpses don't pay interest.")
			await Cine.wait(w, 0.6)
			await Cine.say(w, "bram", "They'll be frightened. They'll be all right."))
	# (17 December, the critic's Prologue 2: a knock at the street hatch, and
	# a basket nobody left)
	if whittle != null and whittle.is_valid():
		whittle.kill()
	await _basket(w, v, sat, bf, wall)
	await _apron_off(w, r, held)
	bf = Cine.fig(w, "bram")
	await Cine.fade(w, 1.0, 1.0)
	if whittle != null and whittle.is_valid():
		whittle.kill()
	for h in held:
		if is_instance_valid(h):
			(h as Node).queue_free()
	if bf is Figure3D:
		var bfig := bf as Figure3D
		bfig.let_go(0.01)
		bfig.close_hand("left", 0.0, 0.01)
		bfig.close_hand("right", 0.0, 0.01)
		bfig.eyes_on(null)
	if lamp != null:
		lamp.visible = false
	sat.visible = false
	var hung := _hung_lantern(r.root as Node3D)
	if hung != null:
		hung.visible = true
	w.area.call("_stand", w, "bram", 0.01)
	w.area.call("_stand", w, "player", 0.01)   # (off their knees before dusk)
	await Cine.caption(w, "Dusk")


# ============================================================= the cellar ===

## The Crooked Lantern's cellar as v7 has it: no fire upstairs; the ale casks
## along the west wall; behind the standing casks in the corner, a stretch of
## old timber with Bram's twenty-two Ward marks in it, and the tunnel's mouth
## behind it (a cask rolls aside).
static func cellar(v: AshfordVillage) -> Dictionary:
	var r := InnRooms.cellar(v)
	if r.has("marks"):
		return r
	var root: Node3D = r.root
	# the fire upstairs and its smoke (v3's burning night) are put out
	for c in root.get_children():
		if c is OmniLight3D and (c as OmniLight3D).light_color.g < 0.5:
			(c as OmniLight3D).light_energy = 0.0
			for fl in v.flicker_lights:
				if fl[0] == c:
					fl[1] = 0.0
		elif c is GPUParticles3D:
			(c as GPUParticles3D).emitting = false
			(c as Node3D).visible = false
	# the chest's boxes stay in the shelter in the Thornwood now
	for b in r.boxes:
		(b as Node3D).visible = false
	# the timber at the back wall, south of the barrels, and the marks
	var W := 6.5
	var tx := -W * 0.5 + 0.05
	var timber := Node3D.new()
	timber.name = "WardTimber"
	root.add_child(timber)
	# (4 December, the critic's fourth review, 10: "the timber the marks are
	# cut into is a smooth red, so the runes read as a print on a curtain".
	# Old wood now: dark brown, its grain cut into it, each upright a shade of
	# its own, with a gap between them)
	for k in 5:
		# (a first pass, coarse grain cut deep, read as orange curtains in the
		# lamp: finer, shallower, and browner)
		var tm := v.shader_mat("wood", {"wood_a": Color(0.2, 0.14, 0.09).lerp(Color(0.17, 0.125, 0.085), float(k % 2)),
			"wood_b": Color(0.085, 0.058, 0.038), "grain_axis": Vector3(0, 1, 0), "bump_k": 0.9, "grain_k": 1.5})
		v.box(timber, Vector3(0.08, 1.9, 0.255), Vector3(tx, 0.95, 1.05 + k * 0.28), tm)
	# (3 December, the critic's third review, 13: "Bram's marks are small
	# cuts in the old timber, as the script has them, with the lamp on the
	# wood so they can be seen". They were his seal's own sign drawn in
	# light, there only while they glowed. Now each is a small ward rune cut
	# into the wood, always there: dark in its cut, the fresh wood pale along
	# its lip (MARK_CUT), each a little askew; and over it the same rune in
	# light (the mark itself, `marks`), dark until pressed.)
	var cut_mat := StandardMaterial3D.new()
	cut_mat.albedo_texture = _mark_cut_tex()
	cut_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	cut_mat.alpha_scissor_threshold = 0.3
	cut_mat.roughness = 0.9
	# (4 December, the critic's fourth review, 10: cuts that catch the lamp
	# before they glow: their walls sloping into the wood)
	cut_mat.normal_enabled = true
	cut_mat.normal_texture = _mark_cut_normal()
	cut_mat.normal_scale = 1.4
	var mark_mat := StandardMaterial3D.new()
	mark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mark_mat.albedo_color = Color(MARK_GLOW_COL.r, MARK_GLOW_COL.g, MARK_GLOW_COL.b, 0.0)
	mark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mark_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mark_mat.albedo_texture = _mark_glow_tex()
	var mrng := RandomNumberGenerator.new()
	mrng.seed = 2222
	var marks: Array = []
	for i in 22:
		var at := Vector3(tx + 0.045, 0.35 + float(i % 6) * 0.26 + mrng.randf_range(-0.03, 0.03), 1.05 + float(i / 6) * 0.3 + 0.04 * float(i % 2))
		var tilt := mrng.randf_range(-0.14, 0.14)
		var k := mrng.randf_range(0.85, 1.1)
		var cut := MeshInstance3D.new()
		var cq := QuadMesh.new()
		cq.size = Vector2(MARK_CUT, MARK_CUT) * k
		cut.mesh = cq
		cut.material_override = cut_mat
		cut.position = at
		cut.rotation = Vector3(0, PI * 0.5, tilt)
		cut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		timber.add_child(cut)
		var mi := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(MARK_CUT, MARK_CUT) * k * 1.6
		mi.mesh = q
		mi.material_override = mark_mat.duplicate()
		mi.position = at + Vector3(0.004, 0, 0)
		mi.rotation = Vector3(0, PI * 0.5, tilt)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		timber.add_child(mi)
		marks.append(mi)
	# the lamp set down on the cask's head, on the timber and the marks, and
	# on the two of them at it (lit for That Day only: `lamp`)
	var lamp := _hand_lamp(v)
	lamp.position = Vector3(tx + 0.42, AshfordVillage.BARREL_HALF * 2.0 + 0.012, 1.45)
	lamp.visible = false
	root.add_child(lamp)
	# the glow of the marks together on the wood (_marks_breathe)
	var all_glow := OmniLight3D.new()
	all_glow.name = "MarksGlow"
	all_glow.light_color = MARK_GLOW_COL
	all_glow.light_energy = 0.0
	all_glow.omni_range = 1.6
	all_glow.shadow_enabled = false
	all_glow.position = Vector3(tx + 0.4, 1.0, 1.55)
	root.add_child(all_glow)
	# the cask that stands in front of the tunnel's mouth, and the dark behind it
	var cask := v.make_barrel()
	cask.position = Vector3(tx + 0.55, AshfordVillage.BARREL_HALF, 1.6)
	root.add_child(cask)
	var mouth := v.box(root, Vector3(0.06, 1.5, 0.95), Vector3(tx + 0.02, 0.75, 1.6), v.mats.dark)
	mouth.visible = false
	r["marks"] = marks
	r["lamp"] = lamp
	r["marks_glow"] = all_glow
	r["marks_at"] = root.to_global(Vector3(tx + 0.4, 0, 1.6))
	r["cask"] = cask
	r["mouth"] = mouth
	r["mouth_at"] = root.to_global(Vector3(tx + 0.3, 0, 1.6))
	_coat_pegs(v, root, r)
	return r


## Two pegs in the south wall by the cask: Bram's old coat on the far one
## (the coat he came down off the Shards in, the crowns memory's), the near
## one empty until That Day's end, when his apron goes on it (_apron_off).
const PEG_APRON := Vector3(-2.2, 1.62, 2.72)
const PEG_COAT := Vector3(-1.82, 1.62, 2.72)
const APRON_STAND := Vector3(-2.05, 0, 2.28)
## Where his hand's laid on its strap, off the peg.
const STRAP_HAND := Vector3(0.05, -0.25, -0.065)
## (the build check's G4: from (-0.7, 1.55, 0.9), 1.9 m off, it opened on
## the two of them cut at the neck by the barrel: further back and higher)
const APRON_CAM := Vector3(-0.45, 1.85, 0.25)
const APRON_CAM_LOOK := Vector3(-2.0, 1.45, 2.55)
## That Day opens on the old coat on its peg, from the room (the afternoon
## check's 5), square on to it (the morning check's G8: from its left, Bram's
## white shirt at the marks was the brightest thing in the corner; square on,
## a sliver of it still showed at the edge, so 12 cm away from him).
const COAT_SEEN_CAM := Vector3(0.12, -0.3, -1.65)
## Where it looks: 40 cm below the peg (the morning check's G9: at 50, the
## push took both pegs off the top of the frame).
const COAT_SEEN_LOOK := Vector3(0.12, -0.4, 0)
## How far its slow push-in goes toward the coat (of the way there: a few
## centimetres, about 15).
const COAT_SEEN_PUSH := 0.09
## The push's length: a touch under the shot's 3 s, so the cut doesn't cut it
## short (the morning check's G12).
const COAT_SEEN_SECS := 2.9
## (the build check's 2: from the side, wider, his hand on its strap; the
## close-up on the apron, APRON_CLOSE, is now just the moment he changes)
const APRON_CLOSE := Vector3(0.62, -0.12, -1.55)
const APRON_SIDE_CAM := Vector3(-3.1, 1.5, 1.75)
const APRON_SIDE_LOOK := Vector3(-2.08, 1.38, 2.6)   # (the afternoon check's G6: it cut his face at the top)
# (in front of the chest: they stood in it, up to the knees, below the picture.
# 28 December)
const APRON_OUT_BRAM := Vector3(0.5, 0, -0.8)
const APRON_OUT_PLAYER := Vector3(0.95, 0, -1.15)

static func _coat_pegs(v: AshfordVillage, root: Node3D, r: Dictionary) -> void:
	var peg_mat := v.shader_mat("wood", {"wood_a": Color(0.16, 0.11, 0.07), "wood_b": Color(0.08, 0.055, 0.035)})
	for p in [PEG_APRON, PEG_COAT]:
		v.box(root, Vector3(0.035, 0.035, 0.1), p + Vector3(0, 0, -0.03), peg_mat)
	# the apron: his own (the build check's 2: the hung one read as a red bag,
	# not the apron he'd worn all day). Its leather is the apron's own, cut
	# from his atlas (bram_apron_leather.png, the pocket with it), on a bib and
	# a skirt hanging in three folds, with his belt and its buckle, the neck
	# strap over the peg and the ties loose.
	var apron := Node3D.new()
	apron.name = "BramsApron"
	root.add_child(apron)
	var tex := _apron_tex()
	var backing := v.shader_mat("leather", {"col_a": Color(0.3, 0.165, 0.1), "col_b": Color(0.16, 0.085, 0.05)})
	var strap := v.shader_mat("leather", {"col_a": Color(0.14, 0.085, 0.05), "col_b": Color(0.07, 0.04, 0.025)})
	var a := PEG_APRON
	for sx in [-1.0, 1.0]:
		v.box(apron, Vector3(0.022, 0.15, 0.006), a + Vector3(sx * 0.07, -0.07, -0.02), strap, Vector3(0, 0, sx * 0.5))   # (the neck strap)
	v.box(apron, Vector3(0.25, 0.27, 0.008), a + Vector3(0, -0.275, -0.02), backing)   # (the bib)
	_apron_face(apron, tex, Vector2(0.25, 0.27), a + Vector3(0, -0.275, -0.0245), Vector3.ZERO, [0.2, 0.8, 0.0, 0.3])
	# the skirt, in three panels a little turned: it hangs in folds off the peg
	var folds := [[-0.155, 0.16, 0.12, 0.0], [0.0, 0.17, -0.05, 0.333], [0.155, 0.16, 0.1, 0.666]]
	for f in folds:
		var at: Vector3 = a + Vector3(f[0], -0.66, -0.03 - absf(f[2]) * 0.06)
		var rot := Vector3(0.035, f[2], 0)
		v.box(apron, Vector3(f[1], 0.52, 0.01), at, backing, rot)
		_apron_face(apron, tex, Vector2(f[1], 0.52), at + Basis.from_euler(rot) * Vector3(0, 0, -0.0055), rot, [f[3], f[3] + 0.333, 0.3, 1.0])
	v.box(apron, Vector3(0.5, 0.042, 0.018), a + Vector3(0, -0.405, -0.034), strap)   # (his belt)
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.52, 0.41, 0.24)
	brass.metallic = 0.85
	brass.roughness = 0.38
	var bk := a + Vector3(0.07, -0.405, -0.046)
	for e in [[Vector3(0.056, 0.008, 0.008), Vector3(0, 0.024, 0)], [Vector3(0.056, 0.008, 0.008), Vector3(0, -0.024, 0)],
			[Vector3(0.008, 0.056, 0.008), Vector3(0.024, 0, 0)], [Vector3(0.008, 0.056, 0.008), Vector3(-0.024, 0, 0)]]:
		v.box(apron, e[0], bk + e[1], brass)   # (the buckle)
	v.box(apron, Vector3(0.014, 0.4, 0.006), a + Vector3(-0.255, -0.6, -0.03), strap, Vector3(0, 0, 0.1))   # (the ties, hanging loose)
	v.box(apron, Vector3(0.014, 0.34, 0.006), a + Vector3(0.26, -0.57, -0.032), strap, Vector3(0, 0, -0.16))
	apron.visible = false
	# the coat: long, heavy, brown wool (bram_coat's own brown), hung by its
	# collar. (The build check's G6: a flat dark slab with stepped edges. Now
	# a collar over the peg, the shoulders falling away from it, the body in
	# three folds with its fronts open at the top and its hem not quite level,
	# and the sleeves hanging a little forward.)
	var coat := Node3D.new()
	coat.name = "BramsOldCoat"
	root.add_child(coat)
	# (the night check's G3: darker, toward the coat he wears; in the apron's
	# red-brown it read as the apron)
	var wool := v.shader_mat("leather", {"col_a": Color(0.2, 0.155, 0.13), "col_b": Color(0.1, 0.078, 0.065),
		"rough_lo": 0.86, "rough_hi": 0.97, "sheen": 0.1})
	var seam := v.shader_mat("leather", {"col_a": Color(0.13, 0.1, 0.085), "col_b": Color(0.07, 0.055, 0.045),
		"rough_lo": 0.86, "rough_hi": 0.97, "sheen": 0.1})
	var c := PEG_COAT
	# (18 December, Gary's "we'll build model of the coat": his model, once
	# it's in, hung by its collar from the peg in place of this one)
	if _coat_model(coat, c):
		coat.visible = not Figure3D.bram_in_coat()
		r["coat"] = coat
		_coat_pegs_end(apron, coat, r)
		return
	v.box(coat, Vector3(0.2, 0.09, 0.07), c + Vector3(0, -0.04, -0.04), seam)   # (the collar over the peg)
	for sx in [-1.0, 1.0]:
		v.box(coat, Vector3(0.2, 0.06, 0.11), c + Vector3(sx * 0.12, -0.12, -0.07), wool, Vector3(0, 0, -sx * 0.5))   # (the shoulders, falling away from the collar)
	for f in [[-0.15, 0.16, 0.1, -0.015], [0.0, 0.17, -0.04, 0.0], [0.15, 0.16, 0.09, 0.02]]:
		v.box(coat, Vector3(f[1], 0.98, 0.05), c + Vector3(f[0], -0.64 + f[3], -0.075 - absf(f[2]) * 0.05), wool, Vector3(0.03, f[2], 0))
		v.box(coat, Vector3(f[1], 0.03, 0.055), c + Vector3(f[0], -1.12 + f[3] * 2.0, -0.09 - absf(f[2]) * 0.05), seam, Vector3(0.03, f[2], 0))   # (the hem)
	for sx in [-1.0, 1.0]:
		v.box(coat, Vector3(0.05, 0.42, 0.02), c + Vector3(sx * 0.07, -0.34, -0.11), seam, Vector3(0, 0, sx * -0.22))   # (the fronts, open at the top)
		v.box(coat, Vector3(0.1, 0.74, 0.1), c + Vector3(sx * 0.255, -0.5, -0.13), wool, Vector3(0.12, 0, sx * 0.05))   # (the sleeves)
		v.box(coat, Vector3(0.105, 0.04, 0.105), c + Vector3(sx * 0.27, -0.87, -0.175), seam, Vector3(0.12, 0, sx * 0.05))   # (a cuff)
	_coat_pegs_end(apron, coat, r)


static func _coat_pegs_end(apron: Node3D, coat: Node3D, r: Dictionary) -> void:
	coat.visible = not Figure3D.bram_in_coat()
	apron.visible = Figure3D.bram_in_coat()
	r["apron"] = apron
	r["coat"] = coat


## Gary's model of the old coat hung by its collar (Tripo, from the prompt in
## the Still to Make list), if it's in: fitted so it's COAT_HANG_H tall with
## the top of its collar at the peg, hanging out from the wall.
const COAT_MODEL := "res://assets/models/ashford/bram_coat_hung.glb"
const COAT_HANG_H := 1.15

static func _coat_model(coat: Node3D, peg: Vector3) -> bool:
	if not ResourceLoader.exists(COAT_MODEL):
		return false
	var inst: Node3D = (load(COAT_MODEL) as PackedScene).instantiate()
	coat.add_child(inst)
	var box := AABB()
	var first := true
	for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var bb := (inst.global_transform.affine_inverse() * mi.global_transform) * mi.get_aabb()
		box = bb if first else box.merge(bb)
		first = false
	if first or box.size.y <= 0.0:
		return true
	var k := COAT_HANG_H / box.size.y
	inst.scale = Vector3.ONE * k
	# (its front, +z in Tripo's models, out of the wall: -z here)
	inst.rotation.y = PI
	var top := Vector3(box.get_center().x, box.end.y, box.get_center().z) * k
	top = Basis(Vector3.UP, PI) * top
	inst.position = peg + Vector3(0, 0.02, -0.06) - top
	return true


## That Day's opening shot: the coat on its peg, the camera easing in (the
## night check's suggestion 1, Gary's yes).
static func coat_seen(w: World, r: Dictionary) -> void:
	var opening: Array = that_day_shots(r)[0]
	Cine.shot(w, opening[0], opening[1], opening[2])
	var o_in: Vector3 = (opening[0] as Vector3).lerp(opening[1] as Vector3, COAT_SEEN_PUSH)
	Cine.drift_tween(w, opening[0], o_in, opening[1], opening[1], COAT_SEEN_SECS, opening[2])


## That Day's cellar shots as it opens: [from, look, lens] each (the stills'
## "barrel" case draws them).
static func that_day_shots(r: Dictionary) -> Array:
	var wall: Vector3 = r.marks_at
	var root: Node3D = r.root
	return [[root.to_global(PEG_COAT + COAT_SEEN_CAM), root.to_global(PEG_COAT + COAT_SEEN_LOOK), 40.0],
		[wall + Vector3(-0.15, 1.3, -1.15), wall + Vector3(-0.3, 1.0, 0.5), 42.0],
		[wall + TALK_CAM, wall + TALK_LOOK, TALK_LENS]]


## His apron's leather, cut from his own atlas: imported when the project's
## been opened in the editor (so in every build), read straight from the file
## before that (the bot's runs).
const APRON_TEX := "res://assets/models/ashford/bram_apron_leather.png"
static var _apron_tex_cache: Texture2D

static func _apron_tex() -> Texture2D:
	if _apron_tex_cache != null:
		return _apron_tex_cache
	if ResourceLoader.exists(APRON_TEX):
		_apron_tex_cache = load(APRON_TEX) as Texture2D
	elif FileAccess.file_exists(APRON_TEX):
		var img := Image.load_from_file(APRON_TEX)
		if img != null:
			img.generate_mipmaps()
			_apron_tex_cache = ImageTexture.create_from_image(img)
	return _apron_tex_cache


## A face of the apron: a part of its leather (`uv`: [u0, u1, v0, v1]) on a
## quad facing out of the wall (-z in the cellar's axes).
static func _apron_face(parent: Node3D, tex: Texture2D, size: Vector2, pos: Vector3, rot: Vector3, uv: Array) -> void:
	var m := StandardMaterial3D.new()
	if tex != null:
		m.albedo_texture = tex
		# (flat to the lamp, straight off the atlas it read orange: the stills)
		m.albedo_color = Color(0.5, 0.45, 0.43)   # (the afternoon check's G7: still redder and brighter than the one he wore)
	else:
		m.albedo_color = Color(0.27, 0.145, 0.09)
	m.uv1_scale = Vector3(float(uv[1]) - float(uv[0]), float(uv[3]) - float(uv[2]), 1.0)
	m.uv1_offset = Vector3(float(uv[0]), float(uv[2]), 0.0)
	m.roughness = 0.74
	var q := QuadMesh.new()
	q.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = m
	mi.transform = Transform3D(Basis.from_euler(rot) * Basis(Vector3.UP, PI), pos)
	parent.add_child(mi)


## That Day's end (18 December, the evening review's 8, Gary's "4 yes": the
## coat is the one he came down off the Shards in): the apron comes off onto
## the near peg, the coat off the far one, and no line. The camera holds on
## the apron as they go for the tunnel; from now on Bram is in his old coat.
static func _apron_off(w: World, r: Dictionary, held: Array = []) -> void:
	var root: Node3D = r.root
	var stand := root.to_global(APRON_STAND)
	var peg := root.to_global(PEG_APRON)
	# (the afternoon check's G2: both up off their knees first; he walked to
	# the peg on them)
	for who in ["bram", "player"]:
		var kf = Cine.fig(w, who)
		if kf is Figure3D:
			hands_down(kf as Figure3D, 0.5)
			(kf as Figure3D).release(0.5)
	await Cine.wait(w, 0.55)
	# (the knife and the peg away, over the cut: he undid his apron with the
	# knife still in his hand, 28 December)
	for h in held:
		if h is Node3D and is_instance_valid(h):
			(h as Node3D).visible = false
	Cine.shot(w, root.to_global(APRON_CAM), root.to_global(APRON_CAM_LOOK), 40.0)
	await Cine.path(w, "bram", [stand], 1.0)
	# (the build check's G5: at the peg itself; a step "into the wall" in the
	# world's axes was into the room, the cellar being turned round)
	Cine.look(w, "bram", peg)
	var bf = Cine.fig(w, "bram")
	var tip := Node3D.new()
	w.add_child(tip)
	tip.global_position = root.to_global(PEG_APRON + STRAP_HAND)
	# (the night check's G2: he starts to unbuckle it, both hands at its
	# buckle, while the hero goes for the coat. His arm was up
	# at the empty peg through the press, and he turned to the coat still in
	# the apron he was meant to have hung.)
	var buckle: Array = []
	if bf is Figure3D:
		buckle = _unbuckle(bf as Figure3D)
	await Cine.wait(w, 1.0)
	# (18 December, the afternoon check's 1, Gary's yes: while he hangs the
	# apron, the hero takes his coat down off the next peg and holds it out
	# to him. One press, no line.)
	await _coat_handed(w, r)
	# behind a cut: the apron on its peg, the coat gone from beside it and on
	# him. (The build check's 2: from the side, his hand on its strap, and
	# leaving it; it was a close-up of the apron alone, studied. In the coat
	# already: in the apron he'd have worn two.)
	(r.apron as Node3D).visible = true
	# (a moment on the apron alone, close, while he changes: the coat's figure
	# stood a frame with its arms out as it came on, and the wide shot saw it.
	# The two of them stand between it and the room, so out of this one: the
	# handover's stills had their backs filling it.)
	Cine.shot(w, peg + APRON_CLOSE, peg + Vector3(0.2, -0.36, 0), 40.0)
	var hpf = Cine.fig(w, "player")
	if hpf is Figure3D:
		(hpf as Figure3D).let_go(0.0)
		(hpf as Figure3D).visible = false
	var of = Cine.fig(w, "bram")
	if of is Figure3D:
		(of as Figure3D).let_go(0.0)
	for hn in buckle:
		if is_instance_valid(hn):
			(hn as Node3D).queue_free()
	if of is Node3D:
		(of as Node3D).visible = false
	# (the coat out of the hero's hands and on Bram, between the shots)
	_coat_back(r)
	Game.set_flag("bram_in_coat")
	var ready = r.get("coat_doll")
	w.swap_npc_look("bram", ready if ready is PaperDoll and is_instance_valid(ready) else null)
	var nf = Cine.fig(w, "bram")
	if nf is Node3D:
		(nf as Node3D).visible = false
	if nf is Figure3D:
		(nf as Figure3D).snap_face(peg - stand)
	if hpf is Figure3D:
		(hpf as Figure3D).snap_face(peg - root.to_global(COAT_STAND))
	await w.get_tree().process_frame
	if nf is Figure3D:
		(nf as Figure3D).reach(tip, null, 0.12)
		# (laid on the strap: left to the reach, his fingers were in the wall)
		(nf as Figure3D).palm("left", root.global_basis.orthonormalized() * Vector3(0, 0, 1), 0.12, 0.5, false, Vector3.UP)
	# (the night check's suggestion 2, Gary's yes: about 1.5 s on the apron
	# alone; 0.8 s was the shortest shot of the beat)
	await Cine.wait(w, 1.4)
	if nf is Node3D:
		(nf as Node3D).visible = true
	if hpf is Node3D:
		(hpf as Node3D).visible = true
	Cine.shot(w, root.to_global(APRON_SIDE_CAM), root.to_global(APRON_SIDE_LOOK), 44.0)
	# (his hand stays on the strap a moment: the afternoon check's 2)
	await Cine.wait(w, 1.5)
	if nf is Figure3D:
		(nf as Figure3D).palm("left", Vector3.ZERO, 0.6)
		(nf as Figure3D).let_go(0.6)
	await Cine.wait(w, 1.3)
	tip.queue_free()
	# (the build check's 1: one look at him in it, the coat he walked out of
	# the Shards in, the child inside it: he does it up, the lamp low on him,
	# the hero at the edge of the picture. No line. (His hands never reached
	# the collar, the afternoon check's G3: the coat done up instead.))
	var ob := root.to_global(APRON_OUT_BRAM)
	var op := root.to_global(APRON_OUT_PLAYER)
	Cine.place(w, "bram", ob, op)
	Cine.place(w, "player", op, ob)
	var to_b := ob - op
	to_b.y = 0.0
	to_b = to_b.normalized()
	var side := to_b.cross(Vector3.UP)
	# (over his shoulder, far enough to the side that his head doesn't cover
	# Bram's face: at 0.42 it did, in the stills)
	# (a little lower, the afternoon check's G4: the cellar's hanging lamp was
	# a blown-out box beside his head)
	# (and his whole head in it, 28 December: the bar across the top had his eyes)
	Cine.shot(w, op - to_b * 0.7 + side * 0.78 + Vector3(0, 1.52, 0), ob + Vector3(0, 1.46, 0) + side * 0.12, 42.0)
	var lamp := Cine.light(w, ob - to_b * 0.55 - side * 0.3 + Vector3(0, 0.7, 0), Color(1.0, 0.66, 0.36), 1.3, 3.0)
	# (the cellar's hanging lantern, beyond him, was a blown-out box at the top
	# of the picture, the afternoon check's G4: dimmed for the shot)
	var hung := _hung_lantern(r.root as Node3D)
	var hung_was: Material = hung.material_override if hung != null else null
	if hung != null and hung_was is StandardMaterial3D:
		var dim := (hung_was as StandardMaterial3D).duplicate() as StandardMaterial3D
		dim.emission_energy_multiplier *= 0.3
		hung.material_override = dim
		hung.visible = false   # (it hangs right in this one: back once it's faded out, that_day)
	await Cine.wait(w, 0.5)
	var cf = Cine.fig(w, "bram")
	if cf is Figure3D:
		await _coat_done_up(w, cf as Figure3D)
	await Cine.wait(w, 1.3)
	if is_instance_valid(lamp):
		lamp.queue_free()
	# (left low: put back at the end of the shot it flared up again before the
	# fade, in the stills; the lamp's "turned low" for the evening anyway)


## The cellar's hanging lantern (InnRooms.cellar: a glass box under the beam).
static func _hung_lantern(root: Node3D) -> MeshInstance3D:
	for c in root.get_children():
		if c is MeshInstance3D and (c as MeshInstance3D).mesh is BoxMesh:
			var bm := (c as MeshInstance3D).mesh as BoxMesh
			if bm.size.is_equal_approx(Vector3(0.18, 0.26, 0.18)):
				return c
	return null


## Where the hero stands to take the coat down (beside Bram at the apron's peg).
const COAT_STAND := Vector3(-1.45, 0, 2.18)
## His hand on its collar, off its peg; and Bram's face as he's handed it, over
## the hero's shoulder.
const COLLAR_HAND := Vector3(0.0, -0.17, -0.14)
const COAT_FACE_CAM := Vector3(-0.72, 1.74, 1.4)
const COAT_FACE_LOOK := Vector3(-1.98, 1.6, 2.26)
## Bram's hands at his apron's buckle, at his waist in front (his pivot's
## space), as he starts to take it off.
const UNBUCKLE := Vector3(0, 0.98, 0.17)


## The hero's press on the old coat, his walk to it, the coat off its peg and
## held up by its shoulders, out to Bram; Bram turns from the peg to it.
## (The stills' first try, a folded bundle of boxes, read as a crate.)
static func _coat_handed(w: World, r: Dictionary) -> void:
	var root: Node3D = r.root
	var at := Node3D.new()
	root.add_child(at)
	at.position = PEG_COAT + Vector3(0, -0.45, -0.12)
	# (the night check's G1: in the device's own words, as the loaf's)
	await AshfordP1.use(w, at, "take_coat", 0.0, Vector3.INF, 0.45)
	at.queue_free()
	await Cine.path(w, "player", [root.to_global(COAT_STAND)], 1.0)
	Cine.look(w, "player", root.to_global(PEG_COAT))
	var pf = Cine.fig(w, "player")
	var grip := Node3D.new()
	w.add_child(grip)
	grip.global_position = root.to_global(PEG_COAT + COLLAR_HAND)
	if pf is Figure3D:
		(pf as Figure3D).reach(null, grip, 0.45)
		(pf as Figure3D).palm("right", root.global_basis.orthonormalized() * Vector3(0, 0, 1), 0.45, 0.4, false, Vector3.UP)
	await Cine.wait(w, 0.75)
	var bb := Cine.body(w, "bram")
	# (28 December, the bot's watch on hands and things: held up between them,
	# the coat went through both of them, and the hero's hand through Bram's
	# back. It's a coat of boxes till Gary's is made, and even his can't fold.
	# So the cut's on his hand at its collar, and what's seen is Bram's face as
	# it's held out to him, close to: the coat's below the picture.)
	(r.coat as Node3D).visible = false
	if bb != null:
		Cine.look(w, "player", bb.global_position)
	if pf is Figure3D:
		(pf as Figure3D).palm("right", Vector3.ZERO, 0.2)
		_hold_out(pf as Figure3D, r)
	grip.queue_free()
	var two: Array = coat_hand_shots(r)[0]
	Cine.shot(w, two[0], two[1], two[2])
	await Cine.wait(w, 0.35)
	# (his hands stay at the buckle as he turns: still taking it off. The night
	# check's suggestion 3, Gary's yes: the turn over about 0.8 s, his eyes on
	# the coat first and then up to the hero, and the shot held about 2.2 s;
	# the turn was over in 0.3 s and the shot 1.6 s)
	var pb := Cine.body(w, "player")
	var bf = Cine.fig(w, "bram")
	if pb != null and bf is Figure3D:
		var bfig := bf as Figure3D
		var held = r.get("coat_held")
		if held is Node3D:
			bfig.eyes_on((held as Node3D).global_position + Vector3(0, -0.2, 0))
		bfig.turn_slow(pb.global_position - bfig.global_position, 0.8)
		await Cine.wait(w, 0.9)
		bfig.eyes_on(pb.global_position + Vector3(0, 1.55, 0))
		await Cine.wait(w, 1.3)
		bfig.eyes_on(null)
	else:
		if pb != null:
			Cine.look(w, "bram", pb.global_position)
		await Cine.wait(w, 2.2)


## Both his hands to his apron's buckle: returns what they reach for.
## (21 December, the body check on his Smart Mesh body, the critic's 1: his
## hands are open and longer than the old Bram's fists, and with the fingers
## pointing ahead as the reach left them, the left hand's went 3 cm into the
## old coat on the next peg for the whole of the unbuckling. Now the palms
## turn in to the buckle, the fingers to each other across it, as hands at a
## buckle are, a little nearer him.)
## (27 December, the bot's watch on hands: on his broader Smart Mesh body that
## put both hands 10 cm into his stomach for the eight seconds it takes: out
## in front of it now)
const UNBUCKLE_IN := -0.085
static func _unbuckle(f: Figure3D) -> Array:
	var out: Array = []
	for sx in [1.0, -1.0]:
		var hn := Node3D.new()
		# (round in front of him to it, not straight there through his hips)
		var to := UNBUCKLE + Vector3(sx * 0.07, 0, -UNBUCKLE_IN)
		f.carry(hn, to + Vector3(sx * 0.2, -0.04, 0.14))
		hn.create_tween().tween_property(hn, "position", to, 0.5).set_delay(0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		out.append(hn)
	f.reach(out[0], out[1], 0.7)
	f.palm("left", Vector3.FORWARD, 0.6, 0.0, true, Vector3(-0.75, -0.66, 0.0))
	f.palm("right", Vector3.FORWARD, 0.6, 0.0, true, Vector3(0.75, -0.66, 0.0))
	return out


## His two hands out in front of him, low, with what he's holding out in them
## (the coat isn't drawn: _coat_handed).
static func _hold_out(f: Figure3D, r: Dictionary) -> void:
	var holder := Node3D.new()
	holder.name = "CoatHeld"
	f.carry(holder, f.hold_point(0.5, 0.6))
	r["coat_held"] = holder
	var lh := Node3D.new()
	var rh := Node3D.new()
	holder.add_child(lh)
	holder.add_child(rh)
	lh.position = Vector3(0.12, 0, 0)
	rh.position = Vector3(-0.12, 0, 0)
	f.reach(lh, rh, 0.3)


## Hands that are out in front of somebody, down to their sides: out past the
## hips and then down (let go of from there, they went straight down through
## them: 28 December).
static func hands_down(f: Figure3D, secs := 0.5) -> void:
	for side: String in ["left", "right"]:
		var was = f._reach_target(side)
		if not (was is Node3D):
			continue
		var from := f.to_own((was as Node3D).global_position)
		var g := f.carry(Node3D.new(), from)
		f._reach(side, g, 0.01)
		var rest := f.hold_point(0.2, 0.88)
		var to := Vector3((0.3 if side == "left" else -0.3) * f.stature(), rest.y, rest.z)
		var tw := g.create_tween()
		# (apart before they're down: one had the knife in it, over the other)
		tw.tween_method(func(k: float) -> void:
			var out := smoothstep(0.0, 0.6, k)
			g.position = Vector3(lerpf(from.x, to.x, out), lerpf(from.y, to.y, smoothstep(0.25, 1.0, k)), lerpf(from.z, to.z, smoothstep(0.4, 1.0, k))), 0.0, 1.0, secs)
		tw.tween_callback(func() -> void:
			if is_instance_valid(f) and f._reach_target(side) == g:
				f._reach(side, null, 0.35))
		tw.tween_interval(0.5)
		tw.tween_callback(g.queue_free)


## The coat back off his hands onto its place by the peg, hidden (it's on Bram).
static func _coat_back(r: Dictionary) -> void:
	var coat: Node3D = r.coat
	coat.visible = false
	var holder = r.get("coat_held")
	if holder is Node3D and is_instance_valid(holder) and coat.get_parent() == holder:
		coat.reparent(r.root as Node3D, false)
		coat.transform = Transform3D.IDENTITY
	if holder is Node3D and is_instance_valid(holder):
		(holder as Node3D).queue_free()
	r.erase("coat_held")


## The coat handed over: [from, look, lens] each. The first is the two-shot
## over the hero's shoulder (the stills' "coat_hand" draws them, with Bram's
## shoulder the other way, the close-up and the side shot after).
static func coat_hand_shots(r: Dictionary) -> Array:
	var root: Node3D = r.root
	var peg := root.to_global(PEG_APRON)
	return [
		[root.to_global(COAT_FACE_CAM), root.to_global(COAT_FACE_LOOK), 26.0],
		[root.to_global(Vector3(-2.75, 1.62, 1.25)), root.to_global(Vector3(-1.6, 1.3, 2.3)), 42.0],
		[peg + APRON_CLOSE, peg + Vector3(0.2, -0.36, 0), 40.0],
		[root.to_global(APRON_SIDE_CAM), root.to_global(APRON_SIDE_LOOK), 44.0],
	]


## Both hands to the coat's front, at his chest, and down it: he does it up.
const COAT_FRONT := 0.3   # (m ahead of him; 0.2 was inside his broader body, 27 December)
static func _coat_done_up(w: World, f: Figure3D) -> void:
	var l := Node3D.new()
	var rr := Node3D.new()
	var y := f.hold_point(0.0, 0.0).y - 0.22
	# (round in front of him to it, and out past his hips after: straight there
	# and straight back, his hands went through his thighs, 28 December)
	f.carry(l, Vector3(0.32, y - 0.1, COAT_FRONT))
	f.carry(rr, Vector3(-0.32, y - 0.1, COAT_FRONT))
	f.reach(l, rr, 0.35)
	var up := w.create_tween().set_parallel(true)
	up.tween_property(l, "position", Vector3(0.06, y, COAT_FRONT), 0.4).set_delay(0.15).set_trans(Tween.TRANS_SINE)
	up.tween_property(rr, "position", Vector3(-0.06, y, COAT_FRONT), 0.4).set_delay(0.15).set_trans(Tween.TRANS_SINE)
	await up.finished
	var down := w.create_tween().set_parallel(true)
	down.tween_property(l, "position:y", y - 0.16, 0.5).set_trans(Tween.TRANS_SINE)
	down.tween_property(rr, "position:y", y - 0.16, 0.5).set_trans(Tween.TRANS_SINE)
	await down.finished
	await Cine.wait(w, 0.2)
	hands_down(f, 0.4)
	await Cine.wait(w, 0.75)
	l.queue_free()
	rr.queue_free()


## The mark nearest `to` that isn't in `skip`.
static func _mark_nearest(marks: Array, to: Vector3, skip: Array) -> MeshInstance3D:
	var best: MeshInstance3D = null
	var bd := INF
	for m: MeshInstance3D in marks:
		if skip.has(m):
			continue
		var d := m.global_position.distance_to(to)
		if d < bd:
			bd = d
			best = m
	return best


## A Ward mark lights up and goes dark (`peak` how bright it gets; `up`,
## `hold`, `down`: how long it takes to light, stays lit, and dies).
static func _mark_glow(w: World, m: MeshInstance3D, peak: float, up := 0.18, hold := 0.0, down := 1.1) -> void:
	var mat := m.material_override as StandardMaterial3D
	if mat == null:
		return
	var c := MARK_GLOW_COL
	var tw := w.create_tween()
	tw.tween_method(func(k: float) -> void:
		mat.albedo_color = Color(c.r, c.g, c.b, k), 0.0, peak, up)
	if hold > 0.0:
		tw.tween_interval(hold)
	tw.tween_method(func(k: float) -> void:
		mat.albedo_color = Color(c.r, c.g, c.b, k), peak, 0.0, down)


## (3 December, the critic's third review, 13) The last mark pressed, and
## all twenty-two glow together for a breath, one small light for every
## roof, then go dark: Bram's line, shown.
const BREATHE_UP := 0.5
const BREATHE_HOLD := 0.9
const BREATHE_DOWN := 1.4
const BREATHE_LIGHT := 1.4

static func _marks_breathe(w: World, r: Dictionary) -> void:
	for m: MeshInstance3D in r.marks:
		_mark_glow(w, m, 1.0, BREATHE_UP, BREATHE_HOLD, BREATHE_DOWN)
	var gl := r.get("marks_glow") as OmniLight3D
	if gl != null:
		var tw := w.create_tween()
		tw.tween_property(gl, "light_energy", BREATHE_LIGHT, BREATHE_UP).set_trans(Tween.TRANS_SINE)
		tw.tween_interval(BREATHE_HOLD)
		tw.tween_property(gl, "light_energy", 0.0, BREATHE_DOWN).set_trans(Tween.TRANS_SINE)
	w.set_meta("marks_breathed", int(w.get_meta("marks_breathed", 0)) + 1)


## The marks: the colour they glow, and how big a cut is (m).
const MARK_GLOW_COL := Color(0.62, 0.7, 1.0)
const MARK_CUT := 0.06


## A ward rune (a stave with two arms raised from its middle, and a short
## foot) as three strokes in a texture's own 0..1 square: [from, to].
const MARK_STROKES := [
	[Vector2(0.5, 0.86), Vector2(0.5, 0.14)],
	[Vector2(0.5, 0.48), Vector2(0.22, 0.2)],
	[Vector2(0.5, 0.48), Vector2(0.78, 0.2)],
	[Vector2(0.4, 0.86), Vector2(0.6, 0.86)],
]

static var _cut_tex: Texture2D
static var _glow_tex: Texture2D

static func _stroke_d(p: Vector2) -> float:
	var best := INF
	for st in MARK_STROKES:
		var a: Vector2 = st[0]
		var b: Vector2 = st[1]
		var ab := b - a
		var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		best = minf(best, p.distance_to(a + ab * t))
	return best


## The cut: dark in its groove, the fresh wood pale along its upper lip.
static func _mark_cut_tex() -> Texture2D:
	if _cut_tex != null:
		return _cut_tex
	var n := 64
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var p := Vector2((x + 0.5) / n, (y + 0.5) / n)
			var d := _stroke_d(p)
			var d_lip := _stroke_d(p + Vector2(0.025, 0.03))
			var c := Color(0, 0, 0, 0)
			if d < 0.035:
				c = Color(0.09, 0.055, 0.03, 1.0)
			elif d_lip < 0.04:
				c = Color(0.7, 0.55, 0.36, 0.95)
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	_cut_tex = ImageTexture.create_from_image(img)
	return _cut_tex


## The cuts' walls, as a normal map: the wood sloping down into each stroke.
static var _cut_nrm: Texture2D
static func _mark_cut_normal() -> Texture2D:
	if _cut_nrm != null:
		return _cut_nrm
	var n := 64
	var hgt := PackedFloat32Array()
	hgt.resize(n * n)
	for y in n:
		for x in n:
			var d := _stroke_d(Vector2((x + 0.5) / n, (y + 0.5) / n))
			hgt[y * n + x] = smoothstep(0.0, 0.05, d)
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var hx := hgt[y * n + mini(x + 1, n - 1)] - hgt[y * n + maxi(x - 1, 0)]
			var hy := hgt[mini(y + 1, n - 1) * n + x] - hgt[maxi(y - 1, 0) * n + x]
			var nv := Vector3(-hx * 2.5, -hy * 2.5, 1.0).normalized()
			img.set_pixel(x, y, Color(nv.x * 0.5 + 0.5, nv.y * 0.5 + 0.5, nv.z * 0.5 + 0.5, 1.0))
	img.generate_mipmaps()
	_cut_nrm = ImageTexture.create_from_image(img)
	return _cut_nrm


## The rune in light: its strokes bright, a soft glow round them.
static func _mark_glow_tex() -> Texture2D:
	if _glow_tex != null:
		return _glow_tex
	var n := 96
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			# (the quad is 1.6 times the cut's: the strokes in its middle)
			var p := (Vector2((x + 0.5) / n, (y + 0.5) / n) - Vector2(0.5, 0.5)) * 1.6 + Vector2(0.5, 0.5)
			var d := _stroke_d(p)
			var core := 1.0 - smoothstep(0.02, 0.045, d)
			var halo := exp(-d * d / (2.0 * 0.09 * 0.09)) * 0.45
			var a := clampf(core + halo, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	img.generate_mipmaps()
	_glow_tex = ImageTexture.create_from_image(img)
	return _glow_tex


## A small iron lantern, its glass lit from the candle in it, and the light
## it throws (a flicker of its own: AshfordVillage.flicker_lights).
static func _hand_lamp(v: AshfordVillage) -> Node3D:
	var n := Node3D.new()
	n.name = "HandLamp"
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.12, 0.11, 0.1)
	iron.metallic = 0.6
	iron.roughness = 0.6
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(1.0, 0.78, 0.45, 0.5)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.emission_enabled = true
	glass.emission = Color(1.0, 0.62, 0.26)
	glass.emission_energy_multiplier = 0.9
	glass.roughness = 0.2
	# base and cap
	var base := MeshInstance3D.new()
	var bc := CylinderMesh.new()
	bc.top_radius = 0.055
	bc.bottom_radius = 0.06
	bc.height = 0.025
	bc.radial_segments = 16
	base.mesh = bc
	base.material_override = iron
	base.position = Vector3(0, 0.0125, 0)
	n.add_child(base)
	var cap := MeshInstance3D.new()
	var cc := CylinderMesh.new()
	cc.top_radius = 0.018
	cc.bottom_radius = 0.06
	cc.height = 0.05
	cc.radial_segments = 16
	cap.mesh = cc
	cap.material_override = iron
	cap.position = Vector3(0, 0.185, 0)
	n.add_child(cap)
	# the glass, and the iron posts at its corners
	var gl := MeshInstance3D.new()
	var gc := CylinderMesh.new()
	gc.top_radius = 0.045
	gc.bottom_radius = 0.045
	gc.height = 0.135
	gc.radial_segments = 6
	gl.mesh = gc
	gl.material_override = glass
	gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gl.position = Vector3(0, 0.0925, 0)
	n.add_child(gl)
	for k in 6:
		var a := TAU * k / 6.0
		var post := MeshInstance3D.new()
		var pm := BoxMesh.new()
		pm.size = Vector3(0.008, 0.14, 0.008)
		post.mesh = pm
		post.material_override = iron
		post.position = Vector3(cos(a) * 0.047, 0.0925, sin(a) * 0.047)
		n.add_child(post)
	# the ring it's carried by
	var ring := MeshInstance3D.new()
	var rt := TorusMesh.new()
	rt.inner_radius = 0.026
	rt.outer_radius = 0.032
	rt.rings = 16
	rt.ring_segments = 6
	ring.mesh = rt
	ring.material_override = iron
	ring.rotation = Vector3(PI * 0.5, 0, 0)
	ring.position = Vector3(0, 0.235, 0)
	n.add_child(ring)
	# the light
	var l := OmniLight3D.new()
	l.name = "Light"
	l.light_color = Color(1.0, 0.68, 0.36)
	l.light_energy = HAND_LAMP_E
	l.omni_range = 2.6
	l.omni_attenuation = 1.2
	l.shadow_enabled = true
	l.position = Vector3(0, 0.1, 0)
	n.add_child(l)
	v.flicker_lights.append([l, HAND_LAMP_E])
	return n

const HAND_LAMP_E := 1.5


## That Day's packing (3 December, the critic's third review, 13: "A leather
## satchel, a loaf, a folded shirt and a flint. Each tap lifts the thing into
## the bag as the hero's hands move. The white card goes last, wrapped and
## buttoned in. The objective counts"). Laid out beside the satchel, in its
## own frame (it lies turned a quarter, so its x runs across in front of the
## player): [name, where].
## (Beside its two ends. 28 December: the loaf and the shirt lay on the far side
## of the bench, a hand's length out of his reach, and came to the bag by
## themselves. He's on its hinge's side, -z.)
const PACK_THINGS := [
	["bread", Vector3(-0.36, 0.0, -0.09)],
	["flint", Vector3(-0.225, 0.0, -0.13)],
	["shirt", Vector3(0.33, 0.0, -0.03)],
	["card", Vector3(0.29, 0.0, -0.18)],
]
## The camera while they pack: in front of the player and off to the side
## (north-west of the bag), a little high: their face as they bend to it,
## the bag along the frame with its flap thrown back, and the things laid out
## at its ends. (From the bag's far side the flap stood up between the
## camera and its mouth and the player was cut off at the chest; from the
## north, end on, the bag was a box and the things were out of the frame.)
const PACK_CAM := Vector3(-1.0, 0.63, -0.78)
const PACK_LOOK := Vector3(0.25, 0.3, 0.0)
const PACK_LENS := 44.0
## The hand to a thing (s), how far over its top the hand closes (m), the lift
## into the bag (s), how high the thing goes on its way (m), and where the
## bag's mouth is over its spot (m).
const PACK_REACH := 0.45
const PACK_GRAB_UP := 0.012
## How thick each broad thing is at the edge it's taken by, and how far in from it
## the fingers go (m); and how far ahead of his chest his hand stops at the pocket.
const PACK_EDGE := {"Pack_bread": 0.05, "Pack_shirt": 0.03}
const PACK_IN := 0.03
const PACK_POCKET := 0.27
const PACK_LIFT := 0.65
const PACK_ARC := 0.1
const PACK_MOUTH := 0.33
## The satchel (m): its body's length, height and depth; and its flap,
## thrown back over its hinge while it's packed (radians).
const SAT_SIZE := Vector3(0.36, 0.25, 0.13)
const FLAP_OPEN := -4.1
static var knife_stopped := false   # (the tests read it)


## That Day, the critic's third review, 13: each thing tapped, the player's
## nearer hand goes to it, closes on it and lifts it in, the bag giving a
## little as it goes; the card goes in under their coat. The objective
## counts them, "Pack the satchel. (1 of 4)"; and the flap comes down over
## the bag when it's done.
static func _pack_satchel(w: World, sat: Node3D, things: Array) -> void:
	var sp := sat.global_position
	Cine.shot(w, sp + PACK_CAM, sp + PACK_LOOK, PACK_LENS)
	await Cine.wait(w, 0.3)
	var pf = w.player_doll
	var n := things.size()
	for i in n:
		var nd := things[i] as Node3D
		if not is_instance_valid(nd):
			continue
		# (17 December, the critic's Prologue 5 and the build check's 7: Tam's
		# copper on the bench, found before the white card, so the card is last)
		if String(nd.name) == "Pack_card" and Game.flag("tam_copper"):
			await _copper_found(w, village(w), sat)
			Cine.shot(w, sp + PACK_CAM, sp + PACK_LOOK, PACK_LENS)
		await AshfordP1.use(w, nd, "pack_satchel|%d/%d" % [i, n], 0.0, Vector3.INF, 0.22)
		if not is_instance_valid(nd):
			continue
		var pocket := String(nd.name) == "Pack_card"
		if pf is Figure3D:
			await _pack_one(w, pf as Figure3D, sat, nd, pocket)
		else:
			var tw := nd.create_tween().set_parallel(true)
			tw.tween_property(nd, "global_position", sp + Vector3(0, PACK_MOUTH, 0), 0.35).set_trans(Tween.TRANS_SINE)
			tw.tween_property(nd, "scale", Vector3.ONE * 0.4, 0.35).set_delay(0.1)
			await tw.finished
			nd.queue_free()
	_flap(w, sat, false, 0.6)
	await Cine.wait(w, 0.7)


static func _pack_one(w: World, fig: Figure3D, sat: Node3D, nd: Node3D, pocket: bool) -> void:
	var at := nd.global_position
	var side := "left" if fig.bone_pos("LeftHand").distance_to(at) < fig.bone_pos("RightHand").distance_to(at) else "right"
	# (28 December: a hand put over the middle of the loaf and shut went through
	# it, and through the shirt. Anything broad's taken by its near edge, thumb on
	# top; the flint and the card from over them.)
	var bb: AABB = nd.get_meta("box")
	var broad := maxf(bb.size.x, bb.size.z) > 0.12
	var hold := Node3D.new()
	hold.name = "PackHold"
	sat.get_parent().add_child(hold)
	hold.global_position = at + Vector3(0, bb.end.y + PACK_GRAB_UP, 0)
	if broad:
		var inv := nd.global_basis.orthonormalized().inverse()
		var into := inv * fig.facing()
		into.y = 0.0
		into = into.normalized()
		var thick: float = PACK_EDGE.get(String(nd.name), 0.03)
		var edge := (Vector3(absf(into.x) * bb.size.x, 0, absf(into.z) * bb.size.z) * 0.5).length()
		var on := bb.get_center() - into * (edge - PACK_IN)
		fig.pinch(side, nd, Vector3(on.x, bb.position.y + thick * 0.5, on.z), into, Vector3.UP, PACK_REACH, 0.5, thick)
		await Cine.wait(w, PACK_REACH + 0.1)
	else:
		fig._reach(side, hold, PACK_REACH)
		fig.palm(side, Vector3.DOWN, PACK_REACH)
		await Cine.wait(w, PACK_REACH + 0.08)
		fig.curl(side, 0.6, 0.18)
		await Cine.wait(w, 0.15)
	var from := hold.global_position
	var to: Vector3
	if pocket:
		# (the inside pocket: under the coat at the left of their chest)
		var lft := Vector3.UP.cross(fig.facing()).normalized()
		to = fig.bone_pos("Spine2") + fig.facing() * PACK_POCKET * fig.stature() + lft * 0.07 + Vector3(0, -0.04, 0)
		fig.palm_round(side, -fig.facing(), PACK_LIFT, 0.3, false, (Vector3.UP * 0.4 + lft * (-1.0 if side == "left" else 1.0)).normalized())
	else:
		to = sat.global_position + Vector3(0, PACK_MOUTH, 0)
	var off := nd.global_position - from
	var tw := AshfordP1.hand_tween(hold)
	tw.tween_method(func(k: float) -> void:
		if not is_instance_valid(hold) or not is_instance_valid(nd):
			return
		var q := from.lerp(to, k) + Vector3(0, sin(k * PI) * PACK_ARC, 0)
		hold.global_position = q
		nd.global_position = q + off * (1.0 - k), 0.0, 1.0, PACK_LIFT).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	if broad:
		AshfordP1._sheet_off(fig, side, 0.2)
		await Cine.wait(w, 0.12)
	# (his hand back over the flap to him, and only then down: straight down, it
	# went through the bag)
	if not pocket:
		_hand_home(w, fig, side)
	# in: down into the bag, or in under the coat, and gone
	var down := (-fig.facing() * 0.07) if pocket else Vector3(0, -0.14, 0)
	if is_instance_valid(nd):
		var it := w.create_tween().set_parallel(true)
		it.tween_property(nd, "global_position", nd.global_position + down * (1.2 if broad else 1.0), 0.22).set_trans(Tween.TRANS_SINE)
		it.tween_property(nd, "scale", nd.scale * 0.6, 0.22)
		await it.finished
		# (gone when his fingers are off it, not before: Figure3D.unpinch)
		nd.visible = false
		w.get_tree().create_timer(0.5, false).timeout.connect(nd.queue_free)
	if not pocket:
		var bt := sat.create_tween()
		bt.tween_property(sat, "scale", Vector3(1.0, 0.96, 1.02), 0.08)
		bt.tween_property(sat, "scale", Vector3.ONE, 0.12)
	fig.curl(side, 0.0, 0.25)
	if pocket:
		_hand_home(w, fig, side)
	await Cine.wait(w, 0.45)
	if is_instance_valid(hold):
		hold.queue_free()


## A hand that's out over something (or at his chest) back to him at the same
## height, out past his hip, and down from there.
static func _hand_home(w: World, fig: Figure3D, side: String) -> void:
	var g := Node3D.new()
	w.add_child(g)
	var seen: Vector3 = fig.palm_seen.get(side, Vector3.INF)
	var was = fig._reach_target(side)
	g.global_position = (was as Node3D).global_position if was is Node3D and not fig._pinches.has(side) else (seen if seen != Vector3.INF else fig.bone_pos(side.capitalize() + "Hand"))
	var from := g.global_position
	var own := fig.to_own(from)
	var sx := 1.0 if side == "left" else -1.0
	var by := fig.to_world(Vector3(sx * 0.3 * fig.stature(), own.y, minf(own.z, 0.2)))
	fig._reach(side, g, 0.08)
	fig.palm(side, Vector3.ZERO, 0.4)
	var tw := AshfordP1.hand_tween(g)
	tw.tween_property(g, "global_position", by, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func() -> void:
		if is_instance_valid(fig) and fig._reach_target(side) == g:
			fig._reach(side, null, 0.3))
	tw.tween_interval(0.5)
	tw.tween_callback(g.queue_free)


## The satchel's flap thrown back (`open`) or down over it, over `secs`.
## (28 December, the bot's watch on hands and things: thrown back it kept its
## bend and stood up between the hero and the bag, and his arm went through it
## to the mouth. Leather: it straightens, and hangs down the back.)
static func _flap(w: World, sat: Node3D, open: bool, secs: float) -> void:
	var fl := sat.get_node_or_null("Flap") as Node3D
	if fl == null:
		return
	var from := fl.rotation.x
	var to := FLAP_OPEN if open else 0.0
	var tw := w.create_tween()
	tw.tween_method(func(k: float) -> void:
		if not is_instance_valid(fl):
			return
		fl.rotation.x = lerpf(from, to, k)
		_flap_bend(fl, clampf(1.0 - absf(fl.rotation.x) / 1.6, 0.0, 1.0)), 0.0, 1.0, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


static func _flap_bend(fl: Node3D, bent: float) -> void:
	var fm := fl.get_child(0) as MeshInstance3D
	var strap := fl.get_child(1) as Node3D
	var d := SAT_SIZE.z
	var down := SAT_SIZE.y * 0.5
	fm.mesh = _flap_mesh(SAT_SIZE.x + 0.012, d, down, 0.008, bent)
	var a := PI * 0.5 * (1.0 - bent)
	var way := _flap_way(bent)
	var at := Vector2(d - 0.025 + cos(a) * 0.029, -0.025 + sin(a) * 0.029) + way * (down - 0.005) + Vector2(-way.y, way.x) * 0.008
	strap.position = Vector3(0, at.y, at.x)
	strap.rotation.x = -a


## What's laid out to pack (PACK_THINGS), each a node by the satchel named
## "Pack_<name>".
static func _pack_things(v: AshfordVillage, sat: Node3D) -> Array:
	var out: Array = []
	for t in PACK_THINGS:
		var n := Node3D.new()
		n.name = "Pack_" + String(t[0])
		sat.add_child(n)
		n.position = t[1]
		match String(t[0]):
			"bread":
				_loaf(n)
			"flint":
				_flint(n)
			"shirt":
				_shirt(n)
			"card":
				_card_kerchief(n)
		n.set_meta("box", DuelField3D._merged_aabb(n))   # (now: the tap's ring goes round it later)
		out.append(n)
	return out


## Tam's loaf from the bread stall (Gary's festival loaf, small), or a round
## of crust.
static func _loaf(n: Node3D) -> void:
	if ResourceLoader.exists(AshfordDay.LOAF_MODEL):
		var m: Node3D = (load(AshfordDay.LOAF_MODEL) as PackedScene).instantiate()
		n.add_child(m)
		var bb := DuelField3D._merged_aabb(m)
		var k := 0.19 / maxf(0.01, maxf(bb.size.x, bb.size.z))
		m.scale = Vector3.ONE * k
		m.position = Vector3(-bb.get_center().x * k, -bb.position.y * k, -bb.get_center().z * k)
		m.rotation.y = 0.4
		return
	var mi := MeshInstance3D.new()
	var cm := SphereMesh.new()
	cm.radius = 0.08
	cm.height = 0.16
	mi.mesh = cm
	mi.scale = Vector3(1.0, 0.55, 0.75)
	mi.position = Vector3(0, 0.045, 0)
	var m2 := StandardMaterial3D.new()
	m2.albedo_color = Color(0.5, 0.31, 0.15)
	m2.roughness = 0.95
	mi.material_override = m2
	n.add_child(mi)


## A flint, dark and chipped to facets, and the steel to strike it on.
static func _flint(n: Node3D) -> void:
	var sm := SphereMesh.new()
	sm.radius = 0.024
	sm.height = 0.034
	sm.radial_segments = 7
	sm.rings = 4
	var arr := sm.get_mesh_arrays()
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var nz := FastNoiseLite.new()
	nz.seed = 61
	nz.frequency = 60.0
	for i in vs.size():
		var q := vs[i]
		vs[i] = q * (1.0 + 0.28 * nz.get_noise_3dv(q))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in idx.size():
		st.set_smooth_group(-1)
		st.add_vertex(vs[idx[i]])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.16, 0.15, 0.17)
	fm.roughness = 0.35
	fm.metallic = 0.1
	mi.material_override = fm
	mi.position = Vector3(0, 0.016, 0)
	mi.rotation = Vector3(0.3, 0.8, 0.1)
	n.add_child(mi)
	var steel := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.019
	tm.outer_radius = 0.026
	tm.rings = 18
	tm.ring_segments = 6
	steel.mesh = tm
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.28, 0.27, 0.26)
	smat.metallic = 0.85
	smat.roughness = 0.45
	steel.material_override = smat
	steel.scale = Vector3(1.0, 0.35, 0.62)
	steel.position = Vector3(0.05, 0.005, 0.01)
	n.add_child(steel)


## A spare shirt, folded: linen, a fold over the top of it, the collar's
## edge showing.
## (4 December, the critic's fourth review, 10: "the folded shirt as a bar of
## soap") Linen folded: its body soft and creased, a fold across it, a
## sleeve's end hanging over the side with its cuff, the collar's two points
## and the buttons down its front, the weave in the cloth.
static func _shirt(n: Node3D) -> void:
	var lin := StandardMaterial3D.new()
	lin.albedo_color = Color(0.6, 0.55, 0.45)
	lin.roughness = 0.97
	var weave := NoiseTexture2D.new()
	weave.width = 128
	weave.height = 128
	weave.seamless = true
	weave.as_normal_map = true
	weave.bump_strength = 2.0
	var wn := FastNoiseLite.new()
	wn.noise_type = FastNoiseLite.TYPE_CELLULAR
	wn.frequency = 0.09
	weave.noise = wn
	lin.normal_enabled = true
	lin.normal_texture = weave
	lin.normal_scale = 0.6
	lin.uv1_scale = Vector3(3, 3, 3)
	var shade := lin.duplicate() as StandardMaterial3D
	shade.albedo_color = Color(0.5, 0.46, 0.38)
	var under := MeshInstance3D.new()
	under.mesh = _soft_box(Vector3(0.24, 0.03, 0.17), 0.5, 24, 10, 0.5, 11)
	under.material_override = lin
	under.position = Vector3(0, 0.015, 0)
	n.add_child(under)
	var fold := MeshInstance3D.new()
	fold.mesh = _soft_box(Vector3(0.235, 0.022, 0.095), 0.55, 24, 10, 0.6, 12)
	fold.material_override = shade
	fold.position = Vector3(0, 0.037, 0.034)
	fold.rotation = Vector3(0.05, 0, 0.02)
	n.add_child(fold)
	# a sleeve's end over the side, its cuff at the floor
	var sleeve := MeshInstance3D.new()
	sleeve.mesh = _flap_mesh(0.07, 0.1, 0.038, 0.006)
	sleeve.material_override = lin
	sleeve.position = Vector3(0.06, 0.03, -0.05)
	sleeve.rotation = Vector3(0, PI * 0.5, 0)
	n.add_child(sleeve)
	var cuff := MeshInstance3D.new()
	cuff.mesh = _soft_box(Vector3(0.012, 0.03, 0.075), 0.5)
	cuff.material_override = shade
	cuff.position = Vector3(0.163, 0.01, 0.0)
	n.add_child(cuff)
	# the collar, a band along the fold's edge with its two points turned
	# down (a first try had the points and three dark buttons in a row, and
	# from the bench it looked back like a face)
	var band := MeshInstance3D.new()
	band.mesh = _soft_box(Vector3(0.13, 0.009, 0.022), 0.5)
	band.material_override = shade
	band.position = Vector3(0.0, 0.05, 0.078)
	n.add_child(band)
	for sx in [-1.0, 1.0]:
		var pt := MeshInstance3D.new()
		var pr := PrismMesh.new()
		pr.size = Vector3(0.03, 0.022, 0.004)
		pt.mesh = pr
		pt.material_override = shade
		pt.rotation = Vector3(-PI * 0.5, 0.0, PI + sx * 0.35)
		pt.position = Vector3(sx * 0.03, 0.051, 0.062)
		n.add_child(pt)
	# bone buttons down its placket, near the cloth's colour
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color(0.68, 0.64, 0.55)
	bm.roughness = 0.5
	for i in 2:
		var b := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = 0.0042
		cy.bottom_radius = 0.0042
		cy.height = 0.002
		cy.radial_segments = 10
		b.mesh = cy
		b.material_override = bm
		b.position = Vector3(0.012, 0.049, 0.035 - i * 0.032)
		n.add_child(b)
	n.rotation.y = 0.2


## The white card wrapped in a handkerchief: a small folded packet of cloth,
## the card's light faint through it.
static func _card_kerchief(n: Node3D) -> void:
	var cl := StandardMaterial3D.new()
	cl.albedo_color = Color(0.92, 0.9, 0.84)
	cl.roughness = 0.9
	cl.emission_enabled = true
	cl.emission = Color(0.85, 0.9, 1.0)
	cl.emission_energy_multiplier = 0.3
	var pk := MeshInstance3D.new()
	pk.mesh = _soft_box(Vector3(0.11, 0.022, 0.085), 0.45)
	pk.material_override = cl
	pk.position = Vector3(0, 0.011, 0)
	n.add_child(pk)
	# (its corner folded over the top)
	var corner := MeshInstance3D.new()
	var pr := PrismMesh.new()
	pr.size = Vector3(0.07, 0.04, 0.004)
	corner.mesh = pr
	corner.material_override = cl
	corner.rotation = Vector3(-PI * 0.5, 0, 0)
	corner.position = Vector3(0, 0.0235, 0.012)
	n.add_child(corner)
	n.rotation.y = -0.3


## A box with its edges and corners rounded off (a superellipsoid: `e` 1 a
## ball, towards 0 a box), `size` across.
## (4 December, the critic's fourth review, 10: "the satchel reads as a
## wooden box") `slump` > 0: soft as leather that's been carried: its belly
## bulging low and out, its top drawn in and sagging between its corners,
## the sides creased a little (`seed` for whose creases).
static func _soft_box(size: Vector3, e := 0.3, nu := 24, nv := 12, slump := 0.0, seed := 7) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array = []
	var uvs: Array = []
	var nz: FastNoiseLite = null
	if slump > 0.0:
		nz = FastNoiseLite.new()
		nz.seed = seed
		nz.frequency = 9.0
	for j in nv + 1:
		var phi := lerpf(-PI * 0.5, PI * 0.5, float(j) / nv)
		for i in nu + 1:
			var th := lerpf(-PI, PI, float(i) / nu)
			var cp := cos(phi)
			var q := Vector3(_sp(cp, e) * _sp(cos(th), e) * size.x * 0.5, _sp(sin(phi), e) * size.y * 0.5, _sp(cp, e) * _sp(sin(th), e) * size.z * 0.5)
			if nz != null:
				var up := q.y / (size.y * 0.5)   # -1 the bottom, 1 the top
				var belly := 1.0 + slump * 0.22 * (0.6 - up) * (1.0 + up)
				q.x *= 1.0 + slump * 0.08 * (0.3 - up)
				q.z *= belly
				var across := q.x / (size.x * 0.5)
				if up > 0.4:
					q.y -= slump * size.y * 0.09 * (1.0 - across * across) * (up - 0.4) / 0.6
				var crease := nz.get_noise_3dv(q) * slump * 0.012
				q += Vector3(q.x, 0.0, q.z).normalized() * crease if absf(q.x) + absf(q.z) > 0.001 else Vector3.ZERO
			pts.append(q)
			uvs.append(Vector2(float(i) / nu, float(j) / nv))
	for j in nv:
		for i in nu:
			var a := j * (nu + 1) + i
			var b := a + 1
			var c := a + nu + 1
			var d := c + 1
			for k in [a, c, b, b, c, d]:
				st.set_uv(uvs[k])
				st.add_vertex(pts[k])
	st.generate_normals()
	return st.commit()


static func _sp(x: float, e: float) -> float:
	return signf(x) * pow(absf(x), e)


## The satchel the player packs (3 December, the critic's third review, 13:
## it was a leather ball with a lid): a soft-cornered leather bag, its
## mouth dark at the top, a flap on a hinge along its back (Flap: thrown
## back while it's packed, _flap), a strap and a brass buckle down its
## front, and its shoulder strap lying in a loop beside it.
static func satchel(v: AshfordVillage) -> Node3D:
	if v.has_meta("satchel"):
		return v.get_meta("satchel")
	var s := Node3D.new()
	s.name = "Satchel"
	v.add_child(s)
	var lm := StandardMaterial3D.new()
	lm.albedo_color = Color(0.42, 0.27, 0.15)
	lm.roughness = 0.72
	var grain := NoiseTexture2D.new()
	grain.width = 128
	grain.height = 128
	grain.seamless = true
	var gn := FastNoiseLite.new()
	gn.frequency = 0.05
	grain.noise = gn
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.8, 0.8, 0.8))
	ramp.set_color(1, Color(1.0, 1.0, 1.0))
	grain.color_ramp = ramp
	lm.albedo_texture = grain
	var bumps := NoiseTexture2D.new()
	bumps.width = 128
	bumps.height = 128
	bumps.seamless = true
	bumps.as_normal_map = true
	bumps.bump_strength = 1.5
	var bn := FastNoiseLite.new()
	bn.frequency = 0.25
	bumps.noise = bn
	lm.normal_enabled = true
	lm.normal_texture = bumps
	lm.normal_scale = 0.75
	lm.uv1_scale = Vector3(2, 2, 2)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.24, 0.15, 0.08)
	dark.roughness = 0.8
	var hole := StandardMaterial3D.new()
	hole.albedo_color = Color(0.04, 0.03, 0.02)
	hole.roughness = 1.0
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.66, 0.5, 0.24)
	brass.metallic = 0.75
	brass.roughness = 0.38
	var h := SAT_SIZE.y
	var d := SAT_SIZE.z
	var body := MeshInstance3D.new()
	body.name = "Body"
	body.mesh = _soft_box(SAT_SIZE, 0.42, 32, 16, 1.0)
	body.material_override = lm
	body.position = Vector3(0, h * 0.5, 0)
	s.add_child(body)
	# its mouth, dark, at the top
	var mouth := MeshInstance3D.new()
	mouth.mesh = _soft_box(Vector3(SAT_SIZE.x * 0.84, 0.01, d * 0.62), 0.35)
	mouth.material_override = hole
	mouth.position = Vector3(0, h - 0.002, 0)
	s.add_child(mouth)
	# the buckle on its front, and the flap's strap to it
	var buckle := MeshInstance3D.new()
	var bt := TorusMesh.new()
	bt.inner_radius = 0.014
	bt.outer_radius = 0.02
	bt.rings = 4
	bt.ring_segments = 4
	buckle.mesh = bt
	buckle.material_override = brass
	buckle.rotation = Vector3(PI * 0.5, PI * 0.25, 0)
	buckle.position = Vector3(0, h * 0.38, d * 0.5 + 0.004)
	s.add_child(buckle)
	# the flap, on its hinge along the back of the top: over the top and
	# down the front to the buckle, a strap hanging from its edge
	var flap := Node3D.new()
	flap.name = "Flap"
	flap.position = Vector3(0, h, -d * 0.5)
	s.add_child(flap)
	var fm := MeshInstance3D.new()
	fm.mesh = _flap_mesh(SAT_SIZE.x + 0.012, d, h * 0.5, 0.008)
	fm.material_override = lm
	flap.add_child(fm)
	var strap := MeshInstance3D.new()
	strap.mesh = _soft_box(Vector3(0.032, 0.075, 0.006), 0.4)
	strap.material_override = dark
	strap.position = Vector3(0, -h * 0.5 - 0.02, d + 0.012)
	flap.add_child(strap)
	# the bench it stands on, by the steps: an old plank top on four legs,
	# along it (it goes with the satchel: That Day only)
	var bench := Node3D.new()
	bench.name = "Bench"
	s.add_child(bench)
	var bw := StandardMaterial3D.new()
	bw.albedo_color = Color(0.3, 0.2, 0.12)
	bw.roughness = 0.85
	var top := MeshInstance3D.new()
	top.mesh = _soft_box(Vector3(1.05, 0.05, 0.42), 0.2, 16, 8)
	top.material_override = bw
	top.position = Vector3(0, -0.025, 0)
	bench.add_child(top)
	for lx in [-0.44, 0.44]:
		for lz in [-0.15, 0.15]:
			var leg := MeshInstance3D.new()
			var lb := BoxMesh.new()
			lb.size = Vector3(0.05, BENCH_H - 0.05, 0.05)
			leg.mesh = lb
			leg.material_override = bw
			leg.position = Vector3(lx, -0.05 - (BENCH_H - 0.05) * 0.5, lz)
			bench.add_child(leg)
	# the shoulder strap's ends, stitched to its sides (the strap itself
	# lay on the flags in a loop, which read as a red ring on the floor)
	for sx in [-1.0, 1.0]:
		var tab := MeshInstance3D.new()
		tab.mesh = _soft_box(Vector3(0.008, 0.09, 0.035), 0.4)
		tab.material_override = dark
		tab.position = Vector3(sx * (SAT_SIZE.x * 0.5 + 0.002), h * 0.72, 0)
		s.add_child(tab)
	v.set_meta("satchel", s)
	return s


## The flap: a band of leather `w` wide and `t` thick, over the top from the
## hinge (its origin, at the back) to the front, round the corner and `down`
## the front.
## The way its front goes on from the top, [z, y]: down (`bent` 1) or straight on (0).
static func _flap_way(bent: float) -> Vector2:
	var a := PI * 0.5 * (1.0 - bent)
	return Vector2(sin(a), -cos(a))


static func _flap_mesh(w: float, d: float, down: float, t: float, bent := 1.0) -> ArrayMesh:
	var r := 0.025
	var prof: Array = []   # [z, y] along the middle of the leather, from the hinge
	var n_top := 6
	for i in n_top + 1:
		prof.append(Vector2(lerpf(0.0, d - r, float(i) / n_top), t * 0.5))
	for i in range(1, 7):
		var a := PI * 0.5 * (1.0 - bent * float(i) / 6.0)
		prof.append(Vector2(d - r + cos(a) * (r + t * 0.5), -r + sin(a) * (r + t * 0.5)))
	var way := _flap_way(bent)
	var last: Vector2 = prof[prof.size() - 1]
	for i in range(1, 5):
		prof.append(last + way * (down - r) * float(i) / 4.0)
	# each point's outward normal (z, y)
	var nrm: Array = []
	for i in prof.size():
		var a: Vector2 = prof[maxi(i - 1, 0)]
		var b: Vector2 = prof[mini(i + 1, prof.size() - 1)]
		var tg := (b - a).normalized()
		nrm.append(Vector2(tg.y, -tg.x))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw := w * 0.5
	for i in prof.size() - 1:
		for side in [1.0, -1.0]:
			var p0: Vector2 = prof[i] + (nrm[i] as Vector2) * t * 0.5 * side
			var p1: Vector2 = prof[i + 1] + (nrm[i + 1] as Vector2) * t * 0.5 * side
			var a := Vector3(-hw, p0.y, p0.x)
			var b := Vector3(hw, p0.y, p0.x)
			var c := Vector3(-hw, p1.y, p1.x)
			var e := Vector3(hw, p1.y, p1.x)
			var u0 := float(i) / prof.size()
			var u1 := float(i + 1) / prof.size()
			var quad := [[a, Vector2(0, u0)], [c, Vector2(0, u1)], [b, Vector2(1, u0)], [b, Vector2(1, u0)], [c, Vector2(0, u1)], [e, Vector2(1, u1)]]
			if side < 0.0:
				quad = [quad[0], quad[2], quad[1], quad[3], quad[5], quad[4]]
			for q in quad:
				st.set_uv(q[1])
				st.add_vertex(q[0])
	st.generate_normals()
	var m := st.commit()
	return m


## Something put in a figure's hand for a scene (Figure3D.in_palm holds one
## thing at a time): `xf` in the palm's own frame (Figure3D.palm_local: up
## the way the palm faces, front along the fingers). Returns what holds it,
## to be freed when it's taken back.
static func _in_hand(f: Figure3D, node: Node3D, side: String, xf := Transform3D.IDENTITY) -> Node3D:
	if f._skel == null:
		f.add_child(node)
		return node
	var ba := BoneAttachment3D.new()
	ba.bone_name = ("Left" if side == "left" else "Right") + "Hand"
	f._skel.add_child(ba)
	ba.add_child(node)
	node.transform = f.palm_local(side) * xf
	return ba


## Bram's knife (That Day, the script's): a worn wooden handle across his
## palm, the blade out past his thumb.
const KNIFE_IN_PALM := Transform3D(Basis.IDENTITY, Vector3(0.0, 0.016, 0.005))

static func _knife() -> Node3D:
	var n := Node3D.new()
	n.name = "Knife"
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.3, 0.19, 0.1)
	wood.roughness = 0.8
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.62, 0.62, 0.64)
	steel.metallic = 0.9
	steel.roughness = 0.3
	var hm := MeshInstance3D.new()
	hm.mesh = _soft_box(Vector3(0.095, 0.022, 0.026), 0.5, 16, 8)
	hm.material_override = wood
	n.add_child(hm)
	var bl := MeshInstance3D.new()
	var pr := PrismMesh.new()
	pr.size = Vector3(0.018, 0.085, 0.003)
	pr.left_to_right = 0.15
	bl.mesh = pr
	bl.material_override = steel
	bl.rotation = Vector3(0, 0, -PI * 0.5)
	bl.position = Vector3(0.09, 0.0, 0.0)
	n.add_child(bl)
	return n


## A peg of fresh wood he's shaping, in his right hand.
static func _peg() -> Node3D:
	var mi := MeshInstance3D.new()
	mi.name = "Peg"
	var cm := CylinderMesh.new()
	cm.top_radius = 0.008
	cm.bottom_radius = 0.012
	cm.height = 0.13
	cm.radial_segments = 8
	mi.mesh = cm
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.74, 0.6, 0.42)
	pm.roughness = 0.85
	mi.material_override = pm
	return mi


## (3 December, the critic's third review, 13: "if 'Will they be all right?'
## is asked, Bram's knife stops") Bram on his knees with a peg in his right
## hand before him and the knife in his left, taking long strokes down it
## (WHITTLE_*: where the peg is held, in his own frame from his shoulder;
## the stroke). Returns the strokes' tween: killing it stops the knife.
const WHITTLE_AT := Vector3(-0.04, -0.36, 0.18)
const WHITTLE_FROM := Vector3(0.06, 0.03, -0.03)
const WHITTLE_TO := Vector3(0.05, 0.012, 0.06)
const WHITTLE_SECS := 0.55

static func _whittle(w: World, f: Figure3D, held: Array) -> Tween:
	held.append(_in_hand(f, _peg(), "right", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.014, 0.0))))
	f.close_hand("right", 0.7, 0.3)
	var sh := f.to_own(f.bone_pos("RightArm"))
	var at := Vector3(WHITTLE_AT.x, sh.y + WHITTLE_AT.y, WHITTLE_AT.z)
	var peg_pt := f.carry(Node3D.new(), at)
	var knife_pt := f.carry(Node3D.new(), at + WHITTLE_FROM)
	held.append(peg_pt)
	held.append(knife_pt)
	# (at it already as the picture cuts to him: brought up in the first half second,
	# the right hand came through his pouches)
	f.reach(knife_pt, peg_pt, 0.01)
	var tw := w.create_tween().set_loops()
	tw.tween_property(knife_pt, "position", at + WHITTLE_TO, WHITTLE_SECS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(knife_pt, "position", at + WHITTLE_FROM, WHITTLE_SECS * 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tw


## Only these people are seen (the rest are hidden: a room below the village).
static func _only(w: World, keep: Array) -> void:
	for n in w.npcs:
		n.doll.visible = String(n.def.id) in keep


static func _all_seen(w: World) -> void:
	for n in w.npcs:
		n.doll.visible = true


# ========================================================= the Reckoning ===

## P4 · The Ashford Reckoning (v7): dusk, hours early. Krell on the green with
## Ironvault's bailiffs and their torches; her terms; nobody speaks; Tam
## steps between her and the inn and lies; then he challenges the debt, and
## she makes it to the death. In the cellar, Bram stops the player at the
## stairs, and they go through the tunnel. On the green, Tam's River Hound is
## torn apart, and Tam falls. Krell's orders; the restraint magic. No roof
## burns. (No blood is shown: Tam's life is drawn out of him by the duel.)
static func reckoning(w: World) -> void:
	var v := village(w)
	await Packs.need("looks")   # (the bailiffs are Gary's Player D: the web's looks pack)
	await Cine.begin(w)
	await Cine.fade(w, 1.0, 0.01)
	v.set_daylight(0.16)
	v.char_roofs()   # (the critic's 23: the roofs that burned at midnight)
	v.set_cart_tip(1.0)
	w.area.call("_clear_crowd", w)
	_all_seen(w)
	var A = _area(w)
	A.call("_crowd", w, _c(w, "CROWD_NIGHT"), Vector3(14, 0, 8))
	var night: Dictionary = _c(w, "NIGHT")
	A.call("_stage", w, night, Vector3(14.0, 0, 8.0))
	# Corin's at home with his mam, his knee bound; Tam stands nearest the inn
	var cb := Cine.body(w, "corin")
	if cb != null:
		Cine.fig(w, "corin").visible = false
	var r := cellar(v)
	# ---- in the cellar: hoofbeats overhead
	InnRooms.inside(v)
	# (11 November, Gary: "his body goes through the stairs": the `stairs`
	# point is the staircase's middle, and Bram stood 0.4 m west of it and
	# 0.6 north: inside the flight, its fourth and fifth treads through his
	# hips and chest. The steps cover 0.55 m either side of the point and
	# from 1.9 m north of it to 0.66 south (STEPS_HALF, STEPS_NORTH,
	# STEPS_SOUTH): he, the player and the camera are all 0.55 m further west,
	# the picture the same, and he's clear of the flight's open side.)
	Cine.place(w, "bram", r.stairs + RK_BRAM_1, r.stairs + Vector3(-0.55, 2.0, -2.0))
	# (beside Bram as the camera sees them, not between: there he hid Bram)
	Cine.place(w, "player", r.stairs + RK_PLAYER_1, r.stairs + Vector3(-0.55, 0, 0))
	Cine.shot(w, r.stairs + Vector3(-3.05, 1.5, 1.2), r.stairs + Vector3(-0.95, 1.55, -0.6), 40.0)
	await Cine.fade(w, 0.0, 0.8)
	# (riders pulling up on the green overhead: a horse at a gallop on stone
	# that slows and stops, its top taken off as through the floor. Until 26
	# November the game had no sound of this name and no stand-in for it,
	# and Sfx played its "no such sound" tone here: a twentieth of a second
	# of 880 Hz.)
	Sfx.prop("hooves", 2.0)
	w.shake(0.05)
	# up at the boards overhead, towards the camera (towards the stairs he
	# turned his back on it, and from the stairs' side they hid his face)
	Cine.look(w, "bram", r.stairs + Vector3(-2.15, 3.2, 0.4))
	await Cine.wait(w, 1.2)
	await Cine.say(w, "bram", "She's early.")
	await Cine.wait(w, 0.7)
	await Cine.say(w, "bram", "She's hours early.")
	await Cine.fade(w, 1.0, 0.5)
	InnRooms.outside(v)
	# ---- the green: Krell and the bailiffs ride in (the reckoning film, or the 3D)
	var hunters := ["h1", "h2", "h3", "h4", "h5", "h6"]
	var KRELL_AT: Vector3 = _c(w, "KRELL_AT")
	# where Tam plants his boots: between her horse and the path up to the inn
	var stand := KRELL_AT + (Vector3(-6.0, 0, 7.0) - KRELL_AT).normalized() * 3.2
	# (from the south-west, between Tam's spot and the Lantern: clear of the crowd)
	var krell_cam := KRELL_AT + Vector3(-4.0, 1.5, -1.6)
	var props := {}
	if StoryFilm.available("reckoning"):
		props = await _krell_film(w, hunters, KRELL_AT, stand)
	if props.is_empty():
		props = await _krell_arrives(w, hunters, KRELL_AT, stand, krell_cam)
	var barrel: Node3D = props.barrel
	var note: Node3D = props.note
	# ---- the cellar: the player for the stairs, Bram's hand on the arm
	await Cine.fade(w, 1.0, 0.4)
	InnRooms.inside(v)
	_only(w, ["bram", "player"])
	Cine.place(w, "player", r.stairs + RK_PLAYER_2, r.stairs + STAIRS_FOOT)
	Cine.place(w, "bram", r.stairs + RK_BRAM_2, r.stairs + STAIRS_FOOT)
	Cine.shot(w, r.stairs + Vector3(-2.8, 1.5, 1.6), r.stairs + Vector3(-0.6, 1.2, 0.4), 40.0)
	await Cine.fade(w, 0.0, 0.4)
	# (11 November, Gary: "his body goes through the stairs": the player ran
	# to a point 0.2 m from the staircase's middle and was then stood 0.4 m
	# from it, shin-deep in the second tread. They run for the stairs' foot
	# now, round the flight's open side to the floor in front of the bottom
	# step (STAIRS_FOOT), and that's where Bram catches them.)
	Cine.path(w, "player", [r.stairs + RK_RUN_VIA, r.stairs + STAIRS_FOOT], 3.2, "run")
	await Cine.wait(w, 0.3)
	await Cine.say(w, "player", "Bram, he can't win that. He knows he can't win that. Let me go.")
	# Bram catches him by the arm before the stairs; for a moment he looks as
	# though he might go back himself
	# (he turns to the stairs: put there facing them, he spun a quarter round in
	# a frame, in full view. 28 December)
	if w.player.global_position.distance_to(r.stairs + STAIRS_FOOT) > 0.25:
		Cine.place(w, "player", r.stairs + STAIRS_FOOT, r.stairs + Vector3(0, 0, -0.4))
	else:
		Cine.look(w, "player", r.stairs + Vector3(0, 0, -0.4))
	await Cine.walk(w, "bram", r.stairs + RK_BRAM_CATCH, 3.0)
	var bf = Cine.fig(w, "bram")
	var arm: Node3D = A.call("_shoulder_point", w, "player")
	if bf is Figure3D:
		(bf as Figure3D).reach(null, arm, 0.25)
	Cine.look(w, "player", Cine.body(w, "bram").global_position)
	Cine.look(w, "bram", r.stairs + Vector3(0, 2.4, -1.4))
	# from up the stairs, looking down at the two of them at its foot: the
	# way out over the camera's shoulder, both their faces (from the cellar
	# floor behind them, as it was, the foot of the stairs is the room's
	# corner and they'd have their backs to it)
	Cine.shot(w, r.stairs + STAIRS_CAM, r.stairs + STAIRS_FOOT + Vector3(-0.3, 1.38, -0.1), 38.0)
	await Cine.wait(w, 1.4)
	Cine.look(w, "bram", w.player.global_position)
	await Cine.say(w, "bram", "I know, Sprout. And Tam knows what he's sacrificing, and why.")
	await Cine.say(w, "bram", "If you go out there, you won't save him. You'll give Krell exactly what she came for, and his sacrifice will mean nothing.")
	await Cine.say(w, "bram", "He's buying us time. We honour that by using it.")
	# he pulls the player to the casks; the cask rolls aside
	if bf is Figure3D:
		(bf as Figure3D).let_go(0.3)
	A.call("_free_tracker", arm)
	var cask: Node3D = r.cask
	var mouth_at: Vector3 = r.mouth_at
	# Bram on the mouth's south side, the player back on its north, so the
	# camera sees the cask go, the marks light and Bram's face
	Cine.path(w, "bram", [mouth_at + Vector3(0.7, 0, 0.6)], 2.4, "run")
	await Cine.path(w, "player", [mouth_at + Vector3(1.6, 0, -1.1)], 2.4, "run")
	Cine.look(w, "bram", w.player.global_position)
	Cine.shot(w, mouth_at + Vector3(2.65, 1.5, -0.7), mouth_at + Vector3(0.35, 1.0, -0.1), 44.0)
	var roll := w.create_tween()
	roll.tween_property(cask, "position", cask.position + Vector3(0.1, 0, -0.9), 0.8).set_trans(Tween.TRANS_SINE)
	await roll.finished
	(r.mouth as Node3D).visible = true
	for m in r.marks:
		_mark_glow(w, m, 0.5)
	# (28 November, Gary's "9 fix all that": "go to waste!" lost its "!",
	# which wasn't like him; he says it low and hard)
	await Cine.say(w, "bram", "Through the tunnel, now. I dug it the year we came to Ashford. Don't let Tam's hand go to waste.")
	await Cine.fade(w, 1.0, 0.6)
	InnRooms.outside(v)
	_all_seen(w)
	# (the build check's G13: the hunters' ways round, for after Krell's
	# orders, worked out here behind the black, a hunter a frame: worked out
	# under his "The debt is settled." the picture stopped four frames)
	await _plan_restraint(w, hunters)
	# ---- the tunnel, walked (no light but the Ward marks as Bram passes)
	await tunnel(w)
	# ---- the green: Tam's duel, to the death, and Krell's orders (the
	# tams_hand film, or the 3D)
	var filmed := false
	if StoryFilm.available("tams_hand"):
		filmed = await _tam_film(w, KRELL_AT, stand)
	if not filmed:
		await _tam_falls(w, KRELL_AT, stand)
		var kc := _krell_cam(w, KRELL_AT, krell_cam)
		Cine.shot(w, kc[0], kc[1], 34.0)
		await Cine.say(w, "krell", "The debt is settled. Search every building. Start with the Crooked Lantern. Whatever's still standing stays standing; it's worth more that way.")
		# (2 December) and Morrowen's answer to it, over Tam where he fell
		await _tam_paid(w, stand)
		Cine.shot(w, kc[0], kc[1], 34.0)
		await Cine.say(w, "krell", "If anyone interferes, subdue them. I want the white card, not a heap of ashes.")
	# ---- the restraint magic, from the distant ridge (the no_roof film, or the 3D)
	var on_black := filmed
	filmed = false
	if StoryFilm.available("no_roof"):
		var nr := await StoryFilm.play(w, "no_roof")
		filmed = bool(nr.get("played", true))
	if not filmed:
		if on_black:
			var kc2 := _krell_cam(w, KRELL_AT, krell_cam)
			Cine.shot(w, kc2[0], kc2[1], 34.0)
			Cine.fade(w, 0.0, 0.6)
		await _restraint(w, hunters)
	await Cine.fade(w, 1.0, 1.0)
	for id in hunters + ["krell", "warhorse", "hound1", "river_hound"]:
		Cine.despawn(w, id)
	if is_instance_valid(barrel):
		barrel.queue_free()
	if is_instance_valid(note):
		note.queue_free()
	A.call("_drop_box", w, "tam")
	if cb != null:
		Cine.fig(w, "corin").visible = true


# ================================================ the crowns, twenty years ago ===

## Where the memory's built: well away from the village, in a white of its own.
const CROWNS_AT := Vector3(0.0, 0.0, -420.0)
const COIN_GOLD := Color(0.95, 0.74, 0.3)


## Twenty years ago at Ashford's gate (the Reckoning film's rk_02b, Gary's
## words): snow, a trestle, a heavy purse set down, four thousand crowns
## counted out into stacks and a single page sealed; the clerk's line over
## it. A flash of white in and out, in a pale memory-white of its own, close
## on the table, so nobody's face is seen.
## (4 December, the critic's fourth review, 11, Gary's yes: it was a brown
## ball, ten orange cylinders and a cream card with a red disc, and nobody's
## memory. Now: a worn leather purse; the crowns in stacks of real coins,
## dark with soot (the gold "smelled of ash", as Nell says); an Ironvault
## page under the seal of a coin crossed with a key, as on Tam's letter, the
## notice board and Wren's wax; and two hands: Bram's, younger, the mark the
## player saw at first light on the back of it, pushing the stacks across,
## and Aurex Sterne's, a signet ring on it, pressing the seal. Only their
## hands and sleeves are in the picture: Bram's from his right, out of the
## bottom of it, Aurex's from across the table (a merchant stands in for
## him, until Gary makes him).)
const CROWN_STACKS := 10
const CROWN_COINS := 7
const COIN_R := 0.021
const COIN_H := 0.0055
## Where the stacks are counted out (by Bram's hand), and where they're
## pushed to (across, to the page's end).
const CROWNS_FROM := Vector3(-0.32, 0.805, -0.02)
const CROWNS_PUSH := Vector3(0.15, 0.0, 0.0)
const CROWNS_PAGE := Vector3(0.34, 0.807, 0.0)
const CROWNS_SEAL := Vector3(0.38, 0.81, -0.05)
## Where his hand is sent to press it, from the seal (his hand comes to rest
## a little short of where it's sent: the stills had his fingertips at the
## seal's near edge)
const CROWNS_PRESS := Vector3(0.05, 0.05, 0.0)
## Where the two stand (the memory's own frame), at the trestle's two ends,
## facing along it, and how far each bends over it to reach.
const CROWNS_BRAM := Vector3(-0.74, 0.0, 0.06)
const CROWNS_AUREX := Vector3(0.7, 0.0, -0.06)
const CROWNS_BEND := 0.85
## (the critic's fifth review: the mark on Bram's hand wasn't to be seen) its
## coal's glow, as fresh as at first light
const CROWNS_MARK_EMBER := 0.7
const CROWNS_BEND_AUREX := 0.95
## The picture: close over the table's near edge, on Bram's hand and the
## stacks as they're pushed, then along to the page as the seal's pressed;
## both heads well out of it. [camera from, to, looking from, to] each.
const CROWNS_SHOT_STACKS := [Vector3(-0.22, 1.1, 0.55), Vector3(-0.12, 1.06, 0.5), Vector3(-0.25, 0.83, -0.02), Vector3(-0.15, 0.83, -0.02)]
const CROWNS_SHOT_SEAL := [Vector3(0.26, 1.08, 0.5), Vector3(0.3, 1.04, 0.44), Vector3(0.34, 0.83, -0.04), Vector3(0.36, 0.83, -0.05)]
const CROWNS_LENS := 36.0

static func _crowns_flash(w: World) -> void:
	var v := village(w)
	w.flash(Color(1, 1, 1), 0.25, 0.7)
	await Cine.wait(w, 0.25)
	var root := Node3D.new()
	root.name = "CrownsMemory"
	v.add_child(root)
	root.global_position = CROWNS_AT
	# the white all round (unshaded, warm at the bottom, cold at the top)
	var dome := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 7.0
	sm.height = 14.0
	dome.mesh = sm
	var dm := StandardMaterial3D.new()
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dm.cull_mode = BaseMaterial3D.CULL_FRONT
	dm.albedo_color = Color(0.9, 0.9, 0.93)
	dome.material_override = dm
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(dome)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.93, 0.82)
	lamp.light_energy = 2.2
	lamp.omni_range = 6.0
	lamp.position = Vector3(-0.8, 2.2, 1.2)
	lamp.shadow_enabled = true
	root.add_child(lamp)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.36, 0.26, 0.18)
	wood.roughness = 0.9
	var snow := StandardMaterial3D.new()
	snow.albedo_color = Color(0.95, 0.96, 1.0)
	snow.roughness = 0.7
	# the snowy ground and the trestle (its top, and a dusting of snow at the ends)
	v.box(root, Vector3(6.0, 0.04, 6.0), Vector3(0, -0.02, 0), snow)
	v.box(root, Vector3(1.3, 0.05, 0.62), Vector3(0, 0.78, 0), wood)
	v.box(root, Vector3(0.3, 0.012, 0.6), Vector3(-0.52, 0.81, 0), snow)
	for sx in [-0.5, 0.5]:
		v.box(root, Vector3(0.05, 0.8, 0.5), Vector3(sx, 0.38, 0), wood, Vector3(0, 0, 0.06 * sign(sx)))
	# the purse, heavy, set down at the near end, its mouth open
	var purse := _purse()
	purse.position = Vector3(-0.5, 0.805, -0.19)
	purse.rotation.y = 0.5
	root.add_child(purse)
	# the stacks, counted out, and the page at the far end
	var stacks: Array = []
	var coin_mesh := CylinderMesh.new()
	coin_mesh.top_radius = COIN_R
	coin_mesh.bottom_radius = COIN_R
	coin_mesh.height = COIN_H
	coin_mesh.radial_segments = 18
	coin_mesh.rings = 1
	# (4 December, the critic's fifth review: the noise over every face read as
	# biscuits. Plain bright metal now, a few coins darker with soot, and the
	# top coin of each stack showing its stamped face)
	var coin_mats := _crown_golds()
	var face_mat := _coin_face()
	var face_mesh := QuadMesh.new()
	face_mesh.size = Vector2(COIN_R * 2.0, COIN_R * 2.0)
	face_mesh.orientation = PlaneMesh.FACE_Y
	var rng := RandomNumberGenerator.new()
	rng.seed = 4000
	for i in CROWN_STACKS:
		var st := Node3D.new()
		st.name = "Stack%d" % i
		st.position = CROWNS_FROM + Vector3((i % 5) * 0.058, 0.0, (i / 5) * 0.062)
		for k in CROWN_COINS:
			var c := MeshInstance3D.new()
			c.mesh = coin_mesh
			c.material_override = coin_mats[0 if rng.randf() < 0.55 else (1 if rng.randf() < 0.6 else 2)]
			c.position = Vector3(rng.randf_range(-0.0025, 0.0025), COIN_H * (k + 0.5), rng.randf_range(-0.0025, 0.0025))
			c.rotation = Vector3(rng.randf_range(-0.03, 0.03), rng.randf() * TAU, rng.randf_range(-0.03, 0.03))
			st.add_child(c)
			if k == CROWN_COINS - 1:
				var f := MeshInstance3D.new()
				f.mesh = face_mesh
				f.material_override = face_mat
				f.position = Vector3(0, COIN_H * 0.5 + 0.0004, 0)
				c.add_child(f)
		st.scale = Vector3(1.0, 0.01, 1.0)
		root.add_child(st)
		stacks.append(st)
	# (a few loose, out of the purse's mouth)
	for i in 3:
		var c := MeshInstance3D.new()
		c.mesh = coin_mesh
		c.material_override = coin_mats[i % 3]
		c.position = Vector3(-0.44 + i * 0.03, 0.805 + COIN_H * 0.5, -0.1 + i * 0.012)
		c.rotation = Vector3(0, rng.randf() * TAU, 0)
		var f := MeshInstance3D.new()
		f.mesh = face_mesh
		f.material_override = face_mat
		f.position = Vector3(0, COIN_H * 0.5 + 0.0004, 0)
		c.add_child(f)
		root.add_child(c)
	var page := MeshInstance3D.new()
	var pq := QuadMesh.new()
	pq.size = Vector2(0.21, 0.29)
	pq.orientation = PlaneMesh.FACE_Y
	page.mesh = pq
	var pmat := StandardMaterial3D.new()
	pmat.albedo_texture = NameSign._paper(0.62)
	pmat.albedo_color = Color(0.86, 0.82, 0.74)
	pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	pmat.alpha_scissor_threshold = 0.5
	pmat.roughness = 0.9
	pmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	page.material_override = pmat
	page.position = CROWNS_PAGE
	page.rotation.y = 0.12
	root.add_child(page)
	var seal := MeshInstance3D.new()
	var sc := CylinderMesh.new()
	sc.top_radius = 0.026
	sc.bottom_radius = 0.029
	sc.height = 0.006
	sc.radial_segments = 24
	seal.mesh = sc
	var wax := StandardMaterial3D.new()
	wax.albedo_color = Color(0.62, 0.1, 0.08)
	wax.roughness = 0.35
	seal.material_override = wax
	seal.position = CROWNS_SEAL
	seal.scale = Vector3.ONE * 0.01
	root.add_child(seal)
	# the seal's face, pressed into the wax: a coin crossed with a key
	var face := MeshInstance3D.new()
	var fq := QuadMesh.new()
	fq.size = Vector2(0.05, 0.05)
	fq.orientation = PlaneMesh.FACE_Y
	face.mesh = fq
	var fmat2 := StandardMaterial3D.new()
	fmat2.albedo_texture = _ironvault_seal_tex()
	fmat2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fmat2.roughness = 0.35
	face.material_override = fmat2
	face.position = Vector3(0, 0.0032, 0)
	seal.add_child(face)
	# snow coming down
	var fall := GPUParticles3D.new()
	fall.amount = [40, 70, 110][clampi(v.quality, 0, 2)]
	fall.lifetime = 5.0
	fall.preprocess = 5.0
	var fm := ParticleProcessMaterial.new()
	fm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	fm.emission_box_extents = Vector3(2.0, 0.1, 2.0)
	fm.direction = Vector3.DOWN
	fm.initial_velocity_min = 0.3
	fm.initial_velocity_max = 0.5
	fm.gravity = Vector3(0, -0.2, 0)
	fall.process_material = fm
	var flq := QuadMesh.new()
	flq.size = Vector2(0.018, 0.018)
	var fmat := StandardMaterial3D.new()
	fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fmat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	fmat.albedo_color = Color(1, 1, 1)
	flq.material = fmat
	fall.draw_pass_1 = flq
	fall.position = Vector3(0, 2.6, 0)
	fall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(fall)
	# the two of them, their hands and sleeves all that's seen
	var bram: Figure3D = null
	var aurex: Figure3D = null
	var bram_look := "bram_coat" if Figure3D.has_model("bram_coat") else "bram"
	var bm := Figure3D.make(bram_look, bram_look)
	if bm is Figure3D:
		bram = bm as Figure3D
		root.add_child(bram)
		bram.position = CROWNS_BRAM
		bram.snap_face(Vector3.RIGHT)
		bram.bend_over(CROWNS_BEND, 0.01)
		# (the mark the player saw at first light, fresh: a little of the
		# coal still in it)
		NameSign.mark(bram, "right", CROWNS_MARK_EMBER)
	else:
		bm.queue_free()
	if Figure3D.has_model("merchant"):
		var am := Figure3D.make("merchant", "merchant")
		if am is Figure3D:
			aurex = am as Figure3D
			root.add_child(aurex)
			aurex.position = CROWNS_AUREX
			aurex.snap_face(Vector3.LEFT)
			aurex.bend_over(CROWNS_BEND_AUREX, 0.01)
			_signet(aurex)
		else:
			am.queue_free()
	var t0 := root.global_position
	var sa: Array = CROWNS_SHOT_STACKS
	Cine.drift(w, t0 + sa[0], t0 + sa[1], t0 + sa[2], t0 + sa[3], 2.9, CROWNS_LENS)
	# counted out, a stack at a time, from the purse
	var tw := root.create_tween()
	for c in stacks:
		tw.tween_property(c, "scale", Vector3.ONE, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# Bram's hand comes down behind the stacks and pushes them across
	var hold := Node3D.new()
	root.add_child(hold)
	var behind := CROWNS_FROM + Vector3(-0.07, 0.075, 0.03)
	hold.position = behind + Vector3(-0.04, 0.1, 0.04)
	if bram != null:
		bram.reach(null, hold, 0.4)
		# (4 December: turned flat, the back up, the arm couldn't get it down
		# to the stacks; pushing with the side of the hand, its back to the
		# camera, the mark glowing on it)
		bram.palm("right", Vector3(1.0, -0.35, 0.0).normalized(), 0.4)
		bram.curl("right", 0.15, 0.3)
	var ht := root.create_tween()
	ht.tween_interval(0.5)
	ht.tween_property(hold, "position", behind, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await Cine.wait(w, 1.15)
	var push := root.create_tween().set_parallel(true)
	push.tween_property(hold, "position", behind + CROWNS_PUSH, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for c in stacks:
		push.tween_property(c, "position", (c as Node3D).position + CROWNS_PUSH, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await Cine.wait(w, 1.35)
	if bram != null:
		bram.let_go(0.5)
		bram.palm("right", Vector3.ZERO, 0.5)
	# and Aurex's comes down on the wax and presses the seal (the picture
	# along to the page)
	var sb: Array = CROWNS_SHOT_SEAL
	Cine.drift(w, t0 + sb[0], t0 + sb[1], t0 + sb[2], t0 + sb[3], 4.2, CROWNS_LENS)
	var press := Node3D.new()
	root.add_child(press)
	press.position = CROWNS_SEAL + Vector3(0.03, 0.15, 0.0)
	if aurex != null:
		aurex.reach(null, press, 0.45)
		aurex.palm("right", Vector3.DOWN, 0.45)
		aurex.curl("right", 0.65, 0.3)
	var st2 := root.create_tween()
	st2.tween_property(seal, "scale", Vector3(1.15, 1.0, 1.15), 0.18)
	st2.parallel().tween_property(press, "position", CROWNS_SEAL + CROWNS_PRESS + Vector3(0.0, 0.03, 0.0), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	st2.tween_property(press, "position", CROWNS_SEAL + CROWNS_PRESS, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	st2.tween_property(seal, "scale", Vector3(1.25, 0.8, 1.25), 0.1)
	st2.tween_property(seal, "scale", Vector3.ONE, 0.14)
	st2.tween_interval(0.35)
	st2.tween_property(press, "position", CROWNS_SEAL + Vector3(0.06, 0.18, 0.0), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await Cine.say(w, "clerk", "Four thousand crowns. Paid in full, and sealed.")
	while st2.is_running():
		await Cine.wait(w, 0.1)
	await Cine.wait(w, 0.5)
	w.flash(Color(1, 1, 1), 0.25, 0.7)
	await Cine.wait(w, 0.25)
	root.queue_free()


## A worn leather purse: a sack gathered at the neck by a cord, slumped
## with the weight in it, its mouth open; the leather darker in its creases.
static func _purse() -> Node3D:
	var n := Node3D.new()
	n.name = "Purse"
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nz := FastNoiseLite.new()
	nz.seed = 17
	nz.frequency = 2.2
	var rings := 14
	var segs := 22
	# (its profile: height, radius, from the base up to the flared mouth)
	var prof := [[0.0, 0.0], [0.01, 0.055], [0.03, 0.085], [0.06, 0.098], [0.09, 0.094], [0.115, 0.078], [0.135, 0.055],
		[0.15, 0.034], [0.158, 0.028], [0.166, 0.031], [0.176, 0.042], [0.186, 0.05], [0.192, 0.052], [0.196, 0.05]]
	var pts: Array = []
	for r in rings:
		var row: Array = []
		var y: float = prof[r][0]
		var rad: float = prof[r][1]
		for sgi in segs + 1:
			var a := TAU * sgi / segs
			var lump := 1.0 + 0.09 * nz.get_noise_3d(cos(a), y * 6.0, sin(a)) * (1.0 if r > 0 else 0.0)
			# (slumped: wider one way, its weight sagging out)
			row.append(Vector3(cos(a) * rad * lump * 1.12, y * (0.9 + 0.1 * cos(a * 2.0)), sin(a) * rad * lump * 0.92))
		pts.append(row)
	for r in rings - 1:
		for sgi in segs:
			var a: Vector3 = pts[r][sgi]
			var b: Vector3 = pts[r][sgi + 1]
			var c: Vector3 = pts[r + 1][sgi + 1]
			var d: Vector3 = pts[r + 1][sgi]
			var u0 := float(sgi) / segs
			var u1 := float(sgi + 1) / segs
			var v0 := float(r) / (rings - 1)
			var v1 := float(r + 1) / (rings - 1)
			for tri in [[a, Vector2(u0, v0)], [c, Vector2(u1, v1)], [b, Vector2(u1, v0)], [a, Vector2(u0, v0)], [d, Vector2(u0, v1)], [c, Vector2(u1, v1)]]:
				st.set_uv(tri[1])
				st.add_vertex(tri[0])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var leather := StandardMaterial3D.new()
	var tex := NoiseTexture2D.new()
	tex.width = 128
	tex.height = 128
	var tn := FastNoiseLite.new()
	tn.frequency = 0.06
	tn.fractal_octaves = 4
	tex.noise = tn
	var g := Gradient.new()
	g.set_color(0, Color(0.13, 0.07, 0.035))
	g.set_color(1, Color(0.42, 0.26, 0.14))
	tex.color_ramp = g
	tex.seamless = true
	leather.albedo_texture = tex
	leather.roughness = 0.72
	leather.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = leather
	n.add_child(mi)
	# the cord round its neck, and its tails
	var cord := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.026
	tm.outer_radius = 0.034
	tm.rings = 18
	tm.ring_segments = 8
	cord.mesh = tm
	var cm := StandardMaterial3D.new()
	cm.albedo_color = Color(0.22, 0.15, 0.09)
	cm.roughness = 0.9
	cord.material_override = cm
	cord.position = Vector3(0, 0.145, 0)
	cord.scale = Vector3(1.12, 1.0, 0.92)
	n.add_child(cord)
	for k in 2:
		var tail := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = 0.0035
		cy.bottom_radius = 0.0035
		cy.height = 0.08
		tail.mesh = cy
		tail.material_override = cm
		tail.position = Vector3(0.035, 0.12 - k * 0.01, 0.01 + k * 0.012)
		tail.rotation = Vector3(0.3 + k * 0.3, 0.0, 0.7)
		n.add_child(tail)
	return n


## The crowns' gold: bright, worn, and dark with soot (a few of them: "gold
## that smelled of ash", as Nell says).
static func _crown_golds() -> Array:
	var out: Array = []
	for c: Color in [COIN_GOLD, Color(0.78, 0.6, 0.27), Color(0.36, 0.27, 0.15)]:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.metallic = 0.92
		m.roughness = 0.3 if c == COIN_GOLD else 0.5
		out.append(m)
	return out


## A crown's face as it shows on the top of a stack: a raised rim, a ring of
## pellets and a crown struck in the middle.
static var _coin_img: ImageTexture

static func _coin_face() -> StandardMaterial3D:
	if _coin_img == null:
		var svg := "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64'>" + \
			"<defs><radialGradient id='g' cx='40%' cy='35%' r='70%'><stop offset='0' stop-color='#ffe39a'/><stop offset='1' stop-color='#b98a2e'/></radialGradient></defs>" + \
			"<circle cx='32' cy='32' r='31' fill='url(#g)'/>" + \
			"<circle cx='32' cy='32' r='28' fill='none' stroke='#8a6420' stroke-width='3'/>" + \
			"<circle cx='32' cy='32' r='23' fill='none' stroke='#a37a2a' stroke-width='2' stroke-dasharray='2 3'/>" + \
			"<path d='M18 40 L20 24 L26 32 L32 20 L38 32 L44 24 L46 40 Z' fill='#9a7224' stroke='#7a5718' stroke-width='1.5'/>" + \
			"<rect x='18' y='40' width='28' height='4' fill='#7a5718'/></svg>"
		var img := Image.new()
		if img.load_svg_from_string(svg, 2.0) != OK:
			img = Image.create(8, 8, false, Image.FORMAT_RGBA8)
			img.fill(COIN_GOLD)
		img.generate_mipmaps()
		_coin_img = ImageTexture.create_from_image(img)
	var m := StandardMaterial3D.new()
	m.albedo_texture = _coin_img
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.metallic = 0.92
	m.roughness = 0.3
	return m


## Ironvault's seal as pressed in the wax: a coin, crossed with a key.
static var _seal_img: ImageTexture

static func _ironvault_seal_tex() -> ImageTexture:
	if _seal_img != null:
		return _seal_img
	var svg := "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 128 128'>" + \
		"<circle cx='64' cy='64' r='58' fill='#8f1a12'/>" + \
		"<circle cx='64' cy='64' r='46' fill='none' stroke='#5a0c08' stroke-width='5'/>" + \
		"<circle cx='64' cy='64' r='38' fill='#a8241a' stroke='#6e110b' stroke-width='3'/>" + \
		"<circle cx='64' cy='64' r='30' fill='none' stroke='#c9392c' stroke-width='2' stroke-dasharray='3 3'/>" + \
		"<g transform='rotate(-40 64 64)' fill='#4e0a06'>" + \
		"<circle cx='64' cy='30' r='12' fill='none' stroke='#4e0a06' stroke-width='6'/>" + \
		"<rect x='60' y='40' width='8' height='60' rx='2'/>" + \
		"<rect x='68' y='84' width='12' height='6'/><rect x='68' y='94' width='9' height='6'/></g>" + \
		"<circle cx='64' cy='64' r='58' fill='none' stroke='#6e110b' stroke-width='2'/></svg>"
	var img := Image.new()
	if img.load_svg_from_string(svg, 2.0) != OK:
		img = Image.create(8, 8, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.6, 0.1, 0.08))
	img.generate_mipmaps()
	_seal_img = ImageTexture.create_from_image(img)
	return _seal_img


## Aurex Sterne's signet: a heavy gold ring on his right hand's middle
## finger, its flat face dark.
static func _signet(f: Figure3D) -> void:
	if f._skel == null:
		return
	var bone := "RightHandMiddle1"
	if f._skel.find_bone(bone) < 0:
		bone = "RightHand"
	var ba := BoneAttachment3D.new()
	ba.bone_name = bone
	f._skel.add_child(ba)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.0085
	tm.outer_radius = 0.0125
	tm.rings = 16
	tm.ring_segments = 8
	ring.mesh = tm
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.95, 0.76, 0.34)
	gold.metallic = 0.95
	gold.roughness = 0.25
	ring.material_override = gold
	# (round the finger: the torus's hole along the bone)
	ring.rotation = Vector3(0, 0, PI * 0.5)
	ring.position = Vector3(0, 0.012 if bone != "RightHand" else 0.09, 0)
	ba.add_child(ring)
	var top := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 0.007
	cy.bottom_radius = 0.0075
	cy.height = 0.004
	top.mesh = cy
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.12, 0.05, 0.04)
	dark.metallic = 0.5
	dark.roughness = 0.3
	top.material_override = dark
	top.position = Vector3(0.0125, 0.0, 0.0)
	top.rotation = Vector3(0, 0, -PI * 0.5)
	ring.add_child(top)


# ======================================================= Krell's warhorse ===

## Krell's heavy warhorse (Master Script v7: she rides in on it; 5 November,
## Gary's model, assets/models/ashford/warhorse.glb: a black horse in a red
## caparison, Tripo's rig with its own clips: idle, walk, trot, canter, run,
## gallop, rear, paw_ground, tail_swish, attack_kick, hit_react, victory,
## defeat, summon). It was made in a unit box: SCALE makes it a heavy horse,
## 1.75 m at the withers. Its rider's body is put on the saddle every frame
## (following its back as it rises and dips under her) and faces the way it
## faces; she sits astride (Figure3D.ride). A Cine extra, "warhorse":
## Cine.body finds it and Cine.despawn takes it away.
class Warhorse:
	extends Node3D
	const PATH := "res://assets/models/ashford/warhorse.glb"
	## from the model's units to metres (its withers stand 0.6 high in it)
	const SCALE := 2.9
	## the model faces -x: this turns it to face +z, as everyone does
	const TURN := PI * 0.5
	## the saddle: over this bone of its spine (behind the withers), this far
	## above it (m), where the rider's seat is
	const SADDLE_BONE := "tripo__Spine_2"
	const SADDLE_UP := 0.2
	## how much ground each gait covers in a second at the clip's own pace
	## (m/s, from how far a hoof travels on the ground: Tripo's clips are
	## slow, so they're played faster to match the speed asked for)
	const GAIT_PACE := {"walk": 0.65, "trot": 1.55, "canter": 2.3}
	const LOOPS := ["idle", "walk", "trot", "canter", "run", "gallop", "tail_swish"]
	var anim: AnimationPlayer
	var skel: Skeleton3D
	var rider: Node3D
	var rider_fig: Figure3D
	var ground: Callable
	var _bone := -1

	## A warhorse standing at `at` (on the ground `ground` gives: x, z ->
	## height), facing `face`; null if the model isn't there.
	static func make(w: World, at: Vector3, face: Vector3, ground_fn: Callable) -> Warhorse:
		if not ResourceLoader.exists(PATH):
			return null
		var h := Warhorse.new()
		h.name = "Warhorse"
		h.ground = ground_fn
		w.add_child(h)
		var m: Node3D = (load(PATH) as PackedScene).instantiate()
		m.scale = Vector3.ONE * SCALE
		m.rotation.y = TURN
		h.add_child(m)
		for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		h.skel = m.find_child("Skeleton3D", true, false) as Skeleton3D
		h._bone = h.skel.find_bone(SADDLE_BONE) if h.skel != null else -1
		h.anim = m.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if h.anim != null:
			for c in LOOPS:
				if h.anim.has_animation(c):
					h.anim.get_animation(c).loop_mode = Animation.LOOP_LINEAR
			h.anim.play("idle")
		h.global_position = Vector3(at.x, h._height(at.x, at.z), at.z)
		h.face(face)
		var ex: Dictionary = w.get_meta("extras", {}) if w.has_meta("extras") else {}
		ex["warhorse"] = {"body": h, "doll": null}
		w.set_meta("extras", ex)
		h.set_meta("beast", true)
		return h

	func _height(x: float, z: float) -> float:
		return float(ground.call(x, z)) if ground.is_valid() else global_position.y

	## The way it faces, flat.
	func facing() -> Vector3:
		return Vector3(sin(rotation.y), 0.0, cos(rotation.y))

	func face(dir: Vector3) -> void:
		if Vector2(dir.x, dir.z).length() > 0.01:
			rotation.y = atan2(dir.x, dir.z)

	## Turns it to face `dir` over `secs`, stepping round on its walk.
	func turn_to(dir: Vector3, secs := 1.2) -> void:
		if Vector2(dir.x, dir.z).length() < 0.01:
			return
		var to := rotation.y + wrapf(atan2(dir.x, dir.z) - rotation.y, -PI, PI)
		play("walk", 0.25, 0.8)
		var tw := create_tween()
		tw.tween_property(self, "rotation:y", to, secs).set_trans(Tween.TRANS_SINE)
		await tw.finished
		play("idle", 0.4)

	func play(clip: String, blend := 0.3, speed := 1.0) -> void:
		if anim != null and anim.has_animation(clip):
			anim.speed_scale = speed
			anim.play(clip, blend)

	## Plays a one-off clip (paw_ground, rear) through, then stands.
	func act(clip: String) -> void:
		if anim == null or not anim.has_animation(clip):
			return
		play(clip, 0.25)
		await get_tree().create_timer(anim.get_animation(clip).length - 0.2, false).timeout
		if is_instance_valid(self) and anim.current_animation == clip:
			play("idle", 0.35)

	## Walks it (or `gait`: "trot", "canter") through `points` at `speed`
	## m/s (the clip sped up to match), over the ground, easing round into
	## each leg; then it stands.
	func walk_to(points: Array, speed: float, gait := "walk") -> void:
		play(gait, 0.4, clampf(speed / float(GAIT_PACE.get(gait, 0.65)), 0.5, 3.0))
		for p: Vector3 in points:
			var from := global_position
			var flat := Vector3(p.x - from.x, 0.0, p.z - from.z)
			var dist := flat.length()
			if dist < 0.05:
				continue
			var want := rotation.y + wrapf(atan2(flat.x, flat.z) - rotation.y, -PI, PI)
			var t := 0.0
			while t < dist / speed and is_inside_tree():
				await get_tree().process_frame
				var dt := get_process_delta_time()
				t += dt
				var q := from + flat * minf(1.0, t * speed / dist)
				global_position = Vector3(q.x, _height(q.x, q.z), q.z)
				rotation.y = lerpf(rotation.y, want, minf(1.0, dt * 2.5))
		play("idle", 0.5)

	## Puts someone on its back: their body on the saddle from now on, sat
	## astride, facing the way it faces.
	func mount(body: Node3D, fig: Figure3D) -> void:
		rider = body
		rider_fig = fig
		_process(0.0)
		if fig != null:
			fig.ride(0.0)

	func saddle() -> Vector3:
		if skel == null or _bone < 0:
			return global_position + Vector3(0, 1.75, 0)
		return skel.global_transform * skel.get_bone_global_pose(_bone).origin + Vector3.UP * SADDLE_UP

	func _process(_delta: float) -> void:
		if rider == null or not is_instance_valid(rider):
			return
		rider.global_position = saddle()
		if rider_fig != null and is_instance_valid(rider_fig):
			rider_fig.snap_face(facing())

	func _exit_tree() -> void:
		# (Cine.despawn takes the horse: its rider goes with it)
		if rider != null and is_instance_valid(rider) and rider.is_inside_tree():
			rider.visible = false


## Krell's horse, if she's riding it.
static func _warhorse(w: World) -> Warhorse:
	var b := Cine.body(w, "warhorse")
	return b as Warhorse if b is Warhorse else null


## Where to look at Krell from, for her lines: her own camera when she's on
## foot (from among the crowd, a little low); mounted, from the side of her
## horse's head, a little below her, so its head and neck don't stand
## between her and the camera. [camera, the point it looks at]
static func _krell_cam(w: World, KRELL_AT: Vector3, krell_cam: Vector3) -> Array:
	var h := _warhorse(w)
	if h == null:
		return [krell_cam, KRELL_AT + Vector3(0.5, 1.5, 0)]
	var f := h.facing()
	var side := f.cross(Vector3.UP)
	var head := Cine.head(w, "krell")
	# (on the side the crowd is, the green's: towards the Lantern)
	if side.dot(Vector3(-2, 0, 5) - KRELL_AT) < 0.0:
		side = -side
	return [head + f * 2.6 + side * 2.4 - Vector3(0, 0.55, 0), head - Vector3(0, 0.12, 0)]


## Krell on her horse: how far before her spot she drops from a canter to a
## walk (m), and where her ledger is held up there (her own frame: over the
## horse's withers, in front of her chest).
const HORSE_WALK_IN := 4.0
const LEDGER_RIDING := Vector3(0.0, 0.5, 0.34)
## (the critic's fourth review, 12) Her hand under it: where her left hand is
## held, from where the book was (her own frame), and the book on her palm
## (the palm's frame: y out of the palm, z to the fingers).
const LEDGER_HAND := Vector3(0.06, -0.03, 0.0)
const LEDGER_ELBOW := Vector3(0.171, 0.37, -0.149)   # (her own frame, in the saddle)
const LEDGER_IN_PALM := Vector3(-0.05, 0.02, 0.035)
const LEDGER_TILT := 0.4   # up on her thumb (28 December: laid flat, it came up through the page)
## Where the bailiffs stand in a line before the green, torches up.
const BAILIFF_LINE := [Vector3(9.5, 0, 3.4), Vector3(10.2, 0, 5.4), Vector3(10.4, 0, 7.6), Vector3(10.0, 0, 9.8), Vector3(9.2, 0, 11.8), Vector3(11.6, 0, 6.6)]


## Krell rides in with her bailiffs and reads the terms; Tam's note on the
## rain barrel and his lie; her answer; his drawn hand, and her stakes (the
## engine's 3D of what the reckoning film shows). Hands back the barrel and
## the note, for the scene to take away after.
static func _krell_arrives(w: World, hunters: Array, KRELL_AT: Vector3, stand: Vector3, krell_cam: Vector3) -> Dictionary:
	var v := village(w)
	var A = _area(w)
	Music.play(["ashford_burns"], 1.0, true)
	var line := BAILIFF_LINE
	for i in hunters.size():
		var start := Vector3(46.0 + i * 3.0, 0, 10.0 + (i % 3) * 1.2)
		# (3 December: stood on the road, not at 0: the road's over 3 m up
		# out there, so their run down it didn't follow the ground and they
		# ran in a metre under the grass at the green's edge; the playtest
		# bot's glitch watch found all six)
		start.y = v.height(start.x, start.z)
		Cine.spawn(w, hunters[i], "hunter", start, "Bailiff")
		A.call("_torch", v, Cine.body(w, hunters[i]))
	var krell_start := Vector3(42.0, 0, 11.0)
	krell_start.y = v.height(krell_start.x, krell_start.z)
	Cine.spawn(w, "krell", "krell", krell_start, "Krell")
	# (v7: she rides in on her heavy warhorse, Gary's model: up the road at a
	# canter with her bailiffs, then a walk onto the green, and a halt; she
	# runs in on foot, as before, when it isn't there)
	var horse: Warhorse = null
	var kf = Cine.fig(w, "krell")
	if kf is Figure3D:
		horse = Warhorse.make(w, Vector3(42.0, 0, 11.0), Vector3(-1, 0, 0), v.height)
		if horse != null:
			horse.mount(Cine.body(w, "krell"), kf)
	Cine.beast(w, "hound1", "shieldhound", Vector3(44.0, 0, 13.0), Color(1.0, 0.2, 0.15, 1.0))
	_tint_beast(w, "hound1", Color(0.06, 0.05, 0.08), 1.0)
	var ledger: Node3D = A.call("_ledger", w, "krell")
	if horse != null and ledger != null:
		ledger.position = LEDGER_RIDING   # (held over the horse's withers, not at a standing woman's waist)
	# (4 December, the critic's fourth review, 12, Gary's yes: it hung in the
	# air where it was put, her hand wherever her clip had it, and floated
	# free of her beside the awning. Now it's in her left hand, open on her
	# palm, and her hand held out where it was over the withers)
	if ledger != null and kf is Figure3D:
		var kfig := kf as Figure3D
		var hold := Node3D.new()
		hold.name = "LedgerHold"
		kfig.carry(hold, ledger.position + LEDGER_HAND)
		ledger.get_parent().remove_child(ledger)
		_in_hand(kfig, ledger, "left", Transform3D(Basis(Vector3.BACK, LEDGER_TILT), LEDGER_IN_PALM))
		kfig.reach(hold, null, 0.01)
		# (27 December: her palm turned up with the fingers left to the reach, her
		# forearm was rolled 58 degrees past where one stops, for the twenty
		# seconds she reads them the debt. Looked for, tests/arm_limits.gd: the
		# fingers straight ahead, the elbow hanging under her shoulder)
		kfig.palm("left", Vector3.UP, 0.01, 1.0, true, Vector3.BACK)
		kfig.elbow("left", LEDGER_ELBOW, 0.01)
		hold.position += Vector3(0.026, 0.0, -0.015)
	Cine.shot(w, Vector3(3.0, 2.0, 12.5), Vector3(36.0, 1.5, 10.5), 32.0)
	Cine.fade(w, 0.0, 1.0)
	for i in hunters.size():
		Cine.path(w, hunters[i], [Vector3(20.0, 0, 11.0 + (i % 3)), line[i]], 6.0, "run")
	Cine.path(w, "hound1", [Vector3(20.0, 0, 13.0), KRELL_AT + Vector3(1.0, 0, 1.8)], 6.5)
	if horse != null:
		var on := KRELL_AT + (Vector3(20.0, 0, 10.0) - KRELL_AT).normalized() * HORSE_WALK_IN
		await horse.walk_to([Vector3(20.0, 0, 10.0), on], 5.6, "canter")
		await horse.walk_to([KRELL_AT], 1.3, "walk")
		# the halt: she turns it to face the green, and it paws the ground
		await horse.turn_to(Vector3(-2, 0, 5) - KRELL_AT, 0.8)
		horse.act("paw_ground")
	else:
		await Cine.path(w, "krell", [Vector3(20.0, 0, 10.0), KRELL_AT], 5.6, "run")
	for i in hunters.size():
		Cine.look(w, hunters[i], Vector3(-2, 0, 5))
	Cine.look(w, "krell", Vector3(-2, 0, 5))
	await Cine.wait(w, 0.6)
	var kc := _krell_cam(w, KRELL_AT, krell_cam)
	Cine.shot(w, kc[0], kc[1], 34.0)
	await Cine.say(w, "krell", "Good evening. I hold the foreclosure notes for twenty-one properties in this valley.")
	await Cine.say(w, "krell", "By the authority of Caldus Sterne and the House of Ironvault, the terms are as follows. Every roof but the inn's is forfeit tonight.")
	await Cine.say(w, "krell", "Alternatively, you may surrender one card, the white one, and the notes are burned. I will wait five minutes.")
	# (3 December, the critic's 24: the gate and the crowns, twenty years ago,
	# in the 3D until Gary's film is in: Morne's ledger in Chapter 1 hangs on it)
	await _crowns_flash(w)
	# nobody speaks; the silence stretches
	Music.stop(1.0)
	var np := Cine.body(w, "nell").global_position
	if horse != null:
		# (over her shoulder from the saddle's height, behind her head)
		var hf := horse.facing()
		Cine.shot(w, Cine.head(w, "krell") - hf * 0.9 + hf.cross(Vector3.UP) * 0.5 + Vector3(0, 0.15, 0), Vector3(-1.4, 1.2, 6.2), 42.0)
	else:
		Cine.shot(w, KRELL_AT + Vector3(-1.2, 1.7, 0.6), Vector3(-1.4, 1.2, 6.2), 42.0)
	await Cine.wait(w, 2.0)
	Cine.shot(w, np + Vector3(-1.0, 1.6, -3.2), np + Vector3(0.3, 1.2, 0.2), 34.0)
	await Cine.wait(w, 1.8)
	# Tam steps forward, between her horse and the path up to the inn, and
	# slaps his note on a rain barrel
	Cine.shot(w, Vector3(0.2, 1.7, 3.2), (stand + KRELL_AT) * 0.5 + Vector3(0, 1.2, 0), 38.0)
	await Cine.walk(w, "tam", stand, 1.1)
	Cine.look(w, "tam", KRELL_AT)
	var props := _rain_barrel(w, stand, KRELL_AT)
	_sfx(w, "hit_light", 0.9)
	var tam_cam := stand + (KRELL_AT - stand).normalized().cross(Vector3.UP) * -1.6 + Vector3(0, 1.55, 0) + (KRELL_AT - stand).normalized() * 1.3
	Cine.shot(w, tam_cam, Cine.head(w, "tam"), 30.0)
	# (17 December, the critic's Prologue 27: the letter's midnight, last night)
	await Cine.say(w, "tam", "It fell due at midnight. Take the mill, Huntmaster. It's yours. But you leave the people out of this.")
	await Cine.say(w, "tam", "The one you're looking for, the Unsworn, they fled over the northern ridge hours ago.")
	# she looks down at the note, then at Tam, and leans forward with a cold,
	# almost sympathetic smile, her eyes on where he's planted his boots
	if horse != null:
		# (her face, up on the horse, from a little below and to its side)
		var kh := Cine.head(w, "krell")
		var hf := horse.facing()
		var hs := hf.cross(Vector3.UP)
		if hs.dot(Vector3(-2, 0, 5) - KRELL_AT) < 0.0:
			hs = -hs
		Cine.shot(w, kh + hf * 1.7 + hs * 2.2 - Vector3(0, 0.35, 0), kh - Vector3(0, 0.08, 0), 26.0)
	else:
		Cine.shot(w, KRELL_AT + Vector3(-3.0, 1.65, -0.9), KRELL_AT + Vector3(0, 1.45, 0), 26.0)
	await Cine.wait(w, 1.6)
	await Cine.say(w, "krell", "A brave lie, Miller. But you're a terrible card player.")
	await Cine.say(w, "krell", "You put your body between my hounds and the inn before you even opened your mouth.")
	await Cine.say(w, "krell", "Guards, search every building. Collect every note. If they don't have the coin, take the property.")
	# he reaches into his coat: not for another note. A worn deck. The crowd gasps.
	Cine.shot(w, tam_cam, Cine.head(w, "tam") - Vector3(0, 0.3, 0), 36.0)   # (his face and the deck)
	var deck: Node3D = A.call("_card_box")
	A.call("_hold_box", w, "tam", deck)
	await Cine.wait(w, 0.8)
	for c in _c(w, "CROWD"):
		Cine.hop(w, String(c[0]), 0.08)
	await Cine.say(w, "tam", "I challenge the debt, Huntmaster! Under the Covenant, you cannot refuse a drawn hand.")
	kc = _krell_cam(w, KRELL_AT, krell_cam)
	Cine.shot(w, kc[0], kc[1], 34.0)
	await Cine.say(w, "krell", "Fair enough, Miller. I can't refuse you. But the stakes are mine to set.")
	await Cine.say(w, "krell", "And I'd rather nobody else in this valley tried it. So: your life. Draw your Essence.")
	A.call("_close_ledger", w, ledger)
	return props


## The reckoning as Gary's own film (StoryFilm "reckoning": Krell's arrival to
## her stakes), when it's there. It leaves the green as the 3D version does:
## the bailiffs in their line with their torches, Krell and her hound of
## shadow, Tam where he planted his boots with his deck in his hand, his note
## on the rain barrel. Hands back the barrel and the note ({}: the film
## couldn't play, and the 3D version plays instead).
static func _krell_film(w: World, hunters: Array, KRELL_AT: Vector3, stand: Vector3) -> Dictionary:
	var v := village(w)
	var A = _area(w)
	var r := await StoryFilm.play(w, "reckoning")
	if not r.get("played", true):
		return {}
	for i in hunters.size():
		Cine.spawn(w, hunters[i], "hunter", BAILIFF_LINE[i], "Bailiff")
		A.call("_torch", v, Cine.body(w, hunters[i]))
		Cine.look(w, hunters[i], Vector3(-2, 0, 5))
	Cine.spawn(w, "krell", "krell", KRELL_AT, "Krell")
	Cine.look(w, "krell", Vector3(-2, 0, 5))
	# (on her horse, as the film has her)
	var kf = Cine.fig(w, "krell")
	if kf is Figure3D:
		var horse := Warhorse.make(w, KRELL_AT, Vector3(-2, 0, 5) - KRELL_AT, v.height)
		if horse != null:
			horse.mount(Cine.body(w, "krell"), kf)
	Cine.beast(w, "hound1", "shieldhound", KRELL_AT + Vector3(1.0, 0, 1.8), Color(1.0, 0.2, 0.15, 1.0))
	_tint_beast(w, "hound1", Color(0.06, 0.05, 0.08), 1.0)
	Cine.place(w, "tam", stand, KRELL_AT)
	var props := _rain_barrel(w, stand, KRELL_AT)
	A.call("_hold_box", w, "tam", A.call("_card_box"))
	Music.stop(0.5)
	return props


## Tam's rain barrel, beside where he stands, with his note slapped down on it.
static func _rain_barrel(w: World, stand: Vector3, KRELL_AT: Vector3) -> Dictionary:
	var v := village(w)
	var barrel := v.make_barrel()
	v.add_child(barrel)
	var bpos := stand + (KRELL_AT - stand).normalized().cross(Vector3.UP) * 0.9
	barrel.global_position = Vector3(bpos.x, v.height(bpos.x, bpos.z) + AshfordVillage.BARREL_HALF, bpos.z)
	barrel.set_meta("p1_prop", true)
	var note := AshfordP1.letter(v)
	v.add_child(note)
	note.global_position = barrel.global_position + Vector3(0, AshfordVillage.BARREL_HALF + 0.01, 0)
	note.rotation = Vector3(-PI * 0.5, 0.4, 0)
	note.scale = Vector3.ONE * 0.9
	return {"barrel": barrel, "note": note}

## Tam's duel: his River Hound against Krell's hound of shadow, in the
## Circle on the green. It tears through her; the feedback shatters his Ward
## and he goes down, his life drawn out of him. Nell screams and drops to her
## knees.
static func _tam_falls(w: World, krell_at: Vector3, tam_at: Vector3) -> void:
	var v := village(w)
	var A = _area(w)
	A.call("_stage", w, {"tam": tam_at}, krell_at)
	Cine.look(w, "tam", krell_at)
	var mid := (krell_at + tam_at) * 0.5
	var across := (krell_at - tam_at).normalized()
	var side := across.cross(Vector3.UP)
	# the River Hound, called out of his card, and Krell's hound of shadow
	var rh_at := tam_at + across * 1.4
	# (Gary's own River Hound when it's made; until then a Shieldhound tinted river blue)
	var own_hound := ResourceLoader.exists("res://assets/models/creatures/river_hound.glb")
	# (Gary's has its own eyes: the glowing ones are placed for the Shieldhound's
	# head, and would hang in the air in front of hers)
	Cine.beast(w, "river_hound", "river_hound" if own_hound else "shieldhound", rh_at, Color(0, 0, 0, 0) if own_hound else Color(0.7, 0.9, 1.0, 1.0))
	if not own_hound:
		_tint_beast(w, "river_hound", Color(0.3, 0.62, 0.9), 0.75)
	var hp: Node3D = Cine.body(w, "hound1")
	if hp != null:
		Cine.place(w, "hound1", krell_at - across * 1.4, tam_at)
	Cine.look(w, "river_hound", krell_at)
	var ring: MeshInstance3D = _ring(w, mid, 2.6)
	Cine.shot(w, mid + side * 6.0 + Vector3(0, 2.4, 0), mid + Vector3(0, 0.8, 0), 40.0)
	Cine.fade(w, 0.0, 0.8)   # (up out of the tunnel's black)
	Music.play(["sigilfall"], 0.5, true)
	await Cine.wait(w, 1.6)
	# it tears through her
	Cine.beast_play(w, "hound1", "attack", 1.3)
	Cine.path(w, "hound1", [rh_at + across * 0.3], 9.0)
	await Cine.wait(w, 0.45)
	_sfx(w, "hit_heavy", 0.8)
	w.shake(0.4)
	var rhb := Cine.body(w, "river_hound")
	if rhb != null:
		var gone := w.create_tween()
		gone.tween_property(rhb, "scale", Vector3(1.3, 0.05, 1.3), 0.35).set_trans(Tween.TRANS_QUAD)
		gone.tween_callback(func() -> void:
			if is_instance_valid(rhb):
				rhb.visible = false)
		v.glow_sprite(v, rh_at + Vector3(0, 0.6, 0), Color(0.5, 0.8, 1.0), 1.4, 0.7)
	await w.flash(Color(0.6, 0.8, 1.0), 0.06, 0.5)
	# the feedback shatters his Ward; he goes down, clutching his chest
	var tf = Cine.fig(w, "tam")
	Cine.shot(w, tam_at + side * 2.4 + Vector3(0, 1.4, 0) - across * 0.6, tam_at + Vector3(0, 1.1, 0), 40.0)
	if tf is Figure3D:
		A.call("_case_falls", w, "tam")
		(tf as Figure3D).pose("defeat", 0.45, 0.3)
	await Cine.wait(w, 1.0)
	if tf is Figure3D:
		(tf as Figure3D).let_go(0.05)
		A.call("_tam_down", tf, 0.15)
	await Cine.wait(w, 1.6)
	if is_instance_valid(ring):
		var rf := w.create_tween()
		rf.tween_property(ring, "scale", Vector3.ONE * 0.01, 0.8)
		rf.tween_callback(ring.queue_free)
	# Nell screams, and drops to her knees
	var np := Cine.body(w, "nell").global_position
	var to_t := (tam_at - np)
	to_t.y = 0.0
	to_t = to_t.normalized()
	Cine.place(w, "nell", np, tam_at)
	Cine.shot(w, np - to_t * 3.0 - to_t.cross(Vector3.UP) * 1.4 + Vector3(0, 1.5, 0), np + to_t * 1.5 + Vector3(0, 0.8, 0), 32.0)   # (from her left: Hob stood in the way on her right)
	await Cine.say(w, "nell", "Tam!", 2.0)
	A.call("_kneel", w, "nell", 0.6)
	await Cine.wait(w, 1.6)
	Music.stop(2.0)



## (2 December, Gary's "3 yes" to "'But a borrowed death is never paid in
## full. It gathers interest.' moved from the end of the Night of the White
## Sky to Lantern Night, said when Tam dies: shown, then named".) Krell has
## just said "The debt is settled." over him; the picture goes back to Tam
## where he fell, Nell on her knees by him, and Morrowen answers her: the
## same words and Gary's recording of them (0005), its "But" now answering
## Krell. The death Bram took on twenty years ago has come due with the Age,
## and Tam is the first to pay its interest. A breath on the picture after,
## then back to Krell for her last order. (Its words are WhiteSky's, so the
## voice sheet keeps its number.) `interest_here` false leaves it out (the
## tests' before); `interest_said`: the tests'.
static var interest_here := true
static var interest_said := false
const INTEREST_BEFORE := 0.6
const INTEREST_AFTER := 1.0
## Where the picture looks at him from (2 December, later: its first place,
## fixed behind Nell, had a villager's arm filling a third of the frame).
## Low, this far from him, on the first bearing round him, starting past
## Nell's shoulder, whose line to him passes nobody standing (or a house)
## by less than INTEREST_CLEAR, and that's INTEREST_NELL from Nell herself.
const INTEREST_CAM_D := 3.8
const INTEREST_CAM_H := 1.3
const INTEREST_CLEAR := 0.55
const INTEREST_NELL := 1.5
const INTEREST_BEARINGS := [20.0, -20.0, 45.0, -45.0, 0.0, 70.0, -70.0, 100.0, -100.0, 135.0, -135.0, 180.0]
static var interest_cam := Vector3.ZERO   # (the tests': where it looked from,
static var interest_gap := -1.0           # and how near anyone stood to its line to him, m)

static func _tam_paid(w: World, tam_at: Vector3) -> void:
	if not interest_here:
		return
	var nb := Cine.body(w, "nell")
	var np: Vector3 = nb.global_position if nb != null else tam_at + Vector3(1.0, 0.0, 0.0)
	var to_t := tam_at - np
	to_t.y = 0.0
	to_t = to_t.normalized() if to_t.length() > 0.01 else Vector3.FORWARD
	# (low, past Nell's shoulder to him on the grass if that's clear, the
	# picture creeping in slowly while she speaks; on the middle of him as he
	# lies, where he stood to his head, so all of him is in it)
	var hd := Cine.head(w, "tam")
	var mid := tam_at
	if hd != Vector3.ZERO and Vector2(hd.x - tam_at.x, hd.z - tam_at.z).length() < 2.5:
		mid = tam_at.lerp(Vector3(hd.x, tam_at.y, hd.z), 0.5)
	var from := _tam_cam(w, mid, np, to_t)
	interest_cam = from
	var look := mid - Vector3(0, 0.3, 0)   # (him a little above the words)
	Cine.drift_tween(w, from, from.lerp(look, 0.18), look, look, 7.5, 30.0)
	await Cine.wait(w, INTEREST_BEFORE)
	interest_said = true
	await Cine.say(w, "morrowen", String(WhiteSky.DEBT_INTEREST.say))
	await Cine.wait(w, INTEREST_AFTER)


## The first of INTEREST_BEARINGS (degrees round Tam from the side Nell
## kneels on) with a clear line to him; the first of them if none is.
static func _tam_cam(w: World, tam_at: Vector3, np: Vector3, to_t: Vector3) -> Vector3:
	var t2 := Vector2(tam_at.x, tam_at.z)
	var n2 := Vector2(np.x, np.z)
	var ppl: Array = []
	for p in Cine.people(w):
		var c: Vector2 = p[0]
		# (Tam himself, lying there, and Nell, judged by her own distance)
		if c.distance_to(t2) < 1.1 or c.distance_to(n2) < 0.25:
			continue
		ppl.append(p)
	var things := Cine.blockers(w)
	var first := Vector3.ZERO
	for deg in INTEREST_BEARINGS:
		var d := (-to_t).rotated(Vector3.UP, deg_to_rad(float(deg)))
		var cam := tam_at + d * INTEREST_CAM_D + Vector3(0, INTEREST_CAM_H, 0)
		if first == Vector3.ZERO:
			first = cam
		var c2 := Vector2(cam.x, cam.z)
		if c2.distance_to(n2) < INTEREST_NELL:
			continue
		if Cine._crossings(ppl, c2, t2, INTEREST_CLEAR, false, false) > 0:
			continue
		if Cine._crossings(things, c2, t2, 0.25, false, false) > 0:
			continue
		interest_gap = _nearest_to(ppl, c2, t2)
		return cam
	interest_gap = _nearest_to(ppl, Vector2(first.x, first.z), t2)
	return first


static func _nearest_to(ppl: Array, a: Vector2, b: Vector2) -> float:
	var best := 99.0
	var ab := b - a
	for p in ppl:
		var o: Vector2 = p[0]
		var t := clampf((o - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		best = minf(best, (a + ab * t).distance_to(o))
	return best


## Tam's duel as Gary's own film (StoryFilm "tams_hand": the duel, his fall,
## Nell, and Krell's orders), when it's there. It leaves the green as the 3D
## version does: Tam down, Nell on her knees by him, Krell's hound back by
## her. False if the film couldn't play.
static func _tam_film(w: World, krell_at: Vector3, tam_at: Vector3) -> bool:
	var A = _area(w)
	A.call("_stage", w, {"tam": tam_at}, krell_at)
	var r := await StoryFilm.play(w, "tams_hand")
	if not r.get("played", true):
		return false
	var across := (krell_at - tam_at).normalized()
	Cine.place(w, "hound1", krell_at - across * 1.4, tam_at)
	var tf = Cine.fig(w, "tam")
	if tf is Figure3D:
		A.call("_case_falls", w, "tam", 0.0)
		(tf as Figure3D).let_go(0.0)
		A.call("_tam_down", tf, 0.0)
	var nb := Cine.body(w, "nell")
	if nb != null:
		Cine.place(w, "nell", nb.global_position, tam_at)
		A.call("_kneel", w, "nell", 0.01)
	Music.stop(0.5)
	return true


## From a distant ridge: two enforcers draw cards on the moonlit green. One
## summons a controlled line of fire to stop the villagers passing, touching
## no house; the other binds a resisting villager in glowing strands and
## forces them to their knees. Soldiers search the houses behind. No roof burns.
const RESTRAINT_A := Vector3(-3.0, 0, 9.0)
const RESTRAINT_B := Vector3(4.0, 0, 9.6)


## Where each hunter runs as the restraint falls.
static func _restraint_ways(hunters: Array) -> Array:
	var out: Array = []
	for k in hunters.size():
		if k == 0:
			out.append([RESTRAINT_A + Vector3(0, 0, -1.4)])
		elif k == 1:
			out.append([Vector3(-6.4, 0, 5.4)])
		else:
			out.append([Vector3(-14.0 + k * 6.0, 0, -12.0 + (k % 2) * 4.0)])
	return out


## (17 December, the evening review's G3: the six hunters' ways round the
## green worked out a frame apiece over Morrowen's words on Tam, where nobody
## moves; worked out as they set off, they stopped the picture for a third
## of a second under "If anyone interferes", Cine.plan)
static func _plan_restraint(w: World, hunters: Array) -> void:
	var ways := _restraint_ways(hunters)
	for k in hunters.size():
		await w.get_tree().process_frame
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		Cine.plan(w, String(hunters[k]), ways[k])


static func _restraint(w: World, hunters: Array) -> void:
	var v := village(w)
	var A = _area(w)
	var fire_line: Array = []
	var a := RESTRAINT_A
	var b := RESTRAINT_B
	var ways := _restraint_ways(hunters)
	for k in hunters.size():
		Cine.path(w, String(hunters[k]), ways[k], 3.0 if k < 2 else 2.6, "run")
	await Cine.wait(w, 1.2)
	# the ridge
	Cine.shot(w, Vector3(-26.0, 22.0, 36.0), Vector3(0.0, 0.5, 7.0), 34.0)
	# (and the villager who'll be bound already where they're caught: they
	# jumped a metre there in the middle of the picture. 28 December)
	var bound := String(_c(w, "CROWD")[6][0])
	var bp := Vector3(-7.2, 0, 4.6)
	Cine.place(w, bound, bp, Vector3(-6.4, 0, 5.4))
	for i in 12:
		var p := a.lerp(b, i / 11.0)
		p.y = v.height(p.x, p.z) + 0.35
		fire_line.append(v.glow_sprite(v, p, Color(1.0, 0.5, 0.15), 0.9, 1.6))
		await Cine.wait(w, 0.06)
	var fl := Cine.light(w, (a + b) * 0.5 + Vector3(0, 1.0, 0), Color(1.0, 0.55, 0.2), 2.2, 9.0)
	# a villager bound in light, forced down
	var strands := v.glow_sprite(v, bp + Vector3(0, 0.9, 0), Color(0.6, 0.85, 1.0), 1.1, 1.8)
	A.call("_kneel", w, bound, 0.8)
	await Cine.wait(w, 3.2)
	Cine.shot(w, Vector3(-6.0, 1.8, 13.0), (a + b) * 0.5 + Vector3(0, 0.8, 0), 40.0)
	await Cine.wait(w, 2.4)
	for g in fire_line + [strands]:
		if is_instance_valid(g):
			(g as Node).queue_free()
	if is_instance_valid(fl):
		fl.queue_free()


## A ring of light on the ground (the duelling Circle).
static func _ring(w: World, at: Vector3, r: float) -> MeshInstance3D:
	var v := village(w)
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = r - 0.06
	tm.outer_radius = r
	tm.rings = 48
	tm.ring_segments = 4
	mi.mesh = tm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.85, 0.75, 0.45)
	mi.material_override = m
	mi.scale = Vector3(1, 0.05, 1)
	v.add_child(mi)
	mi.global_position = Vector3(at.x, v.height(at.x, at.z) + 0.03, at.z)
	return mi


## A beast's colour: every mesh in it tinted, and see-through when alpha < 1.
static func _tint_beast(w: World, id: String, col: Color, alpha: float) -> void:
	var b := Cine.body(w, id)
	if b == null:
		return
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col, alpha)
	m.roughness = 0.6
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.emission_enabled = true
		m.emission = col * 0.5
	for mi in b.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = m


static func _sfx(w: World, sound: String, pitch := 1.0) -> void:
	w.area.call("_sfx", w, sound, pitch)


# ============================================================ the tunnel ===

## The tunnel Bram dug the year they came: low, shored with old timber, dark
## but for his Ward marks, each glowing faintly as he passes it. Walked: the
## player follows him to the far end, where the thorn roots let the last of
## the dusk in.
static func tunnel(w: World) -> void:
	var v := village(w)
	var t := _tunnel_room(v)
	InnRooms.inside(v)
	_only(w, ["bram", "player"])
	var start: Vector3 = t.start
	var end: Vector3 = t.end
	Cine.place(w, "bram", start + Vector3(0, 0, -1.6), end)
	Cine.place(w, "player", start, end)
	var cam := (t.root as Node3D).to_global(Vector3(0.0, 1.55, 1.2))
	Cine.shot(w, cam, start + Vector3(0, 1.0, -1.6), 52.0)
	# the camera comes along behind him, low under the timbers
	t["cam_follow"] = func(p: Vector3) -> Vector3: return p + Vector3(0.0, 1.5, 2.3)
	await Cine.fade(w, 0.0, 0.8)
	Game.set_flag("objective", "Follow Bram through the tunnel.")
	w.hud.set_objective("Follow Bram through the tunnel.")
	# Bram goes on ahead at a walk, his marks lighting as he passes them
	var going := [true]
	_bram_ahead(w, t, going)
	AshfordP1.controls_on(w)
	await AshfordP1.walk_room(w, t, cam, func(p: Vector3) -> bool: return p.distance_to(end) < 1.4)
	going[0] = false
	w.hud.set_objective("")
	Game.set_flag("objective", "")
	w.hud.set_controls_visible(false)
	await Cine.fade(w, 1.0, 0.8)
	InnRooms.outside(v)
	_all_seen(w)


## Bram walking on ahead down the tunnel, three steps in front of the player
## at most, his Ward marks glowing faintly as he passes each.
const TUNNEL_BEHIND := 0.75
static func _bram_ahead(w: World, t: Dictionary, going: Array) -> void:
	var marks: Array = t.marks
	var lit := {}
	var end: Vector3 = t.end
	while going[0] and is_instance_valid(w):
		var bb := Cine.body(w, "bram")
		var p := w.player.global_position
		if bb != null:
			var lead := bb.global_position.distance_to(end)
			var mine := p.distance_to(end)
			if lead > 0.6 and mine - lead < 3.0:
				# (quicker with the player on his heels, and they can't walk through
				# him: at a run they went by with a hand in his leg. 28 December)
				var quick := lerpf(4.2, 1.4, clampf((mine - lead - TUNNEL_BEHIND) / 0.7, 0.0, 1.0))
				var step := bb.global_position.move_toward(end, quick * w.get_process_delta_time())
				bb.global_position = step
				var bf = Cine.fig(w, "bram")
				if bf != null:
					bf.walking = true
					if bf is Figure3D:
						(bf as Figure3D).gait = "run" if quick > 2.6 else "walk"
						(bf as Figure3D).pace = quick
					bf.face(end - bb.global_position, w.cam)
			else:
				var bf2 = Cine.fig(w, "bram")
				if bf2 != null:
					bf2.walking = false
			var gap := Vector2(p.x - bb.global_position.x, p.z - bb.global_position.z)
			if gap.length() < TUNNEL_BEHIND and gap.length() > 0.01:
				var back := gap.normalized() * TUNNEL_BEHIND
				w.player.global_position = Vector3(bb.global_position.x + back.x, p.y, bb.global_position.z + back.y)
			for i in marks.size():
				var m: MeshInstance3D = marks[i]
				if not lit.has(i) and m.global_position.distance_to(bb.global_position) < 1.0:
					lit[i] = true
					_mark_glow(w, m, 0.7)
		await w.get_tree().process_frame
	var bf3 = Cine.fig(w, "bram")
	if bf3 != null:
		bf3.walking = false
		if bf3 is Figure3D:
			(bf3 as Figure3D).gait = "walk"
			(bf3 as Figure3D).pace = 0.0


## The tunnel itself (built once, well below the village).
static func _tunnel_room(v: AshfordVillage) -> Dictionary:
	if v.has_meta("tunnel"):
		return v.get_meta("tunnel")
	var root := Node3D.new()
	root.name = "Tunnel"
	root.position = TUNNEL_AT
	v.add_child(root)
	var Wd := 1.7
	var H := 2.0
	var Ln := TUNNEL_LEN
	var earth := StandardMaterial3D.new()
	earth.albedo_color = Color(0.2, 0.15, 0.1)
	earth.roughness = 1.0
	v.box(root, Vector3(Wd, 0.2, Ln), Vector3(0, -0.1, -Ln * 0.5), earth)
	v.box(root, Vector3(Wd, 0.2, Ln), Vector3(0, H + 0.1, -Ln * 0.5), earth)
	for s in [-1.0, 1.0]:
		v.box(root, Vector3(0.2, H, Ln), Vector3(s * (Wd * 0.5 + 0.1), H * 0.5, -Ln * 0.5), earth)
	# old timber shoring every couple of metres
	var z := -1.0
	while z > -Ln + 1.0:
		for s in [-1.0, 1.0]:
			v.box(root, Vector3(0.14, H, 0.14), Vector3(s * (Wd * 0.5 - 0.07), H * 0.5, z), v.mats.beam_v)
		v.box(root, Vector3(Wd, 0.14, 0.16), Vector3(0, H - 0.07, z), v.mats.beam)
		z -= 2.2
	# Ward marks on the timbers
	var marks: Array = []
	var mm := StandardMaterial3D.new()
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.albedo_color = Color(0.55, 0.62, 0.9, 0.0)
	mm.albedo_texture = SealMark.texture()
	z = -2.0
	var k := 0
	while z > -Ln + 1.5:
		var mi := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.1, 0.1)
		mi.mesh = q
		mi.material_override = mm.duplicate()
		var s2 := -1.0 if k % 2 == 0 else 1.0
		mi.position = Vector3(s2 * (Wd * 0.5 - 0.15), 1.25, z)
		mi.rotation = Vector3(0, -s2 * PI * 0.5, 0)
		root.add_child(mi)
		marks.append(mi)
		z -= 2.2
		k += 1
	# a faint blue fill (the marks' own light), and the dusk at the far end
	var fill := OmniLight3D.new()
	fill.light_color = Color(0.45, 0.52, 0.85)
	fill.light_energy = 0.35
	fill.omni_range = Ln
	fill.position = Vector3(0, 1.6, -Ln * 0.5)
	root.add_child(fill)
	var dusk := OmniLight3D.new()
	dusk.light_color = Color(0.85, 0.62, 0.5)
	dusk.light_energy = 1.4
	dusk.omni_range = 5.0
	dusk.position = Vector3(0, 1.2, -Ln + 0.6)
	root.add_child(dusk)
	var roots := StandardMaterial3D.new()
	roots.albedo_color = Color(0.16, 0.12, 0.08)
	for i in 7:
		var rr := v.box(root, Vector3(0.05, 0.9, 0.05), Vector3(-0.6 + i * 0.2, H - 0.45, -Ln + 0.3), roots, Vector3(0.2 * sin(i), 0, 0.25 * cos(i)))
		rr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var out := {"root": root, "floor_y": TUNNEL_AT.y, "marks": marks,
		"start": root.to_global(Vector3(0, 0, -0.6)), "end": root.to_global(Vector3(0, 0, -Ln + 1.2)),
		"walk": Rect2(-Wd * 0.5 + 0.3, -Ln + 0.6, Wd - 0.6, Ln - 0.8), "blocks": []}
	v.set_meta("tunnel", out)
	return out


# ========================================================= the look back ===

## Gary's moment (v7): the protagonist and Bram climb out of the tunnel's
## mouth under the thorn roots on the hill above Ashford, and he turns.
## Ashford is still there, all of it: the lanterns, the Great Lantern, the
## Crooked Lantern with a light moving from window to window, grey coats on
## the green in pairs, a line of villagers kneeling by the well with their
## hands bound in light. No music, no words: the chapel bell, slow, and Nell
## crying. The player has control and nothing says what to do; if they walk
## towards the village, or stand there long enough, he takes a step down the
## hill on his own, then another; Bram's hand comes down on his shoulder and
## stays until he stops. Then Corin, out of breath, limping on a cart spoke.
static func look_back(w: World) -> void:
	var v := village(w)
	await Cine.begin(w)
	await Cine.fade(w, 1.0, 0.01)
	v.set_daylight(0.0)
	v.char_roofs()   # (the look back: the gaps in the roofline)
	Music.stop(0.5)
	var A = _area(w)
	A.call("_clear_crowd", w)
	# the village held: greys walking the green in pairs, the kneeling line
	_held_village(w)
	# the hillside: the tunnel's mouth under the thorns
	var mouth := MOUTH
	mouth.y = v.height(mouth.x, mouth.z)
	var to_v := VILLAGE_LOOK - mouth
	to_v.y = 0.0
	to_v = to_v.normalized()
	var hill := _hillside(v, mouth, to_v)
	var start := mouth + to_v * 1.2
	start.y = v.height(start.x, start.z)
	AshfordP1.put(w, "player", start, start - to_v)
	AshfordP1.put(w, "bram", mouth + to_v * 0.4 + to_v.cross(Vector3.UP) * 0.9, start)
	for n in w.npcs:
		if not (String(n.def.id) in ["player", "bram", "corin"]):
			n.doll.visible = false
	var cb := Cine.body(w, "corin")
	if cb != null:
		Cine.fig(w, "corin").visible = false
	# (17 December, the evening review's G3: the hooded figure built now,
	# behind the black, and kept out of sight until its moment: built as it
	# appeared, its model and smoke stopped the picture for 0.45 s under
	# Corin's last line)
	_collector_make(w)
	# out of the dark, and he turns
	var first := first_shot(hill, start, to_v)
	Cine.shot(w, first[0], first[1], float(first[2]))
	await Cine.fade(w, 0.0, 1.4)
	await Cine.wait(w, 0.8)
	Cine.look(w, "player", VILLAGE_LOOK)
	await Cine.wait(w, 0.9)
	# over his shoulder: Ashford, still there
	# (2 December: over his other shoulder, away from Bram, who stood beside
	# the lens as a blur down the right of the picture: the cutscene strips)
	var over := start - to_v * 1.4 + Vector3(0, 1.75, 0) - to_v.cross(Vector3.UP) * 0.45
	Cine.shot(w, over, VILLAGE_LOOK, 38.0)
	_bell_slow(w)
	var crying := _nell_crying(w)
	await Cine.wait(w, 4.0)
	# (17 December, the critic's 21: the picture finds the pole, the Great
	# Lantern lit and his three under it, if he hung and lit them: Bram's
	# "a lantern's for whoever's out in the dark, so they know which way is
	# home", paid with no words as he leaves it)
	if Game.flag("p1_lit"):
		var base := Vector3(0, v.height(0, 0), 0)
		var look := base + AshfordP1.TOP_HOOK + Vector3(-0.4, 0.1, 0)
		var eye := start + to_v * 0.5 + Vector3(0, 1.6, 0)
		var d := eye.distance_to(look)
		var fov := clampf(rad_to_deg(2.0 * atan(2.6 / maxf(d, 1.0))), 6.0, 30.0)
		await Cine.drift(w, eye, eye + to_v * 0.3, look, look, 3.4, fov)
		Cine.shot(w, over, VILLAGE_LOOK, 38.0)
		await Cine.wait(w, 1.0)
	# his own: nothing says what to do
	var ground := func(p: Vector3) -> float: return hill_ground(v, hill, p)
	# (2 December: the camera on his head and down the hill past him while
	# he has the walk; looking at his middle from just behind, his head was
	# out of the top of the picture: the cutscene strips)
	var hill_room := {"root": hill, "floor_y": start.y, "ground": ground,
		"walk": Rect2(-3.0, -2.0, 6.0, 12.0), "blocks": hill.get_meta("solid", []),
		"look_off": Vector3(0, 1.2, 0) + to_v * 4.0}
	AshfordP1.controls_on(w)
	w.hud._menu_btn.visible = true
	var t0 := [0.0]
	var stepped := [false]
	await AshfordP1.walk_room(w, hill_room, over, func(p: Vector3) -> bool:
		t0[0] += w.get_process_delta_time()
		var down := (p - start).dot(to_v)
		if down > LOOK_STEP:
			stepped[0] = true
			return true
		return t0[0] > LOOK_WAIT)
	w.hud.set_controls_visible(false)
	# a step down the hill on his own. Then another.
	var p := w.player.global_position
	var step1 := p + to_v * 0.7
	step1.y = v.height(step1.x, step1.z)
	await Cine.path(w, "player", [step1], 0.9)
	await Cine.wait(w, 0.5)
	var step2 := step1 + to_v * 0.7
	step2.y = v.height(step2.x, step2.z)
	Cine.path(w, "player", [step2], 0.8)
	# Bram's hand comes down on his shoulder. He doesn't pull; he says nothing.
	var bp := step2 - to_v * 0.55 + to_v.cross(Vector3.UP) * 0.55
	bp.y = v.height(bp.x, bp.z)
	await Cine.path(w, "bram", [bp], 1.6)
	var bf = Cine.fig(w, "bram")
	var sh: Node3D = A.call("_shoulder_point", w, "player")
	if bf is Figure3D:
		(bf as Figure3D).reach(sh, null, 0.6)
	Cine.look(w, "bram", VILLAGE_LOOK)
	Cine.shot(w, step2 + to_v * 1.6 + to_v.cross(Vector3.UP) * 1.4 + Vector3(0, 1.55, 0), (step2 + bp) * 0.5 + Vector3(0, 1.4, 0), 34.0)
	await Cine.wait(w, 3.2)
	# footsteps in the thorns, uneven: Corin, limping on a broken cart spoke,
	# his knee bound in rags, the torn new coat over his arm
	if cb != null:
		var cfig = Cine.fig(w, "corin")
		cfig.visible = true
		# (18 November) and a cold glow comes up in the tunnel's doorway behind
		# them, the way out still open
		door_glow(w, hill)
		# (up the hill from the village, the way he'll go back down: until 12
		# November he came from 3 m behind the mouth, and the body check found
		# him walking through the bank, his knees 17 to 28 cm in it, and before
		# that through the dry-stone wall that runs down the hill 3 m west of
		# the mouth; his place is off the player's, where he's let walk)
		var c0 := step2 + to_v * 3.5 - to_v.cross(Vector3.UP) * 2.2
		c0.y = v.height(c0.x, c0.z)
		AshfordP1.put(w, "corin", c0, step2)
		var spoke := Node3D.new()
		var sm := StandardMaterial3D.new()
		sm.albedo_color = Color(0.4, 0.28, 0.16)
		v.cyl(spoke, 0.025, 0.03, 1.0, Vector3(0, -0.45, 0), sm, 8)
		spoke.set_meta("p1_prop", true)
		# planted at his right side like a crutch (held in the hand it stuck
		# out sideways like a pole)
		Cine.body(w, "corin").add_child(spoke)
		spoke.position = Vector3(-0.3, 0.97, 0.12)
		spoke.rotation = Vector3(0.0, 0.0, -0.06)
		Cine.look(w, "player", c0)
		if bf is Figure3D:
			(bf as Figure3D).let_go(0.6)
		Cine.look(w, "bram", c0)
		var cto := step2 - to_v.cross(Vector3.UP) * 1.4 - to_v * 0.4
		cto.y = v.height(cto.x, cto.z)
		# (from up the hill beside them, looking down at him coming up it, the
		# village's lights behind him)
		var cam_at := step2 - to_v * 2.4 - to_v.cross(Vector3.UP) * 1.0
		cam_at.y = v.height(cam_at.x, cam_at.z) + 1.75
		Cine.shot(w, cam_at, (c0 + cto) * 0.5 + Vector3(0, 1.0, 0), 40.0)
		await A.call("_limp", w, "corin", cto, 3.6)
		Cine.look(w, "corin", w.player.global_position)
		Cine.look(w, "player", Cine.body(w, "corin").global_position)
		var mid := (cto + w.player.global_position) * 0.5
		var sd := (w.player.global_position - cto).normalized().cross(Vector3.UP)
		# from the side away from Bram (from his side, he filled the picture)
		var bram_at := Cine.body(w, "bram").global_position
		if (mid + sd * 2.9).distance_to(bram_at) < (mid - sd * 2.9).distance_to(bram_at):
			sd = -sd
		Cine.shot(w, mid + sd * 2.9 + Vector3(0, 1.5, 0), mid + Vector3(0, 1.3, 0), 36.0)
		await Cine.say(w, "corin", "Found your rabbit-hole when we were ten. Never told him I knew.")
		Cine.look(w, "corin", Cine.body(w, "bram").global_position)
		await Cine.wait(w, 0.6)
		Cine.look(w, "corin", w.player.global_position)
		await Cine.say(w, "corin", "I'm staying, Sprout. My mam's still down there. Nell and Tilly need someone too. We all swore to keep you hidden, and I'm not walking away now.")
		await Cine.say(w, "corin", "And I'd only slow you down on that. Mam's patched it. It'll mend. Just not by tonight.")
		await Cine.say(w, "corin", "That clerkship Ironvault offered me... maybe I can use it to find out how to make the House answer for this. You get clear. I'll see you in the city.")
		if Game.flag("corin_button"):
			# he sees it in the player's hand
			await Cine.wait(w, 0.8)
			await Cine.say(w, "corin", "...Keep that. Sell it, I said. Don't you dare sell it.")
		# he goes back down through the thorns, toward the lights, and doesn't look round
		var down_at := cto + to_v * 9.0
		down_at.y = v.height(down_at.x, down_at.z)
		Cine.shot(w, over + Vector3(0, 0.3, 0), VILLAGE_LOOK, 38.0)
		A.call("_limp", w, "corin", down_at, 8.0)
		await Cine.wait(w, 1.6)
		# (28 November, Gary's "11 do that") and down the hill, at the edge
		# of the dark, the hooded figure from the snow: there without a sound,
		# its empty hood turned up the hill at him. Nobody sees it; the player
		# knows it, the hero doesn't. Then a gust, and it's ash on the wind.
		await _collector_glimpse(w, start, to_v)
		await Cine.wait(w, 1.2)
	if is_instance_valid(crying):
		crying.queue_free()
	A.call("_free_tracker", sh)
	await Cine.fade(w, 1.0, 1.6)
	if is_instance_valid(hill):
		hill.queue_free()
	_release_village(w)


## Where the hooded figure stands at the look back, from where the hero came
## out of the tunnel (m): down the hill towards the village, and off to the
## side away from Corin's way down, so it's in the last shot's picture, a
## shape against the village's lights. How long it stands (s) before the
## gust, and how long it takes to go.
const COLLECTOR_DOWN := 10.5
const COLLECTOR_SIDE := 5.6
const COLLECTOR_STANDS := 2.6
const COLLECTOR_GOES := 2.2
static var collector_seen := false   # (the tests')
static var collector_at := Vector3.ZERO

## The hooded figure, built hidden (look_back, behind the black).
static func _collector_make(w: World) -> void:
	var v := village(w)
	var h := WhiteSky.Hunter.new()
	h.name = "Collector"
	h.set_meta("p1_prop", true)
	h.visible = false
	v.add_child(h)
	w.set_meta("collector_ready", h)


static func _collector_glimpse(w: World, start: Vector3, to_v: Vector3) -> void:
	var v := village(w)
	var side := to_v.cross(Vector3.UP).normalized()
	var at := start + to_v * COLLECTOR_DOWN + side * COLLECTOR_SIDE
	at.y = v.height(at.x, at.z)
	collector_at = at
	var h = w.get_meta("collector_ready") if w.has_meta("collector_ready") else null
	w.remove_meta("collector_ready")
	if not is_instance_valid(h):
		h = WhiteSky.Hunter.new()
		h.name = "Collector"
		h.set_meta("p1_prop", true)
		v.add_child(h)
	h.visible = true
	h.global_position = at
	h.unburn()
	h.lower_cards()
	h.drop_arm(0.01)
	var up_hill := start - at
	up_hill.y = 0.0
	h.look_at_dir(up_hill)
	h._set_fade(1.0)
	h.wind(0.35)
	h.hem_ash(true)
	# a cold light just finding it, as on the rim
	var cold := OmniLight3D.new()
	cold.light_color = Color(0.72, 0.8, 1.0)
	cold.light_energy = 0.55
	cold.omni_range = 4.5
	cold.position = Vector3(0.0, 2.0, 1.6)
	h.add_child(cold)
	collector_seen = true
	await Cine.wait(w, COLLECTOR_STANDS)
	# a gust up the hill, and it comes apart into ash
	if Sfx.has_file("storm_wind"):
		var snd := Sfx.new()
		w.add_child(snd)
		snd.play("storm_wind", 1.15, -14.0)
		w.get_tree().create_timer(5.0, false).timeout.connect(snd.queue_free)
	h.hem_ash(false)
	h.burn_away(COLLECTOR_GOES * 0.85, Color(0.62, 0.68, 0.85), true)
	var tw := w.create_tween()
	tw.tween_property(cold, "light_energy", 0.0, COLLECTOR_GOES)
	await Cine.wait(w, COLLECTOR_GOES)
	if is_instance_valid(h):
		h.queue_free()


## Their palms resting on the bed beside their hips, sat on it (12
## November: the clip's arms hung down into the mattress): a mark each side,
## HANDS_APART out from the hips and a little ahead, or `back` behind them
## (sat on the edge, the hands go back onto it), at the mattress's height
## there (`y`, world); each hand reaches it,
## and is held with its palm's middle a palm's thickness over it
## (Figure3D.press), its turn the arm's own. _hands_up takes them back.
const HANDS_IN_BED := 0.485   # the mattress beside the hips, in its dip (m off the floor)
const HANDS_ON_EDGE := 0.5    # by its edge
const HANDS_APART := 0.24
const HANDS_BACK := 0.0

static func _hands_on_bed(w: World, fig: Figure3D, y: float, back := -0.08, flat := false) -> void:
	_hands_up(w, fig, 0.0)
	# (27 December, the bot's watch on hands: sat on the bed's edge, his hands went
	# down to it through his own thighs, 9 cm in and there for the whole of the
	# talk. They lie on his legs now, as they do on the mill-race wall)
	if not flat and fig == w.player_doll and AshfordP1.lap_fit.has(fig._model_name):
		AshfordP1.lap_hands(w, "player", ["left", "right"], 0.6)
		(fig._skel.get_node("LapMarks") as AshfordP1.LapMarks).lift = 0.012
		fig.set_meta("bed_hands", [])
		return
	var fwd := fig.facing()
	var rt := fwd.cross(Vector3.UP).normalized()
	var marks: Array = []
	for k in [-1.0, 1.0]:
		var m := Node3D.new()
		m.set_meta("p1_prop", true)
		w.add_child(m)
		# (sat up in it, 3.5 cm further out: they were in his thighs, 27 December)
		m.global_position = fig.global_position + rt * k * (HANDS_APART + (0.035 if flat else 0.0)) * fig.stature() / 1.8 - fwd * back
		m.global_position.y = y + 0.035
		marks.append(m)
	fig.reach(marks[0], marks[1], 0.6)
	for side in ["left", "right"]:
		# sat up in bed (`flat`), the hand turned palm down, the fingers
		# forward and a little out (left to the arm's own turn the knuckles
		# went 3 cm into the mattress); on the edge, the arm hanging, its own
		# turn (turned palm down there the wrists twisted 140 to 179 degrees)
		if flat:
			var out := rt * (-1.0 if side == "left" else 1.0)
			fig.palm(side, Vector3.DOWN, 0.6, 0.0, false, (fwd + out * 0.45).normalized())
		fig.press(side, y + 0.015)
	fig.set_meta("bed_hands", marks)


static func _hands_up(w: World, fig: Figure3D, secs := 0.4) -> void:
	if not fig.has_meta("bed_hands"):
		return
	var marks: Array = fig.get_meta("bed_hands")
	fig.remove_meta("bed_hands")
	fig.press("left", NAN)
	fig.press("right", NAN)
	if secs > 0.0:
		fig.palm("left", Vector3.ZERO, secs)
		fig.palm("right", Vector3.ZERO, secs)
		fig.let_go(secs)
	for m in marks:
		if is_instance_valid(m):
			if secs > 0.0:
				w.get_tree().create_timer(secs + 0.1, false).timeout.connect((m as Node).queue_free)
			else:
				(m as Node).queue_free()


## The tunnel's mouth under the thorn roots, and a few thorn trees about it.
## Gary's models when they come (12 November, his yes: the Still to Make
## doc's look-back jobs): assets/models/ashford/tunnel_mouth.glb, the bank
## with the mouth in it, fitted to the drawn one's place and size (MOUTH_SIZE,
## its mouth facing down the hill, its foot a little into the ground), and
## thorn_bush.glb, one model at each bush's place, sized to it and turned
## each its own way. Each falls back to the drawn one on its own.
const TUNNEL_MODEL := "res://assets/models/ashford/tunnel_mouth.glb"
const THORN_MODEL := "res://assets/models/ashford/thorn_bush.glb"
## The drawn bank's size (m: across, high, deep), which the model is fitted to.
const MOUTH_SIZE := Vector3(2.4, 1.6, 1.4)
## Where Gary's thorn bushes stand round his tunnel mouth (18 November, the
## day both models came), in the hillside's own x/z (z runs down the hill;
## the bank's middle is at 0, -1): [x, z, how wide (m), turned (radians)].
## Behind the bank and to its sides, one leaning over its back and a small
## one against its side; none in the dry-stone wall that runs down the hill
## three metres to the bank's right (the drawn bushes' places put three of
## them through it), none near a camera, none where the player can walk.
const THORNS := [
	[0.3, -2.7, 2.4, 0.4], [-2.8, -2.4, 2.2, 2.1], [-3.5, -0.7, 1.8, 4.0],
	[-0.9, -4.2, 2.4, 5.2], [-4.6, -2.8, 2.0, 1.3], [1.55, -0.7, 1.4, 3.1],
]
## How far the bank may be turned from facing the village to face down the
## fall of the ground (radians), and how its first shot is taken once it's
## there (first_shot): how far behind the mouth and to Bram's side the
## camera is (m), and how high over the ground he stands on.
const BANK_TURN := 0.45
const FIRST_BACK := 0.15
const FIRST_SIDE := 0.3
const FIRST_UP := 1.9

static func _hillside(v: AshfordVillage, mouth: Vector3, to_v: Vector3) -> Node3D:
	var hill := Node3D.new()
	hill.name = "TunnelMouth"
	v.add_child(hill)
	hill.global_position = mouth
	hill.global_basis = Basis.looking_at(-to_v, Vector3.UP)
	# (+z runs down the hill towards the village: the mouth is behind him)
	# what can't be walked through, for the look back's own walk (round
	# things, in the hillside's x/z): the models only. The drawn bank and
	# bushes were never solid, and stay as they were.
	var solid: Array = []
	var bank := _fitted(hill, TUNNEL_MODEL, Vector3(0, -0.05, -1.0), MOUTH_SIZE.x, 0.0)
	if bank == null:
		var earth := StandardMaterial3D.new()
		earth.albedo_color = Color(0.16, 0.12, 0.08)
		v.box(hill, MOUTH_SIZE, Vector3(0, 0.6, -1.0), earth)
		v.box(hill, Vector3(1.0, 1.1, 0.1), Vector3(0, 0.55, -0.28), v.mats.dark)
	else:
		bank.name = "Bank"
		_seat_bank(v, hill, bank)
		hill.set_meta("dug", true)   # (the bushes stand on the rise: _dig_in)
		solid.append([Vector2(0.0, -1.0), MOUTH_SIZE.x * 0.5 + 0.25])
	if ResourceLoader.exists(THORN_MODEL):
		for t in THORNS:
			var at := Vector3(float(t[0]), 0.0, float(t[1]))
			var b := _fitted(hill, THORN_MODEL, at, float(t[2]), float(t[3]))
			# each on the hillside's own ground where it stands, its foot a
			# little in (the hillside is laid out level; the ground isn't)
			var gp := b.global_position
			b.global_position = Vector3(gp.x, hill_ground(v, hill, gp) - 0.06, gp.z)
			solid.append([Vector2(at.x, at.z), float(t[2]) * 0.4])
	else:
		var thorn := StandardMaterial3D.new()
		thorn.albedo_color = Color(0.08, 0.1, 0.06)
		thorn.roughness = 1.0
		for i in 6:
			var a := -1.2 + i * 0.5
			var at := Vector3(sin(a) * 3.4, 0, -cos(a) * 1.6 - 0.6)
			var r := 0.9 + 0.2 * (i % 3)
			var bush := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = r
			sm.height = 1.4
			bush.mesh = sm
			bush.material_override = thorn
			bush.position = at + Vector3(0, 0.6, 0)
			hill.add_child(bush)
	hill.set_meta("solid", solid)
	if bank != null:
		_dig_in(v, hill)
		_path_and_bracken(v, hill)
		_wall_moss(v, hill)
	_dress_hillside(v, hill)
	if bank != null:
		_door_light(v, hill)   # (after the dark inside the doorway is made)
		_left_behind(v, hill)
		_footprints(v, hill)
	return hill


# --- the bank dug into the hill (18 November) --------------------------------
## Gary (18 November, seeing his tunnel mouth on the hill): "that tunnel needs
## to blend into the scenery, it looks wrong just being a random tunnel
## sitting with nothing around it". The hillside's ground is the village's
## terrain, whose squares are two and a half metres across out here, too
## coarse to shape round a bank two and a half metres wide. So a skin of
## finer ground is laid over it here (_dig_in, the terrain's own material, so
## it can't be told from it): a rise round the bank's back and sides, as if
## the tunnel were dug into the hill, the bank's dome running into it and
## only its face and doorway standing clear; grass over it as on the rest of
## the hill, and stones turned up at its foot and in the rise.
## The rise in the hillside's own x/z (z down the hill to the village, the
## bank's middle at 0, -1): its height (m) and how it falls away.
const MOUND_H := 1.15
const MOUND_BACK := -2.6      # where it's highest (z)
const MOUND_FRONT := -0.15    # nothing from here down the hill (z): the face stands clear
const MOUND_SIDE := [2.6, 1.7]  # how wide it spreads to the left and the right (the wall's side)
const MOUND_GRID := 0.2       # its skin's squares (m)
## The tunnel kept clear of the rise: how wide either side of its middle,
## and how far back into the bank (the hillside's z).
const DOOR_CUT := Vector2(0.4, -1.3)


## How much the rise lifts the ground at (lx, lz), the hillside's own x/z.
static func mound(lx: float, lz: float) -> float:
	var front := smoothstep(MOUND_FRONT, MOUND_FRONT - 1.6, lz)
	var behind := 1.0 if lz > MOUND_BACK else exp(-pow((lz - MOUND_BACK) / 2.4, 2.0))
	var sx: float = MOUND_SIDE[0] if lx < 0.0 else MOUND_SIDE[1]
	var across := exp(-pow(lx / sx, 2.0))
	# (none through the tunnel itself: the rise ran in at the doorway and
	# filled it, the floor, the children's things and the glow buried; the
	# bank's dome hides where it stops)
	var corridor := smoothstep(DOOR_CUT.x, DOOR_CUT.x + 0.3, absf(lx)) if lz > DOOR_CUT.y else 1.0
	return MOUND_H * front * behind * across * corridor


## The ground at a place on the hillside, with the rise (the world's own
## height where there's none).
static func hill_ground(v: AshfordVillage, hill: Node3D, p: Vector3) -> float:
	if hill == null or not hill.has_meta("dug"):
		return v.height(p.x, p.z)
	return v.ground_y(p.x, p.z) + mound_at(hill, p)


static func _dig_in(v: AshfordVillage, hill: Node3D) -> void:
	hill.set_meta("dug", true)
	# the skin of ground: a fine grid over the rise, its foot a hair over the
	# terrain where the rise runs out (only the squares the rise lifts)
	var lo := Vector2(-MOUND_SIDE[0] * 2.0, MOUND_BACK - 3.4)
	var hi := Vector2(MOUND_SIDE[1] * 2.0, MOUND_FRONT + 0.1)
	var nx := int(ceil((hi.x - lo.x) / MOUND_GRID))
	var nz := int(ceil((hi.y - lo.y) / MOUND_GRID))
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var lift := PackedFloat32Array()
	var xf := hill.global_transform
	for j in nz + 1:
		for i in nx + 1:
			var lx := lo.x + i * MOUND_GRID
			var lz := lo.y + j * MOUND_GRID
			var m := mound(lx, lz)
			var wp := xf * Vector3(lx, 0.0, lz)
			var y := v.ground_y(wp.x, wp.z) + m + 0.025 * smoothstep(0.0, 0.06, m)
			verts.append(Vector3(wp.x, y, wp.z))
			lift.append(m)
			var e := 0.15
			var hx := (v.ground_y(wp.x + e, wp.z) + mound_at(hill, wp + Vector3(e, 0, 0))) - (v.ground_y(wp.x - e, wp.z) + mound_at(hill, wp - Vector3(e, 0, 0)))
			var hz := (v.ground_y(wp.x, wp.z + e) + mound_at(hill, wp + Vector3(0, 0, e))) - (v.ground_y(wp.x, wp.z - e) + mound_at(hill, wp - Vector3(0, 0, e)))
			norms.append(Vector3(-hx, 2.0 * e, -hz).normalized())
	var idx := PackedInt32Array()
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			var b := a + 1
			var c := a + nx + 1
			var d := c + 1
			if maxf(maxf(lift[a], lift[b]), maxf(lift[c], lift[d])) < 0.012:
				continue
			# (wound to face up whichever way the hillside's frame turns: Godot's
			# front faces run clockwise seen from above, as build_terrain's do)
			var up := (verts[b] - verts[a]).cross(verts[c] - verts[a]).y < 0.0
			if up:
				idx.append_array([a, b, c, b, d, c])
			else:
				idx.append_array([a, c, b, b, c, d])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var skin := MeshInstance3D.new()
	skin.name = "HillRise"
	skin.mesh = mesh
	skin.material_override = _terrain_mat(v)
	skin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	v.add_child(skin)
	hill.set_meta("rise", skin)
	# grass over the rise and round the bank's foot, as on the rest of the hill
	var rng := RandomNumberGenerator.new()
	rng.seed = 1811
	var xfs: Array = []
	var cols: Array = []
	for k in 650:
		var lx := rng.randf_range(lo.x, hi.x)
		var lz := rng.randf_range(lo.y, hi.y + 0.6)
		var m := mound(lx, lz)
		# thick on the rise, thinning out onto the plain hill; none on the
		# bank's own face and doorway, or the path at its foot
		var near_face := absf(lx) < 1.3 and lz > -1.6 and lz < 0.9
		if near_face or (m < 0.05 and rng.randf() > 0.35):
			continue
		var wp := xf * Vector3(lx, 0.0, lz)
		# (the hill's own grass is knee-high at most: as tall as the village's)
		var sc := rng.randf_range(0.6, 1.05)
		xfs.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * rng.randf_range(0.8, 1.15), sc)),
			Vector3(wp.x, hill_ground(v, hill, wp) - 0.02, wp.z)))
		var c := rng.randf_range(0.75, 1.1)
		cols.append(Color(c * rng.randf_range(0.9, 1.1), c, c * rng.randf_range(0.8, 1.0)))
	var gm := v.shader_mat("grass")
	var grass := v.multimesh(v, v.blade_clump(), gm, xfs, cols, false)
	grass.name = "HillRiseGrass"
	# stones turned up: a few at the bank's foot either side of its door, a
	# few half sunk in the rise
	var stones := [[-1.5, -0.2, 0.32], [1.35, -0.35, 0.26], [-1.9, -1.1, 0.22], [-0.9, 0.15, 0.16],
		[-2.6, -2.2, 0.38], [0.9, -2.9, 0.3], [-1.2, -3.4, 0.24], [1.6, -1.6, 0.2], [-3.2, -0.9, 0.28]]
	for st in stones:
		var wp := xf * Vector3(float(st[0]), 0.0, float(st[1]))
		var r := MeshInstance3D.new()
		r.mesh = v.rock_mesh(int(absf(float(st[0]) * 100.0 + float(st[1]) * 7.0)))
		r.material_override = v.mats.rock
		var sc := float(st[2])
		r.scale = Vector3(sc, sc, sc) * rng.randf_range(0.9, 1.2)
		r.rotation.y = rng.randf() * TAU
		v.add_child(r)
		r.global_position = Vector3(wp.x, hill_ground(v, hill, wp) + sc * 0.08, wp.z)
		r.name = "HillStone"


# --- the path, the bracken, the glow in the doorway, the wall's moss ----------
## (18 November, later: Gary's yes to all four suggestions after the tunnel
## was dug in.) A worn path from the tunnel's door down the slope, the way
## Ashford's children came and went: in the hillside's own x/z, its middle
## at each point [x, z] and how wide it is (m).
const WORN_PATH := [[0.0, 0.35, 1.05], [0.15, 1.6, 0.95], [0.45, 3.0, 0.85], [0.3, 4.6, 0.78],
	[-0.15, 6.2, 0.7], [-0.35, 7.8, 0.6]]
## Dead bracken at the bank's foot: [x, z, how many fronds, how big].
const BRACKEN := [[-1.35, 0.05, 7, 0.8], [1.3, -0.1, 6, 0.7], [-1.95, -0.9, 6, 0.85],
	[1.75, -1.2, 5, 0.7], [-0.75, 0.45, 3, 0.5]]
## The cold glow inside the doorway as Corin comes up the hill (door_glow).
const DOOR_GLOW_COL := Color(0.62, 0.76, 1.0)
const DOOR_GLOW_E := 0.9
const DOOR_GLOW_SECS := 2.5
## The far end of the tunnel as the glow comes up: a cold light deep in.
const DOOR_DEEP := Color(0.1, 0.14, 0.24)
## How far along the wall from the tunnel the moss and grass on its top go (m).
const WALL_MOSS_REACH := 10.0
## How far the path lies over the ground (m).
const PATH_LIFT := 0.06


static func _path_and_bracken(v: AshfordVillage, hill: Node3D) -> void:
	var xf := hill.global_transform
	# the path: a strip draped over the hill's ground, a hair over it
	var pts: Array = []
	for i in WORN_PATH.size() - 1:
		var a: Array = WORN_PATH[i]
		var b: Array = WORN_PATH[i + 1]
		var steps := int(ceil(Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1])).length() / 0.2))
		for k in steps:
			var t := float(k) / steps
			# (a smooth curve through the points: eased between each pair)
			var e := t * t * (3.0 - 2.0 * t)
			pts.append([lerpf(float(a[0]), float(b[0]), e), lerpf(float(a[1]), float(b[1]), t), lerpf(float(a[2]), float(b[2]), t)])
	pts.append(WORN_PATH[-1])
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	var across := 6
	var total := 0.0
	for i in pts.size():
		var p: Array = pts[i]
		var q: Array = pts[mini(i + 1, pts.size() - 1)]
		var o: Array = pts[maxi(i - 1, 0)]
		var dir := Vector2(float(q[0]) - float(o[0]), float(q[1]) - float(o[1])).normalized()
		var side := Vector2(dir.y, -dir.x)
		if i > 0:
			total += Vector2(float(p[0]) - float(o[0]), float(p[1]) - float(o[1])).length() * (0.5 if i == pts.size() - 1 else 1.0)
		for k in across + 1:
			var u := float(k) / across
			var l := Vector2(float(p[0]), float(p[1])) + side * (u - 0.5) * float(p[2])
			var wp := xf * Vector3(l.x, 0.0, l.y)
			# (over whichever is higher, the ground as drawn or as the land
			# runs: on this slope they part by a few cm between the terrain's
			# points, and the path's first metres went under)
			var gy := maxf(hill_ground(v, hill, wp), v.height(wp.x, wp.z) + mound_at(hill, wp))
			verts.append(Vector3(wp.x, gy + PATH_LIFT, wp.z))
			uvs.append(Vector2(u, float(i) / (pts.size() - 1)))
			norms.append(Vector3.UP)
	for i in pts.size() - 1:
		for k in across:
			var a := i * (across + 1) + k
			var b := a + 1
			var c := a + across + 1
			var d := c + 1
			var up := (verts[b] - verts[a]).cross(verts[c] - verts[a]).y < 0.0
			idx.append_array([a, b, c, b, d, c] if up else [a, c, b, b, c, d])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var path := MeshInstance3D.new()
	path.name = "WornPath"
	path.mesh = mesh
	path.material_override = v.shader_mat("worn_path")
	path.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	v.add_child(path)
	# the bracken: a clump of curled dead fronds at each place
	var fm := v.shader_mat("frond", {"wind_dir": Vector3(ShardSet.WIND.x, 0.0, ShardSet.WIND.z).normalized()})
	var rng := RandomNumberGenerator.new()
	rng.seed = 4417
	for c in BRACKEN:
		var wp := xf * Vector3(float(c[0]), 0.0, float(c[1]))
		var clump := MeshInstance3D.new()
		clump.name = "Bracken"
		clump.add_to_group("hill_bracken")
		clump.mesh = _bracken_clump(int(c[2]), float(c[3]), rng)
		clump.material_override = fm
		v.add_child(clump)
		clump.global_position = Vector3(wp.x, hill_ground(v, hill, wp) - 0.02, wp.z)
		clump.rotation.y = rng.randf() * TAU


## A clump of dead bracken: `n` fronds from one root, each a stalk that
## rises, arches over and curls at its tip, with pairs of leaflets along it
## hanging down, in rust and brown.
static func _bracken_clump(n: int, size: float, rng: RandomNumberGenerator) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f in n:
		var yaw := TAU * f / n + rng.randf_range(-0.4, 0.4)
		var out := Vector3(sin(yaw), 0.0, cos(yaw))
		var side := out.cross(Vector3.UP)
		var L := size * rng.randf_range(0.35, 0.55)
		var rise := rng.randf_range(0.5, 0.85)
		var col := Color(0.27, 0.15, 0.07).lerp(Color(0.2, 0.14, 0.08), rng.randf()) * rng.randf_range(0.8, 1.05)
		var segs := 9
		for i in segs:
			var t0 := float(i) / segs
			var t1 := float(i + 1) / segs
			var p0 := _frond_at(t0, L, rise, out)
			var p1 := _frond_at(t1, L, rise, out)
			# the stalk, a thin ribbon
			var w := 0.006 * size
			_tri(st, p0 - side * w, p0 + side * w, p1, col * 0.8, t0, t0, t1)
			# a leaflet either side, hanging down and back, smaller to the tip
			var leaf := L * 0.14 * (1.0 - t0 * 0.7)
			for sgn in [-1.0, 1.0]:
				var tip: Vector3 = p0 + side * float(sgn) * leaf + Vector3(0, -leaf * 0.5, 0) - out * leaf * 0.15
				var c2 := col.lerp(Color(0.33, 0.19, 0.08), rng.randf() * 0.4)
				_tri(st, p0, p1.lerp(p0, 0.3), tip, c2, t0, t1, t0 + 0.05)
	st.generate_normals()
	return st.commit()


static func _frond_at(t: float, L: float, rise: float, out: Vector3) -> Vector3:
	# up and out, arching over, the last third curling under
	var a := t * PI * (0.9 + 0.5 * smoothstep(0.65, 1.0, t))
	return out * (sin(a * 0.7) * L) + Vector3(0, (sin(a) * rise + (1.0 - cos(a)) * 0.15) * L, 0)


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color, ua: float, ub: float, uc: float) -> void:
	for pv in [[a, ua], [b, ub], [c, uc]]:
		st.set_color(col)
		st.set_uv(Vector2(0.0, float(pv[1])))
		st.add_vertex(pv[0])


## The doorway's cold glow: a light a hand inside it and a soft glow over the
## dark, off until door_glow brings them up.
static func _door_light(v: AshfordVillage, hill: Node3D) -> void:
	var bank := hill.get_node_or_null("Bank") as Node3D
	if bank == null:
		return
	var m := bank.get_child(0) as Node3D
	var at := m.transform * (DOOR_MID + Vector3(0.0, -0.02, 0.06))
	var l := OmniLight3D.new()
	l.name = "DoorGlow"
	l.light_color = DOOR_GLOW_COL
	l.light_energy = 0.0
	l.omni_range = 1.8
	l.omni_attenuation = 1.6
	l.shadow_enabled = false
	bank.add_child(l)
	l.position = at
	var dark := (bank.get_child(0) as Node3D).get_node_or_null("TunnelDark") as MeshInstance3D
	hill.set_meta("door_glow", [l, dark])


## The glow comes up in the doorway over `secs` (Corin coming up the hill).
static func door_glow(w: Node, hill: Node3D, secs := DOOR_GLOW_SECS) -> void:
	if hill == null or not hill.has_meta("door_glow"):
		return
	var g: Array = hill.get_meta("door_glow")
	var l := g[0] as OmniLight3D
	var dark := g[1] as MeshInstance3D
	var tw := w.create_tween().set_parallel(true)
	tw.tween_property(l, "light_energy", DOOR_GLOW_E, secs).set_trans(Tween.TRANS_SINE)
	# (the dark inside the doorway paling to a cold light, deep in)
	if dark != null and dark.material_override is StandardMaterial3D:
		tw.tween_property(dark.material_override, "albedo_color", DOOR_DEEP, secs).set_trans(Tween.TRANS_SINE)


## (18 November, later still: Gary's yes to two more.) Just inside the
## doorway, things the children left: a little carved wooden horse and a
## candle stub, so it reads as the rabbit-hole Corin speaks of ("Found your
## rabbit-hole when we were ten"). In the bank model's own frame (its floor
## measured from his file: about 0.05 at z 0.08, 0.04 at 0.12).
const TOY_AT := Vector3(-0.034, 0.05, 0.088)
const CANDLE_AT := Vector3(0.03, 0.038, 0.122)
## And boot prints in the path's earth, leading out of it: two trails (the
## hero's and Bram's), [how far either side of the path's middle, the
## length of a print (m), the stride (m), where along the path it starts
## (m)], fainter as they go.
const PRINTS := [[-0.13, 0.25, 0.66, 0.35], [0.16, 0.29, 0.74, 0.6]]
const PRINTS_LONG := 4.6


static func _left_behind(v: AshfordVillage, hill: Node3D) -> void:
	var bank := hill.get_node_or_null("Bank") as Node3D
	if bank == null:
		return
	var m := bank.get_child(0) as Node3D
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.36, 0.24, 0.13)
	wood.roughness = 0.75
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.42, 0.1, 0.07)   # (the saddle, once red)
	paint.roughness = 0.8
	# the horse, the size of a hand, turned a little, as if put down in a hurry
	var horse := Node3D.new()
	horse.name = "ToyHorse"
	bank.add_child(horse)
	horse.position = m.transform * TOY_AT
	horse.rotation.y = 0.6
	_on_floor(v, hill, horse)
	v.box(horse, Vector3(0.035, 0.03, 0.08), Vector3(0, 0.055, 0), wood)          # body
	v.box(horse, Vector3(0.026, 0.045, 0.024), Vector3(0, 0.085, 0.036), wood)     # neck
	v.box(horse, Vector3(0.024, 0.024, 0.042), Vector3(0, 0.104, 0.052), wood)     # head
	v.box(horse, Vector3(0.038, 0.008, 0.03), Vector3(0, 0.072, -0.004), paint)    # saddle
	for lx in [-0.012, 0.012]:
		for lz in [-0.03, 0.03]:
			v.box(horse, Vector3(0.008, 0.04, 0.008), Vector3(lx, 0.02, lz), wood)  # legs
	v.box(horse, Vector3(0.006, 0.03, 0.006), Vector3(0, 0.055, -0.045), wood)     # tail
	# the candle stub, burnt down, wax run over its foot
	var wax := StandardMaterial3D.new()
	wax.albedo_color = Color(0.8, 0.74, 0.58)
	wax.roughness = 0.55
	wax.subsurf_scatter_enabled = Gfx.level() == 2
	wax.subsurf_scatter_strength = 0.4
	var black := StandardMaterial3D.new()
	black.albedo_color = Color(0.03, 0.03, 0.03)
	var candle := Node3D.new()
	candle.name = "CandleStub"
	bank.add_child(candle)
	candle.position = m.transform * CANDLE_AT
	_on_floor(v, hill, candle)
	v.cyl(candle, 0.019, 0.021, 0.045, Vector3(0, 0.0225, 0), wax, 12)
	v.cyl(candle, 0.032, 0.034, 0.006, Vector3(0, 0.003, 0), wax, 12)   # the pool at its foot
	v.cyl(candle, 0.0015, 0.0015, 0.012, Vector3(0, 0.051, 0), black, 5)  # the wick
	for k in 3:
		var a := k * 2.1 + 0.4
		v.cyl(candle, 0.004, 0.006, 0.03, Vector3(cos(a) * 0.019, 0.025, sin(a) * 0.019), wax, 6)  # drips
	for n in [horse, candle]:
		for mi: MeshInstance3D in (n as Node3D).find_children("*", "MeshInstance3D", true, false):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


## Set down on whichever is higher at its place, the model's own floor or
## the hill's ground (the hill climbs through the back of the doorway: the
## slope is a metre in three, and the bank was seated by its front).
static func _on_floor(v: AshfordVillage, hill: Node3D, n: Node3D) -> void:
	var g := n.global_position
	var gy := maxf(hill_ground(v, hill, g), v.height(g.x, g.z) + mound_at(hill, g))
	if gy > g.y:
		n.global_position = Vector3(g.x, gy, g.z)


## The boot prints on the path (PRINTS): small quads laid a hair over the
## path's own earth, along its line, left and right by turns.
static func _footprints(v: AshfordVillage, hill: Node3D) -> void:
	var xf := hill.global_transform
	# the path's middle line in the hillside's x/z, measured along it
	var line: Array = []
	var along := 0.0
	for i in WORN_PATH.size():
		var p := Vector2(float(WORN_PATH[i][0]), float(WORN_PATH[i][1]))
		if i > 0:
			along += p.distance_to(Vector2(float(WORN_PATH[i - 1][0]), float(WORN_PATH[i - 1][1])))
		line.append([along, p])
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1201
	var made := 0
	for trail in PRINTS:
		var off := float(trail[0])
		var plen := float(trail[1])
		var stride := float(trail[2])
		var d := float(trail[3])
		var left := true
		while d < float(trail[3]) + PRINTS_LONG:
			var at := _along_path(line, d)
			var dir := _along_path(line, d + 0.05) - at
			dir = dir.normalized()
			var side := Vector2(dir.y, -dir.x)
			var c := at + side * (off + (0.075 if left else -0.075) + rng.randf_range(-0.02, 0.02))
			# (walking down the hill, away from the tunnel: toes down the slope)
			var fwd := dir.rotated(rng.randf_range(-0.12, 0.12) + (0.08 if left else -0.08))
			var rt := Vector2(fwd.y, -fwd.x)
			var w := plen * 0.42
			var clear := clampf(1.0 - (d - float(trail[3])) / PRINTS_LONG * 0.6, 0.0, 1.0) * rng.randf_range(0.75, 1.0)
			var base := verts.size()
			for corner in [[-1.0, -1.0], [1.0, -1.0], [-1.0, 1.0], [1.0, 1.0]]:
				var l := c + rt * float(corner[0]) * w * 0.5 + fwd * float(corner[1]) * plen * 0.5
				var wp := xf * Vector3(l.x, 0.0, l.y)
				var gy := maxf(hill_ground(v, hill, wp), v.height(wp.x, wp.z) + mound_at(hill, wp))
				verts.append(Vector3(wp.x, gy + PATH_LIFT + 0.008, wp.z))
				uvs.append(Vector2((float(corner[0]) + 1.0) * 0.5, (float(corner[1]) + 1.0) * 0.5))
				cols.append(Color(1, 1, 1, clear))
				norms.append(Vector3.UP)
			var up := (verts[base + 1] - verts[base]).cross(verts[base + 2] - verts[base]).y < 0.0
			if up:
				idx.append_array([base, base + 1, base + 2, base + 1, base + 3, base + 2])
			else:
				idx.append_array([base, base + 2, base + 1, base + 1, base + 2, base + 3])
			made += 1
			left = not left
			d += stride * 0.5 * rng.randf_range(0.92, 1.08)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.name = "Footprints"
	mi.mesh = mesh
	mi.material_override = v.shader_mat("footprint")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("prints", made)
	v.add_child(mi)


## A place on the path's middle line, `d` metres along it.
static func _along_path(line: Array, d: float) -> Vector2:
	for i in line.size() - 1:
		var a: Array = line[i]
		var b: Array = line[i + 1]
		if d <= float(b[0]) or i == line.size() - 2:
			var t := clampf((d - float(a[0])) / maxf(0.001, float(b[0]) - float(a[0])), 0.0, 1.0)
			return (a[1] as Vector2).lerp(b[1], t)
	return line[-1][1]


## Moss in cushions and grass along the top of the dry-stone wall beside the
## tunnel, so it belongs to the same hill.
static func _wall_moss(v: AshfordVillage, hill: Node3D) -> void:
	var mouth := hill.global_position
	var rng := RandomNumberGenerator.new()
	rng.seed = 2211
	var moss_m := StandardMaterial3D.new()
	moss_m.albedo_color = Color(0.11, 0.16, 0.06)
	moss_m.roughness = 1.0
	moss_m.vertex_color_use_as_albedo = true
	var cushion := v.rock_mesh(77)
	var mxf: Array = []
	var mcol: Array = []
	var gxf: Array = []
	var gcol: Array = []
	for sec in v.wall_sections():
		var xf: Transform3D = sec[0]
		if Vector2(xf.origin.x - mouth.x, xf.origin.z - mouth.z).length() > WALL_MOSS_REACH:
			continue
		var wl := AshfordVillage.WALL_LENGTH
		var k := 0.0
		while k < wl:
			var at := xf * Vector3(k - wl * 0.5, 1.03, rng.randf_range(-0.12, 0.12))
			var sx := rng.randf_range(0.12, 0.3)
			var b := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sx, rng.randf_range(0.04, 0.08), sx * rng.randf_range(0.6, 1.0)))
			mxf.append(Transform3D(b, at + Vector3(0, -0.05, 0)))
			var g := rng.randf_range(0.75, 1.15)
			mcol.append(Color(g * rng.randf_range(0.9, 1.15), g, g * 0.8))
			if rng.randf() < 0.55:
				var sc := rng.randf_range(0.45, 0.8)
				gxf.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc, sc)), at + Vector3(rng.randf_range(-0.1, 0.1), -0.01, rng.randf_range(-0.1, 0.1))))
				gcol.append(Color(g, g, g * 0.85))
			k += rng.randf_range(0.18, 0.4)
	if mxf.is_empty():
		return
	var mm := v.multimesh(v, cushion, moss_m, mxf, mcol, false)
	mm.name = "WallMoss"
	var gm := v.multimesh(v, v.blade_clump(), v.shader_mat("grass"), gxf, gcol, false)
	gm.name = "WallGrass"


## The rise alone at a place in the world (0 off the hillside).
static func mound_at(hill: Node3D, p: Vector3) -> float:
	var l := hill.global_transform.affine_inverse() * Vector3(p.x, hill.global_position.y, p.z)
	return mound(l.x, l.z)


## The village's own ground material (so the rise is the same ground).
static func _terrain_mat(v: AshfordVillage) -> Material:
	for c in v.get_children():
		if c is MeshInstance3D and (c as MeshInstance3D).material_override is ShaderMaterial:
			var sm := (c as MeshInstance3D).material_override as ShaderMaterial
			if sm.shader != null and sm.shader.resource_path.ends_with("terrain.gdshader"):
				return sm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.13, 0.18, 0.07)
	return m


## Gary's bank and bushes made part of the night (18 November, his yeses to
## three suggestions after they went in):
##   - they move in the wind: each wears assets/shaders/village/sway.gdshader,
##     its own maps with how far each part moves painted in by
##     tools/add_sway.py (the bushes' outer twigs and leaves; the bank's ferns,
##     bracken and grass, not its earth, roots or timbers);
##   - they catch the moon at their edges (the shader's rim, hill_light), so
##     the mouth stands out from the dark slope behind Corin;
##   - the tunnel is dark inside (a black wall a hand inside the doorway: by
##     day the slope's grass showed through the hole), and a faint cold mist
##     breathes out of it at night (MOUTH_MIST, mouth_mist.gdshader).
## The hillside's things lit for the time of day (0 night .. 1 day): the
## moon's edge and the mist are night's alone.
const RIM_NIGHT := 0.9
const MOUTH_MIST := 3
## The bank's paint toned to the hillside (a colour it's multiplied by, and
## how much of its colour is taken out first).
const BANK_TINT := Color(0.78, 0.8, 0.64)
const BANK_DESAT := 0.3
const MIST_STRENGTH := 0.34
## The doorway in the bank model's own frame (as Gary's file is: measured
## from it, the hole's middle, width, height and how deep its back is).
const DOOR_MID := Vector3(-0.003, 0.17, 0.0)
const DOOR_SIZE := Vector2(0.15, 0.31)
static var _sway_sh: Shader
static var _mist_sh: Shader


static func _dress_hillside(v: AshfordVillage, hill: Node3D) -> void:
	if _sway_sh == null:
		_sway_sh = load("res://assets/shaders/village/sway.gdshader")
		_mist_sh = load("res://assets/shaders/village/mouth_mist.gdshader")
	# (the snow's wind, the one wind in the game: from the west)
	var wind := Vector3(ShardSet.WIND.x, 0.0, ShardSet.WIND.z)
	for holder in hill.get_children():
		if not (holder is Node3D) or holder.get_child_count() == 0 or holder is MeshInstance3D:
			continue
		var is_bank := String(holder.name) == "Bank"
		for mi: MeshInstance3D in (holder as Node3D).find_children("*", "MeshInstance3D", true, false):
			if mi.mesh == null or mi.mesh is PrimitiveMesh:
				continue
			for si in mi.mesh.get_surface_count():
				var std := mi.get_active_material(si) as StandardMaterial3D
				if std == null or std.albedo_texture == null:
					continue
				var sm := ShaderMaterial.new()
				sm.shader = _sway_sh
				sm.set_shader_parameter("albedo_tex", std.albedo_texture)
				sm.set_shader_parameter("mr_tex", std.roughness_texture if std.roughness_texture != null else std.metallic_texture)
				sm.set_shader_parameter("normal_tex", std.normal_texture)
				sm.set_shader_parameter("normal_on", 1.0 if std.normal_enabled and std.normal_texture != null else 0.0)
				sm.set_shader_parameter("metallic_k", std.metallic)
				sm.set_shader_parameter("roughness_k", std.roughness)
				sm.set_shader_parameter("wind_dir", wind.normalized())
				# (a fern moves less than a bush's outer twigs)
				sm.set_shader_parameter("sway", 0.025 if is_bank else 0.07)
				sm.set_shader_parameter("flutter", 0.006 if is_bank else 0.014)
				sm.set_shader_parameter("rim_k", RIM_NIGHT)
				# the bank's moss brought to the hill's own green (Tripo3D painted
				# it a bright yellow-green that stood out against the grass round it)
				if is_bank:
					sm.set_shader_parameter("tint", BANK_TINT)
					sm.set_shader_parameter("desat", BANK_DESAT)
				mi.set_surface_override_material(si, sm)
				mi.add_to_group("hill_sway")
		if is_bank:
			var m := (holder as Node3D).get_child(0) as Node3D
			# the dark inside the doorway
			var back := MeshInstance3D.new()
			back.name = "TunnelDark"
			var q := QuadMesh.new()
			q.size = DOOR_SIZE
			back.mesh = q
			var dm := StandardMaterial3D.new()
			dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			dm.albedo_color = Color(0.008, 0.01, 0.014)
			back.material_override = dm
			back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.add_child(back)
			back.position = DOOR_MID
			# the mist breathing out of it, in the bank's own frame (unscaled)
			var foot := m.transform * Vector3(DOOR_MID.x, 0.04, 0.12)
			for i in MOUTH_MIST:
				var puff := MeshInstance3D.new()
				puff.name = "MouthMist%d" % i
				var pq := QuadMesh.new()
				pq.size = Vector2(0.6, 0.42)
				puff.mesh = pq
				var pm := ShaderMaterial.new()
				pm.shader = _mist_sh
				pm.set_shader_parameter("phase", float(i) / MOUTH_MIST + 0.13 * i)
				pm.set_shader_parameter("period", 6.5 + 1.3 * i)
				pm.set_shader_parameter("strength", MIST_STRENGTH)
				puff.material_override = pm
				puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				puff.extra_cull_margin = 2.0
				puff.add_to_group("hill_mist")
				holder.add_child(puff)
				puff.position = foot + Vector3((i - 1) * 0.08, 0.22, 0.0)
	hill_light(hill, v.daylight)


## The moon's edge and the mouth's mist for the time of day (0 night .. 1 day).
static func hill_light(hill: Node3D, day: float) -> void:
	var night := 1.0 - smoothstep(0.0, 0.35, day)
	for n in hill.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.is_in_group("hill_mist"):
			mi.visible = night > 0.05
			(mi.material_override as ShaderMaterial).set_shader_parameter("strength", MIST_STRENGTH * night)
		elif mi.is_in_group("hill_sway"):
			for si in mi.mesh.get_surface_count():
				var sm := mi.get_surface_override_material(si) as ShaderMaterial
				if sm != null:
					sm.set_shader_parameter("rim_k", RIM_NIGHT * night)


## Gary's bank seated in the hillside (18 November). The hill falls about a
## metre in three here, and not straight towards the village. Laid level and
## facing the village, as the drawn box was, the bank's downhill corner hung
## a hand above the grass and the scrap of path at its foot lay in the air.
## So its mouth is turned to face straight down the fall of the ground where
## it stands (no more than BANK_TURN), and its foot is put on the grass under
## the end of its path: the hill then rises round its sides and over its
## back, as round a bank dug into it.
static func _seat_bank(v: AshfordVillage, hill: Node3D, bank: Node3D) -> void:
	var c := bank.global_position
	var bx := hill.global_basis.x
	var bz := hill.global_basis.z
	var r := MOUTH_SIZE.x * 0.5
	var gx := (v.height(c.x + bx.x * r, c.z + bx.z * r) - v.height(c.x - bx.x * r, c.z - bx.z * r)) / (2.0 * r)
	var gz := (v.height(c.x + bz.x * r, c.z + bz.z * r) - v.height(c.x - bz.x * r, c.z - bz.z * r)) / (2.0 * r)
	var turn := 0.0
	if Vector2(gx, gz).length() > 0.02:
		turn = clampf(atan2(-gx, -gz), -BANK_TURN, BANK_TURN)
	bank.rotation.y = turn
	var m := bank.get_child(0) as Node3D
	var bb := DuelField3D._merged_aabb(m)
	var front := c + (bz * cos(turn) + bx * sin(turn)) * (bb.size.z * m.scale.z * 0.5)
	bank.global_position = Vector3(c.x, v.height(front.x, front.z) - 0.03, c.z)
	hill.set_meta("bank_top", bank.global_position.y + bb.size.y * m.scale.y)


## The look back's first shot, [from, at, lens]: him as he comes out and
## turns. As first staged it looked down the hill at him from behind and
## above the mouth, which put the camera inside the drawn box: where the
## real bank's shoulder and ferns are (18 November: the bank a dark shape
## over a third of the picture, and a bush round the lens). With Gary's
## bank it's from over the mouth itself, above its lintel with the bank
## behind the camera: him from the chest up, Ashford's lights beyond his
## shoulder; Bram stands just out of it.
static func first_shot(hill: Node3D, start: Vector3, to_v: Vector3) -> Array:
	var side := to_v.cross(Vector3.UP)
	var at := start + Vector3(0, 1.3, 0)
	if hill.get_node_or_null("Bank") == null:
		return [start - to_v * 2.6 + Vector3(0, 1.8, 0) + side * 1.0, at, 44.0]
	var from := hill.global_position - to_v * FIRST_BACK + side * FIRST_SIDE
	from.y = start.y + FIRST_UP
	return [from, at, 44.0]


## One of Gary's models under `parent` at `at` (its foot there, its middle
## over it), scaled so its width across is `width` m, turned `yaw` about the
## up axis; null if the model isn't there yet.
static func _fitted(parent: Node3D, path: String, at: Vector3, width: float, yaw: float) -> Node3D:
	if not ResourceLoader.exists(path):
		return null
	var m: Node3D = (load(path) as PackedScene).instantiate()
	var holder := Node3D.new()
	parent.add_child(holder)
	holder.position = at
	holder.rotation.y = yaw
	holder.add_child(m)
	var bb := DuelField3D._merged_aabb(m)
	var k := width / maxf(0.01, maxf(bb.size.x, bb.size.z))
	m.scale = Vector3.ONE * k
	m.position = Vector3(-bb.get_center().x, -bb.position.y, -bb.get_center().z) * k
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return holder


## The village held by Ironvault, for the look back: grey coats walking the
## green in pairs, villagers kneeling by the well with their hands bound in
## light, a light moving in the inn's windows.
static func _held_village(w: World) -> void:
	var v := village(w)
	for g in GREYS:
		var id := String(g[0])
		if Cine.body(w, id) == null:
			Cine.spawn(w, id, "hunter", g[1], "Bailiff")
		Cine.place(w, id, g[1], g[2])
		_pace(w, id, g[1], g[2])
	for i in KNEELING.size():
		var id := "kneel%d" % i
		if Cine.body(w, id) == null:
			Cine.spawn(w, id, ["farmer", "merchant", "trader", "refugee"][i % 4], KNEELING[i])
		Cine.place(w, id, KNEELING[i], Vector3(-6.0, 0, 4.0))
		w.area.call("_kneel", w, id, 0.01)
		var at: Vector3 = KNEELING[i]
		v.glow_sprite(v, Vector3(at.x, v.height(at.x, at.z) + 0.75, at.z), Color(0.6, 0.85, 1.0), 0.35, 1.4).set_meta("held_glow", true)
	var inn_i := v.inn_index()
	if inn_i >= 0:
		var inn: Node3D = v.houses[inn_i].root
		var l := OmniLight3D.new()
		l.name = "SearchLight"
		l.light_color = Color(1.0, 0.7, 0.4)
		l.light_energy = 2.0
		l.omni_range = 4.0
		inn.add_child(l)
		l.position = Vector3(-2.0, 1.6, 0.0)
		var tw := l.create_tween().set_loops()
		tw.tween_property(l, "position", Vector3(2.0, 1.6, 0.4), 3.0).set_trans(Tween.TRANS_SINE)
		tw.tween_property(l, "position", Vector3(-2.0, 4.0, 0.0), 3.0).set_trans(Tween.TRANS_SINE)
		w.set_meta("search_light", l)


static func _release_village(w: World) -> void:
	# (the greys are mid-walk: stopped and hidden rather than freed, so their
	# walks' tweens don't call into a body that's gone; the Thornwood clears them)
	w.set_meta("greys_stop", true)
	for g in GREYS:
		var gb := Cine.body(w, String(g[0]))
		if gb != null:
			Cine.place(w, String(g[0]), gb.global_position)
			gb.visible = false
	for i in KNEELING.size():
		Cine.despawn(w, "kneel%d" % i)
	var v := village(w)
	for c in v.get_children():
		if c.has_meta("held_glow"):
			c.queue_free()
	if w.has_meta("search_light"):
		var l = w.get_meta("search_light")
		if is_instance_valid(l):
			(l as Node).queue_free()
		w.remove_meta("search_light")


## Two greys walking a beat back and forth, together. At each end they stop,
## stand a moment and turn round over most of a second before walking back
## (18 November, Gary's yes: they swung about in one frame at each end).
const PACE_STAND := 0.6
const PACE_TURN := 0.9

static func _pace(w: World, id: String, a: Vector3, b: Vector3) -> void:
	w.remove_meta("greys_stop")
	var to := b
	while is_instance_valid(w) and Cine.body(w, id) != null and not w.has_meta("greys_stop"):
		await _turn_to(w, id, to, PACE_TURN)
		if Cine.body(w, id) == null or w.has_meta("greys_stop"):
			return
		await Cine.path(w, id, [to], 1.1)
		if Cine.body(w, id) == null or w.has_meta("greys_stop"):
			return
		var f = Cine.fig(w, id)
		if f != null:
			f.walking = false
		await Cine.wait(w, PACE_STAND)
		to = a if to == b else b


## Turns someone standing to face `at`, a little at a time over `secs`.
static func _turn_to(w: World, id: String, at: Vector3, secs: float) -> void:
	var f = Cine.fig(w, id)
	var bd := Cine.body(w, id)
	if f == null or bd == null or not (f is Figure3D):
		return
	var fig := f as Figure3D
	var want := at - bd.global_position
	want.y = 0.0
	if want.length() < 0.05:
		return
	var y0 := atan2(fig.facing().x, fig.facing().z)
	var turn := wrapf(atan2(want.x, want.z) - y0, -PI, PI)
	if absf(turn) < 0.3:
		return
	var steps := maxi(4, int(secs * 15.0))
	for i in steps:
		var y := y0 + turn * smoothstep(0.0, 1.0, float(i + 1) / steps)
		fig.face(Vector3(sin(y), 0.0, cos(y)), w.cam)
		await Cine.wait(w, secs / steps)
		if not is_instance_valid(bd) or w.has_meta("greys_stop"):
			return


## The chapel bell, slow and far off: someone below ringing it for the dead.
static func _bell_slow(w: World) -> void:
	for k in 9:
		if not is_instance_valid(w):
			return
		_sfx(w, "bell_toll", 0.85)
		await Cine.wait(w, 3.2)


## Under the bell, carried up the hill on the cold, a woman crying: Nell.
## (Gary's recording, assets/audio/sfx/nell_crying.ogg, once it exists.)
static func _nell_crying(w: World) -> Node:
	const PATH := "res://assets/audio/sfx/nell_crying.ogg"
	if not ResourceLoader.exists(PATH):
		return null
	var p := AudioStreamPlayer.new()
	var st = load(PATH)
	# (the look back lasts as long as the player stands there: she goes on
	# crying under the bell until they turn away. Gary's recording, made to
	# sound far off and down the hill when it's mastered, docs/handover/2026-11-02-pm.md)
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	p.stream = st
	p.volume_db = -14.0
	w.add_child(p)
	p.play()
	return p



# ===================== the critic's Prologue review, 17 December (That Day) ===

## The critic's Prologue 5: Tam's copper, from the stall, on the bench by the
## satchel: a press, and the thought (Ashford.COPPER_FOUND). It goes in his
## pocket; at dusk Tam dies; Morrowen's Ledger notices it.
static func _copper_found(w: World, v: AshfordVillage, sat: Node3D) -> void:
	var coin := AshfordDay.copper_coin(v)
	sat.add_child(coin)
	coin.position = COPPER_AT
	await AshfordP1.use(w, coin, "take_copper", 0.0, Vector3.INF, 0.2)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	var pf = w.player_doll
	if pf is Figure3D:
		(pf as Figure3D).reach(null, coin, 0.35)
	await Cine.wait(w, 0.45)
	if pf is Figure3D:
		(pf as Figure3D).let_go(0.3)
	if is_instance_valid(coin):
		coin.queue_free()
	await Cine.say(w, "player", String(w.area.COPPER_FOUND.say))


## Where the copper lies (the satchel's frame: in front of it, towards the player).
const COPPER_AT := Vector3(-0.1, 0.006, 0.12)
## The basket on the bench (the satchel's frame: where the bread was laid out).
const BASKET_AT := Vector3(-0.42, 0.0, 0.04)


## The critic's Prologue 2: the green stepped back from him at dawn; here,
## before Corin's "We all swore to keep you hidden", the village is seen
## keeping him. A knock at the street hatch; Bram goes still, goes up, and
## comes back down with a basket: a loaf in a cloth (Maudie's, by the crust)
## and a card with dirt still on it (one of Hob's nine, the Burrowmole). Two
## presses; "Nobody saw anybody. Understand?"; the card into the collection.
static func _basket(w: World, v: AshfordVillage, sat: Node3D, bf, wall: Vector3) -> void:
	# the knock
	Sfx.prop("door_latch", -6.0, 0.7)
	await Cine.wait(w, 0.25)
	Sfx.prop("door_latch", -6.0, 0.65)
	if bf is Figure3D:
		(bf as Figure3D).eyes_on(Cine.head(w, "bram") + Vector3(1.5, 1.2, 0))
	await Cine.wait(w, 1.0)
	# he goes up, and comes back down with it
	await Cine.fade(w, 1.0, 0.5)
	if bf is Figure3D:
		(bf as Figure3D).eyes_on(null)
	var basket := _basket_prop(v)
	sat.add_child(basket)
	basket.position = BASKET_AT
	sat.visible = true
	var sp := sat.global_position
	Cine.shot(w, sp + PACK_CAM, sp + PACK_LOOK + Vector3(-0.2, 0, 0), PACK_LENS)
	await Cine.fade(w, 0.0, 0.5)
	var lines: Array = w.area.BASKET
	var loaf: Node3D = basket.get_node("Loaf")
	var card: Node3D = basket.get_node("Card")
	await AshfordP1.use(w, loaf, "take_loaf", 0.0, Vector3.INF, 0.22)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	await Cine.say(w, "player", String((lines[0] as Dictionary).say))
	await AshfordP1.use(w, card, "take_card", 0.0, Vector3.INF, 0.18)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	await Cine.say(w, "player", String((lines[1] as Dictionary).say))
	# the loaf into the satchel, the card with his own
	var tw := w.create_tween().set_parallel(true)
	tw.tween_property(loaf, "position", Vector3(0.42, 0.12, -0.04), 0.5).set_trans(Tween.TRANS_SINE)
	tw.tween_property(card, "scale", Vector3.ONE * 0.01, 0.5)
	await tw.finished
	Cine.shot(w, wall + TALK_CAM, wall + TALK_LOOK, TALK_LENS)
	await Cine.say(w, "bram", String((lines[2] as Dictionary).say))
	Prologue._give(["burrowmole"])
	Game.set_flag("hob_basket")
	await Cine.say(w, "", String((lines[3] as Dictionary).say))
	if is_instance_valid(basket):
		basket.queue_free()


## A small wicker basket with a cloth, a round loaf and a card on top.
static func _basket_prop(v: AshfordVillage) -> Node3D:
	var b := Node3D.new()
	b.name = "Basket"
	var wick := StandardMaterial3D.new()
	wick.albedo_color = Color(0.55, 0.4, 0.22)
	wick.roughness = 0.95
	v.cyl(b, 0.15, 0.12, 0.12, Vector3(0, 0.06, 0), wick, 14)
	# the handle, an arch over it
	var handle := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.125
	tm.outer_radius = 0.14
	handle.mesh = tm
	handle.material_override = wick
	handle.rotation = Vector3(PI * 0.5, 0, 0)
	handle.position = Vector3(0, 0.12, 0)
	b.add_child(handle)
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.86, 0.82, 0.72)
	cloth.roughness = 0.9
	v.box(b, Vector3(0.24, 0.01, 0.24), Vector3(0, 0.125, 0), cloth, Vector3(0, 0.3, 0))
	var loaf := Node3D.new()
	loaf.name = "Loaf"
	b.add_child(loaf)
	loaf.position = Vector3(-0.03, 0.13, 0.0)
	_loaf(loaf)
	var card := Node3D.new()
	card.name = "Card"
	b.add_child(card)
	card.position = Vector3(0.08, 0.135, 0.05)
	card.rotation = Vector3(-0.15, 0.5, 0)
	var dirt := StandardMaterial3D.new()
	dirt.albedo_color = Color(0.42, 0.33, 0.24)
	dirt.roughness = 1.0
	v.box(card, Vector3(0.063, 0.003, 0.088), Vector3.ZERO, dirt)
	return b
