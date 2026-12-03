extends Node3D
## The Prey as drawn: pigeons, hens and their chicks, a rooster, a pig, a stray
## dog, a cat and rival rats, cut as
## blocks like the Shrouds (shroud_meshes.gd). One mesh per pose, one batch per
## mesh; what is alive steps through them at twelve drawings a second. +Z is
## forward.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const BONE := Shrouds.BONE
const LINEN := Shrouds.LINEN
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED
## kind -> slots for each of its poses
const POSES := {"pigeon": 4, "hen": 5, "chick": 3, "rooster": 5, "pig": 3, "dog": 4, "cat": 4}
const SLOTS := {"pigeon": 40, "hen": 20, "chick": 30, "rooster": 5, "pig": 6, "dog": 6, "cat": 6}
const RATS := 24
const FEATHERS := 90
## One struck this drawing is a red block: the same cuts, printed in one ink.
const STRUCK := 5
const SQUEALS := 14
const SQUEAL_TIME := 0.25

var _instances: Dictionary[String, MultiMeshInstance3D] = {}
var _pools := {}
var _counts := {}
var _feathers: Array[Dictionary] = []
var _squeals: Array[Dictionary] = []


func setup(ink: Node) -> void:
	var red: ShaderMaterial = ink.ink(RED, BONE, 0.07, false)
	for kind: String in POSES:
		for pose: int in POSES[kind]:
			var mesh: ArrayMesh
			match kind:
				"pigeon": mesh = _bird(ink, pose, false)
				"chick": mesh = _chick(ink, pose)
				"rooster": mesh = _bird(ink, pose, true, true)
				"cat": mesh = _cat(ink, pose)
				"hen": mesh = _bird(ink, pose, true)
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
	_batch("squeal", squeal_mesh, SQUEALS)	# Nothing here is ever large enough to hide the Lead Rat.
	red.set_shader_parameter("window_radius", 0.0)
	(red.next_pass as ShaderMaterial).set_shader_parameter("window_radius", 0.0)
	for key: String in _pools:
		var mesh: Mesh = (_pools[key] as MultiMesh).mesh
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
	# Leaned back a little, so that the page sees a side and not only a spine.
	var lean := -0.38 if kind != "rat" and pos.y < 1.0 else 0.0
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


# ------------------------------------------------------------------ the cuts
static func _finish(ink: Node, body: RefCounted, trim: RefCounted, width := 0.05) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var coat: ShaderMaterial = ink.ink(Color.WHITE, INK, width)
	(coat.next_pass as ShaderMaterial).next_pass = ink.rim(BONE, width * 2.4)
	body.commit(mesh, coat)
	trim.commit(mesh, ink.ink(Color.WHITE, INK, 0.0))
	return mesh


## Pigeons: standing, pecking, wings up, wings down. Hens: standing, pecking, two
## strides with the wings half out, and puffed up. A rooster is a black hen with a
## tail, a comb and spurs.
static func _bird(ink: Node, pose: int, hen: bool, cock := false) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var puffed := hen and pose == 4
	var coat: Color = FUR if cock else (BONE if hen else GREY)
	var flying := not hen and pose >= 2
	var fat := (0.40 if puffed else 0.30) if hen else 0.22
	var low := -0.06 if pose == 1 else 0.0
	var h := 0.48 if hen else 0.36
	b.tube([Vector3(0, h + 0.10 + (0.28 if hen else 0.0) - low, -0.62), Vector3(0, h + 0.08 - low, -0.36), Vector3(0, h, 0.0), Vector3(0, h + 0.06 + low, 0.26), Vector3(0, h + 0.10 + low * 2.0, 0.36)],
		[0.05, 0.19, fat, fat * 0.8, 0.10], coat, 8)
	# The tail is a fan of cut strips.
	for k in 3:
		var x := (k - 1) * 0.13
		trim.box(Vector3(x, h + (0.34 if hen else 0.10) - low, -0.62 - 0.02 * (k % 2)), Vector3(0.11, 0.05, 0.36), Basis(Vector3.UP, -(k - 1) * 0.25) * Basis(Vector3.RIGHT, 0.75 if hen else 0.1), INK if hen or k % 2 == 0 else BONE)
	var neck := Vector3(0, h + 0.34, 0.40)
	if pose == 1:
		neck = Vector3(0, 0.22, 0.66)
	elif puffed:
		neck = Vector3(0, h + 0.20, 0.56)
	elif flying:
		neck = Vector3(0, h + 0.12, 0.58)
	b.tube([Vector3(0, h + 0.08 + low, 0.26), (Vector3(0, h + 0.10, 0.3) + neck) * 0.5 + Vector3(0, 0.02, 0.06), neck], [fat * 0.72, 0.14, 0.12], coat if hen else INK, 7)
	if puffed or cock:
		# The ruff stands out all round the neck.
		for k in 9:
			var a := TAU * k / 9.0
			var out := Vector3(cos(a), sin(a), 0.0)
			var from := neck.lerp(Vector3(0, h + 0.10, 0.28), 0.35) + out * 0.10
			var wide := 0.30 if puffed else 0.17
			b.tri(from + Vector3(-out.y, out.x, 0) * 0.09, from - Vector3(-out.y, out.x, 0) * 0.09, from + out * wide + Vector3(0, 0, -0.24), (RED if k % 2 else LINEN) if cock else (BONE if k % 2 else LINEN), neck)
	var head := neck + Vector3(0, 0.04, 0.06)
	b.tube([head + Vector3(0, 0, -0.14), head, head + Vector3(0, -0.01, 0.13)], [0.05, 0.16, 0.06], coat, 7)
	var dip := Vector3(0, -0.10 if pose == 1 else -0.03, 0.30)
	trim.tube([head + Vector3(0, -0.02, 0.10), head + dip], [0.07, 0.01], RED if hen else BONE, 4)
	for s: float in [-1.0, 1.0]:
		trim.gem(head + Vector3(s * 0.12, 0.05, 0.05), Vector3(s, 0.6, 0.1).normalized(), 0.055, INK if hen else RED)
	if cock:
		for k in 5:
			var bend := (k - 2) * 0.16
			trim.tube([Vector3(bend * 0.4, h + 0.20, -0.52), Vector3(bend, h + 0.80 - absf(bend), -0.86), Vector3(bend * 1.8, h + 0.46 - absf(bend), -1.26)], [0.09, 0.08, 0.015], [INK, RED, INK, LINEN, INK][k], 4)
		for s: float in [-1.0, 1.0]:
			trim.tube([Vector3(s * 0.11, 0.16, 0.0), Vector3(s * 0.13, 0.22, -0.20)], [0.05, 0.005], BONE, 4)
	if hen:
		for k in 3:
			trim.box(head + Vector3(0, 0.17 - 0.02 * k, 0.06 - 0.11 * k), Vector3(0.10, 0.24 * (1.5 if cock else 1.0), 0.13), Basis(Vector3.RIGHT, -0.3 * k), RED)
		trim.box(head + Vector3(0, -0.16, 0.14), Vector3(0.12, 0.20, 0.09) * (1.35 if cock else 1.0), Basis.IDENTITY, RED)
	else:
		trim.box(Vector3(0, h + 0.02, 0.30), Vector3(0.20, 0.10, 0.12), Basis.IDENTITY, BONE)
	# Wings.
	for s: float in [-1.0, 1.0]:
		if flying or (hen and pose >= 2):
			var up := (0.62 if pose == 2 else -0.12) if flying else (0.34 if puffed else 0.22 if (pose == 2) == (s > 0.0) else 0.02)
			var wide := 1.05 if flying else (0.86 if puffed else 0.62)
			var root := Vector3(s * 0.16, h + 0.14, 0.05)
			var tip := Vector3(s * wide, h + 0.14 + up, -0.10)
			var back := Vector3(s * wide * 0.72, h + 0.10 + up * 0.7, -0.52)
			var rear := Vector3(s * 0.16, h + 0.10, -0.30)
			b.quad(root, tip, back, rear, coat, Vector3(0, -2, 0))
			b.quad(root + Vector3.DOWN * 0.04, tip + Vector3.DOWN * 0.04, back + Vector3.DOWN * 0.04, rear + Vector3.DOWN * 0.04, INK, Vector3(0, 4, 0))
			trim.quad(tip.lerp(root, 0.1) + Vector3.UP * 0.03, tip + Vector3.UP * 0.03, back + Vector3.UP * 0.03, back.lerp(rear, 0.35) + Vector3.UP * 0.03, INK, Vector3(0, -2, 0))
			trim.quad(root.lerp(tip, 0.45) + Vector3.UP * 0.035, root.lerp(tip, 0.55) + Vector3.UP * 0.035, rear.lerp(back, 0.55) + Vector3.UP * 0.035, rear.lerp(back, 0.45) + Vector3.UP * 0.035, BONE if not hen else INK, Vector3(0, -2, 0))
		else:
			b.tube([Vector3(s * fat * 0.85, h + 0.10, 0.18), Vector3(s * fat * 1.0, h + 0.08, -0.06), Vector3(s * fat * 0.6, h + 0.04, -0.46)], [0.06, 0.14, 0.02], coat, 5)
			for k in 2:
				trim.box(Vector3(s * (fat * 0.98 + 0.03), h + 0.17, -0.04 - 0.16 * k), Vector3(0.16, 0.06, 0.07), Basis(Vector3.BACK, s * -0.5), INK)
	if not flying:
		for s: float in [-1.0, 1.0]:
			var stride := (0.16 * s if pose == 2 else -0.16 * s) if hen and pose in [2, 3] else 0.0
			trim.tube([Vector3(s * 0.10, h - 0.14, 0.02), Vector3(s * 0.11, 0.02, 0.04 + stride)], [0.035, 0.03], RED if not hen else FUR, 4)
			trim.box(Vector3(s * 0.11, 0.03, 0.10 + stride), Vector3(0.16, 0.04, 0.18), Basis.IDENTITY, RED if not hen else FUR)
	return _finish(ink, b, trim, 0.045)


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


## Cats: standing with the tail up, two bounds, and flat to the ground to spring.
static func _cat(ink: Node, pose: int) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var low := -0.24 if pose == 3 else 0.0
	var long := 0.16 if pose == 1 else (-0.10 if pose == 2 else 0.0)
	var arch := 0.16 if pose == 2 else (-0.06 if pose == 1 else 0.02)
	b.tube([Vector3(0, 0.60 + low + (0.10 if pose == 3 else 0.0), -0.62 - long), Vector3(0, 0.62 + low + (0.08 if pose == 3 else 0.0), -0.44 - long * 0.6), Vector3(0, 0.62 + low + arch, 0.0), Vector3(0, 0.62 + low, 0.36 + long * 0.6), Vector3(0, 0.70 + low, 0.54 + long)], [0.10, 0.25, 0.20, 0.23, 0.15], INK, 8)
	var head := Vector3(0, 0.88 + low * 1.5, 0.74 + long)
	b.tube([Vector3(0, 0.70 + low, 0.46 + long), head + Vector3(0, -0.03, -0.10), head + Vector3(0, 0.0, 0.06), head + Vector3(0, -0.07, 0.24)], [0.16, 0.21, 0.22, 0.10], INK, 8)
	for s: float in [-1.0, 1.0]:
		var ear := head + Vector3(s * 0.14, 0.15, -0.02)
		b.tri(ear + Vector3(-0.09, 0, 0.02), ear + Vector3(0.09, 0, 0.02), ear + Vector3(s * 0.05, 0.30, -0.05), INK, ear + Vector3(0, 0, -0.2))
		trim.tri(ear + Vector3(-0.045, 0.04, 0.05), ear + Vector3(0.045, 0.04, 0.05), ear + Vector3(s * 0.04, 0.19, 0.0), BONE, ear + Vector3(0, 0, -0.2))
		# Slit eyes, and whiskers as three cuts.
		trim.gem(head + Vector3(s * 0.10, 0.08, 0.17), Vector3(s * 0.4, 0.6, 0.7).normalized(), 0.075, BONE)
		trim.box(head + Vector3(s * 0.11, 0.13, 0.20), Vector3(0.025, 0.03, 0.12), Basis.IDENTITY, INK)
		for k in 3:
			trim.box(head + Vector3(s * 0.22, -0.05 + 0.03 * k, 0.20), Vector3(0.24, 0.02, 0.025), Basis(Vector3.UP, s * (0.35 - 0.25 * k)), BONE)
	trim.gem(head + Vector3(0, -0.04, 0.25), Vector3(0, 0.4, 1).normalized(), 0.045, RED)
	# Tabby cuts over the back.
	for k in 4:
		trim.box(Vector3(0, 0.82 + low + arch * (1.0 - absf(k - 1.5) * 0.5), 0.24 - 0.20 * k), Vector3(0.26 - 0.03 * k, 0.05, 0.05), Basis.IDENTITY, GREY)
	var tail: Array = [Vector3(0, 0.62 + low, -0.60 - long), Vector3(0, 0.80 + low, -0.86 - long), Vector3(0.08, 1.14, -0.94 - long), Vector3(0.0, 1.36, -0.80 - long)]
	if pose == 3:
		tail = [Vector3(0, 0.46, -0.60), Vector3(0.10, 0.40, -0.94), Vector3(-0.08, 0.44, -1.22), Vector3(0.06, 0.62, -1.42)]
	elif pose != 0:
		tail = [Vector3(0, 0.62, -0.60 - long), Vector3(0, 0.70, -0.96 - long), Vector3(0.04, 0.74, -1.24 - long), Vector3(0, 0.86, -1.46 - long)]
	b.tube(tail, [0.08, 0.075, 0.07, 0.05], INK, 5)
	_legs(b, [Vector3(-0.15, 0, -0.44 - long), Vector3(0.15, 0, -0.44 - long), Vector3(0.14, 0, 0.36 + long), Vector3(-0.14, 0, 0.36 + long)], 0.50 + low, 0.065, mini(pose, 2) if pose < 3 else 0, INK, BONE, trim)
	return _finish(ink, b, trim, 0.05)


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
