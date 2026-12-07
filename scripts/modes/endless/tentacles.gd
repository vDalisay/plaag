extends Node3D
## Limbs out of the deep, as drawn. One mesh, one batch: a limb is a row of joints
## in a texture, and the shader lays the mesh along them, so a pose can be any
## curve and still be one unbroken silhouette. Poses change twelve times a second.
##
## A limb stands by angles (stand: how far from upright at five places along it),
## follows a path (follow), or ends in a coil round something (coil).

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const BODY := preload("res://shaders/ink/ink_tentacle.gdshader")
const RIM := preload("res://shaders/ink/ink_tentacle_rim.gdshader")
const JOINTS := 36
const LIMBS := 56
const INK := Shrouds.INK
const BONE := Shrouds.BONE
const FUR := Shrouds.FUR

## How far from upright, at 0, 1/4, 1/2, 3/4 and the tip. Positive bends to where
## the limb faces, the side its suckers are on.
const HANG := [0.10, -0.35, -0.10, 1.15, 3.5]
const REAR := [-0.22, -0.85, -0.95, 0.15, 2.5]
const RISE := [0.0, 0.05, 0.25, 0.7, 2.2]
const OVER := [0.35, 0.95, 1.05, 0.55, -0.3]
const FLAT := [0.75, 1.50, 1.60, 1.60, 1.55]
const BOUNCE := [0.62, 1.30, 1.50, 1.22, 0.55]
const DRAG := [0.10, 0.75, 2.05, 1.95, 1.45]
const LOW := [0.62, 1.35, 1.55, 1.50, 1.35]
const CURL := [0.0, 0.2, 0.9, 2.9, 6.4]

class Limb extends RefCounted:
	var row := 0
	var used := false
	var shown := false
	var seed_value := 0.0
	var root := Vector3.ZERO
	var yaw := 0.0                  # where it faces
	var length := 8.0
	var girth := 0.6
	var bulge := -1.0               # where along it something is being swallowed
	var lifted := false             # small: cut over the crowd it works in
	var points := PackedVector3Array()

	func tip() -> Vector3:
		return points[JOINTS - 1]

	func at(s: float) -> Vector3:
		var x := clampf(s, 0.0, 1.0) * (JOINTS - 1)
		var k := mini(int(x), JOINTS - 2)
		return points[k].lerp(points[k + 1], x - k)

	func towards() -> Vector3:
		return Vector3(sin(yaw), 0, cos(yaw))


## Cached base geometry arrays for the tentacle mesh; each Run wraps them in its own
## ArrayMesh and per-Run ShaderMaterials bound to that Run's spine ImageTexture.
static var _mesh_arrays: Array = []

var drawn := true


static func clear_cache() -> void:
	_mesh_arrays.clear()
var _limbs: Array[Limb] = []
var _data := PackedFloat32Array()
var _image: Image
var _texture: ImageTexture
var _mm: MultiMesh
var _dirty := false
var _inks: Array[ShaderMaterial] = []


func _init() -> void:
	for i in LIMBS:
		var limb := Limb.new()
		limb.row = i * 2
		limb.seed_value = fposmod(i * 0.618034, 1.0)
		limb.points.resize(JOINTS)
		_limbs.append(limb)


func build() -> void:
	_data.resize(JOINTS * LIMBS * 2 * 4)
	_image = Image.create_from_data(JOINTS, LIMBS * 2, false, Image.FORMAT_RGBAF, _data.to_byte_array())
	_texture = ImageTexture.create_from_image(_image)
	var mesh := _mesh()
	var body := ShaderMaterial.new()
	body.shader = BODY
	var rim := ShaderMaterial.new()
	rim.shader = RIM
	rim.set_shader_parameter("tint", BONE)
	body.next_pass = rim
	_inks = [body, rim]
	for m in _inks:
		m.set_shader_parameter("spine", _texture)
		m.set_shader_parameter("joints", float(JOINTS))
	mesh.surface_set_material(0, body)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = mesh
	_mm.instance_count = LIMBS
	_mm.visible_instance_count = 0
	for i in LIMBS:
		_mm.set_instance_transform(i, Transform3D.IDENTITY)
	var node := MultiMeshInstance3D.new()
	node.multimesh = _mm
	node.custom_aabb = AABB(Vector3(-1e5, -20, -1e5), Vector3(2e5, 90, 2e5))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func take() -> Limb:
	for limb in _limbs:
		if not limb.used:
			limb.used = true
			limb.shown = false
			limb.bulge = -1.0
			limb.lifted = false
			return limb
	return null


func give(limb: Limb) -> void:
	if limb:
		limb.used = false
		limb.shown = false
		_dirty = true


# ------------------------------------------------------------------ poses
## The angle at `s` along a pose of five.
static func bend(pose: Array, s: float) -> float:
	var x := clampf(s, 0.0, 1.0) * 4.0
	var k := mini(int(x), 3)
	var f := x - k
	f = f * f * (3.0 - 2.0 * f)
	return lerpf(pose[k], pose[k + 1], f)


## Stands a limb up out of its root. `rise` is how much of it is out. `was` goes
## over into `now` by `t`, the tip `lag` behind the foot, so the weight travels up
## it. `turn` swings it sideways the same way, from `was_yaw`.
func stand(limb: Limb, was: Array, now: Array, t: float, rise := 1.0, lag := 0.45, was_yaw := INF, alive := 1.0, beat := 0.0) -> void:
	var under := 1.0 - clampf(rise, 0.0, 1.0)
	var step := limb.length / (JOINTS - 1)
	var p := limb.root + Vector3.DOWN * under * limb.length
	var from_yaw: float = limb.yaw if was_yaw == INF else was_yaw
	var look := Vector3.ZERO
	for k in JOINTS:
		var s := k / float(JOINTS - 1)
		var out := maxf(0.0, (s - under) / maxf(0.02, 1.0 - under))
		var here := clampf(t * (1.0 + lag) - lag * out, 0.0, 1.0)
		var angle := lerpf(bend(was, out), bend(now, out), here) if s >= under else 0.0
		# It is never quite still: one slow swell up the whole limb.
		angle += alive * out * 0.16 * sin(beat * 1.9 + limb.seed_value * 40.0 - out * 2.4)
		var side := lerp_angle(from_yaw, limb.yaw, here) + alive * out * 0.22 * sin(beat * 1.3 + limb.seed_value * 70.0 - out * 2.0)
		var ahead := Vector3(sin(side), 0, cos(side))
		var dir := ahead * sin(angle) + Vector3.UP * cos(angle)
		if k:
			p += dir * step
			# What would go into the ground lies along it, at its own thickness.
			var thick := limb.girth * taper(s) * 0.8
			if s > under and p.y < limb.root.y + thick and k > 2:
				p.y = limb.root.y + thick
		limb.points[k] = p
		look = ahead * cos(angle) - Vector3.UP * sin(angle)
		_put(limb, k, p, _girth(limb, s), look)
	_show(limb)


## Along a smooth path through `path`, only `grow` of it out so far.
func follow(limb: Limb, path: Array, grow: float, inner: Vector3) -> void:
	var fine := PackedVector3Array()
	for i in path.size() - 1:
		var a: Vector3 = path[maxi(i - 1, 0)]
		var b: Vector3 = path[i]
		var c: Vector3 = path[i + 1]
		var d: Vector3 = path[mini(i + 2, path.size() - 1)]
		for j in 8:
			fine.append(b.cubic_interpolate(c, a, d, j / 8.0))
	fine.append(path[-1])
	var total := 0.0
	for i in fine.size() - 1:
		total += fine[i].distance_to(fine[i + 1])
	var want := total * clampf(grow, 0.02, 1.0)
	limb.length = total
	var i := 0
	var gone := 0.0
	for k in JOINTS:
		# The root end stays put and the tip runs on: what is not out yet is below.
		var far := want - total * (1.0 - k / float(JOINTS - 1))
		var p := fine[0] + Vector3.UP * far
		if far > 0.0:
			while i < fine.size() - 2 and gone + fine[i].distance_to(fine[i + 1]) < far:
				gone += fine[i].distance_to(fine[i + 1])
				i += 1
			p = fine[i].lerp(fine[i + 1], clampf((far - gone) / maxf(0.001, fine[i].distance_to(fine[i + 1])), 0.0, 1.0))
		limb.points[k] = p
	_lay_looks(limb, inner)


## Up out of the root and over to `middle`, then round and round it.
func coil(limb: Limb, middle: Vector3, radius: float, turns: float, tight: float) -> void:
	var foot := limb.root
	var away := middle - foot
	away.y = 0.0
	var flat := away.length()
	var ahead := away / flat if flat > 0.05 else limb.towards()
	limb.yaw = atan2(ahead.x, ahead.z)
	var body := int(JOINTS * 0.62)
	var round_from := middle + ahead.rotated(Vector3.UP, PI) * radius + Vector3.DOWN * 0.25
	var high := maxf(foot.y + limb.length * 0.30, middle.y + 0.8)
	var a := foot
	var b := foot + Vector3.UP * (high - foot.y) * 0.8 - ahead * limb.length * 0.10
	var c := round_from - ahead * limb.length * 0.14 + Vector3.UP * 0.7
	for k in JOINTS:
		if k <= body:
			limb.points[k] = a.bezier_interpolate(b, c, round_from, k / float(body))
		else:
			var u := (k - body) / float(JOINTS - 1 - body)
			var turn := PI + TAU * turns * u * tight
			limb.points[k] = middle + ahead.rotated(Vector3.UP, turn) * lerpf(radius, radius * 0.72, u) + Vector3.UP * lerpf(-0.25, 0.75, u) * lerpf(1.6, 1.0, tight)
	_lay_looks(limb, Vector3.ZERO, middle)


## The suckers look at `to`, or the `inner` way when there is no such place.
func _lay_looks(limb: Limb, inner: Vector3, to := Vector3.INF) -> void:
	for k in JOINTS:
		var look := inner if not to.is_finite() else (to - limb.points[k])
		_put(limb, k, limb.points[k], _girth(limb, k / float(JOINTS - 1)), look)
	_show(limb)


static func taper(s: float) -> float:
	return (pow(maxf(0.0, 1.0 - s), 0.78) * 0.95 + 0.05) * (1.0 + 0.42 * exp(-s * 13.0))


func _girth(limb: Limb, s: float) -> float:
	var swell := 1.0
	if limb.bulge >= 0.0:
		swell += 0.55 * exp(-pow((s - limb.bulge) * 7.0, 2.0))
	return limb.girth * swell


func _put(limb: Limb, k: int, p: Vector3, w: float, look: Vector3) -> void:
	if not drawn or _mm == null:
		return
	var i := (limb.row * JOINTS + k) * 4
	_data[i] = p.x
	_data[i + 1] = p.y
	_data[i + 2] = p.z
	_data[i + 3] = w
	i = ((limb.row + 1) * JOINTS + k) * 4
	_data[i] = look.x
	_data[i + 1] = look.y
	_data[i + 2] = look.z


func _show(limb: Limb) -> void:
	limb.shown = true
	_dirty = true


func begin(lead: Vector3) -> void:
	for m in _inks:
		m.set_shader_parameter("lead_at", lead)


func flush() -> void:
	if not _dirty or _mm == null:
		return
	_dirty = false
	var n := 0
	for limb in _limbs:
		if limb.used and limb.shown:
			_mm.set_instance_custom_data(n, Color(limb.row, limb.seed_value, limb.length, float(limb.lifted)))
			n += 1
	_mm.visible_instance_count = n
	if n:
		_image.set_data(JOINTS, LIMBS * 2, false, Image.FORMAT_RGBAF, _data.to_byte_array())
		_texture.update(_image)


# ------------------------------------------------------------------ the mesh
## Straight up, as long as 1, as thick at the foot as 1. Suckers stand on the side
## that faces +X, two rows of bone rings.
func _mesh() -> ArrayMesh:
	if _mesh_arrays.is_empty():
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var sides := 16
		var rings := 72
		for i in rings:
			var s0 := _ring(i / float(rings))
			var s1 := _ring((i + 1) / float(rings))
			for k in sides:
				for c: Array in [[s0, k], [s0, k + 1], [s1, k + 1], [s0, k], [s1, k + 1], [s1, k]]:
					_skin(st, c[0], c[1] / float(sides))
		for n in 26:
			var s := 0.07 + 0.87 * pow(n / 25.0, 0.86)
			for row: float in [-1.0, 1.0]:
				_sucker(st, s + (0.012 if row > 0.0 else -0.004), row * (0.40 + 0.05 * sin(n * 2.3)), n)
		# A third of the corners, where each is laid along the spine on its own.
		st.index()
		_mesh_arrays = st.commit_to_arrays()
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _mesh_arrays)
	return mesh


## Rings closer together where the limb is thinner.
func _ring(u: float) -> float:
	return 1.0 - pow(1.0 - u, 1.15)


func _skin(st: SurfaceTool, s: float, a: float) -> void:
	var turn := a * TAU
	# Never round: heavy over the suckers, a blunt ridge along the back.
	var r := taper(s) * (1.0 + 0.07 * cos(turn * 2.0) - 0.05 * cos(turn * 3.0))
	st.set_color(FUR if cos(turn) > 0.80 else INK)
	st.set_uv(Vector2(a, s))
	st.set_uv2(Vector2(1.0 if cos(turn) < 0.75 else 0.0, 0))
	st.set_normal(Vector3(cos(turn), 0.10, sin(turn)).normalized())
	st.add_vertex(Vector3(cos(turn) * r, s, sin(turn) * r))


## A cup standing off the skin: an ink wall, a bone lip, an ink mouth.
func _sucker(st: SurfaceTool, s: float, a: float, n: int) -> void:
	var r := taper(s)
	var big := r * 0.27
	var out := Vector3(cos(a), 0, sin(a))
	var side := Vector3(-sin(a), 0, cos(a))
	var parts := 9
	# The mesh is eight girths long, so a step along it is an eighth of a step across.
	var place := func(t: float, wide: float, high: float) -> Vector3:
		var p: Vector3 = out * (r * 0.93 + high) + side * cos(t) * wide
		return Vector3(p.x, s + sin(t) * wide / 8.0, p.z)
	for k in parts:
		var t := TAU * k / parts
		var u := TAU * (k + 1) / parts
		for strip: Array in [[big, 0.0, big * 1.06, big * 0.62, INK], [big * 1.06, big * 0.62, big * 0.56, big * 0.66, BONE], [big * 0.56, big * 0.66, 0.0, big * 0.30, INK]]:
			for c: Array in [[t, 0], [u, 0], [u, 1], [t, 0], [u, 1], [t, 1]]:
				st.set_color(strip[4])
				st.set_uv(Vector2(0, s))
				st.set_uv2(Vector2(0.0, 1.0 + n % 2))
				st.set_normal((out + side * cos(c[0]) * 0.4).normalized())
				st.add_vertex(place.call(c[0], strip[c[1] * 2], strip[c[1] * 2 + 1]))
