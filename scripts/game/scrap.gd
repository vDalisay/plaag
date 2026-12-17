## A Scrap lying in the street: a crumb (1 Pestilence), a bone scrap (1 Bones)
## or, now and then, a trinket (a bigger mix of both). Fixed values, so they
## matter most early in a run.
## Once the Lead Rat comes within `pickup_radius` it drifts to it, faster as it
## nears, and is taken on contact: the RoundDirector pays it (add_scrap, which
## emits `payout`, so the HUD's flying wallet icons work) and a brief ink glint plays.
## The town places them with the run's seed (Run.round_seed()).
class_name Scrap
extends Node3D

const RIM := preload("res://shaders/ink/pickup_rim.gdshader")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
static var _edge: ShaderMaterial
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")

## kind -> {pestilence, bones}
const VALUES := {
	&"crumb": {"pestilence": 1, "bones": 0},
	&"bone": {"pestilence": 0, "bones": 1},
	&"trinket": {"pestilence": 5, "bones": 2},
}
## Taken when the Lead Rat is this close (u).
const TAKE_DIST := 0.45
## Size of the Scrap models: big enough to read from the street camera.
const LOOK_SCALE := 2.0
## Drift speed (u/s) at the edge of the pickup radius, and its pull near the rat.
const DRIFT_SPEED := 2.5
const DRIFT_ACCEL := 14.0

@export var kind := &"crumb"
## Set by the District from Run.stat("scrap_radius").
var pickup_radius := 1.6

var _lead: Node3D
var _drifting := false
var _speed := 0.0
var _t := 0.0
var _taken := false
var _body: Node3D


func _ready() -> void:
	add_to_group("scraps")
	_t = randf() * TAU
	_body = Node3D.new()
	_body.scale = Vector3.ONE * LOOK_SCALE
	add_child(_body)
	_build()


func _process(delta: float) -> void:
	if _taken:
		return
	_t += delta
	_body.position.y = 0.16 + 0.025 * sin(_t * 2.6)
	if kind == &"trinket":
		_body.rotation.y += delta * 1.6
	if _lead == null or not is_instance_valid(_lead):
		_lead = get_tree().get_first_node_in_group("lead_rat") as Node3D
		if _lead == null:
			return
	if bool(_lead.get("is_dead")) or bool(_lead.get("is_hidden")):
		return
	var to := _lead.global_position - global_position
	to.y = 0.0
	var d_sq := to.x * to.x + to.z * to.z
	if not _drifting:
		var max_reach := pickup_radius + 16.0
		if d_sq > max_reach * max_reach:
			return
	var d := sqrt(d_sq)
	if d <= TAKE_DIST:
		_take()
		return
	var extra_pull := Nest.boost("fetch")
	var reach := pickup_radius + extra_pull
	if not _drifting and d <= reach:
		_drifting = true
		_speed = maxf(DRIFT_SPEED, 7.0) if extra_pull > 0.0 else DRIFT_SPEED
	if _drifting:
		_speed += DRIFT_ACCEL * delta
		global_position += to / d * minf(_speed * delta, d)


func _take() -> void:
	_taken = true
	var v: Dictionary = VALUES.get(kind, VALUES[&"crumb"])
	var director := get_tree().get_first_node_in_group("round_director")
	if director != null and director.has_method("add_scrap"):
		director.call("add_scrap", int(v["pestilence"]), int(v["bones"]), global_position)
	Vfx.play(get_tree(), &"pickup", global_position)
	queue_free()


# ---------------------------------------------------------------------- look
static func yellow_edge(lift := 0.0, mote := false) -> ShaderMaterial:
	var edge := ShaderMaterial.new()
	edge.shader = RIM
	edge.render_priority = Layers.SIGN
	edge.set_shader_parameter("lift", lift)
	edge.set_shader_parameter("mote", mote)
	edge.set_shader_parameter("pixels", 1.75 if mote else 2.65)
	return edge


func _build() -> void:
	match kind:
		&"bone":
			var c := Color(0.93, 0.90, 0.80)
			_part(_capsule(0.045, 0.34), c, Vector3.ZERO, Vector3(0, 0, PI * 0.5))
			for sx in [-0.17, 0.17]:
				_part(_sphere(0.06), c, Vector3(sx, 0, 0.035))
				_part(_sphere(0.06), c, Vector3(sx, 0, -0.035))
			_body.rotation.y = randf() * TAU
		&"trinket":
			_part(_cylinder(0.14, 0.035), Color(0.95, 0.66, 0.18), Vector3.ZERO)
			_part(_cylinder(0.09, 0.045), Color(1.0, 0.80, 0.35), Vector3(0, 0.01, 0))
		_:
			var c := Color(0.93, 0.82, 0.58)
			_part(_sphere(0.11), c, Vector3.ZERO, Vector3.ZERO, Vector3(1.2, 0.6, 1.0))
			_part(_sphere(0.07), c.darkened(0.12), Vector3(0.12, 0, 0.06), Vector3.ZERO, Vector3(1, 0.6, 1))
			_body.rotation.y = randf() * TAU


func _part(mesh: Mesh, color: Color, pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.9
	if kind == &"trinket":
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 0.35
	if _edge == null:
		_edge = yellow_edge()
		_edge.set_shader_parameter("pixels", 3.65)
	mi.material_overlay = _edge
	mi.material_override = m
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	_body.add_child(mi)


static func _sphere(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 10
	s.rings = 5
	return s


static func _capsule(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	c.radial_segments = 8
	c.rings = 2
	return c


static func _cylinder(r: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = h
	c.radial_segments = 14
	return c
