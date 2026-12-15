extends RefCounted
## The Black Mother, with her Dark Young herding after her (young_meshes.gd): a
## heap of black rope and wet folds as tall as a house, heaved up on two shaggy
## goat legs, with mouths that open and shut all over her and drop rats. Three of
## her ropes are her arms: she gathers them over her shoulder, holds them, lashes
## them out across the street through her sweep and lets them fall back. Behind
## her lies her black birth. Cut with the Exterminators' knife (bosses/knife.gd): `dark` is the
## mass in a bone rim, `pale` the hooves, teeth and young in an ink line, `marks`
## the cuts and the red of the mouths, printed flat. +Z is towards the page, +X
## her left (the page's right), Y 0 the street; one unit is `tall` metres.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const FLAT := preload("res://shaders/ink/ink_titan_flat.gdshader")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
## Turned on the Colony (Wrath): the enemy's ink, for the gums of her great mouth.
const FOE := Knife.TRIM
const RIM := 0.07
## Where the page looks from, for a figure leaned back as she stands.
const EYE := Vector3(0.0, 0.55, 0.83)

## The heap: its middle line from the hang of her belly to the crown, and how wide
## and deep it is there.
const SPINE := [Vector3(0.0, 0.84, 0.0), Vector3(0.0, 1.04, 0.02), Vector3(0.02, 1.42, 0.03), Vector3(0.04, 1.90, 0.0), Vector3(0.0, 2.40, -0.07), Vector3(-0.08, 2.90, -0.14), Vector3(-0.16, 3.24, -0.22)]
const GIRTH := [Vector2(0.24, 0.20), Vector2(0.56, 0.44), Vector2(0.86, 0.70), Vector2(0.90, 0.76), Vector2(0.80, 0.66), Vector2(0.60, 0.50), Vector2(0.26, 0.22)]
## Mouths: [u, a, half width, how the slit lies]. The first is the great one.
## No two lie side by side at one height, so that they never make a face.
const MOUTHS := [[2.75, 0.18, 0.46, 0.80], [4.45, 1.10, 0.20, -1.30], [2.20, -1.05, 0.22, 1.25], [1.55, 0.72, 0.21, -1.25], [3.55, -1.55, 0.16, 1.45]]
## Where her young drop from, for a figure one unit tall: the low slit, the great
## mouth, and from under her.
const SPOUTS := [Vector3(0.40, 1.22, 0.52), Vector3(0.14, 1.78, 0.72), Vector3(0.0, 0.80, 0.10), Vector3(-0.62, 1.52, 0.48)]
## The three ropes she lashes with, rooted at (u, a).
const ROOTS := [[4.00, -1.25], [4.70, 2.50], [3.50, 1.05]]
## The ropes she stands in: [a, share of the drop, width at the root]; the short
## ones in front, so that her legs show.
const SKIRT := [[-2.50, 0.88, 0.11], [-1.85, 1.00, 0.13], [-1.20, 0.80, 0.12], [-0.30, 0.42, 0.11], [0.32, 0.36, 0.10], [1.15, 0.86, 0.12], [1.80, 0.96, 0.13]]
## Short ropes writhing on her crown, falling over and down her sides like hair
## so that no two stand up: [u, a, length].
const CROWN := [[5.70, -1.00, 0.70], [5.95, 0.30, 0.50], [5.40, 1.70, 0.80], [5.20, -2.40, 0.60], [5.60, 2.60, 0.55]]
## Ropes that loop off her flanks and back in: [u, a, u, a, how far out, width].
const LOOPS := [[2.00, -1.62, 2.95, -1.50, 0.26, 0.075], [3.10, 1.60, 4.05, 1.44, 0.22, 0.07], [4.20, -2.10, 5.10, -1.85, 0.20, 0.06], [1.80, 1.95, 2.70, 2.20, 0.24, 0.07]]
## Wet light cut into the twist of her ropes: short slivers in three families
## stepping down the turn of the heap, most on the side the light comes from,
## and two chips: [u, a, u, a, width, bend].
const CUTS := [[5.50, -1.00, 4.80, -0.66, 0.068, 0.06], [5.05, -1.15, 4.30, -0.80, 0.064, 0.05], [4.55, -1.27, 3.90, -0.94, 0.055, 0.04],
	[4.10, -0.66, 3.45, -0.36, 0.060, 0.0], [3.70, -0.79, 3.10, -0.48, 0.050, -0.04], [3.30, -0.90, 2.80, -0.62, 0.044, -0.06],
	[5.20, 1.42, 4.55, 1.72, 0.048, 0.03], [4.70, 1.52, 4.10, 1.80, 0.040, 0.02], [5.95, -0.60, 5.40, -0.32, 0.044, 0.0], [1.40, -0.64, 0.95, -0.36, 0.044, 0.0]]
## Uneven lips and teeth: no two alike side by side.
const JAG := [1.0, 0.86, 1.08, 0.92, 1.0, 0.80, 1.12, 0.95, 0.88, 1.05, 0.83, 1.0, 0.94, 1.10]
const TEETH := [0.55, 0.72, 1.35, 0.62, 0.90, 0.50, 1.10, 0.66, 1.42, 0.58, 0.80, 0.97]

## What she stands like at each drawing of the lash. sway: the heap thrown to her
## left (+) or right; bow: forward; heave: how she swells; rise: up on her legs;
## lean: how far the whole of her rocks; open: each mouth, shut to gaping; skirt:
## where the ropes she stands in swing; hoof: her left and right hooves; ropes:
## the three lashing ropes, five points each after the root; young: 1 one crawls
## out of the low slit, 2 one hangs from the great mouth by its tail.
const POSES := [
	# At rest: the ropes hang heavy and coil on the stones.
	{"sway": 0.0, "bow": 0.0, "heave": 1.0, "rise": 0.0, "lean": 0.0, "seed": 1.0, "young": 0,
		"open": [0.35, 0.0, 0.60, 0.20, 0.0], "skirt": Vector3(0.0, 0.0, 0.0),
		"hoof": [Vector3(0.64, 0.0, 0.10), Vector3(-0.62, 0.0, 0.06)],
		"ropes": [[Vector3(-1.15, 2.19, 0.30), Vector3(-1.32, 1.52, 0.42), Vector3(-1.40, 0.81, 0.50), Vector3(-1.55, 0.14, 0.66), Vector3(-1.98, 0.06, 0.86)],
				[Vector3(0.95, 2.60, -0.62), Vector3(1.30, 1.97, -0.52), Vector3(1.42, 1.12, -0.36), Vector3(1.52, 0.28, -0.15), Vector3(1.90, 0.06, 0.10)],
				[Vector3(1.16, 1.89, 0.62), Vector3(1.14, 1.22, 0.86), Vector3(1.00, 0.56, 1.00), Vector3(0.78, 0.11, 1.18), Vector3(0.38, 0.06, 1.30)]]},
	# Gathering: the ropes rear up and over to her right, and she leans after them.
	{"sway": -0.18, "bow": -0.12, "heave": 0.96, "rise": 0.04, "lean": -0.15, "seed": 5.0, "young": 1,
		"open": [0.60, 0.30, 0.20, 0.75, 0.40], "skirt": Vector3(0.10, 0.0, 0.05),
		"hoof": [Vector3(0.70, 0.10, 0.16), Vector3(-0.64, 0.0, 0.04)],
		"ropes": [[Vector3(-1.25, 2.85, 0.10), Vector3(-1.40, 3.25, -0.05), Vector3(-1.80, 3.55, -0.12), Vector3(-2.00, 3.95, -0.10), Vector3(-1.90, 4.20, 0.05)],
				[Vector3(0.25, 3.25, -0.65), Vector3(-0.05, 3.60, -0.78), Vector3(-0.15, 4.00, -0.85), Vector3(-0.45, 4.35, -0.80), Vector3(-0.75, 4.50, -0.60)],
				[Vector3(0.98, 2.70, 0.25), Vector3(1.02, 3.15, 0.08), Vector3(0.72, 3.50, 0.00), Vector3(0.58, 3.92, -0.05), Vector3(0.75, 4.18, 0.10)]]},
	# Wound: reared high over her right shoulder, the tips hooked at the page;
	# every mouth gapes.
	{"sway": -0.34, "bow": -0.20, "heave": 0.93, "rise": 0.08, "lean": -0.30, "seed": 9.0, "young": 1,
		"open": [1.00, 0.45, 0.0, 0.90, 0.55], "skirt": Vector3(0.18, 0.0, 0.0),
		"hoof": [Vector3(0.76, 0.16, 0.22), Vector3(-0.66, 0.0, 0.0)],
		"ropes": [[Vector3(-1.30, 2.95, 0.00), Vector3(-1.45, 3.45, -0.20), Vector3(-1.90, 3.85, -0.30), Vector3(-2.10, 4.35, -0.25), Vector3(-1.95, 4.70, -0.05)],
				[Vector3(0.20, 3.30, -0.70), Vector3(-0.15, 3.70, -0.85), Vector3(-0.25, 4.20, -0.95), Vector3(-0.60, 4.60, -0.90), Vector3(-0.95, 4.80, -0.65)],
				[Vector3(1.00, 2.75, 0.20), Vector3(1.05, 3.30, 0.00), Vector3(0.70, 3.75, -0.10), Vector3(0.55, 4.25, -0.15), Vector3(0.75, 4.55, 0.05)]]},
	# Held: the tips tremble.
	{"sway": -0.36, "bow": -0.22, "heave": 0.92, "rise": 0.09, "lean": -0.32, "seed": 14.0, "young": 0,
		"open": [0.90, 0.40, 0.30, 1.00, 0.0], "skirt": Vector3(0.20, 0.0, -0.02),
		"hoof": [Vector3(0.76, 0.14, 0.20), Vector3(-0.66, 0.0, 0.0)],
		"ropes": [[Vector3(-1.32, 2.98, -0.02), Vector3(-1.50, 3.48, -0.22), Vector3(-1.95, 3.86, -0.30), Vector3(-2.18, 4.36, -0.22), Vector3(-2.05, 4.72, 0.00)],
				[Vector3(0.16, 3.32, -0.72), Vector3(-0.20, 3.72, -0.86), Vector3(-0.32, 4.22, -0.94), Vector3(-0.68, 4.60, -0.86), Vector3(-1.04, 4.76, -0.58)],
				[Vector3(1.02, 2.78, 0.18), Vector3(1.10, 3.32, -0.02), Vector3(0.76, 3.78, -0.10), Vector3(0.62, 4.28, -0.12), Vector3(0.84, 4.56, 0.10)]]},
	# The lash: thrown down and across the street on one drawing, low and straight,
	# and her whole heap after it; every mouth clenched but one.
	{"sway": 0.30, "bow": 0.16, "heave": 1.06, "rise": -0.06, "lean": 0.25, "seed": 18.0, "young": 0,
		"open": [0.12, 0.0, 0.90, 0.30, 0.0], "skirt": Vector3(-0.26, 0.0, -0.10),
		"hoof": [Vector3(0.86, 0.0, 0.34), Vector3(-0.62, 0.06, -0.06)],
		"ropes": [[Vector3(-0.55, 2.25, 0.85), Vector3(0.30, 1.46, 1.55), Vector3(1.30, 0.84, 1.95), Vector3(2.30, 0.51, 1.95), Vector3(3.10, 0.36, 1.55)],
				[Vector3(1.10, 2.55, -0.30), Vector3(1.85, 1.97, -0.10), Vector3(2.55, 1.29, 0.10), Vector3(3.15, 0.73, 0.15), Vector3(3.60, 0.47, -0.05)],
				[Vector3(1.30, 1.91, 0.95), Vector3(1.45, 1.18, 1.70), Vector3(1.70, 0.62, 2.45), Vector3(2.10, 0.40, 3.00), Vector3(2.50, 0.34, 3.25)]]},
	# Past the end of it: the ropes overshoot and wrap round to her left.
	{"sway": 0.36, "bow": 0.12, "heave": 1.04, "rise": -0.04, "lean": 0.30, "seed": 23.0, "young": 2,
		"open": [0.80, 0.35, 1.00, 0.0, 0.30], "skirt": Vector3(0.20, 0.0, 0.05),
		"hoof": [Vector3(0.88, 0.0, 0.34), Vector3(-0.54, 0.12, -0.12)],
		"ropes": [[Vector3(-0.30, 2.19, 0.95), Vector3(0.80, 1.35, 1.50), Vector3(1.95, 0.70, 1.60), Vector3(2.85, 0.45, 1.05), Vector3(3.15, 0.36, 0.25)],
				[Vector3(1.15, 2.45, -0.45), Vector3(1.95, 1.74, -0.55), Vector3(2.60, 1.07, -0.85), Vector3(2.95, 0.62, -1.35), Vector3(2.85, 0.47, -1.90)],
				[Vector3(1.40, 1.86, 0.90), Vector3(1.85, 1.07, 1.55), Vector3(2.45, 0.56, 1.85), Vector3(3.05, 0.36, 1.65), Vector3(3.45, 0.29, 1.10)]]},
	# Held past it, the ropes coming down on the stones.
	{"sway": 0.30, "bow": 0.08, "heave": 1.02, "rise": -0.02, "lean": 0.20, "seed": 27.0, "young": 2,
		"open": [0.60, 0.20, 0.70, 0.40, 0.60], "skirt": Vector3(0.26, 0.0, 0.08),
		"hoof": [Vector3(0.86, 0.0, 0.32), Vector3(-0.58, 0.04, -0.04)],
		"ropes": [[Vector3(-0.32, 2.08, 0.92), Vector3(0.70, 1.07, 1.42), Vector3(1.82, 0.34, 1.52), Vector3(2.72, 0.09, 0.98), Vector3(2.92, 0.07, 0.30)],
				[Vector3(1.12, 2.35, -0.42), Vector3(1.90, 1.41, -0.50), Vector3(2.50, 0.47, -0.78), Vector3(2.82, 0.09, -1.25), Vector3(2.55, 0.07, -1.70)],
				[Vector3(1.38, 1.74, 0.92), Vector3(1.72, 0.90, 1.54), Vector3(2.32, 0.27, 1.82), Vector3(2.88, 0.09, 1.56), Vector3(3.12, 0.07, 1.02)]]},
	# Falling back: slack, hauled home in loops.
	{"sway": 0.10, "bow": 0.02, "heave": 1.0, "rise": 0.0, "lean": 0.05, "seed": 31.0, "young": 0,
		"open": [0.25, 0.0, 0.30, 0.80, 0.20], "skirt": Vector3(0.05, 0.0, 0.0),
		"hoof": [Vector3(0.74, 0.0, 0.20), Vector3(-0.62, 0.0, 0.04)],
		"ropes": [[Vector3(-1.00, 2.08, 0.62), Vector3(-0.85, 1.18, 1.02), Vector3(-0.30, 0.34, 1.30), Vector3(0.40, 0.08, 1.22), Vector3(0.72, 0.06, 0.82)],
				[Vector3(1.10, 2.40, -0.40), Vector3(1.65, 1.46, -0.30), Vector3(2.05, 0.51, -0.30), Vector3(2.35, 0.08, -0.65), Vector3(2.12, 0.06, -1.00)],
				[Vector3(1.26, 1.74, 0.80), Vector3(1.50, 0.96, 1.25), Vector3(1.88, 0.25, 1.55), Vector3(2.28, 0.07, 1.44), Vector3(2.40, 0.06, 1.00)]]},
]
## One lash, fifteen drawings: gathered, held, thrown, held past the end of it,
## and let fall home.
const SWING := [0, 1, 1, 2, 3, 2, 3, 4, 5, 6, 5, 6, 7, 7, 0]
## On which drawings of the lash her young drop, and out of which SPOUTS: the one
## crawling out of the low slit once it is through, two shaken out by the lash,
## and the one hanging from the great mouth when it lets go.
const DROPS := {4: [0], 7: [2, 3], 12: [1]}


## A soft lump on the hide round (u0, a0).
static func _bump(u: float, a: float, u0: float, a0: float, ru: float, ra: float) -> float:
	var du := (u - u0) / ru
	var da := wrapf(a - a0, -PI, PI) / ra
	return exp(-du * du - da * da)


## How far out the hide lies at (u, a): uneven all round, swollen with the sacs
## she carries her young in.
static func _wave(u: float, a: float, heave: float, seed: float) -> float:
	var w := 1.0 + 0.08 * sin(a * 3.0 + u * 1.7 + seed) + 0.05 * sin(a * 5.0 - u * 2.3 + seed * 2.0)
	w += 0.18 * heave * _bump(u, a, 1.70, -1.05, 0.75, 0.62)
	w += 0.13 * heave * _bump(u, a, 3.90, 1.15, 0.60, 0.50)
	w += 0.07 * _bump(u, a, 2.40, 0.35, 0.55, 0.50)
	return w


## One drawing of her. `foe`: turned on the Colony (Wrath), none of our red in her
## (_mouth).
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
		var t := clampf((v.y - 0.84) / 2.40, 0.0, 1.0)
		line.append(v + Vector3(sway * t * t * 1.1, rise + (1.0 - heave) * 0.6 * t, bow * t * t * 0.9))
		var g: Vector2 = GIRTH[i]
		sizes.append(g * (heave if i > 0 and i < SPINE.size() - 1 else 1.0))
	var swell := (heave - 0.9) * 6.0
	var h := Knife.Hide.new(line, sizes, 0.0, 2, func(u: float, a: float) -> float: return _wave(u, a, swell, seed * 0.3))
	k.skin(k.dark, h, 16, INK)
	_legs(k, p, rise)
	_skirt(k, h, p)
	_loops(k, h)
	_crown(k, h, seed)
	_lash(k, h, p)
	for c: Array in CUTS:
		k.gouge(h, Vector2(float(c[0]), float(c[1])), Vector2(float(c[2]), float(c[3])), float(c[4]), BONE, float(c[5]))
	var open: Array = p["open"]
	for i in MOUTHS.size():
		_mouth(k, h, MOUTHS[i], float(open[i]), seed + i * 3.0, FOE if foe else RED)
	var young: int = p["young"]
	if young == 1:
		# One of her young halfway out of the low slit, head first.
		var m: Array = MOUTHS[3]
		var at := h.at(float(m[0]) - 0.05, float(m[1]), 0.06)
		_young(k, at, (h.out(float(m[0]), float(m[1])) + Vector3.DOWN * 0.9).normalized(), 0.95, false)
	elif young == 2:
		# One hangs by its tail from the great mouth's lip.
		var m: Array = MOUTHS[0]
		var lip := h.at(float(m[0]) - 0.12, float(m[1]) + 0.1, 0.07)
		_young(k, lip, Vector3.DOWN, 1.0, true)
	return k


## Two hind legs of a goat under the heap: thigh forward, hock back, a long
## cannon, cloven hooves in bone, and shag hanging off the back of them.
static func _legs(k: Knife, p: Dictionary, rise: float) -> void:
	var hooves: Array = p["hoof"]
	for side in 2:
		var s := 1.0 if side == 0 else -1.0
		var hoof: Vector3 = hooves[side]
		var hip := Vector3(0.30 * s, 1.0 + rise, -0.02)
		var fetlock := hoof + Vector3(0.02 * s, 0.15, -0.09)
		var hock := fetlock + Vector3(-0.02 * s, 0.32, -0.13)
		var stifle := Knife.joint(hip, hock, 0.40, 0.44, Vector3(0.15 * s, 0.0, 1.0))
		var heel := hoof + Vector3(0.0, 0.06, 0.03)
		k.dark.tube([hip, hip.lerp(stifle, 0.5), stifle, stifle.lerp(hock, 0.5), hock, hock.lerp(fetlock, 0.5), fetlock, heel], [0.22, 0.18, 0.13, 0.10, 0.075, 0.052, 0.066, 0.054], INK, 6)
		var back := (hock - stifle).cross(Vector3(s, 0.0, 0.0)).normalized()
		if back.z > 0.0:
			back = -back
		# Shag: long off the gaskin, a fringe at the hock, a tuft at the fetlock.
		for tuft: Array in [[0.30, 0.34, 0.07], [0.55, 0.46, 0.08], [0.80, 0.30, 0.06]]:
			var root := stifle.lerp(hock, float(tuft[0])) + back * 0.06
			_tuft(k, root, (Vector3.DOWN * 0.8 + back * 0.6).normalized(), float(tuft[1]), float(tuft[2]), Vector3(s, 0.0, 0.0))
		_tuft(k, hock + back * 0.04, (Vector3.DOWN + back * 0.5).normalized(), 0.26, 0.06, Vector3(s, 0.0, 0.0))
		_tuft(k, hip.lerp(stifle, 0.6) + Vector3(0.10 * s, -0.02, 0.0), (Vector3.DOWN + Vector3(0.3 * s, 0.0, 0.0)).normalized(), 0.30, 0.08, Vector3(0.0, 0.0, 1.0))
		_tuft(k, fetlock + back * 0.04, (Vector3.DOWN * 0.6 + back).normalized(), 0.14, 0.04, Vector3(s, 0.0, 0.0))
		_hoof(k, hoof, s)


## A lock of shag: a spike of three faces, so that its rim stays whole.
static func _tuft(k: Knife, root: Vector3, down: Vector3, long: float, wide: float, side: Vector3) -> void:
	var across := (side - down * side.dot(down)).normalized()
	var deep := down.cross(across).normalized()
	var l := root - across * wide
	var m := root + across * wide
	var inner := root + deep * wide * 1.1
	var tip := root + down * long - across * wide * 0.5
	var heart := (l + m + inner + tip) * 0.25
	k.dark.tri(l, m, tip, INK, heart)
	k.dark.tri(m, inner, tip, INK, heart)
	k.dark.tri(inner, l, tip, INK, heart)


## A cloven hoof in bone, the cleft cut black at the toe, turned out a little.
static func _hoof(k: Knife, hoof: Vector3, s: float) -> void:
	var front := Vector3(0.28 * s, 0.0, 1.0).normalized()
	var across := Vector3.UP.cross(front).normalized()
	var crown := hoof + Vector3.UP * 0.13
	var claws: Array[Vector2] = [Vector2(0.04, 0.0), Vector2(0.15, 0.046), Vector2(0.07, 0.12), Vector2(-0.06, 0.10), Vector2(-0.085, 0.0), Vector2(-0.06, -0.10), Vector2(0.07, -0.12), Vector2(0.15, -0.046)]
	var top: Array[Vector3] = []
	var low: Array[Vector3] = []
	for i in claws.size():
		var a := TAU * i / claws.size()
		top.append(crown + (front * cos(a) + across * sin(a)) * 0.075 + front * 0.01)
		low.append(hoof + Vector3.UP * 0.012 + front * claws[i].x + across * claws[i].y)
	var heart := hoof + Vector3.UP * 0.06
	for i in claws.size():
		var n := (i + 1) % claws.size()
		k.pale.quad(top[i], low[i], low[n], top[n], BONE, heart)
		k.pale.tri(crown, top[i], top[n], BONE, heart)
	k.sliver(hoof + front * 0.16 + Vector3.UP * 0.05, hoof + front * 0.02 + Vector3.UP * 0.12, 0.026, EYE, INK)


## The ropes she stands in, hanging from under the heap; the long ones lie on the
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
		var curl := 0.22 * sin(seed * 0.9 + i * 2.3)
		var pts := [root]
		for j in range(1, 5):
			var t := j / 4.0
			var y := maxf(0.04, root.y - drop * t)
			var lying := maxf(0.0, drop * t - (root.y - 0.04))
			pts.append(Vector3(root.x, y, root.z) + out * (0.10 * t + lying * 0.8) + drift * (t * t * 0.7) + side * curl * t * t)
		_rope(k, pts, float(r[2]), 4)


## Ropes looping off her flanks and back into the heap, so that her outline is
## rope and not a skin.
static func _loops(k: Knife, h: Knife.Hide) -> void:
	for l: Array in LOOPS:
		var u0: float = l[0]
		var a0: float = l[1]
		var u1: float = l[2]
		var a1: float = l[3]
		var far: float = l[4]
		var pts := [h.at(u0, a0, -0.06), h.at(lerpf(u0, u1, 0.28), lerpf(a0, a1, 0.28), far * 0.85), h.at(lerpf(u0, u1, 0.62), lerpf(a0, a1, 0.62), far), h.at(u1, a1, -0.06)]
		var path := Knife.curve(pts, 2)
		k.dark.tube(path, Knife.taper(float(l[5]), float(l[5]) * 0.8, path.size(), 0.012), INK, 4)


## Short ropes writhing on her crown, each its own way at each drawing.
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
		var lift := 0.25 + 0.12 * curl
		_rope(k, [root, root + out * long * 0.38 + Vector3.UP * long * lift, root + out * long * 0.72 + Vector3.UP * long * lift * 0.5 + side * long * 0.25 * curl,
			root + out * long * 0.92 - Vector3.UP * long * 0.30 + side * long * 0.45 * curl], 0.10 if i > 2 else 0.115, 4)


## A rope through pts, thick at the first and gone at the last.
static func _rope(k: Knife, pts: Array, wide: float, sides: int) -> void:
	var path := Knife.curve(pts, 2)
	k.dark.tube(path, Knife.taper(wide, 0.012, path.size()), INK, sides)


## The three ropes she lashes with. The light runs along the top of each, and a
## few bone hooks stand on the last of it.
static func _lash(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var ropes: Array = p["ropes"]
	for i in ROOTS.size():
		var r: Array = ROOTS[i]
		var pts := [h.at(float(r[0]), float(r[1]), -0.08)]
		for q: Vector3 in ropes[i]:
			pts.append(q)
		var path := Knife.curve(pts, 2)
		var widths := Knife.taper(0.17, 0.014, path.size(), 0.02)
		k.dark.tube(path, widths, INK, 5)
		var n := path.size()
		for j: Array in [[1, 4, 0.045], [5, 7, 0.032]]:
			var a: Vector3 = path[int(j[0])]
			var b: Vector3 = path[int(j[1])]
			var along := (b - a).normalized()
			var lit := (EYE + Vector3.UP * 0.4 - along * (EYE + Vector3.UP * 0.4).dot(along)).normalized()
			k.sliver(a + lit * float(widths[int(j[0])]) * 0.8, b + lit * float(widths[int(j[1])]) * 0.8, float(j[2]), EYE, BONE)
		for j in [n - 9, n - 6, n - 4]:
			var at: Vector3 = path[j]
			var along: Vector3 = (path[j + 1] - path[j - 1]).normalized()
			var hook := along.cross(EYE).normalized() * (1.0 if j % 2 else -1.0)
			_hook(k, at + hook * float(widths[j]) * 0.7, hook, along, 0.09 + 0.02 * (j % 3))


## A bone hook standing out of a rope, bent back towards its root.
static func _hook(k: Knife, at: Vector3, out: Vector3, along: Vector3, long: float) -> void:
	var w := long * 0.32
	var a := at - along * w
	var b := at + along * w * 0.5
	var c := at + EYE * w * 0.6
	var tip := at + out * long - along * long * 0.45
	var heart := (a + b + c + tip) * 0.25
	k.pale.tri(a, b, tip, BONE, heart)
	k.pale.tri(b, c, tip, BONE, heart)
	k.pale.tri(c, a, tip, BONE, heart)


## A mouth lying on the hide: `m` is [u, a, half width, tilt]. Open, it is red
## round a black throat inside a broken bone lip and uneven teeth; shut, a
## crooked bone seam with a tooth or two over it. `gums`: their ink, our red unless
## she is turned on the Colony (Wrath): then they are the enemy's ink, in a band a little
## narrower, and a shut one's seam is a bone cut.
static func _mouth(k: Knife, h: Knife.Hide, m: Array, open: float, seed: float, gums := RED) -> void:
	var foe := gums != RED
	var u: float = m[0]
	var a: float = m[1]
	var wide: float = m[2]
	var tilt: float = m[3]
	var du := 0.1 / h.at(u + 0.05, a).distance_to(h.at(u - 0.05, a))
	var da := 0.1 / h.at(u, a + 0.05).distance_to(h.at(u, a - 0.05))
	var out := h.out(u, a)
	var turn := Vector2(cos(tilt), sin(tilt))
	var on := func(x: float, y: float, grow: float) -> Vector3: return h.at(u + (x * turn.y + y * turn.x) * du, a + (x * turn.x - y * turn.y) * da, grow)
	var first := int(seed) % JAG.size()
	if open < 0.16:
		# Shut: a crooked red seam with teeth standing out of it both ways.
		var mid: Vector3 = on.call(0.12 * wide, 0.10 * wide, 0.05)
		var seam := BONE if foe else RED
		k.sliver(on.call(-wide, -0.06 * wide, 0.045), mid, 0.05 * wide + 0.012, out, seam, out * 0.01)
		k.sliver(mid, on.call(wide, -0.10 * wide, 0.045), 0.06 * wide + 0.012, out, seam, out * 0.01)
		for t: Vector2 in [Vector2(-0.55, 1.0), Vector2(-0.10, -1.0), Vector2(0.40, 1.0), Vector2(0.75, -1.0)]:
			var root: Vector3 = on.call(t.x * wide, 0.03 * wide, 0.055)
			var step: Vector3 = on.call(t.x * wide + 0.05, 0.03 * wide, 0.055) - root
			_tooth(k, root - step, root + step, on.call(t.x * wide + 0.02, t.y * 0.30 * wide, 0.06), out)
		return
	# Open: a crooked gash, far wider than high, its corners dragged down, red to a
	# black throat off to one side, and long teeth from both lips that cross.
	var high := wide * (0.10 + 0.40 * open)
	var n := 14 if wide > 0.3 else 10
	# Where the middle of the gash runs: one corner higher, both dragged down.
	var bow := func(x: float) -> float: return high * (0.30 * x / wide - 0.40 * x * x / (wide * wide))
	var rim: Array[Vector2] = []
	for i in n:
		var f := TAU * i / n
		var jag: float = JAG[(i + first) % JAG.size()]
		var x := cos(f) * wide * (1.0 + 0.04 * jag)
		rim.append(Vector2(x, sin(f) * pow(absf(sin(f)), 0.35) * high * jag + float(bow.call(x))))
	var middle: Vector3 = on.call(0.0, -0.10 * high, 0.012)
	var throat := Vector2(0.10 * wide * (1.0 if first % 2 else -1.0), -0.08 * high)
	for i in n:
		var c: Vector2 = rim[i]
		var d: Vector2 = rim[(i + 1) % n]
		# Red gums round the edge only: the most of a gaping mouth is its black
		# throat, a little off the middle, so that it is a hole and not an eye.
		var inner := 0.75 if foe else 0.66
		k.marks.quad(on.call(c.x * inner, c.y * inner, 0.030), on.call(c.x, c.y, 0.042), on.call(d.x, d.y, 0.042), on.call(d.x * inner, d.y * inner, 0.030), gums, middle - out)
		k.marks.tri(on.call(throat.x, throat.y, 0.036), on.call(throat.x + c.x * 0.76, throat.y + c.y * 0.76, 0.036), on.call(throat.x + d.x * 0.76, throat.y + d.y * 0.76, 0.036), INK, middle - out)
		# Teeth along both lips, long enough to cross, none at the corners.
		var s := absf(c.y - float(bow.call(c.x))) / maxf(high, 0.001)
		if s > 0.25:
			var long := clampf(float(TEETH[(i + first) % TEETH.size()]) * 0.62 * (0.6 + 0.4 * open), 0.25, 0.85)
			var e := c.lerp(d, 0.5)
			var tip := Vector2(e.x * (1.0 - long * 0.2), lerpf(e.y, float(bow.call(e.x)), long * 1.2))
			_tooth(k, on.call(lerpf(c.x, d.x, 0.12), lerpf(c.y, d.y, 0.12), 0.052), on.call(lerpf(c.x, d.x, 0.88), lerpf(c.y, d.y, 0.88), 0.052), on.call(tip.x, tip.y, 0.058), out)


## A tooth: a little pyramid on the lip, so that its ink rim stays whole.
static func _tooth(k: Knife, a: Vector3, b: Vector3, tip: Vector3, out: Vector3) -> void:
	var ridge := (a + b + tip) / 3.0 + out * 0.022
	var heart := (a + b + tip) / 3.0 - out * 0.05
	k.pale.tri(a, b, ridge, BONE, heart)
	k.pale.tri(b, tip, ridge, BONE, heart)
	k.pale.tri(tip, a, ridge, BONE, heart)


## One of her young: a black rat, head along `way`; hung by its tail, or crawling.
static func _young(k: Knife, at: Vector3, way: Vector3, size: float, hung: bool) -> void:
	var side := way.cross(EYE).normalized()
	var body := at
	if hung:
		var tail_end := at + way * 0.30 * size + side * 0.05
		k.dark.tube([at, at.lerp(tail_end, 0.5) + side * 0.04, tail_end], [0.02, 0.018, 0.016], INK, 3)
		body = tail_end
	var nose := body + way * 0.48 * size
	k.dark.tube([body, body + way * 0.12 * size, body + way * 0.26 * size, body + way * 0.38 * size, nose], [0.07 * size, 0.11 * size, 0.10 * size, 0.07 * size, 0.012], INK, 5)
	for s: float in [-1.0, 1.0]:
		var paw := body + way * 0.30 * size + side * s * 0.16 * size
		k.dark.tube([body + way * 0.27 * size, paw, paw + way * 0.08 * size + side * s * 0.03], [0.035 * size, 0.026 * size, 0.012], INK, 3)
		var ear := body + way * 0.34 * size + side * s * 0.06 * size
		k.dark.tri(ear, ear + side * s * 0.08 * size - way * 0.03, ear + EYE * 0.07 * size - way * 0.05 * size, INK, nose)
	k.sliver(body + way * 0.06 * size + EYE * 0.10 * size, body + way * 0.30 * size + EYE * 0.09 * size, 0.022 * size, EYE, BONE)


# ------------------------------------------------------------------ her birth
## What she leaves behind her on the stones, drawn out towards -Z the way she
## came, printed flat like the town's stains with one thing lying in each: 0
## fresh, one wet black pool and a dead one of her young; 1 the pool shrunk and
## broken in two, a shred of caul; 2 the last drops.
static func birth(number: int) -> Knife:
	var k := Knife.new()
	var seed := 3.0 + number * 5.0
	if number == 0:
		var pool := Vector3(0.0, 0.0, -0.45)
		_pool(k, pool, 0.46, 1.05, seed, 40)
		for d: Array in [[0.42, -1.80, 0.10], [-0.32, -2.10, 0.07], [0.55, -0.35, 0.06], [-0.08, -2.50, 0.05]]:
			_drop(k, Vector3(float(d[0]), 0.0, float(d[1])), float(d[2]), pool)
		_pinkie(k, Vector3(0.14, 0.0, -0.70), 2.3, 0.34)
		_wet(k, Vector3(-0.30, 0.0, 0.05), Vector3(-0.22, 0.0, -0.55), 0.06)
	elif number == 1:
		var pool := Vector3(0.04, 0.0, -0.30)
		_pool(k, pool, 0.34, 0.70, seed, 30)
		_pool(k, Vector3(-0.10, 0.0, -1.40), 0.18, 0.36, seed + 2.0, 18)
		for d: Array in [[0.30, -1.95, 0.07], [-0.34, -0.95, 0.05]]:
			_drop(k, Vector3(float(d[0]), 0.0, float(d[1])), float(d[2]), pool)
		_caul(k, Vector3(-0.06, 0.0, -0.22), 0.17, seed)
		_wet(k, Vector3(-0.22, 0.0, 0.02), Vector3(-0.17, 0.0, -0.36), 0.045)
	else:
		for d: Array in [[0.04, -0.25, 0.15], [-0.18, -0.85, 0.10], [0.16, -1.30, 0.08], [-0.04, -1.80, 0.06]]:
			var at := Vector3(float(d[0]), 0.0, float(d[1]))
			_drop(k, at, float(d[2]), at + Vector3(0.0, 0.0, 0.6))
		_caul(k, Vector3(0.12, 0.0, -0.80), 0.08, seed)
	return k


## A wet black pool lying flat on the stones: round heads and narrow bays, and
## drawn out behind her.
static func _pool(k: Knife, at: Vector3, wide: float, deep: float, seed: float, n: int) -> void:
	var middle := at + Vector3.UP * 0.02
	var ring: Array[Vector3] = []
	for i in n:
		var f := TAU * i / n
		var r := 1.0 + 0.16 * sin(3.0 * f + seed) + 0.08 * sin(5.0 * f + seed * 2.0)
		for b in 3:
			var bay := wrapf(f - (seed * 1.7 + b * 2.2), -PI, PI)
			r -= 0.40 * exp(-bay * bay / 0.03)
		r *= 1.0 + 0.30 * maxf(0.0, -cos(f))
		ring.append(middle + Vector3(sin(f) * wide * r, 0.0, cos(f) * deep * r))
	for i in n:
		k.marks.tri(middle, ring[i], ring[(i + 1) % n], INK, middle + Vector3.DOWN)


## A drop thrown off: a round head, its tail drawn back towards `from`.
static func _drop(k: Knife, at: Vector3, size: float, from: Vector3) -> void:
	var back := Vector3(from.x - at.x, 0.0, from.z - at.z).normalized()
	var side := Vector3(back.z, 0.0, -back.x)
	var middle := at + Vector3.UP * 0.021
	var ring: Array[Vector3] = [middle + back * size * 2.4]
	for i in 9:
		var f := -0.78 * PI + 1.56 * PI * i / 8.0
		ring.append(middle - back * cos(f) * size + side * sin(f) * size)
	for i in ring.size():
		k.marks.tri(middle, ring[i], ring[(i + 1) % ring.size()], INK, middle + Vector3.DOWN)


## A shred of caul lying in it: torn skin, pale, bitten away on one side.
static func _caul(k: Knife, at: Vector3, size: float, seed: float) -> void:
	var n := 9
	var lift := Vector3.UP * 0.05
	var ring: Array[Vector3] = []
	for i in n:
		var f := TAU * i / n
		var torn: float = JAG[(i * 2 + int(seed)) % JAG.size()]
		var r := size * torn * (1.0 if cos(f + seed) > -0.4 else 0.5)
		ring.append(at + Vector3(sin(f) * r * 1.3, 0.0, cos(f) * r * 0.7) + lift)
	var middle := at + lift + Vector3.UP * 0.02
	for i in n:
		var j := (i + 1) % n
		k.pale.tri(middle, ring[i], ring[j], LINEN, at)
		k.pale.quad(ring[i], ring[j], ring[j] - lift * 0.8, ring[i] - lift * 0.8, LINEN, middle)


## One of her young born dead: a pale curled thing with a black eye and a tail.
static func _pinkie(k: Knife, at: Vector3, yaw: float, size: float) -> void:
	var turn := Basis(Vector3.UP, yaw)
	var pts := []
	var widths := []
	for i in 6:
		var f := -0.2 + 3.4 * i / 5.0
		pts.append(at + turn * Vector3(sin(f) * size * 0.34, 0.075, cos(f) * size * 0.30))
		widths.append(size * [0.10, 0.16, 0.19, 0.17, 0.12, 0.05][i])
	k.pale.tube(pts, widths, BONE, 4)
	var tail_root: Vector3 = pts[5]
	k.pale.tube([tail_root, tail_root + turn * Vector3(size * 0.12, 0.0, size * 0.26), tail_root + turn * Vector3(size * 0.32, 0.0, size * 0.30)], [size * 0.04, size * 0.03, size * 0.012], BONE, 3)
	var head: Vector3 = pts[0]
	k.marks.gem(head + turn * Vector3(size * 0.05, 0.0, -size * 0.02) + Vector3.UP * size * 0.12, Vector3.UP, size * 0.05, INK)


## Light on something wet, cut in from the upper left.
static func _wet(k: Knife, a: Vector3, b: Vector3, width: float) -> void:
	k.sliver(a + Vector3.UP * 0.045, b + Vector3.UP * 0.045, width, Vector3.UP, BONE)


# ------------------------------------------------------------------ into the engine
const KEYS := ["blackmother0", "blackmother1", "blackmother2", "blackmother3", "blackmother4", "blackmother5", "blackmother6", "blackmother7", "birth0", "birth1", "birth2"]
## Her drawings turned on the Colony (Wrath, cut(foe)); her birth has no red and is shared.
const FOE_KEYS := ["blackmother_foe0", "blackmother_foe1", "blackmother_foe2", "blackmother_foe3", "blackmother_foe4", "blackmother_foe5", "blackmother_foe6", "blackmother_foe7"]


## How many of one drawing can be in the street at once: her one self, or the
## patches of birth along the way she came.
static func slots(key: String) -> int:
	return 8 if key.begins_with("birth") else 3


## One drawing's blocks. Any thread may cut them.
static func prepared(key: String) -> Knife:
	var k: Knife
	if key.begins_with("birth"):
		k = birth(int(key.trim_prefix("birth")))
	elif key.begins_with("blackmother_foe"):
		k = cut(int(key.trim_prefix("blackmother_foe")), true)
	else:
		k = cut(int(key.trim_prefix("blackmother")))
	k.prepare()
	return k


## The drawing of the lash at `drawing` drawings.
static func at(drawing: int) -> int:
	return SWING[posmod(drawing, SWING.size())]


## The mass black in a bone rim and shaded; hooves, teeth and young bone in an ink
## line, flat; the cuts and the red flat.
static func ink(figures: Node, k: Knife) -> ArrayMesh:
	var bone: ShaderMaterial = figures.ink(Color.WHITE, INK, RIM * 0.45)
	bone.set_shader_parameter("flat_tones", true)
	var cuts := ShaderMaterial.new()
	cuts.shader = FLAT
	cuts.set_shader_parameter("tint", Color.WHITE)
	return k.commit([figures.ink(Color.WHITE, BONE, RIM), bone, cuts])
