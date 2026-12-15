extends RefCounted
## StreetWalk takes the turns in street_minds.cpp. Keep the area and host
## callbacks here, together with the clocks for the Watch and the street.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const HarbourFolk := preload("res://scripts/modes/endless/harbour_folk.gd")
const PitsFolk := preload("res://scripts/modes/endless/pits_folk.gd")
const FieldFolk := preload("res://scripts/modes/endless/field_folk.gd")
const Paths := preload("res://scripts/modes/endless/crowd_paths.gd")
const Doors := preload("res://scripts/modes/endless/crowd_doors.gd")
const EXPOSED := 7              # followers near the Lead Rat that still cover it
const BRAVE := 0.35             # of fighting market roles, the share that turns on the rats

var _lead: LeadRat
var _colony: Colony
var crowd: Node
var paths := Paths.new()
var doors := Doors.new()
var exposed := false
var exposed_for := 0.0
var threat := Vector3.ZERO      # where the Lead Rat is about to be
var unstuck := 0
var helped_off := 0
var walk := StreetWalk.new()
var _walls: NavField
var _wall_revision := -1
var _cells_left := 0.0
var _look_left := 0.0
var _incoming := PackedVector3Array()


func setup(owner_crowd: Node) -> void:
	crowd = owner_crowd
	_lead = owner_crowd.lead
	_colony = owner_crowd.colony
	paths.walk = walk
	doors.setup(owner_crowd)


func tick(delta: float) -> void:
	# Volleys have already retired the spent patches for this tick. Everyone
	# making a decision now sees the same approaching shafts.
	_incoming.clear()
	for patch: Dictionary in crowd.volleys._patches:
		if patch.left <= 0.9:
			_incoming.append(patch.zone.danger_center)
	var lead := _lead
	threat = lead.position + (lead.velocity as Vector3) * 0.7
	paths.refresh(_colony.nav, lead.position, delta)
	doors.tick(delta)
	_sync_walls()
	_cells_left -= delta
	if _cells_left <= 0.0:
		_cells_left = 0.1
		walk.refresh_cells(crowd.people)
	_look_left -= delta
	if _look_left > 0.0:
		return
	_look_left = 0.2
	var cover := int(_colony.query_crowd(lead.position, 4.5).count) - 1
	var pressed := 0
	for p: Person in crowd.people:
		if p.hostile() and p.position.distance_squared_to(lead.position) < 64.0:
			pressed += 1
	exposed = cover < maxi(EXPOSED, pressed / 3) or bool(lead.get("is_feeding")) and cover < EXPOSED * 2
	exposed_for = exposed_for + 0.2 if exposed else 0.0


func _sync_walls() -> void:
	var nav: NavField = _colony.nav
	if nav != _walls or nav.revision != _wall_revision:
		_walls = nav
		_wall_revision = nav.revision
		if nav.w_cols > 0:
			walk.set_walls_from_native(nav.ops)
		else:
			walk.set_walls(nav._solid, nav.bounds, Vector2i.ZERO, NavField.WALL_CELL)


# These are also used by the hosts of POST and by routs between Crowd ticks.
func steer(p: Person, goal: Vector3, speed: float) -> Vector3:
	return walk.steer(p, goal, speed)


func _approach(p: Person, goal: Vector3, gap: float, speed: float) -> Vector3:
	return walk.approach(p, goal, gap, speed)


func _clear_of_fire(p: Person, pace: float) -> bool:
	return walk.clear_of_fire(p, pace, _incoming, _colony)


func _run(p: Person) -> void:
	_sync_walls()
	walk.flee(p, _lead, _colony, crowd.dice, threat)


func scare(p: Person) -> void:
	_sync_walls()
	walk.scare(p, self)


func _post(p: Person, delta: float, slow: float) -> void:
	p.band.host.post(p, delta, slow)


func _chapel(p: Person) -> void:
	if p.band.host == crowd.abbey:
		p.band.roused = true
		crowd.abbey.enlist(p)


func _blind(p: Person, delta: float, slow: float) -> bool:
	p.blind_left = maxf(0.0, p.blind_left - delta)
	if p.blind_left <= 0.0:
		if p.dropped_prop != "":
			p.prop = p.dropped_prop
			p.dropped_prop = ""
		if p.hostile() and p.state == Person.PANIC:
			p.state = crowd.return_state(p)
	else:
		p.cooldown = maxf(p.cooldown, 0.35)
		p.touch_left = maxf(p.touch_left, 0.35)
		p.wait = 0.0
		p.state = Person.PANIC
		var wobble := sin(crowd._clock * 5.2 + p.seed_value * 3.1) * 1.4
		var yaw := p.yaw + wobble * delta * 3.0
		var dir := Vector3(sin(yaw), 0.0, cos(yaw))
		if not _open(_colony.nav, p.position, dir, 1.4):
			dir = (-dir).rotated(Vector3.UP, p.side * 0.9)
		var base_speed: float = p.band.speed if p.band != null else 3.0
		p.velocity = dir * maxf(1.2, base_speed * 0.42) * slow
		p.yaw = atan2(dir.x, dir.z)
		return true
	return false


func _open(nav: NavField, from: Vector3, dir: Vector3, reach: float) -> bool:
	return not nav.is_blocked_xy(from.x + dir.x * 0.55, from.z + dir.z * 0.55) \
			and not nav.is_blocked_xy(from.x + dir.x * reach, from.z + dir.z * reach)


func _lash(p: Person, goal: Vector3, ahead: Vector3, slow: float) -> void:
	var f_mult: float = crowd.pits.flagellant_speed_mult(p)
	if f_mult > 1.0:
		var rush_goal: Vector3 = goal + ahead * 3.5
		if _colony.nav.is_blocked_xy(rush_goal.x, rush_goal.z):
			rush_goal = goal
		p.velocity = steer(p, rush_goal, p.band.speed * 1.45 * f_mult * slow)
	crowd.pits.try_flagellant_lash(p)


func _field_mill(p: Person, gap: float) -> bool:
	return FieldFolk.is_peasant(p) and crowd.fields.steer_milling_peasant(p, gap)


func _brave(p: Person) -> bool:
	if crowd.fields != null and FieldFolk.is_peasant(p):
		return false
	if not p.may_fight or p.band.style != "market" or crowd.scene.director.elapsed < 75.0 or p.infection.value > 40.0:
		return false
	return fposmod(p.seed_value * 13.7, 1.0) < BRAVE and crowd.hostiles < crowd.hostile_cap()


## A fork off the nearest cart, and they turn round.
func arm(p: Person) -> void:
	if not p.may_fight:
		scare(p)
		return
	if p.prop not in ["fork", "torch"] and not p.band.plated and p.band.kind not in ["guards", "retinue"]:
		crowd.Armour.equip(p.infection, false)
	p.prop = "fork"
	p.task = Person.RATS
	p.state = Person.CHARGE
	p.cooldown = crowd.dice.randf_range(0.2, 0.6)


func _drop(p: Person) -> void:
	# A Fishwife flings her guts as she breaks, whether she runs for a door or the street.
	if crowd.harbour != null and HarbourFolk.is_fishwife(p):
		crowd.harbour.try_fling_gut(p)
	# A Corpse-bearer drops their carried corpse as they break, leaving food behind.
	if crowd.pits != null and PitsFolk.is_corpse_bearer(p):
		crowd.pits.try_drop_corpse(p)


# 1 took the turn, 2 uses the Watch pike ranges, 0 ordinary.
func _area_charge(p: Person, to_lead: Vector3, gap: float, pace: float) -> int:
	if crowd.abbey != null and p.band.kind == "monks" and crowd.abbey.swing_censer(p):
		return 1
	if crowd.harbour != null and HarbourFolk.is_sailor(p):
		if crowd.harbour.steer_sailor(p, to_lead, gap, pace):
			return 1
	if crowd.pits != null and PitsFolk.is_gravedigger(p):
		if crowd.pits.steer_gravedigger(p, to_lead, gap, pace):
			return 1
	if crowd.fields != null:
		if FieldFolk.is_peasant(p) and not crowd.fields.peasant_stands(p.band):
			crowd.fields.break_peasant(p)
			return 1
		if FieldFolk.is_reaper(p):
			if crowd.fields.steer_reaper(p, to_lead, gap, pace):
				return 1
	return 2 if crowd.harbour != null and HarbourFolk.is_watch(p) else 0


# ------------------------------------------------------------------ the retinue
## Round their Exterminator, facing out, and out of his way when he moves.
func _escort(p: Person, slow: float) -> void:
	if not is_instance_valid(p.band.boss) or p.band.boss.get("is_beaten") == true:
		p.task = Person.NOTHING
		scare(p)
		return
	var boss: Node3D = p.band.boss
	var angle := TAU * p.slot.x + 0.25 * sin(crowd.scene.director.elapsed * 0.5)
	var facing := boss.rotation.y
	var out := Vector3(sin(facing + angle), 0, cos(facing + angle))
	var goal := boss.position + out * (4.1 + 0.6 * sin(p.seed_value * 5.0))
	if _colony.nav.is_blocked_xy(goal.x, goal.z):
		goal = boss.position + out * 1.9
	var far := goal.distance_to(p.position)
	p.velocity = steer(p, goal, (3.6 if far < 4.0 else 6.5) * slow)
	if p.velocity.length_squared() < 0.6:
		p.yaw = lerp_angle(p.yaw, atan2(out.x, out.z), 0.3)
	if p.cooldown > 0.0:
		return
	var rats: Dictionary = _colony.query_crowd(p.position, 1.4)
	if int(rats.count) > 0:
		crowd.begin_swing(p, rats.nearest)
