extends "res://scripts/modes/endless/church/encounter.gd"
## The Inquisitor. He burns crosses into the streets, which stand as walls of
## light, and throws a chain that drags the Lead Rat to his pyre. The chain
## breaks when it is outrun, or when its links are bitten through; then he is on
## his knees, and only then is he open. Halberdiers walk with him.

const PrintedMark := preload("res://scripts/modes/endless/church/printed_mark.gd")
const Meshes := preload("res://scripts/modes/endless/church/inquisitor_meshes.gd")
const BIG := 3.1                # a boss at the Church's usual 55-70 m view (8-14 % of its height)
const PACE := 2.9
const ARM := 9.5 * MARK                # of a burning cross
const HALF := 1.15 * MARK
const BURN := 4.2
const CROSS_WARN := 1.55
const VERDICT_WARN := 1.7
const BRAND_SIZE := Vector2(7.0 * MARK, HALF)
const SENTENCE_SIZE := Vector2(4.5, 1.0) * MARK
const TAKES := 0.10             # of the Colony, by one cross
const CAST_AIM := 0.75
const CHAIN_HALF := 0.85 * MARK
const CAST_LOCK := 0.65
const LENGTH := 15.0 * MARK
const SNAP := 11.5 * MARK              # metres of chain before it breaks
const HELD_AT_LEAST := 0.5
const DRAG := 3.7               # metres a second
const PYRE := 3.1 * MARK
const PYRE_AT := 3.4            # in front of him
const LINKS := 3
const LEAD_DAMAGE := 1.0        # usual cross strike hit on the Lead Rat
const GREAT_HALF := 1.45 * MARK        # half-width of each arm of the great cross
const GREAT_BURN := 2.6         # seconds the great cross burns across the street
## His crosses are the Church's: upright, the head up the page, the foot run long down
## it, the beam crossing a third of the way down (beta 3, the owner: at a turn of 45
## degrees the even arms read as an X). Each is [head, half the beam, foot] as parts
## of the cross's `size.x`; a tilt of a few degrees, no more, keeps it crooked.
const LATIN := Vector3(0.6, 0.7, 1.25)
const SENTENCE_LATIN := Vector3(0.40, 0.50, 0.56)   # three in a row, each centre clear of the last
const GREAT_LATIN := Vector3(0.5, 0.6, 1.0)
const TILT := 0.12

enum { STALK, RAISE, CASTING, HAUL, OPEN, PRAY, REEL, GREAT, BRAND, SENTENCE }

## What his Infection may climb by, in a second.


class Cross extends RefCounted:
	var patch: Light.Patch
	var at := Vector3.ZERO
	var dir := Vector3.RIGHT
	var size := Vector2(ARM, HALF)
	var shape := LATIN
	var duration := BURN
	var t := 0.0
	var wait := 0.0
	var lit := false
	var quota := 0.0

	func inside(p: Vector3) -> bool:
		return latin(p, at, dir, size, shape)

	## The longest arm, from the crossing.
	func reach() -> float:
		return size.x * maxf(shape.x, maxf(shape.y, shape.z))

	## Whether `p` is on a cross crossing at `at`, its beam along `dir`, its head towards
	## UP x dir (up the page when `dir` is +X), each arm `size.y` to either side of its line.
	static func latin(p: Vector3, at: Vector3, dir: Vector3, size: Vector2, shape: Vector3) -> bool:
		var x := p.x - at.x
		var z := p.z - at.z
		var u := x * dir.x + z * dir.z
		var v := z * dir.x - x * dir.z
		return (absf(u) < size.x * shape.y and absf(v) < size.y) or (absf(u) < size.y and v > -size.x * shape.x and v < size.x * shape.z)


var state := STALK
var left := 2.2
var him: Soul
var turns := 0                  # attacks so far
var _brand_ready := 0.0
var _driven := false
var crosses: Array[Cross] = []
var aim := Vector3.BACK
var chained := false
var hooked := 0.0
var thrown := -1.0              # how far the chain is out, 0..1
var end := Vector3.ZERO         # where it ends
var links: Array[Soul] = []
var pyre: Light.Patch
var lane: Light.Patch
var _great_patch: Light.Patch
var _great_at := Vector3.ZERO
var _great_dir := Vector3.RIGHT
var _burnt := -1.0
var _fell := 0.0
var _broken: Array = []         # links flying apart are bits; this is the slack left
var _strides := 0.0
var _hit := 0.0
# What is drawn (inquisitor_meshes.gd): how long he has been doing what he does, why he
# reels, when a cross last lit, and the drawing on the page and where.
var _was := -1
var _in := 0.0
var _reel_kind := ""
var _struck := -INF
var _drawn := "inq_bide"
var _drawn_xf := Transform3D()
## Where his cross lies when he has let it go: along the street at his right, towards the page.
const DROPPED_AT := Vector3(1.8, 0.05, 1.3)
const DROPPED_TURN := -PI * 0.5 + 0.25


func begin() -> void:
	him = add_soul("inquisitor", 1.0)
	him.size = BIG
	him.infection.cleanse_rate = 1.0
	him.infection.bitten.connect(func(_c: float) -> void: _hit = 0.12)
	for k in 3 + pilgrimage:
		var s := add_soul("pike", 34.0, "cone", position + Vector3(dice.randf_range(-2, 2), 0, dice.randf_range(-2, 2)))
		var a := TAU * k / (3 + pilgrimage) + 0.5
		s.post = Vector3(cos(a), 0, sin(a)) * 3.0
	init_great_blow(LEAD_DAMAGE)


func step(delta: float) -> void:
	if over:
		_come_down(delta)
		return
	_hit = maxf(0.0, _hit - delta)
	if state not in [BRAND, SENTENCE]:
		keep_up()
	_step_crosses(delta)
	var off := to_lead() if state == HAUL else attack_point() - position
	var face := atan2(off.x, off.z)
	left -= delta
	match state:
		STALK:
			var dir := along(position)
			var pace := minf(6.0, (PACE + maxf(0.0, off.length() - 14.0) * 0.25) * haste())
			if off.length() > 7.0 and dir != Vector3.ZERO:
				position += dir * pace * delta
				heading = heading.lerp(dir, 1.0 - exp(-5.0 * delta)).normalized()
				him.yaw = lerp_angle(him.yaw, atan2(heading.x, heading.z), 1.0 - exp(-7.0 * delta))
				_strides += pace * delta
			else:
				him.yaw = lerp_angle(him.yaw, face, 1.0 - exp(-7.0 * delta))
			if great != null and great.ready():
				_begin_great()
			elif not (great != null and great.film_fast and great.casts == 0) and left <= 0.0:
				_turn(off.length())
		RAISE, BRAND, SENTENCE:
			him.yaw = lerp_angle(him.yaw, face, 1.0 - exp(-7.0 * delta))
			if left <= 0.0:
				_driven = state == BRAND
				if state == SENTENCE:
					_reel(1.3, "sentence")
				else:
					_reel(1.5, "brand")
		CASTING:
			if left > CAST_LOCK / haste():
				aim = aim.lerp(off.normalized(), 1.0 - exp(-8.0 * delta)).normalized()
			him.yaw = lerp_angle(him.yaw, atan2(aim.x, aim.z), 1.0 - exp(-12.0 * delta))
			lane.put(position + aim * 0.6, aim, Vector2(LENGTH, CHAIN_HALF))
			lane.warn(1.0 - left / ((CAST_AIM + CAST_LOCK) / haste()))
			danger_lane(position + aim * 0.6, aim, LENGTH, CHAIN_HALF, maxf(0.05, left))
			if left <= 0.0:
				_throw()
		HAUL:
			_haul(delta, off)
		OPEN:
			if left <= 0.0 and not shrug.active:
				if not begin_shrug(false, -1.0, func() -> void:
					if not over and state == OPEN:
						left = 1.0 / haste()
						state = STALK):
					left = 1.0 / haste()
					state = STALK
		REEL:
			if left <= 0.0:
				left = 1.3 / haste()
				state = STALK
		PRAY:
			if left <= 0.0 and him.infection.ward_left <= 0.0:
				_reel(1.2, "pray")
		GREAT:
			_step_great(delta, face)
	him.global_position = position
	_escort(delta, face)
	if thrown >= 0.0 and state != HAUL and state != CASTING:
		thrown -= delta * 4.0
	if state != _was:
		_was = state
		_in = 0.0
	else:
		_in += delta


# ------------------------------------------------------------------ crosses
func _turn(distance: float) -> void:
	# Every fourth attack is the stake ring. Only the second cross can reach out to 20 m.
	var far := to_lead().length()
	if turns % 4 == 3:
		_stakes()
	elif turns % 3 == 1 and far > 12.0 and far <= 20.0 and crosses.size() <= 2:
		_sentence()
	elif distance >= attack_reach():
		return
	elif turns % 3 == 2:
		_aim_chain()
	elif far <= 6.0 and clock >= _brand_ready:
		_brand()
	else:
		_raise()
	turns += 1


func _stakes() -> void:
	state = SENTENCE
	cast_holy("stakes", lead.global_position, to_lead())
	left = holy.back().warn


func _brand() -> void:
	state = BRAND
	left = VERDICT_WARN / haste()
	_brand_ready = clock + 8.0
	cross_at(position, 0.0, left, Vector3.INF, BRAND_SIZE, 2.0)


func _sentence() -> void:
	state = SENTENCE
	left = VERDICT_WARN / haste()
	var dir := to_lead().normalized()
	if dir.is_zero_approx():
		dir = heading
	# Upright and short, so that each later centre is clear of the arms that light before it.
	for i in 3:
		cross_at(position + dir * (6.0 + 4.0 * i), 0.0, left + 0.3 * i, Vector3.INF, SENTENCE_SIZE, 2.0, SENTENCE_LATIN)


func _raise() -> void:
	state = RAISE
	left = CROSS_WARN / haste()
	var ahead := defence.target(lead.global_position + (lead.velocity as Vector3).limit_length(6.0) * 0.5)
	var refuge := raid.Cast.reachable(game, lead.global_position, clock, minf(4.0, left * lead.max_speed * 0.75))
	var many := 1 + int(him.infection.value >= 50.0 or pilgrimage > 0)
	for k in many:
		var at := ahead if k == 0 else position + (ahead - position).normalized() * 2.0 + (ahead - position).normalized().rotated(Vector3.UP, PI * 0.5) * 6.0 * (1.0 if dice.randf() < 0.5 else -1.0)
		cross_at(at, dice.randf_range(-TILT, TILT), left + 0.35 * k, refuge)


func cross_at(at: Vector3, turn: float, when: float, refuge: Vector3, size := Vector2(ARM, HALF), duration := BURN, shape := LATIN) -> void:
	if crosses.size() >= 5:
		return
	var c := Cross.new()
	c.at = Vector3(at.x, 0, at.z)
	c.dir = Vector3(cos(turn), 0, sin(turn))
	c.size = size
	c.shape = shape
	c.duration = duration
	if refuge.is_finite() and c.inside(refuge):
		var side := c.dir.cross(Vector3.UP)
		c.at = refuge + (c.dir + side) * (size.y + 0.8)
	c.wait = when
	c.t = when
	c.patch = PrintedMark.new(self, Light.CROSS, c.at, c.dir, size, shape)
	crosses.append(c)


func _step_crosses(delta: float) -> void:
	_sear_t -= delta
	var now := _sear_t <= 0.0
	if now:
		_sear_t = 0.2
	for i in range(crosses.size() - 1, -1, -1):
		var c := crosses[i]
		c.t -= delta
		if not c.lit:
			c.patch.warn(1.0 - c.t / c.wait)
			_cross_zones(c, maxf(0.05, c.t))
			if c.t <= 0.0:
				c.lit = true
				c.t = c.duration
				c.quota = float(share(TAKES, 3))
				c.patch.burn()
				_struck = clock
				colony.knockback_rats_in_circle(c.at, 3.4, 8.0, false, 0.0)
				game.squares.fell(game, c.inside, c.at, c.reach() + c.size.y)
				c.quota -= sear_rats(c.inside, LEAD_DAMAGE, 0.9)
				for k in 4:
					church.bits.spear(c.at + Vector3(0, 0.4, 0), atan2(c.dir.z, c.dir.x) + PI * 0.5 * k, 6.0, 0.34)
				impact(c.at, 0.4)
		else:
			_cross_zones(c, -1.0)
			if now:
				c.quota -= sear_rats(c.inside, 0.75, 0.9)
				bless(c.inside, 8.0, 10)
			if c.t <= 0.0:
				c.patch.close()
				crosses.remove_at(i)


func _cross_zones(c: Cross, when: float) -> void:
	var down := c.dir.cross(Vector3.UP)
	var radius := c.size.y * 1.2
	danger(c.at, radius, when)
	for arm: Array in [[c.dir, c.shape.y], [-c.dir, c.shape.y], [down, c.shape.z], [-down, c.shape.x]]:
		var long: float = c.size.x * float(arm[1])
		for r: float in [2.6, 5.0, 7.6]:
			danger(c.at + (arm[0] as Vector3) * minf(r, long - radius), radius, when)
			if r >= long - radius:
				break


func _begin_great() -> void:
	var vel: Vector3 = lead.velocity as Vector3
	var center := defence.target(Vector3(lead.global_position.x, 0.0, lead.global_position.z) + Vector3(vel.x, 0.0, vel.z).limit_length(4.0) * 0.35)
	if great == null or not great.begin_charge(center, GREAT_BURN):
		return
	state = GREAT
	_great_at = great.origin
	var turn := TILT * (0.5 if (great.casts % 2 == 1) else -0.5)
	_great_dir = Vector3(cos(turn), 0.0, sin(turn))
	_great_patch = PrintedMark.new(self, Light.CROSS, _great_at, _great_dir, Vector2(great.reach, GREAT_HALF), GREAT_LATIN)
	_great_patch.warn(0.0)


func _step_great(delta: float, face: float) -> void:
	if great == null:
		_end_great()
		return
	him.yaw = lerp_angle(him.yaw, face, 1.0 - exp(-7.0 * delta))
	var ev: String = great.advance(delta)
	if ev == "aborted":
		_end_great()
		return
	if ev == "strike":
		if _great_patch:
			_great_patch.burn()
		great.sear_step(delta, great_contains)
		bless(great_contains, 12.0, 14)
		colony.knockback_rats_in_circle(_great_at, 3.4, 8.0, false, 0.0)
		var base_a := atan2(_great_dir.z, _great_dir.x)
		for k in 4:
			church.bits.spear(_great_at + Vector3(0.0, 0.4, 0.0), base_a + PI * 0.5 * float(k), 12.0, 0.38)
		return
	if ev == "done":
		_end_great()
		return
	if great.charging():
		if _great_patch:
			_great_patch.warn(great.charge_progress())
		_great_cross_zones(maxf(0.05, great.charge_left()))
	elif great.striking():
		_great_cross_zones(-1.0)
		if great.sear_step(delta, great_contains) > 0:
			bless(great_contains, 8.0, 10)


func _end_great() -> void:
	if _great_patch:
		_great_patch.close()
		_great_patch = null
	if great != null and great.active():
		great.cancel()
	if state == GREAT:
		_reel(1.2, "vigil")


func _great_cross_zones(when: float) -> void:
	var side := Vector3(-_great_dir.z, 0.0, _great_dir.x)
	danger(_great_at, GREAT_HALF * 1.2, when)
	# The side the foot runs to (down the page), the head the other way.
	for arm: Array in [[_great_dir, GREAT_LATIN.y], [-_great_dir, GREAT_LATIN.y], [side, GREAT_LATIN.z], [-side, GREAT_LATIN.x]]:
		for r: float in [3.0, 6.5, 11.0, 16.5, 23.0]:
			if r > great.reach * float(arm[1]):
				break
			danger(_great_at + (arm[0] as Vector3) * r, GREAT_HALF * 1.2, when)


func great_contains(p: Vector3) -> bool:
	if great == null or not great.active():
		return false
	return Cross.latin(p, _great_at, _great_dir, Vector2(great.reach, GREAT_HALF), GREAT_LATIN)


func burns(p: Vector3) -> bool:
	if super.burns(p):
		return true
	if state == GREAT and great != null and great.striking() and great_contains(p):
		return true
	for c in crosses:
		if c.inside(p):
			return true
	return pyre != null and p.distance_to(_pyre_at()) < PYRE or state == CASTING and _in_lane(p)


func _in_lane(p: Vector3) -> bool:
	var q := p - position
	q.y = 0.0
	var u := q.dot(aim)
	return u > 0.6 and u < LENGTH + 0.6 and absf(q.x * aim.z - q.z * aim.x) < CHAIN_HALF


# ------------------------------------------------------------------ the chain
func _aim_chain() -> void:
	state = CASTING
	left = (CAST_AIM + CAST_LOCK) / haste()
	aim = (attack_point() - position).normalized()
	lane = PrintedMark.new(self, Light.LANE, position + aim * 0.6, aim, Vector2(LENGTH, CHAIN_HALF))


func _throw() -> void:
	if lane:
		lane.close()
		lane = null
	thrown = 0.0
	hooked = 0.0
	var held: bool = _in_lane(lead.global_position) and not lead.is_dead and not lead.is_hidden and not lead.movement.untouchable()
	# It takes whatever it goes through, a few rats and no more.
	sear(_in_lane, share(0.04, 2))
	impact(position, 0.3)
	if not held:
		end = position + aim * (LENGTH + 0.6)
		thrown = 1.0
		_drop_links(6)
		_reel(2.2, "miss")  # the weight of it turns him round
		return
	state = HAUL
	chained = true
	left = 6.0
	end = lead.global_position
	lead.hit(0.5, global_position, "chain")
	pyre = PrintedMark.new(self, Light.ROUND, _pyre_at(), Vector3.RIGHT, Vector2(PYRE, 0))
	for k in LINKS:
		var s := Soul.new("link", 42.0 / haste())
		s.infection.cleanse_rate = 4.0
		s.top_level = true
		add_child(s)
		s.infection.died.connect(func() -> void: snap())
		links.append(s)


func _pyre_at() -> Vector3:
	return position + Vector3(sin(him.yaw), 0, cos(him.yaw)) * PYRE_AT


func _haul(delta: float, off: Vector3) -> void:
	hooked += delta
	thrown = minf(1.0, thrown + delta * 8.0)
	if lead.is_dead or lead.is_hidden or lead.movement.untouchable():
		snap()
		return
	end = lead.global_position
	var far := off.length()
	him.yaw = lerp_angle(him.yaw, atan2(off.x, off.z), 1.0 - exp(-10.0 * delta))
	# He hauls hand over hand: a pull, and a moment to take a new grip.
	var pulling := fmod(hooked, 0.75) < 0.5
	if pulling and far > 1.6:
		lead.move_and_collide(-off.normalized() * DRAG * haste() * delta)
	for k in LINKS:
		links[k].global_position = position.lerp(end, (k + 1.0) / (LINKS + 1.0)) * Vector3(1, 0, 1)
	var at := _pyre_at()
	pyre.put(at, Vector3.RIGHT, Vector2(PYRE, 0))
	pyre.warn(clampf(1.0 - (Vector2(end.x - at.x, end.z - at.z).length() - PYRE * 0.6) / 8.0, 0.1, 1.0))
	danger(at, PYRE, maxf(0.1, left))
	if far > SNAP and hooked > HELD_AT_LEAST:
		snap()
	elif Vector2(end.x - at.x, end.z - at.z).length() < PYRE * 0.62 or left <= 0.0:
		_light_pyre(at)


func _light_pyre(at: Vector3) -> void:
	_unhook()
	pyre.burn()
	_burnt = 1.1
	game.squares.crush(game, at, PYRE)
	Impact.boom(colony, at, PYRE, PYRE + 1.6, 9.0, 1.75, -1, true, "pyre", self)
	for k in 10:
		church.bits.spear(at + Vector3(0, 0.4, 0), TAU * k / 10, PYRE * 1.4, 0.3)
	var gone := pyre
	pyre = null
	get_tree().create_timer(1.0, false).timeout.connect(gone.close)
	_reel(1.6, "pyre")


## Outrun, or bitten through: it flies apart and he is thrown on his knees.
func snap() -> void:
	if state != HAUL:
		return
	_unhook()
	if pyre:
		pyre.close()
		pyre = null
	_drop_links(14)
	state = OPEN
	left = 4.6 / (1.0 + 0.08 * pilgrimage)
	impact(position, 0.5)
	lead.knockback(position, 0.6)


func _unhook() -> void:
	chained = false
	thrown = 1.0
	for s in links:
		s.remove_from_group("townsfolk")
		s.queue_free()
	links.clear()


func _drop_links(n: int) -> void:
	for k in n:
		var p := _hand().lerp(end + Vector3(0, 0.4, 0), (k + 0.5) / n)
		church.bits.toss("link", p, Vector3(dice.randf_range(-3, 3), dice.randf_range(2, 6), dice.randf_range(-3, 3)), 1.4, 1.5, dice.randf_range(-9, 9))


func _hand() -> Vector3:
	return position + Basis(Vector3.RIGHT, -LEAN) * (Basis(Vector3.UP, him.yaw) * Vector3(0.0, 1.45, 0.55) * BIG)


func _reel(time: float, why := "") -> void:
	state = REEL
	left = time / haste()
	_reel_kind = why
	_was = -1


func raid_open() -> bool:
	return state == OPEN and not shrug.active


func raid_meter() -> InfectionComponent:
	return him.infection


func raid_resume() -> void:
	_reel(0.5)


func raid_pose(warded: bool) -> void:
	hush()
	_unhook()
	state = PRAY if warded else OPEN
	left = 4.0


func _escort(delta: float, face: float) -> void:
	for s in living("pike"):
		var prey: Dictionary = colony.query_crowd(s.global_position, 5.0)
		var at := position + s.post
		if int(prey.count) > 0 and s.global_position.distance_to(position) < 6.0:
			at = prey.nearest
			if s.global_position.distance_to(at) < 1.5:
				at = s.global_position
		walk(s, at, 3.4 * haste(), delta, face if s.global_position.distance_to(at) < 0.5 else INF)
		fight(s, 1.5)


func bait() -> Vector3:
	if state == GREAT and great != null and great.active():
		var side := Vector3(-_great_dir.z, 0.0, _great_dir.x)
		var best := _great_at + (_great_dir + side).normalized() * 5.5
		var distance := INF
		for diag: Vector3 in [_great_dir + side, _great_dir - side, -_great_dir + side, -_great_dir - side]:
			var cand := _great_at + diag.normalized() * 5.5
			var far := cand.distance_squared_to(lead.global_position)
			if far < distance and not colony.nav.is_blocked_xy(cand.x, cand.z):
				best = cand
				distance = far
		return best
	if state == HAUL:
		return lead.global_position + to_lead().normalized() * 6.0
	if state == CASTING or state == STALK and turns % 3 == 2:
		var out := to_lead().normalized()
		return position + (out if out.length_squared() > 0.1 else heading) * 9.2
	if not crosses.is_empty() and (burns(position) or burns(lead.global_position)):
		var best := position
		var distance := INF
		for i in 16:
			var at := position + Vector3(cos(i * TAU / 16), 0, sin(i * TAU / 16)) * 3.5
			var far := at.distance_squared_to(lead.global_position)
			if far < distance and not burns(at) and not colony.nav.is_blocked_xy(at.x, at.z):
				best = at
				distance = far
		return best
	return position


func hush() -> void:
	super.hush()
	if _great_patch:
		_great_patch.close()
		_great_patch = null
	for c in crosses:
		c.patch.close()
	crosses.clear()
	for p: Light.Patch in [pyre, lane]:
		if p:
			p.close()
	pyre = null
	lane = null
	for s in links:
		if s.is_in_group("townsfolk"):
			s.remove_from_group("townsfolk")


func lost(s: Soul) -> void:
	if s == him:
		s.fling = Vector3.ZERO
		souls.erase(s)      # his body is drawn apart
		hush()
		fall()


## On his knees, the cross planted; it takes light from the foot, he burns
## and falls to pieces under it.
func _come_down(delta: float) -> void:
	_fell += delta
	scatter(delta, position, _fell)
	if _burnt < 2.0 and _fell > 1.25:
		_burnt = 3.0
		burst(position, 6.0, 30, 20)
		crowd.rout(16.0)
		InkEffects.mark(get_tree(), &"crack", position, 0.7, 5.0, 20.0)
	done = _fell > 24.0 and to_lead().length() > 28.0 or to_lead().length() > 60.0


# ------------------------------------------------------------------ drawn
## What he is doing for inquisitor_meshes.gd `drawing()`: [action, since, length].
func _doing() -> Array:
	if over:
		return ["death", _fell, 30.0]
	if bearing() != "":
		return [bearing(), 0.0, 1.0]
	match state:
		BRAND, SENTENCE:
			var wind: float = holy.back().warn if not holy.is_empty() else VERDICT_WARN / haste()
			return ["drive" if state == BRAND else "read", wind - left, wind]
		RAISE, CASTING, OPEN:
			return [{RAISE: "raise", CASTING: "cast", OPEN: "open"}[state], _in, _in + left]
		HAUL:
			return ["haul", hooked, 6.0]
		PRAY:
			return ["pray", _in, _in + left]
		REEL:
			var why := _reel_kind if _reel_kind != "" else "brand_end"
			return [why, _in, _in + left]
		GREAT:
			if great != null and great.charging():
				return ["great", great.elapsed, GreatBlow.CHARGE_TIME]
			if great != null and great.striking():
				return ["great_strike", great.elapsed, GREAT_BURN]
			return ["great", GreatBlow.CHARGE_TIME, GreatBlow.CHARGE_TIME]
	return ["walk", 0.0, 1.0]


## The drawing on the page now: [key, cross grown, squash].
func pose_now() -> Array:
	var doing := _doing()
	var more := false
	for c in crosses:
		more = more or not c.lit and c.t < 0.6
	var struck := clock - _struck
	if doing[0] == "great_strike":
		struck = doing[1]
	if doing[0] == "brand_end":
		doing[0] = "brand"
		struck = INF
	if doing[0] == "brand" and _driven:
		# The Brand's cross was driven in at his boots, not thrown: its own drawings.
		doing[0] = "driven"
	return Meshes.drawing(doing[0], doing[1], doing[2], clock, struck, more, _strides)


func draw() -> void:
	var beat := floori(clock * 12.0)
	var shown := pose_now()
	var key: String = Meshes.STAND_IN.get(shown[0], shown[0])
	var jolt := Vector3(0.10 * (1.0 if beat % 2 else -1.0), 0, 0) if _hit > 0.0 and not UiKit.reduce_motion() else Vector3.ZERO
	var xf := stand(position + jolt, him.yaw, BIG)
	if not UiKit.reduce_motion():
		xf.basis = xf.basis * Basis.from_scale(shown[2])
	_drawn = key
	_drawn_xf = xf
	for h in holy:
		h.draw_stakes(cast, clock)
	if over:
		cast.place(key, xf)
		if _fell < 1.25 and not UiKit.reduce_motion() and beat % 2 == 0:
			church.bits.spear(position + Vector3(0, 1.5 + _fell, -0.6), dice.randf() * TAU, 1.5 + 3.0 * _fell, 0.16)
		# The cross flung from him as he is struck, and down flat on the street.
		# It turns over in the air and lies across the street, not standing.
		var t := clampf(_fell / 0.4, 0.0, 1.0)
		var flung := floorf(t * 5.0) / 5.0
		var arc := 4.0 * flung * (1.0 - flung)
		cast.place("inq_cross", Transform3D(Basis(Vector3.UP, lerpf(0.0, DROPPED_TURN, flung)) * Basis(Vector3.RIGHT, lerpf(-0.4, -1.5, flung)) * Basis.from_scale(Vector3.ONE * BIG * 0.85), position + DROPPED_AT * flung + Vector3(0, 1.4 * BIG * (1.0 - flung) + 1.2 * arc, 0)))
		return
	cast.place(key, xf, him.infection.flashing(Run.now_ms()))
	var held: Variant = Meshes.cross_at(key, xf, BIG, shown[1])
	var tome: Array = Meshes.book_at(key, xf, BIG)
	if not tome.is_empty():
		cast.place(tome[0], tome[1])
	if held != null:
		cast.place("inq_cross", held)
	elif state in [OPEN, REEL, HAUL]:
		# The cross lies where he dropped it, along the street beside him, clear of him.
		cast.place("inq_cross", Transform3D(Basis(Vector3.UP, DROPPED_TURN) * Basis(Vector3.RIGHT, -1.5) * Basis.from_scale(Vector3.ONE * BIG * 0.85), position + DROPPED_AT))
	_draw_chain()
	for s in souls:
		if s == him:
			continue
		if s.role == "pike":
			var since := clock - s.swung
			put(s, "pike_up" if since >= 0.0 and since < 0.12 else "pike_cut" if since >= 0.0 and since < 0.4 else "pike%d" % frame(clock + s.post.x, 6.0) if s.moving else "pike1")


## His left fist on the page, which the chain runs from.
func _fist() -> Vector3:
	return _drawn_xf * Meshes.hand(Meshes.pose(_drawn), 1.0)


func _draw_chain() -> void:
	if state == CASTING:
		var fist := _fist()
		var u := clampf(_in / maxf(0.01, _in + left), 0.0, 1.0)
		if _drawn == "inq_coil":
			# Coiled in his fist.
			for k in 7:
				var a := TAU * k / 7.0
				_link(fist + Vector3(cos(a) * 0.55, -0.35 + 0.08 * sin(a * 2.0), sin(a) * 0.55), Vector3(-sin(a), 0.2, cos(a)), k)
			return
		if _drawn == "inq_wound":
			# Wound back over his shoulder, hanging behind him, its end swung out.
			var back := Basis(Vector3.UP, him.yaw) * Vector3(0.35, 0.0, -1.0)
			var last := fist
			for k in 9:
				var v := (k + 1) / 9.0
				var p := fist + back * BIG * 1.5 * v + Vector3(0, -BIG * 0.9 * v * v + 0.2 * sin(v * PI), 0)
				_link((last + p) * 0.5, p - last, k)
				last = p
			return
		# Whirled over his hood in a loop that grows as the aim is taken, turned to the page so
		# that it is a ring and not a line.
		var r := lerpf(0.55, 0.95, u) * BIG
		var mid := fist + Vector3(0, 0.55 * BIG, 0)
		var up := Vector3(0.0, 0.91, -0.41)
		var turn := floorf(clock * 12.0) * 1.1
		var n := clampi(roundi(TAU * r * 0.86 / 0.75), 6, 30)
		var last := fist
		for k in n + 1:
			var a := turn + TAU * 0.86 * k / n
			var p := mid + Vector3.RIGHT * cos(a) * r + up * sin(a) * r * 0.8
			_link((last + p) * 0.5, p - last, k, 1.9)
			last = p
		return
	if thrown <= 0.0 and state != HAUL:
		# It hangs from his belt in loops.
		for k in 9:
			var a := PI * k / 8.0
			_link(position + Basis(Vector3.RIGHT, -LEAN) * (Basis(Vector3.UP, him.yaw) * Vector3(0.52 + 0.12 * sin(a * 2.0), 1.15 - 0.55 * sin(a), 0.5 - 0.5 * cos(a)) * BIG), Vector3(0.2, 1.0 if k < 4 else -1.0, 0.3), k)
		return
	var from := _fist() if Meshes.pose(_drawn).has("left") else _hand()
	var to := from.lerp(end + Vector3(0, 0.45, 0), clampf(thrown, 0.0, 1.0))
	var length := from.distance_to(to)
	var n := clampi(roundi(length / 0.62), 2, 42)
	var slack := 0.10 if state == HAUL and fmod(hooked, 0.75) < 0.5 else 0.5
	var last := from
	for k in n:
		var u := (k + 1.0) / n
		var p := from.lerp(to, u) - Vector3(0, sin(u * PI) * slack * length * 0.14, 0)
		if thrown < 1.0:
			p += Vector3(0, 0, 1) * sin(u * 9.0 + floorf(clock * 12.0)) * 0.3
		_link((last + p) * 0.5, p - last, k)
		last = p
	if chained:
		# Round its neck.
		for k in 6:
			var a := TAU * k / 6
			_link(lead.global_position + Vector3(cos(a) * 0.55, 0.45 + 0.1 * sin(a), sin(a) * 0.55), Vector3(-sin(a), 0, cos(a)), k)


func _link(at: Vector3, dir: Vector3, k: int, big := 1.55) -> void:
	if dir.length_squared() < 0.0001:
		return
	var z := dir.normalized()
	var up := Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT
	cast.place("link", Transform3D(Basis.looking_at(z, up) * Basis(Vector3.BACK, PI * 0.5 * (k % 2)) * Basis.from_scale(Vector3.ONE * big), at))
