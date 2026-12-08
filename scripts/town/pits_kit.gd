## The Plague Pits' earth, lime, timber and dead (pits_chunk.gd), cut in code.
##
## The same page as the Harbour's (harbour_kit.gd): one vertex-coloured ink
## material, real geometry, the page drawing every edge. The pits are the black
## of the street: a ragged hole in the trodden earth, the wall the camera sees
## gouged by the spades and run with lime from its lip, the dead on its floor as
## a row of shrouded bone shapes bound with black cord. Lime lies spilt on a lip
## here and there, clods of earth by it; the thrown earth is black with the light
## on the turn of its foot toward the sun; timber is black with its end grain bone. Nothing is shaded
## smooth: a form is black, and the light is cut out of it where a knife would
## lift it (lit(): a cut lit by its own normal, whatever it lies on).
##
## Lengths are metres in a street's own frame: x along the row, z across it,
## +z out over the pits, y up from the ground. `cam` is the z sign of the frame
## that looks at the camera.
extends RefCounted

const HK := preload("res://scripts/town/harbour_kit.gd")

const BONE := HK.BONE
const STONE := HK.STONE
const WORN := HK.WORN
const PLANK := HK.PLANK
const GREY := HK.GREY
const TAR := HK.TAR
const BLACK := HK.BLACK
const LIME := Color(0.95, 0.92, 0.84)
const SHROUD := Color(0.89, 0.84, 0.72)
const EARTH := Color(0.08, 0.065, 0.055)  # thrown earth: black even where the sun lies full on its top
const EMBER := Color(0.80, 0.11, 0.07)    # fire is red with a bone heart
const ASH := Color(0.42, 0.40, 0.37)      # burnt ground: the one grey, hatched


static func material() -> ShaderMaterial:
	return HK.material()


## A point of a piece's own frame (x, y, z) placed by `at` (its turn and place on the ground).
static func _p(at: Transform2D, x: float, y: float, z: float) -> Vector3:
	var g := at * Vector2(x, z)
	return Vector3(g.x, y, g.y)


static func _ring(at: Transform2D, pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in pts:
		out.append(at * q)
	return out


# ---------------------------------------------------------------- the light
## The way the sun lies (district.gd: from the screen's lower left), in a
## street's own frame: a cut given this normal prints bone on whatever it lies
## on, as a knife lifts the light out of a black wall the sun only grazes.
static func lit(cam: float) -> Vector3:
	return Vector3(-0.455 * cam, 0.766, 0.455 * cam).normalized()


## A triangle facing `toward` (as HK.Cut.tri winds it) lit as if it faced `light`.
static func lit_tri(cut: HK.Cut, a: Vector3, b: Vector3, c: Vector3, toward: Vector3, light: Vector3, colour: Color) -> void:
	var n := (c - a).cross(b - a)
	if n.length_squared() < 1e-12:
		return
	if n.dot(toward) < 0.0:
		var swap := b
		b = c
		c = swap
	cut.st.set_color(colour)
	for p: Vector3 in [a, b, c]:
		cut.st.set_normal(light)
		cut.st.add_vertex(p)


static func lit_quad(cut: HK.Cut, a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3, light: Vector3, colour: Color) -> void:
	lit_tri(cut, a, b, c, toward, light, colour)
	lit_tri(cut, a, c, d, toward, light, colour)


# ---------------------------------------------------------------- the pit
## The mouth of a pit dug over `r`: the earth broken back from the rectangle's
## sides by a hand to half a metre, a clod's bite here and there, the corners
## fallen in. {"ring": the closed outline (x, z), "starts": the index where
## each side's run begins (the side along z0 first, then x1, z1, x0)}. The
## same for the same seed, so the ground's hole and the pit's walls agree.
static func pit_outline(r: Rect2, seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var corners: Array[Vector2] = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	var fall: Array[float] = []
	for k in 4:
		fall.append(rng.randf_range(0.32, 0.8))
	var ring := PackedVector2Array()
	var starts := PackedInt32Array()
	for k in 4:
		var a := corners[k]
		var b := corners[(k + 1) % 4]
		var length := a.distance_to(b)
		var along := (b - a) / length
		var inward := -along.orthogonal()
		var before := -(a - corners[(k + 3) % 4]).normalized().orthogonal()
		starts.append(ring.size())
		# The corner fallen in: one point bellied into the hole.
		ring.append(a + (inward + before) * fall[k] * rng.randf_range(0.5, 0.66))
		var s := fall[k]
		var end := length - fall[(k + 1) % 4]
		var inset := rng.randf_range(0.04, 0.14)
		while true:
			ring.append(a + along * s + inward * inset)
			if s >= end:
				break
			var next := minf(s + rng.randf_range(0.45, 1.1), end)
			if rng.randf() < 0.22 and next - s > 0.55:
				var m := lerpf(s, next, rng.randf_range(0.35, 0.65))
				ring.append(a + along * m + inward * minf(inset + rng.randf_range(0.18, 0.3), 0.62))
			s = next
			inset = rng.randf_range(0.04, 0.14) if s >= end else clampf(inset + rng.randf_range(-0.16, 0.16), 0.04, 0.4)
	return {"ring": ring, "starts": starts}


## An open pit over `r` with its mouth (pit_outline), `depth` deep: its walls
## battered in to a black floor; the wall the camera sees black, the lime run
## from its lip and the spade's strokes down it lifted out in bone, the lime
## pooled at its foot; `dead` shrouds on the floor where the near lip does not
## hide them, laid in a row, one thrown on askew, a skull.
static func pit(cut: HK.Cut, r: Rect2, mouth: Dictionary, depth: float, cam: float, dead: int, rng: RandomNumberGenerator) -> void:
	var ring: PackedVector2Array = mouth["ring"]
	var n := ring.size()
	var y := -depth
	var c := r.get_center()
	var half := r.size * 0.5
	var batter := minf(0.36, 0.065 * minf(r.size.x, r.size.y))
	var scale := Vector2((half.x - batter) / half.x, (half.y - batter) / half.y)
	var foot := PackedVector2Array()
	for q in ring:
		foot.append(c + (q - c) * scale)
	cut.floor_at(foot, y, BLACK)
	for i in n:
		var j := (i + 1) % n
		var e := ring[j] - ring[i]
		var into := Vector2(-e.y, e.x).normalized()
		if into.dot(c - (ring[i] + ring[j]) * 0.5) < 0.0:
			into = -into
		cut.quad(Vector3(ring[i].x, 0.0, ring[i].y), Vector3(ring[j].x, 0.0, ring[j].y), Vector3(foot[j].x, y, foot[j].y),
				Vector3(foot[i].x, y, foot[i].y), Vector3(into.x, 0.3, into.y), TAR)
	# The wall the camera looks at: the side along z0 when the frame faces it,
	# else z1; its own run, not the fallen corners at its ends.
	var starts: PackedInt32Array = mouth["starts"]
	var side := 0 if cam > 0.0 else 2
	var top: Array[Vector3] = []
	var low: Array[Vector3] = []
	for k in range(starts[side] + 1, starts[side + 1]):
		top.append(Vector3(ring[k].x, 0.0, ring[k].y))
		low.append(Vector3(foot[k].x, y, foot[k].y))
	var wall := Wall.new(top, low, Vector3(0.0, batter, depth * cam).normalized())
	_wall_cuts(cut, wall, depth, cam, rng)
	# The floor the camera sees: from the far wall's foot to where the near lip hides it.
	var hidden := depth * 0.53
	var see0 := r.position.y + (batter + 0.3 if cam > 0.0 else hidden)
	var see1 := r.end.y - (hidden if cam > 0.0 else batter + 0.3)
	_the_dead(cut, Rect2(r.position.x + batter + 0.35, see0, r.size.x - 2.0 * batter - 0.7, maxf(see1 - see0, 0.9)), y, dead, rng)


## The wall a pit shows the camera, as a sheet: `along` metres from its first
## corner, `down` metres from its lip; every point stood a little off its face.
class Wall:
	var top: Array[Vector3]
	var low: Array[Vector3]
	var normal: Vector3
	var length := 0.0
	var slant := 1.0
	var _marks: Array[float] = [0.0]

	func _init(t: Array[Vector3], l: Array[Vector3], n: Vector3) -> void:
		top = t
		low = l
		normal = n
		for i in range(1, top.size()):
			length += top[i - 1].distance_to(top[i])
			_marks.append(length)
		slant = top[0].distance_to(low[0])

	func at(along: float, down: float) -> Vector3:
		var s := clampf(along, 0.0, length)
		var i := 0
		while i < _marks.size() - 2 and _marks[i + 1] < s:
			i += 1
		var t := (s - _marks[i]) / maxf(_marks[i + 1] - _marks[i], 0.001)
		var a := top[i].lerp(top[i + 1], t)
		var b := low[i].lerp(low[i + 1], t)
		return a.lerp(b, clampf(down / slant, 0.0, 1.0)) + normal * 0.014


## The lime run from the lip (an uneven band broken in places, a drip here and
## there, pooled white on the floor under the longest) and the spade's strokes
## in families of one to three leaning alike, other lengths, stopped short of
## the floor: bone cut out of the black wall.
static func _wall_cuts(cut: HK.Cut, wall: Wall, depth: float, cam: float, rng: RandomNumberGenerator) -> void:
	var light := lit(cam)
	var face := wall.normal
	var s := rng.randf_range(0.25, 0.8)
	while s < wall.length - 0.5:
		var lean := rng.randf_range(-0.28, 0.28)
		for k in rng.randi_range(1, 3):
			var top := rng.randf_range(0.28, 0.46)
			var length := rng.randf_range(0.42, minf(1.3, wall.slant - 0.5))
			var w := rng.randf_range(0.1, 0.18)
			lit_tri(cut, wall.at(s - w * 0.5, top), wall.at(s + w * 0.5, top + rng.randf_range(-0.04, 0.04)),
					wall.at(s + lean * length, top + length), face, light, BONE if rng.randf() < 0.65 else WORN)
			s += rng.randf_range(0.2, 0.38)
		s += rng.randf_range(0.8, 2.1)
	var a := rng.randf_range(0.0, 0.3)
	var pooled := 0
	while a < wall.length - 0.1:
		var b := minf(a + rng.randf_range(0.5, 1.8), wall.length)
		if rng.randf() > 0.24:
			var h0 := rng.randf_range(0.1, 0.26)
			var h1 := rng.randf_range(0.1, 0.26)
			var m := (a + b) * 0.5 + rng.randf_range(-0.15, 0.15)
			lit_tri(cut, wall.at(a, 0.0), wall.at(b, 0.0), wall.at(b, h1), face, light, LIME)
			lit_tri(cut, wall.at(a, 0.0), wall.at(b, h1), wall.at(m, (h0 + h1) * 0.5 + 0.05), face, light, LIME)
			lit_tri(cut, wall.at(a, 0.0), wall.at(m, (h0 + h1) * 0.5 + 0.05), wall.at(a, h0), face, light, LIME)
			if rng.randf() < 0.55:
				var t := rng.randf_range(0.2, 0.8)
				var dx := lerpf(a, b, t)
				var dw := rng.randf_range(0.05, 0.1)
				var hy := lerpf(h0, h1, t)
				var run := rng.randf_range(0.3, wall.slant - hy - 0.05)
				lit_tri(cut, wall.at(dx - dw, hy - 0.02), wall.at(dx + dw, hy - 0.02),
						wall.at(dx + rng.randf_range(-0.04, 0.04), hy + run), face, light, LIME)
				if run > wall.slant * 0.55 and pooled < 1:
					pooled += 1
					_pool(cut, wall.at(dx, wall.slant) - wall.normal * 0.014, depth, cam, rng)
		a = b + rng.randf_range(0.0, 0.35)


## Lime pooled on a pit's floor at the foot of its far wall.
static func _pool(cut: HK.Cut, at: Vector3, depth: float, cam: float, rng: RandomNumberGenerator) -> void:
	var pts: Array = []
	var lx := rng.randf_range(0.35, 0.7)
	var lz := rng.randf_range(0.16, 0.3)
	for k in 9:
		var a := TAU * float(k) / 9.0
		pts.append(Vector2(cos(a) * lx, sin(a) * lz) * rng.randf_range(0.7, 1.1))
	cut.floor_at(_ring(Transform2D(rng.randf_range(-0.25, 0.25), Vector2(at.x, at.z + cam * (lz + 0.04))), pts), at.y + 0.012, LIME)


## The dead on a pit's floor: three to five laid side by side across it, head
## to foot by turns and not quite square; one thrown on them askew hanging off
## the row's end; the rest apart at other angles; a skull and a long bone.
static func _the_dead(cut: HK.Cut, room: Rect2, y: float, count: int, rng: RandomNumberGenerator) -> void:
	if count <= 0:
		return
	var placed: Array[Vector2] = []
	var row := mini(count, rng.randi_range(3, 5))
	var gap := rng.randf_range(0.5, 0.6)
	var span := gap * (row - 1)
	var x0 := rng.randf_range(room.position.x + 0.3, maxf(room.position.x + 0.3, room.end.x - 0.3 - span))
	var z := room.get_center().y + rng.randf_range(-0.2, 0.2)
	var base := PI * 0.5 + rng.randf_range(-0.12, 0.12)
	for k in row:
		var turn := PI if k % 2 == 1 and rng.randf() < 0.7 else 0.0
		var at := Vector3(x0 + k * gap + rng.randf_range(-0.05, 0.05), y, z + rng.randf_range(-0.22, 0.22))
		shroud(cut, at, base + turn + rng.randf_range(-0.1, 0.1), rng.randf_range(1.55, 1.8), rng)
		placed.append(Vector2(at.x, at.z))
	var thrown := 0
	if row >= 3 and count > row and rng.randf() < 0.75:
		thrown = 1
		var end := x0 + span + 0.3 if rng.randf() < 0.5 else x0 - 0.3
		var lie := rng.randf_range(0.45, 0.9) * (1.0 if rng.randf() < 0.5 else -1.0)
		shroud(cut, Vector3(end, y + 0.2, z + rng.randf_range(-0.45, 0.45)), lie, rng.randf_range(1.55, 1.7), rng)
		placed.append(Vector2(end, z))
	for k in count - row - thrown:
		for attempt in 10:
			var at := Vector3(rng.randf_range(room.position.x + 0.8, room.end.x - 0.8), y,
					rng.randf_range(room.position.y + 0.5, room.end.y - 0.5))
			if placed.all(func(q: Vector2) -> bool: return q.distance_to(Vector2(at.x, at.z)) > 1.35):
				shroud(cut, at, rng.randf_range(-0.7, 0.7) + (PI * 0.5 if rng.randf() < 0.4 else 0.0), rng.randf_range(1.45, 1.8), rng)
				placed.append(Vector2(at.x, at.z))
				break
	var by: Vector2 = placed[rng.randi_range(0, placed.size() - 1)]
	var off := Vector2(rng.randf_range(0.45, 0.65), 0.0).rotated(rng.randf_range(-PI, PI))
	skull(cut, Vector3(by.x + off.x, y, by.y + off.y), rng.randf_range(-PI, PI), 1.2)
	long_bone(cut, Vector3(by.x - off.x * 1.3, y, by.y - off.y * 1.3), rng.randf_range(-PI, PI), 0.46)


## A body in its shroud lying at `at` (y its underside) turned `yaw`, its head
## to its own -x: bone, the head a knob on a pinched neck, broad at the
## shoulders and narrowing to the feet, its sides black; bound with black cord
## at the neck, the waist and the shins (one cord sometimes gone).
static func shroud(cut: HK.Cut, at: Vector3, yaw: float, length: float, rng: RandomNumberGenerator) -> void:
	var w := length * rng.randf_range(0.26, 0.3)
	var h := rng.randf_range(0.2, 0.27)
	var l := length * 0.5
	var turn := Transform2D(yaw, Vector2(at.x, at.z))
	var lean := rng.randf_range(-0.03, 0.03)
	var outline := _ring(turn, [Vector2(-l, lean), Vector2(-l + 0.05, w * 0.24), Vector2(-l + 0.2, w * 0.27), Vector2(-l + 0.3, w * 0.2),
			Vector2(-l + 0.42, w * 0.5), Vector2(0.1, w * rng.randf_range(0.42, 0.47)), Vector2(l - 0.45, w * 0.3), Vector2(l - 0.08, w * 0.2),
			Vector2(l, 0.03), Vector2(l - 0.06, -w * 0.22), Vector2(l - 0.42, -w * 0.31), Vector2(0.05, -w * rng.randf_range(0.44, 0.49)),
			Vector2(-l + 0.42, -w * 0.5), Vector2(-l + 0.3, -w * 0.19), Vector2(-l + 0.19, -w * 0.27), Vector2(-l + 0.04, -w * 0.22)])
	cut.prism(outline, at.y, at.y + h, 0.035, SHROUD, TAR)
	var cords: Array[Vector2] = [Vector2(-l + 0.3, 0.24), Vector2(rng.randf_range(-0.05, 0.18), 0.48), Vector2(l - rng.randf_range(0.32, 0.5), 0.31)]
	var gone := rng.randi_range(0, 5)
	for k in cords.size():
		if k == gone:
			continue
		var c := cords[k]
		var across := w * c.y + 0.03
		var skew := rng.randf_range(-0.05, 0.05)
		cut.beam(_p(turn, c.x - skew, at.y + h - 0.02, -across), _p(turn, c.x + skew, at.y + h - 0.02, across), 0.06, 0.07, BLACK)


## A skull lying at `at`, its face to its own +x turned by `yaw`: an oval of
## bone, the sockets and the nose cut black into it, the jaw a smaller bone
## under the face. `s` scales it (1: a man's).
static func skull(cut: HK.Cut, at: Vector3, yaw: float, s: float) -> void:
	var turn := Transform2D(yaw, Vector2(at.x, at.z))
	var pts: Array = []
	for k in 10:
		var a := TAU * float(k) / 10.0
		pts.append(Vector2(cos(a) * 0.13 * (1.0 if cos(a) < 0.0 else 0.92), sin(a) * 0.105) * s)
	var top := at.y + 0.15 * s
	cut.prism(_ring(turn, pts), at.y, top, 0.03 * s, BONE, BONE)
	cut.prism(_ring(turn, [Vector2(0.06, -0.06) * s, Vector2(0.17, -0.045) * s, Vector2(0.17, 0.045) * s, Vector2(0.06, 0.06) * s]),
			at.y, at.y + 0.07 * s, 0.01, BONE, GREY)
	for side: float in [-1.0, 1.0]:
		var c := Vector2(0.055, side * 0.042) * s
		var e := 0.03 * s
		cut.quad(_p(turn, c.x - e, top + 0.004, c.y - e), _p(turn, c.x + e, top + 0.004, c.y - e * 0.8),
				_p(turn, c.x + e * 0.9, top + 0.004, c.y + e), _p(turn, c.x - e * 0.8, top + 0.004, c.y + e * 0.9), Vector3.UP, BLACK)
	cut.tri(_p(turn, 0.09 * s, top + 0.004, -0.014 * s), _p(turn, 0.09 * s, top + 0.004, 0.014 * s), _p(turn, 0.12 * s, top + 0.004, 0.0), Vector3.UP, BLACK)


## A long bone lying at `at` turned `yaw`: a bone shaft, its knuckled ends.
static func long_bone(cut: HK.Cut, at: Vector3, yaw: float, length: float) -> void:
	var turn := Transform2D(yaw, Vector2(at.x, at.z))
	var a := _p(turn, -length * 0.5, at.y + 0.04, 0.0)
	var b := _p(turn, length * 0.5, at.y + 0.04, 0.0)
	cut.beam(a, b, 0.05, 0.05, BONE)
	for end: Vector3 in [a, b]:
		for side: float in [-1.0, 1.0]:
			var off := _p(turn, 0.0, 0.0, side * 0.03) - _p(turn, 0.0, 0.0, 0.0)
			cut.post(end + off - Vector3.UP * 0.04, 0.035, 0.08, 6, BONE, BONE)


## What lies about a pit's mouth: the earth thrown out in clods at two or three
## places, lime spilt on the lip at two or three others, none where a plank
## lands (`planks`: their x).
static func lip(cut: HK.Cut, r: Rect2, mouth: Dictionary, planks: Array, cam: float, rng: RandomNumberGenerator) -> void:
	var ring: PackedVector2Array = mouth["ring"]
	var n := ring.size()
	var clear := func(q: Vector2) -> bool:
		for x: float in planks:
			if absf(q.x - x) < 1.6:
				return false
		return true
	for k in rng.randi_range(2, 3):
		for attempt in 8:
			var q := ring[rng.randi_range(0, n - 1)]
			if not clear.call(q):
				continue
			var out := _outward(r, q)
			for j in rng.randi_range(2, 4):
				var c := q + out * rng.randf_range(0.12, 0.6) + out.orthogonal() * rng.randf_range(-0.6, 0.6)
				_clod(cut, c, rng.randf_range(0.1, 0.24), rng)
			break
	for k in rng.randi_range(2, 3):
		for attempt in 8:
			var i := rng.randi_range(0, n - 1)
			var m := rng.randi_range(2, 3)
			var last := ring[(i + m) % n]
			if not clear.call(ring[i]) or not clear.call(last):
				continue
			var out := _outward(r, ring[(i + m / 2) % n])
			var inner := PackedVector2Array()
			var outer := PackedVector2Array()
			for j in m + 1:
				var q := ring[(i + j) % n] + out * 0.03
				inner.append(q)
				var reach := 0.08 if j == 0 or j == m else rng.randf_range(0.22, 0.65)
				outer.append(q + out * reach + out.orthogonal() * rng.randf_range(-0.12, 0.12))
			outer.reverse()
			inner.append_array(outer)
			cut.floor_at(inner, 0.013, LIME)
			for j in rng.randi_range(1, 2):
				var c := ring[(i + rng.randi_range(1, m)) % n] + out * rng.randf_range(0.15, 0.35)
				var pts: Array = []
				var s := rng.randf_range(0.07, 0.13)
				for e in 6:
					var a := TAU * float(e) / 6.0
					pts.append(Vector2(cos(a), sin(a)) * s * rng.randf_range(0.75, 1.2))
				cut.prism(_ring(Transform2D(rng.randf_range(0.0, PI), c), pts), 0.0, rng.randf_range(0.05, 0.09), 0.02, LIME, GREY)
			break


## The way out of `r` from a point on its mouth: off the side it lies nearest.
static func _outward(r: Rect2, q: Vector2) -> Vector2:
	var gaps := [q.y - r.position.y, r.end.x - q.x, r.end.y - q.y, q.x - r.position.x]
	var outs := [Vector2(0.0, -1.0), Vector2(1.0, 0.0), Vector2(0.0, 1.0), Vector2(-1.0, 0.0)]
	return outs[gaps.find(gaps.min())]


## A clod of earth: a black lump on its own ground.
static func _clod(cut: HK.Cut, c: Vector2, s: float, rng: RandomNumberGenerator) -> void:
	var pts: Array = []
	for e in 6:
		var a := TAU * float(e) / 6.0 + rng.randf_range(-0.2, 0.2)
		pts.append(Vector2(cos(a), sin(a) * rng.randf_range(0.6, 1.0)) * s * rng.randf_range(0.75, 1.15))
	cut.prism(_ring(Transform2D(rng.randf_range(0.0, PI), c), pts), -0.02, s * rng.randf_range(0.5, 0.8), s * 0.25, EARTH, TAR)


## A plank across a pit at x from z0 to z1, resting on both banks.
static func plank(cut: HK.Cut, x: float, z0: float, z1: float, rng: RandomNumberGenerator) -> void:
	HK.gangplank(cut, x, z0 - 0.55, z1 + 0.55, 0.075, 0.075, 1.8, rng)
	# A sleeper under each end, bedded in the lime.
	for z: float in [z0 - 0.35, z1 + 0.35]:
		cut.beam(Vector3(x - 1.05, 0.02, z), Vector3(x + 1.05, 0.02, z + rng.randf_range(-0.06, 0.06)), 0.16, 0.08, TAR, BONE)


# ---------------------------------------------------------------- earth and tools
## Where a heap's rings stand: (how far in toward its ridge, how high a share).
const HEAP_RINGS: Array[Vector2] = [Vector2(1.0, 0.0), Vector2(0.8, 0.42), Vector2(0.56, 0.72), Vector2(0.32, 0.92), Vector2(0.1, 1.0)]


## A heap of earth round `at` turned `yaw`, `size` across (x along its ridge)
## and `h` high: a lumpy foot rising in rings to its ridge, the lowest ring
## `side`, the rest `top`. `square` above 2 blunts the foot toward a
## rectangle with its corners rounded (a grave's). Its foot, in its own frame.
static func heap(cut: HK.Cut, at: Vector2, size: Vector2, yaw: float, h: float, side: Color, top: Color, rng: RandomNumberGenerator,
		square := 2.0) -> Array[Vector2]:
	var turn := Transform2D(yaw, at)
	var n := 16
	var foot: Array[Vector2] = []
	for k in n:
		var a := TAU * float(k) / n + rng.randf_range(-0.09, 0.09)
		var c := cos(a)
		var s := sin(a)
		var q := Vector2(signf(c) * pow(absf(c), 2.0 / square), signf(s) * pow(absf(s), 2.0 / square))
		foot.append(q * size * 0.5 * rng.randf_range(0.88, 1.08))
	var ridge := maxf(size.x - size.y, 0.0) * 0.5
	var rows: Array = []
	for ring: Vector2 in HEAP_RINGS:
		var row: Array[Vector3] = []
		for q in foot:
			var spine := Vector2(clampf(q.x, -ridge, ridge), 0.0)
			var p := spine + (q - spine) * ring.x
			row.append(_p(turn, p.x, h * ring.y, p.y))
		rows.append(row)
	for j in HEAP_RINGS.size() - 1:
		var lower: Array[Vector3] = rows[j]
		var upper: Array[Vector3] = rows[j + 1]
		for k in n:
			var k1 := (k + 1) % n
			var q := (foot[k] + foot[k1]) * 0.5
			var o := turn.basis_xform(q - Vector2(clampf(q.x, -ridge, ridge), 0.0))
			cut.quad(lower[k], lower[k1], upper[k1], upper[k], Vector3(o.x, o.length() * 0.6 + 0.05, o.y), side if j == 0 else top)
	var cap := PackedVector2Array()
	for p: Vector3 in rows[HEAP_RINGS.size() - 1]:
		cap.append(Vector2(p.x, p.z))
	cut.floor_at(cap, h, top)
	return foot


## The height of a heap (heap()) over a point `q` of its own frame.
static func _heap_y(q: Vector2, size: Vector2, h: float) -> float:
	var ridge := maxf(size.x - size.y, 0.0) * 0.5
	var d := q - Vector2(clampf(q.x, -ridge, ridge), 0.0)
	var ax := maxf(size.x * 0.5 - ridge, 0.05)
	var az := size.y * 0.5
	var s := sqrt(pow(d.x / ax, 2.0) + pow(d.y / az, 2.0))
	for j in range(HEAP_RINGS.size() - 1, 0, -1):
		if s <= HEAP_RINGS[j].x:
			return h
		if s <= HEAP_RINGS[j - 1].x:
			var t := (s - HEAP_RINGS[j].x) / (HEAP_RINGS[j - 1].x - HEAP_RINGS[j].x)
			return h * lerpf(HEAP_RINGS[j].y, HEAP_RINGS[j - 1].y, t)
	return 0.0


## How high a heap stands at `s` of the way from its ridge to its foot
## (HEAP_RINGS, between its rings as its faces run).
static func _ring_y(s: float, h: float) -> float:
	for j in HEAP_RINGS.size() - 1:
		var a: Vector2 = HEAP_RINGS[j]
		var b: Vector2 = HEAP_RINGS[j + 1]
		if s >= b.x:
			return h * lerpf(b.y, a.y, clampf((s - b.x) / (a.x - b.x), 0.0, 1.0))
	return h


## The light on a heap, as the knife lifts it: one bone shape on the turn of
## its foot toward the sun and the camera (the sun lies at the camera's left),
## fattest where the foot faces them, dying round the ends into black, a black
## edge left under it at the foot; broken into `pieces`, each tapering to
## nothing. The ridge and the far shoulder stay black. (A crest sliver read as a
## bean, strokes hung from it as a jaw, ribs across it as teeth.) `foot` is
## heap()'s; `deep` the shape's greatest reach up the shoulder, a share of the
## way to the ridge.
static func _heap_light(cut: HK.Cut, at: Vector2, foot: Array[Vector2], size: Vector2, yaw: float, h: float, cam: float, pieces: int,
		deep: float, rng: RandomNumberGenerator) -> void:
	var turn := Transform2D(yaw, at)
	var light := lit(cam)
	var dir := turn.basis_xform_inv(Vector2(-cam, cam)).normalized()
	var ridge := maxf(size.x - size.y, 0.0) * 0.5
	var n := foot.size()
	var split := 3
	var outer := 0.74
	# Every sample round the foot: where it lies at the rim's ring and how far
	# toward the ridge the light reaches there.
	var spine_of := func(q: Vector2) -> Vector2:
		return Vector2(clampf(q.x, -ridge, ridge), 0.0)
	var at_ring := func(k: int, t: float, s: float) -> Vector3:
		var a: Vector2 = foot[k]
		var b: Vector2 = foot[(k + 1) % n]
		var sa: Vector2 = spine_of.call(a)
		var sb: Vector2 = spine_of.call(b)
		var p := (sa + (a - sa) * s).lerp(sb + (b - sb) * s, t)
		return _p(turn, p.x, _ring_y(s, h) + 0.03, p.y)
	# Fattest where the foot both faces the light and lies furthest toward it:
	# along a straight side it dies away from the lit end.
	var reach: Array[float] = []
	var toward: Array[float] = []
	var start := 0
	var worst := 2.0
	var near := INF
	var far := -INF
	for i in n * split:
		var k := i / split
		var t := float(i % split) / split
		var q: Vector2 = foot[k].lerp(foot[(k + 1) % n], t)
		var spine: Vector2 = spine_of.call(q)
		var facing := (q - spine).normalized().dot(dir)
		reach.append(clampf((facing - 0.05) / 0.95, 0.0, 1.0))
		toward.append(q.dot(dir))
		near = minf(near, q.dot(dir))
		far = maxf(far, q.dot(dir))
		if facing < worst:
			worst = facing
			start = i
	for i in reach.size():
		reach[i] *= pow((toward[i] - near) / maxf(far - near, 0.01), 2.2)
	# The lit run, from the sample facing furthest away round to it again.
	var run: Array[int] = []
	for j in n * split:
		var i := (start + j) % (n * split)
		if reach[i] > 0.0:
			run.append(i)
	if run.size() < 4:
		return
	var cuts: Array[int] = [0]
	for p in range(1, pieces):
		cuts.append(int(run.size() * (float(p) + rng.randf_range(-0.2, 0.2)) / pieces))
	cuts.append(run.size())
	for p in pieces:
		var a := cuts[p] + (1 if p > 0 else 0)
		var b := cuts[p + 1] - (1 if p < pieces - 1 else 0)
		if b - a < 3:
			continue
		var depth := deep * rng.randf_range(0.85, 1.1)
		var prev_out := Vector3.ZERO
		var prev_in := Vector3.ZERO
		for j in range(a, b):
			var i := run[j]
			var t := float(j - a) / float(b - 1 - a)
			var w := depth * pow(reach[i], 0.7) * pow(sin(PI * t), 0.45) * rng.randf_range(0.85, 1.08)
			var k := i / split
			var f := float(i % split) / split
			var o: Vector3 = at_ring.call(k, f, outer)
			var inn: Vector3 = at_ring.call(k, f, maxf(outer - w, 0.12))
			if j > a:
				lit_quad(cut, prev_out, o, inn, prev_in, Vector3.UP, light, BONE)
			prev_out = o
			prev_in = inn


## Clods thrown round a heap's foot.
static func _clods(cut: HK.Cut, at: Vector2, size: Vector2, yaw: float, count: int, rng: RandomNumberGenerator) -> void:
	var turn := Transform2D(yaw, at)
	for k in count:
		var a := rng.randf_range(0.0, TAU)
		var q := Vector2(cos(a) * size.x * 0.5, sin(a) * size.y * 0.5) * rng.randf_range(1.08, 1.35)
		_clod(cut, turn * q, rng.randf_range(0.08, 0.2), rng)


## Earth thrown from a pit: a long black heap with a lesser one shouldered
## against an end, clods about its foot, the light along both (_heap_light);
## a spade left in it.
static func mound(cut: HK.Cut, at: Vector2, size: Vector2, yaw: float, cam: float, rng: RandomNumberGenerator, with_spade := false) -> void:
	var h := clampf(size.y * 0.5, 0.45, 0.78)
	var foot := heap(cut, at, size, yaw, h, TAR, EARTH, rng)
	var end := 1.0 if rng.randf() < 0.5 else -1.0
	var s2 := size * Vector2(rng.randf_range(0.4, 0.52), rng.randf_range(0.72, 0.88))
	var at2 := at + Vector2(cos(yaw), sin(yaw)) * end * size.x * rng.randf_range(0.34, 0.42) \
			+ Vector2(-sin(yaw), cos(yaw)) * rng.randf_range(-0.14, 0.14) * size.y
	var yaw2 := yaw + rng.randf_range(-0.45, 0.45)
	var h2 := h * rng.randf_range(0.58, 0.75)
	var foot2 := heap(cut, at2, s2, yaw2, h2, TAR, EARTH, rng)
	_heap_light(cut, at, foot, size, yaw, h, cam, 2, rng.randf_range(0.3, 0.36), rng)
	_heap_light(cut, at2, foot2, s2, yaw2, h2, cam, 1, rng.randf_range(0.28, 0.34), rng)
	_clods(cut, at, size, yaw, rng.randi_range(4, 7), rng)
	if with_spade:
		var x := size.x * rng.randf_range(0.12, 0.25) * -end
		var turn := Transform2D(yaw, at)
		spade(cut, _p(turn, x, _heap_y(Vector2(x, 0.0), size, h) - 0.14, 0.0), yaw + rng.randf_range(0.6, 1.2), 0.32)


## A spade stood in the earth at `base`, leaning `lean` radians over towards
## `yaw`: its black blade half sunk, the handle bone where hands wore it, a black T.
static func spade(cut: HK.Cut, base: Vector3, yaw: float, lean: float) -> void:
	var dir := Vector3(sin(lean) * cos(yaw), cos(lean), sin(lean) * sin(yaw))
	var top := base + dir * 1.25
	var across := dir.cross(Vector3.UP).normalized()
	cut.beam(base - dir * 0.08, base + dir * 0.24, 0.24, 0.035, TAR)
	cut.beam(base + dir * 0.24, top, 0.06, 0.06, PLANK)
	cut.beam(top - across * 0.12, top + across * 0.12, 0.06, 0.06, TAR)


## A mattock leant against something at `base`: its handle bone, its head black.
static func mattock(cut: HK.Cut, base: Vector3, yaw: float, lean: float) -> void:
	var dir := Vector3(sin(lean) * cos(yaw), cos(lean), sin(lean) * sin(yaw))
	var head := base + dir * 1.1
	var across := dir.cross(Vector3.UP).normalized().cross(dir).normalized()
	cut.beam(base, head, 0.06, 0.06, PLANK)
	cut.beam(head - across * 0.4, head + across * 0.32 + dir * 0.06, 0.08, 0.06, TAR)


## Sacks of lime: pale lumps, black ties, one slumped and split with its lime
## spilt on the earth.
static func sacks(cut: HK.Cut, at: Vector2, count: int, rng: RandomNumberGenerator) -> void:
	for k in count:
		var c := at + Vector2(rng.randf_range(-0.2, 0.2) + (k % 3) * 0.62 - 0.6, rng.randf_range(-0.12, 0.12) + floorf(k / 3.0) * 0.55)
		var turn := Transform2D(rng.randf_range(-0.6, 0.6), c)
		var slumped := k == count - 1
		var lx := 0.38 if not slumped else 0.46
		var lz := 0.25 if not slumped else 0.3
		var pts: Array = []
		for j in 8:
			var a := TAU * float(j) / 8.0
			pts.append(Vector2(cos(a) * lx, sin(a) * lz) * rng.randf_range(0.88, 1.08))
		var h := rng.randf_range(0.3, 0.38) if not slumped else 0.2
		cut.prism(_ring(turn, pts), 0.0, h, 0.09, LIME, GREY)
		cut.post(_p(turn, -lx * 0.85, h * 0.45, 0.0), 0.06, 0.08, 6, BLACK, BLACK)
		if slumped:
			var spill: Array = []
			for j in 9:
				var a := TAU * float(j) / 9.0
				spill.append(Vector2(lx + 0.35 + cos(a) * rng.randf_range(0.25, 0.5), sin(a) * rng.randf_range(0.2, 0.42)))
			var ring := _ring(turn, spill)
			cut.floor_at(ring, 0.012, LIME)


## A barrow of lime: a black tray on one wheel, its load bone, the handles out
## behind on two legs.
static func barrow(cut: HK.Cut, at: Vector2, yaw: float, cam: float, rng: RandomNumberGenerator) -> void:
	var turn := Transform2D(yaw, at)
	cut.prism(_ring(turn, [Vector2(-0.55, -0.33), Vector2(0.32, -0.27), Vector2(0.5, 0.0), Vector2(0.32, 0.27), Vector2(-0.55, 0.33)]),
			0.3, 0.64, 0.0, TAR, TAR)
	cut.prism(_ring(turn, [Vector2(-0.48, -0.25), Vector2(0.25, -0.2), Vector2(0.38, 0.0), Vector2(0.25, 0.21), Vector2(-0.48, 0.26)]),
			0.62, 0.7, 0.07, LIME, GREY)
	var axle := _p(turn, 0.0, 0.0, 1.0) - _p(turn, 0.0, 0.0, 0.0)
	wheel(cut, _p(turn, 0.62, 0.23, 0.0), 0.23, axle, 5, cam)
	for side: float in [-1.0, 1.0]:
		cut.beam(_p(turn, -0.45, 0.32, side * 0.24), _p(turn, -0.47, 0.0, side * 0.26), 0.06, 0.06, TAR)
		cut.beam(_p(turn, -0.3, 0.42, side * 0.25), _p(turn, -1.2, 0.5, side * 0.31), 0.06, 0.06, TAR)
		cut.beam(_p(turn, 0.3, 0.4, side * 0.22), _p(turn, 0.62, 0.23, side * 0.05), 0.05, 0.05, TAR)


## A wheel with its hub at `c` and its axle along `axle`: a black rim of
## felloes, spokes and the hub; along the top of the rim's camera face the
## light, a bone sliver dying at both ends.
static func wheel(cut: HK.Cut, c: Vector3, r: float, axle: Vector3, spokes: int, cam: float) -> void:
	var ax := axle.normalized()
	var along := ax.cross(Vector3.UP).normalized()
	var n := 14
	for k in n:
		var a0 := TAU * float(k) / n
		var a1 := TAU * float(k + 1) / n
		cut.beam(c + (along * cos(a0) + Vector3.UP * sin(a0)) * r, c + (along * cos(a1) + Vector3.UP * sin(a1)) * r, 0.08, r * 0.17, TAR)
	for k in spokes:
		var a := TAU * float(k) / spokes + 0.3
		cut.beam(c, c + (along * cos(a) + Vector3.UP * sin(a)) * r * 0.93, 0.05, 0.05, TAR)
	cut.beam(c - ax * 0.1, c + ax * 0.1, r * 0.3, r * 0.3, TAR)
	# The light on the rim's face toward the camera.
	var face := ax * (0.045 if ax.dot(Vector3(0.0, 0.0, cam)) >= 0.0 else -0.045)
	var toward := face.normalized()
	var m := 7
	for k in m:
		var t0 := float(k) / m
		var t1 := float(k + 1) / m
		var a0 := lerpf(0.35, 2.1, t0)
		var a1 := lerpf(0.35, 2.1, t1)
		var w0 := sin(t0 * PI) * r * 0.11
		var w1 := sin(t1 * PI) * r * 0.11
		var d0 := along * cos(a0) + Vector3.UP * sin(a0)
		var d1 := along * cos(a1) + Vector3.UP * sin(a1)
		cut.quad(c + face + d0 * (r + 0.01), c + face + d1 * (r + 0.01), c + face + d1 * (r + 0.01 - w1), c + face + d0 * (r + 0.01 - w0), toward, BONE)


## The dead-cart: a black bed on two great wheels, its shafts down on the
## earth in front, the top board of each side catching the light, the dead
## piled in it in their shrouds.
static func dead_cart(cut: HK.Cut, at: Vector2, yaw: float, cam: float, load: int, rng: RandomNumberGenerator) -> void:
	var turn := Transform2D(yaw, at)
	var bed := 0.64
	cut.prism(_ring(turn, [Vector2(-1.25, -0.62), Vector2(1.0, -0.62), Vector2(1.0, 0.62), Vector2(-1.25, 0.62)]), bed, bed + 0.1, 0.0, TAR, TAR)
	for side: float in [-1.0, 1.0]:
		var z := side * 0.6
		cut.prism(_ring(turn, [Vector2(-1.25, z - 0.04), Vector2(1.0, z - 0.04), Vector2(1.0, z + 0.04), Vector2(-1.25, z + 0.04)]),
				bed + 0.1, bed + 0.42, 0.0, PLANK, TAR)
		cut.beam(_p(turn, 1.0, bed + 0.06, side * 0.42), _p(turn, 2.75, 0.06, side * 0.36), 0.09, 0.09, TAR)
		cut.beam(_p(turn, -1.1, bed - 0.02, side * 0.55), _p(turn, -1.1, bed + 0.46, side * 0.55), 0.08, 0.08, TAR)
		cut.beam(_p(turn, 0.86, bed - 0.02, side * 0.55), _p(turn, 0.86, bed + 0.46, side * 0.55), 0.08, 0.08, TAR)
	cut.prism(_ring(turn, [Vector2(0.96, -0.6), Vector2(1.04, -0.6), Vector2(1.04, 0.6), Vector2(0.96, 0.6)]), bed + 0.1, bed + 0.36, 0.0, PLANK, TAR)
	var axle := _p(turn, 0.0, 0.0, 1.0) - _p(turn, 0.0, 0.0, 0.0)
	for side: float in [-1.0, 1.0]:
		wheel(cut, _p(turn, -0.12, 0.62, side * 0.8), 0.62, axle, 8, cam)
	cut.beam(_p(turn, -0.12, 0.62, -0.88), _p(turn, -0.12, 0.62, 0.88), 0.12, 0.12, TAR)
	# The dead: lying along the bed, one across the top.
	var lying := mini(load, 3)
	for k in lying:
		var z := (float(k) - (lying - 1) * 0.5) * 0.36
		shroud(cut, _p(turn, -0.12 + rng.randf_range(-0.1, 0.1), bed + 0.1, z), yaw + rng.randf_range(-0.08, 0.08), rng.randf_range(1.5, 1.7), rng)
	if load > 3:
		shroud(cut, _p(turn, -0.2, bed + 0.33, 0.05), yaw + PI * 0.5 + rng.randf_range(-0.3, 0.3), 1.55, rng)


## A bier: two black poles, slats across them, four short legs, a shroud on it
## when it is laden.
static func bier(cut: HK.Cut, at: Vector2, yaw: float, laden: bool, rng: RandomNumberGenerator) -> void:
	var turn := Transform2D(yaw, at)
	for side: float in [-1.0, 1.0]:
		cut.beam(_p(turn, -1.3, 0.44, side * 0.33), _p(turn, 1.3, 0.44, side * 0.33), 0.08, 0.08, TAR, BONE)
		for end: float in [-0.95, 0.95]:
			cut.post(_p(turn, end, 0.0, side * 0.33), 0.04, 0.42, 5, TAR, TAR)
	var x := -0.9 + rng.randf_range(0.0, 0.1)
	while x < 0.95:
		cut.beam(_p(turn, x, 0.49, -0.38), _p(turn, x + rng.randf_range(-0.04, 0.04), 0.49, 0.38), 0.13, 0.03, PLANK, TAR)
		x += rng.randf_range(0.28, 0.42)
	if laden:
		shroud(cut, _p(turn, 0.0, 0.51, 0.0), yaw + rng.randf_range(-0.05, 0.05), 1.7, rng)


# ---------------------------------------------------------------- the graves
## A wooden cross planted at `base`: black, its bar not quite level.
static func cross(cut: HK.Cut, base: Vector3, h: float, rng: RandomNumberGenerator) -> void:
	var lean := Vector3(rng.randf_range(-0.12, 0.12), 0.0, rng.randf_range(-0.08, 0.08))
	var top := base + Vector3.UP * h + lean
	cut.beam(base - Vector3.UP * 0.15, top, 0.09, 0.08, TAR)
	var bar := base.lerp(top, 0.72)
	var tilt := rng.randf_range(-0.05, 0.05)
	cut.beam(bar + Vector3(-0.3, tilt, 0.0), bar + Vector3(0.3, -tilt, 0.0), 0.08, 0.08, TAR)


## A grave: a heap of earth along the dead, blunt at its ends and lumpy, its
## cross or its stake at the head. A fresh one high, clods by it, the light
## on the turn of its foot toward the sun (_heap_light); an old one sunk low,
## its light short, its cross sometimes gone to a stump.
static func grave(cut: HK.Cut, at: Vector2, yaw: float, fresh: bool, cam: float, rng: RandomNumberGenerator) -> void:
	var turn := Transform2D(yaw, at)
	var size := Vector2(rng.randf_range(1.7, 2.1), rng.randf_range(0.7, 0.9))
	if fresh:
		var h := rng.randf_range(0.3, 0.4)
		var foot := heap(cut, at, size, yaw, h, TAR, EARTH, rng, 3.2)
		_heap_light(cut, at, foot, size, yaw, h, cam, 1, rng.randf_range(0.5, 0.6), rng)
		_clods(cut, at, size, yaw, rng.randi_range(2, 4), rng)
	else:
		var low := size * Vector2(0.95, 0.88)
		var h := rng.randf_range(0.13, 0.18)
		var foot := heap(cut, at, low, yaw, h, TAR, EARTH, rng, 2.8)
		_heap_light(cut, at, foot, low, yaw, h, cam, 1, rng.randf_range(0.22, 0.3), rng)
	var head := _p(turn, -size.x * 0.5 - 0.06, 0.0, rng.randf_range(-0.08, 0.08))
	var mark := rng.randf()
	if not fresh and mark < 0.25:
		stake(cut, head, rng.randf_range(0.3, 0.45), cam, rng)
	elif mark < 0.82:
		cross(cut, head, rng.randf_range(0.95, 1.25), rng)
	else:
		stake(cut, head, 0.9, cam, rng, true)


## A stake driven into the ground, its top cut to a point; a rag tied on it
## hanging on the camera's side.
static func stake(cut: HK.Cut, base: Vector3, h: float, cam: float, rng: RandomNumberGenerator, rag := false) -> void:
	var lean := Vector3(rng.randf_range(-0.1, 0.1), 0.0, rng.randf_range(-0.1, 0.1))
	var top := base + Vector3.UP * h + lean
	cut.beam(base - Vector3.UP * 0.1, top, 0.1, 0.1, TAR)
	cut.post(top, 0.07, 0.2, 4, TAR, TAR, 0.0)
	if rag:
		var at := base.lerp(top, 0.82)
		cut.quad(at + Vector3(0.05, 0.03, 0.06 * cam), at + Vector3(0.12, -0.02, 0.07 * cam), at + Vector3(0.18, -0.42, 0.1 * cam),
				at + Vector3(0.07, -0.3, 0.08 * cam), Vector3(0, 0, cam), SHROUD)


## Bones stacked like cordwood: a black mass faced with the knuckled ends of
## long bones in broken rows, the skulls along its top looking out.
static func bone_stack(cut: HK.Cut, at: Vector2, length: float, cam: float, skulls: int, rng: RandomNumberGenerator) -> void:
	var h := 0.86
	cut.block(at.x - length * 0.5, at.x + length * 0.5, at.y - 0.4, at.y + 0.4, 0.0, h, TAR, TAR, 0.02)
	var face := at.y + cam * 0.42
	var toward := Vector3(0.0, 0.0, cam)
	for row: float in [0.16, 0.42, 0.66]:
		var x := at.x - length * 0.5 + rng.randf_range(0.1, 0.4)
		while x < at.x + length * 0.5 - 0.15:
			if rng.randf() > 0.35:
				var s := rng.randf_range(0.055, 0.085)
				var y := row + rng.randf_range(-0.05, 0.05)
				for side: float in [-1.0, 1.0]:
					var c := Vector3(x + side * s * 0.8, y, face)
					cut.quad(c + Vector3(-s, -s, 0.0), c + Vector3(s, -s * 0.8, 0.0), c + Vector3(s * 0.9, s, 0.0), c + Vector3(-s * 0.8, s * 0.9, 0.0), toward, BONE)
			x += rng.randf_range(0.32, 0.62)
	var x := at.x - length * 0.5 + rng.randf_range(0.1, 0.25)
	var step := (length - 0.3) / maxf(skulls, 1)
	for k in skulls:
		var face_yaw := (PI * 0.5 if cam > 0.0 else -PI * 0.5) + rng.randf_range(-0.4, 0.4)
		skull(cut, Vector3(x + rng.randf_range(0.0, step * 0.3), h, at.y + rng.randf_range(-0.18, 0.18)), face_yaw, rng.randf_range(1.05, 1.3))
		x += step * rng.randf_range(0.75, 1.2)


# ---------------------------------------------------------------- fire
## A pyre: a crib of logs laid crossways in `layers`, black, their ends bone
## where the saw cut them; a floor of logs over it and the dead on it in their
## shrouds. Returns the height of the floor the dead lie on.
static func pyre(cut: HK.Cut, at: Vector2, size: Vector2, layers: int, dead: int, burning: bool, cam: float, rng: RandomNumberGenerator) -> float:
	var y := 0.0
	for k in layers:
		var along_x := k % 2 == 0
		var span := size.x if along_x else size.y
		var across := size.y if along_x else size.x
		var count := 3 if across > 1.9 else 2
		for j in count:
			var c := lerpf(-across * 0.5 + 0.13, across * 0.5 - 0.13, float(j) / (count - 1))
			var a := -span * 0.5 - rng.randf_range(0.0, 0.25)
			var b := span * 0.5 + rng.randf_range(0.0, 0.25)
			var d := rng.randf_range(0.2, 0.25)
			var ends := BONE if rng.randf() > 0.3 else GREY
			if along_x:
				cut.beam(Vector3(at.x + a, y + d * 0.5, at.y + c), Vector3(at.x + b, y + d * 0.5, at.y + c), d, d, TAR, ends)
			else:
				cut.beam(Vector3(at.x + c, y + d * 0.5, at.y + a), Vector3(at.x + c, y + d * 0.5, at.y + b), d, d, TAR, ends)
		y += 0.21
	# The floor: logs laid close along x.
	var z := -size.y * 0.5 + 0.1
	while z < size.y * 0.5 - 0.05:
		var d := rng.randf_range(0.17, 0.22)
		cut.beam(Vector3(at.x - size.x * 0.5 - rng.randf_range(0.0, 0.2), y + d * 0.5, at.y + z),
				Vector3(at.x + size.x * 0.5 + rng.randf_range(0.0, 0.2), y + d * 0.5, at.y + z), d, d, TAR, BONE if rng.randf() > 0.5 else TAR)
		z += d + 0.02
	y += 0.2
	for k in dead:
		var zz := (float(k) - (dead - 1) * 0.5) * 0.55
		shroud(cut, Vector3(at.x + rng.randf_range(-0.2, 0.2), y, at.y + zz), rng.randf_range(-0.12, 0.12), rng.randf_range(1.55, 1.75), rng)
	if burning:
		# Embers in the crib's foot on the camera side.
		for k in rng.randi_range(2, 3):
			var ex := at.x + rng.randf_range(-size.x * 0.4, size.x * 0.4)
			var ez := at.y + cam * (size.y * 0.5 - 0.15)
			cut.block(ex - 0.12, ex + 0.12, ez - 0.08, ez + 0.08, 0.02, 0.17, EMBER, BLACK)
	return y


## The ground a pyre has burnt: black under it and a little beyond, its edge
## ragged (the radius wandering, a bite here and there), and the ash blown out
## past it in flakes of grey and black, more on one side than the other.
static func scorch(cut: HK.Cut, at: Vector2, radius: float, rng: RandomNumberGenerator) -> void:
	var pts: Array = []
	var n := 26
	var r := radius * 0.58
	for k in n:
		var a := TAU * float(k) / n + rng.randf_range(-0.05, 0.05)
		r = clampf(r + radius * rng.randf_range(-0.07, 0.07), radius * 0.46, radius * 0.7)
		var bite := 0.8 if rng.randf() < 0.12 else 1.0
		pts.append(Vector2(cos(a), sin(a)) * r * bite)
	var turn := Transform2D(rng.randf_range(0.0, TAU), at)
	cut.floor_at(_ring(turn, pts), 0.01, BLACK)
	var wind := rng.randf_range(0.0, TAU)
	for k in int(radius * 5.0):
		var a := wind + rng.randf_range(-1.6, 1.6) if rng.randf() < 0.7 else rng.randf_range(0.0, TAU)
		var c := at + Vector2(cos(a), sin(a)) * radius * rng.randf_range(0.6, 1.05)
		var s := rng.randf_range(0.06, 0.2)
		var flake: Array = []
		for e in 5:
			var b := TAU * float(e) / 5.0 + rng.randf_range(-0.3, 0.3)
			flake.append(Vector2(cos(b) * s * rng.randf_range(0.6, 1.4), sin(b) * s * rng.randf_range(0.4, 0.9)))
		cut.floor_at(_ring(Transform2D(rng.randf_range(0.0, PI), c), flake), 0.011, BLACK if rng.randf() < 0.45 else ASH)


## Charred sticks lying round a pyre's foot, black.
static func charred(cut: HK.Cut, at: Vector2, radius: float, count: int, rng: RandomNumberGenerator) -> void:
	for k in count:
		var a := rng.randf_range(0.0, TAU)
		var c := at + Vector2(cos(a), sin(a)) * radius * rng.randf_range(0.7, 1.0)
		var turn := rng.randf_range(0.0, PI)
		var l := rng.randf_range(0.35, 0.8)
		var d := Vector2(cos(turn), sin(turn)) * l * 0.5
		cut.beam(Vector3(c.x - d.x, 0.05, c.y - d.y), Vector3(c.x + d.x, 0.05, c.y + d.y), 0.1, 0.1, TAR, GREY)


# ---------------------------------------------------------------- standing timber
## The gibbet: a tall black post on its struts, the arm and its brace, an iron
## cage hung from the arm by a chain, the dead in it a bone shape behind bars.
static func gibbet(cut: HK.Cut, at: Vector2, cam: float, rng: RandomNumberGenerator) -> void:
	var x := at.x
	var z := at.y
	cut.beam(Vector3(x, -0.2, z), Vector3(x, 4.0, z), 0.26, 0.26, TAR, BONE)
	for side: float in [-1.0, 1.0]:
		cut.beam(Vector3(x + side * 0.85, 0.0, z), Vector3(x + side * 0.08, 1.0, z), 0.14, 0.14, TAR)
	cut.beam(Vector3(x - 0.15, 3.8, z), Vector3(x + 1.75, 3.86, z), 0.2, 0.2, TAR, BONE)
	cut.beam(Vector3(x + 0.08, 2.95, z), Vector3(x + 0.95, 3.75, z), 0.13, 0.13, TAR)
	var hang := Vector3(x + 1.55, 3.74, z)
	HK.rope(cut, hang, hang + Vector3(0.02, -0.75, 0.0), 0.0, TAR, 0.05)
	var top := 2.98
	var bottom := 1.45
	var c := Vector3(x + 1.57, 0.0, z)
	var n := 9
	var r := 0.36
	for k in n:
		var a0 := TAU * float(k) / n
		var a1 := TAU * float(k + 1) / n
		for y: float in [top, bottom, lerpf(bottom, top, 0.55)]:
			cut.beam(c + Vector3(cos(a0) * r, y, sin(a0) * r), c + Vector3(cos(a1) * r, y, sin(a1) * r), 0.05, 0.06, TAR)
		if k % 3 != 1 or rng.randf() < 0.5:
			cut.beam(c + Vector3(cos(a0) * r, bottom, sin(a0) * r), c + Vector3(cos(a0) * r * 0.92, top, sin(a0) * r * 0.92), 0.045, 0.045, TAR)
	cut.beam(c + Vector3(0.0, top, 0.0), c + Vector3(0.02, top + 0.3, 0.0), 0.06, 0.06, TAR)
	# The dead inside, slumped, the skull fallen forward toward the camera.
	cut.post(c + Vector3(0.0, bottom + 0.05, 0.0), 0.2, 1.0, 7, SHROUD, SHROUD, 0.14)
	skull(cut, c + Vector3(0.0, bottom + 1.06, cam * 0.06), PI * 0.5 * cam, 1.05)


## The pits' bell: two black posts on their struts and a beam across them,
## the bell hung under it black with its lip bone, its rope down.
static func bell_post(cut: HK.Cut, at: Vector2, cam: float, rng: RandomNumberGenerator) -> void:
	var x := at.x
	var z := at.y
	for side: float in [-1.0, 1.0]:
		cut.beam(Vector3(x + side * 0.75, -0.2, z), Vector3(x + side * 0.75 + rng.randf_range(-0.04, 0.04), 2.85, z), 0.18, 0.18, TAR)
		cut.beam(Vector3(x + side * 1.05, 0.0, z), Vector3(x + side * 0.78, 0.8, z), 0.1, 0.1, TAR)
	cut.beam(Vector3(x - 1.0, 2.75, z), Vector3(x + 1.0, 2.79, z), 0.2, 0.2, TAR, BONE)
	cut.beam(Vector3(x, 2.65, z), Vector3(x, 2.4, z), 0.1, 0.1, TAR)
	cut.post(Vector3(x, 1.88, z), 0.36, 0.55, 12, TAR, TAR, 0.17)
	cut.post(Vector3(x, 1.84, z), 0.38, 0.05, 12, BONE, BONE)
	HK.rope(cut, Vector3(x + 0.05, 1.86, z), Vector3(x + 0.25, 0.35, z + cam * 0.25), 0.04, BONE, 0.045)


## A roof of boards from its ridge (r0 to r1) down to its eave `drop` away, its
## underside black. The slope the camera sees is the light: bone boards, the
## board ends ragged along the eave, black where boards meet in gouges run up
## from the eave, other lengths, stopped short of the ridge; the other slope is
## black.
static func _roof(cut: HK.Cut, r0: Vector3, r1: Vector3, drop: Vector3, lit_side: bool, cam: float, rng: RandomNumberGenerator) -> void:
	var up := (r1 - r0).cross(drop)
	if up.y < 0.0:
		up = -up
	cut.quad(r0 - Vector3.UP * 0.05, r1 - Vector3.UP * 0.05, r1 + drop - Vector3.UP * 0.05, r0 + drop - Vector3.UP * 0.05, -up, BLACK)
	if not lit_side:
		cut.quad(r0, r1, r1 + drop, r0 + drop, up, TAR)
		return
	var light := lit(cam)
	var length := r0.distance_to(r1)
	var along := (r1 - r0) / length
	var marks: Array[float] = [0.0]
	while marks.back() < length - 0.25:
		marks.append(minf(marks.back() + rng.randf_range(0.2, 0.42), length))
	if marks.back() < length:
		marks.append(length)
	var reach: Array[float] = []
	for s in marks:
		reach.append(rng.randf_range(0.9, 1.04))
	for i in marks.size() - 1:
		var a := marks[i]
		var b := marks[i + 1]
		lit_quad(cut, r0 + along * a, r0 + along * b, r0 + along * b + drop * reach[i + 1], r0 + along * a + drop * reach[i], up, light, PLANK)
	var off := up.normalized() * 0.012
	for i in range(1, marks.size() - 1):
		var s := marks[i]
		var w := rng.randf_range(0.06, 0.1)
		var skew := rng.randf_range(-0.04, 0.04)
		if rng.randf() < 0.62:
			# Up from the eave, stopped short of the ridge.
			var l := rng.randf_range(0.45, 0.92)
			var foot := r0 + along * s + drop * reach[i] + off
			cut.tri(foot - along * w * 0.5, foot + along * w * 0.5, r0 + along * (s + skew) + drop * reach[i] * (1.0 - l) + off, up, BLACK)
		else:
			# Down from the ridge, dying before the eave.
			var l := rng.randf_range(0.35, 0.7)
			var head := r0 + along * s + drop * 0.04 + off
			cut.tri(head - along * w * 0.5, head + along * w * 0.5, r0 + along * (s + skew) + drop * l + off, up, BLACK)
	# The shadow under the ridge beam along the slope's head, broken.
	var a := rng.randf_range(0.0, 0.3)
	while a < length - 0.2:
		var b := minf(a + rng.randf_range(0.5, 1.4), length)
		var w0 := rng.randf_range(0.04, 0.09)
		var w1 := rng.randf_range(0.04, 0.09)
		cut.quad(r0 + along * a + off, r0 + along * b + off, r0 + along * b + drop.normalized() * (0.1 + w1) + off,
				r0 + along * a + drop.normalized() * (0.1 + w0) + off, up, BLACK)
		a = b + rng.randf_range(0.15, 0.6)


## A lych-gate over the way into the graves: four black posts and their tie
## beams, a steep roof black with the light along its ridge, the ridge beam
## black with its ends bone.
static func lych_gate(cut: HK.Cut, at: Vector2, cam: float, rng: RandomNumberGenerator) -> void:
	var x := at.x
	var z := at.y
	for sx: float in [-1.3, 1.3]:
		for sz: float in [-0.7, 0.7]:
			cut.beam(Vector3(x + sx, -0.15, z + sz), Vector3(x + sx + rng.randf_range(-0.03, 0.03), 2.2, z + sz), 0.17, 0.17, TAR)
		cut.beam(Vector3(x + sx, 2.16, z - 0.9), Vector3(x + sx, 2.16, z + 0.9), 0.15, 0.15, TAR)
	for sz: float in [-0.7, 0.7]:
		cut.beam(Vector3(x - 1.55, 2.2, z + sz), Vector3(x + 1.55, 2.2, z + sz), 0.16, 0.16, TAR, BONE)
	var ridge := 3.35
	for side: float in [-1.0, 1.0]:
		_roof(cut, Vector3(x - 1.75, ridge, z), Vector3(x + 1.75, ridge, z), Vector3(0.0, 2.25 - ridge, side * 1.1), side == cam, cam, rng)
		cut.tri(Vector3(x - 1.72, ridge - 0.04, z), Vector3(x - 1.72, 2.25, z + side * 1.08), Vector3(x - 1.72, 2.25, z), Vector3(-1, 0, 0), TAR)
		cut.tri(Vector3(x + 1.72, ridge - 0.04, z), Vector3(x + 1.72, 2.25, z + side * 1.08), Vector3(x + 1.72, 2.25, z), Vector3(1, 0, 0), TAR)
	cut.beam(Vector3(x - 1.9, ridge + 0.04, z), Vector3(x + 1.9, ridge + 0.04, z), 0.12, 0.12, TAR, BONE)


## A lean-to for the diggers' tools: a black back wall, three posts in front,
## a black roof falling to the front with the light along its top; spades and
## a mattock leant in it.
static func shed(cut: HK.Cut, at: Vector2, length: float, cam: float, rng: RandomNumberGenerator) -> void:
	var x0 := at.x - length * 0.5
	var x1 := at.x + length * 0.5
	var back := at.y - cam * 0.85
	var front := at.y + cam * 0.85
	cut.block(x0, x1, minf(back, back - cam * 0.1), maxf(back, back - cam * 0.1), 0.0, 2.15, TAR, TAR)
	for k in 3:
		var px := lerpf(x0 + 0.1, x1 - 0.1, k * 0.5)
		cut.beam(Vector3(px, -0.1, front), Vector3(px + rng.randf_range(-0.04, 0.04), 1.72, front), 0.13, 0.13, TAR)
	cut.beam(Vector3(x0 - 0.1, 1.72, front), Vector3(x1 + 0.1, 1.74, front), 0.14, 0.14, TAR, BONE)
	_roof(cut, Vector3(x0 - 0.15, 2.2, back), Vector3(x1 + 0.1, 2.2, back), Vector3(0.0, -0.4, front + cam * 0.2 - back), true, cam, rng)
	spade(cut, Vector3(at.x - length * 0.25, 0.0, back + cam * 0.25), -PI * 0.5 * cam, 0.22)
	mattock(cut, Vector3(at.x + length * 0.1, 0.0, back + cam * 0.3), -PI * 0.5 * cam, 0.25)
	spade(cut, Vector3(at.x + length * 0.32, 0.0, back + cam * 0.22), -PI * 0.5 * cam, 0.18)


# ---------------------------------------------------------------- the square's trenches
## A trench cut across open ground from a to b, shallow and walked across: a
## black slot narrowing to its ends, both its edges broken, a bite out of one
## here and there; the light along the lip of the wall that faces the camera,
## broken; the spoil thrown up beyond it in low heaps with gaps between.
static func trench(cut: HK.Cut, a: Vector2, b: Vector2, width: float, cam: float, rng: RandomNumberGenerator) -> void:
	var along := (b - a).normalized()
	var side := along.orthogonal()
	if side.y * cam < 0.0:
		side = -side   # +side is the camera's; the far edge's wall faces it
	var length := a.distance_to(b)
	var near := PackedVector2Array()
	var far := PackedVector2Array()
	var far_s: Array[float] = []
	var s := rng.randf_range(0.3, 0.5)
	while s < length - 0.3:
		var taper := sqrt(minf(1.0, minf(s, length - s) / 0.9))
		var wn := width * 0.5 * taper * rng.randf_range(0.75, 1.15)
		var wf := width * 0.5 * taper * rng.randf_range(0.75, 1.15)
		if rng.randf() < 0.2:
			wn += rng.randf_range(0.08, 0.16)
		near.append(a + along * s + side * wn)
		far.append(a + along * s - side * wf)
		far_s.append(s)
		s += rng.randf_range(0.35, 0.8)
	var outline := PackedVector2Array([a])
	outline.append_array(near)
	outline.append(b)
	var back := far.duplicate()
	back.reverse()
	outline.append_array(back)
	cut.floor_at(outline, 0.014, BLACK)
	# The light on the far wall's lip, in broken lengths.
	var light := lit(cam)
	var k := rng.randi_range(0, 1)
	while k < far.size() - 1:
		var run := mini(rng.randi_range(2, 4), far.size() - 1 - k)
		for j in run:
			var p0 := far[k + j]
			var p1 := far[k + j + 1]
			var w0 := 0.02 if j == 0 else rng.randf_range(0.08, 0.15)
			var w1 := 0.02 if j == run - 1 else rng.randf_range(0.08, 0.15)
			lit_quad(cut, Vector3(p0.x, 0.02, p0.y), Vector3(p1.x, 0.02, p1.y), Vector3(p1.x + side.x * w1, 0.02, p1.y + side.y * w1),
					Vector3(p0.x + side.x * w0, 0.02, p0.y + side.y * w0), Vector3.UP, light, BONE)
		k += run + rng.randi_range(1, 3)
	# The spoil beyond the far edge.
	var yaw := atan2(along.y, along.x)
	s = rng.randf_range(0.2, 0.8)
	while s < length - 1.2:
		var l := minf(rng.randf_range(2.0, 3.6), length - s - 0.2)
		var size := Vector2(l, rng.randf_range(0.6, 0.8))
		var c := a + along * (s + l * 0.5) - side * (width * 0.5 + size.y * 0.5 + rng.randf_range(0.06, 0.16))
		var h := rng.randf_range(0.22, 0.3)
		var turn := yaw + rng.randf_range(-0.08, 0.08)
		var foot := heap(cut, c, size, turn, h, TAR, EARTH, rng)
		_heap_light(cut, c, foot, size, turn, h, cam, 1, rng.randf_range(0.36, 0.42), rng)
		s += l + rng.randf_range(0.5, 1.2)
