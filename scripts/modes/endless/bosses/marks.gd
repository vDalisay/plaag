extends RefCounted
## Leashes, staves, scores and the things the hunters set down. A band is a cut
## in the air: ink between two pale edges, thin where it leaves and where it ends,
## never of one width.
const Ink := preload("res://scripts/style/enemy_ink.gd")
const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")
const Tokens := preload("res://scripts/modes/endless/bosses/token_meshes.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
static var paint: StandardMaterial3D


## A thing stood in the street: the hunter moves, turns, grows and hides it.
class Token extends Node3D:
	var block := MeshInstance3D.new()


static func band(parent: Node3D) -> MeshInstance3D:
	var line := MeshInstance3D.new()
	line.top_level = true
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not paint:
		paint = StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.cull_mode = BaseMaterial3D.CULL_DISABLED
		paint.vertex_color_use_as_albedo = true
		paint.vertex_color_is_srgb = true
	line.material_override = paint
	line.mesh = ImmediateMesh.new()
	parent.add_child(line)
	line.global_transform = Transform3D.IDENTITY
	return line


static func over_crowd(node: Node3D) -> Vector3:
	var view := node.get_viewport()
	var cam := view.get_camera_3d() if view else null
	return cam.global_basis.z * Layers.OVER_CROWD if cam else Vector3.ZERO


static func stroke(
	line: MeshInstance3D, points: PackedVector3Array, width: float, colour := Ink.KEY, lift := Vector3.ZERO
) -> void:
	var mesh := line.mesh as ImmediateMesh
	mesh.clear_surfaces()
	if points.size() < 2:
		return
	if points.size() < 6:
		var finer := PackedVector3Array()
		var n := points.size()
		for k in n - 1:
			for i in 4:
				finer.append(points[k].cubic_interpolate(points[k + 1], points[maxi(k - 1, 0)], points[mini(k + 2, n - 1)], i / 4.0))
		finer.append(points[n - 1])
		points = finer
	# Both ribbons share one surface, the pale edge showing on either side.
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var last := points.size() - 1
	for layer in 2:
		mesh.surface_set_color(Foundry.Figures.BONE if layer == 0 else colour)
		var up := Vector3.UP * (0.03 * layer) + lift
		var was := Vector3.ZERO
		for j in points.size():
			var along := points[mini(j + 1, last)] - points[maxi(j - 1, 0)]
			# Swells and thins along its length, and tapers at both ends.
			var hand := (0.80 + 0.30 * sin(j * 1.9 + 0.6)) * minf(1.0, 0.30 + 1.6 * minf(j, last - j) / maxf(1.0, last))
			var across := along.cross(Vector3.UP).normalized() * width * hand * (1.0 if layer == 0 else 0.58)
			if j:
				var a := points[j - 1] + up
				var b := points[j] + up
				for p: Vector3 in [a - was, b - across, b + across, a - was, b + across, a + was]:
					mesh.surface_add_vertex(p)
			was = across
	mesh.surface_end()


static func token(parent: Node3D, key: String, size: float) -> Token:
	var art := Token.new()
	var ink := Foundry.token_ink(key)
	Foundry.pigment(ink)
	if ink == "thrown":
		# Keep a throw clear of the thrower even at close quarters.
		Foundry.each(ink, "lift", Layers.THREAT + 2.0)
		Foundry.each(ink, "window_radius", 0.0)
	elif ink == "laid":
		# Lying on the street, under the feet of what walks in it.
		Foundry.each(ink, "lift", Layers.GROUND + 0.05)
		Foundry.each(ink, "window_radius", 0.0)
	else:
		Foundry.each(ink, "lift", Layers.OVER_CROWD + 0.4)
	art.block.mesh = Foundry.now("token", key)
	art.block.basis = Basis(Vector3.RIGHT, -float(Tokens.LEANS.get(key, 0.0))).scaled(Vector3.ONE * (size / float(Tokens.ASKED[key])))
	art.add_child(art.block)
	parent.add_child(art)
	art.top_level = true
	art.global_basis = Basis.IDENTITY
	return art


## Throws use the token's life size. Keep the existing block until the
## foundry has both the drawing and its scale.
static func thrown(parent: Node3D, key: String, factor: float, fallback := "splinter") -> Token:
	if not Tokens.POSES.has(key) or not Tokens.ASKED.has(key):
		key = fallback
	var art := token(parent, key, Tokens.ASKED[key])
	art.scale = Vector3.ONE * factor
	return art


## Parabola through both heights with its vertex at the given height.
static func toss(from: Vector3, to: Vector3, t: float, apex: float) -> Vector3:
	var at := from.lerp(to, t)
	var drop := lerpf(-sqrt(apex - from.y), sqrt(apex - to.y), t)
	at.y = apex - drop * drop
	return at


static func fly_flask(prop: Node3D, from: Vector3, to: Vector3, t: float, scale_by: float) -> void:
	prop.global_position = from.lerp(to, t) + Vector3.UP * (3.5 * sin(PI * t))
	# Tumbling end over end, the faster as it falls.
	prop.rotation.z = -TAU * (1.2 * t + 0.6 * t * t)
	prop.scale = Vector3.ONE * 1.6 * scale_by


## Another drawing of the same thing: a trap snapped, a lantern gnawed down.
static func redraw(art: Token, key: String) -> void:
	art.block.mesh = Foundry.now("token", key)
