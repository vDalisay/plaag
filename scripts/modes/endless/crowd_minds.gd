extends RefCounted
## What the people of the Crowd decide, a few of them each frame. They go round
## houses, run along the streets and round the Colony rather than through it, warn
## each other, bar doors behind them and sometimes pick up a fork. The Watch keeps
## its line until the Lead Rat stands exposed, and then closes the ring.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const HarbourFolk := preload("res://scripts/modes/endless/harbour_folk.gd")
const PitsFolk := preload("res://scripts/modes/endless/pits_folk.gd")
const FieldFolk := preload("res://scripts/modes/endless/field_folk.gd")
const Paths := preload("res://scripts/modes/endless/crowd_paths.gd")
const Doors := preload("res://scripts/modes/endless/crowd_doors.gd")
const WARN_REACH := 6.5
const LINE_FAR := 8.5           # the Watch first stands this far from the Lead Rat
const LINE_NEAR := 4.6
const LINE_TIME := 5.0          # and closes in over so long
const EXPOSED := 7              # followers near the Lead Rat that still cover it
const GIVE_WAY := 5.2
const BOSS_CELL := 8.0
const EMPTY_CELL := []
const CLEAR_ZONE := 3.1         # kept clear round an Exterminator
const BRAVE := 0.35             # of fighting market roles, the share that turns on the rats
const MILL_ALARM := 8.5
const FLEEING_ALARM := 12.0     # fleeing roles notice the Colony sooner
const PANIC_FAR := 17.0
const FLEEING_FAR := 24.0       # fleeing roles run farther before stopping
const PANIC_SPEED := 3.5
const FLEEING_SPEED := 4.05     # ~16% faster than standard panic, ~15-20%+ over fighters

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
var _boss_cells := {}
var walk := StreetWalk.new()
var _walls: NavField
var _wall_revision := -1
var _cells_left := 0.0
var _look_left := 0.0
var _alarms := 0
var _incoming := PackedVector3Array()


func setup(owner_crowd: Node) -> void:
	crowd = owner_crowd
	_lead = owner_crowd.lead
	_colony = owner_crowd.colony
	doors.setup(owner_crowd)


func tick(delta: float) -> void:
	_alarms = 0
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
	var nav: NavField = _colony.nav
	if nav != _walls or nav.revision != _wall_revision:
		_walls = nav
		_wall_revision = nav.revision
		if nav.w_cols > 0:
			walk.set_walls_from_native(nav.ops)
		else:
			walk.set_walls(nav._solid, nav.bounds, Vector2i.ZERO, NavField.WALL_CELL)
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


# ------------------------------------------------------------------ one decision
## The native step (street_walk.cpp) takes the time off, finds the way to the Lead
## Rat, holds those who only wait, and makes room and headway afterwards.
func act(p: Person, delta: float, to_lead: Vector3, gap: float) -> void:
	var slow := 1.0 - 0.3 * p.infection.value * 0.01
	if p.blind_left > 0.0 and p.state != Person.REEL:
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
			return
	# A rout or a stumble sends these Nuns back towards the chapel. Regain
	# their post before ordinary panic replaces the altar with a milling spot.
	if p.state == Person.PANIC and crowd.abbey != null and p.band.host == crowd.abbey:
		p.band.roused = true
		crowd.abbey.enlist(p)
	match p.state:
		Person.MARCH:
			_march(p, to_lead, gap, slow)
		Person.MILL:
			_mill(p, delta, gap)
		Person.ALARM:
			p.velocity = Vector3.ZERO
			p.yaw = lerp_angle(p.yaw, atan2(to_lead.x, to_lead.z), 0.5)
			if p.wait <= 0.0:
				if _brave(p):
					p.state = Person.ARM
					p.wait = 0.6
				else:
					scare(p)
		Person.ARM:
			p.velocity = Vector3.ZERO
			if p.wait <= 0.0:
				arm(p)
		Person.PANIC:
			var fleeing := p.fleeing_role()
			var pace := FLEEING_SPEED if fleeing else PANIC_SPEED
			var far := FLEEING_FAR if fleeing else PANIC_FAR
			if fleeing:
				p.flee_wait -= delta
				p.wait = 0.0
			if crowd.harbour != null and HarbourFolk.is_fishwife(p):
				crowd.harbour.try_fling_gut(p)
			if crowd.pits != null and PitsFolk.is_corpse_bearer(p):
				crowd.pits.try_drop_corpse(p)
			var due := p.flee_wait <= 0.0 if fleeing else p.wait <= 0.0
			if due:
				if gap > far:
					p.state = Person.MILL
					p.spot = p.position
					p.velocity = Vector3.ZERO
					p.flee_wait = 0.0
					p.wait = 0.0
				elif not doors.seek(p):
					_run(p)
			elif p.velocity.length_squared() > 0.1:
				p.velocity = p.velocity.normalized() * pace * slow
		Person.SHELTER:
			doors.approach(p, slow)
		Person.CHARGE:
			_charge(p, to_lead, gap, slow)
		Person.ESCORT:
			_escort(p, slow)
		Person.POST:
			p.band.host.post(p, delta, slow)
		Person.REEL:
			if crowd._clock - p.flown >= p.flight:
				p.velocity *= 0.8
			if p.wait <= 0.0:
				p.flight = 0.0
				if p.hostile():
					p.state = crowd.return_state(p)
				else:
					_run(p)

## Pushed into a wall: out of it again.
func unwall(p: Person) -> void:
	var flat := _colony.nav.resolve_xy(Vector2(p.position.x, p.position.z))
	p.position = Vector3(flat.x, p.position.y, flat.y)


# ------------------------------------------------------------------ getting about
## A velocity towards `goal` that bends round what stands in the way.
func steer(p: Person, goal: Vector3, speed: float) -> Vector3:
	if p.detour_left > 0.0:
		return p.detour * speed
	return walk.steer(p, goal, speed)


func _open(nav: NavField, from: Vector3, dir: Vector3, reach: float) -> bool:
	return not nav.is_blocked_xy(from.x + dir.x * 0.55, from.z + dir.z * 0.55) \
			and not nav.is_blocked_xy(from.x + dir.x * reach, from.z + dir.z * reach)


## Towards the Lead Rat's side of the town: straight while the way is clear,
## along the streets when a house is between.
func _approach(p: Person, goal: Vector3, gap: float, speed: float) -> Vector3:
	if p.field_left <= 0.0 and gap > 3.0:
		var dir := (goal - p.position).normalized()
		if walk.wall_ahead(p.position, dir, gap):
			p.field_left = 0.7
	if p.field_left > 0.0 and p.detour_left <= 0.0:
		var along := paths.toward(p.position)
		if along != Vector3.ZERO:
			return along * speed
	return steer(p, goal, speed)


## Anyone who wants to move and has not for a second takes another way for a
## moment. Out of sight, after a few of those, they are simply gone.
func stuck(p: Person, gap: float) -> void:
	p.still = 0.0
	p.tries += 1
	unstuck += 1
	if p.tries > 3 and not crowd.in_sight(p.position, 2.0):
		helped_off += 1
		crowd.leave(p)
		return
	var nav: NavField = _colony.nav
	var best := -INF
	var turn: float = crowd.dice.randf() * TAU
	for k in 8:
		var dir := Vector3.RIGHT.rotated(Vector3.UP, turn + k * TAU / 8.0)
		if not _open(nav, p.position, dir, 1.4):
			continue
		var score := dir.dot(p.velocity.normalized()) * 0.6
		if not nav.is_blocked_xy(p.position.x + dir.x * 2.6, p.position.z + dir.z * 2.6):
			score += 1.0
		# On the second try follow the streets out.
		if p.tries > 1:
			score -= 0.2 * absf(paths.steps_at(p.position + dir * 2.0) - gap)
		if score > best:
			best = score
			p.detour = dir
	if best == -INF:
		# In a pocket of walls: the nearest street the flood knows.
		p.position = crowd.free_spot(p.position)
		p.detour = Vector3.ZERO
	p.detour_left = 0.9
	p.side = -p.side
	p.velocity = p.detour * maxf(2.0, p.velocity.length())


## Nobody stands in an Exterminator's way, and nobody crowds him.
func give_way(p: Person) -> void:
	if p.state in [Person.STRIKE, Person.SWING, Person.JAB, Person.STEP, Person.ESCORT, Person.REEL]:
		return
	var cell := Vector2i(floori(p.position.x / BOSS_CELL), floori(p.position.z / BOSS_CELL))
	for at: Vector3 in _boss_cells.get(cell, EMPTY_CELL):
		var off := p.position - at
		off.y = 0.0
		var d := off.length()
		if d < GIVE_WAY:
			p.velocity += off / maxf(d, 0.2) * (GIVE_WAY - d) * 1.6


## However thick the press, nobody but his own stands on an Exterminator's cloak.
## Most of the ward is outside every boss's reach. Keep the same boss order
## in each cell, including enough margin for an earlier boss to push someone.
func prepare_room(delta: float) -> void:
	_boss_cells.clear()
	var reach: float = maxf(GIVE_WAY, CLEAR_ZONE + 9.0 * delta * crowd.bosses.size())
	# Untyped first: a boss freed this frame cannot be assigned to a typed variable.
	for held: Variant in crowd.bosses:
		if not is_instance_valid(held):
			continue
		var boss := held as Node3D
		if boss == null or boss.get("is_beaten") == true:
			continue
		var at := boss.position
		var first := Vector2i(floori((at.x - reach) / BOSS_CELL), floori((at.z - reach) / BOSS_CELL))
		var last := Vector2i(floori((at.x + reach) / BOSS_CELL), floori((at.z + reach) / BOSS_CELL))
		for z in range(first.y, last.y + 1):
			for x in range(first.x, last.x + 1):
				var cell := Vector2i(x, z)
				if not _boss_cells.has(cell):
					_boss_cells[cell] = []
				_boss_cells[cell].append(at)


func any_room() -> bool:
	return not _boss_cells.is_empty()


func make_room(p: Person, delta: float) -> void:
	if p.state in [Person.STEP, Person.ESCORT, Person.REEL]:
		return
	var cell := Vector2i(floori(p.position.x / BOSS_CELL), floori(p.position.z / BOSS_CELL))
	if not _boss_cells.has(cell):
		return
	for at: Vector3 in _boss_cells[cell]:
		var off := p.position - at
		off.y = 0.0
		var d := off.length()
		if d > CLEAR_ZONE:
			continue
		var out := off / d if d > 0.1 else Vector3.RIGHT.rotated(Vector3.UP, p.order * 2.4)
		var nav: NavField = _colony.nav
		for turn: float in [0.0, 0.9, -0.9, 1.6, -1.6]:
			var step := out.rotated(Vector3.UP, turn) * minf(9.0 * delta, CLEAR_ZONE - d + 0.05)
			if not nav.is_blocked_xy(p.position.x + step.x, p.position.z + step.z):
				p.position += step
				break


# ------------------------------------------------------------------ the column
func _march(p: Person, to_lead: Vector3, gap: float, slow: float) -> void:
	if not p.may_fight and p.kind in crowd.HOSTILE and (gap < FLEEING_ALARM or p.infection.is_infected()):
		startle(p, true)
		return
	if p.band.roused and p.may_fight:
		p.state = Person.CHARGE
		p.wait = 0.0
		return
	var ahead: Vector3 = p.band.heading
	var across := Vector3(-ahead.z, 0, ahead.x)
	var line: Vector3 = p.band.anchor - ahead * p.slot.y * 1.25
	var goal := line + across * p.slot.x * 1.15
	# Where the street is narrower than the column, it closes up.
	if _colony.nav.is_blocked_xy(goal.x, goal.z):
		goal = line + across * p.slot.x * 0.4
	p.velocity = steer(p, goal, p.band.speed * 1.45 * slow)
	if crowd.pits != null and PitsFolk.is_flagellant(p):
		var f_mult: float = crowd.pits.flagellant_speed_mult(p)
		if f_mult > 1.0:
			var rush_goal: Vector3 = goal + ahead * 3.5
			if _colony.nav.is_blocked_xy(rush_goal.x, rush_goal.z):
				rush_goal = goal
			p.velocity = steer(p, rush_goal, p.band.speed * 1.45 * f_mult * slow)
		crowd.pits.try_flagellant_lash(p)
	if p.band.kind == "pilgrims":
		if crowd.fields != null:
			if gap < FLEEING_ALARM or p.infection.is_infected():
				startle(p, true)
		elif p.infection.is_infected() and gap < 7.0:
			startle(p, true)
	elif p.band.kind == "fishwives" and (gap < FLEEING_ALARM or p.infection.is_infected()):
		startle(p, true)


# ------------------------------------------------------------------ the market
func _mill(p: Person, delta: float, gap: float) -> void:
	if crowd.fields != null and FieldFolk.is_peasant(p):
		if crowd.fields.steer_milling_peasant(p, gap):
			return
	var fleeing := p.fleeing_role()
	var alarm_gap := FLEEING_ALARM if fleeing else MILL_ALARM
	if gap < alarm_gap or p.infection.value > (0.0 if fleeing else 20.0):
		startle(p, true)
		return
	if fleeing:
		p.flee_wait -= delta
		p.wait = 0.0
	var left := p.flee_wait if fleeing else p.wait
	if left <= 0.0:
		var next_wait: float = crowd.dice.randf_range(1.2, 3.8)
		if fleeing:
			p.flee_wait = next_wait
		else:
			p.wait = next_wait
		var step := Vector3(crowd.dice.randf_range(-2.2, 2.2), 0, crowd.dice.randf_range(-1.6, 1.6))
		p.velocity = steer(p, p.spot + step, 0.9) if crowd.dice.randf() < 0.6 else Vector3.ZERO
	elif left < 0.9:
		p.velocity = Vector3.ZERO


## They see it. The first to see it turns and calls the others, and the alarm
## goes through the press of people faster than the rats do.
func startle(p: Person, call: bool) -> void:
	if p.state in [Person.ALARM, Person.PANIC, Person.SHELTER, Person.STEP, Person.ARM] or p.hostile():
		return
	p.state = Person.ALARM
	p.wait = crowd.dice.randf_range(0.08, 0.18) if p.fleeing_role() else crowd.dice.randf_range(0.12, 0.3)
	if not call or _alarms >= 3:
		return
	_alarms += 1
	p.warned = 0.7
	for other: Person in crowd.people:
		if other.state != Person.MILL or other == p:
			continue
		var d := other.position.distance_to(p.position)
		if d < WARN_REACH:
			startle(other, false)
			other.wait = 0.15 + d * 0.11 + crowd.dice.randf() * 0.1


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


func scare(p: Person) -> void:
	p.state = Person.PANIC
	# A Fishwife flings her guts as she breaks, whether she runs for a door or the street.
	if crowd.harbour != null and HarbourFolk.is_fishwife(p):
		crowd.harbour.try_fling_gut(p)
	# A Corpse-bearer drops their carried corpse as they break, leaving food behind.
	if crowd.pits != null and PitsFolk.is_corpse_bearer(p):
		crowd.pits.try_drop_corpse(p)
	if not doors.seek(p):
		_run(p)


## Away from where the Lead Rat is going and from the rats between, along the
## street, never into a dead end and never across its path.
func _run(p: Person) -> void:
	var fleeing := p.fleeing_role()
	p.state = Person.PANIC
	var hold: float = crowd.dice.randf_range(0.45, 0.85)
	if fleeing:
		p.flee_wait = hold
		p.wait = 0.0
	else:
		p.wait = hold
	var nav: NavField = _colony.nav
	var lead: Vector3 = _lead.position
	var rats: Dictionary = _colony.query_crowd(p.position, 6.0)
	var from := threat
	if int(rats.count) > 0:
		from = from.lerp(rats.centre, 0.55)
	var heading: Vector3 = _colony.heading
	var off := p.position - lead
	var lane := heading.cross(Vector3.UP)
	var lateral := signf(off.dot(lane))
	if lateral == 0.0:
		lateral = p.side
	var in_path := smoothstep(-0.2, 0.6, off.normalized().dot(heading))
	var here := paths.steps_at(p.position)
	var best := -INF
	var way := -(lead - p.position).normalized()
	var turn: float = crowd.dice.randf() * 0.6
	var distance_from_threat := p.position.distance_to(from)
	for k in 10:
		var dir := Vector3.RIGHT.rotated(Vector3.UP, turn + k * TAU / 10.0)
		if nav.is_blocked_xy(p.position.x + dir.x * 0.9, p.position.z + dir.z * 0.9):
			continue
		var there := p.position + dir * 2.6
		var score := there.distance_to(from) - distance_from_threat
		score += in_path * lateral * dir.dot(lane) * 1.6
		if nav.is_blocked_xy(there.x, there.z):
			score -= 2.2
		var steps := paths.steps_at(there)
		if steps >= 0 and here >= 0:
			score += 0.45 * clampf(steps - here, -3, 3)
		score += crowd.dice.randf() * 0.5
		if score > best:
			best = score
			way = dir
	var pace := FLEEING_SPEED if fleeing else PANIC_SPEED
	var slow := 1.0 - 0.3 * p.infection.value * 0.01
	p.velocity = way.rotated(Vector3.UP, crowd.dice.randf_range(-0.2, 0.2)) * pace * slow


# ------------------------------------------------------------------ the hostile
func _charge(p: Person, to_lead: Vector3, gap: float, slow: float) -> void:
	if not p.may_fight:
		scare(p)
		return
	var late: float = crowd.late()
	var base_pace: float = p.band.speed if p.band != null else 2.75
	if p.band != null and p.band.hue_and_cry:
		base_pace *= 1.08
	var pace: float = (base_pace + 0.14 * late) * slow
	if _clear_of_fire(p, pace):
		return
	if crowd.abbey != null and p.band.kind == "monks" and crowd.abbey.swing_censer(p):
		return
	if crowd.harbour != null and HarbourFolk.is_sailor(p):
		if crowd.harbour.steer_sailor(p, to_lead, gap, pace):
			return
	if crowd.pits != null and PitsFolk.is_gravedigger(p):
		if crowd.pits.steer_gravedigger(p, to_lead, gap, pace):
			return
	if crowd.fields != null:
		if FieldFolk.is_peasant(p) and not crowd.fields.peasant_stands(p.band):
			crowd.fields.break_peasant(p)
			return
		if FieldFolk.is_reaper(p):
			if crowd.fields.steer_reaper(p, to_lead, gap, pace):
				return
	var is_harbour_watch: bool = crowd.harbour != null and HarbourFolk.is_watch(p)
	# A rank only needs a target when it can swing. Rat hunters also use
	# this query for steering, even while their own blow is recovering.
	var can_swing: bool = p.cooldown <= 0.0 and gap > 1.2 and p.band.blows >= 1.0
	var nearest := Vector3.INF
	if can_swing or (p.task == Person.RATS and gap > 2.0):
		nearest = _colony.nearest_rat(p.position, 5.0)
	var swing_d2: float = HarbourFolk.PIKE_SWING_REACH * HarbourFolk.PIKE_SWING_REACH if is_harbour_watch else 1.7
	# Whatever they came for, rats round their own feet come first.
	if can_swing and nearest.is_finite() and nearest.distance_squared_to(p.position) < swing_d2:
		if crowd.begin_swing(p, nearest):
			return
	match p.task:
		Person.RATS:
			if nearest.is_finite() and gap > 2.0:
				# Between blows they brace instead of leaning on their neighbours.
				p.velocity = steer(p, nearest, pace) if nearest.distance_squared_to(p.position) > 1.7 else Vector3.ZERO
			else:
				p.velocity = _approach(p, _lead.position, gap, pace)
			if gap < 2.6 and p.cooldown <= 0.0:
				crowd.begin_strike(p)
		Person.LEAD:
			# Keeps a place in the ring round the Lead Rat and strikes from it.
			var angle := p.order * 2.399963
			var ring := 1.5 + (p.order % 4) * 0.7
			p.velocity = _approach(p, _lead.position + Vector3(cos(angle), 0, sin(angle)) * ring, gap, pace * 1.08)
			var lead_strike_gap: float = HarbourFolk.PIKE_TRIGGER_GAP if is_harbour_watch else 3.6
			if gap < lead_strike_gap and p.cooldown <= 0.0:
				crowd.begin_strike(p)
		Person.LINE, Person.FLANK:
			_hold(p, to_lead, gap, pace)


## The Watch: two ranks across the street, the ends swinging round the sides. The
## ring closes when the Lead Rat stands without its rats, or their patience ends.
func _hold(p: Person, to_lead: Vector3, gap: float, pace: float) -> void:
	var band: RefCounted = p.band
	var is_harbour_watch: bool = crowd.harbour != null and HarbourFolk.is_watch(p)
	var hold_limit: float = LINE_TIME + 5.0 if is_harbour_watch else LINE_TIME + 3.0
	var closing: bool = exposed_for > 0.3 or band.held > hold_limit
	var lead: Vector3 = _lead.position
	if gap > 16.0:
		p.velocity = _approach(p, lead, gap, pace)
		return
	var goal: Vector3
	if closing:
		var angle := p.order * 2.399963
		goal = lead + Vector3(cos(angle), 0, sin(angle)) * (1.5 + (p.order % 3) * 0.75)
	else:
		var out: Vector3 = band.front
		var far := lerpf(LINE_FAR, LINE_NEAR, smoothstep(1.0, LINE_TIME, band.held))
		if p.task == Person.FLANK:
			goal = lead + out.rotated(Vector3.UP, signf(p.slot.x + 0.01) * 1.75) * (far * 0.8 + fmod(p.slot.y, 3.0) * 0.8)
		else:
			var rank := int(p.slot.y) % 2
			var file: float = p.slot.x + floorf(p.slot.y / 2.0) * (band.columns - 2.0) * (1.0 if int(p.slot.y / 2.0) % 2 else -1.0)
			goal = lead + out * (far + rank * 1.1) + Vector3(-out.z, 0, out.x) * file * 0.95
	var to := goal - p.position
	to.y = 0.0
	if to.length() < 0.5 and not closing:
		p.velocity = Vector3.ZERO
		p.yaw = lerp_angle(p.yaw, atan2(to_lead.x, to_lead.z), 0.4)
	else:
		p.velocity = _approach(p, goal, to.length(), pace)
	var strike_gap: float = HarbourFolk.PIKE_TRIGGER_GAP if is_harbour_watch else 3.4
	if gap < strike_gap and p.cooldown <= 0.0:
		crowd.begin_strike(p)


## Out of a Volley's patch before it lands, and round whatever burns.
func _clear_of_fire(p: Person, pace: float) -> bool:
	for center: Vector3 in _incoming:
		if center.distance_squared_to(p.position) > 2.9:
			continue
		var out := p.position - center
		out.y = 0.0
		out = out.normalized() if out.length_squared() > 0.01 else Vector3.RIGHT.rotated(Vector3.UP, p.order)
		p.velocity = steer(p, p.position + out * 2.0, pace * 1.15)
		return true
	var i := _colony.persistent_zone_at(p.position + p.velocity * 0.4)
	if i >= 0:
		var out := p.position - _colony.zone_center(i)
		out.y = 0.0
		p.velocity = steer(p, p.position + (out.normalized() + out.normalized().cross(Vector3.UP) * p.side * 0.9) * 2.0, pace)
		return true
	return false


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
