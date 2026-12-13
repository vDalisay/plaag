extends Node
## Harbour townsfolk mechanics (docs/plan/contrast-and-pressure.md, "The Harbour"):
##   - Sailors with boathooks: gather into knots of 3 to 5 and stand together; an
##     active knot fights harder than its men apart (tougher to infect, quicker
##     and heavier blows), and a boathook reaches further than a club and can hook
##     a Follower rat out of the swarm.
##   - Fishwives: flee and fling fish guts in an arc; landed guts lure nearby
##     Follower rats off course to feed for a few seconds, and never pull the Lead Rat.
##   - Harbour Watch: lantern-and-pike reach and rank constants used by crowd.gd,
##     crowd_minds.gd and pressure.gd.
## Owned by crowd.gd only when the Area's townsfolk set is "harbour"; never
## instantiated in the Town.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")

## Fishwives: fish guts flight & lure tuning.
const GUT_COOLDOWN := 5.5          # seconds between throws per Fishwife
const GUT_FLIGHT := 0.55           # seconds in the air along the arc
const GUT_ARC_HEIGHT := 2.2        # metres at top of arc
const GUT_DURATION := 4.0          # seconds a landed lure holds nearby Followers
const GUT_PULL_RADIUS := 7.5       # metres from the landed gut pile
const GUT_MAX_RATS := 14           # Followers pulled per lure
const MAX_GUTS := 3                # active flights + lures in the street at once
const MIN_LURE_GAP := 5.5          # minimum metres between active lures
const GUT_CAST_MAX_GAP := 15.0     # only throw while the Colony is near enough to care
const GUT_RELEASE_FAR := 28.0      # release if the Lead Rat leaves the lure far behind

## Sailors: knots of 3..5 & boathook reach/hooking.
const KNOT_MIN := 3
const KNOT_MAX := 5
const KNOT_JOIN_DIST := 14.0
const KNOT_TIGHT_DIST := 4.0
const KNOT_RING_RADIUS := 1.15
const KNOT_CD_MULT := 0.72
const KNOT_GAIN_MULT: Array[float] = [1.0, 1.0, 1.0, 0.72, 0.62, 0.55]
const BOATHOOK_STRIKE_REACH := 5.6
const BOATHOOK_HOOK_REACH := 4.6
const BOATHOOK_HOOK_MIN := 1.4
const BOATHOOK_HOOK_CD := 2.6
const BOATHOOK_KNOT_HOOK_CD := 1.9
const BOATHOOK_PULL_TIME := 0.28
const BOATHOOK_PULL_HEIGHT := 0.35
const BOATHOOK_DAMAGE := 1.5
const BOATHOOK_KNOT_DAMAGE := 2.2

## Harbour Watch: longer pike reach and firmer ranks than the town's Watch.
const PIKE_STRIKE_REACH := 5.6
const PIKE_TRIGGER_GAP := 4.6
const PIKE_CORDON_GAP := 4.2
const PIKE_SWING_REACH := 2.4
const PIKE_JAB_REACH := 2.2
const PIKE_RANK := 1.25


class Knot extends RefCounted:
	var members: Array[Person] = []
	var anchor := Vector3.ZERO
	var goal := Vector3.ZERO
	var active := false
	var gathered := 0


var crowd: Node
var scene: Node
var knots: Array[Knot] = []
var flights: Array[Dictionary] = []
var lures: Array[Dictionary] = []

## Telemetry counters (read by checks and probe).
var guts_thrown := 0
var lures_landed := 0
var rats_lured := 0
var knots_formed := 0
var peak_active_knots := 0
var hooks_landed := 0

var _knot_of: Dictionary = {}       # Person -> Knot
var _base_gain: Dictionary = {}     # Person -> float
var _fishwife_cd: Dictionary = {}   # int instance_id -> float
var _hook_cd: Dictionary = {}       # int instance_id -> float
## The Adults' places, read once a physics step for every sailor's hook (the final
## review: each try read the whole late Colony, and a miss tried again next step).
var _adults := PackedVector3Array()
var _adults_step := -1
const HOOK_RETRY := 0.35
const HOOK_TRIES := 4
var _pending_hooks: Array[Dictionary] = []
var _knot_scan_left := 0.0
var _dice := RandomNumberGenerator.new()


func setup(owner_crowd: Node) -> void:
	crowd = owner_crowd
	scene = crowd.scene
	name = "HarbourFolk"
	_dice.seed = hash([int(scene.world_seed), "harbour_folk"])


func _exit_tree() -> void:
	clear_lures()
	_knot_of.clear()
	_base_gain.clear()
	_fishwife_cd.clear()
	_hook_cd.clear()
	_pending_hooks.clear()
	knots.clear()


func _process(_delta: float) -> void:
	if crowd == null or scene == null or DisplayServer.get_name() == "headless":
		return
	if scene.director == null or scene.director.has_ended():
		return
	var vfx: Node = InkEffects.get_vfx(get_tree())
	if vfx == null or vfx.areas == null:
		return
	var ink: Color = EnemyInk.mark_or(vfx.Areas.RED)
	for f: Dictionary in flights:
		var to_pos: Vector3 = f["to"] as Vector3
		vfx.areas.hold(vfx.Areas.Kind.ENEMY_RIM, to_pos, 0.85, ink, -1.0)
	for lure: Dictionary in lures:
		var at: Vector3 = lure["at"] as Vector3
		vfx.areas.hold(vfx.Areas.Kind.ENEMY_RIM, at, 1.35, ink, -1.0)
	for knot: Knot in knots:
		if knot.active and crowd.in_sight(knot.anchor, 3.0):
			vfx.areas.hold(vfx.Areas.Kind.ENEMY_RIM, knot.anchor, 2.0, ink, -1.0)


# ------------------------------------------------------------------ role queries
static func is_sailor(p: Person) -> bool:
	if p == null or p.band == null:
		return false
	var st: String = str(p.band.style)
	var k: String = str(p.band.kind)
	return st == "sailors" or k in ["sailors", "press_gang"]


static func is_watch(p: Person) -> bool:
	if p == null or p.band == null:
		return false
	var st: String = str(p.band.style)
	var k: String = str(p.band.kind)
	return st == "harbour_watch" or k in ["harbour_watch", "harbour_pikemen", "harbour_wardens"]


static func is_fishwife(p: Person) -> bool:
	if p == null or p.band == null:
		return false
	var st: String = str(p.band.style)
	var k: String = str(p.band.kind)
	return st == "fishwives" or k == "fishwives"


func knot_of(p: Person) -> Knot:
	if p == null or not _knot_of.has(p):
		return null
	return _knot_of[p] as Knot


func in_active_knot(p: Person) -> bool:
	var k: Knot = knot_of(p)
	return k != null and k.active


func active_knot_count() -> int:
	var n := 0
	for k: Knot in knots:
		if k.active:
			n += 1
	return n


func active_lured_count() -> int:
	var n := 0
	for lure: Dictionary in lures:
		var ids: Array = lure["rats"] as Array
		n += ids.size()
	return n


func on_recruit(p: Person) -> void:
	if is_sailor(p):
		_base_gain[p] = float(p.infection.gain_multiplier)
		_hook_cd[p.get_instance_id()] = _dice.randf_range(0.4, 1.2)
	elif is_fishwife(p):
		_fishwife_cd[p.get_instance_id()] = _dice.randf_range(0.3, 1.2)


func on_remove(p: Person) -> void:
	if p == null:
		return
	if _base_gain.has(p):
		_base_gain.erase(p)
	if _knot_of.has(p):
		var k: Knot = _knot_of[p] as Knot
		if k != null:
			k.members.erase(p)
		_knot_of.erase(p)
	var id: int = p.get_instance_id()
	_fishwife_cd.erase(id)
	_hook_cd.erase(id)


# ------------------------------------------------------------------ main tick
func step(delta: float) -> void:
	_tick_cooldowns(_fishwife_cd, delta)
	_tick_cooldowns(_hook_cd, delta)
	_step_hooks(delta)
	_step_guts(delta)
	_knot_scan_left -= delta
	if _knot_scan_left <= 0.0:
		_knot_scan_left = 0.2
		_step_knots()


func _tick_cooldowns(table: Dictionary, delta: float) -> void:
	if table.is_empty():
		return
	for key: Variant in table.keys():
		var left: float = float(table[key]) - delta
		if left <= 0.0:
			table.erase(key)
		else:
			table[key] = left


# ------------------------------------------------------------------ Sailor knots
func _step_knots() -> void:
	var lead_pos: Vector3 = crowd.lead.position
	# 1. Prune dead, away, or non-sailor members from existing knots.
	for i in range(knots.size() - 1, -1, -1):
		var k: Knot = knots[i]
		for j in range(k.members.size() - 1, -1, -1):
			var m: Person = k.members[j]
			if not _sailor_alive(m):
				_knot_of.erase(m)
				k.members.remove_at(j)
		if k.members.is_empty():
			knots.remove_at(i)
	# 2. Gather living Sailors; dissolve tiny knots (< KNOT_MIN) into nearby knots with room.
	var unassigned: Array[Person] = []
	for p: Person in crowd.people:
		if not _sailor_alive(p):
			continue
		if p.state not in [Person.CHARGE, Person.MARCH, Person.SWING, Person.STRIKE, Person.JAB, Person.REEL]:
			continue
		if not _knot_of.has(p):
			unassigned.append(p)
	for i in range(knots.size() - 1, -1, -1):
		var k: Knot = knots[i]
		if k.members.size() < KNOT_MIN:
			for m: Person in k.members:
				_knot_of.erase(m)
				unassigned.append(m)
			knots.remove_at(i)
	# 3. Assign unassigned Sailors to the nearest knot with room (< KNOT_MAX).
	var still_free: Array[Person] = []
	for p: Person in unassigned:
		var best_knot: Knot = null
		var best_d2: float = KNOT_JOIN_DIST * KNOT_JOIN_DIST
		for k: Knot in knots:
			if k.members.size() >= KNOT_MAX:
				continue
			var d2: float = p.position.distance_squared_to(k.anchor)
			if d2 < best_d2:
				best_d2 = d2
				best_knot = k
		if best_knot != null:
			best_knot.members.append(p)
			_knot_of[p] = best_knot
		else:
			still_free.append(p)
	# 4. Form fresh knots of 3..5 from clustered unassigned Sailors.
	var used: Dictionary = {}
	for p: Person in still_free:
		if used.has(p):
			continue
		var near: Array = []
		for other: Person in still_free:
			if other == p or used.has(other):
				continue
			var d2: float = p.position.distance_squared_to(other.position)
			if d2 <= KNOT_JOIN_DIST * KNOT_JOIN_DIST:
				near.append([d2, other])
		if near.size() + 1 < KNOT_MIN:
			continue
		near.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		var k := Knot.new()
		k.members.append(p)
		_knot_of[p] = k
		used[p] = true
		var take: int = mini(KNOT_MAX - 1, near.size())
		for idx in take:
			var ally: Person = near[idx][1] as Person
			k.members.append(ally)
			_knot_of[ally] = k
			used[ally] = true
		knots.append(k)
	# 5. Update anchors, active flags, and infection resistance bonus.
	var active_now := 0
	for k: Knot in knots:
		var sum := Vector3.ZERO
		for m: Person in k.members:
			sum += m.position
		k.anchor = sum / float(maxi(1, k.members.size()))
		k.anchor.y = 0.0
		var gathered := 0
		for m: Person in k.members:
			if m.position.distance_squared_to(k.anchor) <= KNOT_TIGHT_DIST * KNOT_TIGHT_DIST:
				gathered += 1
		k.gathered = gathered
		var was_active: bool = k.active
		k.active = k.members.size() >= KNOT_MIN and gathered >= KNOT_MIN
		if k.active:
			active_now += 1
			if not was_active:
				knots_formed += 1
		# Advance the knot's rally point steadily toward the Lead Rat.
		var to_lead := lead_pos - k.anchor
		to_lead.y = 0.0
		var dist: float = to_lead.length()
		if dist > 2.4:
			var step_fwd: float = minf(dist - 2.0, 2.2)
			var raw_goal: Vector3 = k.anchor + (to_lead / dist) * step_fwd
			var flat: Vector2 = crowd.colony.nav.resolve_xy(Vector2(raw_goal.x, raw_goal.z))
			k.goal = Vector3(flat.x, 0.0, flat.y)
		else:
			k.goal = k.anchor
	peak_active_knots = maxi(peak_active_knots, active_now)
	# Sync infection resistance for every Sailor: active knot fights harder than apart.
	for p: Person in crowd.people:
		if not _sailor_alive(p):
			continue
		if not _base_gain.has(p):
			_base_gain[p] = float(p.infection.gain_multiplier)
		var base: float = float(_base_gain[p])
		var k: Knot = knot_of(p)
		if k != null and k.active:
			var mult: float = KNOT_GAIN_MULT[clampi(k.members.size(), 0, KNOT_GAIN_MULT.size() - 1)]
			p.infection.gain_multiplier = base * mult
		else:
			p.infection.gain_multiplier = base


func _sailor_alive(p: Person) -> bool:
	return p != null and is_instance_valid(p) and p.state != Person.AWAY and not p.held and is_sailor(p) and not p.infection.is_dead()


## Sailor AI inside crowd_minds._charge(): gathers into knots of 3..5, hooks
## Follower rats out of the swarm with the boathook, and strikes at extended reach.
func steer_sailor(p: Person, _to_lead: Vector3, gap: float, pace: float) -> bool:
	var k: Knot = knot_of(p)
	var knot_active: bool = k != null and k.active
	var rats: Dictionary = crowd.colony.query_crowd(p.position, BOATHOOK_HOOK_REACH)
	var rat_count: int = int(rats["count"])
	var nearest: Vector3 = rats["nearest"] as Vector3 if rat_count > 0 else Vector3.INF
	# A rat at his boots mustn't hide an Adult in hook range. Try the hook
	# before committing the Band's blow to a close swing.
	if nearest.is_finite() and p.cooldown <= 0.0:
		if _try_boathook(p, knot_active):
			return true
		if nearest.distance_squared_to(p.position) < 2.25 and gap > 1.2 and crowd.begin_swing(p, nearest):
			return true
	# Gather and stand together in the knot.
	if k != null and k.members.size() >= KNOT_MIN:
		var slot_idx: int = maxi(0, k.members.find(p))
		var angle: float = TAU * float(slot_idx) / float(k.members.size()) + 0.35
		var center: Vector3 = k.goal if k.active else k.anchor
		var spot: Vector3 = center + Vector3(cos(angle), 0.0, sin(angle)) * KNOT_RING_RADIUS
		if crowd.colony.nav.is_blocked_xy(spot.x, spot.z):
			var flat: Vector2 = crowd.colony.nav.resolve_xy(Vector2(spot.x, spot.z))
			spot = Vector3(flat.x, 0.0, flat.y)
		var to_spot := spot - p.position
		to_spot.y = 0.0
		var far: float = to_spot.length()
		var move_pace: float = pace * (1.22 if not k.active and far > 2.2 else 1.0)
		if far > 0.45:
			p.velocity = crowd.minds._approach(p, spot, far, move_pace)
		else:
			p.velocity = Vector3.ZERO
			var look_at: Vector3 = nearest if nearest.is_finite() else crowd.lead.position
			var face := look_at - p.position
			if face.length_squared() > 0.001:
				p.yaw = lerp_angle(p.yaw, atan2(face.x, face.z), 0.35)
		var strike_gap: float = 4.6 if k.active else 4.0
		if gap < strike_gap and p.cooldown <= 0.0:
			crowd.begin_strike(p)
		return true
	# Lone Sailor (knot broken or < 3 nearby): fights at normal pace, weaker than in a knot.
	if nearest.is_finite() and gap > 2.2:
		p.velocity = crowd.minds.steer(p, nearest, pace) if nearest.distance_squared_to(p.position) > 2.25 else Vector3.ZERO
	else:
		p.velocity = crowd.minds._approach(p, crowd.lead.position, gap, pace)
	if gap < 3.8 and p.cooldown <= 0.0:
		crowd.begin_strike(p)
	return true


func _try_boathook(p: Person, knot_active: bool) -> bool:
	var pid: int = p.get_instance_id()
	if not p.may_fight or _hook_cd.has(pid) or p.band.blows < 1.0:
		return false
	var sim: ColonySim = crowd.colony.sim
	if sim == null or sim.adult_count() == 0:
		return false
	var origin := p.position
	origin.y = 0.0
	var picked := PackedInt32Array()
	if _adults_step != Engine.get_physics_frames():
		_adults_step = Engine.get_physics_frames()
		_adults = sim.rat_positions(false)
	var tries := HOOK_TRIES
	for at: Vector3 in _adults:
		var d2 := origin.distance_squared_to(at)
		if d2 < BOATHOOK_HOOK_MIN * BOATHOOK_HOOK_MIN or d2 > BOATHOOK_HOOK_REACH * BOATHOOK_HOOK_REACH:
			continue
		# A point lure claims only the Adult in reach, skipping other lures and raiders.
		picked = sim.lure_adults(at, at, 0.0, 1)
		tries -= 1
		if not picked.is_empty() or tries <= 0:
			break
	if picked.is_empty():
		_hook_cd[pid] = HOOK_RETRY    # no Adult to take: look again in a moment, not next step
		return false
	var rat_id: int = picked[0]
	sim.release_lure(rat_id)
	# The boathook finishes in the same SWING as a blow at their feet.
	p.band.spend_blow()
	var from_pos: Vector3 = sim.rat_position(rat_id)
	var toward := from_pos - p.position
	toward.y = 0.0
	var dir: Vector3 = toward.normalized() if toward.length_squared() > 0.001 else Vector3.FORWARD
	var raw_pull: Vector3 = p.position + dir * 0.9
	var flat: Vector2 = crowd.colony.nav.resolve_xy(Vector2(raw_pull.x, raw_pull.z))
	var pull_to := Vector3(flat.x, 0.0, flat.y)
	sim.leap(rat_id, from_pos, pull_to, BOATHOOK_PULL_TIME, BOATHOOK_PULL_HEIGHT)
	var dmg: float = BOATHOOK_KNOT_DAMAGE if knot_active else BOATHOOK_DAMAGE
	_pending_hooks.append({"person": p, "band": p.band, "rat_id": rat_id, "left": BOATHOOK_PULL_TIME, "dmg": dmg, "at": pull_to})
	_hook_cd[pid] = BOATHOOK_KNOT_HOOK_CD if knot_active else BOATHOOK_HOOK_CD
	hooks_landed += 1
	p.state = Person.SWING
	p.wait = crowd.SWING_TIME
	p.cooldown = (0.95 if knot_active else 1.35)
	p.velocity = Vector3.ZERO
	p.aim = pull_to
	p.yaw = atan2(dir.x, dir.z)
	if DisplayServer.get_name() != "headless":
		InkEffects.play(get_tree(), &"club", from_pos, -dir, 0.85)
	return true


func _step_hooks(delta: float) -> void:
	if _pending_hooks.is_empty():
		return
	var sim: ColonySim = crowd.colony.sim
	var damaged := false
	for i in range(_pending_hooks.size() - 1, -1, -1):
		var h: Dictionary = _pending_hooks[i]
		var left: float = float(h["left"]) - delta
		h["left"] = left
		if left > 0.0:
			continue
		var rat_id: int = int(h["rat_id"])
		if is_instance_valid(h.person) and h.person.band == h.band and h.person.may_fight and sim != null and sim.has_rat(rat_id):
			sim.damage_rat(rat_id, float(h["dmg"]))
			damaged = true
			if DisplayServer.get_name() != "headless":
				InkEffects.play(get_tree(), &"stomp", h["at"] as Vector3, Vector3.ZERO, 0.9)
		_pending_hooks.remove_at(i)
	if damaged and crowd.colony != null:
		crowd.colony.settle()


# ------------------------------------------------------------------ Fishwives' guts
## Called by fleeing Crowd Fishwives (crowd_minds.gd) to fling fish guts in an arc.
func try_fling_gut(p: Person, forced := false) -> bool:
	if p == null or p.held or p.blind_left > 0.0 or p.infection.is_dead():
		return false
	var away: Vector3 = p.velocity
	away.y = 0.0
	if away.length_squared() < 0.01:
		away = p.position - crowd.lead.position
		away.y = 0.0
	return fling_gut_from(p.position, away, p.get_instance_id(), forced)


## Called by fleeing resident Fishwives (townsperson.gd).
func try_fling_gut_resident(person: Node3D, away: Vector3) -> bool:
	if person == null or not is_instance_valid(person):
		return false
	return fling_gut_from(person.global_position, away, person.get_instance_id(), false)


func fling_gut_from(from_pos: Vector3, away_dir: Vector3, thrower_id: int, forced := false) -> bool:
	if not forced:
		if _fishwife_cd.has(thrower_id):
			return false
		if flights.size() + lures.size() >= MAX_GUTS:
			return false
		if crowd.colony.sim == null or crowd.colony.sim.adult_count() <= 0:
			return false
		if from_pos.distance_squared_to(crowd.lead.position) > GUT_CAST_MAX_GAP * GUT_CAST_MAX_GAP:
			return false
	var target: Vector3 = _pick_gut_landing(from_pos, away_dir, forced)
	if not target.is_finite():
		return false
	_fishwife_cd[thrower_id] = GUT_COOLDOWN
	var launch := Vector3(from_pos.x, 1.35, from_pos.z)
	flights.append({
		"from": launch,
		"to": target,
		"t": 0.0,
		"dur": GUT_FLIGHT,
		"arc_h": GUT_ARC_HEIGHT,
		"fx_left": 0.0,
	})
	guts_thrown += 1
	if DisplayServer.get_name() != "headless":
		var dir: Vector3 = (target - from_pos).normalized()
		InkEffects.play(get_tree(), &"nibble", launch, dir, 1.0)
	return true


func _pick_gut_landing(from_pos: Vector3, away_dir: Vector3, forced: bool) -> Vector3:
	var lead_pos: Vector3 = crowd.lead.position
	var heading: Vector3 = crowd.colony.heading
	heading.y = 0.0
	if heading.length_squared() < 0.01:
		heading = (from_pos - lead_pos)
		heading.y = 0.0
	heading = heading.normalized() if heading.length_squared() > 0.01 else Vector3.RIGHT
	var side_vec := Vector3(-heading.z, 0.0, heading.x)
	var sign_side: float = 1.0 if _dice.randf() < 0.5 else -1.0
	var nav: NavField = crowd.colony.nav
	var safe_bounds: Rect2 = nav.bounds.grow(-1.5)
	# Prefer throwing sideways/off-course from the swarm's travel line, within pull reach of followers.
	for attempt in 6:
		var side_sign: float = sign_side if attempt % 2 == 0 else -sign_side
		var dist_off: float = _dice.randf_range(3.6, 5.8)
		var raw: Vector3
		if attempt < 4:
			var mid: Vector3 = lead_pos.lerp(from_pos, 0.35)
			raw = mid + side_vec * side_sign * dist_off - heading * _dice.randf_range(0.5, 2.2)
		else:
			var back_dir: Vector3 = -away_dir.normalized() if away_dir.length_squared() > 0.01 else -heading
			raw = from_pos + back_dir * _dice.randf_range(2.5, 4.5)
		var flat: Vector2 = nav.resolve_xy(Vector2(raw.x, raw.z))
		var cand := Vector3(flat.x, 0.0, flat.y)
		if not safe_bounds.has_point(flat) or nav.is_blocked_xy(flat.x, flat.y):
			continue
		# Lured Followers run straight at the pile: one over a wall from the swarm round
		# the Lead Rat would only hold them pressed against that wall.
		if not nav.clear_line_xy(Vector2(lead_pos.x, lead_pos.z), flat):
			continue
		if not forced and _too_close_to_lure(cand):
			continue
		return cand
	if forced:
		var flat: Vector2 = nav.resolve_xy(Vector2(lead_pos.x + side_vec.x * 4.2, lead_pos.z + side_vec.z * 4.2))
		return Vector3(flat.x, 0.0, flat.y)
	return Vector3.INF


func _too_close_to_lure(at: Vector3) -> bool:
	var min2: float = MIN_LURE_GAP * MIN_LURE_GAP
	for f: Dictionary in flights:
		if (f["to"] as Vector3).distance_squared_to(at) < min2:
			return true
	for lure: Dictionary in lures:
		if (lure["at"] as Vector3).distance_squared_to(at) < min2:
			return true
	return false


func _step_guts(delta: float) -> void:
	# 1. Advance flying guts along their parabolic arc.
	for i in range(flights.size() - 1, -1, -1):
		var f: Dictionary = flights[i]
		var t: float = float(f["t"]) + delta
		f["t"] = t
		var dur: float = float(f["dur"])
		var u: float = clampf(t / maxf(0.05, dur), 0.0, 1.0)
		var from_p: Vector3 = f["from"] as Vector3
		var to_p: Vector3 = f["to"] as Vector3
		var pos: Vector3 = from_p.lerp(to_p, u)
		pos.y = lerpf(from_p.y, 0.1, u) + 4.0 * float(f["arc_h"]) * u * (1.0 - u)
		f["pos"] = pos
		var fx_left: float = float(f["fx_left"]) - delta
		if fx_left <= 0.0:
			fx_left = 0.09
			if DisplayServer.get_name() != "headless":
				var dir: Vector3 = (to_p - from_p).normalized()
				InkEffects.play(get_tree(), &"nibble", pos, dir, 0.75)
		f["fx_left"] = fx_left
		if t >= dur:
			flights.remove_at(i)
			_land_gut(to_p)
	# 2. Step landed lures: pull nearby Followers, hold them feeding, then release.
	var sim: ColonySim = crowd.colony.sim
	var lead_pos: Vector3 = crowd.lead.position
	for i in range(lures.size() - 1, -1, -1):
		var lure: Dictionary = lures[i]
		var left: float = float(lure["left"]) - delta
		lure["left"] = left
		var at: Vector3 = lure["at"] as Vector3
		if left <= 0.0 or at.distance_squared_to(lead_pos) > GUT_RELEASE_FAR * GUT_RELEASE_FAR:
			_release_lure(lure)
			lures.remove_at(i)
			continue
		if sim == null:
			continue
		var rats: Array = lure["rats"] as Array
		# Prune rats that died while lured.
		for j in range(rats.size() - 1, -1, -1):
			var rid: int = int(rats[j])
			if not sim.has_rat(rid):
				sim.release_lure(rid)
				rats.remove_at(j)
		# Pull additional passing Followers within GUT_PULL_RADIUS up to GUT_MAX_RATS.
		var scan_left: float = float(lure["scan_left"]) - delta
		if scan_left <= 0.0 and rats.size() < GUT_MAX_RATS:
			scan_left = 0.30
			var need: int = GUT_MAX_RATS - rats.size()
			var fresh: PackedInt32Array = sim.lure_adults(at, at, GUT_PULL_RADIUS, need)
			for rid: int in fresh:
				rats.append(rid)
				rats_lured += 1
		lure["scan_left"] = scan_left
		# Keep lured Followers clustered and feeding around the gut pile (never Lead Rat).
		var phase: float = float(lure["phase"]) + delta * 3.0
		lure["phase"] = phase
		for idx in rats.size():
			var rid: int = int(rats[idx])
			var ang: float = TAU * float(idx) / float(maxi(1, rats.size())) + 0.25 * sin(phase + float(idx))
			var rad: float = 0.32 + 0.45 * fposmod(float(idx) * 0.618, 1.0)
			sim.lure_goal(rid, at + Vector3(cos(ang), 0.0, sin(ang)) * rad)
		var fx_left: float = float(lure["fx_left"]) - delta
		if fx_left <= 0.0 and not rats.is_empty():
			fx_left = 0.45
			if DisplayServer.get_name() != "headless":
				InkEffects.play(get_tree(), &"nibble", at, Vector3.RIGHT.rotated(Vector3.UP, phase), 0.8)
		lure["fx_left"] = fx_left


func _land_gut(at: Vector3) -> void:
	lures_landed += 1
	var rats: Array = []
	var sim: ColonySim = crowd.colony.sim
	if sim != null and sim.adult_count() > 0:
		var fresh: PackedInt32Array = sim.lure_adults(at, at, GUT_PULL_RADIUS, GUT_MAX_RATS)
		for rid: int in fresh:
			rats.append(rid)
			rats_lured += 1
	lures.append({
		"at": at,
		"left": GUT_DURATION,
		"duration": GUT_DURATION,
		"rats": rats,
		"scan_left": 0.25,
		"fx_left": 0.2,
		"phase": _dice.randf() * TAU,
	})
	if DisplayServer.get_name() != "headless":
		InkEffects.play(get_tree(), &"corpse_splat", at, Vector3.ZERO, 1.15)
		InkEffects.play(get_tree(), &"feed_stain", at, Vector3.ZERO, 1.0)


func _release_lure(lure: Dictionary) -> void:
	var sim: ColonySim = crowd.colony.sim if crowd != null and crowd.colony != null else null
	var rats: Array = lure["rats"] as Array
	if sim != null:
		for rid_v: Variant in rats:
			sim.release_lure(int(rid_v))
	rats.clear()


func clear_lures() -> void:
	for lure: Dictionary in lures:
		_release_lure(lure)
	lures.clear()
	flights.clear()


func summary() -> Dictionary:
	return {
		"guts_thrown": guts_thrown,
		"lures_landed": lures_landed,
		"rats_lured": rats_lured,
		"knots_formed": knots_formed,
		"peak_active_knots": peak_active_knots,
		"hooks_landed": hooks_landed,
	}
