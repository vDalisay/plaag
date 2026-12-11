extends Node3D
## The road's dead (docs/plan/first-night.md): what the First Night's road passes
## between the Hanged King's tree and the Town's gate, so that the land reads as
## forsaken, the plague and the Town's justice in it everywhere. Gibbets with a man
## rotting in each cage, heads on stakes at a field gate, the shrouded dead laid
## out on the verge for a cart that has stopped coming, fresh graves with their
## crosses and a grave still open, a breaking wheel up on its pole with what is
## left of a man woven through it, bones in the grass; at the gate, two heads on
## pikes. Crows on all of it.
##
## Cut on the Countryside's page (field_kit.gd, pits_kit.gd): black masses, the
## light lifted out of their tops and camera sides in bone, red only where
## something still bleeds. Nothing here is in the road itself: it stands on the
## verges and in the fields beyond the hedges, where the rats never have to go.

const HK := preload("res://scripts/town/harbour_kit.gd")
const PK := preload("res://scripts/town/pits_kit.gd")
const Kit := preload("res://scripts/town/field_kit.gd")
const FirstNight := preload("res://scripts/modes/endless/first_night/first_night.gd")
const Crows := preload("res://scripts/modes/endless/street_crows.gd")
const Mauled := preload("res://scripts/modes/endless/first_night/mauled.gd")

const BLOOD := Color(0.80, 0.11, 0.07)
## Seen from +z (toward the camera).
const TOWARD := Vector3(0.0, 0.42, 0.91)
## [x, z off the road, turn] of each; the hedges stand 4.1 m off the road's middle
## (field_chunk.gd FRONT_Z), so what is by the road stands on the verge inside
## them, the rest out in the fields beyond. North (-z) is away from the camera.
const GIBBETS := [[34.0, 3.0, 0.3], [126.0, 3.1, -0.4], [214.0, 2.9, 0.15]]
const STAKES := [66.0, 2.9]
const SHROUDED := [[58.0, -2.9], [61.0, -3.0], [64.0, -2.85], [190.0, -2.9], [192.8, -3.0]]
const GRAVES := [98.0, 7.2]
const WHEEL := [152.0, 7.0]
const CART := [185.5, -2.6]
const BONES := [[12.0, 2.9], [46.0, -2.9], [83.0, 2.8], [117.0, -2.9], [141.0, 2.9], [170.0, -2.8], [203.0, 2.9], [224.0, -2.9]]
## The tall ones drawn larger than life, so that they read over the road from the
## camera's height.
const TALL := 1.4

var game: Node
var _perches: Array = []
var _xf := Transform3D.IDENTITY


func setup(round: Node, gate_x: float, wall_z: float) -> void:
	game = round
	name = "RoadDead"
	if DisplayServer.get_name() == "headless":
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 4407
	var z := FirstNight.ROAD_Z
	# One block a stretch of the road, so that what is out of the picture is culled.
	var parts := {}
	for g: Array in GIBBETS:
		_tall(Vector3(g[0], 0.0, z + g[1]), func(cut: HK.Cut) -> void: _gibbet(cut, Vector3.ZERO, g[2], rng))
	_tall(Vector3(STAKES[0], 0.0, z + STAKES[1]), func(cut: HK.Cut) -> void: _stakes(cut, Vector3.ZERO, 5, rng))
	for s: Array in SHROUDED:
		PK.shroud(_cut(parts, s[0]), Vector3(s[0], 0.02, z + s[1]), rng.randf_range(-0.2, 0.2), rng.randf_range(1.6, 1.85), rng)
	_graves(_cut(parts, GRAVES[0]), Vector3(GRAVES[0], 0.0, z + GRAVES[1]), rng)
	_tall(Vector3(WHEEL[0], 0.0, z + WHEEL[1]), func(cut: HK.Cut) -> void: _wheel(cut, Vector3.ZERO, rng))
	PK.dead_cart(_cut(parts, CART[0]), Vector2(CART[0], z + CART[1]), 0.12, 1.0, 3, rng)
	_perch(Vector3(CART[0] - 1.1, 1.05, z + CART[1] - 0.5), 0.4)
	_perch(Vector3(SHROUDED[1][0], 0.3, z + SHROUDED[1][1]), 1.2)
	for b: Array in BONES:
		_bones(_cut(parts, b[0]), Vector3(b[0], 0.0, z + b[1]), rng)
	# At the gate: two heads on pikes, either side of it, by the wall.
	for side: float in [-1.0, 1.0]:
		var at := Vector3(gate_x + side * 6.2, 0.0, wall_z + 1.3)
		_tall(at, func(cut: HK.Cut) -> void: _pike_head(cut, Vector3.ZERO, side * 0.12, rng))
	for key: int in parts:
		var m := MeshInstance3D.new()
		m.name = "Dead%d" % key
		m.mesh = Mauled.inked((parts[key] as HK.Cut).commit())
		add_child(m)
	_gather_crows()


## A tall one, cut about its own foot and set down at `at` TALL times life; its
## crows' perches go with it.
func _tall(at: Vector3, draw: Callable) -> void:
	var cut := HK.Cut.new()
	_xf = Transform3D(Basis().scaled(Vector3.ONE * TALL), at)
	draw.call(cut)
	_xf = Transform3D.IDENTITY
	var m := MeshInstance3D.new()
	m.name = "Tall%d" % get_child_count()
	m.mesh = Mauled.inked(cut.commit())
	m.transform = Transform3D(Basis().scaled(Vector3.ONE * TALL), at)
	add_child(m)


func _cut(parts: Dictionary, x: float) -> HK.Cut:
	var key := floori(x / 28.0)
	if not parts.has(key):
		parts[key] = HK.Cut.new()
	return parts[key]


func _perch(at: Vector3, yaw: float) -> void:
	_perches.append([_xf * at, yaw])


## Crows on the gibbets' arms and cages, the wheel and the cart.
func _gather_crows() -> void:
	if game.get("_k") == null or _perches.is_empty():
		return
	var crows := Crows.new()
	if game.prey and game.prey.figures:
		crows.birds = game.prey.figures.crows
	crows.reduce_motion = UiKit.reduce_motion()
	add_child(crows)
	crows.top_level = true
	crows.base_count = mini(9, _perches.size())
	var lo := Vector2(INF, INF)
	var hi := -lo
	for p: Array in _perches:
		var v: Vector3 = p[0]
		lo = Vector2(minf(lo.x, v.x), minf(lo.y, v.z))
		hi = Vector2(maxf(hi.x, v.x), maxf(hi.y, v.z))
	crows.setup(game._k, Rect2(lo - Vector2.ONE * 8.0, hi - lo + Vector2.ONE * 16.0), hash([int(game.world_seed), "road_dead"]))
	for p: Array in _perches:
		crows.add_perch(null, p[0], p[1])
	crows.populate()


# ------------------------------------------------------------------ the cutting
## A beam with its lit edge: the bone along its top on the camera's side, broken
## into lengths.
static func _timber(cut: HK.Cut, a: Vector3, b: Vector3, w: float, rng: RandomNumberGenerator) -> void:
	cut.beam(a, b, w, w, HK.TAR)
	var along := b - a
	var up := Vector3.UP if absf(along.normalized().y) < 0.8 else Vector3.BACK
	var lip := (up * 0.5 + Vector3.BACK * 0.5).normalized() * w * 0.52
	var t := rng.randf_range(0.0, 0.15)
	while t < 0.92:
		var l := rng.randf_range(0.18, 0.42)
		var e := minf(t + l, 0.97)
		cut.beam(a + along * t + lip, a + along * e + lip, w * 0.22, w * 0.18, HK.BONE)
		t = e + rng.randf_range(0.08, 0.22)


## A gibbet: a post, its arm and brace, a chain, and an iron cage turned a little on
## it with a man rotted down in it, his legs through its foot and one arm out of
## its bars, his head on his chest.
func _gibbet(cut: HK.Cut, base: Vector3, turn: float, rng: RandomNumberGenerator) -> void:
	var b := Basis(Vector3.UP, turn)
	var top := base + Vector3.UP * 4.6
	_timber(cut, base - Vector3.UP * 0.2, top, 0.3, rng)
	var arm := top + b * Vector3(1.9, -0.2, 0.0)
	_timber(cut, top + b * Vector3(-0.25, -0.2, 0.0), arm + b * Vector3(0.15, 0.0, 0.0), 0.24, rng)
	_timber(cut, base + Vector3.UP * 3.3 + b * Vector3(0.05, 0.0, 0.0), top + b * Vector3(1.05, -0.24, 0.0), 0.16, rng)
	# Its foot: stones heaped round the post.
	for k in 5:
		var a := TAU * float(k) / 5.0 + rng.randf()
		var c := base + Vector3(cos(a), 0.0, sin(a)) * rng.randf_range(0.35, 0.55)
		cut.post(c, rng.randf_range(0.16, 0.24), rng.randf_range(0.12, 0.24), 5, HK.BLACK, HK.GREY)
	# The chain, three links.
	var hang := arm + Vector3.DOWN * 0.1
	for k in 3:
		var low := hang + Vector3(0.06 if k % 2 else -0.06, -0.22, 0.0)
		cut.beam(hang, low, 0.07, 0.03, HK.BLACK)
		hang = low
	_perch(arm + Vector3.UP * 0.14, turn + 0.4)
	_perch(top + Vector3.UP * 0.16, turn + 2.6)
	_cage(cut, hang, turn + rng.randf_range(-0.3, 0.3), rng)


func _cage(cut: HK.Cut, hang: Vector3, turn: float, rng: RandomNumberGenerator) -> void:
	var top := hang + Vector3.DOWN * 0.1
	var foot := top + Vector3.DOWN * 1.9
	var r := 0.42
	var n := 7
	var ring_top: Array[Vector3] = []
	var ring_foot: Array[Vector3] = []
	for k in n:
		var a := turn + TAU * float(k) / n
		ring_top.append(top + Vector3(cos(a), 0.0, sin(a)) * r * 0.7)
		ring_foot.append(foot + Vector3(cos(a), 0.0, sin(a)) * r)
	# The man in it, first, so its bars are cut over him.
	var chest := foot + Vector3.UP * 1.2
	cut.beam(foot + Vector3.UP * 0.35, chest, 0.46, 0.34, HK.BLACK)
	var head := chest + Vector3(0.08, 0.06, 0.12)
	cut.post(head - Vector3.UP * 0.12, 0.17, 0.3, 6, HK.BLACK, HK.BLACK)
	# What the crows left of his face, and his ribs through his shirt.
	cut.quad(head + Vector3(-0.1, 0.06, 0.17), head + Vector3(0.1, 0.06, 0.17), head + Vector3(0.08, -0.08, 0.18), head + Vector3(-0.07, -0.09, 0.18), TOWARD, HK.BONE)
	for e: float in [-0.05, 0.05]:
		cut.quad(head + Vector3(e - 0.025, 0.04, 0.19), head + Vector3(e + 0.025, 0.04, 0.19), head + Vector3(e + 0.02, 0.0, 0.19), head + Vector3(e - 0.02, 0.0, 0.19), TOWARD, HK.BLACK)
	for k in 3:
		var y := chest.y - 0.18 - 0.16 * k
		var w := 0.16 - 0.02 * k
		cut.beam(Vector3(chest.x - w, y, chest.z + 0.18), Vector3(chest.x + w, y - 0.03, chest.z + 0.19), 0.04, 0.03, HK.BONE)
	# Legs down through the cage's foot, the feet bare and long.
	for s: float in [-1.0, 1.0]:
		var hip := foot + Vector3(s * 0.12, 0.4, 0.0)
		var heel := foot + Vector3(s * 0.16, -0.85, 0.04)
		cut.beam(hip, heel, 0.13, 0.13, HK.BLACK)
		cut.beam(heel, heel + Vector3(s * 0.03, -0.04, 0.2), 0.09, 0.07, HK.BLACK)
		cut.beam(heel + Vector3(0.0, 0.0, 0.05), heel + Vector3(0.0, 0.3, 0.07), 0.03, 0.02, HK.BONE)
	# One arm out between the bars, hanging.
	var shoulder := chest + Vector3(0.22, 0.0, 0.05)
	var elbow := shoulder + Vector3(0.38, -0.32, 0.12)
	cut.beam(shoulder, elbow, 0.11, 0.11, HK.BLACK)
	cut.beam(elbow, elbow + Vector3(0.06, -0.62, 0.05), 0.09, 0.09, HK.BLACK)
	cut.beam(elbow + Vector3(0.05, -0.62, 0.05), elbow + Vector3(0.06, -0.86, 0.06), 0.03, 0.03, HK.BONE)
	# Rags off him.
	for k in 3:
		var at := chest + Vector3(rng.randf_range(-0.2, 0.2), -0.75, 0.15)
		cut.tri(at + Vector3(-0.1, 0.0, 0.0), at + Vector3(0.1, 0.0, 0.0), at + Vector3(rng.randf_range(-0.05, 0.05), -rng.randf_range(0.3, 0.5), 0.02), TOWARD, HK.BLACK)
	# The cage: a bowed hoop at its head, a ring at its foot, bars between.
	for k in n:
		cut.beam(ring_top[k], ring_top[(k + 1) % n], 0.06, 0.05, HK.BLACK)
		cut.beam(ring_foot[k], ring_foot[(k + 1) % n], 0.07, 0.06, HK.BLACK)
		var mid := ring_top[k].lerp(ring_foot[k], 0.5) + (ring_foot[k] - foot).normalized() * 0.08
		cut.beam(ring_top[k], mid, 0.05, 0.05, HK.BLACK)
		cut.beam(mid, ring_foot[k], 0.05, 0.05, HK.BLACK)
		# The bar's light, on the camera's side only.
		if (ring_foot[k] - foot).dot(Vector3.BACK) > 0.1:
			cut.beam(mid + Vector3(0.0, 0.25, 0.03), mid + Vector3(0.0, -0.3, 0.035), 0.02, 0.01, HK.BONE)
	cut.beam(top, top + Vector3.UP * 0.12, 0.05, 0.05, HK.BLACK)
	_perch(top + Vector3.UP * 0.05, turn + 1.4)


## Heads on stakes at a field gate, leaning every way, each a black lump with what
## shows of its jaw and a red drip down the wood.
func _stakes(cut: HK.Cut, at: Vector3, count: int, rng: RandomNumberGenerator) -> void:
	for k in count:
		var base := at + Vector3((float(k) - (count - 1) * 0.5) * 0.85 + rng.randf_range(-0.15, 0.15), 0.0, rng.randf_range(-0.3, 0.3))
		var lean := Vector3(rng.randf_range(-0.22, 0.22), 1.0, rng.randf_range(-0.12, 0.12)).normalized()
		var top := base + lean * rng.randf_range(1.7, 2.3)
		_timber(cut, base - Vector3.UP * 0.2, top + lean * 0.15, 0.11, rng)
		_head(cut, top, rng)
		cut.beam(top - lean * 0.12 + Vector3.BACK * 0.06, top - lean * rng.randf_range(0.4, 0.75) + Vector3.BACK * 0.065, 0.035, 0.02, BLOOD)
		if k % 2 == 0:
			_perch(top + Vector3.UP * 0.32, rng.randf_range(0.0, TAU))


static func _head(cut: HK.Cut, at: Vector3, rng: RandomNumberGenerator) -> void:
	cut.post(at - Vector3.UP * 0.06, 0.17, 0.34, 6, HK.BLACK, HK.BLACK)
	# Hair, a few black hanks off it.
	for k in 3:
		var a := rng.randf_range(0.0, TAU)
		var from := at + Vector3(cos(a) * 0.15, 0.22, sin(a) * 0.15)
		cut.tri(from, from + Vector3(cos(a) * 0.05, 0.03, sin(a) * 0.05), from + Vector3(cos(a) * 0.12, -0.3, sin(a) * 0.12), TOWARD, HK.BLACK)
	# The jaw hanging open, the teeth in it.
	var f := at + Vector3(0.0, 0.0, 0.17)
	cut.quad(f + Vector3(-0.09, 0.02, 0.0), f + Vector3(0.09, 0.02, 0.0), f + Vector3(0.06, -0.1, 0.01), f + Vector3(-0.06, -0.1, 0.01), TOWARD, BLOOD)
	for k in 4:
		var x := -0.06 + 0.04 * k
		cut.tri(f + Vector3(x - 0.015, 0.02, 0.01), f + Vector3(x + 0.015, 0.02, 0.01), f + Vector3(x, -0.03, 0.012), TOWARD, HK.BONE)
	for e: float in [-0.06, 0.06]:
		cut.tri(f + Vector3(e - 0.03, 0.14, 0.0), f + Vector3(e + 0.03, 0.14, 0.0), f + Vector3(e, 0.09, 0.005), TOWARD, HK.BONE)


## A row of fresh graves beyond the hedge, a cross at each head, and one still open
## with the spade in its heap.
func _graves(cut: HK.Cut, at: Vector3, rng: RandomNumberGenerator) -> void:
	for k in 4:
		var c := Vector2(at.x + float(k) * 2.4 + rng.randf_range(-0.2, 0.2), at.z + rng.randf_range(-0.3, 0.3))
		PK.mound(cut, c, Vector2(1.0, 2.1), PI * 0.5 + rng.randf_range(-0.12, 0.12), 1.0, rng, k == 3)
		var foot := Vector3(c.x + rng.randf_range(-0.1, 0.1), 0.0, c.y - 1.35)
		var lean := Vector3(rng.randf_range(-0.18, 0.18), 1.0, rng.randf_range(-0.1, 0.1)).normalized()
		var top := foot + lean * rng.randf_range(1.2, 1.55)
		_timber(cut, foot - Vector3.UP * 0.2, top, 0.1, rng)
		var across := lean.cross(Vector3.BACK).normalized()
		var arm := foot + lean * (top - foot).length() * 0.72
		_timber(cut, arm - across * 0.38, arm + across * 0.38 + Vector3.UP * rng.randf_range(-0.08, 0.08), 0.09, rng)
		if k == 1:
			_perch(top + Vector3.UP * 0.07, 0.3)
	# The open one: black, its lip cut in bone.
	var pit := Rect2(Vector2(at.x - 3.0, at.z - 1.0), Vector2(1.0, 2.0))
	var mouth: Dictionary = PK.pit_outline(pit, 77)
	PK.pit(cut, pit, mouth, 0.9, 1.0, 1, rng)


## The breaking wheel up on its pole, lying flat, what is left of a man woven
## through its spokes, his limbs over its rim.
func _wheel(cut: HK.Cut, at: Vector3, rng: RandomNumberGenerator) -> void:
	var top := at + Vector3.UP * 4.0
	_timber(cut, at - Vector3.UP * 0.2, top, 0.24, rng)
	var c := top + Vector3.UP * 0.12
	PK.wheel(cut, c, 1.15, Vector3(0.05, 1.0, 0.22), 8, 1.0)
	# Him, flat on it, bent wrong.
	cut.beam(c + Vector3(-0.5, 0.16, 0.05), c + Vector3(0.45, 0.18, -0.05), 0.42, 0.22, HK.BLACK)
	cut.post(c + Vector3(0.62, 0.12, -0.02), 0.16, 0.24, 6, HK.BLACK, HK.BLACK)
	for limb: Array in [[Vector3(-0.4, 0.2, 0.2), Vector3(-1.05, 0.0, 0.75), Vector3(-1.2, -0.65, 0.9)], [Vector3(-0.42, 0.2, -0.15), Vector3(-1.1, 0.05, -0.55), Vector3(-1.25, -0.5, -0.5)],
			[Vector3(0.3, 0.2, 0.22), Vector3(0.75, 0.1, 0.95), Vector3(0.85, -0.55, 1.1)], [Vector3(0.32, 0.2, -0.2), Vector3(1.0, 0.05, -0.65)]]:
		for k in limb.size() - 1:
			cut.beam(c + (limb[k] as Vector3), c + (limb[k + 1] as Vector3), 0.11, 0.1, HK.BLACK)
	for k in 3:
		cut.beam(c + Vector3(-0.3 + 0.2 * k, 0.29, 0.1), c + Vector3(-0.25 + 0.2 * k, 0.29, -0.12), 0.035, 0.02, HK.BONE)
	cut.beam(c + Vector3(0.0, 0.3, 0.12), c + Vector3(-0.05, -0.8, 0.25), 0.03, 0.02, BLOOD)
	_perch(c + Vector3(1.05, 0.2, 0.3), 0.8)
	_perch(c + Vector3(-0.9, 0.2, -0.65), 2.5)
	_perch(c + Vector3(0.55, 0.42, -0.05), 1.7)


## Bones in the grass: a skull, a long bone or two.
static func _bones(cut: HK.Cut, at: Vector3, rng: RandomNumberGenerator) -> void:
	PK.skull(cut, at, rng.randf_range(0.0, TAU), rng.randf_range(0.9, 1.15))
	for k in rng.randi_range(1, 3):
		var o := Vector3(rng.randf_range(-0.9, 0.9), 0.0, rng.randf_range(-0.4, 0.4))
		PK.long_bone(cut, at + o, rng.randf_range(0.0, TAU), rng.randf_range(0.35, 0.55))


## A pike by the gate with a head on it, newer than the road's, still red.
func _pike_head(cut: HK.Cut, at: Vector3, lean_x: float, rng: RandomNumberGenerator) -> void:
	var lean := Vector3(lean_x, 1.0, 0.0).normalized()
	var top := at + lean * 3.1
	_timber(cut, at - Vector3.UP * 0.2, top + lean * 0.5, 0.1, rng)
	var s := lean.cross(Vector3.BACK).normalized()
	cut.tri(top + lean * 0.5 - s * 0.08, top + lean * 0.5 + s * 0.08, top + lean * 0.95, TOWARD, HK.GREY)
	_head(cut, top, rng)
	cut.beam(top - lean * 0.15 + Vector3.BACK * 0.06, top - lean * 1.1 + Vector3.BACK * 0.065, 0.04, 0.02, BLOOD)
	_perch(top + lean * 0.97, rng.randf_range(0.0, TAU))
