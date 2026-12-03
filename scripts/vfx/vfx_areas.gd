## Printed area marks (docs/dev/vfx_contract.md, "Draw layers"): waves, clouds,
## bursts, telegraphs, swipes and bite marks, cut as woodcut rings by
## shaders/vfx_area.gdshader on flat quads drawn after the page pass, so no
## crowd, heap or roof ever hides one. Three MultiMeshes, one per layer (marks,
## cuts, telegraphs), each with a hard cap; the oldest mark is recycled. Poses
## step at 12 fps. Marks show the true radius of what they stand for.
##
## add() prints a mark once; renew() keeps one going while it is asked for;
## hold() shows a standing mark for this frame only (the Surge ring). Telegraphs
## are read from the group "danger_zones" every frame: an attack that warns the
## Colony shows here without doing anything.
extends RefCounted

const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const SHADER := preload("res://shaders/vfx_area.gdshader")

enum Kind { WAVE, CLOUD, RUPTURE, CRATER, TOLL, TICKS, TELEGRAPH, SURGE, SEEP, SWIPE, BITE, STAR, CROSSES, LANE, SPLASH }

const CAP_MARKS := 72
const CAP_CUTS := 48
const CAP_TELEGRAPHS := 56
const MARGIN := 1.4
const FPS := 12.0
## A lasting zone (a set trap, a fire) only shows while the Colony is near it.
const LASTING_REACH := 9.0

const RED := Color(0.60, 0.16, 0.12)
const BONE := Color(0.93, 0.87, 0.74)
const SAGE := Color(0.50, 0.62, 0.38)


class Sheet:
	var mm: MultiMesh
	var cap := 0
	var limit := 0
	var n := 0
	var kind := PackedInt32Array()
	var at := PackedVector3Array()
	var yaw := PackedFloat32Array()
	var radius := PackedFloat32Array()
	var half := PackedFloat32Array()
	var age := PackedFloat32Array()
	var life := PackedFloat32Array()
	var seed := PackedFloat32Array()
	var ink := PackedColorArray()


var full := true
var _marks: Sheet
var _cuts: Sheet
var _warnings: Sheet
## Danger zone -> [its whole time, its half width when it is a lane].
var _seen := {}
var _held: Array[Array] = []


func _init(parent: Node3D) -> void:
	_marks = _sheet(parent, "Marks", CAP_MARKS, Layers.MARK)
	_cuts = _sheet(parent, "Cuts", CAP_CUTS, Layers.CUT)
	_warnings = _sheet(parent, "Telegraphs", CAP_TELEGRAPHS, Layers.TELEGRAPH)


func _sheet(parent: Node3D, title: String, cap: int, priority: int) -> Sheet:
	var s := Sheet.new()
	s.cap = cap
	s.limit = cap
	s.kind.resize(cap)
	s.at.resize(cap)
	s.yaw.resize(cap)
	s.radius.resize(cap)
	s.half.resize(cap)
	s.age.resize(cap)
	s.life.resize(cap)
	s.seed.resize(cap)
	s.ink.resize(cap)
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE
	s.mm = MultiMesh.new()
	s.mm.transform_format = MultiMesh.TRANSFORM_3D
	s.mm.use_colors = true
	s.mm.use_custom_data = true
	s.mm.mesh = quad
	s.mm.instance_count = cap
	s.mm.visible_instance_count = 0
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.render_priority = priority
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Areas_%s" % title
	mmi.multimesh = s.mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.custom_aabb = AABB(Vector3(-100000, -5, -100000), Vector3(200000, 10, 200000))
	mmi.ignore_occlusion_culling = true
	parent.add_child(mmi)
	return s


func set_full(is_full: bool) -> void:
	full = is_full
	for s: Sheet in [_marks, _cuts]:
		s.limit = s.cap if full else maxi(1, s.cap / 2)
		s.n = mini(s.n, s.limit)


func count() -> int:
	return _marks.n + _cuts.n + _warnings.n


## Prints a mark of `kind` with its true `radius` for `life` s. `dir` and
## `half` (rad) shape an arc.
func add(kind: Kind, pos: Vector3, radius: float, life: float, ink := RED, dir := Vector3.ZERO, half := 0.0) -> void:
	var s := _cuts if kind == Kind.SWIPE or kind == Kind.BITE or kind == Kind.STAR or kind == Kind.SPLASH else _marks
	if radius <= 0.0 or life <= 0.0:
		return
	var i := s.n
	if s.n < s.limit:
		s.n += 1
	else:
		i = _oldest(s)
	s.kind[i] = kind
	s.at[i] = Vector3(pos.x, 0.12, pos.z)
	s.yaw[i] = atan2(dir.x, dir.z) if dir.length_squared() > 1e-6 else 0.0
	s.radius[i] = radius
	s.half[i] = half
	# Half a pose in, so the first one already shows something.
	s.age[i] = 0.5 / FPS
	s.life[i] = life
	s.seed[i] = randf()
	s.ink[i] = ink


## Keeps a mark of `kind` near `pos` going: it is only printed again when there
## is none (a cloud that is played every second is one cloud).
func renew(kind: Kind, pos: Vector3, radius: float, life: float, ink := RED) -> void:
	for i in _marks.n:
		if _marks.kind[i] == kind and absf(_marks.radius[i] - radius) < 0.2 \
				and Vector2(_marks.at[i].x - pos.x, _marks.at[i].z - pos.z).length_squared() < 0.16:
			_marks.life[i] = maxf(_marks.life[i], _marks.age[i] + life)
			return
	add(kind, pos, radius, life, ink)


## A standing mark for this frame only.
func hold(kind: Kind, pos: Vector3, radius: float, ink := RED) -> void:
	_held.append([kind, pos, radius, ink])


func update(dt: float, tree: SceneTree, near: Vector3) -> void:
	_run(_marks, dt)
	_run(_cuts, dt)
	_telegraphs(tree, near)
	_held.clear()


func _run(s: Sheet, dt: float) -> void:
	var i := 0
	while i < s.n:
		s.age[i] += dt
		if s.age[i] >= s.life[i]:
			s.n -= 1
			if i < s.n:
				_move(s, s.n, i)
			continue
		var t := floorf(s.age[i] * FPS + 0.5) / FPS / s.life[i]
		_write(s.mm, i, s.kind[i], s.at[i], s.yaw[i], s.radius[i], s.half[i], clampf(t, 0.0, 1.0), s.seed[i], s.ink[i])
		i += 1
	var shown := s.n
	if s == _marks:
		for h in _held:
			if shown < s.cap:
				_write(s.mm, shown, h[0], Vector3(h[1].x, 0.12, h[1].z), 0.0, h[2], 0.0, 0.5, 0.3, h[3])
				shown += 1
	s.mm.visible_instance_count = shown


func _telegraphs(tree: SceneTree, near: Vector3) -> void:
	var n := 0
	var now := {}
	for z in tree.get_nodes_in_group(DangerZone.GROUP):
		var zone := z as DangerZone
		if zone == null or n >= _warnings.cap:
			continue
		# Whoever made it prints its warning itself (the calamities).
		if zone.has_meta(&"own_mark"):
			continue
		var id := zone.get_instance_id()
		var left := zone.danger_time_left
		var t := -1.0
		if left < 0.0:
			if Vector2(zone.danger_center.x - near.x, zone.danger_center.z - near.z).length() > LASTING_REACH:
				continue
		else:
			var had: Array = _seen.get(id, [])
			if had.is_empty() or left > float(had[0]):
				had = [maxf(left, 0.05), _lane_half(zone)]
			now[id] = had
			var whole := float(had[0])
			t = clampf(floorf((whole - left) * FPS) / FPS / whole, 0.0, 1.0)
			# The printed one stands for the ring built on the ground.
			zone.visible = false
			if float(had[1]) > 0.0:
				var ahead := zone.global_basis.z
				_write(_warnings.mm, n, Kind.LANE, Vector3(zone.danger_center.x, 0.14, zone.danger_center.z), atan2(ahead.x, ahead.z),
						zone.danger_radius, float(had[1]) / zone.danger_radius, t, 0.4, RED)
				n += 1
				continue
		var yaw := atan2(zone.arc_dir.x, zone.arc_dir.z) if zone.arc_half > 0.0 else 0.0
		_write(_warnings.mm, n, Kind.TELEGRAPH, Vector3(zone.danger_center.x, 0.14, zone.danger_center.z), yaw,
				zone.danger_radius, zone.arc_half, t, fposmod(float(id % 997) * 0.137, 1.0), RED)
		n += 1
	_seen = now
	_warnings.n = n
	_warnings.mm.visible_instance_count = n


## Half the width of a charge or lunge lane (they warn as a bounding circle).
func _lane_half(zone: DangerZone) -> float:
	if not (str(zone.name).contains("Lane") or str(zone.name).contains("Lunge")):
		return 0.0
	var half := 0.0
	for part: MeshInstance3D in zone.find_children("*", "MeshInstance3D", true, false):
		var box := zone.global_transform.affine_inverse() * (part.global_transform * part.get_aabb())
		half = maxf(half, maxf(absf(box.position.x), absf(box.end.x)))
	return clampf(half, 0.3, zone.danger_radius)


func _write(mm: MultiMesh, i: int, kind: int, at: Vector3, yaw: float, radius: float, half: float, t: float, seed: float, ink: Color) -> void:
	var wide := radius * 2.0 * MARGIN
	var b := Basis(Vector3.UP, yaw)
	mm.set_instance_transform(i, Transform3D(Basis(b.x * wide, b.y, b.z * wide), at))
	mm.set_instance_color(i, Color(ink.r, ink.g, ink.b, half / PI))
	mm.set_instance_custom_data(i, Color(kind, t, seed, radius))


func _move(s: Sheet, from: int, to: int) -> void:
	s.kind[to] = s.kind[from]
	s.at[to] = s.at[from]
	s.yaw[to] = s.yaw[from]
	s.radius[to] = s.radius[from]
	s.half[to] = s.half[from]
	s.age[to] = s.age[from]
	s.life[to] = s.life[from]
	s.seed[to] = s.seed[from]
	s.ink[to] = s.ink[from]


func _oldest(s: Sheet) -> int:
	var best := 0
	var most := -1.0
	for i in s.n:
		var f := s.age[i] / s.life[i]
		if f > most:
			most = f
			best = i
	return best
