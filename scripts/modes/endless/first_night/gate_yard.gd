extends Node3D
## The gate's yard at the First Night's east end (docs/adr/0013): the Town's wall
## along the yard's back (field_chunk.gd YARD_WALL_Z, solid there) and its gate,
## shut until the Gatewarden falls. Rain falls in the yard while he is fought.
##
## Cut as the countryside's walls are (field_kit.gd): a black mass, the light lifted
## off its top and the courses under it; the gate's leaves of tarred planks with grey
## iron; the roofs of the Town black over the wall; rain in slant hairs of black
## that splash in crowns on the stones.

const FieldChunk := preload("res://scripts/town/field_chunk.gd")
const FirstNight := preload("res://scripts/modes/endless/first_night/first_night.gd")
const HK := preload("res://scripts/town/harbour_kit.gd")
const PK := preload("res://scripts/town/pits_kit.gd")
const Kit := preload("res://scripts/town/field_kit.gd")
## The curtain's height and depth, the towers' (metres).
const HIGH := 6.0
const DEEP := 1.8
const TOWER := 9.4
const TOWER_W := 4.2
const LEAF_H := 4.3
const STROKES := 230
## Rain's box round the Lead Rat, its fall and its slant.
const RAIN_BOX := Vector3(64.0, 16.0, 44.0)
const FALL := 24.0
const SLANT := Vector3(-0.22, -1.0, 0.0)
## Splashes where the strokes meet the stones: at most this many at once, one stroke
## in SPLASH_EVERY leaving one, within SPLASH_NEAR (x, z) of the Lead Rat. Each is
## three drawings at 12 a second (impact, crown, the crown broken into drops), in
## one of SPLASH_CUTS cuts, and then nothing.
const SPLASHES := 72
const SPLASH_EVERY := 2
const SPLASH_NEAR := Vector2(24.0, 15.0)
const SPLASH_CUTS := 3
const DRAWINGS := 4
## A splash is too low for the page to rim it: it is cut in black, as the strokes
## read by their black rim in the light.
const SPLASH_INK := HK.BLACK
## The drawings are cut a metre across; the fight is seen from far enough up that
## they are drawn at twice that to read beside strokes 1.5 m long.
const SPLASH_SIZE := 1.9

var night: Node
var raining := false
var gate_open := false
var _gate: StaticBody3D
var _leaves: Array[Node3D] = []
var _rain: MultiMeshInstance3D
var _drops := PackedVector3Array()
var _wet := 0.0
## The splashes: one MultiMesh per drawing of each cut ([cut * DRAWINGS + drawing]),
## and a ring of the splashes alive (where, when, which cut, how big).
var _splash_mm: Array[MultiMesh] = []
var _splash_at := PackedVector3Array()
var _splash_born := PackedFloat32Array()
var _splash_cut := PackedInt32Array()
var _splash_size := PackedFloat32Array()
var _splash_next := 0
var _clock := 0.0


func setup(owner_night: Node) -> void:
	night = owner_night
	name = "GateYard"
	_gate = StaticBody3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(FieldChunk.YARD_GAP, 4.0, 1.8)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position = Vector3(gate_x(), 2.0, wall_z())
	_gate.add_child(cs)
	add_child(_gate)
	if DisplayServer.get_name() != "headless":
		_cut()
		_cut_leaves()
		_make_rain()


## Where the yard begins (x).
func yard_x() -> float:
	return FirstNight.YARD * 28.0 - 14.0


## The gate's middle (x), in the last street's middle.
func gate_x() -> float:
	return FirstNight.LAST * 28.0


func wall_z() -> float:
	return FieldChunk.YARD_WALL_Z


func warden_spot() -> Vector3:
	return Vector3(gate_x() - 8.0, 0.0, FirstNight.ROAD_Z - 4.0)


## Where the Gatewarden keeps to: the yard, off its wall.
func fight_rect() -> Rect2:
	return Rect2(Vector2(yard_x() + 2.0, wall_z() + 1.5), Vector2(gate_x() + 12.0 - yard_x() - 2.0, 30.0))


## Where he follows the Lead Rat: the yard, and the road back west of it to the
## night's start, so a Lead Rat that runs out of the yard does not leave him held at
## its edge with the Colony on him (the user's call of 2026-12-11).
func chase_rect() -> Rect2:
	var r := fight_rect()
	return Rect2(Vector2(0.0, r.position.y), Vector2(r.end.x, r.size.y))


func rain(on: bool) -> void:
	raining = on


func open_gate() -> void:
	gate_open = true
	if is_instance_valid(_gate):
		_gate.queue_free()
	# The leaves swing in, into the Town, the west one a beat behind.
	for i in _leaves.size():
		var leaf := _leaves[i]
		var tw := create_tween()
		tw.tween_interval(0.25 * i)
		tw.tween_property(leaf, "rotation:y", leaf.rotation.y + (1.0 if i == 0 else -1.0) * 1.5, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	GameFeel.shake_camera(get_tree(), 0.18)


## Through the open gate, into the Town.
func through(p: Vector3) -> bool:
	return gate_open and p.z < wall_z() - 1.5 and absf(p.x - gate_x()) < FieldChunk.YARD_GAP


# ------------------------------------------------------------------ the cut
func _cut() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1213
	var cut := HK.Cut.new()
	var light := Kit.lit(1.0)
	var z := wall_z()
	var g0 := gate_x() - FieldChunk.YARD_GAP * 0.5
	var g1 := gate_x() + FieldChunk.YARD_GAP * 0.5
	var x0 := yard_x() - 0.6
	var x1 := gate_x() + 14.6
	_roofs(cut, x0, x1, z - DEEP * 0.5 - 0.4, rng, light)
	_curtain(cut, x0, g0 - TOWER_W, z, rng, light)
	_curtain(cut, g1 + TOWER_W, x1, z, rng, light)
	_tower(cut, g0 - TOWER_W, g0, z, rng, light)
	_tower(cut, g1, g1 + TOWER_W, z, rng, light)
	_arch(cut, g0, g1, z, rng, light)
	var mi := MeshInstance3D.new()
	mi.name = "Wall"
	mi.mesh = cut.commit()
	mi.material_override = Kit.material()
	add_child(mi)


## The curtain: a black run of wall, its merlons' tops lit, a few courses of the
## stones under them taking the light and fewer lower down, rain run down from
## the gaps.
func _curtain(cut: HK.Cut, x0: float, x1: float, z: float, rng: RandomNumberGenerator, light: Vector3) -> void:
	if x1 - x0 < 0.5:
		return
	var front := z + DEEP * 0.5
	cut.block(x0, x1, z - DEEP * 0.5, front, 0.0, HIGH, HK.TAR, HK.TAR)
	var x := x0 + rng.randf_range(0.1, 0.5)
	while x < x1 - 0.8:
		var w := rng.randf_range(0.95, 1.25)
		var broken := rng.randf() < 0.12
		var h := rng.randf_range(0.35, 0.55) if broken else rng.randf_range(0.85, 1.0)
		cut.block(x, minf(x + w, x1), front - 0.55, front, HIGH, HIGH + h, HK.BONE, HK.TAR, 0.03)
		# Down from the gap after it, where the rain runs.
		if rng.randf() < 0.45:
			_drip(cut, x + w + rng.randf_range(0.2, 0.5), front + 0.02, HIGH - 0.1, rng.randf_range(1.0, 2.8), rng)
		x += w + rng.randf_range(0.55, 0.85)
	_courses(cut, x0, x1, front, HIGH, rng, light, [[5.35, 0.28, 0.6], [4.75, 0.26, 0.45], [4.15, 0.26, 0.3], [3.5, 0.24, 0.18], [2.8, 0.24, 0.1], [2.1, 0.22, 0.05]])
	_foot(cut, x0, x1, front, rng)


## A rain-run down a face: a thin bone line, thick under its lip, gone below.
func _drip(cut: HK.Cut, x: float, z: float, top: float, length: float, rng: RandomNumberGenerator) -> void:
	var w := rng.randf_range(0.035, 0.06)
	var bottom := top - length
	var lean := rng.randf_range(-0.08, 0.08)
	cut.tri(Vector3(x - w, top, z), Vector3(x + w, top, z), Vector3(x + lean, bottom, z), Vector3.BACK, HK.BONE)


## Courses of stones on a face at `front` (facing +z), each row [height, depth,
## chance]: slivers of light, a lens each, longest and likeliest toward the light's
## side (-x), so the face dies into black away from it and down it.
func _courses(cut: HK.Cut, x0: float, x1: float, front: float, _top: float, rng: RandomNumberGenerator, light: Vector3, rows: Array) -> void:
	var span := maxf(x1 - x0, 0.1)
	for row: Array in rows:
		var y0: float = row[0]
		var hh: float = row[1]
		var chance: float = row[2]
		var x := x0 + rng.randf_range(0.0, 0.5)
		while x < x1 - 0.5:
			var near := 1.0 - clampf((x - x0) / span, 0.0, 1.0)
			var l := rng.randf_range(0.5, 1.4) * (0.7 + 0.6 * near)
			if rng.randf() < chance * (0.55 + 0.9 * near) and x + l < x1 - 0.05:
				var h := hh * rng.randf_range(0.5, 0.85)
				var mid := y0 + hh * 0.5 + rng.randf_range(-0.03, 0.03)
				var at := front + 0.015
				var fat := rng.randf_range(0.25, 0.45)
				PK.lit_quad(cut, Vector3(x, mid + rng.randf_range(-0.02, 0.02), at), Vector3(x + l * fat, mid - h * 0.5, at),
						Vector3(x + l, mid + rng.randf_range(-0.03, 0.03), at), Vector3(x + l * fat, mid + h * 0.5, at), Vector3.BACK, light, HK.BONE)
			x += l + rng.randf_range(0.12, 0.6)


## Quoins up a corner on the face at `front`: long and short stones by turns from
## `top` down, the light on them failing toward the foot.
func _quoins(cut: HK.Cut, edge: float, inward: float, front: float, top: float, rng: RandomNumberGenerator, light: Vector3) -> void:
	var y := top - 0.15
	var k := 0
	while y > 1.2:
		var h := rng.randf_range(0.36, 0.5)
		var fail := clampf((top - y) / (top - 1.2), 0.0, 1.0)
		if rng.randf() > fail * 0.85:
			var l := (rng.randf_range(0.8, 1.05) if k % 2 == 0 else rng.randf_range(0.42, 0.58)) * (1.0 - fail * 0.35)
			var a := edge + inward * 0.04
			var b := edge + inward * l
			var lo := minf(a, b)
			var hi := maxf(a, b)
			var j := rng.randf_range(-0.04, 0.04)
			PK.lit_quad(cut, Vector3(lo, y - h + j, front + 0.02), Vector3(hi, y - h - j, front + 0.02), Vector3(hi - inward * 0.06 * rng.randf(), y - 0.06, front + 0.02),
					Vector3(lo, y - 0.04, front + 0.02), Vector3.BACK, light, HK.BONE)
		y -= h + rng.randf_range(0.06, 0.12)
		k += 1


## The foot of a face: fallen stones lit on top, clods, and grass come up against it.
func _foot(cut: HK.Cut, x0: float, x1: float, front: float, rng: RandomNumberGenerator) -> void:
	var x := x0 + rng.randf_range(0.2, 1.5)
	while x < x1 - 0.3:
		var r := rng.randf()
		if r < 0.4:
			var w := rng.randf_range(0.18, 0.42)
			var d := rng.randf_range(0.14, 0.3)
			var z := front + rng.randf_range(0.05, 0.6)
			cut.block(x, x + w, z, z + d, 0.0, rng.randf_range(0.1, 0.24), HK.BONE, HK.TAR, 0.02)
		elif r < 0.75:
			Kit.tussock(cut, Vector2(x, front + rng.randf_range(0.1, 0.5)), 1.0, rng, rng.randf_range(0.8, 1.4))
		x += rng.randf_range(0.6, 2.4)


## A gate tower: taller and deeper than the curtain, a slit in it, its corners
## standing up over its top.
func _tower(cut: HK.Cut, x0: float, x1: float, z: float, rng: RandomNumberGenerator, light: Vector3) -> void:
	var front := z + DEEP * 0.5 + 0.9
	var back := z - DEEP * 0.5 - 0.6
	cut.block(x0, x1, back, front, 0.0, TOWER, HK.TAR, HK.TAR)
	for c: Array in [[x0, front - 1.0], [x1 - 1.0, front - 1.0], [x0, back], [x1 - 1.0, back]]:
		cut.block(c[0], float(c[0]) + 1.0, c[1], float(c[1]) + 1.0, TOWER, TOWER + rng.randf_range(0.9, 1.2), HK.BONE, HK.TAR, 0.04)
	for c: Array in [[x0 + 1.25, front - 0.45], [x0 + 1.25, back]]:
		cut.block(c[0], x1 - 1.25, c[1], float(c[1]) + 0.45, TOWER, TOWER + 0.5, HK.BONE, HK.TAR, 0.03)
	# The slit: the black left as it is, a lintel over it and a sill under it, and
	# only its lit jamb cut, so it reads by the dark it leaves.
	var mid := (x0 + x1) * 0.5 + rng.randf_range(-0.3, 0.3)
	var at := front + 0.02
	for c: Array in [[mid - 0.5, 6.42, mid + 0.36, 6.62], [mid - 0.42, 4.5, mid + 0.52, 4.66], [mid - 0.36, 5.55, mid - 0.15, 6.36], [mid - 0.3, 4.72, mid - 0.15, 5.46]]:
		var j := rng.randf_range(-0.03, 0.03)
		PK.lit_quad(cut, Vector3(c[0], c[1] + j, at), Vector3(c[2], c[1] - j, at), Vector3(c[2] - 0.03, c[3], at), Vector3(c[0] + 0.02, c[3] + j, at), Vector3.BACK, light, HK.BONE)
	_quoins(cut, x0, 1.0, front, TOWER, rng, light)
	_courses(cut, x0 + 1.0, x1 - 0.2, front, TOWER, rng, light, [[8.65, 0.3, 0.85], [8.05, 0.28, 0.7], [7.45, 0.26, 0.5], [6.85, 0.26, 0.3], [3.7, 0.24, 0.14], [2.9, 0.22, 0.08]])
	_foot(cut, x0, x1, front, rng)
	for k in 2:
		_drip(cut, rng.randf_range(x0 + 0.4, x1 - 0.4), front + 0.025, TOWER - 0.2, rng.randf_range(2.0, 3.5), rng)


## A polygon (x, y) standing at z, facing the camera (+z).
func _face(cut: HK.Cut, poly: PackedVector2Array, z: float, colour: Color) -> void:
	var tris := Geometry2D.triangulate_polygon(poly)
	for k in range(0, tris.size() - 2, 3):
		cut.tri(Vector3(poly[tris[k]].x, poly[tris[k]].y, z), Vector3(poly[tris[k + 1]].x, poly[tris[k + 1]].y, z),
				Vector3(poly[tris[k + 2]].x, poly[tris[k + 2]].y, z), Vector3.BACK, colour)


## A sliver of light along x lying on a roof's slope (`up` the slope's rise),
## `half` long each way and `w` across at its fattest, tapering to points.
func _slope_cut(cut: HK.Cut, at: Vector3, up: Vector3, half: float, w: float) -> void:
	var rise := up.normalized()
	var out := Vector3(0.0, -rise.z, rise.y)
	var c := at + out * 0.04
	var l := c - Vector3(half, 0.0, 0.0)
	var r := c + Vector3(half * 0.8, 0.0, 0.0)
	var t := c + rise * w * 0.5 + Vector3(-half * 0.2, 0.0, 0.0)
	var b := c - rise * w * 0.5 + Vector3(-half * 0.2, 0.0, 0.0)
	cut.tri(l, t, r, out, HK.BONE)
	cut.tri(l, r, b, out, HK.BONE)


## Over the gap: the arch's stones round the dark, the wall over them.
func _arch(cut: HK.Cut, g0: float, g1: float, z: float, rng: RandomNumberGenerator, light: Vector3) -> void:
	var front := z + DEEP * 0.5 + 0.35
	var spring := LEAF_H - 0.5
	var r := (g1 - g0) * 0.5
	var mid := (g0 + g1) * 0.5
	var top := HIGH + 1.4
	cut.block(g0, g1, z - DEEP * 0.5 - 0.3, front, spring + r, top, HK.BONE, HK.TAR)
	# The face over the gap, the arch's round cut out of it; behind the leaves, black.
	var face := PackedVector2Array()
	var bow := PackedVector2Array()
	for i in 17:
		var a := PI * i / 16.0
		face.append(Vector2(mid - cos(a) * r, spring + sin(a) * r))
		bow.append(Vector2(mid - cos(a) * r, spring + sin(a) * r))
	face.append(Vector2(g1, top))
	face.append(Vector2(g0, top))
	_face(cut, face, front, HK.TAR)
	_face(cut, bow, z - 0.25, HK.BLACK)
	var n := 9
	for i in n:
		var a0 := PI * i / n
		var a1 := PI * (i + 1) / n
		var gap := rng.randf_range(0.03, 0.08)
		var o0 := Vector3(mid - cos(a0 + gap) * r, spring + sin(a0 + gap) * r, front + 0.02)
		var o1 := Vector3(mid - cos(a1 - gap) * r, spring + sin(a1 - gap) * r, front + 0.02)
		var deep := rng.randf_range(0.5, 0.75)
		var i0 := Vector3(mid - cos(a0 + gap) * (r + deep), spring + sin(a0 + gap) * (r + deep), front + 0.02)
		var i1 := Vector3(mid - cos(a1 - gap) * (r + deep), spring + sin(a1 - gap) * (r + deep), front + 0.02)
		PK.lit_quad(cut, o0, o1, i1, i0, Vector3.BACK, light, HK.BONE if i != 4 else HK.GREY)
	# The black under it to the leaves: the arch's depth.
	var under := PackedVector2Array()
	for i in 13:
		var a := PI * i / 12.0
		under.append(Vector2(mid - cos(a) * r, spring + sin(a) * r))
	for i in 12:
		cut.quad(Vector3(under[i].x, under[i].y, front), Vector3(under[i + 1].x, under[i + 1].y, front), Vector3(under[i + 1].x, under[i + 1].y, z - 0.2),
				Vector3(under[i].x, under[i].y, z - 0.2), Vector3.DOWN, HK.BLACK)


## The Town over its wall: black roofs, their ridges lit, a gable here and there,
## a spire. Not walked; a line of them to say where the road goes.
func _roofs(cut: HK.Cut, x0: float, x1: float, z: float, rng: RandomNumberGenerator, _light: Vector3) -> void:
	var x := x0 - 2.0
	while x < x1:
		var w := rng.randf_range(4.5, 7.0)
		var d := rng.randf_range(4.0, 6.0)
		var eave := rng.randf_range(6.4, 8.2)
		var ridge := eave + rng.randf_range(2.4, 3.6)
		var back := z - rng.randf_range(1.0, 4.5)
		var front := back - d
		cut.block(x, x + w, front, back, 0.0, eave, HK.TAR, HK.TAR)
		var m := (back + front) * 0.5
		# The two slopes, the ridge along x.
		cut.quad(Vector3(x - 0.3, eave - 0.3, back + 0.4), Vector3(x + w + 0.3, eave - 0.3, back + 0.4), Vector3(x + w + 0.3, ridge, m), Vector3(x - 0.3, ridge, m), Vector3(0, 0.6, 1), HK.BLACK)
		cut.quad(Vector3(x - 0.3, eave - 0.3, front - 0.4), Vector3(x + w + 0.3, eave - 0.3, front - 0.4), Vector3(x + w + 0.3, ridge, m), Vector3(x - 0.3, ridge, m), Vector3(0, 0.6, -1), HK.TAR)
		cut.beam(Vector3(x - 0.2, ridge + 0.05, m), Vector3(x + w + 0.2, ridge + 0.05, m), 0.16, 0.12, HK.BONE)
		var foot := Vector3(0.0, eave - 0.3, back + 0.4)
		var head := Vector3(0.0, ridge, m)
		for k in rng.randi_range(1, 3):
			var at := x + rng.randf_range(0.6, w - 0.6)
			_slope_cut(cut, foot.lerp(head, rng.randf_range(0.3, 0.8)) + Vector3(at, 0.0, 0.0), head - foot, rng.randf_range(0.5, 1.1), rng.randf_range(0.08, 0.13))
		if rng.randf() < 0.3:
			var cx := x + rng.randf_range(1.0, w - 1.0)
			cut.block(cx - 0.35, cx + 0.35, m - 0.35, m + 0.35, ridge - 0.6, ridge + 1.2, HK.BONE, HK.TAR, 0.05)
		x += w + rng.randf_range(0.2, 1.4)
	# The church's spire, off the road's line, over all of it.
	var sx := gate_x() - 17.0
	var sz := z - 9.0
	cut.block(sx - 1.6, sx + 1.6, sz - 1.6, sz + 1.6, 0.0, 13.0, HK.TAR, HK.TAR)
	var tip := Vector3(sx, 21.0, sz)
	for c: Array in [[Vector2(-1.8, 1.8), Vector2(1.8, 1.8), HK.BLACK], [Vector2(1.8, 1.8), Vector2(1.8, -1.8), HK.TAR], [Vector2(-1.8, -1.8), Vector2(-1.8, 1.8), HK.TAR]]:
		var a: Vector2 = c[0]
		var b: Vector2 = c[1]
		cut.tri(Vector3(sx + a.x, 13.0, sz + a.y), Vector3(sx + b.x, 13.0, sz + b.y), tip, Vector3(a.x + b.x, 0.5, a.y + b.y), c[2])
	cut.beam(Vector3(sx - 1.8, 13.0, sz + 1.85), tip + Vector3(0, -0.2, 0.05), 0.12, 0.08, HK.BONE)


## The two leaves of the gate, each hung on its post so that it swings.
func _cut_leaves() -> void:
	var w := FieldChunk.YARD_GAP * 0.5
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		var hinge := Vector3(gate_x() + side * FieldChunk.YARD_GAP * 0.5, 0.0, wall_z())
		var pivot := Node3D.new()
		pivot.name = "Leaf%d" % i
		pivot.position = hinge
		add_child(pivot)
		var rng := RandomNumberGenerator.new()
		rng.seed = 77 + i
		var cut := HK.Cut.new()
		var light := Kit.lit(1.0)
		# Its planks from the hinge toward the middle (-side), tarred, the light on their edges.
		var from := 0.0
		var to := -side * w
		var x0 := minf(from, to)
		var x1 := maxf(from, to)
		cut.block(x0, x1, -0.14, 0.14, 0.0, LEAF_H - absf(x1 - x0) * 0.08, HK.TAR, HK.TAR)
		var x := x0 + 0.05
		while x < x1 - 0.2:
			var pw := rng.randf_range(0.32, 0.46)
			var top := LEAF_H - 0.1 - rng.randf_range(0.0, 0.25)
			PK.lit_quad(cut, Vector3(x + pw - 0.06, top - rng.randf_range(0.8, 2.2), 0.155), Vector3(x + pw - 0.02, top - rng.randf_range(0.8, 2.2), 0.155),
					Vector3(x + pw - 0.02, top, 0.155), Vector3(x + pw - 0.07, top, 0.155), Vector3.BACK, light, HK.BONE)
			x += pw
		# Its iron: three straps and their nails.
		for y: float in [0.7, 2.1, 3.5]:
			cut.block(x0 + 0.08, x1 - 0.08, 0.14, 0.2, y, y + 0.18, HK.GREY, HK.GREY)
			for k in 4:
				var nx := lerpf(x0 + 0.3, x1 - 0.3, k / 3.0)
				cut.block(nx - 0.05, nx + 0.05, 0.2, 0.24, y + 0.04, y + 0.14, HK.BONE, HK.GREY)
		# A ring to pull it by, on the leaf's free edge.
		var ring := Vector3(to * 0.82, 1.9, 0.22)
		cut.beam(ring + Vector3(-0.12, 0.0, 0.0), ring + Vector3(0.12, -0.18, 0.0), 0.05, 0.05, HK.GREY)
		var mi := MeshInstance3D.new()
		mi.mesh = cut.commit()
		mi.material_override = Kit.material()
		pivot.add_child(mi)
		_leaves.append(pivot)


# ------------------------------------------------------------------ the rain
## Hairs of black falling slant through a box round the Lead Rat, sparse: on the
## lit paper they read as rain, in the dark beyond they are lost in it.
func _make_rain() -> void:
	# One hair of black, fattest a third of the way down and gone at both ends, flat
	# to the camera: the page prints it as one line, not a bar with two edges.
	var cut := HK.Cut.new()
	var face := Vector3(0.0, 0.42, 0.91)
	var light := Kit.lit(1.0)
	var top := Vector3(0.0, 0.8, 0.0)
	var belly := Vector3(0.0, 0.25, 0.0)
	var foot := Vector3(0.0, -0.8, 0.0)
	var w := Vector3(0.034, 0.0, 0.0)
	PK.lit_tri(cut, top, belly - w, belly + w, face, light, SPLASH_INK)
	PK.lit_tri(cut, belly - w, foot, belly + w, face, light, SPLASH_INK)
	var stroke := cut.commit()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = stroke
	mm.instance_count = STROKES
	mm.visible_instance_count = 0
	_rain = MultiMeshInstance3D.new()
	_rain.name = "Rain"
	_rain.multimesh = mm
	_rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rain.material_override = Kit.material()
	_rain.top_level = true
	add_child(_rain)
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	_drops.resize(STROKES)
	for i in STROKES:
		_drops[i] = Vector3(rng.randf(), rng.randf(), rng.randf())
	_make_splashes()


## The splashes' drawings: a crown as a printmaker cuts rain landing, seen from the
## camera. Four drawings at 12 a second: the drop struck flat in a ring; the crown
## up, its blades curling out with a bead at each tip; the beads let go; they fall
## outside the ring as it spreads thin. The rain slants west, so each throws
## further west. Three cuts, their blades never even. Black (SPLASH_INK), on the
## stones, facing the camera.
func _make_splashes() -> void:
	var light := Kit.lit(1.0)
	var face := Vector3(0.0, 0.9, 0.43)
	for v in SPLASH_CUTS:
		var rng := RandomNumberGenerator.new()
		rng.seed = 731 + v * 97
		var n := 5 + v % 2
		var blades: Array = []
		for i in n:
			var a := deg_to_rad(lerpf(146.0, 30.0, (float(i) + rng.randf_range(-0.25, 0.25)) / (n - 1)))
			var west := clampf(-cos(a) + 0.3, 0.0, 1.0)
			blades.append([a, lerpf(0.16, 0.36, clampf(0.2 + 0.8 * west + rng.randf_range(-0.2, 0.2), 0.0, 1.0)), rng.randf_range(0.8, 1.2)])
		for k in DRAWINGS:
			var cut := HK.Cut.new()
			match k:
				0:
					# Struck: a tight ring, a dimple of black at its heart.
					_ring(cut, rng, 0.12, 5, 0.03, 0.0, light)
					_bead(cut, Vector3(0.0, 0.03, 0.0), Vector3.UP, 0.035, face, light)
				1:
					# The crown: blades half up, each with its bead.
					_ring(cut, rng, 0.2, 6, 0.028, 0.3, light)
					for b: Array in blades:
						_blade(cut, b[0], b[1] * 0.7, b[2], 0.09, 0.03, face, light, true)
				2:
					# Full height, the beads letting go of the tips.
					_ring(cut, rng, 0.27, 6, 0.024, 0.5, light)
					for b: Array in blades:
						var tip := _blade(cut, b[0], b[1], b[2], 0.12, 0.026, face, light, false)
						var out := Vector3(cos(b[0]), sin(b[0]) * 2.0, 0.0).normalized()
						_bead(cut, tip + out * 0.06, out, 0.028, face, light)
				3:
					# Fallen: the beads outside a ring spread thin, the crown gone.
					_ring(cut, rng, 0.36, 7, 0.018, 0.65, light)
					for b: Array in blades:
						var a: float = b[0]
						var r: float = 0.3 + b[1] * 0.9
						var at := Vector3(cos(a) * r, 0.05 + sin(a) * b[1] * 0.5, rng.randf_range(-0.03, 0.03))
						_bead(cut, at, Vector3(cos(a), -0.6, 0.0).normalized(), 0.024 * b[2], face, light)
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = cut.commit()
			mm.instance_count = SPLASHES
			mm.visible_instance_count = 0
			var inst := MultiMeshInstance3D.new()
			inst.name = "Splash%d_%d" % [v, k]
			inst.multimesh = mm
			inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			inst.material_override = Kit.material()
			inst.top_level = true
			add_child(inst)
			_splash_mm.append(mm)
	_splash_at.resize(SPLASHES)
	_splash_born.resize(SPLASHES)
	_splash_born.fill(-10.0)
	_splash_cut.resize(SPLASHES)
	_splash_size.resize(SPLASHES)


## One blade of the crown from the ring at angle `a` (in the camera's plane, from
## the west over the top to the east): it rises, curls out at its tip and tapers to
## nothing, `w` across at its belly. Returns its tip; `bead` puts a drop on it.
func _blade(cut: HK.Cut, a: float, length: float, curl: float, r0: float, w: float, face: Vector3, light: Vector3, bead: bool) -> Vector3:
	var out := Vector3(cos(a), 0.0, 0.0)
	var root := Vector3(cos(a) * r0, 0.02, 0.0)
	# Up is foreshortened from the camera's height: the blades are cut taller.
	var rise := Vector3(cos(a) * 0.35, 2.0, 0.0).normalized()
	var mid := root + rise * length * 0.55
	var tip := mid + (rise + out * 0.9 * curl).normalized() * length * 0.45
	var across := rise.cross(face).normalized()
	PK.lit_tri(cut, root - across * w * 0.6, root + across * w * 0.6, mid + across * w, face, light, SPLASH_INK)
	PK.lit_tri(cut, root - across * w * 0.6, mid + across * w, mid - across * w, face, light, SPLASH_INK)
	PK.lit_tri(cut, mid - across * w, mid + across * w, tip, face, light, SPLASH_INK)
	if bead:
		_bead(cut, tip, (tip - mid).normalized(), w * 1.1, face, light)
	return tip


## A drop: round where it leads, pointed back along `way`.
func _bead(cut: HK.Cut, at: Vector3, way: Vector3, r: float, face: Vector3, light: Vector3) -> void:
	var back := -way.normalized() * r * 2.4
	var across := way.cross(face).normalized() * r
	PK.lit_tri(cut, at + back, at + across, at - across, face, light, SPLASH_INK)
	PK.lit_tri(cut, at + across, at + way.normalized() * r, at - across, face, light, SPLASH_INK)


## The ring on the stones, seen low: an ellipse broken in `n` dashes, thicker on the
## near side, `w` across; `gap` of each dash's share left open, so it reads cut.
func _ring(cut: HK.Cut, rng: RandomNumberGenerator, r: float, n: int, w: float, gap: float, light: Vector3) -> void:
	var start := rng.randf_range(0.0, TAU)
	for i in n:
		var a0 := start + TAU * float(i) / n
		var a1 := a0 + TAU / n * (1.0 - gap * rng.randf_range(0.7, 1.3) - 0.12)
		var p0 := Vector2(cos(a0) * r * 1.15, sin(a0) * r * 0.5)
		var p1 := Vector2(cos(a1) * r * 1.15, sin(a1) * r * 0.5)
		var near := 1.0 + 0.6 * clampf(sin((a0 + a1) * 0.5), 0.0, 1.0)
		Kit.sliver(cut, p0, p1, w * near * rng.randf_range(0.85, 1.15), 0.015, SPLASH_INK, light, 0.4, 3)


func _process(delta: float) -> void:
	if _rain == null:
		return
	_wet = move_toward(_wet, 1.0 if raining else 0.0, delta / 1.6)
	_clock += delta
	var mm := _rain.multimesh
	mm.visible_instance_count = int(STROKES * _wet)
	if mm.visible_instance_count == 0:
		_draw_splashes()
		return
	var rat: Node3D = night.game._rat if night != null and night.game != null else null
	var c := rat.global_position if rat != null else Vector3(gate_x() - 14.0, 0.0, FirstNight.ROAD_Z)
	var turn := Basis(Vector3.BACK, -atan2(-SLANT.x, -SLANT.y))
	var drift := SLANT.x / -SLANT.y
	var drop := FALL * delta / RAIN_BOX.y
	var x0 := c.x - RAIN_BOX.x * 0.5
	var z0 := c.z - RAIN_BOX.z * 0.5
	# Each stroke keeps its place in the world, the box wrapping round the rat.
	var front := wall_z() + DEEP
	for i in mm.visible_instance_count:
		var d := _drops[i]
		var was := d.y
		d.y = fposmod(d.y - drop * (0.85 + 0.3 * fposmod(d.x * 7.0, 1.0)), 1.0)
		_drops[i] = d
		if d.y > was and i % SPLASH_EVERY == 0:
			# It came down to the stones (and starts again at the top).
			var gx := x0 + fposmod(d.x * 997.0 + RAIN_BOX.y * drift - x0, RAIN_BOX.x)
			var gz := z0 + fposmod(d.z * 991.0 - z0, RAIN_BOX.z)
			if gz > front and absf(gx - c.x) < SPLASH_NEAR.x and absf(gz - c.z) < SPLASH_NEAR.y:
				_splash(Vector3(gx, 0.0, gz), i)
		var h := d.y * RAIN_BOX.y
		var x := x0 + fposmod(d.x * 997.0 + (RAIN_BOX.y - h) * drift - x0, RAIN_BOX.x)
		var z := z0 + fposmod(d.z * 991.0 - z0, RAIN_BOX.z)
		# Lengths differ by half again, so the strokes never stand in even rows.
		var long := 0.65 + 0.7 * fposmod(d.z * 13.0, 1.0)
		mm.set_instance_transform(i, Transform3D(turn * Basis.from_scale(Vector3(1.0, long, 1.0)), Vector3(x, h, z)))
	_draw_splashes()


## A splash starts where a stroke met the stones, over the oldest.
func _splash(at: Vector3, seed_i: int) -> void:
	var k := _splash_next
	_splash_next = (_splash_next + 1) % SPLASHES
	_splash_at[k] = at
	_splash_born[k] = _clock
	_splash_cut[k] = int(float(seed_i) / SPLASH_EVERY) % SPLASH_CUTS
	_splash_size[k] = SPLASH_SIZE * (0.8 + 0.45 * fposmod(float(seed_i) * 0.618, 1.0))


## Each splash alive in the drawing its age has come to; gone after the last.
func _draw_splashes() -> void:
	if _splash_mm.is_empty():
		return
	var counts := PackedInt32Array()
	counts.resize(_splash_mm.size())
	for k in SPLASHES:
		var age := _clock - _splash_born[k]
		if age < 0.0:
			continue
		var drawing := int(age * 12.0)
		if drawing >= DRAWINGS:
			continue
		var which := _splash_cut[k] * DRAWINGS + drawing
		var mm := _splash_mm[which]
		mm.set_instance_transform(counts[which], Transform3D(Basis.from_scale(Vector3.ONE * _splash_size[k]), _splash_at[k]))
		counts[which] += 1
	for j in _splash_mm.size():
		_splash_mm[j].visible_instance_count = counts[j]
