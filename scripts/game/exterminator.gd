## Shared base of the Exterminators (M6), the District bosses. An Exterminator
## is a person: it is in "townsfolk" (so rats Bite it) and in "exterminator",
## and has an `Infection` child tuned in its scene (low gain_multiplier, a
## self-Cleanse and a fading Bite bonus, base_rate 0) so only many rats Biting
## at once push it to 100. Fear doesn't apply to it. The RoundDirector leaves it
## out of the population and ends the Round on `beaten`.
## It walks in from the gate for `arrive_time` s (`arrived` fires when it
## starts work), then subclasses run their brain in `_think()`. On `beaten` it
## collapses into a big sepia corpse that stays in the world.
## The base also carries the ink telegraph kit (ring, arc, fill) and a
## wall-aware walk shared by the bosses.
class_name Exterminator
extends CharacterBody3D

const Props := preload("res://scripts/town_props.gd")
const RunClock := preload("res://scripts/game/run_clock.gd")
## Pooled event effects (subclasses use it too).
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Contact := preload("res://scripts/components/contact.gd")
const Dress := preload("res://scripts/game/boss_dress.gd")
const Squares := preload("res://scripts/modes/endless/bosses/squares.gd")
const Impact := preload("res://scripts/game/impact.gd")
## Dark sepia of the corpse (drawn as heavy hatching, like a townsperson's).
const WORLD_MASK := 1
const ARC_SEGMENTS := 14

## Endless: he towers over the Crowd, and he stalks, stops and lunges instead of
## walking. Bites beyond GAIN_CAP %/s are lost on him and he wards himself twice.
const TOWER := 1.85
const APART := 5.6              # between two who tower
const GAIN_CAP := 6.7
const GAIN_HALF := 5.2
const WARDS: Array[float] = [34.0, 67.0]
const WARD_TIME := 2.5
const RHYTHM := [[1.6, 0.8], [0.45, 0.0], [0.42, 2.5]]
const ROAR_RADIUS := 6.0

signal arrived
signal beaten

@export var title := "The Rat-catcher"
@export var walk_speed := 1.9
## Seconds walking in from the gate before the first attack.
@export var arrive_time := 2.5
@export var rng_seed := 0
## XZ rectangle it stays inside (x -> X, y -> Z); empty = no limit.
@export var wander_bounds := Rect2()

var has_arrived := false
var is_beaten := false

var _rng := RandomNumberGenerator.new()
var _props: Props
const CharacterModel := preload("res://scripts/game/character_model.gd")
var _model: CharacterModel
var _visual: Node3D            # pivot at the feet; tilted for gait, toppled on death
var _arrive_left := 0.0
var _gait := 0.0
var _probe := SphereShape3D.new()
var _side := 1.0
var crown := 3.3               # how high over his feet things hang
var _dress: Dress              # Endless only
var _contact: Contact
var _beat := 0
var _beat_left := 1.6
var _jab_left := 0.0
static var _made := 0
var _order := _count_made()       # which one he is, in the order they came; parts two who stand on one spot

@onready var infection: InfectionComponent = $Infection
@onready var _shape: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	add_to_group("exterminator")
	add_to_group("townsfolk")
	if rng_seed == 0:
		_rng.seed = randi()   # the common dice: random in play, a pinned check's own seed
	else:
		_rng.seed = rng_seed
	_props = Props.new(_rng.randi())
	_probe.radius = 0.45
	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual)
	_build()
	if "squares" in get_parent():
		Squares.crush(get_parent(), global_position, 1.0)
	# A boss never sickens on its own (its scene says base_rate 0): only Bites
	# (bites_raise_rate) push it up against its self-Cleanse.
	infection.value_changed.connect(_on_infection_changed)
	infection.bitten.connect(_on_bitten)
	infection.cleanse_broken.connect(_on_cleanse_broken)
	infection.died.connect(_on_died)
	if Contact.applies(self):
		_tower()
	_arrive_left = arrive_time
	_gait = _rng.randf_range(0.0, 10.0)


## Builds the look under `_visual` (subclasses).
func _build() -> void:
	pass


func dress_kind() -> String:
	return "catcher"


func _tower() -> void:
	_model.root.scale *= TOWER
	crown = 3.3 * TOWER
	_dress = Dress.new()
	add_child(_dress)           # not under _visual: a flash must not wash out its ink
	_dress.setup(dress_kind(), TOWER)
	_dress.hat(_model.socket(&"Head"), 1.0)
	Dress.dye(_model.root)
	_contact = Contact.new(self, 2.3, 1.5)
	infection.gain_cap = GAIN_CAP
	infection.gain_half = GAIN_HALF
	infection.ward_at = WARDS
	infection.ward_time = WARD_TIME
	infection.warded.connect(_on_warded)
	infection.ward_broken.connect(_on_ward_broken)


## A third gone: he throws off everything that hangs on him, and for a moment
## nothing gets in.
func _on_warded(_phase: int) -> void:
	_dress.warded = true
	walk_speed *= 1.1
	var here := flat(global_position)
	var colony := get_tree().get_first_node_in_group("colony") as Colony
	if colony != null:
		Impact.boom(colony, here, 0.0, ROAR_RADIUS, 4.5, 0.0, 0)
	var lead := lead_rat()
	if lead != null and flat_dist(lead.global_position, here) < ROAR_RADIUS:
		lead.call("knockback", here, 3.0)
	GameFeel.hitstop(get_tree(), 0.06, 0.10, 2)
	GameFeel.shake_camera(get_tree(), 0.4)
	Vfx.play(get_tree(), &"foe_ward", global_position, Vector3.ZERO, ROAR_RADIUS * 0.6)
	Vfx.disturb_at(get_tree(), here, ROAR_RADIUS)


func _on_ward_broken() -> void:
	_dress.warded = false
	GameFeel.shake_camera(get_tree(), 0.25)
	Vfx.play(get_tree(), &"cleanse_deflect", global_position)


## The boss's behaviour once it has arrived (subclasses).
func _think(_delta: float) -> void:
	pass


## Called once when the walk-in ends (subclasses: release the terrier, ...).
func _on_arrived() -> void:
	pass


func _physics_process(delta: float) -> void:
	if is_beaten:
		return
	_gait += delta
	var angel := get_tree().get_first_node_in_group("archangel") as Node3D
	if angel:
		var away := flat(global_position - angel.global_position)
		if away.length_squared() < 24.0 * 24.0:
			walk(away.normalized() if away.length_squared() > 0.01 else Vector3.RIGHT, walk_speed * 1.4, delta)
		else:
			velocity = Vector3.ZERO
		_animate(delta)
		return
	if not has_arrived:
		_arrive_left -= delta
		var lead := lead_rat()
		var to := (lead.global_position - global_position) if lead != null else -global_position
		to.y = 0.0
		if to.length() > 2.0:
			walk(to.normalized(), walk_speed, delta)
		else:
			velocity = Vector3.ZERO
		if _arrive_left <= 0.0:
			has_arrived = true
			_on_arrived()
			arrived.emit()
		_animate(delta)
		return
	_beat_left -= delta
	if _beat_left <= 0.0:
		_beat = (_beat + 1) % RHYTHM.size()
		_beat_left = RHYTHM[_beat][0]
	if _contact != null and _contact.step(delta, true):
		_jab_left = Contact.WINDUP + 0.16
	_think(delta)
	if _dress:
		var apart := _apart() * delta
		if apart != Vector3.ZERO:
			move_and_collide(apart)
	_animate(delta)


var _recoil_left := 0.0
var _last_deflect_ms := -10000


func _animate(_delta: float) -> void:
	var speed := Vector2(velocity.x, velocity.z).length()
	if _model:
		_model.gait(&"run" if speed > walk_speed * 1.2 else &"walk" if speed > 0.1 else &"idle")
		var clip := _model.player.current_animation
		var brace := 0.0
		if clip in [&"pole_sweep", &"cage_slam", &"lunge", &"incense"]:
			# The authored strike key is at 61% of these clips. Shift back onto
			# the heels, hold, then carry the shoulders through that drawing.
			var t := _model.player.current_animation_position / maxf(0.01, _model.player.current_animation_length)
			brace = smoothstep(0.1, 0.43, t) - 1.65 * smoothstep(0.51, 0.63, t) + 0.65 * smoothstep(0.70, 0.96, t)
		_visual.rotation.x = -0.15 * brace
		_visual.rotation.z = 0.12 * brace if clip == &"pole_sweep" else 0.0
	if _dress:
		_dress.pace = clampf(speed / maxf(walk_speed, 0.1), 0.0, 2.0)
		if _jab_left > 0.0:
			_jab_left -= _delta
			_visual.rotation.x = -0.28 if _jab_left > 0.16 else 0.34
		_dress.lean = _visual.rotation.x
	if _recoil_left > 0.0:
		_recoil_left = maxf(_recoil_left - _delta, 0.0)
		var f := _recoil_left / 0.14
		_visual.scale = Vector3(1.0 + 0.09 * f, 1.0 - 0.08 * f, 1.0 + 0.09 * f)
	elif _visual.scale != Vector3.ONE:
		_visual.scale = Vector3.ONE


# ---------------------------------------------------------------------- queries
## The living Lead Rat out in the street, or null (hidden / dead / missing).
func lead_rat() -> Node3D:
	var r := get_tree().get_first_node_in_group("lead_rat") as Node3D
	if r == null or not is_instance_valid(r) or r.get("is_dead") == true or r.get("is_hidden") == true:
		return null
	return r


## Every living rat in the street (copied: hit() may free them).
func live_rats() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for n: Node in get_tree().get_nodes_in_group("rats").duplicate():
		var r := n as Node3D
		if r != null and is_instance_valid(r) and not r.is_queued_for_deletion():
			out.append(r)
	return out


static func flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


static func flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


# ---------------------------------------------------------------------- moving
func smash(mark: DangerZone) -> void:
	if mark == null:
		return
	var at := mark.danger_center
	var r := mark.danger_radius
	if mark.lane_half_width > 0.0:
		var arm := mark.arc_dir * r
		Squares.lane(get_parent(), at - arm, at + arm, mark.lane_half_width)
	elif mark.get_script() == DangerZone:
		if mark.arc_half > 0.0:
			Squares.arc(get_parent(), mark)
		else:
			Squares.crush(get_parent(), at, r)
	elif mark.get_script() == preload("res://scripts/modes/endless/bosses/harbour_mark.gd"):
		Squares.crush(get_parent(), at, r, mark.inner)
	else:
		Squares.fell(get_parent(), mark.danger_contains, at, r)


## Break a wall on contact before the ordinary obstacle probe can steer
## around it. The deferred collision change takes effect next tick.
func walk(dir: Vector3, speed: float, delta: float) -> void:
	var d := dir
	if _dress and speed <= walk_speed * 1.2:
		speed *= RHYTHM[_beat][1]
	if is_inside_tree() and "squares" in get_parent():
		Squares.crush(get_parent(), global_position + d * speed * delta, 1.0)
	if is_inside_tree() and not _clear(global_position, global_position + d * 1.3):
		d = _slide_dir(d)
	velocity = d * speed
	move_and_slide()
	if wander_bounds.has_area():
		var b := wander_bounds.abs()
		global_position.x = clampf(global_position.x, b.position.x, b.end.x)
		global_position.z = clampf(global_position.z, b.position.y, b.end.y)
	face(d, delta * 6.0)


static func _count_made() -> int:
	_made += 1
	return _made


## Two who tower keep a cloak's width between them, so that each is seen.
func _apart() -> Vector3:
	var push := Vector3.ZERO
	for other: Node in get_tree().get_nodes_in_group("exterminator"):
		if other == self or other.get("is_beaten") == true:
			continue
		var off := global_position - (other as Node3D).global_position
		off.y = 0.0
		var near := APART - off.length()
		if near > 0.0:
			push += (off.normalized() if off.length() > 0.1 else Vector3.RIGHT.rotated(Vector3.UP, float(_order % 7))) * near
	return (push * 2.0).limit_length(5.0)


func face(dir: Vector3, weight: float) -> void:
	if Vector2(dir.x, dir.z).length_squared() < 0.0001:
		return
	rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), minf(1.0, weight))


func _slide_dir(dir: Vector3) -> Vector3:
	for step in range(1, 7):
		for s: float in [_side, -_side]:
			var d := dir.rotated(Vector3.UP, s * step * PI / 7.0)
			if _clear(global_position, global_position + d * 1.3):
				_side = s
				return d
	return dir


## True when a body-sized sphere can travel from a to b without hitting the world.
func _clear(a: Vector3, b: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _probe
	q.collision_mask = WORLD_MASK
	var from := Vector3(a.x, 0.8, a.z)
	q.transform = Transform3D(Basis.IDENTITY, from)
	q.motion = Vector3(b.x, 0.8, b.z) - from
	var hit := get_world_3d().direct_space_state.cast_motion(q)
	if not hit.is_empty() and hit[0] < 1.0 and "squares" in get_parent():
		# Houses yield on contact. Continue probing for water and street
		# obstacles behind them, including when aiming a leap or charge.
		q.exclude = get_parent().squares.exclusions(get_parent())
		hit = get_world_3d().direct_space_state.cast_motion(q)
	return hit.is_empty() or hit[0] >= 1.0


# ---------------------------------------------------------------------- infection
func load_model(scene: PackedScene) -> void:
	_model = CharacterModel.new(_visual, scene)


func _on_bitten(_chunk: float) -> void:
	if is_beaten:
		return
	if _model:
		_model.action(&"hurt")
	if infection.ward_left > 0.0:
		_recoil_left = 0.0
	elif infection.is_overwhelmed():
		_recoil_left = 0.14
		GameFeel.flash(get_tree(), _visual, Color(1.0, 0.45, 0.35), 0.08)
	else:
		# Rate-limited deflect feedback so the player sees why weak solo bites drain back.
		var now := RunClock.now_ms()
		if now - _last_deflect_ms >= 320:
			_last_deflect_ms = now
			GameFeel.flash(get_tree(), _visual, Color(0.68, 0.85, 0.62), 0.07)
			Vfx.play(get_tree(), &"cleanse_deflect", global_position)


func _on_cleanse_broken() -> void:
	if is_beaten:
		return
	_recoil_left = 0.22
	GameFeel.flash(get_tree(), _visual, Color(1.0, 0.64, 0.43), 0.10)
	GameFeel.hitstop(get_tree(), 0.055, 0.10, 2)
	GameFeel.shake_camera(get_tree(), 0.36)
	Vfx.play(get_tree(), &"boss_break", global_position)


func _on_infection_changed(value: float) -> void:
	if is_beaten:
		return
	# Infection spreads as ink blotches (docs/adr/0002).
	if _model:
		_model.set_plague(lerpf(0.0, 0.8, smoothstep(0.0, 100.0, value)))


func _on_died() -> void:
	if is_beaten:
		return
	is_beaten = true
	remove_from_group("townsfolk")
	_on_beaten()
	if _dress:
		_dress.warded = false
		_dress.fall()
	velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 0
	_shape.set_deferred("disabled", true)
	if _model:
		_model.set_plague(0.9)
	GameFeel.hitstop(get_tree(), 0.075, 0.08, 3)
	GameFeel.shake_camera(get_tree(), 0.55)
	if _model:
		_model.die(0.6, true)
	# A big red miasma bloom (the Round ends on this frame; it shows frozen).
	Vfx.play(get_tree(), &"ext_beaten", global_position)
	beaten.emit()


## Subclasses drop telegraphs, free traps, ... when beaten.
func _on_beaten() -> void:
	pass


# ---------------------------------------------------------------------- telegraph kit
## A top-level node in the world at `at` (outlives the boss's own transform).
func world_node(node_name: String, at: Vector3, yaw := 0.0) -> Node3D:
	var n := Node3D.new()
	n.name = node_name
	var world: Node = get_parent() if get_parent() != null else get_tree().root
	world.add_child(n)
	n.global_transform = Transform3D(Basis(Vector3.UP, yaw), flat(at))
	return n


## A top-level DangerZone in the world at `at`, already in "danger_zones"
## (callers set its shape with set_circle / set_arc).
func world_zone(node_name: String, at: Vector3, yaw := 0.0) -> DangerZone:
	var n := DangerZone.new()
	n.name = node_name
	var world: Node = get_parent() if get_parent() != null else get_tree().root
	world.add_child(n)
	n.global_transform = Transform3D(Basis(Vector3.UP, yaw), flat(at))
	n.activate()
	return n


## An INK ring of `radius` on the ground under `parent`.
func ink_ring(parent: Node3D, radius: float, thick := 0.1, y := 0.13) -> MeshInstance3D:
	return _props.part(parent, _props.torus(radius, thick), Props.INK, Vector3(0, y, 0), Vector3.ZERO, Vector3(1, 0.25, 1))


## A dashed INK circle: `dashes` short strips around `radius`.
func ink_dashes(parent: Node3D, radius: float, dashes := 16, thick := 0.09) -> void:
	for i in dashes:
		var a0 := TAU * float(i) / dashes
		var a1 := a0 + TAU / dashes * 0.55
		var y := Vector3(0, 0.12, 0)
		_props.strip(parent, Vector3(sin(a0), 0, cos(a0)) * radius + y, Vector3(sin(a1), 0, cos(a1)) * radius + y, thick, Props.INK)


## A flat TIMBER disc under `parent` that the wind-up grows (see set_fill).
func fill_disc(parent: Node3D, radius: float) -> Node3D:
	var f := _props.node(parent, Vector3(0, 0.11, 0))
	if _dress:
		_rays(f, radius, TAU, maxi(16, int(radius * 9.0)))
		return f
	_props.part(f, _props.cyl(radius, radius, 0.02, 28), Props.TIMBER, Vector3.ZERO)
	return f


## The same fill cut as rays, so that the ground and whoever stands on it stay
## in sight and the cloak is the only solid ink.
func _rays(parent: Node3D, radius: float, span: float, count: int) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for i in count:
		var a := span * ((i + 0.5) / count - 0.5)
		var half := span / count * 0.21
		var within := radius * (0.22 if i % 2 == 0 else 0.5)
		st.add_vertex(Vector3(sin(a), 0, cos(a)) * within)
		st.add_vertex(Vector3(sin(a - half), 0, cos(a - half)) * radius)
		st.add_vertex(Vector3(sin(a + half), 0, cos(a + half)) * radius)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.material_override = Dress._plain(Dress.TRIM)
	parent.add_child(mi)


## The outline of a sector (local +Z forward) of `radius` and `deg` degrees.
func ink_arc(parent: Node3D, radius: float, deg: float, thick := 0.11) -> void:
	var half := deg_to_rad(deg) * 0.5
	var y := Vector3(0, 0.12, 0)
	var prev := Vector3.ZERO
	for i in ARC_SEGMENTS + 1:
		var a := lerpf(-half, half, float(i) / ARC_SEGMENTS)
		var p := Vector3(sin(a), 0.0, cos(a)) * radius
		if i > 0:
			_props.strip(parent, prev + y, p + y, thick, Props.INK)
		prev = p
	for s: float in [-half, half]:
		_props.strip(parent, y + Vector3(sin(s), 0, cos(s)) * 0.4, y + Vector3(sin(s), 0, cos(s)) * radius, thick, Props.INK)


## A flat TIMBER fan of the sector that the wind-up grows (see set_fill).
func fill_fan(parent: Node3D, radius: float, deg: float) -> Node3D:
	var f := _props.node(parent, Vector3(0, 0.11, 0))
	if _dress:
		_rays(f, radius, deg_to_rad(deg), maxi(6, int(radius * deg_to_rad(deg) * 1.6)))
		return f
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var half := deg_to_rad(deg) * 0.5
	for i in ARC_SEGMENTS:
		var a0 := lerpf(-half, half, float(i) / ARC_SEGMENTS)
		var a1 := lerpf(-half, half, float(i + 1) / ARC_SEGMENTS)
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(Vector3(sin(a0), 0.0, cos(a0)) * radius)
		st.add_vertex(Vector3(sin(a1), 0.0, cos(a1)) * radius)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	# Two-sided: the fan's winding must not hide it from the camera.
	var m := _props.mat(Props.TIMBER).duplicate() as StandardMaterial3D
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	f.add_child(mi)
	return f


## Grows a fill from a speck to full size as the wind-up `t` goes 0 -> 1.
static func set_fill(fill: Node3D, t: float) -> void:
	if fill == null or not is_instance_valid(fill):
		return
	var s := lerpf(0.08, 1.0, t * t)
	fill.scale = Vector3(s, 1.0, s)


## Rectangular ink corridor telegraph along local +Z (length x width).
func ink_lane(parent: Node3D, length: float, width: float, thick := 0.10, col := Props.INK) -> void:
	var hw := width * 0.5
	var y := Vector3(0, 0.13, 0)
	_props.strip(parent, Vector3(-hw, 0, 0.3) + y, Vector3(-hw, 0, length) + y, thick, col)
	_props.strip(parent, Vector3(hw, 0, 0.3) + y, Vector3(hw, 0, length) + y, thick, col)
	_props.strip(parent, Vector3(-hw, 0, length) + y, Vector3(hw, 0, length) + y, thick, col)
	# Chevron arrow tip showing dash direction
	_props.strip(parent, Vector3(-hw * 0.65, 0, length - 0.55) + y, Vector3(0, 0, length + 0.25) + y, thick, col)
	_props.strip(parent, Vector3(hw * 0.65, 0, length - 0.55) + y, Vector3(0, 0, length + 0.25) + y, thick, col)


func fill_lane(parent: Node3D, length: float, width: float, col := Props.TIMBER) -> Node3D:
	var f := _props.node(parent, Vector3(0, 0.11, 0.3))
	_props.part(f, _props.box(Vector3(width, 0.02, length - 0.3)), col, Vector3(0, 0, (length - 0.3) * 0.5))
	return f


static func set_lane_fill(fill: Node3D, t: float) -> void:
	if fill == null or not is_instance_valid(fill):
		return
	fill.scale = Vector3(1.0, 1.0, lerpf(0.05, 1.0, t * t))


## An alpha INK material for fading flashes.
func fade_mat(color := Props.INK) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m
