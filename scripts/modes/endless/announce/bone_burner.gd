extends RefCounted
## The Charnel Abbot (id bone_burner, his old name). Soot comes up the page; he rises in it,
## gaunt in his black habit under a mitre of bones, his crozier's crook hung with a lantern of
## skulls that burns with the enemy's fire. He lifts it; it flares; the page burns through
## along the crescent of its fire and falls apart.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const HEAD := "bone_burner"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.33
const LIFT := 2.17
const HIT := 2.5
## Where his face is at rest, and where the lantern hangs off the crook from there.
const FACE := Vector2(80, 478)
const LAMP := Vector2(-360, 4)
## The habit's folds in the lantern's light: [from, to, width, bow].
const FOLDS := [[-128, 40, -214, 236, 13.0, 9.0], [-150, 96, -236, 300, 9.0, 6.0], [-92, 52, -128, 300, 8.0, 4.0], [-58, 70, -74, 260, 5.0, 2.0],
		[-196, 150, -262, 312, 7.0, -4.0], [134, 44, 204, 250, 7.0, -5.0], [186, 100, 254, 300, 5.0, -3.0], [88, 120, 110, 300, 4.0, 0.0],
		[110, 6, 168, 60, 6.0, 4.0], [150, 150, 180, 300, 3.0, 0.0], [220, 170, 270, 300, 4.0, -2.0], [64, 200, 70, 300, 3.0, 0.0]]
## The mitre's ribs: [height, which side, length, curl]; the lit side's longer, two out past
## its edge.
const RIBS := [[-146, -1, 96, 30], [-180, -1, 106, 34], [-214, -1, 74, 26], [-246, -1, 46, 18],
		[-152, 1, 78, 24], [-188, 1, 98, 30], [-222, 1, 60, 20], [-252, 1, 34, 12]]


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := floori(f / 3.0)
	if t < 0.25:
		_comes(k, k.pose(t, 0.0, [0.34, 0.72, 1.06]), b)
		return
	if t >= HIT and t < HIT + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= HIT + 0.083:
		jolt = Vector2(k.pose(t, HIT + 0.083, [-15.0, 9.0, -4.0, 0.0]), k.pose(t, HIT + 0.083, [16.0, -10.0, 4.0, 0.0]))
	k.push(jolt)
	var up: float = k.pose(t, RISE, [500.0, 330.0, 160.0, 48.0, -16.0, 5.0, 0.0])
	var lift: float = k.pose(t, LIFT, [0.0, 0.35, 0.78, 1.0])
	if t >= HIT:
		lift = 1.0
	var sway := 0.10 * sin(t * 3.3) * (1.0 - lift)
	var breath := sin(t * 4.2)
	# The lantern's glare behind him.
	var lamp: Vector2 = FACE + Vector2(0, up) + _lamp_at(lift, sway)
	k.rays(Vector2(FACE.x, FACE.y - 10.0 + up), 330.0, 1080.0 + 120.0 * lift, 35, 5.0 + b % 2 * 0.02, Cutter.WHITE, -0.32, PI + 0.22, 0.62)
	k.rays(lamp, 130.0, 300.0 + 120.0 * lift, 13, 8.0 + b % 3 * 0.05, Cutter.WHITE, PI * 0.55, PI * 1.25, 0.5)
	k.push(FACE + Vector2(0, up), 0.0, Vector2(1.0 + breath * 0.008, 1.0 + breath * 0.012))
	abbot(k, lift, sway, b)
	k.pop()
	if t >= HIT + 0.083:
		_crescent(k, t, b)
	k.pop()
	if t >= 1.5:
		k.name_at(Vector2(0, 114) + jolt * 0.28, k.pose(t, 1.5, [120.0, 98.0, 104.0]))


## Soot coming up the page from its foot, its top torn and smoking.
static func _comes(k: Cutter, up: float, b: int) -> void:
	var edge := 760.0 - 820.0 * up
	var ring := [Vector2(-k.half - 40, 780), Vector2(k.half + 40, 780)]
	for i in 27:
		var x := lerpf(k.half + 40, -k.half - 40, i / 26.0)
		ring.append(Vector2(x, edge + 70.0 * k.roll(i, 3.0 + b % 2) + 50.0 * sin(i * 1.3)))
	k.mass(ring, Cutter.INK, 6.0, Cutter.WHITE)
	for i in 9:
		var x := lerpf(-k.half, k.half, (i + 0.5) / 9.0) + 40.0 * k.roll(i, 5.0)
		var y := edge - 40.0 - 120.0 * k.roll(i, 7.0 + b % 2)
		k.cut(Vector2(x, y + 60.0), Vector2(x + 30.0 * (k.roll(i, 9.0) - 0.5), y - 30.0), 14.0 + 10.0 * k.roll(i, 2.0), Cutter.INK, 8.0)


## Where the lantern hangs from his face (lifted `lift`, swinging `sway`).
static func _lamp_at(lift: float, sway: float) -> Vector2:
	return LAMP + Vector2(sway * 120.0 + 40.0 * lift, -56.0 * lift)


# ------------------------------------------------------------------ him
## The Abbot about his face: his habit, his hood and the face in it, his mitre of bones, his
## crozier in his right hand and its lantern. The HUD head is cut from this (portraits.gd).
static func abbot(k: Cutter, lift: float, sway: float, b: int) -> void:
	var staff_top := Vector2(-252 + 40.0 * lift, -196 - 56.0 * lift)
	var grip := Vector2(-236 + 30.0 * lift, 96 - 50.0 * lift)
	var staff_foot := grip + (grip - staff_top).normalized() * 330.0
	# The habit: narrow shoulders sloping off a long neck of cowl, the sleeve of his crozier arm.
	k.path("M-88 -96 Q-104 -166 -30 -182 L30 -182 Q100 -166 94 -92 Q104 -38 122 0 Q196 40 240 112 Q282 192 304 320 L-304 320 Q-292 200 -246 122 Q-190 44 -118 0 Q-94 -40 -88 -96Z", Cutter.INK)
	k.mass([Vector2(-118, 0), Vector2(-196, 50), grip + Vector2(-34, -26), grip + Vector2(-38, 46), Vector2(-250, 220), Vector2(-150, 150)], Cutter.INK)
	_crozier(k, staff_foot, grip, staff_top, lift, sway, b)
	# The light off the lantern, on the side it hangs: the cowl's edge, the shoulder, the
	# sleeve and the folds of the habit, long and few.
	k.band(k.through([Vector2(-64, 24), Vector2(-74, -60), Vector2(-66, -118), Vector2(-36, -152), Vector2(6, -160)], 5), [0.0, 13.0, 15.0, 9.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(58, -128), Vector2(66, -64), Vector2(52, 6)], 4), [0.0, 5.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(-94, -30), Vector2(-112, 6), Vector2(-160, 40), Vector2(-196, 78)], 5), [0.0, 11.0, 9.0, 0.0], Cutter.WHITE)
	for c: Array in FOLDS:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, c[5])
	# The cowl folds round his neck, and its shadow side.
	k.cut(Vector2(-84, -118), Vector2(-104, -10), 8.0, Cutter.WHITE, -6.0)
	k.cut(Vector2(-40, 40), Vector2(30, 52), 6.0, Cutter.WHITE, 6.0)
	k.cut(Vector2(-20, 70), Vector2(52, 74), 4.0, Cutter.WHITE, 4.0)
	# A cord of bone beads down his breast, crooked, a little skull at its end.
	for i in 11:
		var u := i / 10.0
		var at := Vector2(lerpf(-34, 44, u) + 10.0 * sin(u * 5.0), lerpf(52, 268, u))
		k.round(at, 7.5 - 2.0 * u + 2.0 * k.roll(i, 4.0), Cutter.WHITE, 0.0, Cutter.WHITE, float(i), 0.8, 7)
	_skull(k, Vector2(56, 300), 0.42, 0.3)
	_face(k)
	_mitre(k)
	# His hand on the staff: long fingers round it, the knuckles lit.
	var way := (staff_top - grip).normalized()
	var across := way.orthogonal()
	for i in 4:
		var at := grip + way * (i * 15.0 - 22.0)
		k.band([at - across * 20.0, at + across * 4.0 + way * 4.0, at + across * 18.0 - way * 6.0], [6.0, 8.0, 3.0], Cutter.WHITE, 3.0, Cutter.INK)
		k.round(at - across * 20.0, 5.0, Cutter.WHITE, 2.0, Cutter.INK, float(i), 1.0, 7)
	k.band([grip + across * 20.0 + way * 30.0, grip + across * 30.0 - way * 2.0, grip + across * 22.0 - way * 26.0], [5.0, 7.0, 0.0], Cutter.WHITE, 3.0, Cutter.INK)


## The face in the hood, in the dark: two pale eyes, the cheekbone and jaw the lantern finds,
## a few teeth.
static func _face(k: Cutter) -> void:
	k.round(Vector2(-24, -56), 4.5, Cutter.WHITE, 0.0, Cutter.WHITE, 2.0, 0.7, 7)
	k.round(Vector2(22, -54), 3.0, Cutter.WHITE, 0.0, Cutter.WHITE, 3.0, 0.7, 7)
	k.cut(Vector2(-52, -34), Vector2(-18, -24), 8.0, Cutter.WHITE, 3.0)
	k.cut(Vector2(-58, -70), Vector2(-36, -76), 5.0, Cutter.WHITE, -2.0)
	k.cut(Vector2(26, -28), Vector2(40, -34), 3.0, Cutter.WHITE, 2.0)
	k.cut(Vector2(-46, -8), Vector2(-20, 26), 5.0, Cutter.WHITE, 2.0)
	var teeth := [[-14.0, 11.0], [-6.0, 15.0], [3.0, 9.0], [10.0, 13.0]]
	for tooth: Array in teeth:
		k.cut(Vector2(tooth[0], -4), Vector2(float(tooth[0]) + 1.0, -4.0 + float(tooth[1])), 4.5, Cutter.WHITE)

## The mitre: two tall black plates; along its foot a jaw with its teeth, a spine of knuckles
## up its middle, ribs off the spine both ways, two sticking out past its edges; a cord bound
## across. Its rim in bone.
static func _mitre(k: Cutter) -> void:
	k.path("M-80 -112 L-90 -198 Q-76 -256 -10 -288 L2 -300 L12 -288 Q76 -254 88 -194 L84 -112 Q2 -96 -80 -112Z", Cutter.INK, 5.0, Cutter.WHITE)
	for r: Array in RIBS:
		var y: float = r[0]
		var s: float = r[1]
		var long: float = r[2]
		var root := Vector2(s * 6.0, y)
		var drop: float = r[3]
		var line := k.through([root, root + Vector2(s * long * 0.5, -4.0), root + Vector2(s * long * 0.86, drop * 0.45), root + Vector2(s * long, drop)], 4)
		var w := 11.0 if s < 0.0 else 8.0
		k.band(line, [w * 0.7, w, w * 0.75, 1.5], Cutter.WHITE, 4.0, Cutter.INK)
	# The spine up the middle, knuckle on knuckle, smaller as it climbs.
	for i in 7:
		var y := -124.0 - i * 24.0
		k.round(Vector2(1.0 * sin(i * 1.7), y), 11.0 - i * 0.9, Cutter.WHITE, 3.0, Cutter.INK, float(i) + 2.0, 0.78, 9)
		k.cut(Vector2(-9.0 + i * 0.6, y - 4.0), Vector2(9.0 - i * 0.6, y - 2.0), 3.0, Cutter.INK)
	# The jaw along its foot, the teeth up off it, one gone.
	k.band(k.through([Vector2(-84, -104), Vector2(-40, -114), Vector2(4, -116), Vector2(48, -114), Vector2(88, -102)], 5), [8.0, 18.0, 16.0, 18.0, 8.0], Cutter.WHITE, 4.0, Cutter.INK)
	var teeth := [12.0, 17.0, 9.0, 15.0, 0.0, 13.0, 18.0, 10.0, 14.0, 8.0]
	for i in teeth.size():
		if teeth[i] <= 0.0:
			continue
		var x := -70.0 + i * 15.6
		k.wedge(Vector2(x, -118), Vector2(x + 1.5, -118 - float(teeth[i])), 9.0, Cutter.WHITE)
	k.cut(Vector2(-74, -104), Vector2(80, -100), 3.0, Cutter.INK, 4.0)


## The crozier: a black staff from the page's foot to the crook, the crook a curled spine, a
## chain off its tip to the lantern.
static func _crozier(k: Cutter, foot: Vector2, grip: Vector2, top: Vector2, lift: float, sway: float, b: int) -> void:
	k.band([foot, grip, top], [20.0, 18.0, 16.0], Cutter.INK, 4.0, Cutter.WHITE)
	k.cut(foot.lerp(top, 0.62) + Vector2(-5, 0), foot.lerp(top, 0.95) + Vector2(-5, 0), 5.0, Cutter.WHITE)
	k.cut(foot.lerp(top, 0.06) + Vector2(-5, 0), foot.lerp(top, 0.3) + Vector2(-5, 0), 5.0, Cutter.WHITE)
	var curl := k.through([top, top + Vector2(-14, -52), top + Vector2(-62, -76), top + Vector2(-110, -54), top + Vector2(-122, -10), top + Vector2(-100, 22)], 4)
	k.band(curl, [16.0, 16.0, 15.0, 14.0, 12.0, 10.0], Cutter.INK, 4.0, Cutter.WHITE)
	for i in range(1, curl.size(), 2):
		var at: Vector2 = curl[i]
		k.round(at, 9.0 - i * 0.25, Cutter.WHITE, 2.5, Cutter.INK, float(i), 0.8, 8)
	var tip: Vector2 = curl[curl.size() - 1]
	var lamp := _lamp_at(lift, sway)
	var hang := lamp + Vector2(0, -150)
	for i in 4:
		var at := tip.lerp(hang, (i + 0.5) / 4.0)
		k.round(at, 7.0, Cutter.INK, 3.0, Cutter.WHITE, float(i), 1.6 if i % 2 == 0 else 0.6, 8)
	lantern(k, lamp, 1.42 + 0.2 * lift, sway, b)


## The lantern of skulls at `at`: an iron cage, three skulls stacked in it, the fire up
## through them and out of its top.
static func lantern(k: Cutter, at: Vector2, size: float, turn: float, b: int) -> void:
	k.push(at, turn, Vector2(size, size))
	_fire(k, Vector2(-4, 10), 100.0, 250.0, 6, 3.0 + b % 3 * 0.41)
	for x: float in [-30.0, 26.0]:
		k.band([Vector2(x, -96), Vector2(x * 1.1, -6), Vector2(x, 72)], [4.0, 5.0, 4.0], Cutter.INK, 2.0, Cutter.WHITE)
	_skull(k, Vector2(-24, 40), 0.62, -0.25)
	_skull(k, Vector2(28, 32), 0.56, 0.3)
	_skull(k, Vector2(0, -24), 0.78, 0.06)
	k.round(Vector2(-4, 8), 8.0, Cutter.WHITE, 0.0, Cutter.WHITE, 3.0, 1.0, 7)
	k.path("M-60 -92 L60 -92 L50 -110 L16 -122 L-16 -122 L-50 -110Z", Cutter.INK, 4.0, Cutter.WHITE)
	k.path("M-62 72 L62 72 L52 90 L-52 90Z", Cutter.INK, 4.0, Cutter.WHITE)
	for x: float in [-60.0, 60.0]:
		k.band([Vector2(x, -94), Vector2(x * 1.12, -10), Vector2(x, 74)], [7.0, 8.0, 7.0], Cutter.INK, 3.0, Cutter.WHITE)
	k.round(Vector2(0, -130), 10.0, Cutter.INK, 3.5, Cutter.WHITE, 1.0, 1.4, 9)
	k.pop()

## A skull at `at`, `size` (1 is 90 across), turned: bone, its sockets and nose ink, its teeth.
static func _skull(k: Cutter, at: Vector2, size: float, turn: float) -> void:
	k.push(at, turn, Vector2(size, size))
	k.path("M-42 -6 Q-46 -52 0 -58 Q46 -52 42 -6 Q40 16 28 24 L26 42 L-26 42 L-28 24 Q-40 16 -42 -6Z", Cutter.WHITE, 3.0, Cutter.INK)
	k.path("M-30 -6 Q-30 -24 -12 -22 Q-6 -8 -12 4 Q-26 8 -30 -6Z M30 -6 Q30 -24 12 -22 Q6 -8 12 4 Q26 8 30 -6Z M0 8 L-7 22 L7 22Z", Cutter.INK)
	for i in 5:
		var x := -18.0 + i * 9.0
		k.cut(Vector2(x, 30), Vector2(x, 44), 3.0, Cutter.INK)
	k.cut(Vector2(-34, -30), Vector2(-14, -48), 5.0, Cutter.INK, 2.0)
	k.pop()


## Fire as the enemy's: tongues in his ink, black in them, the heart bone.
static func _fire(k: Cutter, root: Vector2, wide: float, tall: float, n: int, seed_value: float) -> void:
	for i in n:
		var u := (i + 0.5) / n
		var h := tall * (0.45 + 0.55 * k.roll(i, seed_value)) * (1.0 - 0.55 * absf(u - 0.5))
		var lean := tall * 0.32 * (k.roll(i + 9, seed_value) - 0.5)
		var w := wide / n * (1.6 + 0.5 * k.roll(i + 4, seed_value))
		var at := root + Vector2((u - 0.5) * wide, 0)
		var line := k.through([at, at + Vector2(lean * 0.3 - h * 0.05, -h * 0.34), at + Vector2(-lean * 0.15 + h * 0.04, -h * 0.68), at + Vector2(lean, -h)], 5)
		k.band(line, [w + 6.0, w * 0.84 + 6.0, w * 0.44 + 5.0, 4.0], Cutter.INK)
		k.band(line, [w, w * 0.84, w * 0.44, 0.0], Cutter.FOE)
		var stop := line.size() - 6
		k.band(line.slice(0, stop), [w * 0.42, w * 0.34, 0.0], Cutter.INK)


# ------------------------------------------------------------------ the blow
## It flares: the page white, the lantern black in it, its rays black.
static func _blow(k: Cutter) -> void:
	k.sheet(Cutter.WHITE)
	var lamp := FACE + _lamp_at(1.0, 0.0)
	k.rays(lamp, 110.0, 1400.0, 40, 7.0, Cutter.INK, 0.0, TAU, 1.25)
	k.push(lamp, 0.0, Vector2(1.6, 1.6))
	k.path("M-62 -90 L62 -90 L56 88 L-56 88Z", Cutter.INK)
	for i in 3:
		k.band([Vector2(-50 + i * 50, -90), Vector2(-60 + i * 50, -170 - 30 * i), Vector2(-40 + i * 40, -260)], [30.0, 20.0, 0.0], Cutter.INK)
	k.pop()


## The crescent the lantern burnt through the page: its fire along the split, the lips of
## the page charred back in bone.
static func _crescent(k: Cutter, t: float, b: int) -> void:
	var step: int = k.pose(t, HIT + 0.083, [0, 1, 2, 3])
	var grow: float = [0.45, 0.75, 0.92, 1.0][step]
	var line := _split(grow)
	for s: float in [-1.0, 1.0]:
		var lip := []
		var ws := []
		for i in line.size():
			lip.append((line[i] as Vector2) + Vector2(s * (16.0 + 6.0 * k.roll(i, 3.0 + s)), 0))
			ws.append((5.0 + 9.0 * k.roll(i, 5.0 + s + b % 2)) * sin(PI * i / (line.size() - 1.0)))
		k.band(lip, ws, Cutter.WHITE)
	for i in range(1, line.size() - 1, 2):
		var at: Vector2 = line[i]
		_fire(k, at + Vector2(0, 10), 40.0, 70.0 + 40.0 * k.roll(i, 2.0 + b % 3), 2, float(i) + b % 3 * 0.37)


# ------------------------------------------------------------------ how it goes
## The split down the page, the crescent bowing out through his shadow side.
static func _split(grow: float) -> Array:
	var out := []
	for i in 15:
		var u := i / 14.0
		var x: float = 250.0 + 170.0 * sin(PI * u) + [0.0, 14.0, -8.0, 18.0, -12.0, 6.0, -16.0][i % 7]
		out.append(Vector2(x, lerpf(-60.0, 780.0, lerpf(0.5 - grow * 0.5, 0.5 + grow * 0.5, u))))
	return out


static func pieces(half: float) -> Array:
	var line := _split(1.0)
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
		var gap: float = Cutter.pose(t, HIT + 0.083, [18.0, 7.0, 12.0, 10.0])
		return Transform2D(side * 0.008, Vector2(side * gap, 6.0))
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	return Transform2D(side * (0.008 + 0.30 * u * u), Vector2(side * (12.0 + half * 1.1 * u * u), 6.0 + 300.0 * u * u))
