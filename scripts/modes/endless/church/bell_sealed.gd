extends "res://scripts/modes/endless/church/sealed_fight.gd"
## The Bell of Saint Roch, sealed (docs/plan/contrast-and-pressure.md, Decisions 14 and 15):
## the Harbour's Area end boss, fought in two Wards inside a ring sealed by its
## own penitents chained hand to hand in the enemy ink.
##   Ward I, the Toll: rings with gaps, shown before they are rung, running out
##     to the seal. The ringer hangs on the rope after each toll: bite him.
##     The team climbs up one by one; when none is left the Ward ends and the
##     Bell stands exhausted to be bitten until Ward I empties.
##   Lull (~10 s): penitents flee across the ring as food.
##   Ward II, rung backward: the bell cracks, and rings now also close in from
##     the seal while others run out, their gaps in different places so the swarm
##     moves from gap to gap. Task: the penitents of the seal take the rope one
##     by one; bite each down at the cart. The last one down ends the fight.
## Built on church/sealed_fight.gd (seal, framing view, Colony shield, lull, blows, bot).

const Works := preload("res://scripts/modes/endless/church/works.gd")
const BellMeshes := preload("res://scripts/modes/endless/church/bell_meshes.gd")

# ------------------------------------------------------------------ tuning
## Cart, bell & crew layout (matches open-street church/bell.gd).
const BIG := 1.48
const TEAM: Array[Vector3] = [
	Vector3(1.1, 0.0, 4.5),
	Vector3(-1.1, 0.0, 4.5),
	Vector3(0.45, 0.0, 5.9),
	Vector3(-0.45, 0.0, 5.9),
]
const RINGER_AT := Vector3(0.0, 1.2, -1.55)
const ROLL_FALL_TIME := 3.2

## Arrival & seal kit (penitents chained hand to hand).
const ENTER_TIME := 2.0
const RING_PENITENTS := 24        # 6 per pull0..3 pose slot; 24 * 3 = 72 chain links (<= 90 slots)
const RING_CHAIN_LINKS := 3

## Ward I: the Toll.
const WARD1_ORBIT_FRAC := 0.10    # tight orbit round the middle so tolls sweep every metre inside the seal
const WARD1_PACE := 2.7
const WARD1_ROLL_TIME := 2.6
const WARD1_WIND_TIME := 2.2
const WARD1_HANG_TIME := 4.0
const WARD1_CLIMB_TIME := 1.4
const WARD1_GAPS := 3
const WARD1_GAP_HALF := 0.29
const WARD1_ECHO_WARN := 2.15     # counter-gap echo on every 2nd toll
const TOLL_START_R := 1.5 * MARK
const TOLL_SPEED := 10.5
const TOLL_THICK := 0.95 * MARK
const WARD1_CREW := 5             # 1 initial ringer + 4 pulling team
const WARD1_CREW_SHARE := 6.5     # % of boss bar drained per crew (5 * 6.5 = 32.5%; last 17.5% while exhausted)
const RINGER_CAP := 12.0
const RINGER_HALF := 34.0
const RINGER_CLEANSE := 1.8
const RINGER_MARK_R := 1.55 * MARK
const PULL_CAP := 8.0
const PULL_HALF := 44.0
const PULL_CLEANSE := 2.0
const WARD1_EXHAUSTED_TIME := 14.0
const WARD1_IDLE_TOLL_GAP := 5.2

## Lull: penitents fleeing across the ring.
const LULL_PENITENTS_EACH := 16   # two bands -> 32 penitents

## Ward II: rung backward.
const WARD2_INTRO := 1.6
const WARD2_PENITENTS := 5
const PENITENT_CAP := 9.0
const PENITENT_HALF := 40.0
const PENITENT_CLEANSE := 1.8
const PENITENT_RUN := 8.5
const PENITENT_SIZE := 1.48
const PENITENT_MARK_R := 1.55 * MARK
const WARD2_WARN := 2.25
const WARD2_IN_WARN := 2.3
const WARD2_IN_DELAY := 1.25      # stagger so outward and inward rings cross in opposite directions
const WARD2_OUT_SPEED := 10.2
const WARD2_IN_SPEED := 9.8
const WARD2_GAPS := 3
const WARD2_GAP_HALF := 0.28
const WARD2_IN_GAP_HALF := 0.28
const WARD2_GAP_SHIFT := PI / 3.0 # inward gaps sit halfway between outward gaps
const WARD2_REST := 2.0
const WARD2_REST_STEP := 0.15     # slightly brisker rest per penitent down
const WARD2_REST_MIN := 1.3

## Damage & Colony attrition (shares of Lead Rat max_health, shielded by church/shield.gd).
const WOUND := {"toll_out": 0.46, "toll_echo": 0.46, "toll_in": 0.50}
const WOUND_REST := 0.46
const CEILING := {"toll_out": 0.08, "toll_echo": 0.07, "toll_in": 0.09}
const CEILING_REST := 0.08
const RING_SEAR_GAP := 0.06
const RING_BOT_AHEAD := 1.85      # seconds ahead the dev bot reads approaching rings

## Fall.
const DYING := 5.2

enum {
	ENTER,
	WARD1_ROLL,
	WARD1_WIND,
	WARD1_HANG,
	WARD1_CLIMB,
	WARD1_EXHAUSTED,
	LULL,
	WARD2_INTRO_STATE,
	WARD2_SUMMON,
	WARD2_TOLL,
	WARD2_REST_STATE,
	DIE,
}

var state := ENTER
var orbit_angle := 0.0
var tolls := 0
var swing := 0.0
var rolled := 0.0
var cracked := false
var ringer: Soul
var ringer_mark: Light.Patch
var active_penitent: Soul
var penitent_at_cart := false
var penitent_mark: Light.Patch
var team_bitten := 0
var penitents_bitten := 0
var ward2_saw_out := false
var ward2_saw_in := false
var _wind_blow: Blow
var _pending_echo_gaps: Array = []
var _last_out_gaps: Array = []
var _inward_pending := -1.0
var _idle_toll_left := 4.0
var _tolled := -INF
var _split := false
var _down := Vector3.ZERO
var _down_dir := Vector3.RIGHT
var _rolling := 0.0
var _clanged := false
var _ward1_shrugged := false


func begin() -> void:
	left = ENTER_TIME
	heart = add_soul("bell", 1.0, "cone", position)
	heart.infection.cleanse_rate = 0.0
	_set_heart_open(false)
	var free: Vector2 = colony.nav.resolve_xy(Vector2(position.x, position.z))
	position = Vector3(free.x, 0.0, free.y)
	heart.global_position = position
	square = position
	ring_at = position
	_spawn_crew()
	_init_sealed_rec(&"bell_end", {"team_bitten": 0, "penitents_bitten": 0})


func _spawn_crew() -> void:
	ringer = add_soul("ringer", RINGER_CAP, "cone", _out(Vector3(0.0, 0.0, RINGER_AT.z)))
	ringer.infection.cleanse_rate = RINGER_CLEANSE
	ringer.infection.gain_half = RINGER_HALF
	_set_soul_open(ringer, false)
	for p: Vector3 in TEAM:
		var s := add_soul("pull", PULL_CAP, "cone", _out(p))
		s.post = p
		s.infection.cleanse_rate = PULL_CLEANSE
		s.infection.gain_half = PULL_HALF
		s.add_to_group("raid_quarry")


func _yaw() -> float:
	return atan2(heading.x, heading.z)


func _out(p: Vector3) -> Vector3:
	return position + Basis(Vector3.UP, _yaw()) * p * BIG


func _rope_spot() -> Vector3:
	var raw := _out(Vector3(0.0, 0.0, RINGER_AT.z))
	var flat: Vector2 = colony.nav.resolve_xy(Vector2(raw.x, raw.z))
	return Vector3(flat.x, 0.0, flat.y)


func _set_soul_open(s: Soul, open_now: bool) -> void:
	if s == null or not is_instance_valid(s):
		return
	if open_now and not over and s.dead < 0.0:
		if not s.is_in_group("townsfolk"):
			s.add_to_group("townsfolk")
		if not s.is_in_group("raid_quarry"):
			s.add_to_group("raid_quarry")
	else:
		if s.is_in_group("townsfolk"):
			s.remove_from_group("townsfolk")
		if s.is_in_group("raid_quarry"):
			s.remove_from_group("raid_quarry")


func _close_ringer_mark() -> void:
	if ringer_mark != null:
		ringer_mark.close()
		ringer_mark = null


func _close_penitent_mark() -> void:
	if penitent_mark != null:
		penitent_mark.close()
		penitent_mark = null


func _crew_alive() -> int:
	var n := living("pull").size()
	if ringer != null and is_instance_valid(ringer) and ringer.dead < 0.0:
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


func bar_warded() -> bool:
	if over or state == WARD1_EXHAUSTED:
		return false
	return state != ENTER


func bar_caption() -> String:
	if over or state == ENTER or state == WARD1_EXHAUSTED:
		return ""
	if state == LULL:
		return "Penitents  %d/%d" % [lull_eaten, maxi(1, lull_heads)]
	if ward == 1:
		return "Team  %d/%d" % [team_bitten, WARD1_CREW]
	return "Penitents  %d/%d" % [penitents_bitten, WARD2_PENITENTS]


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
		WARD1_ROLL:
			_step_ward1_roll(delta)
		WARD1_WIND:
			_step_ward1_wind(delta)
		WARD1_HANG:
			_step_ward1_hang(delta)
		WARD1_CLIMB:
			_step_ward1_climb(delta)
		WARD1_EXHAUSTED:
			_step_ward1_exhausted(delta)
		LULL:
			_step_lull(delta)
		WARD2_INTRO_STATE:
			_step_ward2_intro(delta)
		WARD2_SUMMON:
			_step_ward2_summon(delta)
		WARD2_TOLL:
			_step_ward2_toll(delta)
		WARD2_REST_STATE:
			_step_ward2_rest(delta)
	# Echoes, exhausted tolls and the inward ring all strike off the
	# ringer's animation clock. Settle from the actual last strike.
	var since := clock - _tolled
	if since < 2.8 and state not in [WARD1_WIND, WARD2_INTRO_STATE]:
		swing = 1.05 * cos(since * 5.0) * exp(-since * 0.82)
	elif state in [WARD1_HANG, WARD2_TOLL, WARD2_REST_STATE, WARD1_EXHAUSTED]:
		swing = 0.0
	heart.global_position = position
	if ward == 1 and state != WARD1_EXHAUSTED and state != LULL:
		_follow_crew(delta)
	elif ward == 2 and active_penitent != null and is_instance_valid(active_penitent) and active_penitent.dead < 0.0:
		if penitent_at_cart:
			active_penitent.global_position = _rope_spot()
			active_penitent.yaw = _yaw()
		if penitent_mark != null:
			penitent_mark.put(active_penitent.global_position, Vector3.RIGHT, Vector2(PENITENT_MARK_R, 0.20 * MARK))


# ------------------------------------------------------------------ arrival & seal hooks
func _seal_group() -> String:
	return "bell_end"


func _step_enter(delta: float) -> void:
	_hold_enter(delta)
	if not sealed:
		var target_pos := ring_at + _dir(orbit_angle) * (ring_r * WARD1_ORBIT_FRAC)
		var free: Vector2 = colony.nav.resolve_xy(Vector2(target_pos.x, target_pos.z))
		var next_p := position.lerp(Vector3(free.x, 0.0, free.y), 1.0 - exp(-3.0 * delta))
		rolled += position.distance_to(next_p)
		position = next_p
	if left <= 0.0:
		_seal()


func _on_seal_place() -> void:
	orbit_angle = _lead_angle(ring_at) + PI
	var start_pos := ring_at + _dir(orbit_angle) * (ring_r * WARD1_ORBIT_FRAC)
	var free: Vector2 = colony.nav.resolve_xy(Vector2(start_pos.x, start_pos.z))
	position = Vector3(free.x, 0.0, free.y)
	heart.global_position = position
	if ringer != null and is_instance_valid(ringer) and ringer.dead < 0.0:
		ringer.global_position = _rope_spot()
	for s in living("pull"):
		s.global_position = _out(s.post)


func _build_ring_kit() -> void:
	# Seal the square with the Bell's own kit: its penitents chained hand to hand.
	var from := _lead_angle(ring_at)
	for k in RING_PENITENTS:
		var a := TAU * float(k) / float(RING_PENITENTS)
		var at := ring_at + _dir(a) * (ring_r + 0.55)
		if colony.nav.is_blocked_xy(at.x, at.z):
			continue
		var turn := fposmod(a - from, TAU) / TAU
		# [at, angle, lands_at, vacated]
		ring_kit.append([at, a, clock + 0.15 + 0.85 * minf(turn, 1.0 - turn) * 2.0, false])


func _on_sealed() -> void:
	state = WARD1_ROLL
	left = 1.6


# ------------------------------------------------------------------ Ward I: the Toll
func _step_ward1_roll(delta: float) -> void:
	if _crew_alive() <= 0:
		_enter_ward1_exhausted()
		return
	var team_n := living("pull").size()
	var orbit_r := maxf(1.5, ring_r * WARD1_ORBIT_FRAC)
	var pace := WARD1_PACE * haste() * (0.35 + 0.1625 * float(team_n)) if team_n > 0 else 0.0
	if pace > 0.0:
		var push := 1.0 if fmod(_beat, 1.1) < 0.8 else 0.5
		orbit_angle += (pace * push * delta) / maxf(orbit_r, 2.0)
		var goal := ring_at + _dir(orbit_angle) * orbit_r
		var step_dir := goal - position
		step_dir.y = 0.0
		if step_dir.length_squared() > 0.02:
			var unit := step_dir.normalized()
			heading = heading.lerp(unit, 1.0 - exp(-2.8 * delta)).normalized()
			var next_pos := position + unit * minf(step_dir.length(), pace * push * delta)
			var free: Vector2 = colony.nav.resolve_xy(Vector2(next_pos.x, next_pos.z))
			var moved := position.distance_to(Vector3(free.x, 0.0, free.y))
			position = Vector3(free.x, 0.0, free.y)
			rolled += moved
	swing = lerpf(swing, 0.10 * sin(clock * 4.0) * minf(1.0, pace), 0.1)
	if left <= 0.0:
		_begin_ward1_wind()


func _begin_ward1_wind() -> void:
	if ringer == null or not is_instance_valid(ringer) or ringer.dead >= 0.0:
		_enter_ward1_exhausted()
		return
	state = WARD1_WIND
	var w := WARD1_WIND_TIME / haste()
	left = w
	tolls += 1
	_set_soul_open(ringer, false)
	_close_ringer_mark()
	var open_gaps := _make_gaps(position, WARD1_GAPS, WARD1_GAP_HALF, w)
	_pending_echo_gaps = []
	if tolls % 2 == 0:
		for g: Vector4 in open_gaps:
			_pending_echo_gaps.append(Vector4(wrapf(g.x + PI / float(WARD1_GAPS), -PI, PI), WARD1_GAP_HALF, 0.0, 0.0))
	_wind_blow = _cast_toll("toll_out", false, position, open_gaps, w, TOLL_SPEED * haste())


func _step_ward1_wind(_delta: float) -> void:
	if _crew_alive() <= 0 or ringer == null or not is_instance_valid(ringer) or ringer.dead >= 0.0:
		_enter_ward1_exhausted()
		return
	var w := maxf(0.05, WARD1_WIND_TIME / haste())
	var t := clampf(1.0 - left / w, 0.0, 1.0)
	swing = -0.82 * smoothstep(0.0, 0.83, t)
	if left <= 0.0:
		_wind_blow = null
		if not _pending_echo_gaps.is_empty():
			var ew := WARD1_ECHO_WARN / haste()
			_keep_gap_reachable(position, _pending_echo_gaps, ew)
			_cast_toll("toll_echo", false, position, _pending_echo_gaps, ew, TOLL_SPEED * haste())
			_pending_echo_gaps = []
		state = WARD1_HANG
		left = WARD1_HANG_TIME
		_set_soul_open(ringer, true)
		_close_ringer_mark()
		ringer_mark = light.open_holy(Light.RING, _rope_spot(), Vector3.RIGHT, Vector2(RINGER_MARK_R, 0.20 * MARK), 3)
		ringer_mark.gaps(0, [])
		ringer_mark.warn(1.0)


func _step_ward1_hang(delta: float) -> void:
	if _crew_alive() <= 0:
		_enter_ward1_exhausted()
		return
	if ringer == null or not is_instance_valid(ringer) or ringer.dead >= 0.0:
		return
	if ringer_mark != null:
		ringer_mark.put(_rope_spot(), Vector3.RIGHT, Vector2(RINGER_MARK_R, 0.20 * MARK))
	if left <= 0.0 and not shrug.active:
		_set_soul_open(ringer, false)
		_close_ringer_mark()
		if not begin_shrug(true, -1.0, func() -> void:
			if not over and state == WARD1_HANG:
				state = WARD1_ROLL
				left = WARD1_ROLL_TIME / haste()):
			state = WARD1_ROLL
			left = WARD1_ROLL_TIME / haste()


func _step_ward1_climb(_delta: float) -> void:
	if _crew_alive() <= 0:
		_enter_ward1_exhausted()
		return
	swing = lerpf(swing, 0.0, 0.08)
	if left <= 0.0:
		state = WARD1_ROLL
		left = 1.1 / haste()


func _enter_ward1_exhausted() -> void:
	if state == WARD1_EXHAUSTED or state == LULL or ward > 1 or over:
		return
	hush()
	_close_ringer_mark()
	state = WARD1_EXHAUSTED
	left = WARD1_EXHAUSTED_TIME
	_ward1_shrugged = false
	swing = 0.0
	raid.exhausted = WARD1_EXHAUSTED_TIME
	raid.tune(true)
	_set_heart_open(true)
	_idle_toll_left = WARD1_IDLE_TOLL_GAP
	colony.knockback_rats_in_circle(position, 3.6, 5.5, false, 0.0)
	InkEffects.play(get_tree(), &"topple", position)
	InkEffects.mark(get_tree(), &"crack", position, 0.3, 4.5, 16.0)
	shake(0.55)


func _step_ward1_exhausted(delta: float) -> void:
	raid.exhausted = maxf(0.0, raid.exhausted - delta)
	raid.tune(true)
	swing = lerpf(swing, 0.0, 0.06)
	if left <= 0.0:
		if not _ward1_shrugged and not shrug.active:
			_ward1_shrugged = true
			begin_shrug(true, -1.0)
		if shrug.active:
			return
		# Still open to be bitten if the player hung back; the bell tolls gently on its own.
		_idle_toll_left -= delta
		if _idle_toll_left <= 0.0:
			var w := WARD1_WIND_TIME / haste()
			var open_gaps := _make_gaps(position, WARD1_GAPS, WARD1_GAP_HALF, w)
			_cast_toll("toll_out", false, position, open_gaps, w, TOLL_SPEED * haste())
			_idle_toll_left = WARD1_IDLE_TOLL_GAP / haste()


func _follow_crew(delta: float) -> void:
	var yaw := _yaw()
	if ringer != null and is_instance_valid(ringer) and ringer.dead < 0.0:
		var spot := _rope_spot()
		if state != WARD1_CLIMB or left < 0.3:
			ringer.global_position = spot
		else:
			walk(ringer, spot, 6.0, delta)
		ringer.yaw = yaw
	for s in living("pull"):
		var at := _out(s.post)
		var far := s.global_position.distance_to(at)
		walk(s, at, 3.4 + far * 1.5, delta, yaw if far < 1.0 else INF)


# ------------------------------------------------------------------ Lull: penitents
func _lull_band_kind() -> String:
	return "flagellants"


func _lull_band_each() -> int:
	return LULL_PENITENTS_EACH + 2 * pilgrimage


func _begin_lull() -> void:
	_close_ringer_mark()
	state = LULL
	_start_lull()


func _step_lull(delta: float) -> void:
	# Roll the cart smoothly to the middle of the ring for Ward II.
	var next_p := position.lerp(ring_at, 1.0 - exp(-2.2 * delta))
	rolled += position.distance_to(next_p)
	position = next_p
	swing = lerpf(swing, 0.0, 0.08)
	super._step_lull(delta)


# ------------------------------------------------------------------ Ward II: rung backward
func _begin_ward2() -> void:
	ward = 2
	wards_seen.append(2)
	(rec["wards"] as Array).append([2, snappedf(_now(), 0.1), -1.0])
	position = ring_at
	heart.global_position = ring_at
	_set_heart_open(false)
	_close_ringer_mark()
	for s in living("pull"):
		_set_soul_open(s, false)
	if ringer != null and is_instance_valid(ringer):
		_set_soul_open(ringer, false)
	# The bell cracks.
	cracked = true
	penitents_bitten = 0
	_inward_pending = -1.0
	state = WARD2_INTRO_STATE
	left = WARD2_INTRO
	shake(0.75)
	InkEffects.mark(get_tree(), &"crack", position, 0.2, 5.2, 20.0)
	for k in 16:
		church.bits.spear(position + Vector3(0.0, 3.2, 0.0), TAU * float(k) / 16.0, 7.0, 0.35)
	for k in 10:
		var a := TAU * float(k) / 10.0
		church.bits.toss("shard", position + Vector3(0.0, 3.6, 0.0), Vector3(cos(a), 0.8, sin(a)) * dice.randf_range(2.5, 5.5), 0.9, 1.0, 8.0)


func _step_ward2_intro(_delta: float) -> void:
	swing = 0.28 * sin(clock * 24.0) * clampf(left / WARD2_INTRO, 0.0, 1.0)
	if left <= 0.0:
		_summon_seal_penitent()


func _summon_seal_penitent() -> void:
	_close_penitent_mark()
	penitent_at_cart = false
	var spawn_at := _claim_seal_penitent_spot()
	var s := add_soul("seal_penitent", PENITENT_CAP, "cone", spawn_at)
	s.size = PENITENT_SIZE
	s.infection.cleanse_rate = PENITENT_CLEANSE
	s.infection.gain_half = PENITENT_HALF
	# Must be bitten down at the cart once they take the rope.
	_set_soul_open(s, false)
	active_penitent = s
	penitent_mark = light.open_holy(Light.RING, spawn_at, Vector3.RIGHT, Vector2(PENITENT_MARK_R, 0.20 * MARK), 3)
	penitent_mark.gaps(0, [])
	penitent_mark.warn(1.0)
	state = WARD2_SUMMON
	left = 4.5


func _claim_seal_penitent_spot() -> Vector3:
	# Pick a living perimeter penitent spread around the seal so the chain visibly breaks as each steps in.
	var available: Array[int] = []
	for k in ring_kit.size():
		if not bool(ring_kit[k][3]):
			available.append(k)
	var chosen := -1
	if not available.is_empty():
		var target_a := wrapf(_lead_angle(ring_at) + PI + float(penitents_bitten) * 1.25, -PI, PI)
		var best_d := INF
		for k in available:
			var a := float(ring_kit[k][1])
			var d := absf(angle_difference(a, target_a))
			if d < best_d:
				best_d = d
				chosen = k
	var raw := ring_at + _dir(_lead_angle(ring_at) + PI) * (ring_r - 1.2)
	if chosen >= 0:
		ring_kit[chosen][3] = true
		var ca := float(ring_kit[chosen][1])
		raw = ring_at + _dir(ca) * (ring_r - 1.2)
		var link_at: Vector3 = ring_kit[chosen][0] as Vector3
		church.bits.toss("link", link_at + Vector3(0.0, 1.3, 0.0), Vector3(0.0, 4.0, 0.0), 0.9, 1.4, 7.0)
	var flat: Vector2 = colony.nav.resolve_xy(Vector2(raw.x, raw.z))
	return Vector3(flat.x, 0.0, flat.y)


func _step_ward2_summon(delta: float) -> void:
	swing = lerpf(swing, 0.0, 0.08)
	if active_penitent == null or not is_instance_valid(active_penitent) or active_penitent.dead >= 0.0:
		return
	var target := _rope_spot()
	var arrived := walk(active_penitent, target, PENITENT_RUN * haste(), delta)
	if arrived or left <= 0.0:
		active_penitent.global_position = target
		active_penitent.yaw = _yaw()
		penitent_at_cart = true
		_set_soul_open(active_penitent, true)
		_start_ward2_cycle()


func _start_ward2_cycle() -> void:
	state = WARD2_TOLL
	var out_warn := WARD2_WARN / haste()
	var in_delay := WARD2_IN_DELAY / haste()
	var in_warn := WARD2_IN_WARN / haste()
	var in_speed := WARD2_IN_SPEED * haste()
	_last_out_gaps = _make_gaps(ring_at, WARD2_GAPS, WARD2_GAP_HALF, out_warn)
	_cast_toll("toll_out", false, ring_at, _last_out_gaps, out_warn, WARD2_OUT_SPEED * haste())
	_inward_pending = in_delay
	left = in_delay + in_warn + (ring_r * MARK - TOLL_START_R) / maxf(in_speed, 1.0)


func _step_ward2_toll(delta: float) -> void:
	if _inward_pending >= 0.0:
		_inward_pending -= delta
		if _inward_pending <= 0.0:
			_inward_pending = -1.0
			var in_warn := WARD2_IN_WARN / haste()
			# After the second penitent the bell occasionally answers itself.
			# A double outward toll leaves the same open lanes for both hits.
			if penitents_bitten in [2, 4]:
				_cast_toll("toll_echo", false, ring_at, _last_out_gaps, in_warn, WARD2_OUT_SPEED * haste())
				return
			var shift := WARD2_GAP_SHIFT + dice.randf_range(-0.14, 0.14)
			var in_gaps: Array = []
			for g: Vector4 in _last_out_gaps:
				in_gaps.append(Vector4(wrapf(g.x + shift, -PI, PI), WARD2_IN_GAP_HALF, 0.0, 0.0))
			if in_gaps.is_empty():
				in_gaps = _make_gaps(ring_at, WARD2_GAPS, WARD2_IN_GAP_HALF, in_warn)
			else:
				_keep_gap_reachable(ring_at, in_gaps, in_warn)
			_cast_toll("toll_in", true, ring_at, in_gaps, in_warn, WARD2_IN_SPEED * haste())
	if left <= 0.0:
		state = WARD2_REST_STATE
		left = maxf(WARD2_REST_MIN, WARD2_REST - float(penitents_bitten) * WARD2_REST_STEP) / haste()


func _step_ward2_rest(_delta: float) -> void:
	swing = lerpf(swing, 0.0, 0.08)
	if left <= 0.0:
		_start_ward2_cycle()


# ------------------------------------------------------------------ tolls & gap placement
func _make_gaps(origin: Vector3, count: int, half: float, warning: float) -> Array:
	var mine := _lead_angle(origin)
	var gap_half := half / (1.0 + 0.06 * pilgrimage)
	var turn := dice.randf_range(0.45, 0.80) * (1.0 if dice.randf() < 0.5 else -1.0)
	var open: Array = []
	for k in count:
		open.append(Vector4(wrapf(mine + turn + TAU * float(k) / float(count), -PI, PI), gap_half, 0.0, 0.0))
	_keep_gap_reachable(origin, open, warning)
	return open


func _keep_gap_reachable(origin: Vector3, open: Array, warning: float) -> void:
	if open.is_empty():
		return
	var g: Vector4 = open[0] as Vector4
	var off: Vector3 = lead.global_position - origin
	off.y = 0.0
	var dist := clampf(off.length(), 4.0, ring_r - 2.5)
	var goal := origin + _dir(g.x) * dist
	var travel := minf(6.5, maxf(0.0, warning - 0.3) * lead.max_speed)
	if _inside_ring(goal, 1.8) and lead.global_position.distance_to(goal) <= travel and raid.Cast.clear_walk(game, lead.global_position, goal):
		return
	var refuge := raid.Cast.reachable(game, lead.global_position, g.x, travel)
	if not _inside_ring(refuge, 1.8):
		var in_off := refuge - ring_at
		in_off.y = 0.0
		if in_off.length() > 0.01:
			refuge = ring_at + in_off.normalized() * (ring_r - 2.0)
	var rel := refuge - origin
	rel.y = 0.0
	if rel.length_squared() > 0.25:
		g.x = atan2(rel.z, rel.x)
		open[0] = g


func _cast_toll(label: String, inward_dir: bool, origin: Vector3, open_gaps: Array, warn_t: float, speed_val: float) -> Blow:
	var r_start := ring_r * MARK if inward_dir else TOLL_START_R
	var r_end := TOLL_START_R if inward_dir else ring_r * MARK
	var burn_t := absf(r_end - r_start) / maxf(speed_val, 1.0)
	var b := _new_blow(label, "ring_in" if inward_dir else "ring_out", warn_t, burn_t)
	b.at = origin
	b.r_from = r_start
	b.r_to = r_end
	b.r = r_start
	b.speed = speed_val
	b.thick = TOLL_THICK
	b.inward = inward_dir
	b.gaps = open_gaps.duplicate()
	var preview_size := Vector2((r_start + r_end) * 0.5, absf(r_end - r_start) * 0.5 + b.thick)
	var patch := light.open_holy(Light.RING, origin, Vector3.RIGHT, preview_size, 4)
	patch.gaps(open_gaps.size(), open_gaps)
	b.patches.append(patch)
	return b


func _cancel_warned_blows() -> void:
	for i in range(blows.size() - 1, -1, -1):
		var b := blows[i]
		if not b.live():
			for p: Light.Patch in b.patches:
				p.close()
			blows.remove_at(i)
	_wind_blow = null
	_pending_echo_gaps = []
	_inward_pending = -1.0


# ------------------------------------------------------------------ blow hooks
func _wound_share(b: Blow) -> float:
	return float(WOUND.get(b.name, WOUND_REST))


func _ceiling_share(b: Blow) -> float:
	return float(CEILING.get(b.name, CEILING_REST))


func _hits(b: Blow, p: Vector3, ahead := 0.0) -> bool:
	if b.holy:
		return b.holy.hits(p, ahead)
	if b.kind != "ring_out" and b.kind != "ring_in":
		return false
	var dx := p.x - b.at.x
	var dz := p.z - b.at.z
	var dist := sqrt(dx * dx + dz * dz)
	var a := atan2(dz, dx)
	var gap_margin := 0.06 if ahead > 0.0 else 0.0
	for g: Vector4 in b.gaps:
		if absf(angle_difference(g.x, a)) < maxf(0.05, g.y - gap_margin):
			return false
	if ahead <= 0.0:
		return absf(dist - b.r) <= b.thick
	var t_live := maxf(0.0, b.t - b.warn)
	var t_end := maxf(0.0, b.t + ahead - b.warn)
	if t_end <= 0.0:
		return false
	var r_lo := 0.0
	var r_hi := 0.0
	if b.inward:
		r_hi = clampf(b.r_from - b.speed * t_live, b.r_to, b.r_from)
		r_lo = clampf(b.r_from - b.speed * t_end, b.r_to, b.r_from)
	else:
		r_lo = clampf(b.r_from + b.speed * t_live, b.r_from, b.r_to)
		r_hi = clampf(b.r_from + b.speed * t_end, b.r_from, b.r_to)
	return dist >= r_lo - b.thick - 0.35 and dist <= r_hi + b.thick + 0.35


func _on_blow_strike(b: Blow) -> void:
	_tolled = clock
	cast_holy("arcs", position, to_lead())
	if ward == 2:
		if b.kind == "ring_out":
			ward2_saw_out = true
		elif b.kind == "ring_in":
			ward2_saw_in = true
	b.r = b.r_from
	for p: Light.Patch in b.patches:
		p.put(b.at, Vector3.RIGHT, Vector2(b.r, b.thick))
		p.burn()
	shake(0.55 if not b.inward else 0.48)
	if not b.inward:
		GameFeel.hitstop(get_tree(), 0.05, 0.15, 1)
		for k in 12:
			church.bits.spear(position + Vector3(0.0, 3.2, -1.6), TAU * float(k) / 12.0, 3.4, 0.25)
	else:
		for k in 12:
			var a := TAU * float(k) / 12.0
			church.bits.spear(ring_at + _dir(a) * ring_r + Vector3(0.0, 1.2, 0.0), a + PI, 3.2, 0.24)


func _on_blow_live(b: Blow, delta: float, _into: float) -> void:
	if b.inward:
		b.r = maxf(b.r_to, b.r - b.speed * delta)
	else:
		b.r = minf(b.r_to, b.r + b.speed * delta)
	for p: Light.Patch in b.patches:
		p.put(b.at, Vector3.RIGHT, Vector2(b.r, b.thick))


func _blow_sear_gap(_b: Blow) -> float:
	return RING_SEAR_GAP


func _blow_finished(b: Blow, into: float) -> bool:
	if b.inward:
		return b.r <= b.r_to + 0.01 or into >= b.burn + 0.05
	return b.r >= b.r_to - 0.01 or into >= b.burn + 0.05


func _on_hush() -> void:
	swing = 0.0
	_tolled = -INF
	_wind_blow = null
	_pending_echo_gaps = []
	_inward_pending = -1.0


func _exit_tree() -> void:
	_close_ringer_mark()
	_close_penitent_mark()
	super._exit_tree()


# ------------------------------------------------------------------ losses & fall
func lost(s: Soul) -> void:
	if s == heart:
		_on_bell_fell()
		return
	if ward == 1 and not over:
		if s == ringer:
			_on_ward1_ringer_down(s)
			return
		if s.role == "pull":
			_on_ward1_pull_down(s)
			return
	if ward == 2 and not over and s == active_penitent:
		_on_ward2_penitent_down(s)


func _on_ward1_ringer_down(s: Soul) -> void:
	shrug.cancel()
	_close_ringer_mark()
	s.global_position.y = 1.6
	team_bitten += 1
	rec["team_bitten"] = team_bitten
	shake(0.32)
	InkEffects.play(get_tree(), &"stomp", s.global_position)
	heart.infection.apply_direct(WARD1_CREW_SHARE)
	var next := nearest(position, "pull")
	if next == null:
		ringer = null
		_enter_ward1_exhausted()
		return
	_cancel_warned_blows()
	next.role = "ringer"
	next.infection.gain_cap = RINGER_CAP / (1.0 + 0.12 * pilgrimage)
	next.infection.gain_half = RINGER_HALF
	next.infection.cleanse_rate = RINGER_CLEANSE
	next.infection.value = minf(next.infection.value, 40.0)
	_set_soul_open(next, false)
	ringer = next
	state = WARD1_CLIMB
	left = WARD1_CLIMB_TIME / haste()


func _on_ward1_pull_down(s: Soul) -> void:
	team_bitten += 1
	rec["team_bitten"] = team_bitten
	shake(0.24)
	InkEffects.play(get_tree(), &"stomp", s.global_position)
	heart.infection.apply_direct(WARD1_CREW_SHARE)
	if _crew_alive() <= 0:
		_enter_ward1_exhausted()


func _on_ward2_penitent_down(s: Soul) -> void:
	_close_penitent_mark()
	active_penitent = null
	penitent_at_cart = false
	penitents_bitten += 1
	rec["penitents_bitten"] = penitents_bitten
	shake(0.42)
	InkEffects.play(get_tree(), &"stomp", s.global_position)
	for k in 8:
		var a := TAU * float(k) / 8.0
		church.bits.toss("puff%d" % (k % 4), s.global_position + Vector3(0.0, 0.9, 0.0), Vector3(cos(a), 0.7, sin(a)) * 2.2, 0.8, 1.3, 0.0)
	var remaining := WARD2_PENITENTS - penitents_bitten
	var meter := heart.infection
	if remaining <= 0:
		# The last penitent down ends the fight.
		hush()
		meter.apply_direct(maxf(0.5, 100.0 - meter.value))
	else:
		_cancel_warned_blows()
		meter.apply_direct((100.0 - meter.value) / float(remaining + 1))
		_summon_seal_penitent()


func _on_bell_fell() -> void:
	souls.erase(heart)
	hush()
	_close_ringer_mark()
	_close_penitent_mark()
	for s in living():
		if s.role in ["ringer", "pull", "seal_penitent"]:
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
	scatter(delta, position, _fell)
	if not _split and _fell > 0.75:
		_split = true
		_down = position
		_down_dir = heading
		var off := to_lead()
		if off.dot(heading) > 0.0:
			_down_dir = -heading
		burst(position, 6.5, 24, 16)
		colony.knockback_rats_in_circle(position, 4.5, 8.0, false, 0.0)
		InkEffects.play(get_tree(), &"topple", position)
		InkEffects.mark(get_tree(), &"crack", position, 1.1, 6.0, 24.0)
		crowd.rout(22.0)
	if _split and not _clanged:
		_rolling += delta
		var pace := lerpf(5.6, 1.8, clampf(_rolling / ROLL_FALL_TIME, 0.0, 1.0))
		var to := _down + _down_dir * pace * delta
		game.squares.crush(game, to, 1.6)
		if not _inside_ring(to, 2.0) or colony.nav.is_blocked_xy(to.x + _down_dir.x * 1.6, to.z + _down_dir.z * 1.6) or _rolling > ROLL_FALL_TIME:
			_clang()
		else:
			_down = to
			if fmod(_rolling, 0.25) < delta and crowd.in_sight(_down, 0.0):
				InkEffects.mark(get_tree(), &"crack", _down, _rolling * 3.0, 2.2, 14.0)
				church.bits.toss("puff3", _down, Vector3(dice.randf_range(-1.0, 1.0), 0.6, dice.randf_range(-1.0, 1.0)), 0.6, 1.2, 0.0)
				shake(0.16)
	if _fell > DYING and not done:
		done = true
		church.won("bell_end")


func feast_at() -> Vector3:
	return _down if _split else position


func _clang() -> void:
	_clanged = true
	shake(0.9)
	GameFeel.hitstop(get_tree(), 0.12, 0.08, 2)
	InkEffects.mark(get_tree(), &"crack", _down, 0.0, 7.0, 24.0)
	var sound := light.open_holy(Light.RING, _down, Vector3.RIGHT, Vector2(2.0, 0.5) * MARK, 0)
	sound.gaps(0, [])
	sound.burn()
	var run := create_tween()
	var stop_r := minf(ring_r, 20.0)
	run.tween_method(func(r: float) -> void: sound.put(_down, Vector3.RIGHT, Vector2(r, 0.5) * MARK), 2.0, stop_r, 1.0)
	run.tween_callback(sound.close)
	for k in 16:
		church.bits.toss("shard", _down + Vector3(0.0, 1.4, 0.0), Vector3(cos(float(k)), 0.0, sin(float(k))) * dice.randf_range(2.0, 6.0) + Vector3.UP * dice.randf_range(3.0, 7.0), 1.0, 1.0, 8.0)


# ------------------------------------------------------------------ dev bot hooks
func _bait_goal(here: Vector3) -> Vector3:
	match state:
		ENTER, DIE:
			return Vector3.INF
		WARD1_ROLL, WARD1_WIND, WARD1_CLIMB:
			var puller := nearest(here, "pull")
			return puller.global_position if puller != null else _rope_spot()
		WARD1_HANG:
			if ringer != null and is_instance_valid(ringer) and ringer.dead < 0.0:
				return ringer.global_position
			var puller := nearest(here, "pull")
			return puller.global_position if puller != null else position
		WARD1_EXHAUSTED:
			return position
		LULL:
			return _lull_bait(here)
		WARD2_INTRO_STATE, WARD2_SUMMON:
			return _rope_spot()
		WARD2_TOLL, WARD2_REST_STATE:
			if active_penitent != null and is_instance_valid(active_penitent) and active_penitent.dead < 0.0 and penitent_at_cart:
				return active_penitent.global_position
			return _rope_spot()
	return position


func _threatened_ahead(_b: Blow, _soon: float) -> float:
	# Fixed lookahead from now so overlapping outward & inward rings are dodged in arrival order.
	return RING_BOT_AHEAD


func _extra_candidates(out: Array[Vector3], here: Vector3, _goal: Vector3) -> void:
	for b in blows:
		if b.kind != "ring_out" and b.kind != "ring_in":
			continue
		var cur_r := clampf(here.distance_to(b.at), 4.0, ring_r - 2.5)
		for g: Vector4 in b.gaps:
			var d := _dir(g.x)
			out.append(b.at + d * cur_r)
			for r_pick: float in [4.5, 7.5, 11.0, 14.5]:
				if r_pick < ring_r - 2.2:
					out.append(b.at + d * r_pick)


# ------------------------------------------------------------------ films (--church-film)
func film_key() -> Array:
	match state:
		ENTER:
			return ["enter", 0.6]
		WARD1_ROLL:
			return ["w1-roll", 0.8]
		WARD1_WIND:
			return ["w1-toll-warn", 0.9]
		WARD1_HANG:
			return ["w1-hang", 0.8]
		WARD1_CLIMB:
			return ["w1-climb", 0.5]
		WARD1_EXHAUSTED:
			return ["w1-exhausted", 0.8]
		LULL:
			return ["lull", 3.5]
		WARD2_INTRO_STATE:
			return ["w2-cracked", 0.6]
		WARD2_SUMMON:
			return ["w2-summon", 0.7]
		WARD2_TOLL:
			return ["w2-both-ways", 1.8]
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
	var n := ring_kit.size()
	for k in n:
		var row: Array = ring_kit[k]
		if bool(row[3]):
			continue
		var lands: float = float(row[2])
		if ring_falls < 0.0 and clock < lands - 0.15:
			continue
		var at: Vector3 = row[0] as Vector3
		var a: float = float(row[1])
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
		var pose := "pull%d" % ((f_step + k) % 4)
		cast.place(pose, stand(pos, yaw, SIZE, LEAN + lean_extra))
		# Chained hand to hand round the seal while it holds.
		if ring_falls < 0.0 and n > 1:
			var next_row: Array = ring_kit[(k + 1) % n]
			if not bool(next_row[3]) and clock >= float(next_row[2]) - 0.15:
				var nb: Vector3 = next_row[0] as Vector3
				if at.distance_squared_to(nb) < 100.0:
					_draw_chain_span(at + Vector3(0.0, 1.35, 0.0), nb + Vector3(0.0, 1.35, 0.0))


func _draw_chain_span(from: Vector3, to: Vector3) -> void:
	var along := to - from
	if along.length_squared() < 0.01:
		return
	var z := along.normalized()
	var up := Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT
	for j in RING_CHAIN_LINKS:
		var u := (float(j) + 0.5) / float(RING_CHAIN_LINKS)
		var p := from.lerp(to, u) - Vector3(0.0, sin(u * PI) * 0.28, 0.0)
		cast.place("link", Transform3D(Basis.looking_at(z, up) * Basis(Vector3.BACK, PI * 0.5 * (j % 2)) * Basis.from_scale(Vector3.ONE * 1.75), p))


func _draw_boss() -> void:
	var yaw := _yaw()
	var at12 := floorf(clock * 12.0) / 12.0
	var turn := Basis(Vector3.RIGHT, -0.62) * Basis(Vector3.UP, yaw)
	var bob := Vector3(0.0, 0.05 if state == WARD1_ROLL and frame(rolled, 2.0, 2) else 0.0, 0.0)
	var scale_by := Basis.from_scale(Vector3.ONE * BIG)
	var tip := 0.0
	if over or state == DIE:
		tip = 0.28 if _split else 0.10 * sin(at12 * 40.0)
	elif state == WARD1_EXHAUSTED:
		tip = 0.18
	if clock - _tolled < 0.16 and not UiKit.reduce_motion():
		bob.y = 0.32 if clock - _tolled < 1.0 / 12.0 else 0.12
	var hit_flash := heart != null and is_instance_valid(heart) and heart.infection.flashing(Run.now_ms())
	var frame_xf := Transform3D(turn * Basis(Vector3.BACK, tip) * scale_by, position + bob)
	cast.place("cart", frame_xf, state == WARD1_EXHAUSTED and hit_flash)
	for k in 4:
		if _split and k == 1:
			continue
		cast.place("wheel", frame_xf * Transform3D(Basis(Vector3.RIGHT, floorf(rolled / 0.8 * 2.2) / 2.2), Works.WHEELS[k]))
	var shown := roundf(swing * 10.0) / 10.0
	if (over or state == DIE) and not _split:
		shown = sin(at12 * 30.0) * 0.6
	if not _split:
		var bell_pose := "bell_split" if cracked else "bell_spent" if state == WARD1_EXHAUSTED else "bell"
		cast.place(bell_pose, frame_xf * Transform3D(Basis(Vector3.RIGHT, shown) * Basis.from_scale(bell_scale(clock - _tolled)), Works.BELL_AT), state == WARD1_EXHAUSTED and hit_flash)
	else:
		_draw_fallen()
	for s in souls:
		if s == heart:
			continue
		match s.role:
			"ringer":
				_draw_ringer(s, frame_xf, shown)
			"pull":
				if state == WARD1_EXHAUSTED and not over:
					# Spent on their knees in their own black and bone, not the Church's cape.
					put(s, "pull_spent")
				else:
					put(s, "pull%d" % (frame(rolled + s.post.x * 0.2, 1.6) if state == WARD1_ROLL else 1) if not over else "pull0")
			"seal_penitent":
				_draw_seal_penitent(s, frame_xf, shown)
	if state != WARD1_CLIMB and state != LULL and ward == 1 and not over:
		for s in living("pull"):
			cast.bar("rope", s.global_position + Vector3(0.0, 1.5, 0.2), frame_xf * Vector3(s.post.x * 0.9, 1.05, Works.TEAM_AT), 0.09)


func _draw_ringer(s: Soul, xf: Transform3D, shown: float) -> void:
	if s.dead >= 0.0:
		put(s, "")
		return
	if over or ward > 1:
		return
	var rope_top := xf * (Works.BELL_AT + Vector3(0.0, -0.2 - 0.3 * shown, -1.15))
	var flash := s.infection.flashing(Run.now_ms())
	# The street Bell's ringer (bell_meshes.gd), drawn as large on the cart.
	var big := Basis.from_scale(Vector3.ONE * SIZE / BIG * BellMeshes.BIGGER)
	if state == WARD1_CLIMB:
		var t := 1.0 - clampf(left / maxf(0.1, WARD1_CLIMB_TIME / haste()), 0.0, 1.0)
		if t < 0.35:
			put(s, "pull%d" % frame(clock, 8.0))
			cast.bar("rope", rope_top, xf * (RINGER_AT + Vector3(0.1, 1.6, 0.5)), 0.10)
		else:
			# Up the back of the cart hand over hand.
			var climb := "ringer_hang%d" % frame(clock, 4.0, 2)
			var him := xf * Transform3D(big, RINGER_AT + Vector3(0.0, -1.1 * (1.0 - (t - 0.35) / 0.65), -0.9 * (1.0 - t)))
			cast.place(climb, him, flash)
			cast.bar("rope", rope_top, him * BellMeshes.grip(climb), 0.10)
		return
	var pose := "ringer_haul"
	match state:
		WARD1_ROLL:
			pose = "ringer_wait%d" % frame(clock, 1.2, 2)
		WARD1_WIND:
			pose = "ringer_reach" if shown > 0.15 else "ringer_haul" if shown > -0.2 else "ringer_down"
		WARD1_HANG:
			pose = "ringer_drop" if left > WARD1_HANG_TIME * 0.75 else "ringer_hang%d" % frame(clock, 2.0, 2)
	var hang := Vector3(0.12 * sin(floorf(clock * 6.0)), 0.2 if pose.begins_with("ringer_hang") else 0.0, 0.0) if state == WARD1_HANG else Vector3.ZERO
	var him_xf := xf * Transform3D(big, RINGER_AT + hang)
	cast.place(pose, him_xf, flash)
	cast.bar("rope", rope_top, him_xf * BellMeshes.grip(pose), 0.10)


func _draw_seal_penitent(s: Soul, xf: Transform3D, shown: float) -> void:
	if s.dead >= 0.0:
		put(s, "")
		return
	if over:
		return
	if s == active_penitent and penitent_at_cart:
		var rope_top := xf * (Works.BELL_AT + Vector3(0.0, -0.2 - 0.3 * shown, -1.15))
		# Hauling on the rope as the ringer did (bell_meshes.gd), drawn as the penitent he is.
		var pose := "ringer_down" if frame(clock, 3.0, 2) else "ringer_haul"
		var flash := s.infection.flashing(Run.now_ms())
		var at := Vector3(0.0, 0.0, RINGER_AT.z)
		var him := xf * Transform3D(Basis.from_scale(Vector3.ONE * PENITENT_SIZE / BIG), at)
		cast.place(pose, him, flash)
		cast.bar("rope", rope_top, him * BellMeshes.grip(pose), 0.10)
		return
	put(s, "pull%d" % frame(clock, 8.0))


func _draw_fallen() -> void:
	var side := _down_dir.cross(Vector3.UP).normalized()
	var r := 1.45 * BIG
	var turned := floorf(minf(_rolling, ROLL_FALL_TIME) * 8.0) / 8.0 * 3.2
	var land := clampf((_fell - 0.75) / 0.2, 0.0, 1.0)
	var lying := Basis(side, Vector3.UP, side.cross(Vector3.UP)) * Basis(Vector3.BACK, PI * 0.5)
	var spin_b := Basis(side, -turned)
	var xf := Transform3D(Basis(Vector3.RIGHT, -0.2) * spin_b * lying * Basis.from_scale(Vector3.ONE * BIG), _down + Vector3(0.0, lerpf(3.0, r, land), 0.0) + side * 1.4 * BIG)
	cast.place("bell_split", xf)
