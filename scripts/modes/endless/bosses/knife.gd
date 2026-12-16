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


## Half eaten (feast.gd). Take `bites` out of a hide before it is skinned, each
## [u, a, half along, half round, depth]: the floor of each sinks to 1 - depth of
## the radius, its rim scalloped by the teeth. wounds() fills them afterwards.
func gnaw(h: Hide, bites: Array) -> void:
	var whole := h.wave
	h.set_meta(&"whole", whole)
	h.wave = func(u: float, a: float) -> float:
		var w: float = whole.call(u, a) if whole.is_valid() else 1.0
		for b: Array in bites:
			var d := bitten(b, u, a)
			if d < 1.0:
				w *= 1.0 - float(b[4]) * sqrt(1.0 - d * d)
		return w


## How far (u, a) lies inside a bite: 0 at its middle, 1 at its torn rim.
static func bitten(b: Array, u: float, a: float) -> float:
	var du := (u - float(b[0])) / float(b[2])
	var da := wrapf(a - float(b[1]), -PI, PI) / float(b[3])
	return sqrt(du * du + da * da) * (1.0 + 0.16 * sin(atan2(da, du) * 5.0 + float(b[0]) * 7.0))


## Whether a cut [u, a, u, a, ...] on a hide keeps clear of every bite (its middle
## outside them), so that the light of a whole skin is not laid over a hole.
static func clear_of(bites: Array, c: Array) -> bool:
	for b: Array in bites:
		if bitten(b, (float(c[0]) + float(c[2])) * 0.5, (float(c[1]) + float(c[3])) * 0.5) < 1.25:
			return false
	return true


## A torn patch lying on a hide round (u, a), `hu` along and `ha` round, its rim
## pulled in at uneven places (`jag` turns them). On a gnawed hide `rise` lifts it
## from the floor of the bites toward the skin that was there.
func patch(h: Hide, u: float, a: float, hu: float, ha: float, ink: Color, grow: float, jag := 0, rise := 0.0) -> void:
	const JAG := [1.0, 0.62, 0.94, 0.78, 1.08, 0.56, 0.9, 1.02, 0.7, 0.98, 0.64, 0.86]
	var n := JAG.size()
	var heart := h.middle(u)
	var mid := _risen(h, u, a, grow, rise)
	var rim: Array[Vector3] = []
	var half: Array[Vector3] = []
	for k in n:
		var t := TAU * k / n + 0.3 * jag
		var r := float(JAG[(k + jag * 5) % n])
		rim.append(_risen(h, u + hu * r * cos(t), a + ha * r * sin(t), grow, rise))
		half.append(_risen(h, u + hu * r * 0.55 * cos(t), a + ha * r * 0.55 * sin(t), grow, rise))
	for k in n:
		var m := (k + 1) % n
		marks.tri(mid, half[k], half[m], ink, heart)
		marks.quad(half[k], rim[k], rim[m], half[m], ink, heart)


## A place on a gnawed hide, `rise` of the way from the floor of a bite to the skin.
static func _risen(h: Hide, u: float, a: float, grow: float, rise: float) -> Vector3:
	var low := h.at(u, a, grow)
	if rise <= 0.0 or not h.has_meta(&"whole"):
		return low
	var bit := h.wave
	h.wave = h.get_meta(&"whole")
	var top := h.at(u, a, grow)
	h.wave = bit
	return low.lerp(top, rise)

## What the bites opened: the red meat in each bay out to its torn rim, its far side
## sawn black and one light on the wet, the cloth round it torn in black tongues;
## and in the first a spine along its floor and `ribs` pairs of ribs springing out of
## it up over the meat, under an ink line, uneven, one broken short.
func wounds(h: Hide, bites: Array, ribs := 0, rib_width := 0.07) -> void:
	var whole: Callable = h.get_meta(&"whole", h.wave)
	const TONGUE := [0.3, 0.16, 0.36, 0.22, 0.12]
	for n in bites.size():
		var b: Array = bites[n]
		var u0 := float(b[0])
		var a0 := float(b[1])
		var hu := float(b[2])
		var ha := float(b[3])
		patch(h, u0, a0, hu * 1.02, ha * 1.02, RED, 0.03, n, 0.5)
		patch(h, u0 + hu * 0.3, a0 + ha * 0.5, hu * 0.42, ha * 0.3, INK, 0.05, n + 3, 0.5)
		gouge(h, Vector2(u0 + hu * 0.55, a0 - ha * 0.55), Vector2(u0 - hu * 0.25, a0 - ha * 0.42), 0.07, BONE, 0.0, 0.06)
		# The cloth round the hole, torn: a few tongues of black lying in over the meat.
		for k in TONGUE.size():
			var t := TAU * (k + 0.4 * (n % 2)) / TONGUE.size() + 0.9
			var l := h.at(u0 + hu * 1.04 * cos(t - 0.16), a0 + ha * 1.04 * sin(t - 0.16), 0.0)
			var m := h.at(u0 + hu * 1.04 * cos(t + 0.16), a0 + ha * 1.04 * sin(t + 0.16), 0.0)
			var deep := 1.0 - float(TONGUE[k])
			var tip := h.at(u0 + hu * deep * cos(t), a0 + ha * deep * sin(t), 0.06)
			var inner := h.at(u0 + hu * 1.04 * cos(t), a0 + ha * 1.04 * sin(t), -0.12)
			var heart := (l + m + inner + tip) * 0.25
			dark.tri(l, m, tip, INK, heart)
			dark.tri(m, inner, tip, INK, heart)
			dark.tri(inner, l, tip, INK, heart)
		if n > 0 or ribs <= 0:
			continue
		# The spine on the floor of the bay, knuckled.
		var spine := []
		var knobs := []
		for i in 9:
			var u := u0 + hu * lerpf(-0.82, 0.82, i / 8.0)
			spine.append(h.at(u, a0, 0.05))
			knobs.append(rib_width * (1.25 if i % 2 == 0 else 0.8))
		pale.tube(spine, knobs, BONE, 5)
		# The ribs out of it, rising from the floor to the rim where the cloth was.
		const REACH := [0.95, 0.7, 1.05, 0.5, 0.88, 0.78]
		for i in ribs:
			var u := u0 + hu * lerpf(-0.55, 0.62, i / maxf(1.0, ribs - 1.0))
			for side: float in [-1.0, 1.0]:
				var r := ha * float(REACH[(i * 2 + (1 if side > 0.0 else 0)) % REACH.size()])
				var path := []
				for j in 6:
					var f := j / 5.0
					if i == 1 and side > 0.0 and f > 0.5:
						break
					var a := a0 + side * r * f
					var uu := u + hu * 0.12 * f * f * (1.0 if i % 2 else -1.0)
					var low := h.at(uu, a, 0.05)
					var bit := h.wave
					h.wave = whole
					var top := h.at(uu, a, 0.04)
					h.wave = bit
					path.append(low.lerp(top, smoothstep(0.0, 0.9, f)))
				pale.tube(path, taper(rib_width * 1.1, rib_width * 0.6, path.size()), BONE, 5)


## A limb eaten to the bone: from `from` a torn black stump, then bare bone over the
## joint to `to`, two bones side by side below it, knobbed, and `digits` of bare
## finger or toe bones fanned on `ahead`. `width` is the bone's at the joint.
func picked(from: Vector3, joint: Vector3, to: Vector3, stump: float, width: float, ahead: Vector3, digits := 4) -> void:
	var cut := from.lerp(joint, 0.5)
	dark.tube([from, from.lerp(cut, 0.6), cut], [stump, stump * 0.92, stump * 0.8], INK, 8)
	var along := (joint - from).normalized()
	var side := along.cross(ahead).normalized()
	if side.length_squared() < 0.5:
		side = along.cross(Vector3.UP).normalized()
	for k: int in 3:
		var t := TAU * k / 3.0 + 0.5
		var at := cut + (side * cos(t) + side.cross(along) * sin(t)) * stump * 0.8
		var tip := at + along * stump * float([0.7, 1.1, 0.5][k]) + (at - cut).normalized() * stump * 0.3
		dark.tri(at - side * stump * 0.3, at + side * stump * 0.3, tip, INK, cut - along * stump)
	pale.tube([from.lerp(joint, 0.3), from.lerp(joint, 0.55), joint.lerp(from, 0.08), joint], [width * 0.85, width * 0.62, width * 0.78, width * 1.25], BONE, 6)
	var below := (to - joint).normalized()
	var across := below.cross(ahead).normalized()
	if across.length_squared() < 0.5:
		across = side
	for s: float in [-1.0, 1.0]:
		var off := across * s * width * 0.55
		pale.tube([joint + off * 0.6 + below * width * 0.6, joint.lerp(to, 0.5) + off, to + off * 0.8], [width * 0.62, width * (0.42 if s > 0.0 else 0.5), width * 0.6], BONE, 5)
	for k in digits:
		var fan := (k - (digits - 1) * 0.5) / maxf(1.0, (digits - 1) * 0.5)
		var way := (below + across * fan * 0.45).normalized()
		var root := to + across * fan * width * 0.9 + below * width * 0.4
		var long := width * float([3.2, 4.0, 3.6, 2.6, 3.0][k % 5])
		var knuckle := root + way * long * 0.5
		pale.tube([root, knuckle], [width * 0.36, width * 0.3], BONE, 4)
		pale.tube([knuckle + way * width * 0.12, root + way * long], [width * 0.28, width * 0.16], BONE, 4)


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
