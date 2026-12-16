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
const SECOND_RING := 1.10
var _second_turn := false
var goal := Vector3.ZERO
var origin := Vector3.ZERO
var helpers: RefCounted
var corpse: Node3D
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
var shots: Array[Node3D] = []
var _torch_from := Vector3.ZERO
const FIRE_SPEED := 14.0
const FIRE_RADIUS := 0.5
## Each fire is drawn (token_meshes.gd "hellfire") as every thrown thing is, larger than life.
const FIRE_DRAWN := 1.7

class Fireball:
	var line: Charge
	var circle: DangerZone
	var from: Vector3
	var travel: float
	var hit := false
	var art: Node3D

	## A flame torn off its tail and left hanging behind it on the line.
	func flame(tree: SceneTree, at: Vector3, _remaining: float) -> void:
		Vfx.play(tree, &"enemy_flame", at - from.direction_to(line.finish) * 0.9 * FIRE_DRAWN, Vector3.ZERO, 1.1)

var _fire: Array[Fireball] = []
var _flight := 0.0
var _caps := PackedVector3Array()
var move := ""
var forced := ""  # One playground turn. "strike" asks for the original blow.
var drawn: String
var acting := ""  # The last warning, even after _recover swaps the kinds.
var rest := 0.0
# Count turns separately, including when alternating with another kind.
var _bowl_next := false
var _thrust_next := false
var _hurl_next := false
var _crossed := 0
var _hurl_hit := false
var _prop: Marks.Token
var _prop_beat := -1
var _sack_from := Vector3.ZERO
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
	drawn = kind

func walk(slow: float) -> void:
	if phase != "approach" or rest > 0.0:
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

func _choose(distance: float) -> String:
	match kind:
		"Butcher": return "chop" if distance <= 3.2 else ""
		"Leper": return "embrace" if distance <= 3.5 else ""
		"Sexton": return "coffin" if distance <= 4.0 else ""
		"Midwife": return "cup" if distance <= 3.0 else ""
		"Miller":
			_bowl_next = not _bowl_next
			return "" if _bowl_next else "bowl"
		"Knight":
			_thrust_next = not _thrust_next
			return "" if _thrust_next else "thrust"
		"Torchbearer":
			if distance > 4.5:
				_hurl_next = not _hurl_next
				return "" if _hurl_next else "hurl"
		"Houndmaster":
			hound_turn += 1
			if hound_turn % 3 == 0:
				return "dogs"
			return "bite" if distance <= 4.0 else "fire"
	return ""


func _warn(to: Vector3) -> void:
	acting = kind
	origin = person.position
	goal = origin + to
	var dir := to.normalized() if to.length_squared() > 0.01 else Vector3.FORWARD
	person.yaw = atan2(dir.x, dir.z)
	person.velocity = Vector3.ZERO
	left = KINDS[kind][5]
	move = _choose(to.length())
	if forced == "strike":
		if kind != "Houndmaster":
			move = ""
	elif forced != "":
		move = forced
	forced = ""
	match move:
		"chop":
			goal = origin + dir * 2.2
			_circle(goal, 1.4)
		"embrace":
			goal = origin + to.limit_length(3.0)
			_circle(goal, 1.6)
		"coffin":
			goal = origin + dir * 2.6
			_circle(goal, 1.9)
		"cup":
			left = 0.80
			goal = origin + dir * 2.0
			_circle(goal, 1.8)
		"bowl":
			left = 1.20
			goal = origin + dir * 7.5
			for i in 4:
				_circle(origin + dir * (1.5 + 2.0 * i), 1.3)
		"thrust":
			left = 0.80
			for i in 3:
				_circle(origin + dir * (1.8 * (i + 1)), 1.0)
		"hurl":
			_hurl_hit = false
			_circle(goal, 1.5)
			# It leaves his left hand over his head as the throw comes through
			# (torchbearer_meshes.gd, "throw_hold1" to "throw"), on the page as
			# elites/stage.gd stands him: turned no further than FAR, leaned back LEAN.
			var turned := wrapf(person.yaw, -PI, PI)
			if absf(turned) > 0.7:
				turned = signf(turned) * remap(absf(turned), 0.7, PI, 0.7, 1.25)
			_brand(origin + Basis(Vector3.RIGHT, -0.46) * Basis(Vector3.UP, turned) * (Vector3(0.6, 3.9, 0.5) * 1.14))
		"dogs":
			goal = rites.crowd.free_spot(origin + dir * 2.4)
			_circle(goal, 2.35)
		"bite":
			left = 0.72
			for head in range(-1, 2):
				_circle(origin + dir.rotated(Vector3.UP, head * 0.84) * 2.1, 1.93)
		"fire":
			_warn_fire(dir, to.length())
		_:
			_original(to, dir)
	person.warned = left
	phase = "warning"


func _original(to: Vector3, dir: Vector3) -> void:
	match kind:
		"Sexton":
			goal = rites.crowd.free_spot(origin + dir * 1.8)
			corpse = null
			var nearest := 4.0 * 4.0
			for meal: Node3D in rites.crowd._meals:
				var distance := origin.distance_squared_to(meal.position)
				if meal.meals_left > 0 and distance <= nearest:
					corpse = meal
					goal = meal.position
					nearest = distance
			_face_pit()
			_circle(goal, 2.25)
		"Butcher", "Torchbearer":
			goal = origin + dir * clampf(to.length(), 2.0, 7.0)
			for i in 4:
				_circle(origin.lerp(goal, (i + 1.0) / 4.0), 1.42 if kind == "Butcher" else 1.30)
		"Midwife":
			_circle(goal, 2.35)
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


## The phase stays "warning" when the first ring falls.
func ring_time() -> float:
	var first: float = KINDS["Miller"][5]
	return first + (SECOND_RING - left) if _second_turn else first - left


func _face_pit() -> void:
	var ahead := goal - person.position
	if not ahead.is_zero_approx():
		person.yaw = atan2(ahead.x, ahead.z)


func _warn_fire(dir: Vector3, distance: float) -> void:
	const Play := preload("res://scripts/modes/endless/elites/play.gd")
	const Hound := Play.KINDS.Houndmaster
	# Match the held spit drawing's turn and lean (elites/stage.gd).
	var yaw := wrapf(person.yaw, -PI, PI)
	if absf(yaw) > 0.7:
		yaw = signf(yaw) * remap(absf(yaw), 0.7, PI, 0.7, Play.FAR.Houndmaster)
	var turn := Basis(Vector3.RIGHT, -0.46) * Basis(Vector3.UP, yaw)
	var side := dir.cross(Vector3.UP)
	_flight = 0.0
	_caps.resize(2)
	for i in 3:
		var head: Array = Hound.POSES.spit.heads[i]
		var ball := Fireball.new()
		ball.from = origin + turn * (head[0] + head[1] * 0.45) * Hound.GROW * Play.SIZE.Houndmaster
		if drawn != kind: # An Anointed borrowing fire has no jaws.
			ball.from = origin + Vector3.UP * 1.6 - side * (1 - i) * 0.72
		var order := 1 - i if drawn == kind and side.dot(turn.x) > 0 else i - 1
		_circle(goal + side * order * (1.4 + distance * 0.18), 1.48)
		ball.circle = marks.back()
		ball.line = Charge.new()
		ball.line.start = Vector3(ball.from.x, 0, ball.from.z)
		ball.line.finish = ball.circle.danger_center
		ball.line.direction = ball.line.start.direction_to(ball.line.finish)
		ball.line.mark(person, FIRE_RADIUS, left)
		ball.travel = ball.from.distance_to(ball.line.finish) / FIRE_SPEED
		_flight = maxf(_flight, ball.travel)
		_fire.append(ball)


func _fly_fire(delta: float) -> void:
	var elapsed := _flight - left
	var lead: Node3D = rites.lead
	var colony: Colony = rites.colony
	for i in range(_fire.size() - 1, -1, -1):
		var ball := _fire[i]
		var end := ball.circle.danger_center
		var landed := elapsed >= ball.travel
		var at := ball.from.move_toward(end, elapsed * FIRE_SPEED)
		var before := ball.from.move_toward(end, maxf(0.0, elapsed - delta) * FIRE_SPEED)
		before.y = 0.0
		var ground := Vector3(at.x, 0, at.z)
		# Sweep the whole step, including the two round caps.
		if colony.sim.rat_count():
			colony.kill_followers_in_lane(before, ground, FIRE_RADIUS)
			_caps[0] = before
			_caps[1] = ground
			colony.kill_followers_in_circles(_caps, FIRE_RADIUS)
		if not ball.hit and lead.can_take_hit():
			var near := Geometry3D.get_closest_point_to_segment(lead.position, before, ground)
			var touches := DangerZone.circle_contains(near, FIRE_RADIUS, lead.damage_point(near))
			if touches or (landed and ball.circle.danger_contains(lead.damage_point(end))):
				ball.hit = true
				lead.hit(1.0, near if touches else end, _cause(), person)
		if landed:
			colony.kill_followers_in_circle(end, ball.circle.danger_radius)
			_land(end, 0.48, ball.line.direction)
			Vfx.play(rites.get_tree(), &"hellfire", end, Vector3.ZERO, ball.circle.danger_radius)
			Vfx.mark(rites.get_tree(), &"scorch", end, randf() * TAU, ball.circle.danger_radius, 4.0)
			if is_instance_valid(ball.art):
				ball.art.queue_free()
			ball.line.retire()
			ball.circle.retire()
			marks.erase(ball.circle)
			_fire.remove_at(i)
		else:
			ball.circle.danger_time_left = ball.travel - elapsed
			ball.line._warn(ground, ball.travel - elapsed)
			var beat := floori(elapsed * 12.0)
			if beat != floori((elapsed - delta) * 12.0):
				if beat % 2 == 1:
					ball.flame(rites.get_tree(), at, ball.travel - elapsed)
				_draw_fire(ball, at, beat + i)
			elif is_instance_valid(ball.art):
				ball.art.global_position = at
	if _fire.is_empty():
		_recover()


## A fire's drawing at `at`, the `beat`th of its flight: faced square to the page and
## turned in it the way the fire flies, so that its tail trails along its line.
func _draw_fire(ball: Fireball, at: Vector3, beat: int) -> void:
	if DisplayServer.get_name() == "headless":
		return
	const Tokens := preload("res://scripts/modes/endless/bosses/token_meshes.gd")
	if not is_instance_valid(ball.art):
		ball.art = Marks.token(person, "hellfire0", FIRE_DRAWN)
	else:
		Marks.redraw(ball.art, "hellfire%d" % (beat % 3))
	var lean := Tokens.HELL_LEAN
	var way := ball.from.direction_to(ball.line.finish)
	var across := way.x
	var up := way.y * cos(lean) - way.z * sin(lean)
	ball.art.global_basis = Basis(Vector3(0.0, sin(lean), cos(lean)), atan2(up, across))
	ball.art.global_position = at


func _brand(at: Vector3) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_torch_from = at
	var shot := Marks.token(person, "torch_brand", 1.0)
	shot.global_position = at
	shot.hide()
	shots.append(shot)


func _fly() -> void:
	var u := clampf(1.0 - left / 0.6, 0.0, 1.0)
	if u > 0.0:
		shots[0].show()
		shots[0].scale = Vector3.ONE * 1.6
		shots[0].global_position = Marks.toss(_torch_from, marks[0].danger_center, u, 4.5)


func _roll() -> void:
	var u := clampf(1.0 - left / 0.5, 0.0, 1.0)
	var at := origin.lerp(goal, u)
	var distance := origin.distance_squared_to(at)
	while _crossed < marks.size():
		if u < 1.0 and distance < origin.distance_squared_to(marks[_crossed].danger_center):
			break
		Vfx.play(rites.get_tree(), &"stomp", marks[_crossed].danger_center)
		_crossed += 1
	if not _prop:
		return
	var beat := floori(u * 6.0)
	if beat != _prop_beat:
		Marks.redraw(_prop, "sack%d" % (beat % 2))
		_prop_beat = beat
	var axis := Vector3.UP.cross(goal - origin).normalized()
	# Only the drawing starts ahead. Join the old roll at the second circle,
	# keeping the prints above on the original clock from his feet.
	var centre := at + Vector3.UP
	var second_mark := marks[1].danger_center
	if distance < origin.distance_squared_to(second_mark):
		centre = _sack_from.lerp(second_mark + Vector3.UP, origin.distance_to(at) / origin.distance_to(second_mark))
	_prop.global_transform = Transform3D(Basis(axis, 7.5 * u / 0.6), centre)


func tick(delta: float) -> void:
	defence.step(delta, rites.colony, person.position, rites.lead.position, KINDS[kind][4])
	left -= delta
	rest = maxf(0.0, rest - delta)
	if phase == "warning":
		if kind == "Sexton" and move == "":
			_face_pit()
		if not shots.is_empty():
			_fly()
		for ball in _fire:
			ball.line.danger_time_left = maxf(0.0, left)
		for mark in marks:
			mark.danger_time_left = maxf(0.0, left)
		if left <= 0.0:
			_strike()
	elif phase == "charge":
		var duration := 0.25 if move == "embrace" else 0.34
		person.position = origin.lerp(goal, clampf(1.0 - left / duration, 0.0, 1.0))
		if trail:
			trail.follow(marks[0], rites.lead, origin, goal, person.position, marks[0].danger_radius, 0.29)
		if left <= 0.0:
			if trail:
				_land(goal, 0.12, (goal - origin).normalized())
				Vfx.play(rites.get_tree(), &"stomp", goal)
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
		if move == "fire":
			_fly_fire(delta)
			return
		if move == "bowl":
			_roll()
			if left <= 0.0:
				_recover()
			return
		if move == "hurl":
			var beat := floori((2.5 - left) * 12.0)
			if _prop and beat != _prop_beat:
				Marks.redraw(_prop, "fire%d" % (beat % 3))
				_prop_beat = beat
		elif kind == "Torchbearer":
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
	if move == "fire":
		phase = "hazard"
		left = _flight
		for i in _fire.size():
			var ball := _fire[i]
			ball.circle.danger_time_left = ball.travel
			ball.line.danger_time_left = ball.travel
			_draw_fire(ball, ball.from, i)
		return
	if move != "" and kind != "Houndmaster":
		_hurt()
		match move:
			"embrace":
				phase = "charge"
				left = 0.25
			"bowl":
				phase = "hazard"
				left = 0.5
				_crossed = 0
				if DisplayServer.get_name() != "headless":
					_prop = Marks.token(person, "sack0", 1.0)
					_sack_from = rites.crowd.elite_art.bowl_hands(self)
				_roll()
			"hurl":
				phase = "hazard"
				left = 2.5
				pulse = 0.75
				marks[0].danger_time_left = -1.0
				for shot in shots:
					shot.queue_free()
				shots.clear()
				if DisplayServer.get_name() != "headless":
					_prop = Marks.token(person, "fire0", 1.0)
					_prop.global_position = marks[0].danger_center
			_:
				_recover()
		return
	# The cloud and sweep hurt on the first hazard tick, as before.
	if kind not in ["Torchbearer", "Leper"]:
		_hurt()
	match kind:
		"Miller":
			if not _second_turn:
				# The millstone turns twice, the second blow reaches further.
				clear()
				_second_turn = true
				left = SECOND_RING
				person.warned = left
				_circle(origin, 5.2)
				return
			_second_turn = false
		"Butcher":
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
			if move != "dogs":
				_recover()
				return
			for i in 2:
				if rites.scene.prey.creatures.filter(func(c): return c.has_meta("kennel")).size() >= 6:
					break
				var dog: Node3D = rites.scene.prey._put("dog", goal, 0.8)
				if dog:
					dog.set_meta("kennel", true)
		"Knight":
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
	var zone := marks[0]
	if marks.size() > 1:
		var centres := PackedVector3Array()
		for mark in marks:
			centres.append(mark.danger_center)
		colony.kill_followers_in_circles(centres, zone.danger_radius)
	elif zone.arc_half > 0.0:
		colony.kill_followers_in_arc(zone.danger_center, zone.arc_dir, zone.danger_radius, zone.arc_half, zone.arc_feet)
	else:
		colony.kill_followers_in_circle(zone.danger_center, zone.danger_radius)
	# Fire still catches late entrants on its pulses, but one hurl can
	# wound the Lead Rat only once. The original sweep keeps all its ticks.
	if lead_live and (move != "hurl" or not _hurl_hit):
		for mark in marks:
			if mark.danger_contains(lead.damage_point(mark.danger_center)):
				var before: float = lead.health
				lead.hit(1.0, mark.danger_center, _cause(), person)
				if move == "hurl" and lead.health < before:
					_hurl_hit = true
				break
	if opening:
		_impact(zone)
	elif move == "":
		Vfx.play(rites.get_tree(), &"torch_impact" if kind == "Torchbearer" else &"stomp", zone.danger_center)


func _cause() -> String:
	if kind == "Houndmaster":
		return "hound_" + move
	if move != "":
		return kind.to_snake_case() + "_" + move
	match kind:
		"Knight": return "knight_arc"
		"Butcher": return "butcher_charge"
	return kind.to_snake_case()


func _land(at: Vector3, weight: float, dir := Vector3.ZERO) -> void:
	Impact.land(rites.lead, at, weight, dir)
	Impact.jolt(rites.lead, at, weight * 2.0)


func _impact(zone: DangerZone) -> void:
	var tree := rites.get_tree()
	var at := zone.danger_center
	var dir := (goal - origin).normalized()
	match move:
		"chop", "coffin", "cup", "embrace":
			_land(at, 0.28, dir)
			Vfx.play(tree, &"stomp", at)
		"bowl", "thrust":
			_land(at, 0.28, dir)
			if move == "bowl":
				Vfx.play(tree, &"foe_blow", at, dir, zone.danger_radius)
		"hurl", "bite":
			_land(at, 0.28, dir)
			for mark in marks:
				var centre := mark.danger_center
				if move == "bite":
					Vfx.play(tree, &"jaws", centre, centre - origin, mark.danger_radius)
				else:
					Vfx.play(tree, &"torch_impact", centre, Vector3.ZERO, mark.danger_radius)
					Vfx.mark(tree, &"scorch", centre, randf() * TAU, mark.danger_radius * 0.75, 4.0)
		_:
			match kind:
				"Knight":
					_land(origin + zone.arc_dir * 3.2, 0.32, zone.arc_dir)
					Vfx.play(tree, &"broom", origin, zone.arc_dir, zone.danger_radius, rad_to_deg(2.0 * zone.arc_half))
				"Miller":
					var weight := 0.46 if _second_turn else 0.34
					Impact.shake(rites.lead, origin, weight)
					Impact.jolt(rites.lead, origin, weight * 2.0)
					Vfx.play(tree, &"foe_blow", origin, Vector3.ZERO, zone.danger_radius)
				"Butcher":
					_land(at, 0.18, dir)
					Vfx.play(tree, &"stomp", at)
				"Torchbearer":
					_land(at, 0.23, dir)
					Vfx.play(tree, &"torch_impact", at)
				_:
					_land(at, 0.18)
					Vfx.play(tree, &"stomp", at)
					if kind == "Sexton":
						Vfx.play(tree, &"ward_swing", at, dir, 0.65, 0.0, PI)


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
	const Play := preload("res://scripts/modes/endless/elites/play.gd")
	rest = Play.rows(drawn, "after", move).back()[0]
	person.velocity = Vector3.ZERO
	clear()
	phase = "approach"
	if second != "":
		var was := kind
		kind = second
		second = was
	left = float(KINDS[kind][6]) * 0.86

func clear(_retire := false) -> void:
	trail = null
	if _prop:
		_prop.queue_free()
		_prop = null
	_prop_beat = -1
	for shot in shots:
		shot.queue_free()
	shots.clear()
	for ball in _fire:
		ball.line.retire()
		if is_instance_valid(ball.art):
			ball.art.queue_free()
	_fire.clear()
	for mark in marks:
		mark.retire()
	marks.clear()
