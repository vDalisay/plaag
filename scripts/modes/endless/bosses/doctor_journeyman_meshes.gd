extends RefCounted
## The Plague Doctor's Journeyman: a coat to the knee, not yet to the ground, so
## he walks on his own two legs; a short hood; a leather half-mask with no beak in
## it yet; a short cane for a staff; and his vials in a satchel slung across his
## chest. Right is -X. Vectors are metres from his feet, +Z ahead. The director
## draws him at 0.8 of his master (vigilance_director.gd); his drawings fall on
## his master's beats (doctor_meshes.gd).

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const TRIM := Knife.TRIM
const RIM := 0.115
## His master's strokes, drawn again: none is cut again for a quarter.
const AIMED := {"cast": false, "cast1": false, "lance": false, "lance1": false}
const SHOWN := ["fume0", "walk0", "cast", "walk2", "fall3", "aloft", "bow1", "lance"]

## bend: waist, chest, shoulder, neck. hem: how wide the coat stands. step: his
## feet. right and left: his hands. cane: the way it runs up from its foot in the
## left hand. nod: degrees the mask looks down; look: degrees to his right. vial:
## one in the right hand; blade: the lancet's way. dropped: where the cane lies.
## Where your rats hang on him in the shrug: [along him, round him, size].
const RATS := [[3.4, 0.7, 0.48], [4.6, -1.3, 0.42], [5.1, 2.5, 0.50], [2.4, -2.3, 0.44]]
const POSES := {
	"walk0": {"bend": [8, 18, 34, 56], "twist": -8, "hem": 0.80, "step": 0.40, "right": Vector3(-0.66, 1.62, 0.70), "left": Vector3(0.70, 1.55, 0.85), "cane": Vector3(0.10, 1.0, 0.40), "nod": 30},
	"walk1": {"bend": [10, 20, 36, 58], "twist": -3, "hem": 0.76, "step": 0.08, "bob": 0.08, "right": Vector3(-0.66, 1.70, 0.40), "left": Vector3(0.70, 1.62, 0.70), "cane": Vector3(0.10, 1.0, 0.12), "nod": 26, "look": -16},
	"walk2": {"bend": [8, 18, 34, 56], "twist": 8, "hem": 0.80, "step": -0.40, "right": Vector3(-0.64, 1.66, 0.05), "left": Vector3(0.70, 1.60, 0.50), "cane": Vector3(0.12, 1.0, -0.15), "nod": 32},
	"walk3": {"bend": [10, 20, 36, 58], "twist": 3, "hem": 0.76, "step": -0.08, "bob": 0.08, "right": Vector3(-0.66, 1.70, 0.40), "left": Vector3(0.70, 1.62, 0.70), "cane": Vector3(0.10, 1.0, 0.16), "nod": 28, "look": -8},
	# Shut up behind his satchel, the cane held close.
	"hunch": {"bend": [-2, 4, 18, 40], "hem": 0.70, "step": 0.1, "right": Vector3(-0.32, 2.15, 0.70), "left": Vector3(0.42, 1.95, 0.80), "cane": Vector3(0.0, 1.0, 0.05), "nod": 46},
	# A vial up in one hand, the cane in the other, and what is in it let out.
	"fume0": {"bend": [-8, -10, -2, 10], "hem": 0.86, "step": 0.3, "wide": 0.12, "right": Vector3(-1.45, 2.90, 0.30), "left": Vector3(1.40, 2.65, 0.40), "cane": Vector3(0.55, 1.0, 0.10), "vial": true, "nod": -4, "look": -20},
	"fume1": {"bend": [-12, -14, -6, 6], "hem": 0.86, "step": 0.3, "wide": 0.12, "right": Vector3(-1.55, 2.65, 0.20), "left": Vector3(1.48, 2.85, 0.30), "cane": Vector3(0.62, 1.0, 0.0), "vial": true, "nod": -12, "look": -10},
	# The vial: out of the satchel, up behind his head, and thrown.
	"vial": {"bend": [10, 24, 38, 54], "twist": -30, "hem": 0.80, "step": 0.2, "right": Vector3(-0.85, 1.95, 0.65), "left": Vector3(0.70, 1.62, 0.80), "cane": Vector3(0.15, 1.0, 0.2), "vial": true, "nod": 44},
	"aloft": {"bend": [-16, -22, -12, 6], "twist": -38, "hem": 0.80, "step": -0.35, "right": Vector3(-1.30, 3.30, -0.40), "left": Vector3(1.10, 2.05, 1.30), "cane": Vector3(0.25, 0.30, 1.0), "vial": true, "nod": 0, "look": -26},
	"cast": {"bend": [24, 44, 62, 74], "twist": 42, "hem": 0.84, "step": 0.55, "right": Vector3(0.30, 1.80, 2.10), "left": Vector3(1.35, 2.00, -0.90), "cane": Vector3(0.3, 1.0, -0.5), "open": 0.9, "nod": 50},
	"cast1": {"bend": [30, 52, 70, 80], "twist": 54, "hem": 0.84, "step": 0.55, "right": Vector3(1.00, 1.20, 1.70), "left": Vector3(1.40, 2.30, -0.90), "cane": Vector3(0.3, 1.0, -0.45), "open": 0.7, "nod": 56},
	# The lancet, short as his reach is.
	"draw": {"bend": [-8, -6, 8, 28], "twist": -26, "hem": 0.80, "step": 0.1, "right": Vector3(-0.80, 2.75, -0.35), "left": Vector3(0.75, 1.75, 0.95), "cane": Vector3(0.05, 1.0, 0.25), "blade": Vector3(-0.35, 0.9, 0.2), "nod": 24, "look": -22},
	"lance": {"bend": [30, 50, 68, 76], "twist": 22, "hem": 0.84, "step": 0.6, "right": Vector3(-0.30, 1.75, 2.30), "left": Vector3(1.40, 2.60, -0.50), "cane": Vector3(0.35, 1.0, -0.4), "blade": Vector3(0.05, -0.28, 1.0), "nod": 44},
	"lance1": {"bend": [22, 40, 58, 70], "twist": 12, "hem": 0.84, "step": 0.55, "right": Vector3(-0.45, 1.95, 2.00), "left": Vector3(1.35, 2.85, -0.40), "cane": Vector3(0.3, 1.0, -0.3), "blade": Vector3(0.10, 0.05, 1.0), "nod": 36},
	# His bow, as he was shown it.
	"bow0": {"bend": [26, 44, 62, 80], "hem": 0.78, "step": 0.2, "right": Vector3(-1.55, 1.90, -0.80), "left": Vector3(0.80, 1.30, 1.25), "cane": Vector3(0.05, 1.0, 0.25), "nod": 60},
	"bow1": {"bend": [52, 78, 94, 104], "hem": 0.80, "sink": 0.2, "step": 0.3, "right": Vector3(-1.85, 2.10, -0.90), "left": Vector3(0.90, 0.75, 1.60), "cane": Vector3(0.1, 1.0, -0.3), "nod": 92},
	"bow2": {"bend": [58, 86, 102, 110], "hem": 0.80, "sink": 0.28, "step": 0.3, "right": Vector3(-1.95, 1.90, -0.80), "left": Vector3(1.00, 0.62, 1.60), "cane": Vector3(0.1, 1.0, -0.36), "nod": 98},
	# The shrug: down on his knees, his arms over his mask against your rats, and
	# up again, the coat flung open and the cane swept round, the rats thrown off.
	"shrug0": {"bend": [30, 48, 70, 92], "kneel": true, "hem": 0.98, "sink": 0.02, "right": Vector3(-0.70, 2.00, 1.05), "left": Vector3(0.75, 2.05, 0.95), "open": 0.8, "nod": 70, "dropped": Vector3(1.5, 0.08, 0.4), "gnawers": 0.12},
	"shrug1": {"bend": [-12, -18, -12, 4], "twist": 22, "hem": 1.0, "step": 0.42, "wide": 0.22, "bob": 0.1, "right": Vector3(-1.85, 2.85, 0.30), "left": Vector3(1.75, 2.95, 0.20), "cane": Vector3(0.95, 0.30, 0.10), "open": 1.0, "nod": -24, "look": 12, "gnawers": 1.0},
	"flinch": {"bend": [-14, -24, -24, -12], "twist": 22, "hem": 0.90, "step": -0.4, "right": Vector3(-1.40, 2.70, 0.50), "left": Vector3(1.50, 2.60, 0.40), "cane": Vector3(0.6, 1.0, -0.2), "open": 0.9, "nod": -22, "look": 14},
	# Beaten: down on his knees, then on his back, and the mask comes off him.
	"fall0": {"bend": [-18, -30, -34, -30], "twist": 14, "hem": 0.90, "step": -0.3, "right": Vector3(-1.75, 3.30, -0.40), "left": Vector3(1.85, 3.40, -0.30), "open": 1.0, "nod": -50, "dropped": Vector3(1.6, 1.4, -0.6)},
	"fall1": {"bend": [16, 30, 52, 74], "kneel": true, "hem": 0.95, "right": Vector3(-0.90, 0.30, 1.30), "left": Vector3(0.90, 0.30, 1.20), "open": 0.8, "nod": 76, "dropped": Vector3(1.5, 0.08, 0.4), "spill": 0.2},
	# Spent, as his master: down on his knees, his breath going in and out.
	"spent": {"bend": [24, 40, 62, 86], "kneel": true, "hem": 0.98, "sink": 0.04, "right": Vector3(-0.95, 0.30, 1.25), "left": Vector3(0.85, 0.30, 1.30), "open": 0.6, "nod": 88, "dropped": Vector3(1.5, 0.08, 0.4), "spill": 0.2},
	"fall2": {"bend": [-84, -88, -86, -84], "kneel": true, "sink": 0.30, "hem": 1.0, "right": Vector3(-1.50, 0.20, 0.10), "left": Vector3(1.55, 0.22, -0.10), "open": 1.0, "nod": -80, "dropped": Vector3(1.5, 0.08, 0.4), "spill": 0.7},
	"fall3": {"bend": [-86, -90, -88, -86], "kneel": true, "sink": 0.34, "hem": 1.0, "right": Vector3(-1.50, 0.18, 0.10), "left": Vector3(1.55, 0.18, -0.10), "open": 0.6, "nod": -84, "dropped": Vector3(1.5, 0.08, 0.4), "spill": 1.0, "shed": true},
	# Half eaten on his feast (feast.gd): on his back as he fell, opened.
	"half_eaten": {"remains": "fall3"},
}


## His master's beats (doctor_meshes.gd), each to the drawing of his own that
## stands for it. He has no Ward, so never wards nor is spent; those are drawn
## anyway, for safety.
static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]
		"entrance":
			if t < 0.18:
				return ["hunch", 0.0, 0.5]
			if t < 0.48:
				return ["fume0" if beat % 6 < 3 else "fume1", 0.0, 0.4]
			return ["bow0" if t < 0.56 else "bow1" if t < 0.86 else "walk1", 0.0, 0.4]
		"flask", "dose":
			return ["vial" if t < 0.16 else "aloft" if t < 0.38 else "cast" if t < 0.52 else "cast1" if t < 0.85 else "walk1", 0.0, 1.0]
		"vapour":
			# Hunched over it long, then the fumes let out, and all of them at the last.
			return ["hunch" if t < 0.55 else "fume0" if t < 0.88 else "fume1", 0.0, 0.5]
		"vapour_rest":
			return ["fume1" if t < 0.15 else "bow0" if t < 0.3 or t > 0.88 else "bow1" if beat % 10 < 5 else "bow2", 0.0, 0.5]
		"bleed":
			# Drawn, the cut, the drain held, and up again.
			return ["draw" if t < 0.2 or t > 0.9 else "lance" if t < 0.34 else "lance1", 0.0, 1.0]
		"bow", "flask_rest", "bleed_rest", "dose_rest":
			return ["bow0" if t < 0.12 or t > 0.88 else "bow1" if beat % 10 < 5 else "bow2", 0.0, 0.5]
		"shrug":
			return ["shrug0" if t < 0.45 else "shrug1" if t < 0.8 else "walk1", 0.0, 0.35]
		"rage":
			return ["hunch" if t < 0.2 else "fume0" if beat % 4 < 2 else "fume1", 0.0, 0.5]
		"taunt":
			return ["draw" if t < 0.25 else "fume0" if t < 0.55 else "bow0" if t < 0.65 else "bow1", 0.0, 0.5]
		"ward":
			return ["hunch", 0.0, 0.4]
		"exhausted":
			return ["fall1" if posmod(beat / 6, 2) == 0 else "spent", 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.22 else "fall1" if t < 0.40 else "fall2" if t < 0.62 else "fall3", 0.0, 0.4]
		"half_eaten":
			return ["half_eaten", 0.0, 0.4]
	return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]


## Where the Colony bit him, on the hide of his front as he lies: [u, a, half along,
## half round, depth] (knife.gd gnaw). The first opens his chest under the strap.
const BITES := [[2.6, -0.2, 0.7, 0.85, 0.42], [1.9, 1.0, 0.35, 0.45, 0.55], [3.4, -1.2, 0.35, 0.45, 0.55]]


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	# What is left of him: the drawing he fell in, eaten.
	if p.has("remains"):
		p = (POSES[p.remains] as Dictionary).merged({"gnawed": true}, true)
	var gnawed: bool = p.get("gnawed", false)
	var k := Knife.new()
	var kneel: bool = p.get("kneel", false)
	var hip := Vector3(0, (0.62 if kneel else 1.25) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), 0.0)
	var pts: Array = Knife.spine(hip, [0.60, 0.56, 0.34, 0.20], p.bend)
	var hem: float = p.hem
	var waist := lerpf(hem, 0.55, 0.66)
	var foot := hip + Vector3(0, -minf(0.48 if kneel else 0.70, hip.y - 0.06), -0.05)
	var h := Knife.Hide.new([foot, foot.lerp(hip, 0.5) + Vector3(0, 0, -0.03)] + pts,
		[Vector2(hem * 1.05, hem), Vector2(lerpf(hem, waist, 0.55), lerpf(hem, waist, 0.6)), Vector2(waist, waist * 0.9), Vector2(0.56, 0.48), Vector2(0.76, 0.56), Vector2(0.50, 0.40), Vector2(0.24, 0.22)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float:
			var low := clampf(1.0 - u / 2.2, 0.0, 1.0)
			return 1.0 + low * (0.09 * cos(a * 6.0 + 0.4) + 0.05 * cos(a * 4.0 + 1.3 + u)))
	if gnawed:
		k.gnaw(h, BITES)
	k.skin(k.dark, h, 18 if not gnawed else 22, INK)
	k.rags(k.dark, h, 0.06, [[0.4, 0.22, 0.16], [1.2, 0.2, 0.30], [2.0, 0.22, 0.20], [2.9, 0.22, 0.34], [3.7, 0.2, 0.18], [4.5, 0.22, 0.30], [5.4, 0.2, 0.22]], INK, 0.7, Vector3(0, -0.05, 0))
	# The wax, two knives of it, not yet worn to a shine.
	for c: Array in [[3.3, 0.95, 0.5, 1.15, 0.11], [2.4, 5.5, 0.6, 5.3, 0.085]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	if gnawed:
		k.wounds(h, BITES, 3, 0.05)
	# A short cape over his shoulders.
	k.rags(k.dark, h, 4.7, [[0.7, 0.34, 0.40], [1.5, 0.36, 0.60], [2.4, 0.38, 0.75], [3.4, 0.38, 0.80], [4.3, 0.36, 0.62], [5.3, 0.34, 0.42]], INK, 0.45)
	_satchel(k, h, p)
	_legs(k, p, hip, kneel)
	_head(k, h, pts, p)
	_arms(k, h, p)
	if p.has("gnawers"):
		_gnawers(k, h, float(p.gnawers))
	return k


## The strap of his satchel across his chest, three vials in it, and the bag on
## his hip; the clasp of the guild at his throat.
static func _satchel(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	k.marks.gem(h.at(5.35, -0.35, 0.12), (h.out(5.35, -0.35) + Vector3.UP * 0.3).normalized(), 0.12, TRIM)
	var strap := []
	for i in 7:
		var t := i / 6.0
		strap.append(h.at(lerpf(4.65, 2.15, t), lerpf(-1.15, 1.35, t), 0.06))
	k.pale.tube(strap, Knife.taper(0.06, 0.06, 7), LINEN, 4)
	var ax := h.turn(3.4).y
	for c: Array in [[0.30, 0.95], [0.48, 1.0], [0.66, 0.85]]:
		var t: float = c[0]
		var at: Vector3 = h.at(lerpf(4.65, 2.15, t), lerpf(-1.15, 1.35, t), 0.14)
		_vial(k, at + ax * 0.04, ax, float(c[1]), false)
	k.sliver(h.at(3.7, -0.1, 0.24) + ax * 0.02, h.at(3.7, -0.1, 0.24) + ax * 0.20, 0.05, h.out(3.7, -0.1))
	var spill: float = p.get("spill", 0.0)
	if spill > 0.0:
		# His vials, out in the dirt.
		for c: Array in [[1.25, 0.9, 0.3], [1.0, 1.35, 1.9], [0.55, 1.15, 3.6]]:
			var at := Vector3(float(c[0]) * (0.6 + spill), 0.07, float(c[1]) * (0.5 + spill * 0.5))
			_vial(k, at, Vector3(cos(c[2]), 0.0, sin(c[2])), 0.95, false)
		return
	var out := h.out(2.15, 1.45)
	var b := Knife.set_to(h.at(2.15, 1.45, 0.14), h.turn(2.15).y, out).basis
	var mid := h.at(2.15, 1.45, 0.14) + out * 0.06
	k.dark.box(mid, Vector3(0.16, 0.34, 0.42), b, INK)
	k.sliver(mid + b.y * 0.16 + b.x * 0.10 - b.z * 0.16, mid + b.y * 0.13 + b.x * 0.10 + b.z * 0.18, 0.06, b.x)


## A small bottle of glass, its cork in the enemy's ink when it is to be thrown.
static func _vial(k: Knife, at: Vector3, ax: Vector3, size: float, thrown: bool) -> void:
	k.pale.tube([at - ax * 0.12 * size, at - ax * 0.03 * size, at + ax * 0.10 * size, at + ax * 0.16 * size], [0.075 * size, 0.085 * size, 0.05 * size, 0.035 * size], LINEN, 6)
	k.pale.tube([at + ax * 0.15 * size, at + ax * 0.24 * size], [0.045 * size, 0.04 * size], TRIM if thrown else Knife.WOOD, 5)


static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool) -> void:
	var step: float = p.get("step", 0.1)
	var wide: float = p.get("wide", 0.0)
	for s: float in [-1.0, 1.0]:
		var top := hip + Vector3(s * 0.22, -0.18, 0.0)
		if kneel:
			var knee := Vector3(s * 0.42, 0.22, hip.z + 0.48)
			k.dark.tube([top, knee, knee + Vector3(0, -0.05, -0.26), Vector3(s * 0.44, 0.12, hip.z - 0.58)], [0.20, 0.17, 0.15, 0.10], INK, 7)
			continue
		var foot := Vector3(s * (0.30 + wide), 0.10, step * s * 0.9)
		var knee := Knife.joint(top, foot, 0.62, 0.62, Vector3(s * 0.3, 0, 1))
		k.dark.tube([top, knee, knee.lerp(foot, 0.5), foot], [0.20, 0.16, 0.15, 0.12], INK, 7)
		# Pointed shoes, too thin for the street.
		k.dark.tube([foot + Vector3(0, 0.0, -0.14), foot + Vector3(0, 0.02, 0.06), foot + Vector3(s * 0.04, 0.0, 0.30), foot + Vector3(s * 0.05, 0.05, 0.42)], [0.12, 0.14, 0.10, 0.02], INK, 6)


## The hood, short in the point, and in its mouth the half-mask: leather over the
## brow and the nose, two glasses in it, a stub where the beak will be.
static func _head(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> void:
	var f := h.turn(5.8)
	var neck: Vector3 = pts[-1]
	var flat := Vector3(f.z.x, 0.0, f.z.z)
	if flat.length_squared() < 0.05:
		flat = Vector3(f.y.x, 0.0, f.y.z) * signf(f.y.z + 0.01)
	flat = flat.normalized().rotated(Vector3.UP, deg_to_rad(float(p.get("look", -20.0))))
	var left := Vector3.UP.cross(flat)
	var tip := deg_to_rad(float(p.get("nod", 30.0)))
	var face := flat * cos(tip) - Vector3.UP * sin(tip)
	var up := left.cross(face) * -1.0
	var mid := neck + Vector3.UP * 0.13 + flat * 0.08
	if p.get("shed", false):
		_hood(k, mid, face, up, left, false)
		var m := Vector3(-1.05, 0.10, 1.35)
		_mask(k, m, Vector3(0.25, 0.9, 0.35).normalized(), Vector3(0.6, 0.1, -0.8).normalized())
		return
	_hood(k, mid, face, up, left, true)


static func _hood(k: Knife, mid: Vector3, face: Vector3, up: Vector3, left: Vector3, masked: bool) -> void:
	var cowl := Knife.Hide.new([mid - face * 0.36 - up * 0.03, mid - face * 0.10 + up * 0.02, mid + face * 0.16 + up * 0.03, mid + face * 0.27 + up * 0.02],
		[Vector2(0.36, 0.33), Vector2(0.48, 0.45), Vector2(0.44, 0.41), Vector2(0.37, 0.34)], 0.0, 2,
		func(u: float, a: float) -> float: return 1.0 + 0.05 * cos(a * 3.0 + 0.9 + u) + 0.03 * cos(a * 5.0), up)
	k.skin(k.dark, cowl, 12, INK)
	# Its point, not yet long enough to throw back.
	k.dark.tube([mid + up * 0.16 - face * 0.12, mid + up * 0.30 - face * 0.30 + left * 0.05, mid + up * 0.28 - face * 0.46 + left * 0.16, mid + up * 0.12 - face * 0.52 + left * 0.28],
		[0.34, 0.22, 0.12, 0.03], INK, 8)
	var hole := mid + face * 0.29
	# The hem of its mouth, lit above, once.
	var was: Array[Vector3] = []
	for i in 5:
		var a := lerpf(-0.55, 0.80, i / 4.0)
		var r := 0.37 + (0.02 if i % 2 else 0.0)
		var w := 0.085 * Knife.BOLD * sin(PI * pow(i / 4.0, 0.7))
		var ring := left * sin(a) * 0.95 + up * cos(a) * 0.92
		var now: Array[Vector3] = [hole + ring * r + face * 0.03, hole + ring * (r - w) + face * 0.03]
		if was:
			k.marks.quad(was[0], now[0], now[1], was[1], BONE, hole - face)
		was = now
	k.dark.gem(hole - face * 0.08 - up * 0.03, face, 0.27, INK)
	if masked:
		_mask(k, hole + face * 0.02 + up * 0.06, face, up)


## The half-mask: two glasses, and under them the stub, his master's beak not yet
## grown, with his master's one broad knife of light down its ridge.
static func _mask(k: Knife, at: Vector3, face: Vector3, up: Vector3) -> void:
	up = (up - face * up.dot(face)).normalized()
	var left := up.cross(face)
	k.dark.tube([at - face * 0.05, at + face * 0.08], [0.21, 0.18], INK, 9)
	k.slits(at + face * 0.10 + up * 0.05, (face + up * 0.5).normalized(), left, 0.10, 0.15, BONE, 0.12)
	var stub := Knife.Hide.new([at + face * 0.04 - up * 0.04, at + face * 0.16 - up * 0.08, at + face * 0.28 - up * 0.15, at + face * 0.36 - up * 0.23],
		[Vector2(0.105, 0.10), Vector2(0.085, 0.08), Vector2(0.05, 0.05), Vector2(0.014, 0.014)], 0.0, 3, Callable(), up)
	k.skin(k.dark, stub, 8, INK)
	k.crest(stub, 0.15, 2.35, 0.20, 0.05, 1.0, BONE)


## The short cane: black wood with a knob for his hand, capped in copper gone to
## the enemy's green as his master's crook is bound, its foot in the dirt.
static func _cane(k: Knife, hand: Vector3, way: Vector3) -> void:
	var d := way.normalized()
	var below := 1.15
	if d.y > 0.3:
		below = clampf(hand.y / d.y, 0.6, 1.9)
	var foot := hand - d * below
	var top := hand + d * 0.10
	k.dark.tube([foot, foot.lerp(top, 0.5) + Vector3(0.02, 0.0, 0.02), top], [0.045, 0.055, 0.055], INK, 6)
	_knob(k, top, d)


## The knob, and its cap.
static func _knob(k: Knife, top: Vector3, d: Vector3) -> void:
	k.dark.tube([top - d * 0.02, top + d * 0.09, top + d * 0.20], [0.085, 0.12, 0.06], INK, 7)
	k.marks.tube([top + d * 0.06, top + d * 0.12, top + d * 0.19, top + d * 0.245], [0.125, 0.13, 0.10, 0.035], TRIM, 7)


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(4.0)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3 = p.right if s == 0 else p.left
		var from := h.at(4.3, side * PI * 0.5, -0.18)
		var bend := (f.x * side + Vector3.DOWN * 0.8 - f.z * 0.4).normalized()
		if s == 0 and p.get("gnawed", false):
			# His right arm, thrown out, picked to the bone.
			k.picked(from, Knife.joint(from, to, 0.95, 0.95, bend), to, 0.24, 0.06, Vector3.UP)
			continue
		var elbow := k.limb(k.dark, from, to, Vector2(0.95, 0.95), bend, [0.26, 0.21, 0.19, 0.24, 0.26], INK, 8)
		var way := (to - elbow).normalized()
		var up := (Vector3.UP - way * way.y)
		up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
		# The cuff of the sleeve, hanging once.
		var across := way.cross(up).normalized()
		var low := to - way * 0.12 - up * 0.14
		k.dark.tri(low - across * 0.16, low + across * 0.14, low + Vector3.DOWN * 0.34 - way * 0.16, INK, to + up * 0.3)
		var holds := (s == 0 and (p.has("vial") or p.has("blade"))) or (s == 1 and p.has("cane"))
		k.hand(k.pale, to + way * 0.10, way, up, 0.60, 0.9 if holds else float(p.get("open", 0.5)), LINEN, 0.25, side)
		if s == 0 and p.has("vial"):
			_vial(k, to + way * 0.40 + Vector3.UP * 0.06, (Vector3.UP + way * 0.3).normalized(), 1.25, true)
		if s == 0 and p.has("blade"):
			var e := (p.blade as Vector3).normalized()
			var grip := to + way * 0.40
			k.dark.tube([grip - e * 0.22, grip + e * 0.18], [0.06, 0.07], INK, 6)
			var broad := e.cross(Vector3.UP).normalized()
			k.plate(k.pale, [Vector2(-0.07, 0.0), Vector2(0.09, 0.0), Vector2(0.13, 0.4), Vector2(0.0, 0.85), Vector2(-0.05, 0.45)], Transform3D(Basis(broad, e, broad.cross(e)), grip + e * 0.16), 0.06, BONE)
			k.sliver(grip + e * 0.40 + broad * 0.10 + Vector3.UP * 0.05, grip + e * 1.0 + Vector3.UP * 0.05, 0.06, Vector3.UP, TRIM)
	if p.has("cane"):
		_cane(k, p.left, p.cane)
	elif p.has("dropped"):
		var at: Vector3 = p.dropped
		if at.y > 0.3:
			# Flung, in the air.
			k.dark.tube([at, at + Vector3(0.5, 0.55, -0.3)], [0.05, 0.05], INK, 6)
			_knob(k, at + Vector3(0.5, 0.55, -0.3), Vector3(0.5, 0.55, -0.3).normalized())
		else:
			k.dark.tube([at, at + Vector3(-0.35, 0.0, 1.05)], [0.05, 0.055], INK, 6)
			_knob(k, at + Vector3(0.0, 0.04, 0.0), Vector3(0.32, 0.04, -0.95).normalized())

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
