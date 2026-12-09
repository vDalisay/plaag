extends MeshInstance3D
## The black page over the Shire's unreached land and round its edge (docs/adr/0011):
## the same black as the enemy's ground, lying over the land like a block not yet
## cut. It is laid in rough chips, each a torn polygon a little over two metres
## across, so its edge is never a line: chips stand out past it and bite into it,
## and along that edge the knife's gouges run into the black in bone.
##
## A reveal cuts the black away from one patch once: the chips nearest the land
## already walked go first, a few at each drawing (twelve a second, never a fade),
## each one jerked up off the page and turned over two drawings before it is gone,
## the gouged edge following them in. Reduced motion takes the chips away in four
## drawings with none thrown.
##
## The page lies LIFT metres over the ground, so the hedges and trees under it stay
## covered, and is laid that much further south than the land it covers, so that
## from the camera's slant it sits over that land and not north of it.

const HK := preload("res://scripts/town/harbour_kit.gd")
const PK := preload("res://scripts/town/pits_kit.gd")
const FK := preload("res://scripts/town/field_kit.gd")
const Land := preload("res://scripts/modes/endless/shire/shire_land.gd")

const BLACK := HK.BLACK
const BONE := HK.BONE
## The page's height over the ground, and the camera's pitch it is laid against.
const LIFT := 7.0
const PITCH_DEG := 65.0
## A chip's spacing, and how ragged it is.
const CHIP := 2.3
## The black round the land: how far it reaches in from the land's edge (metres,
## wandering between these) and how far out past it.
const RIM_IN := Vector2(2.0, 6.5)
const RIM_OUT := 26.0
## Along the north edge, where the thresholds stand, it reaches in only this far.
const NORTH_IN := Vector2(-1.0, 0.6)
## The reveal: seconds for the cut, the drawings a second, drawings a chip flies.
const CUT_TIME := 1.6
const FPS := 12.0
const FLY := 2

## Chips: {"poly": PackedVector2Array (x, z on the ground), "c": Vector2, "rank":
## float, "patch": String ("" for the rim), "cell": Vector2i}, and which are lying.
var chips: Array[Dictionary] = []
var _lying := {}            # index -> true
var _flying := {}           # index -> drawings since it was cut
var _cells := {}            # [patch, cell] -> index (who neighbours whom)
var _cutting := ""
var _cut_t := 0.0
var _drawing := -1
var _reduced := false
var _rng := RandomNumberGenerator.new()

signal cut_done(patch: String)


func _ready() -> void:
	material_override = HK.material()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 16.0
	set_process(false)


## Lays the page: the rim round the land, and the patches `ids` (Areas' ids).
func lay(ids: Array[String], reduced: bool) -> void:
	_reduced = reduced
	chips.clear()
	_lying.clear()
	_flying.clear()
	_cells.clear()
	_rng.seed = 1351
	_lay_rim()
	for id: String in ids:
		_lay_patch(id)
	_build()


## Whether the patch `id` is still (partly) under the page.
func covers(id: String) -> bool:
	for i: int in _lying:
		if str(chips[i]["patch"]) == id:
			return true
	return false


## Cuts the page away from the patch `id` over CUT_TIME (at once if `now`).
func cut_away(id: String, now := false) -> void:
	_cutting = id
	_cut_t = 0.0
	_drawing = -1
	if now:
		_finish_cut()
		return
	set_process(true)


## Stops a reveal under way, the rest of its chips gone at once.
func finish() -> void:
	if _cutting != "":
		_finish_cut()


func is_cutting() -> bool:
	return _cutting != ""


func _process(delta: float) -> void:
	if _cutting == "":
		set_process(false)
		return
	_cut_t += delta
	var drawing := int(_cut_t * FPS)
	if drawing == _drawing:
		return
	_drawing = drawing
	var share := clampf(_cut_t / CUT_TIME, 0.0, 1.0)
	if _reduced:
		share = floorf(share * 4.0) / 4.0
	for i: int in _flying.keys():
		_flying[i] = int(_flying[i]) + 1
		if int(_flying[i]) > FLY:
			_flying.erase(i)
	for i: int in _lying.keys():
		if str(chips[i]["patch"]) == _cutting and float(chips[i]["rank"]) <= share:
			_lying.erase(i)
			if not _reduced:
				_flying[i] = 0
	_build()
	if share >= 1.0 and _flying.is_empty():
		_finish_cut()


func _finish_cut() -> void:
	var id := _cutting
	for i: int in _lying.keys():
		if str(chips[i]["patch"]) == id:
			_lying.erase(i)
	_flying.clear()
	_cutting = ""
	set_process(false)
	_build()
	cut_done.emit(id)


# ---------------------------------------------------------------- laying
func _lay_rim() -> void:
	var out := Land.LAND.grow(RIM_OUT)
	var nx := int(ceil(out.size.x / CHIP))
	var nz := int(ceil(out.size.y / CHIP))
	var noise := FastNoiseLite.new()
	noise.seed = 7
	noise.frequency = 0.06
	for j in nz:
		for i in nx:
			var c := out.position + Vector2(i + 0.5, j + 0.5) * CHIP
			var wander := 0.5 + 0.5 * noise.get_noise_2d(c.x, c.y)
			var reach := lerpf(RIM_IN.x, RIM_IN.y, wander)
			# Along the north the thresholds stand with their backs to the black:
			# there it comes no further than the land's edge, behind them.
			var north := lerpf(NORTH_IN.x, NORTH_IN.y, wander)
			var inner := Land.LAND.grow_individual(-reach, -north, -reach, -reach)
			if inner.has_point(c):
				continue
			_add_chip("", Vector2i(i, j), c, 0.0)


func _lay_patch(id: String) -> void:
	var r := Land.patch(id)
	if not r.has_area():
		return
	var nx := int(ceil(r.size.x / CHIP))
	var nz := int(ceil(r.size.y / CHIP))
	# The cut begins on the patch's side nearest the land's middle and runs away.
	var from := Vector2(clampf(0.0, r.position.x, r.end.x), clampf(0.0, r.position.y, r.end.y))
	var far := 0.0
	for corner: Vector2 in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
		far = maxf(far, corner.distance_to(from))
	for j in nz:
		for i in nx:
			var c := r.position + Vector2(i + 0.5, j + 0.5) * CHIP
			var rank := clampf(c.distance_to(from) / maxf(far, 1.0) * 0.86 + _rng.randf_range(0.0, 0.14), 0.0, 1.0)
			_add_chip(id, Vector2i(i, j), c, rank)


func _add_chip(patch: String, cell: Vector2i, c: Vector2, rank: float) -> void:
	var at := c + Vector2(_rng.randf_range(-0.3, 0.3), _rng.randf_range(-0.3, 0.3)) * CHIP
	var poly := PackedVector2Array()
	var n := 7
	var turn := _rng.randf_range(0.0, TAU)
	for k in n:
		var a := turn + TAU * float(k) / n + _rng.randf_range(-0.25, 0.25)
		poly.append(at + Vector2(cos(a), sin(a)) * CHIP * _rng.randf_range(0.8, 1.08))
	_cells[[patch, cell]] = chips.size()
	_lying[chips.size()] = true
	chips.append({"poly": poly, "c": at, "rank": rank, "patch": patch, "cell": cell})


# ---------------------------------------------------------------- printing
func _build() -> void:
	var cut := HK.Cut.new()
	var shift := LIFT / tan(deg_to_rad(PITCH_DEG))
	var light := PK.lit(1.0)
	var any := false
	for i: int in _lying:
		var ch: Dictionary = chips[i]
		var poly: PackedVector2Array = ch["poly"]
		var lifted := PackedVector2Array()
		for p in poly:
			lifted.append(p + Vector2(0.0, shift))
		cut.floor_at(lifted, LIFT, BLACK)
		any = true
		# The knife's gouges where the page ends: bone cuts from the open side in.
		var cell: Vector2i = ch["cell"]
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([ch["patch"], cell])
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var other: Variant = _cells.get([ch["patch"], cell + d])
			var open := other == null or not _lying.has(int(other))
			if ch["patch"] == "" and other == null:
				# The rim's own outer side is the world's end: no edge there.
				var probe: Vector2 = ch["c"] + Vector2(d) * CHIP
				open = Land.LAND.grow(-0.5).has_point(probe)
			if not open or rng.randf() < 0.35:
				continue
			var c: Vector2 = ch["c"] + Vector2(0.0, shift)
			var edge := c + Vector2(d) * CHIP * 0.72
			var inward := -Vector2(d)
			var side := Vector2(-inward.y, inward.x) * rng.randf_range(-0.5, 0.5)
			var long := rng.randf_range(0.9, 2.0)
			FK.sliver(cut, edge + side, edge + side + (inward + side * 0.3).normalized() * long, rng.randf_range(0.14, 0.24), LIFT + 0.02, BONE, light, 0.3, 4)
	# Chips thrown off the page as it is cut: up, turning, smaller.
	for i: int in _flying:
		var ch: Dictionary = chips[i]
		var k := int(_flying[i]) + 1
		var c: Vector2 = ch["c"] + Vector2(0.0, shift)
		var up := LIFT + 0.9 * k
		var tilt := 0.5 * k * (1.0 if i % 2 == 0 else -1.0)
		var scale := 1.0 - 0.28 * k
		var poly: PackedVector2Array = ch["poly"]
		var pts: Array[Vector3] = []
		for p in poly:
			var q := (p + Vector2(0.0, shift) - c) * scale
			pts.append(Vector3(c.x + q.x, up + q.x * sin(tilt), c.y + q.y + 0.4 * k))
		for e in range(1, pts.size() - 1):
			cut.tri(pts[0], pts[e], pts[e + 1], Vector3.UP, BLACK)
		# Its underside's lit edge, the wood showing.
		PK.lit_tri(cut, pts[0] + Vector3(0, 0.03, 0), pts[1] + Vector3(0, 0.03, 0), pts[0].lerp(pts[3], 0.3) + Vector3(0, 0.03, 0), Vector3.UP, light, BONE)
		any = true
	mesh = cut.commit() if any else null
