extends Node3D
## Trebuchets. A crew wheels one in from out of sight and sets it up in a street
## at the edge of the picture; then it winds, loads and throws: stones, burning
## barrels, hives. Where one lands is marked long before, breaks houses and kills
## whoever stands there, the crew's own neighbours too. The crew can be eaten and
## the engine gnawed until it comes down on itself.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const CutFigures := preload("res://scripts/modes/endless/cut_figures.gd")
const Meshes := preload("res://scripts/modes/endless/trebuchet_meshes.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const Impact := preload("res://scripts/game/impact.gd")
const FROM := 240.0             # seconds
const MOST := 2
const CREW := 7
const SIZE := 1.15
const LEAN := 0.40
const RANGE := 58.0
const TOUGH := 230.0            # gnawing it takes
const GNAW_MOST := 55.0         # a second, however many rats
const WIND := 3.4               # seconds to haul the arm down
const LOAD := 1.2
const SWING := 0.75             # from the stroke of the mallet to the arm at rest
const FREE := 0.33              # the shot leaves the sling
const FLIGHT := 1.75
const AHEAD := 0.55             # the mark is down before the arm moves
const FALL := 2.4               # seconds it takes to come down
const FRAME := 1.0 / 12.0
## Arm angle and where the sling points from its tip, per drawing of a throw.
const ARC := [[38.0, 0.0], [36.0, -6.0], [22.0, -30.0], [-8.0, -75.0], [-48.0, -140.0], [-82.0, -215.0], [-112.0, -300.0], [-128.0, -380.0], [-120.0, -430.0], [-106.0, -452.0], [-112.0, -446.0], [-104.0, -452.0]]
const REST := -80.0
const COCKED := 38.0
const SLING := 2.5
## shot -> [radius, damage to the Lead Rat, how far it throws, and how hard]
const SHOTS := {"boulder": [3.3, 2.0, 6.2, 9.0], "barrel": [2.7, 1.0, 4.6, 6.0], "hive": [2.3, 0.5, 3.4, 2.5]}
const BURN := 5.0
const SWARM := 6.5              # seconds a swarm follows the Lead Rat
const SWARM_PACE := 2.9
const SWARM_REACH := 1.5

enum { ROLL, SET, DOWN }


class Trebuchet extends RefCounted:
	var band: RefCounted
	var phase := ROLL
	var at := Vector3.ZERO
	var flip := false           # throws to -X
	var yaw := 0.0              # off the side-on view
	var members: Array = []
	var gnawed := 0.0
	var shaken := 0.0
	var turned := 0.0           # the wheels
	var wound := 0.0            # 0 at rest, 1 hauled down
	var loaded := 0.0
	var thrown := -1.0          # seconds into a throw
	var shot := "boulder"
	var aim: DangerZone
	var mark := Vector3.ZERO
	var t := 0.0
	var idle := 0.0
	var lost := 0.0
	var fell := 0.0
	var steps := 0              # of the fall already heard
	var moving := true
	var reach := 24.0           # it is set up at this distance, if not seen before
	var stood := 0.0


static var _mesh_cache := {}

var crowd: Node
var figures: CutFigures
var engines: Array[Trebuchet] = []
var thrown := 0
var landed := 0
var wrecked := 0
var own := 0                    # of the town's people under its shots
var houses := 0
var _next := 0.0
var _look_left := 0.0
var _seen := false
var _flights: Array[Dictionary] = []
var _swarms: Array[Dictionary] = []
var _wrecks: Array[Dictionary] = []
var _zones := {}                # radius -> free ones
var _clock := 0.0
var _dice := RandomNumberGenerator.new()


static func clear_cache() -> void:
	_mesh_cache.clear()


static func _cached_mesh(key: String, make: Callable) -> ArrayMesh:
	if not _mesh_cache.has(key):
		_mesh_cache[key] = make.call() as ArrayMesh
	return _mesh_cache[key] as ArrayMesh


func setup(owner_crowd: Node) -> void:
	crowd = owner_crowd
	_dice.seed = crowd.scene.world_seed + 403
	if DisplayServer.get_name() == "headless":
		return
	figures = CutFigures.new()
	add_child(figures)
	var parts: Array = [
		["frame", func() -> ArrayMesh: return Meshes.frame(figures), 4, true],
		["wheel", func() -> ArrayMesh: return Meshes.wheel(figures), 24, true],
		["drum", func() -> ArrayMesh: return Meshes.drum(figures), 4, false],
		["arm_long", func() -> ArrayMesh: return Meshes.arm(figures, true), 4, true],
		["arm_short", func() -> ArrayMesh: return Meshes.arm(figures, false), 4, true],
		["weight", func() -> ArrayMesh: return Meshes.weight(figures), 4, true],
		["boulder", func() -> ArrayMesh: return Meshes.boulder(figures), 32, true],
		# Lying in its pit (draw): the same stone, bedded, its rim shown all round; no shadow,
		# which would fall in the black pit.
		["boulder_bed", func() -> ArrayMesh: return Meshes.boulder(figures, true), 16, false],
		["crater", func() -> ArrayMesh: return Meshes.crater(figures), 16, false],
		["barrel", func() -> ArrayMesh: return Meshes.barrel(figures), 8, true],
		["hive", func() -> ArrayMesh: return Meshes.hive(figures), 8, true],
		["bee", func() -> ArrayMesh: return Meshes.bee(figures), 120, false],
		["blot", func() -> ArrayMesh: return Meshes.blot(figures), 10, false],
		["rope", func() -> ArrayMesh: return Meshes.rope(figures), 48, false],
	]
	for part: Array in parts:
		var key: String = part[0]
		var make: Callable = part[1]
		figures.pool(key, _cached_mesh(key, make), part[2] as int, part[3] as bool)
	# Pre-warm landing zones and barrel fire meshes so the first throw does not spike a physics tick.
	for spec: Array in SHOTS.values():
		var radius: float = spec[0]
		var zone: DangerZone = crowd.new_zone(radius)
		zone.hide()
		(_zones.get_or_add(radius, []) as Array).append(zone)
	WeaponComponent.warm_fire_patch(1.7)
	WeaponComponent.warm_fire_patch(1.35)


## The town's minutes past FROM, stretched across the 15-minute Area (0..8 from minute 4 to 15).
func late() -> float:
	return clampf((crowd.scene.director.town_minutes() - FROM / 60.0) * (8.0 / 11.0), 0.0, 8.0)


func most() -> int:
	return 0 if crowd.scene.director.town_minutes() < FROM / 60.0 else 1 if late() < 2.0 else MOST


func alive() -> int:
	var n := 0
	for e in engines:
		n += int(e.phase != DOWN)
	return n


# ------------------------------------------------------------------ arrival
const STONE_HALF := 0.85
const STONE_TIME := 10.0
## Its last moments: it sinks and breaks up, and the way is open when it is gone.
const CRUMBLE := 0.75
var stones: Array[Dictionary] = []
var _dirty := false


func _stone(at: Vector3, yaw: float, struck_street: Node) -> void:
	var turn := Basis.from_euler(Vector3(1.2, yaw, 0.4)).scaled(Vector3.ONE * 1.7)
	# It lies in a crater of its own (draw), where it settles.
	var stone := {"at": at, "left": STONE_TIME, "turn": turn, "yaw": yaw}
	if struck_street:
		stone.wait_for = struck_street.coordinate
	else:
		_dirty = true
	stones.append(stone)


func _safe(at: Vector3, blockers: Array[Dictionary]) -> bool:
	var lead: Vector3 = crowd.lead.position
	if at.distance_squared_to(lead) < 2.2 * 2.2:
		return false
	# Keep a walkable collar even on the coarse flow grid, including other
	# stones in the same landing batch. A pocket check alone misses bridges.
	var nav: NavField = crowd.colony.nav
	for b in blockers:
		if at.distance_squared_to(b.xf.origin) < 4.0 * 4.0:
			return false
	for x in range(-5, 6):
		for z in range(-5, 6):
			if nav.is_blocked_xy(at.x + x * NavField.WALL_CELL, at.z + z * NavField.WALL_CELL):
				return false
	return true


func _step_stones(delta: float) -> void:
	for i in range(stones.size() - 1, -1, -1):
		var stone := stones[i]
		var was: float = stone.left
		stone.left -= delta
		if figures and was > CRUMBLE and stone.left <= CRUMBLE:
			InkEffects.play(get_tree(), &"endless_collapse", stone.at, Vector3.ZERO, STONE_HALF * 2.0)
		if stone.left <= 0.00001:
			if stone.has("wall"):
				stone.wall.queue_free()
				_dirty = true
			stones.remove_at(i)
		elif stone.has("wait_for"):
			# The house fell on impact. Test the crater once its walls are
			# gone from the installed field, including a threaded street join.
			var street: Node = crowd.scene.chunks.get(stone.wait_for)
			if street and (street.has_meta(&"rebaking") or not crowd.colony.nav.joined_regions.has(street.region)):
				continue
			stone.erase("wait_for")
			_dirty = true
	if not _dirty:
		return
	_dirty = false
	var blockers: Array[Dictionary] = []
	var incoming: Array[Dictionary] = []
	# Stones can settle out of order. Keep the existing walls first so a
	# rejected batch only removes its own blockers.
	for stone in stones:
		if stone.has("wall"):
			blockers.append(stone.blocker)
	for stone in stones:
		if not stone.has("tested") and not stone.has("wait_for"):
			stone.tested = true
			# A direct hit can be right under the Lead Rat. Let it settle
			# elsewhere inside the crater if the centre is unsafe.
			var centre: Vector3 = stone.at
			for i in 12:
				if _safe(stone.at, blockers):
					break
				stone.at = centre + Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 12.0) * 2.4
			if _safe(stone.at, blockers):
				stone.blocker = {"xf": Transform3D(Basis.IDENTITY, stone.at), "half": Vector2.ONE * STONE_HALF}
				blockers.append(stone.blocker)
				incoming.append(stone)
			else:
				stone.at = centre
	var lead: Vector3 = crowd.lead.position
	if not incoming.is_empty() and crowd.colony.nav.would_seal_pocket(Vector2(lead.x, lead.z), blockers):
		blockers.resize(blockers.size() - incoming.size())
		incoming.clear()
	for stone in incoming:
		var wall := StaticBody3D.new()
		wall.collision_mask = 0
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(STONE_HALF * 2.0, 2.2, STONE_HALF * 2.0)
		shape.shape = box
		wall.add_child(shape)
		add_child(wall)
		wall.global_position = stone.at + Vector3.UP
		stone.wall = wall
	crowd.colony.set_dynamic_blockers(get_instance_id(), blockers)


func step(delta: float) -> void:
	_clock += delta
	_next -= delta
	if _next <= 0.0 and alive() < most() and not get_tree().has_group("archangel"):
		_next = clampf(26.0 - 2.4 * late(), 9.0, 26.0) if muster() else 0.8
	_look_left -= delta
	var look := _look_left <= 0.0
	if look:
		_look_left = 0.2
	for i in range(engines.size() - 1, -1, -1):
		var e := engines[i]
		match e.phase:
			ROLL: _roll(e, delta)
			SET: _work(e, delta)
			DOWN: _come_down(e, delta)
		if e.phase != DOWN and look:
			_look(e)
		if e.phase == DOWN and e.fell > FALL or e.lost > 3.0:
			_take_away(e)
			e.band = null
			engines.remove_at(i)
	_step_flights(delta)
	_step_stones(delta)
	_step_swarms(delta)


func _exit_tree() -> void:
	# A Band holds its company while any crew member is still in the street.
	for engine in engines:
		engine.band = null


func muster() -> bool:
	var p: Vector3 = crowd.lead.position
	# Late ones are as often set up out of the picture, where they come from.
	var yonder := late() > 1.0 and _dice.randf() < 0.6
	var reach := _dice.randf_range(34.0, 40.0) if yonder else _dice.randf_range(19.0, 27.0)
	var best := Vector3.INF
	var best_score := INF
	var shown: Rect2 = crowd.view.grow(6.0)
	for cell: Vector2i in crowd.scene.chunks:
		var end := Vector3(cell.x, 0, cell.y) * 28.0
		var off := end - p
		if off.length() < maxf(20.0, reach + 2.0) or off.length() > 62.0 or shown.has_point(Vector2(end.x, end.z)) or crowd.colony.nav.is_blocked_xy(end.x, end.z):
			continue
		# From the side, so that it stands beside the picture and not under it.
		var score := off.length() - 14.0 * absf(off.normalized().x) - 8.0 * off.normalized().dot(crowd.colony.heading) + _dice.randf() * 12.0
		for e in engines:
			score += 24.0 * maxf(0.0, off.normalized().dot((e.at - p).normalized()))
		if score < best_score:
			best_score = score
			best = end
	if not best.is_finite():
		return false
	var e := Trebuchet.new()
	var band: RefCounted = crowd.Band.new()
	band.kind = "crew"
	band.host = self
	band.company = e
	band.columns = 2
	band.speed = 4.0
	band.gain = 0.9 / (1.0 + 0.16 * maxf(0.0, crowd.volleys.minute() - 1.0)) / _area_health_mult()
	band.roles = ["carpenter", "lantern_watchman"]
	band.roused = true
	band.waiting = CREW
	band.anchor = best
	band.home = best
	band.heading = (p - best).normalized()
	e.band = band
	e.at = best
	e.flip = p.x < best.x
	e.reach = 64.0 if yonder else reach
	crowd.bands.append(band)
	engines.append(e)
	if not _seen:
		_seen = true
		crowd.scene.get_node("HUD").toast("A trebuchet")
	return true


func enlist(p: Person) -> void:
	var e: Trebuchet = p.band.company
	p.state = Person.POST
	p.task = Person.NOTHING
	p.slot = Vector2(e.members.size(), 0)
	e.members.append(p)


func _take_away(e: Trebuchet) -> void:
	if e.aim:
		_give_back(e.aim)
		e.aim = null
	e.band.waiting = 0
	for p: Person in e.members.duplicate():
		if p.band == e.band and p.state == Person.POST:
			if crowd.in_sight(p.position, 2.0):
				p.task = Person.RATS
				p.state = Person.CHARGE
			else:
				crowd.leave(p)


## Its own frame: X along the throw, Y up, leaned back for the page.
func _stand(e: Trebuchet) -> Basis:
	return Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.UP, (PI if e.flip else 0.0) + e.yaw)


## Where somebody stands who belongs `x` along it and `z` beside it.
func _beside(e: Trebuchet, x: float, z: float) -> Vector3:
	var turn := Basis(Vector3.UP, e.yaw)
	return e.at + turn * Vector3(-x if e.flip else x, 0, z) * SIZE


func _roll(e: Trebuchet, delta: float) -> void:
	var lead: Vector3 = crowd.lead.position
	var off := lead - e.at
	off.y = 0.0
	var seen: bool = crowd.in_sight(e.at, 3.0)
	var near := 0
	for p: Person in e.members:
		near += int(p.position.distance_to(e.at) < 6.5)
	var pace := (1.9 if seen else 3.6) + 0.1 * late()
	if near < mini(3, e.members.size()):
		pace = 0.0
	var dir: Vector3 = crowd.minds.paths.toward(e.at)
	if dir == Vector3.ZERO:
		dir = off.normalized()
	e.moving = pace > 0.0 and fmod(_clock, 1.5) < 1.25       # heave, and heave
	if e.moving:
		e.at += dir * pace * delta
		e.turned += pace * delta / 0.82
		e.band.heading = dir
	e.band.anchor = e.at
	if absf(off.x) > 2.0:
		e.flip = off.x < 0.0
	e.yaw = lerpf(e.yaw, clampf(atan2(-off.z, absf(off.x) + 4.0), -0.5, 0.5) * (-1.0 if e.flip else 1.0), 0.04)
	if e.members.is_empty():
		return
	var far := off.length()
	if far < 12.0 or far < e.reach and (_room(e) or far < 15.0) or far < 46.0 and crowd.in_sight(e.at, -2.0) and _room(e):
		e.phase = SET
		e.stood = 0.0
		e.moving = false
		e.wound = maxf(e.wound, 0.5 if late() < 1.0 else 1.0)
		e.loaded = 0.0 if late() < 1.0 else 0.6
		if seen:
			InkEffects.play(get_tree(), &"topple", e.at)


## Open ground enough for the sills.
func _room(e: Trebuchet) -> bool:
	var nav: NavField = crowd.colony.nav
	for corner: Vector2 in [Vector2(-3.0, -1.0), Vector2(3.0, -1.0), Vector2(-3.0, 1.0), Vector2(3.0, 1.0), Vector2.ZERO]:
		var at := _beside(e, corner.x, corner.y)
		if nav.is_blocked_xy(at.x, at.z):
			return false
	return true


func _hands(e: Trebuchet) -> int:
	var n := 0
	for p: Person in e.members:
		n += int(p.state == Person.POST and p.position.distance_to(e.at) < 7.0)
	return n


# ------------------------------------------------------------------ at work
func _work(e: Trebuchet, delta: float) -> void:
	e.stood += delta
	if e.thrown >= 0.0:
		var was := e.thrown
		e.thrown += delta
		if was < FREE and e.thrown >= FREE:
			_let_fly(e)
		if e.thrown > SWING + 0.35:
			e.thrown = -1.0
			e.wound = 0.0
			e.loaded = 0.0
		return
	var hands := _hands(e)
	e.idle = e.idle + delta if hands < 2 else 0.0
	if e.idle > 14.0:
		_wreck(e)
		return
	if hands < (1 if e.loaded > 0.0 else 2) or e.stood < 1.0:
		return
	var haste := (1.0 + 0.09 * late()) * (0.6 + 0.4 * minf(1.0, hands / 4.0))
	if e.wound < 1.0:
		e.wound = minf(1.0, e.wound + delta * haste / WIND)
		if e.wound >= 1.0:
			e.shot = "boulder" if thrown == 0 or _dice.randf() < 0.46 else "barrel" if _dice.randf() < 0.58 else "hive"
	elif e.loaded < 1.0:
		e.loaded = minf(1.0, e.loaded + delta * haste / LOAD)
		e.t = 0.0
	elif e.aim == null:
		if get_tree().has_group("archangel"):
			return
		var off: Vector3 = crowd.lead.position - e.at
		if off.length() > RANGE or off.length() < 7.0 or crowd.lead.is_dead:
			return
		if absf(off.x) > 3.0 and (off.x < 0.0) != e.flip:
			e.flip = off.x < 0.0
		_mark(e)
	else:
		e.t += delta
		e.aim.danger_time_left -= delta
		if e.t >= AHEAD:
			e.thrown = 0.0
			if crowd.in_sight(e.at, 4.0):
				GameFeel.shake_camera(get_tree(), 0.10)


## Where the Lead Rat will be, if it runs on as it does.
func _mark(e: Trebuchet) -> void:
	var lead: Node3D = crowd.lead
	var radius: float = SHOTS[e.shot][0]
	var aim: Vector3 = lead.position + ((lead.velocity as Vector3) * (AHEAD + FREE + FLIGHT) * _dice.randf_range(0.15, 0.75)).limit_length(9.0)
	aim.y = 0.0
	e.mark = aim
	e.aim = _zone(radius)
	var time := AHEAD + FREE + FLIGHT
	e.aim.set_circle(aim, radius, time)
	e.aim.position = aim
	e.aim.get_child(1).scale = Vector3(0.08, 1.0, 0.08)
	e.aim.activate()
	e.t = 0.0


func _let_fly(e: Trebuchet) -> void:
	if e.aim == null:
		return
	thrown += 1
	var tip := _tip(e, -82.0)
	_flights.append({"shot": e.shot, "from": tip, "to": e.mark, "t": 0.0, "zone": e.aim, "spin": _dice.randf_range(2.0, 4.0), "yaw": _dice.randf() * TAU})
	e.aim = null


## World place of the arm's tip with the arm at `angle`.
func _tip(e: Trebuchet, angle: float) -> Vector3:
	var turn := _stand(e).scaled(Vector3.ONE * SIZE)
	return e.at + turn * (Vector3(0, Meshes.PIVOT, 0) + Basis(Vector3.BACK, deg_to_rad(angle)) * Vector3(-Meshes.LONG, 0, 0))


func _zone(radius: float) -> DangerZone:
	var free: Array = _zones.get_or_add(radius, [])
	var zone: DangerZone = free.pop_back() if free.size() else crowd.new_zone(radius)
	zone.show()
	return zone


func _give_back(zone: DangerZone) -> void:
	zone.remove_from_group(DangerZone.GROUP)
	zone.hide()
	(_zones.get_or_add(zone.danger_radius, []) as Array).append(zone)


# ------------------------------------------------------------------ what lands
func _step_flights(delta: float) -> void:
	for i in range(_flights.size() - 1, -1, -1):
		var f := _flights[i]
		f.t += delta
		var zone: DangerZone = f.zone
		if zone:
			zone.danger_time_left = FLIGHT - float(f.t)
		if f.t >= FLIGHT:
			_flights.remove_at(i)
			_land(f)


func _land(f: Dictionary) -> void:
	landed += 1
	var at: Vector3 = f.to
	var spec: Array = SHOTS[f.shot]
	var radius: float = spec[0]
	if f.zone:
		_give_back(f.zone)
	var ring: float = spec[2]
	Impact.boom(crowd.colony, at, radius, ring, spec[3], float(spec[1]) + floorf(late() / 3.0), -1, true, f.shot)
	_crush(at, radius, 15.0 if f.shot == "boulder" else 9.0)
	if f.shot != "hive":
		crowd.fling(at, ring + 0.6, float(spec[3]))
	var struck_street := _batter(at, radius)
	for e in engines:
		if e.phase != DOWN and e.at.distance_to(at) < radius + 1.5:
			_wreck(e)
	if figures:
		if f.shot == "boulder":
			InkEffects.play(get_tree(), &"endless_collapse", at, Vector3.ZERO, radius * 0.8, ring)
	match f.shot:
		"boulder":
			_stone(at, f.yaw, struck_street)
		"barrel":
			for k in 3:
				var out := Vector3.RIGHT.rotated(Vector3.UP, float(f.yaw) + k * TAU / 3.0) * (1.25 if k else 0.2)
				var patch := WeaponComponent.FirePatch.new()
				patch.setup(null, 1.35 if k else 1.7, BURN + 0.4 * k, 0.15)
				patch.lethal_followers = true
				patch.position = at + out
				crowd.scene.add_child(patch)
		"hive":
			var bees := DangerZone.new()
			add_child(bees)
			bees.set_meta(&"enemy_rim", true)
			bees.set_circle(at, SWARM_REACH, -1.0)
			bees.activate()
			_swarms.append({"at": at, "t": 0.0, "bite": 0.4, "zone": bees})
	if _wrecks.size() > 16:
		_wrecks.pop_front()


## Whoever stands under it, whichever side they are on.
func _crush(at: Vector3, radius: float, force: float) -> void:
	var arms: Node = crowd.effects.arms
	arms.blast_at = at
	arms.blast_force = force
	# For each person of a copy of the street not AWAY and closer than `radius`, in
	# order: infection.bite(4000.0, 0.0, &"town"), each death settled before the next
	# (StreetStrikes.crush in native/src/street_strikes.cpp).
	own += arms.crush(crowd.people, at, radius)
	arms.blast_force = 0.0


## A house it comes down on.
func _batter(at: Vector3, radius: float) -> Node:
	var chunks: Dictionary = crowd.scene.chunks
	if not chunks.is_empty():
		var cell: Vector2i = crowd.scene.coordinate_at(at)
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var chunk: Node = chunks.get(cell + Vector2i(dx, dz))
				if chunk == null:
					continue
				for lot: Dictionary in chunk._houses:
					var house := lot.get("house") as House
					if _try_batter(house, at, radius):
						return chunk
		return null
	for node: Node in get_tree().get_nodes_in_group("houses"):
		if _try_batter(node as House, at, radius):
			break
	return null


func _try_batter(house: House, at: Vector3, radius: float) -> bool:
	if house == null or house.fallen or house.visual == null or house.has_meta("broken") or house.door_position.distance_squared_to(at) > 400.0:
		return false
	var local := house.visual.global_transform.affine_inverse() * at
	if absf(local.x) > house._roof_length * 0.5 + radius * 0.5 or absf(local.z) > house._roof_depth * 0.5 + radius * 0.5:
		return false
	houses += 1
	crowd.effects.arms.houses.fell(house, &"town")
	return true


## The bees go for whatever leads the rats, and it can outrun them.
func _step_swarms(delta: float) -> void:
	for i in range(_swarms.size() - 1, -1, -1):
		var s := _swarms[i]
		s.t += delta
		if s.t > SWARM:
			(s.zone as DangerZone).retire()
			_swarms.remove_at(i)
			continue
		var to: Vector3 = crowd.lead.position - s.at
		to.y = 0.0
		s.at += to.limit_length(1.0) * SWARM_PACE * delta
		(s.zone as DangerZone).danger_center = s.at
		s.bite -= delta
		if s.bite <= 0.0:
			s.bite = 0.5
			crowd.colony.hit_followers_in_circle(s.at, SWARM_REACH, true, 1.0)
			if crowd.lead.position.distance_to(s.at) < SWARM_REACH * 0.75 and not crowd.lead.is_hidden:
				crowd.lead.hit(0.5, s.at, "hive")


# ------------------------------------------------------------------ how it ends
## Five times a second: teeth in the timber, and whether anybody still sees it.
func _look(e: Trebuchet) -> void:
	for i in range(e.members.size() - 1, -1, -1):
		var p: Person = e.members[i]
		if p.state == Person.AWAY or p.band != e.band:
			e.members.remove_at(i)
		elif p.state == Person.POST and (p.infection.value > 0.0 or p.position.distance_squared_to(crowd.lead.position) < 6.0 \
				or p.position.distance_squared_to(crowd.lead.position) < 300.0 and int(crowd.colony.query_crowd(p.position, 1.3).count) > 0):
			p.task = Person.RATS
			p.state = Person.CHARGE
			p.cooldown = _dice.randf_range(0.1, 0.7)
	var lead: Vector3 = crowd.lead.position
	var far := e.at.distance_to(lead)
	if far < 22.0:
		var teeth := int(crowd.colony.query_crowd(e.at, 3.3).count)
		if teeth > 0:
			e.shaken = 0.35
			_wear(e, minf(GNAW_MOST, 1.3 * teeth) * 0.2)
	e.shaken = maxf(0.0, e.shaken - 0.2)
	if e.gnawed >= TOUGH * (1.0 + 0.12 * late()) * _area_health_mult():
		_wreck(e)
		return
	var gone: bool = far > 74.0 or far > 44.0 and not crowd.in_sight(e.at, 14.0) and (e.at - lead).normalized().dot(crowd.colony.heading) < -0.4
	e.lost = e.lost + 0.2 if gone else 0.0
	if e.members.is_empty() and e.band.waiting <= 0 and e.phase == ROLL:
		e.phase = SET
		e.stood = 0.0


func worn(e: Trebuchet) -> float:
	return clampf(e.gnawed / (TOUGH * (1.0 + 0.12 * late()) * _area_health_mult()), 0.0, 1.0)


func _area_health_mult() -> float:
	if crowd == null or crowd.scene == null:
		return 1.0
	var raw: Variant = crowd.scene.get("area_health_mult")
	return float(raw) if (raw is float or raw is int) and float(raw) > 0.0 else 1.0


## A weapon of the Colony swept past.
func struck(at: Vector3, radius: float, power: float) -> void:
	for e in engines:
		if e.phase == DOWN:
			continue
		var off := e.at - at
		if off.x * off.x + off.z * off.z < (radius + 2.2) * (radius + 2.2):
			_wear(e, clampf(power * 0.02, 0.2, 5.0))
			e.shaken = 0.35


## It comes down: the box drops, the arm breaks, the sling lashes round.
func _wreck(e: Trebuchet) -> void:
	if e.phase == DOWN:
		return
	e.phase = DOWN
	e.fell = 0.0
	e.steps = 0
	wrecked += 1
	_next = maxf(_next, clampf(30.0 - 2.6 * late(), 10.0, 30.0))
	if e.aim:
		_give_back(e.aim)
		e.aim = null
	for p: Person in e.members:
		if p.state == Person.POST:
			p.task = Person.RATS
			p.state = Person.CHARGE


func _come_down(e: Trebuchet, delta: float) -> void:
	e.fell += delta
	# A heard blow for each thing that lands: the box, the arm, the trestle.
	for blow: Array in [[0, 0.5, 2.6], [1, 1.05, 2.2], [2, 1.5, 3.4]]:
		if e.steps == blow[0] and e.fell >= blow[1]:
			e.steps += 1
			var at := _beside(e, [1.6, -3.0, 0.0][blow[0]], 0.0)
			_crush(at, blow[2], 10.0)
			Impact.boom(crowd.colony, at, float(blow[2]) * 0.6, float(blow[2]) + 1.0, 4.0, 0.0, 0)
			if figures:
				InkEffects.play(get_tree(), &"endless_collapse", at, Vector3.ZERO, blow[2])
				InkEffects.mark(get_tree(), &"crack", at, e.fell, blow[2] * 0.45, 5.0)
				if crowd.in_sight(at, 3.0):
					GameFeel.shake_camera(get_tree(), 0.18 + 0.1 * blow[0])
				if blow[0] == 2:
					crowd.effects.arms.figures.rubble(e.at, e.yaw, Vector2(3.4, 1.6))
					GameFeel.hitstop(get_tree(), 0.06, 0.15, 1)


# ------------------------------------------------------------------ the crew
func post(p: Person, _delta: float, slow: float) -> void:
	var e: Trebuchet = p.band.company
	if e.phase == DOWN:
		p.task = Person.RATS
		p.state = Person.CHARGE
		return
	var k := int(p.slot.x)
	var goal: Vector3
	if e.phase == ROLL:
		# Three push behind, the others haul at the sides.
		var back := Vector3(p.band.heading.x, 0, p.band.heading.z) * -3.4
		var across := Vector3(-p.band.heading.z, 0, p.band.heading.x)
		goal = e.at + back + across * (k - 1.0) * 1.2 if k < 3 else e.at + across * (2.5 if k % 2 else -2.5) + e.band.heading * (k - 4.5) * 1.3
	else:
		var place: Vector2 = [Vector2(-3.4, 2.2), Vector2(-2.2, 2.3), Vector2(-3.4, -2.2), Vector2(-2.2, -2.2), Vector2(0.9, 2.3), Vector2(2.0, 2.2), Vector2(3.4, 1.9)][k % CREW]
		goal = _beside(e, place.x, place.y)
	var nav: NavField = crowd.colony.nav
	if nav.is_blocked_xy(goal.x, goal.z):
		goal = goal.lerp(e.at, 0.45)
	var to := goal - p.position
	to.y = 0.0
	if to.length() < 0.5:
		p.velocity = Vector3.ZERO
		var face := e.at - p.position
		p.yaw = lerp_angle(p.yaw, atan2(face.x, face.z), 0.4)
		return
	p.velocity = crowd.minds.steer(p, goal, (4.2 if crowd.in_sight(p.position, 1.0) else 6.0) * slow)


## How one of them is drawn at work: hauling at the winch, or watching it go.
func at_work(p: Person, beat: int) -> int:
	var e: Trebuchet = p.band.company
	var k := int(p.slot.x)
	if e.phase == ROLL:
		return 12 + (beat / 4 + k) % 2 if e.moving else 20
	if e.thrown >= 0.0:
		return 20
	if e.wound < 1.0:
		return 12 + (beat / 3 + k % 2) % 4 if k < 4 else 20
	return 12 + (beat / 3) % 2 if k >= 4 and e.loaded < 1.0 else 20


# ------------------------------------------------------------------ what is seen
func draw() -> void:
	for stone in stones:
		# Bedded low in the middle of its pit; at the last it settles into it in three drawings
		# and is gone, and the pit with it. The pit turns only a little, so that its far wall,
		# where its light is, stays up the page.
		figures.place("crater", Transform3D(Basis(Vector3.UP, 0.3 * sin(float(stone.yaw) * 3.0)), stone.at))
		var keep := 1.0
		if stone.left < CRUMBLE:
			keep = 1.0 - (floorf((1.0 - stone.left / CRUMBLE) * 3.0) + 1.0) / 4.0
		var turn: Basis = stone.turn
		figures.place("boulder_bed", Transform3D(turn * Basis.from_scale(Vector3(1.0 + 0.25 * (1.0 - keep), keep, 1.0 + 0.25 * (1.0 - keep))), stone.at + Vector3.UP * 0.1 * keep))
	for e in engines:
		if crowd.in_sight(e.at, 9.0):
			_draw_engine(e)
	for f in _flights:
		_draw_flight(f)
	for s in _swarms:
		_draw_swarm(s)
	for i in range(_wrecks.size() - 1, -1, -1):
		var w := _wrecks[i]
		w.t += get_physics_process_delta_time()
		if w.t > w.keep:
			_wrecks.remove_at(i)
			continue
		var sink := minf(1.0, (float(w.keep) - float(w.t)) * 0.8)
		figures.place(w.key, Transform3D((w.turn as Basis) * Basis.from_scale(Vector3(1, sink, 1)), (w.at as Vector3) - Vector3(0, (1.0 - sink) * 0.8, 0)))


func _arm_angle(e: Trebuchet) -> float:
	if e.thrown >= 0.0:
		var k := int(e.thrown / FRAME)
		if k < ARC.size():
			return ARC[k][0]
		return lerpf(ARC[-1][0], REST, 0.5)
	# Hauled down a notch at a time, and it slips back a little after each.
	var notch := e.wound * 9.0
	var part := notch - floorf(notch)
	var held := floorf(notch) + (0.0 if part < 0.35 else 1.18 if part < 0.7 else 1.0)
	return lerpf(REST, COCKED, clampf(held / 9.0, 0.0, 1.0)) if e.wound < 1.0 else COCKED


func _draw_engine(e: Trebuchet) -> void:
	var turn := _stand(e).scaled(Vector3.ONE * SIZE)
	var at := e.at
	if e.shaken > 0.0:
		at += Vector3(0.06 if int(_clock * 12.0) % 2 else -0.06, 0, 0)
	if e.phase == ROLL and e.moving:
		at.y += 0.10 if int(_clock * 6.0) % 2 else 0.0
	if e.phase == DOWN:
		_draw_fall(e, turn)
		return
	var lean := worn(e) * 0.10
	var sill := Transform3D(turn * Basis(Vector3.BACK, -lean if int(_clock * 3.0) % 2 else -lean * 0.6), at)
	figures.place("frame", sill)
	_draw_wheels(e, sill)
	var drum := floorf(e.wound * 18.0) * 0.45 if e.phase == SET else 0.0
	figures.place("drum", sill * Transform3D(Basis(Vector3.BACK, drum), Vector3(-2.9, 1.5, 0)))
	var angle := _arm_angle(e) if e.phase == SET else 14.0
	var arm := Basis(Vector3.BACK, deg_to_rad(angle))
	var pivot := Vector3(0, Meshes.PIVOT, 0)
	figures.place("arm_long", sill * Transform3D(arm, pivot))
	figures.place("arm_short", sill * Transform3D(arm, pivot))
	var tip := pivot + arm * Vector3(-Meshes.LONG - 0.2, 0, 0)
	var heel := pivot + arm * Vector3(Meshes.SHORT, 0, 0)
	# The box hangs, and swings on after the throw.
	var sway := 0.0
	if e.thrown >= 0.0:
		sway = [0.0, 0.1, 0.35, 0.5, 0.2, -0.35, -0.5, -0.25, 0.15, 0.3, 0.1, -0.1, 0.0][mini(12, int(e.thrown / FRAME))]
	figures.place("weight", sill * Transform3D(Basis(Vector3.BACK, sway), heel))
	if e.phase == SET and e.wound > 0.0 and e.thrown < 0.0:
		for z: float in [-0.12, 0.12]:
			figures.bar("rope", sill * Vector3(-2.9, 1.8, z), sill * (pivot + arm * Vector3(-Meshes.LONG * 0.72, -0.2, z)), 1.2)
	_draw_sling(e, sill, tip, angle)


func _draw_wheels(e: Trebuchet, sill: Transform3D) -> void:
	var spin := Basis(Vector3.BACK, -floorf(e.turned * 5.0) / 5.0)
	for x: float in [-2.5, 2.2]:
		figures.place("wheel", sill * Transform3D(spin, Vector3(x, 0.78, 1.72)))
		figures.place("wheel", sill * Transform3D(spin, Vector3(x, 0.78, -1.72)))


func _draw_sling(e: Trebuchet, sill: Transform3D, tip: Vector3, _angle: float) -> void:
	var way := Vector3.DOWN
	var shot := ""
	if e.phase == SET and e.thrown >= 0.0:
		var k := mini(int(e.thrown / FRAME), ARC.size() - 1)
		way = Basis(Vector3.BACK, deg_to_rad(ARC[k][1])) * Vector3.RIGHT
		if e.thrown < FREE:
			shot = e.shot
	elif e.loaded > 0.0:
		way = Vector3(1, 0.04, 0)
		if e.loaded > 0.4:
			shot = e.shot
	elif e.wound >= 1.0:
		way = Vector3(1, 0.0, 0)
	else:
		way = Vector3(0.12 * (1.0 if int(_clock * 2.0) % 2 else -1.0), -1, 0).normalized()
	var pouch := tip + way * SLING
	pouch.y = maxf(pouch.y, 0.9)
	for z: float in [-0.22, 0.22]:
		figures.bar("rope", sill * tip, sill * (pouch + Vector3(0, 0, z)), 1.0)
	if shot != "":
		figures.place(shot, sill * Transform3D(Basis(Vector3.RIGHT, 0.5).scaled(Vector3.ONE * 1.05), pouch + Vector3(0, 0.45, 0)))


## Frame by frame: the box tears loose, the arm flies up and breaks in two, the
## sling lashes, the trestle folds flat and the wheels run off.
func _draw_fall(e: Trebuchet, turn: Basis) -> void:
	var f := floorf(e.fell * 12.0) / 12.0
	var fold: float = [0.0, 0.04, -0.03, 0.06, 0.10, 0.08, 0.14, 0.2, 0.26, 0.22, 0.3, 0.42, 0.58, 0.78, 1.0, 1.18, 1.32, 1.27, 1.32][mini(18, int(e.fell * 12.0))]
	var gone := clampf((e.fell - FALL + 0.35) / 0.35, 0.0, 1.0)
	var low := lerpf(1.0, 0.42, smoothstep(0.9, 1.5, f)) * (1.0 - 0.9 * gone)
	var sill := Transform3D(turn * Basis(Vector3.BACK, -fold * 0.55) * Basis.from_scale(Vector3(1.0 + 0.22 * minf(1.0, fold), low, 1.0)), e.at)
	if gone < 1.0:
		figures.place("frame", sill)
	var plain := Transform3D(turn, e.at)
	# The box.
	var drop := clampf(f / 0.5, 0.0, 1.0)
	var box := Vector3(1.6 + 0.5 * drop, lerpf(Meshes.PIVOT + 1.0, 2.2, drop * drop), 0.3 * drop)
	var tilt: float = -0.25 if f < 0.5 else [0.35, 0.2, 0.28][mini(2, int((f - 0.5) * 12.0))]
	figures.place("weight", plain * Transform3D(Basis(Vector3.BACK, tilt) * Basis.from_scale(Vector3.ONE * (1.0 - 0.8 * gone)), box))
	# The arm, whole at first and flung up by the box, then in two.
	var pivot := Vector3(0, Meshes.PIVOT * maxf(low, 0.5), 0)
	if f < 0.42:
		var up := lerpf(_arm_angle_at_rest(e), -112.0, smoothstep(0.1, 0.4, f))
		for key: String in ["arm_long", "arm_short"]:
			figures.place(key, plain * Transform3D(Basis(Vector3.BACK, deg_to_rad(up)), Vector3(0, Meshes.PIVOT, 0)))
		figures.bar("rope", plain * (Vector3(0, Meshes.PIVOT, 0) + Basis(Vector3.BACK, deg_to_rad(up)) * Vector3(-6.5, 0, 0)), plain * (Vector3(0, Meshes.PIVOT, 0) + Basis(Vector3.BACK, deg_to_rad(up)) * Vector3(-8.0, -2.0, 0)), 1.0)
		_draw_wheels(e, sill)
		return
	var u := clampf((f - 0.42) / 0.65, 0.0, 1.0)
	var flung := Vector3(lerpf(1.0, -4.0, u), lerpf(6.5, 0.6, u * u) + 2.4 * sin(u * PI), 1.2 * u)
	var spin := -112.0 + 330.0 * u if u < 1.0 else 206.0
	var keep := 1.0 - 0.9 * gone
	var long := Basis(Vector3.BACK, deg_to_rad(spin)).scaled(Vector3.ONE * keep)
	figures.place("arm_long", plain * Transform3D(long, flung + long * Vector3(3.2, 0, 0)))
	figures.place("arm_short", plain * Transform3D(Basis(Vector3.BACK, deg_to_rad(-60.0 - 55.0 * u)).scaled(Vector3.ONE * keep), pivot.lerp(Vector3(1.4, 0.7, -0.6), u)))
	# The sling, loose, in three lashes.
	var lash := f * 9.0
	var hook := flung + long * Vector3(-3.4, 0, 0)
	var last := hook
	for k in 4:
		var next := last + Vector3(cos(lash + k * 0.7), sin(lash * 1.3 + k * 0.9), 0.2) * 0.9 * keep
		figures.bar("rope", plain * last, plain * next, 1.0)
		last = next
	# The wheels run off down the street.
	for k in 4:
		var away := (1.0 if k % 2 else -1.0) * (1.6 + 3.8 * smoothstep(0.5, 2.0, f))
		var flat := smoothstep(1.5, 1.75, f)
		figures.place("wheel", plain * Transform3D(Basis(Vector3.BACK, -away * 1.2) .rotated(Vector3.RIGHT, 1.1 * flat).scaled(Vector3.ONE * (1.0 - 0.95 * gone)), Vector3(away, lerpf(0.8, 0.35, flat), 1.7 if k < 2 else -1.7)))


func _arm_angle_at_rest(e: Trebuchet) -> float:
	return lerpf(REST, COCKED, e.wound)


func _draw_flight(f: Dictionary) -> void:
	var u := clampf(floorf(float(f.t) * 24.0) / 24.0 / FLIGHT, 0.0, 1.0)
	var at: Vector3 = (f.from as Vector3).lerp(f.to, u)
	at.y = lerpf(f.from.y, 0.6, u) + 4.0 * 11.0 * u * (1.0 - u)
	var size := 1.7
	var spin := floorf(float(f.t) * 12.0) / 12.0 * float(f.spin)
	figures.place(f.shot, Transform3D(Basis.from_euler(Vector3(spin * 1.3, f.yaw, spin)).scaled(Vector3.ONE * size), at))
	var ground := Vector3(at.x, 0.09, at.z)
	figures.place("blot", Transform3D(Basis.from_scale(Vector3(0.9 + 1.2 * u, 1.0, 0.7 + 0.9 * u)), ground))
	if f.shot == "barrel":
		# Sparks behind it.
		for k in 3:
			var back := maxf(0.0, u - 0.035 * (k + 1))
			var p: Vector3 = (f.from as Vector3).lerp(f.to, back)
			p.y = lerpf(f.from.y, 0.6, back) + 44.0 * back * (1.0 - back)
			figures.bar("rope", p, p + Vector3(0.1, 0.5 - 0.1 * k, 0.1), 1.6 - 0.4 * k)


func _draw_swarm(s: Dictionary) -> void:
	var beat := int(float(s.t) * 12.0)
	var thin := clampf((SWARM - float(s.t)) * 1.2, 0.0, 1.0) * minf(1.0, float(s.t) * 4.0)
	for k in int(26 * thin):
		var a := k * 2.399963 + beat * (0.24 if k % 2 else -0.19)
		var r := (0.35 + 1.25 * sqrt(fmod(k * 0.618, 1.0))) * (1.0 + 0.25 * sin(beat * 0.9 + k))
		var at: Vector3 = (s.at as Vector3) + Vector3(cos(a) * r, 1.0 + 0.7 * sin(a * 1.7 + beat * 0.5), sin(a) * r * 0.9)
		figures.place("bee", Transform3D((Basis(Vector3.RIGHT, -0.5) * Basis(Vector3.UP, -a + (PI if k % 2 else 0.0))).scaled(Vector3.ONE * 1.35), at))
	figures.place("blot", Transform3D(Basis.from_scale(Vector3(1.1, 1, 0.8) * thin), (s.at as Vector3) + Vector3(0, 0.08, 0)))


## Engines the Lead Rat cannot see, for the edge of the picture.
func unseen() -> Array:
	var out := []
	for e in engines:
		if e.phase != DOWN and e.at.distance_to(crowd.lead.position) < RANGE + 10.0 and e.members.size() > 1:
			out.append([e.at + Vector3(0, 2.5, 0), "trebuchet", e.thrown >= 0.0 or e.aim != null])
	return out


func _wear(e: Trebuchet, amount: float) -> void:
	e.gnawed += amount
	var overlay := get_tree().get_first_node_in_group(&"infection_feedback") as WorldOverlay
	if overlay:
		overlay.add_impact(e.at + Vector3.UP * 8.4, amount, false)
