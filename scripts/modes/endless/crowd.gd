extends Node3D
## The Crowd: the town coming out in numbers. A Market Day stands in a street and
## runs when the Colony reaches it; a Procession walks straight through; a Torch
## Mob hunts the Lead Rat; the Watch advances in ranks. They come thicker with
## every minute and with every kill, so a strong build always has a town to break.
##
## Light people: a Node3D and an Infection each, stepped here and drawn in
## batches (crowd_figures.gd). Everything is pooled and capped.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Corpse := preload("res://scripts/modes/endless/crowd_corpse.gd")
const Figures := preload("res://scripts/modes/endless/crowd_figures.gd")
const Stains := preload("res://scripts/modes/endless/stains.gd")
const Bodies := preload("res://scripts/modes/endless/bodies.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")

const CAP := 440                # alive at once
const BORN_PER_FRAME := 5
const MEALS := 40               # bodies the Colony can Feed on at once
const MEAL_TIME := 20.0
const FLUNG := 72               # bodies in the air or still falling
const THINK := 6                # physics frames between one person's decisions
const STRIKES := 6              # telegraphed blows at once; one more each late minute
const STRIKE_REACH := 4.2
const LATE := 4.0               # from this minute on they grow bolder
const STRIKE_TIME := 0.78
const STRIKE_RADIUS := 1.15
const STRIKE_GAP := 0.20
const STAMPS_PER_SECOND := 9.0  # blows that fall on followers without a telegraph
const FORGET := 46.0
const FORGET_BEHIND := 34.0     # the Lead Rat outruns them; they come round ahead of it again
const ENTER_MIN := 22.0

## Alive wanted by minute, before the kill rate thickens it.
const WANT := [14.0, 30.0, 64.0, 120.0, 180.0, 250.0, 310.0, 360.0, 390.0, 410.0]
const RATE_WANT := 9.0          # more people for every kill per second
## kind -> [from minute, weight, least, columns, speed, Infection gain, roles, prop]
const KINDS := {
	"market": [0.3, 1.0, 14, 0, 1.2, 1.0, ["baker", "water_carrier", "washerwoman", "market_seller", "sweeper", "carpenter"], ""],
	"pilgrims": [1.2, 0.8, 10, 3, 2.3, 0.9, ["pilgrim"], "cross"],
	"flagellants": [2.6, 0.7, 12, 4, 2.6, 0.8, ["flagellant"], ""],
	"mob": [1.6, 1.1, 8, 4, 3.2, 0.85, ["carpenter", "lantern_watchman", "sweeper", "carpenter"], "torch"],
	"guards": [3.0, 0.9, 10, 5, 2.8, 0.6, ["town_guard"], ""],
}
## What the HUD says the first time one comes, and when the whole town does.
const ARRIVALS := {"market": "Market day", "pilgrims": "Pilgrims on the road", "flagellants": "The flagellants walk", "mob": "A mob with torches", "guards": "The Watch turns out"}
const FEASTS := {"market": "The great fair", "pilgrims": "A holy procession", "flagellants": "The flagellants, hundreds of them", "mob": "The whole parish, with torches", "guards": "The garrison marches"}
const HOSTILE := ["mob", "guards"]


class Band extends RefCounted:
	var kind := ""
	var roles: Array = []
	var prop := ""
	var anchor := Vector3.ZERO
	var heading := Vector3.RIGHT
	var route: Array[Vector3] = []
	var speed := 2.0
	var columns := 2
	var gain := 1.0
	var waiting := 0            # still to come out of the street end
	var living := 0
	var rank := 0               # next place in the column
	var roused := false
	var gap := 0.0
	var home := Vector3.ZERO    # where a Market Day stands


var scene: Node
var effects: Node
var lead: Node3D
var colony: Colony
var figures: Figures
var stains: Stains
var bodies: Bodies
var volleys := preload("res://scripts/modes/endless/volleys.gd").new()
var people: Array[Person] = []  # alive in the street
var bands: Array[Band] = []
var rate := 0.0                 # kills per second, smoothed
var thickness := 1.0            # Perks that call more of them
var arrivals := 0
var best_second := 0
var peak := 0
var last_us := 0
var peak_us := 0
var total_us := 0
var ticks := 0
var seen := {}
var dice := RandomNumberGenerator.new()

var _idle: Array[Person] = []
var _made := 0
var _tick := 0
var _next_band := 4.0
var _last_kind := ""
var _last_dead := 0
var _rate_left := 0.5
var _half_before := 0
var _next_feast := 150.0
var _flung: Array[Dictionary] = []
var _meals: Array[Corpse] = []
var _strikes: Array[Dictionary] = []
var _free_zones: Array[DangerZone] = []
var _strike_gap := 0.0
var _stamps := 0.0
var _clock := 0.0


func setup(owner_scene: Node) -> void:
	scene = owner_scene
	effects = scene.effects
	lead = scene._rat
	colony = scene._colony
	dice.seed = scene.world_seed + 77
	add_child(volleys)
	volleys.setup(self)
	if DisplayServer.get_name() != "headless":
		figures = Figures.new()
		add_child(figures)
		stains = Stains.new()
		add_child(stains)
		bodies = Bodies.new()
		add_child(bodies)
		bodies.setup(figures, stains, colony)
	for i in MEALS:
		var corpse := Corpse.new()
		add_child(corpse)
		_meals.append(corpse)


## Everyone in the street, the Crowd first.
func count() -> int:
	return people.size()


# ------------------------------------------------------------------ who comes
func wanted() -> int:
	var minute: float = scene.director.elapsed / 60.0
	var i := mini(int(minute), WANT.size() - 2)
	var base := lerpf(WANT[i], WANT[i + 1], clampf(minute - i, 0.0, 1.0))
	return mini(CAP, int((base + rate * RATE_WANT * smoothstep(0.5, 3.0, minute)) * thickness))


func _direct(delta: float) -> void:
	_rate_left -= delta
	if _rate_left <= 0.0:
		_rate_left = 0.5
		var dead: int = scene.director.dead_count
		rate = lerpf(rate, (dead - _last_dead) / 0.5, 0.18)
		best_second = maxi(best_second, dead - _last_dead + _half_before)
		_half_before = dead - _last_dead
		_last_dead = dead
	if scene.director.elapsed >= _next_feast:
		_feast()
	_next_band -= delta
	if _next_band > 0.0:
		return
	var minute: float = scene.director.elapsed / 60.0
	var coming := 0
	for band in bands:
		coming += band.waiting
	var room := wanted() - people.size() - coming
	if room < 6 or minute < 0.3:
		_next_band = 0.5
		return
	var kind := _pick_kind(minute)
	var least: int = KINDS[kind][2]
	var size := clampi(int(room * dice.randf_range(0.45, 0.8)), mini(least, room), 66)
	if send(kind, size):
		_next_band = clampf(6.0 - minute * 0.9 - rate * 0.35, 0.6, 6.0)
	else:
		_next_band = 0.6


## Once a minute the whole town comes out for something: three streets at once.
func _feast() -> void:
	_next_feast = scene.director.elapsed + dice.randf_range(52.0, 68.0)
	var minute: float = scene.director.elapsed / 60.0
	var kind := _pick_kind(minute)
	var each := mini((CAP - people.size()) / 3, int(22 + 7 * minute))
	if each < 8:
		return
	var came := 0
	for k in 3:
		came += int(send(kind, each))
	if came:
		scene.get_node("HUD").toast(FEASTS[kind])
		_next_band = 5.0


func _pick_kind(minute: float) -> String:
	var total := 0.0
	var options := []
	for kind: String in KINDS:
		if minute < KINDS[kind][0] or kind == _last_kind and minute > 1.2:
			continue
		# The first of a kind comes as soon as it can.
		var weight: float = KINDS[kind][1] * (1.0 if seen.has(kind) else 6.0)
		if kind in HOSTILE:
			weight *= 0.75 + minute * 0.22
		total += weight
		options.append([kind, total])
	var roll := dice.randf() * total
	for option: Array in options:
		if roll <= option[1]:
			return option[0]
	return "market"


## Brings a Band of `size` in from a street out of sight.
func send(kind: String, size: int) -> bool:
	var spec: Array = KINDS[kind]
	var p := lead.position
	var ahead: Vector3 = p + colony.heading * 30.0
	var best := Vector3.INF
	var best_score := INF
	var doors: Array[Vector3] = scene._spawner.gates().duplicate()
	for cell: Vector2i in scene.chunks:
		doors.append(Vector3(cell.x, 0, cell.y) * 28.0)
	for gate: Vector3 in doors:
		var away := gate.distance_to(p)
		if away < ENTER_MIN or (absf(gate.x - p.x) < 31.0 and absf(gate.z - p.z) < 21.0):
			continue
		# Before the Lead Rat, so it runs into them, but never always the same way.
		var score := gate.distance_to(ahead) + dice.randf() * 12.0
		if score < best_score:
			best_score = score
			best = gate
	if not best.is_finite():
		return false
	var band := Band.new()
	band.kind = kind
	band.columns = spec[3]
	band.speed = spec[4]
	band.gain = spec[5] / (1.0 + 0.16 * maxf(0.0, scene.director.elapsed / 60.0 - 1.0))
	band.roles = spec[6]
	band.prop = spec[7]
	band.waiting = size
	band.anchor = best
	band.home = best
	var cell: Vector2i = scene.coordinate_at(best)
	var here: Vector2i = scene.coordinate_at(p)
	if kind != "market":
		band.route = _route(cell, here)
		if kind in ["pilgrims", "flagellants"]:
			# Straight on past the Lead Rat and out on the other side.
			var on := here - cell
			band.route.append_array(_route(here, here + Vector2i(clampi(on.x, -1, 1), clampi(on.y, -1, 1))))
		if band.route.size():
			band.heading = (band.route[0] - best).normalized()
	bands.append(band)
	arrivals += 1
	_last_kind = kind
	if not seen.has(kind):
		seen[kind] = scene.director.elapsed
		scene.get_node("HUD").toast(ARRIVALS[kind])
	return true


func _route(from: Vector2i, to: Vector2i) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var at := from
	while at != to:
		if absi(to.x - at.x) >= absi(to.y - at.y):
			at.x += signi(to.x - at.x)
		else:
			at.y += signi(to.y - at.y)
		out.append(Vector3(at.x, 0, at.y) * 28.0)
	return out


func _fill(delta: float) -> void:
	var made := 0
	for i in range(bands.size() - 1, -1, -1):
		var band := bands[i]
		if band.waiting <= 0 and band.living <= 0:
			bands.remove_at(i)
			continue
		band.gap -= delta
		while band.waiting > 0 and made < BORN_PER_FRAME and people.size() < CAP and (band.gap <= 0.0 or band.kind == "market"):
			_enter(band)
			made += 1
			if band.kind != "market":
				if band.rank % band.columns == 0:
					band.gap = 1.25 / band.speed
					break
		if band.waiting > 0 and band.anchor.distance_to(lead.position) > FORGET + 10.0:
			band.waiting = 0


func _enter(band: Band) -> void:
	var p: Person = _idle.pop_back() if _idle.size() else _new_person()
	band.waiting -= 1
	band.living += 1
	p.band = band
	p.role = band.roles[dice.randi() % band.roles.size()]
	p.prop = ""
	if band.prop == "torch" and dice.randf() < 0.45 or band.prop == "cross" and band.rank % 7 == 0:
		p.prop = band.prop
	p.seed_value = dice.randf() * 10.0
	p.size = dice.randf_range(0.94, 1.08) * (1.06 if band.kind == "guards" else 1.0)
	p.cooldown = dice.randf_range(0.3, 1.4)
	p.wait = dice.randf_range(0.0, 2.0)
	p.velocity = Vector3.ZERO
	var place := band.home
	if band.kind == "market":
		# A long press of people along the street, thickest in the middle.
		var spread := sqrt(dice.randf()) * (4.0 + 0.14 * band.living)
		place += Vector3(dice.randf_range(-1.0, 1.0) * spread * 1.6, 0, dice.randf_range(-1.0, 1.0) * minf(spread, 3.6))
		p.state = Person.MILL
		p.spot = place
	else:
		p.state = Person.MARCH
		p.slot = Vector2(band.rank % band.columns - (band.columns - 1) * 0.5, floorf(band.rank / float(band.columns)))
		band.rank += 1
		place += Vector3(-band.heading.z, 0, band.heading.x) * p.slot.x * 1.15
	var flat := colony.nav.resolve_xy(Vector2(place.x, place.z))
	p.position = Vector3(flat.x, 0, flat.y)
	p.yaw = atan2(band.heading.x, band.heading.z)
	p.infection.renew(band.gain)
	p.add_to_group("townsfolk")
	people.append(p)
	peak = maxi(peak, people.size())


func _new_person() -> Person:
	var p := Person.new()
	p.order = _made
	_made += 1
	p.add_to_group("crowd")
	p.add_to_group("townsfolk")  # the director registers whoever enters in this group
	add_child(p)
	p.infection.died.connect(_fall.bind(p))
	return p


func _leave(p: Person) -> void:
	if p.infection.is_infected():
		scene.director.infected_count = maxi(0, scene.director.infected_count - 1)
	_send_off(p)


func _send_off(p: Person) -> void:
	p.state = Person.AWAY
	p.velocity = Vector3.ZERO
	p.band.living -= 1
	p.remove_from_group("townsfolk")
	p.infection.set_physics_process(false)
	people.erase(p)
	_idle.append(p)


# ------------------------------------------------------------------ what they do
func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	if scene.director.has_ended():
		_clock += delta
		if figures:
			_cheer()
		return
	var started := Time.get_ticks_usec()
	_tick += 1
	_clock += delta
	_direct(delta)
	_fill(delta)
	for band in bands:
		_march(band, delta)
	_stamps = minf(STAMPS_PER_SECOND, _stamps + STAMPS_PER_SECOND * delta)
	_strike_gap = maxf(0.0, _strike_gap - delta)
	_step_strikes(delta)
	volleys.step(delta)
	if figures:
		figures.begin()
	var far: Array[Person] = []
	var pose_clock := floori(_clock * 12.0)
	for p: Person in people.duplicate():
		if p.state == Person.AWAY:
			continue
		if p.held:
			if figures and p.held_pose >= 0:
				figures.draw(p.role, p.held_xf, p.held_pose, 0.35, p.seed_value)
			continue
		if (_tick + p.order) % THINK == 0:
			_think(p, delta * THINK)
			var away := p.position - lead.position
			var lost := FORGET if away.dot(colony.heading) > -8.0 else FORGET_BEHIND
			if away.length_squared() > lost * lost:
				far.append(p)
		p.position += p.velocity * delta
		if figures:
			_draw_person(p, pose_clock)
	for p in far:
		_leave(p)
	_step_flung(delta)
	for corpse in _meals:
		if corpse.meals_left > 0:
			corpse.age += delta
			if corpse.age > MEAL_TIME:
				corpse.meals_left = 0
				corpse.remove_from_group("corpses")
	if figures:
		figures.finish()
	last_us = Time.get_ticks_usec() - started
	peak_us = maxi(peak_us, last_us)
	total_us += last_us
	ticks += 1


## The Lead Rat is dead: everyone left in the street holds up what they have.
func _cheer() -> void:
	figures.begin()
	var beat := floori(_clock * 12.0)
	for p in people:
		var to := lead.position - p.position
		p.yaw = lerp_angle(p.yaw, atan2(to.x, to.z), 0.1)
		var up := (beat / 3 + p.order) % 4
		var xf := Transform3D(Basis(Vector3.UP, p.yaw).scaled(Vector3.ONE * p.size), p.position + Vector3.UP * (0.35 if up == 1 else 0.0))
		figures.draw(p.role, xf, Figures.ATTACK + mini(up, 1) if p.position.distance_squared_to(lead.position) < 900.0 else Figures.IDLE, 0.0, p.seed_value)
		if p.prop != "":
			figures.draw_prop(p.prop, xf)
	figures.finish()


func _march(band: Band, delta: float) -> void:
	if band.kind == "market" or band.roused:
		return
	if band.route.is_empty():
		if band.kind in HOSTILE:
			band.route = _route(scene.coordinate_at(band.anchor), scene.coordinate_at(lead.position))
			if band.route.is_empty():
				band.route.append(lead.position)
		else:
			band.route.append(band.anchor + band.heading * 28.0)
	var to := band.route[0] - band.anchor
	to.y = 0.0
	if to.length() < 0.6:
		band.route.pop_front()
		return
	band.heading = to.normalized()
	band.anchor += band.heading * band.speed * delta
	if band.kind in HOSTILE and band.anchor.distance_squared_to(lead.position) < 15.0 * 15.0:
		band.roused = true


func _think(p: Person, delta: float) -> void:
	var flat := colony.nav.resolve_xy(Vector2(p.position.x, p.position.z))
	p.position.x = flat.x
	p.position.z = flat.y
	p.cooldown -= delta
	p.wait -= delta
	var to_lead := lead.position - p.position
	to_lead.y = 0.0
	var gap := to_lead.length()
	var slow := 1.0 - 0.3 * p.infection.value * 0.01
	match p.state:
		Person.MARCH:
			if p.band.roused:
				p.state = Person.CHARGE
				p.wait = 0.0
				return
			var ahead: Vector3 = p.band.heading
			var goal: Vector3 = p.band.anchor - ahead * p.slot.y * 1.25 + Vector3(-ahead.z, 0, ahead.x) * p.slot.x * 1.15
			var to := goal - p.position
			to.y = 0.0
			# Round a corner the column follows itself instead of cutting through.
			p.velocity = to.limit_length(1.0) * p.band.speed * 1.45 * slow
			if not p.band.kind in HOSTILE and p.band.kind == "pilgrims" and p.infection.is_infected() and gap < 7.0:
				_scare(p, to_lead)
		Person.MILL:
			if gap < 8.5 or p.infection.value > 20.0:
				_scare(p, to_lead)
			elif p.wait <= 0.0:
				p.wait = dice.randf_range(1.2, 3.8)
				var step := Vector3(dice.randf_range(-2.2, 2.2), 0, dice.randf_range(-1.6, 1.6))
				p.velocity = (p.spot + step - p.position).limit_length(1.0) * 0.9 if dice.randf() < 0.6 else Vector3.ZERO
			elif p.wait < 0.9:
				p.velocity = Vector3.ZERO
		Person.PANIC:
			if p.wait <= 0.0:
				if gap > 15.0:
					p.state = Person.MILL
					p.spot = p.position
					p.velocity = Vector3.ZERO
				else:
					_scare(p, to_lead)
			elif p.velocity.length_squared() > 0.1:
				p.velocity = p.velocity.normalized() * 3.5 * slow
		Person.CHARGE:
			_charge(p, to_lead, gap, slow)
		Person.STRIKE:
			p.velocity = Vector3.ZERO
			p.yaw = atan2(to_lead.x, to_lead.z)
			if p.wait <= 0.0:
				p.state = Person.CHARGE


## Away from the Lead Rat, along the street rather than into its walls.
func _scare(p: Person, to_lead: Vector3) -> void:
	p.state = Person.PANIC
	p.wait = dice.randf_range(0.9, 2.2)
	var away := -to_lead.normalized()
	if absf(away.x) < 0.25:
		away.x = 0.25 if dice.randf() < 0.5 else -0.25
	away.x *= 1.8
	away = away.normalized().rotated(Vector3.UP, dice.randf_range(-0.75, 0.75))
	p.velocity = away * 3.5


## Everyone near enough to have seen it runs.
func rout(radius: float) -> void:
	for p in people:
		if p.position.distance_squared_to(lead.position) < radius * radius and p.state != Person.STRIKE:
			_scare(p, lead.position - p.position)
			p.wait = dice.randf_range(2.0, 3.5)


## Each keeps a place of their own in the ring round the Lead Rat.
func _charge(p: Person, to_lead: Vector3, gap: float, slow: float) -> void:
	var angle := p.order * 2.399963
	var ring := 1.3 + (p.order % 6) * 0.75
	var goal := lead.position + Vector3(cos(angle), 0, sin(angle)) * ring
	var to := goal - p.position
	to.y = 0.0
	var pace := (3.1 if p.band.kind == "mob" else 2.75) + 0.14 * _late()
	p.velocity = to.limit_length(1.0) * pace * slow
	if p.cooldown > 0.0:
		return
	if gap < 3.2 and _strike_gap <= 0.0 and _strikes.size() < STRIKES + int(_late()):
		_begin_strike(p)
	elif _stamps >= 1.0:
		_stamps -= 1.0
		p.cooldown = dice.randf_range(1.0, 2.0)
		colony.hit_followers_in_circle(p.position, 0.75, false, 1.0)


func _late() -> float:
	return clampf(scene.director.elapsed / 60.0 - LATE, 0.0, 8.0)


func _begin_strike(p: Person) -> void:
	var zone: DangerZone = _free_zones.pop_back() if _free_zones.size() else new_zone(STRIKE_RADIUS)
	# Some aim at where the Lead Rat is, some at where it is going.
	var at: Vector3 = lead.position + (lead.velocity as Vector3) * STRIKE_TIME * dice.randf_range(0.15, 0.95)
	at = p.position + (at - p.position).limit_length(STRIKE_REACH)
	at.y = 0.0
	zone.set_circle(at, STRIKE_RADIUS, STRIKE_TIME)
	zone.position = at
	zone.show()
	zone.activate()
	_strikes.append({"zone": zone, "left": STRIKE_TIME, "person": p})
	_strike_gap = STRIKE_GAP / (1.0 + 0.2 * _late())
	p.state = Person.STRIKE
	p.wait = STRIKE_TIME + 0.2
	p.cooldown = dice.randf_range(1.8, 3.0)
	p.velocity = Vector3.ZERO


func _step_strikes(delta: float) -> void:
	for i in range(_strikes.size() - 1, -1, -1):
		var s := _strikes[i]
		var zone: DangerZone = s.zone
		s.left -= delta
		zone.danger_time_left = s.left
		var p: Person = s.person
		var alive: bool = p.state == Person.STRIKE
		if alive and s.left > 0.0:
			var t := 1.0 - float(s.left) / STRIKE_TIME
			var grow := lerpf(0.08, 1.0, t * t)
			zone.get_child(1).scale = Vector3(grow, 1.0, grow)
			continue
		if alive:
			colony.hit_rats_in_circle(zone.danger_center, STRIKE_RADIUS, false, 1.0 + floorf(_late() / 2.5))
			InkEffects.play(get_tree(), &"stomp", zone.danger_center)
		zone.remove_from_group(DangerZone.GROUP)
		zone.hide()
		_free_zones.append(zone)
		_strikes.remove_at(i)


## Its ring stands above the backs of the rats, so a full street cannot hide it.
func new_zone(radius: float) -> DangerZone:
	var zone := DangerZone.new()
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = radius - 0.1
	torus.outer_radius = radius + 0.1
	torus.rings = 20
	torus.ring_segments = 5
	ring.mesh = torus
	ring.material_override = Ink.material(Ink.INK, &"Ink")
	ring.position.y = 0.85
	ring.scale.y = 0.4
	zone.add_child(ring)
	var edge := MeshInstance3D.new()
	var rim := TorusMesh.new()
	rim.inner_radius = radius - 0.22
	rim.outer_radius = radius - 0.07
	rim.rings = 20
	rim.ring_segments = 5
	edge.mesh = rim
	edge.material_override = Ink.material(Color("f4e6c3"), &"Ink")
	ring.add_child(edge)
	var fill := Node3D.new()
	fill.position.y = 0.11
	zone.add_child(fill)
	var disc := MeshInstance3D.new()
	var plate := CylinderMesh.new()
	plate.top_radius = radius
	plate.bottom_radius = radius
	plate.height = 0.02
	plate.radial_segments = 20
	disc.mesh = plate
	disc.material_override = Ink.material(Ink.BROWN_DARK, &"Wood")
	fill.add_child(disc)
	add_child(zone)
	return zone


# ------------------------------------------------------------------ how they fall
func _fall(p: Person) -> void:
	if p.held:
		# Whatever has them keeps the body.
		p.held = false
		_send_off(p)
		return
	var arms: Node = effects.arms
	var toss := Vector3.ZERO
	if arms.blast_force > 0.0:
		var out: Vector3 = p.position - arms.blast_at
		out.y = 0.0
		out = out.normalized() if out.length_squared() > 0.01 else Vector3.RIGHT.rotated(Vector3.UP, dice.randf() * TAU)
		toss = out * arms.blast_force * dice.randf_range(0.6, 1.25) + Vector3.UP * arms.blast_force * dice.randf_range(0.7, 1.15)
	var at := p.position
	_send_off(p)
	var meal: Corpse = null
	for corpse in _meals:
		if corpse.meals_left == 0:
			meal = corpse
			corpse.meals_left = 1
			corpse.eaten = false
			corpse.age = 0.0
			corpse.position = at
			corpse.add_to_group("corpses")
			break
	if not figures:
		return
	if _flung.size() >= FLUNG:
		_rest(p.role, Transform3D(Basis(Vector3.UP, p.yaw).scaled(Vector3.ONE * p.size), at), p.seed_value, meal)
		return
	_flung.append({"role": p.role, "pos": at, "vel": toss, "yaw": p.yaw, "t": 0.0, "size": p.size, "seed": p.seed_value,
		"spin": dice.randf_range(-9.0, 9.0) if toss != Vector3.ZERO else 0.0, "turn": 0.0, "meal": meal})


func _step_flung(delta: float) -> void:
	for i in range(_flung.size() - 1, -1, -1):
		var f := _flung[i]
		f.t += delta
		var airborne: bool = f.vel != Vector3.ZERO
		if airborne:
			f.vel.y -= 26.0 * delta
			f.pos += f.vel * delta
			f.turn += f.spin * delta
			if f.pos.y <= 0.0 and f.vel.y < 0.0:
				f.pos.y = 0.0
				f.vel = Vector3.ZERO
				f.t = 0.30
				if effects.amount("flung"):
					effects.flung(f.pos)
				elif i % 3 == 0:
					InkEffects.play(get_tree(), &"topple", f.pos)
		var step := floorf(f.turn * 3.0) / 3.0
		var basis := Basis.from_euler(Vector3(step if airborne else 0.0, f.yaw, 0.0)).scaled(Vector3.ONE * f.size)
		var xf := Transform3D(basis, f.pos)
		if airborne:
			xf.origin += Vector3.UP * 1.1 - basis.y * 1.1
			if figures:
				figures.draw(f.role, xf, Figures.DEATH + 1, 0.4, f.seed)
		elif f.t < 0.36:
			if figures:
				figures.draw(f.role, xf, Figures.DEATH + mini(3, int(f.t / 0.09)), 0.4, f.seed)
		else:
			_flung.remove_at(i)
			_rest(f.role, xf, f.seed, f.meal)


func _rest(role: String, xf: Transform3D, seed_value: float, meal: Corpse = null) -> void:
	bodies.lay(role, xf, seed_value, meal)


func _draw_person(p: Person, pose_clock: int) -> void:
	var pose := Figures.IDLE
	var moving := p.velocity.length_squared()
	match p.state:
		Person.STRIKE:
			pose = Figures.ATTACK + clampi(int((1.0 - (p.wait - 0.2) / STRIKE_TIME) * 4.0), 0, 3)
		Person.PANIC:
			pose = Figures.RUN + (pose_clock + p.order) % 6
		_:
			if moving > 4.8:
				pose = Figures.RUN + (pose_clock + p.order) % 6
			elif moving > 0.04:
				pose = Figures.WALK + (pose_clock * 2 / 3 + p.order) % 6
	if moving > 0.04:
		p.yaw = lerp_angle(p.yaw, atan2(p.velocity.x, p.velocity.z), 0.2)
	var basis := Basis(Vector3.UP, p.yaw)
	if p.band.kind == "flagellants":
		basis = basis * Basis(Vector3.RIGHT, 0.12 + 0.26 * float((pose_clock / 3 + p.order) % 3))
	var xf := Transform3D(basis.scaled(Vector3.ONE * p.size), p.position)
	var sick := p.infection.value
	figures.draw(p.role, xf, pose, 0.0 if sick <= 0.0 else 0.18 + sick * 0.0067, p.seed_value)
	if p.prop != "":
		figures.draw_prop(p.prop, xf)
