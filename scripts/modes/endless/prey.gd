extends Node3D
## The Prey: what a Lead Rat with almost no Colony lives on. Pigeons peck and fly
## up, hens scatter, a pig is worth a Litter, a stray dog fights for it, and rival
## rats that are beaten join the Colony. They fill the first two and a half
## minutes, with the first small Bands of people, and thin out after that.
##
## Light creatures like the Crowd's: a Node3D and an Infection each, stepped here
## and drawn in batches (prey_figures.gd). Adults Bite them as they Bite anyone;
## the Lead Rat pounces on whatever it touches. None of them counts as a death.
##
## Until the Colony is something to be afraid of, a healthy person kicks at the
## Lead Rat, and the cats of the town hunt it.

const Figures := preload("res://scripts/modes/endless/prey_figures.gd")
const CrowdInfection := preload("res://scripts/modes/endless/crowd_infection.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const CAT := preload("res://scenes/game/cat.tscn")

## kind -> [Infection gain, Blight, births, least flock, most, size, meals]
const KINDS := {
	"pigeon": [8.0, 0.45, 0.12, 4, 7, 1.2, 0],
	"hen": [4.2, 0.9, 0.22, 2, 4, 1.4, 0],
	"rat": [2.6, 1.2, 0.0, 1, 2, 1.45, 0],
	"pig": [0.55, 6.0, 1.0, 1, 1, 1.35, 4],
	"dog": [0.60, 5.0, 1.0, 1, 1, 1.4, 3],
}
const CAP := 40
const EARLY := 150.0            # seconds the street is theirs
const LATE := 330.0             # from here on a flock now and then, for the sight of it
const FLOCKS := 6               # about the Lead Rat at once, early
const POUNCE := 14.0
const POUNCE_GAP := 0.42
const POUNCE_REACH := 0.95
const FORGET := 40.0
const KICK_TIME := 0.75
const KICK_RADIUS := 1.0
const LEAP_TIME := 0.8
const LEAP_RADIUS := 1.25
const BOLD := 10                # Adults from which a dog runs and nobody kicks
const CARCASSES := 18
enum { AWAY, GRAZE, STARTLE, FLEE, FLY, STALK, SPRING }


class Creature extends Node3D:
	var infection := CrowdInfection.new()
	var kind := ""
	var flock := 0
	var state := AWAY
	var velocity := Vector3.ZERO
	var yaw := 0.0
	var wait := 0.0
	var gap := 0.0              # until it can strike again
	var spot := Vector3.ZERO
	var size := 1.0
	var turn := 0.0
	var order := 0

	func _init() -> void:
		infection.name = "Infection"
		add_child(infection)


## Something that will not be eaten yet, lying in the street.
class Meal extends Node3D:
	var max_meals := 1
	var meals_left := 0
	var eaten := 0.0
	var age := 0.0
	var kind := ""
	var yaw := 0.0
	var size := 1.0

	func take_meal() -> bool:
		if meals_left <= 0:
			return false
		meals_left -= 1
		if meals_left == 0:
			remove_from_group("corpses")
		var colony := get_tree().get_first_node_in_group("colony")
		if colony:
			colony.on_corpse_consumed(global_position)
		return true


var scene: Node
var effects: Node
var lead: Node3D
var colony: Colony
var figures: Figures
var creatures: Array[Creature] = []
var dice := RandomNumberGenerator.new()
var eaten := 0
var joined := 0
var kinds_eaten := {}
var _idle: Array[Creature] = []
var _meals: Array[Meal] = []
var _carcasses: Array[Dictionary] = []
var _clock := 0.0
var _direct := 0.0
var _flocks := 0
var _births := 0.0
var _pounce := 0.0
var _next_pig := 26.0
var _next_dog := 52.0
var _next_cat := 40.0
var _next_band := 58.0
var _kick_gap := 3.0
var _strikes: Array[Dictionary] = []
var _cats: Array[Node3D] = []
var _tick := 0


func setup(owner_scene: Node) -> void:
	scene = owner_scene
	effects = scene.effects
	lead = scene._rat
	colony = scene._colony
	dice.seed = scene.world_seed + 4242
	if effects.arms.figures:
		figures = Figures.new()
		add_child(figures)
		figures.setup(effects.arms.figures)
	for i in 4:
		var meal := Meal.new()
		add_child(meal)
		_meals.append(meal)
	# The street it wakes in is already full of breakfast.
	for k in 6:
		_settle(["pigeon", "hen", "rat", "pigeon", "hen", "rat"][k], 8.0 + 2.6 * k, true)


## The Lead Rat and its Adults are something to be afraid of.
func bold() -> bool:
	return colony.adult_count >= BOLD or scene.abomination != ""


func elapsed() -> float:
	return scene.director.elapsed


# ------------------------------------------------------------------ who is about
func _population(delta: float) -> void:
	_direct -= delta
	if _direct > 0.0:
		return
	_direct = 0.8
	var now := elapsed()
	var want := FLOCKS
	if now > LATE:
		want = 1
	elif now > EARLY:
		want = 3
	var here := {}
	for c in creatures:
		here[c.flock] = true
	if here.size() < want and creatures.size() < CAP - 8:
		var kind := ""
		if now >= _next_pig:
			kind = "pig"
			_next_pig = now + dice.randf_range(34.0, 50.0)
		elif now >= _next_dog and now < LATE:
			kind = "dog"
			_next_dog = now + dice.randf_range(40.0, 60.0)
		else:
			var roll := dice.randf()
			kind = "pigeon" if roll < 0.42 else ("hen" if roll < 0.78 else "rat")
			if now > LATE:
				kind = "pigeon"
		_settle(kind, dice.randf_range(19.0, 27.0), false)
	if now >= _next_cat and now < LATE:
		_next_cat = now + dice.randf_range(34.0, 46.0)
		_bring_cat()
	# The first people come by the handful.
	if now >= _next_band and now < EARLY and scene.crowd.has_method("send"):
		_next_band = now + lerpf(13.0, 7.0, clampf((now - 58.0) / 90.0, 0.0, 1.0))
		scene.crowd.send("market", 5 + int((now - 58.0) / 10.0))


## Puts a flock down in a street out of sight, before the Lead Rat if it can.
func _settle(kind: String, away: float, opening: bool) -> void:
	var spec: Array = KINDS[kind]
	var at := Vector3.INF
	var best := INF
	for attempt in 14:
		var a := dice.randf() * TAU
		var out := Vector3(cos(a), 0, sin(a) * (0.7 if opening else 1.0))
		var p := lead.position + out * away
		if not opening and absf(p.x - lead.position.x) < 25.0 and absf(p.z - lead.position.z) < 15.0:
			p = lead.position + out * 28.0
		if colony.nav.is_blocked_xy(p.x, p.z):
			continue
		var score := -out.dot(colony.heading) + dice.randf() * 1.4
		for c in creatures:
			if c.position.distance_squared_to(p) < 49.0:
				score += 1.5
				break
		if score < best:
			best = score
			at = p
	if not at.is_finite():
		return
	_flocks += 1
	for k in dice.randi_range(spec[3], spec[4]):
		if creatures.size() >= CAP:
			return
		var c: Creature = _idle.pop_back() if _idle.size() else _new()
		c.kind = kind
		c.flock = _flocks
		c.state = GRAZE
		c.velocity = Vector3.ZERO
		c.yaw = dice.randf() * TAU
		c.wait = dice.randf_range(0.2, 2.0)
		c.gap = dice.randf_range(0.6, 2.0)
		c.size = float(spec[5]) * dice.randf_range(0.92, 1.1)
		var spread := 1.7 if kind in ["pigeon", "hen"] else 1.2
		var place := at + Vector3(dice.randf_range(-1, 1), 0, dice.randf_range(-1, 1)) * spread
		var flat := colony.nav.resolve_xy(Vector2(place.x, place.z))
		c.position = Vector3(flat.x, 0, flat.y)
		c.spot = c.position
		c.infection.renew(spec[0])
		c.add_to_group("townsfolk")
		creatures.append(c)


func _new() -> Creature:
	var c := Creature.new()
	c.order = creatures.size() + _idle.size()
	c.add_to_group("prey")
	# It joins "townsfolk" only after it is in the tree: the director counts
	# whoever enters in that group, and an animal is not a death.
	add_child(c)
	c.infection.died.connect(_fall.bind(c))
	return c


func _leave(c: Creature) -> void:
	c.state = AWAY
	c.remove_from_group("townsfolk")
	c.infection.set_physics_process(false)
	creatures.erase(c)
	_idle.append(c)


func _bring_cat() -> void:
	for i in range(_cats.size() - 1, -1, -1):
		if not is_instance_valid(_cats[i]):
			_cats.remove_at(i)
		elif _cats[i].position.distance_to(lead.position) > 46.0:
			_cats[i].queue_free()
			_cats.remove_at(i)
	if _cats.size() >= 2 or bold():
		return
	for attempt in 12:
		var a := dice.randf() * TAU
		var p := lead.position + Vector3(cos(a) * 27.0, 0, sin(a) * 22.0)
		if colony.nav.is_blocked_xy(p.x, p.z):
			continue
		var cat := CAT.instantiate() as Node3D
		cat.position = p
		cat.wander_bounds = Rect2(lead.position.x - 12.0, lead.position.z - 10.0, 24.0, 20.0)
		cat.rng_seed = dice.randi_range(1, 1 << 30)
		add_child(cat)
		_cats.append(cat)
		return


# ------------------------------------------------------------------ what they do
func _physics_process(delta: float) -> void:
	if get_tree().paused or scene == null:
		return
	_clock += delta
	_tick += 1
	if not scene.director.has_ended():
		_population(delta)
		_pounce = maxf(0.0, _pounce - delta)
		_kick_gap = maxf(0.0, _kick_gap - delta)
		if not bold() and _kick_gap <= 0.0:
			_kick()
	_step_strikes(delta)
	for c: Creature in creatures.duplicate():
		if c.state == AWAY:
			continue
		_step(c, delta)
	for meal in _meals:
		if meal.meals_left > 0:
			meal.age += delta
			if meal.age > 25.0:
				meal.meals_left = 0
				meal.remove_from_group("corpses")
	if figures:
		figures.begin()
		_draw(delta)
		figures.finish(delta)


func _step(c: Creature, delta: float) -> void:
	var to := lead.position - c.position
	to.y = 0.0
	var gap := to.length()
	c.wait -= delta
	c.gap -= delta
	if c.state != FLY and gap > FORGET:
		_leave(c)
		return
	if c.state != FLY and gap < POUNCE_REACH * (0.7 + 0.35 * c.size) and _pounce <= 0.0 and not lead.is_dead:
		_pounce_on(c)
		if c.state == AWAY:
			return
	match c.kind:
		"pigeon": _pigeon(c, to, gap, delta)
		"hen": _hen(c, to, gap)
		"pig": _pig(c, to, gap)
		"rat": _rival(c, to, gap)
		"dog": _dog(c, to, gap)
	if c.state == AWAY:
		return
	c.position += c.velocity * delta
	if c.state != FLY:
		c.position.y = maxf(0.0, c.position.y - 6.0 * delta) if c.position.y > 0.0 else 0.0
		if (_tick + c.order) % 3 == 0:
			var flat := colony.nav.resolve_xy(Vector2(c.position.x, c.position.z))
			c.position.x = flat.x
			c.position.z = flat.y
	var flat_speed := Vector2(c.velocity.x, c.velocity.z).length_squared()
	if flat_speed > 0.04:
		c.yaw = lerp_angle(c.yaw, atan2(c.velocity.x, c.velocity.z), 1.0 - exp(-12.0 * delta))


## How near the Lead Rat may come: a Colony in full charge is seen from further.
func _alarm(base: float) -> float:
	return base + (1.4 if lead.surging else 0.0) + 0.16 * Vector2(lead.velocity.x, lead.velocity.z).length()


func _wander(c: Creature, pace: float, reach: float) -> void:
	if c.wait > 0.0:
		return
	c.wait = dice.randf_range(0.5, 2.2)
	if c.velocity == Vector3.ZERO and dice.randf() < 0.6:
		var goal := c.spot + Vector3(dice.randf_range(-1, 1), 0, dice.randf_range(-1, 1)) * reach
		c.velocity = (goal - c.position).limit_length(1.0) * pace
		c.wait = dice.randf_range(0.3, 0.9)
	else:
		c.velocity = Vector3.ZERO


## Pecks, looks up, and is gone; but a moment too late for one of them.
func _pigeon(c: Creature, to: Vector3, gap: float, delta: float) -> void:
	match c.state:
		GRAZE:
			_wander(c, 0.9, 1.6)
			if gap < _alarm(1.9):
				c.state = STARTLE
				c.velocity = Vector3.ZERO
				c.wait = dice.randf_range(0.10, 0.62)
		STARTLE:
			if c.wait <= 0.0:
				c.state = FLY
				c.remove_from_group("townsfolk")
				var out := (-to.normalized()).rotated(Vector3.UP, dice.randf_range(-0.9, 0.9))
				c.velocity = out * dice.randf_range(4.0, 6.5) + Vector3.UP * dice.randf_range(4.5, 7.0)
				c.wait = dice.randf_range(1.5, 2.3)
				if figures:
					figures.puff(c.position, 2)
		FLY:
			c.velocity.y += delta * 2.0
			if c.wait <= 0.0:
				# Some come down again further on.
				if c.position.distance_to(lead.position) > 11.0 and not c.has_meta("down") and dice.randf() < 0.4:
					c.set_meta("down", true)
				if c.has_meta("down"):
					c.velocity = Vector3(c.velocity.x * 0.98, -4.5, c.velocity.z * 0.98)
					if c.position.y <= 0.1:
						c.remove_meta("down")
						c.position.y = 0.0
						c.velocity = Vector3.ZERO
						c.state = GRAZE
						c.spot = c.position
						c.wait = 1.0
						c.add_to_group("townsfolk")
				elif c.wait < -1.4:
					_leave(c)


func _hen(c: Creature, to: Vector3, gap: float) -> void:
	match c.state:
		GRAZE:
			_wander(c, 1.0, 1.8)
			if gap < _alarm(3.0):
				c.state = FLEE
				c.wait = 0.0
				c.gap = dice.randf_range(2.2, 3.6)
				if figures:
					figures.puff(c.position, 2)
		FLEE:
			if c.wait <= 0.0:
				# Never straight away from anything.
				c.wait = dice.randf_range(0.25, 0.55)
				c.velocity = (-to.normalized()).rotated(Vector3.UP, dice.randf_range(-1.25, 1.25)) * dice.randf_range(3.6, 5.0)
			if c.gap <= 0.0:
				if gap > 7.0:
					c.state = GRAZE
					c.spot = c.position
					c.velocity = Vector3.ZERO
				else:
					# Out of breath.
					c.gap = dice.randf_range(1.6, 2.6)
					c.wait = 0.5
					c.velocity *= 0.25


func _pig(c: Creature, to: Vector3, gap: float) -> void:
	match c.state:
		GRAZE:
			_wander(c, 0.7, 2.0)
			if gap < _alarm(2.4) or c.infection.value > 2.0 and gap < 6.0:
				c.state = FLEE
				c.gap = dice.randf_range(1.4, 2.2)
				c.wait = 0.0
		FLEE:
			if c.wait <= 0.0:
				c.wait = 0.5
				c.velocity = (-to.normalized()).rotated(Vector3.UP, dice.randf_range(-0.6, 0.6)) * 4.9 * (1.0 - 0.45 * c.infection.value * 0.01)
			if c.gap <= 0.0:
				c.state = GRAZE
				c.spot = c.position
				c.velocity = Vector3.ZERO
				c.wait = dice.randf_range(1.2, 1.9)


## Rival rats square up. Half beaten they lose heart; beaten they follow.
func _rival(c: Creature, to: Vector3, gap: float) -> void:
	if bold() and gap < 6.0:
		c.velocity = -to.normalized() * 4.4
		return
	match c.state:
		GRAZE:
			_wander(c, 1.8, 2.2)
			if gap < 6.5:
				c.state = STALK
				c.turn = 1.0 if dice.randf() < 0.5 else -1.0
		STALK:
			if gap > 10.0:
				c.state = GRAZE
				c.spot = c.position
				return
			var inward := to.normalized()
			var ring := inward.cross(Vector3.UP) * c.turn
			var keep := clampf(gap - 2.3, -1.0, 1.0)
			c.velocity = (ring * 2.2 + inward * keep * 2.6) * (0.6 if c.infection.value > 60.0 else 1.0)
			if c.gap <= 0.0 and gap < 3.0:
				c.state = STARTLE
				c.wait = 0.38
				c.velocity = Vector3.ZERO
				c.yaw = atan2(inward.x, inward.z)
		STARTLE:
			if c.wait <= 0.0:
				c.state = SPRING
				c.wait = 0.26
				c.velocity = to.normalized() * 8.5
		SPRING:
			if gap < 0.75 and c.gap <= 0.0:
				c.gap = dice.randf_range(1.5, 2.4)
				lead.hit(0.5)
			if c.wait <= 0.0:
				c.gap = maxf(c.gap, dice.randf_range(1.1, 1.8))
				c.state = STALK


## A stray dog springs at where the Lead Rat is going. Against a Colony it runs.
func _dog(c: Creature, to: Vector3, gap: float) -> void:
	if bold():
		if gap < 9.0:
			c.velocity = -to.normalized() * 5.2
		else:
			c.velocity = Vector3.ZERO
		return
	match c.state:
		GRAZE:
			_wander(c, 1.6, 3.5)
			if gap < 9.0:
				c.state = STALK
		STALK:
			if gap > 14.0:
				c.state = GRAZE
				c.spot = c.position
				return
			c.velocity = to.normalized() * (2.9 if gap > 3.4 else 0.0)
			c.yaw = atan2(to.x, to.z)
			if c.gap <= 0.0 and gap < 5.2 and _strikes.size() < 2:
				var at: Vector3 = lead.position + (lead.velocity as Vector3) * LEAP_TIME * dice.randf_range(0.2, 0.7)
				at = c.position + (at - c.position).limit_length(5.5)
				_telegraph(at, LEAP_RADIUS, LEAP_TIME, c, 1.0)
				c.state = STARTLE
				c.wait = LEAP_TIME - 0.22
				c.spot = Vector3(at.x, 0, at.z)
				c.velocity = Vector3.ZERO
		STARTLE:
			if c.wait <= 0.0:
				c.state = SPRING
				c.wait = 0.22
				c.velocity = (c.spot - c.position) / 0.22
		SPRING:
			c.position.y = sin(clampf(c.wait / 0.22, 0.0, 1.0) * PI) * 0.8
			if c.wait <= 0.0:
				c.state = STALK
				c.velocity = Vector3.ZERO
				c.gap = dice.randf_range(1.8, 2.6)


## The Lead Rat bites what it runs into.
func _pounce_on(c: Creature) -> void:
	_pounce = POUNCE_GAP
	lead._lunge_t = 0.0
	InkEffects.play(get_tree(), &"lead_bite", c.position, c.position - lead.position, 0.8, 1.0)
	c.infection.bite(POUNCE, 0.0)


# ------------------------------------------------------------------ what they leave
func _fall(c: Creature) -> void:
	var spec: Array = KINDS[c.kind]
	var at := c.position
	var arms: Node = effects.arms
	eaten += 1
	kinds_eaten[c.kind] = int(kinds_eaten.get(c.kind, 0)) + 1
	scene.blight += float(spec[1]) * (1.0 + 0.15 * scene.rank_of("blight") + effects.amount("ink"))
	if c.kind == "rat":
		joined += 1
		colony.spawn_adult_at(Vector3(at.x, 0, at.z))
		InkEffects.play(get_tree(), &"pup_mature", at)
	else:
		_births += float(spec[2])
		while _births >= 1.0:
			_births -= 1.0
			colony.spawn_pup(Vector3(at.x, 0, at.z))
	InkEffects.play(get_tree(), &"rat_splat", at, Vector3.ZERO, 0.8 + 0.4 * float(int(spec[6]) > 0))
	if figures and c.kind in ["pigeon", "hen"]:
		figures.puff(at, 9)
	if int(spec[6]) > 0:
		for meal in _meals:
			if meal.meals_left <= 0:
				meal.max_meals = spec[6]
				meal.meals_left = spec[6]
				meal.age = 0.0
				meal.position = Vector3(at.x, 0, at.z)
				meal.add_to_group("corpses")
				break
		GameFeel.hitstop(get_tree(), 0.06, 0.2, 1)
		lead.health = minf(lead.max_health, lead.health + 1.0)
	elif c.kind != "rat":
		lead.health = minf(lead.max_health, lead.health + 0.15)
	if c.kind != "rat" and _carcasses.size() < CARCASSES:
		var toss := Vector3.UP * 3.0
		if arms.blast_force > 0.0:
			var out: Vector3 = at - arms.blast_at
			out.y = 0.0
			toss = out.normalized() * arms.blast_force * 0.8 + Vector3.UP * arms.blast_force * 0.8
		_carcasses.append({"kind": c.kind, "pos": at, "vel": toss, "yaw": c.yaw, "size": c.size, "t": 0.0, "life": 16.0 if int(spec[6]) else 7.0})
	_leave(c)


# ------------------------------------------------------------------ what it fears
## A healthy person who sees one rat come near puts a boot out.
func _kick() -> void:
	var best: Node3D
	var near := 2.3 * 2.3
	for p: Node3D in effects.arms.around(lead.position, 2.6) if effects.arms.cells.size() else []:
		if not is_instance_valid(p) or p.is_in_group("prey") or p.is_in_group("exterminator") or not p.is_in_group("townsfolk"):
			continue
		var d := p.global_position.distance_squared_to(lead.position)
		if d < near and p.get_node("Infection").value < 45.0:
			near = d
			best = p
	if best == null:
		return
	_kick_gap = 1.5
	var at: Vector3 = lead.position + (lead.velocity as Vector3) * KICK_TIME * 0.35
	at = best.global_position + (at - best.global_position).limit_length(2.4)
	_telegraph(at, KICK_RADIUS, KICK_TIME, best, 1.0)
	if best.is_in_group("crowd"):
		best.state = best.STRIKE
		best.wait = KICK_TIME + 0.2


func _telegraph(at: Vector3, radius: float, time: float, who: Node3D, damage: float) -> void:
	var zone: DangerZone = scene.crowd.new_zone(radius)
	at.y = 0.0
	zone.set_circle(at, radius, time)
	zone.position = at
	zone.activate()
	_strikes.append({"zone": zone, "left": time, "time": time, "who": who, "radius": radius, "damage": damage})


func _step_strikes(delta: float) -> void:
	for i in range(_strikes.size() - 1, -1, -1):
		var s := _strikes[i]
		var zone: DangerZone = s.zone
		s.left -= delta
		zone.danger_time_left = s.left
		var who: Variant = s.who
		var able: bool = is_instance_valid(who) and not who.get_node("Infection").is_dead() and (not who is Creature or who.state in [STARTLE, SPRING])
		if able and s.left > 0.0:
			var t := 1.0 - float(s.left) / float(s.time)
			zone.get_child(1).scale = Vector3(lerpf(0.08, 1.0, t * t), 1.0, lerpf(0.08, 1.0, t * t))
			continue
		if able:
			colony.hit_rats_in_circle(zone.danger_center, s.radius, false, s.damage)
			if not who is Creature and zone.danger_contains(lead.position):
				lead.knockback(who.global_position, 2.2)
			InkEffects.play(get_tree(), &"stomp", zone.danger_center)
		zone.retire()
		_strikes.remove_at(i)


# ------------------------------------------------------------------ as drawn
func _draw(delta: float) -> void:
	var beat := floori(_clock * 12.0)
	for c in creatures:
		var pose := 0
		var pos := c.position
		var tilt := Vector3.ZERO
		var size := c.size
		var phase := beat + c.order * 5
		match c.kind:
			"pigeon":
				if c.state == FLY:
					pose = 2 + (phase / 2) % 2
					size *= 1.0 + 0.05 * c.position.y
				elif c.state == GRAZE:
					pose = 1 if phase % 11 < 4 and c.velocity == Vector3.ZERO else 0
					if c.velocity != Vector3.ZERO:
						pos.y += 0.10 * float(phase / 2 % 2)
				else:
					tilt.x = -0.2
			"hen":
				if c.state == FLEE:
					pose = 2 + (phase / 2) % 2
					pos.y += 0.22 * float(phase / 2 % 2)
					tilt.z = 0.2 if phase / 2 % 2 else -0.2
				else:
					pose = 1 if phase % 13 < 5 and c.velocity == Vector3.ZERO else 0
			"pig":
				if c.state == FLEE:
					pose = 1 + (phase / 2) % 2
					pos.y += 0.12 * float(phase / 2 % 2)
				elif c.velocity != Vector3.ZERO:
					pose = 1 + (phase / 4) % 2
			"dog":
				if c.state == STARTLE:
					pose = 3
				elif c.state == SPRING or c.velocity != Vector3.ZERO:
					pose = 1 + (phase / 2) % 2
			"rat":
				# A gallop, or gathered where it stands.
				pose = phase & 3 if c.velocity != Vector3.ZERO else 0
				if c.state == STARTLE:
					tilt.x = 0.3
					size *= 0.92
				elif c.infection.value > 60.0:
					tilt.z = 0.25 * float(phase / 3 % 2 * 2 - 1)
		figures.draw(c.kind, pose, pos, c.yaw, size, tilt)
	for i in range(_carcasses.size() - 1, -1, -1):
		var f := _carcasses[i]
		f.t += delta
		if f.t > f.life:
			_carcasses.remove_at(i)
			continue
		if f.vel != Vector3.ZERO:
			f.vel.y -= 22.0 * delta
			f.pos += f.vel * delta
			if f.pos.y <= 0.0 and f.vel.y < 0.0:
				f.pos.y = 0.0
				f.vel = Vector3.ZERO
		# On its back, feet up.
		var big: bool = f.kind in ["pig", "dog"]
		var height := (0.95 if big else 0.42) * float(f.size)
		var roll := PI * 0.5 if big else PI
		figures.draw(f.kind, 0, f.pos + Vector3.UP * (height * (0.45 if big else 1.0)), f.yaw, float(f.size) * minf(1.0, (f.life - f.t) * 2.0), Vector3(0, 0, roll))
