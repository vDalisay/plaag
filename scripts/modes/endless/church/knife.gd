extends RefCounted
## What the Church's blocks are cut with: a set of three blocks for one figure, and
## the cuts themselves.

const Block := preload("res://scripts/modes/endless/shroud_meshes.gd").Block


class Set extends RefCounted:
	var dark := Block.new()      # masses, with a bone line round them
	var trim := Block.new()      # what is cut into them, with none
	var pale := Block.new()      # bone and tools, with an ink line round them
	var throws := true           # a shadow

	func prepare() -> void:
		dark.prepare()
		trim.prepare()
		pale.prepare()

	## The black may be hatched; what is cut or of bone is one clean tone, or it goes grey.
	func mesh(cast: Node, width := 0.06, lift := 4.8, layer := 0, flat := false) -> ArrayMesh:
		var m := ArrayMesh.new()
		dark.commit(m, cast.cut(1, width, lift, layer, flat))
		trim.commit(m, cast.cut(0, 0.0, lift + 0.01, layer, true))
		pale.commit(m, cast.cut(0, width * 0.55, lift + 0.006, layer, true))
		return m


## A cut along `path` on a form whose outside is towards `outs`: nothing at both
## ends, widest a third of the way, 3 to 8 times as long as wide.
static func sliver(b: Block, path: Array, outs: Array, width: float, ink: Color, raise := 0.02) -> void:
	var n := path.size()
	var last: Array[Vector3] = []
	for i in n:
		var t := i / float(n - 1)
		var along: Vector3 = path[mini(i + 1, n - 1)] - path[maxi(i - 1, 0)]
		var out: Vector3 = outs[i]
		var across := along.cross(out).normalized() * width * 0.5 * sin(PI * clampf(0.06 + 0.92 * t, 0.0, 1.0)) * (1.2 - 0.55 * t)
		var at: Vector3 = path[i] + out * raise
		var row: Array[Vector3] = [at - across, at + across]
		if i:
			b.quad(last[0], row[0], row[1], last[1], ink, (path[i] as Vector3) - out)
		last = row


## The same between two places, bowed by `bend`.
static func nick(b: Block, from: Vector3, to: Vector3, out: Vector3, width: float, ink: Color, bend := Vector3.ZERO) -> void:
	var path := []
	var outs := []
	for i in 6:
		var t := i / 5.0
		path.append(from.lerp(to, t) + bend * sin(t * PI))
		outs.append(out)
	sliver(b, path, outs, width, ink)


## Rings of a form, each [middle, side, up, half width, half height], skinned in one ink.
static func loft(b: Block, rings: Array, ink: Color, sides := 10, caps := true) -> Array:
	var out := []
	for r: Array in rings:
		var ring: Array[Vector3] = []
		for k in sides:
			var a := TAU * k / sides
			ring.append(r[0] + r[1] * cos(a) * r[3] + r[2] * sin(a) * r[4])
		out.append(ring)
	for i in out.size() - 1:
		var heart: Vector3 = (rings[i][0] + rings[i + 1][0]) * 0.5
		for k in sides:
			b.quad(out[i][k], out[i + 1][k], out[i + 1][(k + 1) % sides], out[i][(k + 1) % sides], ink, heart)
	if caps:
		for k in sides:
			b.tri(rings[0][0], out[0][k], out[0][(k + 1) % sides], ink, rings[1][0])
			b.tri(rings[-1][0], out[-1][k], out[-1][(k + 1) % sides], ink, rings[-2][0])
	return out


static func ring(at: Vector3, r: float, n := 8) -> Array:
	var out := []
	for k in n + 1:
		out.append(at + Vector3(cos(TAU * k / n) * r, 0, sin(TAU * k / n) * r))
	return out


static func same(w: float, n: int) -> Array:
	var out := []
	for k in n:
		out.append(w)
	return out


## A robe round a middle line that leans and bows.
class Robe extends RefCounted:
	## Height, half width.
	const ROWS := [[0.0, 0.62], [0.10, 0.57], [0.30, 0.48], [0.62, 0.41], [0.92, 0.37], [1.14, 0.41], [1.34, 0.43], [1.48, 0.36], [1.58, 0.20]]
	var step := 0.0
	var lean := 0.0
	var bob := 0.0
	var kneel := 0.0
	var side := 0.0
	var wide := 1.0
	var train := 0.0

	func _init(pose: Dictionary) -> void:
		step = pose.get("step", 0.0)
		lean = pose.get("lean", 0.0)
		bob = pose.get("bob", 0.0)
		kneel = pose.get("kneel", 0.0)
		side = pose.get("side", 0.0)
		wide = pose.get("wide", 1.0)
		train = pose.get("train", 0.0)

	func middle(h: float) -> Vector3:
		var t := h / 1.5
		var low := 1.0 - smoothstep(0.0, 1.0, h)
		return Vector3(side * t * t, h * (1.0 - 0.44 * kneel) + bob * smoothstep(0.1, 0.7, h), (lean + 0.09) * t * t - low * 0.08 * absf(step) + 0.16 * kneel * low)

	func radius(h: float) -> float:
		for i in ROWS.size() - 1:
			if h <= ROWS[i + 1][0]:
				return lerpf(ROWS[i][1], ROWS[i + 1][1], clampf(inverse_lerp(ROWS[i][0], ROWS[i + 1][0], h), 0.0, 1.0))
		return ROWS[-1][1]

	## A place on the cloth, `a` round it: PI/2 is the front.
	func skin(h: float, a: float, grow := 0.0) -> Vector3:
		var low := 1.0 - smoothstep(0.0, 1.0, h)
		var wave := cos(a * 5.0 + 0.7) + 0.5 * cos(a * 9.0 + h * 1.4 + 1.9)
		var r := (radius(h) + grow) * wide * (1.0 + low * (0.11 * wave + 0.16 * kneel))
		var p := middle(h) + Vector3(cos(a) * r, 0, sin(a) * r * (0.88 + low * 0.22))
		# The hem follows the leg that is forward.
		p.z += low * 0.30 * step * signf(cos(a)) * absf(cos(a))
		if sin(a) < 0.0:
			# The back is round, and the hem drags behind.
			p.z += sin(a) * (0.16 * smoothstep(0.7, 1.2, h) * smoothstep(1.62, 1.3, h) + train * low * low)
		return p

	func out(h: float, a: float) -> Vector3:
		var p := (skin(h + 0.06, a) - skin(h - 0.06, a)).cross(skin(h, a + 0.12) - skin(h, a - 0.12))
		var away := Vector3(cos(a), 0, sin(a))
		return p.normalized() * (1.0 if p.dot(away) > 0.0 else -1.0)


## A cut up the cloth from one place to another.
static func fold(b: Block, robe: Robe, h0: float, a0: float, h1: float, a1: float, width: float, ink: Color, grow := 0.0) -> void:
	var path := []
	var outs := []
	for i in 7:
		var t := i / 6.0
		var h := lerpf(h0, h1, t)
		var a := lerpf(a0, a1, t)
		path.append(robe.skin(h, a, grow))
		outs.append(robe.out(h, a))
	sliver(b, path, outs, width, ink, 0.025)
