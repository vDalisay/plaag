extends RefCounted
## The knife the Exterminators are cut with: three blocks of one drawing and the
## few strokes that make them. `dark` is the mass and gets the bone rim, `pale`
## is bone and linen inside an ink line, `marks` are the cuts and the coloured
## ink, printed flat with no line at all. +Z is ahead, +X is the figure's left,
## Y 0 the street. A hide is a skin round a bent middle line; a cut lies on it by
## place (`u` along it in the numbers it was given, `a` round it: 0 ahead, PI/2
## left, PI the back).

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const BONE := Shrouds.BONE
const LINEN := Shrouds.LINEN
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED
const DARK := Color("2b241e")
const WOOD := Color("4a3f35")
## The page inks the edge of every cut, a pixel or so on either side: cut them fatter.
const BOLD := 1.4
const TRIM := preload("res://scripts/style/enemy_ink.gd").KEY
## Tones that turn over where he is printed from far off (ink_exterminator_print):
## these become the enemy's ink, a near-black becomes bone, a thin cut closes up.
const INK_FAR := Color(INK, 0.5)
const BONE_FAR := Color(BONE, 0.5)
const LINEN_FAR := Color(LINEN, 0.5)
const DARK_TO_BONE := Color(INK, 0.75)
const CLOSES := Color(BONE, 0.25)
## A bone cut narrower than this closes up from far off.
const THIN := 0.08
## The Quarantine Master's flag: the one colour beyond the house inks, kept small. A sick
## yellow, never the crown's; printed over the page as it is (foundry.gd).
const FLAG := Color("c8b03a")

## A block whose tubes are shut at their ends.
class Block extends Shrouds.Block:
	func tube(path: Array, widths: Array, ink: Color, sides := 5) -> void:
		super(path, widths, ink, sides)
		for end: int in [0, path.size() - 1]:
			if float(widths[end]) < 0.08:
				continue
			var next: Vector3 = path[1 if end == 0 else end - 1]
			var along: Vector3 = (path[end] - next).normalized()
			var side := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.RIGHT).normalized()
			var up := side.cross(along)
			for k in sides:
				tri(path[end], path[end] + (side * cos(TAU * k / sides) + up * sin(TAU * k / sides)) * widths[end], path[end] + (side * cos(TAU * (k + 1) / sides) + up * sin(TAU * (k + 1) / sides)) * widths[end], ink, next)


var dark := Block.new()
var pale := Block.new()
var marks := Block.new()
## The flag's cloth, its own block so the page does not take its colour (foundry.gd).
var flag := Block.new()


class Hide extends RefCounted:
	var mid: Array[Vector3] = []
	var frame: Array[Basis] = []        # x left, y along, z ahead
	var size: Array[Vector2] = []
	var steps := 3
	var last := 0.0                     # the greatest u
	var wave := Callable()              # (u, a) -> share of the radius

	func _init(points: Array, sizes: Array, twist := 0.0, finer := 3, shape := Callable(), ahead := Vector3.BACK) -> void:
		steps = finer
		wave = shape
		last = points.size() - 1.0
		var n := points.size()
		for i in (n - 1) * steps + 1:
			var k := mini(i / steps, n - 2)
			var t := (i - k * steps) / float(steps)
			var a: Vector3 = points[maxi(k - 1, 0)]
			var b: Vector3 = points[k]
			var c: Vector3 = points[k + 1]
			var d: Vector3 = points[mini(k + 2, n - 1)]
			mid.append(b.cubic_interpolate(c, a, d, t))
			var s0 := _two(sizes[maxi(k - 1, 0)])
			var s1 := _two(sizes[k])
			var s2 := _two(sizes[k + 1])
			var s3 := _two(sizes[mini(k + 2, n - 1)])
			size.append(s1.cubic_interpolate(s2, s0, s3, t).max(Vector2.ONE * 0.004))
		for i in mid.size():
			var along := (mid[mini(i + 1, mid.size() - 1)] - mid[maxi(i - 1, 0)]).normalized()
			var left := along.cross(ahead).normalized()
			if left.length_squared() < 0.5:
				left = Vector3.RIGHT
			ahead = left.cross(along).normalized()
			frame.append(Basis(left, along, ahead).rotated(along, twist * i / maxf(1.0, mid.size() - 1.0)))

	static func _two(v: Variant) -> Vector2:
		return v if v is Vector2 else Vector2(v, v)

	func row(i: int, a: float, grow := 0.0) -> Vector3:
		var r := size[i]
		var w: float = wave.call(i / float(steps), a) if wave.is_valid() else 1.0
		return mid[i] + frame[i].x * sin(a) * (r.x * w + grow) + frame[i].z * cos(a) * (r.y * w + grow)

	func at(u: float, a: float, grow := 0.0) -> Vector3:
		var v := clampf(u * steps, 0.0, mid.size() - 1.001)
		var i := int(v)
		return row(i, a, grow).lerp(row(i + 1, a, grow), v - i)

	func middle(u: float) -> Vector3:
		var v := clampf(u * steps, 0.0, mid.size() - 1.001)
		return mid[int(v)].lerp(mid[int(v) + 1], v - int(v))

	func turn(u: float) -> Basis:
		return frame[clampi(roundi(u * steps), 0, frame.size() - 1)]

	func out(u: float, a: float) -> Vector3:
		return (at(u, a, 0.05) - middle(u)).normalized()


## Skin a hide. `tone` may be an ink or a call (u, a) -> ink.
func skin(b: Block, h: Hide, sides: int, tone: Variant, closed := true) -> void:
	var lines := []
	for i in h.mid.size():
		var ring: Array[Vector3] = []
		for k in sides:
			ring.append(h.row(i, TAU * k / sides))
		lines.append(ring)
	for i in h.mid.size() - 1:
		var heart := (h.mid[i] + h.mid[i + 1]) * 0.5
		for k in sides:
			var n := (k + 1) % sides
			var ink: Color = tone.call((i + 0.5) / h.steps, TAU * (k + 0.5) / sides) if tone is Callable else tone
			b.quad(lines[i][k], lines[i][n], lines[i + 1][n], lines[i + 1][k], ink, heart)
	if closed:
		var ink: Color = INK if tone is Callable else tone
		var end := h.mid.size() - 1
		for k in sides:
			b.tri(h.mid[0], lines[0][k], lines[0][(k + 1) % sides], ink, h.mid[1])
			b.tri(h.mid[end], lines[end][k], lines[end][(k + 1) % sides], ink, h.mid[end - 1])


## Rags hanging from a ring of a hide, each [angle, half width, length], cut to a
## point that swings out by `flare`.
func rags(b: Block, h: Hide, u: float, list: Array, ink: Color, flare := 0.25, down := Vector3.DOWN) -> void:
	for r: Array in list:
		var l := h.at(u, r[0] - r[1], 0.0)
		var m := h.at(u, r[0] + r[1], 0.0)
		var o := h.out(u, r[0])
		var foot := (l + m) * 0.5
		var inner := foot - o * 0.22
		var tip: Vector3 = foot + down * float(r[2]) + o * flare * float(r[2])
		var heart := (l + m + inner + tip) * 0.25
		b.tri(l, m, tip, ink, heart)
		b.tri(m, inner, tip, ink, heart)
		b.tri(inner, l, tip, ink, heart)


## A cut lying on a hide from one place to another, each (u, a): fat a third of
## the way along, gone at its end.
func gouge(h: Hide, from: Vector2, to: Vector2, width: float, ink := BONE, bend := 0.0, grow := 0.035, b: Block = null) -> void:
	var into := b if b else marks
	if ink == BONE and width < THIN:
		ink = CLOSES
	width *= BOLD
	var n := 7
	var pts: Array[Vector3] = []
	var outs: Array[Vector3] = []
	for i in n + 1:
		var t := i / float(n)
		var p := from.lerp(to, t)
		p.y += bend * sin(t * PI)
		pts.append(h.at(p.x, p.y, grow))
		outs.append(h.out(p.x, p.y))
	var last: Array[Vector3] = []
	for i in n + 1:
		var t := i / float(n)
		var along := pts[mini(i + 1, n)] - pts[maxi(i - 1, 0)]
		var across := outs[i].cross(along).normalized()
		var w := width * sin(PI * pow(t, 0.62)) * (1.12 - 0.35 * t)
		if i == n:
			w = 0.0
		var now: Array[Vector3] = [pts[i] - across * w, pts[i] + across * w]
		if i:
			into.quad(last[0], now[0], now[1], last[1], ink, pts[i] - outs[i])
		last = now


## A broad cut wrapped round a hide, where a gouge, being flat, would stand off a
## narrow form (a beak, a crook): from u0 to u1, round from a0 to a1, `half`
## radians to either side at its fattest, a third of the way along, and gone at
## its end. Its two edges are cut by hand and are never alike.
func crest(h: Hide, u0: float, u1: float, a0: float, a1: float, half: float, ink := BONE, grow := 0.03, b: Block = null) -> void:
	var into := b if b else marks
	var n := 9
	var m := 4
	var last: Array[Vector3] = []
	for i in n + 1:
		var t := i / float(n)
		var u := lerpf(u0, u1, t)
		var a := lerpf(a0, a1, t)
		var w := half * sin(PI * pow(t, 0.62)) * (1.12 - 0.35 * t) if i < n else 0.0
		var lo := a - w * (1.0 + 0.16 * sin(t * 11.0 + 0.7))
		var hi := a + w * (1.0 - 0.14 * sin(t * 8.0 + 2.1))
		var ring: Array[Vector3] = []
		for j in m + 1:
			ring.append(h.at(u, lerpf(lo, hi, j / float(m)), grow))
		if i:
			for j in m:
				into.quad(last[j], ring[j], ring[j + 1], last[j + 1], ink, h.middle(u))
		last = ring


## A free cut from one point to another, facing `face`.
func sliver(from: Vector3, to: Vector3, width: float, face: Vector3, ink := BONE, bend := Vector3.ZERO, b: Block = null) -> void:
	var into := b if b else marks
	if ink == BONE and width < THIN:
		ink = CLOSES
	width *= BOLD
	var across := face.cross(to - from).normalized()
	var last: Array[Vector3] = []
	for i in 6:
		var t := i / 5.0
		var at := from.lerp(to, t) + bend * sin(t * PI)
		var w := width * (sin(PI * pow(t, 0.62)) if i < 5 else 0.0)
		var now: Array[Vector3] = [at - across * w, at + across * w]
		if i:
			into.quad(last[0], now[0], now[1], last[1], ink, at - face)
		last = now


## A flat thing of some thickness: its outline in x and y of `xf`.
func plate(b: Block, outline: Array, xf: Transform3D, thick: float, ink: Color, edge := INK) -> void:
	var flat := PackedVector2Array(outline)
	var ids := Geometry2D.triangulate_polygon(flat)
	var heart := xf.origin
	for z: float in [thick * 0.5, -thick * 0.5]:
		for i in range(0, ids.size(), 3):
			var p: Array[Vector3] = []
			for k in 3:
				var v := flat[ids[i + k]]
				p.append(xf * Vector3(v.x, v.y, z))
			b.tri(p[0], p[1], p[2], ink, (p[0] + p[1] + p[2]) / 3.0 - xf.basis.z * z)
	for i in flat.size():
		var v := flat[i]
		var w := flat[(i + 1) % flat.size()]
		var n := (w - v).orthogonal()
		if Geometry2D.is_polygon_clockwise(flat):
			n = -n
		var m := (v + w) * 0.5 - n.normalized()
		b.quad(xf * Vector3(v.x, v.y, thick * 0.5), xf * Vector3(w.x, w.y, thick * 0.5), xf * Vector3(w.x, w.y, -thick * 0.5), xf * Vector3(v.x, v.y, -thick * 0.5),
			edge, xf * Vector3(m.x, m.y, 0.0))


## A strap, scarf, feather or coat tail: wide one way, thin the other.
func strap(b: Block, path: Array, widths: Array, thick: float, face: Vector3, ink: Color) -> void:
	var last: Array[Vector3] = []
	for i in path.size():
		var along: Vector3 = (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var across := along.cross(face).normalized()
		var up := across.cross(along).normalized() * thick * 0.5
		var w: Vector3 = across * float(widths[i])
		var now: Array[Vector3] = [path[i] - w + up, path[i] + w + up, path[i] + w - up, path[i] - w - up]
		if i:
			var heart: Vector3 = (path[i] + path[i - 1]) * 0.5
			for k in 4:
				b.quad(last[k], last[(k + 1) % 4], now[(k + 1) % 4], now[k], ink, heart)
		last = now


## Points along a curve through `points`.
static func curve(points: Array, steps := 3) -> Array:
	var out := []
	var n := points.size()
	for k in n - 1:
		for i in steps:
			out.append((points[k] as Vector3).cubic_interpolate(points[k + 1], points[maxi(k - 1, 0)], points[mini(k + 2, n - 1)], i / float(steps)))
	out.append(points[-1])
	return out


static func taper(from: float, to: float, n: int, belly := 0.0) -> Array:
	var out := []
	for i in n:
		var t := i / maxf(1.0, n - 1.0)
		out.append(lerpf(from, to, t) + belly * sin(t * PI))
	return out


## A tail or a rope's end: a curve of given points, thick to thin.
func whip(b: Block, points: Array, from: float, to: float, ink: Color, sides := 5) -> void:
	var path := curve(points, 3)
	b.tube(path, taper(from, to, path.size()), ink, sides)


## A tail that springs `out`, droops and curls.
func tail(b: Block, at: Vector3, out: Vector3, length: float, curl: float, ink: Color, width := 0.07, sink := 0.5) -> void:
	var side := out.cross(Vector3.UP).normalized()
	var pts := []
	for k in 7:
		var t := k / 6.0
		pts.append(at + out * length * t * (1.0 - 0.3 * t) + side * sin(t * PI * 1.4) * curl * length
			+ Vector3.DOWN * length * t * t * sink + Vector3.UP * sin(t * PI) * 0.16 * length)
	b.tube(pts, taper(width, 0.014, 7), ink, 5)


## Where an elbow or knee is.
static func joint(from: Vector3, to: Vector3, upper: float, lower: float, bend: Vector3) -> Vector3:
	var way := to - from
	var d := maxf(way.length(), 0.01)
	var most := (upper + lower) * 0.999
	if d > most:
		var k := d / most
		upper *= k
		lower *= k
	var along := way / d
	var a := (upper * upper - lower * lower + d * d) / (2.0 * d)
	var perp := bend - along * bend.dot(along)
	perp = perp.normalized() if perp.length_squared() > 0.0001 else Vector3.UP
	return from + along * a + perp * sqrt(maxf(0.0, upper * upper - a * a))


## An arm or a leg, thick where it leaves and thick at the wrist of a working
## man; gives back the elbow.
func limb(b: Block, from: Vector3, to: Vector3, lens: Vector2, bend: Vector3, widths: Array, ink := INK, sides := 8) -> Vector3:
	var elbow := joint(from, to, lens.x, lens.y, bend)
	var path := [from, from.lerp(elbow, 0.45), elbow, elbow.lerp(to, 0.38), to]
	b.tube(path, widths, ink, sides)
	return elbow


## A hand: a palm, four fingers bent by `curl` (0 open, 1 a fist) and a thumb.
## `along` is where the fingers point, `back` the back of the hand.
func hand(b: Block, at: Vector3, along: Vector3, back: Vector3, size: float, curl: float, ink := INK, spread := 0.25, thumb := 1.0) -> void:
	along = along.normalized()
	back = (back - along * back.dot(along)).normalized()
	var across := along.cross(back)
	strap(b, [at - along * 0.16 * size, at + along * 0.15 * size, at + along * 0.48 * size], [0.17 * size, 0.28 * size, 0.27 * size], 0.26 * size, back, ink)
	for k in 4:
		var side := (k - 1.5) / 1.5
		var root := at + along * 0.44 * size + across * side * 0.21 * size
		var long: float = [0.46, 0.56, 0.52, 0.38][k] * size
		var way := (along + across * side * spread).normalized()
		var mid := root + (way * cos(curl * 1.1) - back * sin(curl * 1.1)) * long * 0.55
		var tip := mid + (way * cos(curl * 2.5) - back * sin(curl * 2.5)) * long * 0.60
		b.tube([root, mid, tip], [0.095 * size, 0.085 * size, 0.035 * size], ink, 5)
	var t0 := at + across * -0.24 * size * thumb + along * 0.06 * size
	var t1 := t0 + (along * 0.6 - across * 0.75 * thumb - back * curl * 0.5).normalized() * 0.28 * size
	b.tube([t0, t1, t1 + (along - back * curl).normalized() * 0.24 * size], [0.11 * size, 0.09 * size, 0.04 * size], ink, 5)


## Two slit eyes looking out of the dark, uneven.
func slits(at: Vector3, out: Vector3, side: Vector3, gap: float, size: float, ink := BONE, slant := 0.35) -> void:
	var up := out.cross(side).normalized()
	for s: float in [-1.0, 1.0]:
		var inner := at + side * s * gap * 0.35 - up * size * slant * 0.5
		var outer := at + side * s * (gap + size * (1.0 if s > 0.0 else 0.82)) + up * size * slant * 0.5
		sliver(inner, outer, size * (0.24 if s > 0.0 else 0.20), out, ink)


## A rat's head with its neck, for those that hang, peep and climb.
func rat(b: Block, at: Vector3, out: Vector3, size: float) -> void:
	b.tube([at - out * size * 0.9, at - out * size * 0.3, at + out * size * 0.15, at + out * size * 0.70, at + out * size * 1.15], [size * 0.30, size * 0.46, size * 0.46, size * 0.25, size * 0.05], INK, 7)
	var side := out.cross(Vector3.UP).normalized()
	for s: float in [-1.0, 1.0]:
		marks.gem(at + out * size * 0.42 + side * s * size * 0.27 + Vector3.UP * size * 0.30, (Vector3.UP * 0.8 + out * 0.4 + side * s * 0.4).normalized(), size * 0.17, RED)
		b.gem(at - out * size * 0.12 + side * s * size * 0.42 + Vector3.UP * size * 0.30, (out + Vector3.UP * 0.6).normalized(), size * 0.28, INK)


## The spine of somebody on his feet: from the hips up, each length bent ahead
## by so many degrees and to his left by so many.
static func spine(hip: Vector3, lens: Array, bend: Array, sway: Array = []) -> Array:
	var out := [hip]
	var p := hip
	for i in lens.size():
		var dir := Basis(Vector3.BACK, -deg_to_rad(float(sway[i]) if i < sway.size() else 0.0)) * Basis(Vector3.RIGHT, deg_to_rad(float(bend[i]))) * Vector3.UP
		p += dir * float(lens[i])
		out.append(p)
	return out


## A frame whose Y runs `along` and whose X leans to `toward`.
static func set_to(origin: Vector3, along: Vector3, toward: Vector3) -> Transform3D:
	along = along.normalized()
	var x := (toward - along * toward.dot(along)).normalized()
	return Transform3D(Basis(x, along, x.cross(along)), origin)


func prepare() -> void:
	for b: Block in [dark, pale, marks, flag]:
		b.prepare()


## Body, pale and marks, always in that order, and a flag's cloth after them if there is one.
func commit(mats: Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	dark.commit(mesh, mats[0])
	pale.commit(mesh, mats[1])
	marks.commit(mesh, mats[2])
	if mats.size() > 3:
		flag.commit(mesh, mats[3])
	return mesh
