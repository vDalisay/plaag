extends Node3D
## The Prey: what a Lead Rat with almost no Colony lives on. Pigeons peck and fly
## up, hens scatter or stand over their chicks, a rooster now and then guards the
## whole flock, a pig is worth a Litter, a stray dog and the cats fight for it, and
## rival rats that are beaten join the Colony. They fill the first two and a half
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
const Birds := preload("res://scripts/modes/endless/bird_meshes.gd")
const Gnaws := preload("res://scripts/modes/endless/gnaws.gd")
## The beasts the Colony piles onto when they lie still: [first ring, most rats].
const GNAWED := {"cat": [0.34, 6], "dog": [0.44, 7], "pig": [0.54, 8]}


## kind -> [Infection gain, Blight, births, least flock, most, size, meals]
const KINDS := {
	"pigeon": [22.0, 0.40, 0.10, 2, 4, 0.78, 1],
	"hen": [7.0, 0.75, 0.18, 1, 2, 0.78, 2],
	"chick": [25.0, 0.20, 0.04, 0, 0, 0.52, 1],
	"rooster": [2.5, 1.80, 0.40, 1, 1, 0.98, 2],
	"rat": [2.6, 1.2, 0.0, 1, 1, 0.94, 0],
	"cat": [2.2, 2.20, 0.40, 2, 2, 0.92, 2],
	"pig": [0.50, 7.50, 2.0, 1, 1, 0.96, 7],
	"dog": [0.95, 3.50, 0.80, 3, 3, 0.92, 3],
}
## Who stands its ground: [sees, puffs up for, charges, for how long, hits round, for].
const TEMPER := {
	"hen": [3.2, 0.50, 2.6, 0.42, 0.66, 0.5],
	"rooster": [5.6, 0.55, 4.4, 0.5, 0.9, 0.75],
}
## A blow throws it this fast (m/s).
const KNOCK := {"pigeon": 5.0, "chick": 6.0, "hen": 4.6, "rooster": 3.4, "rat": 4.2, "cat": 3.4, "dog": 2.2, "pig": 1.3}
const LARGE := ["rooster", "cat", "dog", "pig"]
const HURT := 0.25              # three drawings: struck, sprung back, reeling
const NICK_GAP := 0.28
const ROOSTER := 0.68           # of the hens' flocks have one
const COWED := 60               # Adults from which nothing stands up to it
const CATS := 4
const CAP := 48
const EARLY := 150.0            # seconds the street is theirs
const LATE := 330.0             # from here on a flock now and then, for the sight of it
const FLOCKS := 6               # about the Lead Rat at once, early
const POUNCE := 10.0
const POUNCE_GAP := 0.42
const POUNCE_REACH := 0.95
const FORGET := 40.0            # at the least; always well out of the picture
const KICK_TIME := 0.65
const KICK_RADIUS := 1.1
const KICK_DAMAGE := 2.0
const KICK_GAP := 1.2
const LEAP_TIME := 0.90
const DOG_SNAP := 1.85
const DOG_HALF := 0.57
const SPUR_REACH := 1.48
const SPUR_HALF := 1.24
const RIVAL_DRAW := 0.38
const RIVAL_DART := 0.26
const CAT_DAMAGE := 1.0
const DOG_DAMAGE := 1.0
const RIVAL_DAMAGE := 0.75
const PIG_RUN := 9.6
const PIG_HALF := 0.94
const PIG_SPEED := 14.5
const PIG_WINDUP := 0.95
const PIG_REST := 2.45
const BOLD := 10                # Adults from which a dog runs and nobody kicks
const CARCASSES := 18
enum { AWAY, GRAZE, STARTLE, FLEE, FLY, STALK, SPRING, REST }


## A warning with a moving front. The Lead Rat and every outdoor follower
## can be struck only once. The part the boar has passed is safe again.
class Stampede extends DangerZone:
	var finish: Vector3
	var previous_lead: Vector3
	var struck_lead := false
	var trampled := {}
	var nearby := {}

	func mark(at: Vector3, left: float) -> void:
		position = (at + finish) * 0.5
		set_circle(position, maxf(0.01, at.distance_to(finish) * 0.5), maxf(0.01, left))

	func danger_contains(p: Vector3) -> bool:
		var offset := p - danger_center
		return absf(offset.dot(arc_dir)) <= danger_radius and absf(offset.x * arc_dir.z - offset.z * arc_dir.x) <= lane_half_width

	func leading_edge(lead: Node3D, at: Vector3) -> Vector3:
		var foot := at + arc_dir * clampf((lead.position - at).dot(arc_dir), 0.0, at.distance_to(finish))
		return lead.damage_point(foot)

	# Intersect two moving tracks. A follower running against the charge
	# can be ahead of the snout one tick and behind it the next.
	func _crossed(old: Vector3, now: Vector3, a: Vector3, b: Vector3) -> bool:
		var before := (old - a).dot(arc_dir)
		var after := (now - b).dot(arc_dir)
		if before < 0.0 or after > 0.0:
			return false
		var contact := old.lerp(now, before / maxf(0.000001, before - after))
		return danger_contains(contact)

	func cross_strip(colony: Colony, lead: Node3D, a: Vector3, b: Vector3, hit: float) -> void:
		var here := leading_edge(lead, a)
		if not struck_lead and _crossed(previous_lead, here, a, b):
			struck_lead = true
			if lead.can_take_hit():
				lead.hit(hit, a, "pig")
		previous_lead = here
		pass_followers(colony, a, b)

	func pass_followers(colony: Colony, a: Vector3, b: Vector3, brace := false) -> void:
		var sim := colony.sim
		# Keep one tick of positions only around the snout. Elsewhere the
		# native spatial query skips the Colony walk altogether.
		var reach := lane_half_width + a.distance_to(b) + 0.85
		if nearby.is_empty() and (sim.rat_count() == 0 or int(sim.query_crowd(a, reach)["count"]) == 0):
			return
		var dealt := false
		var last := nearby
		nearby = {}
		for id in sim.rat_ids():
			if trampled.has(id) or sim.rat_state(id) >= ColonySim.STATE_FUNNEL_IN:
				continue
			var p := sim.rat_position(id)
			if not brace and _crossed(last.get(id, p), p, a, b):
				trampled[id] = true
				sim.damage_rat(id, 1.0)
				dealt = true
			elif p.distance_squared_to(b) <= reach * reach:
				nearby[id] = p
		if dealt:
			colony.settle()


class Creature extends PreyWalker:
	var lane: Stampede
	var infection := CrowdInfection.new()
	var landing := Vector3.ZERO   # Locked on the warning, independent of the flock’s home.
	var hens := 0
	var mother: Creature        # a chick's
	var scan := 0.0
	var threat := Vector3.INF   # where the nearest rat is, if one is near

	func _init() -> void:
		infection.name = "Infection"
		add_child(infection)


## Something that will not be eaten yet, lying in the street.
class Meal extends Node3D:
	var max_meals := 1
	var meals_left := 0
	var eaten := false
	var age := 0.0
	var generation := 0
	var kind := ""
	var yaw := 0.0
	var size := 1.0

	func take_meal() -> bool:
		if meals_left <= 0:
			return false
		meals_left -= 1
		if meals_left == 0:
			eaten = true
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
var _drawn_at := 0.0
var _direct := 0.0
var _flocks := 0
var _births := 0.0
var _first_litter := true
var _pounce := 0.0
var _next_pig := 26.0
var _next_dog := 52.0
var _next_cat := 40.0
var _next_band := 46.0
var _kick_gap := 3.0
var _strikes: Array[Dictionary] = []
## Pigeons that are gone, for as long as they are still on the page.
var _gone: Array[Dictionary] = []
var _tick := 0
var _forget := FORGET
## The First Night (docs/adr/0013) sets its creatures down itself (flock()): none come
## of their own, the opening breakfast and the first small Bands included.
var scripted := false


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
	for i in CARCASSES:
		var meal := Meal.new()
		add_child(meal)
		_meals.append(meal)
	# The street it wakes in is already full of breakfast.
	if scene.crowd.abbey != null:
		scene.crowd.abbey.stock_rooms(true)
		return
	for k in (0 if scripted else 6):
		_settle(["pigeon", "hen", "pigeon", "hen", "cat", "pigeon"][k], 8.0 + 2.6 * k, true)


## The Lead Rat and its Adults are something to be afraid of.
func bold() -> bool:
	return colony.adult_count >= BOLD or not scene.forms.is_empty()


func elapsed() -> float:
	return scene.director.elapsed


# ------------------------------------------------------------------ who is about
func _population(delta: float) -> void:
	_direct -= delta
	if _direct > 0.0:
		return
	_direct = 0.8
	_forget = maxf(FORGET, scene.view_rect().size.length() * 0.5 + 12.0)
	var now := elapsed()
	# A lone Lead Rat that has fed on Prey has its first Pup on the street.
	if _first_litter and now >= 55.0 and eaten > 0:
		_first_litter = false
		if colony.sim.rat_count() == 0:
			colony.spawn_pup(lead.position)
	if scene.crowd.abbey != null:
		scene.crowd.abbey.stock_rooms(false)
		return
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
		if now < 45.0:
			kind = "hen" if dice.randf() < 0.45 else "pigeon"
		elif now >= _next_pig:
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
		if not bold() and _cats() < 2:
			_settle("cat", dice.randf_range(20.0, 26.0), false)
	# The first people come by the handful.
	if now >= _next_band and now < EARLY and scene.crowd.has_method("send"):
		_next_band = now + dice.randf_range(25.0, 34.0)
		var early_kind: String = "pitchfork_levy" if scene.crowd.has_method("is_countryside") and bool(scene.crowd.call("is_countryside")) else "ratters"
		scene.crowd.send(early_kind, dice.randi_range(2, 3))


## Puts a flock down in a street out of sight, before the Lead Rat if it can.
func _settle(kind: String, away: float, opening: bool) -> void:
	var spec: Array = KINDS[kind]
	var at := Vector3.INF
	var best := INF
	var shown: Rect2 = scene.view_rect(3.0)
	for attempt in 14:
		var a := dice.randf() * TAU
		var out := Vector3(cos(a), 0, sin(a) * (0.7 if opening else 1.0))
		var p := lead.position + out * away
		while not opening and shown.has_point(Vector2(p.x, p.z)):
			p += out * 3.0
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
	var guarded := kind == "hen" and dice.randf() < ROOSTER
	for k in dice.randi_range(spec[3], spec[4]):
		var one := _put(kind, at, 1.7 if kind in ["pigeon", "hen"] else 1.2)
		if one == null:
			return
		# Every hen may have hatched; the first of a guarded flock always has.
		if kind == "hen" and (guarded and k == 0 or dice.randf() < 0.6):
			for n in dice.randi_range(1, 2):
				var chick := _put("chick", one.position, 0.8)
				if chick:
					chick.mother = one
					one.chicks += 1
	if guarded:
		_put("rooster", at, 1.0)


## A flock of `count` of `kind` set down round `at` by the First Night: hens with
## `chicks` each. Returns them (chicks after their mothers).
func flock(kind: String, at: Vector3, count: int, chicks := 0, spread := 1.4) -> Array[Creature]:
	_flocks += 1
	var out: Array[Creature] = []
	for k in count:
		var one := _put(kind, at, spread)
		if one == null:
			break
		out.append(one)
		for n in chicks:
			var chick := _put("chick", one.position, 0.8)
			if chick:
				chick.mother = one
				one.chicks += 1
				out.append(chick)
	return out


## One creature, set down round `at`.
func _put(kind: String, at: Vector3, spread: float) -> Creature:
	if creatures.size() >= CAP:
		return null
	var spec: Array = KINDS[kind]
	var c: Creature = _idle.pop_back() if _idle.size() else _new()
	if c.has_meta("kennel"):
		c.remove_meta("kennel")
	c.kind = kind
	c.flock = _flocks
	c.state = GRAZE
	c.velocity = Vector3.ZERO
	c.knock = Vector3.ZERO
	c.yaw = dice.randf() * TAU
	c.wait = dice.randf_range(0.2, 2.0)
	c.gap = dice.randf_range(0.6, 2.0)
	c.size = float(spec[5]) * dice.randf_range(0.92, 1.1)
	c.mother = null
	c.hens = 0
	c.enraged = false
	if kind == "rooster":
		for bird in creatures:
			if bird.flock == c.flock and bird.kind == "hen":
				c.hens += 1
	c.chicks = 0
	c.scan = 0.0
	c.threat = Vector3.INF
	c.hurt = 0.0
	c.nick = 0.0
	c.peck = 0.0
	c.aloft = 1.0
	c.bank = 0.0
	c.remove_meta("down")
	var place := at + Vector3(dice.randf_range(-1, 1), 0, dice.randf_range(-1, 1)) * spread
	var flat := colony.nav.resolve_xy(Vector2(place.x, place.z))
	c.position = Vector3(flat.x, 0, flat.y)
	c.spot = c.position
	c.infection.renew(spec[0])
	c.add_to_group("townsfolk")
	creatures.append(c)
	return c

func _new() -> Creature:
	var c := Creature.new()
	c.order = creatures.size() + _idle.size()
	c.add_to_group("prey")
	# It joins "townsfolk" only after it is in the tree: the director counts
	# whoever enters in that group, and an animal is not a death.
	add_child(c)
	c.infection.died.connect(_fall.bind(c))
	c.infection.bitten.connect(_bitten.bind(c))
	return c


func _leave(c: Creature) -> void:
	if c.lane != null:
		_end_stampede(c)
	c.state = AWAY
	if c.mother:
		c.mother.chicks -= 1
		c.mother = null
	for other in creatures if c.chicks else []:
		if other.mother == c:
			other.mother = null
	c.chicks = 0
	c.remove_from_group("townsfolk")
	c.infection.set_physics_process(false)
	creatures.erase(c)
	_idle.append(c)


func _cats() -> int:
	return creatures.reduce(func(n: int, c: Creature) -> int: return n + int(c.kind == "cat"), 0)


## A cat the town sent: here it can be hurt like any other animal.
func adopt(cat: Node3D) -> void:
	if _cats() <= CATS - 2 and creatures.size() <= CAP - 2:
		_flocks += 1
		_put("cat", cat.global_position, 0.0)
		_put("cat", cat.global_position, 1.2)
	cat.queue_free()


# ------------------------------------------------------------------ what they do
func _physics_process(delta: float) -> void:
	if get_tree().paused or scene == null:
		return
	_clock += delta
	_tick += 1
	if not scene.director.has_ended():
		if not scripted:
			_population(delta)
		_pounce = maxf(0.0, _pounce - delta)
		_kick_gap = maxf(0.0, _kick_gap - delta)
		if not bold() and _kick_gap <= 0.0:
			_kick()
	_step_strikes(delta)
	# Keep flock order and apply exits and pounces before the next creature.
	var before := Time.get_ticks_usec() if PerfCounters.on else 0
	PreyWalker.advance(self, creatures, lead, colony, delta, _tick, _forget, POUNCE_REACH, COWED)
	if PerfCounters.on:
		PerfCounters.add(&"prey_move_us", Time.get_ticks_usec() - before)
	for meal in _meals:
		if meal.meals_left > 0:
			meal.age += delta
			if meal.age > 90.0:
				meal.meals_left = 0
				meal.eaten = true
				meal.remove_from_group("corpses")
	_step_carcasses(delta)
	if figures and (scene._camera.size < 55.0 or floori(_clock * 12.0) != floori(_drawn_at * 12.0)):
		var step := _clock - _drawn_at
		_drawn_at = _clock
		figures.begin()
		_draw(step)
		figures.finish(step)


## Where the nearest rat is, the Lead Rat or one of its Adults, within `reach`.
func _rat_near(c: Creature, to: Vector3, gap: float, reach: float, delta: float) -> Vector3:
	c.scan -= delta
	if c.scan <= 0.0:
		c.scan = 0.2
		c.threat = Vector3.INF
		if gap < reach:
			c.threat = c.position + to
		elif gap < reach + 12.0:
			var near: Dictionary = colony.query_crowd(c.position, reach)
			if int(near["count"]) > 0:
				c.threat = near["nearest"]
	return c.threat


## The feet land just short of the target. Only the marked fan in front
## of them can hit. A short approach never throws the animal backwards.
func _aim(c: Creature, at: Vector3, back: float) -> Vector3:
	var d := Vector3(at.x - c.position.x, 0, at.z - c.position.z)
	var facing := d.normalized() if d.length_squared() > 0.0001 else Vector3(sin(c.yaw), 0, cos(c.yaw))
	c.landing = Vector3(at.x, 0, at.z) - facing * minf(back, d.length())
	c.yaw = atan2(facing.x, facing.z)
	return facing


## A mother pecks straight down. A rooster rises and kicks with both spurs.
func _guard(c: Creature, to: Vector3, gap: float, delta: float) -> void:
	var temper: Array = TEMPER[c.kind]
	var spring: float = temper[3] * (0.5 if c.enraged else 1.0)
	match c.state:
		FLEE, FLY, STALK:
			c.state = GRAZE
		GRAZE:
			var near := _rat_near(c, to, gap, temper[0], delta)
			if near.is_finite() and c.gap <= 0.0 and _strikes.size() < 2:
				c.state = STARTLE
				c.wait = temper[1]
				c.velocity = Vector3.ZERO
				if figures:
					figures.puff(c.position, 3)
					figures.squeal(c.position + Vector3.UP * 1.1 * c.size, c.size)
			elif c.position.distance_squared_to(c.spot) > 16.0 and c.gap > 0.0:
				c.velocity = (c.spot - c.position).limit_length(1.0) * 2.6
			else:
				_wander(c, 1.0, 1.4)
		STARTLE:
			c.velocity = Vector3.ZERO
			if c.threat.is_finite():
				var at: Vector3 = lead.position if gap < float(temper[0]) + 1.5 else c.threat
				c.yaw = lerp_angle(c.yaw, atan2(at.x - c.position.x, at.z - c.position.z), 1.0 - exp(-14.0 * delta))
				if c.wait <= 0.0:
					if at == lead.position:
						at += (lead.velocity as Vector3) * 0.22
					at = c.position + (at - c.position).limit_length(temper[2])
					var kick := c.kind == "rooster"
					var facing := _aim(c, at, 0.92 if kick else 0.35)
					var ready := _telegraph(c.landing, SPUR_REACH, spring, c, temper[5], facing, SPUR_HALF) if kick else _telegraph(at, temper[4], spring, c, temper[5])
					if not ready:
						c.gap = 0.45
						c.state = GRAZE
						return
					c.state = SPRING
					c.wait = spring
					c.velocity = (c.landing - c.position) / spring
			elif c.wait <= 0.0:
				c.state = GRAZE
		SPRING:
			if c.kind == "rooster":
				c.position.y = sin(clampf(c.wait / spring, 0.0, 1.0) * PI) * 0.90
			if c.wait <= 0.0:
				c.state = GRAZE
				c.velocity = Vector3.ZERO
				c.peck = 0.25
				c.gap = dice.randf_range(1.2, 1.9)


## Stalks the nearest rat and springs. Before a Colony it runs.
func _cat(c: Creature, to: Vector3, gap: float, delta: float) -> void:
	var near := _rat_near(c, to, gap, 10.0, delta)
	if c.state not in [SPRING, FLEE] and c.gap <= 0.0 and near.is_finite() and (bold() or (c.scan == 0.2 and int(colony.query_crowd(c.position, 5.0)["count"]) >= 8)):
		c.state = FLEE
		c.wait = 1.5
	match c.state:
		GRAZE:
			_wander(c, 1.5, 6.0)
			if near.is_finite() and c.gap <= 0.0:
				c.state = STALK
		STALK:
			if not near.is_finite():
				c.state = GRAZE
				c.spot = c.position
				return
			var way := near - c.position
			c.velocity = way.normalized() * (4.4 if way.length() > 4.5 else 2.0)
			if c.gap <= 0.0 and way.length() < 3.9 and _strikes.size() < 3:
				var at := near
				if gap < 4.4:
					at = lead.position + (lead.velocity as Vector3) * 0.3
				at = c.position + (at - c.position).limit_length(4.4)
				if not _telegraph(at, 0.72, 0.66, c, CAT_DAMAGE):
					c.gap = 0.45
					return
				c.state = STARTLE
				c.wait = 0.48
				_aim(c, at, 0.0)
				c.velocity = Vector3.ZERO
		STARTLE:
			c.velocity = Vector3.ZERO
			if c.wait <= 0.0:
				c.state = SPRING
				c.wait = 0.18
				c.velocity = (c.landing - c.position) / 0.18
		SPRING:
			c.position.y = sin(clampf(c.wait / 0.18, 0.0, 1.0) * PI) * 0.94
			if c.wait <= 0.0:
				# It sits over what it caught, after a moment pinning it (drawn).
				c.peck = 0.34
				c.state = GRAZE
				c.velocity = Vector3.ZERO
				c.spot = c.position
				c.gap = dice.randf_range(2.1, 2.8)
				c.wait = 1.6
		FLEE:
			c.velocity = -to.normalized() * 6.2
			if c.wait <= 0.0:
				c.state = GRAZE
				c.spot = c.position
				c.velocity = Vector3.ZERO


## How near the Lead Rat may come: a Colony in full charge is seen from further.
func _alarm(base: float) -> float:
	return base + (1.4 if lead.surging else 0.0) + 0.16 * Vector2(lead.velocity.x, lead.velocity.z).length()


func _wander(c: Creature, pace: float, reach: float) -> void:
	c.wander(dice, pace, reach)


func _glide(c: Creature, delta: float) -> void:
	# Some come down again further on.
	if c.position.distance_to(lead.position) > 11.0 and not c.has_meta("down") and dice.randf() < 0.4:
		c.set_meta("down", true)
	if c.has_meta("down"):
		# Down in a glide, braking over the last of it; never into a house.
		var low := smoothstep(2.6, 0.6, c.position.y)
		var sink := lerpf(-2.9, -1.5, low)
		if c.position.y < 9.0 and c.wait > -9.0 and colony.nav.is_blocked_xy(c.position.x, c.position.z):
			sink = 0.0
		else:
			var slow := exp(-delta * (0.35 + 2.4 * low))
			c.velocity.x *= slow
			c.velocity.z *= slow
		c.velocity.y = lerpf(c.velocity.y, sink, 1.0 - exp(-4.0 * delta))
		if c.position.y <= 0.1 and sink < 0.0:
			c.remove_meta("down")
			c.aloft = 0.0
			c.bank = 0.0
			c.position.y = 0.0
			c.velocity = Vector3.ZERO
			c.state = GRAZE
			c.spot = c.position
			c.wait = 1.0
			c.add_to_group("townsfolk")
	elif c.wait < -1.4:
		if figures and _gone.size() < 16:
			_gone.append({"pos": c.position, "vel": c.velocity, "yaw": c.yaw, "size": c.size, "order": c.order, "t": c.aloft})
		_leave(c)


## Run the strip that was shown, even if the player sidesteps. A stop
## against a wall or in open ground gives the Colony time to pile on.
func _pig(c: Creature, to: Vector3, gap: float, delta: float) -> void:
	match c.state:
		GRAZE:
			_wander(c, 0.7, 2.0)
			if gap > PIG_RUN or c.gap > 0.0 or lead.is_dead or lead.is_hidden:
				return
			c.gap = 0.4
			var facing := to / gap if gap > 0.01 else Vector3(sin(c.yaw), 0, cos(c.yaw))
			var reach := _pig_reach(c.position, facing)
			if reach < maxf(2.4, gap - 0.1) or _strikes.size() >= 3:
				return
			var end := c.position + facing * reach
			for strike in _strikes:
				var other: DangerZone = strike.zone
				var close := Geometry3D.get_closest_point_to_segment(other.danger_center, c.position, end)
				if close.distance_to(other.danger_center) < PIG_HALF + other.danger_radius:
					return
			c.state = STARTLE
			c.wait = 1.25 if scripted else PIG_WINDUP
			c.yaw = atan2(facing.x, facing.z)
			c.velocity = Vector3.ZERO
			c.knock = Vector3.ZERO
			var lane := Stampede.new()
			add_child(lane)
			c.lane = lane
			lane.finish = end
			lane.arc_dir = facing
			lane.rotation.y = c.yaw
			lane.lane_half_width = PIG_HALF
			lane.mark(c.position, c.wait)
			lane.activate()
			_strikes.append({"zone": lane, "who": c})
		STARTLE:
			c.lane.danger_time_left = maxf(0.01, c.wait)
			if c.wait <= 0.0:
				c.state = SPRING
				c.wait = 0.0
				c.lane.previous_lead = c.lane.leading_edge(lead, c.position)
				c.lane.pass_followers(colony, c.position, c.position, true)
		SPRING:
			var lane := c.lane
			var next := c.position.move_toward(lane.finish, delta * PIG_SPEED)
			if not _pig_clear(c.position, next):
				_rest_pig(c)
				return
			lane.cross_strip(colony, lead, c.position, next, 0.75 if scripted else 1.25)
			if c.state == AWAY:
				return
			c.position = next
			if c.wait <= 0.0:
				InkEffects.play(get_tree(), &"stomp", next, lane.arc_dir, 0.55)
				c.wait = 0.14
			if next.is_equal_approx(lane.finish):
				_rest_pig(c)
			else:
				lane.mark(next, 0.01)
		REST:
			if c.wait <= 0.0:
				c.state = GRAZE
				c.spot = c.position
				c.wait = 0.8


# clear_line samples the interior only. Test the endpoint as well, even
# for a one-tick segment or a new barrier dropped after the wind-up.
func _pig_clear(origin: Vector3, end: Vector3) -> bool:
	return not colony.nav.is_blocked_xy(end.x, end.z) and colony.clear_line(origin, end)


func _pig_reach(at: Vector3, facing: Vector3) -> float:
	var across := facing.cross(Vector3.UP) * 0.57
	var reach := PIG_RUN
	for offset: Vector3 in [Vector3.ZERO, across, -across]:
		var origin := at + offset
		if _pig_clear(origin, origin + facing * reach):
			continue
		var lo := 0.0
		for i in 7:
			var mid := 0.5 * (lo + reach)
			if _pig_clear(origin, origin + facing * mid):
				lo = mid
			else:
				reach = mid
		reach = maxf(0.0, lo - 0.35)
	return reach


func _rest_pig(c: Creature) -> void:
	_end_stampede(c)
	c.state = REST
	c.wait = 3.2 if scripted else PIG_REST
	c.velocity = Vector3.ZERO
	c.knock = Vector3.ZERO
	InkEffects.play(get_tree(), &"stomp", c.position, Vector3.ZERO, 0.83)


func _end_stampede(c: Creature) -> void:
	for i in range(_strikes.size() - 1, -1, -1):
		if _strikes[i].zone == c.lane:
			_strikes.remove_at(i)
			break
	c.lane.retire()
	c.lane = null


## Rival rats square up. Half beaten they lose heart; beaten they follow.
func _rival(c: Creature, to: Vector3, gap: float) -> void:
	if bold() and gap < 6.0 and c.state != SPRING:
		c.state = GRAZE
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
				# A rival coils, then darts along its last bearing. It cannot
				# turn in the final instant to hit a rat which stepped aside.
				_aim(c, c.position + to.limit_length(2.35), 0.0)
				if _strikes.size() >= 3 or not _telegraph(c.landing, 0.75, RIVAL_DRAW + RIVAL_DART, c, RIVAL_DAMAGE):
					c.gap = 0.45
					return
				c.state = STARTLE
				c.wait = RIVAL_DRAW
				c.velocity = Vector3.ZERO
		STARTLE:
			if c.wait <= 0.0:
				c.state = SPRING
				c.wait = RIVAL_DART
				c.velocity = (c.landing - c.position) / RIVAL_DART
		SPRING:
			if c.wait <= 0.0:
				c.gap = dice.randf_range(1.5, 2.4)
				c.velocity = Vector3.ZERO
				c.state = STALK


## A stray dog springs at where the Lead Rat is going. Against a Colony it runs.
func _dog(c: Creature, to: Vector3, gap: float) -> void:
	if bold() and not c.has_meta("kennel") and c.state != SPRING:
		c.state = GRAZE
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
			if c.peck > 0.0:
				c.velocity = Vector3.ZERO
				return
			c.velocity = to.normalized() * (2.9 if gap > 3.4 else 0.0)
			c.yaw = atan2(to.x, to.z)
			if c.gap <= 0.0 and gap < 5.2 and _strikes.size() < 2:
				var at: Vector3 = lead.position + (lead.velocity as Vector3) * LEAP_TIME * dice.randf_range(0.2, 0.7)
				at = c.position + (at - c.position).limit_length(5.5)
				var facing := _aim(c, at, 1.04)
				if not _telegraph(c.landing, DOG_SNAP, LEAP_TIME, c, DOG_DAMAGE, facing, DOG_HALF):
					c.gap = 0.45
					return
				c.state = STARTLE
				c.wait = LEAP_TIME - 0.22
				c.velocity = Vector3.ZERO
		STARTLE:
			if c.wait <= 0.0:
				c.state = SPRING
				c.wait = 0.22
				c.velocity = (c.landing - c.position) / 0.22
		SPRING:
			c.position.y = sin(clampf(c.wait / 0.22, 0.0, 1.0) * PI) * 0.38
			if c.wait <= 0.0:
				c.state = STALK
				c.velocity = Vector3.ZERO
				c.gap = dice.randf_range(2.2, 3.0)


## The Lead Rat bites what it runs into.
func _pounce_on(c: Creature) -> void:
	lead.combat()
	_pounce = POUNCE_GAP
	lead._lunge_t = 0.0
	c.nick = 0.0
	c.hurt = 0.0
	InkEffects.play(get_tree(), &"lead_bite", c.position, c.position - lead.position, 0.8, 1.0)
	c.infection.bite(POUNCE, 0.0)


## Struck: a red block, squashed, thrown back; a nick and what flies off it.
func _bitten(chunk: float, c: Creature) -> void:
	if c.state == AWAY or chunk < 0.5 or c.hurt > HURT * 0.5:
		return
	c.hurt = HURT
	var away := c.position - lead.position
	away.y = 0.0
	away = away.normalized() if away.length_squared() > 0.01 else Vector3(sin(c.yaw), 0, -cos(c.yaw))
	if c.state not in [STARTLE, SPRING, FLY]:
		c.knock = away * float(KNOCK[c.kind])
	if c.nick > 0.0:
		return
	c.nick = NICK_GAP
	var middle := c.position + Vector3.UP * 0.5 * c.size
	InkEffects.play(get_tree(), &"bitten", middle, Vector3.ZERO, 0.6 + 0.6 * float(LARGE.has(c.kind)))
	if figures:
		if c.kind in ["pigeon", "hen", "chick", "rooster"]:
			figures.puff(c.position, 3)
		figures.squeal(c.position + Vector3.UP * 1.2 * c.size, c.size)
	if c.kind in ["pig", "dog", "cat", "rat"]:
		InkEffects.play(get_tree(), &"bite", c.position, away, 1.0)


# ------------------------------------------------------------------ what they leave
func _fall(c: Creature) -> void:
	if c.kind == "hen":
		for bird in creatures:
			if bird.kind == "rooster" and bird.flock == c.flock:
				bird.hens -= 1
				if bird.hens == 0:
					bird.enraged = true
					# He goes up in his feathers and crows, then comes on bristling.
					bird.fury = 0.6
					if figures:
						figures.puff(bird.position, 22)
						figures.squeal(bird.position + Vector3.UP * 1.2 * bird.size, bird.size * 1.3)
					# Infection is a percentage. Keep the fraction already lost.
					bird.infection.gain_multiplier *= 0.5
					bird.infection.slow_rate *= 0.5
	var spec: Array = KINDS[c.kind]
	var at := c.position
	var arms: Node = effects.arms
	eaten += 1
	lead.fed_or_killed()
	kinds_eaten[c.kind] = int(kinds_eaten.get(c.kind, 0)) + 1
	scene.motes.drop(at, float(spec[1]))
	if c.kind == "rat":
		joined += 1
		colony.spawn_adult_at(Vector3(at.x, 0, at.z))
		InkEffects.play(get_tree(), &"pup_mature", at)
	elif not (scripted and bool(lead.get("no_litters"))):
		# The First Night's first litters wait for the Drunkard (docs/adr/0013).
		_births += float(spec[2])
		while _births >= 1.0 and elapsed() >= 45.0:
			_births -= 1.0
			colony.spawn_pup(Vector3(at.x, 0, at.z))
	var away := at - lead.position
	away.y = 0.0
	away = away.normalized() if away.length_squared() > 0.01 else Vector3.RIGHT
	var large: bool = LARGE.has(c.kind)
	InkEffects.play(get_tree(), &"fell", at, Vector3.ZERO)
	InkEffects.play(get_tree(), &"rat_splat", at, Vector3.ZERO, 0.6 + 0.6 * float(large))
	if figures:
		figures.squeal(at + Vector3.UP * 1.2 * c.size, c.size * 1.4)
		if c.kind in ["pigeon", "hen", "chick", "rooster"]:
			figures.puff(at, {"chick": 5, "rooster": 22}.get(c.kind, 12))
	if large:
		InkEffects.play(get_tree(), &"gore", at, away, 1.3)
		InkEffects.play(get_tree(), &"gore", at, away.rotated(Vector3.UP, 2.2), 0.9)
		GameFeel.punch_camera(get_tree(), away, 0.08)
	var meal: Meal = null
	if int(spec[6]) > 0:
		meal = _take_meal_slot()
		meal.generation += 1
		meal.max_meals = int(spec[6])
		meal.meals_left = int(spec[6])
		meal.eaten = false
		meal.age = 0.0
		meal.kind = c.kind
		meal.yaw = c.yaw
		meal.size = c.size
		meal.position = Vector3(at.x, 0.0, at.z)
		if not meal.is_in_group("corpses"):
			meal.add_to_group("corpses")
	if int(spec[6]) >= 3:
		GameFeel.hitstop(get_tree(), 0.06, 0.2, 1)
		lead.health = minf(lead.max_health, lead.health + 1.0)
	elif c.kind != "rat":
		lead.health = minf(lead.max_health, lead.health + 0.15)
	if c.kind != "rat":
		if _carcasses.size() >= CARCASSES:
			var old: Dictionary = _carcasses.pop_front()
			var old_meal := old.get("meal") as Meal
			if old_meal != null and old_meal != meal and old_meal.generation == int(old.get("generation", -1)) and old_meal.meals_left > 0:
				old_meal.meals_left = 0
				old_meal.eaten = true
				old_meal.remove_from_group("corpses")
		var toss := away * float(KNOCK[c.kind]) * 0.9 + Vector3.UP * (3.0 if large else 4.4)
		if arms.blast_force > 0.0:
			var out: Vector3 = at - arms.blast_at
			out.y = 0.0
			toss = out.normalized() * arms.blast_force * 0.8 + Vector3.UP * arms.blast_force * 0.8
		_carcasses.append({"kind": c.kind, "pos": at, "vel": toss, "yaw": c.yaw, "size": c.size, "t": 0.0,
			"spin": dice.randf_range(7.0, 13.0) * (-1.0 if dice.randf() < 0.5 else 1.0), "bounced": false,
			"life": 90.0 if meal != null else 7.0, "meal": meal, "generation": meal.generation if meal != null else 0})
	_leave(c)


func _take_meal_slot() -> Meal:
	var busy: Variant = lead.get("feeding_corpse") if is_instance_valid(lead) else null
	var oldest: Meal = null
	for meal in _meals:
		if meal.meals_left <= 0:
			return meal
		if meal != busy and (oldest == null or meal.age > oldest.age):
			oldest = meal
	return oldest if oldest != null else _meals[0]


func _step_carcasses(delta: float) -> void:
	for i in range(_carcasses.size() - 1, -1, -1):
		var f := _carcasses[i]
		f.t += delta
		var meal := f.get("meal") as Meal
		if meal != null:
			if meal.generation != int(f.get("generation", -1)) or meal.meals_left <= 0:
				f.life = minf(float(f.life), float(f.t) + 0.45)
				f.meal = null
				meal = null
		if f.t > f.life:
			if meal != null and meal.generation == int(f.get("generation", -1)) and meal.meals_left > 0:
				meal.meals_left = 0
				meal.eaten = true
				meal.remove_from_group("corpses")
			_carcasses.remove_at(i)
			continue
		if f.vel != Vector3.ZERO:
			f.vel.y -= 22.0 * delta
			f.pos += f.vel * delta
			if f.pos.y <= 0.0 and f.vel.y < 0.0:
				f.pos.y = 0.0
				if f.bounced:
					f.vel = Vector3.ZERO
					var flat := colony.nav.resolve_xy(Vector2(f.pos.x, f.pos.z))
					f.pos = Vector3(flat.x, 0.0, flat.y)
					# A beast down for good: a handful of rats and a quick tug (gnaws.gd).
					if meal != null and GNAWED.has(f.kind):
						Gnaws.pile(get_tree(), f.pos, Gnaws.LEAST, float(GNAWED[f.kind][0]) * float(f.size), 0.0, int(GNAWED[f.kind][1]))
				else:
					f.bounced = true
					f.vel = Vector3(f.vel.x * 0.4, 2.2, f.vel.z * 0.4)
					f.spin *= 0.5
					if figures and f.kind in ["pigeon", "hen", "rooster"]:
						figures.puff(f.pos, 3)
			if meal != null:
				if f.vel == Vector3.ZERO or not colony.nav.is_blocked_xy(f.pos.x, f.pos.z):
					meal.position = Vector3(f.pos.x, 0.0, f.pos.z)


# ------------------------------------------------------------------ what it fears
## A healthy person who sees one rat come near puts a boot out.
func _kick() -> void:
	var best: Node3D
	var near := 2.3 * 2.3
	for entry in effects.arms.around(lead.position, 2.6) if effects.arms.cells.size() else []:
		if not is_instance_valid(entry):
			continue
		var p := entry as Node3D
		if p.is_in_group("prey") or p.is_in_group("exterminator") or p.is_in_group("raid_quarry") or not p.is_in_group("townsfolk"):
			continue
		if p.get("may_fight") != true:
			continue
		var d := p.global_position.distance_squared_to(lead.position)
		if d < near and p.get_node("Infection").value < 45.0:
			near = d
			best = p
	if best == null:
		return
	_kick_gap = KICK_GAP
	var at: Vector3 = lead.position + (lead.velocity as Vector3) * KICK_TIME * 0.35
	at = best.global_position + (at - best.global_position).limit_length(2.4)
	if not _telegraph(at, KICK_RADIUS, KICK_TIME, best, KICK_DAMAGE):
		return
	if best.is_in_group("crowd"):
		best.state = best.STRIKE
		best.wait = KICK_TIME + 0.2


## One readable attack per patch of street. Competing attackers recover before
## trying again, so a kick cannot conceal a shorter peck at the same feet.
func _telegraph(at: Vector3, radius: float, time: float, who: Node3D, damage: float, facing := Vector3.ZERO, half := 0.0) -> bool:
	for strike in _strikes:
		var other: DangerZone = strike.zone
		if DangerZone.circle_contains(at, radius + other.danger_radius, other.danger_center):
			return false
	# The page prints these DangerZones directly. An extra torus would
	# incorrectly suggest that a dodge behind the animal is dangerous.
	var zone := DangerZone.new()
	add_child(zone)
	at.y = 0.0
	if half > 0.0:
		zone.set_arc(at, facing, radius, half, 0.0, time)
	else:
		zone.set_meta(&"enemy_rim", true)
		zone.set_circle(at, radius, time)
	zone.position = at
	zone.activate()
	_strikes.append({"zone": zone, "left": time, "who": who, "damage": damage})

	return true


func _step_strikes(delta: float) -> void:
	for i in range(_strikes.size() - 1, -1, -1):
		var s := _strikes[i]
		var zone: DangerZone = s.zone
		if zone is Stampede:
			continue
		s.left -= delta
		zone.danger_time_left = s.left
		var who: Variant = s.who
		var able: bool = is_instance_valid(who) and not who.get_node("Infection").is_dead() and (who.state in [STARTLE, SPRING] if who is Creature else who.get("may_fight") == true)
		if able and s.left > 0.0:
			continue
		if able:
			var kind: String = who.kind if who is Creature else "kick"
			if zone.arc_half > 0.0:
				colony.hit_rats_in_arc(zone.danger_center, zone.arc_dir, zone.danger_radius, zone.arc_half, zone.arc_feet, false, s.damage * (2.0 if kind == "rooster" and who.enraged else 1.0), kind)
			elif kind == "rat":
				if not lead.is_dead and not lead.is_hidden and zone.danger_contains(lead.damage_point(zone.danger_center)):
					lead.hit(s.damage, who.global_position, kind)
			else:
				colony.hit_rats_in_circle(zone.danger_center, zone.danger_radius, false, s.damage, who.global_position, kind, null if who is Creature else who)
			if not who is Creature and zone.danger_contains(lead.position):
				lead.knockback(who.global_position, 2.2)
			if kind in ["rooster", "hen"] and figures:
				figures.puff(zone.danger_center, 5 if kind == "rooster" else 2)
			if kind == "dog":
				who.peck = 0.31
			var effect := &"stomp"
			match kind:
				"cat": effect = &"cat_pounce"
				"dog", "rat", "hen": effect = &"bite"
			var at := zone.danger_center + zone.arc_dir * (0.55 * zone.danger_radius if zone.arc_half > 0.0 else 0.0)
			InkEffects.play(get_tree(), effect, at, zone.arc_dir, clampf(zone.danger_radius, 0.6, 1.0))
		zone.retire()
		_strikes.remove_at(i)


# ------------------------------------------------------------------ as drawn
## A flying bird's drawing. Off the ground it beats for its life; after that a run of
## strokes, each bird at its own place in one, and a rest on the wing.
func _wings(drawing: int, order: int, at: Vector3, speed: float, down: bool) -> int:
	if down:
		if at.y < 1.5:
			return Birds.FLARE if drawing % 3 or at.y < 0.5 else Birds.LEVEL
		return Birds.GLIDE if (drawing + order * 5) % 17 < 13 else Birds.BEAT[drawing & 3]
	if drawing < 10:
		return [Birds.UP, Birds.DOWN, Birds.FOLD][(drawing + order) % 3] if drawing else Birds.UP
	var turn := (drawing + order * 7) % (19 + order % 5)
	if turn >= 13 and speed < 3.0:
		return Birds.GLIDE
	return Birds.BEAT[(drawing + order) & 3]


func _fly(pos: Vector3, velocity: Vector3, yaw: float, size: float, drawing: int, order: int, bank: float, down: bool) -> void:
	var pose := _wings(drawing, order, pos, velocity.y, down)
	var tilt := Vector3.ZERO
	if not UiKit.reduce_motion():
		if pose in Birds.BEAT:
			pos.y += float(Birds.RISE[pose - Birds.UP]) * size * smoothstep(0.1, 0.6, pos.y)
		# It rolls into the turn, a notch at a time.
		tilt.z = snappedf(clampf(-bank * 0.85, -0.75, 0.75), 0.15)
	if down and pose == Birds.LEVEL:
		# Braking: the body stands up against the stroke.
		tilt.x = -0.7
	elif pose != Birds.FLARE:
		tilt.x = snappedf(clampf(-velocity.y * 0.075, -0.40, 0.25), 0.1)
	figures.draw("pigeon", pose, pos, yaw, size * (1.0 + 0.05 * pos.y), tilt)


## A cat's drawing. Before the spring it sinks, works its haunches from side to
## side and coils: the tell, all of STARTLE. In the air it leaves the ground, then
## stretches its whole length; it lands on what it caught. Struck, it arches.
func _cat_pose(c: Creature, phase: int) -> int:
	if c.hurt > 0.0:
		return Figures.CAT_ARCH
	match c.state:
		STARTLE:
			var drawing := int((0.48 - c.wait) * 12.0)
			if drawing <= 0:
				return Figures.CAT_SINK
			return Figures.CAT_COIL if drawing >= 5 else Figures.CAT_WIGGLE + (drawing + 1) % 2
		SPRING:
			return Figures.CAT_LEAP if c.wait > 0.10 else Figures.CAT_REACH
		FLEE:
			return Figures.CAT_RUN + phase % 4
	if c.peck > 0.0:
		return Figures.CAT_PIN
	if c.velocity.length_squared() > 9.0:
		return Figures.CAT_RUN + phase % 4
	if c.velocity != Vector3.ZERO:
		return (Figures.CAT_STALK if c.state == STALK else Figures.CAT_WALK) + (phase / 2) % 4
	# Sitting; now and then the tail tip goes and the head turns.
	return Figures.CAT_SIT + int((phase + c.order * 7) % 41 > 34)


func _draw(delta: float) -> void:
	var beat := floori(_clock * 12.0)
	var view: Rect2 = scene.crowd.view.grow(3.0)
	var cam := get_viewport().get_camera_3d()
	var wide := cam != null and cam.size >= 38.0
	var before := Time.get_ticks_usec() if PerfCounters.on else 0
	PreyWalker.pack(self, creatures, figures, view, wide, beat, delta, UiKit.reduce_motion(), Run, Figures.Rats.RUN.size())
	if PerfCounters.on:
		PerfCounters.add(&"prey_pack_us", Time.get_ticks_usec() - before)
	for i in range(_gone.size() - 1, -1, -1):
		var g := _gone[i]
		g.t += delta
		g.pos += g.vel * delta
		if g.t > 12.0 or not view.grow(g.pos.y).has_point(Vector2(g.pos.x, g.pos.z)):
			_gone.remove_at(i)
			continue
		_fly(g.pos, g.vel, g.yaw, g.size, int(float(g.t) * 12.0), g.order, 0.0, false)
	for f in _carcasses:
		# Each kind has its own drawing to lie dead in, stiff, drawn about its middle.
		var dead: Array = Figures.DEAD[f.kind]
		var drawn: int = dead[0]
		var rest: float = float(dead[1]) * float(f.size)
		var roll: float = dead[2]
		var height := (0.95 if f.kind in ["pig", "dog", "cat"] else 0.42) * float(f.size)
		var shown: float = float(f.size) * clampf((float(f.life) - float(f.t)) * 2.0, 0.0, 1.0)
		if f.vel != Vector3.ZERO and not UiKit.reduce_motion():
			# Head over heels, in red for the first drawing.
			roll += floorf(f.t * 12.0) / 12.0 * f.spin
			figures.draw(f.kind, drawn, f.pos + Vector3.UP * maxf(rest, height * 0.6), f.yaw, shown, Vector3(0, 0, roll), Vector3.ONE, f.t < 0.09)
		else:
			figures.draw(f.kind, drawn, f.pos + Vector3.UP * rest, f.yaw, shown, Vector3(0, 0, roll))
