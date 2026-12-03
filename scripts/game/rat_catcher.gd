## The Rat-catcher (M6), the Exterminator of the slums. A tall figure in a long
## dark coat and a wide hat, a pole over the shoulder and a cage of dead rats
## on his back. He stalks the Lead Rat and fights with:
##   pole sweep: when the Lead Rat comes within `sweep_trigger`, an INK sector
##     (radius `sweep_radius`, `sweep_deg`) aimed at it fills in over
##     `sweep_windup`, then every rat inside gets `hit()` (Colony rats die, the
##     Lead Rat loses one hit);
##   spring traps: every `trap_interval` s he tosses a trap ~`trap_lead` u ahead
##     along the Lead Rat's path; at most `trap_max`, each lasts `trap_life` s;
##   the terrier: released when he arrives, it hunts the Lead Rat.
class_name RatCatcher
extends Exterminator

@export var terrier_scene: PackedScene
@export var sweep_radius := 3.0
@export var sweep_deg := 120.0
@export var sweep_windup := 1.2
@export var sweep_cooldown := 6.0
## He winds up when the Lead Rat is this close (inside the sweep).
@export var sweep_trigger := 2.8
@export var trap_interval := 6.0
@export var trap_lead := 2.0
@export var trap_life := 20.0
@export var trap_max := 4
@export var trap_radius := 0.5
## Attack 3 — Iron Cage Slam (anti-swarm point-blank shockwave).
@export var slam_radius := 3.2
@export var slam_windup := 1.05
@export var slam_cooldown := 8.5
## Attack 4 — Whistle & Terrier Sick-'em (directional charge).
@export var whistle_windup := 0.55
@export var whistle_cooldown := 9.0
## Rats this close to him are swept whatever the angle.
const SWEEP_FEET := 0.5

## Distance he likes to keep from the Lead Rat while stalking it.
@export var stalk_distance := 2.0

var terrier: Node3D
var traps: Array[Node3D] = []

var _sweep_left := 0.0       # wind-up left (0 = not sweeping)
var _sweep_cd := 1.0
var _sweep_dir := Vector3.BACK
var _sweep_origin := Vector3.ZERO
var _slam_left := 0.0        # cage slam windup
var _slam_cd := 4.5
var _whistle_left := 0.0     # whistle windup
var _whistle_cd := 5.5
var _telegraph: DangerZone
var _fill: Node3D
var _trap_left := 3.0
var _patrol_goal := Vector3.INF
var _patrol_left := 0.0


func _build() -> void:
	load_model(preload("res://Assets/characters/rat_catcher/rat_catcher.glb"))


func _on_arrived() -> void:
	if terrier_scene == null:
		return
	terrier = terrier_scene.instantiate() as Node3D
	var side := global_basis.x * 0.9
	terrier.position = flat(global_position + side)
	if wander_bounds.has_area():
		terrier.set("wander_bounds", wander_bounds)
	get_parent().add_child(terrier)


func _think(delta: float) -> void:
	_sweep_cd = maxf(0.0, _sweep_cd - delta)
	_slam_cd = maxf(0.0, _slam_cd - delta)
	_whistle_cd = maxf(0.0, _whistle_cd - delta)
	_update_traps(delta)
	if _sweep_left > 0.0:
		_sweep_left -= delta
		velocity = Vector3.ZERO
		face(_sweep_dir, delta * 12.0)
		set_fill(_fill, sweep_progress())
		if _telegraph != null:
			_telegraph.danger_time_left = maxf(0.0, _sweep_left)
		if _sweep_left <= 0.0:
			_strike()
		return
	if _slam_left > 0.0:
		_slam_left -= delta
		velocity = Vector3.ZERO
		set_fill(_fill, 1.0 - _slam_left / maxf(slam_windup, 0.01))
		if _telegraph != null:
			_telegraph.danger_time_left = maxf(0.0, _slam_left)
		if _slam_left <= 0.0:
			_finish_cage_slam()
		return
	if _whistle_left > 0.0:
		_whistle_left -= delta
		velocity = Vector3.ZERO
		var l := lead_rat()
		if l != null:
			face(l.global_position - global_position, delta * 10.0)
		if _whistle_left <= 0.0:
			_whistle_cd = whistle_cooldown
		return
	var lead := lead_rat()
	# Attack 3: Cage Slam when heavily swarmed or point-blank
	if _slam_cd <= 0.0 and _should_cage_slam():
		begin_cage_slam()
		return
	# Attack 1: Pole Sweep when Lead Rat is in close arc
	var target := _sweep_target()
	if target != null and _sweep_cd <= 0.0:
		begin_sweep(target.global_position)
		return
	# Attack 4: Whistle & Terrier Charge when Terrier is alive and Lead Rat is at mid-range
	if lead != null and _whistle_cd <= 0.0 and _can_whistle(lead):
		begin_whistle(lead.global_position)
		return
	if lead == null:
		# Lead Rat is hidden: patrol away from the doorstep rather than camping it.
		_patrol_left -= delta
		if _patrol_goal == Vector3.INF or _patrol_left <= 0.0 or flat_dist(global_position, _patrol_goal) < 1.2:
			_patrol_left = _rng.randf_range(3.5, 6.0)
			var a := _rng.randf() * TAU
			var r := _rng.randf_range(9.0, 15.0)
			var p := flat(global_position) + Vector3(sin(a), 0.0, cos(a)) * r
			if wander_bounds.has_area():
				var b := wander_bounds.abs().grow(-2.0)
				p.x = clampf(p.x, b.position.x, b.end.x)
				p.z = clampf(p.z, b.position.y, b.end.y)
			_patrol_goal = p
		var away := flat(_patrol_goal - global_position)
		if away.length() > 0.5:
			walk(away.normalized(), walk_speed * 0.75, delta)
		else:
			velocity = Vector3.ZERO
		return
	_patrol_goal = Vector3.INF
	var to := flat(lead.global_position - global_position)
	if to.length() > stalk_distance:
		walk(to.normalized(), walk_speed, delta)
	else:
		velocity = Vector3.ZERO
		face(to, delta * 6.0)


## The rat to sweep at: the Lead Rat once it is within `sweep_trigger` (he
## stalks the Lead Rat; followers Biting him are swept only when it comes
## close), else null.
func _sweep_target() -> Node3D:
	var lead := lead_rat()
	if lead != null and flat_dist(lead.global_position, global_position) <= sweep_trigger:
		return lead
	return null


func is_sweeping() -> bool:
	return _sweep_left > 0.0


func sweep_progress() -> float:
	return clampf(1.0 - _sweep_left / sweep_windup, 0.0, 1.0) if sweep_windup > 0.0 else 1.0


## Starts the telegraphed sweep towards `at`: an INK sector outline with a fill
## that grows until the pole lands.
func begin_sweep(at: Vector3) -> void:
	_model.action(&"pole_sweep", sweep_windup / 0.61)
	_sweep_origin = flat(global_position)
	_sweep_dir = flat(at) - _sweep_origin
	_sweep_dir = _sweep_dir.normalized() if _sweep_dir.length_squared() > 0.0001 else global_basis.z
	_sweep_left = sweep_windup
	_free_telegraph()
	_telegraph = world_zone("SweepArc", _sweep_origin, atan2(_sweep_dir.x, _sweep_dir.z))
	_telegraph.set_arc(_sweep_origin, _sweep_dir, sweep_radius, deg_to_rad(sweep_deg) * 0.5, SWEEP_FEET, _sweep_left)
	ink_arc(_telegraph, sweep_radius, sweep_deg)
	_fill = fill_fan(_telegraph, sweep_radius, sweep_deg)
	set_fill(_fill, 0.0)


## The pole lands: every rat in the sector is hit. Returns the number hit.
func _strike() -> int:
	_sweep_left = 0.0
	_sweep_cd = sweep_cooldown
	_free_telegraph()
	var half := deg_to_rad(sweep_deg) * 0.5
	var hits := 0
	var col := get_tree().get_first_node_in_group("colony") as Colony
	if col != null and _dress:
		hits = Impact.sweep(col, _sweep_origin, sweep_radius, sweep_radius + 1.2, 5.0, 1.0, _sweep_dir, half)
	elif col != null and col.has_method("hit_rats_in_arc"):
		hits = col.hit_rats_in_arc(_sweep_origin, _sweep_dir, sweep_radius, half, SWEEP_FEET, false)
	else:
		for r in live_rats():
			if not DangerZone.arc_contains(_sweep_origin, _sweep_dir, sweep_radius, half, SWEEP_FEET, r.global_position):
				continue
			if r.has_method("hit"):
				r.call("hit")
				hits += 1
	_swoosh()
	return hits


func _free_telegraph() -> void:
	if _telegraph != null and is_instance_valid(_telegraph):
		_telegraph.retire()
	_telegraph = null
	_fill = null


## Dust swept along the arc after the strike (pooled), and a disturbance.
func _swoosh() -> void:
	Vfx.play(get_tree(), &"broom", _sweep_origin, _sweep_dir, sweep_radius, sweep_deg)
	Vfx.disturb_at(get_tree(), _sweep_origin + _sweep_dir * sweep_radius * 0.5, 4.0)
	GameFeel.shake_camera(get_tree(), 0.18)


# ---------------------------------------------------------------------- traps
func _update_traps(delta: float) -> void:
	for i in range(traps.size() - 1, -1, -1):
		if not is_instance_valid(traps[i]) or traps[i].is_queued_for_deletion():
			traps.remove_at(i)
	_trap_left -= delta
	if _trap_left > 0.0:
		return
	var lead := lead_rat()
	if lead == null:
		_trap_left = 1.0
		return
	_trap_left = trap_interval
	var vel: Variant = lead.get("velocity")
	var v: Vector3 = vel if vel is Vector3 else Vector3.ZERO
	v.y = 0.0
	var ahead := v.normalized() if v.length() > 0.5 else flat(lead.global_basis.z).normalized()
	drop_trap(lead.global_position + ahead * trap_lead)


## Tosses a trap to `at` (the oldest goes when there are `trap_max`).
func drop_trap(at: Vector3) -> Node3D:
	_model.action(&"drop_trap", 0.0)
	while traps.size() >= trap_max:
		var old: Node3D = traps.pop_front()
		if is_instance_valid(old):
			(old as SpringTrap).disarm()
			old.queue_free()
	var trap := SpringTrap.new()
	trap.name = "SpringTrap"
	trap.setup(_props, trap_radius, trap_life)
	var world: Node = get_parent() if get_parent() != null else get_tree().root
	world.add_child(trap)
	trap.global_position = flat(at)
	trap.toss_from(global_position + Vector3(0, 1.6, 0))
	traps.append(trap)
	return trap


## Attack 3: Iron Cage Slam — hoists the back cage and slams a radial shockwave.
func _should_cage_slam() -> bool:
	var col := get_tree().get_first_node_in_group("colony") as Colony
	if col != null and col.has_method("query_crowd"):
		var q: Dictionary = col.query_crowd(global_position, slam_radius * 0.9)
		if int(q["count"]) >= 6:
			return true
	var lead := lead_rat()
	return lead != null and flat_dist(lead.global_position, global_position) <= 2.2 and _sweep_cd > 1.5


func begin_cage_slam() -> void:
	_model.action(&"cage_slam", slam_windup / 0.61)
	_slam_left = slam_windup
	_free_telegraph()
	var pos := flat(global_position)
	_telegraph = world_zone("CageSlam", pos)
	_telegraph.set_circle(pos, slam_radius, _slam_left)
	ink_ring(_telegraph, slam_radius, 0.13)
	ink_dashes(_telegraph, slam_radius * 0.65, 14, 0.08)
	_fill = fill_disc(_telegraph, slam_radius)
	set_fill(_fill, 0.0)


func _finish_cage_slam() -> int:
	_slam_left = 0.0
	_slam_cd = slam_cooldown
	_free_telegraph()
	var pos := flat(global_position)
	var hits := 0
	var col := get_tree().get_first_node_in_group("colony") as Colony
	if col != null and _dress:
		hits = Impact.boom(col, pos, slam_radius, slam_radius + 2.6, 8.0, 2.0)
	elif col != null and col.has_method("hit_rats_in_circle"):
		hits = col.hit_rats_in_circle(pos, slam_radius, false, 2.0)
	else:
		for r in live_rats():
			if flat_dist(r.global_position, pos) <= slam_radius and r.has_method("hit"):
				r.call("hit")
				hits += 1
	Vfx.play(get_tree(), &"club", pos, Vector3.ZERO, slam_radius)
	Vfx.disturb_at(get_tree(), pos, slam_radius * 1.4)
	GameFeel.hitstop(get_tree(), 0.045, 0.12, 1)
	GameFeel.shake_camera(get_tree(), 0.30)
	return hits


## Attack 4: Whistle & Terrier Sick-'em — commands the Terrier into a telegraphed dash.
func _can_whistle(lead: Node3D) -> bool:
	if terrier == null or not is_instance_valid(terrier) or terrier.get("mode") == Terrier.Mode.DEAD:
		return false
	var d := flat_dist(lead.global_position, global_position)
	return d >= 3.8 and d <= 14.0


func begin_whistle(target_pos: Vector3) -> bool:
	if terrier == null or not is_instance_valid(terrier) or not terrier.has_method("command_charge"):
		return false
	if not bool(terrier.call("command_charge", target_pos, 8.5)):
		return false
	_model.action(&"whistle", whistle_windup)
	_whistle_left = whistle_windup
	Vfx.play(get_tree(), &"cleanse_deflect", global_position + Vector3(0, 2.2, 0))
	return true


func _on_beaten() -> void:
	_free_telegraph()
	_sweep_left = 0.0
	_slam_left = 0.0
	_whistle_left = 0.0


## A spring trap: a small INK jaw-ring with teeth pointing in. The first rat
## that steps within `radius` is `hit()`; the jaws snap shut and the trap is
## used up. It rusts away after `life` s. Group "traps"; a persistent
## DangerZone ("danger_zones") for as long as it is armed.
class SpringTrap extends DangerZone:
	var radius := 0.5
	var life := 20.0
	var armed := false
	var sprung := false
	var _props: Props
	var _age := 0.0
	var _jaws: Node3D
	var _teeth: Array[Node3D] = []
	var _from := Vector3.ZERO
	var _land := Vector3.ZERO

	func setup(props: Props, r: float, t: float) -> void:
		_props = props
		radius = r
		life = t

	func _ready() -> void:
		add_to_group("traps")
		if _props == null:
			_props = Props.new(31)
		_props.part(self, _props.cyl(radius * 0.45, radius * 0.45, 0.04, 12), Props.STONE, Vector3(0, 0.05, 0))
		_jaws = _props.node(self, Vector3.ZERO)
		_props.part(_jaws, _props.torus(radius * 0.8, 0.09), Props.INK, Vector3(0, 0.1, 0), Vector3.ZERO, Vector3(1, 0.5, 1))
		for i in 10:
			var a := TAU * float(i) / 10.0
			var tooth := _props.node(_jaws, Vector3(sin(a), 0, cos(a)) * radius * 0.8 + Vector3(0, 0.12, 0))
			tooth.rotation.y = a
			_props.part(tooth, _props.cyl(0.0, 0.05, 0.2, 4), Props.INK, Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
			_teeth.append(tooth)
		# The spring and the chain stake.
		_props.strip(self, Vector3(0, 0.1, radius * 0.8), Vector3(0.1, 0.06, radius * 1.4), 0.05, Props.INK)
		_props.part(self, _props.cyl(0.05, 0.05, 0.18, 6), Props.INK, Vector3(0.1, 0.09, radius * 1.4))

	## Flies in from `from` in a short arc; arms on landing.
	func toss_from(from: Vector3) -> void:
		_land = global_position
		_from = from
		global_position = from
		var tw := create_tween()
		tw.tween_method(_fly, 0.0, 1.0, 0.35)
		tw.tween_callback(arm_now)

	func _fly(t: float) -> void:
		var mid := (_from + _land) * 0.5 + Vector3(0, 1.2, 0)
		global_position = _from.lerp(mid, t).lerp(mid.lerp(_land, t), t)

	func arm_now() -> void:
		if sprung:
			return
		armed = true
		set_circle(global_position, radius, -1.0)
		activate()


	func disarm() -> void:
		armed = false
		if is_in_group(GROUP):
			remove_from_group(GROUP)

	func _physics_process(delta: float) -> void:
		_age += delta
		if _age >= life and not sprung:
			sprung = true
			disarm()
			var tw := create_tween()
			tw.tween_property(self, "scale", Vector3(0.05, 1.0, 0.05), 0.4)
			tw.tween_callback(queue_free)
			return
		if not armed or sprung:
			return
		var col := get_tree().get_first_node_in_group("colony") as Colony
		if col != null and col.has_method("hit_one_rat_near"):
			if col.hit_one_rat_near(global_position, radius):
				_snap()
				return
		for n: Node in get_tree().get_nodes_in_group("rats").duplicate():
			var r := n as Node3D
			if r == null or not is_instance_valid(r) or r.is_queued_for_deletion() or not r.has_method("hit"):
				continue
			if danger_contains(r.global_position):
				r.call("hit")
				_snap()
				return

	## Jaws shut: the teeth fold in, a little ink flash, then gone.
	func _snap() -> void:
		sprung = true
		disarm()
		Vfx.play(get_tree(), &"trap_snap", global_position)
		Vfx.disturb_at(get_tree(), global_position, 3.5)
		for t in _teeth:
			t.rotation.x = -1.2
		_jaws.scale = Vector3(0.55, 1.6, 0.55)
		var tw := create_tween()
		tw.tween_interval(0.6)
		tw.tween_property(self, "scale", Vector3(0.05, 1.0, 0.05), 0.3)
		tw.tween_callback(queue_free)
