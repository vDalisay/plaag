extends RefCounted
## What the Exterminators' throws leave on the street, cut by name in token_meshes.gd and set
## down by throw_site.gd, fumigator.gd, barrage.gd, net_caster.gd and quarantine_master.gd:
## the Fumigator's poison cloud, his burst pot and his bellows' gust; the Doctor's vitriol; the
## Catcher's great jaws and his bait; the Net-Caster's net opening in the air and lying; the
## Quarantine Master's chain on the ground. In metres at life, +Z ahead, lying things lying;
## billows face the page. Poison is black and grey, the enemy's ink only on a danger's edge.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const TRIM := Knife.TRIM
const INK_FAR := Knife.INK_FAR
## The page as the camera sees it, 62 degrees down: x across, y up the page, z to the eye.
const PAGE := Basis(Vector3(1, 0, 0), Vector3(0, 0.469, -0.883), Vector3(0, 0.883, 0.469))
## Lying on the street: an outline's x across and its y towards the page's foot (+z).
const LIE := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
## How far out each was cut, so that a place of another size scales it to its edge.
const CLOUD := 2.2
const POOL := 2.0
const JAWS := 1.7
const NET := 2.45
const GUST := 9.0
const SPAN := 3.0


# ---------------------------------------------------------------- the Fumigator

## The poison a thrown pot lets out (fumigator.gd place_pot), 4.4 m across for its 8 s: a
## ring of black curls hanging low round the place, each with one bone cut wound in it, and
## open in the middle, so that what walks under it shows, where grey wisps cross it; round the
## outside of the ring the enemy's ink in broken crescents, the edge of the danger. Three
## drawings, the ring rolled on a third of a curl each time, so that its edge drifts round as
## it boils.
static func cloud(k: Knife, n: int) -> void:
	var sizes := [0.57, 0.46, 0.54, 0.43, 0.60, 0.48, 0.53, 0.44, 0.56, 0.47]
	for i in sizes.size():
		var a := TAU * (i + n / 3.0) / sizes.size() + 0.10 * sin(i * 2.7)
		var r: float = float(sizes[i]) * (1.0 + 0.10 * sin(n * 2.1 + i * 1.3))
		var out := CLOUD - r * 0.9
		var at := Vector3(cos(a) * out, 0.25 + r * 0.7 + 0.07 * sin(i * 1.9 + n * 2.0), sin(a) * out)
		_billow(k, at, r, i + n * 0.37, a)
	# Wisps across the open middle, grey as hatching, each curled over at its end.
	for c: Array in [[0.3, 1.0, 0.45], [2.5, 1.15, 0.62], [4.4, 0.9, 0.38]]:
		var a: float = float(c[0]) + n * 0.6
		var from := Vector3(cos(a), 0.0, sin(a)) * float(c[1]) + Vector3.UP * float(c[2])
		var way := Vector3(-sin(a), 0.0, cos(a))
		var pts := []
		for j in 7:
			var u := j / 6.0
			var curl := maxf(0.0, u - 0.6) * 2.5
			pts.append(from + way * (1.3 * u - 0.2 * curl) + Vector3.UP * (0.08 * sin(u * 5.0 + n) + 0.22 * curl) + Vector3(cos(a), 0.0, sin(a)) * (-0.35 * u * u))
		k.strap(k.marks, pts, [0.01, 0.035, 0.045, 0.045, 0.04, 0.03, 0.01], 0.02, PAGE.z, GREY)


## One curl of the poison about `at`, `r` out from its middle, black in the page's plane, its
## edge bumped in lobes; one bone cut wound in it from its eye out towards its foot, and one
## grey hatch under that. On the ring (`ring` its angle round it) a crescent of the enemy's ink
## round its outer side.
static func _billow(k: Knife, at: Vector3, r: float, seed: float, ring := INF) -> void:
	var flip := -1.0 if sin(seed * 3.1) > 0.0 else 1.0
	k.plate(k.dark, _puff(seed, 20), Transform3D(Basis(PAGE.x * r * flip, PAGE.y * r, PAGE.z), at), 0.08, INK)
	var o := at + PAGE.z * 0.06
	var wind := []
	var widths := []
	var turn := 0.6 + fposmod(seed * 0.71, 1.0) * 1.2
	for j in 13:
		var u := j / 12.0
		var th := turn + u * 5.8
		wind.append(o + (PAGE.x * cos(th) * flip + PAGE.y * sin(th)) * (0.04 + 0.60 * u) * r)
		widths.append(lerpf(0.026, 0.050, u) * (0.4 + r) if j < 12 else 0.006)
	k.strap(k.marks, wind, widths, 0.02, PAGE.z, BONE)
	k.sliver(o + (PAGE.x * -0.52 * flip + PAGE.y * -0.62) * r, o + (PAGE.x * 0.10 * flip + PAGE.y * -0.78) * r, 0.04, PAGE.z, GREY, PAGE.y * (-0.06 * r))
	if is_finite(ring):
		# Where the outside of the ring lies on the page.
		var way := Vector2(cos(ring), -0.883 * sin(ring)).normalized()
		var phi := way.angle()
		var p0 := Vector2(cos(phi - 0.95), sin(phi - 0.95)) * 0.84 * r
		var p1 := Vector2(cos(phi + 0.95), sin(phi + 0.95)) * 0.84 * r
		var edge := o + PAGE.z * 0.03
		k.sliver(edge + PAGE.x * p0.x + PAGE.y * p0.y, edge + PAGE.x * p1.x + PAGE.y * p1.y, 0.065, PAGE.z, TRIM, (PAGE.x * way.x + PAGE.y * way.y) * 0.35 * r)


## A curl's outline about its middle, a unit out: five to seven round lobes, nicked between.
static func _puff(seed: float, fine: int) -> Array:
	var out := []
	var m := 5 + int(fposmod(seed, 1.0) * 2.99)
	for j in fine:
		var t := TAU * j / float(fine)
		var f := 0.80 + 0.24 * absf(sin(t * m * 0.5 + seed * 7.0)) + 0.04 * sin(t * 3.0 + seed * 4.0)
		out.append(Vector2(cos(t), sin(t) * 0.9) * f)
	return out

## Where a thrown pot burst (fumigator.gd place_pot), 1.6 m across: its black belly broken in
## six pieces lying at odd angles, their broken edges bone; the lid on its side and the handle
## bent; a black splash under them and a curl of the poison still off them.
static func burst_pot(k: Knife) -> void:
	var blot := []
	for i in 28:
		var a := TAU * i / 28.0
		var r := (0.66 if i % 2 == 0 else 0.46) * (1.0 + 0.18 * sin(a * 3.0 + 0.7))
		blot.append(Vector2(cos(a), sin(a) * 0.8) * r)
	k.plate(k.marks, blot, Transform3D(LIE, Vector3(0.05, 0.015, 0.02)), 0.01, INK, INK)
	var sherd := [Vector2(-1.0, -0.35), Vector2(-0.4, -0.58), Vector2(0.5, -0.45), Vector2(1.0, -0.1), Vector2(0.55, 0.42), Vector2(-0.2, 0.56), Vector2(-0.82, 0.22)]
	for c: Array in [[-0.50, -0.20, 0.4, 0.34, 0.5], [0.34, -0.46, 1.9, 0.28, -0.4], [0.62, 0.18, 3.0, 0.36, 0.6], [-0.10, 0.50, 4.2, 0.30, -0.5], [-0.76, 0.34, 5.3, 0.22, 0.3], [0.06, -0.02, 2.4, 0.40, 0.2]]:
		var s: float = c[3]
		var b := Basis(Vector3.UP, float(c[2])) * Basis(Vector3.RIGHT, float(c[4])) * LIE
		var xf := Transform3D(Basis(b.x * s, b.y * s, b.z), Vector3(c[0], 0.06 + 0.12 * s, c[1]))
		k.plate(k.dark, sherd, xf, 0.07, INK)
		k.sliver(xf * Vector3(0.5, -0.45, -0.05), xf * Vector3(1.0, -0.1, -0.05), 0.045, -b.z, BONE)
	var lid := Vector3(0.86, 0.30, -0.34)
	var axis := Vector3(0.9, 0.0, 0.42).normalized()
	k.dark.tube([lid - axis * 0.05, lid + axis * 0.05], [0.31, 0.27], INK, 10)
	k.dark.tube([lid + axis * 0.05, lid + axis * 0.14], [0.07, 0.09], INK, 6)
	k.sliver(lid + Vector3(-0.04, 0.24, 0.08), lid + Vector3(0.02, 0.04, 0.26), 0.04, Vector3(0.0, 0.5, 0.86), BONE)
	var bail := Knife.curve([Vector3(-0.92, 0.05, -0.36), Vector3(-0.98, 0.26, -0.02), Vector3(-0.66, 0.32, 0.22), Vector3(-0.40, 0.06, 0.30)], 3)
	k.dark.tube(bail, Knife.taper(0.05, 0.05, bail.size()), INK, 5)
	_billow(k, Vector3(0.12, 0.66, -0.06), 0.30, 2.2)


## The bellows' gust (fumigator.gd "bellows_rest"), out from his boots along +z, 9 m across
## 50 degrees: not his smoke and not the wind's drift but hard strokes, black with a bone
## streak down each, low over the street in seven runs broken into dashes that run outward a
## third of their spacing each drawing, each run curled over outward at its head; four torn curls
## of the poison carried in it.
static func gust(k: Knife, n: int) -> void:
	var period := 2.6
	for s in 7:
		var ang := deg_to_rad(-21.0 + 7.0 * s)
		var way := Vector3(sin(ang), 0.0, cos(ang))
		var side := Vector3(cos(ang), 0.0, -sin(ang))
		var out := 1.0 if s >= 3 else -1.0
		var lift := 0.30 + 0.12 * float(s % 3)
		var heads: Array = []
		for d in 4:
			var z0 := 0.9 + fposmod(d * period + period * n / 3.0 + (period * 0.5 if s % 2 else 0.0), period * 4.0)
			var long := minf(1.6 + 0.12 * d, GUST - 0.2 - z0)
			if long < 0.45:
				continue
			var grow := 1.0 + 0.6 * z0 / GUST
			var pts := []
			for j in 5:
				var u := z0 + long * j / 4.0
				pts.append(way * u + side * 0.14 * sin(u * 1.3 + s * 1.7) + Vector3.UP * lift)
			k.strap(k.dark, pts, [0.015, 0.06 * grow, 0.075 * grow, 0.06 * grow, 0.02], 0.05, Vector3.UP, INK)
			k.sliver(pts[1] + Vector3.UP * 0.04, pts[3] + Vector3.UP * 0.04, 0.03, Vector3.UP, BONE)
			heads.append([z0, pts[4], grow])
		if heads.is_empty():
			continue
		# The farthest dash curls over outward, as air does that has hit something.
		heads.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))
		var head: Vector3 = heads[0][1]
		var g: float = heads[0][2]
		var eye := head + way * 0.36 + side * out * 0.30
		var hook := [head]
		var hw := [0.06 * g]
		for j in 8:
			var th := j / 7.0 * PI * 1.7
			var rho := lerpf(0.30, 0.13, j / 7.0)
			hook.append(eye + (-side * out * cos(th) + way * sin(th)) * rho)
			hw.append(lerpf(0.06, 0.02, j / 7.0) * g if j < 7 else 0.008)
		k.strap(k.dark, hook, hw, 0.05, Vector3.UP, INK)
	for c: Array in [[2.4, -0.5, 0.30], [4.2, 0.7, 0.34], [5.9, -0.9, 0.30], [7.4, 0.4, 0.36]]:
		var z: float = float(c[0]) + n * 0.85
		_billow(k, Vector3(float(c[1]) * z / 5.0, 0.55, z), float(c[2]), float(c[0]) + n)


# ---------------------------------------------------------------- the Doctor

## The Doctor's vitriol where a flask broke (doctor.gd vitriol), 4 m across for its 6 s, lying
## on the street under whatever walks in it: one black mass with round heads and narrow bays
## (forty points), broken bone ripples across it, the light on the wet cut bone at its upper left, grey rings where it seethes
## and bone bubbles rising by turns; round it the eating edge in the enemy's ink, a band wide
## enough to show between the feet of the rats in it, broken where it fizzes, and flecks of
## the stone it has eaten and of itself spat past it. Three drawings, that it boils.
static func pool(k: Knife, n: int) -> void:
	var mass := []
	var edge: Array[Vector3] = []
	for i in 40:
		var a := TAU * i / 40.0
		var r := 1.62 + (0.12 if i % 2 == 0 else -0.06) * (0.7 + 0.3 * sin(a * 3.0 + 1.0)) + 0.05 * sin(a * 5.0 + n * 2.1)
		mass.append(Vector2(cos(a), sin(a)) * r)
		edge.append(Vector3(cos(a), 0.0, sin(a)) * (r + 0.19) + Vector3.UP * 0.03)
	k.plate(k.dark, mass, Transform3D(LIE, Vector3(0.0, 0.02, 0.0)), 0.02, INK)
	# The eating edge, in seven runs with a fizz between.
	for run in 7:
		var from := int(run * 40.0 / 7.0) + 1
		var to := int((run + 1) * 40.0 / 7.0) + (n + run) % 2
		var path := []
		var widths := []
		for j in range(from, to + 1):
			path.append(edge[j % 40])
			widths.append(0.04 if j == from or j == to else 0.10)
		k.strap(k.marks, path, widths, 0.02, Vector3.UP, TRIM)
		var gap: Vector3 = edge[from % 40] * Vector3(1.06, 1.0, 1.06)
		k.marks.gem(gap + Vector3.UP * 0.02, Vector3.UP, 0.07, BONE)
	# Its wet: broken bone ripples across it as the river is cut, rolled each drawing, that a
	# black rat in it still shows against them.
	for row in 6:
		var z := -1.05 + 0.42 * row
		var half := sqrt(maxf(0.0, 1.45 * 1.45 - z * z))
		var x := -half + fposmod(0.37 * row + n * 0.29, 0.5)
		while x < half - 0.3:
			var long := 0.55 + 0.4 * fposmod(x * 1.7 + row * 0.9, 1.0)
			var to := minf(x + long, half)
			var lean := 0.07 if (row + n) % 2 else -0.07
			k.sliver(Vector3(x, 0.05, z), Vector3(lerpf(x, to, 0.5), 0.05, z + lean), 0.04, Vector3.UP, BONE, Vector3(0.0, 0.0, -lean * 0.6))
			k.sliver(Vector3(lerpf(x, to, 0.5), 0.05, z + lean), Vector3(to, 0.05, z), 0.04, Vector3.UP, BONE, Vector3(0.0, 0.0, lean * 0.6))
			x = to + 0.18 + 0.16 * fposmod(x * 2.3 + row, 1.0)
	# The light on the wet, upper left, and the seething.
	k.sliver(Vector3(-1.10, 0.05, -0.55), Vector3(-0.42, 0.05, -1.12), 0.075, Vector3.UP, BONE, Vector3(-0.12, 0.0, -0.12))
	for c: Array in [[0.55, 0.4, 1.5], [0.95, 2.3, 1.2], [1.25, 4.4, 1.0]]:
		var r: float = c[0]
		var a0: float = float(c[1]) + n * 0.7
		var a1: float = a0 + float(c[2])
		var mid := (a0 + a1) * 0.5
		var sag := r * (1.0 - cos((a1 - a0) * 0.5))
		k.sliver(Vector3(cos(a0), 0.0, sin(a0)) * r + Vector3.UP * 0.045, Vector3(cos(a1), 0.0, sin(a1)) * r + Vector3.UP * 0.045, 0.045, Vector3.UP, GREY, Vector3(cos(mid), 0.0, sin(mid)) * sag)
	for i in 6:
		var a := i * 2.4 + n * 1.3
		var r := 0.35 + fposmod(i * 0.37 + n * 0.29, 1.0) * 1.05
		var big := 0.09 + 0.05 * float((i + n) % 3)
		var at := Vector3(cos(a) * r, 0.05, sin(a) * r)
		var ring := []
		for j in 9:
			ring.append(at + Vector3(cos(TAU * j / 8.0), 0.0, sin(TAU * j / 8.0) * 0.85) * big)
		k.marks.tube(ring, Knife.taper(0.03, 0.03, 9), BONE, 4)
	# Spat past it: drops of the enemy's ink and grey flecks of eaten stone.
	for i in 12:
		var a := i * 0.53 + 0.9 * sin(i * 1.7) + n * 0.4
		var r := 2.0 + 0.32 * fposmod(i * 0.61, 1.0)
		var at := Vector3(cos(a) * r, 0.03, sin(a) * r)
		if i % 3 == 0:
			k.marks.gem(at, Vector3.UP, 0.075, TRIM)
		else:
			var s := 0.07 + 0.03 * float(i % 2)
			k.marks.tri(at + Vector3(-s, 0.0, -s * 0.4), at + Vector3(s, 0.0, -s * 0.7), at + Vector3(0.2 * s, 0.0, s), GREY, at + Vector3.DOWN)


# ---------------------------------------------------------------- the Catcher

## The Catcher's great jaws for his volley (barrage.gd, catcher.gd set_trap), 3.4 m across
## their springs: two bowed jaws of black iron round a pan, nine bone teeth on each, a leaf
## spring out at either end, a short chain to its stake. `shut` turns the jaws up off the
## street (1.35: sprung on what it caught); set, the teeth are tipped in the enemy's ink by
## turns (`glint`), so that the waiting jaws seem to breathe.
static func jaws(k: Knife, shut: float, glint: int) -> void:
	_gin(k, 1.24, 1.02, shut, [0.30, 0.46, 0.36, 0.54, 0.40, 0.52, 0.34, 0.48, 0.30], glint, 0.12)
	for e: float in [-1.0, 1.0]:
		var root := Vector3(e * 1.28, 0.10, 0.0)
		var tip := Vector3(e * 1.70, 0.12, 0.0)
		k.dark.tube([root + Vector3(0.0, 0.08, 0.06), tip], [0.085, 0.06], INK, 5)
		k.dark.tube([root + Vector3(0.0, -0.04, -0.06), tip + Vector3(0.0, -0.02, 0.0)], [0.085, 0.06], INK, 5)
		k.dark.tube([tip - Vector3(e * 0.05, 0.0, 0.0), tip + Vector3(e * 0.07, 0.0, 0.0)], [0.11, 0.07], INK, 6)
		k.sliver(root + Vector3(e * 0.08, 0.18, 0.06), tip + Vector3(-e * 0.06, 0.15, 0.0), 0.035, Vector3.UP, BONE)
	# The chain off the right spring, back to the stake.
	var links := Knife.curve([Vector3(1.70, 0.06, 0.0), Vector3(1.62, 0.06, -0.36), Vector3(1.34, 0.06, -0.62), Vector3(1.02, 0.06, -0.74)], 2)
	for i in links.size() - 1:
		var at: Vector3 = (links[i] + links[i + 1]) * 0.5
		var along: Vector3 = (links[i + 1] - links[i]).normalized()
		var across := Vector3.UP if i % 2 else along.cross(Vector3.UP).normalized()
		var ring := []
		for j in 9:
			var t := TAU * j / 8.0
			ring.append(at + along * cos(t) * 0.12 + across * sin(t) * 0.07)
		k.marks.tube(ring, Knife.taper(0.035, 0.035, 9), GREY, 4)
	var stake := Vector3(0.98, 0.0, -0.78)
	k.dark.tube([stake, stake + Vector3(0.0, 0.34, 0.0)], [0.08, 0.10], INK, 6)
	k.marks.gem(stake + Vector3(0.0, 0.36, 0.0), Vector3.UP, 0.08, BONE)


## A gin: the bar its jaws turn on, the pan, two half-rings of jaw `rx` by `rz` turned up by
## `shut`, set with `teeth` (their lengths) in bone, every third tipped in the enemy's ink
## from `glint` on (none below nought), the jaws `bar` thick.
static func _gin(k: Knife, rx: float, rz: float, shut: float, teeth: Array, glint: int, bar: float) -> void:
	k.dark.tube([Vector3(-rx - 0.05, 0.09, 0.0), Vector3(rx + 0.05, 0.09, 0.0)], [bar * 0.75, bar * 0.75], INK, 6)
	var pan := rx * 0.32
	k.dark.tube([Vector3(0.0, 0.02, 0.0), Vector3(0.0, 0.14, 0.0)], [pan, pan * 0.86], INK, 10)
	k.sliver(Vector3(-pan * 0.6, 0.16, -pan * 0.2), Vector3(pan * 0.4, 0.16, -pan * 0.6), 0.045, Vector3.UP, BONE)
	for s: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.RIGHT, -s * shut)
		var path := []
		for i in 13:
			var a := PI * i / 12.0
			path.append(turn * Vector3(cos(a) * rx, 0.0, sin(a) * rz * s) + Vector3.UP * 0.10)
		k.dark.tube(path, Knife.taper(bar, bar, 13), INK, 6)
		var lit := turn * Vector3.UP * (bar + 0.02)
		for j: int in [2, 6, 9]:
			k.sliver(path[j] + lit, path[j + 2] + lit, 0.035, turn * Vector3.UP, BONE)
		for i in teeth.size():
			var a := PI * (i + 1.0 + 0.1 * sin(i * 2.3)) / (teeth.size() + 1.0)
			var root := turn * Vector3(cos(a) * rx, 0.0, sin(a) * rz * s) + Vector3.UP * 0.10
			var up := turn * Vector3(-cos(a) * 0.35, 0.9, -sin(a) * 0.5 * s).normalized()
			var h: float = teeth[i]
			var tip := root + up * h
			k.pale.tube([root - up * 0.02, root + up * h * 0.5, tip], [bar * 0.8, bar * 0.62, 0.01], BONE, 4)
			if glint >= 0 and (i + glint) % 3 == 0:
				k.marks.tube([root + up * h * 0.40, tip + up * 0.03], [bar * 0.72, 0.016], TRIM, 4)


## The Catcher's bait (catcher.gd), on its 1.7 m mark: a small gin set open on the street, 1.2
## m across, and on its pan a heel of cheese stood to the page, bone holed in black, gnawed at its top, what the swarm comes to.
static func bait(k: Knife) -> void:
	_gin(k, 0.50, 0.42, 0.10, [0.13, 0.20, 0.16, 0.22, 0.15, 0.19, 0.13], -1, 0.07)
	var wedge := Transform3D(PAGE, Vector3(0.0, 0.16, 0.06))
	k.plate(k.pale, [Vector2(-0.44, -0.04), Vector2(0.46, -0.04), Vector2(0.40, 0.20), Vector2(0.10, 0.50), Vector2(-0.04, 0.42), Vector2(-0.16, 0.50), Vector2(-0.34, 0.30)], wedge, 0.30, BONE, INK)
	for c: Array in [[0.16, 0.10, 0.085], [-0.18, 0.14, 0.07], [0.04, 0.30, 0.055], [0.30, 0.04, 0.045]]:
		k.marks.gem(wedge * Vector3(c[0], c[1], 0.17), PAGE.z, c[2], INK)
	# Its rind and where it is gnawed.
	k.sliver(wedge * Vector3(-0.42, -0.01, 0.17), wedge * Vector3(0.44, -0.01, 0.17), 0.04, PAGE.z, INK)
	k.sliver(wedge * Vector3(-0.02, 0.40, 0.17), wedge * Vector3(-0.14, 0.46, 0.17), 0.035, PAGE.z, INK, wedge.basis.y * -0.04)


# ---------------------------------------------------------------- the Net-Caster

## The Net-Caster's net lying where it fell (throw_site.gd), 4.9 m across: black cords two ways
## in big diamonds, open between so that what it holds shows through, lit bone along their tops
## by turns; the rim rope bone, and nine weights in the enemy's ink round it, the edge of the
## danger, one gone; the knot at its middle where his hand rope was.
static func net_laid(k: Knife) -> void:
	_mesh(k, NET - 0.05, 0.0, 0.03, 0.46)


## The net in the air (barrage.gd, net_caster.gd): `open` 0 bunched in his throw with the
## weights hanging round its foot; then opening, the weights swung out on their cords; at 1
## spread 4.6 m across, billowing, the weights out at its rim to drop it. Its face to the page.
static func net_fly(k: Knife, open: float) -> void:
	if open > 0.0:
		_mesh(k, lerpf(1.25, 2.3, open), lerpf(0.75, 0.42, open), lerpf(0.42, 0.22, open), lerpf(0.34, 0.46, open))
		return
	# Bunched: a black bundle, its cords wound round it in bone, the weights hanging round its
	# foot on their cords, the hand rope out of its neck.
	var h := Knife.Hide.new([Vector3(0.0, -0.10, 0.0), Vector3(0.0, 0.25, 0.0), Vector3(0.04, 0.60, 0.0), Vector3(0.10, 0.86, 0.0)],
		[0.30, 0.46, 0.34, 0.08], 0.0, 2, func(u: float, a: float) -> float: return 1.0 + 0.16 * maxf(0.0, cos(a * 4.0 + u * 1.3)))
	k.skin(k.dark, h, 12, INK)
	for c: Array in [[0.4, -1.2, 1.4, 0.4], [0.6, 0.3, 1.8, 1.6], [0.3, 1.5, 1.5, 2.7]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), 0.045, BONE, 0.0, 0.04)
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		var hang := Vector3(cos(a) * 0.62, -0.42 - 0.08 * float(i % 3), sin(a) * 0.5)
		var from := h.at(0.3, a, 0.0)
		k.dark.tube([from, hang], [0.025, 0.025], INK, 4)
		k.marks.tube([hang + Vector3.UP * 0.09, hang, hang - Vector3.UP * 0.09], [0.07, 0.10, 0.07], TRIM, 6)
	k.dark.tube([h.middle(3.0), Vector3(0.36, 1.12, 0.0), Vector3(0.78, 1.04, 0.0)], [0.045, 0.04, 0.035], INK, 4)


## A cast-net `reach` out, bellied up `dome` in its middle and its rim let down `droop` at its
## leads, its cords `step` apart.
static func _mesh(k: Knife, reach: float, dome: float, droop: float, step: float) -> void:
	for fam: float in [0.785, -0.785]:
		var u := Vector2(cos(fam), sin(fam))
		var v := Vector2(-u.y, u.x)
		var o := -reach + step * 0.5
		var i := 0
		while o < reach - step * 0.4:
			var long := sqrt(maxf(0.0, reach * reach - o * o)) * 0.97
			if long > 0.2:
				var pts := []
				var widths := []
				for j in 7:
					var p := v * o + u * lerpf(-long, long, j / 6.0)
					pts.append(_on_mesh(p, reach, dome, droop))
					widths.append(0.07 if j % 6 else 0.03)
				k.strap(k.dark, pts, widths, 0.04, Vector3.UP, INK)
				if i % 3 == 1:
					k.sliver(pts[2] + Vector3.UP * 0.035, pts[4] + Vector3.UP * 0.035, 0.03, Vector3.UP, BONE)
			o += step
			i += 1
	var rim := []
	for s in 37:
		rim.append(_on_mesh(Vector2.from_angle(TAU * s / 36.0) * reach * 0.985, reach, dome, droop) + Vector3.UP * 0.03)
	k.pale.tube(rim, Knife.taper(0.06, 0.06, rim.size()), BONE, 5)
	for i in 9:
		if i == 6:
			continue
		var a := TAU * i / 9.0
		var at := _on_mesh(Vector2.from_angle(a) * reach, reach, dome, droop) + Vector3.UP * 0.03
		var along := Vector3(-sin(a), 0.0, cos(a))
		k.marks.tube([at - along * 0.16, at, at + along * 0.16], [0.08, 0.12, 0.08], TRIM, 6)
	var knot := _on_mesh(Vector2.ZERO, reach, dome, droop)
	k.dark.tube([knot, knot + Vector3(0.03, 0.16, 0.0)], [0.14, 0.06], INK, 6)


## A point of the net by where it lies across (x, z): the rim pulled out and let down at each
## of the nine leads, the middle bellied.
static func _on_mesh(p: Vector2, reach: float, dome: float, droop: float) -> Vector3:
	var f := minf(1.0, p.length() / reach)
	var a := p.angle()
	var lead := 0.5 + 0.5 * cos(a * 9.0)
	var out := p * (1.0 + 0.05 * lead * f * f)
	return Vector3(out.x, 0.07 + dome * (1.0 - f * f) - droop * f * f * (0.55 + 0.45 * lead), out.y)


# ---------------------------------------------------------------- the Quarantine Master

## The Quarantine Master's chain run along the street between two of his posts (quarantine_
## master.gd fence), 3 m along +z from the post at 0: links as long as a forearm lying flat and
## standing by turns, black, lit along their tops, snaking a little, a band 0.84 m wide; it is
## stretched to the posts' spacing.
static func chain_ground(k: Knife) -> void:
	var path := []
	for i in 6:
		var z := lerpf(0.0, SPAN, i / 5.0)
		path.append(Vector3(0.14 * sin(z * 1.9 + 0.5), 0.0, z))
	_links(k, path, 0)


## The chain's loose end past the last post of a row, out 1.4 m along +z: two links run on and
## a heap of three, the padlock lying sprung off it: the row is open there.
static func chain_loose(k: Knife) -> void:
	_links(k, [Vector3(0.0, 0.0, 0.0), Vector3(0.10, 0.0, 0.55), Vector3(0.02, 0.0, 1.05)], 0)
	for c: Array in [[Vector3(0.30, 0.10, 1.30), 0.6, true], [Vector3(-0.18, 0.16, 1.36), 2.1, false], [Vector3(0.08, 0.26, 1.18), 1.2, true]]:
		var along := Vector3(cos(float(c[1])), 0.0, sin(float(c[1])))
		_link(k, c[0], along, Vector3.UP if c[2] else along.cross(Vector3.UP).normalized())
	var lock := Vector3(-0.42, 0.10, 0.80)
	k.plate(k.marks, [Vector2(-0.23, -0.20), Vector2(0.21, -0.22), Vector2(0.26, 0.01), Vector2(0.21, 0.17), Vector2(-0.20, 0.18), Vector2(-0.26, 0.03)], Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), lock), 0.12, TRIM)
	k.marks.tube([lock + Vector3(-0.12, 0.04, -0.16), lock + Vector3(-0.16, 0.10, -0.36), lock + Vector3(0.0, 0.14, -0.46), lock + Vector3(0.14, 0.16, -0.36)], [0.045, 0.05, 0.05, 0.045], GREY, 4)
	k.sliver(lock + Vector3(0.0, 0.08, -0.06), lock + Vector3(0.0, 0.08, 0.12), 0.05, Vector3.UP, INK)


## The chain fallen slack when a post is bitten down (quarantine_master.gd), 3 m along +z:
## its links all lying, kinked, one across another.
static func chain_fallen(k: Knife) -> void:
	var path := []
	for i in 6:
		var z := lerpf(0.1, SPAN - 0.2, i / 5.0)
		path.append(Vector3(0.36 * sin(z * 2.7 + 0.9) + 0.12 * sin(z * 5.3), 0.0, z + 0.12 * sin(z * 4.1)))
	_links(k, path, 1)


## Heavy links along `path`, a link between each two points; `fallen` lays them all flat.
static func _links(k: Knife, path: Array, fallen: int) -> void:
	for i in path.size() - 1:
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		var along := (b - a).normalized()
		var flat := along.cross(Vector3.UP).normalized()
		var standing := i % 2 == 1 and fallen == 0
		_link(k, (a + b) * 0.5, along, Vector3.UP if standing else flat)


## One link 0.95 long and 0.56 across, its bar 0.17 thick, black, lit along its top: lying
## (`across` flat) or standing on its edge (`across` up).
static func _link(k: Knife, at: Vector3, along: Vector3, across: Vector3) -> void:
	var standing := across.y > 0.5
	var ring := []
	for j in 13:
		var t := TAU * j / 12.0
		ring.append(at + Vector3.UP * (0.30 if standing else 0.09) + along * signf(cos(t)) * pow(absf(cos(t)), 0.6) * 0.47 + across * signf(sin(t)) * pow(absf(sin(t)), 0.8) * 0.28)
	k.dark.tube(ring, Knife.taper(0.085, 0.085, 13), INK, 6)
	var top := at + (Vector3.UP * 0.60 if standing else Vector3.UP * 0.19 - across * 0.28)
	k.sliver(top - along * 0.26, top + along * 0.20, 0.035, Vector3.UP, BONE)
