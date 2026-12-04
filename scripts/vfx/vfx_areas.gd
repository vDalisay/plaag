## Printed area marks (docs/dev/vfx_contract.md, "Draw layers"): waves, clouds,
## bursts, telegraphs, swipes and bite marks, cut as woodcut rings by
## shaders/vfx_area.gdshader on flat quads drawn after the page pass, so no
## crowd, heap or roof ever hides one. Three MultiMeshes, one per layer (marks,
## cuts, telegraphs), each with a hard cap; the oldest mark is recycled. Poses
## step at 12 fps. Marks show the true radius of what they stand for.
##
## add() prints a mark once; renew() keeps one going while it is asked for;
## hold() shows a standing mark for this frame only (the Surge ring).
##
## Late in a Round hundreds are asked for at once. A mark over a fresh one of its
## kind joins it, one that overlaps another is only a thin outline, and so is
## every new one while the solid ink in view is over THIN_FROM of the screen; over
## MOST the marks already there are thinned too. Telegraphs
## are read from the group "danger_zones" every frame: an attack that warns the
## Colony shows here without doing anything.
extends RefCounted

const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const SHADER := preload("res://shaders/vfx_area.gdshader")

enum Kind { WAVE, CLOUD, RUPTURE, CRATER, TOLL, TICKS, TELEGRAPH, SURGE, SEEP, SWIPE, BITE, STAR, CROSSES, LANE, SPLASH, FISSURE, ENEMY_RIM, SPILL, GNASH, YARD }

const CAP_MARKS := 72
const CAP_CUTS := 48
const CAP_TELEGRAPHS := 56
const MARGIN := 1.4
## Shares of the screen in solid ink (estimated, _solid_ink).
const THIN_FROM := 0.07
const MOST := 0.11
## What joins a fresh one of its kind.
const JOINS := [Kind.WAVE, Kind.CLOUD, Kind.RUPTURE, Kind.CRATER, Kind.TOLL, Kind.TICKS, Kind.SEEP, Kind.STAR, Kind.CROSSES, Kind.FISSURE]
const LASTS := [Kind.CLOUD, Kind.SEEP]
const THIN := 100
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
	var thin := PackedByteArray()
	# Slot order can change on expiry or culling. Cache what was actually submitted at each index.
	var transforms: Array[Transform3D] = []
	var colours := PackedColorArray()
	var custom := PackedColorArray()
	var submitted := 0


var full := true
var _marks: Sheet
var _cuts: Sheet
var _warnings: Sheet
## Danger zone -> [its whole time, its half width when it is a lane].
var _seen := {}
var _held: Array[Array] = []
## The ground in view, and the solid ink on it (m2).
var _view := Rect2()
var _warning_scale := 1.0
var _spent := 0.0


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
	s.thin.resize(cap)
	s.transforms.resize(cap)
	s.colours.resize(cap)
	s.custom.resize(cap)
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
## `half` (rad) shape an arc. True when it is printed in full (so the caller may
## throw up its particles), false when it joined another, is a thin outline or is
## out of view. `always` is for what must be seen: it is never thinned.
func add(kind: Kind, pos: Vector3, radius: float, life: float, ink := RED, dir := Vector3.ZERO, half := 0.0, always := false) -> bool:
	var s := _cuts if kind == Kind.SWIPE or kind == Kind.BITE or kind == Kind.STAR or kind == Kind.SPLASH else _marks
	if radius <= 0.0 or life <= 0.0:
		return false
	var solid := _solid_ink(kind, radius, half)
	var thin := false
	var over := 0
	if not always:
		if _view.has_area() and not _view.grow(radius).has_point(Vector2(pos.x, pos.z)):
			return false
		if kind in JOINS:
			for i in s.n:
				if s.kind[i] != kind:
					continue
				var apart := Vector2(s.at[i].x - pos.x, s.at[i].z - pos.z).length()
				var other := s.radius[i]
				if apart < 0.45 * maxf(radius, other) and (kind in LASTS or s.age[i] < 0.35 * s.life[i]):
					s.radius[i] = maxf(other, minf(apart + radius, other * 1.2 + 0.1) if radius <= other * 1.5 else radius)
					if kind in LASTS:
						s.life[i] = maxf(s.life[i], s.age[i] + life)
					return false
				over += int(apart < 0.6 * (radius + other))
			if over >= 2:
				return false
			thin = over > 0
		thin = thin or _spent + solid > THIN_FROM * _view.get_area() and _view.has_area()
	_spent += solid * (0.2 if thin else 1.0)
	var i := s.n
	if s.n < s.limit:
		s.n += 1
	else:
		i = EffectSlots.oldest(s.age, s.life, s.n)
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
	s.thin[i] = 2 if always else int(thin)
	return not thin


## Keeps a mark of `kind` near `pos` going: it is only printed again when there
## is none (a cloud that is played every second is one cloud).
func renew(kind: Kind, pos: Vector3, radius: float, life: float, ink := RED) -> bool:
	return add(kind, pos, radius, life, ink)


## About how many m2 of solid red and black a mark prints.
func _solid_ink(kind: int, r: float, half: float) -> float:
	match kind:
		Kind.WAVE: return 5.0 * r * clampf(0.075 * r, 0.30, 0.72)
		Kind.CLOUD: return 0.15 * r * r
		Kind.RUPTURE: return 0.8 + 1.1 * r
		Kind.CRATER: return 0.30 * r * r
		Kind.TOLL: return 2.2 * r
		Kind.SEEP: return 0.35 * r * r
		Kind.SWIPE: return 0.18 * half * r * r
		Kind.BITE: return 0.6 * r * r
		Kind.STAR: return 0.30 * r * r
		Kind.SPLASH: return 0.35 * r * r
	return 0.2 * r * r


## A standing mark for this frame only. A YARD: `along` is how much of it is done
## (under 0 it was lost), `style` the fence it stands in.
func hold(kind: Kind, pos: Vector3, radius: float, ink := RED, along := 0.5, style := 0) -> void:
	_held.append([kind, pos, radius, ink, along, style * PI / 8.0])


func update(dt: float, tree: SceneTree, near: Vector3) -> void:
	_look(tree)
	_spent = 0.0
	_run(_marks, dt)
	_run(_cuts, dt)
	_telegraphs(tree, near)
	_held.clear()


## The ground the camera sees.
func _look(tree: SceneTree) -> void:
	var cam := tree.root.get_viewport().get_camera_3d()
	if cam == null or cam.projection != Camera3D.PROJECTION_ORTHOGONAL or absf(cam.global_basis.z.y) < 0.1:
		_view = Rect2()
		return
	_warning_scale = cam.size / 24.85 if Run.mode == "endless" else 1.0
	var eye := cam.global_position - cam.global_basis.z * (cam.global_position.y / cam.global_basis.z.y)
	var pane := Vector2(tree.root.get_viewport().get_visible_rect().size)
	var across := Vector2(cam.size * pane.x / maxf(1.0, pane.y), cam.size / absf(cam.global_basis.z.y))
	_view = Rect2(Vector2(eye.x, eye.z) - across * 0.5, across)


func _run(s: Sheet, dt: float) -> void:
	var shown := 0
	var i := 0
	while i < s.n:
		s.age[i] += dt
		if s.age[i] >= s.life[i]:
			s.n -= 1
			if i < s.n:
				_move(s, s.n, i)
			continue
		var t := floorf(s.age[i] * FPS + 0.5) / FPS / s.life[i]
		var visible_mark := _view.grow(s.radius[i] * MARGIN).has_point(Vector2(s.at[i].x, s.at[i].z))
		if EnemyInk.on and _view.has_area() and not visible_mark:
			i += 1
			continue
		if _view.has_area() and _view.grow(s.radius[i] * 0.5).has_point(Vector2(s.at[i].x, s.at[i].z)):
			var solid := _solid_ink(s.kind[i], s.radius[i], s.half[i])
			if s.thin[i] == 0 and _spent + solid > MOST * _view.get_area():
				s.thin[i] = 1
			_spent += solid * (0.2 if s.thin[i] == 1 else 1.0)
		_write(s, shown, s.kind[i] + (THIN if s.thin[i] == 1 else 0), s.at[i], s.yaw[i], s.radius[i], s.half[i], clampf(t, 0.0, 1.0), s.seed[i], s.ink[i])
		shown += 1
		i += 1
	if s == _marks:
		if not _held.is_empty() and EnemyInk.on:
			shown = mini(shown, maxi(0, s.cap - _held.size()))
		for h in _held:
			if shown < s.cap:
				_write(s, shown, h[0], Vector3(h[1].x, 0.12, h[1].z), 0.0, h[2], h[5], h[4], 0.3, h[3])
				shown += 1
	s.mm.visible_instance_count = shown


func _telegraphs(tree: SceneTree, near: Vector3) -> void:
	var ink := EnemyInk.mark_or(RED)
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
				_write(_warnings, n, Kind.LANE, Vector3(zone.danger_center.x, 0.14, zone.danger_center.z), atan2(ahead.x, ahead.z),
						zone.danger_radius, float(had[1]) / zone.danger_radius, t, 0.4, ink)
				n += 1
				continue
		var yaw := atan2(zone.arc_dir.x, zone.arc_dir.z) if zone.arc_half > 0.0 else 0.0
		var kind := Kind.ENEMY_RIM if EnemyInk.on and zone.has_meta(&"enemy_rim") else Kind.TELEGRAPH
		_write(_warnings, n, kind, Vector3(zone.danger_center.x, 0.14, zone.danger_center.z), yaw,
				zone.danger_radius, zone.arc_half, t, fposmod(float(id % 997) * 0.137, 1.0), ink)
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


func _write(sheet: Sheet, i: int, kind: int, at: Vector3, yaw: float, radius: float, half: float, t: float, seed: float, ink: Color) -> void:
	var wide := radius * 2.0 * MARGIN
	var b := Basis(Vector3.UP, yaw)
	var xf := Transform3D(Basis(b.x * wide, b.y, b.z * wide), at)
	var colour := Color(ink.r, ink.g, ink.b, half / PI)
	var first := i >= sheet.submitted
	if first or xf != sheet.transforms[i]:
		sheet.mm.set_instance_transform(i, xf)
		sheet.transforms[i] = xf
	if first or colour != sheet.colours[i]:
		sheet.mm.set_instance_color(i, colour)
		sheet.colours[i] = colour
	# The quad sets the actual danger boundary. The print density sets the
	# stroke width in it. Keep the existing cuts legible as the view rises.
	var print_radius := radius / _warning_scale if sheet == _warnings else radius
	# Endless cuts its blood anew (spill, gnash in the shader).
	if Run.mode == "endless" and (kind % THIN == Kind.SPLASH or kind % THIN == Kind.BITE):
		kind += 3 if kind % THIN == Kind.SPLASH else 8
	var pose := Color(kind, t, seed, print_radius)
	if first or pose != sheet.custom[i]:
		sheet.mm.set_instance_custom_data(i, pose)
		sheet.custom[i] = pose
	sheet.submitted = maxi(sheet.submitted, i + 1)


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
	s.thin[to] = s.thin[from]
