extends RefCounted
## Her caul: the black birth sac the Plague Ship hurls, swollen with her young,
## and what is left of it on the stones once it has split and they have run out.
## Cut with the Exterminators' knife and the Black Mother's own ropes, young and
## birth (mother_meshes.gd), so that it is plainly hers.
##
## Inks: black in a bone rim; bone for the knife's cuts; red only in the split.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Mother := preload("res://scripts/modes/endless/mother_meshes.gd")
const FLAT := preload("res://shaders/ink/ink_titan_flat.gdshader")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const RIM := 0.07
const EYE := Mother.EYE

## The sac lies along +y and is centred 1.2 up, where the thrown bundle was: from
## the knot where her cord leaves it to the round end packed with her young. It
## bends a little, like a bean.
const SPINE := [Vector3(0.0, 0.12, 0.0), Vector3(0.06, 0.40, 0.02), Vector3(0.10, 0.84, 0.04), Vector3(0.07, 1.32, 0.03),
	Vector3(0.0, 1.78, -0.01), Vector3(-0.09, 2.14, -0.04), Vector3(-0.15, 2.38, -0.06)]
const GIRTH := [Vector2(0.11, 0.10), Vector2(0.34, 0.30), Vector2(0.52, 0.46), Vector2(0.58, 0.50), Vector2(0.54, 0.47), Vector2(0.40, 0.35), Vector2(0.13, 0.12)]
## Where her young press out against the skin: [u, a, swell, ru, ra].
const LUMPS := [[2.05, -0.75, 0.40, 0.50, 0.50], [3.30, 0.95, 0.44, 0.55, 0.55], [4.35, -1.85, 0.36, 0.45, 0.48],
	[2.75, 2.55, 0.32, 0.50, 0.55], [3.95, -3.05, 0.28, 0.46, 0.48], [4.95, 0.35, 0.26, 0.40, 0.48], [1.45, 1.70, 0.24, 0.42, 0.50]]
## The knife's light on the lit front-left, stepping down the turn of the sac and
## round two of the lumps: [u0, a0, u1, a1, width, bend].
const CUTS := [[0.80, -0.95, 2.75, -0.45, 0.090, 0.12], [3.00, -1.05, 3.55, -0.88, 0.048, 0.05], [3.85, -1.35, 5.35, -0.75, 0.074, 0.18],
	[1.60, -1.25, 2.50, -1.45, 0.060, -0.20], [3.85, -2.10, 4.80, -2.35, 0.055, -0.18], [2.85, 0.35, 3.75, 0.95, 0.050, -0.16]]
## The split it will burst along, crooked: (u, a) points, front right.
const SPLIT := [Vector2(1.50, 0.40), Vector2(2.05, 0.22), Vector2(2.55, 0.48), Vector2(3.05, 0.30), Vector2(3.60, 0.55)]


static func _swell(u: float, a: float) -> float:
	var w := 1.0 + 0.06 * sin(a * 3.0 + u * 2.1) + 0.04 * sin(a * 5.0 - u * 1.7 + 1.3)
	for l: Array in LUMPS:
		w += float(l[2]) * Mother._bump(u, a, float(l[0]), float(l[1]), float(l[3]), float(l[4]))
	return w


## The whole caul, flying.
static func whole() -> Knife:
	var k := Knife.new()
	var h := Knife.Hide.new(SPINE, GIRTH, 0.0, 3, func(u: float, a: float) -> float: return _swell(u, a))
	k.skin(k.dark, h, 16, INK)
	for c: Array in CUTS:
		k.gouge(h, Vector2(float(c[0]), float(c[1])), Vector2(float(c[2]), float(c[3])), float(c[4]), BONE, float(c[5]))
	# The split, red, crooked, shut but straining; one of her young is through it
	# head first.
	for i in SPLIT.size() - 1:
		var a: Vector2 = SPLIT[i]
		var b: Vector2 = SPLIT[i + 1]
		var face := h.out((a.x + b.x) * 0.5, (a.y + b.y) * 0.5)
		k.sliver(h.at(a.x, a.y, 0.03), h.at(b.x, b.y, 0.03), 0.060 if i % 2 else 0.078, face, RED)
	var mouth := h.at(2.55, 0.48, -0.02)
	var way := (h.out(2.55, 0.48) + Vector3.UP * 0.35).normalized()
	Mother._young(k, mouth, way, 0.95, false)
	# Tails that will not stay in, out of the round end.
	for t: Array in [[5.60, 1.9, 0.95, 0.35], [5.75, -0.6, 0.75, -0.30], [5.30, 2.9, 0.55, 0.25]]:
		var at := h.at(float(t[0]), float(t[1]), -0.03)
		var out := (h.out(float(t[0]), float(t[1])) + Vector3.UP * 1.1).normalized()
		k.tail(k.dark, at, out, float(t[2]), float(t[3]), INK, 0.065, 0.2)
	# Her cord, torn off at the knot and trailing, with the light along it.
	var knot := h.middle(0.0)
	var cord := [knot + Vector3(0.0, 0.05, 0.0), knot + Vector3(0.12, -0.22, 0.05), knot + Vector3(0.02, -0.58, 0.10),
		knot + Vector3(-0.26, -0.84, 0.06), knot + Vector3(-0.50, -0.80, -0.02), knot + Vector3(-0.62, -0.62, -0.06)]
	var path := Knife.curve(cord, 3)
	var widths := Knife.taper(0.12, 0.014, path.size(), 0.02)
	k.dark.tube(path, widths, INK, 5)
	k.sliver(path[2] + Vector3(-0.05, 0.0, 0.08), path[8] + Vector3(-0.04, 0.03, 0.08), 0.03, EYE, BONE)
	# Frayed where it was bitten through.
	for f: Array in [[Vector3(0.10, 0.06, 0.0), 0.16], [Vector3(-0.08, 0.10, 0.04), 0.12]]:
		var from: Vector3 = path[-1]
		k.dark.tube([from, from + (f[0] as Vector3).normalized() * float(f[1])], [0.022, 0.006], INK, 3)
	return k


## What is left on the stones: a wet black pool with the torn skin peeled back
## round it in flaps of uneven length, one turned over to show its pale inside,
## and the cord lying where it fell.
static func torn() -> Knife:
	var k := Knife.new()
	Mother._pool(k, Vector3(0.0, 0.0, -0.10), 0.62, 0.78, 4.0, 40)
	# [angle, length, width at the root, curl up at the tip]
	var flaps := [[0.35, 0.78, 0.30, 0.10], [1.30, 0.52, 0.26, 0.05], [2.05, 0.95, 0.34, 0.14], [3.30, 0.46, 0.22, 0.04],
		[4.15, 0.70, 0.30, 0.12], [5.35, 0.58, 0.24, 0.07]]
	for i in flaps.size():
		var f: Array = flaps[i]
		var a := float(f[0])
		var out := Vector3(sin(a), 0.0, cos(a) * 0.8).normalized()
		var root := Vector3(0.0, 0.0, -0.10) + Vector3(sin(a) * 0.48, 0.0, cos(a) * 0.62)
		var long := float(f[1])
		var side := out.cross(Vector3.UP)
		var bend := side * 0.12 * long * (1.0 if i % 2 else -1.0)
		var pts := [root + Vector3.UP * 0.10, root + out * long * 0.35 + Vector3.UP * 0.07 + bend * 0.5,
			root + out * long * 0.75 + Vector3.UP * 0.05 + bend, root + out * long + Vector3.UP * (0.05 + float(f[3])) + bend * 0.7]
		var wide := float(f[2])
		k.strap(k.dark, pts, [wide * 0.5, wide * 0.42, wide * 0.24, 0.02], 0.05, Vector3.UP, INK)
		if i == 2:
			# Turned over at the tip: the pale inside of the skin.
			var tip: Vector3 = pts[3]
			k.strap(k.pale, [tip - out * 0.30 + Vector3.UP * 0.09, tip - out * 0.12 + Vector3.UP * 0.13, tip + Vector3.UP * 0.10],
				[0.10, 0.08, 0.015], 0.03, Vector3.UP, LINEN)
	# Her cord, slack on the stones.
	var cord := [Vector3(0.30, 0.08, 0.30), Vector3(0.70, 0.07, 0.62), Vector3(1.05, 0.06, 0.48), Vector3(1.20, 0.06, 0.10), Vector3(1.48, 0.05, -0.05)]
	var path := Knife.curve(cord, 3)
	k.dark.tube(path, Knife.taper(0.09, 0.012, path.size()), INK, 5)
	k.sliver(path[1] + Vector3(-0.03, 0.08, -0.03), path[6] + Vector3(-0.03, 0.07, -0.04), 0.026, Vector3.UP, BONE)
	# The wet, cut in from the upper left.
	Mother._wet(k, Vector3(-0.36, 0.0, -0.05), Vector3(-0.20, 0.0, -0.62), 0.06)
	return k


const KEYS := ["caul", "caul_torn"]


static func mesh(figures: Node, key: String) -> ArrayMesh:
	var k: Knife = whole() if key == "caul" else torn()
	k.prepare()
	var bone: ShaderMaterial = figures.ink(Color.WHITE, INK, RIM * 0.45)
	bone.set_shader_parameter("flat_tones", true)
	var cuts := ShaderMaterial.new()
	cuts.shader = FLAT
	cuts.set_shader_parameter("tint", Color.WHITE)
	return k.commit([figures.ink(Color.WHITE, BONE, RIM), bone, cuts])
