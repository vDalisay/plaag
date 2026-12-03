extends RefCounted
## What the pox grows, cut as blocks: sores in four drawings from blister to husk,
## the bladder a sick body becomes, the mother sore that beats under the cobbles,
## and beside them the open grave, the dead cart and the boards of a Quarantine.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const BONE := Shrouds.BONE
const LINEN := Shrouds.LINEN
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED

const SORES := 4                # blister, swollen, ripe, split
const MOTHERS := 3              # drawn in, at rest, swollen
const SIDES := 28


## A place on a swelling one wide: `t` 0 at the ground, 1 at its head.
static func _swell(a: float, t: float, high: float, seed_value: float, fat := 0.72) -> Vector3:
	var lump := 1.0 + 0.10 * sin(a * 3.0 + seed_value) + 0.06 * sin(a * 5.0 + seed_value * 2.3)
	var r := pow(cos(t * PI * 0.5), fat) * lerpf(lump, 1.0, t)
	# The belly overhangs its foot a little, as a full thing does.
	r *= 1.0 + 0.16 * sin(minf(1.0, t / 0.45) * PI)
	var lean := 0.10 * t * t
	return Vector3(cos(a) * r - lean, high * sin(t * PI * 0.5), sin(a) * r - lean * 0.6)


## One swelling: black at the foot, inflamed above, a bone head on it, the light
## of the page on its shoulder and the skin stretched round its foot.
static func _boil(b: RefCounted, trim: RefCounted, at: Vector3, size: float, high: float, seed_value: float, red_from: float, head: float, stretch := 12) -> void:
	var rows := 15
	for k in SIDES:
		var a0 := TAU * k / SIDES
		var a1 := TAU * (k + 1) / SIDES
		for i in rows:
			var t0 := i / float(rows)
			var t1 := (i + 1) / float(rows)
			var mid := (t0 + t1) * 0.5
			# The inflammation climbs down the sides in tongues.
			var tongue := red_from + 0.11 * sin(a0 * 4.0 + seed_value) + 0.09 * sin(a0 * 7.0 + seed_value * 1.7)
			var top := head + 0.020 * sin(a0 * 2.0 + seed_value * 2.0)
			var ink := INK
			if mid > top:
				ink = BONE
			elif mid > top - 0.075:
				ink = INK
			elif mid > tongue:
				ink = RED
			b.quad(at + _swell(a0, t0, high, seed_value) * size, at + _swell(a1, t0, high, seed_value) * size, at + _swell(a1, t1, high, seed_value) * size, at + _swell(a0, t1, high, seed_value) * size, ink, at + Vector3.UP * high * size * 0.3)
	# The skin cracks from its head, and small ones stand round the great one.
	if head < 1.0:
		for k in 7:
			var a := TAU * (k + 0.35 * sin(k * 2.3 + seed_value)) / 7.0
			var last: Array[Vector3] = []
			for i in 5:
				var u := i / 4.0
				var t := lerpf(head - 0.15, red_from + 0.12 + 0.10 * sin(k * 1.9 + seed_value), u)
				var w := 0.095 * sin(PI * (0.12 + 0.86 * u)) * (1.0 - 0.6 * u) + 0.006
				var bend := a + 0.14 * sin(u * 5.0 + k)
				var row: Array[Vector3] = [at + _swell(bend - w, t, high, seed_value) * size * 1.015, at + _swell(bend + w, t, high, seed_value) * size * 1.015]
				if i:
					trim.quad(last[0], row[0], row[1], last[1], INK, at - Vector3.UP * size)
				last = row
		for k in 6:
			var a := seed_value * 1.3 + k * 2.4
			var p := _swell(a, 0.42 + 0.22 * sin(k * 2.9 + seed_value), high, seed_value)
			var out := (p - Vector3(0, high * 0.25, 0)).normalized()
			trim.gem(at + p * size, out, (0.11 + 0.04 * sin(k * 1.7)) * size * 1.55, INK)
			trim.gem(at + p * size * 1.03, out, (0.11 + 0.04 * sin(k * 1.7)) * size, BONE)
	# A cut of light on the shoulder turned to the page, and two short ones beside it.
	for cut: Array in [[3.5, 0.95, 0.34, 0.085], [3.9, 0.45, 0.48, 0.06], [2.7, 0.35, 0.30, 0.055]]:
		var last: Array[Vector3] = []
		for i in 6:
			var t := i / 5.0
			var a: float = cut[0] + (t - 0.5) * cut[1]
			var w: float = cut[3] * sin(PI * (0.08 + 0.84 * t))
			var row: Array[Vector3] = [at + _swell(a, cut[2] - w, high, seed_value) * size * 1.02, at + _swell(a, cut[2] + w, high, seed_value) * size * 1.02]
			if i:
				trim.quad(last[0], row[0], row[1], last[1], BONE, at - Vector3.UP * size)
			last = row
	# The skin is pulled tight all round it.
	for k in stretch:
		var a := TAU * (k + 0.3 * sin(k * 2.1 + seed_value)) / stretch
		var out := Vector3(cos(a), 0, sin(a))
		var across := Vector3(-out.z, 0, out.x)
		var far := 1.30 + 0.22 * sin(k * 3.7 + seed_value)
		trim.tri(at + (out * 1.02 + across * 0.085 + Vector3.UP * 0.04) * size, at + (out * 1.02 - across * 0.085 + Vector3.UP * 0.04) * size, at + (out * far + Vector3.UP * 0.02) * size, INK, at - Vector3.UP * size)
		trim.tri(at + (out * 0.98 + across * 0.05 + Vector3.UP * 0.10) * size, at + (out * 0.98 - across * 0.05 + Vector3.UP * 0.10) * size, at + (out * (far - 0.14) + Vector3.UP * 0.05) * size, BONE if k % 2 else INK, at - Vector3.UP * size)


static func sore(figures: Node, stage: int) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	match stage:
		0:
			_boil(b, trim, Vector3.ZERO, 0.72, 0.42, 0.4, 0.62, 2.0, 9)
		1:
			_boil(b, trim, Vector3.ZERO, 0.92, 0.80, 1.3, 0.40, 0.93)
			_boil(b, trim, Vector3(0.85, 0, 0.42), 0.36, 0.62, 2.0, 0.50, 2.0, 0)
		2:
			_boil(b, trim, Vector3.ZERO, 1.0, 1.06, 2.2, 0.28, 0.87)
			_boil(b, trim, Vector3(0.92, 0, 0.46), 0.52, 0.85, 0.8, 0.36, 0.89, 0)
			_boil(b, trim, Vector3(-0.72, 0, 0.78), 0.40, 0.80, 3.1, 0.40, 0.90, 0)
			_boil(b, trim, Vector3(0.28, 0, -1.02), 0.34, 0.75, 1.9, 0.5, 2.0, 0)
		3:
			_husk(b, trim)
	var mesh := ArrayMesh.new()
	b.commit(mesh, figures.ink(Color.WHITE, BONE, 0.075))
	trim.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	return mesh


## Split: the skin laid back in flaps round a red hole.
static func _husk(b: RefCounted, trim: RefCounted) -> void:
	var flaps := 8
	for k in flaps:
		var a := TAU * (k + 0.25 * sin(k * 2.7)) / flaps
		var wide := TAU / flaps * 0.46
		var long := 1.35 + 0.35 * sin(k * 1.9 + 0.6)
		var l := Vector3(cos(a - wide), 0, sin(a - wide))
		var r := Vector3(cos(a + wide), 0, sin(a + wide))
		var m := Vector3(cos(a), 0, sin(a))
		var top := [l * 0.62 + Vector3.UP * 0.34, r * 0.62 + Vector3.UP * 0.34]
		var bend := [l * 0.98 + Vector3.UP * 0.42, r * 0.98 + Vector3.UP * 0.42]
		var tip := m * long + Vector3.UP * 0.05
		b.quad(top[0], top[1], bend[1], bend[0], INK, Vector3(0, -2, 0))
		b.tri(bend[0], bend[1], tip, INK, Vector3(0, -2, 0))
		trim.tri(top[0].lerp(bend[0], 0.4) * 1.01 + Vector3.UP * 0.03, top[1].lerp(bend[1], 0.4) * 1.01 + Vector3.UP * 0.03, m * (long - 0.28) + Vector3.UP * 0.27, RED, Vector3(0, -2, 0))
		b.tri(top[0], top[1], m * 0.5, INK, Vector3(0, -2, 0))
	for k in SIDES:
		var a0 := TAU * k / SIDES
		var a1 := TAU * (k + 1) / SIDES
		var p0 := Vector3(cos(a0), 0, sin(a0))
		var p1 := Vector3(cos(a1), 0, sin(a1))
		trim.quad(p0 * 0.64 + Vector3.UP * 0.36, p1 * 0.64 + Vector3.UP * 0.36, p1 * 0.40 + Vector3.UP * 0.14, p0 * 0.40 + Vector3.UP * 0.14, RED if k % 4 else INK, Vector3(0, -2, 0))
		trim.tri(p0 * 0.40 + Vector3.UP * 0.14, p1 * 0.40 + Vector3.UP * 0.14, Vector3.UP * 0.05, INK, Vector3(0, -2, 0))


## What comes out of one as it splits, in three drawings: up, over, and down again.
static func spurt(figures: Node, pose: int) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var drops := Shrouds.Block.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 30 + pose
	var arms := 11
	for k in arms:
		var a := TAU * (k + rng.randf_range(0.1, 0.9)) / arms
		var out := Vector3(cos(a), 0, sin(a))
		var long := rng.randf_range(0.8, 1.35)
		var ink := RED if k % 3 else INK
		match pose:
			0:
				b.tube([out * 0.25, out * 0.45 + Vector3.UP * 0.9 * long, out * 0.85 + Vector3.UP * 1.9 * long, out * 1.15 + Vector3.UP * 2.2 * long], [0.30, 0.24, 0.13, 0.01], ink, 5)
			1:
				b.tube([out * 0.7 + Vector3.UP * 0.5, out * 1.3 * long + Vector3.UP * 1.7, out * 2.1 * long + Vector3.UP * 1.9, out * 2.7 * long + Vector3.UP * 1.1], [0.02, 0.20, 0.17, 0.01], ink, 5)
				drops.gem(out * 2.9 * long + Vector3.UP * 0.7, Vector3.UP, 0.15, BONE if k % 2 else RED)
			2:
				b.tube([out * 2.2 * long + Vector3.UP * 0.9, out * 2.7 * long + Vector3.UP * 0.6, out * 3.1 * long + Vector3.UP * 0.05], [0.01, 0.13, 0.02], ink, 4)
				drops.gem(out * 3.3 * long + Vector3.UP * 0.1, Vector3.UP, 0.17, RED)
	if pose == 0:
		for k in 7:
			var a := TAU * k / 7.0 + 0.2
			var out := Vector3(cos(a), 0, sin(a))
			drops.tube([out * 0.1, out * 0.35 + Vector3.UP * 1.2, out * 0.6 + Vector3.UP * 1.7], [0.16, 0.10, 0.01], BONE, 4)
	var mesh := ArrayMesh.new()
	b.commit(mesh, figures.ink(Color.WHITE, BONE, 0.06))
	drops.commit(mesh, figures.ink(Color.WHITE, INK, 0.035))
	return mesh


## The swollen body of somebody sick: a bladder one in radius, its skin cut with
## veins, centred on the origin. Their head and feet stick out of it.
static func bladder(figures: Node, pose: int) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var seed_value := 0.8 + 2.1 * pose
	var rows := 10
	var sides := 18
	for k in sides:
		for i in rows:
			var corner := []
			for c: Array in [[0, 0], [1, 0], [1, 1], [0, 1]]:
				corner.append(_ball(TAU * (k + c[0]) / sides, PI * (i + c[1]) / rows, seed_value))
			var a := TAU * (k + 0.5) / sides
			var down := PI * (i + 0.5) / rows
			var ink := INK
			if down < 1.25 + 0.35 * sin(a * 3.0 + seed_value) and down > 0.22:
				ink = RED
			if sin(a * 2.0 + down * 2.6 + seed_value) > 0.86:
				ink = INK
			b.quad(corner[0], corner[1], corner[2], corner[3], ink, Vector3.ZERO)
	for cut: Array in [[2.3, 0.9, 0.75, 0.10], [2.9, 0.4, 1.0, 0.07], [0.6, 0.35, 0.7, 0.05]]:
		var last: Array[Vector3] = []
		for i in 6:
			var t := i / 5.0
			var a: float = -(cut[0] + (t - 0.5) * cut[1])
			var w: float = cut[3] * sin(PI * (0.08 + 0.84 * t))
			var row: Array[Vector3] = [_ball(a, cut[2] - w, seed_value) * 1.03, _ball(a, cut[2] + w, seed_value) * 1.03]
			if i:
				trim.quad(last[0], row[0], row[1], last[1], BONE, Vector3.ZERO)
			last = row
	# Sores on it.
	for s: Array in [[0.9, 0.9, 0.20], [-0.4, 1.25, 0.16], [2.2, 1.35, 0.17], [4.2, 0.8, 0.14]]:
		var p := _ball(s[0], s[1], seed_value)
		trim.gem(p * 0.98, p.normalized(), s[2] * 1.35, INK)
		trim.gem(p * 1.04, p.normalized(), s[2], BONE)
	var mesh := ArrayMesh.new()
	b.commit(mesh, figures.ink(Color.WHITE, BONE, 0.07))
	trim.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	return mesh


static func _ball(a: float, down: float, seed_value: float) -> Vector3:
	var lump := 1.0 + 0.09 * sin(a * 2.0 + seed_value) * sin(down) + 0.07 * sin(a * 3.0 - down * 2.0 + seed_value)
	return Vector3(sin(down) * cos(a), cos(down) * 0.9, sin(down) * sin(a)) * lump


## The mother sore: cobbles heaved up in a ring, five boils grown into one in the
## middle, roots as thick as a man out of it, and rats looking out of the splits.
static func mother(figures: Node, pose: int) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var stones := Shrouds.Block.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var full: float = [0.90, 1.0, 1.13][pose]
	_boil(b, trim, Vector3(0, 0.5, -0.1), 1.12 * full, 1.0 * full, 2.2, 0.26, 0.88, 0)
	for lobe: Array in [[0.35, 1.42, 1.02, 1.4], [1.55, 1.32, 0.94, 0.6], [2.75, 1.46, 1.08, 2.6], [3.95, 1.30, 0.86, 3.3], [5.2, 1.44, 0.98, 1.0], [0.95, 2.05, 0.46, 0.2], [2.15, 2.1, 0.52, 1.9], [4.6, 2.0, 0.44, 2.4]]:
		var at: Vector3 = Vector3(cos(lobe[0]), 0, sin(lobe[0])) * lobe[1]
		_boil(b, trim, at, lobe[2] * full, 0.92 * full, lobe[3], 0.34, 0.89, 0)
	# Splits between the lobes, and what is in there.
	for k in 5:
		var a := 0.95 + TAU * k / 5.0
		var out := Vector3(cos(a), 0, sin(a))
		var across := Vector3(-out.z, 0, out.x)
		var gap := (0.10 + 0.10 * pose)
		var foot := out * 1.95 + Vector3.UP * 0.30
		var top := out * 0.95 + Vector3.UP * 1.25 * full
		trim.tri(foot - across * gap * 2.2, foot + across * gap * 2.2, top, INK, Vector3(0, -2, 0))
		for side: float in [-1.0, 1.0]:
			trim.gem(foot.lerp(top, 0.18) + across * side * 0.13 + out * 0.10, (out + Vector3.UP * 1.2).normalized(), 0.10, RED)
	# Roots.
	for k in 9:
		var a := TAU * (k + rng.randf_range(0.1, 0.9)) / 9.0
		var out := Vector3(cos(a), 0, sin(a))
		var across := Vector3(-out.z, 0, out.x)
		var long := rng.randf_range(3.4, 4.8)
		var bend := rng.randf_range(-0.8, 0.8)
		var path := []
		for i in 6:
			var t := i / 5.0
			path.append(out * lerpf(1.6, long, t) + across * (bend * t * t + 0.22 * sin(t * 7.0 + k)) + Vector3.UP * (0.36 * (1.0 - t) + 0.10))
		b.tube(path, [0.46 * full, 0.40 * full, 0.31, 0.23, 0.14, 0.02], INK, 6)
		for i in 4:
			var p: Vector3 = path[i + 1]
			var size := 0.30 - 0.05 * i
			trim.tri(p + Vector3.UP * size + across * 0.05 - out * 0.2, p + Vector3.UP * size - across * 0.05 - out * 0.2, p + Vector3.UP * size * 0.9 + out * 0.25, RED if (i + k) % 2 else BONE, p - Vector3.UP * 3.0)
	# The street it came up through.
	for k in 34:
		var a := TAU * (k + rng.randf_range(0.0, 0.7)) / 34.0
		var out := Vector3(cos(a), 0, sin(a))
		var far := rng.randf_range(2.35, 3.15) * lerpf(1.0, full, 0.6)
		var size := Vector3(rng.randf_range(0.34, 0.60), rng.randf_range(0.28, 0.44), rng.randf_range(0.34, 0.56))
		var turn := Basis(Vector3.UP, -a) * Basis(Vector3.BACK, rng.randf_range(0.35, 0.95)) * Basis(Vector3.UP, rng.randf_range(-0.6, 0.6))
		stones.box(out * far + Vector3.UP * (0.28 + 0.30 * (3.2 - far) * full), size, turn, [LINEN, GREY, BONE][k % 3])
	var mesh := ArrayMesh.new()
	b.commit(mesh, figures.ink(Color.WHITE, BONE, 0.10))
	trim.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	stones.commit(mesh, figures.ink(Color.WHITE, INK, 0.06))
	return mesh


## A grave broken open: a black hole the shape of a coffin, the earth thrown up
## round it and its cross knocked over. Its head is at -Z.
static func grave(figures: Node) -> ArrayMesh:
	var earth := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var shape: Array[Vector3] = []
	for p: Vector2 in [Vector2(-0.42, -1.75), Vector2(0.42, -1.75), Vector2(0.95, -0.85), Vector2(0.78, 0.5), Vector2(0.46, 1.75), Vector2(-0.46, 1.75), Vector2(-0.78, 0.5), Vector2(-0.95, -0.85)]:
		shape.append(Vector3(p.x, 0.10, p.y))
	for k in shape.size():
		var p := shape[k]
		var q := shape[(k + 1) % shape.size()]
		trim.tri(Vector3(0, 0.10, 0), p, q, INK, Vector3(0, -4, 0))
		# A lip of red clay, then the thrown earth.
		var out := ((p + q) * 0.5 * Vector3(1, 0, 1)).normalized()
		trim.quad(p, q, q + out * 0.16 + Vector3.UP * 0.18, p + out * 0.16 + Vector3.UP * 0.18, RED if k % 2 else FUR, Vector3(0, -4, 0))
		trim.quad(p + out * 0.16 + Vector3.UP * 0.18, q + out * 0.16 + Vector3.UP * 0.18, q + out * 0.26 + Vector3.UP * 0.18, p + out * 0.26 + Vector3.UP * 0.18, BONE, Vector3(0, -4, 0))
	for k in 26:
		var a := TAU * (k + rng.randf_range(0.0, 0.8)) / 26.0
		var at := Vector3(cos(a) * rng.randf_range(1.2, 1.75), 0, sin(a) * rng.randf_range(1.95, 2.5))
		var size := rng.randf_range(0.26, 0.55)
		earth.gem(at + Vector3.UP * 0.02, Vector3(0.1, 1.0, 0.05).normalized(), size, [INK, FUR, INK, GREY][k % 4])
		trim.tri(at + Vector3(-0.3, 0.62, 0.0) * size, at + Vector3(0.05, 0.70, -0.16) * size, at + Vector3(-0.42, 0.30, 0.40) * size, BONE, at - Vector3.UP * 2.0)
	var tip := Basis(Vector3.BACK, 0.5) * Basis(Vector3.RIGHT, -0.35)
	trim.box(Vector3(0.25, 0.85, -2.3), Vector3(0.24, 1.9, 0.2), tip, BONE)
	trim.box(Vector3(0.25, 0.85, -2.3) + tip * Vector3(0, 0.30, 0), Vector3(1.05, 0.24, 0.22), tip, BONE)
	var mesh := ArrayMesh.new()
	earth.commit(mesh, figures.ink(Color.WHITE, BONE, 0.06))
	trim.commit(mesh, figures.ink(Color.WHITE, INK, 0.05))
	return mesh


## The dead cart, drawn along -Z: slats, two great wheels, a lantern that is out.
static func cart(figures: Node) -> ArrayMesh:
	var wood := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	wood.box(Vector3(0, 1.0, 0.2), Vector3(2.3, 0.22, 3.6), Basis.IDENTITY, FUR)
	for side: float in [-1.0, 1.0]:
		for k in 4:
			wood.box(Vector3(side * 1.18, 1.42, -1.35 + k * 1.03), Vector3(0.18, 0.85, 0.22), Basis(Vector3.BACK, -side * 0.12), INK)
		wood.box(Vector3(side * 1.24, 1.84, 0.2), Vector3(0.2, 0.18, 3.8), Basis.IDENTITY, FUR)
		trim.box(Vector3(side * 1.24, 1.95, 0.2), Vector3(0.16, 0.05, 3.7), Basis.IDENTITY, BONE)
		trim.box(Vector3(side * 1.32, 1.45, 0.2), Vector3(0.05, 0.09, 3.5), Basis.IDENTITY, LINEN)
		# The shafts.
		wood.tube([Vector3(side * 0.8, 1.0, -1.4), Vector3(side * 0.75, 1.05, -2.6), Vector3(side * 0.55, 0.9, -4.2)], [0.13, 0.12, 0.08], FUR, 5)
		# Wheels, tilted so that the page sees their spokes.
		var hub := Vector3(side * 1.62, 0.95, 0.35)
		var lie := Basis(Vector3.BACK, side * 0.55)
		var last := Vector3.ZERO
		for k in 15:
			var a := TAU * k / 14.0
			var p := hub + lie * Vector3(0, cos(a) * 0.98, sin(a) * 0.98)
			if k:
				wood.tube([last, p], [0.13, 0.13], INK, 4)
			last = p
		for k in 7:
			var a := TAU * k / 7.0
			trim.tube([hub, hub + lie * Vector3(0, cos(a) * 0.92, sin(a) * 0.92)], [0.07, 0.05], BONE, 4)
		trim.gem(hub, lie * Vector3(side, 0, 0), 0.2, RED)
	for k in 5:
		trim.box(Vector3(0, 1.13, -1.3 + k * 0.75), Vector3(2.0, 0.04, 0.07), Basis.IDENTITY, LINEN)
	wood.box(Vector3(0, 1.5, 2.0), Vector3(2.3, 0.16, 0.18), Basis.IDENTITY, FUR)
	# The bell post the ringer holds on to.
	wood.tube([Vector3(0, 1.0, -1.5), Vector3(0, 2.4, -1.7)], [0.12, 0.09], FUR, 5)
	trim.tube([Vector3(0, 2.4, -1.7), Vector3(0, 2.35, -1.7), Vector3(0, 2.0, -1.7)], [0.10, 0.24, 0.34], BONE, 8)
	var mesh := ArrayMesh.new()
	wood.commit(mesh, figures.ink(Color.WHITE, BONE, 0.075))
	trim.commit(mesh, figures.ink(Color.WHITE, INK, 0.04))
	return mesh


## The boards of a Quarantine: a red cross, nailed, to lie on a roof.
static func boards(figures: Node) -> ArrayMesh:
	var plank := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	for turn: float in [0.82, -0.74]:
		var lie := Basis(Vector3.UP, turn)
		plank.box(Vector3(0, 0.1 + 0.06 * signf(turn), 0), Vector3(0.62, 0.14, 4.2), lie, RED)
		for end: float in [-1.8, -1.5, 1.5, 1.85]:
			trim.gem(lie * Vector3(0.12 * signf(end), 0, end) + Vector3.UP * 0.24, Vector3.UP, 0.09, INK)
		for k in 3:
			trim.box(lie * Vector3(-0.16 + 0.16 * k, 0, 0.5 * (k - 1)) + Vector3.UP * (0.24 + 0.0 * k), Vector3(0.035, 0.02, 1.5 + 0.4 * k), lie, INK)
	var mesh := ArrayMesh.new()
	plank.commit(mesh, figures.ink(Color.WHITE, BONE, 0.11))
	trim.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	return mesh


## A body's worth of fire, in three drawings: red tongues, a bone heart, an ink edge.
static func fire(figures: Node, pose: int) -> ArrayMesh:
	var flame := Shrouds.Block.new()
	var core := Shrouds.Block.new()
	for k in 7:
		var a := TAU * k / 7.0 + pose * 0.7
		var out := Vector3(cos(a) * 0.46, 0, sin(a) * 0.30)
		var high := 1.5 + 0.75 * sin(k * 2.3 + pose * 2.1)
		var lick := Vector3(0.28 * sin(k * 1.7 + pose * 2.2), 0, 0)
		flame.tube([out * 0.7, out * 1.15 + Vector3.UP * 0.45, out * 0.8 + lick * 0.5 + Vector3.UP * high * 0.62, out * 0.4 + lick * 1.6 + Vector3.UP * high * 1.25], [0.20, 0.34, 0.22, 0.01], RED, 6)
	for k in 3:
		var x := (k - 1) * 0.30
		var high := 0.8 + 0.35 * sin(k * 2.0 + pose * 2.6)
		core.tube([Vector3(x, 0.1, 0.42), Vector3(x * 1.1, 0.42, 0.52), Vector3(x * 0.8 + 0.12 * sin(pose * 2.0 + k), high, 0.40)], [0.08, 0.17, 0.01], BONE, 5)
	var mesh := ArrayMesh.new()
	flame.commit(mesh, figures.ink(Color.WHITE, INK, 0.07))
	core.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	return mesh


static func vein_quad(material: Material) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.5, 0, 0), Vector3(0.5, 0, 0), Vector3(0.5, 0, 1), Vector3(-0.5, 0, 1)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
	return mesh
