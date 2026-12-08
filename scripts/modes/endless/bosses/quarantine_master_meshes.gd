extends RefCounted
## The Quarantine Master: the harbour's officer of health, a big man made bigger by
## his coat, chest out and belly first under a three-cornered hat. He goes on a staff
## of office taller than he is, and at its head flies the yellow flag that shuts a
## quay. Keys at his hip, the harbour's chain across his chest and its padlock for a
## badge. Not hooded, not stooped, not in rags: the one man in the street who is sure
## of himself. Right is -X. Vectors are metres from his feet.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const DARK := Knife.DARK
const RED := Knife.RED
const TRIM := Knife.TRIM
const FLAG := Knife.FLAG
const INK_FAR := Knife.INK_FAR
const RIM := 0.13
## The staff, from its iron foot to its knob: long enough that the flag flies above
## his hat, never across his face when he turns.
const STAFF := 6.5
## Strokes that go where their mark is; none is cut again for each quarter.
const AIMED := {"hurl": false, "after": false}
const SHOWN := ["walk0", "proclaim1", "raise0", "thump", "hurl", "stoop0", "ward1", "spent0"]

## bend: waist, belly, chest, neck, degrees forward (back is less than nothing).
## rf, lf: his ankles' places on the ground. right: the hand on the staff; foot: the
## staff's foot, so that it runs through his fist. left: the other hand, unless it is
## on his hip (akimbo) or on the staff too (both). fly: the way the flag streams;
## wave: where its ripple is; limp: how far it hangs. chin: degrees down; jaw: how
## far he shouts. keys: their swing. swing: the skirts' hem, pushed by his knees.
const POSES := {
	"walk0": {"bend": [-8, -14, -4, 4], "rf": Vector3(-0.40, 0.0, 0.62), "lf": Vector3(0.42, 0.0, -0.48), "right": Vector3(-1.02, 2.80, 0.62), "foot": Vector3(-1.18, 0.0, 0.85), "akimbo": true, "fly": Vector3(-1.0, 0.05, -0.35), "wave": 0.0, "keys": 0.30, "swing": Vector3(0.05, 0.0, 0.18), "chin": -6},
	"walk1": {"bend": [-10, -16, -6, 2], "bob": 0.09, "rf": Vector3(-0.40, 0.0, 0.10), "lf": Vector3(0.40, 0.26, 0.14), "right": Vector3(-1.02, 2.92, 0.42), "foot": Vector3(-1.16, 0.0, 0.40), "akimbo": true, "fly": Vector3(-1.0, 0.0, -0.45), "wave": 0.25, "keys": 0.05, "swing": Vector3(0.0, 0.0, 0.08), "chin": -8},
	"walk2": {"bend": [-8, -14, -4, 4], "rf": Vector3(-0.42, 0.0, -0.48), "lf": Vector3(0.40, 0.0, 0.62), "right": Vector3(-1.04, 2.74, 0.30), "foot": Vector3(-1.16, 0.0, -0.02), "akimbo": true, "fly": Vector3(-1.0, 0.05, -0.40), "wave": 0.5, "keys": -0.30, "swing": Vector3(-0.05, 0.0, 0.18), "chin": -6},
	"walk3": {"bend": [-10, -16, -6, 2], "bob": 0.09, "rf": Vector3(-0.40, 0.26, 0.14), "lf": Vector3(0.40, 0.0, 0.10), "right": Vector3(-1.00, 2.96, 0.52), "foot": Vector3(-1.14, 0.30, 0.55), "akimbo": true, "fly": Vector3(-1.0, 0.0, -0.50), "wave": 0.75, "keys": -0.05, "swing": Vector3(0.0, 0.0, 0.08), "chin": -8},
	# He comes in: the staff struck down, a hand up for the street to stop, and the order read.
	"halt": {"bend": [-8, -12, -4, 2], "rf": Vector3(-0.44, 0.0, 0.30), "lf": Vector3(0.44, 0.0, -0.10), "right": Vector3(-1.00, 3.00, 0.95), "foot": Vector3(-1.10, 0.0, 1.15), "left": Vector3(0.95, 4.25, 1.05), "open": 0.05, "fly": Vector3(-1.0, 0.10, -0.20), "wave": 0.1, "chin": -12, "keys": 0.45},
	"proclaim0": {"bend": [-10, -14, -6, -2], "rf": Vector3(-0.44, 0.0, 0.30), "lf": Vector3(0.44, 0.0, -0.10), "right": Vector3(-1.00, 3.00, 0.95), "foot": Vector3(-1.10, 0.0, 1.15), "left": Vector3(0.70, 4.95, 1.35), "open": 0.15, "jaw": 0.7, "chin": -18, "fly": Vector3(-1.0, 0.15, -0.25), "wave": 0.4, "keys": 0.1},
	"proclaim1": {"bend": [-8, -12, -4, 0], "rf": Vector3(-0.44, 0.0, 0.30), "lf": Vector3(0.44, 0.0, -0.10), "right": Vector3(-1.00, 3.00, 0.95), "foot": Vector3(-1.10, 0.0, 1.15), "left": Vector3(1.75, 4.35, 0.90), "open": 0.3, "jaw": 1.0, "chin": -14, "fly": Vector3(-1.0, 0.10, -0.30), "wave": 0.9, "keys": -0.1},
	# A pen: the staff gathered up in both hands, raised over the crowd with the flag
	# streaming, and driven down on the stone where the pen is to be.
	"gather": {"bend": [6, 10, 12, 10], "sink": 0.12, "rf": Vector3(-0.46, 0.0, 0.25), "lf": Vector3(0.46, 0.0, -0.20), "right": Vector3(-0.75, 2.55, 0.85), "foot": Vector3(-0.85, 0.55, 0.95), "both": true, "fly": Vector3(-1.0, -0.2, -0.3), "limp": 0.45, "wave": 0.2, "chin": 4},
	"raise0": {"bend": [-12, -16, -10, -8], "rf": Vector3(-0.48, 0.0, 0.20), "lf": Vector3(0.48, 0.0, -0.15), "right": Vector3(-0.58, 3.70, 0.55), "foot": Vector3(-0.66, 1.50, 0.72), "both": true, "fly": Vector3(-1.0, 0.2, -0.2), "wave": 0.0, "jaw": 0.6, "chin": -22, "keys": 0.2},
	"raise1": {"bend": [-13, -17, -11, -8], "bob": 0.06, "rf": Vector3(-0.48, 0.0, 0.20), "lf": Vector3(0.48, 0.0, -0.15), "right": Vector3(-0.58, 3.78, 0.55), "foot": Vector3(-0.66, 1.58, 0.72), "both": true, "fly": Vector3(-1.0, 0.25, -0.1), "wave": 0.5, "jaw": 1.0, "chin": -24, "keys": -0.2},
	"thump": {"bend": [18, 24, 20, 14], "sink": 0.18, "rf": Vector3(-0.50, 0.0, 0.75), "lf": Vector3(0.50, 0.0, -0.45), "right": Vector3(-0.50, 2.35, 1.25), "foot": Vector3(-0.42, 0.0, 1.85), "both": true, "fly": Vector3(-0.7, 0.3, 0.7), "wave": 0.3, "jaw": 0.5, "keys": 0.6, "swing": Vector3(0.0, 0.0, 0.25)},
	# A boat: a brand from his belt, lit, held back, and thrown.
	"brand": {"bend": [-2, -4, 0, 6], "twist": 10, "rf": Vector3(-0.42, 0.0, 0.40), "lf": Vector3(0.42, 0.0, -0.25), "right": Vector3(-1.00, 2.80, 0.55), "foot": Vector3(-1.15, 0.0, 0.75), "left": Vector3(1.05, 2.45, 0.85), "brand": Vector3(0.25, 1.0, 0.35), "fly": Vector3(-1.0, 0.05, -0.35), "wave": 0.2, "chin": 4, "look": 20},
	"aloft": {"bend": [-10, -14, -6, 0], "twist": 30, "rf": Vector3(-0.46, 0.0, 0.55), "lf": Vector3(0.46, 0.0, -0.45), "right": Vector3(-1.00, 2.85, 0.70), "foot": Vector3(-1.15, 0.0, 0.95), "left": Vector3(1.55, 4.05, -0.85), "brand": Vector3(-0.1, 0.75, 0.9), "fly": Vector3(-1.0, 0.1, -0.3), "wave": 0.6, "jaw": 0.4, "chin": -10},
	"hurl": {"bend": [16, 22, 16, 10], "twist": -28, "rf": Vector3(-0.46, 0.0, -0.40), "lf": Vector3(0.46, 0.0, 0.75), "right": Vector3(-1.05, 2.70, 0.30), "foot": Vector3(-1.20, 0.0, 0.40), "left": Vector3(0.50, 3.00, 2.05), "open": 0.25, "fly": Vector3(-0.9, 0.1, 0.4), "wave": 0.1, "jaw": 0.8, "keys": 0.5, "swing": Vector3(0.08, 0.0, 0.22)},
	"after": {"bend": [22, 28, 20, 14], "twist": -40, "sink": 0.1, "rf": Vector3(-0.46, 0.0, -0.40), "lf": Vector3(0.46, 0.0, 0.75), "right": Vector3(-1.05, 2.60, 0.25), "foot": Vector3(-1.20, 0.0, 0.35), "left": Vector3(-0.35, 1.95, 1.75), "open": 0.35, "fly": Vector3(-0.9, 0.0, 0.5), "wave": 0.4, "jaw": 0.3, "keys": 0.7, "swing": Vector3(0.0, 0.0, 0.25)},
	# Winded: both hands on the staff, the belly hanging, the hat gone over one ear.
	"stoop0": {"bend": [24, 30, 24, 16], "sink": 0.22, "rf": Vector3(-0.50, 0.0, 0.35), "lf": Vector3(0.50, 0.0, -0.10), "right": Vector3(-0.55, 2.45, 1.15), "foot": Vector3(-0.68, 0.0, 1.50), "both": true, "fly": Vector3(-1.0, -0.2, -0.3), "limp": 0.85, "wave": 0.2, "jaw": 0.7, "chin": 12, "tilt": 12, "keys": 0.1},
	"stoop1": {"bend": [27, 33, 27, 20], "sink": 0.26, "rf": Vector3(-0.50, 0.0, 0.35), "lf": Vector3(0.50, 0.0, -0.10), "right": Vector3(-0.55, 2.40, 1.15), "foot": Vector3(-0.68, 0.0, 1.50), "both": true, "fly": Vector3(-1.0, -0.2, -0.3), "limp": 0.9, "wave": 0.4, "jaw": 0.25, "chin": 18, "tilt": 12, "keys": 0.0},
	# Warded: planted, the chest out, the flag standing out from the staff.
	"ward0": {"bend": [-12, -17, -7, 2], "rf": Vector3(-0.46, 0.0, 0.22), "lf": Vector3(0.46, 0.0, -0.10), "right": Vector3(-1.05, 2.95, 0.55), "foot": Vector3(-1.15, 0.0, 0.62), "akimbo": true, "fly": Vector3(-1.0, 0.1, -0.30), "wave": 0.0, "chin": -14},
	"ward1": {"bend": [-13, -18, -8, 1], "bob": 0.03, "rf": Vector3(-0.46, 0.0, 0.22), "lf": Vector3(0.46, 0.0, -0.10), "right": Vector3(-1.05, 2.97, 0.55), "foot": Vector3(-1.15, 0.0, 0.62), "akimbo": true, "fly": Vector3(-1.0, 0.15, -0.20), "wave": 0.5, "chin": -16},
	# Spent: down on the stone with his legs out, the staff fallen, the flag in the dirt.
	"spent0": {"seat": true, "bend": [24, 22, 18, 26], "rf": Vector3(-0.58, 0.0, 1.80), "lf": Vector3(0.62, 0.0, 1.55), "right": Vector3(-0.62, 1.05, 1.05), "left": Vector3(1.25, 0.20, 0.45), "open": 0.3, "foot": Vector3(-2.2, 0.08, 1.9), "lie": Vector3(0.12, 0.0, -1.0), "fly": Vector3(-1.0, 0.0, 0.0), "wave": 0.1, "jaw": 0.6, "chin": 26, "tilt": -10},
	"spent1": {"seat": true, "bend": [28, 26, 22, 30], "rf": Vector3(-0.58, 0.0, 1.80), "lf": Vector3(0.62, 0.0, 1.55), "right": Vector3(-0.62, 1.00, 1.05), "left": Vector3(1.25, 0.20, 0.45), "open": 0.3, "foot": Vector3(-2.2, 0.08, 1.9), "lie": Vector3(0.12, 0.0, -1.0), "fly": Vector3(-1.0, 0.0, 0.0), "wave": 0.1, "jaw": 0.15, "chin": 32, "tilt": -10},
	"flinch": {"bend": [-16, -24, -22, -12], "twist": 16, "rf": Vector3(-0.45, 0.0, 0.40), "lf": Vector3(0.50, 0.0, -0.30), "right": Vector3(-1.40, 3.10, 0.20), "foot": Vector3(-1.95, 0.0, 0.45), "left": Vector3(1.90, 3.70, 0.60), "open": 0.1, "jaw": 0.8, "chin": -20, "hat": Vector3(0.10, 0.32, -0.15), "tilt": -18, "fly": Vector3(-1.0, 0.3, 0.1), "wave": 0.6, "keys": 0.7},
	# He goes over backwards like a felled tree, and his flag comes down on him.
	"fall0": {"bend": [-28, -34, -30, -24], "sink": 0.25, "rf": Vector3(-0.45, 0.30, 0.95), "lf": Vector3(0.50, 0.0, 0.50), "right": Vector3(-1.70, 3.00, -0.60), "foot": Vector3(-2.30, 0.40, 0.90), "left": Vector3(1.90, 3.50, -0.30), "open": 0.0, "jaw": 1.0, "chin": -30, "hat": Vector3(0.0, 0.55, -0.60), "tilt": -40, "fly": Vector3(-1.0, 0.2, 0.2), "limp": 0.3, "wave": 0.3, "keys": 0.9},
	"fall1": {"down": 0.0, "jaw": 0.8},
	"fall2": {"down": 0.6, "jaw": 0.3},
	"fall3": {"down": 1.0, "jaw": 0.0, "drape": true},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]
		"entrance":
			if t < 0.16:
				return ["halt", 0.0, 0.5]
			if t < 0.80:
				return ["proclaim0" if beat % 6 < 3 else "proclaim1", 0.0, 0.4]
			return ["walk1", 0.0, 0.4]
		"mark_pen":
			if t < 0.20:
				return ["gather", 0.0, 0.6]
			if t < 0.72:
				return ["raise0" if beat % 4 < 2 else "raise1", 0.0, 0.6]
			return ["thump", 0.0, 1.0]
		"mark_boat":
			# The brand leaves his hand at 0.35 (quarantine_master.gd flies it from there).
			return ["brand" if t < 0.14 else "aloft" if t < 0.35 else "hurl" if t < 0.56 else "after", 0.0, 1.0]
		"recover":
			return ["stoop%d" % posmod(beat / 5, 2), 0.0, 0.5]
		"ward":
			return ["ward%d" % posmod(beat / 4, 2), 0.0, 0.4]
		"exhausted":
			return ["spent%d" % posmod(beat / 6, 2), 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.20 else "fall1" if t < 0.40 else "fall2" if t < 0.62 else "fall3", 0.0, 0.4]
	return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	if p.has("down"):
		_fallen(k, p)
		return k
	var seat: bool = p.get("seat", false)
	var hip := Vector3(0, (0.80 if seat else 2.05) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), 0.0)
	var pts: Array = Knife.spine(hip, [0.62, 0.66, 0.46, 0.22], p.bend)
	_legs(k, hip, p, seat)
	var waist := hip + Vector3(0, -0.14, 0.02)
	var h := Knife.Hide.new([waist] + pts, [Vector2(0.70, 0.64), Vector2(0.74, 0.70), Vector2(0.84, 0.80), Vector2(0.84, 0.68), Vector2(1.0, 0.62), Vector2(0.34, 0.32)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float:
			# The belly, out before him; and the hang of good cloth.
			var belly := smoothstep(0.6, 1.8, u) * (1.0 - smoothstep(2.0, 3.2, u)) * pow(maxf(0.0, cos(a)), 1.4) * 0.20
			return 1.0 + belly + 0.03 * cos(a * 5.0 + 0.6 + u))
	k.skin(k.dark, h, 22, INK)
	_skirt(k, waist, p, seat)
	# The light on him: down the lit side of the belly, over the near shoulder, and the
	# edge of the coat where it buttons. Nothing even.
	for c: Array in [[2.65, 0.78, 1.10, 0.58, 0.11], [4.15, 0.30, 3.55, 1.45, 0.10], [3.05, -0.16, 0.45, -0.07, 0.055]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	# Behind: the seam down his back, lit over the shoulders and lost in the black.
	k.gouge(h, Vector2(4.2, PI + 0.10), Vector2(2.3, PI + 0.04), 0.075, BONE, 0.0, 0.05)
	k.gouge(h, Vector2(4.05, PI - 0.55), Vector2(3.80, PI - 1.35), 0.065, BONE, 0.0, 0.05)
	# Three buttons strain over the belly, and one is gone.
	for u: float in [2.85, 2.30, 0.95]:
		k.marks.gem(h.at(u, -0.24, 0.05), h.out(u, -0.24), 0.065, BONE)
	_neckcloth(k, h)
	_chain(k, h)
	var swing: float = p.get("keys", 0.0)
	var out := h.out(0.55, 1.30)
	_key_ring(k, h.at(0.55, 1.30, 0.10), out, Vector3.UP.cross(out).normalized(), swing)
	_head(k, pts, h, p)
	var staff := _staff(k, p)
	_arms(k, h, p, staff)
	return k


## Short stout legs in dark stockings, shod in buckled shoes turned out.
static func _legs(k: Knife, hip: Vector3, p: Dictionary, seat: bool) -> void:
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle: Vector3 = (p.rf if s == 0 else p.lf) + Vector3(0, 0.14, 0)
		var from := hip + Vector3(side * 0.36, -0.08, 0.0)
		var bend := Vector3(side * 0.15, 1.0 if seat else 0.0, 1.0)
		var knee := k.limb(k.dark, from, ankle, Vector2(1.02, 0.98), bend, [0.33, 0.30, 0.25, 0.22, 0.15], DARK, 7)
		var shin := (ankle - knee).normalized()
		var front := Vector3.BACK - shin * shin.z
		front = front.normalized() if front.length_squared() > 0.02 else Vector3.UP
		k.sliver(knee.lerp(ankle, 0.12) + front * 0.24, knee.lerp(ankle, 0.72) + front * 0.18, 0.06, front)
		var toe := Vector3(side * 0.28, 0.85 if seat else 0.0, 0.55 if seat else 1.0).normalized()
		var sole := ankle - Vector3(0, 0.10, 0) if not seat else ankle
		k.dark.tube([sole - toe * 0.14, sole + toe * 0.12 + Vector3(0, 0.02, 0), sole + toe * 0.40], [0.15, 0.17, 0.11], INK, 7)
		# The buckle catches the light; nothing else of him below the knee does.
		var over := toe.cross(Vector3.UP if not seat else Vector3.BACK).normalized()
		k.sliver(sole + toe * 0.14 + Vector3(0, 0.15, 0) - over * 0.10, sole + toe * 0.16 + Vector3(0, 0.15, 0) + over * 0.11, 0.07, (Vector3.UP + toe * 0.4).normalized())


static func _skirt_at(waist: Vector3, t: float, a: float, swing: Vector3, seat: bool) -> Vector3:
	var fold := 1.0 + t * (0.07 * cos(a * 6.0 + 0.5) + 0.04 * cos(a * 11.0 + 1.3))
	var rx := lerpf(0.70, 1.50 if seat else 1.18, t) * fold
	var rz := lerpf(0.64, 1.40 if seat else 1.00, t) * fold
	# Longer behind, as a coat of office is.
	var low := 0.05 if seat else 0.86 - 0.26 * (1.0 - cos(a)) * 0.5 + 0.06 * cos(a * 7.0 + 0.8) * cos(a * 3.0)
	return Vector3(waist.x + sin(a) * rx, lerpf(waist.y, low, t), waist.z + cos(a) * rz) + swing * t * t


## The skirts of the coat: open before, falling in a few heavy folds to below his
## knees, longer behind. Both faces of the cloth, and its edges.
static func _skirt(k: Knife, waist: Vector3, p: Dictionary, seat: bool) -> void:
	var swing: Vector3 = p.get("swing", Vector3.ZERO)
	var rows := 5
	var cols := 18
	var gap := 0.42
	var outer := []
	var inner := []
	for r in rows + 1:
		var t := r / float(rows)
		var o_row := []
		var i_row := []
		for c in cols + 1:
			var a := lerpf(gap, TAU - gap, c / float(cols))
			var at := _skirt_at(waist, t, a, swing, seat)
			o_row.append(at)
			i_row.append(at - Vector3(sin(a), 0.0, cos(a)) * 0.07)
		outer.append(o_row)
		inner.append(i_row)
	for r in rows:
		var axis := Vector3(waist.x, lerpf(waist.y, 0.5, (r + 0.5) / rows), waist.z)
		for c in cols:
			k.dark.quad(outer[r][c], outer[r][c + 1], outer[r + 1][c + 1], outer[r + 1][c], INK, axis)
			var mid: Vector3 = (inner[r][c] + inner[r + 1][c + 1]) * 0.5
			k.dark.quad(inner[r][c], inner[r][c + 1], inner[r + 1][c + 1], inner[r + 1][c], INK, mid * 2.0 - axis)
		for c: int in [0, cols]:
			k.dark.quad(outer[r][c], outer[r + 1][c], inner[r + 1][c], inner[r][c], INK, Vector3(waist.x, waist.y, waist.z - 1.0))
	for c in cols:
		var above: Vector3 = (outer[rows][c] + inner[rows][c + 1]) * 0.5 + Vector3.UP
		k.dark.quad(outer[rows][c], outer[rows][c + 1], inner[rows][c + 1], inner[rows][c], INK, above)
	# Knives of light down two folds and the near edge of the opening, all different.
	for c: Array in [[0.96, 0.12, 0.94, 0.11], [5.15, 0.40, 0.82, 0.075], [3.10, 0.05, 0.96, 0.085]]:
		var a: float = c[0]
		var from := _skirt_at(waist, c[1], a, swing, seat)
		var to := _skirt_at(waist, c[2], a + 0.04, swing, seat)
		var face := Vector3(sin(a), 0.35, cos(a)).normalized()
		k.sliver(from + face * 0.04, to + face * 0.04, c[3], face)


## The neckcloth: a fall of linen at his throat, two tiers, the one pale thing on him.
static func _neckcloth(k: Knife, h: Knife.Hide) -> void:
	var face := h.out(4.2, 0.0)
	k.strap(k.pale, [h.at(4.85, 0.0, 0.04), h.at(4.35, 0.02, 0.10), h.at(3.75, 0.04, 0.10), h.at(3.30, 0.02, 0.05)], [0.12, 0.22, 0.25, 0.08], 0.07, face, LINEN)
	k.strap(k.pale, [h.at(4.55, -0.04, 0.16), h.at(4.05, -0.02, 0.18), h.at(3.65, 0.0, 0.15)], [0.10, 0.19, 0.06], 0.06, face, LINEN)


## The harbour's chain of office: heavy links over both shoulders, hanging low and
## off true over the belly, and for its jewel a padlock in the enemy's ink.
static func _chain(k: Knife, h: Knife.Hide) -> void:
	var n := 13
	for i in n:
		var t := (i + 0.5) / float(n)
		var u := 4.35 - 2.05 * pow(sin(PI * clampf(t * 1.08 - 0.04, 0.0, 1.0)), 0.7)
		var a := lerpf(1.25, -1.30, t)
		var link := h.at(u, a, 0.07)
		var t2 := t + 0.02
		var along := (h.at(4.35 - 2.05 * pow(sin(PI * clampf(t2 * 1.08 - 0.04, 0.0, 1.0)), 0.7), lerpf(1.25, -1.30, t2), 0.07) - link).normalized()
		var out := h.out(u, a)
		var across := out.cross(along).normalized()
		var ring := []
		for j in 9:
			var th := TAU * j / 8.0
			ring.append(link + along * cos(th) * 0.16 + (across if i % 2 == 0 else out) * sin(th) * 0.10)
		k.marks.tube(ring, Knife.taper(0.045, 0.045, 9), GREY, 4)
		if i in [2, 3, 7, 10]:
			k.sliver(link + across * 0.06 + out * 0.05 - along * 0.10, link + across * 0.07 + out * 0.05 + along * 0.08, 0.05, out)
	var lock := h.at(1.95, -0.22, 0.20)
	var lock_out := h.out(1.95, -0.22)
	var lock_up := (Vector3.UP - lock_out * lock_out.y).normalized()
	var lock_across := lock_up.cross(lock_out).normalized()
	k.marks.tube([lock + lock_up * 0.12 - lock_across * 0.11, lock + lock_up * 0.33 - lock_across * 0.09, lock + lock_up * 0.37 + lock_across * 0.05, lock + lock_up * 0.12 + lock_across * 0.11], [0.04, 0.045, 0.045, 0.04], GREY, 4)
	k.plate(k.marks, [Vector2(-0.21, -0.19), Vector2(0.19, -0.20), Vector2(0.24, 0.01), Vector2(0.19, 0.16), Vector2(-0.18, 0.17), Vector2(-0.24, 0.03)], Transform3D(Basis(lock_across, lock_up, lock_out), lock), 0.11, TRIM)
	k.sliver(lock + lock_out * 0.08 + lock_up * 0.05 - lock_across * 0.02, lock + lock_out * 0.08 - lock_up * 0.12, 0.05, lock_out, INK)

## A ring of keys, big as a gaoler's, swinging as he goes; five, no two alike.
static func _key_ring(k: Knife, hang: Vector3, out: Vector3, across: Vector3, swing: float) -> void:
	var down := (Vector3.DOWN * cos(swing) + across * sin(swing) + out * 0.15).normalized()
	var centre := hang + down * 0.20
	var ring := []
	for j in 11:
		var th := TAU * j / 10.0
		ring.append(centre + across * cos(th) * 0.20 + down * sin(th) * 0.20)
	k.dark.tube(ring, Knife.taper(0.045, 0.045, 11), GREY, 4)
	for c: Array in [[-0.9, 0.62, 0.11, true], [-0.4, 0.46, 0.09, false], [0.1, 0.72, 0.12, true], [0.5, 0.52, 0.08, false], [0.95, 0.40, 0.10, false]]:
		var th: float = PI * 0.5 + float(c[0]) * 0.55
		var root := centre + across * cos(th) * 0.20 + down * sin(th) * 0.20
		var way := (down + across * float(c[0]) * 0.30).normalized()
		var bow := root + way * (float(c[2]) + 0.02)
		var loop := []
		for j in 7:
			var b := TAU * j / 6.0
			loop.append(bow + across * cos(b) * float(c[2]) + way * sin(b) * float(c[2]))
		k.dark.tube(loop, Knife.taper(0.04, 0.04, 7), GREY, 4)
		var end := bow + way * float(c[1])
		k.dark.tube([bow + way * float(c[2]), end], [0.04, 0.04], GREY, 4)
		k.dark.box(end - way * 0.06 + across * 0.07, Vector3(0.14, 0.12, 0.05), Basis(across, way, out), GREY)
		if c[3]:
			k.sliver(bow + way * 0.12 + out * 0.05, end - way * 0.08 + out * 0.05, 0.045, out)


## A heavy head with no neck to speak of: jowls on the neckcloth, two eyes out of the
## dark under the brim, and when he shouts a mouth.
static func _skull(k: Knife, c: Vector3, face: Vector3, up: Vector3, left: Vector3, jaw: float) -> void:
	var head := Knife.Hide.new([c - up * 0.34 + face * 0.06, c - up * 0.16 + face * 0.05, c + up * 0.10, c + up * 0.26],
		[Vector2(0.30, 0.27), Vector2(0.40, 0.36), Vector2(0.31, 0.30), Vector2(0.16, 0.15)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.12 * (1.0 - smoothstep(0.0, 1.6, u)) * maxf(0.0, cos(a)) - 0.06 * smoothstep(1.5, 3.0, u) * absf(sin(a)), face)
	k.skin(k.dark, head, 14, INK)
	# The jowls, sitting on the neckcloth.
	k.dark.tube([c - up * 0.26 + face * 0.12 - left * 0.30, c - up * 0.36 + face * 0.26 - left * 0.06, c - up * 0.33 + face * 0.25 + left * 0.14, c - up * 0.22 + face * 0.10 + left * 0.30], [0.08, 0.13, 0.12, 0.07], INK, 7)
	k.slits(c + face * 0.34 + up * 0.04, (face + up * 0.25).normalized(), left, 0.10, 0.13, BONE, 0.12)
	if jaw > 0.05:
		var m := c + face * 0.40 - up * 0.10
		var tall := 0.05 + 0.12 * jaw
		k.marks.quad(m - left * 0.10 + face * 0.02, m + left * 0.08 + face * 0.02, m + left * 0.05 - up * tall, m - left * 0.07 - up * tall * 0.9, RED, m - face)


static func _head(k: Knife, pts: Array, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(4.6)
	var neck: Vector3 = pts[-1]
	var flat := Vector3(f.z.x, 0.0, f.z.z)
	if flat.length_squared() < 0.05:
		flat = Vector3.BACK
	flat = flat.normalized().rotated(Vector3.UP, deg_to_rad(float(p.get("look", 0.0))))
	var left := Vector3.UP.cross(flat)
	var chin := deg_to_rad(float(p.get("chin", 0.0)))
	var face := flat * cos(chin) - Vector3.UP * sin(chin)
	var up := face.cross(left)
	var c := neck + up * 0.30 + face * 0.04
	_skull(k, c, face, up, left, float(p.get("jaw", 0.0)))
	# Worn on the back of his head, as a man wears it who is never told no.
	var hat_at: Vector3 = c + up * 0.16 - face * 0.20 + p.get("hat", Vector3.ZERO)
	var hat_up := up.rotated(left, -0.24).rotated(face, deg_to_rad(float(p.get("tilt", 0.0))))
	# A wig of the old fashion: two rolls of linen over each ear, under the brim.
	for s: float in [-1.0, 1.0]:
		for r: Array in [[0.0, 0.115, 0.44], [-0.21, 0.10, 0.43]]:
			var at: Vector3 = c + up * float(r[0]) + left * s * float(r[2])
			k.pale.tube([at + face * 0.12 - left * s * 0.04, at + face * 0.02 + left * s * 0.03, at - face * 0.12 + left * s * 0.02, at - face * 0.22 - left * s * 0.05], [0.04, float(r[1]), float(r[1]), 0.05], LINEN, 7)
	_hat(k, hat_at, hat_up, face)


## The three-cornered hat: its brim cocked up into three walls, a corner over his
## nose and two behind; lace on the two edges that face the street, the crown low.
static func _hat(k: Knife, at: Vector3, up: Vector3, face: Vector3) -> void:
	var ahead := (face - up * face.dot(up)).normalized()
	var hat := Knife.Hide.new([at, at + up * 0.30, at + up * 0.33, at + up * 0.48, at + up * 0.56],
		[0.44, 0.72, 0.40, 0.33, 0.13], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + smoothstep(0.0, 1.0, u) * (1.0 - smoothstep(1.0, 2.0, u)) * (0.46 * cos(a * 3.0) + 0.14 * cos(a * 6.0) - 0.10 * cos(a)), ahead)
	k.skin(k.dark, hat, 30, INK)
	k.gouge(hat, Vector2(1.0, 0.16), Vector2(1.0, 0.92), 0.085, BONE, 0.0, 0.03)
	k.gouge(hat, Vector2(1.0, -0.30), Vector2(1.0, -0.70), 0.065, BONE, 0.0, 0.03)
	k.gouge(hat, Vector2(3.4, 0.9), Vector2(2.7, 1.6), 0.06, BONE, 0.0, 0.02)


## The staff of office: black, straight, shod in iron, a knob at its head and the flag
## under it. Gives back its foot, its head and the way it runs.
static func _staff(k: Knife, p: Dictionary) -> Array:
	var foot: Vector3 = p["foot"]
	var d: Vector3 = ((p["lie"] as Vector3) if "lie" in p else (p["right"] as Vector3) - foot).normalized()
	var top := foot + d * STAFF
	var side := d.cross(Vector3.BACK).normalized()
	if side.length_squared() < 0.5:
		side = Vector3.RIGHT
	var face := side.cross(d).normalized()
	if face.z < 0.0:
		face = -face
	# Thick as a mace: a thinner staff is all rim and reads as a white stick from far off.
	k.dark.tube([foot, foot.lerp(top, 0.5) + side * 0.02, top], [0.105, 0.115, 0.10], INK, 6)
	k.dark.tube([foot - d * 0.02, foot + d * 0.34], [0.115, 0.125], GREY, 6)
	k.dark.tube([top - d * 0.04, top + d * 0.10, top + d * 0.22, top + d * 0.30], [0.12, 0.18, 0.16, 0.04], GREY, 7)
	k.sliver(top + d * 0.06 + face * 0.18 + side * 0.04, top + d * 0.24 + face * 0.15 + side * 0.03, 0.05, face)
	# Its light at one edge only: down the middle it made a white stick over the black coat.
	k.sliver(foot.lerp(top, 0.78) + face * 0.07 + side * 0.08, foot.lerp(top, 0.56) + face * 0.07 + side * 0.08, 0.03, face)
	if not p.get("bare", false):
		_flag(k, top - d * 0.06, d, p.get("fly", Vector3(-1.0, 0.0, -0.3)), float(p.get("wave", 0.0)), float(p.get("limp", 0.0)))
	return [foot, top, d]


## The flag: a sick yellow, the only colour on him, flying from the staff's head; a
## few folds cut into it in ink, its fly torn.
static func _flag(k: Knife, top: Vector3, d: Vector3, fly: Vector3, wave: float, limp: float) -> void:
	var out := (fly - d * fly.dot(d)).normalized()
	var face := out.cross(d).normalized()
	if face.z + face.y * 0.4 < 0.0:
		face = -face
	# Limp, it falls toward the staff.
	var bend := limp * 1.25
	var way := out * cos(bend) - d * sin(bend)
	var hoist := 0.60
	var reach := 0.92
	var cols := 6
	var rows := 2
	var front := []
	var back := []
	for r in rows + 1:
		var y := r / float(rows)
		var f_row := []
		var b_row := []
		for c in cols + 1:
			var x := c / float(cols)
			# Torn at the fly: a bite out of its middle, a tail at its foot.
			var long := reach * (0.86 if c == cols and r == 1 else 1.04 if c == cols and r == 2 else 1.0)
			var at := top - d * (y * hoist * (1.0 - 0.10 * x)) + way * x * long
			at += face * sin(x * 5.0 - wave * TAU + y * 0.7) * 0.12 * x * (1.0 - limp * 0.6)
			f_row.append(at + face * 0.022)
			b_row.append(at - face * 0.022)
		front.append(f_row)
		back.append(b_row)
	for r in rows:
		for c in cols:
			var mid: Vector3 = (front[r][c] + back[r + 1][c + 1]) * 0.5
			k.flag.quad(front[r][c], front[r][c + 1], front[r + 1][c + 1], front[r + 1][c], FLAG, mid - face)
			k.flag.quad(back[r][c], back[r][c + 1], back[r + 1][c + 1], back[r + 1][c], FLAG, mid + face)
	for c in cols:
		for r: int in [0, rows]:
			var mid: Vector3 = (front[r][c] + back[r][c + 1]) * 0.5
			k.flag.quad(front[r][c], front[r][c + 1], back[r][c + 1], back[r][c], FLAG, mid + d * (1.0 if r else -1.0))
	for r in rows:
		var mid: Vector3 = (front[r][cols] + back[r + 1][cols]) * 0.5
		k.flag.quad(front[r][cols], front[r + 1][cols], back[r + 1][cols], back[r][cols], FLAG, mid - way)
	# Its folds, in ink, where the ripple turns away.
	for n: int in [-2, -1, 0, 1, 2]:
		var x := (4.71 + wave * TAU - 0.35 + TAU * n) / 5.0
		if x < 0.18 or x > 0.92:
			continue
		var a := top + way * x * reach + face * (0.05 - 0.12 * x * (1.0 - limp * 0.6))
		k.sliver(a - d * 0.02, a - d * hoist * (0.55 + 0.2 * x) + way * 0.05, 0.03 + 0.012 * x, face, INK, Vector3.ZERO, k.flag)


## His arms: the right on the staff, the left on his hip, up, or on the staff too.
## Broad cuffs turned back, lit along their tops; big hands.
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, staff: Array) -> void:
	var f := h.turn(3.6)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var from := h.at(3.85, side * PI * 0.5, -0.20)
		var to: Vector3 = p.right if s == 0 else p.get("left", Vector3.ZERO)
		var bend := (f.x * side + Vector3.DOWN * 0.7 - f.z * 0.3).normalized()
		var curl := 0.9
		if s == 1 and p.get("both", false):
			# The left above the right on the staff.
			to = (staff[0] as Vector3) + (staff[2] as Vector3) * (((p.right as Vector3) - (staff[0] as Vector3)).length() + 0.62)
		elif s == 1 and p.get("akimbo", false):
			to = h.at(1.0, PI * 0.42, 0.12)
			bend = (f.x + Vector3.UP * 0.2 - f.z * 0.7).normalized()
		elif s == 1:
			curl = float(p.get("open", 0.6))
		var elbow := k.limb(k.dark, from, to, Vector2(1.02, 0.98), bend, [0.31, 0.26, 0.24, 0.29, 0.33], INK, 8)
		var way := (to - elbow).normalized()
		var up := Vector3.UP - way * way.y
		up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
		var lift := Vector3.UP - (elbow - from).normalized() * (elbow - from).normalized().y
		lift = lift.normalized() if lift.length_squared() > 0.02 else Vector3.BACK
		k.sliver(from.lerp(elbow, 0.15) + lift * 0.27, from.lerp(elbow, 0.85) + lift * 0.23, 0.065 if s else 0.055, lift)
		# The cuff, turned back and broad as a bucket.
		k.dark.tube([to - way * 0.46, to - way * 0.40, to - way * 0.06], [0.30, 0.40, 0.37], INK, 9)
		k.sliver(to - way * 0.42 + up * 0.38, to - way * 0.10 + up * 0.36, 0.065, up)
		k.hand(k.dark, to + way * 0.04, way, up, 0.80, curl, INK, 0.3, side)
		if s == 1 and p.has("brand"):
			_brand(k, to + way * 0.30, (p.brand as Vector3).normalized())


## A firebrand: a stick bound in pitch, and the fire on it red with a bone heart.
static func _brand(k: Knife, at: Vector3, d: Vector3) -> void:
	k.dark.tube([at - d * 0.40, at + d * 0.40], [0.06, 0.07], INK, 6)
	k.dark.tube([at + d * 0.34, at + d * 0.48, at + d * 0.62], [0.10, 0.12, 0.08], INK, 7)
	_flame(k, at + d * 0.58, d, 1.0)


## Fire: tongues of red in an ink line, a bone heart, never white.
static func _flame(k: Knife, at: Vector3, up: Vector3, size: float) -> void:
	var face := Vector3(0.0, 0.5, 1.0) - up * Vector3(0.0, 0.5, 1.0).dot(up)
	face = face.normalized() if face.length_squared() > 0.02 else Vector3.BACK
	var across := up.cross(face).normalized()
	var turn := Basis(across * size, up * size, face * size)
	k.plate(k.pale, [Vector2(-0.22, 0.0), Vector2(-0.05, -0.07), Vector2(0.19, 0.0), Vector2(0.24, 0.24), Vector2(0.11, 0.44), Vector2(0.16, 0.66), Vector2(0.03, 0.52), Vector2(-0.06, 0.82), Vector2(-0.13, 0.46), Vector2(-0.26, 0.30)], Transform3D(turn, at), 0.07, RED, RED)
	k.plate(k.marks, [Vector2(-0.08, 0.05), Vector2(0.08, 0.04), Vector2(0.06, 0.22), Vector2(-0.01, 0.38), Vector2(-0.07, 0.21)], Transform3D(turn, at + face * 0.06 * size), 0.02, BONE, BONE)


## On his back in the street: the belly up, the hat gone, the staff down and its flag
## where it fell; at the last the flag lies over him.
static func _fallen(k: Knife, p: Dictionary) -> void:
	var down: float = p.down
	var flat := 1.0 - 0.22 * down
	var body := Knife.Hide.new([Vector3(-1.50, 0.36, 0.10), Vector3(-1.15, 0.52 * flat, 0.05), Vector3(-0.45, 0.68 * flat, 0.0), Vector3(0.25, 0.84 * flat, -0.02), Vector3(0.95, 0.58 * flat, 0.0)],
		[Vector2(0.30, 0.26), Vector2(0.95, 0.46 * flat), Vector2(0.86, 0.60 * flat), Vector2(0.84, 0.76 * flat), Vector2(0.90, 0.52 * flat)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.04 * cos(a * 5.0 + u), Vector3.UP)
	k.skin(k.dark, body, 20, INK)
	# The skirts spread on the stone under his legs.
	k.plate(k.dark, [Vector2(0.55, -1.05), Vector2(1.30, -1.30), Vector2(1.80, -1.10), Vector2(2.10, -1.35), Vector2(2.25, -0.55), Vector2(1.95, 0.10), Vector2(2.30, 0.70), Vector2(2.05, 1.30), Vector2(1.40, 1.15), Vector2(0.95, 1.40), Vector2(0.55, 1.05)],
		Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(0, 0.07, 0)), 0.10, INK)
	for c: Array in [[1.75, 0.02, 0.58], [1.35, 0.9, 0.48], [0.62, 0.62, -0.42]]:
		k.gouge(body, Vector2(c[0], c[1]), Vector2(c[0] + c[2], c[1] * 1.1), 0.09, BONE, 0.0, 0.05)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle := Vector3(2.35 - 0.12 * s, 0.30, side * 0.50)
		var knee := k.limb(k.dark, Vector3(1.0, 0.45, side * 0.32), ankle, Vector2(0.80, 0.78), Vector3(0, 1, 0), [0.30, 0.28, 0.24, 0.21, 0.15], DARK, 7)
		var toe := Vector3(0.25, 1.0, side * 0.25).normalized()
		k.dark.tube([ankle - toe * 0.12, ankle + toe * 0.14, ankle + toe * 0.38], [0.15, 0.17, 0.11], INK, 7)
		k.sliver(knee + Vector3(0, 0.22, 0), knee.lerp(ankle, 0.7) + Vector3(0, 0.18, 0), 0.06, Vector3.UP)
	# Arms flung wide, hands open.
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var from := Vector3(-1.05, 0.55 * flat, side * 0.80)
		var to := Vector3(-0.95 + 0.6 * s, 0.18, side * 1.95)
		var elbow := k.limb(k.dark, from, to, Vector2(0.85, 0.80), Vector3(0, 1, 0), [0.29, 0.25, 0.23, 0.28, 0.32], INK, 8)
		var way := (to - elbow).normalized()
		k.dark.tube([to - way * 0.42, to - way * 0.36, to - way * 0.04], [0.28, 0.37, 0.34], INK, 9)
		k.sliver(to - way * 0.40 + Vector3(0, 0.34, 0), to - way * 0.10 + Vector3(0, 0.33, 0), 0.06, Vector3.UP)
		k.hand(k.dark, to + way * 0.04, way, Vector3.UP, 0.78, 0.2, INK, 0.45, side)
	# The neckcloth, and the chain still across him.
	k.strap(k.pale, [Vector3(-1.38, 0.66 * flat + 0.10, 0.02), Vector3(-1.0, 0.86 * flat, 0.0), Vector3(-0.62, 0.98 * flat, -0.02)], [0.12, 0.22, 0.10], 0.06, Vector3.UP, LINEN)
	for i in 8:
		var t := (i + 0.5) / 8.0
		var link := body.at(lerpf(0.9, 3.5, t), lerpf(0.85, -0.75, t), 0.06)
		var along := (body.at(lerpf(0.9, 3.5, t + 0.02), lerpf(0.85, -0.75, t + 0.02), 0.06) - link).normalized()
		var out := body.out(lerpf(0.9, 3.5, t), lerpf(0.85, -0.75, t))
		var across := out.cross(along).normalized()
		var ring := []
		for j in 9:
			var th := TAU * j / 8.0
			ring.append(link + along * cos(th) * 0.16 + (across if i % 2 == 0 else out) * sin(th) * 0.10)
		k.marks.tube(ring, Knife.taper(0.045, 0.045, 9), GREY, 4)
	k.plate(k.marks, [Vector2(-0.17, -0.15), Vector2(0.15, -0.16), Vector2(0.19, 0.01), Vector2(0.15, 0.13), Vector2(-0.14, 0.14), Vector2(-0.19, 0.02)], Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(0.62, 0.10, -1.05)), 0.10, TRIM)
	_key_ring(k, Vector3(0.75, 0.10, 1.15), Vector3.UP, Vector3.RIGHT, 1.3)
	# The head, face to the sky, and the hat rolled off.
	var crown := Vector3(-1.85, 0.40, 0.10)
	var face := Vector3(-0.35, 0.94, 0.0).normalized()
	_skull(k, crown, face, face.cross(Vector3.BACK).normalized() * -1.0, Vector3.BACK, float(p.get("jaw", 0.0)))
	_hat(k, Vector3(-2.35, 0.16, 1.05), Vector3(0.55, 0.80, 0.25).normalized(), Vector3(0.6, -0.3, 0.75).normalized())
	if down < 0.3:
		# Still coming down: the staff falls after him.
		_staff(k, {"foot": Vector3(-0.6, 0.0, -1.45), "lie": Vector3(-0.62, 0.48, -0.62), "fly": Vector3(-0.4, -0.2, 1.0), "limp": 0.5, "wave": 0.3})
	elif not p.get("drape", false):
		_staff(k, {"foot": Vector3(2.3, 0.08, -1.30), "lie": Vector3(-1.0, 0.0, -0.08), "fly": Vector3(0.0, 0.0, 1.0), "wave": 0.15})
	else:
		# The flag is off the staff and over him: one yellow, not two.
		_staff(k, {"foot": Vector3(2.6, 0.08, -0.95), "lie": Vector3(-1.0, 0.0, -0.10), "bare": true})
		_shroud(k, body)


## His flag, laid over his face and chest.
static func _shroud(k: Knife, body: Knife.Hide) -> void:
	var rows := 4
	var cols := 5
	var sheet := []
	for r in rows + 1:
		var line := []
		for c in cols + 1:
			var u := lerpf(0.0, 2.2, r / float(rows))
			var a := lerpf(-1.55, 1.55, c / float(cols))
			var at := body.at(u, a, 0.10 + 0.05 * sin(c * 2.1 + r))
			at.y = maxf(at.y, 0.06)
			line.append(at)
		sheet.append(line)
	for r in rows:
		for c in cols:
			k.flag.quad(sheet[r][c], sheet[r][c + 1], sheet[r + 1][c + 1], sheet[r + 1][c], FLAG, body.middle(lerpf(0.0, 2.2, (r + 0.5) / rows)))
	for c: Array in [[0.6, -0.9, 1.9, -0.75, 0.06], [0.3, 0.55, 1.6, 0.8, 0.05]]:
		k.sliver(body.at(c[0], c[1], 0.17), body.at(c[2], c[3], 0.17), c[4], Vector3.UP, INK, Vector3.ZERO, k.flag)
