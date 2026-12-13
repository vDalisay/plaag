extends Node
## Countryside townsfolk mechanics (docs/plan/contrast-and-pressure.md, "The Countryside"):
##   - Peasants: the common kind, with pitchforks and flails. They run in a crowd
##     and stand when many: a Band of Peasants that is still large turns and fights
##     the swarm, and once its numbers fall below PEASANT_STAND_THRESHOLD it breaks
##     and flees. They are the Countryside's everyday Crowd and its food; Peasants
##     in numbers also raise the Countryside's Hue and Cry and close its Cordon.
##   - Reapers: the tough kind. Their scythes sweep wide arcs marked on the ground
##     in the enemy ink first so a moving swarm can step out; a sweep cuts Follower
##     rats inside the arc and may wound the Lead Rat, on a per-Reaper cooldown.
##   - Shepherds and their dogs: each Shepherd walks with one or two dogs (reusing
##     the existing hound figure). Dogs harry the swarm's edge, running at outermost
##     Followers to kill or scatter a few before returning to their Shepherd. Kill
##     the Shepherd and his dogs run off.
##   - Pilgrims: on the road to the Abbey; they flee and are food (Countryside-only
##     branch in crowd_minds.gd, leaving the town's Pilgrims unchanged).
## Owned by crowd.gd only when the Area's townsfolk set is "countryside"; never
## instantiated in the Town, the Harbour or the Plague Pits.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const CrowdInfection := preload("res://scripts/modes/endless/crowd_infection.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")

## Peasants: morale stand-vs-flee tuning.
const PEASANT_STAND_THRESHOLD := 8   # everyday Peasant Band stands at >= 8, breaks & flees below
const PEASANT_LEVY_BREAK := 4        # hostile levy Band breaks if thinned below 4 outside a Cordon
const PEASANT_ALARM := 11.0          # distance at which a milling Peasant Band reacts to the Colony

## Reapers: wide scythe arc sweep tuning.
const SCYTHE_RADIUS := 4.4           # wide arc reach (metres) for Reapers
const SCYTHE_HARVEST_RADIUS := 5.0   # wider reach for Harvest Reapers
const SCYTHE_HALF := PI / 3.0        # 60 deg half-angle -> 120 deg wide sweep
const SCYTHE_FEET := 0.45            # close-feet radius matching DangerZone.arc_contains
const SCYTHE_WINDUP := 0.85          # seconds the enemy-ink arc stands before the cut
const SCYTHE_HARVEST_WINDUP := 0.72  # windup for Harvest Reapers
const SCYTHE_COOLDOWN := 3.2         # per-Reaper cooldown after a sweep lands
const SCYTHE_HARVEST_COOLDOWN := 2.5 # cooldown for Harvest Reapers
const SCYTHE_MAX_KILLS := 8          # Followers cut per sweep (fair cap)
const SCYTHE_HARVEST_MAX_KILLS := 11 # cap for Harvest Reapers
const SCYTHE_LEAD_DAMAGE := 2.0      # Lead Rat wound inside the arc (matches a guard's blow)
const MAX_SCYTHE_SWEEPS := 4         # concurrent Reaper sweeps active at once

## Shepherds' dogs: harrying the swarm's edge & fleeing on master's death.
const DOG_SIZE := 0.95
const MAX_SHEPHERD_DOGS := 18
const DOG_HEEL_SPEED := 5.2
const DOG_HARRY_SPEED := 8.6
const DOG_RETURN_SPEED := 7.8
const DOG_FLEE_SPEED := 9.2
const DOG_DETECT_RANGE := 16.0
const DOG_LEASH_RANGE := 18.0
const DOG_SNAP_REACH := 1.35
const DOG_MAX_KILLS := 2
const DOG_SCATTER_RADIUS := 2.6
const DOG_SCATTER_PUSH := 3.2
const DOG_HARRY_CD := 3.2
const DOG_GAIN := 1.35


class Dog extends Node3D:
	enum State { HEEL, HARRY, RETURN, FLEE, DEAD }

	var infection := CrowdInfection.new()
	var master: Person
	var state: int = State.HEEL
	var flank := 1.0
	var yaw := 0.0
	var velocity := Vector3.ZERO
	var harry_cd := 0.6
	var harry_time := 0.0
	var target_rat_id := -1
	var target_pos := Vector3.ZERO
	var lunge_pose_left := 0.0
	var flee_time := 0.0
	var dead_time := 0.0
	var gait := 0.0
	var block: MeshInstance3D
	var tick := -1
	var white := false

	func _init() -> void:
		infection.name = "Infection"
		add_child(infection)


var crowd: Node
var scene: Node
var active_sweeps: Array[Dictionary] = []
var dogs: Array[Dog] = []

## Telemetry counters (read by checks, film and probe).
var peasant_rallies := 0
var peasant_breaks := 0
var sweeps_started := 0
var sweeps_landed := 0
var sweep_kills := 0
var sweep_lead_hits := 0
var dogs_spawned := 0
var dogs_harried := 0
var dog_kills := 0
var dog_scatters := 0
var dogs_returned := 0
var dogs_fled := 0

var _rallied_bands: Dictionary = {}         # Band -> true
var _scythe_cd: Dictionary = {}             # int pid -> float
var _sweeping: Dictionary = {}              # int pid -> true
var _free_sweep_zones: Array[DangerZone] = []
var _dice := RandomNumberGenerator.new()


func setup(owner_crowd: Node) -> void:
	crowd = owner_crowd
	scene = crowd.scene
	name = "FieldFolk"
	_dice.seed = hash([int(scene.world_seed), "field_folk"])


func _exit_tree() -> void:
	clear_sweeps()
	clear_dogs()
	_rallied_bands.clear()
	_scythe_cd.clear()
	_sweeping.clear()
	for z: DangerZone in _free_sweep_zones:
		if is_instance_valid(z):
			z.retire()
	_free_sweep_zones.clear()


# ------------------------------------------------------------------ role queries
static func is_peasant_kind(kind: String) -> bool:
	return kind in ["peasants", "pitchfork_levy", "flail_men", "shire_muster"]


static func is_levy_kind(kind: String) -> bool:
	return kind in ["pitchfork_levy", "flail_men", "shire_muster"]


static func is_reaper_kind(kind: String) -> bool:
	return kind in ["reapers", "harvest_reapers"]


static func is_peasant(p: Person) -> bool:
	if p == null or p.band == null:
		return false
	return is_peasant_kind(str(p.band.kind))


static func is_levy(p: Person) -> bool:
	if p == null or p.band == null:
		return false
	return is_levy_kind(str(p.band.kind))


static func is_reaper(p: Person) -> bool:
	if p == null or p.band == null:
		return false
	return str(p.band.style) == "reapers" or is_reaper_kind(str(p.band.kind))


static func is_shepherd(p: Person) -> bool:
	if p == null or p.band == null:
		return false
	return str(p.band.style) == "shepherds" or str(p.band.kind) == "shepherds"


static func is_pilgrim(p: Person) -> bool:
	if p == null or p.band == null:
		return false
	return str(p.band.kind) == "pilgrims"


func peasant_stands(band: RefCounted) -> bool:
	if band == null:
		return false
	if bool(band.cordon_active):
		return true
	var k: String = str(band.kind)
	var count: int = int(band.living) + int(band.waiting)
	if k == "peasants":
		return count >= PEASANT_STAND_THRESHOLD
	if is_levy_kind(k):
		return count >= PEASANT_LEVY_BREAK
	return false


func dogs_of(shepherd: Person) -> Array[Dog]:
	var out: Array[Dog] = []
	for d: Dog in dogs:
		if d != null and is_instance_valid(d) and d.master == shepherd and d.state != Dog.State.DEAD:
			out.append(d)
	return out


func on_recruit(p: Person) -> void:
	if p == null:
		return
	var pid: int = p.get_instance_id()
	if is_reaper(p):
		_scythe_cd[pid] = _dice.randf_range(0.35, 1.0)
	elif is_shepherd(p):
		var want_dogs: int = 1 if (_dice.randi() & 1) == 0 else 2
		for k in want_dogs:
			if dogs.size() >= MAX_SHEPHERD_DOGS:
				break
			_spawn_dog(p, -1.0 if k == 0 else 1.0)


func on_remove(p: Person) -> void:
	if p == null:
		return
	var pid: int = p.get_instance_id()
	_scythe_cd.erase(pid)
	if _sweeping.has(pid):
		_cancel_sweeps_of(pid)
	if is_shepherd(p):
		_flee_dogs_of(p)


# ------------------------------------------------------------------ main tick
func step(delta: float) -> void:
	_tick_cooldowns(_scythe_cd, delta)
	_step_peasant_morale()
	_step_sweeps(delta)
	_step_dogs(delta)


func _tick_cooldowns(table: Dictionary, delta: float) -> void:
	if table.is_empty():
		return
	for key: Variant in table.keys():
		var left: float = float(table[key]) - delta
		if left <= 0.0:
			table.erase(key)
		else:
			table[key] = left


# ------------------------------------------------------------------ Peasants
## Called from crowd_minds._mill() for Countryside Peasants.
## Large Bands turn and fight; small Bands break and flee.
func steer_milling_peasant(p: Person, gap: float) -> bool:
	if p == null or p.band == null:
		return false
	if gap >= PEASANT_ALARM and p.infection.value <= 0.0 and not bool(p.band.roused):
		return false
	if p.may_fight and peasant_stands(p.band):
		rally_peasant_band(p.band)
		return true
	break_peasant(p)
	return true


func rally_peasant_band(band: RefCounted) -> void:
	if band == null:
		return
	band.roused = true
	if not _rallied_bands.has(band):
		_rallied_bands[band] = true
		peasant_rallies += 1
	for m: Person in crowd.people:
		if not m.may_fight or m.band != band or m.state == Person.AWAY or m.held or m.infection.is_dead():
			continue
		m.task = Person.LEAD if (m.order % 6 == 0) else Person.RATS
		if m.prop == "":
			m.prop = "fork"
		if m.state in [Person.MILL, Person.ALARM, Person.PANIC, Person.MARCH]:
			m.state = Person.CHARGE
			m.wait = 0.0
			m.warned = maxf(m.warned, 0.55)


func break_peasant(p: Person) -> void:
	if p == null or p.state == Person.AWAY or p.held or p.infection.is_dead():
		return
	p.task = Person.NOTHING
	p.wait = 0.0
	if p.state not in [Person.PANIC, Person.SHELTER, Person.STEP]:
		crowd.minds.scare(p)


func _step_peasant_morale() -> void:
	for band: RefCounted in crowd.bands:
		if band == null or not is_peasant_kind(str(band.kind)):
			continue
		if bool(band.cordon_active):
			continue
		if bool(band.roused) and not peasant_stands(band):
			band.roused = false
			peasant_breaks += 1
			for p: Person in crowd.people:
				if p.band == band and p.state != Person.AWAY and not p.held and not p.infection.is_dead():
					break_peasant(p)
	if not _rallied_bands.is_empty():
		for b: Variant in _rallied_bands.keys():
			if not crowd.bands.has(b):
				_rallied_bands.erase(b)


# ------------------------------------------------------------------ Reapers
## Reaper AI inside crowd_minds._charge(): closes in and sweeps a wide scythe arc
## marked in enemy ink first, cutting Followers inside the arc and able to wound
## the Lead Rat, on a per-Reaper cooldown.
func steer_reaper(p: Person, _to_lead: Vector3, gap: float, pace: float) -> bool:
	var pid: int = p.get_instance_id()
	if _sweeping.has(pid):
		p.velocity = Vector3.ZERO
		p.touch_left = maxf(p.touch_left, 0.25)
		return true
	var is_harvest: bool = p.band != null and str(p.band.kind) == "harvest_reapers"
	var radius: float = SCYTHE_HARVEST_RADIUS if is_harvest else SCYTHE_RADIUS
	if not _scythe_cd.has(pid) and active_sweeps.size() < MAX_SCYTHE_SWEEPS and p.blind_left <= 0.0:
		var aim_pos: Vector3 = _pick_scythe_target(p, gap, radius)
		if aim_pos.is_finite():
			_begin_scythe_sweep(p, aim_pos, is_harvest)
			return true
	var rats: Dictionary = crowd.colony.query_crowd(p.position, 6.5)
	var nearest: Vector3 = rats["nearest"] as Vector3 if int(rats["count"]) > 0 else Vector3.INF
	if p.task == Person.LEAD or not nearest.is_finite() or gap <= radius:
		p.velocity = crowd.minds._approach(p, crowd.lead.position, gap, pace)
	else:
		p.velocity = crowd.minds.steer(p, nearest, pace)
	return true


func _pick_scythe_target(p: Person, gap: float, radius: float) -> Vector3:
	var trigger_r: float = radius * 0.94
	var lead_in: bool = gap <= trigger_r and not crowd.lead.is_dead and not crowd.lead.is_hidden
	var sim: ColonySim = crowd.colony.sim
	var fol_count := 0
	var fol_centre := Vector3.INF
	if sim != null and sim.rat_count() > 0:
		var fol: Dictionary = sim.query_crowd(p.position, trigger_r)
		fol_count = int(fol["count"])
		if fol_count > 0:
			fol_centre = fol["centre"] as Vector3
	if fol_count > 0 and (not lead_in or p.task != Person.LEAD):
		return fol_centre
	if lead_in:
		return crowd.lead.position
	if fol_count > 0:
		return fol_centre
	return Vector3.INF


func _begin_scythe_sweep(p: Person, target: Vector3, is_harvest: bool) -> void:
	if not p.may_fight:
		return
	var pid: int = p.get_instance_id()
	var origin := Vector3(p.position.x, 0.0, p.position.z)
	var raw_dir := Vector3(target.x - origin.x, 0.0, target.z - origin.z)
	var dir: Vector3 = raw_dir.normalized() if raw_dir.length_squared() > 0.001 else Vector3(sin(p.yaw), 0.0, cos(p.yaw))
	var radius: float = SCYTHE_HARVEST_RADIUS if is_harvest else SCYTHE_RADIUS
	var windup: float = SCYTHE_HARVEST_WINDUP if is_harvest else SCYTHE_WINDUP
	var max_kills: int = SCYTHE_HARVEST_MAX_KILLS if is_harvest else SCYTHE_MAX_KILLS
	var cd: float = SCYTHE_HARVEST_COOLDOWN if is_harvest else SCYTHE_COOLDOWN
	var zone: DangerZone = _take_sweep_zone()
	zone.set_arc(origin, dir, radius, SCYTHE_HALF, SCYTHE_FEET, windup)
	zone.position = origin
	zone.activate()
	active_sweeps.append({
		"person": p,
		"pid": pid,
		"origin": origin,
		"dir": dir,
		"radius": radius,
		"half": SCYTHE_HALF,
		"feet": SCYTHE_FEET,
		"t": 0.0,
		"dur": windup,
		"max_kills": max_kills,
		"zone": zone,
	})
	_sweeping[pid] = true
	_scythe_cd[pid] = windup + cd
	sweeps_started += 1
	p.velocity = Vector3.ZERO
	p.yaw = atan2(dir.x, dir.z)
	p.cooldown = maxf(p.cooldown, windup + 0.3)
	p.touch_left = maxf(p.touch_left, windup + 0.35)
	p.warned = maxf(p.warned, windup)


func _take_sweep_zone() -> DangerZone:
	while not _free_sweep_zones.is_empty():
		var z: DangerZone = _free_sweep_zones.pop_back()
		if is_instance_valid(z):
			return z
	var zone := DangerZone.new()
	zone.name = "ScytheArcMark"
	add_child(zone)
	return zone


func _give_back_sweep_zone(zone: DangerZone) -> void:
	if zone == null or not is_instance_valid(zone):
		return
	if zone.is_in_group(DangerZone.GROUP):
		zone.remove_from_group(DangerZone.GROUP)
	_free_sweep_zones.append(zone)


func _cancel_sweeps_of(pid: int) -> void:
	_sweeping.erase(pid)
	for i in range(active_sweeps.size() - 1, -1, -1):
		var s: Dictionary = active_sweeps[i]
		if int(s["pid"]) == pid:
			_give_back_sweep_zone(s.get("zone") as DangerZone)
			active_sweeps.remove_at(i)


func _step_sweeps(delta: float) -> void:
	if active_sweeps.is_empty():
		return
	for i in range(active_sweeps.size() - 1, -1, -1):
		var s: Dictionary = active_sweeps[i]
		var pid: int = int(s["pid"])
		var p: Person = s["person"] as Person
		var zone: DangerZone = s["zone"] as DangerZone
		if p == null or not is_instance_valid(p) or not p.may_fight or p.state == Person.AWAY or p.held or p.blind_left > 0.0 or p.infection.is_dead():
			_sweeping.erase(pid)
			_give_back_sweep_zone(zone)
			active_sweeps.remove_at(i)
			continue
		var t: float = float(s["t"]) + delta
		s["t"] = t
		var dur: float = float(s["dur"])
		var dir: Vector3 = s["dir"] as Vector3
		p.velocity = Vector3.ZERO
		p.yaw = atan2(dir.x, dir.z)
		p.touch_left = maxf(p.touch_left, 0.25)
		if zone != null and is_instance_valid(zone):
			zone.danger_time_left = maxf(0.0, dur - t)
		if t >= dur:
			active_sweeps.remove_at(i)
			_sweeping.erase(pid)
			_give_back_sweep_zone(zone)
			_land_scythe_sweep(
				s["origin"] as Vector3,
				dir,
				float(s["radius"]),
				float(s["half"]),
				float(s["feet"]),
				int(s["max_kills"])
			)


## Lands a Reaper's scythe sweep: cuts only Follower rats inside the marked arc
## and may wound the Lead Rat if caught inside the arc.
func _land_scythe_sweep(origin: Vector3, dir: Vector3, radius: float, half: float, feet: float, max_kills: int) -> void:
	sweeps_landed += 1
	var sim: ColonySim = crowd.colony.sim
	var killed := 0
	if sim != null and sim.rat_count() > 0:
		var caught: Array = []
		for rid: int in sim.rat_ids():
			if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
				continue
			var rp: Vector3 = sim.rat_position(rid)
			if DangerZone.arc_contains(origin, dir, radius, half, feet, rp):
				var dx: float = rp.x - origin.x
				var dz: float = rp.z - origin.z
				caught.append([dx * dx + dz * dz, rid])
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
	sweep_kills += killed
	# May wound the Lead Rat, as a guard's blow can, when standing inside the arc.
	var lead_untouchable: bool = crowd.lead.movement != null and bool(crowd.lead.movement.untouchable())
	if not crowd.lead.is_dead and not crowd.lead.is_hidden and not lead_untouchable:
		var lp: Vector3 = crowd.lead.damage_point(origin)
		if DangerZone.arc_contains(origin, dir, radius, half, feet, lp):
			var hp_before: float = float(crowd.lead.health)
			crowd.lead.hit(SCYTHE_LEAD_DAMAGE, origin, "reaper scythe")
			if float(crowd.lead.health) < hp_before:
				sweep_lead_hits += 1
				if not crowd.lead.is_dead:
					crowd.lead.knockback(origin, 1.1)
	if DisplayServer.get_name() != "headless":
		var vfx: Node = InkEffects.get_vfx(get_tree())
		if vfx != null and vfx.areas != null:
			vfx.areas.add(InkEffects.Areas.Kind.SWIPE, origin, radius, 0.32, EnemyInk.mark_or(InkEffects.Areas.RED), dir, half, true)
		InkEffects.play(get_tree(), &"foe_blow", origin, dir, radius, killed)


func clear_sweeps() -> void:
	for s: Dictionary in active_sweeps:
		_give_back_sweep_zone(s.get("zone") as DangerZone)
	active_sweeps.clear()
	_sweeping.clear()


# ------------------------------------------------------------------ Shepherds & dogs
func _spawn_dog(shepherd: Person, flank_side: float) -> Dog:
	var dog := Dog.new()
	dog.master = shepherd
	dog.flank = flank_side
	dog.yaw = shepherd.yaw
	dog.harry_cd = _dice.randf_range(0.35, 0.95)
	var heel: Vector3 = _dog_heel_spot(shepherd, flank_side)
	var flat: Vector2 = crowd.colony.nav.resolve_xy(Vector2(heel.x, heel.z))
	dog.position = Vector3(flat.x, 0.0, flat.y)
	# Group "terrier" keeps dogs out of RoundDirector's human Death Toll & Spawner caps.
	dog.add_to_group("terrier")
	add_child(dog)
	dog.add_to_group("townsfolk")
	dog.infection.renew(DOG_GAIN / float(crowd._area_health_mult()))
	dog.infection.died.connect(_on_dog_died.bind(dog))
	if DisplayServer.get_name() != "headless":
		var block := MeshInstance3D.new()
		block.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		block.mesh = Foundry.now("hound", "stand")
		block.scale = Vector3.ONE * DOG_SIZE
		dog.add_child(block)
		dog.block = block
		Foundry.each("hound", "lift", 2.2)
		Foundry.pigment("hound")
	dogs.append(dog)
	dogs_spawned += 1
	return dog


func _dog_heel_spot(shepherd: Person, flank_side: float) -> Vector3:
	var fwd := Vector3(sin(shepherd.yaw), 0.0, cos(shepherd.yaw))
	var right := Vector3(fwd.z, 0.0, -fwd.x)
	return shepherd.position + fwd * 0.95 + right * (flank_side * 1.25)


func _on_dog_died(dog: Dog) -> void:
	if dog == null or not is_instance_valid(dog) or dog.state == Dog.State.DEAD:
		return
	dog.state = Dog.State.DEAD
	dog.velocity = Vector3.ZERO
	dog.dead_time = 0.0
	dog.remove_from_group("townsfolk")
	if dog.block != null and is_instance_valid(dog.block):
		dog.block.mesh = Foundry.now("hound", "dead")
		dog.block.set_instance_shader_parameter(&"edged", 0.0)
		dog.block.set_instance_shader_parameter(&"lift_scale", 0.0)
		dog.block.set_instance_shader_parameter(&"flash", 0.0)
		dog.white = false


func _flee_dogs_of(shepherd: Person) -> void:
	for dog: Dog in dogs:
		if dog == null or not is_instance_valid(dog) or dog.master != shepherd:
			continue
		if dog.state == Dog.State.DEAD or dog.state == Dog.State.FLEE:
			continue
		dog.state = Dog.State.FLEE
		dog.flee_time = 0.0
		dog.target_rat_id = -1
		dogs_fled += 1


func _pick_edge_follower(dog: Dog) -> int:
	var sim: ColonySim = crowd.colony.sim
	if sim == null or sim.rat_count() <= 0 or dog.master == null:
		return -1
	var anchor: Vector3 = dog.master.position
	var lead_pos: Vector3 = crowd.lead.position
	var range2: float = DOG_DETECT_RANGE * DOG_DETECT_RANGE
	var best_id := -1
	var best_score := -INF
	for rid: int in sim.rat_ids():
		if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
			continue
		var rp: Vector3 = sim.rat_position(rid)
		var adx: float = rp.x - anchor.x
		var adz: float = rp.z - anchor.z
		if adx * adx + adz * adz > range2:
			continue
		var d_lead: float = Vector2(rp.x - lead_pos.x, rp.z - lead_pos.z).length()
		var d_dog: float = Vector2(rp.x - dog.position.x, rp.z - dog.position.z).length()
		# Outermost stragglers (further from the Lead Rat) score highest while staying close enough to harry.
		var score: float = d_lead - 0.45 * d_dog
		if score > best_score:
			best_score = score
			best_id = rid
	return best_id


func _dog_harry_strike(dog: Dog) -> void:
	var sim: ColonySim = crowd.colony.sim
	var killed := 0
	var scattered := 0
	if sim != null and sim.rat_count() > 0:
		var reach2: float = (DOG_SNAP_REACH + 0.45) * (DOG_SNAP_REACH + 0.45)
		var near_ids: Array = []
		for rid: int in sim.rat_ids():
			if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
				continue
			var rp: Vector3 = sim.rat_position(rid)
			var dx: float = rp.x - dog.position.x
			var dz: float = rp.z - dog.position.z
			var d2: float = dx * dx + dz * dz
			if d2 <= reach2:
				var prio: float = 0.0 if rid == dog.target_rat_id else d2 + 0.1
				near_ids.append([prio, rid])
		if not near_ids.is_empty():
			near_ids.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
			var take: int = mini(DOG_MAX_KILLS, near_ids.size())
			for idx in take:
				var rid: int = int(near_ids[idx][1])
				if sim.has_rat(rid):
					sim.kill_rat(rid)
					killed += 1
		scattered = sim.knockback_circle(dog.position, DOG_SCATTER_RADIUS, DOG_SCATTER_PUSH, false, 0.0)
		if killed > 0 or scattered > 0:
			crowd.colony.settle()
	dogs_harried += 1
	dog_kills += killed
	dog_scatters += scattered
	if DisplayServer.get_name() != "headless":
		InkEffects.play(get_tree(), &"cat_pounce", dog.position, Vector3.ZERO, 0.9)


func _step_dogs(delta: float) -> void:
	if dogs.is_empty():
		return
	var sim: ColonySim = crowd.colony.sim
	var nav: NavField = crowd.colony.nav
	var lead_pos: Vector3 = crowd.lead.position
	for i in range(dogs.size() - 1, -1, -1):
		var dog: Dog = dogs[i]
		if dog == null or not is_instance_valid(dog):
			dogs.remove_at(i)
			continue
		if dog.state == Dog.State.DEAD:
			dog.dead_time += delta
			if dog.dead_time >= 6.0:
				dog.queue_free()
				dogs.remove_at(i)
			continue
		var master_alive: bool = dog.master != null and is_instance_valid(dog.master) \
			and dog.master.state != Person.AWAY and not dog.master.infection.is_dead()
		if not master_alive and dog.state != Dog.State.FLEE:
			dog.state = Dog.State.FLEE
			dog.flee_time = 0.0
			dog.target_rat_id = -1
			dogs_fled += 1
		dog.harry_cd = maxf(0.0, dog.harry_cd - delta)
		dog.lunge_pose_left = maxf(0.0, dog.lunge_pose_left - delta)
		var slow: float = 0.72 if dog.infection.is_infected() else 1.0
		match dog.state:
			Dog.State.HEEL:
				var heel: Vector3 = _dog_heel_spot(dog.master, dog.flank)
				var off := Vector3(heel.x - dog.position.x, 0.0, heel.z - dog.position.z)
				var d: float = off.length()
				if d > 0.35:
					dog.velocity = (off / d) * minf(DOG_HEEL_SPEED, d * 4.0) * slow
				else:
					dog.velocity = Vector3.ZERO
				if dog.harry_cd <= 0.0:
					var rid: int = _pick_edge_follower(dog)
					if rid >= 0 and sim != null and sim.has_rat(rid):
						dog.target_rat_id = rid
						dog.target_pos = sim.rat_position(rid)
						dog.harry_time = 0.0
						dog.state = Dog.State.HARRY
			Dog.State.HARRY:
				dog.harry_time += delta
				if sim == null or sim.rat_count() <= 0 or dog.harry_time > 2.6 \
						or dog.position.distance_to(dog.master.position) > DOG_LEASH_RANGE:
					dog.state = Dog.State.RETURN
					dog.harry_cd = 1.4
					dog.target_rat_id = -1
				else:
					if dog.target_rat_id >= 0 and sim.has_rat(dog.target_rat_id):
						dog.target_pos = sim.rat_position(dog.target_rat_id)
					var to_t := Vector3(dog.target_pos.x - dog.position.x, 0.0, dog.target_pos.z - dog.position.z)
					var td: float = to_t.length()
					if td <= DOG_SNAP_REACH:
						_dog_harry_strike(dog)
						dog.state = Dog.State.RETURN
						dog.harry_cd = DOG_HARRY_CD
						dog.lunge_pose_left = 0.28
						dog.target_rat_id = -1
						dog.velocity = Vector3.ZERO
					else:
						dog.velocity = (to_t / td) * DOG_HARRY_SPEED * slow
			Dog.State.RETURN:
				var heel_r: Vector3 = _dog_heel_spot(dog.master, dog.flank)
				var to_m := Vector3(heel_r.x - dog.position.x, 0.0, heel_r.z - dog.position.z)
				var md: float = to_m.length()
				if md <= 2.2:
					dog.state = Dog.State.HEEL
					dog.velocity = Vector3.ZERO
					dogs_returned += 1
				else:
					dog.velocity = (to_m / md) * DOG_RETURN_SPEED * slow
			Dog.State.FLEE:
				dog.flee_time += delta
				var away := Vector3(dog.position.x - lead_pos.x, 0.0, dog.position.z - lead_pos.z)
				var away_dir: Vector3 = away.normalized() if away.length_squared() > 0.01 else Vector3(sin(dog.yaw), 0.0, cos(dog.yaw))
				dog.velocity = away_dir * DOG_FLEE_SPEED * slow
				if dog.flee_time >= 4.0 or (dog.flee_time >= 0.8 and not bool(crowd.in_sight(dog.position, 4.0))) \
						or away.length() > 30.0:
					dog.remove_from_group("townsfolk")
					dog.queue_free()
					dogs.remove_at(i)
					continue
		var next_pos: Vector3 = dog.position + dog.velocity * delta
		var flat: Vector2 = nav.resolve_xy(Vector2(next_pos.x, next_pos.z))
		dog.position = Vector3(flat.x, 0.0, flat.y)
		if Vector2(dog.velocity.x, dog.velocity.z).length_squared() > 0.09:
			dog.yaw = lerp_angle(dog.yaw, atan2(dog.velocity.x, dog.velocity.z), minf(1.0, delta * 12.0))
		dog.rotation.y = dog.yaw
		dog.gait += delta
		_animate_dog(dog)


func _animate_dog(dog: Dog) -> void:
	if dog.block == null or not is_instance_valid(dog.block):
		return
	var white: bool = dog.infection.flashing(Run.now_ms())
	if white != dog.white:
		dog.white = white
		dog.block.set_instance_shader_parameter(&"flash", 1.0 if white else 0.0)
	var tick: int = floori(dog.gait * 12.0)
	if tick == dog.tick:
		return
	dog.tick = tick
	var key := "stand"
	if dog.lunge_pose_left > 0.0:
		key = "lunge"
	elif Vector2(dog.velocity.x, dog.velocity.z).length() > 0.4:
		key = "run%d" % posmod(tick / 2, 2)
	dog.block.mesh = Foundry.now("hound", key)
	Foundry.pigment("hound")


func clear_dogs() -> void:
	for dog: Dog in dogs:
		if dog != null and is_instance_valid(dog):
			dog.remove_from_group("townsfolk")
			dog.queue_free()
	dogs.clear()


func summary() -> Dictionary:
	return {
		"peasant_rallies": peasant_rallies,
		"peasant_breaks": peasant_breaks,
		"sweeps_started": sweeps_started,
		"sweeps_landed": sweeps_landed,
		"sweep_kills": sweep_kills,
		"sweep_lead_hits": sweep_lead_hits,
		"dogs_spawned": dogs_spawned,
		"dogs_harried": dogs_harried,
		"dog_kills": dog_kills,
		"dog_scatters": dog_scatters,
		"dogs_returned": dogs_returned,
		"dogs_fled": dogs_fled,
	}
