extends RefCounted
## The Crowd and the doors of the town. Some who run reach one, tumble in and
## shut it, barred where the rats are close behind. Later they look out again,
## and some have found a weapon in there.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const AT_DOORS := 14            # on their way in at once
const INSIDE := 60              # hidden at once
const SEEK_REACH := 11.0
const FLEEING_SEEK_REACH := 14.0
const SHELTER_SPEED := 3.9
const FLEEING_SHELTER_SPEED := 4.4
const IN_TIME := 0.42
const PEEK_TIME := 0.75
const OUT_TIME := 0.5
const BAR_TIME := 12.0
const RATS_CLOSE := 6.5

var crowd: Node
var inside: Array[Person] = []
var entered := 0
var came_out := 0
var barred := 0

var _crossing: Array[Person] = []
var _houses: Array[House] = []
var _look_left := 0.0
var _heading_in := 0


func setup(owner_crowd: Node) -> void:
	crowd = owner_crowd


func tick(delta: float) -> void:
	_look_left -= delta
	if _look_left <= 0.0:
		_look_left = 0.7
		_look()
	for i in range(_crossing.size() - 1, -1, -1):
		var p := _crossing[i]
		if p.state != Person.STEP:
			_crossing.remove_at(i)      # died on the step
		elif not is_instance_valid(p.door) or p.door.fallen:
			_crossing.remove_at(i)
			p.door = null
			p.state = Person.PANIC
			p.wait = 0.0
		else:
			p.wait -= delta
			_cross(p, i)
	for i in range(inside.size() - 1, -1, -1):
		var p := inside[i]
		p.hidden_left -= delta
		if not is_instance_valid(p.door):
			inside.remove_at(i)
			p.door = null
			crowd.forget_hidden(p)
		elif p.door.fallen:
			inside.remove_at(i)
			var killer: StringName = p.door.get_meta("fell_by", &"colony")
			_give_up(p)
			crowd.bring_back(p)
			p.infection.bite(1000.0, 0.0, killer)
		elif p.hidden_left <= 0.0:
			_peek(p, i)


func _look() -> void:
	_houses.clear()
	_heading_in = 0
	for p: Person in crowd.people:
		if p.state == Person.SHELTER:
			_heading_in += 1
	for node: Node in crowd.get_tree().get_nodes_in_group("houses"):
		var house := node as House
		if house and not house.is_dead_house() and house.door_position.distance_squared_to(crowd.lead.position) < 1600.0:
			_houses.append(house)


## A door near enough, not on the far side of what they run from.
func seek(p: Person) -> bool:
	if _heading_in >= AT_DOORS or inside.size() >= INSIDE or p.hostile() or p.infection.value > 55.0:
		return false
	var fleeing := p.fleeing_role()
	if fposmod(p.seed_value * 7.3, 1.0) > (0.72 if fleeing else 0.55):
		return false
	var reach := FLEEING_SEEK_REACH if fleeing else SEEK_REACH
	var best: House = null
	var best_score := reach
	var danger: Vector3 = crowd.minds.threat
	for house in _houses:
		if not is_instance_valid(house) or house.fallen or house.is_barred():
			continue
		var at := house.door_position
		var far := at.distance_to(p.position)
		# They must be there well before the rats, and not run through them.
		var theirs := at.distance_to(danger)
		if far > reach or theirs < far * 0.9 + 1.5:
			continue
		if (at - p.position).dot(danger - p.position) > 0.35 * far * danger.distance_to(p.position):
			continue
		if far < best_score:
			best_score = far
			best = house
	if best == null:
		return false
	_heading_in += 1
	p.state = Person.SHELTER
	p.door = best
	p.wait = 4.5
	return true


func approach(p: Person, slow: float) -> void:
	if not is_instance_valid(p.door) or p.door.fallen or p.wait <= 0.0:
		_give_up(p)
		return
	var at := p.door.door_position
	var far := Vector2(at.x - p.position.x, at.z - p.position.z).length()
	if p.door.is_barred():
		# Too late: they beat on it and run on.
		if far < 1.4:
			p.door.rattle_door()
			p.velocity = Vector3.ZERO
			p.wait = 0.0
			return
		_give_up(p)
		return
	if far < 1.1:
		p.state = Person.STEP
		p.inward = true
		p.velocity = Vector3.ZERO
		p.spot = p.position
		p.wait = IN_TIME
		p.door.open_door(IN_TIME + 0.15)
		_crossing.append(p)
		return
	var pace := FLEEING_SHELTER_SPEED if p.fleeing_role() else SHELTER_SPEED
	p.velocity = crowd.minds.steer(p, at, pace * slow) if far > 1.0 else (at - p.position).normalized() * 3.0


func _give_up(p: Person) -> void:
	p.door = null
	p.state = Person.PANIC
	p.wait = 0.0
	p.flee_wait = 0.0
	p.seed_value += 0.11            # another time they may try another door


func _cross(p: Person, i: int) -> void:
	var house := p.door
	var out := house.door_position
	var within := house.inside_position()
	if p.inward:
		var t := clampf(1.0 - p.wait / IN_TIME, 0.0, 1.0)
		p.position = p.spot.lerp(within, t)
		p.yaw = atan2(-house.door_normal.x, -house.door_normal.z)
		if p.wait > 0.0:
			return
		_crossing.remove_at(i)
		var rats := int(crowd.colony.query_crowd(out, RATS_CLOSE).count)
		house.shut_door(rats > 0)
		if rats > 0:
			house.bar_door(BAR_TIME)
			barred += 1
		entered += 1
		p.hidden_left = crowd.dice.randf_range(7.0, 15.0) if rats == 0 else crowd.dice.randf_range(BAR_TIME, BAR_TIME + 8.0)
		p.state = Person.AWAY
		crowd.tuck_away(p)
		inside.append(p)
		return
	# A look round the door first; then out, or back in.
	if p.wait > OUT_TIME:
		p.position = within.lerp(out, 0.46 * smoothstep(0.2, 0.36, PEEK_TIME + OUT_TIME - p.wait))
		p.yaw = atan2(house.door_normal.x, house.door_normal.z) + (0.7 if int(p.wait * 5.0) % 2 else -0.7)
		if int(crowd.colony.query_crowd(out, 4.0).count) > 0 and p.prop == "":
			_crossing.remove_at(i)
			house.shut_door(true)
			house.bar_door(BAR_TIME)
			p.hidden_left = crowd.dice.randf_range(BAR_TIME, BAR_TIME + 6.0)
			p.state = Person.AWAY
			crowd.tuck_away(p)
			inside.append(p)
		return
	p.position = within.lerp(out, lerpf(1.0, 0.46, clampf(p.wait / OUT_TIME, 0.0, 1.0)))
	p.yaw = atan2(house.door_normal.x, house.door_normal.z)
	if p.wait > 0.0:
		return
	_crossing.remove_at(i)
	house.shut_door()
	p.door = null
	p.spot = out + house.door_normal * 1.5
	p.velocity = house.door_normal * 1.2
	if p.fleeing_role():
		p.flee_wait = 0.8
		p.wait = 0.0
	else:
		p.wait = 0.8
	p.state = Person.MILL
	if p.prop != "" and not p.fleeing_role():
		crowd.minds.arm(p)


func _peek(p: Person, i: int) -> void:
	var house := p.door
	var out := house.door_position
	if crowd.people.size() >= crowd.CAP or int(crowd.colony.query_crowd(out, 7.0).count) > 0 or house.is_barred():
		p.hidden_left = crowd.dice.randf_range(1.5, 3.5)
		return
	if not crowd.view.grow(20.0).has_point(Vector2(out.x, out.z)):
		inside.remove_at(i)
		p.door = null
		crowd.forget_hidden(p)
		return
	inside.remove_at(i)
	came_out += 1
	p.position = house.inside_position()
	p.velocity = Vector3.ZERO
	p.inward = false
	p.state = Person.STEP
	p.wait = PEEK_TIME + OUT_TIME
	if p.prop == "" and not p.fleeing_role() and crowd.scene.director.elapsed > 90.0 and crowd.hostiles < crowd.hostile_cap() and crowd.dice.randf() < 0.3:
		p.prop = "fork"
	house.open_door(PEEK_TIME + OUT_TIME + 0.1)
	crowd.bring_back(p)
	_crossing.append(p)


## Everyone indoors when their Band is forgotten stays there for good.
func clear() -> void:
	for p in inside:
		p.door = null
	inside.clear()
