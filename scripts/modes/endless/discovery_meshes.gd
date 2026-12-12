extends RefCounted
## The six places on the road. Movable pieces have their origin at the iron
## they turn on. +Z faces the street, except aboard the boat (+X to the bow).
const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Sites := preload("res://scripts/modes/endless/site_meshes.gd")
const INK := Knife.INK
const DARK := Knife.DARK
const GREY := Knife.GREY
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const RED := Knife.RED
const FRONT := Vector3(0, 0.4, 1)
const PIECES := {
	"town": ["granary", "door", "spill", "sheaf"],
	"harbour": ["boat", "knot", "hawser"],
	"pits": ["bier", "smoke0", "smoke1", "smoke2", "smoke3"],
	"countryside": ["sheaf", "windrow"],
	"abbey": ["tower", "tocsin", "hawser", "knot"],
}


static func cut(piece: String) -> Knife:
	if piece in Sites.POSES:
		return Sites.cut(piece)
	var k := Knife.new()
	match piece:
		"coffer": _coffer(k)
		"lid": _lid(k)
		"granary": _barn(k)
		"door": _door(k)
		"spill": _spill(k)
		"boat": _boat(k)
		"knot": _knot(k)
		"hawser": _rope(k)
		"bier": _bier(k)
		"sheaf": _sheaf(k)
		"windrow": _windrow(k)
		"tower": _tower(k)
		"tocsin": _bell(k)
	return k


## Worn to splinters on the top and the near side.
static func _beam(k: Knife, a: Vector3, b: Vector3, width: float, point := 0.06) -> void:
	Sites._timber(k, a, b, width, point, 6)
	var along := a.direction_to(b)
	var out := (Vector3.UP + Vector3.BACK).slide(along).normalized()
	var side := out.cross(along)
	var nick := out * width * 0.96
	k.sliver(a.lerp(b, 0.08) + nick, a.lerp(b, 0.65) + nick - side * width * 0.21, width * 0.27, out)
	k.sliver(a.lerp(b, 0.59) + nick + side * width * 0.32, a.lerp(b, 0.78) + nick, width * 0.16, out)


## Trunk with a rounded lid and a lock nearly as big as the Lead Rat.
static func _coffer(k: Knife) -> void:
	var front := [Vector2(-1.49, 0.08), Vector2(-1.67, 1.14), Vector2(-0.54, 1.18),
			Vector2(0.61, 1.12), Vector2(1.59, 1.2), Vector2(1.52, 0.03), Vector2(0.3, 0.13)]
	var xf := Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.78))
	for s: float in [-1, 1]:
		xf.origin.z = 0.78 * s
		k.plate(k.dark, front, xf, 0.19, INK)
		k.dark.box(Vector3(s * 1.47, 0.57, 0), Vector3(0.23, 1.08, 1.56), Basis(Vector3.BACK, -s * 0.06), INK)
		k.dark.box(Vector3(s * 1.1, 0.11, 0), Vector3(0.43, 0.3, 2.08), Basis(Vector3.UP, 0.08 * s), DARK)
		k.dark.box(Vector3(s * 1.08, 0.66, 0.87), Vector3(0.32, 1.1, 0.11), Basis(Vector3.BACK, 0.04 * s), GREY)
		for y: float in [0.35, 0.95]:
			k.marks.gem(Vector3(s * 1.08, y, 0.96), Vector3.BACK, 0.08, BONE)
		k.sliver(Vector3(s * 1.43, 1.2, 0.81), Vector3(s * 0.35, 1.16, 0.76), 0.06, Vector3.UP)
	k.dark.box(Vector3(0, 0.38, 0), Vector3(2.94, 0.56, 1.55), Basis.IDENTITY, INK)
	for q: Array in [[-0.8, 0.63, 0.22, 0.05], [0.75, 0.72, -0.5, 0.10], [0.22, 0.68, 0.48, 0.05]]:
		var v := Vector3(q[0], q[1], q[2])
		k.pale.tube([v, v + Vector3.UP * 0.17, v + Vector3.UP * 0.25], [0.18, 0.28, 0.09], LINEN, 7)
	k.sliver(Vector3(-0.98, 0.61, 0.91), Vector3(-0.13, 0.59, 0.91), 0.045, FRONT)
	k.sliver(Vector3(0.85, 0.33, 0.91), Vector3(-0.82, 0.27, 0.91), 0.041, FRONT)
	# Two sprung links trail out of the side handle.
	k.whip(k.dark, [Vector3(-1.51, 0.94, 0), Vector3(-1.96, 0.68, 0.1), Vector3(-1.89, 0.29, 0.18), Vector3(-1.48, 0.42, 0.15)], 0.12, 0.085, INK)
	k.sliver(Vector3(-1.6, 1.0, 0.08), Vector3(-2, 0.62, 0.14), 0.05, FRONT)


static func _lid(k: Knife) -> void:
	# The hinge runs through (0,0,0). Rounded like the lid of a coffin.
	var vault := [Vector2(-0.04, 0.02), Vector2(-0.01, 0.47), Vector2(0.22, 0.81),
			Vector2(0.61, 1.0), Vector2(1.09, 0.92), Vector2(1.44, 0.72),
			Vector2(1.65, 0.42), Vector2(1.71, 0.0), Vector2(0.83, -0.07)]
	k.plate(k.dark, vault, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO), 3.33, INK)
	# The underside comes into view when the lock is thrown. Iron hinges
	# cross torn strips of lining, and daylight leaks between the boards.
	k.sliver(Vector3(-1.56, -0.09, 1.49), Vector3(1.46, -0.10, 1.52), 0.077, Vector3.DOWN)
	k.sliver(Vector3(0.39, -0.15, 1.12), Vector3(-1.52, -0.14, 1.08), 0.032, Vector3.DOWN)
	k.sliver(Vector3(-0.88, -0.12, 0.33), Vector3(1.42, -0.13, 0.21), 0.061, Vector3.DOWN)
	k.sliver(Vector3(-0.08, -0.13, 1.67), Vector3(0.25, -0.14, 0.75), 0.12, Vector3.DOWN, RED)
	k.sliver(Vector3(-0.15, -0.14, 1.54), Vector3(-0.4, -0.15, 0.48), 0.077, Vector3.DOWN, RED)
	for s: float in [-1, 1]:
		var hinge := Vector3(s * 1.06, -0.14, 0.0)
		k.strap(k.marks, [hinge, hinge + Vector3(0, 0, 0.64), hinge + Vector3(s * 0.1, 0, 1.4)], [0.12, 0.1, 0], 0.05, Vector3.DOWN, LINEN)
		k.marks.gem(hinge + Vector3(0, -0.07, 0.28), Vector3.DOWN, 0.07, INK)
		var binding := []
		for v: Vector2 in vault.slice(0, 8):
			binding.append(Vector3(s * (1.1 + v.x * 0.025), v.y + 0.055, v.x))
		k.strap(k.dark, binding, [0.15, 0.17, 0.17, 0.16, 0.14, 0.16, 0.18, 0.14], 0.09, Vector3.UP + Vector3.BACK * 0.25, GREY)
		for i in [3, 5]:
			k.marks.gem(binding[i] + Vector3(0, 0.08, 0.05), FRONT, 0.094, BONE)
		k.sliver(binding[3] + Vector3(-0.11, 0.07, 0), binding[5] + Vector3(-0.10, 0.06, 0.03), 0.062, FRONT)
	for v: Array in [[-0.92, 0.55, 0.33, 0.06], [-0.49, 0.86, 0.91, 0.038], [-1.62, 1.24, -1.32, 0.05], [0.51, 1.4, 1.36, 0.065]]:
		var y: float = 1.015 - 0.16 * (v[1] - 0.61) - maxf(0, v[1] - 1.08) * 0.42
		k.sliver(Vector3(v[0], y, v[1]), Vector3(v[2], y + 0.03, v[1] - 0.06), v[3], FRONT)
	# Fluted lockplate, bitten out around one keyhole.
	var lock := Transform3D(Basis(Vector3.RIGHT, -0.39), Vector3(0.04, 0.08, 1.84))
	k.plate(k.pale, [Vector2(-0.42, 0.14), Vector2(-0.3, 0.45), Vector2(0.22, 0.52),
			Vector2(0.43, 0.27), Vector2(0.35, -0.3), Vector2(0, -0.62), Vector2(-0.38, -0.37)], lock, 0.13, BONE)
	k.marks.gem(lock * Vector3(0, 0.14, 0.1), lock.basis.z, 0.18, INK)
	k.plate(k.marks, [Vector2(0, 0.18), Vector2(0.13, -0.31), Vector2(-0.14, -0.26)], lock.translated_local(Vector3.BACK * 0.1), 0.02, INK)
	k.sliver(lock * Vector3(-0.29, -0.17, 0.09), lock * Vector3(0.0, -0.51, 0.09), 0.04, FRONT, RED)


## The loft bears down over two very broad doors. Wheat bound to the ridge
## tells the granary from the neighbouring town roofs even fully zoomed out.
static func _barn(k: Knife) -> void:
	var wall := [Vector2(-3.18, 0), Vector2(-3.37, 3.16), Vector2(-0.35, 5.2),
			Vector2(3.21, 3.05), Vector2(3.17, 0.0)]
	k.plate(k.dark, wall, Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.25)), 2.6, INK)
	for s: float in [-1.0, 1.0]:
		var eave := Vector3(3.72 * s, 2.76 if s < 0 else 2.95, 1.83)
		var ridge := Vector3(-0.32, 5.12, 1.53)
		var turn := Knife.set_to(eave, ridge - eave, Vector3.FORWARD * s)
		var top := eave.distance_to(ridge)
		var edge := [Vector2(-0.12, -0.16), Vector2(1.09, 0.0), Vector2(1.53, -0.13),
				Vector2(2.08, 0.11), Vector2(3.65, 0.0), Vector2(3.35, top), Vector2(-0.15, top + 0.06)]
		# Both pitches recede toward -Z.
		if s < 0:
			for i in edge.size():
				edge[i].x = -edge[i].x
		k.plate(k.dark, edge, turn, 0.29, DARK)
		for cut_: Array in [[0.04, 0.09, 0.67, 0.09], [0.24, 0.28, 0.88, 0.06], [0.51, 0.07, 0.41, 0.043],
				[1.16, 0.53, 0.81, 0.06], [2.78, 0.3, 0.72, 0.04], [3.15, 0.18, 0.85, 0.085]]:
			var a := turn * Vector3(cut_[0] * s, top * cut_[1], 0.18)
			var b := turn * Vector3((cut_[0] + 0.12) * s, top * cut_[2], 0.18)
			k.sliver(a, b, cut_[3], turn.basis.z)
		_beam(k, eave, ridge + Vector3(-s * 0.44, 0.32, 0), 0.19)
		_beam(k, Vector3(s * 3.21, 0, 1.51), Vector3(s * 3.07, 3.38, 1.34), 0.26)
		k.dark.tube([Vector3(s * 2.99, 2.98, 1.56), Vector3(s * 1.63, 3.98, 1.61)], [0.16, 0.12], INK)
	_beam(k, Vector3(-3.51, 2.85, 1.52), Vector3(3.46, 2.99, 1.57), 0.24)
	_beam(k, Vector3(-0.35, 5.26, -1.95), Vector3(-0.28, 5.29, 2.37), 0.2)
	# The wind has taken one end of the little red pennon.
	k.strap(k.dark, [Vector3(-0.37, 5.52, 1.7), Vector3(0.51, 5.92, 1.5), Vector3(1.1, 5.81, 1.3), Vector3(1.86, 6.15, 1.42)], [0.25, 0.33, 0.15, 0], 0.07, FRONT, INK)
	k.sliver(Vector3(-0.35, 5.58, 1.78), Vector3(1.53, 6.05, 1.47), 0.14, FRONT, RED, Vector3.UP * 0.18)
	Sites._cobbles(k, 3.5, 1.76, 11)


static func _door(k: Knife) -> void:
	var side := [Vector2(-1.43, 0.05), Vector2(-1.51, 2.64), Vector2(0.46, 2.79),
			Vector2(1.42, 2.61), Vector2(1.55, 0), Vector2(-0.78, 0.11)]
	k.plate(k.dark, side, Transform3D.IDENTITY, 0.18, DARK)
	for v: Array in [[-1.09, 0.1, 2.05, 0.075], [-0.83, 0.61, 2.63, 0.035], [0.14, 0.2, 1.26, 0.06],
			[0.87, 0.65, 2.51, 0.09], [1.12, 1.22, 2.39, 0.04]]:
		k.sliver(Vector3(v[0], v[1], 0.13), Vector3(v[0] + 0.04, v[2], 0.13), v[3], FRONT)
	_beam(k, Vector3(-1.54, 0.55, 0.21), Vector3(1.46, 0.43, 0.19), 0.16)
	_beam(k, Vector3(-1.49, 2.25, 0.2), Vector3(1.48, 2.38, 0.22), 0.14)
	_beam(k, Vector3(-1.33, 0.35, 0.37), Vector3(1.21, 2.64, 0.4), 0.23)
	k.sliver(Vector3(-1.01, 0.67, 0.61), Vector3(1.04, 2.57, 0.62), 0.08, FRONT, RED)


static func _spill(k: Knife) -> void:
	# Two sacks, pinched at the neck, and a black rat spilling with the grain.
	for s: float in [-1.0, 1.0]:
		var a := Vector3(s * 0.51, 0, s * 0.26)
		var h := Knife.Hide.new([a, a + Vector3(0, 0.49, 0.14), a + Vector3(-0.09, 1.13, -0.1),
				a + Vector3(0.12, 1.48, 0), a + Vector3(0.28, 1.75, 0.02)], [0.48, 0.64, 0.56, 0.14, 0.37])
		k.skin(k.dark, h, 9, INK)
		k.crest(h, 0.78, 2.72, -0.75, -0.2, 0.23)
		k.gouge(h, Vector2(1.34, 0.04), Vector2(2.85, 0.1), 0.044)
		k.crest(h, 2.92, 3.0, -1.7, 1.35, 0.22, LINEN)
	Sites._rat(k, Vector3(0.4, 0.4, 0.98), Vector3.RIGHT, Vector3.UP, 0.54, Vector3(-0.87, 0.08, 1.11))
	for i in 12:
		var place := Vector3(0.96 * sin(2.4 * i), 0.079, 0.76 + 0.8 * cos(i * 3.8))
		k.pale.gem(place, Vector3.UP, 0.055 + 0.04 * sin(4.2 * i), LINEN)


## A patched lateen pulling against her three moorings. The hollow of the
## hull is open, with two thwarts and an oar tucked under the gunwale.
static func _boat(k: Knife) -> void:
	var plan := [[-2.55, 0.54, 1.34], [-1.77, 1.03, 1.07], [-0.71, 1.15, 0.98],
			[0.68, 0.99, 1.02], [1.73, 0.61, 1.27], [2.83, 0.06, 1.78]]
	for side: float in [-1, 1]:
		var rail := []
		for i in plan.size():
			var v: Array = plan[i]
			var lip := Vector3(v[0], v[2], side * v[1])
			var foot := Vector3(v[0] * 0.86, -0.22, side * v[1] * 0.5)
			if i:
				var p: Array = plan[i - 1]
				var last := Vector3(p[0] * 0.86, -0.22, side * p[1] * 0.5)
				var high: Vector3 = rail[-1]
				k.dark.quad(foot, last, high, lip, INK, Vector3.ZERO)
				k.dark.quad(foot, last, high, lip, DARK, Vector3(0, 0, side * 2.0))
				k.dark.quad(foot, last, Vector3(last.x, -0.22, 0), Vector3(foot.x, -0.22, 0), DARK, Vector3.DOWN)
				if i != 3:
					k.sliver(high + Vector3.UP * 0.14, lip + Vector3.UP * 0.13, 0.075, Vector3.UP)
			rail.append(lip)
		k.dark.tube(rail, [0.19, 0.16, 0.14, 0.13, 0.14, 0.21], INK, 6)
	k.dark.quad(Vector3(-2.54, 1.35, -0.54), Vector3(-2.54, 1.35, 0.54), Vector3(-2.2, -0.25, 0.28), Vector3(-2.2, -0.25, -0.28), DARK, Vector3.LEFT * 3)
	_beam(k, Vector3(-1.5, 0.73, -1), Vector3(-1.65, 0.83, 1), 0.17)
	_beam(k, Vector3(1, 0.7, -0.75), Vector3(1.05, 0.85, 0.82), 0.14)
	_beam(k, Vector3(-2.2, 1.34, 1.12), Vector3(2.49, 0.94, 0.38), 0.11)
	_beam(k, Vector3(-0.15, 0.1, 0), Vector3(0.13, 4.99, -0.34), 0.17)
	_beam(k, Vector3(-2.07, 4.88, -0.09), Vector3(2.36, 1.84, -0.12), 0.14)
	var sail := Transform3D(Basis(Vector3.RIGHT, -0.19), Vector3(0, 1.55, 0.51))
	k.plate(k.dark, [Vector2(-1.87, 3.27), Vector2(0.48, 1.79), Vector2(2.04, 0.37), Vector2(1.47, 0.24),
			Vector2(0.8, 0.41), Vector2(1.0, 0.17), Vector2(-0.05, -0.18), Vector2(-0.83, -0.02),
			Vector2(-1.91, -0.23), Vector2(-1.57, 0.59), Vector2(-1.52, 1.87)], sail, 0.15, INK)
	# The basin may face either way. Ink both sides of the patched cloth.
	for side: float in [-1, 1]:
		var out := sail.basis.z * side
		var z := 0.11 * side
		for v: Array in [[-1.42, 2.79, 1.68, 0.45, 0.09], [-1.17, 2.32, 0.36, 1.24, 0.04], [-1.49, 2.62, -1.32, 0.54, 0.07],
				[-1.28, 2.09, -1.06, 1.37, 0.046], [-1.57, 0.18, 0.91, 0.3, 0.08], [-1.51, 0.0, -0.88, 0.17, 0.043]]:
			k.sliver(sail * Vector3(v[0], v[1], z), sail * Vector3(v[2], v[3], z), v[4], out)
		k.sliver(sail * Vector3(-0.86, 1.82, z), sail * Vector3(-0.03, 0.4, z), 0.19, out, RED)
		k.sliver(sail * Vector3(-1.17, 0.91, z), sail * Vector3(0.35, 1.39, z), 0.14, out, RED)
	k.whip(k.dark, [Vector3(-2.3, 1.41, 0.19), Vector3(-2.55, 3.16, -0.02), Vector3(-1.89, 4.96, -0.12)], 0.075, 0.045, INK)
	k.whip(k.dark, [Vector3(0.14, 4.72, -0.29), Vector3(1.47, 3.08, -0.76), Vector3(2.91, 1.49, 0)], 0.08, 0.055, INK)


## A hitch in a torn cord, red where the rats are to bite.
static func _knot(k: Knife) -> void:
	_beam(k, Vector3(0.07, 0, 0), Vector3(-0.15, 1.72, 0.1), 0.28, 0.01)
	_beam(k, Vector3(-0.72, 1.34, 0.12), Vector3(0.65, 1.21, 0.01), 0.18)
	for i in 2:
		var path := []
		for j in 10:
			var a := j * TAU / 9.0
			path.append(Vector3(0.47 * cos(a) - 0.03, 0.77 + 0.27 * i + 0.15 * cos(a + i), 0.42 * sin(a)))
		k.pale.tube(path, Knife.taper(0.15, 0.11, 10), LINEN, 5)
	k.whip(k.dark, [Vector3(-0.36, 0.89, 0.25), Vector3(-0.62, 0.53, 0.52), Vector3(-0.24, 0.18, 0.88), Vector3(0.69, 0.05, 0.95)], 0.16, 0.04, DARK)
	k.strap(k.marks, [Vector3(-0.09, 1.22, 0.49), Vector3(0.1, 0.66, 0.52), Vector3(0.58, 0.17, 0.53)], [0.17, 0.21, 0], 0.04, FRONT, RED)


## Unit length between the ends. Separate links of hemp in the cut line.
static func _rope(k: Knife) -> void:
	k.dark.tube([Vector3(0, 0, -0.5), Vector3(0, 0, 0.5)], [0.12, 0.115], INK, 6)
	for v: Array in [[-0.45, -0.23], [-0.19, 0.17], [0.28, 0.37]]:
		k.sliver(Vector3(-0.05, 0.105, v[0]), Vector3(0.04, 0.115, v[1]), 0.05, Vector3.UP)


## A fire made of the town's dead. Unlike the Bonfire's upright wheel this
## lies low and broad, a litter borne by four crooked posts.
static func _bier(k: Knife) -> void:
	for i in 4:
		var x := 1.63 if i % 2 else -1.73
		var z := 1.31 if i < 2 else -1.18
		_beam(k, Vector3(x, 0, z), Vector3(x * 0.87, [2.5, 2.1, 3.88, 3.15][i], z * 0.84), 0.23, 0.23)
		_beam(k, Vector3(-2.28, 0.35 + i * 0.29, z), Vector3(2.13, 0.59 + i * 0.22, z * 0.77), 0.21)
	for i in 6:
		var x := (i - 2.5) * 0.62
		_beam(k, Vector3(x, 1.02, -1.34), Vector3(x + 0.21, 1.39, 1.55 + 0.31 * sin(i * 5.2)), 0.34, 0.14)
	# Rib bones tied to a black shroud, raised on the carrying poles.
	var h := Knife.Hide.new([Vector3(-1.5, 1.79, 0), Vector3(-0.9, 1.9, 0.19), Vector3(-0.3, 1.84, 0.11),
			Vector3(0.56, 1.87, 0.17), Vector3(1.55, 1.79, 0.01)], [0.28, 0.69, 0.43, 0.38, 0.26], 0.17, 3, Callable(), Vector3.UP)
	k.skin(k.dark, h, 11, INK)
	for rib: Array in [[0.38, -1.3, 0.54, 0.09], [0.75, -1.7, 0.75, 0.11], [1.21, -1.61, 0.93, 0.08], [1.54, -1.29, 0.51, 0.055], [3.19, -1.9, 1.5, 0.07]]:
		k.gouge(h, Vector2(rib[0], rib[1]), Vector2(rib[0] + 0.12, rib[2]), rib[3])
	Sites._skull(k, Vector3(-1.67, 2.05, 0.24), Vector3(-0.47, 0.7, 1), 0.57)
	Sites._skull(k, Vector3(0.8, 0.52, 1.43), Vector3(0.44, 0.72, 1), 0.34)
	k.whip(k.pale, [Vector3(1.7, 2.64, -1.14), Vector3(0.86, 2.33, -1.04), Vector3(0.02, 2.5, -0.9), Vector3(-1.5, 3.42, -1.0)], 0.083, 0.065, LINEN)
	Sites._cobbles(k, 2.3, 1.7, 9)


## Ears lean into the wind in three clumps. One broad binding frays on
## the ground. The runner breaks them down into the stubble as he passes.
static func _sheaf(k: Knife) -> void:
	var h := Knife.Hide.new([Vector3(0, 0.03, 0), Vector3(0.06, 0.61, 0), Vector3(0, 1.22, 0),
			Vector3(-0.17, 1.83, 0.1), Vector3(-0.18, 2.22, 0)], [0.83, 0.51, 0.32, 0.54, 0.45], -0.11)
	k.skin(k.dark, h, 10, INK)
	for a: Array in [[0.11, -0.93, 0.073], [0.39, -0.51, 0.044], [0.05, 0.48, 0.10], [0.02, 0.92, 0.05]]:
		k.gouge(h, Vector2(a[0], a[1]), Vector2(1.74, a[1] - 0.17), a[2])
	for ear: Array in [[-1.08, 2.73, -0.12, 0.18], [-0.64, 3.15, 0.31, 0.21], [-0.43, 2.44, 0.28, 0.15],
			[-0.22, 3.51, 0.09, 0.25], [0.15, 3.28, -0.17, 0.17], [0.48, 2.68, 0.14, 0.21], [0.78, 2.59, 0.04, 0.14]]:
		var tip := Vector3(ear[0], ear[1], ear[2])
		var mid := Vector3(0, 1.0, 0).lerp(tip, 0.72)
		k.dark.tube([Vector3(0, 1, 0), mid, mid.lerp(tip, 0.54), tip + Vector3(-0.15, 0.28, 0)], [0.12, ear[3], ear[3] * 0.86, 0.01], INK, 5)
		k.sliver(mid + FRONT * ear[3] * 1.12, tip + Vector3(-0.09, 0.1, 0.16), ear[3] * 0.61, FRONT)
		k.sliver(mid.lerp(tip, 0.2) + FRONT * ear[3], mid.lerp(tip, 0.49) + Vector3(-0.18, 0.0, 0.15), 0.065, FRONT, LINEN)
	k.gouge(h, Vector2(1.87, -1.75), Vector2(2.4, 1.8), 0.14, LINEN, 0.21, 0.06)
	k.gouge(h, Vector2(1.68, -1.0), Vector2(1.95, 1.19), 0.058, BONE)
	k.strap(k.marks, [Vector3(-0.24, 1.37, 0.44), Vector3(0.36, 1.08, 0.46), Vector3(0.72, 0.38, 0.58)], [0.11, 0.14, 0], 0.06, FRONT, RED)


static func _windrow(k: Knife) -> void:
	for v: Array in [[-1.14, 1.13, -0.62], [-0.81, 0.67, -0.49], [-0.67, 1.37, 0.05], [-0.15, 0.91, 0.11],
			[0.52, 1.22, -0.09], [0.66, 0.82, -0.4], [1.1, 1.53, -0.39], [1.28, 0.71, -0.3]]:
		var foot := Vector3(v[0], -0.1, v[2] * 0.42)
		var tip := foot + Vector3(v[2], v[1], v[2])
		k.dark.tube([foot, foot.lerp(tip, 0.7), tip], [0.13, 0.14, 0], INK, 5)
		k.sliver(foot + Vector3.UP * 0.25 + FRONT * 0.13, tip, 0.045, FRONT)


## Two trestles splay under the weight of the bell. Its yoke has wrenched
## loose at one end. The swallow-tailed roof is open in the middle.
static func _tower(k: Knife) -> void:
	for s: float in [-1.0, 1.0]:
		var head := Vector3(s * 1.95 - 0.21, 4.96 + s * 0.22, 0)
		for z: float in [-1.17, 1.24]:
			var foot := Vector3(2.13 * s, 0.03, z)
			_beam(k, foot, head + Vector3(0.0, 0.48, z * 0.2), 0.31)
			_beam(k, foot + Vector3(0.69 * s, 0, z * 0.28), foot.lerp(head, 0.29), 0.2)
		_beam(k, head - Vector3.UP, Vector3(0.79 * s, 5.08, 0.06), 0.21)
		var ridge := Vector3(-0.54, 6.55, -0.47)
		var lip := Vector3(2.96 * s, 4.89 + s * 0.19, 0)
		_beam(k, lip, ridge, 0.28)
		_beam(k, lip + Vector3.FORWARD, ridge + Vector3.FORWARD, 0.19)
		for i in 4:
			var tip := lip.lerp(ridge, 0.09 + i * 0.25)
			k.dark.tube([tip + Vector3(0, 0.08, -1.26), tip + Vector3.UP * 0.08, tip + Vector3(0.03, -0.16, 0.48 + 0.23 * sin(2.3 * i))], [0.43, 0.39, 0.09], DARK, 6)
	_beam(k, Vector3(-2.76, 4.8, 0.15), Vector3(2.46, 5.27, 0.19), 0.29)
	_beam(k, Vector3(-0.51, 6.19, 0), Vector3(-0.74, 8.44, -0.12), 0.13)
	_beam(k, Vector3(-1.46, 7.5, 0), Vector3(-0.01, 7.66, 0.02), 0.12)
	Sites._crow(k, Vector3(2.51, 5.34, 0.4), 0.83, false, -1.0)
	Sites._cobbles(k, 2.55, 1.71, 8)


static func _bell(k: Knife) -> void:
	# Facing the ground, flaring like a black flower fastened to a pale lip.
	var h := Knife.Hide.new([Vector3(0, 0, 0), Vector3(0, -0.37, 0), Vector3(0, -0.58, 0),
			Vector3(0, -1.33, 0), Vector3(0, -2.02, 0), Vector3(0, -2.5, 0), Vector3(0, -2.71, 0)],
			[0.18, 0.51, 0.76, 0.89, 1.07, 1.45, 1.5])
	k.skin(k.dark, h, 16, INK)
	for v: Array in [[1.63, -1.26, 4.88, -1.13, 0.13], [1.78, -0.95, 4.1, -0.82, 0.058],
			[2.15, -0.63, 3.17, -0.58, 0.04], [3.68, 1.16, 4.82, 1.28, 0.086]]:
		k.gouge(h, Vector2(v[0], v[1]), Vector2(v[2], v[3]), v[4])
	k.gouge(h, Vector2(2.07, -1.36), Vector2(2.23, 1.49), 0.095, BONE)
	k.gouge(h, Vector2(4.44, -1.67), Vector2(4.23, 0.94), 0.084, BONE)
	k.gouge(h, Vector2(4.99, -1.38), Vector2(5.34, 1.63), 0.19, LINEN)
	k.gouge(h, Vector2(5.76, -1.09), Vector2(5.83, 0.12), 0.066, BONE)
	k.gouge(h, Vector2(2.7, 0.56), Vector2(3.43, 0.68), 0.12, LINEN)
	# Split from the lower lip.
	k.gouge(h, Vector2(5.96, 0.5), Vector2(5.1, 0.38), 0.084, INK, 0.0, 0.08)
	k.gouge(h, Vector2(5.17, 0.38), Vector2(4.29, 0.68), 0.088, RED, 0.0, 0.095)
	k.dark.tube([Vector3(0, -2.55, 0), Vector3(-0.07, -3.1, 0.15)], [0.14, 0.17], DARK, 6)
	k.pale.tube([Vector3(-0.07, -2.95, 0.15), Vector3(-0.12, -3.31, 0.23), Vector3(-0.05, -3.55, 0.2)], [0.13, 0.38, 0.19], BONE, 8)
