## The Harbour's stone, timber and water (harbour_chunk.gd), cut in code.
##
## Every piece is real geometry in one vertex-coloured ink material, so the page
## draws its edges: a coping stone is a block with a bevel, a joint is a gap over
## black, a plank is a board beside its neighbour. The inks are chosen for the
## page's four (docs/adr/0008): what is darker than a quarter prints black, what
## is paler than seven tenths prints bone, the rest grey. Big black masses (the
## water, the hulls, the piles) carry the street; bone is kept for what the light
## would catch (a coping's top, a rail's camera side, a gangplank, a rope) and
## for a few cuts that follow one form (the strakes along a hull).
##
## Lengths are metres in a street's own frame: x along the quay, z across it,
## +z out over the water, y up from the quay's top.
extends RefCounted

const LIP := 3.0                 # the quay wall's face
const MOLE := 11.6               # the mole's wall face across the basin
const HALF := 14.0               # half a street
const STOP := 2.4                # a basin that ends, ends this far in from the street's edge
const WATER_Y := -0.72           # the water under the quay's top
const FAR := 4.0                 # metres to a hull or a stone the water's colour can carry

const BONE := Color(0.93, 0.88, 0.76)
const STONE := Color(0.84, 0.80, 0.70)
const WORN := Color(0.76, 0.72, 0.63)
const WALL := Color(0.60, 0.57, 0.51)
const WET := Color(0.46, 0.44, 0.40)
const DEEP := Color(0.33, 0.31, 0.29)
const PLANK := Color(0.84, 0.78, 0.65)
const GREY := Color(0.52, 0.47, 0.41)
const TAR := Color(0.12, 0.10, 0.085)
const BLACK := Color(0.07, 0.06, 0.05)

static var _material: ShaderMaterial


## The one ink material every piece here is drawn in.
static func material() -> ShaderMaterial:
	if _material == null:
		_material = (Ink.material(Color.WHITE, &"Wood") as ShaderMaterial).duplicate() as ShaderMaterial
		_material.set_shader_parameter("use_vertex_color", true)
		_material.set_shader_parameter("vertex_color_is_srgb", true)
		_material.set_shader_parameter("street_dust", false)
		_material.set_shader_parameter("mottle", 0.05)
	return _material


## A mesh under way: triangles with their colour, each facing where it is told.
class Cut:
	var st := SurfaceTool.new()

	func _init() -> void:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	func tri(a: Vector3, b: Vector3, c: Vector3, toward: Vector3, colour: Color) -> void:
		var n := (c - a).cross(b - a)
		if n.length_squared() < 1e-12:
			return
		n = n.normalized()
		if n.dot(toward) < 0.0:
			var swap := b
			b = c
			c = swap
			n = -n
		st.set_color(colour)
		for p: Vector3 in [a, b, c]:
			st.set_normal(n)
			st.add_vertex(p)

	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3, colour: Color) -> void:
		tri(a, b, c, toward, colour)
		tri(a, c, d, toward, colour)

	## A stone or board standing from y0 to y1 on its outline (x, z), its sides
	## battered in by `bevel` so the page inks the edge of its top.
	func prism(outline: PackedVector2Array, y0: float, y1: float, bevel: float, top: Color, side: Color) -> void:
		var n := outline.size()
		var area := 0.0
		for i in n:
			area += outline[i].cross(outline[(i + 1) % n])
		var inset := PackedVector2Array()
		for i in n:
			var before := _inward(outline[(i - 1 + n) % n], outline[i], area)
			var after := _inward(outline[i], outline[(i + 1) % n], area)
			inset.append(outline[i] + (before + after) * bevel / maxf(1.0 + before.dot(after), 0.3))
		var faces := Geometry2D.triangulate_polygon(inset)
		for k in range(0, faces.size() - 2, 3):
			tri(Vector3(inset[faces[k]].x, y1, inset[faces[k]].y), Vector3(inset[faces[k + 1]].x, y1, inset[faces[k + 1]].y),
					Vector3(inset[faces[k + 2]].x, y1, inset[faces[k + 2]].y), Vector3.UP, top)
		for i in n:
			var j := (i + 1) % n
			var out := -_inward(outline[i], outline[j], area)
			quad(Vector3(outline[i].x, y0, outline[i].y), Vector3(outline[j].x, y0, outline[j].y),
					Vector3(inset[j].x, y1, inset[j].y), Vector3(inset[i].x, y1, inset[i].y), Vector3(out.x, 0.0, out.y), side)

	func block(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, top: Color, side: Color, bevel := 0.0) -> void:
		prism(PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]), y0, y1, bevel, top, side)

	## A squared timber from a to b, `w` across and `h` deep.
	func beam(a: Vector3, b: Vector3, w: float, h: float, colour: Color, ends := Color.TRANSPARENT) -> void:
		var along := b - a
		if along.length_squared() < 1e-8:
			return
		var z := along.normalized()
		var up := Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT
		var x := up.cross(z).normalized()
		var y := z.cross(x).normalized()
		var hx := x * w * 0.5
		var hy := y * h * 0.5
		var c := (a + b) * 0.5
		var ca: Array[Vector3] = [a - hx - hy, a + hx - hy, a + hx + hy, a - hx + hy]
		var cb: Array[Vector3] = [b - hx - hy, b + hx - hy, b + hx + hy, b - hx + hy]
		for i in 4:
			var j := (i + 1) % 4
			var mid: Vector3 = (ca[i] + ca[j] + cb[i] + cb[j]) * 0.25
			quad(ca[i], ca[j], cb[j], cb[i], mid - (a + (b - a) * ((mid - a).dot(z) / along.length())), colour)
		var cap := colour if ends.a == 0.0 else ends
		quad(ca[0], ca[1], ca[2], ca[3], a - c, cap)
		quad(cb[0], cb[1], cb[2], cb[3], b - c, cap)

	## A round post standing on `base`, its top in `top`.
	func post(base: Vector3, r: float, h: float, sides: int, colour: Color, top: Color, r_top := -1.0) -> void:
		var rt := r if r_top < 0.0 else r_top
		for i in sides:
			var a0 := TAU * float(i) / sides
			var a1 := TAU * float(i + 1) / sides
			var d0 := Vector3(cos(a0), 0.0, sin(a0))
			var d1 := Vector3(cos(a1), 0.0, sin(a1))
			quad(base + d0 * r, base + d1 * r, base + d1 * rt + Vector3.UP * h, base + d0 * rt + Vector3.UP * h, (d0 + d1), colour)
			tri(base + Vector3.UP * h, base + d0 * rt + Vector3.UP * h, base + d1 * rt + Vector3.UP * h, Vector3.UP, top)

	## A flat polygon facing up at `y`.
	func floor_at(outline: PackedVector2Array, y: float, colour: Color) -> void:
		var faces := Geometry2D.triangulate_polygon(outline)
		for k in range(0, faces.size() - 2, 3):
			tri(Vector3(outline[faces[k]].x, y, outline[faces[k]].y), Vector3(outline[faces[k + 1]].x, y, outline[faces[k + 1]].y),
					Vector3(outline[faces[k + 2]].x, y, outline[faces[k + 2]].y), Vector3.UP, colour)

	func commit() -> ArrayMesh:
		return st.commit()

	static func _inward(a: Vector2, b: Vector2, area: float) -> Vector2:
		var along := (b - a).normalized()
		return Vector2(-along.y, along.x) if area > 0.0 else Vector2(along.y, -along.x)


# ---------------------------------------------------------------- the stone edge
## A quay's edge from a0 to a1 along x (or along z when `along_z`), its wall's
## face at `face` with the water on the `out` side: the coping, one row of cut
## stones of other lengths over black joints, a corner broken off here and there,
## and the wall going down into the water: one grey course, then black.
static func quay_edge(cut: Cut, a0: float, a1: float, face: float, out: float, rng: RandomNumberGenerator, along_z := false) -> void:
	var p := func(a: float, y: float, c: float) -> Vector3:
		return Vector3(c, y, a) if along_z else Vector3(a, y, c)
	var flat := func(a: float, c: float) -> Vector2:
		return Vector2(c, a) if along_z else Vector2(a, c)
	var toward: Vector3 = p.call(0.0, 0.0, out)
	# Black under the coping: its joints print as cuts.
	var back := face - out * 0.64
	var lo := minf(back, face + out * 0.07)
	var hi := maxf(back, face + out * 0.07)
	cut.prism(PackedVector2Array([flat.call(a0, lo), flat.call(a1, lo), flat.call(a1, hi), flat.call(a0, hi)]), -0.03, 0.03, 0.0, BLACK, BLACK)
	var a := a0
	while a < a1 - 0.05:
		var length := rng.randf_range(0.8, 2.4)
		if a1 - (a + length) < 0.6:
			length = a1 - a
		var s0 := a + 0.03
		var s1 := minf(a + length, a1) - 0.03
		var depth := rng.randf_range(0.48, 0.68)
		var skew := rng.randf_range(-0.09, 0.09)
		var top := rng.randf_range(0.075, 0.11)
		var tone := STONE if rng.randf() > 0.25 else WORN
		var outline := PackedVector2Array([flat.call(s0, face + out * 0.06), flat.call(s1, face + out * 0.06),
				flat.call(s1 + skew, face - out * depth), flat.call(s0 + skew * 0.5, face - out * depth)])
		if rng.randf() < 0.35 and s1 - s0 > 0.7:
			# A corner broken off the water's side.
			var bite := rng.randf_range(0.12, 0.3)
			var first := rng.randf() < 0.5
			var corner: Vector2 = outline[0] if first else outline[1]
			var along := (flat.call(1.0, 0.0) as Vector2) - (flat.call(0.0, 0.0) as Vector2)
			var inward := (flat.call(0.0, -out) as Vector2) - (flat.call(0.0, 0.0) as Vector2)
			var on_face: Vector2 = corner + along * (bite if first else -bite)
			var on_end: Vector2 = corner + inward * bite * rng.randf_range(0.5, 0.9)
			if first:
				outline = PackedVector2Array([on_end, on_face, outline[1], outline[2], outline[3]])
			else:
				outline = PackedVector2Array([outline[0], on_face, on_end, outline[2], outline[3]])
		cut.prism(outline, 0.0, top, 0.035, tone, WALL)
		a += length
	# The wall: one course of grey ashlar under the coping, its joints black,
	# here and there a worn arris catching the light; below it the stone the
	# tide wets, black into the water.
	a = a0 - rng.randf_range(0.1, 0.7)
	while a < a1:
		var length := rng.randf_range(0.55, 1.5)
		var s0 := maxf(a, a0) + 0.035
		var s1 := minf(a + length, a1) - 0.035
		if s1 - s0 > 0.14:
			_wall_block(cut, p, s0, s1, -0.36 - rng.randf_range(0.0, 0.07), -0.06, face, out, toward, WALL if rng.randf() > 0.25 else DEEP)
			if rng.randf() < 0.3:
				var c0 := lerpf(s0, s1, rng.randf_range(0.05, 0.4))
				var c1 := lerpf(c0, s1, rng.randf_range(0.5, 0.9))
				var w := face + out * 0.056
				cut.quad(p.call(c0, -0.1, w), p.call((c0 + c1) * 0.5, -0.07, w), p.call(c1, -0.1, w), p.call((c0 + c1) * 0.5, -0.125, w), toward, BONE)
		a += length
	# Black behind the blocks, from the coping down past the water.
	cut.quad(p.call(a0, 0.0, face), p.call(a1, 0.0, face), p.call(a1, WATER_Y - 0.12, face), p.call(a0, WATER_Y - 0.12, face), toward, BLACK)


static func _wall_block(cut: Cut, p: Callable, s0: float, s1: float, y0: float, y1: float, face: float, out: float, toward: Vector3, tone: Color) -> void:
	var c := 0.035
	var f := face + out * 0.05
	var o := [p.call(s0, y0, face), p.call(s1, y0, face), p.call(s1, y1, face), p.call(s0, y1, face)]
	var i := [p.call(s0 + c, y0 + c, f), p.call(s1 - c, y0 + c, f), p.call(s1 - c, y1 - c, f), p.call(s0 + c, y1 - c, f)]
	cut.quad(i[0], i[1], i[2], i[3], toward, tone)
	var up := Vector3.UP
	var along: Vector3 = (p.call(1.0, 0.0, 0.0) as Vector3) - (p.call(0.0, 0.0, 0.0) as Vector3)
	cut.quad(o[3], o[2], i[2], i[3], toward + up, tone)
	cut.quad(o[0], o[1], i[1], i[0], toward - up, BLACK)
	cut.quad(o[0], o[3], i[3], i[0], toward - along, tone)
	cut.quad(o[1], o[2], i[2], i[1], toward + along, tone.darkened(0.3))


# ---------------------------------------------------------------- iron and rope
## A mooring bollard: black iron, its top worn bright by the ropes.
static func bollard(cut: Cut, at: Vector3) -> void:
	cut.post(at, 0.17, 0.42, 9, TAR, TAR, 0.15)
	cut.post(at + Vector3.UP * 0.42, 0.22, 0.07, 9, TAR, TAR)
	cut.post(at + Vector3.UP * 0.49, 0.14, 0.012, 9, BONE, BONE)


## A rope from a to b, sagging `sag` at its middle.
static func rope(cut: Cut, a: Vector3, b: Vector3, sag: float, colour := BONE, w := 0.06) -> void:
	var last := a
	for k in range(1, 5):
		var t := float(k) / 4.0
		var p := a.lerp(b, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t)
		cut.beam(last, p, w, w, colour)
		last = p


## A coil of rope on the stones: black, a bone cut running round it twice.
static func coil(cut: Cut, at: Vector3, r: float) -> void:
	cut.post(at, r, 0.11, 14, TAR, TAR, r * 0.94)
	var last := Vector3.ZERO
	for k in 29:
		var turn := float(k) / 28.0
		var a := turn * TAU * 2.1 + 0.6
		var rr := r * lerpf(0.86, 0.28, turn)
		var p := at + Vector3(cos(a) * rr, 0.118, sin(a) * rr)
		if k > 0:
			cut.beam(last, p, lerpf(0.05, 0.02, turn), 0.012, BONE)
		last = p


# ---------------------------------------------------------------- boats
## A hull lying along x at `at` (x, z): `length` by `beam`, its plan `plan`
## (see half), its rail `rail` over the deck at `deck_y` and rising by `sheer`
## (at -x, at +x) to its ends, its sides going down to `bottom`. Black, the
## light on its rail and in a few strakes along the side the camera looks at
## from (`cam`, a z sign), the inside of its far side grey. A bone deck with its
## seams cut when `decked`, else a black inside. `openings` are where a
## gangplank comes over the rail (Vector2(x, z side)). Returns its waterline.
static func hull(cut: Cut, at: Vector2, length: float, beam: float, plan: Vector4, deck_y: float, bottom: float, cam: float,
		rng: RandomNumberGenerator, decked := true, openings: Array[Vector2] = [], rail := 0.22, strakes := 3,
		sheer := Vector2(0.2, 0.2)) -> PackedVector2Array:
	var n := 30
	var outer := _ring(at, length, beam, plan, n)
	var water := _ring(at, length * 0.93, beam * 0.94, plan, n)
	var inner := _ring(at, length - 0.5, beam - 0.36, plan, n)
	var centre := Vector3(at.x, 0.0, at.y)
	var m := outer.size()
	var tops := PackedFloat32Array()
	for i in m:
		var t := clampf((outer[i].x - at.x) / (length * 0.5), -1.0, 1.0)
		tops.append(deck_y + rail + (sheer.x if t < 0.0 else sheer.y) * pow(absf(t), 2.4))
	for i in m:
		var j := (i + 1) % m
		var o0 := Vector3(outer[i].x, tops[i], outer[i].y)
		var o1 := Vector3(outer[j].x, tops[j], outer[j].y)
		var w0 := Vector3(water[i].x, bottom, water[i].y)
		var w1 := Vector3(water[j].x, bottom, water[j].y)
		var mid := (o0 + o1) * 0.5
		var out := Vector3(mid.x - centre.x, 0.0, mid.z - centre.z)
		cut.quad(w0, w1, o1, o0, out, TAR)
		var i0 := Vector3(inner[i].x, tops[i], inner[i].y)
		var i1 := Vector3(inner[j].x, tops[j], inner[j].y)
		var side := signf(mid.z - centre.z)
		var open := false
		for gap: Vector2 in openings:
			if absf(mid.x - gap.x) < 1.0 and side == gap.y:
				open = true
		var waist := absf(mid.x - centre.x) < length * 0.42
		var lit := rng.randf() > (0.12 if side * cam > 0.0 else 0.4) and waist
		if open:
			# The rail is cut where the plank comes aboard: the deck runs out to the side.
			cut.quad(Vector3(o0.x, deck_y + 0.02, o0.z), Vector3(o1.x, deck_y + 0.02, o1.z), Vector3(i1.x, deck_y + 0.02, i1.z), Vector3(i0.x, deck_y + 0.02, i0.z), Vector3.UP, PLANK)
			cut.quad(o0, o1, Vector3(o1.x, deck_y + 0.02, o1.z), Vector3(o0.x, deck_y + 0.02, o0.z), out, TAR)
			continue
		cut.quad(o0, o1, i1, i0, Vector3.UP, BONE if lit else TAR)
		var d0 := Vector3(inner[i].x, deck_y - 0.02, inner[i].y)
		var d1 := Vector3(inner[j].x, deck_y - 0.02, inner[j].y)
		# The far side's inside looks at the camera: grey planking.
		cut.quad(i0, i1, d1, d0, -out, DEEP if side * cam < 0.0 and waist else BLACK)
	if decked:
		_deck(cut, at, length - 0.5, beam - 0.36, plan, deck_y, rng, inner)
	else:
		cut.floor_at(inner, deck_y - 0.03, BLACK)
	# Strakes: the lap of each plank along the camera side standing out and
	# catching the light, rising with the sheer, each run tapering to nothing.
	# The first is the wale under the rail, fat and long; the rest finer, broken.
	var runs := [[0.8, 0.09, 14, 26], [0.52, 0.06, 6, 13], [0.26, 0.05, 5, 10]]
	for s in mini(strakes, runs.size()):
		var u: float = runs[s][0]
		var thick: float = runs[s][1]
		var i := rng.randi_range(0, 2)
		while i < m - 1:
			if signf(outer[i].y - at.y) * cam <= 0.0:
				i += 1
				continue
			var last := mini(i + rng.randi_range(runs[s][2], runs[s][3]), m - 1)
			var k := i
			while k < last and signf(outer[k + 1].y - at.y) * cam > 0.0:
				k += 1
			last = k
			for e in range(i, last):
				var t0 := float(e - i) / float(maxi(last - i, 1))
				var t1 := float(e + 1 - i) / float(maxi(last - i, 1))
				var h0 := thick * sin(t0 * PI)
				var h1 := thick * sin(t1 * PI)
				var a0 := _on_side(outer, water, tops, e, u, bottom, centre)
				var a1 := _on_side(outer, water, tops, e + 1, u, bottom, centre)
				var o0 := Vector3(a0.x - centre.x, 0.0, (a0.z - centre.z) * 3.0).normalized()
				var o1 := Vector3(a1.x - centre.x, 0.0, (a1.z - centre.z) * 3.0).normalized()
				# Its face looks up and out: the light sits on it.
				cut.quad(a0 + Vector3.UP * h0 * 0.7 + o0 * h0 * 1.4, a1 + Vector3.UP * h1 * 0.7 + o1 * h1 * 1.4,
						a1 - Vector3.UP * h1 * 0.7, a0 - Vector3.UP * h0 * 0.7, Vector3(0.0, 0.6, cam), BONE)
			i = last + rng.randi_range(2, 5)
	return water


static func _on_side(outer: PackedVector2Array, water: PackedVector2Array, tops: PackedFloat32Array, k: int, u: float, bottom: float, centre: Vector3) -> Vector3:
	var o := Vector3(outer[k].x, tops[k], outer[k].y)
	var w := Vector3(water[k].x, bottom, water[k].y)
	var p := w.lerp(o, u)
	var out := Vector3(p.x - centre.x, 0.0, p.z - centre.z).normalized()
	return p + out * 0.025


## A hull's half breadth at t (-1 at its -x end, 1 at +x) as a share of its
## half beam: 1 - |t|^a raised to b (b 1 runs straight in to a stem, under 1
## comes in bluff), never under what its transom keeps (z at -x, w at +x).
static func half(t: float, plan: Vector4) -> float:
	var end := plan.z if t < 0.0 else plan.w
	return maxf(end, pow(maxf(0.0, 1.0 - pow(absf(t), plan.x)), plan.y))


## The hull's plan as an outline, its +z side from -x to +x and back along -z.
static func _ring(at: Vector2, length: float, beam: float, plan: Vector4, n: int) -> PackedVector2Array:
	var side_a := PackedVector2Array()
	var side_b := PackedVector2Array()
	for k in n:
		var s := -1.0 + 2.0 * float(k) / float(n - 1)
		var t := sin(s * PI * 0.5)
		var h := maxf(beam * 0.5 * half(t, plan), 0.03)
		side_a.append(Vector2(at.x + t * length * 0.5, at.y + h))
		side_b.append(Vector2(at.x + t * length * 0.5, at.y - h))
	side_b.reverse()
	var out := side_a
	out.append_array(side_b)
	return out


## The half beam at x for a hull's plan (the same curve as _ring).
static func half_beam(at: Vector2, length: float, beam: float, plan: Vector4, x: float) -> float:
	return beam * 0.5 * half(clampf((x - at.x) / (length * 0.5), -1.0, 1.0), plan)


## How far from the middle (as t, towards `end` -1 or 1) the hull still keeps
## `share` of its half beam.
static func reach(plan: Vector4, share: float, end: float) -> float:
	var t := 0.0
	while t < 1.0 and half(t * end, plan) >= share:
		t += 0.01
	return maxf(t - 0.01, 0.0)


## The deck: one bone floor inside the rail, its seams cut along it a plank
## apart, each stopping where the hull closes in, a butt joint here and there,
## one plank in five a grey one.
static func _deck(cut: Cut, at: Vector2, length: float, beam: float, plan: Vector4, deck_y: float, rng: RandomNumberGenerator,
		inner: PackedVector2Array) -> void:
	cut.floor_at(inner, deck_y, PLANK)
	var w := 0.34
	var hb := beam * 0.5
	var count := floori(beam / w)
	var z0 := at.y - count * w * 0.5
	for k in count + 1:
		var z := z0 + k * w
		var share := absf(z - at.y) / hb
		if share >= 0.97:
			continue
		var x0 := at.x - reach(plan, share + 0.04, -1.0) * length * 0.5 + 0.08
		var x1 := at.x + reach(plan, share + 0.04, 1.0) * length * 0.5 - 0.08
		if x1 - x0 < 0.4:
			continue
		cut.quad(Vector3(x0, deck_y + 0.006, z - 0.022), Vector3(x1, deck_y + 0.006, z - 0.022), Vector3(x1, deck_y + 0.006, z + 0.022),
				Vector3(x0, deck_y + 0.006, z + 0.022), Vector3.UP, BLACK)
		if k < count:
			var wide := maxf(share, absf(z + w - at.y) / hb)
			var p0 := at.x - reach(plan, wide + 0.04, -1.0) * length * 0.5 + 0.08
			var p1 := at.x + reach(plan, wide + 0.04, 1.0) * length * 0.5 - 0.08
			if rng.randf() < 0.2 and p1 - p0 > 1.0:
				var a := p0 + rng.randf_range(0.0, 0.3) * (p1 - p0)
				var b := minf(a + rng.randf_range(1.6, 3.2), p1)
				cut.quad(Vector3(a, deck_y + 0.004, z + 0.02), Vector3(b, deck_y + 0.004, z + 0.02), Vector3(b, deck_y + 0.004, z + w - 0.02),
						Vector3(a, deck_y + 0.004, z + w - 0.02), Vector3.UP, GREY)
			if p1 - p0 > 3.0 and rng.randf() < 0.6:
				var j := lerpf(p0, p1, rng.randf_range(0.2, 0.8))
				cut.quad(Vector3(j - 0.02, deck_y + 0.006, z), Vector3(j + 0.02, deck_y + 0.006, z), Vector3(j + 0.02, deck_y + 0.006, z + w),
						Vector3(j - 0.02, deck_y + 0.006, z + w), Vector3.UP, BLACK)


## A gangplank from (x, y0, z0) to (x, y1, z1): four boards of other widths
## over black, their ends ragged, one maybe grey, two or three cleats nailed
## across them not quite square.
static func gangplank(cut: Cut, x: float, z0: float, z1: float, y0: float, y1: float, width: float, rng: RandomNumberGenerator) -> void:
	var dir := signf(z1 - z0)
	cut.beam(Vector3(x, y0 - 0.07, z0), Vector3(x, y1 - 0.07, z1), width - 0.2, 0.06, BLACK)
	var shares: Array[float] = []
	var sum := 0.0
	for k in 4:
		shares.append(rng.randf_range(0.8, 1.25))
		sum += shares[k]
	var room := width - 0.06 - 0.05 * 3.0
	var left := x - width * 0.5 + 0.03
	for k in 4:
		var w := room * shares[k] / sum
		var bx := left + w * 0.5
		var a := z0 + dir * rng.randf_range(0.0, 0.14)
		var b := z1 - dir * rng.randf_range(0.0, 0.14)
		var ya := lerpf(y0, y1, (a - z0) / (z1 - z0))
		var yb := lerpf(y0, y1, (b - z0) / (z1 - z0))
		cut.beam(Vector3(bx, ya, a), Vector3(bx, yb, b), w, 0.07, PLANK if rng.randf() > 0.22 else GREY, TAR)
		left += w + 0.05
	var count := rng.randi_range(2, 3)
	for k in count:
		var f := (float(k) + rng.randf_range(0.3, 0.7)) / count
		var c := lerpf(z0, z1, f)
		var skew := rng.randf_range(-0.07, 0.07)
		var y := lerpf(y0, y1, f) + 0.055
		cut.beam(Vector3(x - width * 0.5 + 0.04, y, c - skew), Vector3(x + width * 0.5 - 0.04, y, c + skew), 0.1, 0.045, TAR)


## A timber deck on piles from z0 to z1 between x0 and x1: boards running out
## from the quay over black, the piles standing up at its edges.
static func jetty(cut: Cut, x0: float, x1: float, z0: float, z1: float, rng: RandomNumberGenerator, rails := false, cam := 1.0) -> void:
	cut.block(x0, x1, z0, z1, -0.06, 0.02, BLACK, TAR)
	# The deck's own thickness on its edges, black, the light along its top.
	var x := x0 + 0.03
	while x < x1 - 0.1:
		var w := minf(rng.randf_range(0.3, 0.42), x1 - 0.03 - x)
		# One butt joint in some boards, none in the rest; a board in five grey.
		var tone := PLANK if rng.randf() > 0.2 else GREY
		var joint := lerpf(z0, z1, rng.randf_range(0.25, 0.75)) if rng.randf() < 0.45 else z1
		cut.block(x + 0.025, x + w - 0.025, z0 + 0.02, joint - 0.025, 0.02, 0.07, tone, TAR, 0.012)
		if joint < z1:
			cut.block(x + 0.025, x + w - 0.025, joint + 0.025, z1 - 0.02, 0.02, 0.07, tone, TAR, 0.012)
		x += w
	# Under the camera-side end, a stringer and the water's black between piles.
	for edge: float in [x0, x1]:
		var z := z0 + rng.randf_range(0.2, 0.6)
		while z < z1:
			cut.post(Vector3(edge, WATER_Y - 0.12, z), 0.16, 0.48 - WATER_Y + (0.75 if rails else 0.0), 7, TAR, TAR)
			z += rng.randf_range(1.8, 2.5)
		cut.beam(Vector3(edge, -0.14, z0), Vector3(edge, -0.14, z1), 0.16, 0.2, TAR)
		if rails:
			cut.beam(Vector3(edge, 1.0, z0 + 0.1), Vector3(edge, 1.0, z1 - 0.1), 0.1, 0.1, TAR)
	for z: float in [z0, z1]:
		if signf(z - (z0 + z1) * 0.5) == signf(cam):
			cut.beam(Vector3(x0, -0.14, z), Vector3(x1, -0.14, z), 0.16, 0.2, TAR)


# ---------------------------------------------------------------- on the quay
## The treadwheel crane: a great drum a man walks in, boarded all round (the
## boards bone where the light falls on them, black beneath), on a planked
## stage; a post and a jib out over the water at +z, a crate hanging from it at
## `load_y`.
static func crane(cut: Cut, at: Vector2, jib: float, load_y: float) -> void:
	var x := at.x
	var z := at.y
	# The stage: black under, planks on top with black between.
	cut.block(x - 1.6, x + 1.6, z - 1.05, z + 1.05, 0.0, 0.16, BLACK, TAR)
	var bz := z - 1.0
	var row := 0
	while bz < z + 0.98:
		var w := minf(0.34 + 0.05 * float(row % 3), z + 1.0 - bz)
		cut.block(x - 1.55, x + 1.55, bz + 0.025, bz + w - 0.025, 0.16, 0.2, PLANK if row % 4 != 2 else GREY, TAR, 0.01)
		bz += w
		row += 1
	var hub := Vector3(x - 0.3, 1.95, z - 0.2)
	var r := 1.6
	var drum := 0.6
	var n := 26
	for k in n:
		var a0 := TAU * float(k) / n
		var a1 := TAU * float(k + 1) / n
		var p0 := hub + Vector3(cos(a0) * r, sin(a0) * r, 0.0)
		var p1 := hub + Vector3(cos(a1) * r, sin(a1) * r, 0.0)
		for side: float in [-drum, drum]:
			cut.beam(p0 + Vector3(0.0, 0.0, side), p1 + Vector3(0.0, 0.0, side), 0.2, 0.22, TAR)
		# A board across the drum between the rims, a gap after it.
		var mid := (a0 + a1) * 0.5
		var dir := Vector3(cos(mid), sin(mid), 0.0)
		var c := hub + dir * (r - 0.02)
		var lit := dir.y > -0.25
		cut.beam(c + Vector3(0.0, 0.0, -drum + 0.1), c + Vector3(0.0, 0.0, drum - 0.1), r * TAU / n * 0.62, 0.06, PLANK if lit else TAR, TAR)
	for side: float in [-drum, drum]:
		for k in 4:
			var a := TAU * float(k) / 4.0 + 0.4 + (0.3 if side > 0.0 else 0.0)
			cut.beam(hub + Vector3(0.0, 0.0, side), hub + Vector3(cos(a) * r, sin(a) * r, side), 0.13, 0.13, TAR)
	cut.beam(hub + Vector3(0.0, 0.0, -0.95), hub + Vector3(0.0, 0.0, 0.95), 0.18, 0.18, TAR)
	# The frame either side of the drum.
	for side: float in [-0.9, 0.9]:
		cut.beam(Vector3(x - 1.45, 0.2, hub.z + side), hub + Vector3(0.0, 0.0, side), 0.2, 0.2, TAR)
		cut.beam(Vector3(x + 0.9, 0.2, hub.z + side), hub + Vector3(0.0, 0.0, side), 0.2, 0.2, TAR)
	# The post and the jib, the rope over the drum to the jib's head.
	var foot := Vector3(x + 1.3, 0.2, z + 0.7)
	var head := Vector3(x + 1.3, 4.4, z + 0.7)
	cut.beam(foot, head, 0.34, 0.34, TAR)
	var tip := Vector3(x + 1.3, 4.75, z + jib)
	cut.beam(head + Vector3(0.0, -0.4, -0.25), tip, 0.3, 0.3, TAR)
	cut.beam(Vector3(x + 1.3, 1.3, z + 0.7), tip - (tip - head) * 0.45, 0.16, 0.16, TAR)
	cut.post(tip + Vector3(0.0, -0.34, 0.0), 0.15, 0.22, 8, TAR, TAR)
	rope(cut, tip + Vector3(0.0, -0.32, 0.0), Vector3(tip.x, load_y + 0.64, tip.z), 0.0, BONE, 0.06)
	rope(cut, hub + Vector3(0.2, r + 0.05, 0.0), head + Vector3(0.0, 0.1, 0.0), 0.12, BONE, 0.055)
	rope(cut, head + Vector3(0.0, 0.1, 0.0), tip + Vector3(0.0, 0.05, 0.0), 0.1, BONE, 0.05)
	crate(cut, Vector3(tip.x, load_y, tip.z), Vector3(0.95, 0.62, 0.8))

## A crate: a black box, its lid three pale boards with black between.
static func crate(cut: Cut, base: Vector3, size: Vector3) -> void:
	var h := size * 0.5
	cut.block(base.x - h.x, base.x + h.x, base.z - h.z, base.z + h.z, base.y, base.y + size.y, TAR, TAR, 0.02)
	var room := size.z - 0.08
	for k in 3:
		var a := base.z - h.z + 0.04 + room * k / 3.0
		var b := a + room / 3.0 - 0.05
		var lift := 0.02 + 0.012 * (k % 2)
		cut.block(base.x - h.x + 0.04, base.x + h.x - 0.04, a, b, base.y + size.y - 0.01, base.y + size.y + lift, PLANK if k != 1 else STONE, TAR, 0.008)


## A net hung to dry on two poles across x at z: one black drape, its hem torn
## in points, a row of bone floats along the top, its mesh a few broken cords.
static func net(cut: Cut, x: float, z: float, width: float, height: float, cam: float, rng: RandomNumberGenerator) -> void:
	for side: float in [-0.5, 0.5]:
		cut.post(Vector3(x + side * width, 0.0, z), 0.09, height + 0.25, 6, TAR, TAR)
	cut.beam(Vector3(x - width * 0.5 - 0.15, height, z), Vector3(x + width * 0.5 + 0.15, height + 0.08, z), 0.1, 0.1, TAR)
	var toward := Vector3(0.0, 0.0, cam)
	var face := z + cam * 0.04
	var cols := 11
	var hem: Array[float] = []
	for k in cols + 1:
		var t := float(k) / cols
		var dip := 0.55 + 0.4 * sin(t * PI) + (0.0 if k % 2 == 0 else rng.randf_range(0.2, 0.5))
		hem.append(height - 0.05 - (height - 0.35) * (0.62 + 0.38 * sin(t * PI)) + dip * 0.2)
	for k in cols:
		var xa := x - width * 0.5 + width * float(k) / cols
		var xb := x - width * 0.5 + width * float(k + 1) / cols
		cut.quad(Vector3(xa, height - 0.04, face), Vector3(xb, height - 0.04, face), Vector3(xb, hem[k + 1], face), Vector3(xa, hem[k], face), toward, TAR)
	# Floats along the top.
	var fx := x - width * 0.5 + rng.randf_range(0.15, 0.35)
	while fx < x + width * 0.5 - 0.1:
		cut.block(fx - 0.07, fx + 0.07, face + cam * 0.02 - 0.06, face + cam * 0.02 + 0.06, height - 0.22, height - 0.06, BONE, BONE)
		fx += rng.randf_range(0.38, 0.7)
	# The mesh: a coarse lattice of bone cords over the black, broken where it
	# has torn or hangs in folds, dying out towards the hem.
	var f2 := face + cam * 0.012
	var step := 0.5
	for dir: float in [-1.0, 1.0]:
		var start := x - width * 0.5 - height
		while start < x + width * 0.5 + height:
			var a := Vector2(start, height - 0.12)
			var on := rng.randf() > 0.3
			var s := 0.0
			while s < height * 1.5:
				var b := a + Vector2(0.17 * dir, -0.17)
				var col := clampi(int((b.x - (x - width * 0.5)) / width * cols), 0, cols - 1)
				var inside := a.x > x - width * 0.5 + 0.05 and b.x > x - width * 0.5 + 0.05 and a.x < x + width * 0.5 - 0.05 and b.x < x + width * 0.5 - 0.05
				if inside and b.y > hem[col] + 0.12 and on:
					var n := Vector2(0.025, 0.025 * dir)
					cut.quad(Vector3(a.x - n.x, a.y - n.y, f2), Vector3(b.x - n.x, b.y - n.y, f2), Vector3(b.x + n.x, b.y + n.y, f2), Vector3(a.x + n.x, a.y + n.y, f2), toward, BONE)
				if rng.randf() < 0.18:
					on = not on
				a = b
				s += 0.17
			start += step

## An anchor leant on a wall: black, its ring bone.
static func anchor(cut: Cut, base: Vector3, cam: float) -> void:
	var top := base + Vector3(0.0, 1.55, -cam * 0.35)
	cut.beam(base, top, 0.12, 0.12, TAR)
	for side: float in [-1.0, 1.0]:
		var tip := base + Vector3(side * 0.62, 0.5, cam * 0.05)
		cut.beam(base, tip, 0.11, 0.11, TAR)
		cut.beam(tip, tip + Vector3(side * 0.08, 0.2, 0.0), 0.2, 0.06, TAR)
	cut.beam(top + Vector3(-0.5, -0.2, 0.0), top + Vector3(0.5, -0.2, 0.0), 0.1, 0.1, TAR)
	var last := Vector3.ZERO
	for k in 9:
		var a := TAU * float(k) / 8.0
		var p := top + Vector3(cos(a) * 0.17, 0.17 + sin(a) * 0.17, 0.0)
		if k > 0:
			cut.beam(last, p, 0.05, 0.05, BONE)
		last = p


## Oars leant on a wall at x, z: bone looms, black blades on the ground.
static func oars(cut: Cut, x: float, z: float, cam: float, count: int, rng: RandomNumberGenerator) -> void:
	for k in count:
		var bx := x + k * 0.32 + rng.randf_range(-0.06, 0.06)
		var foot := Vector3(bx, 0.0, z + cam * 0.6)
		var head := Vector3(bx + rng.randf_range(-0.2, 0.2), 2.6, z)
		cut.beam(foot + (head - foot) * 0.28, head, 0.07, 0.07, PLANK)
		cut.beam(foot, foot + (head - foot) * 0.3, 0.2, 0.04, TAR)


## Timber stacked to season: boards criss-crossed, black between the layers.
static func timber_stack(cut: Cut, at: Vector2, length: float, layers: int, rng: RandomNumberGenerator) -> void:
	for k in layers:
		var y := k * 0.17
		cut.block(at.x - length * 0.5, at.x + length * 0.5, at.y - 0.62, at.y - 0.52, y, y + 0.06, TAR, TAR)
		cut.block(at.x - length * 0.5, at.x + length * 0.5, at.y + 0.52, at.y + 0.62, y, y + 0.06, TAR, TAR)
		var bz := at.y - 0.55
		while bz < at.y + 0.5:
			var w := rng.randf_range(0.2, 0.3)
			var shift := rng.randf_range(-0.25, 0.25)
			cut.block(at.x - length * 0.5 + shift, at.x + length * 0.5 + shift, bz, bz + w - 0.03, y + 0.06, y + 0.15, PLANK, GREY, 0.01)
			bz += w


# ---------------------------------------------------------------- the water
## The basin's water from x0 to x1, its colour carrying the metres to the
## nearest hull, pile or stone (`solids` outlines, `ends` the x of a closed
## end) for the shader's lip and foam; its blue says it is the Harbour's.
## `rings` are the waterlines of hulls going down: the water foams along them,
## inside as well as out, and is open water within.
static func water(x0: float, x1: float, solids: Array[PackedVector2Array], ends: Array[float], rings: Array[PackedVector2Array] = []) -> ArrayMesh:
	var xs: Array[float] = []
	var x := x0
	while x < x1 - 0.01:
		xs.append(x)
		x += 0.5
	xs.append(x1)
	var zs: Array[float] = []
	var rows := 18
	for k in rows + 1:
		zs.append(lerpf(LIP - 0.06, MOLE + 0.06, float(k) / rows))
	# Each outline thinned to every other point, and only asked where it is near.
	var shapes: Array[PackedVector2Array] = []
	var boxes: Array[Rect2] = []
	var whole: Array[bool] = []
	for k in solids.size() + rings.size():
		var outline := solids[k] if k < solids.size() else rings[k - solids.size()]
		var thin := PackedVector2Array()
		for i in range(0, outline.size(), 2):
			thin.append(outline[i])
		var box := Rect2(thin[0], Vector2.ZERO)
		for q in thin:
			box = box.expand(q)
		shapes.append(thin)
		boxes.append(box.grow(FAR))
		whole.append(k < solids.size())
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colours := PackedColorArray()
	for cx in xs:
		for cz in zs:
			var p := Vector2(cx, cz)
			var near := FAR
			for e in ends:
				near = minf(near, absf(cx - e))
			for k in shapes.size():
				if boxes[k].has_point(p):
					near = minf(near, _to_outline(p, shapes[k], whole[k]))
			points.append(Vector3(cx, WATER_Y, cz))
			normals.append(Vector3.UP)
			uvs.append(Vector2((cx + HALF) / (2.0 * HALF), (cz - LIP) / (MOLE - LIP)))
			colours.append(Color(clampf((near + 0.1) / FAR, 0.0, 1.0), 1.0, 0.0, 1.0))
	var indices := PackedInt32Array()
	for i in xs.size() - 1:
		for j in rows:
			var a := i * (rows + 1) + j
			var b := a + rows + 1
			indices.append_array(PackedInt32Array([a, b, a + 1, b, b + 1, a + 1]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


static func _to_outline(p: Vector2, outline: PackedVector2Array, whole := true) -> float:
	if whole and Geometry2D.is_point_in_polygon(p, outline):
		return 0.0
	var best := FAR
	for i in outline.size():
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, outline[i], outline[(i + 1) % outline.size()])))
	return best


static func rect_outline(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


## A basin's closed end on the west (-x) or east: a landing of flagstones over
## the stone, its wall into the water, the coping round its corner, and steps
## down to the water against the quay's wall.
static func end_piece(cut: Cut, east: bool, rng: RandomNumberGenerator) -> void:
	var sx := 1.0 if east else -1.0
	var wall := sx * (HALF - STOP)
	var outer := sx * HALF
	var lo := minf(wall, outer)
	var hi := maxf(wall, outer)
	# The landing: one grey stone floor, a few joints cut across it.
	cut.block(lo, hi, LIP - 0.02, MOLE + 0.02, WATER_Y - 0.12, -0.01, WALL, BLACK)
	var z := LIP + rng.randf_range(0.9, 1.6)
	while z < MOLE - 0.6:
		var lean := rng.randf_range(-0.12, 0.12)
		cut.quad(Vector3(lo, -0.005, z - 0.03 + lean), Vector3(hi, -0.005, z - 0.03 - lean), Vector3(hi, -0.005, z + 0.03 - lean),
				Vector3(lo, -0.005, z + 0.03 + lean), Vector3.UP, BLACK)
		z += rng.randf_range(1.1, 2.2)
	quay_edge(cut, LIP, MOLE, wall, -sx, rng, true)
	# Steps down to the water at the quay's side, three treads, the last wet.
	var treads := [[-0.2, 0.62, WORN], [-0.42, 0.58, WALL], [-0.62, 0.66, WET]]
	var at := wall
	for t: Array in treads:
		var tread: float = t[1]
		var x0 := at
		var x1 := at - sx * tread
		cut.block(minf(x0, x1), maxf(x0, x1), LIP, LIP + 1.25, WATER_Y - 0.12, t[0], t[2], WET, 0.03)
		at = x1


static func run_piece(cut: Cut, east: bool, rng: RandomNumberGenerator) -> void:
	var sx := 1.0 if east else -1.0
	var a0 := minf(sx * (HALF - STOP), sx * HALF)
	var a1 := maxf(sx * (HALF - STOP), sx * HALF)
	quay_edge(cut, a0, a1, LIP, 1.0, rng)
	quay_edge(cut, a0, a1, MOLE, -1.0, rng)
