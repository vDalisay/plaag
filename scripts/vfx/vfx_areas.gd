## Printed area marks (docs/dev/vfx_contract.md, "Draw layers"): waves, clouds,
## bursts, telegraphs, swipes and bite marks, cut as woodcut rings by
## shaders/vfx_area.gdshader on flat quads drawn after the page pass, so no
## crowd, heap or roof ever hides one. Three MultiMeshes, one per layer (marks,
## cuts, telegraphs), each with a hard cap; the oldest mark is recycled. Poses
## step at 12 fps. Marks show the true radius of what they stand for.
##
## add() prints a mark once; renew() keeps one going while it is asked for;
## hold() shows a mark for one frame, hold_surge() for one physics tick.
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

enum Kind { WAVE, CLOUD, RUPTURE, CRATER, TOLL, TICKS, TELEGRAPH, SURGE, SEEP, SWIPE, BITE, STAR, CROSSES, LANE, SPLASH, FISSURE, ENEMY_RIM, SPILL, GNASH, YARD, MAUL, CLEAVE, FANGS, EMBERS, FURROW, PIT, GOUGE, TEETH, HELLFIRE }

const CAP_MARKS := 72
const CAP_CUTS := 48
const CAP_TELEGRAPHS := 56
## Shares of the screen in solid ink (estimated, _solid_ink).
const THIN_FROM := 0.07
const MOST := 0.11
## What joins a fresh one of its kind.
const JOINS := [Kind.WAVE, Kind.CLOUD, Kind.RUPTURE, Kind.CRATER, Kind.TOLL, Kind.TICKS, Kind.SEEP, Kind.STAR, Kind.CROSSES, Kind.FISSURE]
const LASTS := [Kind.CLOUD, Kind.SEEP]
const FPS := 12.0
## A lasting zone (a set trap, a fire) only shows while the Colony is near it.
const LASTING_REACH := 9.0

const RED := Color(0.60, 0.16, 0.12)
const BONE := Color(0.93, 0.87, 0.74)
const SAGE := Color(0.50, 0.62, 0.38)


var full := true
var _marks: AreaSheet        # native/src/area_sheet.h
var _cuts: AreaSheet
var _warnings: AreaSheet
## Danger zone -> [its whole time, its half width when it is a lane].
var _seen := {}
var _held: Array[Array] = []
## The ground in view, and the solid ink on it (m2).
var _view := Rect2()
var _warning_scale := 1.0
var _spent := 0.0
# A corridor in front of the runner and the closest active warning footprints.
# The same world coordinates are used for airborne flecks and printed hatching.
var _inks: Array[ShaderMaterial] = []
var _refuge := PackedVector3Array()
var _recent := {}
var friendly := false
var _clock := 0.0
var _focus := Vector2.ZERO
var _ahead := Vector2.ZERO

func _read_street(near: Vector3, tree: SceneTree, dt: float) -> void:
	_clock += dt
	_focus = Vector2(near.x, near.z)
	var lead := tree.get_first_node_in_group("lead_rat") as CharacterBody3D
	_ahead = Vector2(lead.velocity.x, lead.velocity.z).limit_length(10.0) * 0.8 if lead else Vector2.ZERO
	for cell in _recent.keys():
		if _clock - float(_recent[cell]) > 0.24:
			_recent.erase(cell)
	_refuge.clear()
	var regions := PackedFloat32Array()
	for node in tree.get_nodes_in_group(DangerZone.GROUP):
		var zone := node as DangerZone
		if not zone or zone.danger_radius <= 0.0:
			continue
		var point := Vector2(zone.danger_center.x, zone.danger_center.z)
		var radius := zone.danger_radius + 1.15
		if _view.has_area() and not _view.grow(radius).has_point(point):
			continue
		var rank := point.distance_to(_focus) - radius
		var i := 0
		while i < regions.size() and rank > regions[i]:
			i += 1
		if i >= 8:
			continue
		regions.insert(i, rank)
		_refuge.insert(i, Vector3(point.x, point.y, radius))
		if regions.size() > 8:
			regions.resize(8)
	var count := regions.size()
	# Objectives can use a spare slot but never displace a hostile warning.
	if count < 8:
		var quest := tree.get_first_node_in_group(&"quest_focus")
		if quest:
			var pin: Vector3 = quest.focus_point()
			if pin.is_finite():
				_refuge.append(Vector3(pin.x, pin.z, 4.0))
				count += 1
	_refuge.resize(8)
	for mat in _inks:
		mat.set_shader_parameter("flight", Vector4(_focus.x, _focus.y, _ahead.x, _ahead.y))
		mat.set_shader_parameter("warning_count", count)
		mat.set_shader_parameter("warning_ground", _refuge)
		mat.set_shader_parameter("protect", lead != null)
	_refuge.resize(count)


func repeat_at(pos: Vector3) -> bool:
	var point := Vector2(pos.x, pos.z)
	var cell := Vector2i((point / 3.5).floor())
	var repeated := _recent.has(cell)
	_recent[cell] = _clock
	if not repeated:
		return false
	var offset := point - _focus
	var k := clampf(offset.dot(_ahead) / maxf(0.01, _ahead.length_squared()), 0.0, 1.0)
	if (offset - _ahead * k).length_squared() < 12.25:
		return true
	for area in _refuge:
		if point.distance_squared_to(Vector2(area.x, area.y)) < area.z * area.z:
			return true
	return false


func _init(parent: Node3D) -> void:
	_marks = _sheet(parent, "Marks", CAP_MARKS, Layers.MARK)
	_cuts = _sheet(parent, "Cuts", CAP_CUTS, Layers.CUT)
	_warnings = _sheet(parent, "Telegraphs", CAP_TELEGRAPHS, Layers.TELEGRAPH)


func _sheet(parent: Node3D, title: String, cap: int, priority: int) -> AreaSheet:
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = cap
	mm.visible_instance_count = 0
	var s := AreaSheet.new()
	s.setup(mm)
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	if title != "Telegraphs":
		_inks.append(mat)
	mat.render_priority = priority
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Areas_%s" % title
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.custom_aabb = AABB(Vector3(-100000, -5, -100000), Vector3(200000, 10, 200000))
	mm.custom_aabb = mmi.custom_aabb
	mmi.ignore_occlusion_culling = true
	parent.add_child(mmi)
	return s


func set_full(is_full: bool) -> void:
	full = is_full
	for s: AreaSheet in [_marks, _cuts]:
		s.set_limit(s.cap if full else maxi(1, s.cap / 2))


func count() -> int:
	return _marks.n + _cuts.n + _warnings.shown


## Prints a mark of `kind` with its true `radius` for `life` s. `dir` and
## `half` (rad) shape an arc. True when it is printed in full (so the caller may
## throw up its particles), false when it joined another, is a thin outline or is
## out of view. `always` is for what must be seen: it is never thinned.
func add(kind: Kind, pos: Vector3, radius: float, life: float, ink := RED, dir := Vector3.ZERO, half := 0.0, always := false) -> bool:
	var s := _cuts if kind == Kind.SWIPE or kind == Kind.BITE or kind == Kind.STAR or kind == Kind.SPLASH or kind == Kind.MAUL or kind == Kind.CLEAVE or kind == Kind.FANGS or kind == Kind.TEETH else _marks
	if radius <= 0.0 or life <= 0.0:
		return false
	var solid := AreaSheet.solid_ink(kind, radius, half)
	var thin := false
	var over := 0
	if not always:
		if _view.has_area() and not _view.grow(radius).has_point(Vector2(pos.x, pos.z)):
			return false
		if kind in JOINS:
			over = s.join(kind, pos, radius, life, kind in LASTS)
			if over < 0 or over >= 2:
				return false
			thin = over > 0
		thin = thin or _spent + solid > THIN_FROM * _view.get_area() and _view.has_area()
	_spent += solid * (0.2 if thin else 1.0)
	# Half a pose in, so the first one already shows something.
	s.print(kind, Vector3(pos.x, 0.12, pos.z), atan2(dir.x, dir.z) if dir.length_squared() > 1e-6 else 0.0, radius, half,
			0.5 / FPS, life, randf() + (2.0 if friendly else 0.0), ink, 2 if always else int(thin))
	return not thin


## Keeps a mark of `kind` near `pos` going: it is only printed again when there
## is none (a cloud that is played every second is one cloud).
func renew(kind: Kind, pos: Vector3, radius: float, life: float, ink := RED) -> bool:
	return add(kind, pos, radius, life, ink)


## A standing mark for this frame only. A YARD: `along` is how much of it is done
## (under 0 it was lost), `style` the fence it stands in. A `warning` keeps its
## strokes as legible as a telegraph's while the view rises.
func hold(kind: Kind, pos: Vector3, radius: float, ink := RED, along := 0.5, style := 0, warning := false) -> void:
	_held.append([kind, pos, radius, ink, along, style * PI / 8.0, radius / _warning_scale if warning else radius])


# The Lead Rat renews this in physics. Keep it on every rendered frame
# between ticks, even when the display runs faster than the simulation.
var _surge_tick := -1
var _surge_at := Vector3.ZERO
var _surge_reach := 0.0
var _surge_open := 0.0
var _last_pop := -INF


func hold_surge(at: Vector3, reach: float, opening: float) -> void:
	_surge_tick = Engine.get_physics_frames()
	_surge_at = at
	_surge_reach = reach
	_surge_open = opening


func surge_hit(at: Vector3) -> void:
	if _clock - _last_pop < 0.12 or _surge_tick < Engine.get_physics_frames() - 1:
		return
	var dx := at.x - _surge_at.x
	var dz := at.z - _surge_at.z
	if dx * dx + dz * dz <= _surge_reach * _surge_reach:
		_last_pop = _clock


func update(dt: float, tree: SceneTree, near: Vector3) -> void:
	_look(tree)
	_read_street(near, tree, dt)
	for s: AreaSheet in [_marks, _cuts, _warnings]:
		s.set_endless(true)
	var surge := _surge_tick == Engine.get_physics_frames()
	_spent = _marks.run(dt, _view, 0.0, MOST, EnemyInk.on, _held.size() + int(surge))
	if surge:
		var kick := 1.08 if _clock - dt - _last_pop < 1.0 / FPS else 1.0
		var radius := _surge_reach * _surge_open * kick
		_marks.put(Kind.SURGE, Vector3(_surge_at.x, 0.12, _surge_at.z), 0.0, radius, 0.0, 0.5, 0.3, RED, radius)
	for h in _held:
		_marks.put(h[0], Vector3(h[1].x, 0.12, h[1].z), 0.0, h[2], h[5], h[4], 0.3, h[3], h[6])
	_marks.flush()
	_spent = _cuts.run(dt, _view, _spent, MOST, EnemyInk.on, 0)
	_cuts.flush()
	_telegraphs(tree, near)
	_held.clear()


## The ground the camera sees.
func _look(tree: SceneTree) -> void:
	var cam := tree.root.get_viewport().get_camera_3d()
	if cam == null or cam.projection != Camera3D.PROJECTION_ORTHOGONAL or absf(cam.global_basis.z.y) < 0.1:
		_view = Rect2()
		return
	_warning_scale = cam.size / 24.85
	var eye := cam.global_position - cam.global_basis.z * (cam.global_position.y / cam.global_basis.z.y)
	var pane := Vector2(tree.root.get_viewport().get_visible_rect().size)
	var across := Vector2(cam.size * pane.x / maxf(1.0, pane.y), cam.size / absf(cam.global_basis.z.y))
	_view = Rect2(Vector2(eye.x, eye.z) - across * 0.5, across)


func _telegraphs(tree: SceneTree, near: Vector3) -> void:
	var ink := EnemyInk.mark_or(RED)
	_warnings.begin()
	var now := {}
	var priority: Array[DangerZone] = []
	var ordinary: Array[DangerZone] = []
	var zones := tree.get_nodes_in_group(DangerZone.GROUP)
	zones.append_array(tree.get_nodes_in_group(DangerZone.PRINT_ONLY))
	for z in zones:
		var zone := z as DangerZone
		if zone == null or zone.get_meta(&"own_mark", false):
			continue
		if zone.has_meta(&"priority_telegraph"):
			priority.append(zone)
		else:
			ordinary.append(zone)
	var ordered: Array[DangerZone] = priority
	ordered.append_array(ordinary)
	for zone: DangerZone in ordered:
		if _warnings.shown >= _warnings.cap:
			break
		var id := zone.get_instance_id()
		var left := zone.danger_time_left
		var t := -1.0
		var lane_half := zone.lane_half_width
		if zone.is_in_group(DangerZone.PRINT_ONLY):
			# The owner already has an exact wind-up fraction, even for a moving pyre.
			t = 1.0 - left
		elif left < 0.0:
			if not zone.has_meta(&"priority_telegraph") and Vector2(zone.danger_center.x - near.x, zone.danger_center.z - near.z).length() > LASTING_REACH:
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
			lane_half = float(had[1])
		if lane_half > 0.0:
			var ahead := zone.global_basis.z
			# A seed over one barbs its sides (the Executioner's run, vfx_area.gdshader lane()),
			# one under nought prints it as a stave (the Piper's squares), one of a half to
			# one as the run of a blade (the Knight's thrusts, spear()).
			var barbed := 1.2 if zone.has_meta(&"barbed") else (-0.6 if zone.has_meta(&"stave") else (0.8 if zone.has_meta(&"spear") else 0.4))
			_warnings.put(Kind.LANE, Vector3(zone.danger_center.x, 0.14, zone.danger_center.z), atan2(ahead.x, ahead.z),
					zone.danger_radius, lane_half / zone.danger_radius, t, barbed, ink, zone.danger_radius / _warning_scale)
			continue
		var yaw := atan2(zone.arc_dir.x, zone.arc_dir.z) if zone.arc_half > 0.0 else 0.0
		var kind := Kind.ENEMY_RIM if EnemyInk.on and zone.has_meta(&"enemy_rim") else Kind.TELEGRAPH
		_warnings.put(kind, Vector3(zone.danger_center.x, 0.14, zone.danger_center.z), yaw,
				zone.danger_radius, zone.arc_half, t, fposmod(float(id % 997) * 0.137, 1.0), ink, zone.danger_radius / _warning_scale)
	_seen = now
	# The quad sets the actual danger boundary. The print density sets the
	# stroke width in it. Keep the existing cuts legible as the view rises.
	_warnings.flush()


## Half the width of a charge or lunge lane (they warn as a bounding circle).
func _lane_half(zone: DangerZone) -> float:
	if zone.lane_half_width > 0.0:
		return zone.lane_half_width
	if not (str(zone.name).contains("Lane") or str(zone.name).contains("Lunge")):
		return 0.0
	var half := 0.0
	for part: MeshInstance3D in zone.find_children("*", "MeshInstance3D", true, false):
		var box := zone.global_transform.affine_inverse() * (part.global_transform * part.get_aabb())
		half = maxf(half, maxf(absf(box.position.x), absf(box.end.x)))
	return clampf(half, 0.3, zone.danger_radius)
