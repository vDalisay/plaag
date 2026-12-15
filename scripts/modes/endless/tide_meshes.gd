extends RefCounted
## The breaker, cut as the old woodcuts cut a wave: one hook of black against the page,
## long cuts up its hollow that follow the curve of it, claws at its lip that are rats.
## It is a relief: x is the way it curls, y up, z to the reader; a crest is one high.
## `picture` is the wave from its side, or from behind. Broken, it is a splash in the
## round (-Z the way it rolls, SPAN wide).

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const Block := Shrouds.Block
const BONE := Shrouds.BONE
const INK := Shrouds.INK
const RED := Shrouds.RED
## Turned on the Colony (Wrath): the enemy's ink, for its rats' eyes.
const FOE := preload("res://scripts/style/enemy_ink.gd").KEY
const SPAN := 3.7
## Its outline in three states: the back from the swarm over the crest to the tip of
## the lip, and the hollow from the toe up to the same tip.
const BACKS := [
	[[-1.25, 0.02], [-1.02, 0.05], [-0.80, 0.14], [-0.58, 0.30], [-0.38, 0.50], [-0.17, 0.68], [0.0, 0.80], [0.16, 0.86], [0.28, 0.87], [0.36, 0.83], [0.40, 0.76]],
	[[-1.25, 0.02], [-1.00, 0.07], [-0.76, 0.20], [-0.52, 0.42], [-0.28, 0.69], [0.0, 0.92], [0.30, 1.04], [0.60, 1.03], [0.86, 0.92], [1.01, 0.75], [1.03, 0.55]],
	[[-1.25, 0.02], [-0.98, 0.05], [-0.70, 0.14], [-0.38, 0.32], [-0.04, 0.55], [0.32, 0.73], [0.72, 0.79], [1.05, 0.73], [1.28, 0.60], [1.40, 0.46], [1.40, 0.32]],
]
const HOLLOWS := [
	[[1.00, 0.0], [0.85, 0.03], [0.70, 0.08], [0.58, 0.16], [0.48, 0.26], [0.42, 0.37], [0.38, 0.48], [0.36, 0.57], [0.36, 0.65], [0.37, 0.71], [0.40, 0.76]],
	[[1.10, 0.0], [0.80, 0.03], [0.54, 0.10], [0.37, 0.20], [0.29, 0.32], [0.29, 0.44], [0.37, 0.55], [0.50, 0.62], [0.66, 0.63], [0.84, 0.58], [1.03, 0.55]],
	[[1.00, 0.0], [0.86, 0.02], [0.70, 0.06], [0.55, 0.14], [0.50, 0.25], [0.55, 0.36], [0.68, 0.45], [0.86, 0.50], [1.04, 0.46], [1.20, 0.37], [1.40, 0.32]],
]
## Each state: how far it has curled (0 open, 1 the hook, 2 thrown over), how high.
const STATES := {"swell": [0.0, 0.55], "rise": [0.35, 0.85], "rear": [0.75, 1.0], "roll0": [0.95, 1.0], "roll1": [1.06, 1.0], "roll2": [1.25, 1.0], "fall": [1.8, 1.0]}
## The drawings: state, and which way its rats are shaken. The flat ones have one picture.
const DRAWINGS := [["swell", 0], ["rise", 1], ["rear", 0], ["roll0", 0], ["roll0", 1], ["roll1", 0], ["roll1", 1], ["roll2", 0], ["roll2", 1], ["fall", 0], ["crash", 1], ["lie", 0], ["lie", 1]]
const FLAT := 10                # the first of the broken ones
const VIEWS := 2                # from its side, from behind


static func _line(rows: Array, curl: float, tall: float, t: float) -> Vector2:
	var k := clampi(floori(curl), 0, 1)
	var q := curl - k
	var i := clampi(floori(t * 10.0), 0, 9)
	var f := t * 10.0 - i
	var p := []
	for j in 4:
		var n := clampi(i - 1 + j, 0, 10)
		p.append([lerpf(rows[k][n][0], rows[k + 1][n][0], q), lerpf(rows[k][n][1], rows[k + 1][n][1], q) * tall])
	var out := [0.0, 0.0]
	for axis in 2:
		var a: float = p[0][axis]
		var b: float = p[1][axis]
		var c: float = p[2][axis]
		var d: float = p[3][axis]
		out[axis] = 0.5 * (2.0 * b + (c - a) * f + (2.0 * a - 5.0 * b + 4.0 * c - d) * f * f + (3.0 * b - a - 3.0 * c + d) * f * f * f)
	return Vector2(out[0], out[1])


## A place in it: `t` from its foot to the tip of its lip, `q` from its hollow to its back.
static func place(drawing: int, t: float, q: float) -> Vector3:
	var row: Array = DRAWINGS[drawing]
	var st: Array = STATES.get(row[0], [1.8, 0.4])
	var a := _line(HOLLOWS, st[0], st[1], t)
	var b := _line(BACKS, st[0], st[1], t)
	# It is fur: its back heaves.
	var heave := 0.012 * sin(t * 47.0 + float(row[1]) * 2.6) * q
	return Vector3(lerpf(a.x, b.x, q), lerpf(a.y, b.y, q) + heave, 0.0)


## The mass, the rats and the bone of one drawing. Any thread may cut them.
## `foe`: turned on the Colony (Wrath). None of our red: its rats look out with the
## enemy's ink, and their open throats are black.
static func cut(drawing: int, behind := false, foe := false) -> Array:
	var row: Array = DRAWINGS[drawing]
	var mass := Block.new()
	var rats := Block.new()
	var bone := Block.new()
	var shake := float(row[1])
	if drawing >= FLAT:
		_splash(mass, rats, bone, row[0] == "lie", shake, foe)
		return [mass, rats, bone]
	_mass(mass, drawing, shake, behind)
	if behind:
		_spine(mass, bone, drawing, shake)
	else:
		_flow(bone, drawing, shake)
	_edge(bone, drawing, shake, foe)
	_lip(mass, rats, bone, drawing, shake, behind, foe)
	_run(rats, bone, drawing, shake, foe)
	return [mass, rats, bone]


## It and its mirror.
static func both(drawing: int, behind := false, foe := false) -> Array:
	var all := cut(drawing, behind, foe)
	for k in 3:
		all[k].prepare()
	for k in 3:
		all.append(_mirrored(all[k]))
	return all

static func _mirrored(of: Block) -> Block:
	var b := Block.new()
	b.colors = of.colors
	b.points.resize(of.points.size())
	b._normals.resize(of.points.size())
	for i in of.points.size():
		var from := i if i % 3 == 0 else i + (1 if i % 3 == 1 else -1)
		b.points[i] = of.points[from] * Vector3(-1, 1, 1)
		b._normals[i] = of._normals[from] * Vector3(-1, 1, 1)
	return b


## A stroke of the knife, flat on the picture, `z` before it.
static func _stroke(b: Block, path: Array, widths: Array, z: float, ink: Color) -> void:
	var last := []
	for i in path.size():
		var along: Vector3 = (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)])
		var side := Vector3(-along.y, along.x, 0).normalized() * float(widths[i])
		var at: Vector3 = path[i] + Vector3(0, 0, z)
		var now := [at - side, at + side]
		if i:
			b.quad(last[0], now[0], now[1], last[1], ink, at - Vector3(0, 0, 9))
		last = now


## A hooked horn: from `root` along `way`, bent by `bend` radians as it goes.
static func _horn(root: Vector3, way: Vector3, long: float, bend: float, steps := 8) -> Array:
	var path := []
	var at := root
	for k in steps + 1:
		path.append(at)
		at += way.rotated(Vector3(0, 0, 1), bend * k / steps) * (long / steps)
	return path


static func _thin(wide: float, steps := 8, power := 1.0) -> Array:
	var out := []
	for k in steps + 1:
		out.append(wide * pow(1.0 - k / float(steps), power) + 0.002)
	return out


## Pointed at both ends.
static func _slim(wide: float) -> Array:
	var out := []
	for k in 9:
		out.append(wide * sin(PI * pow(0.02 + 0.97 * k / 8.0, 0.55)) + 0.001)
	return out


static func _mass(b: Block, drawing: int, shake: float, behind: bool) -> void:
	var n := 72
	var back := []
	var hollow := []
	for k in n + 1:
		back.append(place(drawing, k / float(n), 1.0))
		hollow.append(place(drawing, k / float(n), 0.0))
	# The rim, behind it.
	var rim := []
	for k in n + 1:
		rim.append(0.030)
	_stroke(b, back, rim, -0.03, BONE)
	_stroke(b, hollow, rim, -0.03, BONE)
	for k in n:
		b.quad(back[k], back[k + 1], hollow[k + 1], hollow[k], INK, (back[k] + hollow[k + 1]) * 0.5 - Vector3(0, 0, 9))
	# From behind its hollow is not seen: the back of it stands before that.
	if behind:
		for k in n:
			var chord := (hollow[0] as Vector3).lerp(hollow[n], k / float(n))
			var next := (hollow[0] as Vector3).lerp(hollow[n], (k + 1) / float(n))
			b.quad(hollow[k], hollow[k + 1], next + Vector3(0.0001, 0, 0), chord, INK, (hollow[k] + next) * 0.5 - Vector3(0, 0, 9))
	# Its back and its foot run out into the street, each tongue its own length.
	for c: Array in [[-1.10, 0.06, -0.70, 0.07], [-0.80, 0.10, -0.95, 0.08], [-0.55, 0.00, -0.75, 0.07], [-0.95, 0.00, -0.55, 0.05], [-0.15, -0.02, -0.80, 0.07], [0.35, -0.01, -0.60, 0.06], [-0.70, 0.22, -0.55, 0.05]]:
		var root := Vector3(float(c[0]) + 0.25, c[1], 0)
		var horn := _horn(root, Vector3(-1, -0.02, 0), absf(c[2]) + 0.25, 0.10 + 0.06 * shake)
		_stroke(b, horn, _slim(float(c[3]) + 0.022), -0.03, BONE)
		_stroke(b, horn, _thin(c[3]), 0.0, INK)
	var out := 0.55 + 0.45 * smoothstep(0.2, 0.8, float(STATES[DRAWINGS[drawing][0]][0]))
	for c: Array in [[0.62, 0.030, 0.62, 0.055], [0.30, 0.010, 0.70, 0.045], [0.86, 0.015, 0.30, 0.030]]:
		var horn := _horn(Vector3(c[0], c[1], 0), Vector3(1, 0.0, 0), float(c[2]) * out, 0.16 - 0.08 * shake)
		_stroke(b, horn, _slim(float(c[3]) + 0.022), -0.03, BONE)
		_stroke(b, horn, _slim(c[3]), 0.0, INK)


## Up the hollow with the curve of it and over into the lip: few, long and bold.
static func _flow(b: Block, drawing: int, shake: float) -> void:
	for c: Array in [[0.09, 0.08, 0.90, 0.042], [0.25, 0.03, 0.84, 0.026], [0.41, 0.04, 0.88, 0.056], [0.56, 0.16, 0.74, 0.022], [0.70, 0.04, 0.80, 0.050], [0.86, 0.30, 0.70, 0.018]]:
		var path := []
		var widths := []
		for k in 25:
			var d := k / 24.0
			var t := lerpf(c[1], c[2], d)
			path.append(place(drawing, t, clampf(float(c[0]) + 0.02 * sin(d * 7.0 + shake * 1.5), 0.02, 0.98)))
			# Narrow where the body is: toward the lip the cuts draw together.
			var room := place(drawing, t, 0.0).distance_to(place(drawing, t, 1.0))
			widths.append(minf(float(c[3]), room * 0.076) * sin(PI * pow(0.02 + 0.96 * d, 0.75)))
		_stroke(b, path, widths, 0.012, BONE)


## From behind: cuts from its feet up to the crest, spines, and tails down its back.
static func _spine(fur: Block, b: Block, drawing: int, shake: float) -> void:
	for c: Array in [[-0.95, 0.30, 0.036], [-0.62, 0.40, 0.066], [-0.30, 0.48, 0.040], [0.0, 0.56, 0.080], [0.32, 0.62, 0.044], [0.62, 0.68, 0.062], [0.88, 0.74, 0.026]]:
		var foot := Vector3(c[0], 0.02, 0)
		var crest := place(drawing, c[1], 0.93)
		var path := []
		var widths := []
		for k in 17:
			var d := k / 16.0
			var at := foot.lerp(crest, d)
			# Bowed as its back is.
			at += Vector3(0.10, -0.05, 0) * sin(PI * d)
			path.append(at)
			widths.append(float(c[2]) * sin(PI * pow(0.02 + 0.96 * d, 0.8)))
		_stroke(b, path, widths, 0.012, BONE)
	for k in 11:
		var t := lerpf(0.24, 0.86, k / 10.0)
		var at := place(drawing, t, 1.0)
		var along := (place(drawing, t + 0.02, 1.0) - at).normalized()
		var out := Vector3(-along.y, along.x, 0)
		var long: float = [0.17, 0.09, 0.22, 0.12, 0.07][(k * 3) % 5]
		var horn := _horn(at - out * 0.04, (out - along * 0.8).normalized(), long, 0.5, 4)
		_stroke(fur, horn, _thin(0.065, 4), -0.03, BONE)
		_stroke(fur, horn, _thin(0.045, 4), 0.004, INK)
	for c: Array in [[0.42, 0.55], [0.55, 0.42], [0.66, 0.60], [0.30, 0.36]]:
		var at := place(drawing, c[0], 0.8)
		_stroke(b, _horn(at, Vector3(-0.35, -1, 0).normalized(), c[1], -0.9 + 1.6 * shake * 0.3, 10), _thin(0.020, 10, 0.6), 0.02, BONE)


## The crest's own edge, let go of and taken up again. `foe`: where it curls over to
## break, its striking edge, it is cut in the enemy's ink.
static func _edge(b: Block, drawing: int, shake: float, foe := false) -> void:
	var path := []
	var widths := []
	for k in 49:
		var d := k / 48.0
		var t := lerpf(0.30, 0.985, d)
		path.append(place(drawing, t, 0.965))
		widths.append((0.006 + 0.016 * pow(absf(sin(d * 8.0 + 0.5 + 0.35 * shake)), 0.8)) * sin(PI * (0.04 + 0.94 * d)))
	if not foe:
		_stroke(b, path, widths, 0.014, BONE)
		return
	_stroke(b, path.slice(0, 33), widths.slice(0, 33), 0.014, BONE)
	_stroke(b, path.slice(32), widths.slice(32), 0.014, FOE)


## The lip breaks up into rats, each a whole one, tumbling over the others on the way
## down: a great one, two that shove it, one below. Between them tails, for foam.
static func _lip(mass: Block, rats: Block, bone: Block, drawing: int, shake: float, behind: bool, foe := false) -> void:
	var st: Array = STATES[DRAWINGS[drawing][0]]
	var gape := clampf(float(st[0]) * 1.1, 0.25, 1.0)
	var out := smoothstep(0.1, 0.8, float(st[0]))
	var tip := place(drawing, 1.0, 0.5)
	var small := lerpf(0.5, 1.0, out)
	# Over the edge, in the order they were shoved.
	for c: Array in [[0.60, 1.0, 0.085, 0.1], [0.71, 0.98, 0.105, 0.2], [0.82, 1.0, 0.125, 0.15]]:
		var at := place(drawing, float(c[0]) + 0.008 * shake, c[1])
		var way := (place(drawing, float(c[0]) + 0.02, 1.0) - place(drawing, float(c[0]) - 0.02, 1.0)).normalized().rotated(Vector3(0, 0, 1), c[3])
		_tumbler(rats, bone, at + Vector3(0, 0, 0.07), way, c[2], 0.5 * gape, shake, behind, foe)
	for c: Array in [[-0.20, -0.10, 0.23, -2.15, 0.16], [0.34, 0.21, 0.27, -0.22, 0.20], [0.17, -0.15, 0.37, -0.80, 0.42], [0.50, -0.30, 0.22, -1.30, 0.30]]:
		# Before it stands up it has only its first two to throw.
		if out < 0.5 and float(c[1]) < -0.05:
			continue
		var angle := float(c[3]) + 0.14 * (shake - 0.5) * (1.0 if float(c[0]) > 0.0 else -1.0)
		var at := tip + Vector3(c[0], float(c[1]) - 0.015 * shake, 0) * small + Vector3(0, 0, c[4])
		_tumbler(rats, bone, at, Vector3(cos(angle), sin(angle), 0.0), float(c[2]) * small, gape, shake, behind, foe)
	for c: Array in [[0.80, 1.0, 0.26, 1.9], [0.69, 1.0, 0.22, 2.0], [0.56, 1.0, 0.26, 2.2], [0.46, 1.0, 0.18, 2.0], [0.88, 0.0, 0.18, -1.6]]:
		var root := place(drawing, c[0], c[1])
		var along := (place(drawing, float(c[0]) + 0.015, c[1]) - place(drawing, float(c[0]) - 0.015, c[1])).normalized()
		var side := along.rotated(Vector3(0, 0, 1), (0.9 if float(c[1]) > 0.5 else -0.7))
		var tail := _horn(root, side, float(c[2]) * out, -float(c[3]) * (1.0 + 0.2 * shake), 9)
		_stroke(mass, tail, _thin(0.036, 9, 0.6), -0.01, INK)
		_stroke(bone, tail, _thin(0.020, 9, 0.6), 0.008, BONE)
	if out < 0.8:
		return
	for c: Array in [[0.76, 0.02, 0.12, -0.7], [0.64, 0.40, 0.10, -0.2]]:
		_tumbler(rats, bone, tip + Vector3(c[0], float(c[1]) - 0.05 * shake, 0.16), Vector3(cos(float(c[3])), sin(float(c[3])), 0.0), c[2], 0.9, shake, behind, foe)


## One of them in profile to the reader, its back a little turned to him.
static func _tumbler(rats: Block, bone: Block, at: Vector3, way: Vector3, size: float, gape: float, shake: float, behind: bool, foe := false) -> void:
	var ahead := (way + Vector3(0, 0, -0.35 if behind else 0.12)).normalized()
	var up := Vector3(-way.y, way.x, 0.42)
	up = (up - ahead * up.dot(ahead)).normalized()
	var first := [rats.points.size(), bone.points.size()]
	_rat(rats, bone, at, ahead, up, size, gape, 0.5, size > 0.14, foe)
	if size > 0.14:
		# The edge of it against the others and the wave.
		var spine := []
		for z: float in [-1.16, -1.02, -0.78, -0.50, -0.22, 0.02, 0.20, 0.34, 0.50, 0.62, 0.70]:
			spine.append(at + ahead * z * size + up * 0.06 * size - Vector3(0, 0, 0.30 * size))
		var about := []
		for r: float in [0.04, 0.26, 0.39, 0.42, 0.36, 0.30, 0.25, 0.22, 0.16, 0.12, 0.05]:
			about.append(r * size + 0.016)
		_stroke(rats, spine, about, 0.0, BONE)
	# The picture is taller than it is long: they are not stretched with it.
	for k in 2:
		var b: Block = [rats, bone][k]
		for i in range(first[k], b.points.size()):
			var point: Vector3 = b.points[i]
			b.points[i] = Vector3(point.x, lerpf(at.y, point.y, 0.80), point.z)
	# Over the crest of a rising one two tails would be horns.
	if gape < 0.6:
		return
	var tail := _horn(at - ahead * size * 1.0, (-ahead + up * 0.2).normalized(), size * 0.95, -2.0 + 0.8 * shake, 8)
	_stroke(rats, tail, _thin(0.095 * size + 0.008, 8, 0.6), -0.012, BONE)
	_stroke(rats, tail, _thin(0.07 * size, 8, 0.6), 0.004, INK)

## Those that are still coming: along its back, up into it, and behind it the swarm.
static func _run(rats: Block, bone: Block, drawing: int, shake: float, foe := false) -> void:
	for c: Array in [[0.06, 0.12], [0.17, 0.10], [0.27, 0.115], [0.37, 0.095], [0.48, 0.11]]:
		var t: float = float(c[0]) + 0.012 * shake
		var at := place(drawing, t, 1.0)
		var way := (place(drawing, t + 0.02, 1.0) - place(drawing, t - 0.02, 1.0)).normalized()
		var up := Vector3(-way.y, way.x, 0.35)
		_rat(rats, bone, at + Vector3(0, 0, 0.05) + Vector3(-way.y, way.x, 0) * 0.015, way, (up - way * up.dot(way)).normalized(), c[1], 0.2, 0.5, false, foe)
	for c: Array in [[-1.50, 0.03, 0.095], [-1.72, 0.10, 0.08], [-1.66, -0.06, 0.085], [-1.95, 0.02, 0.07], [-1.36, 0.17, 0.08], [-1.18, -0.07, 0.095], [-2.15, 0.09, 0.065]]:
		var at := Vector3(float(c[0]) + 0.03 * shake, c[1], 0.04)
		var way := Vector3(1, 0.10, 0).normalized()
		var up := Vector3(-0.1, 0.7, 0.6)
		_rat(rats, bone, at, way, (up - way * up.dot(way)).normalized(), c[2], 0.2, 0.5, false, foe)
		_stroke(bone, _horn(at - way * float(c[2]) * 0.5, -way, float(c[2]), 0.7, 6), _thin(0.008, 6, 0.6), 0.0, BONE)

## A whole rat, `way` ahead and `up` over its hunched back: rump, shoulders, a wedge of
## a head. It is 1.8 `size` long and a little under half as high. `full` is the cut for
## the great ones. `foe`: a Wrath's, its eyes the enemy's ink, and its throat too if it
## is a great one, black if not.
static func _rat(fur: Block, bone: Block, at: Vector3, way: Vector3, up: Vector3, size: float, gape: float, curl: float, full: bool, foe := false) -> void:
	var side := way.cross(up).normalized()
	var k := size
	var sides := 9 if full else 5
	var claws := 3 if full else 0
	var facets := 8 if full else 5
	var on := func(x: float, y: float, z: float) -> Vector3: return at + (side * x + up * y + way * z) * k
	fur.tube([on.call(0.0, -0.04, -1.14), on.call(0.0, -0.02, -1.02), on.call(0.0, 0.07, -0.78), on.call(0.0, 0.12, -0.50), on.call(0.0, 0.10, -0.22), on.call(0.0, 0.06, 0.02), on.call(0.0, 0.05, 0.20), on.call(0.0, 0.05, 0.34), on.call(0.0, 0.01, 0.50), on.call(0.0, -0.03, 0.62), on.call(0.0, -0.04, 0.67)],
		[0.06 * k, 0.24 * k, 0.35 * k, 0.37 * k, 0.31 * k, 0.25 * k, 0.20 * k, 0.175 * k, 0.115 * k, 0.07 * k, 0.02 * k], INK, sides)
	# Hind feet, long, under the rump.
	for flank: float in [-1.0, 1.0]:
		var heel: Vector3 = on.call(flank * 0.26, -0.26, -0.92)
		var toe: Vector3 = on.call(flank * 0.30, -0.36, -0.52)
		fur.tube([on.call(flank * 0.22, -0.06, -0.80), heel, toe], [0.14 * k, 0.085 * k, 0.05 * k], INK, 5)
		for claw in claws:
			var spread := (claw - 1) * 0.06
			bone.tri(toe + side * (spread + 0.025) * k, toe + side * (spread - 0.025) * k, toe + (way * 0.15 + side * spread * 1.5 - up * 0.03) * k, BONE, toe - up)
	# The jaw, dropped, with the throat red behind it.
	var drop := 0.12 + 0.30 * gape
	fur.tube([on.call(0.0, -0.10, 0.18), on.call(0.0, -0.12 - 0.35 * drop, 0.32), on.call(0.0, -0.12 - 0.8 * drop, 0.46), on.call(0.0, -0.12 - drop, 0.54)], [0.11 * k, 0.095 * k, 0.07 * k, 0.02 * k], INK, sides - 2)
	if gape > 0.3:
		var throat := ((FOE if full else INK) if foe else RED)
		for flank: float in [-1.0, 1.0]:
			var hinge: Vector3 = on.call(flank * 0.115, -0.06, 0.24)
			var lip: Vector3 = on.call(flank * 0.085, -0.05, 0.52)
			var chin: Vector3 = on.call(flank * 0.055, -0.08 - drop, 0.52)
			fur.tri(hinge, lip, chin, throat, on.call(-flank, -0.1, 0.4))
		fur.tri(on.call(-0.085, -0.05, 0.52), on.call(0.085, -0.05, 0.52), on.call(0.0, -0.06 - drop, 0.50), throat, on.call(0.0, 0.0, -1.0))
	for flank: float in [-1.0, 1.0]:
		# Teeth: two above, two below.
		var long := (0.20 if flank < 0.0 else 0.16) * (1.0 if full else 1.2)
		bone.tube([on.call(flank * 0.042, -0.04, 0.60), on.call(flank * 0.046, -0.06 - long * 0.35, 0.68), on.call(flank * 0.052, -0.06 - long, 0.66)], [0.034 * k, 0.038 * k, 0.010 * k], BONE, 4)
		if gape > 0.3:
			bone.tube([on.call(flank * 0.036, -0.10 - drop, 0.50), on.call(flank * 0.040, -0.04 - drop, 0.57), on.call(flank * 0.036, 0.06 - drop, 0.57)], [0.026 * k, 0.026 * k, 0.006 * k], BONE, 4)
		# The eye, and a black ear with one pale hollow.
		fur.gem(on.call(flank * 0.105, 0.165, 0.36), (up + side * flank * 0.5 + way * 0.2).normalized(), (0.050 if full else 0.066) * k, FOE if foe else RED)
		var mid: Vector3 = on.call(flank * 0.21, 0.22, 0.12)
		var face := (up * 0.75 + way * 0.55 + side * flank * 0.2).normalized()
		var off := (side * flank * 0.8 + up * 0.5 - way * 0.4).normalized()
		off = (off - face * off.dot(face)).normalized()
		var across := face.cross(off)
		for layer in 4:
			var r: float = [0.186, 0.176, 0.166, 0.070][layer] * k
			var lift: Vector3 = face * k * 0.016 * (layer - 1) + off * k * [0.0, 0.020, 0.0, -0.01][layer]
			var lean := 0.42 if layer == 3 else 0.85
			var reach := 1.5 if layer == 3 else 1.2
			for j in facets:
				var a := TAU * j / facets
				var c := TAU * (j + 1) / facets
				fur.tri(mid + lift, mid + lift + (off * cos(a) * reach + across * sin(a) * lean) * r, mid + lift + (off * cos(c) * reach + across * sin(c) * lean) * r, BONE if layer % 2 else INK, mid + face * k * 0.016 * (layer - 1.5) - face * (0.0 if layer == 0 else 1.0) + face * (1.0 if layer == 0 else 0.0))
		# A hand thrown out ahead, claws spread.
		var paw: Vector3 = on.call(flank * (0.34 + 0.06 * curl), -0.12, 0.34 + 0.10 * flank * curl)
		fur.tube([on.call(flank * 0.14, -0.02, 0.0), on.call(flank * 0.30, -0.04, 0.12), paw], [0.10 * k, 0.065 * k, 0.045 * k], INK, 5)
		for claw in 3:
			var spread := (claw - 1) * 0.5
			var tip := paw + (way * 0.17 + side * flank * (0.06 + 0.14 * spread) - up * 0.05) * k
			bone.tri(paw + (side * 0.03 - way * 0.03) * k, paw - (side * 0.03 + way * 0.03) * k, tip, BONE, paw - up)
	if full:
		# One cut from the ear down the lit side of the snout.
		var turn := 1.0 if curl > 0.0 else -1.0
		bone.tri(on.call(turn * 0.165, 0.13, 0.22), on.call(turn * 0.10, 0.115, 0.40), on.call(turn * 0.125, 0.09, 0.42), BONE, at)
		bone.tri(on.call(turn * 0.10, 0.115, 0.40), on.call(turn * 0.125, 0.09, 0.42), on.call(turn * 0.04, 0.05, 0.60), BONE, at)
	# Cuts in the fur: the round of the haunch, the ribs behind the shoulder, one along the back.
	for flank: float in [-1.0, 1.0]:
		for c: Array in [[0.30, 0.26, -0.96, 0.33, 0.22, -0.46, 0.030], [0.24, 0.24, -0.30, 0.31, 0.05, -0.16, 0.024], [0.13, 0.42, -0.66, 0.13, 0.36, -0.18, 0.022]] if full else [[0.30, 0.24, -0.92, 0.29, 0.20, -0.40, 0.045]]:
			if flank < 0.0 and float(c[6]) < 0.025:
				continue
			var tail_end: Vector3 = on.call(flank * float(c[0]), c[1], c[2])
			var nose_end: Vector3 = on.call(flank * float(c[3]), c[4], c[5])
			var belly := (tail_end + nose_end) * 0.5 + (up * 0.09 + side * flank * 0.05) * k
			var w := (up * 0.7 - side * flank * 0.7) * float(c[6]) * k
			bone.tri(tail_end, belly + w, belly - w, BONE, at - way * 0.4 * k)
			bone.tri(nose_end, belly + w, belly - w, BONE, at - way * 0.4 * k)

## Broken: no sheet of it is left, only rats, thrown out low and flat ahead of where it
## stood, the greatest in the middle, their tails whipped back over the torn line that
## was its foot. The street is seen between them.
static func _splash(mass: Block, rats: Block, bone: Block, lies: bool, shake: float, foe := false) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 17
	# Across (of half the span), ahead, size, and how far it is turned out.
	for c: Array in [[0.05, 1.20, 0.60, 0.06], [-0.36, 0.86, 0.46, -0.24], [0.46, 0.84, 0.47, 0.28],
			[-0.72, 0.40, 0.36, -0.46], [0.80, 0.40, 0.36, 0.50], [0.24, 0.06, 0.34, 0.12], [-0.20, 0.02, 0.32, -0.16],
			[0.30, 2.00, 0.30, 0.20], [-0.18, 2.10, 0.28, -0.12], [-0.62, 1.50, 0.26, -0.40], [0.72, 1.46, 0.26, 0.40],
			[-0.96, -0.10, 0.26, -0.75], [1.02, -0.10, 0.26, 0.80], [0.06, 2.65, 0.18, 0.0]]:
		var s: float = c[0]
		var size: float = c[2]
		var way := Vector3(float(c[3]) + dice.randf_range(-0.12, 0.12) + 0.10 * (shake - 0.5), 0, -1).normalized()
		# In the air it is flat out; on the ground it has slid on.
		var lift := 0.0 if lies else dice.randf_range(0.10, 0.34)
		var reach := float(c[1]) * (1.0 if lies else 0.78) + (0.10 if lies else 0.0)
		var at := Vector3(s * SPAN * 0.5 * (1.0 if lies else 0.92), size * 0.40 + lift, 0.10 * SPAN * s * s + 0.30 - reach)
		var ahead := (way + Vector3.UP * (0.06 if lies else 0.24)).normalized()
		var roll := dice.randf_range(0.25, 0.55) * (1.0 if s > 0.0 else -1.0)
		var up := (Vector3.UP - ahead * ahead.y).normalized().rotated(ahead, roll)
		_rat(rats, bone, at, ahead, up, size, 0.35 if lies else 0.9, signf(s) * 0.5, size > 0.26, foe)
		var side := way.cross(Vector3.UP)
		_whip(rats, at - ahead * size * 1.05, -way + side * (0.35 if shake > 0.5 else -0.25) + Vector3.UP * 0.05, size * 1.15, 0.07 * size + 0.010, INK)
	# The line where it struck: a long bone cut, its back edge torn into tongues.
	var fore := []
	var rear := []
	for k in 33:
		var s := lerpf(-1.06, 1.06, k / 32.0)
		var foot := Vector3(s * SPAN * 0.5, 0.02, 0.10 * SPAN * s * s + 0.64 + 0.05 * sin(k * 2.3))
		var ends := sin(PI * (k + 0.35) / 32.7)
		var long: float = 0.02 if k % 2 == 0 else [0.30, 0.13, 0.44, 0.20, 0.36, 0.10, 0.26][k * 3 % 7]
		fore.append(foot - Vector3(0, 0, 0.055 * ends))
		rear.append(foot + Vector3(s * 0.35, 0, 1.0).normalized() * (0.03 + long * ends))
	for layer in 2:
		var edge := Vector3(0, 0, 0.034 * (1 - layer))
		var y := Vector3.UP * 0.014 * layer
		for k in 32:
			var block := mass if layer == 0 else bone
			block.quad(fore[k] - edge + y, fore[k + 1] - edge + y, rear[k + 1] + edge + y, rear[k] + edge + y, INK if layer == 0 else BONE, (fore[k] as Vector3) - Vector3.UP)

## A tail.
static func _whip(b: Block, root: Vector3, way: Vector3, long: float, wide: float, ink := BONE) -> void:
	var side := way.cross(Vector3.UP).normalized()
	var path := []
	var widths := []
	for k in 8:
		var q := k / 7.0
		path.append(root + way * long * q + side * long * 0.22 * sin(q * 4.2) + Vector3.UP * 0.02)
		widths.append(lerpf(wide, 0.006, q))
	b.tube(path, widths, ink, 4)