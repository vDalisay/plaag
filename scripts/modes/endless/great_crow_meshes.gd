extends RefCounted
## The Great Crow, cut as blocks like the Shrouds (shroud_meshes.gd): a crow of
## crows, the Starstone looking out of one red eye. One sentence: a black thing
## as wide as the street, ragged at every edge, that throws its whole weight
## after its beak.
##
## Few big shapes, as the woodcut wants them from over the roofs: each wing is
## one black plate with a sawn trailing edge and five broad pinions spread from
## the wrist like fingers (one torn short); the tail is one wedge with a feather
## gone; a heavy hooked beak; a mane of hackles on the nape. The light is a few
## fat cuts where a knife would lift it.
##
## Authored with a wingspan of about seven metres at size one; +Z is forward.
## Six drawings: UP, LEVEL, DOWN (the beat), FOLD (the stoop), GLIDE, FLARE
## (the strike: rearing, wings thrown forward, talons out, beak open on red).
##
## Two blocks per drawing: the body (black, bone rim, flat inks) and the cuts
## (bone and red, unshaded). The body alone, laid flat, is its shadow.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const INK := Shrouds.INK
const FUR := Shrouds.FUR
const GREY := Shrouds.GREY
const BONE := Shrouds.BONE
const RED := Shrouds.RED
const FLAT := preload("res://shaders/ink/ink_titan_flat.gdshader")

enum {UP, LEVEL, DOWN, FOLD, GLIDE, FLARE, MANTLE0, MANTLE1}
const COUNT := 6
## Turned on the Colony (wrath.gd, the Stoop from the Sun) it also mantles over the
## spot it struck: down on the street, the wings thrown forward over the ground like
## a cloak, the pinions splayed in the dirt, the tail fanned down, the head down in
## the middle and the hackles up; MANTLE1 hunched higher with the beak open. The two
## shake in turn. Cut only for a foe: the player's crow keeps its six.
const FOE_COUNT := 8
## The drawings of one beat, in order. The body rises on the way down. The
## raised wings (UP) come straight at the camera and read as a splash from over
## the roofs, so the beat in the street starts from the glide instead.
const BEAT := [GLIDE, LEVEL, DOWN, LEVEL]
const RISE := [-0.10, 0.04, 0.22, 0.08]

## [arm up, arm back, hand up, hand back, tips up, how far the hand is open,
##  body pitch, tail fan, beak open]
const POSES := [
	[0.70, 0.16, 0.84, 0.36, 0.62, 0.66, -0.10, 0.50, 0.00],
	[0.10, -0.06, 0.04, 0.10, 0.18, 1.00, 0.00, 0.66, 0.00],
	[-0.46, -0.30, -0.58, -0.22, -0.30, 0.94, 0.10, 0.80, 0.00],
	[0.16, 0.92, 0.10, 1.42, 0.04, 0.26, 0.30, 0.22, 0.16],
	[0.14, 0.02, 0.08, 0.20, 0.36, 1.12, 0.00, 0.78, 0.00],
	[0.34, -0.48, 0.42, -0.62, 0.62, 1.20, -0.55, 1.20, 0.62],
	[-0.34, -0.46, -0.56, -0.62, -0.36, 1.18, 0.40, 1.30, 0.08],
	[-0.16, -0.34, -0.44, -0.50, -0.20, 1.30, 0.26, 1.42, 0.58],
]

const ARM := 1.60
## The pinions from the leading edge in: length, width. A negative length is torn.
const PINIONS := [[1.56, 0.42], [1.86, 0.48], [-1.14, 0.48], [1.62, 0.46], [1.18, 0.44]]
## The trailing edge, from the wrist to the body: how far each tooth hangs, and
## its lean towards the tip.
const STRIPS := [[0.34, 0.20], [0.52, 0.10], [0.24, 0.0], [0.46, 0.05], [0.58, -0.05], [0.36, -0.10]]
## The tail's ragged end, from left to right: how far each point reaches.
const TAIL := [1.10, 1.42, 0.86, 1.62, 1.30, 0.70, 1.18]


static func _way(side: float, up: float, back: float) -> Vector3:
	return Vector3(side * cos(up) * cos(back), sin(up), -sin(back) * cos(up))


## A slab whose outline is `ring` (points lying near one plane), cut into
## triangles in that plane: black over, dark under, black round the edge.
static func _slab(b: RefCounted, ring: Array, u: Vector3, v: Vector3, up: Vector3, top: Color, under: Color, deep := 0.03) -> void:
	var flat := PackedVector2Array()
	var origin: Vector3 = ring[0]
	for p: Vector3 in ring:
		flat.append(Vector2((p - origin).dot(u), (p - origin).dot(v)))
	var tris := Geometry2D.triangulate_polygon(flat)
	var h := up * deep
	var middle := Vector3.ZERO
	for p: Vector3 in ring:
		middle += p
	middle /= ring.size()
	if tris.is_empty():
		# An outline that crosses itself: a fan from its middle, as before.
		for k in ring.size():
			tris.append(ring.size())
			tris.append(k)
			tris.append((k + 1) % ring.size())
		ring = ring + [middle]
	for i in range(0, tris.size(), 3):
		var a: Vector3 = ring[tris[i]]
		var c: Vector3 = ring[tris[i + 1]]
		var d: Vector3 = ring[tris[i + 2]]
		var heart := (a + c + d) / 3.0
		b.tri(a + h, c + h, d + h, top, heart - up)
		b.tri(a - h, c - h, d - h, under, heart + up)
	for k in flat.size():
		var a: Vector3 = ring[k]
		var c: Vector3 = ring[(k + 1) % flat.size()]
		b.quad(a + h, c + h, c - h, a - h, INK, middle)


## A pinion as a thin slab: a middle line from `root` along `dir`, curling
## towards `up` by `curl`. A torn one ends blunt and aslant.
static func _feather(b: RefCounted, root: Vector3, dir: Vector3, up: Vector3, long: float, wide: float, curl: float, torn: bool, skew := 0.5) -> void:
	var side := dir.cross(up).normalized()
	var ring: Array = []
	var back_side: Array = []
	var n := 6
	for i in n + 1:
		var t := float(i) / n
		var m := root + dir * long * t + up * curl * long * t * t
		var w := wide * pow(sin(PI * (0.16 + 0.78 * t)), 0.5) * (1.10 - 0.45 * t)
		if i == n:
			w = wide * (0.46 if torn else 0.26)
		var lean := dir * (0.12 * wide if (torn and i == n) else 0.0)
		ring.append(m + side * w * skew + lean)
		if i == n and not torn:
			# A crow's finger ends blunt, not in a thorn.
			ring.append(m + dir * wide * 0.30 + side * w * (skew - 0.5) * 0.6)
		back_side.push_front(m - side * w * (1.0 - skew) - lean)
	ring.append_array(back_side)
	_slab(b, ring, dir, side, up, INK, FUR, 0.022)


## A sliver of light lying on a surface: fat near its start, gone at its end.
static func _sliver(cut: RefCounted, from: Vector3, to: Vector3, up: Vector3, wide: float, ink := BONE) -> void:
	var along := to - from
	var side := along.cross(up).normalized()
	var n := 5
	var lift := up * 0.06
	for i in n:
		var t0 := float(i) / n
		var t1 := float(i + 1) / n
		var w0 := wide * sin(PI * (0.10 + 0.86 * t0)) * (1.15 - 0.6 * t0)
		var w1 := wide * sin(PI * (0.10 + 0.86 * t1)) * (1.15 - 0.6 * t1)
		var a := from + along * t0 + lift
		var c := from + along * t1 + lift
		cut.quad(a + side * w0 * 0.5, c + side * w1 * 0.5, c - side * w1 * 0.5, a - side * w0 * 0.5, ink, a - up)


## One wing from its shoulder. `turn` is how the body lies.
static func _wing(b: RefCounted, cut: RefCounted, shoulder: Vector3, turn: Basis, side: float, pose: Array) -> void:
	var first := turn * _way(side, pose[0], pose[1])
	var wrist := shoulder + first * ARM
	var back := (turn * Vector3(side * 0.10, -0.05, -1.0)).normalized()
	back = (back - first * back.dot(first)).normalized()
	var up := (first.cross(back) * side).normalized()
	if up.dot(turn * Vector3.UP) < 0.0:
		up = -up
	var fore := -back
	# The leading edge, thick: the arm under the coverts.
	b.tube([shoulder - first * 0.10, shoulder + first * 0.45 + fore * 0.10, wrist - first * 0.20 + fore * 0.07, wrist + first * 0.12],
			[0.22, 0.18, 0.12, 0.05], INK, 7)
	# The arm and its sawn trailing edge, one plate.
	var root_back := shoulder + back * 1.15 - first * 0.05
	var wrist_back := wrist + back * 0.42 - first * 0.10
	var ring: Array = [shoulder + fore * 0.14, wrist + fore * 0.06, wrist + first * 0.10, wrist_back]
	for k in STRIPS.size():
		var t0 := float(k) / STRIPS.size()
		var t1 := float(k + 1) / STRIPS.size()
		var base0 := wrist_back.lerp(root_back, t0)
		var base1 := wrist_back.lerp(root_back, t1)
		var long: float = STRIPS[k][0]
		var tip := base0.lerp(base1, 0.30) + back * long + first * float(STRIPS[k][1]) * long
		ring.append(base0.lerp(base1, 0.12) + back * long * 0.45 + first * 0.04)
		ring.append(tip)
		ring.append(base0.lerp(base1, 0.62) + back * 0.08)
	ring.append(root_back)
	ring.append(shoulder + back * 0.30)
	if side < 0.0:
		ring.reverse()
	_slab(b, ring, first, back, up, INK, FUR, 0.04)
	# The hand: broad pinions spread from under the wrist like fingers.
	var open: float = pose[5]
	var lie: float = pose[3]
	var spread := 1.10 * open
	for k in PINIONS.size():
		var long: float = PINIONS[k][0]
		var torn := long < 0.0
		long = absf(long)
		var a := lie + spread * float(k) / (PINIONS.size() - 1)
		var dir := turn * _way(side, lerpf(pose[2], pose[4], 0.30), a)
		var root := wrist - first * 0.22 + back * (0.06 * k) - up * (0.010 * k)
		_feather(b, root, dir, up, long + 0.20, PINIONS[k][1], 0.08 + 0.12 * float(pose[4]), torn, 0.40 if side > 0.0 else 0.60)
		if k == 1 or k == 3:
			var f_side := dir.cross(up).normalized() * (0.07 if side > 0.0 else -0.07)
			_sliver(cut, root + dir * long * 0.22 + f_side, root + dir * long * 0.78 + f_side, up, 0.13)
	# A family of cuts along the arm where the light turns over it, longest at the wrist.
	for l: Array in [[0.10, 0.94, 0.16, 0.18], [0.36, 0.72, 0.13, 0.40], [0.18, 0.50, 0.11, 0.62]]:
		var from := shoulder.lerp(wrist, float(l[0])) + back * float(l[3])
		_sliver(cut, from, from + first * ARM * (float(l[1]) - float(l[0])) + back * 0.06, up, float(l[2]))
	# The covert row: three short cuts across the arm, uneven.
	for l: Array in [[0.30, 0.42], [0.52, 0.30], [0.71, 0.36]]:
		var at := shoulder.lerp(wrist, float(l[0])) + back * 0.78
		_sliver(cut, at, at + back * float(l[1]) + first * 0.08, up, 0.12)


## The drawing `pose` as [body, cuts]. `foe`: turned on the Colony (Wrath), its gape and
## the Starstone in the enemy's ink, the player's red nowhere on it.
static func cut(pose: int, foe := false) -> Array:
	var red: Color = preload("res://scripts/style/enemy_ink.gd").KEY if foe else RED
	var b := Shrouds.Block.new()
	var cuts := Shrouds.Block.new()
	var p: Array = POSES[pose]
	var turn := Basis(Vector3.RIGHT, p[6])
	var up := turn * Vector3.UP
	# The body: a heavy chest, a short rump.
	var spine := []
	for at: Vector3 in [Vector3(0, 0.02, -1.02), Vector3(0, 0.06, -0.62), Vector3(0, 0.04, -0.08), Vector3(0, 0.02, 0.42), Vector3(0, 0.06, 0.80)]:
		spine.append(turn * at)
	b.tube(spine, [0.18, 0.44, 0.64, 0.60, 0.40], INK, 10)
	# The head, thrown aside and rolled so one cheek, one eye and the hook of the
	# beak face the page whichever way it flies.
	var neck := turn * Vector3(0, 0.12, 0.86)
	var gape: float = p[8]
	var look := turn * Basis(Vector3.UP, 0.40) * Basis(Vector3.BACK, -0.50) * Basis(Vector3.RIGHT, -0.10 + gape * 0.25)
	var head := neck + look * Vector3(0, 0.10, 0.34)
	b.tube([neck - look * Vector3(0, 0, 0.12), head - look * Vector3(0, 0, 0.14), head + look * Vector3(0, 0.02, 0.10), head + look * Vector3(0, -0.02, 0.30)], [0.38, 0.46, 0.42, 0.24], INK, 9)
	# The beak: longer than the head, hooked at the end, the upper half the bigger.
	var bill := head + look * Vector3(0, 0.0, 0.26)
	b.tube([bill, bill + look * Vector3(0, 0.03, 0.34), bill + look * Vector3(0, -0.01, 0.66), bill + look * Vector3(0, -0.11, 0.90), bill + look * Vector3(0, -0.26, 0.96)],
			[0.23, 0.19, 0.12, 0.06, 0.012], INK, 6)
	var jaw := Basis(Vector3.RIGHT, gape * 0.85)
	b.tube([bill + look * Vector3(0, -0.10, 0.0), bill + look * (jaw * Vector3(0, -0.06, 0.38)), bill + look * (jaw * Vector3(0, -0.07, 0.70))], [0.16, 0.10, 0.01], INK, 5)
	if gape > 0.0:
		# The gape, red, between the halves.
		var inner := look * Vector3(0.07, 0, 0)
		for s: float in [-1.0, 1.0]:
			cuts.tri(bill + look * Vector3(0, -0.04, 0.06) + inner * s, bill + look * Vector3(0, -0.02, 0.60) + inner * s, bill + look * (jaw * Vector3(0, -0.05, 0.56)) + inner * s, red, bill - inner * 3.0 * s)
	# The culmen: one long light along the top of the beak.
	_sliver(cuts, bill + look * Vector3(0.03, 0.18, 0.02), bill + look * Vector3(0.0, 0.07, 0.76), look * Vector3(0, 1, 0), 0.13)
	# The Starstone: one eye, red, high on the turned cheek, under a brow of bone.
	var eye := head + look * Vector3(0.20, 0.14, 0.04)
	cuts.gem(eye, (look * Vector3(0.75, 0.75, 0.15)).normalized(), 0.085, red)
	_sliver(cuts, head + look * Vector3(0.08, 0.27, -0.14), head + look * Vector3(0.26, 0.20, 0.18), look * Vector3(0.6, 0.8, 0.0), 0.10)
	# The mane: hackles standing off the nape, every one its own length. Mantling, they
	# stand up off the bowed head, half as long again, and two more with them.
	var mantle := pose >= MANTLE0
	var mane := [[-0.30, 0.40, 0.14], [0.02, 0.58, 0.16], [0.34, 0.46, 0.14]]
	if mantle:
		mane = [[-0.52, 0.52, 0.13], [-0.26, 0.74, 0.15], [0.02, 0.98, 0.17], [0.30, 0.66, 0.15], [0.56, 0.44, 0.12]]
	for h: Array in mane:
		var a: float = h[0]
		var from := neck + turn * Vector3(sin(a) * 0.30, 0.20 + 0.06 * cos(a * 3.0), -0.14)
		var out := (turn * (Vector3(sin(a) * 0.9, 1.05, -0.30) if mantle else Vector3(sin(a) * 0.9, 0.50, -0.65))).normalized()
		b.tube([from, from + out * float(h[1]) * 0.55 + up * 0.05, from + out * float(h[1])], [float(h[2]), float(h[2]) * 0.6, 0.006], INK, 4)
	if mantle:
		# The light along the tallest hackle, so the ruff reads off the black of the wings.
		var hackle := neck + turn * Vector3(0.0, 0.26, -0.14)
		_sliver(cuts, hackle, hackle + (turn * Vector3(0.02, 1.05, -0.30)).normalized() * 0.80, (turn * Vector3(0.3, 0.3, 1.0)).normalized(), 0.12)
	# The light on its back: three cuts down the camera side of the spine.
	for line: Array in [[0.16, 0.40, 0.58, -0.46, 0.16], [0.30, 0.06, 0.22, -0.34, 0.12], [0.06, -0.40, 0.26, -0.86, 0.11]]:
		var from := turn * Vector3(line[0], 0.58 - 0.12 * absf(float(line[1])), line[1])
		var to := turn * Vector3(line[2], 0.48 - 0.12 * absf(float(line[3])), line[3])
		_sliver(cuts, from, to, up, line[4])
	# The tail: one wedge, its end ragged, one feather gone.
	var fan: float = p[7]
	var rump := turn * Vector3(0, 0.06, -0.90)
	var tail_up := up
	# Mantling, the fanned tail is pressed down into the street behind it.
	var droop := -0.30 if pose == FLARE else -0.80 if mantle else -0.04
	var ring: Array = [rump + turn * Vector3(0.20, 0, 0.10)]
	for k in TAIL.size():
		var a := (float(k) / (TAIL.size() - 1) - 0.5) * fan
		var reach: float = TAIL[TAIL.size() - 1 - k]
		ring.append(rump + turn * (Vector3(sin(-a), droop, -cos(a)).normalized() * reach))
		if k < TAIL.size() - 1:
			var a2 := (float(k) + 0.5) / (TAIL.size() - 1) - 0.5
			ring.append(rump + turn * (Vector3(sin(-a2 * fan), droop, -cos(a2 * fan)).normalized() * minf(reach, float(TAIL[TAIL.size() - 2 - k])) * 0.72))
	ring.append(rump + turn * Vector3(-0.20, 0, 0.10))
	_slab(b, ring, turn * Vector3.RIGHT, turn * Vector3.BACK, tail_up, INK, FUR, 0.03)
	_sliver(cuts, rump + turn * Vector3(0.12, 0.08, -0.20), rump + turn * Vector3(0.26, 0.06, -1.10), up, 0.12)
	# Wings.
	for s: float in [-1.0, 1.0]:
		_wing(b, cuts, turn * Vector3(s * 0.32, 0.20, 0.30), turn, s, p)
	# Talons, thrown forward to strike.
	if pose == FLARE or pose == FOLD:
		var reach := 0.55 if pose == FLARE else 0.0
		for s: float in [-1.0, 1.0]:
			var hip := turn * Vector3(s * 0.22, -0.30, -0.20)
			var foot := hip + Vector3(s * 0.14, -0.50 - reach * 0.4, 0.50 + reach)
			b.tube([hip, hip.lerp(foot, 0.5) + Vector3(0, 0.08, 0), foot], [0.13, 0.09, 0.07], INK, 5)
			for k in 4:
				var a := (float(k) - 1.5) * 0.55 + (PI if k == 3 else 0.0)
				var toe := foot + Vector3(sin(a) * 0.32, -0.06, cos(a) * 0.32) * (1.0 if k != 3 else 0.7)
				b.tube([foot, toe], [0.06, 0.04], INK, 4)
				b.tube([toe, toe + Vector3(sin(a) * 0.12, -0.14, cos(a) * 0.12)], [0.04, 0.004], GREY, 4)
	return [b, cuts]


## Commits a drawing. `ink` is the street figures (ink() and rim()).
static func mesh(ink: Node, blocks: Array, rim_width := 0.10) -> ArrayMesh:
	var out := ArrayMesh.new()
	var body: ShaderMaterial = ink.ink(Color.WHITE, BONE, rim_width)
	body.set_shader_parameter("flat_tones", true)
	blocks[0].commit(out, body)
	var flat := ShaderMaterial.new()
	flat.shader = FLAT
	flat.set_shader_parameter("vertex_tones", true)
	blocks[1].commit(out, flat)
	return out


## The same body laid flat on the street: its shadow.
static func shadow(blocks: Array, material: Material) -> ArrayMesh:
	var out := ArrayMesh.new()
	blocks[0].commit(out, material)
	return out
