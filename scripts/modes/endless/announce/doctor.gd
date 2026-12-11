extends RefCounted
## The Plague Doctor as the user drew him: hunched under his hat, the hooked beak,
## one teal eye, the stitched face, his staff in one glove and a flask in the other,
## his cape a black hill. Over the top: the eye opens alone in the dark, lightning
## shows all of him, a bone moon bursts behind him and his staff shakes the page;
## then he hurls the flask at us, it bursts teal over the page and the page breaks
## along the cracks it made. The drawing is traced in doctor_print.gd.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const Print := preload("res://scripts/modes/endless/announce/doctor_print.gd")
const END := 4.1
const TEAR := 3.6
const STILL := 1.9
const MOON := Vector2(-70, 215)
const MOON_R := 270.0
const SMASH := Vector2(0, 330)
const THROWN := 2.6            # the flask leaves his hand
const BURST := 3.05            # it bursts on the page
const STAFF_FOOT := Vector2(-222, 600)
const SHARDS := 9


static func draw(k: Cutter, t: float, f: int) -> void:
	k.sheet(Cutter.INK)
	k.push(_shake(t, f))
	if t < 0.5:
		_dark(k, t, f)
	elif t < 0.58:
		# Lightning: all of him, black on bone, as he was drawn.
		k.sheet(Cutter.WHITE)
		_figure(k, t, f, true)
	elif t < 0.66:
		# Its after-image: the shape of him burnt into the eye.
		k.push(Print.FOOT)
		k.path(Print.SILHOUETTE, Cutter.WHITE)
		k.pop()
		k.pop()
		return
	else:
		var near := 1.0 + 0.07 * Cutter.go(t, 0.7, 2.6)
		k.push(Vector2(0, 420), 0.0, Vector2(near, near))
		k.push(Vector2(0, -420))
		_moon(k, t, f)
		_figure(k, t, f, t < THROWN)
		_thump(k, t, f)
		if t < THROWN:
			_fumes(k, t, f)
		k.pop()
		k.pop()
		if t >= 2.3 and t < BURST:
			_flight(k, t, f)
		if t >= BURST:
			_splash(k, t, f)
	if t >= 1.5:
		k.name_at(Vector2(0, 656), Cutter.pose(t, 1.5, [168, 124, 104, 100]))
	k.pop()


## The page shakes when the moon bursts, when the staff comes down and when the flask hits.
static func _shake(t: float, f: int) -> Vector2:
	var amp := 0.0
	for at: float in [0.66, 1.02, BURST]:
		if t >= at:
			amp = maxf(amp, 16.0 * (1.0 - Cutter.go(t, at, at + 0.4)))
	return Vector2(Cutter.roll(f, 1.0) - 0.5, Cutter.roll(f, 2.0) - 0.5) * 2.0 * amp


## In the dark only the eye: it opens, flickers, narrows on us.
static func _dark(k: Cutter, t: float, f: int) -> void:
	var at := Print.FOOT + Print.EYE_AT
	var open := Cutter.go(t, 0.12, 0.3)
	if t > 0.36 and t < 0.42:
		open = 0.25
	if open <= 0.0:
		return
	k.push(at, 0.0, Vector2(2.2, 2.2 * open))
	for row: Array in Print.EYE:
		k.path(row[1], row[0])
	k.pop()
	if open >= 1.0:
		for i in 4:
			var d := Vector2.from_angle(PI * (0.95 + 0.37 * i) + 0.1 * (f % 2))
			k.cut(at + d * 30.0, at + d * lerpf(70.0, 120.0, Cutter.roll(i, 3.0 + f % 2)), 3.0, Cutter.FOE)


## The drawing, about the hem's foot; without its flask once it is thrown.
static func _figure(k: Cutter, t: float, f: int, flask: bool) -> void:
	var rise := 1.0 + 0.025 * (1.0 - Cutter.go(t, 0.66, 0.9))
	var dip := 1.0 - 0.03 * sin(PI * Cutter.go(t, 0.96, 1.2))
	var lean := 0.0
	if t >= 2.3:
		lean = -0.035 * sin(PI * minf(1.0, Cutter.go(t, 2.3, 2.9)))
	k.push(Print.FOOT, lean, Vector2(1.0 / dip * rise, dip * rise))
	for row: Array in Print.BODY:
		k.path(row[1], row[0])
	k.pop()
	if flask:
		_flask(k, Print.FOOT + Print.FLASK_AT, 0.0, 1.0)
	# The eye burns.
	if t >= 1.1 and t < 1.6:
		var eye := Print.FOOT + Print.EYE_AT
		var u := 1.0 - Cutter.go(t, 1.1, 1.6)
		for i in 5:
			var d := Vector2.from_angle(PI * (0.85 + 0.3 * i) + 0.12 * (f % 2))
			k.cut(eye + d * 18.0, eye + d * (24.0 + 90.0 * u * Cutter.roll(i, 9.0 + f % 3)), 3.4 * u + 1.0, Cutter.FOE)


static func _flask(k: Cutter, at: Vector2, turn: float, size: float) -> void:
	k.push(at, turn, Vector2(size, size))
	for row: Array in Print.FLASK:
		k.path(row[1], row[0])
	k.pop()


## A bone moon bursting behind him, rays flung out of it, the clouds cut across it.
static func _moon(k: Cutter, t: float, f: int) -> void:
	var u := Cutter.go(t, 0.66, 0.92)
	var r := MOON_R * (u * (1.0 + 0.18 * sin(PI * u)))
	var burst := 1.0 - Cutter.go(t, 0.66, 1.4)
	k.rays(MOON, r + 10.0, r + 140.0 + 520.0 * burst, 20 + int(16.0 * burst), 7.0 + f % 2, Cutter.WHITE, 0.0, TAU, 0.5 + 1.2 * burst)
	if r <= 1.0:
		return
	k.round(MOON, r, Cutter.WHITE, 0.0, Cutter.WHITE, 3.0 + f % 2, 1.0, 40)
	for i in 7:
		var y := MOON.y - r * 0.8 + i * r * 0.27
		var wide := sqrt(maxf(0.0, r * r - (y - MOON.y) * (y - MOON.y)))
		var x0 := MOON.x - wide * lerpf(1.1, 0.4, Cutter.roll(i, 4.0))
		var x1 := MOON.x + wide * lerpf(0.2, 1.1, Cutter.roll(i, 5.0))
		k.cut(Vector2(x0, y), Vector2(x1, y + 6.0 * (Cutter.roll(i, 6.0) - 0.5)), lerpf(5.0, 11.0, Cutter.roll(i, 8.0)), Cutter.INK)
	# The ground lit under him.
	for i in 9:
		var y := Print.FOOT.y - 6.0 + i * 9.0
		var reach := (k.half + 40.0) * lerpf(0.45, 1.0, Cutter.roll(i, 12.0)) * u
		var w := lerpf(4.0, 1.4, i / 8.0)
		k.cut(Vector2(-reach, y), Vector2(-120.0 - 30.0 * Cutter.roll(i, 13.0), y + 2.0), w)
		k.cut(Vector2(140.0 + 30.0 * Cutter.roll(i, 14.0), y + 2.0), Vector2(reach, y), w)


## The staff comes down: a ring of bone off its foot and chips flung up.
static func _thump(k: Cutter, t: float, f: int) -> void:
	if t < 1.02 or t > 1.6:
		return
	var u := Cutter.go(t, 1.02, 1.6)
	var arc := []
	for i in 17:
		var a := PI * (1.0 + i / 16.0)
		arc.append(STAFF_FOOT + Vector2(cos(a) * (60.0 + 420.0 * u), sin(a) * (14.0 + 70.0 * u)))
	var w := 9.0 * (1.0 - u)
	k.band(arc, [0.0, w, w * 1.2, w, 0.0, w * 0.8, w, 0.0, w, w * 1.1, 0.0, w, w * 0.7, w, 0.0, w, 0.0], Cutter.WHITE)
	for i in 10:
		var d := Vector2.from_angle(PI * lerpf(1.1, 1.9, Cutter.roll(i, 15.0)))
		var at := STAFF_FOOT + d * (30.0 + 260.0 * u * Cutter.roll(i, 16.0)) + Vector2(0, 160.0 * u * u)
		k.cut(at, at + d * 18.0, 5.0 * (1.0 - u) + 1.0)


## His cure breathing out of the open flask.
static func _fumes(k: Cutter, t: float, f: int) -> void:
	var cork := Print.FOOT + Print.FLASK_AT + Vector2(-2, -60)
	var sway := (f % 2) * 6.0 - 3.0
	var tall := 1.0 + 0.6 * Cutter.go(t, 1.2, 2.3)
	k.band(k.through([cork, cork + Vector2(16 + sway, -34) * tall, cork + Vector2(-8, -70) * tall, cork + Vector2(14 - sway, -104) * tall, cork + Vector2(38, -124) * tall]), [2.0, 6.0, 8.0, 6.0, 3.0, 0.0], Cutter.FOE)
	k.band(k.through([cork + Vector2(4, -44) * tall, cork + Vector2(-18, -60) * tall, cork + Vector2(-14, -84) * tall]), [0.0, 4.0, 2.0, 0.0], Cutter.FOE)


## He draws the flask back and hurls it at us, turning over and over, the page
## rushing past it.
static func _flight(k: Cutter, t: float, f: int) -> void:
	var rest := Print.FOOT + Print.FLASK_AT
	if t < THROWN:
		var u := Cutter.go(t, 2.3, THROWN)
		_flask(k, rest + Vector2(34, -70) * sin(PI * 0.5 * u), -0.35 * u, 1.0)
		return
	var u := Cutter.go(t, THROWN, BURST)
	var from := rest + Vector2(34, -70)
	var at := from.lerp(SMASH, pow(u, 1.4)) + Vector2(0, -120.0 * sin(PI * u))
	var size := 1.0 + 5.0 * pow(u, 2.4)
	k.rays(SMASH, 260.0 + 200.0 * (1.0 - u), 1400.0, 34, 17.0 + f % 3, Cutter.WHITE, 0.0, TAU, 0.35 + 0.5 * u)
	# The streaks it leaves.
	var back := (from - at).normalized()
	for i in 5:
		var side := back.orthogonal() * (Cutter.roll(i, 18.0) - 0.5) * 90.0 * size
		k.cut(at + side + back * 50.0 * size, at + side + back * (140.0 + 120.0 * Cutter.roll(i, 19.0)) * size, 5.0 + 3.0 * size)
	_flask(k, at, -0.35 - 9.0 * u, size)


## It bursts: a flash, then the teal flung over the page, glass, drips, and the
## page cracked from it outwards along the lines it will break on.
static func _splash(k: Cutter, t: float, f: int) -> void:
	if t < BURST + 0.08:
		k.sheet(Cutter.WHITE)
		k.mass(_splat(SMASH, 170.0, 0.0, 1.0), Cutter.FOE)
		return
	var u := Cutter.go(t, BURST, BURST + 0.25)
	var run := Cutter.go(t, BURST + 0.1, TEAR)
	# The cracks first, out from the splash to the edges.
	for i in SHARDS:
		var line := _crack(i, k.half)
		var cut := []
		var reach := maxi(2, int(line.size() * minf(1.0, 0.2 + run * 1.4)))
		for j in reach:
			cut.append(line[j])
		k.band(cut, [18.0, 13.0, 10.0, 7.0, 4.0], Cutter.WHITE)
		k.band(cut, [8.0, 5.0, 3.5, 2.0, 1.0], Cutter.INK)
	# Every outline first, then every fill, so the lobes run into the splash unbroken.
	for pass_ in 2:
		var ink := Cutter.INK if pass_ == 0 else Cutter.FOE
		var grow := 14.0 if pass_ == 0 else 0.0
		for i in 9:
			var a := TAU * (i + 0.6 * Cutter.roll(i, 43.0)) / 9.0
			var d := Vector2(cos(a), sin(a) * 0.86)
			var long := (70.0 + 170.0 * Cutter.roll(i, 44.0)) * (0.3 + 0.7 * u) + 50.0 * run
			var root := SMASH + d * 190.0
			var tip := root + d * long + d.orthogonal() * 40.0 * (Cutter.roll(i, 45.0) - 0.5)
			var w := lerpf(44.0, 76.0, Cutter.roll(i, 46.0))
			k.band(k.through([root - d * 40.0, root.lerp(tip, 0.5) + d.orthogonal() * 14.0, tip]), [w * 2.0 + grow, w * 1.0 + grow, w * 0.7 + grow, w * 0.8 + grow, w * 0.7 + grow], ink)
			k.round(tip, w * 0.62 + grow * 0.5, ink, 0.0, ink, 47.0 + i, 0.9, 16)
		k.mass(_splat(SMASH, 210.0 + 130.0 * u + grow * 0.5, u, 0.0), ink)
	# Streaks flung through it from where it hit.
	for i in 13:
		var d := Vector2.from_angle(TAU * (i + 0.5 * Cutter.roll(i, 48.0)) / 13.0)
		var r0 := lerpf(30.0, 90.0, Cutter.roll(i, 49.0))
		k.cut(SMASH + d * r0, SMASH + d * (r0 + (70.0 + 130.0 * Cutter.roll(i, 50.0)) * (0.5 + 0.5 * u)), lerpf(6.0, 12.0, Cutter.roll(i, 51.0)), Cutter.INK, 6.0 * (Cutter.roll(i, 52.0) - 0.5))
	# Drips running down off its lower rim.
	for i in 8:
		var x := SMASH.x + lerpf(-280.0, 280.0, (i + 0.5 * Cutter.roll(i, 23.0)) / 8.0)
		var top := SMASH.y + 160.0 + 40.0 * Cutter.roll(i, 24.0)
		var long := (40.0 + 260.0 * Cutter.roll(i, 25.0)) * run
		var w := lerpf(16.0, 30.0, Cutter.roll(i, 26.0))
		k.band([Vector2(x, top - 30.0), Vector2(x, top + long * 0.5), Vector2(x + 2.0, top + long)], [w, w * 0.6, w * 0.9], Cutter.FOE)
		k.round(Vector2(x + 2.0, top + long + w * 0.3), w * 0.62, Cutter.FOE, 0.0, Cutter.WHITE, 27.0 + i, 1.0, 12)
	# Gouts flung off along the tongues.
	for i in 12:
		var a := TAU * Cutter.roll(i, 28.0)
		var d := Vector2(cos(a), sin(a) * 0.86)
		var r := (360.0 + 360.0 * Cutter.roll(i, 29.0)) * (0.4 + 0.6 * u) + 120.0 * run
		k.round(SMASH + d * r, lerpf(10.0, 30.0, Cutter.roll(i, 30.0)) * (1.0 - 0.4 * run), Cutter.FOE, 0.0, Cutter.WHITE, 31.0 + i, 1.0, 12)
	# Its wet light, and the glass.
	for i in 9:
		var a := TAU * Cutter.roll(i, 32.0)
		var at := SMASH + Vector2(cos(a), sin(a)) * 150.0 * Cutter.roll(i, 33.0)
		k.cut(at, at + Vector2(cos(a + 1.3), sin(a + 1.3)) * lerpf(30.0, 80.0, Cutter.roll(i, 34.0)), lerpf(5.0, 10.0, Cutter.roll(i, 35.0)))
	for i in 14:
		var d := Vector2.from_angle(TAU * Cutter.roll(i, 36.0))
		var at := SMASH + d * (120.0 + 700.0 * u * Cutter.roll(i, 37.0) + 160.0 * run)
		var side := d.orthogonal() * lerpf(10.0, 24.0, Cutter.roll(i, 38.0))
		k.mass([at - d * 34.0, at + side, at + d * 30.0, at - side * 0.6], Cutter.WHITE, 3.0, Cutter.INK)


## A splash's edge: lumpy all round, never a circle.
static func _splat(at: Vector2, r: float, u: float, seed_value: float) -> Array:
	var ring := []
	for i in 48:
		var a := TAU * i / 48.0
		var lump := 1.0 + 0.13 * sin(3.0 * a + 1.3 + seed_value) + 0.09 * sin(7.0 * a + 0.4) + 0.06 * sin(13.0 * a + 2.0 + seed_value) * (0.5 + u)
		ring.append(at + Vector2(cos(a), sin(a) * 0.86) * r * lump)
	return ring


## The line the page breaks along between shard i - 1 and shard i, splash outwards.
static func _crack(i: int, half: float) -> Array:
	var a := TAU * (i + 0.35 * (Cutter.roll(i, 40.0) - 0.5)) / SHARDS - PI * 0.5
	var d := Vector2.from_angle(a)
	var out := []
	for j in 9:
		var r := 90.0 + j * (half + 400.0) / 8.0
		var jag := (Cutter.roll(i * 9 + j, 41.0) - 0.5) * 50.0 if j > 0 else 0.0
		out.append(SMASH + d * r + d.orthogonal() * jag)
	return out


static func pieces(half: float) -> Array:
	var out := []
	for i in SHARDS:
		var a := _crack(i, half)
		var b := _crack((i + 1) % SHARDS, half)
		var ring := [SMASH]
		ring.append_array(a)
		b.reverse()
		ring.append_array(b)
		out.append(ring)
	return out


static func behind(_t: float) -> int:
	return -1


## Each shard flung out from the splash, turning, falling.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	var a := TAU * (i + 0.5) / SHARDS - PI * 0.5
	var d := Vector2.from_angle(a)
	var spin := (Cutter.roll(i, 42.0) - 0.5) * 1.6
	return Transform2D(spin * u, d * half * 1.5 * u * (0.6 + u) + Vector2(0, 260.0 * u * u))
