extends "res://scripts/modes/endless/church/sealed_fight.gd"
## The Reliquary, sealed (docs/plan/contrast-and-pressure.md, Decisions 14 and 15):
## the town's Area end boss, fought in two Wards inside a ring sealed by its own
## escort and candles in the enemy ink.
##   Ward I, the Procession: carried round the ring by four bearers; it stops,
##     its doors open and three arms of light turn out to the seal, while the
##     seal's candles cast rays inward. Task: bite the four bearers, and it falls
##     on its side, exhausted and open to be bitten until Ward I empties.
##   Lull (~10 s): the pilgrims who walk behind relics flee across the ring as food.
##   Ward II, the Relic bared: set down at the middle of the ring, the saint's
##     bones rise and burn; five arms of light turn one way, then the other, out
##     to the seal, while the escort's lit candles flare around themselves. Task:
##     snuff the candles the escort holds in the ring. Each one out narrows the
##     arms; with the last, the shrine goes dark and falls.
## Built on church/sealed_fight.gd (seal, framing view, Colony shield, lull, blows, bot).

# ------------------------------------------------------------------ tuning
## Shrine & bearer layout (matches open-street church/reliquary.gd).
const BEARERS: Array[Vector3] = [
	Vector3(1.28, 0.0, 3.35),
	Vector3(-1.28, 0.0, 3.35),
	Vector3(1.28, 0.0, -3.35),
	Vector3(-1.28, 0.0, -3.35),
]
const POLE := 1.98
const BIG := 1.72
const BARE_SCALE := 1.86
## Ward I drawn as the street Reliquary is.
const Meshes := preload("res://scripts/modes/endless/church/reliquary_meshes.gd")

## Arrival & seal kit.
const ENTER_TIME := 2.0
const RING_ESCORT := 24           # 12 candle + 12 censer around the seal (<= 3 per pose slot)

## Ward I: the Procession.
const WARD1_ORBIT_FRAC := 0.34    # procession orbit radius as fraction of ring_r
const WARD1_PACE := 3.1
const WARD1_WALK_TIME := 2.8
const WARD1_ARMS := 3
const WARD1_ARM_HALF := 0.34 * MARK
const WARD1_HOLE := 1.8 * MARK
const WARD1_WARN := 2.3
const WARD1_BLAZE := 5.2
const WARD1_SHUT_TIME := 0.5
const WARD1_TURN := 0.48
const WARD1_TURN_STEP := 0.05     # extra rad/s per fallen bearer
const BEARER_CAP := 14.0
const BEARER_HALF := 35.0
const BEARER_CLEANSE := 2.0
const WARD1_BEARER_SHARE := 8.0   # % of boss bar drained per bearer (4 * 8 = 32%; last 18% while exhausted)
const WARD1_EXHAUSTED_TIME := 14.0
const WARD1_IDLE_RAY_GAP := 4.5
const RAY_COUNT := 3              # inward rays from the seal's candles
const RAY_HALF := 0.85 * MARK
const RAY_WARN := 1.95
const RAY_BURN := 0.45
const RAY_COOLDOWN := 5.8

## Lull: pilgrims fleeing across the ring.
const LULL_PILGRIMS_EACH := 16    # two bands -> 32 pilgrims

## Ward II: the Relic bared.
const WARD2_INTRO := 1.4
const WARD2_ARMS := 5
const WARD2_ARM_HALF := 0.28 * MARK
const WARD2_ARM_NARROW := 0.044 * MARK   # rad shaved off half-angle per snuffed candle
const WARD2_ARM_MIN := 0.08 * MARK
const WARD2_HOLE := 2.2 * MARK
const WARD2_WARN := 2.3
const WARD2_BLAZE_TIME := 7.0     # turns one way for half, then reverses
const WARD2_TURN := 0.36
const WARD2_REST := 1.8
const CANDLE_COUNT := 5
const CANDLE_RING_FRAC := 0.68
const CANDLE_SIZE := 1.48
const CANDLE_CAP := 13.0
const CANDLE_HALF := 40.0
const CANDLE_CLEANSE := 2.0
const CANDLE_MARK_R := 1.55 * MARK
const CANDLE_FLARE_R := 3.8 * MARK
const CANDLE_FLARE_WARN := 2.2
const CANDLE_FLARE_BURN := 0.50
const CANDLE_FLARE_EVERY := 6.0
const CANDLE_FLARE_COUNT := 3

## Damage & Colony attrition (wounds are shares of Lead Rat max_health, shielded by church/shield.gd).
const WOUND := {"arms3": 0.45, "arms5": 0.48, "ray": 0.40, "flare": 0.45}
const WOUND_REST := 0.42
const CEILING := {"arms3": 0.09, "arms5": 0.07, "ray": 0.05, "flare": 0.05}
const CEILING_REST := 0.08

## Fall.
const DYING := 4.8

enum {
	ENTER,
	WARD1_WALK,
	WARD1_OPENING,
	WARD1_BLAZING,
	WARD1_SHUT,
	WARD1_EXHAUSTED,
	LULL,
	WARD2_INTRO_STATE,
	WARD2_BLAZE,
	WARD2_REST_STATE,
	DIE,
}

var state := ENTER
var spin := 1.0
var orbit_angle := 0.0
var arm_half := WARD1_ARM_HALF
var poles: Array = [null, null, null, null]
var candles: Array[Soul] = []
var candle_marks := {}            # Soul -> Light.Patch
var tilt := Vector2.ZERO
var bearers_bitten := 0
var candles_snuffed := 0
var _volleys := 0
var _ray_left := 2.4
var _flare_left := 2.6
var _down := false
var _lie := 1.0
var _active_arms: Blow
var _ward1_shrugged := false


func begin() -> void:
	left = ENTER_TIME
	heart = add_soul("reliquary", 1.0, "cowl", position)
	heart.infection.cleanse_rate = 0.0
	_set_heart_open(false)
	var free: Vector2 = colony.nav.resolve_xy(Vector2(position.x, position.z))
	position = Vector3(free.x, 0.0, free.y)
	heart.global_position = position
	square = position
	ring_at = position
	_spawn_bearers()
	_init_sealed_rec(&"reliquary_end", {"bearers_bitten": 0, "candles_snuffed": 0})


func _spawn_bearers() -> void:
	for k in 4:
		var spot := _out(BEARERS[k])
		var s := add_soul("bearer", BEARER_CAP, "bald", spot)
		s.post = BEARERS[k]
		s.infection.cleanse_rate = BEARER_CLEANSE
		s.infection.gain_half = BEARER_HALF
		s.add_to_group("raid_quarry")
		poles[k] = s


func _out(p: Vector3) -> Vector3:
	var yaw := atan2(heading.x, heading.z)
	return position + Basis(Vector3.UP, yaw) * p


func carried() -> int:
	var n := 0
	for s: Variant in poles:
		if s != null and is_instance_valid(s) and (s as Soul).dead < 0.0:
			n += 1
	return n


# ------------------------------------------------------------------ boss bar & Ward hooks
func raid_open() -> bool:
	return state == WARD1_EXHAUSTED and not shrug.active


func raid_pose(warded: bool) -> void:
	if over:
		return
	if warded:
		_begin_lull()
	else:
		_begin_ward2()


## Used by ward.gd collect_bars() for the big boss bar's ward state & caption.
func bar_warded() -> bool:
	if over or state == WARD1_EXHAUSTED:
		return false
	return state != ENTER


func bar_caption() -> String:
	if over or state == ENTER or state == WARD1_EXHAUSTED:
		return ""
	if state == LULL:
		return "Pilgrims  %d/%d" % [lull_eaten, maxi(1, lull_heads)]
	if ward == 1:
		return "Bearers  %d/4" % bearers_bitten
	return "Candles  %d/%d" % [candles_snuffed, CANDLE_COUNT]


# ------------------------------------------------------------------ main tick
func step(delta: float) -> void:
	_beat += delta
	if ring_falls >= 0.0:
		ring_falls += delta
	if over or state == DIE:
		_step_blows(delta)
		_come_down(delta)
		return
	# Keep heart open only while Ward I is exhausted (ward.setup adds raid_quarry after begin()).
	_set_heart_open(state == WARD1_EXHAUSTED)
	left -= delta
	_step_blows(delta)
	if sealed:
		_hold_ring(delta)
	match state:
		ENTER:
			_step_enter(delta)
		WARD1_WALK:
			_step_ward1_walk(delta)
		WARD1_OPENING:
			_step_ward1_opening(delta)
		WARD1_BLAZING:
			_step_ward1_blazing(delta)
		WARD1_SHUT:
			if left <= 0.0:
				state = WARD1_WALK
				left = WARD1_WALK_TIME / haste()
		WARD1_EXHAUSTED:
			_step_ward1_exhausted(delta)
		LULL:
			_step_lull(delta)
		WARD2_INTRO_STATE:
			if left <= 0.0:
				_open_ward2_arms()
		WARD2_BLAZE:
			_step_ward2_blaze(delta)
		WARD2_REST_STATE:
			_step_ward2_rest(delta)
	heart.global_position = position
	if ward == 1 and state != WARD1_EXHAUSTED and state != LULL:
		_follow_bearers(delta)
		_sway(delta, carried())


# ------------------------------------------------------------------ arrival & seal hooks
func _seal_group() -> String:
	return "reliquary_end"


func _step_enter(delta: float) -> void:
	_hold_enter(delta)
	if not sealed:
		var target_pos := ring_at + _dir(orbit_angle) * (ring_r * WARD1_ORBIT_FRAC)
		var free: Vector2 = colony.nav.resolve_xy(Vector2(target_pos.x, target_pos.z))
		position = position.lerp(Vector3(free.x, 0.0, free.y), 1.0 - exp(-3.0 * delta))
	if left <= 0.0:
		_seal()


func _on_seal_place() -> void:
	orbit_angle = _lead_angle(ring_at) + PI
	var start_pos := ring_at + _dir(orbit_angle) * (ring_r * WARD1_ORBIT_FRAC)
	var free: Vector2 = colony.nav.resolve_xy(Vector2(start_pos.x, start_pos.z))
	position = Vector3(free.x, 0.0, free.y)
	heart.global_position = position
	for k in 4:
		var s: Variant = poles[k]
		if s != null and is_instance_valid(s) and (s as Soul).dead < 0.0:
			(s as Soul).global_position = _out((s as Soul).post)


func _build_ring_kit() -> void:
	# Seal the square with the Reliquary's own kit: its escort holding candles and censers.
	var from := _lead_angle(ring_at)
	for k in RING_ESCORT:
		var a := TAU * float(k) / float(RING_ESCORT)
		var at := ring_at + _dir(a) * (ring_r + 0.55)
		if colony.nav.is_blocked_xy(at.x, at.z):
			continue
		var turn := fposmod(a - from, TAU) / TAU
		var role_kind := "candle" if k % 2 == 0 else "censer"
		ring_kit.append([at, a, role_kind, clock + 0.15 + 0.85 * minf(turn, 1.0 - turn) * 2.0])


func _on_sealed() -> void:
	state = WARD1_WALK
	left = 1.6
	_ray_left = 2.8


# ------------------------------------------------------------------ Ward I: the Procession
func _step_ward1_walk(delta: float) -> void:
	var held := carried()
	if held <= 0:
		_enter_ward1_exhausted()
		return
	var orbit_r := ring_r * WARD1_ORBIT_FRAC
	var pace := WARD1_PACE * haste() * (0.35 + 0.1625 * float(held))
	var push := 1.0 if fmod(_beat, 0.9) < 0.6 else 0.45
	orbit_angle += (pace * push * delta) / maxf(orbit_r, 3.0)
	var goal := ring_at + _dir(orbit_angle) * orbit_r
	var step_dir := goal - position
	step_dir.y = 0.0
	if step_dir.length_squared() > 0.02:
		var unit := step_dir.normalized()
		heading = heading.lerp(unit, 1.0 - exp(-4.0 * delta)).normalized()
		var next_pos := position + unit * minf(step_dir.length(), pace * push * delta)
		var free: Vector2 = colony.nav.resolve_xy(Vector2(next_pos.x, next_pos.z))
		position = Vector3(free.x, 0.0, free.y)
	_ray_left -= delta
	if _ray_left <= 0.0:
		_cast_seal_rays()
		_ray_left = RAY_COOLDOWN / haste()
	if left <= 0.0:
		_open_ward1_arms()


func _open_ward1_arms() -> void:
	state = WARD1_OPENING
	var w := WARD1_WARN / haste()
	left = w
	spin = -spin
	arm_half = WARD1_ARM_HALF
	var reach := _arm_reach(position)
	var b := _new_blow("arms3", "arms", w, WARD1_BLAZE)
	b.at = position
	b.count = WARD1_ARMS
	b.half = arm_half
	b.reach = reach * MARK
	b.hole = WARD1_HOLE
	# Lead Rat starts in the dark between two arms.
	b.angle = _lead_angle(position) + (0.0 if defence.knot.is_finite() else PI / float(WARD1_ARMS))
	b.spin = spin * (WARD1_TURN + WARD1_TURN_STEP * float(bearers_bitten)) * haste()
	b.reverse = false
	var cone := light.open_holy(Light.CONE, b.at, _dir(b.angle), Vector2(b.reach, b.half), 4)
	cone.hole(b.hole)
	cone.gaps(b.count, [])
	b.patches.append(cone)
	_active_arms = b
	shake(0.18)


func _step_ward1_opening(_delta: float) -> void:
	if carried() <= 0:
		_enter_ward1_exhausted()
		return
	if left <= 0.0:
		state = WARD1_BLAZING
		left = WARD1_BLAZE
		shake(0.45)


func _step_ward1_blazing(delta: float) -> void:
	if carried() <= 0:
		_enter_ward1_exhausted()
		return
	_ray_left -= delta
	if _ray_left <= 0.0:
		_cast_seal_rays()
		_ray_left = RAY_COOLDOWN / haste()
	if left <= 0.0:
		state = WARD1_SHUT
		left = WARD1_SHUT_TIME
		_active_arms = null


func _arm_reach(from: Vector3) -> float:
	# Reaches out to the edge of the seal, never past the ring.
	var offset := Vector2(from.x - ring_at.x, from.z - ring_at.z).length()
	return clampf(ring_r - offset * 0.25, ring_r * 0.72, ring_r)


## Seal-candle rays: thin lanes of light cast inward from the escort's candles on the seal.
func _cast_seal_rays() -> void:
	_volleys += 1
	if _volleys % 2 == 0:
		cast_holy("sunburst", position, to_lead())
		return
	var w := RAY_WARN / haste()
	var b := _new_blow("ray", "ray", w, RAY_BURN)
	b.at = ring_at
	b.half = RAY_HALF
	var lead_a := _lead_angle(ring_at)
	var target_at := attack_point()
	target_at.y = 0.0
	for k in RAY_COUNT:
		var a := lead_a + (float(k) - 1.0) * (TAU / float(RAY_COUNT)) + dice.randf_range(-0.18, 0.18)
		var from := ring_at + _dir(a) * ring_r
		var aim_to := target_at if k == 1 else ring_at + _dir(a + PI + dice.randf_range(-0.35, 0.35)) * (ring_r * 0.3)
		var to := aim_to - from
		to.y = 0.0
		if to.length_squared() < 0.1:
			to = (ring_at - from)
			to.y = 0.0
		var d := to.normalized()
		# Stops cleanly at the opposite side of the seal (never off the screen).
		var length := _to_ring_edge(from + d * 0.2, d, ring_r) + 0.2
		length = clampf(length, ring_r * 0.7, ring_r * 2.0) * MARK
		b.lanes.append([from, d, length])
		b.patches.append(light.open_holy(Light.LANE, from, d, Vector2(length, RAY_HALF), 4))


func _enter_ward1_exhausted() -> void:
	if state == WARD1_EXHAUSTED or state == LULL or ward > 1 or over:
		return
	hush()
	state = WARD1_EXHAUSTED
	left = WARD1_EXHAUSTED_TIME
	_ward1_shrugged = false
	_lie = signf(tilt.y) if absf(tilt.y) > 0.05 else 1.0
	raid.exhausted = WARD1_EXHAUSTED_TIME
	raid.tune(true)
	_set_heart_open(true)
	_ray_left = WARD1_IDLE_RAY_GAP
	colony.knockback_rats_in_circle(position, 3.6, 5.5, false, 0.0)
	InkEffects.play(get_tree(), &"topple", position)
	InkEffects.mark(get_tree(), &"crack", position, 0.3, 4.5, 16.0)
	shake(0.55)


func _step_ward1_exhausted(delta: float) -> void:
	raid.exhausted = maxf(0.0, raid.exhausted - delta)
	raid.tune(true)
	if left <= 0.0:
		if not _ward1_shrugged and not shrug.active:
			_ward1_shrugged = true
			begin_shrug(true, -1.0)
		if shrug.active:
			return
		# Still open to be bitten if the player hung back; seal candles keep gentle pressure.
		_ray_left -= delta
		if _ray_left <= 0.0:
			_cast_seal_rays()
			_ray_left = WARD1_IDLE_RAY_GAP / haste()


func _follow_bearers(delta: float) -> void:
	var yaw := atan2(heading.x, heading.z)
	for k in 4:
		var s: Variant = poles[k]
		if s == null or not is_instance_valid(s) or (s as Soul).dead >= 0.0:
			continue
		var bearer := s as Soul
		var at := _out(bearer.post)
		var far := bearer.global_position.distance_to(at)
		walk(bearer, at, 3.6 + far * 1.5, delta, yaw if far < 1.2 else INF)


func _sway(delta: float, held: int) -> void:
	var want := Vector2.ZERO
	for k in 4:
		var s: Variant = poles[k]
		if s == null or not is_instance_valid(s) or (s as Soul).dead >= 0.0 or (s as Soul).global_position.distance_to(_out(BEARERS[k])) > 0.9:
			want.x += 0.16 * signf(BEARERS[k].z)
			want.y += 0.16 * signf(BEARERS[k].x)
	if held < 2:
		want *= 1.25
	tilt = tilt.lerp(want, 1.0 - exp(-5.0 * delta))


# ------------------------------------------------------------------ Lull: pilgrims
func _lull_band_kind() -> String:
	return "pilgrims"


func _lull_band_each() -> int:
	return LULL_PILGRIMS_EACH + 2 * pilgrimage


func _begin_lull() -> void:
	state = LULL
	_start_lull()


func _step_lull(delta: float) -> void:
	# Set the shrine down at the centre of the ring for Ward II.
	position = position.lerp(ring_at, 1.0 - exp(-2.2 * delta))
	super._step_lull(delta)


# ------------------------------------------------------------------ Ward II: the Relic bared
func _begin_ward2() -> void:
	ward = 2
	wards_seen.append(2)
	(rec["wards"] as Array).append([2, snappedf(_now(), 0.1), -1.0])
	position = ring_at
	heart.global_position = ring_at
	_set_heart_open(false)
	tilt = Vector2.ZERO
	arm_half = WARD2_ARM_HALF
	candles_snuffed = 0
	_spawn_candles()
	state = WARD2_INTRO_STATE
	left = WARD2_INTRO
	_flare_left = 2.6
	shake(0.7)
	for k in 16:
		church.bits.spear(position + Vector3(0.0, 2.2, 0.0), TAU * float(k) / 16.0, 7.0, 0.35)


func _spawn_candles() -> void:
	_clear_candle_marks()
	candles.clear()
	var start_a := _lead_angle(ring_at) + PI / float(CANDLE_COUNT)
	for k in CANDLE_COUNT:
		var a := start_a + TAU * float(k) / float(CANDLE_COUNT)
		var at := _candle_spot(a)
		var s := add_soul("ring_candle", CANDLE_CAP, "cowl", at)
		s.size = CANDLE_SIZE
		s.yaw = atan2(ring_at.x - at.x, ring_at.z - at.z)
		s.infection.cleanse_rate = CANDLE_CLEANSE
		s.infection.gain_half = CANDLE_HALF
		s.add_to_group("raid_quarry")
		candles.append(s)
		var mark := light.open_holy(Light.RING, at, Vector3.RIGHT, Vector2(CANDLE_MARK_R, 0.20 * MARK), 3)
		mark.gaps(0, [])
		mark.warn(1.0)
		candle_marks[s] = mark


func _candle_spot(angle: float) -> Vector3:
	for frac: float in [CANDLE_RING_FRAC, 0.56, 0.78, 0.44]:
		var raw := ring_at + _dir(angle) * (ring_r * frac)
		var flat: Vector2 = colony.nav.resolve_xy(Vector2(raw.x, raw.z))
		var cand := Vector3(flat.x, 0.0, flat.y)
		if _inside_ring(cand, 2.0) and not colony.nav.is_blocked_xy(cand.x, cand.z):
			return cand
	var fallback: Vector3 = crowd.free_spot(ring_at + _dir(angle) * (ring_r * CANDLE_RING_FRAC))
	var off := fallback - ring_at
	off.y = 0.0
	if off.length() > ring_r - 2.2:
		fallback = ring_at + off.normalized() * (ring_r - 2.2)
	return Vector3(fallback.x, 0.0, fallback.z)


func _open_ward2_arms() -> void:
	state = WARD2_BLAZE
	var w := WARD2_WARN / haste()
	var burn_t := WARD2_BLAZE_TIME
	left = w + burn_t
	spin = -spin
	var b := _new_blow("arms5", "arms", w, burn_t)
	b.at = ring_at
	b.count = WARD2_ARMS
	b.half = arm_half
	b.reach = ring_r * MARK
	b.hole = WARD2_HOLE
	b.angle = _lead_angle(ring_at) + (0.0 if defence.knot.is_finite() else PI / float(WARD2_ARMS))
	b.spin = spin * WARD2_TURN * haste()
	b.reverse = true
	var cone := light.open_holy(Light.CONE, b.at, _dir(b.angle), Vector2(b.reach, b.half), 4)
	cone.hole(b.hole)
	cone.gaps(b.count, [])
	b.patches.append(cone)
	_active_arms = b
	shake(0.25)


func _step_ward2_blaze(delta: float) -> void:
	_flare_left -= delta
	if _flare_left <= 0.0:
		_cast_candle_flares()
		_flare_left = CANDLE_FLARE_EVERY / haste()
	if left <= 0.0:
		state = WARD2_REST_STATE
		left = WARD2_REST / haste()
		_active_arms = null


func _step_ward2_rest(delta: float) -> void:
	_flare_left -= delta
	if _flare_left <= 0.0:
		_cast_candle_flares()
		_flare_left = CANDLE_FLARE_EVERY / haste()
	if left <= 0.0:
		_open_ward2_arms()


## Lit candles flare around themselves, forcing the swarm to time its dive.
func _cast_candle_flares() -> void:
	var lit := living("ring_candle")
	if lit.is_empty():
		return
	var here: Vector3 = lead.global_position
	lit.sort_custom(func(a: Soul, b: Soul) -> bool: return a.global_position.distance_squared_to(here) < b.global_position.distance_squared_to(here))
	var n := mini(mini(1 + candles_snuffed, CANDLE_FLARE_COUNT), lit.size())
	var w := CANDLE_FLARE_WARN / haste()
	for k in n:
		var c := lit[k]
		var already := false
		for b in blows:
			if b.kind == "flare" and b.owner_soul == c:
				already = true
				break
		if already:
			continue
		var b := _new_blow("flare", "flare", w + k * 0.65, CANDLE_FLARE_BURN)
		b.at = c.global_position
		b.radius = CANDLE_FLARE_R
		b.owner_soul = c
		b.patches.append(light.open_holy(Light.ROUND, b.at, Vector3.RIGHT, Vector2(b.radius, 0.0), 4))


func _candle_snuffed(s: Soul) -> void:
	candles_snuffed += 1
	rec["candles_snuffed"] = candles_snuffed
	if candle_marks.has(s):
		var m: Light.Patch = candle_marks[s] as Light.Patch
		m.close()
		candle_marks.erase(s)
	for b in blows:
		if b.owner_soul == s and not b.done:
			_end_blow(b)
	# Each snuffed candle narrows the five arms of light.
	arm_half = maxf(WARD2_ARM_MIN, WARD2_ARM_HALF - float(candles_snuffed) * WARD2_ARM_NARROW)
	for b in blows:
		if b.kind == "arms" and not b.done:
			b.half = arm_half
			for p: Light.Patch in b.patches:
				p.put(b.at, _dir(b.angle), Vector2(b.reach, b.half))
	shake(0.38)
	for k in 8:
		var a := TAU * float(k) / 8.0
		church.bits.toss("puff%d" % (k % 4), s.global_position + Vector3(0.0, 0.9, 0.0), Vector3(cos(a), 0.7, sin(a)) * 2.2, 0.8, 1.3, 0.0)
	var remaining := 0
	for other in candles:
		if is_instance_valid(other) and other.dead < 0.0 and other != s:
			remaining += 1
	var meter := heart.infection
	if remaining == 0:
		# With the last candle out, the shrine goes dark and falls.
		hush()
		meter.apply_direct(maxf(0.5, 100.0 - meter.value))
	else:
		meter.apply_direct((100.0 - meter.value) / float(remaining + 1))


func _clear_candle_marks() -> void:
	for p: Variant in candle_marks.values():
		if p != null:
			(p as Light.Patch).close()
	candle_marks.clear()


# ------------------------------------------------------------------ blow hooks
func _wound_share(b: Blow) -> float:
	return float(WOUND.get(b.name, WOUND_REST))


func _ceiling_share(b: Blow) -> float:
	return float(CEILING.get(b.name, CEILING_REST))


func _hits(b: Blow, p: Vector3, ahead := 0.0) -> bool:
	if b.holy:
		return b.holy.hits(p, ahead)
	match b.kind:
		"arms":
			var off := p - b.at
			off.y = 0.0
			var r := off.length()
			if r < b.hole or r > b.reach:
				return false
			var a := atan2(off.z, off.x)
			var step_a := TAU / float(b.count)
			var span := maxf(ahead, 0.0) if b.live() else maxf(0.0, ahead - b.until())
			var turn := b.angle + b.spin * span * 0.5
			var near := absf(fposmod(a - turn + step_a * 0.5, step_a) - step_a * 0.5)
			return near < b.half + absf(b.spin) * span * 0.5 + (0.7 / maxf(r, 1.0) if ahead > 0.0 else 0.0)
		"ray":
			for lane: Array in b.lanes:
				var from: Vector3 = lane[0] as Vector3
				var d: Vector3 = lane[1] as Vector3
				var length: float = float(lane[2])
				var o := p - from
				var u := o.x * d.x + o.z * d.z
				if u < 0.0 or u > length:
					continue
				var v := absf(o.x * -d.z + o.z * d.x)
				if v < b.half + (0.2 if ahead > 0.0 else 0.0):
					return true
			return false
		"flare":
			var dx := p.x - b.at.x
			var dz := p.z - b.at.z
			var r := b.radius + (0.25 if ahead > 0.0 else 0.0)
			return dx * dx + dz * dz <= r * r
	return false


func _on_blow_strike(b: Blow) -> void:
	for p: Light.Patch in b.patches:
		p.burn()
	shake(0.32 if b.kind != "arms" else 0.42)


func _on_blow_live(b: Blow, delta: float, into: float) -> void:
	if b.kind == "arms":
		if b.reverse and not b.reversed and into >= b.burn * 0.5:
			b.reversed = true
			b.spin = -b.spin
			shake(0.26)
			for k in 5:
				church.bits.spear(b.at + Vector3(0.0, 2.2, 0.0), b.angle + TAU * float(k) / 5.0, 5.0, 0.25)
		b.angle += b.spin * delta
		for p: Light.Patch in b.patches:
			p.put(b.at, _dir(b.angle), Vector2(b.reach, b.half))


func _blow_sear_gap(b: Blow) -> float:
	return 0.14 if b.kind == "arms" else 0.10


func _on_blow_end(b: Blow) -> void:
	if _active_arms == b:
		_active_arms = null


func _on_hush() -> void:
	_active_arms = null


# ------------------------------------------------------------------ losses & fall
func lost(s: Soul) -> void:
	if s == heart:
		_on_shrine_fell()
		return
	var k := poles.find(s)
	if k >= 0:
		poles[k] = null
		bearers_bitten += 1
		rec["bearers_bitten"] = bearers_bitten
		shake(0.28)
		InkEffects.play(get_tree(), &"stomp", s.global_position)
		if not over and ward == 1:
			heart.infection.apply_direct(WARD1_BEARER_SHARE)
			if carried() <= 0:
				_enter_ward1_exhausted()
		return
	if candles.has(s):
		_candle_snuffed(s)


func _on_shrine_fell() -> void:
	souls.erase(heart)
	hush()
	_clear_candle_marks()
	for s in living():
		if s.role in ["bearer", "ring_candle"]:
			s.remove_from_group("townsfolk")
	state = DIE
	left = DYING
	fall()
	_drop_ring()
	_record_fall()
	GameFeel.hitstop(get_tree(), 0.18, 0.08, 2)
	shake(0.85)


func _come_down(delta: float) -> void:
	_fell += delta
	if not _down and _fell > 0.75:
		_down = true
		_lie = signf(tilt.y) if absf(tilt.y) > 0.05 else 1.0
		hush()
		burst(position, 7.5, 28, 20)
		colony.knockback_rats_in_circle(position, 4.8, 8.0, false, 0.0)
		InkEffects.play(get_tree(), &"topple", position)
		InkEffects.mark(get_tree(), &"crack", position, 0.4, 6.5, 22.0)
		crowd.rout(22.0)
	scatter(delta, position, _fell)
	if _fell > DYING and not done:
		done = true
		church.won("reliquary_end")


# ------------------------------------------------------------------ dev bot hooks
func _bait_goal(here: Vector3) -> Vector3:
	match state:
		ENTER, DIE:
			return Vector3.INF
		WARD1_WALK, WARD1_OPENING, WARD1_BLAZING, WARD1_SHUT:
			var bearer := nearest(here, "bearer")
			return bearer.global_position if bearer != null else position
		WARD1_EXHAUSTED:
			return position
		LULL:
			return _lull_bait(here)
		WARD2_INTRO_STATE, WARD2_BLAZE, WARD2_REST_STATE:
			var candle := nearest(here, "ring_candle")
			return candle.global_position if candle != null else ring_at
	return position


func _extra_candidates(out: Array[Vector3], _here: Vector3, goal: Vector3) -> void:
	# Midpoints of the dark wedges between active turning arms, and outside flaring candles.
	for b in blows:
		if b.kind == "arms":
			var goal_r := clampf(goal.distance_to(b.at), b.hole + 2.0, ring_r - 2.5)
			var step_a := TAU / float(b.count)
			for k in b.count:
				var a := b.angle + (float(k) + 0.5) * step_a + b.spin * 0.6
				out.append(b.at + _dir(a) * goal_r)
				out.append(b.at + _dir(a) * maxf(b.hole + 2.2, goal_r * 0.6))
		elif b.kind == "flare":
			for k in 6:
				var a := TAU * float(k) / 6.0
				out.append(b.at + _dir(a) * (b.radius + 1.8))


# ------------------------------------------------------------------ films (--church-film)
func film_key() -> Array:
	match state:
		ENTER:
			return ["enter", 0.6]
		WARD1_WALK:
			return ["w1-walk", 0.8]
		WARD1_OPENING:
			return ["w1-blaze-warn", 0.9]
		WARD1_BLAZING:
			return ["w1-blaze-strike", 1.0]
		WARD1_SHUT:
			return ["w1-shut", 0.25]
		WARD1_EXHAUSTED:
			return ["w1-exhausted", 0.8]
		LULL:
			return ["lull", 3.5]
		WARD2_INTRO_STATE:
			return ["w2-bared", 0.6]
		WARD2_BLAZE:
			if _active_arms != null and not _active_arms.live():
				return ["w2-blaze-warn", 1.0]
			return ["w2-blaze-strike", 1.2]
		WARD2_REST_STATE:
			return ["w2-rest", 0.6]
		DIE:
			return ["fall", 1.0]
	return ["idle", 1.0]


# ------------------------------------------------------------------ drawn
func _draw_ring_kit() -> void:
	if ring_kit.is_empty():
		return
	var f_step := frame(clock, 6.0)
	for k in ring_kit.size():
		var row: Array = ring_kit[k]
		var lands: float = float(row[3])
		if ring_falls < 0.0 and clock < lands - 0.15:
			continue
		var at: Vector3 = row[0] as Vector3
		var a: float = float(row[1])
		var role_kind: String = String(row[2])
		var yaw := atan2(-cos(a), -sin(a))
		var pos := at
		var lean_extra := 0.0
		if ring_falls >= 0.0:
			if ring_falls > RING_DROP_TIME:
				continue
			var u := clampf(ring_falls / RING_DROP_TIME, 0.0, 1.0)
			pos = at + _dir(a) * (u * 7.5)
			yaw = atan2(cos(a), sin(a))
			lean_extra = u * 0.25
		var pose := "%s%d" % [role_kind, (f_step + k) % 4]
		cast.place(pose, stand(pos, yaw, SIZE, LEAN + lean_extra))


func _draw_boss() -> void:
	_draw_shrine()
	_draw_souls()


func _draw_shrine() -> void:
	var yaw := atan2(heading.x, heading.z)
	var beat := frame(_beat)
	var turn := Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.UP, yaw)
	var hit_flash := heart != null and is_instance_valid(heart) and heart.infection.flashing(Run.now_ms())
	if over or state == DIE:
		var t := floorf(minf(_fell, 1.05) * 12.0) / 12.0
		var down := clampf(t / 0.75, 0.0, 1.0)
		var angle := down * down * 1.75
		if _down:
			angle = 1.75 - (0.16 if t < 0.95 else 0.0)
		var pos := position + Vector3(0.0, lerpf(0.35, 0.95, down * down), 0.0)
		cast.place("shrine_exhausted", Transform3D(Basis(Vector3.RIGHT, -LEAN * (1.0 - down)) * Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, -angle * _lie) * Basis.from_scale(Vector3.ONE * BIG), pos))
		return
	if state == WARD1_EXHAUSTED:
		# The blessing folds at the wrist as the last bearer falls.
		var pos := position + Vector3(0.0, 0.95, 0.0)
		cast.place("shrine_exhausted", Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, -1.62 * _lie) * Basis.from_scale(Vector3.ONE * BIG), pos), hit_flash)
		return
	if state == LULL:
		# Being set down at the centre of the ring for Ward II.
		cast.place("shrine_ward", Transform3D(turn * Basis.from_scale(Vector3.ONE * BIG), position + Vector3(0.0, 0.25, 0.0)))
		return
	if ward == 2:
		# Ward II: the shrine is set down on the stones.
		var rock := 0.025 * (1.0 if beat % 2 else -1.0) if not UiKit.reduce_motion() else 0.0
		var door := "shrine2" if state == WARD2_BLAZE else "shrine0"
		cast.place(door, Transform3D(turn * Basis(Vector3.BACK, rock) * Basis.from_scale(Vector3.ONE * BARE_SCALE), position + Vector3(0.0, 0.18, 0.0)))
		_draw_relics(turn)
		if state == WARD2_BLAZE and church.bits.all.size() < 60 and dice.randf() < 0.35:
			church.bits.spear(position + Vector3(0.0, 3.0, -0.8), dice.randf() * TAU, dice.randf_range(2.2, 4.2), 0.22)
		return
	# Ward I: carried on poles by the four bearers, heaved up and held through the blaze as the
	# street Reliquary is (reliquary_meshes.gd).
	var shown := _shown()
	var key: String = shown[0]
	var bob := (0.07 if beat % 2 else 0.0) if state == WARD1_WALK else 0.0
	var rock := 0.035 * (1.0 if beat < 2 else -1.0) if state == WARD1_WALK else 0.0
	if state == WARD1_BLAZING and not UiKit.reduce_motion():
		rock = 0.02 * (1.0 if beat % 2 else -1.0)
	var sag := (absf(tilt.x) + absf(tilt.y)) * 0.9
	var squash: Vector3 = shown[2] if not UiKit.reduce_motion() else Vector3.ONE
	cast.place(key, Transform3D(turn * Basis(Vector3.RIGHT, tilt.x) * Basis(Vector3.BACK, -tilt.y + rock) * Basis.from_scale(Vector3.ONE * BIG) * Basis.from_scale(squash), position + Vector3(0.0, POLE + bob - sag + float(shown[1]) * (1.0 - minf(1.0, sag)), 0.0)))
	if state == WARD1_BLAZING and church.bits.all.size() < 60 and dice.randf() < 0.3:
		church.bits.spear(position + Vector3(0.0, 2.6, -1.0), dice.randf() * TAU, dice.randf_range(2.0, 3.6), 0.20)


## Ward I's shrine and bearers now (reliquary_meshes.gd): [shrine key, lift, squash, bearers'
## key], the bearers' key "" while it walks.
func _shown() -> Array:
	match state:
		WARD1_OPENING:
			return Meshes.tell(1.0 - left / (WARD1_WARN / haste()), clock)
		WARD1_BLAZING:
			return Meshes.blaze(WARD1_BLAZE - left, clock)
		WARD1_SHUT:
			return Meshes.shut(WARD1_SHUT_TIME - left)
	return ["shrine0", 0.0, Vector3.ONE, ""]


## Five separate relics, one to a lane. Follow the blow's actual bearing,
## including its reversal. During warning the bones lift in three drawings.
func _draw_relics(turn: Basis) -> void:
	var arms := _active_arms
	if arms == null or state != WARD2_BLAZE:
		return
	var rise := 1.0
	if not arms.live() and not UiKit.reduce_motion():
		rise = 0.38 if arms.t < arms.warn * 0.34 else 0.61 if arms.t < arms.warn * 0.66 else 0.86
	var centre := position + turn.y * (2.24 * BARE_SCALE) + Vector3.UP * 0.18
	var pose := "relic_lit" if arms.live() else "relic"
	for i in arms.count:
		var a := arms.angle + TAU * float(i) / float(arms.count)
		var rot := Basis(Vector3.UP, PI * 0.5 - a)
		var base := centre + _dir(a) * (1.83 + rise * 1.04) + Vector3.UP * (rise * 1.32 - 0.22)
		cast.place(pose, Transform3D(rot.scaled(Vector3.ONE * 1.72), base))


func _draw_souls() -> void:
	var c_idx := 0
	for s in souls:
		if s == heart:
			continue
		var n := frame(clock + s.post.x * 0.13, 6.0)
		match s.role:
			"bearer":
				var held: String = _shown()[3] if ward == 1 and state in [WARD1_OPENING, WARD1_BLAZING, WARD1_SHUT] else ""
				var pose := held if held != "" else (("heave%d" if s.moving and state == WARD1_WALK and carried() == 4 else "bear%d") % (n if s.moving else 1))
				put(s, pose)
			"ring_candle":
				var pose := "candle%d" % ((frame(clock, 6.0) + c_idx) % 4)
				c_idx += 1
				put(s, pose)
