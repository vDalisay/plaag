extends Node
## Endless street pressure: the 15-minute hostile turnover ladder, timed Hue and
## Cries, and Cordons. Owned by crowd.gd; stepped inside crowd._physics_process
## while the Hourglass is not holding the street, and holds the Cordon's enemy-ink
## ground ring in _process.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const HarbourFolk := preload("res://scripts/modes/endless/harbour_folk.gd")
const PitsFolk := preload("res://scripts/modes/endless/pits_folk.gd")
const FieldFolk := preload("res://scripts/modes/endless/field_folk.gd")
const PressureLadder := preload("res://scripts/modes/endless/pressure_ladder.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")

const LADDER_PATH := "res://data/endless/pressure_ladder.tres"
const HARBOUR_LADDER_PATH := "res://data/endless/harbour_pressure_ladder.tres"
const PITS_LADDER_PATH := "res://data/endless/pits_pressure_ladder.tres"
const COUNTRYSIDE_LADDER_PATH := "res://data/endless/countryside_pressure_ladder.tres"
const ABBEY_LADDER_PATH := "res://data/endless/abbey_pressure_ladder.tres"
const EARLY_MULT := 1.5
const CORDON_LOCK_RADIUS := 14.0
const CORDON_MIN_RADIUS := 3.2
const CORDON_BASE_CLOSE := 1.55
const CORDON_MAX_CLOSE := 2.35
const CORDON_MAX_AGE := 40.0
const CORDON_MIN_MEMBERS := 12


class CordonState extends RefCounted:
	var kind := "guards"
	var band: RefCounted
	var center := Vector3.ZERO
	var radius := 22.0
	var start_radius := 22.0
	var lock_radius := CORDON_LOCK_RADIUS
	var slot_count := 0
	var slots: Array = []          # Person or null
	var valid_slot: Array[bool] = []
	var killed: Array[bool] = []
	var spawned := 0
	var killed_count := 0
	var active := true
	var age := 0.0
	var escaped_for := 0.0


var crowd: Node
var scene: Node
var ladder: PressureLadder
var hue_and_cries := 0
var cordons := 0
var cordons_broken := 0
var active_cordon: CordonState
var announced := {}                # rung id -> true once announced (or silently skipped at start)
var clock_tier := 0
var coming_tier := 0               # highest Tier that has actually turned out
var _early_at := {}                # first Hue and Cry, in town minutes, local to this Area

var _called_tier := 0              # a Hue and Cry can wait for room in the street
var _next_hue := 90.0
var _next_cordon := 180.0
var _retry_announce := 0.0
var _forced_hue: Array[float] = []
var _forced_cordon: Array[float] = []
var _dice := RandomNumberGenerator.new()


func _exit_tree() -> void:
	# Walk on can end an Area before its last Cordon breaks. Its Band
	# otherwise keeps the Cordon and all the formation slots alive.
	if active_cordon:
		active_cordon.band = null
		active_cordon = null


func setup(owner_crowd: Node) -> void:
	crowd = owner_crowd
	scene = crowd.scene
	name = "Pressure"
	_dice.seed = hash([int(scene.world_seed), "pressure"])
	var ladder_path: String = LADDER_PATH
	if crowd.is_harbour():
		ladder_path = HARBOUR_LADDER_PATH
	elif crowd.is_pits():
		ladder_path = PITS_LADDER_PATH
	elif crowd.is_countryside():
		ladder_path = COUNTRYSIDE_LADDER_PATH
	elif crowd.abbey != null:
		ladder_path = ABBEY_LADDER_PATH
	ladder = load(ladder_path) as PressureLadder
	if ladder == null:
		ladder = PressureLadder.new()
	crowd.register_ladder(ladder)
	var start_min: float = scene.director.town_minutes()
	for rung: Dictionary in ladder.rungs:
		var id := str(rung.get("id", ""))
		if start_min >= float(rung.get("arrive", 0.0)):
			announced[id] = true
			crowd.seen[id] = 0.0
			clock_tier = rung.tier
	coming_tier = clock_tier
	_called_tier = clock_tier
	var p_mult: float = _pressure_mult()
	_next_hue = ladder.hue_interval(start_min) / p_mult
	_next_cordon = ladder.cordon_interval(start_min) / p_mult
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--hue-at="):
			for t: float in arg.trim_prefix("--hue-at=").split_floats(","):
				_forced_hue.append(t)
		elif arg.begins_with("--cordon-at="):
			for t: float in arg.trim_prefix("--cordon-at=").split_floats(","):
				_forced_cordon.append(t)
	_forced_hue.sort()
	_forced_cordon.sort()


func _process(_delta: float) -> void:
	if active_cordon == null or not active_cordon.active or crowd == null or scene == null:
		return
	if scene.director == null or scene.director.has_ended() or DisplayServer.get_name() == "headless":
		return
	var vfx := InkEffects.get_vfx(get_tree())
	if vfx == null or vfx.areas == null:
		return
	vfx.areas.hold(vfx.Areas.Kind.ENEMY_RIM, active_cordon.center, active_cordon.radius, EnemyInk.mark_or(vfx.Areas.RED), -1.0)


func _pressure_mult() -> float:
	if scene == null:
		return 1.0
	var raw: Variant = scene.get("area_pressure_mult")
	return float(raw) if (raw is float or raw is int) and float(raw) > 0.0 else 1.0


func step(delta: float) -> void:
	var now: float = scene.director.area_elapsed()
	var town_min: float = scene.director.town_minutes()
	var p_mult: float = _pressure_mult()
	# Staged clock checks and Area resets can wind Vigilance back.
	while clock_tier > 0 and town_min < float(ladder.rungs[clock_tier - 1].arrive):
		clock_tier -= 1
		coming_tier = mini(coming_tier, clock_tier)
		_called_tier = clock_tier
		_early_at.clear()
	while clock_tier < ladder.rung_count() and town_min >= float(ladder.rungs[clock_tier].arrive):
		clock_tier += 1
	_step_cordon(delta, town_min)
	# Forced film triggers (--hue-at, --cordon-at).
	if not _forced_hue.is_empty() and now >= _forced_hue[0]:
		var forced_kind := ladder.newest_arrived(town_min)
		if forced_kind == "":
			forced_kind = "harbour_watch" if crowd.is_harbour() else ("pit_watch" if crowd.is_pits() else ("pitchfork_levy" if crowd.is_countryside() else "mob"))
		if trigger_hue_and_cry(forced_kind, true, false):
			_forced_hue.pop_front()
			_next_hue = maxf(_next_hue, now + ladder.hue_interval(town_min) * 0.5 / p_mult)
	if not _forced_cordon.is_empty() and now >= _forced_cordon[0] and not cordon_active():
		var forced_cordon_kind: String = _pick_cordon_kind() if crowd.folk_set != "town" else ("guards" if town_min >= 4.0 else "mob")
		if trigger_cordon(forced_cordon_kind, true):
			_forced_cordon.pop_front()
			_next_cordon = maxf(_next_cordon, now + ladder.cordon_interval(town_min) * 0.5 / p_mult)
	# No Guard wave over a procession, its first warning, or a call already
	# answered in a side chapel. Explicit film triggers can still ask for both.
	if crowd.abbey != null and (not crowd.abbey.guard_may_come() or cordon_active()):
		return
	# Ratters wait for the first bell. Once a Tier comes early it stays,
	# even after a Rout, and the clock must catch up before the next call.
	_called_tier = maxi(_called_tier, clock_tier)
	if coming_tier == clock_tier and clock_tier > 0 and clock_tier < ladder.rung_count():
		if crowd.colony_weight >= EARLY_MULT * float(ladder.rungs[clock_tier - 1].break_line):
			_called_tier = clock_tier + 1
	if coming_tier < _called_tier:
		_retry_announce -= delta
		# A forced Hue and Cry may already have introduced this Tier.
		var next_id := str(ladder.rungs[coming_tier].id)
		if not announced.has(next_id) and _retry_announce <= 0.0 and not get_tree().has_group("archangel"):
			if trigger_hue_and_cry(next_id, false, true):
				_next_hue = maxf(_next_hue, now + ladder.hue_interval(town_min) * 0.5 / p_mult)
			else:
				_retry_announce = 0.5
		while coming_tier < _called_tier and announced.has(ladder.rungs[coming_tier].id):
			coming_tier += 1
			if coming_tier > clock_tier:
				_early_at[ladder.rungs[coming_tier - 1].id] = town_min
	# Timed Hue and Cry: about every 90 s, scaled by Vigilance and Area pressure.
	var cordon_due := crowd.abbey != null and now >= _next_cordon and cordon_allowed()
	if not cordon_due and now >= _next_hue and coming_tier == _called_tier and not get_tree().has_group("archangel"):
		var hue_kind := _pick_hue_kind()
		if hue_kind != "" and trigger_hue_and_cry(hue_kind, false, false):
			_next_hue = now + ladder.hue_interval(town_min) * _dice.randf_range(0.92, 1.08) / p_mult
		else:
			_next_hue = now + 2.0
	# Timed Cordon: about every 3 minutes, scaled by Vigilance and Area pressure.
	if now >= _next_cordon:
		if cordon_allowed():
			var cordon_kind := _pick_cordon_kind()
			if trigger_cordon(cordon_kind, false):
				_next_cordon = now + ladder.cordon_interval(town_min) * _dice.randf_range(0.94, 1.06) / p_mult
			else:
				_next_cordon = now + 3.0
		else:
			_next_cordon = now + 5.0


# ------------------------------------------------------------------ ladder queries
## Selection multiplier for `kind` in normal Crowd Band picking.
## Passive Bands are unaffected (1.0); hostile ladder rungs wait for their
## announcing Hue and Cry, then fade to 0 over 60 s once superseded.
func selection_factor(kind: String) -> float:
	if not ladder.has_rung(kind):
		return 1.0
	if not announced.has(kind):
		return 0.0
	return ladder.kind_factor(kind, scene.director.town_minutes(), _early_at.get(kind, INF))


func is_retired(kind: String) -> bool:
	return ladder.is_retired(kind, scene.director.town_minutes())


## Hostile baseline kinds currently eligible to be chosen.
func chosen_hostiles() -> Array[String]:
	var out: Array[String] = []
	for rung: Dictionary in ladder.rungs:
		var id := str(rung.get("id", ""))
		if selection_factor(id) > 0.0:
			out.append(id)
	return out


func head_cost(kind: String, fallback := 1.0) -> float:
	return ladder.head_cost(kind, fallback)


## Picks a currently eligible hostile baseline kind for the Vigilance director's
## buy-up hook, including an early Tier alongside the clock's usual three.
func pick_hostile_kind(rng: RandomNumberGenerator) -> String:
	var total := 0.0
	var options: Array = []
	for rung: Dictionary in ladder.rungs:
		var id := str(rung.get("id", ""))
		var factor := selection_factor(id)
		if factor <= 0.0:
			continue
		var w := float(rung.get("weight", 1.0)) * factor
		total += w
		options.append([id, total])
	if total <= 0.0:
		return ""
	var roll := rng.randf() * total
	for opt: Array in options:
		if roll <= float(opt[1]):
			return str(opt[0])
	return str(options[-1][0])


# ------------------------------------------------------------------ Hue and Cry
func _pick_hue_kind() -> String:
	if crowd.abbey != null:
		return "abbey_guard"
	var active := chosen_hostiles()
	if active.is_empty():
		return ""
	if crowd.is_harbour():
		for watch_kind: String in ["harbour_wardens", "harbour_pikemen", "harbour_watch"]:
			if active.has(watch_kind):
				return watch_kind
		return active[-1]
	if crowd.is_pits():
		for watch_kind: String in ["pit_wardens", "pyre_keepers", "pit_watch"]:
			if active.has(watch_kind):
				return watch_kind
		return active[-1]
	if crowd.is_countryside():
		if active.size() == 1 or _dice.randf() < 0.65:
			return active[-1]
		for levy_kind: String in ["shire_muster", "flail_men", "pitchfork_levy"]:
			if active.has(levy_kind):
				return levy_kind
		return active[-1]
	# Often the newest rung (65%), else weighted toward newer active rungs.
	if active.size() == 1 or _dice.randf() < 0.65:
		return active[-1]
	var total := 0.0
	var options: Array = []
	for i in active.size():
		var w := float(i + 1)
		total += w
		options.append([active[i], total])
	var roll := _dice.randf() * total
	for opt: Array in options:
		if roll <= float(opt[1]):
			return str(opt[0])
	return active[-1]


## Raises a Hue and Cry Band of `kind` out of sight, chasing the Lead Rat with
## the LEAD task until beaten. Sits on top of the normal Crowd within hostile_cap.
func trigger_hue_and_cry(kind: String, forced := false, is_announcement := false) -> bool:
	if not crowd.KINDS.has(kind):
		return false
	var waiting_total := 0
	var waiting_hostiles := 0
	for b in crowd.bands:
		waiting_total += b.waiting
		if b.kind in crowd.HOSTILE:
			waiting_hostiles += b.waiting
	var cap_room: int = crowd.CAP - crowd.people.size() - waiting_total
	var hostile_room: int = crowd.hostile_cap() - crowd.hostiles - waiting_hostiles
	var rung := ladder.rung_of(kind)
	var v: float = scene.director.town_minutes()
	var lo := int(rung.get("hue_min", 6))
	var hi := int(rung.get("hue_max", 14))
	var want := clampi(roundi(lerpf(float(lo), float(hi), clampf(v / maxf(1.0, ladder.area_minutes), 0.0, 1.0))), 6, 20)
	var room := cap_room if forced else mini(cap_room, hostile_room)
	if room < 4:
		return false
	var size := mini(want, room)
	var spot := _offscreen_spot()
	if not spot.is_finite():
		return false
	var band: RefCounted = crowd.new_band(kind)
	band.hue_and_cry = true
	band.roused = true
	band.waiting = size
	band.anchor = spot
	band.home = spot
	var toward: Vector3 = crowd.lead.position - spot
	toward.y = 0.0
	band.heading = toward.normalized() if toward.length_squared() > 0.001 else Vector3.RIGHT
	band.price = 0.0
	crowd.bands.append(band)
	crowd.arrivals += 1
	crowd.heads += size
	hue_and_cries += 1
	if crowd.abbey != null:
		crowd.abbey.guard_answered()
	var first_time: bool = is_announcement or not crowd.seen.has(kind)
	announced[kind] = true
	if first_time:
		crowd.seen[kind] = scene.director.elapsed
		scene.get_node("HUD").toast(str(crowd.ARRIVALS.get(kind, "Hue and Cry")))
	else:
		scene.get_node("HUD").toast("Hue and Cry")
	if forced:
		print("PRESSURE_HUE t=%.1f kind=%s size=%d" % [scene.director.elapsed, kind, size])
	return true


func _offscreen_spot() -> Vector3:
	var p: Vector3 = crowd.lead.position
	var ahead: Vector3 = p + crowd.colony.heading * 26.0
	var best := Vector3.INF
	var best_score := INF
	var ends: Array[Vector3] = scene._spawner.gates().duplicate()
	for cell: Vector2i in scene.chunks:
		ends.append(Vector3(cell.x, 0.0, cell.y) * 28.0)
	var shown: Rect2 = crowd.view.grow(3.5)
	var kept: Rect2 = crowd.view.grow(crowd.KEEP_AHEAD - 4.0)
	for end in ends:
		var flat := Vector2(end.x, end.z)
		if end.distance_to(p) < crowd.ENTER_MIN or (shown.has_area() and shown.has_point(flat)):
			continue
		if kept.has_area() and not kept.has_point(flat):
			continue
		var score := end.distance_to(ahead) + _dice.randf() * 12.0
		if score < best_score:
			best_score = score
			best = end
	if best.is_finite():
		return best
	# Fallback: first walkable point just outside the view along any street ray.
	var base_r := maxf(crowd.ENTER_MIN + 2.0, maxf(crowd.view.size.x, crowd.view.size.y) * 0.55 + 4.0)
	var start_a := _dice.randf() * TAU
	for k in 12:
		var a := start_a + TAU * float(k) / 12.0
		var raw := Vector3(p.x, 0.0, p.z) + Vector3(cos(a), 0.0, sin(a)) * base_r
		var spot: Vector3 = crowd.free_spot(raw)
		var flat := Vector2(spot.x, spot.z)
		if crowd.colony.nav.bounds.grow(-1.5).has_point(flat) and not crowd.colony.nav.is_blocked_xy(flat.x, flat.y) and not crowd.in_sight(spot, 1.5):
			return spot
	return Vector3.INF


# ------------------------------------------------------------------ Cordon
func cordon_active() -> bool:
	return active_cordon != null and active_cordon.active


## A Cordon never comes during a boss fight, an Archangel, or the first 2 minutes.
func cordon_allowed() -> bool:
	if cordon_active():
		return false
	if scene.director.area_elapsed() < ladder.cordon_from_seconds:
		return false
	if get_tree().has_group("archangel"):
		return false
	if scene.church != null and not scene.church.active.is_empty():
		return false
	for node: Node in get_tree().get_nodes_in_group("exterminator"):
		if is_instance_valid(node) and node.get("is_beaten") != true:
			return false
	return true


func _pick_cordon_kind() -> String:
	if crowd.abbey != null:
		return "abbey_guard"
	if crowd.is_harbour():
		for watch_kind: String in ["harbour_wardens", "harbour_pikemen", "harbour_watch"]:
			if announced.has(watch_kind) and crowd.KINDS.has(watch_kind):
				return watch_kind
		return "harbour_watch"
	if crowd.is_pits():
		for watch_kind: String in ["pit_wardens", "pyre_keepers", "pit_watch"]:
			if announced.has(watch_kind) and crowd.KINDS.has(watch_kind):
				return watch_kind
		return "pit_watch"
	if crowd.is_countryside():
		for levy_kind: String in ["shire_muster", "flail_men", "pitchfork_levy"]:
			if announced.has(levy_kind) and crowd.KINDS.has(levy_kind):
				return levy_kind
		return "pitchfork_levy"
	if coming_tier < 3 or not announced.has("guards"):
		return "mob"
	return "guards" if _dice.randf() < 0.6 else "mob"


## Forms a Cordon ring of the Watch ("guards") or a torch mob ("mob") — or the
## Harbour Watch in the Harbour, or the Pit Watch in the Plague Pits — just off
## screen round the Lead Rat and closes in.
func trigger_cordon(kind := "", forced := false) -> bool:
	if cordon_active():
		return false
	if not forced and not cordon_allowed():
		return false
	if crowd.folk_set != "town":
		if kind == "" or not crowd.KINDS.has(kind):
			kind = _pick_cordon_kind()
	else:
		if kind != "guards" and kind != "mob":
			kind = _pick_cordon_kind()
	var v: float = scene.director.town_minutes()
	var want := clampi(roundi(18.0 + 1.2 * v), 18, 32)
	var cap_room: int = crowd.CAP - crowd.people.size()
	var hostile_room: int = crowd.hostile_cap() - crowd.hostiles
	var room := cap_room if forced else mini(cap_room, hostile_room)
	if room < CORDON_MIN_MEMBERS:
		return false
	var slot_count := mini(want, room)
	var center := Vector3(crowd.lead.position.x, 0.0, crowd.lead.position.z)
	var rx: float = crowd.view.size.x * 0.5 if crowd.view.has_area() else 20.0
	var rz: float = crowd.view.size.y * 0.5 if crowd.view.has_area() else 14.0
	var start_r := clampf(maxf(rx, rz) + 2.5, 18.0, 34.0)
	var cordon := CordonState.new()
	cordon.kind = kind
	cordon.center = center
	cordon.radius = start_r
	cordon.start_radius = start_r
	cordon.lock_radius = clampf(minf(rx, rz) * 0.85, 12.0, 18.0)
	cordon.slot_count = slot_count
	cordon.slots.resize(slot_count)
	cordon.valid_slot.resize(slot_count)
	cordon.killed.resize(slot_count)
	var band: RefCounted = crowd.new_band(kind)
	band.host = self
	band.company = cordon
	band.cordon_active = true
	band.roused = true
	band.anchor = center
	band.home = center
	band.price = 0.0
	cordon.band = band
	crowd.bands.append(band)
	var nav: NavField = crowd.colony.nav
	var safe_bounds := nav.bounds.grow(-1.5)
	for k in slot_count:
		cordon.slots[k] = null
		cordon.valid_slot[k] = false
		cordon.killed[k] = false
		var angle := TAU * float(k) / float(slot_count)
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var r := start_r
		var place := center + dir * r
		if crowd.view.has_area():
			for _push in 4:
				if not crowd.in_sight(place, 1.4):
					break
				r += 1.5
				place = center + dir * r
		var flat := nav.resolve_xy(Vector2(place.x, place.z))
		place = Vector3(flat.x, 0.0, flat.y)
		if not safe_bounds.has_point(flat) or nav.is_blocked_xy(flat.x, flat.y):
			place = crowd.free_spot(center + dir * start_r)
			flat = Vector2(place.x, place.z)
		if not safe_bounds.has_point(flat) or nav.is_blocked_xy(flat.x, flat.y):
			continue
		band.waiting += 1
		var p: Person = crowd.recruit(band, place, Vector2(k, 0))
		cordon.slots[k] = p
		cordon.valid_slot[k] = true
		cordon.spawned += 1
	if cordon.spawned < 10:
		cordon.active = false
		band.cordon_active = false
		band.host = null
		band.company = null
		for k in slot_count:
			var p: Person = cordon.slots[k]
			if p != null and is_instance_valid(p) and p.state != Person.AWAY and p.band == band:
				crowd.leave(p)
		crowd.bands.erase(band)
		return false
	active_cordon = cordon
	cordons += 1
	if crowd.abbey != null:
		crowd.abbey.guard_answered()
		_next_hue = maxf(_next_hue, scene.director.area_elapsed() + ladder.hue_interval(scene.director.town_minutes()) / _pressure_mult())
	crowd.arrivals += 1
	crowd.heads += cordon.spawned
	if crowd.pits != null:
		crowd.pits.on_cordon_started(cordon)
	scene.get_node("HUD").toast("A Cordon closes in")
	if forced:
		print("PRESSURE_CORDON t=%.1f kind=%s size=%d radius=%.1f" % [scene.director.elapsed, kind, cordon.spawned, start_r])
	return true


## Band host callback from crowd.recruit().
func enlist(p: Person) -> void:
	p.state = Person.POST
	p.task = Person.LINE
	if p.band.kind == "mob":
		p.prop = "torch" if int(p.slot.x) % 2 == 0 else "fork"
	elif p.band.kind == "guards":
		p.prop = "hunter" if int(p.slot.x) % 4 == 0 else ""
	elif HarbourFolk.is_watch(p):
		p.prop = "torch" if p.role == "lantern_watchman" else "hunter"
	elif PitsFolk.is_watch(p):
		p.prop = "torch"
	elif FieldFolk.is_levy(p):
		p.prop = "standard" if p.band.kind == "shire_muster" and int(p.slot.x) % 5 == 0 else "fork"
	var face: Vector3 = crowd.lead.position - p.position
	if face.length_squared() > 0.001:
		p.yaw = atan2(face.x, face.z)


## Band host callback from crowd_minds.act() for Person.POST.
func post(p: Person, _delta: float, slow: float) -> void:
	var cordon := p.band.company as CordonState
	if cordon == null or not cordon.active:
		_return_to_crowd(p)
		return
	var k := int(p.slot.x)
	var angle := TAU * float(k) / float(maxi(1, cordon.slot_count))
	var goal := cordon.center + Vector3(cos(angle), 0.0, sin(angle)) * cordon.radius
	if crowd.colony.nav.is_blocked_xy(goal.x, goal.z):
		var flat: Vector2 = crowd.colony.nav.resolve_xy(Vector2(goal.x, goal.z))
		goal = Vector3(flat.x, 0.0, flat.y)
	var to := goal - p.position
	to.y = 0.0
	var far := to.length()
	var pace: float = p.band.speed * (1.25 if far > 2.8 else 0.85) * slow
	var is_pits_watch: bool = crowd.pits != null and PitsFolk.is_watch(p)
	if not is_pits_watch and crowd.minds._clear_of_fire(p, pace):
		return
	var is_harbour_watch: bool = crowd.harbour != null and HarbourFolk.is_watch(p)
	var query_r: float = 2.6 if is_harbour_watch else 2.2
	var swing_d2: float = HarbourFolk.PIKE_SWING_REACH * HarbourFolk.PIKE_SWING_REACH if is_harbour_watch else 1.8
	var rats: Dictionary = crowd.colony.query_crowd(p.position, query_r)
	var nearest: Vector3 = rats.nearest if int(rats.count) > 0 else Vector3.INF
	if nearest.is_finite() and p.cooldown <= 0.0 and nearest.distance_squared_to(p.position) < swing_d2:
		if crowd.begin_swing(p, nearest):
			return
	if far < 0.45:
		p.velocity = Vector3.ZERO
		var face: Vector3 = crowd.lead.position - p.position
		if face.length_squared() > 0.001:
			p.yaw = lerp_angle(p.yaw, atan2(face.x, face.z), 0.35)
	else:
		p.velocity = crowd.minds._approach(p, goal, far, pace)
	var lead_gap := p.position.distance_to(crowd.lead.position)
	var strike_gap: float = HarbourFolk.PIKE_CORDON_GAP if is_harbour_watch else 3.0
	if lead_gap < strike_gap and p.cooldown <= 0.0:
		crowd.begin_strike(p)


## Called immediately by crowd._fall() so a killed Cordon slot is never missed
## even if the Person node is recycled in the same tick.
func on_cordon_person_died(p: Person) -> void:
	if active_cordon == null or not active_cordon.active or p.band != active_cordon.band:
		return
	var k := int(p.slot.x)
	if k >= 0 and k < active_cordon.slot_count and active_cordon.slots[k] == p and not active_cordon.killed[k]:
		active_cordon.killed[k] = true
		active_cordon.killed_count += 1
		active_cordon.slots[k] = null


func _step_cordon(delta: float, town_min: float) -> void:
	var cordon := active_cordon
	if cordon == null or not cordon.active:
		return
	cordon.age += delta
	if get_tree().has_group("archangel"):
		_release_cordon(cordon, false)
		return
	var lead_flat := Vector3(crowd.lead.position.x, 0.0, crowd.lead.position.z)
	var close_speed := clampf(CORDON_BASE_CLOSE + 0.08 * town_min, CORDON_BASE_CLOSE, CORDON_MAX_CLOSE)
	if cordon.radius > cordon.lock_radius:
		cordon.center = cordon.center.move_toward(lead_flat, 3.0 * delta)
	elif lead_flat.distance_to(cordon.center) < cordon.radius - 1.5:
		cordon.center = cordon.center.move_toward(lead_flat, 0.35 * delta)
	cordon.radius = maxf(CORDON_MIN_RADIUS, cordon.radius - close_speed * delta)
	cordon.band.anchor = cordon.center
	var living := 0
	for k in cordon.slot_count:
		if not cordon.valid_slot[k] or cordon.killed[k]:
			continue
		var p: Person = cordon.slots[k]
		if p == null or not is_instance_valid(p) or p.state == Person.AWAY or p.band != cordon.band:
			if p != null and p.fallen:
				cordon.killed[k] = true
				cordon.killed_count += 1
			else:
				cordon.valid_slot[k] = false
			cordon.slots[k] = null
			continue
		living += 1
		if p.state == Person.CHARGE:
			p.state = Person.POST
	var gap_need := maxi(3, cordon.slot_count / 7)
	var kill_need := maxi(4, ceili(float(cordon.spawned) * 0.35))
	var run := 0
	var best_run := 0
	for i in cordon.slot_count * 2:
		if cordon.killed[i % cordon.slot_count]:
			run += 1
			best_run = maxi(best_run, run)
		else:
			run = 0
	if best_run >= gap_need or cordon.killed_count >= kill_need or living == 0:
		_release_cordon(cordon, true)
		return
	if cordon.radius <= cordon.lock_radius and lead_flat.distance_to(cordon.center) > cordon.radius + 7.0:
		cordon.escaped_for += delta
	else:
		cordon.escaped_for = 0.0
	if cordon.escaped_for > 2.5 or cordon.age > CORDON_MAX_AGE:
		_release_cordon(cordon, cordon.killed_count >= 2)


func _release_cordon(cordon: CordonState, broken: bool) -> void:
	cordon.active = false
	if cordon.band != null:
		cordon.band.cordon_active = false
		cordon.band.host = null
		cordon.band.company = null
	for k in cordon.slot_count:
		var p: Person = cordon.slots[k]
		if p != null and is_instance_valid(p) and p.state != Person.AWAY and p.band == cordon.band:
			_return_to_crowd(p)
		cordon.slots[k] = null
	if active_cordon == cordon:
		active_cordon = null
	if crowd != null and crowd.pits != null:
		crowd.pits.clear_fire_ring()
	if broken:
		cordons_broken += 1
		InkEffects.play(get_tree(), &"topple", crowd.lead.position)
		print("PRESSURE_CORDON_BROKEN t=%.1f killed=%d/%d" % [scene.director.elapsed, cordon.killed_count, cordon.spawned])


func _return_to_crowd(p: Person) -> void:
	if p.band == null:
		return
	if p.band.kind in ["guards", "abbey_guard"] or HarbourFolk.is_watch(p) or PitsFolk.is_watch(p) or FieldFolk.is_levy(p):
		var k := int(p.slot.x)
		p.task = Person.LEAD if k % 9 == 3 else Person.FLANK if k % 5 == 0 else Person.LINE
	else:
		p.task = Person.LEAD if int(p.slot.x) % 7 == 2 else Person.RATS
	if p.state == Person.POST:
		p.state = Person.CHARGE
