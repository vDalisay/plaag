extends Exterminator
## The Gatewarden (docs/plan/first-night.md, ADR 0012): the First Night's last
## lesson, a hard and simple man at the Town's gate. He keeps one rule the
## player can learn: every blow is marked on the ground before it falls, and
## after his blows he leans on his halberd. That is the opening, and the only
## time the Colony's bites go into him. Half-bitten he takes up his lantern,
## and his blows come late, long and burning.
## Drawn in gatewarden_meshes.gd and posed by figure.gd; no Ward, no Contact.

const Figure := preload("res://scripts/modes/endless/bosses/figure.gd")
const KIND := "gatewarden"
## He strikes from here, and walks in from farther.
const NEAR := 8.5
const PACE := 1.7
## [reach, half-angle] of each blow.
const CHOP := [6.2, 0.20]
const SWEEP := [4.9, 1.30]
const THRUST := [9.0, 0.13]
## The burning oil round where his lantern comes down.
const RING := 2.6
const DASH := 7.0
const FIRE_TIME := 8.0
const SPENT := 2.5
## The most Adults one blow kills.
const MOST := 2
const SECOND := 50.0
## Bites glance off him but on his openings.
const GUARDED_CAP := 0.7
const OPEN_CAP := 9.0
## His rounds: blows, then he leans on his halberd.
const ROUNDS := [["chop", "sweep"], ["sweep", "chop"], ["chop", "chop", "sweep"]]
const ROUNDS_TWO := [["lantern", "delayed", "thrust"], ["thrust", "lantern", "sweep"], ["delayed", "thrust", "lantern"]]

var figure: Figure
var colony: Colony
var action := "walk_in"
var duration := 1.0
var remaining := 1.0
var age := 0.0
var weak := false
var phase := 1
var heading := Vector3.LEFT
var focus := Vector3.ZERO
var zone: DangerZone
var _round := 0
var _blow := 0
var _from := Vector3.ZERO
var _lunge := Vector3.ZERO
var _light: FireLight


func _init() -> void:
	title = "The Gatewarden"
	walk_speed = PACE


func dress_kind() -> String:
	return KIND


func is_exposed() -> bool:
	return weak


func _build() -> void:
	colony = get_tree().get_first_node_in_group("colony") as Colony
	if DisplayServer.get_name() == "headless":
		return
	figure = Figure.new()
	_visual.add_child(figure)
	figure.setup(KIND)
	figure.infection = infection
	# His lantern lights the yard round him: you see him come.
	_light = FireLight.fire(1.2)
	_light.position = Vector3(0.0, 2.2, 0.0)
	add_child(_light)


func _tower() -> void:
	crown = Figure.SCALE[KIND] * 83.0
	infection.cleanse_rate = 0.08
	infection.gain_half = 6.0
	infection.gain_multiplier = 1.0
	infection.gain_cap = GUARDED_CAP
	infection.ward_left = 2.0


func _physics_process(delta: float) -> void:
	age += delta
	remaining = maxf(0.0, remaining - delta)
	if not is_beaten:
		_step(delta, lead_rat())
	if is_instance_valid(zone):
		zone.danger_time_left = maxf(remaining, 0.01)
	if figure:
		var t := 1.0 - remaining / maxf(duration, 0.01)
		figure.pose(global_position, heading, age, action, t, clampf(velocity.length() / 3.0, 0.0, 1.0))


func _step(delta: float, lead: Node3D) -> void:
	if lead == null:
		velocity = Vector3.ZERO
		return
	var d := flat_dist(global_position, lead.global_position)
	match action:
		"walk_in":
			if d > 12.0 and age < 8.0:
				approach(lead.global_position, 3.0, delta)
				return
			velocity = Vector3.ZERO
			aim(lead.global_position)
			enter("entrance", 2.2)
			infection.ward_left = 2.2
			has_arrived = true
			arrived.emit()
			return
		"walk":
			if d > NEAR - 1.5:
				approach(lead.global_position, walk_speed, delta)
			else:
				velocity = Vector3.ZERO
				aim(lead.global_position)
			if remaining <= 0.0 and d <= NEAR:
				_strike(lead)
			return
		"dash":
			var t := smoothstep(0.0, 1.0, 1.0 - remaining / duration)
			global_position = _from.lerp(focus, t) + Vector3.UP * global_position.y
		"lunged":
			if duration - remaining < 0.2:
				move_and_collide(_lunge * delta / 0.2)
	velocity = Vector3.ZERO
	if remaining <= 0.0:
		_land(lead)


## The next blow of his round, or, the round done, the opening.
func _strike(lead: Node3D) -> void:
	var rounds: Array = ROUNDS if phase == 1 else ROUNDS_TWO
	var list: Array = rounds[_round % rounds.size()]
	if _blow >= list.size():
		_blow = 0
		_round += 1
		enter("spent", SPENT, true)
		infection.gain_cap = OPEN_CAP
		return
	var move: String = list[_blow]
	_blow += 1
	aim(lead.global_position)
	match move:
		"chop":
			enter("chop", 1.05)
			arc(CHOP)
		"delayed":
			enter("delayed", 1.85)
			arc(CHOP)
		"sweep":
			enter("sweep", 0.95)
			arc(SWEEP)
		"thrust":
			enter("thrust", 0.85)
			arc(THRUST)
		"lantern":
			_from = flat(global_position)
			focus = _from + flat(lead.global_position - _from).limit_length(DASH)
			if not _clear(_from, focus):
				focus = _from
			focus = _inside(focus)
			enter("lantern", 1.15)
			circle(focus, RING + 0.6)


func _land(_lead: Node3D) -> void:
	match action:
		"entrance", "roar":
			enter("walk", 0.4)
		"chop", "delayed":
			_hit(CHOP)
			enter("stuck", 0.6)
		"sweep":
			_hit(SWEEP)
			enter("swept", 0.45)
		"thrust":
			_hit(THRUST)
			_lunge = heading * 2.2
			enter("lunged", 0.6)
		"lantern":
			_from = flat(global_position)
			var keep := zone
			zone = null
			enter("dash", 0.42)
			zone = keep
		"dash":
			clear_zone()
			_burn()
			enter("smashed", 0.75)
		"spent":
			_close()
			enter("walk", 0.3)
		"stuck", "swept", "lunged", "smashed":
			enter("walk", 0.35)


## A blow costs the Colony the few it catches, at most MOST of them; the rest
## are thrown. A lesson must never take every rat, or the yard is lost for good.
func _hit(shape: Array) -> void:
	clear_zone()
	if colony:
		Impact._blow(colony, global_position, shape[0], shape[0] + 1.2, 6.0, _wound(), MOST, heading, shape[1], false)


## A blow that lands takes a third of the Lead Rat.
func _wound() -> float:
	var lead := lead_rat()
	return float(lead.get("max_health")) / 3.0 if lead else 2.0


## The lantern comes down: its oil burns in a ring round him, and the rain puts
## it out (FIRE_TIME).
func _burn() -> void:
	if colony:
		Impact.boom(colony, focus, RING, RING + 2.0, 7.0, _wound(), MOST + 1, false)
	var host := get_parent()
	for i in 10:
		var a := TAU * i / 10.0 + 0.3
		var fp := WeaponComponent.FirePatch.new()
		fp.name = "WardenOil_%d" % i
		fp.setup(_props, 0.95, FIRE_TIME + 0.25 * (i % 3), 0.3, 2.5)
		fp.position = focus + Vector3(cos(a), 0.0, sin(a)) * RING
		host.add_child(fp)
	GameFeel.shake_camera(get_tree(), 0.3)


## Half-bitten, he throws the rats off him and takes up his lantern.
func _on_infection_changed(value: float) -> void:
	if is_beaten or phase != 1 or value < SECOND:
		return
	phase = 2
	_round = 0
	_blow = 0
	_close()
	enter("roar", 1.6)
	infection.ward_left = 1.6
	var here := flat(global_position)
	if colony:
		Impact.boom(colony, here, 0.0, 6.0, 4.5, 0.0, 0)
	var lead := lead_rat()
	if lead and flat_dist(lead.global_position, here) < 6.0:
		lead.call("knockback", here, 3.0)
	GameFeel.shake_camera(get_tree(), 0.4)
	Vfx.play(get_tree(), &"foe_ward", global_position, Vector3.ZERO, 3.6)


func _close() -> void:
	weak = false
	infection.gain_cap = GUARDED_CAP


func _on_bitten(_chunk: float) -> void:
	if is_beaten:
		return
	if weak:
		if figure and age - figure.struck > 0.47:
			figure.struck = age
		return
	# A bite that glances off, shown, so that the player sees why it did nothing.
	var now := RunClock.now_ms()
	if now - _last_deflect_ms >= 320:
		_last_deflect_ms = now
		Vfx.play(get_tree(), &"cleanse_deflect", global_position)


func _on_cleanse_broken() -> void:
	pass


func _on_beaten() -> void:
	clear_zone()
	weak = false
	enter("death", 1.6)
	velocity = Vector3.ZERO
	if _light:
		create_tween().tween_property(_light, "base_energy", 0.0, 1.6)


func enter(pose: String, seconds: float, exposed := false) -> void:
	clear_zone()
	action = pose
	duration = seconds
	remaining = seconds
	weak = exposed


func approach(at: Vector3, speed: float, delta: float) -> void:
	var dir := flat(at - global_position).normalized()
	if dir.length_squared() < 0.01:
		return
	heading = dir
	walk(dir, speed, delta)


func aim(at: Vector3) -> void:
	focus = flat(at)
	var d := flat(focus - global_position)
	if d.length_squared() > 0.01:
		heading = d.normalized()


func arc(shape: Array) -> void:
	zone = world_zone("WardenBlow", global_position)
	zone.set_meta(&"priority_telegraph", true)
	zone.set_arc(global_position, heading, shape[0], shape[1], 0.5, remaining)


func circle(at: Vector3, radius: float) -> void:
	zone = world_zone("WardenLantern", at)
	zone.set_meta(&"priority_telegraph", true)
	zone.set_circle(at, radius, remaining)


func clear_zone() -> void:
	if is_instance_valid(zone):
		zone.retire()
	zone = null


## Kept in the yard he keeps.
func _inside(p: Vector3) -> Vector3:
	if not wander_bounds.has_area():
		return p
	var b := wander_bounds.abs()
	return Vector3(clampf(p.x, b.position.x, b.end.x), p.y, clampf(p.z, b.position.y, b.end.y))


func _exit_tree() -> void:
	clear_zone()
