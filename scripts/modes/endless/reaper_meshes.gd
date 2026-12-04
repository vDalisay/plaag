extends RefCounted
## Death of the Danse: a starved thing stooped out of its own shroud, its free hand
## feeling for the next of us. The hood is a hole; in the hole the light catches one
## edge of a long rat's skull. Eight drawings of one swing, cut as blocks like the
## Shrouds (shroud_meshes.gd) from the same joints: the right hand is always at GRIP,
## where the scythe turns.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const BONE := Shrouds.BONE
const LINEN := Shrouds.LINEN
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED

const RIM := 0.068
## Where the scythe turns, for a figure one unit tall.
const GRIP := Vector3(0.84, 1.66, 0.52)
## What it stands like at each drawing: the scythe's turn, the body's, the free hand.
const POSES := [
	{"lean": 0.00, "turn": -0.20, "sway": 0.02, "bow": 0.10, "twist": 0.05, "nod": 0.00, "look": 0.10, "left": Vector3(-0.92, 1.30, 0.66), "curl": 0.55, "drift": Vector3(0.10, 0, -0.06), "seed": 1},
	{"lean": 0.30, "turn": 0.06, "sway": -0.20, "bow": -0.02, "twist": 0.25, "nod": -0.06, "look": 0.22, "left": Vector3(-0.78, 1.72, 0.70), "curl": 0.75, "drift": Vector3(0.22, 0, -0.04), "seed": 5},
	{"lean": 0.50, "turn": 0.28, "sway": -0.40, "bow": -0.14, "twist": 0.42, "nod": -0.14, "look": 0.34, "left": Vector3(-0.62, 2.16, 0.68), "curl": 1.00, "drift": Vector3(0.30, 0, 0.02), "seed": 9},
	{"lean": 0.55, "turn": 0.32, "sway": -0.43, "bow": -0.16, "twist": 0.45, "nod": -0.16, "look": 0.36, "left": Vector3(-0.60, 2.22, 0.66), "curl": 1.15, "drift": Vector3(0.24, 0, 0.08), "seed": 14},
	{"lean": -0.10, "turn": -0.30, "sway": 0.16, "bow": 0.30, "twist": -0.30, "nod": 0.10, "look": 0.00, "left": Vector3(-1.20, 1.80, 0.30), "curl": 0.15, "drift": Vector3(-0.22, 0, 0.0), "seed": 18},
	{"lean": -0.50, "turn": -1.02, "sway": 0.34, "bow": 0.44, "twist": -0.55, "nod": 0.22, "look": -0.16, "left": Vector3(-1.42, 2.24, -0.05), "curl": 0.05, "drift": Vector3(-0.42, 0, 0.0), "seed": 23},
	{"lean": -0.55, "turn": -1.10, "sway": 0.36, "bow": 0.46, "twist": -0.60, "nod": 0.24, "look": -0.20, "left": Vector3(-1.38, 2.14, 0.02), "curl": 0.15, "drift": Vector3(-0.30, 0, 0.05), "seed": 27},
	{"lean": -0.35, "turn": -0.62, "sway": 0.18, "bow": 0.26, "twist": -0.20, "nod": 0.10, "look": -0.02, "left": Vector3(-1.10, 1.60, 0.42), "curl": 0.35, "drift": Vector3(-0.10, 0, -0.04), "seed": 31},
]
## One swing of it, fifteen drawings: gathered, held back, through, held past the end
## of it, and slowly home.
const SWING := [0, 1, 1, 2, 3, 2, 3, 4, 5, 6, 5, 6, 7, 7, 0]


static func _chance(k: float) -> float:
	return fposmod(sin(k * 12.9898 + 3.1) * 43758.5453, 1.0)


## A place on rings of points round their middles: `u` rows up, `a` round from the
## front (a quarter turn is its left hand's side on the page's right).
static func _on(rings: Array, mids: Array, u: float, a: float, grow: float) -> Vector3:
	var row := clampf(u, 0.0, rings.size() - 1.001)
	var i := int(row)
	var n: int = rings[0].size()
	var f := fposmod(a, TAU) / TAU * n
	var k := int(f) % n
	var t := f - int(f)
	var low: Vector3 = (rings[i][k] as Vector3).lerp(rings[i][(k + 1) % n], t)
	var top: Vector3 = (rings[i + 1][k] as Vector3).lerp(rings[i + 1][(k + 1) % n], t)
	var p := low.lerp(top, row - i)
	var heart: Vector3 = (mids[i] as Vector3).lerp(mids[i + 1], row - i)
	return p + (p - heart).normalized() * grow


static func _ring(middle: Vector3, turn: Basis, wide: float, deep: float, sides: int, shape: Array) -> Array:
	var out := []
	for k in sides:
		var a := TAU * k / sides
		var r: float = shape[k] if shape.size() else 1.0
		out.append(middle + turn * Vector3(sin(a) * wide * r, 0.0, cos(a) * deep * r))
	return out


static func _skin(b: RefCounted, rings: Array, mids: Array, ink: Color) -> void:
	var n: int = rings[0].size()
	for i in rings.size() - 1:
		var heart: Vector3 = ((mids[i] as Vector3) + (mids[i + 1] as Vector3)) * 0.5
		for k in n:
			b.quad(rings[i][k], rings[i][(k + 1) % n], rings[i + 1][(k + 1) % n], rings[i + 1][k], ink, heart)


## A cut along a skin from (u, a) to (u, a): fat near its start, gone at its end.
static func _cut(b: RefCounted, rings: Array, mids: Array, from: Vector2, to: Vector2, width: float, ink: Color, bend := 0.0) -> void:
	var left := []
	var right := []
	var steps := 6
	var spots := []
	for i in steps + 1:
		var t := i / float(steps)
		spots.append(_on(rings, mids, lerpf(from.x, to.x, t), lerpf(from.y, to.y, t) + bend * sin(t * PI), 0.03))
	for i in steps + 1:
		var t := i / float(steps)
		var along: Vector3 = ((spots[mini(i + 1, steps)] as Vector3) - (spots[maxi(i - 1, 0)] as Vector3)).normalized()
		var row := clampf(lerpf(from.x, to.x, t), 0.0, mids.size() - 1.001)
		var heart: Vector3 = (mids[int(row)] as Vector3).lerp(mids[int(row) + 1], row - int(row))
		var out: Vector3 = ((spots[i] as Vector3) - heart).normalized()
		var across := along.cross(out).normalized()
		var w := width * sin(PI * (0.10 + 0.90 * t)) * (1.2 - 0.6 * t) if i < steps else 0.0
		left.append((spots[i] as Vector3) - across * w)
		right.append((spots[i] as Vector3) + across * w)
	for i in steps:
		var heart: Vector3 = (mids[int(clampf(from.x, 0.0, mids.size() - 1.0))] as Vector3)
		b.quad(left[i], left[i + 1], right[i + 1], right[i], ink, heart)


## A sliver lying before `face`.
static func _sliver(b: RefCounted, from: Vector3, to: Vector3, width: float, face: Vector3, ink: Color, bend := Vector3.ZERO) -> void:
	var across := face.cross(to - from).normalized()
	var last := []
	for i in 6:
		var t := i / 5.0
		var at := from.lerp(to, t) + bend * sin(t * PI)
		var w := width * (sin(PI * pow(0.06 + 0.94 * t, 0.62)) if i < 5 else 0.0)
		var now := [at - across * w, at + across * w]
		if i > 0:
			b.quad(last[0], now[0], now[1], last[1], ink, at - face)
		last = now


## A flat strip of cloth along `path`, torn to a point.
static func _strip(b: RefCounted, path: Array, wide: float, ink: Color) -> void:
	var last := []
	var n := path.size()
	for i in n:
		var along: Vector3 = ((path[mini(i + 1, n - 1)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var across := along.cross(Vector3.UP)
		across = (across if across.length() > 0.1 else Vector3.RIGHT).normalized()
		var up := across.cross(along).normalized()
		var t := i / float(n - 1)
		var w := wide * (1.0 - t) * (1.0 + 0.25 * sin(t * 9.0))
		var now := [(path[i] as Vector3) - across * w, (path[i] as Vector3) + up * 0.045 * (1.0 - t), (path[i] as Vector3) + across * w]
		if i > 0:
			var heart: Vector3 = ((path[i] as Vector3) + (path[i - 1] as Vector3)) * 0.5 - up
			b.quad(last[0], now[0], now[1], last[1], ink, heart)
			b.quad(last[1], now[1], now[2], last[2], ink, heart)
		last = now


static func _mid(h: float, pose: Dictionary) -> Vector3:
	var t := clampf(h / 2.7, 0.0, 1.2)
	var sway: float = pose["sway"]
	var bow: float = pose["bow"]
	# The back curves out behind the belt and the neck comes forward over it.
	var stoop := -0.10 * sin(clampf(t, 0.0, 1.0) * PI) + 0.16 * smoothstep(0.78, 1.0, t)
	return Vector3(sway * t * t, h - absf(bow) * t * t * 0.10, stoop + bow * t * t * 0.8)


static func _lie(h: float, pose: Dictionary) -> Basis:
	var along := (_mid(h + 0.05, pose) - _mid(h - 0.05, pose)).normalized()
	var side := along.cross(Vector3.BACK).normalized()
	return Basis(side, along, side.cross(along)) * Basis(Vector3.UP, float(pose["twist"]) * smoothstep(0.8, 2.3, h))


## The joint of a limb of two bones.
static func _elbow(from: Vector3, to: Vector3, upper: float, lower: float, bend: Vector3) -> Vector3:
	var way := to - from
	var d := way.length()
	var most := (upper + lower) * 0.999
	if d > most:
		upper *= d / most
		lower *= d / most
	var along := way / d
	var a := (upper * upper - lower * lower + d * d) / (2.0 * d)
	var off := (bend - along * bend.dot(along)).normalized()
	return from + along * a + off * sqrt(maxf(0.0, upper * upper - a * a))


## [everything black, what is bone, the cuts] of one drawing.
static func cut(number: int) -> Array:
	var pose: Dictionary = POSES[number]
	var dark := Shrouds.Block.new()
	var pale := Shrouds.Block.new()
	var marks := Shrouds.Block.new()
	var seed: float = pose["seed"]
	var drift: Vector3 = pose["drift"]
	# ------------------------------------------------------------ the robe
	var sides := 30
	var rows := [[0.0, 0.66, 0.58], [0.12, 0.60, 0.54], [0.36, 0.50, 0.46], [0.75, 0.39, 0.37], [1.18, 0.30, 0.29], [1.55, 0.26, 0.25], [1.85, 0.29, 0.25],
		[2.14, 0.39, 0.26], [2.36, 0.50, 0.26], [2.50, 0.50, 0.25], [2.63, 0.26, 0.22], [2.75, 0.17, 0.17]]
	var rings := []
	var mids := []
	for row: Array in rows:
		var h: float = row[0]
		var low := smoothstep(1.3, 0.0, h)
		var shape := []
		for k in sides:
			var a := TAU * k / sides
			var wave := cos(a * 5.0 + seed * 0.7 + h * 0.8) + 0.5 * cos(a * 8.0 + seed * 1.3 + h * 1.6)
			# Bone under the cloth: the hip on one side, a shoulder on both.
			var knob := 0.16 * pow(absf(sin(a)), 8.0) * smoothstep(2.10, 2.36, h) * smoothstep(2.64, 2.46, h)
			shape.append(1.0 + (0.04 + 0.15 * low) * wave + knob)
		var middle := _mid(h, pose) + drift * low * 0.45
		rings.append(_ring(middle, _lie(h, pose), row[1], row[2], sides, shape))
		mids.append(middle)
	_skin(dark, rings, mids, INK)
	# The hem is torn into strips that trail and never lie the same way twice.
	var hem := [[0.1, 0.46, 0.13], [0.62, 0.95, 0.15], [1.25, 0.60, 0.12], [1.75, 1.15, 0.17], [2.4, 0.52, 0.14], [3.0, 0.80, 0.18], [3.7, 0.62, 0.15], [4.2, 1.28, 0.17], [4.85, 0.66, 0.12],
		[5.35, 1.02, 0.15], [5.9, 0.36, 0.12]]
	for k in hem.size():
		var a: float = hem[k][0] + 0.10 * sin(seed * 1.7 + k)
		var long: float = hem[k][1] * (0.85 + 0.35 * _chance(seed + k * 3.0))
		var from := _on(rings, mids, 0.5, a, -0.03)
		var out := Vector3(sin(a), 0.0, cos(a)) * 0.75 + Vector3(drift.x, 0.0, drift.z) * 1.6
		var across := Vector3(out.z, 0.0, -out.x).normalized()
		var path := []
		for i in 5:
			var t := i / 4.0
			var lift := 0.05 + 0.22 * (1.0 - t) * (1.0 - t) + 0.10 * sin(t * 4.0 + seed * 2.1 + k) * t
			path.append(Vector3(from.x, 0.0, from.z) + out * long * t + across * 0.16 * sin(t * 3.6 + seed * 1.9 + k * 1.3) * t + Vector3.UP * maxf(0.02, lift))
		_strip(dark, path, hem[k][2], INK)
	# Folds: wedges cut up out of the hem, the longest on the lit side.
	for fold: Array in [[0.30, 5.0, -0.66, -0.26, 0.052, 0.10], [0.2, 2.5, -1.10, -0.86, 0.045, 0.06], [0.5, 3.2, -0.16, 0.00, 0.026, -0.08], [0.2, 1.9, 0.62, 0.40, 0.036, 0.05], [0.35, 4.4, 1.15, 0.62, 0.026, -0.06]]:
		_cut(marks, rings, mids, Vector2(fold[0], float(fold[2]) + 0.07 * sin(seed + fold[2])), Vector2(fold[1], fold[3]), fold[4], BONE, fold[5])
	# ------------------------------------------------------------ the mantle
	var capes := []
	var hearts := []
	for row: Array in [[1.92, 0.56, 0.38], [2.14, 0.60, 0.38], [2.34, 0.62, 0.35], [2.50, 0.70, 0.31], [2.58, 0.50, 0.28], [2.78, 0.24, 0.22]]:
		var h: float = row[0]
		var shape := []
		for k in sides:
			var a := TAU * k / sides
			var knob := 0.20 * pow(absf(sin(a)), 10.0) * smoothstep(2.16, 2.46, h) * smoothstep(2.72, 2.52, h)
			shape.append(1.0 + knob + 0.06 * cos(a * 6.0 + seed) * smoothstep(2.46, 1.9, h))
		var middle := _mid(h, pose)
		var ring := _ring(middle, _lie(h, pose), row[1], row[2], sides, shape)
		for k in sides:
			# The points of the shoulders stand higher than the neck.
			ring[k] = (ring[k] as Vector3) + Vector3.UP * 0.22 * pow(absf(sin(TAU * k / sides)), 3.0) * smoothstep(2.1, 2.5, h)
		capes.append(ring)
		hearts.append(middle)
	_skin(dark, capes, hearts, INK)
	for k in 13:
		var a := TAU * k / 13.0 + 0.15
		var long: float = [0.22, 0.52, 0.30, 0.70, 0.26, 0.40, 0.62, 0.24, 0.48, 0.34, 0.78, 0.30, 0.44][k]
		var from := _on(capes, hearts, 0.15, a, 0.0)
		var l := _on(capes, hearts, 0.15, a - 0.24, 0.0)
		var r := _on(capes, hearts, 0.15, a + 0.24, 0.0)
		var tip := from + Vector3(sin(a) * 0.10, -long, cos(a) * 0.10) + drift * 0.30 * (0.5 + _chance(seed + k))
		var heart: Vector3 = hearts[0]
		dark.tri(l, r, tip, INK, heart)
	# Where the bone pushes the cloth up.
	_cut(marks, capes, hearts, Vector2(2.9, -1.75), Vector2(2.7, -0.80), 0.050, BONE, 0.05)
	_cut(marks, capes, hearts, Vector2(2.9, 1.70), Vector2(2.6, 1.05), 0.040, BONE, 0.0)
	_cut(marks, capes, hearts, Vector2(0.2, -0.95), Vector2(2.5, -0.62), 0.045, BONE, 0.05)
	_cut(marks, capes, hearts, Vector2(0.0, -1.45), Vector2(1.7, -1.22), 0.036, BONE, 0.0)
	_cut(marks, capes, hearts, Vector2(0.1, 1.15), Vector2(1.9, 0.92), 0.034, BONE, -0.04)
	# ------------------------------------------------------------ the hood
	var neck := _mid(2.68, pose)
	var head := Basis(Vector3.UP, float(pose["look"])) * Basis(Vector3.RIGHT, float(pose["nod"]))
	_hood(dark, marks, neck, head, seed)
	# ------------------------------------------------------------ the arms
	var turn := Basis(Vector3.BACK, float(pose["turn"]))
	var shaft := turn * Vector3.UP
	var chest := _lie(2.36, pose)
	var hold := _mid(2.40, pose) + chest * Vector3(0.52, 0.0, 0.02)
	_arm(dark, pale, marks, hold, GRIP, Vector3(0.95, -0.5, -0.45), 0.72, 0.86, seed, 0.78)
	_fist(pale, GRIP, shaft)
	var free := _mid(2.40, pose) + chest * Vector3(-0.52, 0.0, 0.02)
	var left: Vector3 = pose["left"]
	var joint := _arm(dark, pale, marks, free, left, Vector3(-0.9, -0.30, -0.5), 0.78, 0.92, seed + 7.0, 0.62)
	_claw(pale, left, (left - joint).normalized(), float(pose["curl"]), seed)
	return [dark, pale, marks]


## A tunnel of cloth with a hooked peak over a hole, a torn lip that is lit on one
## side only, and the skull hanging in it nose down, so that the page looks on the
## length of it.
static func _hood(dark: RefCounted, marks: RefCounted, neck: Vector3, head: Basis, seed: float) -> void:
	var sides := 22
	var rings := []
	var mids := []
	# [forward, up, half width, half height, peak]
	for row: Array in [[-0.46, -0.02, 0.02, 0.03, 0.0], [-0.38, 0.10, 0.16, 0.22, 0.1], [-0.20, 0.22, 0.28, 0.40, 0.30], [0.02, 0.28, 0.33, 0.50, 0.55], [0.24, 0.26, 0.34, 0.54, 0.78], [0.44, 0.20, 0.33, 0.56, 0.86], [0.52, 0.16, 0.26, 0.48, 0.62], [0.40, 0.18, 0.22, 0.42, 0.3]]:
		var middle := neck + head * Vector3(0.0, row[1], row[0])
		var ring := []
		for k in sides:
			var a := TAU * k / sides
			var x := sin(a)
			var y := cos(a)
			var peak: float = float(row[4]) * pow(maxf(0.0, y), 3.0)
			var torn := 1.0
			if row[0] > 0.35:
				torn = 1.0 + 0.10 * (_chance(k * 1.7 + 2.0) - 0.5) * (1.0 - maxf(0.0, y))
			# Above, the cloth hangs out over the hole like a beak; below, it falls in.
			var over := 0.22 * peak - 0.10 * maxf(0.0, -y) * float(row[0] > 0.1)
			ring.append(middle + head * Vector3(x * float(row[2]) * torn * (1.0 - 0.42 * peak), y * float(row[3]) * (1.0 + peak) * torn, over))
		rings.append(ring)
		mids.append(middle)
	_skin(dark, rings, mids, INK)
	var deep: Vector3 = mids[7]
	for k in sides:
		dark.tri(deep, rings[7][k], rings[7][(k + 1) % sides], INK, deep - head * Vector3.BACK)
	# The tail of the hood hangs down its back and over a shoulder.
	var end := neck + head * Vector3(-0.10, 0.0, -0.40)
	_strip(dark, [neck + head * Vector3(0, 0.10, -0.36), end + Vector3(-0.22, -0.02, 0.02), end + Vector3(-0.46, -0.16, 0.10), end + Vector3(-0.62 - 0.08 * sin(seed), -0.50, 0.16)], 0.16, INK)
	# The lip: lit down the left of the hole, a nick at the peak, nothing else.
	_lip(marks, rings, mids, head, -0.10, -1.45, 0.052)
	_lip(marks, rings, mids, head, -1.75, -2.25, 0.034)
	_lip(marks, rings, mids, head, 0.62, 1.10, 0.030)
	# Along the ridge and the cheek of the hood.
	_cut(marks, rings, mids, Vector2(4.7, -0.16), Vector2(1.6, -0.10), 0.040, BONE, -0.05)
	_cut(marks, rings, mids, Vector2(4.6, -0.95), Vector2(2.2, -0.80), 0.036, BONE, -0.10)
	_cut(marks, rings, mids, Vector2(4.2, -1.45), Vector2(2.6, -1.30), 0.030, BONE, -0.06)
	_cut(marks, rings, mids, Vector2(4.5, 1.05), Vector2(2.9, 0.90), 0.030, BONE, 0.06)
	_skull(marks, neck + head * Vector3(0.0, 0.42, 0.36), head)


static func _lip(b: RefCounted, rings: Array, mids: Array, head: Basis, from: float, to: float, width: float) -> void:
	var last := []
	var steps := 7
	for i in steps + 1:
		var t := i / float(steps)
		var a := lerpf(from, to, t)
		var w := width * sin(PI * pow(t, 0.7)) if i > 0 and i < steps else 0.0
		var edge := _on(rings, mids, 5.5, a, 0.02) + head * Vector3(0, 0, 0.05)
		var heart: Vector3 = mids[5]
		var out := (edge - heart).normalized()
		var now := [edge - out * w, edge + out * w]
		if i > 0:
			b.quad(last[0], now[0], now[1], last[1], BONE, edge - head * Vector3.BACK)
		last = now


## A rat's skull, long and narrow: brow, two arches, the nose and the teeth, and only
## as much of each as the light gets to.
static func _skull(b: RefCounted, brow: Vector3, head: Basis) -> void:
	var down := head * Vector3(0.0, -0.80, 0.60)
	var face := head * Vector3(0.0, 0.60, 0.80)
	var x := head * Vector3.RIGHT
	var long := 0.90
	# The bone itself is as black as the hole it hangs in.
	b.tube([brow - down * 0.12, brow, brow + down * long * 0.30, brow + down * long * 0.62, brow + down * long], [0.06, 0.17, 0.17, 0.095, 0.055], INK, 7)
	var at := brow + face * 0.19
	var spot := func(across: float, v: float, over: float) -> Vector3: return at + x * across * 1.12 + down * long * v + face * (over - across * across * 1.6)
	# The lit half: brow, arch, the pinch behind it, the long nose. [along, from, to]
	var edge := [[-0.07, -0.10, -0.030], [0.04, -0.19, -0.036], [0.16, -0.228, -0.050], [0.29, -0.240, -0.048], [0.39, -0.205, -0.062], [0.48, -0.130, -0.058], [0.62, -0.108, -0.040], [0.80, -0.094, -0.030], [0.96, -0.080, -0.018], [1.06, -0.046, -0.024]]
	for i in range(1, edge.size()):
		var a: Array = edge[i - 1]
		var c: Array = edge[i]
		b.quad(spot.call(a[1], a[0], 0.0), spot.call(c[1], c[0], 0.0), spot.call(c[2], c[0], 0.0), spot.call(a[2], a[0], 0.0), BONE, at - face)
	# Its socket is a slit torn down towards the nose; another under the arch.
	for hole: Array in [[[-0.222, 0.17], [-0.12, 0.185], [-0.035, 0.40], [-0.10, 0.345], [-0.175, 0.27]], [[-0.205, 0.365], [-0.15, 0.385], [-0.095, 0.50], [-0.125, 0.49], [-0.18, 0.43]], [[-0.062, 0.86], [-0.036, 0.84], [-0.030, 0.97], [-0.048, 0.98], [-0.058, 0.92]]]:
		for k in range(1, 4):
			b.tri(spot.call(hole[0][0], hole[0][1], 0.014), spot.call(hole[k][0], hole[k][1], 0.014), spot.call(hole[k + 1][0], hole[k + 1][1], 0.014), INK, at - face)
	# The other half is three edges in the dark.
	for line: Array in [[0.06, -0.04, 0.20, 0.12, 0.016, 0.02], [0.232, 0.24, 0.10, 0.58, 0.024, 0.035], [0.082, 0.64, 0.042, 1.04, 0.018, 0.006]]:
		_sliver(b, spot.call(line[0], line[1], 0.0), spot.call(line[2], line[3], 0.0), line[4], face, BONE, x * float(line[5]))
	# Teeth: the two long ones of a rat, and one of them broken.
	var tip: Vector3 = spot.call(0.0, 1.04, -0.02)
	_sliver(b, tip - x * 0.036, tip - x * 0.060 + Vector3.DOWN * 0.40 - face * 0.02, 0.040, face, BONE, -x * 0.02)
	_sliver(b, tip + x * 0.032, tip + x * 0.026 + Vector3.DOWN * 0.22 - face * 0.02, 0.034, face, BONE, Vector3.ZERO)

## An arm: cloth to the elbow and hanging in rags from it, then nothing but bone.
static func _arm(dark: RefCounted, pale: RefCounted, marks: RefCounted, shoulder: Vector3, wrist: Vector3, bend: Vector3, upper: float, lower: float, seed: float, drop: float) -> Vector3:
	var elbow := _elbow(shoulder, wrist, upper, lower, bend)
	var cuff := elbow.lerp(wrist, 0.52)
	dark.tube([shoulder - (elbow - shoulder).normalized() * 0.12, shoulder.lerp(elbow, 0.4), elbow, elbow.lerp(cuff, 0.6), cuff], [0.20, 0.16, 0.145, 0.16, 0.20], INK, 9)
	var out := (wrist - elbow).normalized()
	var side := out.cross(Vector3.UP).normalized()
	for k in 9:
		dark.tri(cuff - out * 0.10, cuff + (side * cos(TAU * k / 9.0) + side.cross(out) * sin(TAU * k / 9.0)) * 0.19, cuff + (side * cos(TAU * (k + 1) / 9.0) + side.cross(out) * sin(TAU * (k + 1) / 9.0)) * 0.19, INK, elbow)
	# Rags hang under it, longest at the cuff.
	for k in 4:
		var t := 0.10 + 0.30 * k
		var from := elbow.lerp(cuff, t)
		var long: float = drop * [0.45, 0.80, 0.62, 1.0][k] * (0.85 + 0.3 * _chance(seed + k))
		var tip := from + Vector3(0.10 * sin(seed + k * 2.0), -long, 0.06 * cos(seed * 1.3 + k))
		var l := from - out * 0.13
		var r := from + out * 0.15
		var heart := from - side * 0.4 + Vector3.DOWN * 0.1
		dark.tri(l + side * 0.10, r + side * 0.10, tip, INK, heart)
		dark.tri(l - side * 0.10, r - side * 0.10, tip, INK, from + side * 0.4)
	# One cut along the top of the sleeve, dying towards the elbow.
	var face := Vector3(0, 0.75, 0.66)
	_sliver(marks, elbow + face * 0.17 + (shoulder - elbow) * 0.05, elbow.lerp(shoulder, 0.75) + face * 0.19, 0.036, face, BONE, face * 0.03)
	_sliver(marks, cuff + face * 0.20, elbow.lerp(cuff, 0.2) + face * 0.17, 0.030, face, BONE)
	# Two bones to the wrist, with a gap between them.
	var apart := out.cross(face).normalized() * 0.055
	for s: float in [-1.0, 1.0]:
		pale.tube([cuff - out * 0.12 + apart * s * 0.6, cuff.lerp(wrist, 0.45) + apart * s, wrist - out * 0.02 + apart * s * 0.7], [0.06, 0.046, 0.064], BONE, 5)
	return elbow


## Round the shaft: four knuckles across it and a thumb.
static func _fist(b: RefCounted, at: Vector3, shaft: Vector3) -> void:
	var face := Vector3(0, 0.30, 0.95).normalized()
	face = (face - shaft * face.dot(shaft)).normalized()
	var across := shaft.cross(face).normalized()
	for k in 4:
		var up := shaft * (0.20 - 0.135 * k)
		var long: float = [0.18, 0.24, 0.22, 0.15][k]
		b.tube([at + up * 0.55 - across * 0.24, at + up - across * 0.10 + face * 0.08, at + up + across * 0.04 + face * 0.135], [0.030, 0.048, 0.054], BONE, 5)
		b.tube([at + up + across * 0.04 + face * 0.135, at + up + across * long + face * 0.08, at + up + across * (long - 0.04) - face * 0.06], [0.046, 0.042, 0.020], BONE, 5)
	b.tube([at - across * 0.22, at - across * 0.06 + shaft * 0.24 + face * 0.06, at + across * 0.10 + shaft * 0.34 + face * 0.06], [0.030, 0.044, 0.014], BONE, 5)


## An open hand: long, spread, and hooked as far as `curl`.
static func _claw(b: RefCounted, at: Vector3, along: Vector3, curl: float, seed: float) -> void:
	var face := Vector3(0, 0.62, 0.78)
	face = (face - along * face.dot(along)).normalized()
	var across := along.cross(face).normalized()
	for k in 4:
		var s := (k - 1.5) / 1.5
		# Hand bones run up into the wrist, so that light stands between them.
		var knuckle: Vector3 = at + along * [0.22, 0.27, 0.25, 0.19][k] + across * s * 0.19
		b.tube([at + across * s * 0.09 - along * 0.04, knuckle], [0.036, 0.052], BONE, 5)
		var way := (along + across * s * 0.50).normalized()
		var long: float = [0.34, 0.42, 0.38, 0.28][k] * (0.94 + 0.12 * _chance(seed + k * 5.0))
		var bent := curl * (0.75 + 0.15 * k)
		var first: Vector3 = knuckle + (way * cos(bent * 0.45) + face * sin(0.30)) * long * 0.45
		var second: Vector3 = first + (way * cos(bent * 0.9 + 0.2) - face * sin(bent * 0.9 + 0.2)) * long * 0.36
		var last: Vector3 = second + (way * cos(bent * 1.5 + 0.5) - face * sin(bent * 1.5 + 0.5)) * long * 0.42
		b.tube([knuckle, first, second, last], [0.056, 0.052, 0.044, 0.006], BONE, 5)
	b.tube([at - across * 0.06, at - across * 0.20 + along * 0.12, at - across * 0.26 + along * 0.30 - face * 0.10 * curl], [0.050, 0.050, 0.006], BONE, 5)


## The scythe, turning at the origin: a crooked shaft, and one great crescent whose
## inner edge is all the light there is on it.
static func scythe() -> Array:
	var dark := Shrouds.Block.new()
	var pale := Shrouds.Block.new()
	var marks := Shrouds.Block.new()
	dark.tube([Vector3(0.10, -1.72, 0), Vector3(0.05, -1.30, 0), Vector3(-0.015, -0.60, 0), Vector3(0, 0, 0), Vector3(0.02, 0.70, 0), Vector3(0.0, 1.30, 0), Vector3(-0.10, 2.02, 0)], [0.030, 0.060, 0.062, 0.058, 0.060, 0.066, 0.085], INK, 6)
	var outer := [Vector2(-0.30, 1.86), Vector2(0.10, 2.20), Vector2(0.60, 2.34), Vector2(1.12, 2.22), Vector2(1.60, 1.86), Vector2(1.98, 1.34), Vector2(2.20, 0.62)]
	var inner := [Vector2(-0.12, 1.70), Vector2(0.12, 1.72), Vector2(0.55, 1.78), Vector2(1.00, 1.70), Vector2(1.42, 1.44), Vector2(1.82, 1.08), Vector2(2.20, 0.62)]
	var last := []
	for i in outer.size():
		var o: Vector2 = outer[i]
		var n: Vector2 = inner[i]
		var now := [Vector3(o.x, o.y, 0.05), Vector3(n.x, n.y, 0.02), Vector3(n.x, n.y, -0.02), Vector3(o.x, o.y, -0.05)]
		if i > 0:
			var heart: Vector3 = ((now[0] as Vector3) + (now[1] as Vector3) + (last[0] as Vector3) + (last[1] as Vector3)) * 0.25
			heart.z = 0.0
			for k in 4:
				dark.quad(last[k], now[k], now[(k + 1) % 4], last[(k + 1) % 4], INK, heart)
			# The edge: a strip of bone, fat in the belly, chipped once.
			var fat := 0.36 * sin(PI * clampf((i - 0.2) / 6.2, 0.0, 1.0)) + 0.06
			var thin := 0.36 * sin(PI * clampf((i - 1.2) / 6.2, 0.0, 1.0)) + 0.06
			if i == 6:
				fat = 0.0
			var a := (inner[i] as Vector2).lerp(outer[i], fat)
			var c := (inner[i - 1] as Vector2).lerp(outer[i - 1], thin)
			marks.quad(Vector3((last[1] as Vector3).x, (last[1] as Vector3).y, 0.06), Vector3((now[1] as Vector3).x, (now[1] as Vector3).y, 0.06), Vector3(a.x, a.y, 0.075), Vector3(c.x, c.y, 0.075), RED if i == 6 else BONE, heart - Vector3(0, 0, 1))
		last = now
	for k in 4:
		dark.tri(Vector3(-0.32, 1.80, 0), Vector3(-0.30, 1.86, 0.05 if k % 2 else -0.05), Vector3(-0.12, 1.70, 0.05), INK, Vector3(0, 1.8, 0))
	# Where it is bound on, and the second grip.
	for k in 3:
		marks.box(Vector3(-0.07 + 0.015 * k, 1.60 + 0.12 * k, 0.07), Vector3(0.20 + 0.03 * k, 0.050, 0.06), Basis(Vector3.BACK, 0.35 - 0.2 * k), BONE)
	dark.tube([Vector3(0.0, -0.72, 0), Vector3(-0.16, -0.70, 0.10), Vector3(-0.30, -0.62, 0.14)], [0.050, 0.048, 0.030], INK, 5)
	_sliver(marks, Vector3(-0.005, 0.52, 0.075), Vector3(0.0, 1.46, 0.08), 0.022, Vector3.BACK, BONE)
	_sliver(marks, Vector3(0.0, -0.42, 0.075), Vector3(0.05, -1.25, 0.07), 0.020, Vector3.BACK, BONE)
	return [dark, pale, marks]


## What trails behind it over the stones when it walks: three drawings, towards -Z.
static func train(number: int) -> Array:
	var dark := Shrouds.Block.new()
	var rows := [[-0.46, 1.5, 0.13], [-0.30, 2.5, 0.17], [-0.10, 1.9, 0.14], [0.08, 3.1, 0.19], [0.24, 1.7, 0.13], [0.40, 2.2, 0.16], [0.55, 1.2, 0.11]]
	for k in rows.size():
		var x: float = rows[k][0]
		var long: float = float(rows[k][1]) * (0.88 + 0.22 * _chance(number * 7.0 + k))
		var path := []
		for i in 8:
			var t := i / 7.0
			var wave := sin(t * 5.2 - number * TAU / 3.0 + k * 1.7)
			path.append(Vector3(x * (1.0 + 0.5 * t) + wave * 0.15 * t, 0.06 + 0.16 * (1.0 - t) * (1.0 - t) + 0.10 * maxf(0.0, wave) * t, 0.10 - long * t))
		_strip(dark, path, rows[k][2], INK)
	return [dark, Shrouds.Block.new(), Shrouds.Block.new()]


# ------ into the engine
const KEYS := ["great", "great1", "great2", "great3", "great4", "great5", "great6", "great7", "scythe", "train0", "train1", "train2"]


static func key(number: int) -> String:
	return KEYS[number]


## One drawing's blocks. Any thread may cut them.
static func prepared(name_of: String) -> Array:
	var blocks: Array
	if name_of == "scythe":
		blocks = scythe()
	elif name_of.begins_with("train"):
		blocks = train(int(name_of))
	else:
		blocks = cut(KEYS.find(name_of))
	for b: RefCounted in blocks:
		b.prepare()
	return blocks


## The drawing of the swing at `at` drawings, its turn and how far the body goes with it.
static func at(drawing: int) -> int:
	return SWING[posmod(drawing, SWING.size())]


static func ink(figures: Node, blocks: Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for k in 3:
		if blocks[k].points.size():
			blocks[k].commit(mesh, figures.ink(Color.WHITE, INK if k else BONE, [RIM, 0.02, 0.0][k]))
	return mesh
