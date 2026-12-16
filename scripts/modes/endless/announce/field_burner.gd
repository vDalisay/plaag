extends RefCounted
## The Burning Rider (id field_burner, his old name). Dust and dark gallop across the page;
## he comes up out of it on his black draught horse, blinkered, the hames horns over its
## collar, a farmer in a sack with the eyes cut out of it, his hayfork levelled with a
## burning wad on its tines and a burning bale on a chain behind. He draws the fork back and
## drives it: the page is ripped through along a burning furrow and falls apart.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const HEAD := "field_burner"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.33
const DRAW := 2.17
const HIT := 2.5
## Where the sack is at rest; the horse's brow from there; where the tines are at rest.
const SACK := Vector2(30, 302)
const HORSE := Vector2(-40, 150)
const TINES := Vector2(-446, 6)
## The rider's smock, and the horse's neck and head (pointing down its face from the brow).
const SMOCK := "M-86 52 Q-150 70 -206 132 Q-250 190 -262 300 L-250 440 L300 440 L290 300 Q270 170 200 112 Q150 70 88 54Z"
const SACK_PATH := "M-74 -4 Q-88 -66 -52 -96 Q-86 -104 -98 -84 Q-94 -116 -40 -112 Q0 -122 44 -114 Q92 -124 104 -96 Q96 -84 74 -90 Q100 -50 86 8 Q76 64 4 72 Q-68 68 -74 -4Z"
const NECK := "M10 -4 Q-110 6 -236 96 Q-300 160 -330 420 L-40 420 Q-60 260 -30 140 Q-14 90 -40 64Z"
const MUZZLE := "M0 0 Q64 -12 124 18 Q194 58 238 118 Q256 148 244 172 Q230 198 198 198 L172 190 Q150 198 120 180 Q82 152 62 132 Q30 120 8 122 Q-34 112 -44 70 Q-44 28 0 0Z"
const EARS := "M-4 6 L14 -76 L34 -2Z M-26 12 L-38 -62 L2 4Z"
const BLINKER := "M46 18 L100 6 L108 62 L54 74Z"
## The light along the horse's face and neck: [from, to, width, bow].
const FACE_CUTS := [[40, -2, 226, 120, 10.0, -6.0], [60, 18, 170, 78, 5.0, -3.0], [-28, 100, 50, 128, 8.0, 6.0], [70, 132, 170, 186, 4.0, 3.0],
		[200, 196, 240, 168, 4.0, 2.0], [-40, 60, -30, 110, 4.0, 0.0]]
## The sack's weave and shade, down its far side and under the eyes: [from, to, width, bow].
const WEAVE := [[50, -84, 70, 40, 14.0, -5.0], [64, -66, 82, 16, 9.0, -4.0], [36, -78, 50, 52, 6.0, -3.0], [22, -60, 30, 40, 4.0, -2.0], [-54, -70, -66, 30, 5.0, 3.0],
		[-20, 8, 34, 14, 5.0, 3.0], [-62, 30, 0, 60, 8.0, -3.0], [6, 42, 70, 40, 7.0, 3.0], [-50, -104, -6, -100, 4.0, 2.0], [24, -104, 70, -110, 5.0, -2.0],
		[-90, -88, -60, -98, 4.0, 2.0], [76, -96, 100, -98, 4.0, -1.0], [-36, -12, -20, 4, 3.0, 0.0]]
## The smock's folds by the wad's light: [from, to, width, bow].
const FOLDS := [[-120, 78, -196, 250, 12.0, 8.0], [-150, 120, -232, 330, 8.0, 5.0], [-84, 90, -110, 300, 7.0, 3.0], [-50, 96, -56, 260, 5.0, 2.0],
		[120, 70, 200, 220, 5.0, -4.0], [170, 110, 252, 300, 4.0, -3.0], [-212, 160, -244, 300, 6.0, -3.0]]


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := floori(f / 3.0)
	if t < 0.25:
		_comes(k, k.pose(t, 0.0, [0.30, 0.66, 1.06]), b)
		return
	if t >= HIT and t < HIT + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= HIT + 0.083:
		jolt = Vector2(k.pose(t, HIT + 0.083, [-18.0, 10.0, -4.0, 0.0]), k.pose(t, HIT + 0.083, [14.0, -9.0, 4.0, 0.0]))
	k.push(jolt)
	var up: float = k.pose(t, RISE, [520.0, 340.0, 170.0, 54.0, -18.0, 6.0, 0.0])
	var pull: float = k.pose(t, DRAW, [0.0, 0.4, 0.82, 1.0])
	if t >= HIT:
		pull = -0.6
	# The gallop under him, by the drawing: down, up, up, down.
	var bob: float = [0.0, -12.0, -16.0, -4.0][b % 4]
	k.rays(SACK + Vector2(0, 30.0 + up), 340.0, 1080.0, 33, 4.0 + b % 2 * 0.02, Cutter.WHITE, -0.30, PI + 0.24, 0.62)
	k.push(SACK + Vector2(0, up + bob))
	rider(k, pull, b)
	k.pop()
	if t >= HIT + 0.083:
		_furrow(k, t, b)
	k.pop()
	if t >= 1.5:
		k.name_at(Vector2(0, 114) + jolt * 0.28, k.pose(t, 1.5, [120.0, 98.0, 104.0]))


## Dark and dust gallop across the page from its right.
static func _comes(k: Cutter, swept: float, b: int) -> void:
	var edge := k.half + 60.0 - (k.half * 2.0 + 160.0) * swept
	var ring := [Vector2(k.half + 60, -60), Vector2(k.half + 60, 780)]
	for i in 19:
		var y := lerpf(780.0, -60.0, i / 18.0)
		ring.append(Vector2(edge + 80.0 * k.roll(i, 2.0 + b % 2) + 40.0 * sin(i * 1.7), y))
	k.mass(ring, Cutter.INK)
	for i in 8:
		var y := 520.0 + 200.0 * k.roll(i, 3.0)
		var x := edge - 40.0 - 160.0 * k.roll(i, 6.0 + b % 2)
		k.cut(Vector2(x + 60.0, y), Vector2(x - 50.0, y - 30.0 * k.roll(i, 8.0)), 12.0 + 10.0 * k.roll(i, 4.0), Cutter.INK, 6.0)


# ------------------------------------------------------------------ him
## The Rider about his sack: the bale behind, his smock, his arms, the fork, the sack, and
## the horse's neck and head in front of him. The HUD head is cut from this (portraits.gd).
static func rider(k: Cutter, pull: float, b: int) -> void:
	_bale(k, Vector2(470, -40), -0.24, b)
	k.band(k.through([Vector2(214, 120), Vector2(310, 70), Vector2(418, -6)], 3), [9.0, 9.0, 9.0], Cutter.INK, 3.0, Cutter.WHITE)
	for i in 6:
		var at := Vector2(214, 120).lerp(Vector2(424, -12), (i + 0.5) / 6.0)
		k.round(at, 8.0, Cutter.INK, 3.0, Cutter.WHITE, float(i), 1.8 if i % 2 == 0 else 0.5, 8)
	k.path(SMOCK, Cutter.INK)
	for c: Array in FOLDS:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, c[5])
	k.band(k.through([Vector2(-84, 60), Vector2(-150, 82), Vector2(-196, 120)], 4), [0.0, 10.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(92, 60), Vector2(150, 78)], 3), [0.0, 5.0, 0.0], Cutter.WHITE)
	_sack(k)
	# The horse facing the way he charges, mirrored so its head goes out to the left.
	k.push(HORSE, 0.0, Vector2(-1.3, 1.3))
	horse(k, b)
	k.pop()
	# His left fist in the mane, the knuckles lit.
	for i in 4:
		var at := Vector2(52 + i * 15.0, 214 - i * 4.0)
		k.cut(at, at + Vector2(6, 12), 6.0, Cutter.WHITE, 2.0)
	_fork(k, pull, b)


## The sack over his head: bone, tied at the neck, its corners stood up like ears; the shade
## of it hatched, two holes cut ragged for eyes, the mouth stitched.
static func _sack(k: Cutter) -> void:
	k.path(SACK_PATH, Cutter.WHITE, 4.0, Cutter.INK)
	for c: Array in WEAVE:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK, c[5])
	# The holes: ragged, uneven, the dark in them.
	k.path("M-58 -46 L-46 -60 L-36 -54 L-22 -60 L-10 -42 L-14 -24 L-26 -20 L-34 -14 L-50 -22 L-56 -32Z", Cutter.INK)
	k.path("M12 -44 L24 -58 L36 -50 L48 -52 L56 -34 L48 -18 L34 -20 L22 -14 L14 -26Z", Cutter.INK)
	# The stitched mouth.
	k.cut(Vector2(-30, 26), Vector2(26, 20), 4.0, Cutter.INK, 3.0)
	for x: float in [-24.0, -12.0, -4.0, 9.0, 18.0]:
		k.cut(Vector2(x - 2, 15), Vector2(x + 3, 32), 3.0, Cutter.INK)
	# Tied at the neck: the cord, the gather of the sack under it.
	k.band(k.through([Vector2(-58, 52), Vector2(-10, 64), Vector2(40, 60), Vector2(72, 46)], 4), [7.0, 9.0, 9.0, 6.0], Cutter.INK, 2.5, Cutter.WHITE)
	k.band(k.through([Vector2(40, 60), Vector2(54, 88), Vector2(46, 112)], 3), [5.0, 4.0, 0.0], Cutter.INK, 2.5, Cutter.WHITE)
	for x: float in [-40.0, -16.0, 10.0, 36.0]:
		k.wedge(Vector2(x, 70), Vector2(x + 4.0, 96), 12.0, Cutter.WHITE)


## The horse at its poll, its head out to the right and down, in profile: its neck arched
## back down off the page under him, the collar and its hames horns, the mane; the face
## blinkered, bridled, the nostril flared and its breath out of it.
static func horse(k: Cutter, b: int) -> void:
	k.path(NECK, Cutter.INK)
	for i in 10:
		var u := i / 9.0
		var at := Vector2(lerpf(-10, -250, u), lerpf(-6, 130, u) - 30.0 * sin(PI * u))
		k.cut(at, at + Vector2(-26 - 16.0 * k.roll(i, 2.0), 46 + 24.0 * k.roll(i, 3.0)), 8.0 + 5.0 * k.roll(i, 5.0), Cutter.WHITE, 5.0)
	k.cut(Vector2(-60, 120), Vector2(-120, 330), 8.0, Cutter.WHITE, 8.0)
	k.cut(Vector2(-40, 200), Vector2(-60, 400), 5.0, Cutter.WHITE, 4.0)
	k.push(Vector2.ZERO, -0.22 + 0.04 * sin(b * 1.9))
	k.path(EARS, Cutter.INK, 3.0, Cutter.WHITE)
	k.path(MUZZLE, Cutter.INK)
	# The light along its face, from the poll down the nose; a thin light under the jaw.
	k.band(k.through([Vector2(-6, 4), Vector2(64, -8), Vector2(124, 20), Vector2(190, 60), Vector2(236, 118), Vector2(250, 150)], 4), [0.0, 7.0, 8.0, 7.0, 5.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(204, 196), Vector2(170, 192), Vector2(120, 180), Vector2(70, 140)], 3), [0.0, 4.0, 4.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(-40, 60), Vector2(-30, 100), Vector2(2, 122)], 3), [0.0, 4.0, 0.0], Cutter.WHITE)
	# Its mouth wrenched open on the bit, the teeth in it.
	k.path("M244 172 Q226 186 202 190 L176 188 Q200 176 216 168Z", Cutter.WHITE)
	for c: Array in [[208, 172, 210, 184], [222, 168, 226, 180], [196, 178, 196, 188]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), 5.0, Cutter.INK)
	for c: Array in [[6, -4, 40, 34], [18, -8, 56, 24], [-4, 2, 22, 40]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), 6.0, Cutter.WHITE, 3.0)
	for c: Array in FACE_CUTS:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, c[5])
	# The blinker over its eye, stitched round; the bridle; the bit; the nostril.
	# The eye rolled white under the blinker's edge.
	k.path("M70 74 Q86 64 104 72 Q90 84 70 74Z", Cutter.WHITE)
	k.round(Vector2(96, 73), 3.5, Cutter.INK, 0.0, Cutter.INK, 1.0, 1.0, 6)
	k.path(BLINKER, Cutter.INK, 4.0, Cutter.WHITE)
	k.cut(Vector2(58, 26), Vector2(100, 18), 4.0, Cutter.WHITE, -2.0)
	k.cut(Vector2(60, 60), Vector2(96, 54), 3.0, Cutter.WHITE, 2.0)
	# The bit's ring at the mouth's corner, grey iron.
	k.round(Vector2(178, 184), 9.0, Cutter.GREY, 0.0, Cutter.GREY, 3.0, 1.0, 9)
	k.round(Vector2(178, 184), 4.0, Cutter.INK, 0.0, Cutter.INK, 3.0, 1.0, 7)
	k.path("M214 140 Q232 126 244 146 Q236 164 214 140Z", Cutter.INK, 3.5, Cutter.WHITE)
	k.cut(Vector2(248, 150), Vector2(316, 186 + 10.0 * (b % 2)), 11.0, Cutter.WHITE, -8.0)
	k.cut(Vector2(244, 166), Vector2(290, 228), 8.0, Cutter.WHITE, 6.0)
	k.pop()

## The hayfork levelled across him, drawn back by `pull`: the shaft in his right fist, three
## tines, a wad of straw on them burning, the fire streaming back off it.
static func _fork(k: Cutter, pull: float, b: int) -> void:
	var fist := Vector2(-196, 96)
	k.push(fist, 0.34 * pull)
	var butt := Vector2(110, 330)
	var base := TINES - fist
	var way := (base - butt).normalized()
	var side := way.orthogonal()
	k.band([butt, Vector2.ZERO, base], [13.0, 14.0, 12.0], Cutter.INK, 3.0, Cutter.WHITE)
	k.cut(butt.lerp(base, 0.1) - side * 4.0, butt.lerp(base, 0.4) - side * 4.0, 4.0, Cutter.WHITE)
	# His fist round it: black, its knuckles cut.
	k.round(Vector2.ZERO, 24.0, Cutter.INK, 3.0, Cutter.WHITE, 5.0, 0.7, 9)
	for i in 4:
		var at := way * (-14.0 + i * 9.0) + side * 14.0
		k.cut(at, at + side * 9.0, 5.0, Cutter.WHITE)
	k.band([base - side * 26.0, base, base + side * 26.0], [8.0, 10.0, 8.0], Cutter.INK, 3.0, Cutter.WHITE)
	for i in 3:
		var s := float(i - 1)
		var root := base + side * s * 24.0
		var tip := root + way.rotated(s * 0.1) * 116.0 - side * 8.0
		k.band(k.through([root, root.lerp(tip, 0.6) + side * 4.0, tip], 3), [7.0, 6.0, 0.0], Cutter.INK, 3.0, Cutter.WHITE)
		k.wedge(root.lerp(tip, 0.72), tip, 6.0, Cutter.FOE)
	# The wad on them, straw and black, and its fire streaming back up off it.
	var wad := base + way * 48.0
	_fire(k, wad + side * 6.0, Vector2(-0.5, -1.0).normalized(), 96.0, 210.0, 6, 2.0 + b % 3 * 0.37)
	k.round(wad, 38.0, Cutter.INK, 4.0, Cutter.WHITE, 4.0, 0.7, 11)
	for i in 7:
		var a := -0.9 + i * 0.3
		k.cut(wad + Vector2.from_angle(a) * 8.0, wad + Vector2.from_angle(a + 0.15) * (34.0 + 12.0 * k.roll(i, 3.0)), 4.0, Cutter.WHITE)
	k.round(wad + side * 4.0, 7.0, Cutter.WHITE, 0.0, Cutter.WHITE, 2.0, 1.0, 7)
	k.pop()


## A burning bale at `at`, turned: bound straw, its bands, fire up off it.
static func _bale(k: Cutter, at: Vector2, turn: float, b: int) -> void:
	k.push(at, turn)
	_fire(k, Vector2(0, -36), Vector2(0, -1), 110.0, 150.0, 5, 6.0 + b % 3 * 0.29)
	k.path("M-64 -40 L62 -44 L66 38 L-60 42Z", Cutter.INK, 4.0, Cutter.WHITE)
	for i in 9:
		var x := -54.0 + i * 13.5
		k.cut(Vector2(x, -36 + 4.0 * k.roll(i, 2.0)), Vector2(x + 4.0, 32), 3.5 + 2.0 * k.roll(i, 5.0), Cutter.WHITE)
	for y: float in [-14.0, 16.0]:
		k.band([Vector2(-64, y), Vector2(66, y - 2.0)], [6.0, 6.0], Cutter.INK, 2.0, Cutter.GREY)
	k.pop()


## Fire as the enemy's: tongues in his ink along `up`, black in them, the heart bone.
static func _fire(k: Cutter, root: Vector2, up: Vector2, wide: float, tall: float, n: int, seed_value: float) -> void:
	var across := up.orthogonal()
	for i in n:
		var u := (i + 0.5) / n
		var h := tall * (0.45 + 0.55 * k.roll(i, seed_value)) * (1.0 - 0.55 * absf(u - 0.5))
		var lean := tall * 0.30 * (k.roll(i + 9, seed_value) - 0.5)
		var w := wide / n * (1.6 + 0.5 * k.roll(i + 4, seed_value))
		var at := root + across * (u - 0.5) * wide
		var line := k.through([at, at + up * h * 0.34 + across * (lean * 0.3 - h * 0.05), at + up * h * 0.68 + across * (h * 0.04 - lean * 0.15), at + up * h + across * lean], 5)
		k.band(line, [w + 6.0, w * 0.84 + 6.0, w * 0.44 + 5.0, 4.0], Cutter.INK)
		k.band(line, [w, w * 0.84, w * 0.44, 0.0], Cutter.FOE)
		var stop := line.size() - 6
		k.band(line.slice(0, stop), [w * 0.42, w * 0.34, 0.0], Cutter.INK)


# ------------------------------------------------------------------ the blow
## The fork driven at us: the page white, the fork black in it, its rays black.
static func _blow(k: Cutter) -> void:
	k.sheet(Cutter.WHITE)
	var at := SACK + TINES
	k.rays(at, 90.0, 1400.0, 40, 3.0, Cutter.INK, 0.0, TAU, 1.25)
	k.push(at, 0.0, Vector2(1.5, 1.5))
	var way := (TINES - Vector2(-196, 96) - Vector2(110, 330)).normalized()
	var side := way.orthogonal()
	k.band([-way * 420.0, Vector2.ZERO], [26.0, 24.0], Cutter.INK)
	for i in 3:
		var s := float(i - 1)
		k.band([side * s * 36.0, side * s * 44.0 + way * 150.0], [16.0, 0.0], Cutter.INK)
	k.round(way * 50.0, 52.0, Cutter.INK, 0.0, Cutter.INK, 1.0, 0.8, 11)
	k.pop()


## The furrow the fork tore: its lips turned back in bone, the fire standing along it.
static func _furrow(k: Cutter, t: float, b: int) -> void:
	var step: int = k.pose(t, HIT + 0.083, [0, 1, 2, 3])
	var grow: float = [0.45, 0.75, 0.92, 1.0][step]
	var line := _split(grow, k.half)
	for s: float in [-1.0, 1.0]:
		var lip := []
		var ws := []
		for i in line.size():
			lip.append((line[i] as Vector2) + Vector2(s * (14.0 + 6.0 * k.roll(i, 3.0 + s)), s * 10.0))
			ws.append((5.0 + 9.0 * k.roll(i, 5.0 + s + b % 2)) * sin(PI * i / (line.size() - 1.0)))
		k.band(lip, ws, Cutter.WHITE)
	for i in range(1, line.size() - 1, 2):
		var at: Vector2 = line[i]
		_fire(k, at, Vector2(0.3, -1.0).normalized(), 40.0, 66.0 + 40.0 * k.roll(i, 2.0 + b % 3), 2, float(i) + b % 3 * 0.37)


# ------------------------------------------------------------------ how it goes
## The furrow across the page, from its top right to its foot on the left, through him.
static func _split(grow: float, half: float) -> Array:
	var out := []
	var a := Vector2(minf(half, 560.0), -60.0)
	var z := Vector2(-minf(half, 560.0) - 20.0, 780.0)
	for i in 15:
		var u := lerpf(0.5 - grow * 0.5, 0.5 + grow * 0.5, i / 14.0)
		var at := a.lerp(z, u) + (z - a).orthogonal().normalized() * float([0.0, 16.0, -10.0, 20.0, -14.0, 8.0, -18.0][i % 7])
		out.append(at)
	return out


static func pieces(half: float) -> Array:
	var line := _split(1.0, half)
	var left := [Vector2(-half - 60, -60)]
	left.append_array(line)
	left.append(Vector2(-half - 60, 780))
	var right := [Vector2(half + 60, 780), Vector2(half + 60, -60)]
	right.append_array(line)
	return [left, right]


static func behind(t: float) -> int:
	return Cutter.FOE if t >= HIT + 0.083 and t < TEAR else -1


static func away(i: int, t: float, half: float) -> Transform2D:
	var side := -1.0 if i == 0 else 1.0
	if t < HIT + 0.083:
		return Transform2D.IDENTITY
	if t < TEAR:
		var gap: float = Cutter.pose(t, HIT + 0.083, [16.0, 6.0, 11.0, 9.0])
		return Transform2D(side * 0.008, Vector2(side * gap, -side * gap * 0.6))
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	return Transform2D(side * (0.008 + 0.28 * u * u), Vector2(side * (12.0 + half * 1.1 * u * u), -side * 8.0 + 320.0 * u * u))
