extends RefCounted
## What a blow does to a house. Brought down, it is flat open ground: the plan of
## its walls on the paving and a few timbers, and nothing that stops anybody. Left
## standing, it keeps the holes that were beaten into its roof.

const BONE := Color("f4e6c3")
const GREY := Color("6b6157")
const INK := Color("191512")
const HOLES := 3                # in one roof

static var _flat: StandardMaterial3D
static var _breaches: Array[ArrayMesh] = []


static func _ink() -> StandardMaterial3D:
	if _flat == null:
		_flat = StandardMaterial3D.new()
		_flat.resource_name = "FallenHouse"
		_flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_flat.vertex_color_use_as_albedo = true
		_flat.vertex_color_is_srgb = true
		_flat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _flat


## Takes the walls of `house` out of its street: what stops a body, what the
## swarm and the Crowd find their way round, and the smoke over it.
static func open_ground(scene: Node, house: House, batch := false) -> void:
	if house.fallen:
		return
	house.come_down()
	var chunk := house.get_parent()
	if chunk == null or not "region" in chunk:
		return
	var lot := lot_of(chunk, house)
	if lot.is_empty():
		return
	var into: Transform3D = (lot.root as Node3D).global_transform.affine_inverse()
	var half: Vector2 = lot.size * 0.5
	var stay: Array[Dictionary] = []
	for b: Dictionary in chunk._blockers:
		var at: Vector3 = into * (b.xf as Transform3D).origin
		# Its own walls, its wing, and the counter under its window; never the
		# Harbour's water (harbour_chunk.gd).
		if not b.get("water", false) and absf(at.x) < half.x + 1.6 and at.z > -half.y - 1.4 and at.z < half.y + 1.1:
			for shape: Node in chunk._collision.get_children():
				if shape is CollisionShape3D and Vector2(shape.transform.origin.x - b.xf.origin.x, shape.transform.origin.z - b.xf.origin.z).length_squared() < 0.0004:
					shape.set_deferred("disabled", true)
		else:
			stay.append(b)
	chunk._blockers.assign(stay)
	chunk._house_by_body.erase(house)
	if batch:
		rebake(scene, chunk)
	else:
		_bake(scene, chunk)
	for child: Node in chunk.get_children():
		if child.has_method("add_emitter"):
			child.call("stop", house)


## Remove walls immediately, publish one replacement field per affected
## street before the next frame. A worker may still own the old field.
static func rebake(scene: Node, chunk: Node) -> void:
	if not chunk.has_meta(&"rebaking"):
		chunk.set_meta(&"rebaking", true)
		_bake.call_deferred(scene, chunk)


static func _bake(scene: Node, chunk: Node) -> void:
	if not is_instance_valid(chunk) or not is_instance_valid(scene):
		return
	chunk.remove_meta(&"rebaking")
	var region := NavField.new()
	region.bake(chunk.bounds, chunk._blockers)
	chunk.region = region
	scene.dirty = true


static func lot_of(chunk: Node, house: Node) -> Dictionary:
	for lot: Dictionary in chunk._houses:
		if lot.get("house") == house:
			return lot
	return {}


## The house is put away, and its plan lies there instead.
static func lay(house: House) -> void:
	var chunk := house.get_parent()
	var lot := lot_of(chunk, house) if chunk != null and "_houses" in chunk else {}
	house.visual.hide()
	if lot.is_empty() or house.has_meta("laid"):
		return
	house.set_meta("laid", true)
	var plan := MeshInstance3D.new()
	plan.name = "FallenPlan"
	plan.mesh = _plan(lot.size, hash([chunk.get("coordinate"), house.index]))
	plan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chunk.add_child(plan)
	plan.global_transform = (lot.root as Node3D).global_transform.orthonormalized()
	plan.global_position.y = 0.0


## Flat as the paving: a broken ink line where the walls stood, some flags of the
## floor, and the few timbers nobody has carried off. Nothing rises over it.
static func _plan(size: Vector2, seed_value: int) -> ArrayMesh:
	var dice := RandomNumberGenerator.new()
	dice.seed = seed_value
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := size * 0.5 - Vector2(0.15, 0.15)
	var corners := [Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y)]
	for side in 4:
		var a: Vector2 = corners[side]
		var b: Vector2 = corners[(side + 1) % 4]
		var long := a.distance_to(b)
		var dir := (b - a) / long
		var at := dice.randf_range(0.0, 0.4)
		while at < long - 0.3:
			var run := minf(long - at, dice.randf_range(0.5, 1.5))
			# The doorway, and where the wall went over: gaps.
			var doorway := side == 2 and absf(at + run * 0.5 - long * 0.5) < 1.15
			if not doorway and dice.randf() < 0.62:
				_stroke(st, a + dir * at, a + dir * (at + run), dice.randf_range(0.06, 0.11), 0.035, GREY, dice)
			at += run + dice.randf_range(0.12, 0.35)
	for k in 3:
		# Floor boards, hair-thin and all one way.
		var x := dice.randf_range(-half.x * 0.85, half.x * 0.6)
		var y := dice.randf_range(-half.y * 0.8, half.y * 0.8)
		_stroke(st, Vector2(x, y), Vector2(minf(half.x * 0.9, x + dice.randf_range(0.6, 1.6)), y + dice.randf_range(-0.03, 0.03)), 0.028, 0.03, INK, dice)
	for k in 2:
		var at := Vector2(dice.randf_range(-0.55, 0.55) * half.x, (-0.78 if k == 0 else 0.72) * half.y)
		var dir := Vector2.RIGHT.rotated(dice.randf_range(-0.18, 0.18))
		var long := dice.randf_range(0.5, 1.0)
		_stroke(st, at - dir * long, at + dir * long, 0.15, 0.04, INK, dice)
		_stroke(st, at - dir * (long - 0.07), at + dir * (long - 0.07), 0.10, 0.05, GREY, dice)
	st.set_material(_ink())
	return st.commit()


## One knife stroke on the ground: swells in the middle, tapers at both ends.
static func _stroke(st: SurfaceTool, a: Vector2, b: Vector2, wide: float, y: float, ink: Color, dice: RandomNumberGenerator) -> void:
	var side := (b - a).normalized().orthogonal() * wide
	var m := a.lerp(b, dice.randf_range(0.35, 0.65)) + side * dice.randf_range(-0.25, 0.25)
	var ring := [a - side * 0.55, m - side, b - side * 0.5, b + side * 0.5, m + side, a + side * 0.6]
	for k: int in [0, 1, 4, 0, 4, 5, 1, 2, 3, 1, 3, 4]:
		st.set_color(ink)
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(ring[k].x, y, ring[k].y))


## A hole beaten through the slope of the roof the page sees.
static func breach(house: House, dice: RandomNumberGenerator) -> void:
	var made := int(house.get_meta("holes", 0))
	if house.visual == null or house._roof_rise <= 0.1 or made >= HOLES:
		return
	house.set_meta("holes", made + 1)
	while _breaches.size() < 3:
		_breaches.append(_breach(_breaches.size()))
	var facing := 1.0 if house.visual.global_transform.basis.z.z >= 0.0 else -1.0
	var slope := atan2(house._roof_rise, house._roof_depth * 0.5)
	var up := dice.randf_range(0.30, 0.66)
	var hole := MeshInstance3D.new()
	hole.mesh = _breaches[made % 3]
	hole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var out := Vector3(0, cos(slope), sin(slope) * facing)
	var x: float = ([-0.28, 0.24, 0.0][made] + dice.randf_range(-0.06, 0.06)) * house._roof_length
	hole.transform = Transform3D(Basis(Vector3.RIGHT, slope * facing).scaled_local(Vector3.ONE * dice.randf_range(0.85, 1.15)),
		house._roof_base + Vector3(x, house._roof_rise * up, house._roof_depth * 0.5 * (1.0 - up) * facing) + out * 0.22)
	house.visual.add_child(hole)


## A torn black hole with splintered bone edges and a rafter across it.
static func _breach(drawing: int) -> ArrayMesh:
	var dice := RandomNumberGenerator.new()
	dice.seed = 61 + drawing
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var inner: Array[Vector3] = []
	var outer: Array[Vector3] = []
	for k in 13:
		var a := TAU * (k + dice.randf_range(-0.25, 0.25)) / 13.0
		var far := dice.randf_range(0.62, 1.0)
		inner.append(Vector3(cos(a) * far * 0.95, 0.03, sin(a) * far * 0.66))
		outer.append(Vector3(cos(a) * (far + dice.randf_range(0.08, 0.34)) * 0.95, 0.0, sin(a) * (far + dice.randf_range(0.08, 0.30)) * 0.66))
	for k in 13:
		var n := (k + 1) % 13
		for p: Array in [[Vector3(0, 0.03, 0), INK], [inner[k], INK], [inner[n], INK], [outer[k], BONE], [outer[n], BONE], [inner[k], BONE], [outer[n], BONE], [inner[n], BONE], [inner[k], BONE]]:
			st.set_color(p[1])
			st.set_normal(Vector3.UP)
			st.add_vertex(p[0])
	for x: float in [-0.28, 0.3]:
		for p: Vector3 in [Vector3(x, 0.05, -0.5), Vector3(x + 0.09, 0.05, -0.5), Vector3(x + 0.04, 0.05, 0.1 + 0.2 * absf(x))]:
			st.set_color(BONE)
			st.set_normal(Vector3.UP)
			st.add_vertex(p)
	st.set_material(_ink())
	return st.commit()
