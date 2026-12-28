extends RefCounted
## Could a person hold that arm? (27 December, Gary, a fourth time of Corin's
## arm on the mill-race wall: "Arm is still twisted in a weird way". The body
## check, tests/body_check.gd, watches how far the skin's wrung at each joint;
## nothing watched whether an arm goes that way at all: his left hand was laid
## on the hero's chest with its back to the front, which only a right hand
## does.) An arm's joints as they're drawn, in a doctor's terms, and how far
## each is past what a person's goes to:
##
##   elbow    how far it's bent (0 straight)
##   roll     how far the hand's turned over on the forearm: 0 palm up with the
##            elbow at the side, 90 thumb up, 180 palm down
##   back     the wrist bent back (+) or towards the palm (-)
##   thumb    the hand bent sideways to the thumb's side (+) or the little
##            finger's (-)
##   turn     the upper arm turned in its socket: in (+), as a hand goes to the
##            belly or behind the back, or out (-), as one goes up to wave;
##            measured from the forearm straight ahead
##
## Read it inside `_skel.skeleton_updated` (a bone read outside it is where the
## clip has it, not where it's drawn): `measure(fig, "left")`; `over(m)`, the
## worst of it, in degrees past the limit (0: a person's arm).

## [least, most], easy: what people do without thinking, not what they can be
## pushed to.
const EASY := {"elbow": [0.0, 145.0], "roll": [5.0, 172.0], "back": [-60.0, 60.0], "thumb": [-32.0, 20.0], "turn": [-65.0, 80.0]}


static func measure(fig: Figure3D, side: String) -> Dictionary:
	var sk := fig._skel
	var pre := "Left" if side == "left" else "Right"
	var at := {}
	for b in ["Arm", "ForeArm", "Hand", "HandIndex1", "HandPinky1"]:
		var i := sk.find_bone(pre + b)
		if i < 0 and b == "HandPinky1":
			i = sk.find_bone(pre + "HandRing1")
		if i < 0:
			return {}
		at[b] = sk.get_bone_global_pose(i).origin
	var u: Vector3 = (at["ForeArm"] - at["Arm"]).normalized()
	var f: Vector3 = (at["Hand"] - at["ForeArm"]).normalized()
	var pf := fig.palm_frame(side)
	var to_sk := sk.global_transform.basis.orthonormalized().inverse()
	var palm: Vector3 = (to_sk * pf.basis.y).normalized()
	var fingers: Vector3 = (to_sk * pf.basis.z).normalized()
	var thumb: Vector3 = (at["HandIndex1"] - at["HandPinky1"])
	thumb = (thumb - fingers * thumb.dot(fingers) - palm * thumb.dot(palm)).normalized()
	var m := {"elbow": rad_to_deg(u.angle_to(f))}
	# the chest's own way (every rest is square to the world: z ahead, y up, x left)
	var sp := sk.find_bone("Spine2")
	var chest := sk.get_bone_global_pose(sp).basis.orthonormalized() * sk.get_bone_global_rest(sp).basis.orthonormalized().inverse()
	var inward := chest * Vector3(-1 if side == "left" else 1, 0, 0)
	if m["elbow"] > 20.0:   # (straighter than that, there's no hinge to say which way it's rolled)
		var axis := u.cross(f).normalized()                      # (the hinge)
		var up_arm := (-u - f * (-u).dot(f)).normalized()        # (palm this way: turned right up)
		var medial := axis if side == "left" else -axis          # (thumb this way: turned right over)
		var th := (thumb - f * thumb.dot(f)).normalized()
		var roll := rad_to_deg(atan2(th.dot(up_arm), -th.dot(medial)))
		m["roll"] = roll if roll > -90.0 else roll + 360.0
		# the upper arm's turn in its socket: from the forearm straight ahead,
		# carried with the arm from hanging down to where it is
		var hang := chest * Vector3.DOWN
		var carry := Quaternion(hang, u) if hang.dot(u) > -0.999 else Quaternion.IDENTITY
		var ahead := (carry * (chest * Vector3.BACK)).normalized()
		var bent := (f - u * f.dot(u)).normalized()
		var turn := rad_to_deg(ahead.signed_angle_to(bent, u))
		var in_way := signf(ahead.signed_angle_to((carry * inward), u))
		# (28 December: not with the arm up over the shoulder. The way ahead's carried
		# with it from hanging down, and past there it comes round behind: a plain
		# cheer, both arms in the air, read as 68 degrees past a person's)
		if hang.dot(u) > -0.34:
			m["turn"] = turn * in_way
	# the wrist: the fingers' way against the forearm's, in the hand's own frame
	# (bent back, the forearm runs on out through the palm's side; bent to the
	# thumb's, on out through the little finger's)
	m["back"] = rad_to_deg(asin(clampf(f.dot(palm), -1.0, 1.0)))
	m["thumb"] = rad_to_deg(asin(clampf(-f.dot(thumb), -1.0, 1.0)))
	return m


## How far past a person's arm it is, the worst joint: [degrees, which].
static func over(m: Dictionary) -> Array:
	var worst := [0.0, ""]
	for k: String in EASY:
		if not m.has(k):
			continue
		var by := maxf(float(EASY[k][0]) - float(m[k]), float(m[k]) - float(EASY[k][1]))
		if by > float(worst[0]):
			worst = [by, k]
	return worst


static func text(m: Dictionary) -> String:
	var s := ""
	for k: String in ["elbow", "roll", "back", "thumb", "turn"]:
		s += "%s %4d  " % [k, roundi(float(m[k]))] if m.has(k) else "%s    -  " % k
	var o := over(m)
	return s + ("  OVER by %d (%s)" % [roundi(o[0]), o[1]] if float(o[0]) > 0.5 else "")
