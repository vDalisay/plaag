extends RefCounted
## The flag snaps in the draught. The lock on his chain lifts, springs
## open and snaps shut across the page, cracking it into pieces.

const Print := preload("res://scripts/modes/endless/announce/quarantine_master_print.gd")
const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const HEAD := "quarantine_master"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
const LIGHT := Vector2(10, 330)
const LOCKED := 1.3
const CRACKS := 8
const BODY := "M-60 -38 Q-60 -56 -42 -56 L42 -56 Q60 -56 60 -38 L60 38 Q60 56 42 56 L-42 56 Q-60 56 -60 38Z"
const KEYHOLE := "M-8 -12 Q-8 -24 0 -24 Q8 -24 8 -12 Q8 -6 4 -3 L7 22 L-7 22 L-4 -3 Q-8 -6 -8 -12Z"

static var _made := {}
static var _guard := Mutex.new()


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_drops(k, k.pose(t, 0.0, [0.3, 0.72, 1.1]), f)
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [14.0, -9.0, 4.0, 0.0]), k.pose(t, STRIKE + 0.083, [-16.0, 10.0, -4.0, 0.0]))
	k.push(jolt)
	_light(k, t, b)
	if t >= RISE:
		var up: float = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_portrait(k, up, t, f)
	if t >= STRIKE + 0.083:
		_cracks(k, t)
	k.pop()
	if t >= HURL and t < STRIKE:
		_flying(k, t)
	if t >= 1.5:
		k.name_at(Vector2(0, 114) + jolt * 0.28, k.pose(t, 1.5, [92.0, 79.0, 85.0]))


# ------------------------------------------------------------------ the page
## His flag comes down over the street like a shutter, its hem flying.
static func _drops(k: Cutter, down: float, f: int) -> void:
	var hem := -60.0 + 860.0 * down
	var ring := [Vector2(-k.half - 60, -60), Vector2(k.half + 60, -60)]
	var n := 9
	var lows := []
	for i in n + 1:
		var x := lerpf(k.half + 60, -k.half - 60, float(i) / n)
		var y := hem + 54.0 * sin(i * 1.7 + f * 1.3) + 30.0 * (k.roll(i, 3.0 + f) - 0.5)
		ring.append(Vector2(x, y))
		lows.append(Vector2(x, y))
	k.mass(ring, Cutter.INK, 8.0, Cutter.WHITE)
	# Its folds, lit, running down out of the top into the hem.
	for i in range(1, n, 2):
		var p: Vector2 = lows[i]
		k.cut(p + Vector2(4, -26), Vector2(p.x + 30.0 * (k.roll(i, 5.0) - 0.5), -60), 14.0 + 6.0 * k.roll(i, 9.0), Cutter.WHITE, 20.0 * (k.roll(i, 2.0) - 0.5))


## The light of his proclamation, broken out behind him.
static func _light(k: Cutter, t: float, b: int) -> void:
	var far: float = k.pose(t, 0.25, [640.0, 1060.0, 1420.0, 1340.0])
	k.rays(LIGHT, 250.0, far, 36, 11.0 + b % 2 * 0.02, Cutter.WHITE, -PI - 0.2, 0.2, 0.52)


static func _portrait(k: Cutter, up: float, t: float, f: int) -> void:
	var gust := sin(f * 0.63)
	k.bust(up, -106.0, sin(t * 4.77))
	k.impression(Print.BODY)
	k.impression(Print.HAT, Vector2(157, 89), 0.024 * sin(t * 5.2))
	k.impression(Print.FLAG, Vector2(67, 33), gust * 0.08, Vector2.ZERO, Vector2(0.94 + 0.06 * gust, 1.0))
	k.cut(Vector2(58, 24), Vector2(21 + gust * 8, 39), 1.8, Cutter.INK, 3.0 * gust)
	# Each side of the chain pays out a link when the lock rises.
	if t < HURL:
		var lift: float = k.pose(t, DRAW, [0.0, 27.0, 79.0])
		var centre := Vector2(138, 243)
		var shift := Vector2(6.0 * sin(t * 6.0) + lift * 0.65, -lift)
		if lift > 0.0:
			for s: float in [-1, 1]:
				var shoulder := centre + Vector2(26 * s, -13)
				var rope := k.through([shoulder, shoulder + shift * 0.45 + Vector2(0, 9), centre + shift], 4)
				k.band(rope, [3.0, 4.0, 3.6], Cutter.WHITE, 1.3, Cutter.INK)
		k.impression(Print.LOCK, centre, sin(t * 5.6) * 0.09 + lift * 0.003, shift)
	k.end_bust()


static func _padlock(k: Cutter, at: Vector2, size: float, turn: float, open: bool, margin := 0.0, ink := Cutter.FOE) -> void:
	k.push(at, turn, Vector2(size, size))
	var shackle: Array
	if open:
		shackle = k.through([Vector2(-38, -50), Vector2(-40, -108), Vector2(-16, -146), Vector2(24, -150), Vector2(46, -122), Vector2(50, -82)], 4)
	else:
		shackle = k.through([Vector2(-38, -50), Vector2(-40, -108), Vector2(-20, -146), Vector2(20, -148), Vector2(40, -110), Vector2(40, -50)], 4)
	if margin > 0.0:
		k.band(shackle, [22.0, 22.0], Cutter.INK, margin / size, Cutter.INK)
		k.path(BODY, Cutter.INK, margin / size, Cutter.INK)
		k.pop()
		return
	k.band(shackle, [22.0, 22.0, 20.0], Cutter.INK if ink == Cutter.INK else Cutter.WHITE, 5.0, Cutter.INK)
	k.path(BODY, ink, 5.0, Cutter.INK)
	if ink == Cutter.INK:
		k.path(KEYHOLE, Cutter.WHITE)
	else:
		# Its far side turned into the dark, two rivets and the keyhole.
		k.cut(Vector2(50, -46), Vector2(51, 46), 13.0, Cutter.INK, -2.0)
		k.round(Vector2(-40, -38), 5.0, Cutter.INK, 0.0, Cutter.INK, 2.0, 1.0, 7)
		k.round(Vector2(36, -38), 5.0, Cutter.INK, 0.0, Cutter.INK, 5.0, 1.0, 7)
		k.path(KEYHOLE, Cutter.INK)
	k.pop()


## The lock thrown, coming at us, snapping shut as it comes.
static func _flying(k: Cutter, t: float) -> void:
	var from := Vector2(-19, 506)
	var hit := _hit(k.half)
	var at: Vector2 = k.pose(t, HURL, [from.lerp(hit, 0.35), from.lerp(hit, 0.75)])
	var size: float = k.pose(t, HURL, [1.2, 1.7])
	var turn: float = k.pose(t, HURL, [-0.5, 0.2])
	var open: bool = k.pose(t, HURL, [true, false])
	var back := Vector2(0.5, -0.86)
	for i in 3:
		var side := back.orthogonal() * (i - 1) * 46.0 * size
		k.cut(at + back * 90.0 * size + side, at + back * (190.0 + 50.0 * i) * size + side * 1.2, 10.0, Cutter.WHITE)
	_padlock(k, at, size, turn, open)


## It strikes: one drawing the other way round.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, 150.0, 1300.0, 41, 7.0, Cutter.INK, 0.0, TAU, 1.3)
	_padlock(k, hit + Vector2(0, 50), 1.8, -0.1, false, 0.0, Cutter.INK)


## Where it struck, the lock hangs shut in the page and the page cracks out from it,
## longest where nothing is in the way, a ring of cracks joining them.
static func _cracks(k: Cutter, t: float) -> void:
	var g := _shape(k.half)
	var hit := _hit(k.half)
	var step: int = k.pose(t, STRIKE + 0.083, [0, 1, 2, 3])
	var long: float = [90.0, 170.0, 250.0, 330.0][step]
	var reached := []
	for i in CRACKS:
		var line: Array = g.cracks[i]
		var d: Vector2 = (line[1] - line[0]).normalized()
		var reach := 1.0
		if d.y > 0.45:
			reach = 0.55
		elif d.x < -0.6:
			reach = 0.6
		reached.append(long * reach)
		var part := [hit.lerp(line[0], 0.72)]
		part.append_array(_upto(line, long * reach))
		k.band(part, [18.0, 15.0, 10.0, 5.0, 0.0], Cutter.WHITE, 5.0, Cutter.INK)
	if step >= 2:
		for i in CRACKS:
			var j := (i + 1) % CRACKS
			var a: Array = g.cracks[i]
			var e: Array = g.cracks[j]
			if reached[i] < _length(a, 2) or reached[j] < _length(e, 2) or k.roll(i, 6.0) < 0.3:
				continue
			k.band(k.through([a[2], g.mids[i], e[2]], 3), [0.0, 9.0, 11.0, 8.0, 0.0], Cutter.WHITE, 4.0, Cutter.INK)
	_padlock(k, hit, LOCKED, 0.0, false)


# ------------------------------------------------------------------ how it goes
## Where the lock strikes: by his far shoulder, clear of his face.
static func _hit(half: float) -> Vector2:
	return Vector2(minf(440.0, half - 190.0), 250.0)


## How far along a line its point `i` is.
static func _length(line: Array, i: int) -> float:
	var long := 0.0
	for q in i:
		long += (line[q + 1] - line[q]).length()
	return long


## A line cut off `long` along it.
static func _upto(line: Array, long: float) -> Array:
	var out := [line[0]]
	var left := long
	for i in line.size() - 1:
		var a: Vector2 = line[i]
		var e: Vector2 = line[i + 1]
		var step := (e - a).length()
		if step >= left:
			out.append(a.lerp(e, left / maxf(step, 0.001)))
			return out
		out.append(e)
		left -= step
	return out


## The cracks out of the lock: where each starts, its jagged way out past the page, and
## the ring that joins them.
static func _shape(half: float) -> Dictionary:
	_guard.lock()
	if _made.has(half):
		var known: Dictionary = _made[half]
		_guard.unlock()
		return known
	var hit := _hit(half)
	var cracks := []
	for i in CRACKS:
		var a := TAU * (i + 0.3 * (Cutter.roll(i, 2.0) - 0.5)) / CRACKS - PI * 0.5
		var d := Vector2.from_angle(a)
		var r := (100.0 + 112.0 * maxf(0.0, -d.y)) * (0.9 + 0.2 * Cutter.roll(i, 3.0))
		var at := hit + d * r
		var line := [at]
		for s: float in [52.0, 60.0, 78.0, 100.0, 150.0]:
			at += d.rotated(0.36 * (Cutter.roll(i * 7 + line.size(), 5.0) - 0.5)) * s
			line.append(at)
		line.append(at + d * (half * 2.0 + 900.0))
		cracks.append(line)
	var mids := []
	for i in CRACKS:
		var p: Vector2 = cracks[i][2]
		var q: Vector2 = cracks[(i + 1) % CRACKS][2]
		var m := p.lerp(q, 0.5)
		mids.append(m + (m - hit).normalized() * 24.0 * (Cutter.roll(i, 8.0) - 0.4))
	var made := {"cracks": cracks, "mids": mids}
	_made[half] = made
	_guard.unlock()
	return made


## The middle with the lock in it, a ring of shards round it, and the rest of the page in
## shards beyond those.
static func pieces(half: float) -> Array:
	var g := _shape(half)
	var hit := _hit(half)
	var middle := []
	for i in CRACKS:
		middle.append(g.cracks[i][0])
	var out := [middle]
	for i in CRACKS:
		var j := (i + 1) % CRACKS
		var a: Array = g.cracks[i]
		var e: Array = g.cracks[j]
		out.append([a[0], a[1], a[2], g.mids[i], e[2], e[1], e[0]])
	for i in CRACKS:
		var j := (i + 1) % CRACKS
		var a: Array = g.cracks[i]
		var e: Array = g.cracks[j]
		var far: Vector2 = hit + (g.mids[i] - hit).normalized() * (half * 2.0 + 900.0) * 1.6
		out.append([a[2], a[3], a[4], a[5], a[6], far, e[6], e[5], e[4], e[3], e[2], g.mids[i]])
	return out


static func behind(_t: float) -> int:
	return -1


## The lock drops through first with the middle of the page; a drawing later the ring
## of shards falls, and then the rest, each turning as it goes.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	if i == 0:
		return Transform2D(0.3 * u, Vector2(0, 760.0 * u * u))
	var outer := i > CRACKS
	var wait := 0.36 if outer else 0.16
	var v := maxf(0.0, u - wait) / (1.0 - wait)
	var j := (i - 1) % CRACKS
	var g := _shape(half)
	var out: Vector2 = (g.mids[j] - _hit(half)).normalized()
	return Transform2D((0.5 if j % 2 else -0.4) * v, out * 160.0 * v + Vector2(0, 900.0 * v * v))
