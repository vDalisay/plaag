extends RefCounted
## The knife of the full-screen announcements: flat shapes laid one over the other,
## kept as triangles, so a drawing is cut once off the main thread and is sharp at
## any size. A page is 720 high with x = 0 down its middle; `half` is half its width.
## docs/work/modes/endless/playtest4/announce/src/preview.py knows the same calls.

enum { INK, WHITE, FOE, GREY, DARK, RED }

var half := 640.0
var points := PackedVector2Array()
var inks := PackedByteArray()
var faces := PackedInt32Array()
var word := []                  # [middle, height, turn] of the name, if it is on the page
var _at := Transform2D.IDENTITY
var _stack: Array[Transform2D] = []

static var _paths := {}
static var _lock := Mutex.new()


# ------------------------------------------------------------------ where and when
func push(at: Vector2, turn := 0.0, size := Vector2.ONE) -> void:
	_stack.append(_at)
	_at = _at * Transform2D(turn, size, 0.0, at)


func pop() -> void:
	_at = _stack.pop_back()


## 0..1 while t runs from a to b.
static func go(t: float, a: float, b: float) -> float:
	return clampf((t - a) / (b - a), 0.0, 1.0)


## The drawing that shows at t of those that begin at `from`, twelve a second.
static func pose(t: float, from: float, drawings: Array) -> Variant:
	return drawings[clampi(floori((t - from) * 12.0 + 0.01), 0, drawings.size() - 1)]


static func roll(k: float, seed_value: float) -> float:
	return fposmod(sin(k * 127.1 + seed_value * 311.7) * 43758.5453, 1.0)


func name_at(middle: Vector2, tall: float, turn := 0.0) -> void:
	word = [_at * middle, tall, turn]


# ------------------------------------------------------------------ lines
## A smooth line through the points, `steps` to a stretch.
static func through(line: Array, steps := 8) -> Array:
	var out := []
	for i in line.size() - 1:
		var a: Vector2 = line[maxi(i - 1, 0)]
		var b: Vector2 = line[i]
		var c: Vector2 = line[i + 1]
		var d: Vector2 = line[mini(i + 2, line.size() - 1)]
		for q in steps:
			out.append(b.cubic_interpolate(c, a, d, float(q) / steps))
	out.append(line[line.size() - 1])
	return out


## The place `u` (0..1) along a line, and the way it goes there.
static func along(line: Array, u: float) -> Vector2:
	var long := 0.0
	for i in line.size() - 1:
		long += (line[i + 1] - line[i]).length()
	var left := clampf(u, 0.0, 1.0) * long
	for i in line.size() - 1:
		var step: float = (line[i + 1] - line[i]).length()
		if left <= step and step > 0.0:
			return line[i].lerp(line[i + 1], left / step)
		left -= step
	return line[line.size() - 1]


static func way(line: Array, u: float) -> Vector2:
	var d: Vector2 = along(line, u + 0.01) - along(line, u - 0.01)
	return d.normalized() if d.length() > 0.0001 else Vector2(1, 0)


# ------------------------------------------------------------------ shapes
func _fan(ring: PackedVector2Array, ink: int) -> void:
	var first := points.size()
	for p in ring:
		points.append(_at * p)
		inks.append(ink)
	for i in range(1, ring.size() - 1):
		faces.append(first)
		faces.append(first + i)
		faces.append(first + i + 1)


func _solid(ring: PackedVector2Array, ink: int) -> void:
	var cut_up := Geometry2D.triangulate_polygon(ring)
	if cut_up.is_empty():
		for part: PackedVector2Array in Geometry2D.offset_polygon(ring, 0.05):
			if not Geometry2D.is_polygon_clockwise(part):
				var again := Geometry2D.triangulate_polygon(part)
				_take(part, again, ink)
		return
	_take(ring, cut_up, ink)


func _take(ring: PackedVector2Array, cut_up: PackedInt32Array, ink: int) -> void:
	var first := points.size()
	for p in ring:
		points.append(_at * p)
		inks.append(ink)
	for i in cut_up:
		faces.append(first + i)


## A block: its rim printed under it.
func mass(ring: Array, ink: int, rim := 0.0, rim_ink := WHITE) -> void:
	var pts := PackedVector2Array(ring)
	if Geometry2D.is_polygon_clockwise(pts):
		pts.reverse()
	if rim > 0.0:
		for part: PackedVector2Array in Geometry2D.offset_polygon(pts, rim, Geometry2D.JOIN_MITER):
			if not Geometry2D.is_polygon_clockwise(part):
				_solid(part, rim_ink)
	_solid(pts, ink)


## Path data (M L H V C Q Z and their small ones); every loop a block of its own.
func path(d: String, ink: int, rim := 0.0, rim_ink := WHITE) -> void:
	var loops := _loops(d)
	if rim > 0.0:
		for ring: Array in loops:
			mass(ring, rim_ink, rim, rim_ink)
	for ring: Array in loops:
		mass(ring, ink)


## A set of black, bone and danger cuts about the joint marked on the print.
func impression(layers: Array, pivot := Vector2.ZERO, turn := 0.0, shift := Vector2.ZERO, size := Vector2.ONE) -> void:
	push(pivot + shift, turn, size)
	push(-pivot)
	for row: Array in layers:
		path(row[1], row[0])
	pop()
	pop()


## 300-unit bust. Run the coat past the bottom edge even at the crest of
## the entrance bounce. The lettering sits above the tallest part of it.
func bust(up: float, across := 0.0, breath := 0.0) -> void:
	push(Vector2(across, 750.0 + up), 0.0, Vector2(2.16 + breath * 0.02, 2.0 + breath * 0.032))
	push(Vector2(-150, -287))


func end_bust() -> void:
	pop()
	pop()


## A cut: nothing at both ends, fattest a third of the way, bowed by `bend`.
func cut(a: Vector2, b: Vector2, width: float, ink := WHITE, bend := 0.0) -> void:
	if (b - a).length() < 0.01:
		return
	var side := (b - a).orthogonal().normalized()
	var ring := PackedVector2Array()
	var back := PackedVector2Array()
	for i in 9:
		var u := i / 8.0
		var mid := a.lerp(b, u) + side * bend * 4.0 * u * (1.0 - u)
		var w := width * 0.5 * pow(sin(PI * pow(u, 0.68)), 0.85)
		ring.append(mid + side * w)
		back.append(mid - side * w)
	var first := points.size()
	for i in 9:
		points.append(_at * ring[i])
		points.append(_at * back[i])
		inks.append(ink)
		inks.append(ink)
	for i in 8:
		var q := first + i * 2
		for n: int in [q, q + 1, q + 2, q + 1, q + 3, q + 2]:
			faces.append(n)


## Broad at a, a point at b.
func wedge(a: Vector2, b: Vector2, width: float, ink := WHITE) -> void:
	var side := (b - a).orthogonal().normalized() * width * 0.5
	_fan(PackedVector2Array([a - side, b, a + side]), ink)


## A band along a line, `widths` spread over it. Pointed ends where a width is 0.
func band(line: Array, widths: Array, ink: int, rim := 0.0, rim_ink := WHITE) -> void:
	if rim > 0.0:
		_strip(line, widths, rim, rim_ink)
	_strip(line, widths, 0.0, ink)


func _strip(line: Array, widths: Array, grow: float, ink: int) -> void:
	var n := line.size()
	var first := points.size()
	for i in n:
		var d: Vector2 = (line[mini(i + 1, n - 1)] - line[maxi(i - 1, 0)]).normalized()
		var at: Vector2 = line[i]
		if i == 0:
			at -= d * grow
		elif i == n - 1:
			at += d * grow
		var f := float(i) / (n - 1) * (widths.size() - 1)
		var j := mini(floori(f), widths.size() - 2)
		var w: float = lerpf(widths[j], widths[j + 1], f - j) * 0.5 + grow
		var side := d.orthogonal() * w
		points.append(_at * (at + side))
		points.append(_at * (at - side))
		inks.append(ink)
		inks.append(ink)
	for i in n - 1:
		var q := first + i * 2
		for m: int in [q, q + 1, q + 2, q + 1, q + 3, q + 2]:
			faces.append(m)


## Not a circle: a round thing cut in `n` strokes of uneven length.
func round(at: Vector2, r: float, ink: int, rim := 0.0, rim_ink := WHITE, seed_value := 1.0, squash := 1.0, n := 22) -> void:
	for pass_ in 2:
		if pass_ == 0 and rim <= 0.0:
			continue
		var ring := PackedVector2Array()
		for i in n:
			var a := TAU * (i + 0.5 * roll(i, seed_value)) / n
			var far := (r * (0.955 + 0.075 * roll(i + 30, seed_value)) + (rim if pass_ == 0 else 0.0))
			ring.append(at + Vector2(cos(a) * far, sin(a) * far * squash))
		_fan(ring, rim_ink if pass_ == 0 else ink)


# ------------------------------------------------------------------ families of cuts
## Cuts growing off a line into the dark, uneven in length, width and place.
## `long` to the left of the way it runs (below 0, to the right), `lean` forward.
func comb(line: Array, long: float, wide: float, n: int, seed_value: float, ink := WHITE, lean := 0.0, from := 0.0, to := 1.0) -> void:
	for i in n:
		var u := lerpf(from, to, (i + 0.15 + 0.7 * roll(i, seed_value)) / n)
		var at := along(line, u)
		var d := way(line, u)
		var off := d.orthogonal() * signf(long) + d * lean
		var l := absf(long) * lerpf(0.35, 1.0, pow(roll(i + 50, seed_value), 0.8))
		cut(at - off.normalized() * l * 0.06, at + off.normalized() * l, wide * lerpf(0.6, 1.0, roll(i + 90, seed_value)) * lerpf(0.4, 1.0, l / absf(long)), ink, l * 0.04 * (roll(i + 7, seed_value) - 0.5))


## A family of strokes laid along a form, as the cards cut fur and folds: `n` lines
## between the lines `a` and `b` (as many points each), each broken into tapering
## cuts about `dash` long with about `gap` between, `wide` on a's side and `wide_b`
## on b's. Every line starts and stops unevenly between `from` and `to` along it.
func flow(a: Array, b: Array, n: int, wide: float, wide_b: float, dash: float, gap: float, seed_value: float, ink := WHITE, from := 0.0, to := 1.0) -> void:
	for i in n:
		var v := (i + 0.5 + 0.5 * (roll(i, seed_value) - 0.5)) / n
		var guide := []
		for j in a.size():
			var p: Vector2 = a[j]
			guide.append(p.lerp(b[j], v))
		var line := through(guide, 6)
		var w := lerpf(wide, wide_b, v)
		var long := 0.0
		for j in line.size() - 1:
			var step: Vector2 = line[j + 1] - line[j]
			long += step.length()
		if long <= 0.0:
			continue
		var s := lerpf(from, from + (to - from) * 0.25, roll(i + 20, seed_value))
		var end := lerpf(from + (to - from) * 0.6, to, roll(i + 40, seed_value))
		var q := 0
		while s < end:
			var e := minf(s + dash / long * lerpf(0.5, 1.5, roll(q * 7 + i, seed_value + 3.0)), end)
			var bit := []
			for m in 5:
				bit.append(along(line, lerpf(s, e, m / 4.0)))
			var ww := w * lerpf(0.6, 1.0, roll(q * 3 + i, seed_value + 5.0))
			band(bit, [0.0, ww, ww * 0.8, 0.0], ink)
			s = e + gap / long * lerpf(0.4, 1.6, roll(q * 5 + i, seed_value + 7.0))
			q += 1


## Rays from a place: uneven gaps, uneven lengths, a torn root.
func rays(c: Vector2, inner: float, outer: float, n: int, seed_value: float, ink := WHITE, from := 0.0, to := TAU, broad := 1.0) -> void:
	for i in n:
		var a := lerpf(from, to, (i + 0.15 + 0.7 * roll(i, seed_value)) / n)
		var d := Vector2(cos(a), sin(a))
		var long := outer * lerpf(0.45, 1.0, pow(roll(i + 40, seed_value), 0.8))
		var root := inner * (1.0 + 0.18 * roll(i + 80, seed_value))
		if long < root * 1.1:
			continue
		var gap := (to - from) / n
		var w := minf(gap * root * 0.9, gap * long * 0.30) * lerpf(0.45, 1.0, roll(i + 11, seed_value)) * broad
		var side := d.orthogonal()
		var mid := lerpf(root, long, 0.42)
		_fan(PackedVector2Array([c + d * root - side * w * 0.45, c + d * mid - side * w * 0.8, c + d * long, c + d * mid + side * w * 0.72, c + d * root * 1.03 + side * w * 0.5]), ink)


## What the gouge left in the cleared wood: short strokes lying round a place.
func chatter(c: Vector2, inner: float, outer: float, n: int, seed_value: float, ink := GREY, turn := 0.0, long := 46.0, wide := 3.0) -> void:
	for i in n:
		var a := TAU * roll(i, seed_value)
		var r := lerpf(inner, outer, sqrt(roll(i + 300, seed_value)))
		var d := Vector2(cos(a), sin(a))
		var at := c + d * r
		if absf(at.x) > half + 30.0 or at.y < -30.0 or at.y > 750.0:
			continue
		var run := d.rotated(turn) * long * lerpf(0.3, 1.0, roll(i + 600, seed_value))
		cut(at - run * 0.5, at + run * 0.5, wide * lerpf(0.5, 1.0, roll(i + 900, seed_value)), ink, run.length() * 0.05 * (roll(i + 70, seed_value) - 0.5))


## The whole page in one ink, or a torn part of it.
func sheet(ink: int) -> void:
	_fan(PackedVector2Array([Vector2(-half - 40, -40), Vector2(half + 40, -40), Vector2(half + 40, 760), Vector2(-half - 40, 760)]), ink)


# ------------------------------------------------------------------ path data
static func _loops(d: String) -> Array:
	_lock.lock()
	if not _paths.has(d):
		_paths[d] = _read(d)
	var out: Array = _paths[d]
	_lock.unlock()
	return out


static func _read(d: String) -> Array:
	var marks := []
	var number := ""
	for ch in d + " ":
		if ch in "0123456789." or ch == "-" and number == "":
			number += ch
			continue
		if number != "":
			marks.append(number.to_float())
			number = ""
		if ch == "-":
			number = "-"
		elif ch in "MLHVCQZmlhvcqz":
			marks.append(ch)
	var loops := []
	var ring := []
	var at := Vector2.ZERO
	var op := ""
	var i := 0
	while i < marks.size():
		if marks[i] is String:
			op = marks[i]
			i += 1
			if op in "Zz":
				if ring.size() > 2:
					loops.append(ring)
				if ring.size():
					at = ring[0]
				ring = []
			continue
		var from := at if op in "mlhvcq" else Vector2.ZERO
		match op.to_upper():
			"M", "L":
				at = from + Vector2(marks[i], marks[i + 1])
				i += 2
				if op in "Mm":
					if ring.size() > 2:
						loops.append(ring)
					ring = []
					op = "L" if op == "M" else "l"
				ring.append(at)
			"H":
				at = Vector2(from.x + marks[i], at.y)
				i += 1
				ring.append(at)
			"V":
				at = Vector2(at.x, from.y + marks[i])
				i += 1
				ring.append(at)
			"Q":
				var c := from + Vector2(marks[i], marks[i + 1])
				var e := from + Vector2(marks[i + 2], marks[i + 3])
				for q in range(1, 9):
					ring.append(at.lerp(c, q / 8.0).lerp(c.lerp(e, q / 8.0), q / 8.0))
				at = e
				i += 4
			"C":
				var c := from + Vector2(marks[i], marks[i + 1])
				var f := from + Vector2(marks[i + 2], marks[i + 3])
				var e := from + Vector2(marks[i + 4], marks[i + 5])
				for q in range(1, 11):
					ring.append(at.bezier_interpolate(c, f, e, q / 10.0))
				at = e
				i += 6
	if ring.size() > 2:
		loops.append(ring)
	# No two points in one place: the triangles cannot have that.
	for k in loops.size():
		var clean := []
		for p: Vector2 in loops[k]:
			if clean.is_empty() or p.distance_squared_to(clean[-1]) > 0.0004:
				clean.append(p)
		if clean.size() > 2 and clean[0].distance_squared_to(clean[-1]) < 0.0004:
			clean.pop_back()
		loops[k] = clean
	return loops
