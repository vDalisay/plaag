extends RefCounted
## The Black Mother's Dark Young: small kin of her in her image. A hunched heap of
## black rope heaved up on her two shaggy goat legs and cloven bone hooves, split
## across its front by a great mouth that gapes and snaps, with three short ropes it
## lashes across the street as it lurches after the Lead Rat. Cut with her knife
## (bosses/knife.gd) and her own hooves, mouths, ropes and hooks (mother_meshes.gd):
## `dark` is the mass in a bone rim, `pale` the hooves and teeth in an ink line,
## `marks` the cuts and the red of the mouths, printed flat. +Z is towards the
## page, +X its left (the page's right), Y 0 the street; one unit is a metre at
## size 1.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Mother := preload("res://scripts/modes/endless/mother_meshes.gd")
const FLAT := preload("res://shaders/ink/ink_titan_flat.gdshader")
const BONE := Knife.BONE
const INK := Knife.INK
const RED := Knife.RED
const RIM := 0.08
## Where the page looks from, for a figure leaned back as it stands.
const EYE := Vector3(0.0, 0.55, 0.83)

## The heap: its middle line from the hang of its belly to its crown, and how wide
## and deep it is there. Her shape, smaller: broad in the middle, hanging over its
## legs and hunched away at the top, where it breaks into ropes.
const SPINE := [Vector3(0.0, 0.95, 0.02), Vector3(0.0, 1.15, 0.05), Vector3(0.03, 1.55, 0.07), Vector3(0.06, 2.00, 0.05), Vector3(0.04, 2.45, 0.0), Vector3(-0.04, 2.82, -0.06), Vector3(-0.12, 3.05, -0.12)]
const GIRTH := [Vector2(0.22, 0.19), Vector2(0.52, 0.44), Vector2(0.64, 0.54), Vector2(0.66, 0.56), Vector2(0.58, 0.49), Vector2(0.44, 0.38), Vector2(0.17, 0.14)]
## Its mouth, as hers: [u, a, half width, how the slit lies], the one great maw
## slashed across its belly. A second, small one high on its flank was cut away:
## turned side on it read as an eye in a head.
const MOUTH := [2.05, -0.15, 0.48, 0.85]
## The three ropes it lashes with, rooted at (u, a): two high off its left
## shoulder and back, one low off its right flank.
const ROOTS := [[4.80, 1.50], [5.30, 2.60], [2.40, -1.80]]
## The ropes it stands in: [a, share of the drop, width at the root]; none in front,
## so that its legs show.
const SKIRT := [[-2.30, 0.85, 0.085], [-1.45, 0.75, 0.09], [1.55, 0.80, 0.09], [2.45, 0.90, 0.085]]
## Ropes its crown breaks into, arched up and falling: [u, a, length].
const CROWN := [[5.85, 0.20, 0.70], [5.60, -1.10, 0.65], [5.50, 1.30, 0.55], [5.30, 2.70, 0.60]]
## Ropes that loop off its flanks and back in: [u, a, u, a, how far out, width].
const LOOPS := [[1.80, -1.75, 2.90, -1.55, 0.18, 0.06], [3.30, 1.85, 4.40, 1.60, 0.17, 0.055]]
## Wet light in the twist of its rope: a family of short slivers lying along the
## ridges and stepping down the lit side of the heap, shorter as they go, one on
## the far shoulder and a chip low down: [u, a, u, a, width, bend].
const CUTS := [[5.80, -0.80, 4.80, -0.30, 0.050, 0.04], [5.20, -1.00, 4.10, -0.48, 0.048, 0.03], [4.50, -1.10, 3.50, -0.62, 0.044, 0.02],
	[3.70, -1.20, 3.05, -0.90, 0.038, 0.0], [5.20, 0.55, 4.30, 0.98, 0.045, -0.03], [1.20, -0.70, 0.40, -0.85, 0.040, 0.02]]

## What it stands like at each drawing: sway (+ to its left), bow (forward), heave
## (how it swells), rise (up on its legs), lean (how the whole of it rocks), open
## (its mouth, shut to gaping), skirt (where the ropes it stands in swing), hoof
## (its left and right hooves) and ropes (five points of each, from its root).
const POSES := [
	# 0 Lurch onto the left hoof: the heap thrown after it, a rope dragging.
	{"sway": 0.14, "bow": 0.10, "heave": 1.0, "rise": -0.03, "lean": 0.10, "seed": 2.0,
		"open": 0.75, "skirt": Vector3(-0.06, 0.0, 0.02),
		"hoof": [Vector3(0.46, 0.0, 0.26), Vector3(-0.36, 0.10, -0.20)],
		"ropes": [[Vector3(0.35, 0.05, 0.10), Vector3(0.70, -0.10, 0.25), Vector3(0.95, -0.40, 0.30), Vector3(1.05, -0.75, 0.20), Vector3(1.25, -0.95, 0.35)],
				[Vector3(0.15, 0.35, -0.25), Vector3(0.30, 0.70, -0.40), Vector3(0.20, 1.00, -0.45), Vector3(-0.05, 1.15, -0.35), Vector3(-0.15, 1.05, -0.15)],
				[Vector3(-0.30, -0.30, 0.05), Vector3(-0.55, -0.65, 0.15), Vector3(-0.70, -1.05, 0.10), Vector3(-0.95, -1.40, 0.25), Vector3(-1.20, -1.52, 0.15)]]},
	# 1 Up over the left hoof, the ropes gathering over its shoulder.
	{"sway": 0.02, "bow": -0.04, "heave": 0.98, "rise": 0.05, "lean": 0.02, "seed": 6.0,
		"open": 0.45, "skirt": Vector3(0.02, 0.0, 0.0),
		"hoof": [Vector3(0.42, 0.0, 0.12), Vector3(-0.38, 0.03, 0.0)],
		"ropes": [[Vector3(0.30, 0.30, 0.0), Vector3(0.45, 0.65, -0.10), Vector3(0.40, 0.95, -0.05), Vector3(0.20, 1.10, 0.10), Vector3(0.05, 1.05, 0.25)],
				[Vector3(0.30, 0.05, -0.30), Vector3(0.65, -0.10, -0.45), Vector3(0.95, -0.35, -0.45), Vector3(1.10, -0.65, -0.35), Vector3(1.30, -0.80, -0.20)],
				[Vector3(-0.35, -0.20, 0.10), Vector3(-0.65, -0.35, 0.25), Vector3(-0.85, -0.60, 0.30), Vector3(-0.85, -0.90, 0.25), Vector3(-1.00, -1.10, 0.40)]]},
	# 2 Lurch onto the right hoof, the low rope thrown out right.
	{"sway": -0.16, "bow": 0.12, "heave": 1.0, "rise": -0.03, "lean": -0.12, "seed": 11.0,
		"open": 0.85, "skirt": Vector3(0.07, 0.0, 0.02),
		"hoof": [Vector3(0.36, 0.08, -0.18), Vector3(-0.48, 0.0, 0.28)],
		"ropes": [[Vector3(0.30, -0.15, 0.15), Vector3(0.50, -0.45, 0.30), Vector3(0.55, -0.80, 0.25), Vector3(0.45, -1.10, 0.35), Vector3(0.60, -1.35, 0.50)],
				[Vector3(0.05, 0.35, -0.25), Vector3(-0.10, 0.70, -0.40), Vector3(-0.40, 0.90, -0.45), Vector3(-0.65, 0.90, -0.30), Vector3(-0.80, 0.75, -0.10)],
				[Vector3(-0.40, 0.05, 0.15), Vector3(-0.80, 0.10, 0.30), Vector3(-1.10, -0.05, 0.40), Vector3(-1.30, -0.35, 0.35), Vector3(-1.45, -0.55, 0.50)]]},
	# 3 Wound: bent back, one rope reared over it and hooked at the page, the others
	# drawn back behind; the great mouth gapes.
	{"sway": -0.06, "bow": -0.16, "heave": 0.96, "rise": 0.06, "lean": -0.06, "seed": 15.0,
		"open": 1.0, "skirt": Vector3(0.04, 0.0, -0.02),
		"hoof": [Vector3(0.44, 0.0, 0.10), Vector3(-0.44, 0.0, 0.14)],
		"ropes": [[Vector3(0.25, 0.35, -0.05), Vector3(0.45, 0.75, -0.20), Vector3(0.40, 1.15, -0.25), Vector3(0.15, 1.40, -0.10), Vector3(-0.15, 1.35, 0.15)],
				[Vector3(0.15, -0.05, -0.35), Vector3(0.30, -0.30, -0.65), Vector3(0.25, -0.65, -0.85), Vector3(0.0, -0.85, -0.85), Vector3(-0.20, -0.80, -0.65)],
				[Vector3(-0.35, 0.10, -0.30), Vector3(-0.65, 0.20, -0.60), Vector3(-0.80, 0.05, -0.85), Vector3(-0.75, -0.20, -1.00), Vector3(-0.55, -0.35, -1.05)]]},
	# 4 The lash, on one drawing: the ropes thrown down and across the street to its
	# right, low and straight, the heap pitched the other way; the great mouth snaps.
	{"sway": 0.12, "bow": 0.32, "heave": 1.05, "rise": -0.06, "lean": 0.18, "seed": 19.0,
		"open": 0.12, "skirt": Vector3(-0.12, 0.0, -0.06),
		"hoof": [Vector3(0.52, 0.0, 0.30), Vector3(-0.36, 0.08, -0.10)],
		"ropes": [[Vector3(0.25, -0.30, 0.45), Vector3(0.10, -0.85, 0.95), Vector3(-0.20, -1.40, 1.30), Vector3(-0.65, -1.85, 1.45), Vector3(-1.15, -2.20, 1.40)],
				[Vector3(-0.05, -0.25, 0.45), Vector3(-0.30, -0.80, 0.90), Vector3(-0.70, -1.30, 1.20), Vector3(-1.15, -1.80, 1.30), Vector3(-1.60, -2.20, 1.25)],
				[Vector3(-0.40, -0.15, 0.40), Vector3(-0.85, -0.50, 0.80), Vector3(-1.30, -0.85, 1.05), Vector3(-1.75, -1.15, 1.15), Vector3(-2.15, -1.40, 1.05)]]},
	# 5 Past it: the ropes overshoot and lie curling on the stones; the mouth opens again.
	{"sway": 0.16, "bow": 0.24, "heave": 1.03, "rise": -0.04, "lean": 0.15, "seed": 23.0,
		"open": 0.80, "skirt": Vector3(0.10, 0.0, 0.04),
		"hoof": [Vector3(0.54, 0.0, 0.30), Vector3(-0.30, 0.10, -0.14)],
		"ropes": [[Vector3(0.20, -0.45, 0.55), Vector3(-0.10, -1.10, 0.95), Vector3(-0.50, -1.75, 1.10), Vector3(-0.90, -2.30, 0.95), Vector3(-1.10, -2.50, 0.55)],
				[Vector3(-0.10, -0.50, 0.40), Vector3(-0.45, -1.15, 0.75), Vector3(-0.90, -1.80, 0.90), Vector3(-1.35, -2.40, 0.75), Vector3(-1.55, -2.68, 0.40)],
				[Vector3(-0.45, -0.40, 0.35), Vector3(-0.95, -0.85, 0.65), Vector3(-1.40, -1.30, 0.75), Vector3(-1.75, -1.62, 0.55), Vector3(-1.85, -1.70, 0.20)]]},
	# 6 Reared, in the ring: up on one hoof, the ropes flung up and out, the great
	# mouth gaping at the sky.
	{"sway": 0.04, "bow": -0.28, "heave": 0.95, "rise": 0.12, "lean": -0.04, "seed": 27.0,
		"open": 1.0, "skirt": Vector3(0.0, 0.0, -0.04),
		"hoof": [Vector3(0.44, 0.0, 0.04), Vector3(-0.40, 0.22, 0.24)],
		"ropes": [[Vector3(0.40, 0.25, 0.15), Vector3(0.80, 0.55, 0.20), Vector3(1.05, 0.95, 0.25), Vector3(1.10, 1.35, 0.40), Vector3(0.90, 1.60, 0.55)],
				[Vector3(0.30, 0.15, -0.35), Vector3(0.60, 0.20, -0.70), Vector3(0.85, 0.0, -0.95), Vector3(1.00, -0.30, -1.05), Vector3(1.20, -0.45, -0.95)],
				[Vector3(-0.45, 0.20, 0.10), Vector3(-0.85, 0.45, 0.15), Vector3(-1.20, 0.60, 0.25), Vector3(-1.50, 0.60, 0.40), Vector3(-1.70, 0.45, 0.55)]]},
	# 7 Stamped, in the ring: down on both hooves, squat, the ropes slammed out on the stones.
	{"sway": -0.04, "bow": 0.12, "heave": 1.08, "rise": -0.08, "lean": 0.0, "seed": 31.0,
		"open": 0.35, "skirt": Vector3(0.0, 0.0, 0.06),
		"hoof": [Vector3(0.56, 0.0, 0.18), Vector3(-0.54, 0.0, 0.16)],
		"ropes": [[Vector3(0.45, -0.40, 0.25), Vector3(0.90, -1.05, 0.45), Vector3(1.30, -1.70, 0.65), Vector3(1.55, -2.30, 0.75), Vector3(1.70, -2.56, 0.55)],
				[Vector3(0.30, -0.45, -0.30), Vector3(0.55, -1.10, -0.60), Vector3(0.75, -1.80, -0.85), Vector3(0.80, -2.45, -1.00), Vector3(0.60, -2.72, -1.15)],
				[Vector3(-0.45, -0.35, 0.25), Vector3(-0.90, -0.80, 0.50), Vector3(-1.30, -1.25, 0.70), Vector3(-1.55, -1.58, 0.80), Vector3(-1.70, -1.70, 0.60)]]},
]
## Its walk, twelve drawings a measure: onto the left hoof, up, onto the right,
## wound and held, the lash on one drawing, held past it, hauled home.
const WALK := [0, 0, 1, 2, 2, 3, 3, 4, 5, 5, 1, 1]
## In the ring round the Lead Rat: reared and held, stamped, the ropes on the stones.
const RING := [6, 6, 6, 6, 7, 7, 5, 5, 5, 6, 6, 6]


## How far out the hide lies at (u, a): twisted like rope, the ridges winding round
## it, humped on its left shoulder and swollen low on its right where it is lumpy
## with what it has eaten.
static func _wave(u: float, a: float, heave: float, seed: float) -> float:
	var w := 1.0 + 0.09 * sin(a * 5.0 + u * 2.4 + seed) + 0.045 * sin(a * 3.0 - u * 1.3 + seed * 1.7)
	w += 0.22 * Mother._bump(u, a, 4.00, 1.50, 0.90, 0.70)
	w += (0.14 + 0.10 * heave) * Mother._bump(u, a, 1.40, -1.50, 0.70, 0.60)
	w += 0.12 * Mother._bump(u, a, 5.20, -0.90, 0.50, 0.50)
	return w


## One drawing of it. `foe`: one of a Wrath's herd, none of our red in it (_maw).
static func cut(number: int, foe := false) -> Knife:
	var p: Dictionary = POSES[number]
	var k := Knife.new()
	var sway: float = p["sway"]
	var bow: float = p["bow"]
	var heave: float = p["heave"]
	var rise: float = p["rise"]
	var seed: float = p["seed"]
	var line := []
	var sizes := []
	for i in SPINE.size():
		var v: Vector3 = SPINE[i]
		var t := clampf((v.y - 0.95) / 2.10, 0.0, 1.0)
		line.append(v + Vector3(sway * t * t * 1.1, rise + (1.0 - heave) * 0.5 * t, bow * t * t * 0.9))
		var g: Vector2 = GIRTH[i]
		sizes.append(g * Vector2(heave, heave) if i > 0 and i < SPINE.size() - 1 else g)
	var swell := (heave - 0.9) * 6.0
	var h := Knife.Hide.new(line, sizes, 0.0, 2, func(u: float, a: float) -> float: return _wave(u, a, swell, seed * 0.3))
	k.skin(k.dark, h, 18, INK)
	Mother._legs(k, p, rise)
	_skirt(k, h, p)
	_loops(k, h)
	_crown(k, h, seed)
	_lash(k, h, p)
	for c: Array in CUTS:
		k.gouge(h, Vector2(float(c[0]), float(c[1])), Vector2(float(c[2]), float(c[3])), float(c[4]), BONE, float(c[5]))
	var open: float = p["open"]
	_maw(k, h, MOUTH, open, seed, foe)
	return k


## The great mouth: hers, cut coarser so that it reads from far off. Fewer, longer
## fangs that cross, more red in the gums, the black throat off to one side.
## `foe`: the gums a narrower band of the enemy's ink; shut, a bone seam.
static func _maw(k: Knife, h: Knife.Hide, m: Array, open: float, seed: float, foe := false) -> void:
	if open < 0.16:
		Mother._mouth(k, h, m, open, seed, Mother.FOE if foe else RED)
		return
	var u: float = m[0]
	var a: float = m[1]
	var wide: float = m[2]
	var tilt: float = m[3]
	var du := 0.1 / h.at(u + 0.05, a).distance_to(h.at(u - 0.05, a))
	var da := 0.1 / h.at(u, a + 0.05).distance_to(h.at(u, a - 0.05))
	var out := h.out(u, a)
	var turn := Vector2(cos(tilt), sin(tilt))
	var on := func(x: float, y: float, grow: float) -> Vector3: return h.at(u + (x * turn.y + y * turn.x) * du, a + (x * turn.x - y * turn.y) * da, grow)
	var jags: Array = Mother.JAG
	var teeth: Array = Mother.TEETH
	var first := int(seed) % jags.size()
	var high := wide * (0.14 + 0.46 * open)
	var n := 12
	var bow := func(x: float) -> float: return high * (0.30 * x / wide - 0.40 * x * x / (wide * wide))
	var rim: Array[Vector2] = []
	for i in n:
		var f := TAU * i / n
		var jag: float = jags[(i + first) % jags.size()]
		var x := cos(f) * wide * (1.0 + 0.04 * jag)
		rim.append(Vector2(x, sin(f) * pow(absf(sin(f)), 0.35) * high * jag + float(bow.call(x))))
	var middle: Vector3 = on.call(0.0, -0.10 * high, 0.012)
	var throat := Vector2(0.14 * wide * (1.0 if first % 2 else -1.0), -0.10 * high)
	for i in n:
		var c: Vector2 = rim[i]
		var d: Vector2 = rim[(i + 1) % n]
		var inner := 0.70 if foe else 0.55
		k.marks.quad(on.call(c.x * inner, c.y * inner, 0.030), on.call(c.x, c.y, 0.042), on.call(d.x, d.y, 0.042), on.call(d.x * inner, d.y * inner, 0.030), Mother.FOE if foe else RED, middle - out)
		k.marks.tri(on.call(throat.x, throat.y, 0.036), on.call(throat.x + c.x * 0.62, throat.y + c.y * 0.62, 0.036), on.call(throat.x + d.x * 0.62, throat.y + d.y * 0.62, 0.036), INK, middle - out)
		var s := absf(c.y - float(bow.call(c.x))) / maxf(high, 0.001)
		if s > 0.25:
			var long := clampf(float(teeth[(i + first) % teeth.size()]) * 0.75 * (0.6 + 0.4 * open), 0.40, 0.90)
			var e := c.lerp(d, 0.5)
			var tip := Vector2(e.x * (1.0 - long * 0.2), lerpf(e.y, float(bow.call(e.x)), long * 1.3))
			Mother._tooth(k, on.call(lerpf(c.x, d.x, 0.06), lerpf(c.y, d.y, 0.06), 0.052), on.call(lerpf(c.x, d.x, 0.94), lerpf(c.y, d.y, 0.94), 0.052), on.call(tip.x, tip.y, 0.058), out)


## The ropes it stands in, hanging from under the heap; the long ones lie on the
## stones and curl.
static func _skirt(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var drift: Vector3 = p["skirt"]
	var seed: float = p["seed"]
	for i in SKIRT.size():
		var r: Array = SKIRT[i]
		var a: float = r[0]
		var root := h.at(1.05, a, -0.04)
		var out := Vector3(sin(a), 0.0, cos(a))
		var side := Vector3(out.z, 0.0, -out.x)
		var drop := root.y * float(r[1]) * 1.12
		var curl := 0.20 * sin(seed * 0.9 + i * 2.3)
		var pts := [root]
		for j in range(1, 5):
			var t := j / 4.0
			var y := maxf(0.04, root.y - drop * t)
			var lying := maxf(0.0, drop * t - (root.y - 0.04))
			pts.append(Vector3(root.x, y, root.z) + out * (0.08 * t + lying * 0.8) + drift * (t * t * 0.7) + side * curl * t * t)
		Mother._rope(k, pts, float(r[2]), 4)


## Ropes looping off its flanks and back into the heap, so that its outline is rope.
static func _loops(k: Knife, h: Knife.Hide) -> void:
	for l: Array in LOOPS:
		var u0: float = l[0]
		var a0: float = l[1]
		var u1: float = l[2]
		var a1: float = l[3]
		var far: float = l[4]
		var pts := [h.at(u0, a0, -0.05), h.at(lerpf(u0, u1, 0.28), lerpf(a0, a1, 0.28), far * 0.85), h.at(lerpf(u0, u1, 0.62), lerpf(a0, a1, 0.62), far), h.at(u1, a1, -0.05)]
		var path := Knife.curve(pts, 2)
		k.dark.tube(path, Knife.taper(float(l[5]), float(l[5]) * 0.8, path.size(), 0.01), INK, 4)


## Short ropes falling over its crown, each its own way at each drawing.
static func _crown(k: Knife, h: Knife.Hide, seed: float) -> void:
	for i in CROWN.size():
		var c: Array = CROWN[i]
		var u: float = c[0]
		var a: float = c[1]
		var long: float = c[2]
		var root := h.at(u, a, -0.05)
		var out := h.out(u, a)
		var side := out.cross(Vector3.UP).normalized()
		var curl := sin(seed * 0.7 + i * 2.1)
		var lift := 0.20 + 0.12 * curl
		Mother._rope(k, [root, root + out * long * 0.35 + Vector3.UP * long * lift, root + out * long * 0.75 + Vector3.UP * long * lift * 0.6 + side * long * 0.25 * curl,
			root + out * long * 0.95 - Vector3.UP * long * 0.20 + side * long * 0.45 * curl], 0.085 if i > 1 else 0.095, 4)


## The three ropes it lashes with. The light runs along the top of each, and two
## bone hooks stand on the last of it.
static func _lash(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var ropes: Array = p["ropes"]
	for i in ROOTS.size():
		var r: Array = ROOTS[i]
		var root := h.at(float(r[0]), float(r[1]), -0.06)
		var pts := [root]
		for q: Vector3 in ropes[i]:
			var to := root + q
			pts.append(Vector3(to.x, maxf(0.06, to.y), to.z))
		var path := Knife.curve(pts, 2)
		var widths := Knife.taper(0.13 if i < 2 else 0.12, 0.012, path.size(), 0.015)
		k.dark.tube(path, widths, INK, 5)
		var n := path.size()
		var a: Vector3 = path[1]
		var b: Vector3 = path[5]
		var along := (b - a).normalized()
		var lit := (EYE + Vector3.UP * 0.4 - along * (EYE + Vector3.UP * 0.4).dot(along)).normalized()
		k.sliver(a + lit * float(widths[1]) * 0.8, b + lit * float(widths[5]) * 0.8, 0.035, EYE, BONE)
		for j in [n - 7, n - 4]:
			var at: Vector3 = path[j]
			var way: Vector3 = (path[j + 1] - path[j - 1]).normalized()
			var hook := way.cross(EYE).normalized() * (1.0 if (j + i) % 2 else -1.0)
			Mother._hook(k, at + hook * float(widths[j]) * 0.7, hook, way, 0.11 + 0.02 * ((j + i) % 2))


# ------------------------------------------------------------------ rooted (the March)
## The Perk's Young (street_arms.gd _procession; the user's call of 2026-12-16): up out
## of the cobbles where the Crowd is thickest, ropes first and the stones thrown; rooted,
## the height of a man and a little more, its roots dug into the stones and never moving;
## its ropes lashed out along the stones 2.4 m all round, each of three drawings a third
## of the way round from the last; drawn down again. No legs: it does not walk. Cut
## standing as it is placed (street_figures.gd draw_rooted puts no lean on it): the heap
## is leaned back in the cutting, as everything in the street is, so that its ropes can
## lie on the stones. The broken street is drawings of its own, laid at the street while
## the Young rises out of it and sinks below it. The Black Mother's herd, the Clock's and
## the carts' keep the walking Young above.
const ROOTED_KEYS := ["young_burst0", "young_burst1", "young_rooted", "young_lash0", "young_lash1", "young_lash2", "young_sink0", "young_sink1", "young_break0", "young_break1", "young_break2"]
const ROOTED_SCALE := 0.74
const ROOTED_LEAN := 0.5
## How far its ropes reach along the stones from its root (street_arms.gd: 2.4 m).
const ROOTED_REACH := 2.4
## Its roots, its feet: [round it, how far into the stones, width at the heap].
const FEET := [[0.30, 0.50, 0.17], [0.95, 0.36, 0.15], [1.65, 0.46, 0.17], [2.35, 0.30, 0.14], [3.05, 0.42, 0.16], [3.75, 0.34, 0.15], [4.40, 0.48, 0.17], [5.05, 0.32, 0.14], [5.70, 0.44, 0.16]]
## sway, bow, heave, open, seed as a walking one's; depth: how far below the street it
## is drawn; ropes: [round it, how] for each of its three. "up": straight up out of the
## stones; "out": flung up and out; "coil": drawn back over its shoulders; "lash": down
## along the stones to its reach; "in": hauled in, hanging.
const ROOTED := {
	"young_burst0": {"sway": 0.0, "bow": -0.10, "heave": 0.94, "open": 0.10, "seed": 3.0, "depth": 1.45, "ropes": [[0.6, "up"], [2.7, "up"], [4.6, "up"]]},
	"young_burst1": {"sway": 0.06, "bow": -0.20, "heave": 0.98, "open": 0.70, "seed": 8.0, "depth": 0.60, "ropes": [[0.9, "out"], [3.0, "out"], [5.0, "out"]]},
	"young_rooted": {"sway": -0.04, "bow": -0.14, "heave": 1.0, "open": 1.0, "seed": 12.0, "depth": 0.0, "ropes": [[1.4, "coil"], [3.3, "coil"], [5.3, "coil"]]},
	"young_lash0": {"sway": 0.10, "bow": 0.16, "heave": 1.04, "open": 0.15, "seed": 17.0, "depth": 0.0, "ropes": [[0.30, "lash"], [2.40, "lash"], [4.50, "lash"]]},
	"young_lash1": {"sway": -0.12, "bow": 0.10, "heave": 1.06, "open": 0.80, "seed": 21.0, "depth": 0.0, "ropes": [[1.00, "lash"], [3.10, "lash"], [5.20, "lash"]]},
	"young_lash2": {"sway": 0.04, "bow": 0.20, "heave": 1.02, "open": 0.30, "seed": 25.0, "depth": 0.0, "ropes": [[1.70, "lash"], [3.80, "lash"], [5.90, "lash"]]},
	"young_sink0": {"sway": 0.0, "bow": -0.04, "heave": 0.96, "open": 0.0, "seed": 29.0, "depth": 0.50, "ropes": [[0.8, "in"], [2.9, "in"], [5.0, "in"]]},
	"young_sink1": {"sway": 0.0, "bow": -0.10, "heave": 0.92, "open": 0.0, "seed": 33.0, "depth": 1.25, "ropes": [[1.2, "up"], [3.4, "up"], [5.4, "up"]]},
}
## Rooted, a lash on each of the March's strikes, each a third of the way round from the
## last, and wound again in the last drawing before the next.
const LASHING := ["young_lash0", "young_lash1", "young_lash2"]


## Its drawing `since` seconds after it was planted and `left` before it is drawn down
## (street_arms.gd ROOT_TIME), after `lashes` strikes, `wound` when the next is a drawing
## away: [its drawing, how far below the street it is drawn, the broken street's drawing].
static func rooted_at(since: float, left: float, lashes: int, wound: bool) -> Array:
	var key: String = "young_rooted" if wound else LASHING[posmod(lashes, LASHING.size())]
	if since < 1.0 / 12.0:
		key = "young_burst0"
	elif since < 2.0 / 12.0:
		key = "young_burst1"
	elif left < 1.0 / 12.0:
		key = "young_sink1"
	elif left < 2.5 / 12.0:
		key = "young_sink0"
	var broken := "young_break0" if since < 1.0 / 12.0 else "young_break1" if since < 2.0 / 12.0 else "young_break2"
	return [key, float(ROOTED[key]["depth"]), broken]


static func cut_rooted(key: String) -> Knife:
	if key.begins_with("young_break"):
		return _broken(int(key.trim_prefix("young_break")))
	var p: Dictionary = ROOTED[key]
	var k := Knife.new()
	var lean := Basis(Vector3.RIGHT, -ROOTED_LEAN)
	var heave: float = p["heave"]
	var seed: float = p["seed"]
	var line := []
	var sizes := []
	for i in SPINE.size():
		var v: Vector3 = SPINE[i]
		var t := clampf((v.y - 0.95) / 2.10, 0.0, 1.0)
		var at := Vector3(v.x + float(p["sway"]) * t * t * 1.1, v.y - 0.88 + (1.0 - heave) * 0.5 * t, v.z + float(p["bow"]) * t * t * 0.9)
		line.append(lean * (at * ROOTED_SCALE))
		# Broad at its foot, where it goes into the stones.
		var g: Vector2 = Vector2(0.48, 0.42) if i == 0 else GIRTH[i]
		sizes.append(g * ROOTED_SCALE * (heave if i > 0 and i < SPINE.size() - 1 else 1.0))
	var swell := (heave - 0.9) * 6.0
	var h := Knife.Hide.new(line, sizes, 0.0, 2, func(u: float, a: float) -> float: return _wave(u, a, swell, seed * 0.3))
	k.skin(k.dark, h, 18, INK)
	_feet(k, h)
	_loops(k, h)
	_crown(k, h, seed)
	var ropes: Array = p["ropes"]
	for i in ropes.size():
		_thrown(k, h, float(ropes[i][0]), str(ropes[i][1]), i, seed)
	for c: Array in CUTS:
		k.gouge(h, Vector2(float(c[0]), float(c[1])), Vector2(float(c[2]), float(c[3])), float(c[4]) * 0.85, BONE, float(c[5]))
	_maw(k, h, [MOUTH[0], MOUTH[1], float(MOUTH[2]) * ROOTED_SCALE, MOUTH[3]], float(p["open"]), seed)
	return k


## Its roots: out of the foot of the heap, over the stones a little way, a kink in each,
## and down into the cracks between them.
static func _feet(k: Knife, h: Knife.Hide) -> void:
	for f: Array in FEET:
		var a: float = f[0]
		var far: float = f[1]
		var out := Vector3(sin(a), 0.0, cos(a))
		var side := Vector3(out.z, 0.0, -out.x)
		var root := h.at(0.30, a, -0.03)
		var kink := 0.08 * sin(a * 3.0 + 0.5)
		var pts := [root, Vector3(root.x, 0.08, root.z) + out * 0.12, out * (0.40 + far * 0.45) + side * kink + Vector3.UP * 0.05,
			out * (0.40 + far) - side * kink * 0.6 + Vector3.DOWN * 0.14]
		var path := Knife.curve(pts, 2)
		k.dark.tube(path, Knife.taper(float(f[2]), 0.05, path.size()), INK, 4)


## One of its three ropes, thrown `how` (ROOTED) on its side `about` it: the light
## along its top and bone hooks on the last of it, as the walking one's.
static func _thrown(k: Knife, h: Knife.Hide, about: float, how: String, i: int, seed: float) -> void:
	var root := h.at(4.4 - 0.6 * float(i % 2), about, -0.06)
	var out := Vector3(sin(about), 0.0, cos(about))
	var side := Vector3(out.z, 0.0, -out.x)
	var curl := sin(seed * 0.8 + i * 2.2)
	var pts := [root]
	if how == "up":
		pts.append_array([root + Vector3.UP * 0.45 + out * 0.10, root + Vector3.UP * 0.95 + side * 0.10 * curl, root + Vector3.UP * 1.35 - out * 0.06 + side * 0.18 * curl, root + Vector3.UP * 1.62 + side * 0.32 * curl])
	elif how == "out":
		pts.append_array([root + out * 0.40 + Vector3.UP * 0.45, root + out * 0.95 + Vector3.UP * 0.70, root + out * 1.45 + Vector3.UP * 0.55 + side * 0.15 * curl, root + out * 1.80 + Vector3.UP * 0.22 + side * 0.32 * curl])
	elif how == "coil":
		pts.append_array([root + out * 0.30 + Vector3.UP * 0.40, root + out * 0.05 + Vector3.UP * 0.78 + side * 0.20 * curl, root - out * 0.40 + Vector3.UP * 0.72 + side * 0.30 * curl, root - out * 0.72 + Vector3.UP * 0.36 + side * 0.22 * curl])
	elif how == "lash":
		# Down and out along the stones to its reach, the last of it whipped round.
		pts.append_array([root + out * 0.45 + Vector3.UP * 0.22, out * 1.10 + Vector3.UP * 0.30, out * 1.70 + side * 0.10 * curl + Vector3.UP * 0.07,
			out * 2.15 + side * 0.06 * curl + Vector3.UP * 0.05, out * ROOTED_REACH + side * 0.30 * curl + Vector3.UP * 0.05])
	else:
		pts.append_array([root + out * 0.30 + Vector3.DOWN * 0.10, root + out * 0.45 + Vector3.DOWN * 0.50, root + out * 0.40 + Vector3.DOWN * 0.90 + side * 0.15 * curl, root + out * 0.30 + Vector3.DOWN * 1.15 + side * 0.25 * curl])
	var path := Knife.curve(pts, 2)
	var widths := Knife.taper(0.12, 0.012, path.size(), 0.015)
	k.dark.tube(path, widths, INK, 5)
	var n := path.size()
	var a: Vector3 = path[1]
	var b: Vector3 = path[5]
	var along := (b - a).normalized()
	var lit := (EYE + Vector3.UP * 0.4 - along * (EYE + Vector3.UP * 0.4).dot(along)).normalized()
	k.sliver(a + lit * float(widths[1]) * 0.8, b + lit * float(widths[5]) * 0.8, 0.035, EYE, BONE)
	for j in [n - 7, n - 4]:
		var at: Vector3 = path[j]
		var way: Vector3 = (path[j + 1] - path[j - 1]).normalized()
		var hook := way.cross(EYE).normalized() * (1.0 if (j + i) % 2 else -1.0)
		Mother._hook(k, at + hook * float(widths[j]) * 0.7, hook, way, 0.11 + 0.02 * ((j + i) % 2))


## The street broken where it came up: the hole black, setts heaved up round it and
## tipped, cracks run out from it, each with a kink, and the stones it threw: `n` 0 just
## thrown, 1 high and falling further out, 2 down on the stones.
static func _broken(n: int) -> Knife:
	var k := Knife.new()
	var hole: Array[Vector2] = []
	for i in 9:
		var a := TAU * i / 9.0
		hole.append(Vector2(sin(a), cos(a)) * (0.60 + 0.10 * sin(a * 3.0 + 1.0)))
	k.plate(k.dark, hole, Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3.UP * 0.04), 0.02, INK)
	# Heaved: tipped out from the hole, more so as they settle.
	var heaved := [[0.2, 0.30, 0.55], [1.1, 0.26, 0.40], [1.9, 0.32, 0.62], [2.9, 0.28, 0.45], [3.7, 0.30, 0.58], [4.6, 0.26, 0.42], [5.5, 0.30, 0.50]]
	for s: Array in heaved:
		var a: float = s[0]
		var out := Vector3(sin(a), 0.0, cos(a))
		_sett(k, out * (0.72 + 0.08 * float(n)), out, float(s[1]), float(s[2]) * (1.0 + 0.2 * float(n)), 0.0)
	for c: Array in [[0.6, 1.30, 0.20], [1.6, 1.05, -0.16], [2.6, 1.45, 0.14], [3.5, 0.95, -0.20], [4.4, 1.25, 0.18], [5.3, 1.10, -0.14]]:
		var out := Vector3(sin(c[0]), 0.0, cos(c[0]))
		var side := out.cross(Vector3.UP)
		var from: Vector3 = out * 0.85 + Vector3.UP * 0.05
		var mid: Vector3 = from + out * float(c[1]) * 0.55 + side * float(c[2])
		k.sliver(from, mid, 0.05, Vector3.UP, INK)
		k.sliver(mid, mid + (out * 0.9 - side * float(c[2]) * 1.6).normalized() * float(c[1]) * 0.45, 0.035, Vector3.UP, INK)
	# Thrown: [round it, how far out, how high at each drawing, size, tumble].
	var thrown := [[0.4, [0.7, 1.25, 1.55], [0.85, 0.55, 0.06], 0.20, 0.6], [1.5, [0.6, 1.10, 1.35], [1.10, 0.80, 0.06], 0.16, 1.9],
		[2.5, [0.8, 1.40, 1.80], [0.65, 0.40, 0.06], 0.18, 2.7], [3.4, [0.6, 1.05, 1.30], [1.20, 0.75, 0.06], 0.14, 4.1],
		[4.3, [0.7, 1.30, 1.65], [0.95, 0.60, 0.06], 0.19, 5.2], [5.4, [0.6, 1.15, 1.45], [0.80, 0.50, 0.06], 0.15, 0.9]]
	for s: Array in thrown:
		var out := Vector3(sin(s[0]), 0.0, cos(s[0]))
		var at: Vector3 = out * float(s[1][n]) + Vector3.UP * float(s[2][n])
		_sett(k, at, out.rotated(Vector3.UP, float(s[4])), float(s[3]), float(s[4]) * (1.0 + float(n)) if n < 2 else 0.3, 0.0 if n == 2 else 0.5)
	return k


## A sett: a block of stone, its top bone in an ink line and its sides ink, `size` along,
## tipped `tip` out over `out` and turned `roll` about it.
static func _sett(k: Knife, at: Vector3, out: Vector3, size: float, tip: float, roll: float) -> void:
	var side := out.cross(Vector3.UP).normalized()
	var turn := Basis(side, -tip) * Basis(out, roll)
	var w := size * 0.5
	var d := size * 0.38
	var t := size * 0.36
	var c: Array[Vector3] = []
	for y: float in [0.0, t]:
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			c.append(at + turn * (side * corner.x * w + out * corner.y * d + Vector3.UP * y))
	var heart := at + turn * (Vector3.UP * t * 0.5)
	k.pale.quad(c[4], c[5], c[6], c[7], BONE, heart)
	for i in 4:
		var j := (i + 1) % 4
		k.dark.quad(c[i], c[j], c[j + 4], c[i + 4], INK, heart)


# ------------------------------------------------------------------ into the engine
const KEYS := ["young0", "young1", "young2", "young3", "young4", "young5", "young6", "young7"]
## A Wrath's herd (cut(foe)).
const FOE_KEYS := ["young_foe0", "young_foe1", "young_foe2", "young_foe3", "young_foe4", "young_foe5", "young_foe6", "young_foe7"]


## How many of one drawing can be in the street at once: the whole herd might be,
## with those climbing out of the Open Graves.
static func slots(_key: String) -> int:
	return 64


## One drawing's blocks. Any thread may cut them.
static func prepared(key: String) -> Knife:
	var foe := key.begins_with("young_foe")
	var k := cut_rooted(key) if key in ROOTED_KEYS else cut(int(key.trim_prefix("young_foe" if foe else "young")), foe)
	k.prepare()
	return k


## The drawing at `drawing` drawings of its walk, or of the ring.
static func at(drawing: int, ringing: bool) -> int:
	var cycle: Array = RING if ringing else WALK
	return cycle[posmod(drawing, cycle.size())]


## The mass black in a bone rim and shaded; hooves and teeth bone in an ink line,
## flat; the cuts and the red flat.
static func ink(figures: Node, k: Knife) -> ArrayMesh:
	var bone: ShaderMaterial = figures.ink(Color.WHITE, INK, RIM * 0.45)
	bone.set_shader_parameter("flat_tones", true)
	var cuts := ShaderMaterial.new()
	cuts.shader = FLAT
	cuts.set_shader_parameter("tint", Color.WHITE)
	return k.commit([figures.ink(Color.WHITE, BONE, RIM), bone, cuts])
