## One house of the District: its collision body (layer 1), the door the
## townsfolk and rats use, and who lives and who is inside right now.
## The District builds the visual with Props.house() and passes the same
## numbers to setup(), which works out the door point and the roof planes.
## When every resident is dead the house is a dead house: an ink X is drawn
## across its roof and a red plague cross is painted on its door, as plague
## houses were marked (both under the visual root, so they squash with the
## cutaway), and a short red miasma puff rises off the roof.
## A Bite inside (show_bite) shakes plaster dust off the eaves (pooled Vfx)
## and shivers the house.
class_name House
extends StaticBody3D

signal occupants_changed
signal house_died                            # every resident is dead (fires once)

const Props := preload("res://scripts/town_props.gd")
const Door := preload("res://scripts/game/house_door.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
## The plague cross: centre height on the door, half width / half height of
## its arms, stroke width.
const CROSS_Y := 1.05
const CROSS_HALF := Vector2(0.36, 0.5)
const CROSS_W := 0.13
## At most one plaster fall per house this often (many rats Bite inside).
const PLASTER_GAP := 0.22
## How far in front of the facade (past the collider) the door point sits.
const DOOR_OUT := 0.55

var door_position: Vector3                   # world point just outside the door, on the ground
var door_normal: Vector3                     # points out of the house
var residents: Array[Node3D] = []            # townsfolk whose home is this house (set at spawn)
var occupants: Array[Node3D] = []            # townsfolk currently inside
## The visual root built by Props.house() (squashed by the cutaway).
var visual: Node3D
## Build order in its street's layout (0..n-1), the same every time a layout
## seed is built.
var index: int

## It lies flat: a floor and some timbers that everybody walks over (Endless).
var fallen := false

var _dead := false
var _props: Props
## Roof in the visual's local frame: eave line centre, length, depth, rise.
var _roof_base := Vector3.ZERO
var _roof_length := 0.0
var _roof_depth := 0.0
var _roof_rise := 0.0
var _shiver_age := PLASTER_GAP
var _door: Door                              # built when somebody first uses it
var _door_local := Vector3.ZERO              # door face centre at the ground, visual-local


func _ready() -> void:
	add_to_group("houses")
	set_process(false)


## Same numbers as passed to Props.house(): the door is in bay `door_bay` of
## `n_bays` across the facade (local +Z, at depth / 2); the collider reaches
## `front` (facade plus jetty and margin), so the door point sits DOOR_OUT past it.
func setup(root: Node3D, length: float, depth: float, top: float, jetty: float,
		pitch_deg: float, door_bay: int, n_bays: int, front: float, props: Props) -> void:
	visual = root
	_props = props
	var bw := length / n_bays
	var door_x := -length * 0.5 + (door_bay + 0.5) * bw
	var xf := root.global_transform
	_door_local = Vector3(door_x, 0.0, depth * 0.5)
	door_position = xf * Vector3(door_x, 0.0, front + DOOR_OUT)
	door_position.y = 0.0
	door_normal = (xf.basis * Vector3(0, 0, 1)).normalized()
	door_normal.y = 0.0
	door_normal = door_normal.normalized()
	_roof_length = length + 0.7
	_roof_depth = depth + jetty + 0.7
	_roof_base = Vector3(0, top, jetty * 0.5)
	_roof_rise = _roof_depth * 0.5 * tan(deg_to_rad(pitch_deg))


# ---------------------------------------------------------------------- people
## Registers a townsperson whose home this is; watches it for death.
func add_resident(person: Node3D) -> void:
	if residents.has(person):
		return
	residents.append(person)
	var inf := person.get_node_or_null("Infection") as InfectionComponent
	if inf and not inf.died.is_connected(_check_dead):
		inf.died.connect(_check_dead)


## Called by Townsperson.go_inside (and start_indoors).
func enter(person: Node3D) -> void:
	if occupants.has(person):
		return
	occupants.append(person)
	occupants_changed.emit()


## Called by Townsperson.come_outside.
func leave(person: Node3D) -> void:
	if not occupants.has(person):
		return
	occupants.erase(person)
	occupants_changed.emit()


## Occupants that are still alive (infected or not).
func living_occupants() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for p in occupants:
		if not is_instance_valid(p):
			continue
		var inf := p.get_node_or_null("Infection") as InfectionComponent
		if inf and not inf.is_dead():
			out.append(p)
	return out


func living_occupant_count() -> int:
	var n := 0
	for p in occupants:
		if not is_instance_valid(p):
			continue
		if p is Townsperson:
			if not p._dead:
				n += 1
		else:
			var inf := p.get_node_or_null("Infection") as InfectionComponent
			if inf and not inf.is_dead():
				n += 1
	return n


## Living occupants not yet infected.
func healthy_occupants() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for p in living_occupants():
		var inf := p.get_node("Infection") as InfectionComponent
		if not inf.is_infected():
			out.append(p)
	return out


# ---------------------------------------------------------------------- the door
## Just inside the door, behind the front of the house.
func inside_position() -> Vector3:
	return _front_point(-0.75)


func _front_point(out: float) -> Vector3:
	if visual == null:
		return door_position + door_normal * (out - DOOR_OUT)
	var p := visual.global_transform * Vector3(_door_local.x, 0.0, _door_local.z + out)
	return Vector3(p.x, 0.0, p.z)


## Swings the door open for `hold` seconds.
func open_door(hold := 0.8) -> void:
	if _door_node():
		_door.open(hold)


func shut_door(slam := false) -> void:
	if _door == null:
		return
	if not slam:
		_door.shut()
		return
	_door.slam()
	if door_normal.z > -0.2:
		Vfx.play(get_tree(), &"door_dust", _front_point(0.1), door_normal)


## Planks across it: nobody else gets in for `time` seconds.
func bar_door(time: float) -> void:
	if _door_node():
		_door.bar(time)


func rattle_door() -> void:
	if _door_node():
		_door.rattle()


func is_barred() -> bool:
	return _door != null and _door.barred()


func _door_node() -> bool:
	if visual == null:
		return false
	if _door == null:
		_door = Door.new()
		_door.name = "WorkingDoor"
		_door.position = _door_local + Vector3(0, 0, 0.08)
		visual.add_child(_door)
	return true


func is_dead_house() -> bool:
	return _dead or fallen


## For good: nothing is stopped by it, nobody lives in it or looks for its door.
## Whoever was on the way in goes somewhere else.
func come_down() -> void:
	if fallen:
		return
	fallen = true
	remove_from_group("houses")
	set_deferred("collision_layer", 0)
	for p in residents:
		if is_instance_valid(p) and p.get("home") == self:
			p.set("home", null)
	for node: Node in get_tree().get_nodes_in_group("townsfolk"):
		var p := node as Townsperson
		if p != null and p._going == self:
			p._cancel_going()


## A blow against it that leaves it standing: it lurches, plaster falls, the door flies open.
func shudder(hard := 1.0) -> void:
	if visual == null or fallen:
		return
	open_door(0.7)
	for side: float in [-0.3, 0.3]:
		var eave := _roof_base + Vector3(side * _roof_length, -0.1, _roof_depth * 0.5)
		Vfx.play(get_tree(), &"plaster", visual.global_transform * eave, door_normal)
	var tw := visual.create_tween()
	for lean: float in [0.05, -0.035, 0.02, -0.01, 0.0]:
		tw.tween_callback(func() -> void: visual.rotation.z = lean * hard)
		tw.tween_interval(1.0 / 12.0)

func _check_dead() -> void:
	if _dead or residents.is_empty():
		return
	for p in residents:
		if not is_instance_valid(p):
			continue
		var inf := p.get_node_or_null("Infection") as InfectionComponent
		if inf and not inf.is_dead():
			return
	_dead = true
	# A town blow has already claimed this house. The collapse queue
	# handles its shell, and a roof about to fall needs no plague marks.
	if get_meta(&"fell_by", &"") != &"town":
		_draw_roof_x()
		_paint_cross()
		if visual != null:
			_settle_house()
	house_died.emit()


## The kit is batched per material. Settle the visual foundation at one end,
## leaving the door point, collision body and cutaway scale in their own frames.
func _settle_house() -> void:
	var side := 1.0 if index % 2 == 0 else -1.0
	var tilt := 0.095 * side
	var sink := _roof_length * 0.048
	# Keep the settlement below the cutaway pivot, so its vertical drop is
	# compressed with the walls when the camera needs to see through the roof.
	var parts := visual.get_children()
	var shell := Node3D.new()
	shell.name = "FallenShell"
	visual.add_child(shell)
	for part in parts:
		if part is Node3D:
			part.reparent(shell, false)
	var tw := shell.create_tween()
	tw.tween_property(shell, "rotation:z", tilt, 0.23).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(shell, "position:y", -sink, 0.23).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(_fall_dust.bind(side))
	tw.tween_property(shell, "rotation:z", tilt * 0.84, 0.13).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _fall_dust(side: float) -> void:
	var eave := _roof_base + Vector3(-side * _roof_length * 0.36, 0, _roof_depth * 0.47)
	Vfx.play(get_tree(), &"plaster", visual.to_global(eave), door_normal)
	var foot := visual.to_global(Vector3(eave.x, 0, eave.z))
	Vfx.play(get_tree(), &"door_dust", foot, door_normal)
	Vfx.play(get_tree(), &"house_miasma", visual.to_global(_roof_base + Vector3.UP * _roof_rise))
	var lead := get_tree().get_first_node_in_group("lead_rat") as Node3D
	if lead != null and lead.global_position.distance_squared_to(door_position) < 100.0:
		GameFeel.punch_camera(get_tree(), door_normal, 0.18)


# ---------------------------------------------------------------------- feedback
## A Bite landed inside: plaster dust falls from the front eaves and the
## house shivers.
func show_bite() -> void:
	if visual == null or _props == null or _dead or _shiver_age < PLASTER_GAP:
		return
	_shiver_age = 0.0
	set_process(true)
	var eave := _roof_base + Vector3(randf_range(-0.4, 0.4) * _roof_length, -0.1, _roof_depth * 0.5)
	Vfx.play(get_tree(), &"plaster", visual.global_transform * eave, door_normal)


func _process(delta: float) -> void:
	_shiver_age += delta
	var t := minf(1.0, _shiver_age / PLASTER_GAP)
	visual.scale.x = 1.0 + 0.018 * sin(t * TAU) * (1.0 - t)
	if t >= 1.0:
		set_process(false)


## Two hand-drawn ink strokes corner to corner across each roof slope, each
## built from a few jittered, tapering segments that appear one after another.
func _draw_roof_x() -> void:
	if visual == null or _props == null:
		return
	var x_root := Node3D.new()
	x_root.name = "DeadX"
	visual.add_child(x_root)
	var half := _roof_depth * 0.5
	var rh := _roof_rise
	var slope_len := sqrt(half * half + rh * rh)
	var a := _roof_length * 0.5 - 0.35
	var segments: Array[MeshInstance3D] = []
	for s: float in [1.0, -1.0]:
		var nrm := Vector3(0, half, s * rh) / slope_len
		var ridge := _roof_base + Vector3(0, rh, 0) + nrm * 0.14
		var eave := _roof_base + Vector3(0, 0, s * half) + nrm * 0.14
		# Keep the stroke ends a little in from the ridge and the eave.
		var top := ridge.lerp(eave, 0.1)
		var bottom := ridge.lerp(eave, 0.9)
		for d: float in [1.0, -1.0]:
			_stroke(x_root, top + Vector3(-a * d, 0, 0), bottom + Vector3(a * d, 0, 0), nrm, segments)
	for m in segments:
		m.visible = false
	var tw := x_root.create_tween()
	for m in segments:
		tw.tween_callback(m.show)
		tw.tween_interval(0.04)


## The red plague cross painted on the door: two brush strokes, a little
## crooked, painted one after the other.
func _paint_cross() -> void:
	if visual == null or _props == null:
		return
	var root := Node3D.new()
	root.name = "PlagueCross"
	visual.add_child(root)
	var c := _door_local + Vector3(randf_range(-0.04, 0.04), CROSS_Y, 0.1)
	var tilt := randf_range(-0.12, 0.12)
	var up := Vector3(sin(tilt), cos(tilt), 0.0)
	var across := Vector3(cos(tilt), -sin(tilt), 0.0)
	var segments: Array[MeshInstance3D] = []
	_brush(root, c + up * CROSS_HALF.y, c - up * CROSS_HALF.y, segments)
	_brush(root, c - across * CROSS_HALF.x + up * 0.1, c + across * CROSS_HALF.x + up * 0.08, segments)
	for m in segments:
		m.visible = false
	var tw := root.create_tween()
	for m in segments:
		tw.tween_callback(m.show)
		tw.tween_interval(0.05)


## One red brush stroke on the door plane (+Z out), wobbling a little and
## heaviest in the middle.
func _brush(parent: Node3D, from: Vector3, to: Vector3, out: Array[MeshInstance3D]) -> void:
	var n := 4
	var dir := (to - from).normalized()
	var across := dir.cross(Vector3(0, 0, 1)).normalized()
	var pts: Array[Vector3] = []
	for i in n + 1:
		var wob := 0.0 if i == 0 or i == n else randf_range(-0.035, 0.035)
		pts.append(from.lerp(to, float(i) / n) + across * wob)
	for i in n:
		var w := CROSS_W * (0.8 + 0.35 * sin(PI * (i + 0.5) / n))
		var a := pts[i] - dir * 0.03
		var b := pts[i + 1] + dir * 0.03
		var seg := MeshInstance3D.new()
		seg.mesh = _props.box(Vector3(w, 0.04, (b - a).length()))
		seg.material_override = _props.mat(Props.RED)
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		seg.transform = Transform3D(Basis.looking_at(b - a, Vector3(0, 0, 1)), (a + b) * 0.5)
		parent.add_child(seg)
		out.append(seg)


func _stroke(parent: Node3D, from: Vector3, to: Vector3, nrm: Vector3, out: Array[MeshInstance3D]) -> void:
	var n := 4
	var across := (to - from).normalized().cross(nrm).normalized()
	var pts: Array[Vector3] = []
	for i in n + 1:
		var f := float(i) / n
		var wob := 0.0 if i == 0 or i == n else randf_range(-0.09, 0.09)
		pts.append(from.lerp(to, f) + across * wob)
	for i in n:
		# Thickest in the middle of the stroke, like a quill pressed harder.
		var w := 0.1 + 0.07 * sin(PI * (i + 0.5) / n)
		var seg := _props.strip(parent, pts[i], pts[i + 1] + (pts[i + 1] - pts[i]).normalized() * 0.05, w, Props.INK)
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		out.append(seg)
