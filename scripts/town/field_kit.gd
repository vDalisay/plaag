## The Countryside's hedges, walls, fields and farm gear (field_chunk.gd), cut
## in code on the Harbour's page (harbour_kit.gd): one vertex-coloured ink
## material, real geometry, the page drawing every edge.
##
## A hedgerow is the black of the land: a lumpy mass, its twigs breaking its top,
## the light lifted out of the shoulder the sun finds in broken lengths, and
## where it was laid last winter its stems slant in families under the binders.
## A dry-stone wall is black with its coping a row of bone slabs on edge and a
## few stones of its top courses catching the sun; hurdles are black wattle with
## the withies' light broken between the sails. Ploughland is one black shape with
## its ridges lifted out of it in long slivers; stubble is the paper with a few
## rows of short cut stalks; corn still standing is a pale band, black at its
## foot, its ears a ragged edge. Straw is black with the sun on it cut in bone.
## Nothing is shaded smooth (pits_kit.gd lit()).
##
## Lengths are metres in a street's own frame: x along the row, z across it,
## +z toward the road, y up from the ground. `cam` is the z sign of the frame
## that looks at the camera.
extends RefCounted

const HK := preload("res://scripts/town/harbour_kit.gd")
const PK := preload("res://scripts/town/pits_kit.gd")

const BONE := HK.BONE
const STONE := HK.STONE
const PLANK := HK.PLANK
const GREY := HK.GREY
const TAR := HK.TAR
const BLACK := HK.BLACK
const EARTH := PK.EARTH
const SHROUD := PK.SHROUD

## A hedge's cross-section: (share of its width out from the middle, share of its height).
const HEDGE_PROFILE: Array[Vector2] = [Vector2(-0.46, 0.0), Vector2(-0.5, 0.48), Vector2(-0.36, 0.85), Vector2(0.0, 1.0),
		Vector2(0.36, 0.85), Vector2(0.5, 0.48), Vector2(0.46, 0.0)]


static func material() -> ShaderMaterial:
	return HK.material()


static func lit(cam: float) -> Vector3:
	return PK.lit(cam)


static func _v3(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## A sliver lying flat on the ground from a to b, `w` across at its fattest,
## tapering to nothing at both ends (`taper` of its length each end).
static func sliver(cut: HK.Cut, a: Vector2, b: Vector2, w: float, y: float, colour: Color, light: Vector3, taper := 0.3, steps := 4) -> void:
	var along := b - a
	var length := along.length()
	if length < 0.02:
		return
	var side := Vector2(-along.y, along.x) / length
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	for i in steps + 1:
		var t := float(i) / steps
		var f := minf(1.0, minf(t, 1.0 - t) / maxf(taper, 0.01))
		var half := w * 0.5 * sqrt(maxf(f, 0.0))
		var c := a + along * t
		var l := _v3(c + side * half, y)
		var r := _v3(c - side * half, y)
		if i > 0:
			if light == Vector3.ZERO:
				cut.quad(prev_l, l, r, prev_r, Vector3.UP, colour)
			else:
				PK.lit_quad(cut, prev_l, l, r, prev_r, Vector3.UP, light, colour)
		prev_l = l
		prev_r = r


## A row of cuts along a to b: dashes `min_len` to `max_len` long, `fill` of the
## way inked, each tapering at its ends; the row wanders `wave` across.
static func dashes(cut: HK.Cut, a: Vector2, b: Vector2, w: float, fill: float, min_len: float, max_len: float, colour: Color,
		light: Vector3, rng: RandomNumberGenerator, wave := 0.0, y := 0.012) -> void:
	var length := a.distance_to(b)
	var along := (b - a) / length
	var side := Vector2(-along.y, along.x)
	var phase := rng.randf() * TAU
	var s := rng.randf_range(0.0, max_len)
	while s < length - min_len:
		var l := minf(rng.randf_range(min_len, max_len), length - s)
		if rng.randf() < fill:
			var o0 := wave * sin(s * 0.7 + phase)
			var o1 := wave * sin((s + l) * 0.7 + phase)
			sliver(cut, a + along * s + side * o0, a + along * (s + l) + side * o1, w * rng.randf_range(0.85, 1.15), y, colour, light, 0.28, 3)
		s += l + rng.randf_range(0.18, 0.7) / maxf(fill, 0.2)


# ---------------------------------------------------------------- hedges
## A hedgerow along a to b on the ground, `h` high and `w` thick: a lumpy black
## mass, its middle wandering a hand either side of the line, twigs breaking its
## top. An end left `flat` stands square (a street's edge, where the next street's
## hedge goes on); any other end rounds down to the ground. The light: broken
## bone lengths along the top shoulder the sun finds, fattest where the hedge
## swells. `laid` cuts one length of it laid last winter: lower and leaner, its
## stems slanting in families on the sun's side, the stakes up through it and
## the binders twisted along its top. `bank` raises it on an earth bank.
static func hedge(cut: HK.Cut, a: Vector2, b: Vector2, cam: float, rng: RandomNumberGenerator, flat_a: bool, flat_b: bool,
		h := 1.85, w := 1.35, laid := false, bank := 0.0) -> void:
	var length := a.distance_to(b)
	if length < 0.4:
		return
	var t := (b - a) / length
	var light := lit(cam)
	var sun := Vector2(light.x, light.z).normalized()
	var nrm := Vector2(-t.y, t.x)
	if nrm.dot(sun) < 0.0:
		nrm = -nrm       # +nrm is the side the sun finds
	var n := maxi(2, ceili(length / 0.42))
	var ph := [rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU]
	var lay0 := INF
	var lay1 := -INF
	if laid and length > 6.5:
		var span := rng.randf_range(3.4, minf(6.5, length - 3.0))
		lay0 = rng.randf_range(1.4, length - 1.4 - span)
		lay1 = lay0 + span
	if bank > 0.0:
		_bank(cut, a, b, w * 1.55, bank, flat_a, flat_b, cam, rng)
	var rows: Array = []
	var mids: Array[Vector3] = []
	var hs: Array[float] = []
	var ss: Array[float] = []
	var lays: Array[float] = []
	for i in n + 1:
		var s := length * float(i) / n
		var win := 1.0
		if flat_a:
			win *= smoothstep(0.0, 1.8, s)
		if flat_b:
			win *= smoothstep(0.0, 1.8, length - s)
		var lump := 0.12 * sin(TAU * s / 2.7 + ph[0]) + 0.08 * sin(TAU * s / 1.2 + ph[1]) + rng.randf_range(-0.035, 0.035)
		var hh := h * (1.0 + win * lump)
		var ww := w * (1.0 + win * (0.08 * sin(TAU * s / 3.3 + ph[2]) + rng.randf_range(-0.03, 0.03)))
		var lay := smoothstep(lay0 - 0.7, lay0, s) * (1.0 - smoothstep(lay1, lay1 + 0.7, s))
		hh = lerpf(hh, h * 0.66, lay)
		ww = lerpf(ww, w * 0.7, lay)
		var e := minf(1.0 if flat_a else smoothstep(0.0, 1.0, s), 1.0 if flat_b else smoothstep(0.0, 1.0, length - s))
		hh *= lerpf(0.42, 1.0, e)
		ww *= lerpf(0.5, 1.0, e)
		var c := a + t * s + nrm * (0.13 * win * sin(TAU * s / 3.9 + ph[3]))
		var row: Array[Vector3] = []
		for k in HEDGE_PROFILE.size():
			var q: Vector2 = HEDGE_PROFILE[k]
			var y := q.y
			var o := q.x
			if k in [2, 3, 4]:
				y += rng.randf_range(-0.05, 0.04) * (1.0 - lay)
				o += rng.randf_range(-0.05, 0.05)
			row.append(_v3(c + nrm * o * ww, bank + y * hh))
		rows.append(row)
		mids.append(_v3(c, bank + hh * 0.45))
		hs.append(hh)
		ss.append(s)
		lays.append(lay)
	# The mass.
	for i in n:
		var r0: Array[Vector3] = rows[i]
		var r1: Array[Vector3] = rows[i + 1]
		var m := (mids[i] + mids[i + 1]) * 0.5
		for k in HEDGE_PROFILE.size() - 1:
			var f := (r0[k] + r0[k + 1] + r1[k] + r1[k + 1]) * 0.25
			cut.quad(r0[k], r0[k + 1], r1[k + 1], r1[k], f - m, TAR)
	for end: int in [0, n]:
		var row: Array[Vector3] = rows[end]
		var out := -t if end == 0 else t
		var flat := flat_a if end == 0 else flat_b
		var tip := mids[end] + (_v3(out, 0.0) * (0.0 if flat else 0.35)) + Vector3.DOWN * hs[end] * 0.1
		for k in HEDGE_PROFILE.size() - 1:
			cut.tri(row[k], row[k + 1], tip, _v3(out, 0.0) * (1.0 if flat else 0.6) + Vector3.UP * 0.3, TAR)
		cut.tri(row[HEDGE_PROFILE.size() - 1], row[0], tip, _v3(out, 0.0), TAR)
	# The light along the top shoulder the sun finds, in broken lengths.
	var mean := 0.0
	for hh in hs:
		mean += hh
	mean /= hs.size()
	var i0 := rng.randi_range(0, 2)
	while i0 < n - 2:
		var run := mini(rng.randi_range(3, 8), n - i0)
		var prev_o := Vector3.ZERO
		var prev_i := Vector3.ZERO
		for j in run + 1:
			var i := i0 + j
			var row: Array[Vector3] = rows[i]
			var tt := float(j) / run
			var swell := clampf(0.55 + (hs[i] - mean) / maxf(mean, 0.1) * 3.0, 0.25, 1.0)
			var reach := 0.72 * swell * pow(sin(PI * tt), 0.6) * rng.randf_range(0.85, 1.1) * (1.0 - 0.6 * lays[i])
			var o := row[4].lerp(row[3], 0.04) + Vector3.UP * 0.02
			var inn := row[4].lerp(row[3], 0.04 + reach) + Vector3.UP * 0.02
			if j > 0:
				PK.lit_quad(cut, prev_o, o, inn, prev_i, Vector3.UP, light, BONE)
			prev_o = o
			prev_i = inn
		i0 += run + rng.randi_range(1, 4)
	# Twigs breaking the top.
	var s_t := rng.randf_range(0.3, 1.0)
	while s_t < length - 0.3:
		var i := clampi(roundi(s_t / length * n), 0, n)
		var crown: Vector3 = rows[i][3]
		var lean := t * rng.randf_range(-0.22, 0.22) + nrm * rng.randf_range(-0.12, 0.12)
		var tip := crown + Vector3.UP * rng.randf_range(0.26, 0.5) * (1.0 - 0.7 * lays[i]) + _v3(lean, 0.0)
		var bw := rng.randf_range(0.09, 0.13)
		cut.tri(crown - _v3(t, 0.0) * bw - Vector3.UP * 0.06, crown + _v3(t, 0.0) * bw - Vector3.UP * 0.06, tip, Vector3(0.0, 0.35, cam), TAR)
		s_t += rng.randf_range(0.7, 1.5)
	if lay1 > lay0:
		_laid(cut, rows, ss, lays, t, nrm, cam, light, rng)


## The laid length of a hedge: stakes up through it, the binders twisted along
## its top in bone, and on the sun's side the stems slanting in families.
static func _laid(cut: HK.Cut, rows: Array, ss: Array[float], lays: Array[float], t: Vector2, nrm: Vector2, cam: float, light: Vector3,
		rng: RandomNumberGenerator) -> void:
	var n := rows.size() - 1
	var first := -1
	var last := -1
	for i in n + 1:
		if lays[i] > 0.92:
			if first < 0:
				first = i
			last = i
	if first < 0 or last - first < 4:
		return
	var t3 := _v3(t, 0.0)
	# Stakes and binders.
	var i := first
	while i <= last:
		var row: Array[Vector3] = rows[i]
		var top: Vector3 = row[3]
		var base := Vector3(top.x, 0.0, top.z)
		cut.beam(base, top + Vector3.UP * 0.2, 0.07, 0.07, TAR, BONE)
		i += 2
	for j in range(first, last):
		var a: Vector3 = rows[j][3] + Vector3.UP * 0.07
		var b: Vector3 = rows[j + 1][3] + Vector3.UP * 0.07
		var side := _v3(nrm, 0.0) * 0.09 * (1.0 if j % 2 == 0 else -1.0)
		PK.lit_quad(cut, a + side, b - side, b - side + t3 * 0.0 + Vector3.UP * 0.02 - side * 0.2, a + side * 0.6 + Vector3.UP * 0.02, Vector3.UP, light, BONE)
	# The stems, in families, slanting all one way along the sun's flank.
	var k := first + rng.randi_range(0, 1)
	while k < last - 3:
		var count := rng.randi_range(3, 4)
		for c in count:
			var at := k + c
			if at + 3 > last:
				break
			var lo: Array[Vector3] = rows[at]
			var hi: Array[Vector3] = rows[at + 3]
			var p0: Vector3 = lo[6].lerp(lo[5], 0.35)
			var p1: Vector3 = hi[5].lerp(hi[4], 0.7)
			var out := _v3(nrm, 0.0) * 0.03
			var wv := t3 * 0.075
			PK.lit_quad(cut, p0 - wv + out, p0 + wv + out, p1 + out + Vector3.UP * 0.02, p1 - wv * 0.4 + out, _v3(nrm, 0.25), light, BONE)
		k += count + rng.randi_range(3, 5)


## The bank of earth a hedge stands on: black, the light along its foot toward the sun.
static func _bank(cut: HK.Cut, a: Vector2, b: Vector2, w: float, h: float, flat_a: bool, flat_b: bool, cam: float, rng: RandomNumberGenerator) -> void:
	var length := a.distance_to(b)
	var t := (b - a) / length
	var nrm := Vector2(-t.y, t.x)
	var light := lit(cam)
	var sun := Vector2(light.x, light.z).normalized()
	if nrm.dot(sun) < 0.0:
		nrm = -nrm
	var outline := PackedVector2Array()
	var ea := 0.0 if flat_a else 0.6
	var eb := 0.0 if flat_b else 0.6
	outline.append(a - t * ea * 0.3 + nrm * w * 0.5 * (1.0 if flat_a else 0.6))
	outline.append(b + t * eb * 0.3 + nrm * w * 0.5 * (1.0 if flat_b else 0.6))
	outline.append(b + t * eb * 0.3 - nrm * w * 0.5 * (1.0 if flat_b else 0.6))
	outline.append(a - t * ea * 0.3 - nrm * w * 0.5 * (1.0 if flat_a else 0.6))
	cut.prism(outline, 0.0, h, w * 0.22, EARTH, TAR)
	var s := rng.randf_range(0.2, 0.8)
	while s < length - 0.6:
		var l := minf(rng.randf_range(0.8, 2.2), length - s)
		var p0 := a + t * s + nrm * w * 0.47
		var p1 := a + t * (s + l) + nrm * w * 0.47
		sliver(cut, p0, p1, 0.16, h * 0.35, BONE, light, 0.3, 4)
		s += l + rng.randf_range(0.5, 1.6)


# ---------------------------------------------------------------- walls
## A dry-stone wall along x (or z when `along_z`) from s0 to s1 at `at`: a black
## body battered in to its top, the coping stones stood on edge in bone, the
## taller every third or fourth, a few stones of the top courses on the sun's
## side catching the light, a through-stone's end here and there.
static func wall(cut: HK.Cut, s0: float, s1: float, at: float, along_z: bool, cam: float, rng: RandomNumberGenerator) -> void:
	var light := lit(cam)
	var p := func(s: float, o: float) -> Vector2:
		return Vector2(at + o, s) if along_z else Vector2(s, at + o)
	var hb := 0.38
	var ht := 0.25
	var top := 1.0
	var outline := PackedVector2Array([p.call(s0, -hb), p.call(s1, -hb), p.call(s1, hb), p.call(s0, hb)])
	cut.prism(outline, 0.0, top, hb - ht, TAR, TAR)
	# The coping: slabs on edge across the top.
	var s := s0 + 0.05
	var k := 0
	while s < s1 - 0.1:
		var th := rng.randf_range(0.11, 0.16)
		var cock := k % rng.randi_range(3, 4) == 0
		var hh := rng.randf_range(0.3, 0.38) if cock else rng.randf_range(0.17, 0.24)
		var lean := rng.randf_range(-0.03, 0.03)
		var a: Vector2 = p.call(s, -ht * 1.05)
		var b: Vector2 = p.call(minf(s + th, s1), ht * 1.05)
		var lo := Vector2(minf(a.x, b.x), minf(a.y, b.y))
		var hi := Vector2(maxf(a.x, b.x), maxf(a.y, b.y))
		cut.block(lo.x + lean, hi.x + lean, lo.y, hi.y, top, top + hh, BONE, TAR, 0.015)
		s += th + rng.randf_range(0.035, 0.07)
		k += 1
	# The sun's face: which side of the wall faces it.
	var face := 1.0
	var sun := Vector2(light.x, light.z)
	var o_dir: Vector2 = (p.call(0.0, 1.0) as Vector2) - (p.call(0.0, 0.0) as Vector2)
	if o_dir.dot(sun) < 0.0:
		face = -1.0
	for course: Array in [[0.74, 0.22, 0.7], [0.5, 0.2, 0.42], [0.25, 0.2, 0.15]]:
		var y0: float = course[0]
		var hh: float = course[1]
		var chance: float = course[2]
		var x := s0 + rng.randf_range(0.0, 0.6)
		while x < s1 - 0.4:
			var l := rng.randf_range(0.28, 0.55)
			if rng.randf() < chance and x + l < s1 - 0.05:
				var o := face * (hb - (hb - ht) * (y0 + hh * 0.5) / top + 0.012)
				var y1 := y0 + hh * rng.randf_range(0.8, 1.0)
				var j := rng.randf_range(-0.03, 0.03)
				var c0: Vector2 = p.call(x, o)
				var c1: Vector2 = p.call(x + l, o)
				var out := Vector3(o_dir.x, 0.0, o_dir.y) * face
				PK.lit_quad(cut, _v3(c0, y0 + j), _v3(c1, y0 - j), _v3(c1, y1), _v3(c0, y1 - 0.02), out, light, BONE)
			x += l + rng.randf_range(0.06, 0.4)
	# Through-stones.
	var x2 := s0 + rng.randf_range(0.8, 2.5)
	while x2 < s1 - 0.6:
		var c: Vector2 = p.call(x2, face * (hb + 0.06))
		var c_in: Vector2 = p.call(x2, face * (hb - 0.2))
		var lo := Vector2(minf(c.x, c_in.x), minf(c.y, c_in.y))
		var hi := Vector2(maxf(c.x, c_in.x), maxf(c.y, c_in.y))
		if along_z:
			cut.block(lo.x, hi.x, x2 - 0.13, x2 + 0.13, 0.42, 0.56, BONE, TAR)
		else:
			cut.block(x2 - 0.13, x2 + 0.13, lo.y, hi.y, 0.42, 0.56, BONE, TAR)
		x2 += rng.randf_range(2.5, 4.5)


# ---------------------------------------------------------------- hurdles
## Hurdles along x (or z) from s0 to s1 at `at`: wattle panels on stakes, each
## black, the withies' light broken between the sails in three rows and a
## twisted rod along the top, the sails' sharpened ends standing proud.
static func hurdles(cut: HK.Cut, s0: float, s1: float, at: float, along_z: bool, cam: float, rng: RandomNumberGenerator) -> void:
	var light := lit(cam)
	var p := func(s: float, o: float, y: float) -> Vector3:
		return Vector3(at + o, y, s) if along_z else Vector3(s, y, at + o)
	var sun := Vector2(light.x, light.z)
	var face := 1.0
	var od: Vector3 = (p.call(0.0, 1.0, 0.0) as Vector3) - (p.call(0.0, 0.0, 0.0) as Vector3)
	if Vector2(od.x, od.z).dot(sun) < 0.0:
		face = -1.0
	var out := od * face
	var panels := maxi(1, roundi((s1 - s0) / 1.85))
	var pl := (s1 - s0) / panels
	for k in panels:
		var a := s0 + k * pl
		var b := a + pl
		var tilt := rng.randf_range(-0.04, 0.04)
		var h := 1.05 + rng.randf_range(-0.04, 0.04)
		# The panel, thin and black.
		var q0: Vector3 = p.call(a + 0.04, -0.035, 0.05)
		var q1: Vector3 = p.call(b - 0.04, 0.035, h + tilt)
		var lo := Vector3(minf(q0.x, q1.x), 0.05, minf(q0.z, q1.z))
		var hi := Vector3(maxf(q0.x, q1.x), h, maxf(q0.z, q1.z))
		cut.block(lo.x, hi.x, lo.z, hi.z, 0.05, h, TAR, TAR)
		# The sails' tips.
		var sails := 7
		for j in sails:
			var s := lerpf(a + 0.12, b - 0.12, float(j) / (sails - 1))
			var base: Vector3 = p.call(s, 0.0, h - 0.02)
			cut.tri(base - (p.call(0.05, 0.0, 0.0) as Vector3) + (p.call(0.0, 0.0, 0.0) as Vector3), base + (p.call(0.05, 0.0, 0.0) as Vector3) - (p.call(0.0, 0.0, 0.0) as Vector3),
					base + Vector3.UP * rng.randf_range(0.1, 0.17), out + Vector3.UP * 0.2, TAR)
		# The withies' light between the sails, row by row, every other gap.
		for r in 3:
			var y := 0.24 + r * 0.29
			for j in sails - 1:
				if (j + r) % 2 == 1 or rng.randf() < 0.15:
					continue
				var s_a := lerpf(a + 0.12, b - 0.12, float(j) / (sails - 1)) + 0.03
				var s_b := lerpf(a + 0.12, b - 0.12, float(j + 1) / (sails - 1)) - 0.03
				var o := face * 0.045
				var w0 := rng.randf_range(0.11, 0.15)
				PK.lit_quad(cut, p.call(s_a, o, y), p.call(s_b, o, y + rng.randf_range(-0.02, 0.02)), p.call(s_b, o, y + w0 * 0.6), p.call(s_a, o, y + w0), out, light, BONE)
		# The rod along the top.
		var rod_a: Vector3 = p.call(a + 0.06, face * 0.045, h - 0.1)
		var rod_b: Vector3 = p.call(b - 0.06, face * 0.045, h - 0.1)
		PK.lit_quad(cut, rod_a, rod_b, rod_b + Vector3.UP * 0.1, rod_a + Vector3.UP * 0.13, out, light, BONE)
		# The stake at the panel's end, a little taller, tied.
		var st: Vector3 = p.call(a, face * -0.08, 0.0)
		cut.beam(st - Vector3.UP * 0.15, st + Vector3.UP * (h + 0.22), 0.08, 0.08, TAR, BONE)
	var last: Vector3 = p.call(s1, face * -0.08, 0.0)
	cut.beam(last - Vector3.UP * 0.15, last + Vector3.UP * 1.27, 0.08, 0.08, TAR, BONE)


# ---------------------------------------------------------------- gates
## A field gate in a gap from `hinge` along `across` (unit, along the hedge into
## the gap) `width` wide: the hanging post and the shutting post black, the
## leaf of five bone rails on its black heel and head with its brace, swung
## `swing` radians open into the field toward `into`.
static func gate(cut: HK.Cut, hinge: Vector2, across: Vector2, width: float, into: Vector2, swing: float, cam: float, rng: RandomNumberGenerator) -> void:
	var shut := hinge + across * width
	cut.beam(_v3(hinge, -0.3), _v3(hinge, 1.55), 0.24, 0.24, TAR, BONE)
	cut.beam(_v3(shut, -0.3), _v3(shut, 1.38), 0.2, 0.2, TAR, BONE)
	# The leaf, swung open.
	var way := 1.0 if Vector2(-across.y, across.x).dot(into) > 0.0 else -1.0
	var dir := across.rotated(swing * way)
	var leaf := width - 0.55
	var heel := hinge + across * 0.18 + dir * 0.0
	var head := heel + dir * leaf
	cut.beam(_v3(heel, 0.18), _v3(heel, 1.28), 0.11, 0.11, TAR)
	cut.beam(_v3(head, 0.18), _v3(head, 1.22), 0.1, 0.1, TAR)
	var droop := rng.randf_range(0.0, 0.05)
	for k in 5:
		var y := 0.3 + k * 0.23
		var w := 0.09 if k < 4 else 0.13
		cut.beam(_v3(heel, y), _v3(head, y - droop), 0.07, w, PLANK, TAR)
	cut.beam(_v3(heel, 0.3), _v3(heel.lerp(head, 0.55), 1.22 - droop * 0.5), 0.08, 0.08, TAR)
	var mid := heel.lerp(head, 0.55)
	cut.beam(_v3(mid, 0.26), _v3(mid, 1.26), 0.08, 0.08, TAR)


# ---------------------------------------------------------------- the harvest
## A stook: sheaves stood in two rows leaning together along a ridge (x along the
## ridge, turned `yaw`). Each sheaf is black; on the sun's side its straw is a bone
## sliver below the band and its ears a ragged bone tuft above it, the band
## between left black.
static func stook(cut: HK.Cut, at: Vector2, yaw: float, pairs: int, cam: float, rng: RandomNumberGenerator) -> void:
	var turn := Transform2D(yaw, at)
	var light := lit(cam)
	for k in pairs:
		var x := (float(k) - (pairs - 1) * 0.5) * 0.4
		for side: float in [-1.0, 1.0]:
			var foot := PK._p(turn, x + rng.randf_range(-0.06, 0.06), 0.0, side * rng.randf_range(0.36, 0.44))
			var top := PK._p(turn, x * 0.82 + rng.randf_range(-0.04, 0.04), 1.08 + rng.randf_range(-0.07, 0.07), side * 0.06)
			sheaf(cut, foot, top, light, rng)
	# The end sheaves, leaning in.
	for end: float in [-1.0, 1.0]:
		var foot := PK._p(turn, end * ((pairs - 1) * 0.2 + 0.42), 0.0, rng.randf_range(-0.08, 0.08))
		var top := PK._p(turn, end * ((pairs - 1) * 0.2 - 0.05), 1.0, 0.0)
		sheaf(cut, foot, top, light, rng)


## One sheaf from its butt at `foot` to its ears' top: black, splayed at the butt,
## bound at the waist, the ears flaring; the sun's side lit as stook() tells.
static func sheaf(cut: HK.Cut, foot: Vector3, top: Vector3, light: Vector3, rng: RandomNumberGenerator) -> void:
	var axis := top - foot
	var length := axis.length()
	var up := axis / length
	var sun := Vector3(light.x, 0.0, light.z)
	var d := (sun - up * sun.dot(up)).normalized()   # round the sheaf toward the sun
	var e := up.cross(d).normalized()
	var levels: Array[Vector2] = [Vector2(0.0, 0.18), Vector2(0.44, 0.11), Vector2(0.5, 0.1), Vector2(0.56, 0.11), Vector2(0.86, 0.2), Vector2(1.0, 0.12)]
	var sides := 5
	var rings: Array = []
	for lv in levels:
		var ring: Array[Vector3] = []
		for j in sides:
			var a := TAU * float(j) / sides + 0.3
			ring.append(foot + axis * lv.x + (d * cos(a) + e * sin(a)) * lv.y * rng.randf_range(0.9, 1.1))
		rings.append(ring)
	for i in levels.size() - 1:
		var r0: Array[Vector3] = rings[i]
		var r1: Array[Vector3] = rings[i + 1]
		var c := foot + axis * (levels[i].x + levels[i + 1].x) * 0.5
		for j in sides:
			var j1 := (j + 1) % sides
			cut.quad(r0[j], r0[j1], r1[j1], r1[j], (r0[j] + r1[j1]) * 0.5 - c, TAR)
	var crown: Array[Vector3] = rings[levels.size() - 1]
	for j in sides:
		cut.tri(crown[j], crown[(j + 1) % sides], top + up * 0.02, Vector3.UP, TAR)
	# Ragged ears: spikes off the crown.
	for j in 3:
		var a := rng.randf_range(0.0, TAU)
		var base := foot + axis * 0.94 + (d * cos(a) + e * sin(a)) * 0.13
		cut.tri(base - e * 0.05, base + e * 0.05, base + up * rng.randf_range(0.12, 0.2) + (d * cos(a) + e * sin(a)) * 0.08, d + Vector3.UP * 0.4, TAR)
	if d.dot(sun) < 0.2:
		return
	# The straw's light below the band, the ears' above it.
	var face := 1.03
	for run: Vector2 in [Vector2(0.06, 0.4), Vector2(0.6, 0.97)]:
		var prev_l := Vector3.ZERO
		var prev_r := Vector3.ZERO
		var steps := 4
		for s in steps + 1:
			var f := float(s) / steps
			var v := lerpf(run.x, run.y, f)
			var r := _radius_at(levels, v) * face
			var half := r * 0.55 * sqrt(sin(PI * clampf(f, 0.0, 1.0))) + 0.004
			var c := foot + axis * v + d * r
			if run.x > 0.5 and s == steps:
				half *= 2.0   # the ears end ragged, not in a point
			var l := c + e * half
			var rr := c - e * half
			if s > 0:
				PK.lit_quad(cut, prev_l, l, rr, prev_r, d, light, BONE)
			prev_l = l
			prev_r = rr


static func _radius_at(levels: Array[Vector2], v: float) -> float:
	for i in levels.size() - 1:
		if v <= levels[i + 1].x:
			return lerpf(levels[i].y, levels[i + 1].y, (v - levels[i].x) / maxf(levels[i + 1].x - levels[i].x, 0.001))
	return levels.back().y


## Corn not yet reaped over `r`: a pale band a metre high, its ears bone, its
## faces black; the edge the reapers stopped at (toward `edge`, a unit along z
## or x) ragged with ears, and a few cut swathes lying before it.
static func standing_corn(cut: HK.Cut, r: Rect2, edge: Vector2, cam: float, rng: RandomNumberGenerator) -> void:
	var light := lit(cam)
	var h := 1.05
	var outline := PackedVector2Array()
	# Round the rect, the reaped edge in teeth.
	var corners := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[(i + 1) % 4]
		var mid := (a + b) * 0.5
		var out := (mid - r.get_center()).normalized()
		var ragged := absf(Vector2(roundf(out.x), roundf(out.y)).dot(edge)) > 0.9 and Vector2(roundf(out.x), roundf(out.y)).dot(edge) > 0.0
		var length := a.distance_to(b)
		var step := 0.28 if ragged else 0.9
		var n := maxi(1, roundi(length / step))
		var o := Vector2(roundf(out.x), roundf(out.y))
		for k in n:
			var q := a.lerp(b, float(k) / n)
			if ragged:
				q += o * (rng.randf_range(0.12, 0.3) if k % 2 == 1 else rng.randf_range(-0.05, 0.05))
			else:
				q += o * rng.randf_range(-0.12, 0.1)
			outline.append(q)
	cut.prism(outline, 0.0, h, 0.06, BONE, TAR)
	# The ears catch the light: a few bone tongues standing proud along the reaped edge's top.
	var along := Vector2(-edge.y, edge.x)
	var e0: Vector2 = r.get_center() + edge * (absf(edge.x) * r.size.x + absf(edge.y) * r.size.y) * 0.5
	var span := absf(along.x) * r.size.x + absf(along.y) * r.size.y
	var s := -span * 0.5 + rng.randf_range(0.1, 0.4)
	while s < span * 0.5 - 0.2:
		var base := e0 + along * s
		var tip := _v3(base + edge * rng.randf_range(0.05, 0.15) + along * rng.randf_range(-0.08, 0.08), h + rng.randf_range(0.14, 0.26))
		PK.lit_tri(cut, _v3(base - along * 0.07, h - 0.02), _v3(base + along * 0.07, h - 0.02), tip, _v3(edge, 0.3), light, BONE)
		s += rng.randf_range(0.22, 0.5)
	# Swathes lying cut before the edge.
	for k in rng.randi_range(3, 5):
		var at := e0 + along * rng.randf_range(-span * 0.45, span * 0.45) + edge * rng.randf_range(0.6, 1.6)
		var d := (edge * rng.randf_range(-0.3, 0.3) + along).normalized()
		sliver(cut, at - d * 0.55, at + d * 0.55, 0.22, 0.02, BLACK, Vector3.ZERO, 0.35, 3)


## Stubble over `r`: the paper, with a few rows of short cut stalks along x,
## some rows nearly gone.
static func stubble(cut: HK.Cut, r: Rect2, cam: float, rng: RandomNumberGenerator, gap := 2.3) -> void:
	var z := r.position.y + rng.randf_range(0.6, gap)
	while z < r.end.y - 0.5:
		var fill := rng.randf_range(0.35, 0.72)
		dashes(cut, Vector2(r.position.x + 0.4, z), Vector2(r.end.x - 0.4, z + rng.randf_range(-0.3, 0.3)), 0.14, fill, 0.22, 0.7, BLACK, Vector3.ZERO, rng, 0.08)
		z += gap * rng.randf_range(0.85, 1.2)


## Ploughland over `r`: one black shape, its edges a little ragged, the last
## furrow (on the z0 side if `ragged` is -1, z1 if +1) in teeth where the
## ploughman stopped; the ridges lifted out of it in long broken slivers along x.
static func ploughland(cut: HK.Cut, r: Rect2, ragged: int, cam: float, rng: RandomNumberGenerator) -> void:
	var light := lit(cam)
	var z0 := r.position.y
	var z1 := r.end.y
	var outline := PackedVector2Array()
	var x := r.position.x
	var k := 0
	while x < r.end.x - 0.3:
		var bite := -rng.randf_range(0.18, 0.4) if ragged == -1 and k % 2 == 1 else rng.randf_range(-0.1, 0.1)
		outline.append(Vector2(x, z0 - bite))
		x += rng.randf_range(0.3, 0.6) if ragged == -1 else rng.randf_range(0.8, 1.6)
		k += 1
	outline.append(Vector2(r.end.x, z0))
	outline.append(Vector2(r.end.x, z1))
	x = r.end.x - rng.randf_range(0.2, 0.6)
	k = 0
	while x > r.position.x + 0.3:
		outline.append(Vector2(x, z1 + (rng.randf_range(0.18, 0.4) if ragged == 1 and k % 2 == 1 else rng.randf_range(-0.1, 0.1))))
		x -= rng.randf_range(0.3, 0.6) if ragged == 1 else rng.randf_range(0.8, 1.6)
		k += 1
	outline.append(Vector2(r.position.x, z1))
	cut.floor_at(outline, 0.013, EARTH)
	var z := z0 + rng.randf_range(0.5, 1.0)
	while z < z1 - 0.4:
		var a := r.position.x + rng.randf_range(0.2, 1.2)
		while a < r.end.x - 1.0:
			var l := minf(rng.randf_range(2.5, 7.0), r.end.x - 0.3 - a)
			if rng.randf() < 0.8:
				sliver(cut, Vector2(a, z + rng.randf_range(-0.05, 0.05)), Vector2(a + l, z + rng.randf_range(-0.12, 0.12)), rng.randf_range(0.15, 0.22), 0.022, BONE, light, 0.22, 6)
			a += l + rng.randf_range(0.6, 2.2)
		z += rng.randf_range(1.45, 1.95)


## A tussock of rough grass: a fan of black blades.
static func tussock(cut: HK.Cut, at: Vector2, cam: float, rng: RandomNumberGenerator, s := 1.0) -> void:
	var n := rng.randi_range(4, 6)
	for k in n:
		var a := lerpf(-1.0, 1.0, float(k) / (n - 1)) + rng.randf_range(-0.15, 0.15)
		var base := at + Vector2(a * 0.12, rng.randf_range(-0.06, 0.06)) * s
		var tip := Vector3(at.x + a * 0.32 * s, rng.randf_range(0.22, 0.4) * s, at.y + rng.randf_range(-0.1, 0.1) * s)
		cut.tri(_v3(base + Vector2(-0.06, 0.0), 0.0), _v3(base + Vector2(0.06, 0.0), 0.0), tip, Vector3(0.0, 0.4, cam), TAR)


# ---------------------------------------------------------------- stacks and carts
## A corn rick `size` (length along x, width) turned `yaw`: its body black,
## the thatch two slopes, the sun's side bone with its strands gouged black, the
## straw ends a ragged bone fringe under the eave, a ladder leant on its side.
static func rick(cut: HK.Cut, at: Vector2, yaw: float, size: Vector2, cam: float, rng: RandomNumberGenerator) -> void:
	var turn := Transform2D(yaw, at)
	var light := lit(cam)
	var hl := size.x * 0.5
	var hw := size.y * 0.5
	var eave := 2.1
	var pts: Array = []
	for q: Vector2 in [Vector2(-hl, -hw + 0.3), Vector2(-hl + 0.3, -hw), Vector2(hl - 0.3, -hw), Vector2(hl, -hw + 0.3),
			Vector2(hl, hw - 0.3), Vector2(hl - 0.3, hw), Vector2(-hl + 0.3, hw), Vector2(-hl, hw - 0.3)]:
		pts.append(q)
	cut.prism(PK._ring(turn, pts), 0.0, eave, -0.12, TAR, TAR)
	var ridge := eave + size.y * 0.5
	var r0 := PK._p(turn, -hl + 0.15, ridge, 0.0)
	var r1 := PK._p(turn, hl - 0.15, ridge, 0.0)
	for side: float in [-1.0, 1.0]:
		var drop := PK._p(turn, 0.0, eave - 0.1, side * (hw + 0.28)) - PK._p(turn, 0.0, ridge, 0.0)
		var sun_side := Vector2(drop.x, drop.z).dot(Vector2(light.x, light.z)) > 0.0
		PK._roof(cut, r0, r1, drop, sun_side, cam, rng)
		# The gable ends.
		for end: float in [-1.0, 1.0]:
			cut.tri(PK._p(turn, end * (hl - 0.15), ridge, 0.0), PK._p(turn, end * (hl - 0.05), eave - 0.1, side * (hw + 0.28)),
					PK._p(turn, end * (hl - 0.05), eave - 0.1, 0.0), PK._p(turn, end, 0.0, 0.0) - PK._p(turn, 0.0, 0.0, 0.0), TAR)
		if sun_side:
			# The straw ends under the eave.
			var x := -hl + rng.randf_range(0.1, 0.3)
			while x < hl - 0.2:
				var w := rng.randf_range(0.1, 0.16)
				var o := side * (hw + 0.24)
				var y := eave - 0.08
				PK.lit_tri(cut, PK._p(turn, x, y, o), PK._p(turn, x + w, y, o), PK._p(turn, x + w * 0.5 + rng.randf_range(-0.04, 0.04), y - rng.randf_range(0.25, 0.5), o - side * 0.06),
						drop, light, BONE)
				x += w + rng.randf_range(0.04, 0.22)
	cut.beam(r0 - (r1 - r0).normalized() * 0.25, r1 + (r1 - r0).normalized() * 0.25, 0.12, 0.12, TAR, BONE)
	# A ladder leant on the camera's side.
	var lx := hl * rng.randf_range(-0.4, 0.3)
	var foot_o := cam * (hw + 1.1)
	var foot_turn := turn
	var lean := PK._p(foot_turn, lx, 0.0, foot_o)
	var top := PK._p(foot_turn, lx + 0.2, eave + 0.5, cam * (hw + 0.1))
	var across := PK._p(foot_turn, 1.0, 0.0, 0.0) - PK._p(foot_turn, 0.0, 0.0, 0.0)
	for side: float in [-1.0, 1.0]:
		cut.beam(lean + across * side * 0.24, top + across * side * 0.2, 0.07, 0.07, PLANK, TAR)
	for k in 7:
		var f := (float(k) + 0.6) / 7.5
		var c := lean.lerp(top, f)
		cut.beam(c - across * 0.22, c + across * 0.22, 0.05, 0.05, TAR)


## A haywain turned `yaw` (x toward its shafts): a black bed on two great wheels,
## its shafts down on the stubble, ladder sides with their top rails bone, the
## load of sheaves black with their butts lifted bone along the sun's side.
static func hay_cart(cut: HK.Cut, at: Vector2, yaw: float, cam: float, rng: RandomNumberGenerator, laden := true) -> void:
	var turn := Transform2D(yaw, at)
	var light := lit(cam)
	var r := 0.72
	var bed := r + 0.02
	cut.prism(PK._ring(turn, [Vector2(-1.5, -0.62), Vector2(1.1, -0.62), Vector2(1.1, 0.62), Vector2(-1.5, 0.62)]), bed, bed + 0.1, 0.0, TAR, TAR)
	var axle := PK._p(turn, 0.0, 0.0, 1.0) - PK._p(turn, 0.0, 0.0, 0.0)
	for side: float in [-1.0, 1.0]:
		PK.wheel(cut, PK._p(turn, -0.2, r, side * 0.8), r, axle, 10, cam)
		cut.beam(PK._p(turn, 1.1, bed + 0.05, side * 0.44), PK._p(turn, 2.9, 0.07, side * 0.4), 0.09, 0.09, TAR)
		# The ladder side.
		var y_top := bed + 0.85
		cut.beam(PK._p(turn, -1.75, y_top, side * 0.78), PK._p(turn, 1.35, y_top + 0.1, side * 0.78), 0.08, 0.08, PLANK, TAR)
		var x := -1.5
		while x <= 1.15:
			cut.beam(PK._p(turn, x, bed + 0.05, side * 0.6), PK._p(turn, x - 0.05, y_top, side * 0.78), 0.05, 0.05, TAR)
			x += 0.42
	cut.beam(PK._p(turn, -0.2, r, -0.92), PK._p(turn, -0.2, r, 0.92), 0.12, 0.12, TAR)
	# A prop under the tail keeps the bed level.
	cut.beam(PK._p(turn, -1.35, bed, 0.0), PK._p(turn, -1.5, 0.0, 0.0), 0.08, 0.08, TAR)
	if not laden:
		return
	# The load: a black mound of sheaves over the bed.
	cut.prism(PK._ring(turn, [Vector2(-1.7, -0.75), Vector2(1.25, -0.75), Vector2(1.4, 0.0), Vector2(1.25, 0.75), Vector2(-1.7, 0.75), Vector2(-1.85, 0.0)]),
			bed + 0.1, bed + 1.05, 0.05, TAR, TAR)
	cut.prism(PK._ring(turn, [Vector2(-1.45, -0.6), Vector2(1.0, -0.6), Vector2(1.15, 0.0), Vector2(1.0, 0.6), Vector2(-1.45, 0.6), Vector2(-1.6, 0.0)]),
			bed + 1.05, bed + 1.5, 0.3, TAR, TAR)
	# The butts of the sheaves on the sun's side, in two broken rows.
	var sun := Vector2(light.x, light.z)
	var ax := turn.basis_xform(Vector2(0.0, 1.0))
	var side_lit := 1.0 if ax.dot(sun) > 0.0 else -1.0
	for row: Array in [[bed + 0.35, 0.76], [bed + 0.75, 0.76], [bed + 1.2, 0.6]]:
		var x := -1.6 + rng.randf_range(0.0, 0.15)
		while x < 1.1:
			if rng.randf() < 0.72:
				var y: float = row[0] + rng.randf_range(-0.04, 0.04)
				var o: float = (float(row[1]) + 0.012) * side_lit
				var s := rng.randf_range(0.075, 0.1)
				var c := PK._p(turn, x, y, o)
				var u := PK._p(turn, s, 0.0, 0.0) - PK._p(turn, 0.0, 0.0, 0.0)
				PK.lit_quad(cut, c - u + Vector3.DOWN * s, c + u * 0.9 + Vector3.DOWN * s * 0.8, c + u + Vector3.UP * s * 0.9, c - u * 0.8 + Vector3.UP * s,
						_v3(ax * side_lit, 0.0), light, BONE)
			x += rng.randf_range(0.2, 0.34)


## A plough left in its furrow, turned `yaw` (x toward its share): the beam and
## the stilts bone, the mouldboard black with its worn face bright, the coulter,
## the foot-wheel under the beam's nose; the share's point in the earth.
static func plough(cut: HK.Cut, at: Vector2, yaw: float, cam: float, rng: RandomNumberGenerator) -> void:
	var turn := Transform2D(yaw, at)
	var light := lit(cam)
	# The body: share, sole and mouldboard.
	cut.prism(PK._ring(turn, [Vector2(-0.55, -0.1), Vector2(0.55, -0.04), Vector2(0.75, 0.0), Vector2(0.5, 0.1), Vector2(-0.55, 0.42)]), 0.0, 0.38, 0.04, TAR, TAR)
	PK.lit_quad(cut, PK._p(turn, 0.45, 0.05, 0.12), PK._p(turn, -0.45, 0.06, 0.43), PK._p(turn, -0.45, 0.33, 0.44), PK._p(turn, 0.3, 0.33, 0.14),
			PK._p(turn, 0.0, 0.0, 1.0) - PK._p(turn, 0.0, 0.0, 0.0), light, BONE)
	cut.beam(PK._p(turn, -0.35, 0.38, 0.0), PK._p(turn, 2.05, 0.82, 0.0), 0.13, 0.13, PLANK, TAR)
	cut.beam(PK._p(turn, 1.0, 0.72, 0.0), PK._p(turn, 0.85, 0.02, 0.0), 0.05, 0.13, TAR)
	cut.beam(PK._p(turn, 0.2, 0.38, 0.0), PK._p(turn, 0.25, 0.62, 0.0), 0.07, 0.07, TAR)
	for side: float in [-1.0, 1.0]:
		cut.beam(PK._p(turn, -0.2, 0.3, side * 0.1), PK._p(turn, -1.55, 1.05, side * 0.34), 0.07, 0.07, PLANK, TAR)
	cut.beam(PK._p(turn, -1.2, 0.86, -0.26), PK._p(turn, -1.2, 0.86, 0.26), 0.05, 0.05, TAR)
	var axle := PK._p(turn, 0.0, 0.0, 1.0) - PK._p(turn, 0.0, 0.0, 0.0)
	PK.wheel(cut, PK._p(turn, 2.05, 0.34, 0.0), 0.34, axle, 6, cam)
	cut.beam(PK._p(turn, 2.05, 0.8, 0.0), PK._p(turn, 2.05, 0.34, 0.0), 0.06, 0.06, TAR)


## A scarecrow over the ploughland: a black post and its arm, the coat black and
## torn at the hem, rags of bone hanging off the sleeves, a sacking head under a
## black hat, a crow on one arm.
static func scarecrow(cut: HK.Cut, at: Vector2, cam: float, rng: RandomNumberGenerator) -> void:
	var light := lit(cam)
	var x := at.x
	var z := at.y
	var face := Vector3(0.0, 0.0, cam)
	var f := cam * 0.12
	cut.beam(Vector3(x, -0.2, z), Vector3(x, 2.1, z), 0.1, 0.1, TAR)
	cut.beam(Vector3(x - 0.85, 1.72, z), Vector3(x + 0.85, 1.76, z), 0.08, 0.08, TAR)
	# The coat: a ragged panel before the post, its hem in teeth.
	var hem := PackedVector3Array()
	var k := 0
	var xx := x - 0.42
	while xx < x + 0.42:
		hem.append(Vector3(xx, 0.9 + (0.0 if k % 2 == 0 else rng.randf_range(0.12, 0.22)), z + f))
		xx += rng.randf_range(0.09, 0.15)
		k += 1
	hem.append(Vector3(x + 0.42, 0.95, z + f))
	for i in hem.size() - 1:
		var a := hem[i]
		var b := hem[i + 1]
		cut.quad(a, b, Vector3(b.x, 1.78, z + f * 0.6), Vector3(a.x, 1.78, z + f * 0.6), face, TAR)
	# The sleeves along the arm, torn.
	for side: float in [-1.0, 1.0]:
		var s0 := x + side * 0.4
		var s1 := x + side * 0.82
		cut.quad(Vector3(s0, 1.8, z + f * 0.7), Vector3(s1, 1.82, z + f * 0.7), Vector3(s1, 1.5, z + f * 0.8), Vector3(s0, 1.45, z + f * 0.8), face, TAR)
		for r in 2:
			var rx := lerpf(s0, s1, rng.randf_range(0.3, 0.95))
			var l := rng.randf_range(0.35, 0.6)
			PK.lit_quad(cut, Vector3(rx - 0.06, 1.52, z + f * 0.9), Vector3(rx + 0.06, 1.52, z + f * 0.9),
					Vector3(rx + 0.03 + rng.randf_range(-0.05, 0.08), 1.52 - l, z + f), Vector3(rx - 0.04, 1.52 - l * 0.85, z + f), face, light, BONE)
	# A patch on the coat, and the head.
	PK.lit_quad(cut, Vector3(x - 0.25, 1.15, z + f * 1.05), Vector3(x - 0.05, 1.18, z + f * 1.05), Vector3(x - 0.06, 1.42, z + f * 1.05),
			Vector3(x - 0.27, 1.38, z + f * 1.05), face, light, BONE)
	cut.post(Vector3(x, 1.86, z), 0.17, 0.36, 7, SHROUD, SHROUD, 0.13)
	cut.post(Vector3(x, 2.2, z), 0.34, 0.04, 9, TAR, TAR)
	cut.post(Vector3(x, 2.24, z), 0.16, 0.24, 7, TAR, TAR, 0.13)
	for e: float in [-0.065, 0.065]:
		cut.quad(Vector3(x + e - 0.03, 2.03, z + cam * 0.175), Vector3(x + e + 0.03, 2.03, z + cam * 0.175), Vector3(x + e + 0.03, 2.08, z + cam * 0.172),
				Vector3(x + e - 0.03, 2.08, z + cam * 0.172), face, BLACK)
	# The crow.
	var cx := x + 0.7
	cut.prism(PackedVector2Array([Vector2(cx - 0.18, z - 0.05), Vector2(cx + 0.1, z - 0.08), Vector2(cx + 0.2, z), Vector2(cx + 0.1, z + 0.08), Vector2(cx - 0.18, z + 0.05)]),
			1.8, 1.98, 0.03, BLACK, BLACK)
	cut.tri(Vector3(cx + 0.18, 1.94, z), Vector3(cx + 0.18, 1.9, z), Vector3(cx + 0.32, 1.9, z), face, BLACK)


# ---------------------------------------------------------------- beasts
## A sheep lying or grazing, turned `yaw` (x toward its head): its fleece a bone
## heap with a black foot, its head and ears black.
static func sheep(cut: HK.Cut, at: Vector2, yaw: float, grazing: bool, cam: float, rng: RandomNumberGenerator) -> void:
	var turn := Transform2D(yaw, at)
	var size := Vector2(1.05, 0.66) * rng.randf_range(0.9, 1.06)
	var h := 0.62 if grazing else 0.5
	PK.heap(cut, at, size, yaw, h, BLACK, BONE, rng, 2.4)
	var neck := PK._p(turn, size.x * 0.45, h * 0.75, 0.0)
	var nose := PK._p(turn, size.x * 0.82, 0.08, rng.randf_range(-0.1, 0.1)) if grazing else PK._p(turn, size.x * 0.78, h + 0.06, rng.randf_range(-0.06, 0.06))
	cut.beam(neck, nose, 0.18, 0.2, BLACK)
	var ear := PK._p(turn, 0.0, 0.0, 1.0) - PK._p(turn, 0.0, 0.0, 0.0)
	var head := neck.lerp(nose, 0.55)
	for side: float in [-1.0, 1.0]:
		cut.beam(head, head + ear * side * 0.2 + Vector3.UP * 0.04, 0.06, 0.04, BLACK)


# ---------------------------------------------------------------- the wayside
## A calvary by the road: a stepped stone foot, the tall black cross with its
## little gabled hood, the figure on it a bone shape, arms along the bar.
static func calvary(cut: HK.Cut, at: Vector2, cam: float, rng: RandomNumberGenerator) -> void:
	var light := lit(cam)
	var x := at.x
	var z := at.y
	for k in 3:
		var hw := 0.85 - k * 0.24
		cut.block(x - hw, x + hw, z - hw, z + hw, k * 0.2, k * 0.2 + 0.2, STONE, TAR, 0.03)
	var base := Vector3(x, 0.6, z)
	var top := base + Vector3.UP * 3.0
	cut.beam(base, top, 0.18, 0.18, TAR)
	var bar := base + Vector3.UP * 2.25
	cut.beam(bar + Vector3(-0.62, 0.0, 0.0), bar + Vector3(0.62, 0.0, 0.0), 0.15, 0.15, TAR)
	# The hood.
	var ridge := top + Vector3.UP * 0.32
	for side: float in [-1.0, 1.0]:
		PK._roof(cut, ridge + Vector3(0.0, 0.0, -0.25), ridge + Vector3(0.0, 0.0, 0.32), Vector3(side * 0.85, -0.5, 0.0), side * cam < 0.0, cam, rng)
	# The figure, on the face toward the camera.
	var f := Vector3(0.0, 0.0, cam * 0.1)
	var toward := Vector3(0.0, 0.0, cam)
	PK.lit_quad(cut, bar + f + Vector3(-0.07, 0.12, 0.0), bar + f + Vector3(0.07, 0.12, 0.0), bar + f + Vector3(0.04, -0.82, 0.0), bar + f + Vector3(-0.05, -0.8, 0.0), toward, light, BONE)
	for side: float in [-1.0, 1.0]:
		PK.lit_quad(cut, bar + f + Vector3(side * 0.06, 0.06, 0.0), bar + f + Vector3(side * 0.56, 0.1, 0.0), bar + f + Vector3(side * 0.56, 0.0, 0.0),
				bar + f + Vector3(side * 0.06, -0.06, 0.0), toward, light, BONE)
	PK.lit_quad(cut, bar + f + Vector3(-0.08, 0.17, 0.0), bar + f + Vector3(0.08, 0.17, 0.0), bar + f + Vector3(0.07, 0.36, 0.0), bar + f + Vector3(-0.07, 0.35, 0.0), toward, light, BONE)


## A milestone by the road: a pale stone with a round head, the miles to the
## Abbey cut in it black, its shadow side black.
static func milestone(cut: HK.Cut, at: Vector2, miles: int, cam: float, rng: RandomNumberGenerator) -> void:
	var light := lit(cam)
	var x := at.x
	var z := at.y
	var hw := 0.26
	var hd := 0.17
	var h := 0.72
	var outline := PackedVector2Array([Vector2(x - hw, z - hd), Vector2(x + hw, z - hd), Vector2(x + hw, z + hd), Vector2(x - hw, z + hd)])
	cut.prism(outline, 0.0, h, 0.0, STONE, STONE)
	var n := 6
	for k in n:
		var a0 := PI * float(k) / n
		var a1 := PI * float(k + 1) / n
		var p0 := Vector2(x + cos(a0) * hw, h + sin(a0) * hw)
		var p1 := Vector2(x + cos(a1) * hw, h + sin(a1) * hw)
		cut.quad(Vector3(p0.x, p0.y, z - hd), Vector3(p1.x, p1.y, z - hd), Vector3(p1.x, p1.y, z + hd), Vector3(p0.x, p0.y, z + hd),
				Vector3(cos((a0 + a1) * 0.5), sin((a0 + a1) * 0.5), 0.0), STONE)
		for side: float in [-1.0, 1.0]:
			cut.tri(Vector3(x, h, z + side * hd), Vector3(p0.x, p0.y, z + side * hd), Vector3(p1.x, p1.y, z + side * hd), Vector3(0.0, 0.0, side), STONE)
	# The shadow side, black.
	var shade := 1.0 if light.x < 0.0 else -1.0
	cut.quad(Vector3(x + shade * (hw + 0.005), 0.0, z - hd), Vector3(x + shade * (hw + 0.005), 0.0, z + hd), Vector3(x + shade * (hw + 0.005), h, z + hd),
			Vector3(x + shade * (hw + 0.005), h, z - hd), Vector3(shade, 0.0, 0.0), BLACK)
	# The numerals: strokes cut in the face toward the camera.
	var fz := z + cam * (hd + 0.006)
	var toward := Vector3(0.0, 0.0, cam)
	var strokes := mini(miles, 4)
	var w := 0.075
	var x0 := x - (strokes - 1) * w * 0.5
	for k in strokes:
		var sx := x0 + k * w
		cut.quad(Vector3(sx - 0.018, 0.34, fz), Vector3(sx + 0.018, 0.34, fz), Vector3(sx + 0.018, 0.6, fz), Vector3(sx - 0.018, 0.6, fz), toward, BLACK)
	cut.quad(Vector3(x - 0.17, 0.27, fz), Vector3(x + 0.17, 0.27, fz), Vector3(x + 0.17, 0.3, fz), Vector3(x - 0.17, 0.3, fz), toward, BLACK)
	cut.quad(Vector3(x - 0.17, 0.64, fz), Vector3(x + 0.17, 0.64, fz), Vector3(x + 0.17, 0.67, fz), Vector3(x - 0.17, 0.67, fz), toward, BLACK)


## A fingerpost at the crossroads: a black post, its arms bone boards pointing
## their ways, a black cap.
static func fingerpost(cut: HK.Cut, at: Vector2, cam: float, rng: RandomNumberGenerator) -> void:
	var x := at.x
	var z := at.y
	cut.beam(Vector3(x, -0.2, z), Vector3(x, 2.4, z), 0.13, 0.13, TAR)
	cut.post(Vector3(x, 2.4, z), 0.12, 0.14, 4, TAR, TAR, 0.0)
	for arm: Array in [[2.15, 0.0], [1.88, PI * 0.5 + rng.randf_range(-0.2, 0.2)], [1.62, PI]]:
		var y: float = arm[0]
		var a: float = arm[1]
		var d := Vector3(cos(a), 0.0, sin(a))
		var tip := Vector3(x, y, z) + d * 0.85
		cut.beam(Vector3(x, y, z) + d * 0.05, tip - d * 0.14, 0.05, 0.17, PLANK, TAR)
		var up := Vector3.UP * 0.085
		var s := d.cross(Vector3.UP) * 0.03
		cut.tri(tip - d * 0.14 + up, tip - d * 0.14 - up, tip, s + Vector3(0.0, 0.0, cam) * 0.2, TAR)


# ---------------------------------------------------------------- water and the mill
## Still water over `outline`: black, a few bone glints lying along x, the far
## bank's lip lit where it faces the camera, reeds at its edges.
static func water(cut: HK.Cut, outline: PackedVector2Array, cam: float, rng: RandomNumberGenerator, reeds := 3, glints := 2) -> void:
	var light := lit(cam)
	cut.floor_at(outline, 0.016, BLACK)
	var n := outline.size()
	var area := 0.0
	var c := Vector2.ZERO
	for i in n:
		area += outline[i].cross(outline[(i + 1) % n])
		c += outline[i]
	c /= n
	# The lip of the far bank, broken.
	for i in n:
		var a := outline[i]
		var b := outline[(i + 1) % n]
		var mid := (a + b) * 0.5
		if (mid - c).y * cam > -0.2 or rng.randf() < 0.3:
			continue
		var inward := (c - mid).normalized()
		sliver(cut, a + inward * 0.06, b + inward * 0.06, rng.randf_range(0.12, 0.18), 0.024, BONE, light, 0.3, 3)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for q in outline:
		lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
		hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
	for k in glints:
		var at := Vector2(rng.randf_range(lo.x, hi.x), rng.randf_range(lo.y, hi.y))
		if not Geometry2D.is_point_in_polygon(at, outline):
			at = c + (at - c) * 0.3
		var l := rng.randf_range(0.8, 1.8)
		sliver(cut, at - Vector2(l * 0.5, 0.0), at + Vector2(l * 0.5, rng.randf_range(-0.1, 0.1)), rng.randf_range(0.12, 0.16), 0.03, BONE, light, 0.4, 4)
	for k in reeds:
		var i := rng.randi_range(0, n - 1)
		var at := outline[i].lerp(outline[(i + 1) % n], rng.randf())
		for r in rng.randi_range(5, 8):
			var base := at + Vector2(rng.randf_range(-0.5, 0.5), rng.randf_range(-0.3, 0.3))
			var tip := Vector3(base.x + rng.randf_range(-0.2, 0.2), rng.randf_range(0.6, 1.05), base.y + rng.randf_range(-0.1, 0.1))
			cut.tri(_v3(base + Vector2(-0.05, 0.0), 0.0), _v3(base + Vector2(0.05, 0.0), 0.0), tip, Vector3(0.0, 0.3, cam), TAR)


## A mill race along z from z0 to z1 at x, `w` wide: black water between boarded
## sides, their tops bone.
static func race(cut: HK.Cut, x: float, z0: float, z1: float, w: float, cam: float, rng: RandomNumberGenerator) -> void:
	var light := lit(cam)
	cut.floor_at(PackedVector2Array([Vector2(x - w * 0.5, z0), Vector2(x + w * 0.5, z0), Vector2(x + w * 0.5, z1), Vector2(x - w * 0.5, z1)]), 0.016, BLACK)
	for side: float in [-1.0, 1.0]:
		var bx := x + side * (w * 0.5 + 0.07)
		cut.block(bx - 0.08, bx + 0.08, z0, z1, 0.0, 0.16, PLANK, TAR)
	var z := z0 + rng.randf_range(0.3, 1.0)
	while z < z1 - 0.6:
		var l := rng.randf_range(0.6, 1.2)
		sliver(cut, Vector2(x + rng.randf_range(-0.2, 0.2), z), Vector2(x + rng.randf_range(-0.2, 0.2), minf(z + l, z1 - 0.1)), 0.13, 0.03, BONE, light, 0.45, 3)
		z += l + rng.randf_range(0.8, 2.0)


## An undershot wheel standing in a race along z, its hub at `c` and its axle
## along x into the mill's gable toward `gable` (x of the wall): two black rims
## and their spokes, the floats between them bone, the light on the near rim, and
## where the floats meet the water the race broken white in tongues.
static func waterwheel(cut: HK.Cut, c: Vector3, r: float, gable: float, cam: float, rng: RandomNumberGenerator) -> void:
	var light := lit(cam)
	var into := signf(gable - c.x)
	var n := 16
	for side: float in [-0.32, 0.32]:
		var cx := c.x + side
		for k in n:
			var a0 := TAU * float(k) / n
			var a1 := TAU * float(k + 1) / n
			cut.beam(Vector3(cx, c.y + sin(a0) * r, c.z + cos(a0) * r), Vector3(cx, c.y + sin(a1) * r, c.z + cos(a1) * r), 0.09, r * 0.1, TAR)
		for k in 6:
			var a := TAU * float(k) / 6.0 + 0.2
			cut.beam(Vector3(cx, c.y, c.z), Vector3(cx, c.y + sin(a) * r * 0.95, c.z + cos(a) * r * 0.95), 0.07, 0.07, TAR)
	for k in n:
		var a := TAU * (float(k) + 0.5) / n
		var radial := Vector3(0.0, sin(a), cos(a))
		var tang := Vector3(0.0, cos(a), -sin(a))
		var mid := Vector3(c.x, c.y, c.z) + radial * r * 0.9
		var ax := Vector3(0.36, 0.0, 0.0)
		var rd := radial * 0.17
		cut.quad(mid - ax - rd, mid + ax - rd, mid + ax + rd, mid - ax + rd, tang, PLANK)
		cut.quad(mid - ax - rd - tang * 0.04, mid + ax - rd - tang * 0.04, mid + ax + rd - tang * 0.04, mid - ax + rd - tang * 0.04, -tang, TAR)
	cut.beam(Vector3(c.x - 0.55, c.y, c.z), Vector3(gable + into * 0.2, c.y, c.z), 0.2, 0.2, TAR, BONE)
	# The light on the near rim.
	var near := c.x - 0.32 * into
	var m := 8
	for k in m:
		var t0 := float(k) / m
		var t1 := float(k + 1) / m
		var a0 := lerpf(0.6, 2.4, t0)
		var a1 := lerpf(0.6, 2.4, t1)
		var w0 := sin(t0 * PI) * r * 0.08
		var w1 := sin(t1 * PI) * r * 0.08
		var o := Vector3(-into * 0.05, 0.0, 0.0)
		var d0 := Vector3(0.0, sin(a0), cos(a0) * cam)
		var d1 := Vector3(0.0, sin(a1), cos(a1) * cam)
		PK.lit_quad(cut, Vector3(near, c.y, c.z) + o + d0 * (r + 0.02), Vector3(near, c.y, c.z) + o + d1 * (r + 0.02), Vector3(near, c.y, c.z) + o + d1 * (r + 0.02 - w1),
				Vector3(near, c.y, c.z) + o + d0 * (r + 0.02 - w0), Vector3(-into, 0.0, 0.0), light, BONE)
	# White water where the floats bite.
	var reach := sqrt(maxf(r * r - c.y * c.y, 0.0))
	for side: float in [-1.0, 1.0]:
		var z := c.z + side * reach
		for k in 3:
			var x := c.x + rng.randf_range(-0.35, 0.35)
			var l := rng.randf_range(0.4, 0.8)
			sliver(cut, Vector2(x, z), Vector2(x + rng.randf_range(-0.1, 0.1), z + side * l), rng.randf_range(0.13, 0.18), 0.035, BONE, light, 0.45, 3)
	for k in 2:
		var x := c.x + rng.randf_range(-0.25, 0.25)
		var z := c.z + reach * 0.9 * cam
		PK.lit_tri(cut, Vector3(x - 0.08, 0.03, z), Vector3(x + 0.08, 0.03, z), Vector3(x + rng.randf_range(-0.05, 0.05), rng.randf_range(0.25, 0.4), z + cam * 0.08),
				Vector3(0.0, 0.2, cam), light, BONE)


## A footbridge across a race along z, from x0 to x1 at z: planks bone on two
## black sleepers, a rail on the far side.
static func footbridge(cut: HK.Cut, x0: float, x1: float, z: float, cam: float, rng: RandomNumberGenerator) -> void:
	for sx: float in [x0 + 0.15, x1 - 0.15]:
		cut.beam(Vector3(sx, 0.1, z - 0.75), Vector3(sx, 0.1, z + 0.75), 0.18, 0.18, TAR)
	for k in 3:
		var pz := z + (float(k) - 1.0) * 0.4
		cut.beam(Vector3(x0 - rng.randf_range(0.0, 0.1), 0.25, pz), Vector3(x1 + rng.randf_range(0.0, 0.1), 0.25, pz + rng.randf_range(-0.03, 0.03)), 0.36, 0.06, PLANK, TAR)
	var rz := z - cam * 0.72
	for px: float in [x0 + 0.1, (x0 + x1) * 0.5, x1 - 0.1]:
		cut.beam(Vector3(px, 0.1, rz), Vector3(px, 1.05, rz), 0.08, 0.08, TAR)
	cut.beam(Vector3(x0, 1.0, rz), Vector3(x1, 1.02, rz), 0.07, 0.07, PLANK, TAR)


## Stepping stones across water along x from x0 to x1 at z: flat stones, bone
## tops, black sides.
static func ford(cut: HK.Cut, x0: float, x1: float, z: float, cam: float, rng: RandomNumberGenerator) -> void:
	for row: float in [-0.7, 0.0, 0.7]:
		var x := x0 + rng.randf_range(0.05, 0.2)
		while x < x1 - 0.2:
			var s := rng.randf_range(0.2, 0.28)
			var c := Vector2(x + s, z + row + rng.randf_range(-0.1, 0.1))
			var pts := PackedVector2Array()
			for k in 6:
				var a := TAU * float(k) / 6.0 + rng.randf_range(-0.2, 0.2)
				pts.append(c + Vector2(cos(a), sin(a) * 0.8) * s * rng.randf_range(0.85, 1.1))
			cut.prism(pts, 0.0, 0.1, 0.03, BONE, TAR)
			x += s * 2.0 + rng.randf_range(0.08, 0.2)


## A millstone laid flat by the door: a pale disc with its black eye.
static func millstone(cut: HK.Cut, at: Vector2, cam: float) -> void:
	cut.post(Vector3(at.x, 0.0, at.y), 0.62, 0.24, 14, TAR, STONE)
	cut.post(Vector3(at.x, 0.0, at.y), 0.14, 0.245, 8, BLACK, BLACK)


# ---------------------------------------------------------------- the road
## A puddle in the road: a black pool with one bone glint.
static func puddle(cut: HK.Cut, at: Vector2, size: Vector2, cam: float, rng: RandomNumberGenerator) -> void:
	var light := lit(cam)
	var pts := PackedVector2Array()
	for k in 9:
		var a := TAU * float(k) / 9.0 + rng.randf_range(-0.15, 0.15)
		pts.append(at + Vector2(cos(a) * size.x, sin(a) * size.y) * 0.5 * rng.randf_range(0.75, 1.1))
	cut.floor_at(pts, 0.015, BLACK)
	var g := at + Vector2(rng.randf_range(-0.2, 0.2) * size.x, -cam * size.y * 0.18)
	sliver(cut, g - Vector2(size.x * 0.26, 0.0), g + Vector2(size.x * 0.26, 0.03), 0.13, 0.025, BONE, light, 0.4, 3)
