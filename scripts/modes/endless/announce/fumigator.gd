extends RefCounted
## The Fumigator: a bank of smoke rolls over the street on the wind, and heaps of it rise
## in the corners behind him. He rises out of it, his face turned into the wind: a close
## tarred hood, its point blown back off his crown, the round glasses of his smoke-mask
## under its brow and the drum of the mask jutting out of the dark, its end a pierced disc. Up in his far fist he swings a censer
## on its chains, the sulphur in it burning in the hunter's ink through the holes in its
## lid, its smoke going off on the wind. He swings it back and hurls it at us; it bursts
## where it strikes, the smoke boils out over the page, and the page comes apart in the
## smoke and goes off on the wind.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
## His head in portraits.gd: the card's, where announcements are off.
const HEAD := "fumigator"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const CATCH := 0.92
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
## Where the middle of his face is, and how big he is drawn about it.
const AT := Vector2(-70, 320)
const SIZE := 0.64
## Black kept clear round him, in his own units: about 60 px at 3440 wide.
const MARGIN := 48.0
## The way the wind blows, and how far the smoke of the burst censer has boiled when the
## page goes.
const WIND := Vector2(0.97, -0.24)
const CLOUD := 262.0
## The billows of the burst about its heart, in the size of it: [where, how big].
const BURST := [[Vector2(0.55, -0.2), 0.42], [Vector2(0.3, -0.56), 0.4], [Vector2(-0.26, -0.58), 0.38], [Vector2(-0.6, -0.14), 0.4], [Vector2(-0.5, 0.4), 0.36], [Vector2(0.04, 0.6), 0.38], [Vector2(0.56, 0.36), 0.4], [Vector2(0.0, 0.0), 0.5]]
## The black kept round the name: out to this far either side, down from this high.
const NAME := Vector2(400, 525)
## The smoke heaped in the corners, one cloud to a side, its bumps from the corner up to
## its top: each [in from the edge, down, how big]. The left is the smaller.
const LEFT_CLOUD := [[120, 772, 170], [150, 664, 120], [300, 712, 80], [252, 640, 78], [192, 586, 84], [112, 546, 90]]
const RIGHT_CLOUD := [[130, 792, 200], [140, 622, 140], [52, 520, 84], [362, 732, 95], [332, 652, 85], [282, 582, 90], [222, 522, 82], [152, 472, 92], [100, 440, 88]]
## How broad the light along each cloud's rim, and how many curls inside it.
const RIM := [[36.0, 2], [48.0, 3]]
## How many steps round a cloud's rim.
const STEPS := 96
## The wisps peeling off the top of each column: [which puff, how big].
const WISPS := [[1, 0.7], [2, 0.56]]

## His shoulders, hunched, under the skirt of the hood.
const SHOULDERS := "M-760 720 Q-744 470 -580 352 Q-480 282 -340 266 L-200 300 L210 300 L336 262 Q470 270 580 352 Q742 466 760 720Z"
## The hood, close round his head, his face turned to our left into the wind: the brow
## of it jutting over his glasses, its point blown back off his crown.
const HOOD := "M-196 304 Q-236 250 -246 200 L-226 120 L-250 40 Q-286 -10 -300 -60 Q-320 -100 -316 -150 L-352 -212 Q-300 -330 -190 -414 Q-60 -476 92 -462 Q210 -448 300 -414 Q420 -384 520 -316 L392 -290 L350 -240 Q338 -100 318 40 Q298 190 228 286 Q112 322 -20 322Z"
## The near glass of his mask; the far one, turned away, out on the edge of his face;
## the drum of the mask from his mouth out to its disc.
const EYE := Vector2(-18, -96)
const FAR_EYE := Vector2(-276, -100)
const ROOT := Vector2(-150, 40)
const DISC := Vector2(-338, 168)
## His fist, the fingers stacked round the ring of the chains, their ends bumped down its side.
const FIST := "M-58 -74 Q-62 -92 -36 -94 L52 -94 Q86 -94 92 -76 Q100 -62 86 -52 Q104 -40 88 -24 Q106 -10 88 4 Q102 18 86 30 Q80 56 46 60 L-40 60 Q-66 54 -68 26 L-70 -20 Q-70 -52 -58 -74Z"
## The censer about its middle, hanging the right way up: a domed lid with a knob, a
## band where lid meets bowl, the round bowl, a foot.
const CENSER := "M-14 -150 Q0 -164 14 -150 L16 -132 Q72 -112 94 -52 L110 -48 L110 -24 L98 -22 Q114 34 68 80 L52 108 L-52 108 L-68 80 Q-114 34 -98 -22 L-110 -24 L-110 -48 L-94 -52 Q-72 -112 -16 -132Z"
## How long the chains hang from his fist to the lid.
const CHAIN := 220.0
## A shard of it, curved as the bowl was.
const SHARD := "M-34 -10 Q0 -30 38 -16 L20 4 Q-4 -6 -26 14Z"
## A flame of the sulphur, two-tongued, its foot at the middle.
const FLAME := "M0 0 Q-40 -6 -40 -40 Q-40 -70 -20 -98 Q-24 -66 -8 -54 Q-6 -98 14 -138 Q20 -98 30 -82 Q36 -106 52 -118 Q46 -82 48 -50 Q50 -14 26 -2 Q14 2 0 0Z"
## A hole in the lid, the fire in it.
const HOLE := "M0 -22 L10 10 L0 17 L-10 10Z"
## The smoke off the censer, out from its lid in page units, a small cloud trailing up
## off it on the wind: [where, how big].
const PLUME := [[Vector2(93, -91), 56.0], [Vector2(155, -181), 74.0], [Vector2(235, -279), 94.0], [Vector2(319, -389), 110.0]]


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_rolls(k, k.pose(t, 0.0, [0.28, 0.66, 1.08]), f)
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [-14.0, 9.0, -4.0, 0.0]), k.pose(t, STRIKE + 0.083, [16.0, -10.0, 4.0, 0.0]))
	k.push(jolt)
	_bank(k, k.pose(t, 0.25, [0.4, 0.75, 1.0]), b)
	if t >= RISE:
		var up: float = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_him(k, AT + Vector2(0, up), t, b)
	if t >= STRIKE + 0.083:
		_burst(k, t, b)
	k.pop()
	if t >= HURL and t < STRIKE:
		_flying(k, t)
	if t >= 1.5:
		k.name_at(Vector2(0, 652) + jolt, k.pose(t, 1.5, [132.0, 100.0, 106.0]), 0.0)


# ------------------------------------------------------------------ smoke
## One billow of smoke: a black lobe kept clear of what lies behind it, lit along its
## top (`lit` the way it faces) in a long crescent, a shorter curl inside that.
static func _billow(k: Cutter, c: Vector2, r: float, lit: float, w: float) -> void:
	k.round(c, r, Cutter.INK, 6.0, Cutter.INK, c.x * 0.01 + c.y * 0.003, 1.0, 18)
	var arc := []
	var curl := []
	var seed := c.x * 0.013 + c.y * 0.007
	var long := 1.2 + 0.4 * Cutter.roll(1.0, seed)
	for i in 9:
		var a := lit + lerpf(-long, 1.4, i / 8.0)
		arc.append(c + Vector2.from_angle(a) * (r - w * 0.62))
		var a2 := lit + lerpf(-1.2, 0.5, i / 8.0)
		curl.append(c + Vector2.from_angle(lit) * r * 0.12 + Vector2.from_angle(a2) * r * 0.5)
	k.band(arc, [0.0, w * 0.7, w * 1.0, w * 1.18, w * 1.24, w * 1.12, w * 0.9, w * 0.5, 0.0], Cutter.WHITE)
	if r > 70.0 and Cutter.roll(2.0, seed) > 0.3:
		k.band(curl, [0.0, w * 0.3, w * 0.5, w * 0.6, w * 0.55, w * 0.45, w * 0.3, w * 0.15, 0.0], Cutter.WHITE)


## It rolls in over the street on the wind: a black bank, its front a wall of billows.
static func _rolls(k: Cutter, came: float, f: int) -> void:
	var front := lerpf(-k.half - 200.0, k.half + 260.0, came)
	k.mass([Vector2(-k.half - 80, -60), Vector2(front, -60), Vector2(front, 780), Vector2(-k.half - 80, 780)], Cutter.INK)
	for i in 9:
		var y := -40.0 + i * 100.0 + 30.0 * (k.roll(i, 3.0 + f) - 0.5)
		var r := 80.0 + 50.0 * k.roll(i, 5.0)
		var c := Vector2(front + r * 0.3 - 50.0 * k.roll(i, 7.0 + f), y)
		_billow(k, c, r, -0.3, 16.0 + 8.0 * k.roll(i, 9.0))


## The smoke rising in the corners of the street behind him: one cloud on each side, the
## left the smaller, a wisp curling off its top downwind. Under the name it fades into the
## black.
static func _bank(k: Cutter, up: float, b: int) -> void:
	var sink := (1.0 - up) * 320.0 + (b % 2) * 4.0
	# On a narrower page the clouds draw in toward its edges, clear of the name.
	var squeeze := clampf((k.half - 400.0) / 460.0, 0.6, 1.0)
	var shrink := lerpf(0.82, 1.0, (squeeze - 0.6) / 0.4)
	for s: float in [-1.0, 1.0]:
		var bumps: Array = LEFT_CLOUD if s < 0.0 else RIGHT_CLOUD
		var cs := []
		var rs := []
		for bump: Array in bumps:
			cs.append(Vector2(s * (k.half - float(bump[0]) * squeeze), 720.0 - (720.0 - float(bump[1])) * shrink + sink))
			rs.append(float(bump[2]) * shrink)
		var rim: Array = RIM[0] if s < 0.0 else RIM[1]
		var wisp: Array = WISPS[0] if s < 0.0 else WISPS[1]
		var top: Vector2 = cs[cs.size() - 1]
		var tr: float = rs[rs.size() - 1]
		_wisp(k, top + Vector2(-tr * 0.2, -tr * 0.96), -1.0, float(wisp[1]), b)
		_cloud(k, cs, rs, s, float(rim[0]), int(rim[1]), k.half, 9.0, 0.36)


## One cloud of smoke as a woodcut cuts it: the black of its bumps run together into one
## lumpy cloud, its upper rim lit in one line from end to end, pinched where two bumps
## join and fading open into black at its lower end; a few curls inside it where a bump in
## front runs on over the one behind. `s` is the way it lifts toward its outer end: the
## rim runs from there over the top and down the other side until it faces down past
## `down`. `half` above 0 keeps it on the page and off the black round the name.
static func _cloud(k: Cutter, cs: Array, rs: Array, s: float, w: float, curls: int, half: float, step: float, down: float) -> void:
	var top := 0
	for i in cs.size():
		var ci: Vector2 = cs[i]
		var ri: float = rs[i]
		k.round(ci, ri, Cutter.INK, 6.0, Cutter.INK, ci.x * 0.01 + ci.y * 0.003, 1.0, 24)
		var ct: Vector2 = cs[top]
		if ci.y - ri < ct.y - float(rs[top]):
			top = i
	# Round the outside from its top, outward and then inward, as one line.
	var out: Array = _walk(cs, rs, top, s, step, 0.3, half)
	var inward: Array = _walk(cs, rs, top, -s, step, down, half)
	var edge := []
	var whose := []
	var out_pts: Array = out[0]
	var out_on: Array = out[1]
	for q in range(out_pts.size() - 1, 0, -1):
		edge.append(out_pts[q])
		whose.append(out_on[q])
	var in_pts: Array = inward[0]
	var in_on: Array = inward[1]
	for q in in_pts.size():
		edge.append(in_pts[q])
		whose.append(in_on[q])
	# The light just inside it, its corners at the joins rounded so it runs on through.
	var line := []
	var joins := []
	for j in edge.size():
		var e: Vector2 = edge[j]
		var c: Vector2 = cs[int(whose[j])]
		line.append(e - (e - c).normalized() * w * 0.5)
		if j > 0 and whose[j] != whose[j - 1]:
			joins.append(j)
	for sweep in 2:
		var soft := [line[0]]
		for j in range(1, line.size() - 1):
			var a: Vector2 = line[j - 1]
			var m: Vector2 = line[j]
			var z: Vector2 = line[j + 1]
			soft.append(a * 0.25 + m * 0.5 + z * 0.25)
		soft.append(line[line.size() - 1])
		line = soft
	var n := line.size()
	var widths := []
	for j in n:
		var near := 99.0
		for q: int in joins:
			near = minf(near, absf(float(j) - float(q) + 0.5))
		var ends := minf(minf(1.0, float(j) / 3.0), minf(1.0, float(n - 1 - j) / 10.0))
		widths.append(w * lerpf(0.34, 1.0, clampf((near - 0.5) / 3.5, 0.0, 1.0)) * ends)
	if n >= 3:
		k.band(line, widths, Cutter.WHITE)
	# The curls, at the joins highest up first.
	var used := []
	for c in curls:
		var best := -1
		for q: int in joins:
			var eq: Vector2 = edge[q]
			if q in used or q < 4 or q > n - 12 or (half > 0.0 and absf(eq.x) > half - 40.0):
				continue
			var eb: Vector2 = edge[best] if best >= 0 else Vector2(0, 9999)
			if eq.y < eb.y:
				best = q
		if best < 0:
			break
		used.append(best)
		_curl(k, cs, rs, int(whose[best - 1]), int(whose[best]), edge[best - 1], w, half)


## The walk round the outside of round bumps from the top of bump `at`, turning the way
## `sense` says (+1 clockwise on the page), `step` apart, from bump to bump where their
## edges cross, until the edge faces down past `down`, runs off the page or comes to the
## name: [the points, the bump each is on].
static func _walk(cs: Array, rs: Array, at: int, sense: float, step: float, down: float, half: float) -> Array:
	var pts := []
	var on := []
	var cur := at
	var phi := -PI * 0.5
	for count in 300:
		var c: Vector2 = cs[cur]
		var r: float = rs[cur]
		var p := c + Vector2.from_angle(phi) * r
		pts.append(p)
		on.append(cur)
		if Vector2.from_angle(phi).y > down or (half > 0.0 and (absf(p.x) > half + 40.0 or _in_name(p, 70.0))):
			break
		var next := phi + sense * step / r
		var q := c + Vector2.from_angle(next) * r
		var into := -1
		for i in cs.size():
			var ci: Vector2 = cs[i]
			var ri: float = rs[i]
			if i != cur and q.distance_to(ci) < ri - 0.5:
				into = i
		if into < 0:
			phi = next
			continue
		# Where the two edges cross, found by halving; then on round the next bump.
		var cn: Vector2 = cs[into]
		var rn: float = rs[into]
		var lo := phi
		var hi := next
		for h in 12:
			var m := (lo + hi) * 0.5
			if (c + Vector2.from_angle(m) * r).distance_to(cn) < rn:
				hi = m
			else:
				lo = m
		var cross := c + Vector2.from_angle(lo) * r
		pts.append(cross)
		on.append(cur)
		cur = into
		phi = (cross - cn).angle() + sense * step * 0.5 / rn
	return [pts, on]

## A run of the rim's light, tapered off over its first and last few steps.
static func _lit_run(k: Cutter, run: Array, ws: Array) -> void:
	var n := run.size()
	if n < 3:
		return
	var widths := []
	for q in n:
		var end := minf(float(q), float(n - 1 - q))
		widths.append(float(ws[q]) * minf(1.0, end / 3.0))
	k.band(run, widths, Cutter.WHITE)


## A curl inside the cloud: the edge of the bump in front (the lower) running on over the
## one behind from where they join, curling in on itself.
static func _curl(k: Cutter, cs: Array, rs: Array, a: int, z: int, at: Vector2, w: float, half: float) -> void:
	if a < 0 or z < 0:
		return
	var ca: Vector2 = cs[a]
	var cz: Vector2 = cs[z]
	var front := a if ca.y > cz.y else z
	var back := z if front == a else a
	var cf: Vector2 = cs[front]
	var rf: float = rs[front]
	var cb: Vector2 = cs[back]
	var rb: float = rs[back]
	var from_at := (at - cf).angle()
	var turn := 1.0 if (cf + Vector2.from_angle(from_at + 0.2) * rf).distance_to(cb) < rb else -1.0
	var pts := []
	for q in 9:
		var u := q / 8.0
		pts.append(cf + Vector2.from_angle(from_at + turn * lerpf(0.14, 1.0, u)) * rf * lerpf(0.93, 0.8, u) * lerpf(1.0, 0.86, u * u * u))
	for p: Vector2 in pts:
		if half > 0.0 and _in_name(p, w):
			return
	k.band(pts, [0.0, w * 0.38, w * 0.46, w * 0.44, w * 0.38, w * 0.3, w * 0.22, w * 0.12, 0.0], Cutter.WHITE)

## A wisp peeling up off a cloud and curling over (s -1 curls it to our right).
static func _wisp(k: Cutter, foot: Vector2, s: float, size: float, b: int) -> void:
	var sway := (b % 2) * 6.0
	var pts := []
	for q: Vector2 in [Vector2(0, 0), Vector2(-14, -70), Vector2(-56, -130), Vector2(-120, -160), Vector2(-170, -146), Vector2(-182, -112), Vector2(-160, -94)]:
		pts.append(foot + Vector2(s * (q.x + sway) * size, q.y * size))
	var line := k.through(pts, 4)
	k.band(line, [0.0, 26.0 * size, 34.0 * size, 30.0 * size, 22.0 * size, 12.0 * size, 0.0], Cutter.INK, 6.0, Cutter.INK)
	k.band(line, [0.0, 12.0 * size, 16.0 * size, 14.0 * size, 10.0 * size, 5.0 * size, 0.0], Cutter.WHITE)

## Whether a billow at `c` this big would come within the black kept round the name.
static func _in_name(c: Vector2, r: float) -> bool:
	var near := Vector2(clampf(c.x, -NAME.x, NAME.x), clampf(c.y, NAME.y, 760.0))
	return c.distance_to(near) < r


# ------------------------------------------------------------------ him
static func _him(k: Cutter, at: Vector2, t: float, b: int) -> void:
	k.push(at, 0.0, Vector2(SIZE, SIZE))
	# The dark kept clear round him first, so hood, mask and shoulders stand off the
	# smoke as one shape.
	k.path(SHOULDERS, Cutter.INK, MARGIN, Cutter.INK)
	k.path(HOOD, Cutter.INK, MARGIN, Cutter.INK)
	k.band([ROOT, DISC], [150.0, 160.0], Cutter.INK, MARGIN, Cutter.INK)
	k.round(DISC, 96.0, Cutter.INK, MARGIN, Cutter.INK, 1.0, 1.0, 16)
	_cape(k)
	_hood(k, b)
	_mask(k)
	if t >= CATCH:
		_arm(k, t, b)
	k.pop()


## The skirt of the hood over his shoulders: tarred black, lit along their tops in long
## knives.
static func _cape(k: Cutter) -> void:
	k.path(SHOULDERS, Cutter.INK)
	k.cut(Vector2(-740, 540), Vector2(-500, 300), 22.0, Cutter.WHITE, 18.0)
	k.cut(Vector2(-690, 640), Vector2(-520, 390), 11.0, Cutter.WHITE, 12.0)
	# The hem of the hood's skirt where it lies over them, ragged.
	k.band(k.through([Vector2(-620, 400), Vector2(-500, 336), Vector2(-380, 318), Vector2(-250, 330)], 4), [0.0, 14.0, 18.0, 14.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(-560, 372), Vector2(-540, 420), 8.0, Cutter.WHITE, 3.0)
	k.cut(Vector2(-420, 334), Vector2(-412, 384), 7.0, Cutter.WHITE, -3.0)
	k.band(k.through([Vector2(236, 318), Vector2(330, 300), Vector2(420, 304)], 3), [0.0, 12.0, 0.0], Cutter.WHITE)


## The hood lit from behind along its crown and out to the point, broken where it
## flaps; the near edge of it round his face cut in one long crescent; the brow of it
## over his glasses.
static func _hood(k: Cutter, b: int) -> void:
	k.path(HOOD, Cutter.INK)
	var flap := 6.0 if b % 2 else -6.0
	k.band(k.through([Vector2(-340, -236), Vector2(-260, -350), Vector2(-150, -432), Vector2(0, -466), Vector2(150, -452), Vector2(300, -414), Vector2(420, -380), Vector2(506, -324 + flap)], 6), [0.0, 16.0, 22.0, 24.0, 20.0, 16.0, 10.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(360, -312), Vector2(470, -330 + flap), 9.0, Cutter.WHITE, 6.0)
	# The back of it, a fold down to the shoulder.
	k.band(k.through([Vector2(352, -250), Vector2(334, -100), Vector2(312, 60), Vector2(270, 220)], 5), [0.0, 10.0, 12.0, 0.0], Cutter.WHITE)
	# The near edge round his face: a crescent, fullest at his cheek.
	k.band(k.through([Vector2(40, -268), Vector2(118, -176), Vector2(150, -40), Vector2(128, 100), Vector2(60, 230), Vector2(-60, 300)], 6), [0.0, 26.0, 40.0, 38.0, 26.0, 0.0], Cutter.WHITE, 6.0, Cutter.INK)
	# The brow over his glasses, dipping between them.
	k.band(k.through([Vector2(-352, -206), Vector2(-260, -178), Vector2(-150, -150), Vector2(-60, -184), Vector2(40, -214), Vector2(100, -230)], 4), [6.0, 20.0, 26.0, 22.0, 14.0, 0.0], Cutter.WHITE, 6.0, Cutter.INK)


## His mask: the near glass in its thick rim, black, the light a sliver across it; the
## far glass a narrow ring out on the edge of his face; and the drum of it, bound twice,
## standing out of the dark to its pierced disc.
static func _mask(k: Cutter) -> void:
	# The edge of his face, caught by the light: the far glass standing out on it.
	k.band(k.through([Vector2(-322, -170), Vector2(-318, -140), FAR_EYE + Vector2(-36, -20), FAR_EYE + Vector2(-34, 40), Vector2(-290, -20), Vector2(-262, 30)], 4), [0.0, 9.0, 16.0, 16.0, 9.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(-246, 196), Vector2(-236, 250), Vector2(-198, 300)], 3), [0.0, 9.0, 0.0], Cutter.WHITE)
	# The near glass: the rim heavy below and toward his cheek, light over the top
	# where the brow shades it; the glass black, a glint across it.
	k.band(k.through([EYE + Vector2(-70, -10), EYE + Vector2(-50, 50), EYE + Vector2(0, 74), EYE + Vector2(52, 52), EYE + Vector2(74, 0), EYE + Vector2(56, -50)], 4), [4.0, 18.0, 24.0, 24.0, 18.0, 0.0], Cutter.WHITE)
	k.band(k.through([EYE + Vector2(-58, -42), EYE + Vector2(-20, -66), EYE + Vector2(20, -64)], 3), [0.0, 8.0, 0.0], Cutter.WHITE)
	k.cut(EYE + Vector2(-34, -6), EYE + Vector2(6, -40), 13.0, Cutter.WHITE, -3.0)
	k.cut(EYE + Vector2(22, 30), EYE + Vector2(38, 14), 6.0, Cutter.WHITE, 1.0)
	# The ridge of the mask down from between the glasses.
	k.band(k.through([Vector2(-150, -146), Vector2(-142, -80), Vector2(-150, -10)], 3), [0.0, 10.0, 0.0], Cutter.WHITE)
	# The drum, its lit top, two bindings round it.
	var d := (DISC - ROOT).normalized()
	var n := d.orthogonal()
	k.band([ROOT, DISC], [150.0, 160.0], Cutter.INK)
	k.band(k.through([ROOT - n * 70.0 + d * 30.0, ROOT.lerp(DISC, 0.5) - n * 76.0, DISC - n * 74.0 - d * 30.0], 4), [0.0, 12.0, 10.0], Cutter.WHITE)
	for u: float in [0.32, 0.66]:
		var c := ROOT.lerp(DISC, u)
		k.band(k.through([c - n * 80.0, c - d * 14.0 - n * 10.0, c - d * 10.0 + n * 60.0, c + n * 80.0], 4), [12.0, 15.0, 12.0, 4.0], Cutter.WHITE, 4.0, Cutter.INK)
	# The disc: a thick bone ring standing proud, a black step in it, its face pierced.
	k.push(DISC, d.angle(), Vector2(0.66, 1.0))
	k.round(Vector2.ZERO, 96.0, Cutter.WHITE, 6.0, Cutter.INK, 4.0, 1.0, 22)
	k.round(Vector2(8, 0), 70.0, Cutter.INK, 0.0, Cutter.INK, 5.0, 1.0, 18)
	k.round(Vector2(14, 2), 54.0, Cutter.WHITE, 0.0, Cutter.INK, 6.0, 1.0, 16)
	for i in 7:
		var p := Vector2.ZERO if i == 0 else Vector2.from_angle(TAU * (i + 0.25 * k.roll(i, 2.0)) / 6.0) * 32.0
		k.round(p + Vector2(14, 2), 7.0 + 2.5 * k.roll(i, 3.0), Cutter.INK, 0.0, Cutter.INK, i + 1.0, 1.0, 7)
	k.pop()


## Where his far fist is, the way the chains go from it and whether the censer is on
## them, by the clock.
static func _grip(t: float, b: int) -> Array:
	if t < CATCH + 0.25:
		var up: float = Cutter.pose(t, CATCH, [480.0, 200.0, -30.0, 0.0])
		return [Vector2(800, -240 + up), PI * 0.5 - 0.3, true, Vector2(650, 40 + up * 0.4)]
	if t < DRAW:
		return [Vector2(800, -240), PI * 0.5 - 0.16 + (0.06 if b % 2 else -0.06), true, Vector2(650, 40)]
	if t < HURL:
		return Cutter.pose(t, DRAW, [[Vector2(820, -250), 0.3, true, Vector2(680, 40)], [Vector2(840, -300), -0.6, true, Vector2(700, 20)]])
	return [Vector2(600, 110), PI * 0.5, false, Vector2(560, 300)]


## His far arm up in its oilskin sleeve, the cuff turned back, the chains of the censer
## from his fist; the censer swinging on them, its smoke going up and off on the wind.
static func _arm(k: Cutter, t: float, b: int) -> void:
	var g := _grip(t, b)
	var fist: Vector2 = g[0]
	var way: float = g[1]
	var holding: bool = g[2]
	var elbow: Vector2 = g[3]
	var d := (fist - elbow).normalized()
	var n := d.orthogonal()
	var wrist := fist - d * 70.0
	var arm := k.through([Vector2(340, 300), elbow, wrist], 8)
	var widths := [190.0, 150.0, 120.0]
	var ring := fist + Vector2(0, 66)
	var censer := ring + Vector2.from_angle(way) * (CHAIN + 180.0)
	if holding:
		_plume(k, censer + Vector2(96, -72).rotated(way - PI * 0.5), b)
	k.band(arm, widths, Cutter.INK, MARGIN, Cutter.INK)
	k.push(fist)
	k.path(FIST, Cutter.INK, MARGIN, Cutter.INK)
	k.pop()
	if holding:
		k.push(censer, way - PI * 0.5, Vector2(1.2, 1.2))
		k.path(CENSER, Cutter.INK, MARGIN, Cutter.INK)
		k.pop()
	k.band(arm, widths, Cutter.INK)
	# The sleeve lit down its outer side, a crease at the elbow.
	k.band(k.through([Vector2(470, 270), elbow + Vector2(80, -10), wrist + n * 58.0 - d * 30.0], 5), [0.0, 13.0, 15.0, 0.0], Cutter.WHITE)
	k.cut(elbow - n * 40.0 - d * 20.0, elbow + n * 10.0 + d * 30.0, 8.0, Cutter.WHITE, 3.0)
	k.band(k.through([elbow - n * 66.0 + d * 30.0, elbow.lerp(wrist, 0.5) - n * 58.0, wrist - n * 54.0 - d * 20.0], 4), [0.0, 9.0, 0.0], Cutter.WHITE)
	# The cuff, turned back where the sleeve meets the fist.
	k.band([wrist + n * 70.0, wrist - n * 70.0], [30.0, 34.0], Cutter.WHITE, 5.0, Cutter.INK)
	k.cut(wrist + n * 56.0 - d * 4.0, wrist - n * 56.0 - d * 4.0, 6.0, Cutter.INK, 2.0)
	if holding:
		_censer(k, ring, censer, way, b)
	k.push(fist)
	# Four fingers stacked, notched apart in bone at the knuckles, the near side lit; the
	# thumb over the front, its nail.
	k.path(FIST, Cutter.INK, 6.0, Cutter.WHITE)
	for y: float in [-52.0, -24.0, 4.0]:
		k.cut(Vector2(94, y), Vector2(6, y + 5.0), 10.0, Cutter.WHITE, -3.0)
	for y: float in [-74.0, -46.0, -18.0, 12.0]:
		k.cut(Vector2(70, y - 6.0), Vector2(90, y + 2.0), 6.0, Cutter.WHITE, 2.0)
	k.cut(Vector2(-58, -50), Vector2(-56, 40), 9.0, Cutter.WHITE, -6.0)
	var thumb := k.through([Vector2(-70, -4), Vector2(-62, -56), Vector2(-30, -86), Vector2(20, -96), Vector2(50, -92)], 5)
	k.band(thumb, [44.0, 40.0, 34.0, 26.0, 14.0], Cutter.INK, 6.0, Cutter.INK)
	k.band(k.through([Vector2(-92, -20), Vector2(-84, -66), Vector2(-46, -104), Vector2(6, -116)], 5), [0.0, 10.0, 11.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(26, -102), Vector2(52, -94), 9.0, Cutter.WHITE, 2.0)
	k.pop()


## The censer on its chains: three of them from the ring under his fist down to the lid
## and the band; a lick of the fire out of the knob.
static func _censer(k: Cutter, ring: Vector2, at: Vector2, way: float, b: int) -> void:
	var turn := way - PI * 0.5
	var lid := at + Vector2(0, -180).rotated(turn)
	for side: float in [-132.0, 132.0]:
		_chain(k, ring, at + Vector2(side, -43).rotated(turn))
	_chain(k, ring, lid)
	k.round(ring, 22.0, Cutter.WHITE, 5.0, Cutter.INK, 2.0, 1.0, 12)
	k.round(ring, 11.0, Cutter.INK, 0.0, Cutter.INK, 3.0, 1.0, 10)
	k.push(at, turn, Vector2(1.2, 1.2))
	_cast(k, 6)
	k.pop()
	var lick := b % 2
	k.band(k.through([lid, lid + Vector2(10 + lick * 8, -30).rotated(turn), lid + Vector2(-4 + lick * 10, -60).rotated(turn)], 3), [18.0, 12.0, 0.0], Cutter.FOE, 4.0, Cutter.INK)


## The censer itself about its middle: the band, the bowl lit down its near side, the
## holes in the lid with the fire in them.
static func _cast(k: Cutter, holes: int) -> void:
	k.path(CENSER, Cutter.INK, 8.0, Cutter.WHITE)
	k.band([Vector2(-104, -36), Vector2(104, -36)], [20.0, 20.0], Cutter.WHITE, 4.0, Cutter.INK)
	k.band(k.through([Vector2(-92, -10), Vector2(-98, 30), Vector2(-72, 72), Vector2(-36, 96)], 4), [0.0, 16.0, 18.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(36, 4), Vector2(62, 70), 7.0, Cutter.WHITE, 4.0)
	var at := [Vector2(-50, -66), Vector2(-14, -84), Vector2(24, -80), Vector2(56, -60), Vector2(-24, -114), Vector2(18, -112)]
	for i in holes:
		var h: Vector2 = at[i]
		k.push(h, 0.4 * (Cutter.roll(i, 3.0) - 0.5) + h.x * 0.006)
		k.path(HOLE, Cutter.FOE, 4.0, Cutter.INK)
		k.pop()
	k.band(k.through([Vector2(-60, -100), Vector2(-20, -132), Vector2(10, -138)], 3), [0.0, 9.0, 0.0], Cutter.WHITE)


## A chain: its links one open to us, the next edge on, black kept round them.
static func _chain(k: Cutter, a: Vector2, z: Vector2) -> void:
	var n := maxi(4, ceili((z - a).length() / 40.0))
	var turn := (z - a).angle()
	k.band([a, z], [24.0, 24.0], Cutter.INK, 4.0, Cutter.INK)
	for i in n:
		var p := a.lerp(z, (i + 0.5) / n)
		if i % 2:
			k.cut(p - (z - a) / n * 0.55, p + (z - a) / n * 0.55, 8.0, Cutter.WHITE)
		else:
			k.push(p, turn, Vector2(1.0, 0.55))
			k.round(Vector2.ZERO, 24.0, Cutter.WHITE, 0.0, Cutter.INK, i + 1.0, 1.0, 10)
			k.round(Vector2.ZERO, 13.0, Cutter.INK, 0.0, Cutter.INK, i + 2.0, 1.0, 8)
			k.pop()


## The smoke off the censer: a small cloud going off its lid on the wind, growing as it
## goes, lit along its top.
static func _plume(k: Cutter, lid: Vector2, b: int) -> void:
	var cs := []
	var rs := []
	for p: Array in PLUME:
		var at: Vector2 = p[0]
		var r: float = p[1]
		cs.append(lid + (at + Vector2(b % 2 * 6.0, 0)) / SIZE)
		rs.append(r / SIZE)
	_cloud(k, cs, rs, 1.0, 32.0 / SIZE, 0, 0.0, 9.0 / SIZE, 0.3)


# ------------------------------------------------------------------ the censer thrown
## The censer coming at us, tumbling down out of the swing, its chains trailing and its
## smoke streaming back the way it came.
static func _flying(k: Cutter, t: float) -> void:
	var from := AT + Vector2(1170, -460) * SIZE
	var hit := _hit(k.half)
	var at: Vector2 = k.pose(t, HURL, [from.lerp(hit, 0.4), from.lerp(hit, 0.8)])
	var size: float = k.pose(t, HURL, [0.95, 1.5])
	var turn: float = k.pose(t, HURL, [-0.9, 0.6])
	var back := (from - hit).normalized()
	for i in range(2, -1, -1):
		var c := at + back * (120.0 + 80.0 * i) * size + back.orthogonal() * 30.0 * (i - 1)
		_billow(k, c, (40.0 + 16.0 * i) * size, -PI * 0.5, 9.0)
	k.push(at, turn, Vector2(size, size))
	_chain(k, Vector2(0, -150), Vector2(40, -330))
	_cast(k, 4)
	k.pop()


## It strikes: one drawing the other way round, the censer bursting.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, 150.0, 1300.0, 41, 7.0, Cutter.INK, 0.0, TAU, 1.3)
	k.push(hit, 0.3, Vector2(1.4, 1.4))
	k.path(CENSER, Cutter.INK)
	k.pop()
	for i in 6:
		var a := TAU * (i + 0.4 * k.roll(i, 3.0)) / 6.0
		k.push(hit + Vector2.from_angle(a) * 270.0, a, Vector2(1.4, 1.4))
		k.path(SHARD, Cutter.INK)
		k.pop()


## Where it burst the smoke boils out over the page, billow on billow, each lit on the
## side away from the heart; the sulphur still burning at the heart of it, the pieces
## of the censer thrown out of it.
static func _burst(k: Cutter, t: float, b: int) -> void:
	var r: float = CLOUD * float(k.pose(t, STRIKE + 0.083, [0.36, 0.6, 0.82, 1.0]))
	var grow := r / CLOUD
	var c := _hit(k.half) + WIND * 40.0 * grow
	k.mass(_outline(c, r), Cutter.INK, 10.0, Cutter.INK)
	for i in BURST.size():
		var p: Array = BURST[i]
		var o: Vector2 = p[0]
		var lit := o.angle() if o.length() > 0.01 else -PI * 0.5
		_billow(k, c + o * r, float(p[1]) * r, lit, (14.0 + 10.0 * grow) * (1.0 if i < BURST.size() - 1 else 1.2))
	# The fire at its heart: three tongues of it, leaning off on the wind.
	for i in 2:
		k.push(c + Vector2(-30.0 + i * 50.0, 60.0) * grow, (0.06 if b % 2 else -0.04) + 0.1 * i, Vector2(1.0 - i * 0.25, 1.0 - i * 0.2) * grow)
		k.path(FLAME, Cutter.FOE, 6.0, Cutter.INK)
		k.pop()
	# The pieces of it thrown out past the smoke.
	for i in 6:
		var a := TAU * (i + 0.5 * k.roll(i, 7.0)) / 6.0
		k.push(c + Vector2.from_angle(a) * r * (1.04 + 0.22 * k.roll(i, 9.0)), a + 0.8 * k.roll(i, 4.0), Vector2(1.1, 1.1) * (0.6 + 0.4 * grow))
		k.path(SHARD, Cutter.WHITE, 5.0, Cutter.INK)
		k.pop()


## The edge of the burst at `c` this big: the farthest of its billows round about.
static func _outline(c: Vector2, r: float) -> Array:
	var out := []
	for i in 56:
		var u := Vector2.from_angle(TAU * i / 56.0)
		var far := 0.0
		for p: Array in BURST:
			var d: Vector2 = p[0] * r
			var big: float = float(p[1]) * r
			var along := d.dot(u)
			var room := along * along - (d.dot(d) - big * big)
			if room >= 0.0:
				far = maxf(far, along + sqrt(room))
		out.append(c + u * far)
	return out


# ------------------------------------------------------------------ how it goes
## Where the censer strikes: out past his far shoulder, clear of his face.
static func _hit(half: float) -> Vector2:
	return Vector2(minf(500.0, half - 250.0), 300.0)


## The smoke that boiled through, and the rest of the page in eight around it, cut on
## wavering lines out from it.
static func pieces(half: float) -> Array:
	var c := _hit(half) + WIND * 40.0
	var out := [_outline(c, CLOUD)]
	var far := half * 2.0 + 900.0
	var cuts := []
	for s in 8:
		var a := TAU * (s + 0.3 * (Cutter.roll(s, 2.0) - 0.5)) / 8.0
		var line := []
		for q in 6:
			var r := lerpf(CLOUD * 0.9, far, pow(q / 5.0, 1.6))
			line.append(c + Vector2.from_angle(a + 0.16 * sin(q * 1.9 + s)) * r)
		cuts.append(line)
	for s in 8:
		var a: Array = cuts[s]
		var z: Array = cuts[(s + 1) % 8]
		var ring := []
		ring.append_array(a)
		for q in range(5, -1, -1):
			ring.append(z[q])
		out.append(ring)
	return out


static func behind(_t: float) -> int:
	return -1


## The smoke goes first, off on the wind; a drawing later the rest goes after it, piece
## by piece, those downwind first, each turning over as the wind takes it.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	if i == 0:
		return Transform2D(0.4 * u, Vector2.ONE * (1.0 + 0.6 * u), 0.0, WIND * 900.0 * u * u)
	var a := TAU * (i - 1 + 0.5) / 8.0
	var lee := 0.5 + 0.5 * Vector2.from_angle(a).dot(WIND)
	var wait := 0.12 + 0.3 * (1.0 - lee)
	var v := maxf(0.0, u - wait) / (1.0 - wait)
	return Transform2D((0.5 if i % 2 else -0.4) * v, WIND * (half * 2.4) * v * v + Vector2(0, -140.0 * v))
