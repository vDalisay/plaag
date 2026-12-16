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
	"Bear": ["Brood", "washerwoman", "standard", 1.55, 5.0, 0.72, 2.4],
	"Manticore": ["Glutton", "baker", "", 1.80, 8.0, 1.15, 3.0],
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
const Play := preload("res://scripts/modes/endless/elites/play.gd")
const LUNGE := 3.0
const BETWEEN := 0.4
const STEP := 0.16
const THRUST := 0.8
const SPRING := 0.42
## Where the Bear's jaws close in its bite (bear_meshes.gd "bite": the head 2.4 m ahead, the
## jaws a metre past it), before Play.SIZE.
const BEAR_JAWS := Vector3(0.0, 1.18, 3.38)
## Up the page on the street (throw_meshes.gd PAGE.y): the camera looks 62 degrees down.
const PAGE_UP := Vector3(0.0, 0.469, -0.883)
## Where the rush's jaws are on the street; the lane runs under them.
var _jaws_at := Vector3.ZERO
## A rush up the page is drawn turned about (bear_meshes.gd `turned`) and stood facing the
## page, as nobody shows the page his back (elites/stage.gd): `person.yaw` is the way back
## round until its bite is over.
var _about := false
## Up the page is within this much of straight away from it (about the up axis), and down
## it within this much of straight at it.
const RUSH_UP := 2.35
const RUSH_DOWN := 0.7
var height := 0.0
var _sniff := 0.0
var _last_meal: Node3D
var _meal_generation := -1
var _line: Charge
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

class Projectile:
	var line: Charge
	var circle: DangerZone
	var from: Vector3
	var at: Vector3
	var travel: float
	var hit := false
	var art: Node3D

var _fire: Array[Projectile] = []
var _flight := 0.0
var _caps := PackedVector3Array()
var move := ""
var forced := ""  # One playground turn. "strike" asks for the original blow.
var drawn: String
var acting := ""  # The last warning, even after _recover swaps the kinds.
var rest := 0.0
# Count turns separately, including when alternating with another kind.
var _thrust_next := false
var _hurl_next := false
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
	if kind == "Bear" and _sniff <= 0.0:
		_sniff = 0.12
		if _eat():
			return
	var target: Vector3 = rites.lead.position
	var to := target - person.position
	var range_: float = KINDS[kind][4]
	var seen: bool = to.length() <= range_ and rites.colony.clear_line(person.position, target)
	# In reach but behind a corner or a stone, it walks on round it until it sees the Lead Rat.
	person.velocity = Vector3.ZERO if seen and to.length() <= range_ * 0.96 else rites.crowd.minds._approach(person, target, to.length(), rites.lead.max_speed * slow)
	if left <= 0.0 and seen:
		_warn(to if kind in ["Houndmaster", "Bear", "Manticore"] else defence.target(target) - person.position)

## One mouthful per passing, even at a feast. A pooled slot can hold a new body.
func _eat() -> bool:
	if _last_meal and _last_meal.position.distance_squared_to(person.position) > 2.25:
		_last_meal = null
	for meal: Node3D in rites.crowd._meals:
		if meal.meals_left <= 0 or meal.position.distance_squared_to(person.position) > 2.25:
			continue
		if meal == _last_meal and meal.generation == _meal_generation:
			continue
		if not rites.colony.clear_line(person.position, meal.position) or not meal.take_meal():
			continue
		_last_meal = meal
		_meal_generation = meal.generation
		person.velocity = Vector3.ZERO
		goal = meal.position
		_face_goal()
		acting = kind
		move = ""
		phase = "eat"
		rest = 1.5
		return true
	return false


func _lane(start: Vector3, end: Vector3, half: float, seconds: float) -> Charge:
	var lane := Charge.new()
	lane.start = start
	lane.finish = end
	lane.direction = start.direction_to(end)
	if move == "thrust":
		lane.set_meta(&"spear", true)
	lane.mark(person, half, seconds)
	return lane


## Unlike Exterminators, Elites cannot knock houses down.
func _open(start: Vector3, dir: Vector3, distance: float) -> Vector3:
	if rites.colony.clear_line(start, start + dir * distance):
		return start + dir * distance
	var lo := 0.0
	var hi := distance
	for i in 7:
		var mid := (lo + hi) * 0.5
		if rites.colony.clear_line(start, start + dir * mid):
			lo = mid
		else:
			hi = mid
	return start + dir * maxf(0.01, lo - 0.1)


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
		"Bear": return "maul" if distance <= 3.5 else "rush"
		"Manticore": return "pounce" if distance <= 4.5 else "spines"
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
	_about = false
	person.velocity = Vector3.ZERO
	left = KINDS[kind][5]
	move = _choose(to.length())
	if forced == "strike":
		if kind not in ["Houndmaster", "Bear", "Manticore"]:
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
		"maul":
			left = 0.80
			goal = origin + dir * 1.5
			_circle(goal, 2.2)
		"rush":
			# Drawn running up the page or down it when it runs so, else side on.
			move = _rush_way(dir)
			if move == "rush_up":
				_about = true
				person.yaw = wrapf(person.yaw + PI, -PI, PI)
			# The lane is the jaws' run, 5 m from where they are drawn; the body runs
			# behind them and bites at its end, so the head, the mark and the hit agree.
			var ahead := _jaws_ahead(dir)
			var reach := origin.distance_to(_open(origin, dir, ahead + 5.0))
			var lead_by := minf(ahead, maxf(0.0, reach - 1.0))
			goal = origin + dir * (reach - lead_by)
			_jaws_at = origin + dir * lead_by
			marks.append(_lane(_jaws_at, origin + dir * reach, 0.95, left))
		"pounce":
			goal = _open(origin, dir, 4.0)
			_circle(goal, 1.6)
		"spines":
			left = 1.20
			_warn_spines(dir)
		"thrust":
			left = THRUST
			goal = _open(origin, dir, LUNGE)
			marks.append(_lane(origin, goal, 0.35, left))
		"hurl":
			_warn_hurl(dir)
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
			_face_goal()
			_circle(goal, 2.25)
		"Butcher", "Torchbearer":
			goal = origin + dir * clampf(to.length(), 2.0, 7.0)
			for i in 4:
				_circle(origin.lerp(goal, (i + 1.0) / 4.0), 1.42 if kind == "Butcher" else 1.30)
		"Knight":
			var mark := DangerZone.new()
			mark.set_meta(&"priority_telegraph", true)
			rites.add_child(mark)
			mark.set_arc(origin, dir, 4.8, 1.03, 0.65, left)
			mark.activate()
			marks.append(mark)
		"Leper":
			_circle(goal, 3.05)


func _face_goal() -> void:
	var ahead := goal - person.position
	if not ahead.is_zero_approx():
		# Faced the true way again: no rush's turn about is left to undo.
		_about = false
		person.yaw = atan2(ahead.x, ahead.z)


## "rush_up", "rush_down" or "rush": which of the Bear's rushes is drawn for a run `dir`.
## Another drawn wearing the Bear rushes as it can.
func _rush_way(dir: Vector3) -> String:
	if drawn != "Bear":
		return "rush"
	var away := absf(atan2(dir.x, dir.z))
	return "rush_up" if away > RUSH_UP else "rush_down" if away < RUSH_DOWN else "rush"


func _rushing() -> bool:
	return move.begins_with("rush")


func _turn() -> Basis:
	var yaw := wrapf(person.yaw, -PI, PI)
	if absf(yaw) > 0.7:
		yaw = signf(yaw) * remap(absf(yaw), 0.7, PI, 0.7, Play.FAR[drawn])
	return Basis(Vector3.RIGHT, -Play.LEAN) * Basis(Vector3.UP, yaw)


## How far down the lane `dir` the Bear's jaws print ahead of where it stands. Its drawing
## leans to the page and turns no further than Play.FAR, so its raised head prints nearer
## than it reaches: about 1.3 m running down the page, 3 m across it. Running up the page
## the head is drawn turned aside, off the lane. Other wearers bite where they stand.
func _jaws_ahead(dir: Vector3) -> float:
	if drawn != "Bear":
		return 0.0
	var jaws := _turn() * (Play.KINDS.Bear.JAWS.get(move, BEAR_JAWS) as Vector3) * float(Play.SIZE[drawn])
	var seen := Vector2(jaws.x, jaws.dot(PAGE_UP))
	var way := Vector2(dir.x, dir.dot(PAGE_UP))
	return maxf(0.0, seen.dot(way) / way.length_squared())


func _mouth(i: int) -> Vector3:
	const Hound := Play.KINDS.Houndmaster
	if drawn == "Houndmaster":
		var head: Array = Hound.POSES.spit.heads[i]
		return origin + _turn() * (head[0] + head[1] * 0.45) * Hound.GROW * Play.SIZE.Houndmaster
	# Other wearers hold idle0. Keep all three at face height until Opus cuts sockets.
	var mouth := Vector3(0, float(Play.HEAD_HEIGHT[drawn]) - 1.1, 0.92)
	return origin + _turn() * mouth * float(Play.SIZE[drawn])


func _warn_spines(dir: Vector3) -> void:
	_flight = 0.0
	_caps.resize(2)
	for i in range(-2, 3):
		var way := dir.rotated(Vector3.UP, deg_to_rad(15.0 * i))
		var end := _open(origin, way, 8.0)
		var spine := Projectile.new()
		spine.from = origin + Vector3.UP * 3.8
		_circle(end, rites.roster.CALTROP)
		spine.circle = marks.back()
		spine.line = _lane(origin, end, 0.28, left)
		spine.travel = spine.from.distance_to(end) / FIRE_SPEED
		_flight = maxf(_flight, spine.travel)
		_fire.append(spine)


func _warn_fire(dir: Vector3, distance: float) -> void:
	var turn := _turn()
	var side := dir.cross(Vector3.UP)
	_flight = 0.0
	_caps.resize(2)
	for i in 3:
		var ball := Projectile.new()
		ball.from = _mouth(i)
		var order := 1 - i if drawn == kind and side.dot(turn.x) > 0 else i - 1
		_circle(goal + side * order * (1.4 + distance * 0.18), 1.48)
		ball.circle = marks.back()
		ball.line = _lane(Vector3(ball.from.x, 0, ball.from.z), ball.circle.danger_center, FIRE_RADIUS, left)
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
		var landed := elapsed + 0.000001 >= ball.travel
		var radius := ball.line.lane_half_width
		var before := ball.at
		ball.at = ball.from.move_toward(end, elapsed * FIRE_SPEED)
		before.y = 0.0
		var ground := Vector3(ball.at.x, 0, ball.at.z)
		# Sweep the whole step, including the two round caps.
		if colony.sim.rat_count():
			colony.kill_followers_in_lane(before, ground, radius)
			_caps[0] = before
			_caps[1] = ground
			colony.kill_followers_in_circles(_caps, radius)
		if not ball.hit and lead.can_take_hit():
			var near := Geometry3D.get_closest_point_to_segment(lead.position, before, ground)
			var touches := DangerZone.circle_contains(near, radius, lead.damage_point(near))
			if touches or (landed and ball.circle.danger_contains(lead.damage_point(end))):
				ball.hit = true
				lead.hit(1.0, near if touches else end, _cause(), person)
		if landed:
			colony.kill_followers_in_circle(end, ball.circle.danger_radius)
			if move == "spines":
				rites.roster.stick(ball.circle, drawn)
			else:
				_land(end, 0.48, ball.line.direction)
				Vfx.play(rites.get_tree(), &"hellfire", end, Vector3.ZERO, ball.circle.danger_radius)
				Vfx.mark(rites.get_tree(), &"scorch", end, randf() * TAU, ball.circle.danger_radius, 4.0)
				ball.circle.retire()
			if is_instance_valid(ball.art):
				ball.art.queue_free()
			ball.line.retire()
			marks.erase(ball.circle)
			_fire.remove_at(i)
		else:
			ball.circle.danger_time_left = ball.travel - elapsed
			ball.line._warn(ground, ball.travel - elapsed)
			if move == "spines":
				continue
			var beat := floori(elapsed * 12.0)
			if beat != floori((elapsed - delta) * 12.0):
				_draw_fire(ball, beat + i)
			elif is_instance_valid(ball.art):
				ball.art.global_position = ball.at
	if _fire.is_empty():
		_recover()


## A fire's drawing on the `beat`th of its flight: faced square to the page and
## turned in it the way the fire flies, so that its tail trails along its line.
func _draw_fire(ball: Projectile, beat: int) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if not is_instance_valid(ball.art):
		ball.art = Marks.token(person, "hellfire0", FIRE_DRAWN)
	else:
		Marks.redraw(ball.art, "hellfire%d" % (beat % 3))
	ball.art.global_basis = _fire_turn(ball.from.direction_to(ball.line.finish))
	ball.art.global_position = ball.at


func _fire_turn(way: Vector3) -> Basis:
	const Tokens := preload("res://scripts/modes/endless/bosses/token_meshes.gd")
	var lean := Tokens.HELL_LEAN
	var across := way.x
	var up := way.y * cos(lean) - way.z * sin(lean)
	return Basis(Vector3(0.0, sin(lean), cos(lean)), atan2(up, across))


func _warn_hurl(dir: Vector3) -> void:
	var path: Vector3 = rites.lead.velocity
	path.y = 0.0
	path = path.normalized() if path.length_squared() > 0.1 else dir
	var across := path.cross(Vector3.UP)
	# Leave room beside the Lead Rat. If the street is closed, try the other side.
	for offset: float in [1.35, -1.35, 2.5, -2.5]:
		var centre := goal + path * offset
		var start: Vector3 = centre - across * (rites.roster.LENGTH * 0.5)
		var end: Vector3 = centre + across * (rites.roster.LENGTH * 0.5)
		if not rites.colony.clear_line(start, end):
			continue
		_line = _lane(start, end, 0.6, left)
		if rites.roster.safe_line(_line):
			goal = end - across * rites.roster.ROLL_METRES
			break
		_line.retire()
		_line = null
	if not _line:
		# No safe line, so warn the ordinary sweep instead.
		move = ""
		_original(goal - origin, dir)
		return
	_circle(goal, 1.5)
	var jaws := drawn == "Houndmaster"
	_torch_from = _mouth(1) if jaws else origin + _turn() * (Vector3(0.6, 3.9, 0.5) * 1.14)
	if DisplayServer.get_name() == "headless":
		return
	var shot := Marks.token(person, brand_key(), FIRE_DRAWN if jaws else 1.6)
	if jaws:
		shot.global_basis = _fire_turn(_torch_from.direction_to(goal))
	shot.global_position = _torch_from
	shot.hide()
	shots.append(shot)


func brand_key() -> String:
	return "hellfire0" if drawn == "Houndmaster" else "torch_brand"


func _fly() -> void:
	var u := clampf(1.0 - left / 0.6, 0.0, 1.0)
	if u > 0.0:
		shots[0].show()
		if drawn == "Houndmaster":
			shots[0].global_position = _torch_from.lerp(goal, u)
		else:
			shots[0].global_position = Marks.toss(_torch_from, goal, u, maxf(4.5, _torch_from.y))


func _second_strip() -> void:
	var dir := goal.direction_to(rites.lead.position)
	if dir.is_zero_approx():
		dir = origin.direction_to(goal)
	marks.append(_lane(goal, _open(goal, dir, LUNGE), 0.35, THRUST))


func _lunge() -> void:
	var lane := marks.pop_front() as Charge
	origin = lane.start
	goal = lane.finish
	person.yaw = atan2(lane.direction.x, lane.direction.z)
	rites.colony.kill_followers_in_lane(origin, goal, lane.lane_half_width)
	if lane.danger_contains(lane.nearest(rites.lead)):
		rites.lead.hit(1.0, origin, "knight_thrust", person)
	_land(goal, 0.28, lane.direction)
	lane.retire()
	phase = "charge"
	left = STEP if move == "thrust2" else BETWEEN


func _charge() -> void:
	var duration := 0.25 if move == "embrace" else 0.34
	if move in ["thrust", "thrust2"]:
		duration = STEP
	elif move == "pounce" or _rushing():
		duration = SPRING
	var time := BETWEEN - left if move == "thrust" else duration - left
	var u := clampf(time / duration, 0.0, 1.0)
	var before := person.position
	person.position = origin.lerp(goal, u)
	if move == "pounce":
		height = 4.0 * 1.9 * u * (1.0 - u)
		marks[0].danger_time_left = maxf(0.0, left)
	elif _rushing():
		var lane := marks[0] as Charge
		var jaws := lane.start.lerp(lane.finish, u)
		rites.colony.kill_followers_in_lane(_jaws_at, jaws, lane.lane_half_width)
		if not lane.hit and lane._inside(lane.nearest(rites.lead), _jaws_at, jaws) and rites.lead.can_take_hit():
			lane.hit = true
			rites.lead.hit(1.0, _jaws_at, _cause(), person)
		_jaws_at = jaws
		lane._warn(jaws, left)
	elif move == "thrust":
		marks[0].danger_time_left = maxf(0.0, left)
	elif trail:
		trail.follow(marks[0], rites.lead, origin, goal, person.position, marks[0].danger_radius, 0.29)
	if left > 0.000001:
		return
	height = 0.0
	person.position = goal
	match move:
		"thrust":
			move = "thrust2"
			_lunge()
			return
		"thrust2":
			move = "thrust"
		"rush", "rush_up", "rush_down":
			_land(goal, 0.5, origin.direction_to(goal))
			Vfx.play(rites.get_tree(), &"jaws", _jaws_at, goal - origin, 0.95)
		"pounce":
			_hurt()
		_:
			if trail:
				_land(goal, 0.12, origin.direction_to(goal))
				Vfx.play(rites.get_tree(), &"stomp", goal)
	_recover()


func tick(delta: float) -> void:
	defence.step(delta, rites.colony, person.position, rites.lead.position, KINDS[kind][4])
	rest = maxf(0.0, rest - delta)
	_sniff -= delta
	if _about and phase not in ["warning", "charge"] and rest <= 0.0:
		# The bite is over: round again, the way it ran.
		_about = false
		person.yaw = wrapf(person.yaw + PI, -PI, PI)
	if phase == "eat":
		if rest <= 0.0:
			phase = "approach"
		return
	left -= delta
	if phase == "warning":
		if _line:
			_line.danger_time_left = maxf(0.0, left)
		if kind == "Sexton" and move == "":
			_face_goal()
		if not shots.is_empty():
			_fly()
		for ball in _fire:
			ball.line.danger_time_left = maxf(0.0, left)
		for mark in marks:
			mark.danger_time_left = maxf(0.0, left)
		if move == "thrust" and left <= THRUST - BETWEEN + 0.000001:
			if marks.size() == 1:
				_second_strip()
			marks[1].danger_time_left = maxf(0.0, left) + BETWEEN
		if left <= 0.000001:
			_strike()
	elif phase == "charge":
		_charge()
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
		if move in ["fire", "spines"]:
			_fly_fire(delta)
			return
		if move == "hurl":
			if left <= 0.0:
				_recover()
			return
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
	if move in ["fire", "spines"]:
		phase = "hazard"
		left = _flight
		for i in _fire.size():
			var ball := _fire[i]
			ball.circle.danger_time_left = ball.travel
			ball.line.danger_time_left = ball.travel
			ball.at = ball.from
			if move == "fire":
				_draw_fire(ball, i)
		return
	if move == "thrust":
		_lunge()
		return
	if move == "pounce" or _rushing():
		phase = "charge"
		left = SPRING
		return
	if move != "" and kind != "Houndmaster":
		var hit := _hurt()
		match move:
			"embrace":
				phase = "charge"
				left = 0.25
			"hurl":
				phase = "hazard"
				left = 2.5
				marks.pop_back().retire()
				rites.roster.ignite(_line, drawn, shots.pop_back() if not shots.is_empty() else null, hit)
				_line = null
			_:
				_recover()
		return
	# The cloud and sweep hurt on the first hazard tick, as before.
	if kind not in ["Torchbearer", "Leper"]:
		_hurt()
	match kind:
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

func _hurt(opening := true) -> bool:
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
	var hit := false
	if lead_live:
		for mark in marks:
			if mark.danger_contains(lead.damage_point(mark.danger_center)):
				var before: float = lead.health
				lead.hit(1.0, mark.danger_center, _cause(), person)
				hit = lead.health < before
				break
	if opening:
		_impact(zone)
	elif move == "":
		Vfx.play(rites.get_tree(), _fire_impact() if kind == "Torchbearer" else &"stomp", zone.danger_center)
	return hit


func _cause() -> String:
	if kind == "Houndmaster":
		return "hound_" + move
	if move != "":
		return kind.to_snake_case() + "_" + ("rush" if _rushing() else move)
	match kind:
		"Knight": return "knight_arc"
		"Butcher": return "butcher_charge"
	return kind.to_snake_case()


func _land(at: Vector3, weight: float, dir := Vector3.ZERO) -> void:
	Impact.land(rites.lead, at, weight, dir)
	Impact.jolt(rites.lead, at, weight * 2.0)


func _fire_impact() -> StringName:
	return &"hellfire" if drawn == "Houndmaster" else &"torch_impact"


func _impact(zone: DangerZone) -> void:
	var tree := rites.get_tree()
	var at := zone.danger_center
	var dir := (goal - origin).normalized()
	match move:
		"chop", "coffin", "embrace":
			_land(at, 0.28, dir)
			Vfx.play(tree, &"stomp", at)
		"maul", "pounce":
			_land(at, 0.46, dir)
			Vfx.play(tree, &"foe_blow", at, dir, zone.danger_radius)
		"hurl", "bite":
			_land(at, 0.28, dir)
			for mark in marks:
				var centre := mark.danger_center
				if move == "bite":
					Vfx.play(tree, &"jaws", centre, centre - origin, mark.danger_radius)
				else:
					Vfx.play(tree, _fire_impact(), centre, Vector3.ZERO, mark.danger_radius)
					Vfx.mark(tree, &"scorch", centre, randf() * TAU, mark.danger_radius * 0.75, 4.0)
		_:
			match kind:
				"Knight":
					_land(origin + zone.arc_dir * 3.2, 0.32, zone.arc_dir)
					Vfx.play(tree, &"broom", origin, zone.arc_dir, zone.danger_radius, rad_to_deg(2.0 * zone.arc_half))
				"Butcher":
					_land(at, 0.18, dir)
					Vfx.play(tree, &"stomp", at)
				"Torchbearer":
					_land(at, 0.23, dir)
					Vfx.play(tree, _fire_impact(), at)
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
	height = 0.0
	if _line:
		_line.retire()
		_line = null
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
