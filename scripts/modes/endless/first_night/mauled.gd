extends Node3D
## The Mauled (docs/plan/first-night.md): a man of the Watch on the road below the
## gate, torn open by something that came out of the dark and went back into it.
## He lies as the Crowd's dead lie (crowd.gd drop_corpse), a meal, in a lake of
## our red; the thing's claws are raked through the road beside him four by four,
## his arm lies off in the grass, his pike is snapped and his lantern stove in, and
## its prints go off red through the verge and black into the field. In his other
## hand he still holds a page: a Perk (PERK), the night's lesson that the dead can
## give one. The Lead Rat takes it by walking over it, as a Find is taken.
##
## All of it is cut on the Countryside's page (field_kit.gd): black masses, bone
## where the light finds an edge, red where he bled. The page nods, two drawings
## a beat apart, and its rim is red so that it reads from far off.

signal taken_up

const HK := preload("res://scripts/town/harbour_kit.gd")
const PK := preload("res://scripts/town/pits_kit.gd")
const Kit := preload("res://scripts/town/field_kit.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")

const PERK := "rend"
## Whose clothes he died in (crowd_figures.gd ROLES), which way he lies.
const ROLE := "lantern_watchman"
const YAW := 0.5
const SEED := 0.71
## Our red: blood prints in the page's red (page.gdshader is_red).
const BLOOD := Color(0.80, 0.11, 0.07)
const CLOT := Color(0.52, 0.06, 0.04)
## Where his page lies in his frame (+x along him, +z toward the camera), and how
## near the Lead Rat's middle must come to take it.
const PAGE := Vector3(0.55, 0.0, 1.05)
const TAKE := 1.25
## The page's nod: drawings a second, how long a nod is, and its gap.
const RATE := 12.0
const NOD := 0.34
const NOD_GAP := 1.1

var game: Node
var corpse: Node3D
var taken := false
var _page: Node3D
var _leaves: Array[MeshInstance3D] = []
var _clock := 0.0
var _drawn := -1


func setup(round: Node, at: Vector3) -> void:
	game = round
	name = "Mauled"
	position = Vector3(at.x, 0.0, at.z)
	corpse = game.crowd.drop_corpse(global_position, ROLE, YAW, 1.0, SEED)
	if DisplayServer.get_name() != "headless":
		_cut_gore()
		_cut_page()


## Where the page lies in the world.
func page_at() -> Vector3:
	return global_position + Basis(Vector3.UP, YAW) * PAGE


func _process(delta: float) -> void:
	if taken:
		return
	_clock += delta
	var rat: Node3D = game._rat if game != null else null
	if rat != null:
		var d := rat.global_position - page_at()
		d.y = 0.0
		if d.length() < TAKE + 0.35 * float(rat.get("drawn_size") if rat.get("drawn_size") != null else 0.0):
			_take()
			return
	if _page == null:
		return
	# Lying; then lifted a hand's breadth and turned, held, and laid down again.
	var q := floorf(_clock * RATE) / RATE
	var drawing := 1 if fposmod(q, NOD + NOD_GAP) < NOD else 0
	if drawing == _drawn:
		return
	_drawn = drawing
	for i in _leaves.size():
		_leaves[i].visible = i == drawing


func _take() -> void:
	taken = true
	if _page != null:
		_page.visible = false
	Vfx.play(get_tree(), &"pickup", page_at(), Vector3.ZERO, 1.4)
	GameFeel.shake_camera(get_tree(), 0.12)
	print("FIRST_NIGHT page taken")
	taken_up.emit()


# ------------------------------------------------------------------ the cutting
## The world's ink material drops colour in the lantern look (ink_surface_shared,
## docs/adr/0008), so a cut's red triangles are lifted out into a surface of their
## own, unshaded as the Crowd's blood stains are (stains.gd), which the page prints
## in our red even in the dark. The rest keeps the kit's material.
static func inked(mesh: ArrayMesh) -> ArrayMesh:
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	if index.is_empty():
		index.resize(verts.size())
		for i in verts.size():
			index[i] = i
	var vs: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	var ns: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	var cs: Array[PackedColorArray] = [PackedColorArray(), PackedColorArray()]
	for red in 2:
		var v := PackedVector3Array()
		var n := PackedVector3Array()
		var c := PackedColorArray()
		for t in range(0, index.size(), 3):
			var col := colours[index[t]]
			if int(col.r > 0.08 and col.r > 3.0 * maxf(col.g, col.b)) != red:
				continue
			for k in 3:
				var i := index[t + k]
				v.append(verts[i])
				n.append(normals[i] if normals.size() > i else Vector3.UP)
				c.append(colours[i])
		vs[red] = v
		ns[red] = n
		cs[red] = c
	var out := ArrayMesh.new()
	for red in 2:
		if vs[red].is_empty():
			continue
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = vs[red]
		a[Mesh.ARRAY_NORMAL] = ns[red]
		a[Mesh.ARRAY_COLOR] = cs[red]
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		out.surface_set_material(out.get_surface_count() - 1, _red_ink() if red else Kit.material())
	return out


static var _red: StandardMaterial3D


static func _red_ink() -> StandardMaterial3D:
	if _red == null:
		_red = StandardMaterial3D.new()
		_red.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_red.vertex_color_use_as_albedo = true
		_red.vertex_color_is_srgb = true
		_red.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _red


func _cut_gore() -> void:
	var cut := HK.Cut.new()
	var light := Kit.lit(1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6113
	var turn := Basis(Vector3.UP, YAW)
	_pool(cut, rng, turn, light)
	_rakes(cut, rng, turn, light)
	_trail(cut, rng, turn, light)
	_arm(cut, turn * Vector3(-2.3, 0.0, 1.4), YAW + 2.4)
	_guts(cut, rng, turn * Vector3(0.15, 0.0, -0.55), light)
	_pike(cut, rng, turn, light)
	_lantern(cut, turn * Vector3(-1.6, 0.0, -1.5))
	for c: Array in [[Vector3(1.6, 0.0, -1.2), 0.3, 0.55], [Vector3(-0.9, 0.0, 2.1), 2.2, 0.45], [Vector3(2.6, 0.0, 0.9), 4.0, 0.38]]:
		_rag(cut, rng, turn * (c[0] as Vector3), c[1], c[2])
	var m := MeshInstance3D.new()
	m.name = "Gore"
	m.mesh = inked(cut.commit())
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)


## The lake he lies in: one ragged red shape spread under him and out on the side
## he was dragged from, clotted black where it is deepest; drops flung beyond it.
func _pool(cut: HK.Cut, rng: RandomNumberGenerator, turn: Basis, light: Vector3) -> void:
	_splash(cut, rng, turn * Vector3(0.2, 0.0, 0.1), Vector2(2.1, 1.35), 22, 0.012, BLOOD, light)
	_splash(cut, rng, turn * Vector3(-0.1, 0.0, -0.2), Vector2(0.95, 0.6), 12, 0.018, CLOT, light)
	_splash(cut, rng, turn * Vector3(-1.9, 0.0, 0.9), Vector2(0.8, 0.5), 10, 0.013, BLOOD, light)
	for i in 9:
		var a := rng.randf_range(-1.2, 2.2)
		var r := rng.randf_range(2.4, 3.6)
		var at := turn * Vector3(cos(a) * r, 0.0, sin(a) * r * 0.8)
		_splash(cut, rng, at, Vector2(1.0, 0.7) * rng.randf_range(0.10, 0.26), 7, 0.014, BLOOD, light)
		# Thrown: each drop trails a tail back toward him.
		var back := -Vector2(at.x, at.z).normalized()
		var foot := Vector2(at.x, at.z)
		Kit.sliver(cut, foot, foot + back * rng.randf_range(0.35, 0.7), rng.randf_range(0.06, 0.1), 0.014, BLOOD, light, 0.5, 3)


static func _splash(cut: HK.Cut, rng: RandomNumberGenerator, at: Vector3, size: Vector2, n: int, y: float, colour: Color, light: Vector3) -> void:
	var c := Vector3(at.x, y, at.z)
	var prev := Vector3.ZERO
	var first := Vector3.ZERO
	for k in n + 1:
		var a := TAU * float(k % n) / n
		var r := rng.randf_range(0.72, 1.18) if k < n else 0.0
		var p := c + Vector3(cos(a) * size.x, 0.0, sin(a) * size.y) * (r if k < n else 1.0)
		if k == n:
			p = first
		elif k == 0:
			first = p
		if k > 0:
			PK.lit_tri(cut, c, prev, p, Vector3.UP, light, colour)
		prev = p


## Its claws, raked through the road four by four, the earth thrown up black at
## the ends and the lip of each furrow catching the light.
func _rakes(cut: HK.Cut, rng: RandomNumberGenerator, turn: Basis, light: Vector3) -> void:
	for rk: Array in [[Vector3(1.2, 0.0, 1.9), 2.75, 3.4], [Vector3(-0.6, 0.0, -2.3), 0.35, 2.7]]:
		var o: Vector3 = turn * (rk[0] as Vector3)
		var a: float = YAW + float(rk[1])
		var along := Vector2(cos(a), sin(a))
		var across := Vector2(-along.y, along.x)
		var length: float = rk[2]
		for k in 4:
			var off := (float(k) - 1.5) * 0.36 + rng.randf_range(-0.04, 0.04)
			var bow := rng.randf_range(-0.12, 0.12)
			var l := length * float([0.86, 1.0, 0.94, 0.72][k])
			var a0 := Vector2(o.x, o.z) + across * off - along * l * 0.5
			var mid := Vector2(o.x, o.z) + across * (off + bow) + along * l * 0.05
			var a1 := Vector2(o.x, o.z) + across * (off + bow * 0.5) + along * l * 0.5
			Kit.sliver(cut, a0, mid, 0.17, 0.02, HK.BLACK, light, 0.25, 4)
			Kit.sliver(cut, mid, a1, 0.15, 0.02, HK.BLACK, light, 0.25, 4)
			# The far lip lit.
			Kit.sliver(cut, a0 + across * 0.1, a1 + across * 0.1, 0.05, 0.025, HK.BONE, light, 0.35, 5)
			# Earth thrown out at the end of the stroke.
			for j in 2:
				var c := a1 + along * rng.randf_range(0.1, 0.35) + across * rng.randf_range(-0.12, 0.12)
				_splash(cut, rng, Vector3(c.x, 0.0, c.y), Vector2(0.11, 0.08), 5, 0.03, HK.BLACK, light)


## Where it went: a smear off him through the verge, its prints in his blood, then
## black in the mud and further apart, into the dark of the field.
func _trail(cut: HK.Cut, rng: RandomNumberGenerator, turn: Basis, light: Vector3) -> void:
	var at := Vector2(0.0, 0.0)
	var way := Vector2(-0.25, -1.0).normalized()
	var w := 0.42
	for i in 6:
		var next := at + way.rotated(rng.randf_range(-0.25, 0.25)) * rng.randf_range(0.8, 1.2)
		var a := turn * Vector3(at.x, 0.0, at.y)
		var b := turn * Vector3(next.x, 0.0, next.y)
		Kit.sliver(cut, Vector2(a.x, a.z), Vector2(b.x, b.z), w, 0.016, BLOOD if i < 4 else CLOT, light, 0.2, 4)
		w *= 0.8
		at = next
	var step := 1.15
	var p := Vector2(0.4, -0.6)
	for i in 9:
		var side := 1.0 if i % 2 else -1.0
		var foot := p + Vector2(-way.y, way.x) * side * 0.38
		var q := turn * Vector3(foot.x, 0.0, foot.y)
		var heading := atan2(way.y, way.x) + YAW
		_print(cut, Vector3(q.x, 0.0, q.z), heading, BLOOD if i < 4 else HK.BLACK, light)
		p += way * step
		step *= 1.12


## One print of its forefoot: a pad, four toes before it and a claw out of each.
static func _print(cut: HK.Cut, at: Vector3, a: float, colour: Color, light: Vector3) -> void:
	var f := Vector3(cos(a), 0.0, sin(a))
	var s := Vector3(-f.z, 0.0, f.x)
	var c := at + Vector3.UP * 0.017
	var pad: Array[Vector3] = [c - f * 0.2 - s * 0.16, c - f * 0.24 + s * 0.12, c + f * 0.05 + s * 0.22, c + f * 0.12, c + f * 0.04 - s * 0.21]
	for k in pad.size():
		PK.lit_tri(cut, c, pad[k], pad[(k + 1) % pad.size()], Vector3.UP, light, colour)
	for k in 4:
		var o := float(k) - 1.5
		var t := c + f * (0.34 + 0.05 * (1.5 - absf(o))) + s * o * 0.15
		PK.lit_tri(cut, t - f * 0.08 - s * 0.06, t - f * 0.08 + s * 0.06, t + f * 0.07, Vector3.UP, light, colour)
		PK.lit_tri(cut, t + f * 0.04 - s * 0.025, t + f * 0.04 + s * 0.025, t + f * 0.26 + s * o * 0.03, Vector3.UP, light, HK.BLACK)


## His arm, off at the shoulder: the sleeve black, the hand open, the bone of the
## shoulder out of a red rag.
static func _arm(cut: HK.Cut, at: Vector3, a: float) -> void:
	var f := Vector3(cos(a), 0.0, sin(a))
	var s := Vector3(-f.z, 0.0, f.x)
	var base := at + Vector3.UP * 0.09
	var elbow := base + f * 0.55 + s * 0.08
	var wrist := elbow + (f + s * 0.55).normalized() * 0.5
	cut.beam(base, elbow, 0.2, 0.17, HK.BLACK)
	cut.beam(elbow, wrist, 0.16, 0.15, HK.TAR)
	# The open hand, its fingers spread on the grass.
	var palm := wrist + (wrist - elbow).normalized() * 0.1
	var out := (wrist - elbow).normalized()
	var side := out.cross(Vector3.UP).normalized()
	cut.quad(wrist - side * 0.07, wrist + side * 0.07, palm + side * 0.09, palm - side * 0.08, Vector3.UP, HK.BLACK)
	for k in 4:
		var o := float(k) - 1.5
		var tip := palm + (out + side * o * 0.28).normalized() * (0.17 + 0.03 * (1.5 - absf(o)))
		cut.tri(palm + side * (o * 0.045 - 0.02), palm + side * (o * 0.045 + 0.02), tip, Vector3.UP, HK.BLACK)
	# The lit edge of the sleeve, and the bone and the red where it was torn off.
	cut.beam(base + Vector3.UP * 0.1 - s * 0.06 + f * 0.08, elbow + Vector3.UP * 0.09 - s * 0.05, 0.04, 0.02, HK.BONE)
	cut.beam(base - f * 0.03, base - f * 0.2 + s * 0.03, 0.07, 0.07, HK.BONE)
	for k in 6:
		var b := TAU * float(k) / 6.0
		var r := 0.13 if k % 2 else 0.21
		var p := base - f * 0.02 + (s * cos(b) + Vector3.UP * sin(b) * 0.6) * r
		var q := base - f * 0.02 + (s * cos(b + TAU / 6.0) + Vector3.UP * sin(b + TAU / 6.0) * 0.6) * (0.21 if k % 2 else 0.13)
		cut.tri(base - f * 0.05, p, q, -f, BLOOD)


## What it pulled out of him: a heap of red, and a rope of it laid out over the road.
static func _guts(cut: HK.Cut, rng: RandomNumberGenerator, at: Vector3, light: Vector3) -> void:
	for k in 6:
		var c := at + Vector3(rng.randf_range(-0.35, 0.35), 0.0, rng.randf_range(-0.25, 0.25))
		var r := rng.randf_range(0.12, 0.2)
		var top := c + Vector3.UP * r * 0.9
		var n := 5
		for j in n:
			var a0 := TAU * float(j) / n
			var a1 := TAU * float(j + 1) / n
			PK.lit_tri(cut, c + Vector3(cos(a0), 0.0, sin(a0)) * r, c + Vector3(cos(a1), 0.0, sin(a1)) * r, top, Vector3.UP, light, BLOOD if j % 3 else CLOT)
	var p := at + Vector3(0.4, 0.07, 0.2)
	var a := rng.randf_range(0.0, TAU)
	for k in 9:
		a += rng.randf_range(-0.9, 0.9)
		var q := p + Vector3(cos(a), 0.0, sin(a)) * 0.24
		cut.beam(p, q, 0.11, 0.1, BLOOD if k % 2 else CLOT)
		p = q


## His pike, broken across: the haft in two lengths, the head stuck in the road.
static func _pike(cut: HK.Cut, rng: RandomNumberGenerator, turn: Basis, light: Vector3) -> void:
	var a := turn * Vector3(1.4, 0.06, -1.6)
	var b := a + turn * Vector3(1.6, 0.0, 0.45)
	cut.beam(a, b, 0.09, 0.09, HK.TAR)
	cut.beam(a + Vector3.UP * 0.05, b + Vector3.UP * 0.05, 0.03, 0.02, HK.BONE)
	# Splintered ends.
	for k in 3:
		var tip := b + turn * Vector3(rng.randf_range(0.1, 0.25), 0.0, rng.randf_range(-0.08, 0.08))
		cut.tri(b + turn * Vector3(0.0, 0.0, -0.04), b + turn * Vector3(0.0, 0.0, 0.04), tip, Vector3.UP, HK.TAR)
	var c := turn * Vector3(3.6, 0.0, 0.6)
	var up := (Vector3.UP + turn * Vector3(-0.5, 0.0, 0.3)).normalized()
	cut.beam(c - up * 0.2, c + up * 0.85, 0.09, 0.09, HK.TAR)
	var head := c + up * 0.85
	var s := up.cross(Vector3.BACK).normalized()
	PK.lit_tri(cut, head - s * 0.12, head + s * 0.12, head + up * 0.55, Vector3.BACK, light, HK.GREY)
	cut.tri(head + up * 0.05 - s * 0.02, head + up * 0.05 + s * 0.05, head + up * 0.45, Vector3.BACK, HK.BONE)


## His lantern on its side, stove in, its door open and dark.
static func _lantern(cut: HK.Cut, at: Vector3) -> void:
	var c := at + Vector3.UP * 0.2
	cut.beam(c - Vector3(0.28, 0.0, 0.0), c + Vector3(0.28, 0.0, 0.0), 0.36, 0.34, HK.BLACK)
	cut.beam(c + Vector3(0.3, 0.0, 0.0), c + Vector3(0.48, 0.0, 0.0), 0.2, 0.2, HK.BLACK)
	for k in 3:
		var x := -0.18 + 0.18 * k
		cut.beam(c + Vector3(x, 0.18, -0.1), c + Vector3(x + 0.03, 0.18, 0.12), 0.03, 0.02, HK.BONE)
	# Its glass broken out round it.
	for p: Vector3 in [Vector3(0.6, 0.0, 0.35), Vector3(-0.5, 0.0, 0.42), Vector3(0.2, 0.0, 0.6)]:
		var g := at + p + Vector3.UP * 0.02
		cut.tri(g, g + Vector3(0.12, 0.0, 0.03), g + Vector3(0.04, 0.0, 0.1), Vector3.UP, HK.BONE)


## A piece of his cloak torn off him, black, its edge ragged.
static func _rag(cut: HK.Cut, rng: RandomNumberGenerator, at: Vector3, a: float, size: float) -> void:
	var c := at + Vector3.UP * 0.025
	var n := 7
	var prev := Vector3.ZERO
	var first := Vector3.ZERO
	for k in n + 1:
		var b := a + TAU * float(k % n) / n
		var r := size * (rng.randf_range(0.45, 1.1) if k % 2 else rng.randf_range(0.8, 1.0))
		var p := c + Vector3(cos(b) * r, 0.0, sin(b) * r * 0.7)
		if k == n:
			p = first
		elif k == 0:
			first = p
		if k > 0:
			cut.tri(c, prev, p, Vector3.UP, HK.BLACK)
		prev = p


## The page he holds: a Perk's leaf, bone, torn at a corner, the rat on it black
## and a red seal, its rim red; lying, and lifted for its nod.
func _cut_page() -> void:
	_page = Node3D.new()
	_page.name = "Page"
	add_child(_page)
	_page.position = Basis(Vector3.UP, YAW) * PAGE
	for drawing in 2:
		var cut := HK.Cut.new()
		var lift := 0.05 if drawing == 0 else 0.32
		var tilt := 0.55 if drawing == 0 else 0.9
		var roll := 0.0 if drawing == 0 else 0.14
		var b := Basis(Vector3.UP, 0.2 + roll) * Basis(Vector3.RIGHT, tilt)
		var o := Vector3.UP * lift
		var w := 0.48
		var h := 0.64
		var face := b * Vector3.UP
		# The red rim behind it, a little larger, broken at the torn corner.
		var rim := [Vector2(-w - 0.08, -h - 0.08), Vector2(w + 0.08, -h - 0.08), Vector2(w + 0.08, h - 0.1), Vector2(w - 0.14, h + 0.08), Vector2(-w - 0.08, h + 0.08)]
		var leaf := [Vector2(-w, -h), Vector2(w, -h), Vector2(w, h - 0.18), Vector2(w - 0.2, h), Vector2(-w, h)]
		_flat(cut, rim, b, o - face * 0.01, face, BLOOD)
		_flat(cut, leaf, b, o, face, HK.BONE)
		# The rat on it: a black body, its head down, its tail a long cut.
		var ink := o + face * 0.012
		_flat(cut, [Vector2(-0.22, -0.1), Vector2(0.12, -0.2), Vector2(0.26, -0.02), Vector2(0.1, 0.14), Vector2(-0.2, 0.1)], b, ink, face, HK.BLACK)
		_flat(cut, [Vector2(0.24, -0.1), Vector2(0.4, -0.02), Vector2(0.25, 0.06)], b, ink, face, HK.BLACK)
		_flat(cut, [Vector2(-0.2, 0.0), Vector2(-0.36, 0.22), Vector2(-0.3, 0.4), Vector2(-0.33, 0.22)], b, ink, face, HK.BLACK)
		for k in 3:
			var x := -0.12 + 0.14 * k
			_flat(cut, [Vector2(x, -0.18), Vector2(x + 0.05, -0.18), Vector2(x - 0.03, -0.3)], b, ink, face, HK.BLACK)
		# The seal.
		var seal: Array = []
		for k in 7:
			var a := TAU * float(k) / 7.0
			seal.append(Vector2(0.0, 0.42) + Vector2(cos(a), sin(a)) * (0.1 if k % 2 else 0.12))
		_flat(cut, seal, b, ink, face, BLOOD)
		var m := MeshInstance3D.new()
		m.name = "Leaf%d" % drawing
		m.mesh = inked(cut.commit())
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible = drawing == 0
		_page.add_child(m)
		_leaves.append(m)


static func _flat(cut: HK.Cut, pts: Array, b: Basis, o: Vector3, face: Vector3, colour: Color) -> void:
	var c := Vector2.ZERO
	for p: Vector2 in pts:
		c += p
	c /= pts.size()
	var cc := o + b * Vector3(c.x, 0.0, c.y)
	for k in pts.size():
		var p0: Vector2 = pts[k]
		var p1: Vector2 = pts[(k + 1) % pts.size()]
		cut.tri(cc, o + b * Vector3(p0.x, 0.0, p0.y), o + b * Vector3(p1.x, 0.0, p1.y), face, colour)
