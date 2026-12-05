extends Node3D
## The Prey as drawn: pigeons, hens and their chicks, a rooster, a pig, a stray
## dog, a cat and rival rats, cut as
## blocks like the Shrouds (shroud_meshes.gd). One mesh per pose, one batch per
## mesh; what is alive steps through them at twelve drawings a second. +Z is
## forward.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const Birds := preload("res://scripts/modes/endless/bird_meshes.gd")
const Cats := preload("res://scripts/modes/endless/cat_meshes.gd")
const CUTS := preload("res://shaders/ink/ink_titan_flat.gdshader")
const EnemyEdge := preload("res://scripts/style/enemy_edge.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
## What fights back, black or a rival, is edged in the enemy's ink (enemy_edge.gd),
## each of its inks outside its own outermost rim.
const EDGED := ["cat", "dog", "rat"]
const BONE := Shrouds.BONE
const LINEN := Shrouds.LINEN
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED
## kind -> slots for each of its poses
const POSES := {"pigeon": 10, "hen": 7, "chick": 3, "rooster": 7, "pig": 3, "dog": 4, "cat": 23}
const SLOTS := {"pigeon": 40, "hen": 20, "chick": 30, "rooster": 5, "pig": 6, "dog": 6, "cat": 6}
## The cat's drawings, by where they start in cat_meshes.gd's ORDER.
const CAT_SIT := 0
const CAT_WALK := 2
const CAT_STALK := 6
const CAT_RUN := 10
const CAT_SINK := 14
const CAT_WIGGLE := 15
const CAT_COIL := 17
const CAT_LEAP := 18
const CAT_REACH := 19
const CAT_PIN := 20
const CAT_ARCH := 21
const CAT_DEAD := 22
const RATS := 24
const FEATHERS := 90
## One struck this drawing is a red block: the same cuts, printed in one ink.
const STRUCK := 5
const SQUEALS := 14
const SQUEAL_TIME := 0.25

var _instances: Dictionary[String, MultiMeshInstance3D] = {}
## A crow's ten drawings, for whoever keeps crows (street_crows.gd).
var crows: Array[ArrayMesh] = []
var _pools := {}
var _counts := {}
var _feathers: Array[Dictionary] = []
var _squeals: Array[Dictionary] = []
## rim (metres) -> [the place kept, the edge], shared by every ink with that rim
var _edges := {}
var _edge_pigment := ""


func setup(ink: Node) -> void:
	var red: ShaderMaterial = ink.ink(RED, BONE, 0.07, false)
	for kind: String in POSES:
		for pose: int in POSES[kind]:
			var mesh: ArrayMesh
			match kind:
				"pigeon": mesh = Birds.mesh(ink, Birds.small(pose, false), 0.045)
				"chick": mesh = _chick(ink, pose)
				"rooster": mesh = Birds.mesh(ink, Birds.hen(pose, true), 0.045)
				"cat": mesh = _cat(ink, pose)
				"hen": mesh = Birds.mesh(ink, Birds.hen(pose, false), 0.045)
				"pig": mesh = _pig(ink, pose)
				"dog": mesh = _dog(ink, pose)
			_batch(kind + str(pose), mesh, SLOTS[kind])
			_batch(kind + str(pose) + "!", mesh, STRUCK, red)
	# The rivals are great rats too, pale ones.
	for pose in Rats.RUN.size():
		_batch("rat%d" % pose, Rats.rat(ink, Rats.RUN[pose], Rats.COATS[2], false, true, 0.07), RATS)
		_batch("rat%d!" % pose, (_pools["rat%d" % pose] as MultiMesh).mesh, STRUCK, red)
	var b := Shrouds.Block.new()
	b.quad(Vector3(-0.05, 0, -0.16), Vector3(0.09, 0.02, 0), Vector3(0, 0, 0.22), Vector3(-0.10, 0.02, 0.02), BONE, Vector3(0, -1, 0))
	var feather := ArrayMesh.new()
	b.commit(feather, ink.ink(Color.WHITE, INK, 0.03))
	_batch("feather", feather, FEATHERS)
	# A squeal: three short cuts flung up off the head.
	var cry := Shrouds.Block.new()
	for k in 3:
		var a := (k - 1) * 0.62
		var out := Vector3(sin(a), cos(a), 0.0)
		var across := Vector3(out.y, -out.x, 0.0)
		var long := 0.46 if k == 1 else 0.36
		cry.quad(out * 0.22 - across * 0.02, out * (0.22 + long * 0.75) - across * 0.085, out * (0.22 + long), out * (0.22 + long * 0.75) + across * 0.085, BONE, Vector3(0, 0, -1))
	var squeal_mesh := ArrayMesh.new()
	var ink_cry: ShaderMaterial = ink.ink(Color.WHITE, INK, 0.035)
	cry.commit(squeal_mesh, ink_cry)
	_batch("squeal", squeal_mesh, SQUEALS)
	for pose in 10:
		crows.append(Birds.mesh(ink, Birds.small(pose, true), 0.05, false))
	for key: String in _pools.keys():
		if EDGED.has(key.rstrip("0123456789!")) and not key.ends_with("!") and EnemyEdge.on():
			_edge((_pools[key] as MultiMesh).mesh)
	# Nothing here is ever large enough to hide the Lead Rat.
	red.set_shader_parameter("window_radius", 0.0)
	(red.next_pass as ShaderMaterial).set_shader_parameter("window_radius", 0.0)
	var all := {}
	for key: String in _pools:
		all[key] = (_pools[key] as MultiMesh).mesh
	for pose in crows.size():
		all["crow%d" % pose] = crows[pose]
	for key: String in all:
		var mesh: Mesh = all[key]
		for surface in mesh.get_surface_count():
			var pass_material := mesh.surface_get_material(surface) as ShaderMaterial
			while pass_material:
				pass_material.set_shader_parameter("window_radius", 0.0)
				if key == "squeal":
					pass_material.set_shader_parameter("lift", 1.5)
				pass_material = pass_material.next_pass as ShaderMaterial


func _batch(key: String, mesh: Mesh, slots: int, over: Material = null) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = slots
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = over
	node.custom_aabb = AABB(Vector3(-1e5, -10, -1e5), Vector3(2e5, 60, 2e5))
	mm.custom_aabb = node.custom_aabb
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if key not in ["feather", "squeal"] and over == null else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.hide()
	add_child(node)
	_instances[key] = node
	_pools[key] = mm
	_counts[key] = 0


## Each ink of a drawing gets, last of its passes, its place kept and then the edge,
## both outside the widest rim it has.
func _edge(mesh: Mesh) -> void:
	for surface in mesh.get_surface_count():
		var last := mesh.surface_get_material(surface) as ShaderMaterial
		if last == null:
			continue
		var rim := 0.0
		while last.next_pass:
			last = last.next_pass as ShaderMaterial
			var width: Variant = last.get_shader_parameter("rim_width")
			if last.shader.resource_path.ends_with("_rim.gdshader") and width != null:
				rim = maxf(rim, float(width))
		var key := snappedf(rim, 0.001)
		if not _edges.has(key):
			var mask := EnemyEdge.mask(rim)
			mask.next_pass = EnemyEdge.prey_edge(rim)
			_edges[key] = [mask, mask.next_pass]
		if last != _edges[key][1]:
			last.next_pass = _edges[key][0]


func begin() -> void:
	for key: String in _counts:
		_counts[key] = 0


func place(key: String, xf: Transform3D) -> void:
	var n: int = _counts[key]
	var mm: MultiMesh = _pools[key]
	if n < mm.instance_count:
		mm.set_instance_transform(n, xf)
		_counts[key] = n + 1


func draw(kind: String, pose: int, pos: Vector3, yaw: float, size: float, tilt := Vector3.ZERO, squash := Vector3.ONE, struck := false) -> void:
	# Leaned back a little, so that the page sees a side and not only a spine; what
	# flies rights itself on the way up.
	var lean := -0.38 * clampf(1.4 - pos.y * 0.6, 0.0, 1.0) if kind != "rat" else 0.0
	var turn := Basis(Vector3.RIGHT, lean) * Basis(Vector3.UP, yaw) * Basis.from_euler(tilt)
	if kind == "rat":
		# The model looks down -Z.
		turn = turn * Basis(Vector3.UP, PI)
	place(kind + str(pose) + ("!" if struck else ""), Transform3D(turn.scaled(squash * size), pos))


## The cuts of a squeal over a head.
func squeal(at: Vector3, size: float) -> void:
	if _squeals.size() < SQUEALS:
		_squeals.append({"pos": at, "size": size, "t": 0.0})


## Feathers where a bird was.
func puff(at: Vector3, count: int) -> void:
	for k in count:
		if _feathers.size() >= FEATHERS:
			return
		var a := randf() * TAU
		_feathers.append({"pos": at + Vector3.UP * 0.4, "vel": Vector3(cos(a) * randf_range(0.8, 2.6), randf_range(1.6, 3.8), sin(a) * randf_range(0.8, 2.6)),
			"t": 0.0, "life": randf_range(0.7, 1.3), "spin": randf_range(-6.0, 6.0), "size": randf_range(0.8, 1.5)})


func finish(delta: float) -> void:
	for i in range(_feathers.size() - 1, -1, -1):
		var f := _feathers[i]
		f.t += delta
		if f.t >= f.life:
			_feathers.remove_at(i)
			continue
		f.vel.y = maxf(-1.0, f.vel.y - 7.0 * delta)
		f.vel.x *= exp(-2.0 * delta)
		f.vel.z *= exp(-2.0 * delta)
		f.pos += f.vel * delta
		f.pos.y = maxf(0.05, f.pos.y)
		var t := floorf(f.t * 12.0) / 12.0
		place("feather", Transform3D(Basis.from_euler(Vector3(sin(t * 5.0) * 0.7, f.spin * t, 0.4)).scaled(Vector3.ONE * float(f.size) * minf(1.0, (f.life - f.t) * 5.0)), f.pos))
	for i in range(_squeals.size() - 1, -1, -1):
		var q := _squeals[i]
		q.t += delta
		if q.t >= SQUEAL_TIME:
			_squeals.remove_at(i)
			continue
		var drawing := int(float(q.t) * 12.0)
		var grown: float = float(q.size) * [0.8, 1.15, 1.0][mini(drawing, 2)]
		place("squeal", Transform3D((Basis(Vector3.RIGHT, -1.13) * Basis(Vector3.BACK, 0.12 * (drawing % 2))).scaled(Vector3.ONE * grown), q.pos))
	for key: String in _counts:
		var mm: MultiMesh = _pools[key]
		if mm.visible_instance_count != _counts[key]:
			mm.visible_instance_count = _counts[key]
			_instances[key].visible = mm.visible_instance_count > 0
	if _edge_pigment != EnemyInk.current:
		_edge_pigment = EnemyInk.current
		for pair: Array in _edges.values():
			(pair[1] as ShaderMaterial).set_shader_parameter("edge_ink", EnemyEdge.ink())


# ------------------------------------------------------------------ the cuts
static func _finish(ink: Node, body: RefCounted, trim: RefCounted, width := 0.05) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var coat: ShaderMaterial = ink.ink(Color.WHITE, INK, width)
	(coat.next_pass as ShaderMaterial).next_pass = ink.rim(BONE, width * 2.4)
	body.commit(mesh, coat)
	trim.commit(mesh, ink.ink(Color.WHITE, INK, 0.0))
	return mesh


## Chicks: standing and two hops. Hardly more than a ball with a beak.
static func _chick(ink: Node, pose: int) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var up := 0.04 if pose == 1 else 0.0
	b.tube([Vector3(0, 0.28 + up, -0.30), Vector3(0, 0.30 + up, -0.18), Vector3(0, 0.30 + up, 0.04), Vector3(0, 0.34 + up, 0.16)], [0.03, 0.20, 0.25, 0.14], BONE, 7)
	var head := Vector3(0, 0.56 + up, 0.22)
	b.tube([head + Vector3(0, -0.12, -0.10), head + Vector3(0, 0, -0.04), head + Vector3(0, 0.02, 0.10)], [0.10, 0.19, 0.10], BONE, 7)
	trim.tube([head + Vector3(0, -0.02, 0.14), head + Vector3(0, -0.05, 0.32)], [0.07, 0.01], RED, 4)
	for s: float in [-1.0, 1.0]:
		trim.gem(head + Vector3(s * 0.13, 0.07, 0.06), Vector3(s, 0.6, 0.2).normalized(), 0.055, INK)
		trim.box(Vector3(s * 0.22, 0.34 + up + (0.08 if pose == 2 else 0.0), -0.04), Vector3(0.12, 0.06, 0.26), Basis(Vector3.BACK, s * (0.5 if pose == 2 else -0.4)), INK)
		var stride: float = 0.0 if pose == 0 else (0.10 if (pose == 1) == (s > 0.0) else -0.10)
		trim.tube([Vector3(s * 0.08, 0.16, 0.0), Vector3(s * 0.09, 0.02, 0.03 + stride)], [0.03, 0.03], FUR, 4)
	return _finish(ink, b, trim, 0.05)


## Cats are cut with the Exterminators' knife (cat_meshes.gd): a black mass with
## a bone rim, its fangs in bone inside an ink line, its cuts printed flat.
static func _cat(ink: Node, pose: int) -> ArrayMesh:
	var k: RefCounted = Cats.cut(Cats.ORDER[pose])
	# Lit as it is, ink prints brown: a cat is as black as the Lead Rat.
	var coat: ShaderMaterial = ink.ink(Color(0.5, 0.5, 0.5), BONE, Cats.RIM)
	var teeth: ShaderMaterial = ink.ink(Color.WHITE, INK, Cats.RIM * 0.4)
	for m: ShaderMaterial in [coat, teeth]:
		m.set_shader_parameter("flat_tones", true)
	var cuts := ShaderMaterial.new()
	cuts.shader = CUTS
	cuts.set_shader_parameter("tint", Color.WHITE)
	return k.commit([coat, teeth, cuts])


static func _legs(b: RefCounted, spots: Array, height: float, width: float, pose: int, tone: Color, hoof: Color, trim: RefCounted) -> void:
	for k in spots.size():
		var at: Vector3 = spots[k]
		var stride: float = 0.0 if pose == 0 else (0.30 if (k % 2 == 0) == (pose == 1) else -0.30)
		b.tube([at + Vector3.UP * height, at + Vector3(0, height * 0.5, stride * 0.3), at + Vector3(0, 0.04, stride)], [width * 1.5, width, width * 0.8], tone, 5)
		trim.box(at + Vector3(0, 0.05, stride + 0.04), Vector3(width * 2.0, 0.10, width * 2.4), Basis.IDENTITY, hoof)


## Pigs: rooting, and two strides.
static func _pig(ink: Node, pose: int) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var dip := -0.34 if pose == 0 else 0.06
	b.tube([Vector3(0, 0.92, -1.12), Vector3(0, 0.90, -0.95), Vector3(0, 0.88, -0.35), Vector3(0, 0.84, 0.35), Vector3(0, 0.86, 0.75), Vector3(0, 0.84, 0.86)], [0.16, 0.50, 0.62, 0.60, 0.46, 0.30], BONE, 10)
	var head := Vector3(0, 0.92 + dip, 1.12)
	b.tube([Vector3(0, 0.92, 0.70), head, head + Vector3(0, -0.14 + dip * 0.3, 0.42), head + Vector3(0, -0.16 + dip * 0.4, 0.60)], [0.44, 0.40, 0.23, 0.20], BONE, 8)
	var nose := head + Vector3(0, -0.15 + dip * 0.4, 0.60)
	trim.tube([nose, nose + Vector3(0, -0.01, 0.07)], [0.22, 0.20], LINEN, 8)
	for s: float in [-1.0, 1.0]:
		trim.box(nose + Vector3(s * 0.08, 0.02, 0.07), Vector3(0.07, 0.10, 0.04), Basis.IDENTITY, INK)
		trim.gem(head + Vector3(s * 0.28, 0.20, 0.22), Vector3(s * 0.6, 0.7, 0.3).normalized(), 0.07, INK)
		var ear := head + Vector3(s * 0.30, 0.30, -0.02)
		b.tri(ear + Vector3(-0.16, 0, 0), ear + Vector3(0.16, 0, 0), ear + Vector3(s * 0.16, 0.02, 0.34), INK, head)
		b.tri(ear + Vector3(-0.16, 0.05, 0), ear + Vector3(0.16, 0.05, 0), ear + Vector3(s * 0.16, 0.16, 0.32), LINEN, head)
	# Patches, a bristled spine and a curl of tail.
	for patch: Array in [[0.5, -0.55, 0.30], [-0.42, 0.10, 0.34], [0.30, 0.45, 0.22]]:
		trim.gem(Vector3(patch[0], 1.26, patch[1]), Vector3(patch[0] * 0.8, 0.8, 0).normalized(), patch[2], INK)
	for k in 7:
		trim.box(Vector3(0, 1.50 - 0.008 * k * k, -0.75 + k * 0.22), Vector3(0.06, 0.10, 0.13), Basis(Vector3.RIGHT, 0.4), FUR)
	trim.tube([Vector3(0, 1.0, -1.10), Vector3(0.10, 1.14, -1.28), Vector3(0.18, 1.0, -1.36), Vector3(0.04, 0.94, -1.40), Vector3(0.0, 1.08, -1.50)], [0.06, 0.06, 0.05, 0.05, 0.02], LINEN, 4)
	_legs(b, [Vector3(-0.30, 0, -0.62), Vector3(0.30, 0, -0.62), Vector3(0.30, 0, 0.50), Vector3(-0.30, 0, 0.50)], 0.50, 0.12, pose, BONE, INK, trim)
	return _finish(ink, b, trim, 0.06)


## Stray dogs: standing, two bounds, and crouched to spring.
static func _dog(ink: Node, pose: int) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var sunk := -0.26 if pose == 3 else 0.0
	var arch := 0.10 if pose == 1 else (-0.06 if pose == 2 else 0.0)
	b.tube([Vector3(0, 0.86 + sunk, -0.82), Vector3(0, 0.88 + sunk + arch, -0.55), Vector3(0, 0.90 + sunk + arch, -0.05), Vector3(0, 0.90 + sunk * 1.3, 0.45), Vector3(0, 0.98 + sunk * 1.4, 0.72)], [0.16, 0.30, 0.26, 0.38, 0.28], FUR, 8)
	var head := Vector3(0, 1.22 + sunk * 2.2, 1.0)
	b.tube([Vector3(0, 0.98 + sunk * 1.4, 0.60), head + Vector3(0, -0.04, -0.12), head + Vector3(0, 0.0, 0.10), head + Vector3(0, -0.10, 0.50)], [0.28, 0.24, 0.25, 0.11], FUR, 8)
	trim.gem(head + Vector3(0, -0.06, 0.52), Vector3(0, 0.3, 1).normalized(), 0.09, INK)
	trim.box(head + Vector3(0, -0.20, 0.30), Vector3(0.14, 0.05, 0.36), Basis(Vector3.RIGHT, 0.35), RED)
	for k in 4:
		trim.box(head + Vector3(0.09 if k % 2 else -0.09, -0.15, 0.22 + 0.10 * (k / 2)), Vector3(0.05, 0.11, 0.05), Basis.IDENTITY, BONE)
	for s: float in [-1.0, 1.0]:
		trim.gem(head + Vector3(s * 0.15, 0.13, 0.20), Vector3(s * 0.5, 0.8, 0.4).normalized(), 0.075, RED)
		b.tube([head + Vector3(s * 0.16, 0.14, -0.04), head + Vector3(s * 0.28, 0.32 if pose != 3 else 0.12, -0.16), head + Vector3(s * 0.34, 0.16, -0.10)], [0.10, 0.09, 0.02], FUR, 4)
	for k in 5:
		trim.box(Vector3(0, 1.22 + sunk + arch - 0.02 * k, 0.34 - k * 0.22), Vector3(0.06, 0.14, 0.12), Basis(Vector3.RIGHT, 0.5), INK)
	# Its ribs show.
	for s: float in [-1.0, 1.0]:
		for k in 4:
			trim.box(Vector3(s * 0.25, 0.98 + sunk + arch, 0.18 - 0.16 * k), Vector3(0.16, 0.30, 0.04), Basis(Vector3.BACK, s * 0.75), BONE)
	trim.tube([Vector3(0, 0.92 + sunk, -0.78), Vector3(0, 1.14 + sunk, -1.10), Vector3(0.10, 1.40 + sunk, -1.24), Vector3(0.0, 1.56 + sunk, -1.16)], [0.09, 0.07, 0.05, 0.02], FUR, 5)
	_legs(b, [Vector3(-0.18, 0, -0.60), Vector3(0.18, 0, -0.60), Vector3(0.20, 0, 0.45), Vector3(-0.20, 0, 0.45)], 0.74 + sunk, 0.085, mini(pose, 2) if pose < 3 else 1, FUR, INK, trim)
	return _finish(ink, b, trim, 0.055)


## The Siege Cow, stiff as a table.
static func cow(ink: Node) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	b.tube([Vector3(0, 1.32, -1.30), Vector3(0, 1.30, -1.12), Vector3(0, 1.14, -0.4), Vector3(0, 1.16, 0.4), Vector3(0, 1.30, 0.95), Vector3(0, 1.32, 1.12)], [0.24, 0.52, 0.66, 0.66, 0.50, 0.30], BONE, 10)
	var head := Vector3(0, 1.62, 1.62)
	b.tube([Vector3(0, 1.36, 0.95), head + Vector3(0, -0.02, -0.18), head + Vector3(0, -0.08, 0.16), head + Vector3(0, -0.30, 0.56)], [0.36, 0.34, 0.31, 0.22], BONE, 8)
	trim.tube([head + Vector3(0, -0.28, 0.52), head + Vector3(0, -0.36, 0.68)], [0.25, 0.20], LINEN, 8)
	for s: float in [-1.0, 1.0]:
		trim.box(head + Vector3(s * 0.09, -0.28, 0.72), Vector3(0.07, 0.08, 0.05), Basis.IDENTITY, INK)
		trim.tube([head + Vector3(s * 0.22, 0.22, -0.10), head + Vector3(s * 0.52, 0.34, -0.08), head + Vector3(s * 0.66, 0.66, 0.0)], [0.10, 0.08, 0.02], LINEN, 5)
		b.tube([head + Vector3(s * 0.28, 0.10, -0.12), head + Vector3(s * 0.56, 0.10, -0.16), head + Vector3(s * 0.74, 0.0, -0.10)], [0.08, 0.13, 0.03], INK, 4)
		# It is quite dead.
		for k: float in [-1.0, 1.0]:
			trim.box(head + Vector3(s * 0.28, 0.10, 0.18), Vector3(0.06, 0.06, 0.30), Basis(Vector3.RIGHT, k * 0.8), INK)
	trim.box(head + Vector3(0.10, -0.52, 0.60), Vector3(0.14, 0.30, 0.10), Basis(Vector3.BACK, 0.3), RED)
	for patch: Array in [[0.56, 1.36, -0.55, 0.40], [-0.52, 1.42, 0.15, 0.46], [0.50, 1.40, 0.60, 0.30], [-0.42, 1.44, -0.85, 0.28], [0.30, 0.70, 0.1, 0.36], [-0.30, 0.68, -0.4, 0.30]]:
		var place := Vector3(patch[0], patch[1], patch[2])
		trim.gem(place, (place - Vector3(0, 1.16, patch[2])).normalized(), patch[3], INK)
	trim.gem(Vector3(0, 0.56, -0.62), Vector3(0, -1, 0.01).normalized(), 0.34, RED)
	for k in 4:
		trim.tube([Vector3(0.12 if k % 2 else -0.12, 0.42, -0.74 + 0.22 * (k / 2)), Vector3(0.14 if k % 2 else -0.14, 0.24, -0.74 + 0.22 * (k / 2))], [0.06, 0.04], RED, 4)
	for x: float in [-1.0, 1.0]:
		for z: float in [-0.80, 0.70]:
			b.tube([Vector3(x * 0.34, 0.95, z), Vector3(x * 0.42, 0.45, z), Vector3(x * 0.46, 0.02, z)], [0.24, 0.13, 0.12], BONE, 6)
			trim.box(Vector3(x * 0.46, 0.05, z), Vector3(0.28, 0.24, 0.30), Basis.IDENTITY, INK)
	b.tube([Vector3(0, 1.50, -1.28), Vector3(0.08, 1.45, -1.60), Vector3(0.16, 1.0, -1.72), Vector3(0.10, 0.80, -1.66)], [0.06, 0.05, 0.05, 0.11], INK, 4)
	return _finish(ink, b, trim, 0.06)
