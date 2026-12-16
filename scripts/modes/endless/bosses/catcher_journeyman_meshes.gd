extends RefCounted
## The Rat-catcher's Journeyman: a lad in his master's cast-off boots and a cap
## made of one rat, no cage on his back yet and no brim over him. He carries a
## short pole on his shoulder with a single rat hung from the end of it, and
## keeps one dog on a cord. Right is -X. Vectors are metres from his feet, +Z
## ahead. The director draws him at 0.8 of his master (vigilance_director.gd);
## his drawings fall on his master's beats (catcher_meshes.gd).

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const TRIM := Knife.TRIM
const RIM := 0.11
## His master's strokes, drawn again: none is cut again for a quarter.
const AIMED := {"bait": false, "bait1": false, "strike": false, "strike1": false}
const SHOWN := ["show0", "walk0", "strike", "walk2", "fall3", "call0", "warn1", "bait"]
## As his master's (catcher_meshes.gd): contacts shown on their first frame, and
## the recovery a bite cannot shake.
const BLOWS := ["rage", "rage_rest"]
const BRACED := ["rage_rest"]

## bend: loin, chest, neck. right and left: his hands. pole: where it runs from
## the right hand; grip: how much of it is behind that hand; off: the left hand
## holds it too. swing: the hung rat's sway (aside, ahead), or hang: which way it hangs; fling: it flies off
## the end. cord: the dog's cord in the left hand. cap: how far he looks up.
## Where your rats hang on him in the shrug: [along him, round him, size].
const RATS := [[1.5, 0.7, 0.48], [2.6, -1.3, 0.42], [3.1, 2.5, 0.52], [1.0, -2.3, 0.44]]
const POSES := {
	"walk0": {"bend": [22, 38, 62], "step": 0.45, "right": Vector3(-0.80, 1.30, 0.55), "pole": Vector3(-0.55, 0.62, 0.56), "left": Vector3(0.66, 1.10, 0.95), "cord": true, "twist": -8, "swing": Vector2(0.25, 0.30)},
	"walk1": {"bend": [18, 34, 58], "step": 0.08, "bob": 0.12, "right": Vector3(-0.82, 1.42, 0.45), "pole": Vector3(-0.52, 0.66, 0.54), "left": Vector3(0.70, 1.20, 0.70), "cord": true, "twist": -2, "swing": Vector2(0.05, -0.10)},
	"walk2": {"bend": [24, 40, 64], "step": -0.45, "right": Vector3(-0.78, 1.28, 0.70), "pole": Vector3(-0.55, 0.58, 0.60), "left": Vector3(0.70, 1.15, 0.45), "cord": true, "twist": 8, "swing": Vector2(-0.25, -0.30)},
	"walk3": {"bend": [18, 34, 58], "step": -0.08, "bob": 0.12, "right": Vector3(-0.82, 1.42, 0.45), "pole": Vector3(-0.52, 0.66, 0.54), "left": Vector3(0.70, 1.20, 0.70), "cord": true, "twist": 2, "swing": Vector2(-0.05, 0.10)},
	# Two fingers in his mouth for the dog, the pole stood like a staff.
	"call0": {"bend": [-8, -6, 8], "step": 0.25, "right": Vector3(-1.20, 1.45, 0.30), "pole": Vector3(-0.12, 1.0, 0.10), "grip": 1.32, "left": Vector3(0.14, 2.92, 0.58), "whistle": true, "cap": 0.35, "hang": Vector3(-0.55, -1.0, 0.1)},
	"call1": {"bend": [-12, -10, 4], "step": 0.25, "bob": 0.05, "right": Vector3(-1.20, 1.50, 0.30), "pole": Vector3(-0.12, 1.0, 0.10), "grip": 1.32, "left": Vector3(0.14, 2.98, 0.52), "whistle": true, "cap": 0.5, "hang": Vector3(-0.35, -1.0, 0.2)},
	# Down on his hams to set the bait.
	"bait": {"bend": [58, 84, 100], "step": 0.7, "sink": 0.5, "right": Vector3(-1.15, 0.95, -0.15), "pole": Vector3(-0.55, 0.45, -0.70), "left": Vector3(0.45, 0.20, 2.0), "swing": Vector2(0.1, 0.0)},
	"bait1": {"bend": [48, 74, 96], "step": 0.7, "sink": 0.42, "right": Vector3(-1.15, 1.05, -0.15), "pole": Vector3(-0.55, 0.45, -0.70), "left": Vector3(0.42, 0.42, 1.75), "swing": Vector2(-0.1, 0.1)},
	# The rat held up to you on its pole.
	"show0": {"bend": [-10, -8, 6], "step": 0.3, "wide": 0.12, "right": Vector3(-1.15, 2.60, 0.45), "pole": Vector3(-0.45, 0.80, 0.40), "grip": 0.25, "left": Vector3(0.72, 1.30, 0.55), "cord": true, "cap": 0.35, "swing": Vector2(0.30, 0.0)},
	"show1": {"bend": [-4, 0, 12], "step": 0.3, "wide": 0.12, "bob": -0.06, "right": Vector3(-1.10, 2.50, 0.50), "pole": Vector3(-0.40, 0.82, 0.42), "grip": 0.25, "left": Vector3(0.72, 1.25, 0.60), "cord": true, "cap": 0.25, "swing": Vector2(-0.30, 0.10)},
	# The pole goes back over his shoulder, the rat with it.
	"warn0": {"bend": [18, 30, 56], "step": -0.5, "sink": 0.12, "twist": -45, "right": Vector3(-1.25, 1.85, -0.70), "pole": Vector3(-0.72, 0.35, -0.62), "grip": 0.75, "off": -0.5, "hang": Vector3(-0.75, -0.45, -0.5)},
	"warn1": {"bend": [-14, -16, 4], "step": -0.55, "twist": -56, "right": Vector3(-1.05, 2.75, -0.90), "pole": Vector3(-0.75, 0.55, -0.38), "grip": 0.75, "off": -0.5, "cap": 0.3, "hang": Vector3(-0.85, 0.15, -0.5)},
	"warn2": {"bend": [-18, -20, 0], "step": -0.55, "twist": -60, "right": Vector3(-1.00, 2.85, -1.00), "pole": Vector3(-0.72, 0.60, -0.36), "grip": 0.75, "off": -0.5, "cap": 0.4, "hang": Vector3(-0.8, 0.3, -0.25)},	# And comes down before him; the rat flies on at the end of it.
	"strike": {"bend": [48, 72, 94], "step": 0.65, "sink": 0.32, "fore": 0.22, "twist": 40, "right": Vector3(0.30, 0.95, 1.55), "pole": Vector3(0.35, -0.14, 0.93), "grip": 0.75, "off": -0.55, "fling": true},
	"strike1": {"bend": [38, 60, 88], "step": 0.6, "sink": 0.26, "fore": 0.14, "twist": 56, "right": Vector3(0.65, 1.05, 1.20), "pole": Vector3(0.92, -0.12, 0.38), "grip": 0.75, "off": -0.55, "fling": true},
	# The shrug: down on a knee, the pole held across over his head against your
	# rats, and up again, the pole swung high and the rats flung off him.
	"shrug0": {"bend": [40, 62, 86], "kneel": true, "sink": -0.08, "right": Vector3(-0.78, 2.05, 0.80), "pole": Vector3(1.0, 0.08, 0.12), "grip": 0.3, "off": 1.25, "cap": -0.3, "hang": Vector3(0.3, -1.0, 0.25), "gnawers": 0.12},
	"shrug1": {"bend": [-14, -20, -4], "step": 0.35, "wide": 0.28, "bob": 0.1, "twist": -18, "right": Vector3(-1.20, 2.95, 0.25), "pole": Vector3(-0.35, 0.9, -0.3), "grip": 0.5, "left": Vector3(1.65, 2.35, 0.40), "open": 1.0, "cap": 0.45, "fling": true, "gnawers": 1.0},
	"flinch": {"bend": [-14, -22, -8], "step": -0.42, "fore": -0.18, "twist": 22, "right": Vector3(-1.45, 2.10, 0.30), "pole": Vector3(-0.60, 0.60, 0.20), "left": Vector3(1.35, 2.30, 0.30), "open": 0.9, "cap": 0.6, "swing": Vector2(0.5, 0.3)},
	# Beaten: his own rat gets away from him.
	"fall0": {"bend": [-22, -30, -18], "step": -0.3, "right": Vector3(-1.50, 2.70, -0.30), "pole": Vector3(-0.30, 0.85, -0.40), "left": Vector3(1.60, 2.60, -0.10), "open": 1.0, "cap": 0.7, "fling": true},
	"fall1": {"bend": [-58, -72, -66], "kneel": true, "sink": -0.08, "right": Vector3(-1.60, 1.30, -0.40), "left": Vector3(1.60, 1.40, -0.20), "open": 1.0, "cap": 0.5, "dropped": Vector3(-1.55, 0.30, 0.70), "loose": 0.15},
	"fall2": {"bend": [-84, -88, -84], "kneel": true, "sink": 0.32, "right": Vector3(-1.60, 0.20, 0.10), "left": Vector3(1.70, 0.22, -0.10), "open": 1.0, "dropped": Vector3(-1.60, 0.10, 0.90), "loose": 0.6},
	"fall3": {"bend": [-86, -90, -86], "kneel": true, "sink": 0.38, "right": Vector3(-1.60, 0.18, 0.10), "left": Vector3(1.70, 0.18, -0.10), "open": 0.7, "dropped": Vector3(-1.60, 0.10, 0.90), "loose": 1.2},
	# Half eaten on his feast (feast.gd): on his back as he fell, opened.
	"half_eaten": {"remains": "fall3"},
}


## His master's beats (catcher_meshes.gd), each to the drawing of his own that
## stands for it. He has no Ward, so never wards nor is spent; those are drawn
## anyway, for safety.
static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			if stride <= 0.12:
				return ["walk1" if beat % 14 < 8 else "walk3", 0.0, 1.0]
			return ["walk%d" % posmod(beat / 2, 4), 0.0, 1.0]
		"entrance":
			return ["walk1" if t < 0.12 else "call0" if t < 0.36 else "show0" if t < 0.72 else "show%d" % posmod(beat / 2, 2), 0.0, 0.55 if t > 0.12 else 1.0]
		"whistle":
			return ["call0" if t < 0.25 or beat % 4 == 3 else "call1", 0.0, 0.8]
		"bait", "fling":
			return ["bait1" if t < 0.25 or t > 0.85 else "bait", 0.0, 1.0]
		"taunt", "fling_rest":
			return ["show%d" % posmod(beat / 2, 2), 0.0, 0.55]
		"rage":
			# Gathered, then wound up in two steps, not a flicker; the strike on
			# its last frames.
			if t >= 0.90:
				return ["strike", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.94, 1.05)]
			return ["warn0" if t < 0.30 else "warn1" if t < 0.58 else "warn2", 0.0, 1.0]
		"rage_rest":
			return ["strike" if t < 0.2 else "strike1" if t < 0.55 else "bait1", 0.0, 1.0]
		"shrug":
			return ["shrug0" if t < 0.45 else "shrug1" if t < 0.8 else "walk1", 0.0, 0.35]
		"ward":
			return ["call%d" % posmod(beat / 4, 2), 0.0, 0.35]
		"exhausted":
			return ["bait1" if posmod(beat / 6, 2) == 0 else "bait", 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.22 else "fall1" if t < 0.42 else "fall2" if t < 0.68 else "fall3", 0.0, 0.4]
		"half_eaten":
			return ["half_eaten", 0.0, 0.4]
	return ["walk1" if beat % 14 < 8 else "walk3", 0.0, 1.0]


## Where the Colony bit him, on the hide of his front as he lies: [u, a, half along,
## half round, depth] (knife.gd gnaw). The first opens his chest.
const BITES := [[2.0, 0.0, 0.65, 0.85, 0.42], [1.7, 1.15, 0.35, 0.45, 0.55], [2.9, -1.0, 0.35, 0.45, 0.55]]


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	# What is left of him: the drawing he fell in, eaten.
	if p.has("remains"):
		p = (POSES[p.remains] as Dictionary).merged({"gnawed": true}, true)
	var gnawed: bool = p.get("gnawed", false)
	var k := Knife.new()
	var kneel: bool = p.get("kneel", false)
	var hip := Vector3(0, (0.66 if kneel else 1.20) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), float(p.get("fore", 0.0)))
	var pts: Array = Knife.spine(hip, [0.64, 0.64, 0.40], p.bend)
	var hem := hip + Vector3(0, -minf(0.70 if kneel else 0.46, hip.y - 0.06), -0.08)
	var h := Knife.Hide.new([hem] + pts, [Vector2(0.84, 0.76), Vector2(0.56, 0.52), Vector2(0.76, 0.62), Vector2(0.70, 0.56), Vector2(0.27, 0.25)], deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float:
			var low := clampf(1.3 - u, 0.0, 1.0)
			return 1.0 + low * (0.10 * cos(a * 5.0 + 0.6) + 0.05 * cos(a * 8.0 + 1.3)) + 0.03 * cos(a * 3.0 + u * 2.0))
	if gnawed:
		k.gnaw(h, BITES)
	k.skin(k.dark, h, 16 if not gnawed else 20, INK)
	var down := Vector3.DOWN if not kneel else Vector3(0, -0.2, 0)
	# A jerkin too short for the trade, ragged at the hem.
	k.rags(k.dark, h, 0.06, [[0.3, 0.22, 0.24], [1.0, 0.2, 0.40], [1.8, 0.24, 0.18], [2.6, 0.22, 0.36], [3.4, 0.22, 0.22], [4.2, 0.22, 0.42], [5.1, 0.24, 0.26]], INK, 0.3, down)
	k.rags(k.dark, h, 2.9, [[0.8, 0.28, 0.30], [1.7, 0.3, 0.42], [3.0, 0.3, 0.36], [4.4, 0.3, 0.44], [5.4, 0.28, 0.30]], INK, 0.6)
	for c: Array in [[0.12, 1.15, 1.20, 1.25, 0.13], [2.55, 0.5, 1.25, 0.3, 0.11]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	if gnawed:
		k.wounds(h, BITES, 3, 0.05)
	# A cord for a belt; nothing hangs on it yet.
	var rope := []
	for i in 8:
		rope.append(h.at(0.98 + 0.05 * sin(i * 1.9), -0.4 + 3.0 * i / 7.0, 0.05))
	k.pale.tube(rope, Knife.taper(0.06, 0.03, 8, 0.015), BONE, 5)
	_legs(k, p, hip, kneel)
	_head(k, h, pts, p)
	_arms(k, h, p)
	if p.has("gnawers"):
		_gnawers(k, h, float(p.gnawers))
	return k


static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool) -> void:
	var step: float = p.get("step", 0.15)
	var wide: float = p.get("wide", 0.0)
	for s: float in [-1.0, 1.0]:
		var top := hip + Vector3(s * 0.32, -0.22, 0.0)
		if kneel:
			var knee := Vector3(s * 0.55, 0.24, hip.z + 0.50)
			k.dark.tube([top, knee, knee + Vector3(0, -0.05, -0.28), Vector3(s * 0.58, 0.14, hip.z - 0.65)], [0.27, 0.23, 0.19, 0.12], INK, 7)
			continue
		var foot := Vector3(s * (0.40 + wide), 0.11, hip.z * 0.5 + step * s * 0.9)
		var knee := Knife.joint(top, foot, 0.54, 0.54, Vector3(s * 0.4, 0, 1))
		k.dark.tube([top, knee, knee.lerp(foot, 0.5), foot], [0.27, 0.20, 0.19, 0.14], INK, 7)
		# His master's old boots, far too large, the toes turned up.
		k.dark.tube([foot + Vector3(0, 0.0, -0.20), foot + Vector3(0, 0.03, 0.05), foot + Vector3(s * 0.09, 0.0, 0.38), foot + Vector3(s * 0.13, 0.14, 0.60)], [0.15, 0.21, 0.18, 0.05], INK, 7)
		k.sliver(foot + Vector3(s * 0.05, 0.20, 0.02), foot + Vector3(s * 0.11, 0.18, 0.46), 0.05, Vector3.UP)


## A long nose out of the dark, two cuts for eyes, and over them the cap: one
## rat, its snout on his brow and its tail down his back.
static func _head(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> void:
	var f := h.turn(4.0)
	var neck: Vector3 = pts[3]
	var face := (f.z * 0.75 + f.y * 0.5 + Vector3.UP * 0.15).normalized()
	if f.y.y > 0.8:
		face = (f.z + Vector3.UP * 0.25).normalized()
	var up := (f.y * 0.9 + Vector3.UP * 0.5 - f.z * 0.2)
	if f.y.y < 0.3 and f.y.z > 0.0:
		up = (Vector3.UP * 0.9 + f.y * 0.25)
		face = (f.y * 0.8 + Vector3.DOWN * 0.15 + Vector3.UP * 0.2).normalized()
	up = (up - face * up.dot(face)).normalized()
	var left := up.cross(face)
	var nod := Basis(left, -0.6 * float(p.get("cap", 0.0)))
	face = nod * face
	up = nod * up
	var mid := neck + up * 0.22 + face * 0.08
	k.dark.tube([neck - up * 0.10, mid - up * 0.08, mid + up * 0.12, mid + up * 0.30, mid + up * 0.40], [0.22, 0.30, 0.33, 0.27, 0.08], INK, 10)
	k.pale.tube([mid + face * 0.26 + up * 0.02, mid + face * 0.38 - up * 0.04, mid + face * 0.46 - up * 0.12], [0.085, 0.075, 0.025], BONE, 6)
	k.slits(mid + face * 0.33 + up * 0.13, (face + up * 0.4).normalized(), left, 0.08, 0.28)
	# The cap's snout, out over his brow.
	var brow := mid + up * 0.28 + face * 0.16
	k.dark.tube([brow - face * 0.10, brow + face * 0.14 + up * 0.02, brow + face * 0.34 - up * 0.04], [0.20, 0.15, 0.03], INK, 7)
	k.sliver(brow + left * 0.20 - up * 0.02, brow + face * 0.30 + left * 0.02 - up * 0.04, 0.07, (face * 0.3 + up).normalized())
	k.tail(k.pale, mid + up * 0.22 - face * 0.26, (-face * 0.75 + Vector3.DOWN * 0.45 - left * 0.2).normalized(), 0.95, 0.35, LINEN, 0.05, 0.6)
	# The badge of the guild he is not yet in.
	k.marks.gem(mid + up * 0.18 + left * 0.27 + face * 0.10, (face * 0.4 + up * 0.5 + left * 0.8).normalized(), 0.11, TRIM)


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(2.5)
	var way: Vector3 = (p.get("pole", Vector3.UP) as Vector3).normalized()
	var has := p.has("pole")
	var right: Vector3 = p.right
	var left: Vector3 = p.get("left", Vector3.ZERO)
	if p.has("off"):
		left = right + way * float(p.off)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to := right if s == 0 else left
		var from := h.at(2.7, side * PI * 0.5, -0.16)
		var bend := (f.x * side + Vector3.DOWN * 0.4 - f.z * 0.6).normalized()
		if to.y > from.y + 0.3:
			bend = (f.x * side * 1.3 + Vector3.DOWN * 0.2).normalized()
		if s == 0 and p.get("gnawed", false) and not has:
			# His right arm, thrown out, picked to the bone.
			k.picked(from, Knife.joint(from, to, 0.86, 0.86, bend), to, 0.24, 0.06, Vector3.UP)
			continue
		var elbow := k.limb(k.dark, from, to, Vector2(0.86, 0.86), bend, [0.26, 0.19, 0.15, 0.20, 0.18], INK, 7)
		var wy := (to - elbow).normalized()
		var lift := (Vector3.UP - wy * wy.y).normalized()
		for i in 3:
			var a := TAU * (i + 0.4 * (i % 2)) / 3.0
			var o := wy.cross(lift) * cos(a) + lift * sin(a)
			var root := to - wy * 0.08 + o * 0.16
			var across := o.cross(wy) * 0.10
			k.dark.tri(root - across, root + across, root + wy * [0.22, 0.12, 0.28][i] + o * 0.10 + Vector3.DOWN * 0.08, INK, to)
		if has and (s == 0 or p.has("off")):
			var fingers := way.cross(wy)
			k.hand(k.pale, to - fingers.normalized() * 0.08 + wy * 0.06, fingers if fingers.length_squared() > 0.1 else Vector3.RIGHT, wy, 0.52, 1.0, LINEN, 0.05, side)
		elif s == 1 and p.get("whistle", false):
			k.hand(k.pale, to, Vector3(-0.2, 0.75, -0.4), lift, 0.58, 0.95, LINEN, 0.5, side)
		else:
			k.hand(k.pale, to, wy, lift, 0.60, 0.95 if p.get("cord", false) else float(p.get("open", 0.5)), LINEN, 0.5, side)
	if p.get("cord", false):
		# The dog's cord, wound once round his fist.
		k.dark.tube([left + Vector3(0.02, -0.02, 0.06), left + Vector3(0.06, -0.32, 0.12), left + Vector3(0.10, -0.22, 0.40)], [0.045, 0.04, 0.035], INK, 5)
	if has:
		_pole(k, right, way, p)
	elif p.has("dropped"):
		var at: Vector3 = p.dropped
		_pole(k, at + Vector3(0.12, 0.0, -0.30), Vector3(-0.40, 0.02, 0.92).normalized(), p)
	if p.has("loose"):
		var far: float = p.loose
		var at := Vector3(-0.3 - far * 0.6, 0.22, 1.7 + far * 1.1)
		var out := Vector3(-0.3, 0.0, 0.95).normalized()
		k.rat(k.dark, at, out, 0.30)
		k.dark.tube([at - out * 0.20, at - out * 0.42 + Vector3.UP * 0.06, at - out * 0.70], [0.16, 0.19, 0.12], INK, 7)
		k.tail(k.pale, at - out * 0.72, (-out + Vector3(0.3, 0, 0)).normalized(), 0.75, 0.5, LINEN, 0.045, 0.1)


## The short pole, two bands of the enemy's ink where it strikes, and at the end
## of it his one rat, hung by the tail.
static func _pole(k: Knife, grip: Vector3, way: Vector3, p: Dictionary) -> void:
	var back: float = p.get("grip", 0.42)
	var butt := grip - way * back
	var tip := grip + way * (1.70 - back)
	if p.has("dropped"):
		butt.y = maxf(butt.y, 0.08)
		tip.y = maxf(tip.y, 0.08)
	k.dark.tube([butt, butt.lerp(tip, 0.5) + Vector3(0.02, 0.02, 0.0), tip], [0.065, 0.075, 0.06], INK, 6)
	for u: float in [0.80, 0.88]:
		k.pale.tube([butt.lerp(tip, u), butt.lerp(tip, u + 0.03)], [0.10, 0.10], TRIM, 6)
	if p.has("loose"):
		return
	var side := way.cross(Vector3.UP)
	side = side.normalized() if side.length_squared() > 0.05 else Vector3.RIGHT
	var ahead := (way * Vector3(1, 0, 1)).normalized() if absf(way.y) < 0.95 else Vector3.BACK
	var sw: Vector2 = p.get("swing", Vector2(0, 0))
	var hang := (Vector3.DOWN + side * sw.x + ahead * sw.y).normalized()
	if p.has("hang"):
		hang = (p.hang as Vector3).normalized()
	if p.get("fling", false):
		hang = (way * 0.8 + Vector3.UP * 0.2).normalized()
	var knot := tip + hang * 0.16
	k.dark.tube([tip, knot], [0.03, 0.03], INK, 4)
	var rump := knot + hang * 0.42
	k.whip(k.pale, [knot, knot.lerp(rump, 0.5) + side * 0.04, rump], 0.03, 0.06, LINEN, 4)
	var head := rump + hang * 0.52
	k.dark.tube([rump, rump.lerp(head, 0.35), rump.lerp(head, 0.75), head], [0.10, 0.20, 0.18, 0.12], INK, 7)
	k.rat(k.dark, head + hang * 0.10, hang, 0.28)
	# Kicking.
	var across := hang.cross(side).normalized()
	for c: Array in [[0.25, 1.0], [0.25, -1.0], [0.70, 1.0], [0.70, -1.0]]:
		var at := rump.lerp(head, c[0])
		k.dark.tube([at, at + side * float(c[1]) * 0.20 + across * 0.08 - hang * 0.10], [0.05, 0.02], INK, 4)

## Your rats on him while he is down, and flung off as he rises (`gnawers`: 0
## hanging on, 1 flung clear). Cut larger than his master's: he is drawn at 0.8.
static func _gnawers(k: Knife, h: Knife.Hide, far: float) -> void:
	var i := 0
	for c: Array in RATS:
		var out := h.out(c[0], c[1])
		var at := h.at(c[0], c[1], 0.12) + out * far * (1.2 + 0.45 * (i % 3)) + Vector3.UP * far * (0.6 + 0.4 * (i % 2))
		var head := (out * (0.3 + far) + Vector3.UP * (0.9 - far * 0.6)).normalized()
		k.rat(k.dark, at, head, float(c[2]))
		k.tail(k.pale, at - head * float(c[2]) * 0.8, -head, 0.75, 0.5 if i % 2 == 1 else -0.4, LINEN, 0.05, 0.3)
		i += 1
