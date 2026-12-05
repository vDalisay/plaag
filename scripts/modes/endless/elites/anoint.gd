extends RefCounted
## The Anointed's mark: a glory about the head, as a woodcut prints a saint's,
## black rays on the page with the bone line of the rest of him round them. Long
## straight rays between short wavering ones, never even. When it is about to strike
## with the other kind's blow the glory flares, its long rays longer and their ends
## in the enemy's ink. It lies on whatever drawing of any of the eight it is given,
## where Parts.head_at put the head; the fallen lose it (stage.gd).

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const INK := Knife.INK
const TRIM := Knife.TRIM
## Where the rays begin, out from the middle of the glory.
const ROOT := 0.62
## Each ray: [turn from straight up toward his left, in radians; length; width at the root].
const RAYS := [[-1.92, 0.50, 0.11], [-1.55, 1.05, 0.13], [-1.10, 0.48, 0.11], [-0.64, 1.20, 0.14], [-0.22, 0.55, 0.12],
	[0.20, 1.30, 0.14], [0.66, 0.45, 0.11], [1.10, 1.10, 0.13], [1.54, 0.55, 0.11], [1.94, 0.88, 0.12]]
## How much longer the long rays are when it flares.
const FLARE := 1.5
## The glory's size on each, so that it clears the broad heads and hats.
const SIZE := {"Butcher": 1.15, "Leper": 1.15, "Sexton": 1.0, "Midwife": 1.5, "Miller": 1.5, "Knight": 1.1, "Houndmaster": 1.1, "Torchbearer": 1.1}


## Cut the glory into `k`, drawn as `kind`. `flare`: the tell of its borrowed blow.
static func glory(k: Knife, kind: String, flare: bool) -> void:
	var size: float = SIZE.get(kind, 1.0)
	var body: Dictionary = k.get_meta(&"body", {})
	if "head" not in body:
		return
	var at: Array = body["head"]
	var mid: Vector3 = at[0]
	var face: Vector3 = at[1]
	var up: Vector3 = at[2]
	var left: Vector3 = at[3]
	var heart := mid - face * 0.30 + up * 0.12
	for i in RAYS.size():
		var ray: Array = RAYS[i]
		var turn: float = ray[0]
		var out := up * cos(turn) + left * sin(turn)
		var side := face.cross(out).normalized()
		var long: float = ray[1]
		var straight := long > 0.7
		if flare and straight:
			long *= FLARE
		var root := heart + out * ROOT * size
		var tip := heart + out * (ROOT + long) * size
		var wide: float = float(ray[2]) * sqrt(size)
		if straight:
			k.dark.tube([root, root.lerp(tip, 0.5), tip], [wide, wide * 0.62, 0.0], INK, 5)
			if flare:
				# The end of it in the enemy's ink, on the side that faces the page.
				k.sliver(root.lerp(tip, 0.5) + face * 0.07, tip + face * 0.02 - out * 0.04, wide * 0.55, face, TRIM)
		else:
			var sway := 0.07 * (1.0 if i % 4 == 0 else -1.0)
			k.dark.tube([root, root.lerp(tip, 0.34) + side * sway, root.lerp(tip, 0.68) - side * sway, tip], [wide, wide * 0.8, wide * 0.5, 0.0], INK, 5)
