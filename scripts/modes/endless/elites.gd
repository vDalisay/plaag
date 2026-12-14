extends RefCounted
## One wearer, its warned attack and any followers it called.
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Impact := preload("res://scripts/game/impact.gd")
const Charge := preload("res://scripts/modes/endless/bosses/charge_lane.gd")
## Family, borrowed figure and prop, size, cast distance, warning and recovery.
const KINDS := {
	"Butcher": ["Frenzy", "carpenter", "hunter", 1.65, 7.0, 0.9, 3.2],
	"Leper": ["Contagion", "flagellant", "cross", 1.55, 7.0, 1.2, 4.5],
	"Sexton": ["Carrion", "sweeper", "fork", 1.60, 10.0, 1.4, 5.0],
	"Midwife": ["Brood", "washerwoman", "standard", 1.55, 5.0, 0.72, 2.4],
	"Miller": ["Glutton", "baker", "", 1.80, 4.0, 1.15, 3.0],
	"Knight": ["Frenzy", "town_guard", "standard", 1.70, 4.8, 0.7, 2.2],
	"Houndmaster": ["Brood", "lantern_watchman", "hunter", 1.60, 11.0, 1.1, 3.2],
	"Torchbearer": ["Contagion", "lantern_watchman", "torch", 1.65, 7.0, 1.0, 4.6],
}

var defence := preload("res://scripts/modes/endless/defence.gd").new()
var rites: Node
var person: Person
var kind: String
var marks: Array[DangerZone] = []
var phase := "approach"
var left := 0.6
var pulse := 0.0
var _second_turn := false
var goal := Vector3.ZERO
var origin := Vector3.ZERO
var helpers: RefCounted
var corpse: Node3D
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
var shots: Array[Node3D] = []
var muzzles: Array[Vector3] = []
var hound_move := ""
## The fires' trail is laid at twelve drawings a second.
var _flight_beat := -1
var hound_turn := 0
var casts := 0
var trail: Charge.Trail
## An Anointed carries a second kind's attack: after each blow the two change
## places, so the next is the other's. Drawn always as the first (elites/stage.gd).
var second := ""

func _init(host: Node, wearer: Person, name_: String) -> void:
	rites = host
	person = wearer
	kind = name_

func walk(slow: float) -> void:
	if phase != "approach":
		person.velocity = Vector3.ZERO
		return
	var target: Vector3 = rites.lead.position
	var to := target - person.position
	var range_: float = KINDS[kind][4]
	var seen: bool = to.length() <= range_ and rites.colony.clear_line(person.position, target)
	# In reach but behind a corner or a stone, it walks on round it until it sees the Lead Rat.
	person.velocity = Vector3.ZERO if seen and to.length() <= range_ * 0.96 else rites.crowd.minds._approach(person, target, to.length(), rites.lead.max_speed * slow)
	if left <= 0.0 and seen:
		_warn(to if kind == "Houndmaster" else defence.target(target) - person.position)

func _circle(at: Vector3, radius: float) -> void:
	var mark := DangerZone.new()
	mark.set_meta(&"priority_telegraph", true)
	rites.add_child(mark)
	mark.set_circle(at, radius, left)
	mark.activate()
	marks.append(mark)

func _warn(to: Vector3) -> void:
	origin = person.position
	goal = origin + to
	var dir := to.normalized() if to.length_squared() > 0.01 else Vector3.FORWARD
	person.yaw = atan2(dir.x, dir.z)
	person.velocity = Vector3.ZERO
	left = KINDS[kind][5]
	match kind:
		"Sexton":
			goal = defence.target(rites.crowd.free_spot(origin + dir * 1.8))
			corpse = null
			var nearest := 0.0 if defence.knot.is_finite() else 64.0
			for meal: Node3D in rites.crowd._meals:
				var distance := origin.distance_squared_to(meal.position)
				if meal.meals_left > 0 and distance < nearest:
					corpse = meal
					goal = meal.position
					nearest = distance
			_circle(goal, 2.25)
		"Butcher", "Torchbearer":
			goal = origin + dir * clampf(to.length(), 2.0, 7.0)
			for i in 4:
				_circle(origin.lerp(goal, (i + 1.0) / 4.0), 1.42 if kind == "Butcher" else 1.30)
		"Midwife":
			_circle(goal, 2.35)
		"Houndmaster":
			hound_turn += 1
			if hound_turn % 3 == 0:
				hound_move = "dogs"
				goal = rites.crowd.free_spot(origin + dir * 2.4)
				_circle(goal, 2.35)
			elif to.length() <= 4.0:
				hound_move = "bite"
				left = 0.72
				for head in range(-1, 2):
					_circle(origin + dir.rotated(Vector3.UP, head * 0.84) * 2.1, 1.93)
			else:
				hound_move = "fire"
				var side := dir.cross(Vector3.UP)
				for head in range(-1, 2):
					muzzles.append(origin + Vector3.UP * 1.6 + side * head * 0.72)
					_circle(goal + side * head * (1.4 + to.length() * 0.18), 1.48)
					if DisplayServer.get_name() != "headless":
						var shot := Marks.token(person, "brand", 1.0)
						shot.global_position = muzzles.back()
						shots.append(shot)
		"Knight":
			var mark := DangerZone.new()
			mark.set_meta(&"priority_telegraph", true)
			rites.add_child(mark)
			mark.set_arc(origin, dir, 4.8, 1.03, 0.65, left)
			mark.activate()
			marks.append(mark)
		"Miller":
			_circle(origin, 4.1)
		"Leper":
			_circle(goal, 3.05)
		_:
			goal = defence.target(rites.crowd.free_spot(origin + dir * 2.4))
			_circle(goal, 2.35)
	person.warned = left
	phase = "warning"

func tick(delta: float) -> void:
	defence.step(delta, rites.colony, person.position, rites.lead.position, KINDS[kind][4])
	left -= delta
	if phase == "warning":
		if not shots.is_empty():
			var u := clampf(1.0 - left / 0.78, 0.0, 1.0)
			# Each head's fire burns behind it as it flies.
			var beat := floori((0.78 - left) * 12.0)
			var lay := beat != _flight_beat and u > 0.0
			_flight_beat = beat
			for i in shots.size():
				var was: Vector3 = shots[i].global_position
				shots[i].global_position = muzzles[i].lerp(marks[i].danger_center, u) + Vector3.UP * (4.0 * u * (1.0 - u))
				if lay:
					Vfx.play(rites.get_tree(), &"fireball", shots[i].global_position, shots[i].global_position - was)
		for mark in marks:
			mark.danger_time_left = maxf(0.0, left)
		if left <= 0.0:
			_strike()
	elif phase == "charge":
		person.position = origin.lerp(goal, clampf(1.0 - left / 0.34, 0.0, 1.0))
		trail.follow(marks[0], rites.lead, origin, goal, person.position, marks[0].danger_radius, 0.29)
		if left <= 0.0:
			_recover()
	elif phase == "wall":
		var zone := marks[0]
		var at: Vector3 = rites.lead.position
		# The shield wall holds the same arc it promised, even if the
		# Colony floods back while the Knight is still braced.
		pulse -= delta
		if pulse <= 0.0:
			pulse += 0.55
			rites.colony.kill_followers_in_arc(zone.danger_center, zone.arc_dir, zone.danger_radius, zone.arc_half, zone.arc_feet)
		if zone.danger_contains(at) and not rites.lead.movement.untouchable():
			var outer := origin + (at - origin).normalized() * zone.danger_radius
			var pushed := at.move_toward(outer, 9.0 * delta)
			var street: Vector2 = rites.colony.nav.resolve_xy(Vector2(pushed.x, pushed.z))
			rites.lead.position = Vector3(street.x, at.y, street.y)
		if left <= 0.0:
			_recover()
	elif phase == "hazard":
		if kind == "Torchbearer":
			person.position = origin.lerp(goal, clampf((2.5 - left) / 0.8, 0.0, 1.0))
		var opening := pulse == 0.0
		pulse -= delta
		if pulse <= 0.0:
			pulse = 0.75
			_hurt(opening)
		if left <= 0.0:
			_recover()

func _strike() -> void:
	casts += 1
	# The summoning mark is also the impact of the reinforcements arriving.
	if kind in ["Sexton", "Midwife", "Houndmaster"]:
		_hurt()
	match kind:
		"Miller":
			_hurt()
			if not _second_turn:
				# The millstone turns twice, the second blow reaches further.
				clear()
				_second_turn = true
				left = 1.10
				person.warned = left
				_circle(origin, 5.2)
				return
			_second_turn = false
		"Butcher":
			_hurt()
			trail = Charge.Trail.new()
			phase = "charge"
			left = 0.34
			return
		"Torchbearer", "Leper":
			phase = "hazard"
			left = 2.5
			pulse = 0.0
			for mark in marks:
				mark.danger_time_left = -1.0
			return
		"Sexton":
			if is_instance_valid(corpse) and corpse.is_in_group("corpses") and corpse.position.distance_squared_to(goal) < 1:
				corpse.meals_left = 0
				corpse.eaten = true
				corpse.remove_from_group("corpses")
			_call_people(1, "pilgrim")
		"Midwife":
			_call_people(2, "carpenter")
		"Houndmaster":
			if hound_move != "dogs":
				_recover()
				return
			for i in 2:
				if rites.scene.prey.creatures.filter(func(c): return c.has_meta("kennel")).size() >= 6:
					break
				var dog: Node3D = rites.scene.prey._put("dog", goal, 0.8)
				if dog:
					dog.set_meta("kennel", true)
		_:
			_hurt()
			if kind == "Knight":
				phase = "wall"
				pulse = 0.55
				left = 1.6
				marks[0].danger_time_left = -1.0
				return
	_recover()

func _hurt(opening := true) -> void:
	# Several overlapping trail marks are one blow to each rat.
	# Elite attacks kill every non-Lead Colony rat caught inside immediately.
	var colony: Colony = rites.colony
	var lead: Node3D = rites.lead
	var lead_live: bool = is_instance_valid(lead) and not lead.get("is_dead") and not lead.get("is_hidden")
	var attack := kind.to_snake_case()
	match kind:
		"Knight": attack = "knight_arc"
		"Butcher": attack = "butcher_charge"
		"Houndmaster": attack = "hound_" + hound_move
	if marks.size() == 1:
		var zone := marks[0]
		if zone.arc_half > 0.0:
			colony.kill_followers_in_arc(zone.danger_center, zone.arc_dir, zone.danger_radius, zone.arc_half, zone.arc_feet)
		else:
			colony.kill_followers_in_circle(zone.danger_center, zone.danger_radius)
		if lead_live and zone.danger_contains(lead.damage_point(zone.danger_center)):
			lead.hit(1.0, zone.danger_center, attack, person)
		if kind == "Knight":
			Impact.land(lead, origin + zone.arc_dir * 3.2, 0.32, zone.arc_dir)
			Vfx.play(rites.get_tree(), &"broom", origin, zone.arc_dir, zone.danger_radius, rad_to_deg(2.0 * zone.arc_half))
		elif kind == "Miller":
			Impact.shake(lead, origin, 0.46 if _second_turn else 0.34)
			Vfx.play(rites.get_tree(), &"foe_blow", origin, Vector3.ZERO, zone.danger_radius)
		else:
			# One burst when a hazard opens, never on its recurring damage ticks.
			if opening:
				Impact.land(lead, zone.danger_center, 0.18)
			Vfx.play(rites.get_tree(), &"stomp", zone.danger_center)
		return
	var centres := PackedVector3Array()
	for mark in marks:
		centres.append(mark.danger_center)
	colony.kill_followers_in_circles(centres, marks[0].danger_radius)
	if lead_live:
		for mark in marks:
			if mark.danger_contains(lead.damage_point(mark.danger_center)):
				lead.hit(1.0, mark.danger_center, attack, person)
				break
	if kind == "Torchbearer":
		if opening:
			Impact.land(lead, marks[0].danger_center, 0.23, (goal - origin).normalized())
		Vfx.play(rites.get_tree(), &"torch_impact", marks[0].danger_center)
	elif kind == "Houndmaster":
		# Three heads: three jaws shut on the street, or three fires land and scorch it.
		Impact.land(lead, marks[0].danger_center, 0.28, (goal - origin).normalized())
		for mark in marks:
			var at: Vector3 = mark.danger_center
			if hound_move == "bite":
				Vfx.play(rites.get_tree(), &"jaws", at, at - origin, mark.danger_radius)
			else:
				Vfx.play(rites.get_tree(), &"torch_impact", at, Vector3.ZERO, mark.danger_radius)
				Vfx.mark(rites.get_tree(), &"scorch", at, randf() * TAU, mark.danger_radius * 0.75, 4.0)
	else:
		Impact.land(lead, marks[0].danger_center, 0.28, (goal - origin).normalized())

func _call_people(count: int, role: String) -> void:
	var crowd: Node = rites.crowd
	if not helpers or not crowd.bands.has(helpers):
		helpers = crowd.new_band(crowd.default_hostile_kind())
		helpers.roles = [role]
		helpers.roused = true
		helpers.anchor = goal
		helpers.home = goal
		helpers.gain = 0.85 / (1.0 + 0.16 * maxf(0, rites.scene.director.town_minutes() - 1.0))
		crowd.bands.append(helpers)
	for i in mini(count, 5 - helpers.living):
		if crowd.count() >= crowd.CAP:
			break
		helpers.waiting += 1
		var p: Person = crowd.recruit(helpers, crowd.free_spot(goal + Vector3.RIGHT * i), Vector2.ZERO)
		if p.may_fight:
			p.state = Person.CHARGE
			p.task = Person.RATS

func _recover() -> void:
	clear()
	phase = "approach"
	if second != "":
		var was := kind
		kind = second
		second = was
	left = float(KINDS[kind][6]) * 0.86

func clear(_retire := false) -> void:
	trail = null
	for shot in shots:
		shot.queue_free()
	shots.clear()
	muzzles.clear()
	_flight_beat = -1
	for mark in marks:
		mark.retire()
	marks.clear()
