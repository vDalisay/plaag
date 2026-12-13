extends Node
## Plague Pits townsfolk mechanics (docs/plan/contrast-and-pressure.md, "The Plague Pits"):
##   - Corpse-bearers: carry the dead to the pits; when the swarm comes they drop
##     their corpse and flee, leaving real food (Corpse in group "corpses") that
##     the Colony Feeds on through the existing feeding code.
##   - Gravediggers: throw spadefuls of earth in a short arc that land on Follower
##     rats, burying/killing a few after marking the landing spot in enemy ink.
##     Per-Gravedigger cooldown, small concurrent throw cap, never hits the Lead Rat.
##   - Flagellants: processions whose whip lashes push nearby Follower rats back
##     away from the Flagellant, and whose frenzy spreads to nearby Flagellants
##     so they move and lash faster for a short while.
##   - The Pit Watch: torch-bearers who raise Hue and Cry and close a Cordon ring
##     of fire marked in enemy ink that burns rats touching the ring's line using
##     the game's existing fire code (WeaponComponent.FirePatch + fire damage/VFX).
## Owned by crowd.gd only when the Area's townsfolk set is "pits"; never
## instantiated in the Town or the Harbour.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")

## Gravediggers: thrown earth spadeful tuning.
const EARTH_COOLDOWN := 4.2        # seconds between throws per Gravedigger
const EARTH_MATTOCK_CD := 3.4      # seconds for seasoned mattock_men
const EARTH_FLIGHT := 0.95         # warning + arc duration so a moving swarm can step out
const EARTH_ARC_HEIGHT := 2.6      # metres at top of arc
const EARTH_RADIUS := 1.65         # landing circle radius (metres)
const EARTH_THROW_MIN := 2.0       # minimum distance to throw earth
const EARTH_THROW_RANGE := 8.5     # maximum distance to throw earth
const EARTH_MAX_KILLS := 4         # Followers buried/killed per spadeful (fair cap)
const EARTH_MATTOCK_KILLS := 5     # cap for mattock_men
const MAX_EARTH_THROWS := 3        # active earth throws in the street at once
const MIN_EARTH_GAP := 2.6         # minimum metres between active landing marks

## Flagellants: whip lash pushback & spreading frenzy tuning.
const LASH_RADIUS := 3.6           # metres around Flagellant pushed back
const LASH_PUSH := 3.2             # metres Follower rats are driven back
const LASH_COOLDOWN := 2.0         # seconds between lashes when calm
const LASH_FRENZY_CD := 1.15       # seconds between lashes when frenzied
const FRENZY_SPREAD_RADIUS := 7.5  # metres to rouse neighbouring Flagellants
const FRENZY_DURATION := 4.5       # seconds frenzy lasts
const FRENZY_SPEED_MULT := 1.45    # movement boost while frenzied

## Pit Watch: closing ring of fire tuning.
const FIRE_RING_HALF := 1.1        # half-width of the burning ring line (metres)
const FIRE_BURN_TICK := 0.20       # seconds between follower burns on the ring line
const FIRE_BURN_DELAY := 0.25      # seconds before Lead Rat burns (matches FirePatch)
const FIRE_RING_DAMAGE := 2.0      # burn damage on Followers touching the ring line
const FIRE_PATCH_RADIUS := 1.15    # radius of WeaponComponent.FirePatch nodes on the ring
const FIRE_PATCH_MAX := 10         # max concurrent FirePatch nodes on the closing ring

var crowd: Node
var scene: Node
var earth_flights: Array[Dictionary] = []
var last_dropped_corpse: Node3D

## Telemetry counters (read by checks and probe).
var corpses_dropped := 0
var earth_thrown := 0
var earth_landed := 0
var earth_kills := 0
var lashes_landed := 0
var rats_lashed := 0
var frenzy_spreads := 0
var fire_ring_burns := 0

var _carrying: Dictionary = {}          # int instance_id -> true while holding a corpse
var _resident_dropped: Dictionary = {}  # int instance_id -> true once resident dropped
var _earth_cd: Dictionary = {}          # int instance_id -> float
var _throw_pause: Dictionary = {}       # int instance_id -> float
var _free_earth_zones: Array[DangerZone] = []
var _lash_cd: Dictionary = {}           # int instance_id -> float
var _frenzy_left: Dictionary = {}       # int instance_id -> float
var _fire_patches: Dictionary = {}      # int cordon slot -> WeaponComponent.FirePatch
var _fire_tick_left := 0.0
var _fire_vfx_left := 0.0
var _lead_fire_time := 0.0
var _lead_fire_cd := 0.0
var _dice := RandomNumberGenerator.new()


func setup(owner_crowd: Node) -> void:
	crowd = owner_crowd
	scene = crowd.scene
	name = "PitsFolk"
	_dice.seed = hash([int(scene.world_seed), "pits_folk"])


func _exit_tree() -> void:
	clear_earth()
	clear_fire_ring()
	_carrying.clear()
	_resident_dropped.clear()
	_earth_cd.clear()
	_throw_pause.clear()
	_lash_cd.clear()
	_frenzy_left.clear()
	for z: DangerZone in _free_earth_zones:
		if is_instance_valid(z):
			z.retire()
	_free_earth_zones.clear()


func _process(_delta: float) -> void:
	if crowd == null or scene == null or DisplayServer.get_name() == "headless":
		return
	if scene.director == null or scene.director.has_ended():
		return
	var vfx: Node = InkEffects.get_vfx(get_tree())
	if vfx == null or vfx.areas == null:
		return
	var ink: Color = EnemyInk.mark_or(vfx.Areas.RED)
	for f: Dictionary in earth_flights:
		var to_pos: Vector3 = f["to"] as Vector3
		var rad: float = float(f["radius"])
		vfx.areas.hold(vfx.Areas.Kind.ENEMY_RIM, to_pos, rad, ink, -1.0)
	for p: Person in crowd.people:
		if is_flagellant(p) and is_frenzied(p) and crowd.in_sight(p.position, 2.0):
			vfx.areas.hold(vfx.Areas.Kind.ENEMY_RIM, p.position, 1.15, ink, -1.0)


# ------------------------------------------------------------------ role queries
static func is_corpse_bearer(p: Person) -> bool:
	if p == null or p.band == null:
		return false
	return str(p.band.kind) == "corpse_bearers"


static func is_gravedigger(p: Person) -> bool:
	if p == null or p.band == null:
		return false
	var st: String = str(p.band.style)
	var k: String = str(p.band.kind)
	return st == "gravediggers" or k in ["gravediggers", "mattock_men"]


static func is_flagellant(p: Person) -> bool:
	if p == null or p.band == null:
		return false
	return str(p.band.kind) == "flagellants"


static func is_watch(p: Person) -> bool:
	if p == null or p.band == null:
		return false
	var st: String = str(p.band.style)
	var k: String = str(p.band.kind)
	return st == "pit_watch" or k in ["pit_watch", "pyre_keepers", "pit_wardens"]


static func is_watch_kind(kind: String) -> bool:
	return kind in ["pit_watch", "pyre_keepers", "pit_wardens"]


func is_carrying_corpse(p: Person) -> bool:
	return p != null and _carrying.has(p.get_instance_id())


func is_frenzied(p: Person) -> bool:
	return p != null and _frenzy_left.has(p.get_instance_id())


func flagellant_speed_mult(p: Person) -> float:
	return FRENZY_SPEED_MULT if is_frenzied(p) else 1.0


func flagellant_lash_cd(p: Person) -> float:
	return LASH_FRENZY_CD if is_frenzied(p) else LASH_COOLDOWN


func band_has_frenzy(band: RefCounted) -> bool:
	if band == null or _frenzy_left.is_empty():
		return false
	for p: Person in crowd.people:
		if p.band == band and _frenzy_left.has(p.get_instance_id()):
			return true
	return false


func fire_ring_active() -> bool:
	if crowd == null or crowd.pressure == null or not bool(crowd.pressure.cordon_active()):
		return false
	var cordon: RefCounted = crowd.pressure.active_cordon
	return cordon != null and bool(cordon.active) and is_watch_kind(str(cordon.kind))


func on_recruit(p: Person) -> void:
	var pid: int = p.get_instance_id()
	if is_corpse_bearer(p):
		_carrying[pid] = true
	elif is_gravedigger(p):
		_earth_cd[pid] = _dice.randf_range(0.5, 1.4)
	elif is_flagellant(p):
		_lash_cd[pid] = _dice.randf_range(0.15, 0.6)


func on_remove(p: Person) -> void:
	if p == null:
		return
	var pid: int = p.get_instance_id()
	_carrying.erase(pid)
	_earth_cd.erase(pid)
	_throw_pause.erase(pid)
	_lash_cd.erase(pid)
	_frenzy_left.erase(pid)


# ------------------------------------------------------------------ main tick
func step(delta: float) -> void:
	_tick_cooldowns(_earth_cd, delta)
	_tick_cooldowns(_throw_pause, delta)
	_tick_cooldowns(_lash_cd, delta)
	_tick_cooldowns(_frenzy_left, delta)
	_step_earth(delta)
	_step_fire_ring(delta)


func _tick_cooldowns(table: Dictionary, delta: float) -> void:
	if table.is_empty():
		return
	for key: Variant in table.keys():
		var left: float = float(table[key]) - delta
		if left <= 0.0:
			table.erase(key)
		else:
			table[key] = left


# ------------------------------------------------------------------ Corpse-bearers
## Called when a Crowd Corpse-bearer breaks and flees (crowd_minds.gd).
## Drops their carried corpse into the existing crowd._meals / "corpses" pool.
func try_drop_corpse(p: Person) -> Node3D:
	if p == null or p.held or p.infection.is_dead():
		return null
	var pid: int = p.get_instance_id()
	if not _carrying.has(pid):
		return null
	_carrying.erase(pid)
	var flat: Vector2 = crowd.colony.nav.resolve_xy(Vector2(p.position.x, p.position.z))
	var at := Vector3(flat.x, 0.0, flat.y)
	var corpse: Node3D = crowd.drop_corpse(at, p.role, p.yaw, p.size, p.seed_value)
	corpses_dropped += 1
	last_dropped_corpse = corpse
	return corpse


## Called when a resident Corpse-bearer flees (townsperson.gd).
func try_drop_corpse_resident(person: Node3D) -> Node3D:
	if person == null or not is_instance_valid(person):
		return null
	var pid: int = person.get_instance_id()
	if _resident_dropped.has(pid):
		return null
	_resident_dropped[pid] = true
	var pos: Vector3 = person.global_position
	var flat: Vector2 = crowd.colony.nav.resolve_xy(Vector2(pos.x, pos.z))
	var at := Vector3(flat.x, 0.0, flat.y)
	var role_name: String = str(person.get("role")) if str(person.get("role")) != "" else "baker"
	var corpse: Node3D = crowd.drop_corpse(at, role_name, person.rotation.y, 1.0, float(pid % 97) * 0.1)
	corpses_dropped += 1
	last_dropped_corpse = corpse
	return corpse


# ------------------------------------------------------------------ Gravediggers
## Gravedigger AI inside crowd_minds._charge(): throws earth spadefuls at
## Follower clusters (marked in enemy ink first; never hits Lead Rat) and fights
## with spades/mattocks up close.
func steer_gravedigger(p: Person, _to_lead: Vector3, gap: float, pace: float) -> bool:
	var pid: int = p.get_instance_id()
	if _throw_pause.has(pid):
		p.velocity = Vector3.ZERO
		return true
	var rats: Dictionary = crowd.colony.query_crowd(p.position, 5.0)
	var nearest: Vector3 = rats["nearest"] as Vector3 if int(rats["count"]) > 0 else Vector3.INF
	# Close-in swing at rats round their boots.
	if nearest.is_finite() and p.cooldown <= 0.0 and nearest.distance_squared_to(p.position) < 1.7 and gap > 1.2:
		if crowd.begin_swing(p, nearest):
			return true
	# Throw a spadeful of earth at nearby Followers (marked before landing, never hits Lead Rat).
	if p.cooldown <= 0.0 and _try_throw_earth(p):
		return true
	if p.task == Person.LEAD:
		var angle: float = float(p.order) * 2.399963
		var ring: float = 1.5 + float(p.order % 4) * 0.7
		p.velocity = crowd.minds._approach(p, crowd.lead.position + Vector3(cos(angle), 0.0, sin(angle)) * ring, gap, pace * 1.05)
		if gap < 3.4 and p.cooldown <= 0.0:
			crowd.begin_strike(p)
	else:
		if nearest.is_finite() and gap > 2.0:
			p.velocity = crowd.minds.steer(p, nearest, pace) if nearest.distance_squared_to(p.position) > 1.7 else Vector3.ZERO
		else:
			p.velocity = crowd.minds._approach(p, crowd.lead.position, gap, pace)
		if gap < 2.6 and p.cooldown <= 0.0:
			crowd.begin_strike(p)
	return true


func _try_throw_earth(p: Person) -> bool:
	if not p.may_fight:
		return false
	var pid: int = p.get_instance_id()
	if _earth_cd.has(pid) or earth_flights.size() >= MAX_EARTH_THROWS:
		return false
	var sim: ColonySim = crowd.colony.sim
	if sim == null or sim.rat_count() <= 0:
		return false
	# Query Followers only (never aims at the Lead Rat).
	var fol: Dictionary = sim.query_crowd(p.position, EARTH_THROW_RANGE)
	if int(fol["count"]) <= 0:
		return false
	var cand: Vector3 = fol["nearest"] as Vector3
	var dist: float = Vector2(cand.x - p.position.x, cand.z - p.position.z).length()
	if dist < EARTH_THROW_MIN:
		cand = fol["centre"] as Vector3
		dist = Vector2(cand.x - p.position.x, cand.z - p.position.z).length()
	if dist < EARTH_THROW_MIN or dist > EARTH_THROW_RANGE:
		return false
	var nav: NavField = crowd.colony.nav
	var flat: Vector2 = nav.resolve_xy(Vector2(cand.x, cand.z))
	if not nav.bounds.grow(-1.0).has_point(flat) or nav.is_blocked_xy(flat.x, flat.y):
		return false
	var target := Vector3(flat.x, 0.0, flat.y)
	if _too_close_to_earth(target):
		return false
	var is_mattock: bool = p.band != null and str(p.band.kind) == "mattock_men"
	var max_kills: int = EARTH_MATTOCK_KILLS if is_mattock else EARTH_MAX_KILLS
	var zone: DangerZone = _take_earth_zone()
	zone.set_circle(target, EARTH_RADIUS, EARTH_FLIGHT)
	zone.position = target
	zone.activate()
	var launch := Vector3(p.position.x, 1.2, p.position.z)
	earth_flights.append({
		"thrower": p, "band": p.band,
		"from": launch,
		"to": target,
		"pos": launch,
		"t": 0.0,
		"dur": EARTH_FLIGHT,
		"arc_h": EARTH_ARC_HEIGHT,
		"radius": EARTH_RADIUS,
		"max_kills": max_kills,
		"zone": zone,
		"fx_left": 0.0,
	})
	_earth_cd[pid] = EARTH_MATTOCK_CD if is_mattock else EARTH_COOLDOWN
	_throw_pause[pid] = 0.35
	earth_thrown += 1
	p.cooldown = 1.0
	p.velocity = Vector3.ZERO
	var dir := target - p.position
	dir.y = 0.0
	if dir.length_squared() > 0.001:
		p.yaw = atan2(dir.x, dir.z)
	if DisplayServer.get_name() != "headless":
		InkEffects.play(get_tree(), &"topple", p.position, Vector3.ZERO, 0.75)
	return true


func _too_close_to_earth(at: Vector3) -> bool:
	var min2: float = MIN_EARTH_GAP * MIN_EARTH_GAP
	for f: Dictionary in earth_flights:
		if (f["to"] as Vector3).distance_squared_to(at) < min2:
			return true
	return false


func _take_earth_zone() -> DangerZone:
	while not _free_earth_zones.is_empty():
		var z: DangerZone = _free_earth_zones.pop_back()
		if is_instance_valid(z):
			return z
	var zone := DangerZone.new()
	zone.name = "EarthMark"
	add_child(zone)
	return zone


func _give_back_earth_zone(zone: DangerZone) -> void:
	if zone == null or not is_instance_valid(zone):
		return
	if zone.is_in_group(DangerZone.GROUP):
		zone.remove_from_group(DangerZone.GROUP)
	_free_earth_zones.append(zone)


func _step_earth(delta: float) -> void:
	if earth_flights.is_empty():
		return
	for i in range(earth_flights.size() - 1, -1, -1):
		var f: Dictionary = earth_flights[i]
		var t: float = float(f["t"]) + delta
		f["t"] = t
		var dur: float = float(f["dur"])
		var u: float = clampf(t / maxf(0.05, dur), 0.0, 1.0)
		var from_p: Vector3 = f["from"] as Vector3
		var to_p: Vector3 = f["to"] as Vector3
		var pos: Vector3 = from_p.lerp(to_p, u)
		pos.y = lerpf(from_p.y, 0.1, u) + 4.0 * float(f["arc_h"]) * u * (1.0 - u)
		f["pos"] = pos
		var zone: DangerZone = f["zone"] as DangerZone
		if zone != null and is_instance_valid(zone):
			zone.danger_time_left = maxf(0.0, dur - t)
		var fx_left: float = float(f["fx_left"]) - delta
		if fx_left <= 0.0:
			fx_left = 0.10
			if DisplayServer.get_name() != "headless":
				var dir: Vector3 = (to_p - from_p).normalized()
				InkEffects.play(get_tree(), &"nibble", pos, dir, 0.85)
		f["fx_left"] = fx_left
		if t >= dur:
			earth_flights.remove_at(i)
			_give_back_earth_zone(zone)
			if is_instance_valid(f.thrower) and f.thrower.may_fight and f.thrower.band == f.band:
				_land_earth(to_p, float(f["radius"]), int(f["max_kills"]))


## Lands a spadeful of earth: buries/kills up to `max_kills` exposed Followers
## inside `radius` and shoves nearby Followers slightly. Never touches Lead Rat.
func _land_earth(at: Vector3, radius: float, max_kills: int) -> void:
	earth_landed += 1
	var sim: ColonySim = crowd.colony.sim
	var killed := 0
	if sim != null and sim.rat_count() > 0:
		var r2: float = radius * radius
		var caught: Array = []
		for rid: int in sim.rat_ids():
			if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
				continue
			var rp: Vector3 = sim.rat_position(rid)
			var dx: float = rp.x - at.x
			var dz: float = rp.z - at.z
			var d2: float = dx * dx + dz * dz
			if d2 <= r2:
				caught.append([d2, rid])
		if not caught.is_empty():
			caught.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
			var take: int = mini(max_kills, caught.size())
			for idx in take:
				var rid: int = int(caught[idx][1])
				if sim.has_rat(rid):
					sim.kill_rat(rid)
					killed += 1
			if killed > 0:
				crowd.colony.settle()
		sim.knockback_circle(at, radius * 1.4, 2.0, false, 0.0)
	earth_kills += killed
	if DisplayServer.get_name() != "headless":
		InkEffects.play(get_tree(), &"stomp", at, Vector3.ZERO, radius)
		InkEffects.mark(get_tree(), &"blot", at, _dice.randf() * TAU, radius * 0.72, 10.0)


func clear_earth() -> void:
	for f: Dictionary in earth_flights:
		var zone: DangerZone = f.get("zone") as DangerZone
		_give_back_earth_zone(zone)
	earth_flights.clear()


# ------------------------------------------------------------------ Flagellants
## Pits Flagellant whip lash (crowd_minds._march): pushes Follower rats within
## LASH_RADIUS back away from the Flagellant, and spreads frenzy to nearby
## Flagellants so they move and lash faster for FRENZY_DURATION seconds.
func try_flagellant_lash(p: Person) -> bool:
	if p == null or not p.may_fight or p.held or p.blind_left > 0.0 or p.infection.is_dead():
		return false
	var pid: int = p.get_instance_id()
	if _lash_cd.has(pid):
		return false
	var sim: ColonySim = crowd.colony.sim
	if sim == null or sim.rat_count() <= 0:
		return false
	var fol: Dictionary = sim.query_crowd(p.position, LASH_RADIUS)
	if int(fol["count"]) <= 0:
		return false
	var pushed: int = sim.knockback_circle(p.position, LASH_RADIUS, LASH_PUSH, false, 0.0)
	if pushed <= 0:
		return false
	_lash_cd[pid] = flagellant_lash_cd(p)
	lashes_landed += 1
	rats_lashed += pushed
	var near_rat: Vector3 = fol["nearest"] as Vector3
	var lash_dir := near_rat - p.position
	lash_dir.y = 0.0
	lash_dir = lash_dir.normalized() if lash_dir.length_squared() > 0.001 else Vector3(sin(p.yaw), 0.0, cos(p.yaw))
	p.yaw = atan2(lash_dir.x, lash_dir.z)
	if DisplayServer.get_name() != "headless":
		InkEffects.play(get_tree(), &"broom", p.position, lash_dir, LASH_RADIUS * 0.85, 140.0)
		var vfx: Node = InkEffects.get_vfx(get_tree())
		if vfx != null and vfx.areas != null:
			vfx.areas.add(InkEffects.Areas.Kind.SWIPE, p.position, LASH_RADIUS, 0.30, EnemyInk.mark_or(InkEffects.Areas.RED), lash_dir, deg_to_rad(120.0))
	# Frenzy spreads: rouse Flagellants near this one so they move and lash faster.
	_frenzy_left[pid] = maxf(float(_frenzy_left.get(pid, 0.0)), FRENZY_DURATION)
	var spread_r2: float = FRENZY_SPREAD_RADIUS * FRENZY_SPREAD_RADIUS
	for other: Person in crowd.people:
		if other == p or other == null or other.state == Person.AWAY or not is_flagellant(other):
			continue
		if other.infection.is_dead():
			continue
		if other.position.distance_squared_to(p.position) <= spread_r2:
			var oid: int = other.get_instance_id()
			var was_frenzied: bool = _frenzy_left.has(oid)
			_frenzy_left[oid] = FRENZY_DURATION
			if _lash_cd.has(oid):
				_lash_cd[oid] = minf(float(_lash_cd[oid]), LASH_FRENZY_CD * 0.6)
			other.warned = maxf(other.warned, 0.45)
			if not was_frenzied:
				frenzy_spreads += 1
	return true


# ------------------------------------------------------------------ Pit Watch fire ring
## Called by pressure.gd when a Cordon starts in the Pits.
## Places WeaponComponent.FirePatch nodes around living slots of the closing ring.
func on_cordon_started(cordon: RefCounted) -> void:
	clear_fire_ring()
	if cordon == null or not bool(cordon.active) or not is_watch_kind(str(cordon.kind)):
		return
	var slots: int = int(cordon.slot_count)
	if slots <= 0:
		return
	WeaponComponent.warm_fire_patch(FIRE_PATCH_RADIUS)
	var stride: int = maxi(1, ceili(float(slots) / float(FIRE_PATCH_MAX)))
	var center: Vector3 = cordon.center as Vector3
	var radius: float = float(cordon.radius)
	for k in range(0, slots, stride):
		if _fire_patches.size() >= FIRE_PATCH_MAX:
			break
		if not bool(cordon.valid_slot[k]) or bool(cordon.killed[k]):
			continue
		var angle: float = TAU * float(k) / float(slots)
		var at := center + Vector3(cos(angle), 0.0, sin(angle)) * radius
		var patch := WeaponComponent.FirePatch.new()
		patch.name = "PitFireRing_%d" % k
		patch.setup(null, FIRE_PATCH_RADIUS, 60.0, FIRE_BURN_DELAY, 2.5)
		patch.position = at
		scene.add_child(patch)
		_fire_patches[k] = patch


func clear_fire_ring() -> void:
	for k: Variant in _fire_patches.keys():
		var patch: WeaponComponent.FirePatch = _fire_patches[k] as WeaponComponent.FirePatch
		if patch != null and is_instance_valid(patch):
			patch.retire()
	_fire_patches.clear()
	_lead_fire_time = 0.0


func _ring_slot_alive(cordon: RefCounted, pos: Vector3) -> bool:
	var slots: int = int(cordon.slot_count)
	if slots <= 0:
		return false
	var center: Vector3 = cordon.center as Vector3
	var ang: float = fposmod(atan2(pos.z - center.z, pos.x - center.x), TAU)
	var idx: int = roundi(ang / TAU * float(slots)) % slots
	return not bool(cordon.killed[idx])


func _step_fire_ring(delta: float) -> void:
	var cordon: RefCounted = crowd.pressure.active_cordon if crowd.pressure != null else null
	if cordon == null or not bool(cordon.active) or not is_watch_kind(str(cordon.kind)):
		if not _fire_patches.is_empty():
			clear_fire_ring()
		return
	var center: Vector3 = cordon.center as Vector3
	var radius: float = float(cordon.radius)
	var slots: int = int(cordon.slot_count)
	# Move living FirePatches inward with the closing ring; retire any whose Watchman fell.
	for k_v: Variant in _fire_patches.keys():
		var k: int = int(k_v)
		var patch: WeaponComponent.FirePatch = _fire_patches[k] as WeaponComponent.FirePatch
		if patch == null or not is_instance_valid(patch):
			_fire_patches.erase(k)
			continue
		if k >= slots or bool(cordon.killed[k]) or not bool(cordon.valid_slot[k]):
			patch.retire()
			_fire_patches.erase(k)
			continue
		var angle: float = TAU * float(k) / float(maxi(1, slots))
		patch.global_position = center + Vector3(cos(angle), 0.0, sin(angle)) * radius
	# Burn Follower rats touching any living arc of the closing ring line.
	_fire_tick_left -= delta
	if _fire_tick_left <= 0.0:
		_fire_tick_left = FIRE_BURN_TICK
		var sim: ColonySim = crowd.colony.sim
		if sim != null and sim.rat_count() > 0:
			var burned := false
			var fx_count := 0
			for rid: int in sim.rat_ids():
				if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
					continue
				var rp: Vector3 = sim.rat_position(rid)
				var d: float = Vector2(rp.x - center.x, rp.z - center.z).length()
				if absf(d - radius) <= FIRE_RING_HALF and _ring_slot_alive(cordon, rp):
					sim.damage_rat(rid, FIRE_RING_DAMAGE)
					burned = true
					fire_ring_burns += 1
					if fx_count < 4 and DisplayServer.get_name() != "headless":
						fx_count += 1
						InkEffects.play(get_tree(), &"flame", rp, Vector3.ZERO, 0.9)
			if burned:
				crowd.colony.settle()
	# Burn the Lead Rat if it lingers on a living arc of the closing ring line.
	_lead_fire_cd = maxf(0.0, _lead_fire_cd - delta)
	if not crowd.lead.is_dead and not crowd.lead.is_hidden:
		var lp: Vector3 = crowd.lead.position
		var ld: float = Vector2(lp.x - center.x, lp.z - center.z).length()
		if absf(ld - radius) <= FIRE_RING_HALF and _ring_slot_alive(cordon, lp):
			_lead_fire_time += delta
			if _lead_fire_time >= FIRE_BURN_DELAY and _lead_fire_cd <= 0.0:
				_lead_fire_cd = 0.5
				fire_ring_burns += 1
				var out := Vector3(lp.x - center.x, 0.0, lp.z - center.z)
				var dir: Vector3 = out.normalized() if out.length_squared() > 0.001 else Vector3.RIGHT
				crowd.lead.hit(2.0, center + dir * radius, "fire")
				if DisplayServer.get_name() != "headless":
					InkEffects.play(get_tree(), &"flame", lp, Vector3.ZERO, 1.1)
		else:
			_lead_fire_time = 0.0
	# Flame tongues along the ring circumference so the closing line reads as fire.
	if DisplayServer.get_name() != "headless":
		_fire_vfx_left -= delta
		if _fire_vfx_left <= 0.0 and slots > 0:
			_fire_vfx_left = 0.12
			for _i in 3:
				var k: int = _dice.randi() % slots
				if bool(cordon.killed[k]) or not bool(cordon.valid_slot[k]):
					continue
				var ang: float = TAU * (float(k) + _dice.randf_range(-0.35, 0.35)) / float(slots)
				var at := center + Vector3(cos(ang), 0.0, sin(ang)) * radius
				if crowd.in_sight(at, 2.0):
					InkEffects.play(get_tree(), &"flame", at, Vector3.ZERO, 0.85)


func summary() -> Dictionary:
	return {
		"corpses_dropped": corpses_dropped,
		"earth_thrown": earth_thrown,
		"earth_landed": earth_landed,
		"earth_kills": earth_kills,
		"lashes_landed": lashes_landed,
		"rats_lashed": rats_lashed,
		"frenzy_spreads": frenzy_spreads,
		"fire_ring_burns": fire_ring_burns,
	}
