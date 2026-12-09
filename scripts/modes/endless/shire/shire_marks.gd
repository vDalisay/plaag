extends RefCounted
## The Shire's thresholds as blocks in the world (docs/plan/shire.md "Art"), cut in
## code on the Harbour's page (harbour_kit.gd): one vertex-coloured ink material,
## real geometry, the page drawing every edge, the light lifted out of black faces
## in tapering slivers where the sun (from the screen's lower left) finds them.
## Every one faces south, toward the camera, so the thing bitten is seen.
##
##   town         a gatehouse door between two squat towers in a stretch of black
##                town wall, merlons along its top; roofs packed behind and a spire
##   harbour      a tall tarred net-shed at the water's edge, its door in the
##                gable end, nets hung to dry beside it and a mast behind
##   pits         the lych-gate (pits_kit.gd) with its low gates shut, the
##                churchyard wall, graves beyond and a pyre burning
##   countryside  a field gate shut in a hedge, the stooks in the stubble behind
##   nest         a burrow mouth in an earth bank, stopped with roots and earth
##   starstone    the red stone low in a ring of seven black standing stones
##
## frame(id) is what stands; leaf(id, gnawed) is what the Colony gnaws through,
## cut at `gnawed` 0..1: whole at 0, its boards bitten off from below and the
## fresh wood showing bone where the teeth went, more of them gone at each step,
## nothing left at 1 but stumps and the black of the way in. The Starstone keeps
## its stone; its gnawing is chips and cracks in bone.
##
## Lengths are metres in the world: x east, z south (toward the camera), y up.

const HK := preload("res://scripts/town/harbour_kit.gd")
const PK := preload("res://scripts/town/pits_kit.gd")
const FK := preload("res://scripts/town/field_kit.gd")
const Land := preload("res://scripts/modes/endless/shire/shire_land.gd")

const BONE := HK.BONE
const STONE := HK.STONE
const PLANK := HK.PLANK
const GREY := HK.GREY
const TAR := HK.TAR
const BLACK := HK.BLACK
const EARTH := PK.EARTH
const RED := Color(0.80, 0.11, 0.07)
## The Shire's frames all look at the camera along +z.
const CAM := 1.0
## How many drawings of gnawing a leaf has before it is through.
const STAGES := 4


static func material() -> ShaderMaterial:
	return HK.material()


static func _light() -> Vector3:
	return PK.lit(CAM)


## The frame of the place `id`: everything but what is bitten.
static func frame(id: String) -> ArrayMesh:
	var cut := HK.Cut.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["shire", id])
	var d := Land.door(id)
	var at := Vector2(d.x, d.z)
	match id:
		"town": _town(cut, at, rng)
		"harbour": _harbour(cut, at, rng)
		"pits": _pits(cut, at, rng)
		"countryside": _countryside(cut, at, rng)
		"nest": _nest(cut, at, rng)
		"starstone": _ring(cut, at, rng)
	return cut.commit()


## What the Colony gnaws through at `id`, `gnawed` 0..1 of the way.
static func leaf(id: String, gnawed: float) -> ArrayMesh:
	var cut := HK.Cut.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["shire_leaf", id])
	var d := Land.door(id)
	var at := Vector2(d.x, d.z)
	match id:
		"town": _boards(cut, Rect2(at.x - 1.4, 0.0, 2.8, 3.3), at.y - 0.42, 7, gnawed, rng, true)
		"harbour": _boards(cut, Rect2(at.x - 1.04, 0.0, 2.08, 2.85), at.y + 0.06, 5, gnawed, rng, true)
		"pits": _pales(cut, at, gnawed, rng)
		"countryside": _rails(cut, at, gnawed, rng)
		"nest": _plug(cut, at, gnawed, rng)
		"starstone": _stone(cut, at, gnawed, rng)
	return cut.commit()


## The leaf of `id` at drawing `stage` (0 whole .. STAGES through).
static func stage_of(gnawed: float) -> int:
	return clampi(int(floor(gnawed * STAGES + 0.0001)), 0, STAGES)


# ---------------------------------------------------------------- knife work
## A sliver lying on an upright face at `z` (facing +z): from a to b (x, y), `w`
## across at its fattest, tapering to nothing at both ends; printed as the sun
## finds it.
static func _vsliver(cut: HK.Cut, a: Vector2, b: Vector2, w: float, z: float, colour := BONE, taper := 0.35, steps := 4) -> void:
	var along := b - a
	var length := along.length()
	if length < 0.02:
		return
	var side := Vector2(-along.y, along.x) / length
	var light := _light()
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	for i in steps + 1:
		var t := float(i) / steps
		var f := minf(1.0, minf(t, 1.0 - t) / maxf(taper, 0.01))
		var half := w * 0.5 * sqrt(maxf(f, 0.0))
		var c := a + along * t
		var l := Vector3(c.x + side.x * half, c.y + side.y * half, z)
		var r := Vector3(c.x - side.x * half, c.y - side.y * half, z)
		if i > 0:
			PK.lit_quad(cut, prev_l, l, r, prev_r, Vector3(0, 0, 1), light, colour)
		prev_l = l
		prev_r = r


## A black upright face from x0 to x1, y0 to y1 at `z`, facing +z.
static func _face(cut: HK.Cut, x0: float, x1: float, y0: float, y1: float, z: float, colour := BLACK) -> void:
	cut.quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), Vector3(0, 0, 1), colour)


## A family of `n` slivers on a black face, leaning `lean` off upright, their
## lengths and gaps uneven, longest at the face's lit (west) edge and dying out
## toward the east: the light a knife lifts out of a wall the sun grazes.
static func _family(cut: HK.Cut, x0: float, x1: float, y0: float, y1: float, z: float, n: int, lean: float, rng: RandomNumberGenerator,
		w := 0.13) -> void:
	var span := x1 - x0
	var x := x0 + rng.randf_range(0.08, 0.2)
	for k in n:
		var fall := 1.0 - float(k) / maxf(1.0, float(n))
		var h := (y1 - y0) * rng.randf_range(0.35, 0.8) * (0.45 + 0.55 * fall)
		var top := y1 - rng.randf_range(0.05, 0.35)
		var a := Vector2(x, top)
		var b := Vector2(x + lean * h, top - h)
		_vsliver(cut, a, b, w * rng.randf_range(0.75, 1.25) * (0.6 + 0.4 * fall), z + 0.02)
		x += span / n * rng.randf_range(0.55, 1.35)
		if x > x1 - 0.1:
			break


## Uneven merlons along a wall top from x0 to x1 at y, front at z_front: black
## blocks with their tops in bone, a gap knocked out of the row now and then.
static func _merlons(cut: HK.Cut, x0: float, x1: float, y: float, z_back: float, z_front: float, rng: RandomNumberGenerator) -> void:
	var x := x0
	while x < x1 - 0.4:
		var l := rng.randf_range(0.7, 1.0)
		var h := rng.randf_range(0.65, 0.85)
		if rng.randf() > 0.1:
			cut.block(x, minf(x + l, x1), z_back, z_front, y, y + h, STONE, BLACK, 0.06)
		x += l + rng.randf_range(0.55, 0.8)


## A stone wall's coping along x at height y: slabs of uneven lengths, their tops
## bone, black joints between.
static func _coping(cut: HK.Cut, x0: float, x1: float, y: float, z_back: float, z_front: float, rng: RandomNumberGenerator) -> void:
	var x := x0
	while x < x1 - 0.1:
		var l := minf(rng.randf_range(0.6, 1.5), x1 - x)
		cut.block(x, x + l, z_back - 0.06, z_front + 0.06, y, y + rng.randf_range(0.16, 0.24), STONE, BLACK, 0.05)
		x += l + rng.randf_range(0.04, 0.09)


## Stones lit in a black wall's face: a few irregular bone shapes in the top
## courses toward the lit end, most of the face left black.
static func _stones(cut: HK.Cut, x0: float, x1: float, y0: float, y1: float, z: float, count: int, rng: RandomNumberGenerator) -> void:
	var light := _light()
	for k in count:
		var u := pow(rng.randf(), 1.6)
		var cx := lerpf(x0 + 0.3, x1 - 0.3, u)
		var cy := lerpf(y1 - 0.35, y0 + (y1 - y0) * 0.45, pow(rng.randf(), 0.8))
		var sx := rng.randf_range(0.28, 0.55)
		var sy := rng.randf_range(0.14, 0.24)
		var pts: Array[Vector3] = []
		for e in 6:
			var a := TAU * float(e) / 6.0 + rng.randf_range(-0.25, 0.25)
			pts.append(Vector3(cx + cos(a) * sx * rng.randf_range(0.7, 1.0), cy + sin(a) * sy * rng.randf_range(0.6, 1.0), z + 0.02))
		for e in range(1, 5):
			PK.lit_tri(cut, pts[0], pts[e], pts[e + 1], Vector3(0, 0, 1), light, BONE)


# ---------------------------------------------------------------- the town
## The gatehouse: a stretch of black town wall along x, its face at `at.y`, two
## squat towers standing forward of it either side of the door, a block over the
## door, merlons along every top; behind the wall the town's roofs packed close
## and a spire over them.
static func _town(cut: HK.Cut, at: Vector2, rng: RandomNumberGenerator) -> void:
	var front := at.y - 0.8          # the wall's face
	var back := front - 1.7
	var high := 4.4
	var x_open := [at.x - 1.4, at.x + 1.4]
	var towers := [[at.x - 4.9, at.x - 1.4], [at.x + 1.4, at.x + 4.9]]
	# The wall, west and east of the towers, to the patch of the Harbour.
	for run: Array in [[Land.LAND.position.x - 2.0, towers[0][0]], [towers[1][1], -31.0]]:
		var x0: float = run[0]
		var x1: float = run[1]
		cut.block(x0, x1, back, front, 0.0, high, BLACK, BLACK)
		_coping(cut, x0, x1, high, back + 0.2, front + 0.05, rng)
		_merlons(cut, x0 + 0.3, x1, high + 0.2, back + 0.3, front, rng)
		var x := x0
		while x < x1 - 2.0:
			var l := rng.randf_range(4.0, 7.0)
			_stones(cut, x, minf(x + l, x1), 0.3, high, front, rng.randi_range(2, 5), rng)
			_family(cut, x, minf(x + l, x1), 0.4, high - 0.2, front, rng.randi_range(2, 4), -0.12, rng, 0.11)
			x += l + rng.randf_range(1.5, 4.0)
	# The towers, forward of the wall, taller, merloned.
	for t: Array in towers:
		var x0: float = t[0]
		var x1: float = t[1]
		var tf := front + 1.5
		var top := 7.2 + rng.randf_range(-0.2, 0.3)
		cut.block(x0, x1, back - 0.3, tf, 0.0, top, BLACK, BLACK)
		_coping(cut, x0, x1, top, back - 0.2, tf, rng)
		_merlons(cut, x0 + 0.1, x1, top + 0.2, tf - 0.6, tf, rng)
		_family(cut, x0, x1, 0.6, top - 0.3, tf, 5, -0.08, rng, 0.14)
		_stones(cut, x0, x1, 1.0, top - 0.2, tf, 3, rng)
		# An arrow slit: black in black, its lit cheek a single cut.
		var sx := (x0 + x1) * 0.5 + rng.randf_range(-0.3, 0.3)
		_vsliver(cut, Vector2(sx - 0.12, top - 1.4), Vector2(sx - 0.1, top - 2.6), 0.1, tf + 0.03)
	# Over the door: the arch's block, its voussoirs lifted out round the head.
	cut.block(x_open[0], x_open[1], back, front + 0.4, 3.3, 6.2, BLACK, BLACK)
	_coping(cut, x_open[0], x_open[1], 6.2, back + 0.2, front + 0.4, rng)
	_merlons(cut, x_open[0], x_open[1], 6.4, front - 0.2, front + 0.4, rng)
	for k in 7:
		var a := PI * (0.06 + 0.88 * float(k) / 6.0)
		var c := Vector2(at.x, 3.3)
		var inner := c + Vector2(cos(a) * 1.45, sin(a) * 0.35)
		var outer := c + Vector2(cos(a) * 1.75, sin(a) * 0.75)
		_vsliver(cut, inner, outer, 0.2 if k % 2 == 0 else 0.14, front + 0.43)
	# The black of the way in, behind the door.
	_face(cut, x_open[0], x_open[1], 0.0, 3.3, front - 0.9, BLACK)
	cut.block(x_open[0] - 0.05, x_open[0] + 0.1, front - 0.9, front + 0.4, 0.0, 3.3, BLACK, BLACK)
	cut.block(x_open[1] - 0.1, x_open[1] + 0.05, front - 0.9, front + 0.4, 0.0, 3.3, BLACK, BLACK)
	# The town behind: roofs packed close along the wall, ridges along x at
	# uneven heights, the camera's slope lit; a spire over them.
	var x := Land.LAND.position.x - 1.0
	while x < -32.0:
		var l := rng.randf_range(4.5, 7.5)
		var z0 := back - rng.randf_range(0.6, 1.4)
		var depth := rng.randf_range(3.4, 4.6)
		var eave := rng.randf_range(4.6, 6.4)
		var ridge := eave + rng.randf_range(1.8, 2.6)
		var zr := z0 - depth * 0.5
		cut.block(x, x + l, z0 - depth, z0, 0.0, eave, BLACK, BLACK)
		for side: float in [-1.0, 1.0]:
			PK._roof(cut, Vector3(x - 0.2, ridge, zr), Vector3(x + l + 0.2, ridge, zr), Vector3(0.0, eave - 0.3 - ridge, side * (depth * 0.5 + 0.35)), side > 0.0, CAM, rng)
		for e: float in [x - 0.18, x + l + 0.18]:
			cut.tri(Vector3(e, ridge, zr), Vector3(e, eave - 0.3, zr - depth * 0.5 - 0.35), Vector3(e, eave - 0.3, zr + depth * 0.5 + 0.35), Vector3(signf(e - x - l * 0.5), 0, 0), TAR)
		x += l + rng.randf_range(0.2, 1.4)
	_spire(cut, Vector2(at.x - 11.0, back - 4.2), rng)


## A church's spire: a black tower, its belfry's openings black in black with lit
## cheeks, then the spire, a tall black cone with the light along its sunward
## flank in long slivers that die toward the tip.
static func _spire(cut: HK.Cut, base: Vector2, rng: RandomNumberGenerator) -> void:
	var half := 1.7
	var tower := 11.5
	cut.block(base.x - half, base.x + half, base.y - half, base.y + half, 0.0, tower, BLACK, BLACK)
	_family(cut, base.x - half, base.x + half, 2.0, tower - 1.0, base.y + half, 5, -0.05, rng, 0.15)
	for k in 2:
		var ox := base.x - 0.75 + k * 1.5
		_vsliver(cut, Vector2(ox - 0.25, tower - 1.0), Vector2(ox - 0.22, tower - 3.0), 0.12, base.y + half + 0.03)
	_coping(cut, base.x - half, base.x + half, tower, base.y - half, base.y + half, rng)
	var apex := Vector3(base.x + 0.15, tower + 10.5, base.y)
	var ring: Array[Vector3] = []
	for k in 8:
		var a := TAU * float(k) / 8.0 + PI / 8.0
		ring.append(Vector3(base.x + cos(a) * half * 0.95, tower + 0.2, base.y + sin(a) * half * 0.95))
	for k in 8:
		var p := ring[k]
		var q := ring[(k + 1) % 8]
		cut.tri(p, q, apex, (p + q) * 0.5 - Vector3(base.x, tower, base.y), BLACK)
	# The light down its sunward flank.
	var light := _light()
	for k in 6:
		var a := PI * rng.randf_range(0.55, 1.05)
		var foot := Vector3(base.x + cos(a) * half * 0.93, tower + 0.4 + rng.randf_range(0.0, 0.8), base.y + sin(a) * half * 0.93 + 0.05)
		var t := rng.randf_range(0.45, 0.85)
		var tip := foot.lerp(apex, t)
		var n := (foot - Vector3(base.x, foot.y, base.y)).normalized() * 0.03
		var w := Vector3(0, 0, 0.09) if k % 2 == 0 else Vector3(0.07, 0, 0.0)
		PK.lit_tri(cut, foot - w + n, foot + w + n, tip + n, n, light, BONE)
	# The cross at its tip, black, its arms uneven.
	cut.beam(apex - Vector3(0, 0.2, 0), apex + Vector3(0.05, 1.3, 0), 0.12, 0.12, TAR)
	cut.beam(apex + Vector3(-0.45, 0.85, 0), apex + Vector3(0.38, 0.9, 0), 0.1, 0.1, TAR)


# ---------------------------------------------------------------- the harbour
## The net-shed: a tall narrow black shed of tarred weatherboard, its gable end to
## the land with the door in it, its roof's camera slope lit along its boards;
## nets hung to dry on poles beside it; the water behind, black with its glints, a
## jetty out into it and a mast standing up from a boat moored there.
static func _harbour(cut: HK.Cut, at: Vector2, rng: RandomNumberGenerator) -> void:
	var front := at.y
	var w := 3.0
	var depth := 5.0
	var eave := 4.0
	var ridge := 6.9
	var x0 := at.x - w
	var x1 := at.x + w
	cut.block(x0, x1, front - depth, front, 0.0, eave, BLACK, BLACK)
	# The gable end above the eaves, black.
	cut.tri(Vector3(x0, eave, front), Vector3(x1, eave, front), Vector3(at.x, ridge, front), Vector3(0, 0, 1), BLACK)
	# Its weatherboards: lit lower edges in broken lengths, each board's lap.
	var y := 0.55
	while y < eave + 1.2:
		var reach := w if y < eave else w * (ridge - y) / (ridge - eave)
		var a := at.x - reach + rng.randf_range(0.05, 0.4)
		while a < at.x + reach - 0.3:
			var l := rng.randf_range(0.5, 1.6)
			var b := minf(a + l, at.x + reach - 0.1)
			var door_gap := y < 3.0 and b > at.x - 1.15 and a < at.x + 1.15
			if not door_gap and rng.randf() < 0.82:
				_vsliver(cut, Vector2(a, y), Vector2(b, y + rng.randf_range(-0.03, 0.03)), rng.randf_range(0.12, 0.18), front + 0.03, BONE, 0.2)
			a = b + rng.randf_range(0.2, 0.9)
		y += rng.randf_range(0.42, 0.6)
	# The door's frame and the black inside.
	_face(cut, at.x - 1.1, at.x + 1.1, 0.0, 2.9, front - 0.5, BLACK)
	cut.beam(Vector3(at.x - 1.15, 0.0, front + 0.05), Vector3(at.x - 1.15, 2.96, front + 0.05), 0.16, 0.12, TAR, BONE)
	cut.beam(Vector3(at.x + 1.15, 0.0, front + 0.05), Vector3(at.x + 1.15, 2.96, front + 0.05), 0.16, 0.12, TAR)
	cut.beam(Vector3(at.x - 1.3, 2.98, front + 0.06), Vector3(at.x + 1.3, 3.0, front + 0.06), 0.18, 0.14, TAR, BONE)
	# The roof, its ridge along z (the gable to the land), the west slope lit.
	for side: float in [-1.0, 1.0]:
		PK._roof(cut, Vector3(at.x, ridge + 0.05, front + 0.3), Vector3(at.x, ridge + 0.05, front - depth - 0.3),
				Vector3(side * (w + 0.35), eave - 0.25 - ridge, 0.0), side < 0.0, CAM, rng)
	# A loft door high in the gable, shut, its lit edge.
	cut.block(at.x - 0.42, at.x + 0.42, front, front + 0.06, eave - 0.2, eave + 0.75, TAR, TAR)
	_vsliver(cut, Vector2(at.x - 0.38, eave + 0.7), Vector2(at.x - 0.36, eave - 0.15), 0.08, front + 0.1)
	# Nets hung to dry beside it.
	HK.net(cut, at.x - 6.6, front - 0.6, 3.6, 3.3, CAM, rng)
	HK.net(cut, at.x + 6.4, front - 1.4, 3.0, 2.9, CAM, rng)
	HK.coil(cut, Vector3(at.x + 3.7, 0.0, front + 0.7), 0.5)
	HK.anchor(cut, Vector3(at.x - 3.6, 0.0, front + 0.3), CAM)
	# The water behind, from the shed's back to the land's edge.
	var water_z := front - depth - 1.2
	var outline := PackedVector2Array([Vector2(-31.0, water_z + 0.6), Vector2(-16.0, water_z - 0.3), Vector2(-2.0, water_z + 0.2),
			Vector2(13.0, water_z - 0.5), Vector2(13.0, Land.LAND.position.y - 2.0), Vector2(-31.0, Land.LAND.position.y - 2.0)])
	FK.water(cut, outline, CAM, rng, 4, 5)
	HK.jetty(cut, at.x + 3.4, at.x + 4.8, Land.LAND.position.y + 0.5, water_z + 0.8, rng, false, CAM)
	# A boat moored off the jetty, her mast standing up behind the shed.
	var mast := Vector3(at.x + 8.5, 0.0, water_z - 2.6)
	cut.beam(Vector3(mast.x - 2.6, -0.2, mast.z), Vector3(mast.x + 2.8, 0.15, mast.z + 0.1), 1.6, 0.9, BLACK, TAR)
	_vsliver(cut, Vector2(mast.x - 2.5, 0.42), Vector2(mast.x + 2.6, 0.5), 0.12, mast.z + 0.88)
	cut.beam(mast, mast + Vector3(0.1, 11.0, 0.0), 0.2, 0.2, TAR)
	cut.beam(mast + Vector3(-2.2, 8.4, 0.05), mast + Vector3(2.3, 8.8, 0.05), 0.13, 0.13, TAR, BONE)
	# The furled sail along the yard: a black roll, lit along its top in pieces.
	cut.beam(mast + Vector3(-2.0, 8.15, 0.12), mast + Vector3(2.1, 8.5, 0.12), 0.35, 0.32, BLACK)
	_vsliver(cut, Vector2(mast.x - 1.8, 8.45), Vector2(mast.x + 1.9, 8.8), 0.07, mast.z + 0.3)
	HK.rope(cut, mast + Vector3(0.0, 10.8, 0.0), mast + Vector3(-2.9, 0.4, 0.2), 0.12, TAR, 0.04)
	HK.rope(cut, mast + Vector3(0.0, 10.8, 0.0), mast + Vector3(3.0, 0.4, 0.2), 0.12, TAR, 0.04)
	HK.rope(cut, mast + Vector3(0.1, 9.5, 0.0), Vector3(at.x + 4.4, 1.2, water_z + 0.5), 0.5, BONE, 0.05)


# ---------------------------------------------------------------- the pits
## The lych-gate over the way into the churchyard, the low stone wall running off
## either side of it, graves beyond under their crosses, and a pyre burning.
static func _pits(cut: HK.Cut, at: Vector2, rng: RandomNumberGenerator) -> void:
	PK.lych_gate(cut, at, CAM, rng)
	var z := at.y - 0.15
	FK.wall(cut, 21.0, at.x - 1.45, z, false, CAM, rng)
	FK.wall(cut, at.x + 1.45, Land.LAND.end.x + 2.0, z, false, CAM, rng)
	# Graves in uneven rows beyond, fresh ones nearest the gate.
	var row := 0
	var gz := at.y - 2.6
	while gz > Land.LAND.position.y + 1.5:
		var gx := 23.0 + rng.randf_range(0.0, 2.0)
		while gx < Land.LAND.end.x - 1.5:
			if absf(gx - at.x) > 1.8 or row > 0:
				if rng.randf() < 0.7:
					PK.grave(cut, Vector2(gx, gz + rng.randf_range(-0.3, 0.3)), rng.randf_range(-0.12, 0.12), row < 2 and rng.randf() < 0.5, CAM, rng)
			gx += rng.randf_range(2.3, 3.4)
		gz -= rng.randf_range(2.4, 3.0)
		row += 1
	var pyre := Vector2(at.x + 6.0, at.y - 7.4)
	PK.scorch(cut, pyre, 3.2, rng)
	PK.pyre(cut, pyre, Vector2(2.6, 1.8), 4, 2, true, CAM, rng)
	PK.charred(cut, pyre, 2.0, 6, rng)
	PK.mound(cut, Vector2(at.x - 7.0, at.y - 5.5), Vector2(3.2, 1.6), 0.2, CAM, rng, true)


## Where the pits' pyre stands (its fire and smoke are lit by the Shire).
static func pyre_at() -> Vector3:
	var d := Land.door("pits")
	return Vector3(d.x + 6.0, 0.0, d.z - 7.4)


# ---------------------------------------------------------------- the countryside
## The hedge across the way into the fields, its gap the field gate's, the gate's
## posts black; behind it the stubble with its stooks in their rows.
static func _countryside(cut: HK.Cut, at: Vector2, rng: RandomNumberGenerator) -> void:
	var z := at.y
	var patch := Land.patch("countryside")
	FK.hedge(cut, Vector2(patch.position.x - 0.5, z), Vector2(at.x - 1.55, z), CAM, rng, true, false)
	FK.hedge(cut, Vector2(at.x + 1.55, z), Vector2(Land.LAND.end.x + 1.5, z), CAM, rng, false, true)
	FK.hedge(cut, Vector2(patch.position.x, z - 0.4), Vector2(patch.position.x, patch.position.y), CAM, rng, false, true, 1.85, 1.35, true)
	cut.beam(Vector3(at.x - 1.45, -0.3, z), Vector3(at.x - 1.45, 1.6, z), 0.26, 0.26, TAR, BONE)
	cut.beam(Vector3(at.x + 1.45, -0.3, z), Vector3(at.x + 1.45, 1.45, z), 0.22, 0.22, TAR, BONE)
	var field := Rect2(patch.position.x + 1.0, patch.position.y + 0.5, patch.size.x, z - 1.4 - patch.position.y)
	FK.stubble(cut, field, CAM, rng)
	var sz := z - 3.0
	while sz > field.position.y + 1.0:
		var sx := field.position.x + rng.randf_range(0.8, 2.0)
		while sx < field.end.x - 1.0:
			if absf(sx - at.x) > 1.6 or sz < z - 4.0:
				FK.stook(cut, Vector2(sx, sz + rng.randf_range(-0.3, 0.3)), rng.randf_range(-0.12, 0.12), rng.randi_range(2, 3), CAM, rng)
			sx += rng.randf_range(3.2, 4.4)
		sz -= rng.randf_range(4.0, 5.2)
	FK.scarecrow(cut, Vector2(at.x + 6.0, z - 9.0), CAM, rng)


# ---------------------------------------------------------------- the nest
## An earth bank along x, black with the light on its sunward shoulder, and in it
## the burrow's mouth: a hole torn into the black, roots hanging over its lip,
## the gnawed bones of what came this way thrown out before it.
static func _nest(cut: HK.Cut, at: Vector2, rng: RandomNumberGenerator) -> void:
	var bank := Vector2(at.x, at.y - 1.3)
	# The bank: black on its faces, its back in the grey of turned earth, so the
	# mouth's black reads in it.
	PK.heap(cut, bank + Vector2(-3.8, 0.2), Vector2(7.4, 3.2), 0.04, 1.9, BLACK, GREY, rng)
	PK.heap(cut, bank + Vector2(3.6, -0.1), Vector2(6.8, 3.0), -0.05, 1.7, BLACK, GREY, rng)
	PK.heap(cut, bank + Vector2(0.0, -0.7), Vector2(4.4, 2.8), 0.0, 2.5, BLACK, GREY, rng)
	FK.hedge(cut, Vector2(at.x - 7.4, at.y - 2.9), Vector2(at.x + 7.0, at.y - 3.0), CAM, rng, false, false, 1.5, 1.2, false, 0.9)
	# The mouth: black, torn round its rim, a little up the bank's face.
	var mouth: Array = []
	var rim := Vector2(1.55, 1.1)
	for k in 16:
		var a := TAU * float(k) / 16.0
		var r := rim * rng.randf_range(0.84, 1.08)
		mouth.append(Vector2(cos(a) * r.x, sin(a) * r.y + 0.95))
	for k in range(1, 15):
		var p := [mouth[0], mouth[k], mouth[k + 1]]
		var q: Array[Vector3] = []
		for m: Vector2 in p:
			q.append(Vector3(at.x + m.x, m.y, at.y + 0.08))
		cut.tri(q[0], q[1], q[2], Vector3(0, 0, 1), BLACK)
	# Its lip catches the light: bone cut in broken lengths round the top of the
	# hole, the earth torn back from it.
	var a0 := 0.12
	while a0 < PI - 0.2:
		var a1 := a0 + rng.randf_range(0.3, 0.55)
		var r0 := rim * 1.14
		var p0 := Vector2(at.x + cos(a0) * r0.x, 0.95 + sin(a0) * r0.y)
		var p1 := Vector2(at.x + cos(a1) * r0.x, 0.95 + sin(a1) * r0.y)
		_vsliver(cut, p0, p1, rng.randf_range(0.1, 0.16), at.y + 0.12, BONE, 0.3, 3)
		a0 = a1 + rng.randf_range(0.08, 0.22)
	# Roots hanging over the lip, bone on their sunward side.
	for k in 6:
		var x := at.x + rng.randf_range(-1.2, 1.2)
		var top := Vector2(x, 1.95 + rng.randf_range(0.0, 0.2))
		var foot := top + Vector2(rng.randf_range(-0.3, 0.3), -rng.randf_range(0.5, 1.1))
		_vsliver(cut, top, foot, rng.randf_range(0.06, 0.1), at.y + 0.14, BONE, 0.2, 3)
	# The spoil thrown out in a fan, and the bones in it.
	PK.heap(cut, Vector2(at.x + 0.6, at.y + 1.8), Vector2(3.4, 1.5), 0.3, 0.35, BLACK, GREY, rng)
	PK.heap(cut, Vector2(at.x - 1.9, at.y + 1.2), Vector2(1.6, 0.9), -0.4, 0.25, BLACK, GREY, rng)
	PK.skull(cut, Vector3(at.x - 1.4, 0.12, at.y + 1.7), 0.6, 0.9)
	PK.long_bone(cut, Vector3(at.x + 1.8, 0.06, at.y + 1.3), 0.4, 0.8)
	PK.long_bone(cut, Vector3(at.x + 0.3, 0.06, at.y + 2.6), -0.9, 0.6)


# ---------------------------------------------------------------- the starstone
## Seven standing stones round the Starstone, black, leaning a little each its own
## way, the light along the sunward edge of each in a long sliver; one fallen.
static func _ring(cut: HK.Cut, at: Vector2, rng: RandomNumberGenerator) -> void:
	var middle := Vector2(at.x, at.y - 2.6)
	var light := _light()
	for k in 7:
		var a := TAU * float(k) / 7.0 + 0.35 + rng.randf_range(-0.12, 0.12)
		var c := middle + Vector2(cos(a) * 4.4, sin(a) * 3.6)
		var fallen := k == 4
		var h := rng.randf_range(2.2, 3.3) if not fallen else 0.7
		var wide := rng.randf_range(0.8, 1.15) * (1.0 if not fallen else 2.2)
		var thick := rng.randf_range(0.45, 0.65)
		var turn := Transform2D(a + PI * 0.5 + rng.randf_range(-0.3, 0.3), c)
		var foot := PackedVector2Array()
		for e in 7:
			var b := TAU * float(e) / 7.0 + rng.randf_range(-0.2, 0.2)
			foot.append(turn * (Vector2(cos(b) * wide * 0.5, sin(b) * thick * 0.5) * rng.randf_range(0.85, 1.05)))
		cut.prism(foot, 0.0, h, 0.18, BLACK, BLACK)
		# The sunward cheek: one long sliver and a short one under it.
		var west := Vector3(c.x - wide * 0.38, 0.0, c.y + thick * 0.4)
		var top := west + Vector3(0.12, h * rng.randf_range(0.8, 0.95), 0.0)
		var low := west + Vector3(0.0, h * rng.randf_range(0.15, 0.3), 0.0)
		PK.lit_tri(cut, low + Vector3(-0.07, 0.0, 0.03), low + Vector3(0.07, 0.0, 0.03), top + Vector3(0, 0, 0.03), Vector3(0, 0, 1), light, BONE)
		if not fallen and rng.randf() < 0.7:
			var s := west + Vector3(0.28, h * 0.55, 0.05)
			PK.lit_tri(cut, s, s + Vector3(0.1, 0.0, 0.0), s + Vector3(0.02, -h * 0.3, 0.0), Vector3(0, 0, 1), light, BONE)
	# The ground trodden bare round the stone.
	PK.scorch(cut, middle, 2.4, rng)


# ---------------------------------------------------------------- the leaves
## A door of `n` upright boards over `r` (x, y) at `z`, black with the light lifted
## off each board's sunward edge in a sliver; two iron straps across. Gnawed, the
## boards are bitten up from below, unevenly, their bitten ends bone, and go one
## by one until only stumps hang from the head.
static func _boards(cut: HK.Cut, r: Rect2, z: float, n: int, gnawed: float, rng: RandomNumberGenerator, straps: bool) -> void:
	var bw := r.size.x / n
	var ranks: Array[float] = []
	for k in n:
		ranks.append(rng.randf_range(0.0, 0.62))
	var light := _light()
	var g := float(stage_of(gnawed)) / STAGES
	for k in n:
		var x0 := r.position.x + bw * k + 0.015
		var x1 := x0 + bw - 0.03
		var top := r.end.y - (0.0 if k % 3 != 1 else 0.05)
		var bite := clampf((g - ranks[k]) * 2.6, 0.0, 1.0)
		if g >= 1.0:
			bite = 0.86 + 0.1 * rng.randf()
		var foot := r.position.y + (top - r.position.y) * bite
		if top - foot < 0.12:
			continue
		# Planks in the grey of worn wood, so the door reads in its black arch.
		cut.block(x0, x1, z - 0.07, z, foot, top, PLANK if k % 2 == 0 else GREY, TAR)
		_vsliver(cut, Vector2(x0 + 0.06, top - 0.08), Vector2(x0 + 0.05, maxf(foot + 0.1, top - (top - r.position.y) * rng.randf_range(0.5, 0.92))),
				rng.randf_range(0.07, 0.1), z + 0.02, BONE, 0.25)
		if bite > 0.0:
			# The bitten end: fresh wood, bone, torn in teeth.
			var teeth := 3
			for t in teeth:
				var tx0 := lerpf(x0, x1, float(t) / teeth)
				var tx1 := lerpf(x0, x1, float(t + 1) / teeth)
				var dip := rng.randf_range(0.05, 0.22)
				PK.lit_tri(cut, Vector3(tx0, foot + 0.02, z + 0.025), Vector3(tx1, foot + 0.02, z + 0.025),
						Vector3((tx0 + tx1) * 0.5 + rng.randf_range(-0.03, 0.03), foot + dip, z + 0.025), Vector3(0, 0, 1), light, BONE)
	if straps:
		for y: float in [r.position.y + r.size.y * 0.28, r.position.y + r.size.y * 0.74]:
			var segs := []
			for k in n:
				var bite := clampf((g - ranks[k]) * 2.6, 0.0, 1.0) if g < 1.0 else 1.0
				var foot := r.position.y + r.size.y * bite
				segs.append(foot < y - 0.1)
			var k := 0
			while k < n:
				if not segs[k]:
					k += 1
					continue
				var j := k
				while j + 1 < n and segs[j + 1]:
					j += 1
				cut.block(r.position.x + bw * k, r.position.x + bw * (j + 1), z, z + 0.05, y - 0.08, y + 0.08, BLACK, BLACK)
				k = j + 1


## The lych-gate's two low gates of pales between its posts, shut, their tops
## pointed; gnawed, the pales are bitten through and fall.
static func _pales(cut: HK.Cut, at: Vector2, gnawed: float, rng: RandomNumberGenerator) -> void:
	var z := at.y + 0.68
	var n := 11
	var x0 := at.x - 1.2
	var x1 := at.x + 1.2
	var g := float(stage_of(gnawed)) / STAGES
	var light := _light()
	var standing := []
	for k in n:
		var x := lerpf(x0 + 0.08, x1 - 0.08, float(k) / (n - 1))
		var rank := rng.randf_range(0.0, 0.7)
		var bite := clampf((g - rank) * 2.4, 0.0, 1.0) if g < 1.0 else 1.0
		var top := 1.25 + (0.12 if k % 2 == 0 else 0.0)
		if bite >= 0.95:
			standing.append(false)
			# A stump at its foot, its bitten top bone.
			cut.beam(Vector3(x, 0.0, z), Vector3(x, 0.18, z), 0.09, 0.06, TAR)
			PK.lit_tri(cut, Vector3(x - 0.05, 0.19, z + 0.04), Vector3(x + 0.05, 0.19, z + 0.04), Vector3(x, 0.26, z + 0.04), Vector3(0, 0, 1), light, BONE)
			continue
		standing.append(true)
		var foot := bite * 0.5
		cut.beam(Vector3(x, foot, z), Vector3(x, top, z), 0.1, 0.06, TAR)
		cut.tri(Vector3(x - 0.05, top, z + 0.035), Vector3(x + 0.05, top, z + 0.035), Vector3(x, top + 0.14, z + 0.035), Vector3(0, 0, 1), TAR)
		if bite > 0.0:
			PK.lit_tri(cut, Vector3(x - 0.05, foot, z + 0.04), Vector3(x + 0.05, foot, z + 0.04), Vector3(x + rng.randf_range(-0.02, 0.02), foot + 0.12, z + 0.04), Vector3(0, 0, 1), light, BONE)
		elif k % 3 == 0:
			_vsliver(cut, Vector2(x - 0.02, top - 0.05), Vector2(x - 0.02, top - 0.6), 0.05, z + 0.04)
	# The rails across, where pales still hold them.
	for y: float in [0.35, 0.98]:
		var k := 0
		while k < n:
			if not standing[k]:
				k += 1
				continue
			var j := k
			while j + 1 < n and standing[j + 1]:
				j += 1
			if j > k:
				var a := lerpf(x0 + 0.08, x1 - 0.08, float(k) / (n - 1))
				var b := lerpf(x0 + 0.08, x1 - 0.08, float(j) / (n - 1))
				cut.beam(Vector3(a - 0.05, y, z + 0.05), Vector3(b + 0.05, y, z + 0.05), 0.08, 0.08, TAR, BONE)
			k = j + 1
	# The black of the churchyard path behind them.
	cut.quad(Vector3(x0, 0.012, z - 0.1), Vector3(x1, 0.012, z - 0.1), Vector3(x1 - 0.2, 0.012, z - 2.2), Vector3(x0 + 0.2, 0.012, z - 2.2), Vector3.UP, BLACK)


## The field gate shut across its gap: five rails on its heel and head with the
## brace, the rails pale with their camera edges black. Gnawed, the rails are
## bitten through one by one (the lowest first, where the rats reach) and hang.
static func _rails(cut: HK.Cut, at: Vector2, gnawed: float, rng: RandomNumberGenerator) -> void:
	var z := at.y + 0.1
	var heel := at.x - 1.3
	var head := at.x + 1.3
	var g := float(stage_of(gnawed)) / STAGES
	var light := _light()
	cut.beam(Vector3(heel, 0.18, z), Vector3(heel, 1.3, z), 0.12, 0.12, TAR)
	if g < 1.0:
		cut.beam(Vector3(head, 0.18, z), Vector3(head, 1.24, z), 0.11, 0.11, TAR)
	for k in 5:
		var y := 0.3 + k * 0.23
		var gone := g >= 1.0 or g * 5.2 > float(k) + 0.6 + rng.randf_range(0.0, 0.5)
		if gone:
			# A broken end hanging from the heel, its break bone.
			var l := rng.randf_range(0.25, 0.6)
			var tip := Vector3(heel + l, y - rng.randf_range(0.12, 0.3), z)
			cut.beam(Vector3(heel, y, z), tip, 0.07, 0.08, TAR)
			PK.lit_tri(cut, tip + Vector3(0, 0.05, 0.05), tip + Vector3(0, -0.05, 0.05), tip + Vector3(0.12, 0.0, 0.05), Vector3(0, 0, 1), light, BONE)
			continue
		var bitten := g > 0.0 and k == int(g * 5.2)
		var w := 0.09 if k < 4 else 0.13
		cut.beam(Vector3(heel, y, z), Vector3(head, y - 0.02, z), 0.07, w, PLANK, TAR)
		if bitten:
			var bx := lerpf(heel, head, rng.randf_range(0.35, 0.65))
			for side: float in [-1.0, 1.0]:
				PK.lit_tri(cut, Vector3(bx, y + 0.07, z + 0.05), Vector3(bx, y - 0.07, z + 0.05), Vector3(bx + side * 0.18, y, z + 0.05), Vector3(0, 0, 1), light, BONE)
	if g < 0.75:
		cut.beam(Vector3(heel, 0.3, z + 0.05), Vector3(at.x + 0.15, 1.22, z + 0.05), 0.08, 0.08, TAR)
		cut.beam(Vector3(at.x + 0.15, 0.26, z), Vector3(at.x + 0.15, 1.26, z), 0.08, 0.08, TAR)


## The burrow stopped: a tangle of black roots across the mouth with earth packed
## between, clods lit on their tops. Gnawed, roots go and the earth with them
## until the mouth is black and open.
static func _plug(cut: HK.Cut, at: Vector2, gnawed: float, rng: RandomNumberGenerator) -> void:
	var g := float(stage_of(gnawed)) / STAGES
	var z := at.y + 0.2
	var light := _light()
	for k in 7:
		var rank := rng.randf_range(0.0, 0.75)
		var a := Vector2(at.x + rng.randf_range(-1.1, -0.2), rng.randf_range(0.2, 1.4))
		var b := Vector2(at.x + rng.randf_range(0.2, 1.1), rng.randf_range(0.2, 1.4))
		if g >= 1.0 or g > rank + 0.25:
			continue
		var bite := clampf((g - rank) * 3.0, 0.0, 1.0)
		var e := a.lerp(b, 1.0 - bite * 0.6)
		cut.beam(Vector3(a.x, a.y, z), Vector3(e.x, e.y, z), 0.12, 0.1, TAR)
		_vsliver(cut, a + Vector2(0.05, 0.05), a.lerp(e, 0.6) + Vector2(0.0, 0.05), 0.05, z + 0.06)
		if bite > 0.0:
			PK.lit_tri(cut, Vector3(e.x, e.y + 0.06, z + 0.07), Vector3(e.x, e.y - 0.06, z + 0.07), Vector3(e.x + 0.14, e.y, z + 0.07), Vector3(0, 0, 1), light, BONE)
	var clods := int(round(9.0 * (1.0 - g)))
	for k in clods:
		var c := Vector3(at.x + rng.randf_range(-0.9, 0.9), rng.randf_range(0.1, 1.2), z - 0.05)
		cut.block(c.x - 0.18, c.x + 0.18, c.z - 0.15, c.z + 0.1, c.y - 0.14, c.y + 0.14, STONE if rng.randf() < 0.5 else EARTH, BLACK, 0.06)


## The Starstone: a low rough stone, red (its face, red_face(), printed apart in
## our red), sunk in the ground, its edges black.
## Gnawed, chips come off it and cracks run into it, cut in bone.
static func _stone(cut: HK.Cut, at: Vector2, gnawed: float, rng: RandomNumberGenerator) -> void:
	var c := Vector2(at.x, at.y - 2.6)
	var foot := PackedVector2Array()
	for e in 9:
		var b := TAU * float(e) / 9.0 + rng.randf_range(-0.15, 0.15)
		foot.append(c + Vector2(cos(b) * 1.2, sin(b) * 0.9) * rng.randf_range(0.85, 1.05))
	cut.prism(foot, 0.0, 1.05, 0.2, BLACK, BLACK)
	var g := float(stage_of(gnawed)) / STAGES
	var light := _light()
	# Its one lit facet, a bone cut on its sunward shoulder.
	PK.lit_tri(cut, Vector3(c.x - 0.7, 1.08, c.y + 0.1), Vector3(c.x - 0.45, 1.08, c.y - 0.3), Vector3(c.x - 0.2, 1.08, c.y + 0.25), Vector3.UP, light, BONE)
	var cracks := int(round(g * 7.0))
	for k in cracks:
		var a := rng.randf_range(0.0, TAU)
		var from := c + Vector2(cos(a) * 0.75, sin(a) * 0.55)
		var to := c + Vector2(cos(a + rng.randf_range(-0.6, 0.6)) * 0.2, sin(a) * 0.15)
		var side := (to - from).orthogonal().normalized() * rng.randf_range(0.05, 0.08)
		PK.lit_tri(cut, Vector3(from.x - side.x, 1.07, from.y - side.y), Vector3(from.x + side.x, 1.07, from.y + side.y), Vector3(to.x, 1.07, to.y), Vector3.UP, light, BONE)


## The Starstone's red face: the top of the stone _stone() cuts (the same foot, from
## the same die), laid just over it. Printed unshaded in our red (red_material()),
## as the page pass keeps our red only where it is red on the screen.
static func red_face() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["shire_leaf", "starstone"])
	var d := Land.door("starstone")
	var c := Vector2(d.x, d.z - 2.6)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var foot: Array[Vector2] = []
	for e in 9:
		var b := TAU * float(e) / 9.0 + rng.randf_range(-0.15, 0.15)
		foot.append(c + Vector2(cos(b) * 1.2, sin(b) * 0.9) * rng.randf_range(0.85, 1.05))
	for e in 9:
		var p := c + (foot[e] - c) * 0.66
		var q := c + (foot[(e + 1) % 9] - c) * 0.66
		for v: Vector2 in [c, q, p]:
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(v.x, 1.062, v.y))
	return st.commit()


static func red_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = RED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
