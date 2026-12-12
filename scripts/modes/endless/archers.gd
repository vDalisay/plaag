extends Node3D
## The companies that shoot the Volleys. Each marches in, plants its shields
## across a street or climbs out on a roof, and shoots in ranks on its captain's
## flag: one rank kneels, one stands. They keep their distance, and once the rats
## are among them they throw down the bows and draw knives. Nobody left, no Volley.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const CutFigures := preload("res://scripts/modes/endless/archer_figures.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const STREET := 11              # in a company: two ranks of five and the captain
const ROOF := 6
const MOST := 5                 # companies standing at once
const COLUMNS := 5
const FILE := 1.62              # between neighbours
const REACH := 45.0             # they shoot this far
const STAND := Vector2(11.0, 17.0)  # and like to stand so far off
const FAR := Vector2(33.0, 39.0)    # late ones stop out of the picture and shoot over the roofs
const LOST := 62.0              # a company left so far behind is gone
const CALL := 0.34              # the flag goes up this long before the marks
const HOLD_ON := 30.0           # bitten so far, one on a roof falls off it
const FLAT_TIME := 14.0         # a fallen shield lies so long

enum { COME, SET, BROKEN }


class Company extends RefCounted:
	var band: RefCounted
	var phase := COME
	var anchor := Vector3.ZERO
	var front := Vector3.BACK   # where they shoot
	var route: Array[Vector3] = []
	var house: House            # on whose roof they stand
	var members: Array = []     # Person
	var captain: RefCounted     # holds the Person, if he lives
	var strong := 1
	var stand := 0.0            # halts this far off; 0: where it is seen
	var settled := 0.0
	var moved := 0.0            # since they last took a new place
	var clock := 9.0            # since the captain's last order
	var rank := 0               # that shoots
	var fire := true            # the marks of this order are down
	var loosed := 0             # for the loose pose
	var lost := 0.0


class Holder extends RefCounted:
	var person: Node3D


var crowd: Node
var figures: CutFigures
var companies: Array[Company] = []
var mustered := 0
var broken := 0
var _next := 0.0
var _look_left := 0.0
var _turn := 0
var _shields: Array[Dictionary] = []
var _dice := RandomNumberGenerator.new()


func setup(owner_crowd: Node) -> void:
	crowd = owner_crowd
	_dice.seed = crowd.scene.world_seed + 977
	if DisplayServer.get_name() != "headless":
		figures = CutFigures.new()
		add_child(figures)


func _exit_tree() -> void:
	# Release the back reference when Walk on ends a street mid-encounter.
	for company in companies:
		company.band = null


## Companies wanted in the streets round the Lead Rat.
static func wanted(minute: float) -> int:
	return 0 if minute < 3.5 else 1 if minute < 5.5 else 2 if minute < 7.5 else 3 if minute < 9.5 else 4 if minute < 11.5 else 5


func standing() -> int:
	var n := 0
	for c in companies:
		n += int(c.phase != BROKEN and c.members.size() + c.band.waiting > 1)
	return n


# ------------------------------------------------------------------ who comes
func step(delta: float) -> void:
	var minute: float = crowd.volleys.minute()
	_next -= delta
	# The Vigilance director buys companies (call()); the minute table is the old clock's.
	var missing: int = wanted(minute) - standing() if crowd.scene.director.old_clocks else 0
	if missing > 0 and _next <= 0.0 and not get_tree().has_group("archangel"):
		# Late ones come two at a time, from two sides.
		var pair := 2 if missing > 1 and minute > 5.0 else 1
		var came := 0
		for k in pair:
			if _call(minute):
				came += 1
		_next = 2.5 if came else 0.6
	_look_left -= delta
	var look := _look_left <= 0.0
	if look:
		_look_left = 0.2
	for i in range(companies.size() - 1, -1, -1):
		var c := companies[i]
		_step(c, delta)
		if look and _look(c):
			_dismiss(c)
			c.band = null
			companies.remove_at(i)
	for i in range(_shields.size() - 1, -1, -1):
		var s := _shields[i]
		s.t += delta
		if s.down and s.t > FLAT_TIME:
			_shields.remove_at(i)


## A company onto a roof or into a street end, as the minute has it.
func _call(minute: float) -> bool:
	var roof := _dice.randf() < clampf((minute - 4.2) * 0.25, 0.0, 0.45)
	return roof and muster_roof() or muster()


## Whether a company may be called now (the Vigilance director's card).
func ready_for_more() -> bool:
	return _next <= 0.0 and standing() < MOST and not get_tree().has_group("archangel")


## The Vigilance director calls a company; false when none could come.
func call_company() -> bool:
	var came := _call(crowd.volleys.minute())
	_next = 2.5 if came else 0.6
	return came


## How long the street is quiet once a company is gone.
func _respite() -> float:
	return clampf(17.0 - 3.2 * (crowd.volleys.minute() - 3.3), 2.0, 17.0)


## A company from a street end out of the picture, from a side no other has.
func muster() -> bool:
	var p: Vector3 = crowd.lead.position
	var ends: Array[Vector3] = crowd.scene._spawner.gates().duplicate()
	for cell: Vector2i in crowd.scene.chunks:
		ends.append(Vector3(cell.x, 0, cell.y) * 28.0)
	var late: float = crowd.volleys.minute() - 4.5
	var stand := _dice.randf_range(FAR.x, FAR.y) if _dice.randf() < clampf(late * 0.3, 0.0, 0.7) else 0.0
	var best := Vector3.INF
	var best_score := INF
	var shown: Rect2 = crowd.view.grow(3.5)
	for end in ends:
		var off := end - p
		if off.length() < maxf(20.0, stand + 3.0) or off.length() > 60.0 or shown.has_point(Vector2(end.x, end.z)) or crowd.colony.nav.is_blocked_xy(end.x, end.z):
			continue
		var score := off.length() + _dice.randf() * 14.0 - 8.0 * off.normalized().dot(crowd.colony.heading)
		for c in companies:
			score += 22.0 * maxf(0.0, off.normalized().dot((c.anchor - p).normalized()))
		if score < best_score:
			best_score = score
			best = end
	if not best.is_finite():
		return false
	var c := _company(STREET)
	c.stand = stand
	c.anchor = best
	c.band.anchor = best
	c.band.home = best
	c.front = (p - best).normalized()
	c.band.heading = c.front
	return true


## A few climb out over a ridge that faces the street and stand along the eaves.
func muster_roof() -> bool:
	var p: Vector3 = crowd.lead.position
	var best: House
	var best_score := INF
	for node: Node in crowd.get_tree().get_nodes_in_group("houses"):
		var house := node as House
		if house == null or house.visual == null or house.is_dead_house() or house.has_meta("broken") or house.has_meta("rammed") or house.has_meta("perch"):
			continue
		# The slope that faces the page, or nobody sees them on it.
		if house.door_normal.z < 0.6 or house._roof_length < 6.0:
			continue
		var off := house.door_position - p
		var far := off.length()
		if far < 9.0 or far > 24.0:
			continue
		var score := absf(far - 14.0) + _dice.randf() * 6.0
		for c in companies:
			score += 10.0 * maxf(0.0, off.normalized().dot((c.anchor - p).normalized()))
		if not crowd.in_sight(house.door_position, -1.0):
			score += 6.0
		if score < best_score:
			best_score = score
			best = house
	if best == null:
		return false
	var c := _company(ROOF)
	c.house = best
	best.set_meta("perch", true)
	c.phase = SET
	c.anchor = best.door_position
	c.front = best.door_normal
	for k in ROOF:
		var x := (k - (ROOF - 1) * 0.5) * minf(1.75, (best._roof_length - 1.0) / ROOF)
		var ground := best.visual.global_transform * Vector3(x, 0, best._roof_depth * 0.5 + 0.9)
		ground.y = 0.0
		var flat: Vector2 = crowd.colony.nav.resolve_xy(Vector2(ground.x, ground.z))
		var person: Person = crowd.recruit(c.band, Vector3(flat.x, 0, flat.y), Vector2(k, k % 2))
		person.perch = Vector3.ZERO
		person.wait = 0.0
	return true


func _company(size: int) -> Company:
	var c := Company.new()
	var band: RefCounted = crowd.Band.new()
	band.kind = "archers"
	band.host = self
	band.company = c
	band.columns = COLUMNS
	band.speed = 4.0
	band.gain = 0.8 / (1.0 + 0.16 * maxf(0.0, crowd.volleys.minute() - 1.0))
	band.roles = ["archer"]
	band.roused = true
	band.waiting = size
	c.band = band
	c.strong = size
	c.captain = Holder.new()
	c.moved = 0.0
	crowd.bands.append(band)
	companies.append(c)
	mustered += 1
	if mustered == 1:
		crowd.scene.get_node("HUD").toast("Archers")
	return c


## Called by the Crowd for everyone who comes out for a company.
func enlist(p: Person) -> void:
	var c: Company = p.band.company
	p.state = Person.POST
	p.task = Person.NOTHING
	p.size = _dice.randf_range(0.96, 1.05)
	var n := c.members.size()
	if n == c.strong - 1:
		c.captain.person = p
		p.slot = Vector2(0, -1) if c.house == null else Vector2(n, 0)
	elif c.house == null:
		p.slot = Vector2(n % COLUMNS - (COLUMNS - 1) * 0.5, n / COLUMNS)
	c.members.append(p)
	if c.phase == SET:
		p.spot = _slot(c, p)    # he comes to his place in the rank


func _dismiss(c: Company) -> void:
	if c.house != null and is_instance_valid(c.house):
		c.house.remove_meta("perch")
	for s in _shields:
		if s.company == c and not s.down:
			s.down = true
			s.t = 0.0
	if c.phase != BROKEN:
		for p: Person in c.members.duplicate():
			if p.band == c.band and p.state != Person.AWAY:
				crowd.leave(p)
	c.band.waiting = 0


# ------------------------------------------------------------------ the company
func _step(c: Company, delta: float) -> void:
	c.clock += delta
	c.moved += delta
	if c.phase != COME:
		if c.phase == SET:
			c.settled += delta
			if c.clock >= CALL and not c.fire:
				c.fire = true
				crowd.volleys.fire(c, shooters(c, c.rank))
		return
	var lead: Vector3 = crowd.lead.position
	var off := lead - c.anchor
	off.y = 0.0
	var seen: bool = crowd.in_sight(c.anchor, 1.0)
	var pace: float = (2.9 if seen else 5.4) + 0.12 * crowd.late()
	# No faster than the last of them.
	var behind := 0.0
	for p: Person in c.members:
		behind = maxf(behind, p.position.distance_to(_slot(c, p)))
	if behind > 5.0 and c.members.size() > 2:
		pace *= 0.35
	var dir: Vector3 = crowd.minds.paths.toward(c.anchor)
	if dir == Vector3.ZERO:
		dir = off.normalized()
	c.anchor += dir * pace * delta
	c.front = c.front.lerp(dir, 0.08).normalized()
	c.band.heading = c.front
	var far := off.length()
	if c.members.size() > 2 and (far < maxf(STAND.x, c.stand) or far < STAND.y + 6.0 and crowd.in_sight(c.anchor, -2.2)):
		_plant(c)


func _plant(c: Company) -> void:
	c.phase = SET
	c.settled = 0.0
	c.moved = 0.0
	var to: Vector3 = crowd.lead.position - c.anchor
	to.y = 0.0
	c.front = to.normalized()
	# Their shields go up across the street, one to each of the kneeling rank.
	for s in _shields:
		if s.company == c and not s.down:
			s.down = true
			s.t = 0.0
	for p: Person in c.members:
		if p.slot.y == 0.0:
			p.spot = _slot(c, p)
			_shields.append({"company": c, "at": p.spot + c.front * 0.95, "yaw": atan2(c.front.x, c.front.z) + _dice.randf_range(-0.12, 0.12), "t": -0.25 - 0.09 * absf(p.slot.x), "down": false, "person": p})
		else:
			p.spot = _slot(c, p)


func _slot(c: Company, p: Person) -> Vector3:
	if c.house != null:
		return p.position
	var across := Vector3(-c.front.z, 0, c.front.x)
	var at := c.anchor - c.front * p.slot.y * 2.15 + across * p.slot.x * FILE
	if p.slot.y < 0.0:
		# The captain stands at the end of the first rank.
		at = c.anchor + across * (COLUMNS * 0.5 + 0.3) * FILE + c.front * 0.3
	var nav: NavField = crowd.colony.nav
	if nav.is_blocked_xy(at.x, at.z):
		at = at.lerp(c.anchor, 0.55)
		if nav.is_blocked_xy(at.x, at.z):
			at = crowd.free_spot(c.anchor)
	return at


## Five times a second. True when there is nothing left of it.
func _look(c: Company) -> bool:
	for i in range(c.members.size() - 1, -1, -1):
		var p: Person = c.members[i]
		if p.state == Person.AWAY or p.band != c.band:
			c.members.remove_at(i)
			if c.captain.person == p:
				c.captain.person = null
	if c.members.is_empty() and c.band.waiting <= 0:
		_next = maxf(_next, _respite())
		return true
	if c.phase == BROKEN:
		return false
	var lead: Vector3 = crowd.lead.position
	var far := c.anchor.distance_to(lead)
	var left: bool = far > LOST or far > 26.0 and (c.anchor - lead).normalized().dot(crowd.colony.heading) < -0.5 and not crowd.in_sight(c.anchor, 9.0)
	c.lost = c.lost + 0.2 if left else 0.0
	if c.lost > 2.0:
		# Outrun: the next one comes round ahead.
		_next = minf(_next, 0.2)
		return true
	var touched := 0
	for p: Person in c.members:
		if p.infection.value > (HOLD_ON if p.perch.y > 0.0 else 0.0):
			touched += 1
		elif p.perch.y <= 0.0 and p.position.distance_squared_to(lead) < 400.0 and int(crowd.colony.query_crowd(p.position, 1.5).count) > 0:
			touched += 1
		if c.house != null and p.perch.y > 0.0 and (p.infection.value > HOLD_ON or c.house.has_meta("broken") or c.house.is_dead_house()):
			_pull(p)
	if c.house != null:
		if c.house.has_meta("broken") or c.house.is_dead_house():
			touched = 99
	var few: bool = c.members.size() <= 2 and c.band.waiting <= 0
	if few or touched >= mini(3, maxi(1, c.members.size() / 3)) or far < 3.2 and c.house == null:
		_break(c)
		return false
	if c.phase != SET:
		return false
	if c.house == null:
		if far > REACH:
			_shields_down(c)
			c.phase = COME
		elif far < 8.0 and c.moved > 6.0 and c.clock > 1.4:
			_fall_back(c)
	if c.clock > 1.3:
		var to := lead - c.anchor
		to.y = 0.0
		if to.length() > 1.0 and c.house == null and to.normalized().dot(c.front) < 0.55:
			c.front = to.normalized()
			_shields_down(c)
			_plant(c)
	return false


func _shields_down(c: Company) -> void:
	for s in _shields:
		if s.company == c and not s.down:
			s.down = true
			s.t = 0.0


## Away from the Lead Rat, along the street, to shoot from there.
func _fall_back(c: Company) -> void:
	var best := Vector3.INF
	var most := -INF
	var turn := _dice.randf()
	for k in 12:
		var dir := Vector3.RIGHT.rotated(Vector3.UP, turn + k * TAU / 12.0)
		var at := c.anchor + dir * 7.5
		var steps: int = crowd.minds.paths.steps_at(at)
		if steps < 0 or crowd.colony.nav.is_blocked_xy((c.anchor + dir * 3.5).x, (c.anchor + dir * 3.5).z):
			continue
		var score: float = steps - 2.0 * crowd.lead.position.distance_to(at) * -0.2
		if score > most:
			most = score
			best = at
	c.moved = 0.0
	if best.is_finite() and most > crowd.minds.paths.steps_at(c.anchor) + 2:
		c.anchor = best
		_plant(c)


func _break(c: Company) -> void:
	c.phase = BROKEN
	broken += 1
	_shields_down(c)
	crowd.volleys.forget(c)
	_next = maxf(_next, _respite() * 0.5)
	for p: Person in c.members:
		p.task = Person.RATS
		p.cooldown = _dice.randf_range(0.1, 0.9)
		p.warned = 0.6
		if p.perch.y > 0.0:
			_pull(p)
		else:
			p.state = Person.CHARGE


## Off the roof with him.
func _pull(p: Person) -> void:
	if p.tries < 99:
		p.tries = 99
		p.wait = 0.0


## Those of a rank who can shoot.
func shooters(c: Company, rank: int) -> Array:
	var out := []
	var both: bool = crowd.volleys.minute() > 7.0
	for p: Person in c.members:
		if p.state == Person.POST and p != c.captain.person and (both or c.house != null or int(p.slot.y) == rank or c.members.size() < 5):
			out.append(p)
	return out


## The next company to shoot, or null. They take turns.
func next_company() -> Company:
	var lead: Vector3 = crowd.lead.position
	for k in companies.size():
		var c := companies[(_turn + k) % companies.size()]
		if c.phase == BROKEN or c.members.size() < 2 or c.anchor.distance_to(lead) > REACH:
			continue
		if c.phase == COME and not crowd.in_sight(c.anchor, 4.0) and c.members.size() >= c.strong / 2 and c.anchor.distance_to(lead) < REACH - 6.0:
			# Nobody else can: they halt where they are and shoot over the roofs.
			if _behind(c) < 4.0 and c.settled == 0.0 and not companies.any(func(o: Company) -> bool: return o.phase == SET):
				_plant(c)
		if c.phase == SET and c.settled > 0.8 and c.clock > 1.5 and shooters(c, 0).size() + shooters(c, 1).size() > 1 and _behind(c) < 4.5:
			_turn = (_turn + k + 1) % companies.size()
			return c
	return null


func _behind(c: Company) -> float:
	if c.house != null:
		return 0.0
	var sum := 0.0
	for p: Person in c.members:
		sum += p.position.distance_to(p.spot if c.phase == SET else _slot(c, p))
	return sum / maxf(1.0, c.members.size())


func order(c: Company) -> void:
	c.clock = 0.0
	c.fire = false
	c.rank = 1 - c.rank
	if shooters(c, c.rank).is_empty():
		c.rank = 1 - c.rank


# ------------------------------------------------------------------ each of them
## Their turn to decide, from crowd_minds.
func post(p: Person, delta: float, slow: float) -> void:
	var c: Company = p.band.company
	if c.house != null:
		p.velocity = Vector3.ZERO
		if p.tries >= 99:
			# Over the eaves in an arc, not down through the tiles.
			p.wait += delta * 2.0
			var t := p.wait / 0.6 - 0.1 * p.slot.x
			if t > 0.0:
				var top := _perch(c, p, 1.0)
				p.perch = top * (1.0 - t)
				p.perch.y = top.y * (1.0 - t * t) + 2.2 * t * (1.0 - t)
			if t >= 1.0 or not is_instance_valid(c.house):
				p.perch = Vector3.ZERO
				p.tries = 0
				p.task = Person.RATS
				p.state = Person.CHARGE
				InkEffects.play(get_tree(), &"topple", p.position)
		else:
			# Over the ridge and down to the eaves, in a few drawings.
			p.wait += delta * 2.0
			p.perch = _perch(c, p, clampf(p.wait * 1.1 - 0.12 * p.slot.x, 0.0, 1.0))
			p.still = 0.0
		p.yaw = lerp_angle(p.yaw, _facing(p), 0.3)
		return
	var goal := p.spot if c.phase == SET else _slot(c, p)
	var to := goal - p.position
	to.y = 0.0
	var seen: bool = crowd.in_sight(p.position, 1.0)
	if to.length() < 0.35 or c.phase == SET and c.clock < 1.2 and to.length() < 1.4:
		p.velocity = Vector3.ZERO
		p.yaw = lerp_angle(p.yaw, atan2(c.front.x, c.front.z) if c.phase == COME else _facing(p), 0.4)
		return
	p.velocity = crowd.minds.steer(p, goal, (4.4 if seen else 6.6) * slow)


func _facing(p: Person) -> float:
	var to: Vector3 = crowd.lead.position - p.position
	return atan2(to.x, to.z)


func _perch(c: Company, p: Person, t: float) -> Vector3:
	var h := c.house
	if not is_instance_valid(h) or h.visual == null:
		return Vector3.ZERO
	var x := (p.slot.x - (ROOF - 1) * 0.5) * minf(1.75, (h._roof_length - 1.0) / ROOF)
	t = floorf(t * 8.0) / 8.0
	var up := lerpf(1.0, 0.16 + 0.10 * p.slot.y, t)
	var local := h._roof_base + Vector3(x, h._roof_rise * up + 0.05 - 1.7 * maxf(0.0, 1.0 - t * 3.0), h._roof_depth * 0.5 * (1.0 - up))
	return h.visual.global_transform * local - p.position


# ------------------------------------------------------------------ what is seen
func draw_person(p: Person, beat: int) -> bool:
	if figures == null:
		return true
	var c: Company = p.band.company
	var boss: bool = p == c.captain.person
	var pose := "stand"
	var roll := 0.0
	var walking := p.velocity.length_squared() > 0.06
	match p.state:
		Person.POST:
			if p.perch.y > 0.0 and p.tries >= 99:
				pose = "fall"
				roll = -0.8
			elif walking:
				pose = ("c_walk%d" % ((beat / 3) % 2)) if boss else "walk%d" % ((beat / 2 + p.order) % 4)
			elif c.phase == SET:
				pose = _captain_pose(c) if boss else _shot_pose(c, p, beat)
			elif boss:
				pose = "c_stand"
		Person.STRIKE:
			pose = "knife0" if p.wait > 0.35 else "knife1"
		Person.SWING:
			pose = "knife0" if p.wait > 0.18 else "knife1"
		Person.JAB:
			pose = "knife0" if p.wait > 0.14 else "knife1"
		Person.REEL:
			pose = "fall"
		_:
			pose = "walk%d" % ((beat / 2 + p.order) % 4) if walking else "knife0"
			if c.phase == BROKEN and walking and (beat / 3 + p.order) % 3 == 0:
				pose = "knife0"
	var at := p.position + p.perch
	if walking and p.state != Person.REEL:
		p.yaw = lerp_angle(p.yaw, atan2(p.velocity.x, p.velocity.z), 0.2)
	figures.figure(pose if not (boss and not pose.begins_with("c_")) else "c_walk%d" % ((beat / 3) % 2) if walking else "c_stand", at, p.yaw, p.size, roll, p.infection.flashing(Run.now_ms()))
	if boss and p.state == Person.POST:
		figures.banner(pose, at, p.yaw, p.size, beat)
	return true


func _captain_pose(c: Company) -> String:
	if c.clock < CALL + crowd.volleys.held():
		return "c_up"
	return "c_cut" if c.clock < CALL + crowd.volleys.held() + 0.35 else "c_stand"


func _shot_pose(c: Company, p: Person, beat: int) -> String:
	var kneels := p.slot.y == 0.0 and c.house == null
	var pre := "kneel_" if kneels else ""
	var held: float = CALL + crowd.volleys.held()
	var mine: bool = c.clock < held + 0.4 and (crowd.volleys.minute() > 7.0 or c.house != null or int(p.slot.y) == c.rank or c.members.size() < 5)
	if not mine or not c.fire and c.clock >= CALL:
		return pre + "nock" if c.settled > 0.5 else "kneel_nock" if kneels else "stand"
	# A beat of their own, so the rank ripples.
	var t := c.clock - 0.02 * ((p.order * 7) % 5)
	if t < 0.12:
		return pre + "nock"
	if t < CALL:
		return pre + "draw"
	return pre + ("hold" if t < held else "loose")


func draw(beat: int) -> void:
	for s in _shields:
		if not crowd.in_sight(s.at, 3.0):
			continue
		if not s.down and (not is_instance_valid(s.person) or s.person.band != s.company.band or s.person.state == Person.AWAY):
			# Its man is dead; it goes over with him.
			s.down = true
			s.t = 0.0
		var up := 1.0
		var tip := 0.0
		var t := floorf(float(s.t) * 12.0) / 12.0
		if s.down:
			tip = [0.5, 1.2, 1.62, 1.5][clampi(int(t * 12.0), 0, 3)]
			up = minf(1.0, (FLAT_TIME - float(s.t)) * 0.8)
		elif s.t < 0.0:
			continue
		elif t < 0.25:
			tip = -0.7 * (1.0 - t / 0.25)
			up = 0.5 + t * 2.0
		var turn := Basis(Vector3.RIGHT, -0.30 if not s.down else 0.0) * Basis(Vector3.UP, float(s.yaw)) * Basis(Vector3.RIGHT, tip)
		figures.place("pavise", Transform3D(turn.scaled(Vector3(1.18, 1.18 * up, 1.18)), s.at))


## Companies the Lead Rat cannot see, for the edge of the picture.
func unseen() -> Array:
	var out := []
	for c in companies:
		if c.phase != BROKEN and c.members.size() > 1 and c.anchor.distance_to(crowd.lead.position) < REACH + 8.0:
			out.append([c.anchor + Vector3.UP, "archers", c.clock < 1.4])
	return out
