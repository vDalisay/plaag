extends RefCounted
## Small marks cut as blocks for the street, seen from over it at the 13 m view.
##
## The Blight mote is a ring gnawed off the Blight's own tail (meter.gd), tipped
## over: its bitten face up, raw red with a bone light, black teeth of torn skin
## biting into it, and the side of the ring showing with the meter's bone nicks
## across it. Red first, so it is never taken for a rat; it rocks now and then.
##
## A rat that dies bursts (rat_burst.gd): one black blot struck oversize with red
## in it, torn into splinters of three sizes with bone end-grain, red drops and a
## tooth thrown, gone in five drawings at 12 a second. Nothing is left lying.
##
## Every drawing of a mark is baked into one mesh, UV (ink, drawing); one MultiMesh
## instance shows one drawing (shaders/ink/cut_mark.gdshader). Units are metres at
## a size of one; the mote's face leans to -X, the burst's pieces fly out on XZ.

const Block := preload("res://scripts/modes/endless/shroud_meshes.gd").Block
const BODY := preload("res://shaders/ink/cut_mark.gdshader")
const EDGE := preload("res://shaders/ink/cut_mark_rim.gdshader")

## Inks: INK and RED are masses and carry the bone rim; BONE, RAW (red) and SOOT
## (ink) lie on them.
const INK := 0
const RED := 1
const BONE := 2
const RAW := 3
const SOOT := 4

## The mote's drawings: lying, rocked onto its side for a twitch, and flying face first.
const MOTE_LIE := 0
const MOTE_FLICK := 1
const MOTE_FLY := 2
## The ring lies tipped over, its bitten face up and leaning to -X, the side of the
## ring with its bone nicks showing to +X: how far it leans in each drawing.
const MOTE_TILT := [44.0, 30.0, 58.0]
const MOTE_HOP := [0.0, 0.05, 0.0]
## Its radius and length; the skin torn round the bitten face, a radius for each of
## thirteen sides, and the raw face inside that.
const RING_R := 0.40
const RING_LONG := 0.48
const TORN := [1.0, 1.1, 0.93, 1.04, 1.16, 0.95, 1.02, 0.9, 1.12, 0.97, 1.18, 0.92, 1.06]
const RAW_FACE := [0.92, 0.94, 0.86, 0.95, 1.02, 0.86, 0.93, 0.84, 0.98, 0.9, 1.02, 0.85, 0.96]

## The burst: FRAMES drawings in each of CUTS cuts.
const BURST_FRAMES := 5
const BURST_CUTS := 2
## The blot's radius at a size of one, and the strike drawing's oversize.
const BLOT := 0.42
const STRIKE := 1.15
## How far the pieces have flown, how big they still are, how high, how many are left.
const REACH := [0.56, 0.50, 0.80, 1.02, 1.18]
const SHRINK := [0.8, 1.0, 0.86, 0.66, 0.46]
const HIGH := [0.12, 0.34, 0.40, 0.26, 0.08]
const LEFT := [3, 8, 7, 5, 3]
## A splinter's length and width by its size: great, middling, small.
const PIECES := [[0.36, 0.13], [0.25, 0.095], [0.15, 0.064]]

static var _mote: ArrayMesh
static var _burst: ArrayMesh


## The instance colour that shows `drawing`, `lift` (metres / 16) towards the camera.
static func shows(drawing: int, lift: float) -> Color:
	return Color(float(drawing) / 16.0, 0.0, 0.0, lift)


## The marks' ink and, after it, the bone rim round the masses, `rim` metres wide.
static func ink(rim: float) -> ShaderMaterial:
	var body := ShaderMaterial.new()
	body.shader = BODY
	var edge := ShaderMaterial.new()
	edge.shader = EDGE
	edge.set_shader_parameter("rim_width", rim)
	body.next_pass = edge
	return body


static func mote() -> ArrayMesh:
	if _mote == null:
		var drawings: Array[Block] = []
		for d in 3:
			drawings.append(_stump(d))
		_mote = _mesh(drawings)
	return _mote


static func burst() -> ArrayMesh:
	if _burst == null:
		var drawings: Array[Block] = []
		for cut in BURST_CUTS:
			for frame in BURST_FRAMES:
				drawings.append(_burst_drawing(cut, frame))
		_burst = _mesh(drawings)
	return _burst


static func _role(of: int) -> Color:
	return Color(of / 8.0, 0.0, 0.0)


static func _mesh(drawings: Array[Block]) -> ArrayMesh:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	for d in drawings.size():
		var b := drawings[d]
		b.prepare()
		for i in b.points.size():
			points.append(b.points[i])
			normals.append(b._normals[i])
			uvs.append(Vector2(roundf(b.colors[i].r * 8.0), float(d)))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


# The mote ---------------------------------------------------------------------

static func _stump(drawing: int) -> Block:
	var b := Block.new()
	var tilt := deg_to_rad(float(MOTE_TILT[drawing]))
	# The ring's frame: `axis` out of the bitten face, `v` its side that shows, `z`.
	var axis := Vector3(-sin(tilt), cos(tilt), 0.0)
	var v := Vector3(cos(tilt), sin(tilt), 0.0)
	var z := Vector3.BACK
	var foot := RING_R * 0.92
	var base := Vector3(RING_LONG * 0.5 * sin(tilt), foot * sin(tilt) + float(MOTE_HOP[drawing]), 0.0)
	var heart := base + axis * RING_LONG * 0.5
	var at := func(s: float, a: float, r: float) -> Vector3:
		return base + axis * s + (v * cos(a) + z * sin(a)) * r
	var sides := TORN.size()
	var rows: Array = []
	for row: Array in [[0.0, 0.92], [0.5, 1.0], [1.0, -1.0]]:
		var ring: Array[Vector3] = []
		for k in sides:
			var a := TAU * float(k) / sides + 0.15
			var r: float = float(TORN[k]) if float(row[1]) < 0.0 else float(row[1]) * (1.0 + 0.05 * sin(float(k * 7) + float(row[0]) * 5.0))
			ring.append(at.call(RING_LONG * float(row[0]), a, RING_R * r))
		rows.append(ring)
	var face: Array[Vector3] = []
	for k in sides:
		face.append(at.call(RING_LONG + 0.012, TAU * float(k) / sides + 0.15, RING_R * float(RAW_FACE[k])))
	var ink := _role(INK)
	var low: Array[Vector3] = rows[0]
	var top: Array[Vector3] = rows[2]
	var middle: Vector3 = at.call(RING_LONG + 0.07, 2.2, 0.05)
	for k in sides:
		var n := (k + 1) % sides
		b.tri(low[k], low[n], base, ink, heart)
		for i in 2:
			var a_row: Array[Vector3] = rows[i]
			var b_row: Array[Vector3] = rows[i + 1]
			b.quad(a_row[k], a_row[n], b_row[n], b_row[k], ink, heart)
		b.quad(top[k], top[n], face[n], face[k], ink, heart)
		b.tri(face[k], face[n], middle, _role(RED), heart)
	# What lies on the raw face rides above its rise to the middle.
	var on_face := func(a: float, f: float) -> Vector3:
		return at.call(RING_LONG + 0.012 + 0.058 * clampf(1.0 - f / 0.92, 0.0, 1.0) + 0.012, a, RING_R * f)
	# The light on it: one bone gouge, off the middle, on the side away from the ring.
	var light: Array[Vector3] = [on_face.call(2.55, 0.62), on_face.call(2.95, 0.40) + axis * 0.004, on_face.call(3.6, 0.16), on_face.call(3.0, 0.30)]
	b.tri(light[0], light[1], light[3], _role(BONE), heart)
	b.tri(light[1], light[2], light[3], _role(BONE), heart)
	# The skin torn into the red: two black teeth, long and short.
	for t: Array in [[0.55, 0.30, 0.20], [5.15, 0.48, 0.15], [4.2, 0.62, 0.11]]:
		var a: float = t[0]
		var reach: float = t[1]
		var w: float = t[2]
		b.tri(on_face.call(a - w, 0.97), on_face.call(a + w * 0.7, 0.97), on_face.call(a + w * 0.25, reach), _role(SOOT), heart)
	# The ring cut across the side that shows, twice, as the meter's tail is nicked.
	for nick: Array in [[0.34, 0.08, 0.25, 1.45, 1.04], [0.58, 0.065, -1.35, -0.35, 1.07]]:
		var s := RING_LONG * float(nick[0])
		var wide: float = nick[1]
		var left: Array[Vector3] = []
		var right: Array[Vector3] = []
		var steps := 6
		for k in steps + 1:
			var u := float(k) / steps
			var a := lerpf(float(nick[2]), float(nick[3]), u)
			var w := wide * (pow(u / 0.33, 0.7) if u < 0.33 else pow((1.0 - u) / 0.67, 1.3))
			var c: Vector3 = at.call(s + (u - 0.4) * wide * 0.8, a, RING_R * float(nick[4]))
			left.append(c - axis * w * 0.5)
			right.append(c + axis * w * 0.5)
		for k in steps:
			b.quad(left[k], right[k], right[k + 1], left[k + 1], _role(BONE), heart)
	return b


# The burst --------------------------------------------------------------------

static func _burst_drawing(cut: int, frame: int) -> Block:
	var b := Block.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 6011 + cut * 977
	# The pieces are the same in every drawing of a cut: where each flies, how big.
	var pieces: Array = []
	var turn := rng.randf() * TAU
	for k in 8:
		var size := 0 if k < 2 else (1 if k < 5 else 2)
		var a := turn + TAU * k / 8.0 * 1.0 + rng.randf_range(-0.32, 0.32) + (0.9 if k % 3 == 1 else 0.0)
		pieces.append([a, size, rng.randf_range(0.82, 1.22), rng.randf_range(-0.7, 0.7), rng.randf_range(-0.25, 0.25)])
	# Small pieces go first.
	pieces.sort_custom(func(p: Array, q: Array) -> bool: return int(p[1]) < int(q[1]))
	var tooth_a := turn + 2.4 + rng.randf_range(-0.4, 0.4)
	var drops: Array = [[turn + 0.7 + rng.randf_range(-0.3, 0.3), 1.0], [turn + 3.9 + rng.randf_range(-0.3, 0.3), 0.75]]
	if frame == 0:
		_blot(b, rng, cut)
		# Three splinters already leaving it.
		for k in 3:
			var p: Array = pieces[k * 2 + 1]
			_splinter(b, float(p[0]) + float(p[4]), BLOT * STRIKE * 0.62, PIECES[2][0] * 1.2, PIECES[2][1], HIGH[0] + 0.03, float(p[0]), false)
		return b
	var reach: float = REACH[frame]
	var shrink: float = SHRINK[frame]
	var high: float = HIGH[frame]
	var left: int = LEFT[frame]
	for k in left:
		var p: Array = pieces[k]
		var size: int = p[1]
		var spin := float(p[3]) * float(frame)
		_splinter(b, float(p[0]), reach * float(p[2]) * (0.92 if size == 0 else 1.0), float(PIECES[size][0]) * shrink, float(PIECES[size][1]) * shrink,
			high * (0.8 + 0.2 * float(size)), float(p[0]) + spin, size < 2 and frame < 4)
	if frame == 1:
		# What is left of the red core, torn.
		var core := PackedVector2Array()
		for k in 11:
			var a := TAU * k / 11.0 + turn
			core.append(Vector2(cos(a), sin(a)) * BLOT * 0.3 * [1.0, 1.12, 0.6, 0.96, 1.08, 1.0, 0.56, 1.02, 0.92, 1.1, 0.95][k])
		_slab(b, core, 0.16, 0.05, RED)
	for d in (2 if frame == 1 else (1 if frame == 2 else 0)):
		var drop: Array = drops[d]
		var r := reach * (0.78 if frame == 1 else 0.92)
		_drop(b, float(drop[0]), r, 0.15 * float(drop[1]) * (1.15 if frame == 1 else 0.85), 0.085 * float(drop[1]), high)
	# The tooth flies furthest and lands last.
	var tooth_r: float = [0.0, 0.42, 0.74, 1.0, 1.14][frame]
	_tooth(b, tooth_a, tooth_r, high * 1.2 if frame < 4 else 0.04, tooth_a + 1.2 * float(frame))
	return b


## The struck blot: one mass with bays bitten out of it, not a star: six tongues at
## uneven angles, one long, each with a round head, and red in its heart as a mass
## with two bays. One bone cut on the lit side.
static func _blot(b: Block, rng: RandomNumberGenerator, cut: int) -> void:
	var r := BLOT * STRIKE
	var off := Vector2(0.03, -0.02)
	var angles: Array[float] = []
	var turn := rng.randf() * TAU
	for k in 6:
		angles.append(turn + TAU * (float(k) + rng.randf_range(-0.28, 0.28)) / 6.0)
	var rim := PackedVector2Array()
	for k in 6:
		var a := angles[k]
		var next := angles[(k + 1) % 6] + (TAU if k == 5 else 0.0)
		var long := rng.randf_range(0.9, 1.12) if k != cut * 3 else 1.42
		var head := 0.13 + 0.05 * rng.randf()
		for h: Array in [[-head, 0.86], [-head * 0.4, 1.0], [head * 0.5, 0.97], [head, 0.82]]:
			rim.append(off + Vector2(cos(a + float(h[0])), sin(a + float(h[0]))) * r * long * float(h[1]))
		var bay := lerpf(a, next, rng.randf_range(0.42, 0.58))
		rim.append(off + Vector2(cos(bay), sin(bay)) * r * rng.randf_range(0.5, 0.64))
	_slab(b, rim, 0.10, 0.08, INK)
	var core := PackedVector2Array()
	var reach := [1.0, 1.1, 0.6, 0.94, 1.14, 1.02, 0.56, 0.9, 1.06, 0.98]
	for k in 10:
		var a := turn + 0.5 + TAU * (float(k) + rng.randf_range(-0.2, 0.2)) / 10.0
		core.append(off * 0.6 + Vector2(cos(a), sin(a)) * r * 0.38 * float(reach[k]))
	_flat(b, core, 0.145, RAW)
	# The light: a gouge along the upper left of the mass.
	_gouge(b, off + Vector2(cos(3.55), sin(3.55)) * r * 0.62, off + Vector2(cos(4.6), sin(4.6)) * r * 0.56, 0.075, 0.145, BONE)


## A splinter flying out along `heading` at `reach`, its broken end towards the middle.
static func _splinter(b: Block, heading: float, reach: float, long: float, wide: float, y: float, facing: float, grain: bool) -> void:
	var at := Vector2(cos(heading), sin(heading)) * reach
	var dir := Vector2(cos(facing), sin(facing))
	var across := Vector2(-dir.y, dir.x)
	var back := at - dir * long * 0.4
	var shape := [[0.0, -0.50], [0.30, -0.44], [0.72, -0.20], [1.0, 0.03], [0.56, 0.36], [0.18, 0.50], [0.0, 0.40], [0.09, -0.02]]
	var outline := PackedVector2Array()
	for p: Array in shape:
		outline.append(back + dir * long * float(p[0]) + across * wide * float(p[1]))
	_slab(b, outline, y, maxf(0.04, wide * 0.7), INK)
	if grain:
		# Bone end-grain where it broke, running out along the lit edge.
		_flat(b, PackedVector2Array([back + dir * long * 0.03 - across * wide * 0.38, back + dir * long * 0.58 - across * wide * 0.15,
			back + dir * long * 0.06 - across * wide * 0.08]), y + maxf(0.04, wide * 0.7) * 0.5 + 0.004, BONE)


## A red drop flying out: a hair of a tail towards the middle, fat round head.
static func _drop(b: Block, heading: float, reach: float, long: float, wide: float, y: float) -> void:
	var dir := Vector2(cos(heading), sin(heading))
	var across := Vector2(-dir.y, dir.x)
	var tail := dir * (reach - long * 0.7)
	var outline := PackedVector2Array([tail, tail + dir * long * 0.38 - across * wide * 0.16])
	var head := tail + dir * long * 0.72
	for t: float in [-1.9, -1.1, -0.4, 0.3, 1.0, 1.8]:
		outline.append(head + (dir * cos(t) + across * sin(t)) * wide * 0.5)
	outline.append(tail + dir * long * 0.40 + across * wide * 0.15)
	_slab(b, outline, y, 0.045, RED)


## The tooth: a curved bone fang with ink round it.
static func _tooth(b: Block, heading: float, reach: float, y: float, facing: float) -> void:
	var at := Vector2(cos(heading), sin(heading)) * reach
	var dir := Vector2(cos(facing), sin(facing))
	var across := Vector2(-dir.y, dir.x)
	var long := 0.21
	var wide := 0.085
	var back := at - dir * long * 0.5
	var shape := [[0.0, -0.5], [0.42, -0.44], [0.80, -0.12], [1.0, 0.18], [0.70, 0.10], [0.36, 0.28], [0.0, 0.5]]
	var outline := PackedVector2Array()
	var inner := PackedVector2Array()
	for p: Array in shape:
		outline.append(back + dir * long * float(p[0]) + across * wide * float(p[1]))
		inner.append(back + dir * long * (0.06 + 0.82 * float(p[0])) + across * wide * 0.62 * float(p[1]))
	_slab(b, outline, y, 0.05, INK)
	_flat(b, inner, y + 0.029, BONE)


## A flat block: `outline` (x, z) round its middle, `thick` deep about height `y`.
static func _slab(b: Block, outline: PackedVector2Array, y: float, thick: float, role: int) -> void:
	var n := outline.size()
	var mid := Vector2.ZERO
	var area := 0.0
	for k in n:
		mid += outline[k]
		area += outline[k].x * outline[(k + 1) % n].y - outline[(k + 1) % n].x * outline[k].y
	mid /= float(n)
	var turn := 1.0 if area > 0.0 else -1.0
	var ink := _role(role)
	var hi := y + thick * 0.5
	var lo := y - thick * 0.5
	var heart := Vector3(mid.x, y, mid.y)
	var top := Vector3(mid.x, hi, mid.y)
	var low := Vector3(mid.x, lo, mid.y)
	for k in n:
		var a := outline[k]
		var c := outline[(k + 1) % n]
		var a_hi := Vector3(a.x, hi, a.y)
		var c_hi := Vector3(c.x, hi, c.y)
		var a_lo := Vector3(a.x, lo, a.y)
		var c_lo := Vector3(c.x, lo, c.y)
		b.tri(top, a_hi, c_hi, ink, heart)
		b.tri(low, c_lo, a_lo, ink, heart)
		var d := c - a
		var out := Vector2(d.y, -d.x).normalized() * turn
		var edge := Vector3((a.x + c.x) * 0.5 - out.x * 0.01, y, (a.y + c.y) * 0.5 - out.y * 0.01)
		b.quad(a_lo, c_lo, c_hi, a_hi, ink, edge)


## A flat cut lying on a block at height `y`.
static func _flat(b: Block, outline: PackedVector2Array, y: float, role: int) -> void:
	var mid := Vector2.ZERO
	for p in outline:
		mid += p
	mid /= float(outline.size())
	var centre := Vector3(mid.x, y, mid.y)
	for k in outline.size():
		var a := outline[k]
		var c := outline[(k + 1) % outline.size()]
		b.tri(centre, Vector3(a.x, y, a.y), Vector3(c.x, y, c.y), _role(role), centre - Vector3.UP)


## A gouge from `from` to `to`, `wide` at a third of the way, to nothing at both ends.
static func _gouge(b: Block, from: Vector2, to: Vector2, wide: float, y: float, role: int) -> void:
	var dir := (to - from).normalized()
	var across := Vector2(-dir.y, dir.x)
	var bow := across * (to - from).length() * 0.12
	var outline := PackedVector2Array([from, from.lerp(to, 0.33) + across * wide * 0.5 + bow, to, from.lerp(to, 0.4) - across * wide * 0.3 + bow * 0.6])
	_flat(b, outline, y, role)
