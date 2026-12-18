extends "res://scripts/modes/endless/church/sealed_fight.gd"
## The Inquisitor, sealed (docs/plan/contrast-and-pressure.md, Decisions 14 and 15):
## the Plague Pits' Area end boss, fought in three Wards inside a ring of his own
## stakes in the enemy ink, round his pyre at the middle of the seal.
##   Ward I, the Crosses: crosses burn across the seal, their arms out to the stakes,
##     and he throws his chain at the Lead Rat and hauls it to his pyre. Outrun the
##     chain or bite through its links and he goes down on his knees; three times,
##     and he stands exhausted to be bitten until Ward I empties.
##   Lull (~10 s): the condemned break from the stakes and flee across the ring.
##   Ward II, the Pits: fire runs along the trenches across the square (the Pits'
##     own, or two or three he lays himself, marked in the enemy ink), and he throws
##     two chains at once, one at the Lead Rat and one into a knot of the Colony,
##     which he drags to the pyre to burn. Break five chains: exhausted again.
##   Lull: the condemned flee again.
##   Ward III, the Auto-da-fe: the stakes of the seal light and the ring steps
##     inward; crosses fall in a lattice, the gaps shown first; the chains come
##     quicker. At the fourth and last kneel he burns on his own pyre.
## Fire (trenches, the stepping ring, the pyre) wounds by dwell, one whole wound a
## tick (colony.gd single_wounds); the crosses are Church light, as the other
## sealed fights' blows. Built on church/sealed_fight.gd (seal, framing view,
## Colony shield, lull, blows, bot).

# ------------------------------------------------------------------ tuning
## Him, his pyre and his stakes.
const PrintedMark := preload("res://scripts/modes/endless/church/printed_mark.gd")
## Drawn as the street Inquisitor is (inquisitor_meshes.gd).
const Meshes := preload("res://scripts/modes/endless/church/inquisitor_meshes.gd")
const DROPPED_AT := Vector3(1.8, 0.05, 1.3)
const DROPPED_TURN := -PI * 0.5 + 0.25
const BIG := 3.1                # as the street Inquisitor (inquisitor.gd): a boss at the Church's view
const STAND_R := 3.6              # he keeps his pyre between him and the Lead Rat
const WALK := 2.8
const ENTER_TIME := 2.0
const DYING := 5.4
const STAKES := 24
const STAKE_SIZE := 0.95
const BOUND := [8, 6, 0]          # condemned bound to the stakes in each Ward
const PYRE_R := 3.1 * MARK
const PYRE_REACH := 1.9           # dragged this near the pyre, it takes
const PYRE_BURN := 2.4
const PYRE_FLING := 3.5           # metres the flare throws the swarm as the pyre takes
const PYRE_STAKE := 1.25

## The chain (per Ward).
const CHAIN_WARN := [1.7, 1.55, 1.25]
const CHAIN_FIRST := [4.2, 3.0, 3.4]
const CHAIN_GAP := [5.5, 6.0, 4.2]
const DRAG := [3.8, 4.1, 4.5]     # metres a second, hand over hand
const STRETCH := [4.2, 4.6, 5.0]  # metres past its length before it breaks
const GRIP := 0.75                # one pull and a new grip
const PULL := 0.48
const HELD_AT_LEAST := 0.6
const HAUL_MOST := 9.0
const LINKS := 3
const LINK_CAP := 40.0           # the most a link's meter climbs in a second
const LINK_HALF := 12.0           # half of it at this bite rate: a thin Colony bites slower
const LINK_CLEANSE := 4.0
const LANE_HALF := 0.8 * MARK
const KNOT_R := 2.6
const KNOT_MOST := 16
const KNOT_LEAST := 4
const KNOT_CLEAR := 4.5           # the knot is never round the Lead Rat itself
const KNOT_DRAG := 2.5
const KNOT_BURN := 1.4
const KNEEL_TIME := 2.2
const KNEEL_SHORT := 1.1
const REEL_TIME := 1.4

## Ward I: the Crosses.
const WARD1_CHAINS := 3
const WARD1_SHARE := 7.0          # % of the bar per chain broken; the rest of layer 1 exhausted
const CROSS_EVERY := 4.6
const CROSS_WARN := 2.2
const CROSS_BURN := 1.1
const CROSS_HALF := 1.2 * MARK
const CROSS_STAFF := 1.7

## Ward II: the Pits.
const WARD2_BREAKS := 5
const WARD2_SHARE := 4.6
const TRENCH_EVERY := 6.4
const TRENCH_WARN := 2.2
const FIRE_RUN := 9.0             # metres a second the fire runs along a trench
const FIRE_HOLD := 2.2            # seconds a stretch of trench burns once lit
const TRENCH_LEAST := 6.0
const TRENCH_HALF := 1.1 * MARK

## Ward III: the Auto-da-fe.
const WARD3_BREAKS := 4
const RING_STEPS := 3
const RING_STEP_TO := 0.62        # of the seal he began with
const STEP_EVERY := 8.5
const STEP_WARN := 2.1
const STEP_BURN := 1.3
const STEP_MOVE := 0.9
const LATTICE_EVERY := 6.8
const LATTICE_GAP_SHOW := 0.8
const LATTICE_WARN := 1.7
const LATTICE_BURN := 1.0
const LATTICE_SPACE := 6.6 * MARK
const LATTICE_HALF := 1.2 * MARK
const LATTICE_GAPS := 4
const LATTICE_GAP_MARK := 2.3 * MARK

## Exhausted.
const EXHAUSTED_TIME := 14.0
const IDLE_GAP := 5.0

## Fire by dwell, whole wounds.
const FIRE_TICK := 0.15
const FIRE_WOUND_EVERY := 0.4

## Damage & attrition (shares of Lead Rat max_health, shielded by church/shield.gd).
const WOUND := {"cross": 0.48, "lattice": 0.50, "chain_lane": 0.0, "trench": 0.36, "ring_band": 0.40, "pyre": 0.38}
const CEILING := {"cross": 0.055, "lattice": 0.07, "chain_lane": 0.04}
const FIRE := ["trench", "ring_band", "pyre"]

enum { ENTER, FIGHT, KNEEL, EXHAUSTED, LULL, DIE }


## One throw of his chain: at the Lead Rat, or into a knot of the Colony.
class Chain extends RefCounted:
	var on_lead := true
	var blow: RefCounted              # its lane while it flies (a sealed_fight Blow)
	var aim := Vector3.ZERO           # the knot it is thrown at
	var hooked := -1.0                # seconds held; below 0 while it flies
	var end := Vector3.ZERO
	var length := 0.0
	var drag := 4.0
	var stretch := 4.0
	var links: Array[Node3D] = []
	var lured: Array[int] = []
	var burning := -1.0               # seconds its catch has burned on the pyre
	var broke := ""                   # "outrun" or "bitten", handled in step
	var over := false
	var thrown := 0.0


var state := ENTER
var act := ""                     # "", "raise", "strike", "cast", "reel"
var act_left := 0.0
var chains: Array[Chain] = []
var progress := 0                 # chains broken in this Ward
var chains_broken := 0
var saw_two := false
var ring_start := 0.0
var ring_steps := 0
var lattices := 0
var trench_runs := 0
var trenches: Array = []          # [a: Vector3, b: Vector3, half: float]
var trenches_given := false
var fallback_used := false
var _trench_marks: Array = []
var _next_trench := 0
var _ring_to := -1.0
var _stakes_t := 0.0
var _cross_t := 0.0
var _chain_t := 0.0
var _trench_t := 0.0
var _step_t := 0.0
var _lattice_t := 0.0
var _idle_t := 0.0
var _thrown_open := false
var _exhausted_shrugged := false
var _gap_rings := {}
var _fire_dwell := {}
var _fire_t := 0.0
var _flame_t := 0.0
var _pyre_mark: Light.Patch
var _pyre_flare := 0.0
var _die_from := Vector3.ZERO
var _pyre_on := false
var _burnt := false
var _strides := 0.0
var _hit := 0.0
# Drawn only: what he was last drawn as and where, and when the act drawn began, how long it was
# to last, and what was left of it.
var _drawn := "inq_bide"
var _drawn_xf := Transform3D()
var _drawn_act := ""
var _act_from := 0.0
var _act_long := 1.0
var _act_was := 0.0
var _trace := "--church-trace" in OS.get_cmdline_user_args()
var _trace_t := 0.0


func begin() -> void:
	left = ENTER_TIME
	heart = add_soul("inquisitor", 1.0, "cone", position)
	heart.size = BIG
	heart.infection.cleanse_rate = 0.0
	heart.infection.bitten.connect(func(_c: float) -> void: _hit = 0.12)
	_set_heart_open(false)
	var free: Vector2 = colony.nav.resolve_xy(Vector2(position.x, position.z))
	position = Vector3(free.x, 0.0, free.y)
	heart.global_position = position
	heart.yaw = atan2(heading.x, heading.z)
	square = position
	ring_at = position
	_init_sealed_rec(&"inquisitor_end", {
		"chains_thrown": 0, "chains_hooked": 0, "chains_broken": 0, "chains_outrun": 0, "chains_bitten": 0,
		"chains_burned": 0, "knots": 0, "pyre_burns": 0, "trenches_given": 0, "trenches_laid": 0,
		"trench_runs": 0, "ring_steps": 0, "lattices": 0, "fire_wounds": 0, "fire_kills": 0, "lead_by": {}, "bite_secs": 0.0,
	})


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


func _ring_dist(p: Vector3) -> float:
	return Vector2(p.x - ring_at.x, p.z - ring_at.z).length()


func _ward_goal() -> int:
	return WARD1_CHAINS if ward == 1 else WARD2_BREAKS if ward == 2 else WARD3_BREAKS


func _stand_spot() -> Vector3:
	var spot := ring_at + _dir(_lead_angle(ring_at) + PI) * STAND_R
	var free: Vector2 = colony.nav.resolve_xy(Vector2(spot.x, spot.z))
	return Vector3(free.x, 0.0, free.y)


func _hand() -> Vector3:
	return position + Basis(Vector3.RIGHT, -LEAN) * (Basis(Vector3.UP, heart.yaw) * Vector3(0.0, 1.45, 0.55) * BIG)


func _lead_chain() -> Chain:
	for c in chains:
		if c.on_lead and not c.over:
			return c
	return null


func _hooked_count() -> int:
	var n := 0
	for c in chains:
		if c.hooked >= 0.0 and not c.over and c.burning < 0.0:
			n += 1
	return n


# ------------------------------------------------------------------ boss bar & Ward hooks
func raid_open() -> bool:
	return state == EXHAUSTED and not shrug.active


func raid_pose(warded: bool) -> void:
	if over:
		return
	if warded:
		_begin_lull()
	elif ward < 3:
		_begin_ward(ward + 1)


func bar_warded() -> bool:
	if over or state == EXHAUSTED:
		return false
	return state != ENTER


func bar_caption() -> String:
	if over or state == ENTER or state == EXHAUSTED:
		return ""
	if state == LULL:
		return "Condemned  %d/%d" % [lull_eaten, maxi(1, lull_heads)]
	return "Chains  %d/%d" % [progress, _ward_goal()]


# ------------------------------------------------------------------ main tick
func step(delta: float) -> void:
	_beat += delta
	_hit = maxf(0.0, _hit - delta)
	if ring_falls >= 0.0:
		ring_falls += delta
	if over or state == DIE:
		_step_blows(delta)
		_step_fire(delta)
		_come_down(delta)
		_flames(delta)
		return
	_set_heart_open(state == EXHAUSTED)
	left -= delta
	_steer_blows()
	_step_blows(delta)
	_step_fire(delta)
	_step_chains(delta)
	if sealed:
		_step_ring(delta)
		_hold_ring(delta)
	match state:
		ENTER:
			_step_enter(delta)
		FIGHT:
			_step_fight(delta)
		KNEEL:
			if left <= 0.0:
				state = FIGHT
				act = ""
		EXHAUSTED:
			_step_exhausted(delta)
		LULL:
			_step_lull(delta)
	_walk(delta)
	heart.global_position = position
	_mark_pyre()
	_flames(delta)
	_trace_t -= delta
	if _trace and _trace_t <= 0.0:
		_trace_t = 2.0
		var near := 0
		if colony.sim != null:
			for p: Vector3 in colony.sim.rat_positions(false):
				if _flat(p).distance_to(position) < 4.0:
					near += 1
		print("INQ_TRACE t=%.1f ward=%d state=%d act=%s progress=%d bar=%.1f open=%s shrug=%s boss=(%.1f,%.1f) lead=(%.1f,%.1f) d=%.1f ring=%.1f colony=%d near=%d chains=%d blows=%d dodging=%s blocked=%s" % [
			_now(), ward, state, act, progress, heart.infection.value, str(raid_open()), str(shrug.active), position.x, position.z,
			lead.global_position.x, lead.global_position.z, _flat(lead.global_position).distance_to(position), ring_r,
			colony_size(), near, chains.size(), blows.size(), str(dodging), str(colony.nav.is_blocked_xy(position.x, position.z))])


func _walk(delta: float) -> void:
	if state == DIE or not sealed and state != ENTER:
		return
	var hauling := _hooked_count() > 0
	var face := _lead_angle()
	if hauling:
		for c in chains:
			if c.hooked >= 0.0 and not c.over:
				var off := _flat(c.end - position)
				face = atan2(off.z, off.x)
				break
	var look := _dir(face)
	heart.yaw = lerp_angle(heart.yaw, atan2(look.x, look.z), 1.0 - exp(-7.0 * delta))
	if hauling or state in [KNEEL, EXHAUSTED] or act == "strike":
		return
	var goal := _stand_spot() if sealed else ring_at
	var off := _flat(goal - position)
	var far := off.length()
	if far > 0.25:
		var pace := WALK * haste() * (1.6 if far > 6.0 else 1.0)
		var moved := minf(far, pace * delta)
		position += off / far * moved
		_strides += moved


# ------------------------------------------------------------------ arrival & seal hooks
func _seal_group() -> String:
	return "inquisitor_end"


func _step_enter(delta: float) -> void:
	_hold_enter(delta)
	if left <= 0.0:
		_seal()


func _on_seal_place() -> void:
	position = _stand_spot()
	heart.global_position = position


func _on_seal_burst() -> void:
	for k in 18:
		church.bits.spear(position + Vector3(0.0, 1.4, 0.0), TAU * float(k) / 18.0, dice.randf_range(5.0, 10.0), 0.32)
	InkEffects.play(get_tree(), &"stomp", position)


func _build_ring_kit() -> void:
	# Seal the square with his own kit: a ring of stakes, the condemned bound to some.
	var from := _lead_angle(ring_at)
	for k in STAKES:
		var a := TAU * float(k) / float(STAKES)
		var turn := fposmod(a - from, TAU) / TAU
		# [angle, lands_at, bound]
		ring_kit.append([a, clock + 0.15 + 0.85 * minf(turn, 1.0 - turn) * 2.0, k % 3 == 0])


func _on_sealed() -> void:
	ring_start = ring_r
	_begin_ward(1)


func _begin_ward(n: int) -> void:
	if n > 1:
		ward = n
		wards_seen.append(n)
		(rec["wards"] as Array).append([n, snappedf(_now(), 0.1), -1.0])
	state = FIGHT
	act = ""
	progress = 0
	_thrown_open = false
	_set_heart_open(false)
	_chain_t = float(CHAIN_FIRST[ward - 1])
	_cross_t = 1.2
	_stakes_t = 3.0
	_trench_t = 1.0
	_step_t = 1.6
	_lattice_t = 5.2
	if ward == 2:
		lay_trenches()
	elif ward == 3:
		_clear_trench_marks()
	if ward > 1:
		shake(0.6)
		InkEffects.play(get_tree(), &"stomp", position)
		for k in 12:
			church.bits.spear(position + Vector3(0.0, 2.6, 0.0), TAU * float(k) / 12.0, 6.0, 0.3)


# ------------------------------------------------------------------ the Ward's patterns
func _step_fight(delta: float) -> void:
	# Leave the walk out between stakes free of a forced haul.
	act_left -= delta
	if act_left <= 0.0 and act in ["raise", "strike", "reel"]:
		if act == "raise" and _has_blow("stakes"):
			act = "strike"
			act_left = 0.5
		else:
			act = ""
	if _has_blow("stakes"):
		return
	_stakes_t -= delta
	if _stakes_t <= 0.0 and chains.is_empty() and blows.is_empty():
		act = "raise"
		cast_holy("stakes", lead.global_position, to_lead())
		act_left = blows.back().warn
		_stakes_t = 15.0
		return
	if chains.is_empty():
		if _thrown_open:
			_thrown_open = false
			_chain_t = float(CHAIN_GAP[ward - 1]) / haste()
		_chain_t -= delta
	match ward:
		1:
			_cross_t -= delta
			if _cross_t <= 0.0:
				_cross_volley(3 if progress == 2 and chains.is_empty() else 2)
				_cross_t = CROSS_EVERY / haste() * (1.3 if not chains.is_empty() else 1.0)
		2:
			_trench_t -= delta
			if _trench_t <= 0.0:
				_fire_trenches(2)
				_trench_t = TRENCH_EVERY / haste()
		3:
			_step_t -= delta
			if _step_t <= 0.0 and ring_steps < RING_STEPS and _ring_to < 0.0 and not _has_blow("ring_band"):
				_ring_step()
				_step_t = STEP_EVERY / haste()
			_lattice_t -= delta
			if _lattice_t <= 0.0:
				if _has_blow("ring_band", true):
					_lattice_t = 0.6
				else:
					_lattice()
					_lattice_t = LATTICE_EVERY / haste()
	if chains.is_empty() and _chain_t <= 0.0:
		_throw_chains()


func _has_blow(kind: String, warned_only := false) -> bool:
	for b in blows:
		if b.kind == kind and (not warned_only or not b.live()):
			return true
	return false


## Crosses burn across the seal: each a staff he plants, its arms of light out to the stakes.
func _cross_volley(n: int) -> void:
	act = "raise"
	act_left = CROSS_WARN / haste()
	var w := CROSS_WARN / haste()
	var here := _flat(lead.global_position)
	var vel: Vector3 = lead.velocity
	var ahead := defence.target(here + _flat(vel).limit_length(6.0) * 0.45)
	var mid := _colony_middle(here)
	var turn := dice.randf_range(0.0, PI * 0.5)
	for k in n:
		var at := ahead
		if n == 3:
			# March three crosses across the Colony, one lit at a time.
			at = mid.lerp(ahead, 0.5) + _dir(turn + PI * 0.25) * ((k - 1) * 5.0)
		elif k > 0:
			var across := _dir(turn + PI * 0.25)
			at = mid.lerp(ahead, 0.3) + across * (5.0 if dice.randf() < 0.5 else -5.0)
		at = _inside(at, 3.0)
		# Each stood up the page as the Church draws its crosses, leaned a little either way, never
		# turned to an X (beta 3, the owner).
		_cast_cross(at, (turn - PI * 0.25) * 0.25 * (1.0 if k % 2 == 0 else -1.0), w + (CROSS_BURN + 0.12 if n == 3 else 0.3) * float(k))


func _inside(at: Vector3, margin: float) -> Vector3:
	var off := _flat(at - ring_at)
	var room := maxf(0.0, ring_r - margin)
	if off.length() > room:
		off = off.normalized() * room
	var free: Vector2 = colony.nav.resolve_xy(Vector2(ring_at.x + off.x, ring_at.z + off.z))
	return Vector3(free.x, 0.0, free.y)


func _cast_cross(at: Vector3, angle: float, warn: float) -> Blow:
	var b := _new_blow("cross", "cross", warn, CROSS_BURN)
	b.at = at
	b.angle = angle
	b.half = CROSS_HALF
	for k in 4:
		var d := _dir(angle + PI * 0.5 * float(k))
		var reach := _to_ring_edge(at, d, ring_r) * MARK
		b.lanes.append([at, d, reach])
		b.patches.append(PrintedMark.new(self, Light.LANE, at, d, Vector2(reach, CROSS_HALF)))
	return b


## The fire runs along the trenches: the Pits' own, or those he lays across the seal.
func lay_trenches(given: Array = []) -> void:
	_clear_trench_marks()
	trenches.clear()
	var source: Array = given
	if source.is_empty() and game != null and game.has_method("pits_trenches"):
		var raw: Variant = game.call("pits_trenches")
		if raw is Array:
			source = raw as Array
	for seg_v: Variant in source:
		if not (seg_v is Dictionary):
			continue
		var seg: Dictionary = seg_v
		var av: Variant = seg.get("a")
		var bv: Variant = seg.get("b")
		if not (av is Vector3) or not (bv is Vector3):
			continue
		var clip := _clip_to_ring(av as Vector3, bv as Vector3, ring_r - 0.3)
		if clip.is_empty():
			continue
		var half := maxf(TRENCH_HALF, (float(seg.get("width", 1.4)) * 0.5 + 0.5) * MARK)
		trenches.append([clip[0], clip[1], half])
	trenches_given = trenches.size() >= 2
	if not trenches_given:
		trenches.clear()
		_fallback_trenches()
	fallback_used = not trenches_given
	rec["trenches_given"] = trenches.size() if trenches_given else 0
	rec["trenches_laid"] = 0 if trenches_given else trenches.size()
	_next_trench = 0
	for t: Array in trenches:
		var a: Vector3 = t[0]
		var e: Vector3 = t[1]
		if position.distance_to(e) < position.distance_to(a):
			var swap := a
			a = e
			e = swap
		var along := e - a
		var mark := light.open_holy(Light.LANE, a, along.normalized(), Vector2(along.length() * MARK, float(t[2])), 2)
		mark.warn(0.16)
		_trench_marks.append(mark)


func _clip_to_ring(a: Vector3, b: Vector3, r: float) -> Array:
	var d := _flat(b - a)
	var span := d.length()
	if span < 0.1:
		return []
	var u := d / span
	var o := _flat(a - ring_at)
	var bb := o.dot(u)
	var disc := bb * bb - (o.length_squared() - r * r)
	if disc <= 0.0:
		return []
	var s := sqrt(disc)
	var t0 := maxf(0.0, -bb - s)
	var t1 := minf(span, -bb + s)
	if t1 - t0 < TRENCH_LEAST:
		return []
	return [_flat(a) + u * t0, _flat(a) + u * t1]


func _fallback_trenches() -> void:
	var u := _dir(dice.randf_range(0.0, PI))
	var n := Vector3(-u.z, 0.0, u.x)
	var r := ring_r - 0.3
	for off: float in [-0.42, 0.42]:
		_add_chord(n * (off * r), u, r)
	_add_chord(u * (0.6 * r), n, r)


func _add_chord(offset: Vector3, dir: Vector3, r: float) -> void:
	var d := offset.length()
	if d >= r - 1.0:
		return
	var half_span := sqrt(r * r - d * d)
	var mid := _flat(ring_at) + offset
	trenches.append([mid - dir * half_span, mid + dir * half_span, TRENCH_HALF])


func _clear_trench_marks() -> void:
	for p: Light.Patch in _trench_marks:
		p.close()
	_trench_marks.clear()


func _fire_trenches(n: int) -> void:
	if trenches.is_empty():
		return
	act = "strike"
	act_left = 0.9
	for k in mini(n, trenches.size()):
		var t: Array = trenches[_next_trench % trenches.size()]
		_next_trench += 1
		_cast_trench(t, (TRENCH_WARN + 0.45 * float(k)) / haste())
	trench_runs += 1
	rec["trench_runs"] = trench_runs


func _cast_trench(t: Array, warn: float) -> Blow:
	var a: Vector3 = t[0]
	var e: Vector3 = t[1]
	if position.distance_to(e) < position.distance_to(a):
		var swap := a
		a = e
		e = swap
	var along := e - a
	var span := maxf(0.5, along.length()) * MARK
	var u := along.normalized()
	var speed := FIRE_RUN * haste()
	var b := _new_blow("trench", "trench", warn, span / speed + FIRE_HOLD)
	b.at = a
	b.half = float(t[2])
	b.speed = speed
	b.lanes.append([a, u, span])
	b.patches.append(light.open_holy(Light.LANE, a, u, Vector2(span, b.half), 3))
	return b


## The stakes of the seal light, and the ring steps inward.
func _ring_step() -> Blow:
	var stride := ring_start * (1.0 - RING_STEP_TO) / float(RING_STEPS)
	var b := _new_blow("ring_band", "ring_band", STEP_WARN / haste(), STEP_BURN)
	b.at = ring_at
	b.r_from = ring_r
	b.r_to = ring_r - stride
	var p := light.open_holy(Light.RING, ring_at, Vector3.RIGHT, Vector2(ring_r - stride * 0.5, (stride * 0.5 + 0.4) * MARK), 4)
	p.gaps(0, [])
	b.patches.append(p)
	act = "raise"
	act_left = b.warn
	return b


func _step_ring(delta: float) -> void:
	if _ring_to < 0.0:
		return
	var stride := ring_start * (1.0 - RING_STEP_TO) / float(RING_STEPS)
	ring_r = move_toward(ring_r, _ring_to, stride / STEP_MOVE * delta)
	if ring_r <= _ring_to + 0.001:
		ring_r = _ring_to
		_ring_to = -1.0


## Crosses fall in a lattice across the seal; the gaps are shown first.
func _lattice() -> Blow:
	# Its crosses stand up the page, leaned at most 11 degrees: turned further they read as an X.
	var angle := (dice.randf_range(0.0, PI * 0.5) - PI * 0.25) * 0.25
	var u := _dir(angle)
	var v := Vector3(-u.z, 0.0, u.x)
	var arm := LATTICE_SPACE * 0.5
	var origin := _flat(ring_at) + u * dice.randf_range(-0.5, 0.5) * LATTICE_SPACE + v * dice.randf_range(-0.5, 0.5) * LATTICE_SPACE
	var nodes: Array[Vector3] = []
	var n := ceili(ring_r / LATTICE_SPACE) + 1
	for i in range(-n, n + 1):
		for j in range(-n, n + 1):
			var p := origin + u * (float(i) * LATTICE_SPACE) + v * (float(j) * LATTICE_SPACE)
			if _ring_dist(p) > ring_r - 0.5:
				continue
			nodes.append(p)
	if nodes.size() < 3:
		return null
	var w := (LATTICE_GAP_SHOW + LATTICE_WARN) / haste()
	# One gap within the Lead Rat's reach, the rest spread across the seal.
	var here := _flat(lead.global_position)
	var reach := maxf(3.0, (w - 0.4) * float(lead.max_speed) * 0.55)
	var gaps: Array[Vector3] = []
	var first := -1
	var best := INF
	for k in nodes.size():
		var d := nodes[k].distance_to(here)
		if d < best and d <= reach:
			best = d
			first = k
	if first < 0:
		for k in nodes.size():
			var d := nodes[k].distance_to(here)
			if d < best:
				best = d
				first = k
	gaps.append(nodes[first])
	var order: Array[int] = []
	for k in nodes.size():
		order.append(k)
	for k in range(order.size() - 1, 0, -1):
		var j := dice.randi_range(0, k)
		var swap := order[k]
		order[k] = order[j]
		order[j] = swap
	for k in order:
		if gaps.size() >= mini(LATTICE_GAPS, nodes.size() - 1):
			break
		var p := nodes[k]
		var spread := true
		for g in gaps:
			if g.distance_to(p) < LATTICE_SPACE * (1.9 if nodes.size() >= 8 else 0.95):
				spread = false
				break
		if spread:
			gaps.append(p)
	# A central first gap can leave every other node inside the preferred
	# spacing on a small grid. Keep a second escape and at least one cross.
	if gaps.size() == 1 and mini(LATTICE_GAPS, nodes.size() - 1) >= 2:
		var farthest := nodes[0]
		for p in nodes:
			if p.distance_squared_to(gaps[0]) > farthest.distance_squared_to(gaps[0]):
				farthest = p
		gaps.append(farthest)
	var b := _new_blow("lattice", "lattice", w, LATTICE_BURN)
	b.at = ring_at
	b.angle = angle
	b.half = LATTICE_HALF
	b.reach = arm
	for p in nodes:
		if not gaps.has(p):
			b.lanes.append(p)
	for g in gaps:
		b.gaps.append(g)
	var marks: Array[Light.Patch] = []
	for g in gaps:
		var ring := light.open_holy(Light.RING, g, Vector3.RIGHT, Vector2(LATTICE_GAP_MARK, 0.18 * MARK), 3)
		ring.gaps(0, [])
		ring.warn(1.0)
		marks.append(ring)
	_gap_rings[b.get_instance_id()] = marks
	lattices += 1
	rec["lattices"] = lattices
	act = "raise"
	act_left = w
	return b


## Per-frame telegraphs that move or come in stages: the chain's lane follows the
## Lead Rat; the lattice's crosses are drawn only once its gaps have been shown.
func _steer_blows() -> void:
	for c in chains:
		if c.hooked >= 0.0 or c.over:
			continue
		var b := c.blow as Blow
		if b == null or b.live():
			continue
		_aim_lane(c, b)
	for b in blows:
		if b.kind == "lattice" and b.patches.is_empty() and b.t >= LATTICE_GAP_SHOW / haste():
			var u := _dir(b.angle)
			for node: Variant in b.lanes:
				b.patches.append(PrintedMark.new(self, Light.CROSS, node as Vector3, u, Vector2(b.reach, b.half)))


# ------------------------------------------------------------------ the chain
func _throw_chains() -> void:
	_thrown_open = true
	act = "cast"
	var w := float(CHAIN_WARN[ward - 1]) / haste()
	act_left = w
	_cast_chain(true, w, Vector3.INF)
	rec["chains_thrown"] = int(rec["chains_thrown"]) + 1
	if ward == 2:
		var knot := _find_knot()
		if knot.is_finite():
			_cast_chain(false, w + 0.35, knot)
			rec["chains_thrown"] = int(rec["chains_thrown"]) + 1


func _cast_chain(on_lead: bool, warn: float, aim: Vector3) -> Chain:
	var c := Chain.new()
	c.on_lead = on_lead
	c.aim = aim if not on_lead else _flat(attack_point())
	var b := _new_blow("chain_lane", "chain_lane", warn, 0.15)
	b.half = LANE_HALF
	b.patches.append(PrintedMark.new(self, Light.LANE, _flat(_hand()), Vector3.RIGHT, Vector2(1.0, LANE_HALF)))
	c.blow = b
	_aim_lane(c, b)
	chains.append(c)
	return c


func _aim_lane(c: Chain, b: Blow) -> void:
	var from := _flat(_hand())
	var target := _flat(attack_point()) if c.on_lead else c.aim
	var off := target - from
	var far := off.length()
	var dir := off / far if far > 0.1 else _dir(heart.yaw)
	var reach := minf(far + 1.2, _to_ring_edge(from, dir, ring_r)) * MARK
	b.at = from
	b.lanes.clear()
	b.lanes.append([from, dir, reach])
	for p: Light.Patch in b.patches:
		p.put(from, dir, Vector2(reach, LANE_HALF))


func _find_knot() -> Vector3:
	if colony.sim == null:
		return Vector3.INF
	var ps: PackedVector3Array = colony.sim.rat_positions(false)
	if ps.size() < KNOT_LEAST:
		return Vector3.INF
	var here := _flat(lead.global_position)
	var every := maxi(1, ps.size() / 60)
	var dense := maxi(1, ps.size() / 240)
	var best := Vector3.INF
	var best_n := KNOT_LEAST - 1
	for i in range(0, ps.size(), every):
		var c := _flat(ps[i])
		if c.distance_to(here) < KNOT_CLEAR or _ring_dist(c) > ring_r - 2.5 or _ring_dist(c) < PYRE_R + 2.0:
			continue
		var n := 0
		for j in range(0, ps.size(), dense):
			if _flat(ps[j]).distance_squared_to(c) <= KNOT_R * KNOT_R:
				n += dense
		if n > best_n:
			best_n = n
			best = c
	return best


func _hook(c: Chain) -> void:
	if c.over:
		return
	var hand := _flat(_hand())
	if c.on_lead:
		if lead.is_dead:
			c.over = true
			return
		c.end = _flat(lead.global_position)
		c.drag = float(DRAG[ward - 1])
		c.stretch = float(STRETCH[ward - 1])
		GameFeel.hitstop(get_tree(), 0.08, 0.1, 2)
	else:
		var sim: ColonySim = colony.sim
		if sim == null:
			c.over = true
			return
		var caught: PackedInt32Array = sim.lure_adults(c.aim, c.aim, KNOT_R, KNOT_MOST)
		if caught.is_empty():
			c.over = true
			return
		for rid: int in caught:
			c.lured.append(rid)
		c.end = c.aim
		c.drag = KNOT_DRAG
		rec["knots"] = int(rec["knots"]) + 1
	c.hooked = 0.0
	c.thrown = 0.0
	c.length = hand.distance_to(c.end)
	_make_links(c)
	rec["chains_hooked"] = int(rec["chains_hooked"]) + 1
	shake(0.3)
	if _hooked_count() >= 2:
		saw_two = true


func _make_links(c: Chain) -> void:
	var health_mult := 1.0
	var hm: Variant = game.get("area_health_mult") if game != null else null
	if (hm is float or hm is int) and float(hm) > 0.0:
		health_mult = float(hm)
	for k in LINKS:
		var s := Soul.new("link", LINK_CAP / (1.0 + 0.12 * pilgrimage) / sqrt(health_mult))
		s.infection.cleanse_rate = LINK_CLEANSE
		s.infection.gain_half = LINK_HALF
		s.top_level = true
		add_child(s)
		s.global_position = _flat(_hand()).lerp(c.end, (float(k) + 1.0) / float(LINKS + 1))
		s.add_to_group("raid_quarry")
		s.infection.died.connect(_on_link_bitten.bind(c), CONNECT_ONE_SHOT)
		c.links.append(s)


func _on_link_bitten(c: Chain) -> void:
	if not c.over and c.broke == "" and c.burning < 0.0:
		c.broke = "bitten"


func _step_chains(delta: float) -> void:
	var broken: Array[Chain] = []
	for i in range(chains.size() - 1, -1, -1):
		var c := chains[i]
		if c.over:
			_free_chain(c)
			chains.remove_at(i)
			continue
		if c.broke != "":
			broken.append(c)
			chains.remove_at(i)
			continue
		if c.hooked < 0.0:
			continue
		c.hooked += delta
		c.thrown = minf(1.0, c.thrown + delta * 8.0)
		if c.on_lead:
			_haul_lead(c, delta)
		else:
			_haul_knot(c, delta)
		_place_links(c)
	for c in broken:
		_snap(c)
	for c in broken:
		if over or state in [EXHAUSTED, LULL, DIE]:
			break
		_chain_broken(c)


func _haul_lead(c: Chain, delta: float) -> void:
	if lead.is_dead:
		c.over = true
		return
	var hand := _flat(_hand())
	var lp := _flat(lead.global_position)
	var far := hand.distance_to(lp)
	c.end = lp
	c.length = minf(c.length, far + 0.25)
	var free_to_pull: bool = not lead.is_hidden and not (lead.movement != null and lead.movement.untouchable())
	if state == FIGHT and free_to_pull and fmod(c.hooked, GRIP) < PULL:
		var to := _flat(ring_at) - lp
		if to.length() > 0.2:
			lead.move_and_collide(to.normalized() * c.drag * haste() * delta)
	if far > c.length + c.stretch and c.hooked > HELD_AT_LEAST:
		c.broke = "outrun"
	elif lp.distance_to(_flat(ring_at)) < PYRE_REACH or c.hooked > HAUL_MOST:
		c.over = true
		rec["chains_burned"] = int(rec["chains_burned"]) + 1
		_light_pyre()
		lead.knockback(ring_at, 1.6)
		act = "reel"
		act_left = REEL_TIME / haste()


func _haul_knot(c: Chain, delta: float) -> void:
	var sim: ColonySim = colony.sim
	if sim == null:
		c.over = true
		return
	for j in range(c.lured.size() - 1, -1, -1):
		if not sim.has_rat(c.lured[j]):
			c.lured.remove_at(j)
	if c.lured.is_empty():
		c.over = true
		return
	var pyre := _flat(ring_at)
	if c.burning >= 0.0:
		c.burning += delta
		_hold_catch(c, pyre, 0.25, delta)
		if c.burning >= KNOT_BURN:
			c.over = true
			rec["chains_burned"] = int(rec["chains_burned"]) + 1
		return
	if state == FIGHT and fmod(c.hooked, GRIP) < PULL:
		var to := pyre - c.end
		if to.length() > 0.05:
			c.end += to.normalized() * minf(to.length(), c.drag * haste() * delta)
	_hold_catch(c, c.end, 1.0, delta)
	if c.end.distance_to(pyre) < PYRE_REACH or c.hooked > HAUL_MOST:
		c.burning = 0.0
		c.end = pyre
		_light_pyre()


func _hold_catch(c: Chain, at: Vector3, spread: float, delta: float) -> void:
	var sim: ColonySim = colony.sim
	var nav: NavField = colony.nav
	var n := maxi(1, c.lured.size())
	for k in c.lured.size():
		var rid := c.lured[k]
		var a := TAU * float(k) / float(n) + c.hooked * 1.3
		var slot := at + _dir(a) * (0.35 + 0.55 * fposmod(float(k) * 0.618, 1.0)) * spread
		sim.lure_goal(rid, slot)
		var rp := sim.rat_position(rid)
		if _flat(rp).distance_to(slot) > 1.1:
			var pulled := rp.lerp(slot, clampf(delta * 7.0, 0.0, 1.0))
			if nav != null:
				var safe: Vector2 = nav.resolve_xy(Vector2(pulled.x, pulled.z))
				pulled = Vector3(safe.x, 0.0, safe.y)
			sim.set_rat_position(rid, pulled)


func _place_links(c: Chain) -> void:
	var hand := _flat(_hand())
	for k in c.links.size():
		var s := c.links[k]
		if is_instance_valid(s):
			s.global_position = hand.lerp(c.end, (float(k) + 1.0) / float(LINKS + 1))


func _snap(c: Chain) -> void:
	var hand := _hand()
	for k in 12:
		var p := hand.lerp(c.end + Vector3(0.0, 0.4, 0.0), (float(k) + 0.5) / 12.0)
		church.bits.toss("link", p, Vector3(dice.randf_range(-3.0, 3.0), dice.randf_range(2.0, 6.0), dice.randf_range(-3.0, 3.0)), 1.4, 1.5, dice.randf_range(-9.0, 9.0))
	_free_chain(c)
	GameFeel.hitstop(get_tree(), 0.09, 0.1, 2)
	shake(0.5)
	if c.on_lead:
		lead.knockback(position, 0.6)


func _free_chain(c: Chain) -> void:
	c.over = true
	if colony != null and colony.sim != null:
		for rid in c.lured:
			colony.sim.release_lure(rid)
	c.lured.clear()
	for s in c.links:
		if is_instance_valid(s):
			if s.is_in_group("townsfolk"):
				s.remove_from_group("townsfolk")
			if s.is_in_group("raid_quarry"):
				s.remove_from_group("raid_quarry")
			s.queue_free()
	c.links.clear()
	var b := c.blow as Blow
	if b != null and not b.done:
		b.done = true
		for p: Light.Patch in b.patches:
			p.close()


func _chain_broken(c: Chain) -> void:
	chains_broken += 1
	progress += 1
	rec["chains_broken"] = chains_broken
	if c.broke == "outrun":
		rec["chains_outrun"] = int(rec["chains_outrun"]) + 1
	else:
		rec["chains_bitten"] = int(rec["chains_bitten"]) + 1
		rec["bite_secs"] = snappedf(float(rec["bite_secs"]) + c.hooked, 0.1)
	var goal := _ward_goal()
	var meter := heart.infection
	if ward == 3:
		if progress >= goal:
			_last_kneel()
			return
		meter.apply_direct((100.0 - meter.value) / float(goal - progress + 1))
	else:
		meter.apply_direct(WARD1_SHARE if ward == 1 else WARD2_SHARE)
		if progress >= goal:
			_enter_exhausted()
			return
	if over or state != FIGHT and state != KNEEL:
		return
	state = KNEEL
	left = KNEEL_SHORT if _hooked_count() > 0 else KNEEL_TIME
	InkEffects.play(get_tree(), &"stomp", position)


func _light_pyre() -> void:
	rec["pyre_burns"] = int(rec["pyre_burns"]) + 1
	_pyre_flare = PYRE_BURN
	for b in blows:
		if b.kind == "pyre" and not b.done:
			b.burn = maxf(b.burn, b.t - b.warn + PYRE_BURN)
			return
	var b := _new_blow("pyre", "pyre", 0.05, PYRE_BURN)
	b.at = _flat(ring_at)
	b.radius = PYRE_R
	b.patches.append(PrintedMark.new(self, Light.ROUND, ring_at, Vector3.RIGHT, Vector2(PYRE_R, 0.0)))
	# The flare throws the swarm off the faggots; what walks back in burns by dwell.
	# (The Lead Rat is thrown by its haul, after the flare has had it.)
	if colony.sim != null:
		colony.sim.knockback_circle(ring_at, PYRE_R + 0.6, PYRE_FLING, false, 0.0)
	for k in 10:
		church.bits.spear(ring_at + Vector3(0.0, 0.4, 0.0), TAU * float(k) / 10.0, PYRE_R * 1.4, 0.3)
	shake(0.5)


func _mark_pyre() -> void:
	var near := INF
	for c in chains:
		if c.hooked >= 0.0 and not c.over and c.burning < 0.0:
			near = minf(near, c.end.distance_to(_flat(ring_at)))
	if near < INF:
		if _pyre_mark == null:
			_pyre_mark = PrintedMark.new(self, Light.ROUND, ring_at, Vector3.RIGHT, Vector2(PYRE_R, 0.0))
		_pyre_mark.put(ring_at, Vector3.RIGHT, Vector2(PYRE_R, 0.0))
		_pyre_mark.warn(clampf(1.0 - (near - PYRE_REACH) / 9.0, 0.1, 1.0))
		danger(ring_at, PYRE_R, 0.6)
	elif _pyre_mark != null:
		_pyre_mark.close()
		_pyre_mark = null


# ------------------------------------------------------------------ kneeling, exhausted, the lull
func _enter_exhausted() -> void:
	if state == EXHAUSTED or state == LULL or over:
		return
	hush()
	state = EXHAUSTED
	act = ""
	left = EXHAUSTED_TIME
	_exhausted_shrugged = false
	_idle_t = IDLE_GAP
	raid.exhausted = EXHAUSTED_TIME
	raid.tune(true)
	_set_heart_open(true)
	colony.knockback_rats_in_circle(position, 3.6, 5.5, false, 0.0)
	InkEffects.play(get_tree(), &"topple", position)
	InkEffects.mark(get_tree(), &"crack", position, 0.3, 4.5, 16.0)
	shake(0.55)


func _step_exhausted(delta: float) -> void:
	raid.exhausted = maxf(0.0, raid.exhausted - delta)
	raid.tune(true)
	if left > 0.0:
		return
	if not _exhausted_shrugged and not shrug.active:
		_exhausted_shrugged = true
		begin_shrug(true, -1.0)
	if shrug.active:
		return
	# Still open to be bitten if the swarm hung back; he burns on, slower: a single
	# cross planted at his own feet, its arms turned off the Lead Rat's way to him,
	# so whoever bites him pays and the way in stays open. Never the trenches, whose
	# long fires would keep the swarm off him.
	_idle_t -= delta
	if _idle_t <= 0.0:
		_idle_t = IDLE_GAP / haste()
		act = "raise"
		act_left = CROSS_WARN / haste()
		# Keep the approach clear to the same corner of the crossing as
		# before. Turn about that corner so the arms stay upright and
		# the crossing still covers his feet, even on an axial approach.
		var way := _lead_angle()
		var diagonal := way + PI * 0.25
		var tilt := wrapf(diagonal, -PI * 0.25, PI * 0.25)
		var turn := clampf(tilt, -PI / 16.0, PI / 16.0)
		var shift := (_dir(way) - _dir(way + turn - tilt)) * CROSS_HALF * sqrt(2.0)
		_cast_cross(_inside(position + shift, 1.0), turn, CROSS_WARN / haste())


func _begin_lull() -> void:
	state = LULL
	act = ""
	_start_lull()
	if ward >= 2:
		_clear_trench_marks()


func _last_kneel() -> void:
	hush()
	var meter := heart.infection
	meter.apply_direct(maxf(0.5, 100.0 - meter.value))


# ------------------------------------------------------------------ blows: hits, fire & hooks
func _wound_share(b: Blow) -> float:
	return float(WOUND.get(b.name, 0.4))


func _ceiling_share(b: Blow) -> float:
	return float(CEILING.get(b.name, 0.07))


func _burn(b: Blow, inside: Callable, rest := LEAD_HIT_REST) -> int:
	var hits_before := int(rec["lead_hits"])
	var got := 0
	if FIRE.has(b.kind):
		game.squares.fell(game, inside, ring_at, 42.0 * MARK)
		_strike_lead(b, inside, rest)
	else:
		got = super._burn(b, inside, rest)
	if int(rec["lead_hits"]) > hits_before:
		var by: Dictionary = rec["lead_by"]
		by[b.name] = int(by.get(b.name, 0)) + 1
	return got


## The Lead Rat in his fire: the Colony shields it, as from his light (church/shield.gd).
func _strike_lead(b: Blow, inside: Callable, rest: float) -> void:
	if _lead_rest > 0.0 or lead.is_dead or lead.is_hidden or not inside.call(lead.global_position):
		return
	if _wound_share(b) <= 0.0:
		return
	var origin := b.at if b.at != Vector3.ZERO else global_position
	var hit_res: Dictionary = Shield.strike_lead(self, _wound(b), origin, "Church light")
	if bool(hit_res["hit"]):
		_lead_rest = rest
		rec["lead_hits"] = int(rec["lead_hits"]) + 1
		if bool(hit_res["shielded"]):
			rec["shield_blows"] = int(rec["shield_blows"]) + 1
			rec["shield_rats"] = int(rec["shield_rats"]) + int(hit_res["spent"])
		var got_through: float = float(hit_res["wound"])
		if got_through > 0.0:
			rec["wounds_through"] = snappedf(float(rec["wounds_through"]) + got_through, 0.01)


## Fire wounds by dwell: a rat in it takes one whole wound for every
## FIRE_WOUND_EVERY seconds it stays (colony.gd single_wounds).
func _step_fire(delta: float) -> void:
	_fire_t -= delta
	if _fire_t > 0.0:
		return
	_fire_t = FIRE_TICK
	var live: Array[Blow] = []
	for b in blows:
		if b.live() and not b.done and FIRE.has(b.kind):
			live.append(b)
	if live.is_empty() or colony.sim == null:
		_fire_dwell.clear()
		return
	var sim: ColonySim = colony.sim
	var hurt := false
	var shown := 0
	var keep := {}
	for rid: int in sim.rat_ids():
		if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
			continue
		var rp := sim.rat_position(rid)
		var in_fire: Blow = null
		for b in live:
			if _hits(b, rp, 0.0):
				in_fire = b
				break
		if in_fire == null:
			continue
		var dwell := float(_fire_dwell.get(rid, 0.0)) + FIRE_TICK
		if dwell >= FIRE_WOUND_EVERY:
			dwell -= FIRE_WOUND_EVERY
			sim.damage_rat(rid, 1.0)
			hurt = true
			rec["fire_wounds"] = int(rec["fire_wounds"]) + 1
			if not sim.has_rat(rid):
				in_fire.taken += 1
				taken += 1
				rec["fire_kills"] = int(rec["fire_kills"]) + 1
				if shown < 6:
					shown += 1
					ash(rp)
				continue
		keep[rid] = dwell
	_fire_dwell = keep
	if hurt:
		colony.settle()


func _hits(b: Blow, p: Vector3, ahead := 0.0) -> bool:
	if b.holy:
		return b.holy.hits(p, ahead)
	match b.kind:
		"cross", "chain_lane":
			if b.kind == "chain_lane" and ahead > 0.0:
				return false
			for lane: Variant in b.lanes:
				if _in_lane(lane as Array, p, b.half):
					return true
			return false
		"lattice":
			var u := _dir(b.angle)
			for node: Variant in b.lanes:
				var q := _flat(p - (node as Vector3))
				var x := absf(q.dot(u))
				var z := absf(q.x * u.z - q.z * u.x)
				if x < b.reach and z < b.half or z < b.reach and x < b.half:
					return true
			return false
		"trench":
			var lane: Array = b.lanes[0]
			var from: Vector3 = lane[0]
			var u: Vector3 = lane[1]
			var span: float = lane[2]
			var q := _flat(p - from)
			var s := q.dot(u)
			if s < 0.0 or s > span or absf(q.x * u.z - q.z * u.x) > b.half:
				return false
			var on_at := maxf(0.0, s) / maxf(b.speed, 0.1)
			var now := b.t - b.warn
			if ahead <= 0.0:
				return now >= on_at and now <= on_at + FIRE_HOLD
			return now + ahead >= on_at and now <= on_at + FIRE_HOLD
		"ring_band":
			var d := _ring_dist(p)
			return absf(d - (b.r_to + b.r_from) * 0.5) <= ((b.r_from - b.r_to) * 0.5 + 0.4) * MARK
		"pyre":
			return _flat(p).distance_to(_flat(b.at)) < b.radius
	return false


func _in_lane(lane: Array, p: Vector3, half: float) -> bool:
	var from: Vector3 = lane[0]
	var u: Vector3 = lane[1]
	var span: float = lane[2]
	var q := _flat(p - from)
	var s := q.dot(u)
	return s >= 0.0 and s <= span and absf(q.x * u.z - q.z * u.x) <= half


func _on_blow_strike(b: Blow) -> void:
	match b.kind:
		"chain_lane":
			for p: Light.Patch in b.patches:
				p.burn()
			for c in chains:
				if c.blow == b:
					_hook(c)
					break
		"cross":
			for p: Light.Patch in b.patches:
				p.burn()
			# The staff's foot throws back what stands on it; never a chained Lead Rat
			# (a push would snap the chain for nothing).
			if _hooked_count() == 0:
				colony.knockback_rats_in_circle(b.at, 2.4, 4.0, false, 0.0)
			for k in 4:
				church.bits.spear(b.at + Vector3(0.0, 0.4, 0.0), b.angle + PI * 0.5 * float(k), 7.0, 0.34)
			act = "strike"
			act_left = 0.5
			shake(0.42)
		"lattice":
			_close_gap_rings(b)
			for p: Light.Patch in b.patches:
				p.burn()
			GameFeel.hitstop(get_tree(), 0.05, 0.15, 1)
			act = "strike"
			act_left = 0.5
			shake(0.55)
		"trench":
			for p: Light.Patch in b.patches:
				p.burn()
			act = "strike"
			act_left = 0.6
			shake(0.32)
		"ring_band":
			for p: Light.Patch in b.patches:
				p.burn()
			shake(0.5)
			for k in 16:
				var a := TAU * float(k) / 16.0
				church.bits.spear(ring_at + _dir(a) * (b.r_from + 0.5) + Vector3(0.0, 1.2, 0.0), a + PI, 3.0, 0.26)
		"pyre":
			for p: Light.Patch in b.patches:
				p.burn()
		_:
			super._on_blow_strike(b)


func _on_blow_live(b: Blow, _delta: float, into: float) -> void:
	if b.kind != "trench":
		return
	var lane: Array = b.lanes[0]
	var from: Vector3 = lane[0]
	var u: Vector3 = lane[1]
	var span: float = lane[2]
	var head := minf(span, b.speed * into)
	var tail := clampf(b.speed * (into - FIRE_HOLD), 0.0, span)
	for p: Light.Patch in b.patches:
		p.put(from + u * tail, u, Vector2(maxf(0.3, head - tail), b.half))


func _on_blow_end(b: Blow) -> void:
	match b.kind:
		"ring_band":
			_ring_to = b.r_to
			ring_steps += 1
			rec["ring_steps"] = ring_steps
		"lattice":
			_close_gap_rings(b)


func _close_gap_rings(b: Blow) -> void:
	var key := b.get_instance_id()
	if _gap_rings.has(key):
		for p: Light.Patch in _gap_rings[key]:
			p.close()
		_gap_rings.erase(key)


func _blow_sear_gap(b: Blow) -> float:
	return 0.06 if b.kind == "chain_lane" else 0.10


func _on_hush() -> void:
	for c in chains:
		_free_chain(c)
	chains.clear()
	for key: Variant in _gap_rings:
		for p: Light.Patch in _gap_rings[key]:
			p.close()
	_gap_rings.clear()
	_fire_dwell.clear()
	if _pyre_mark != null:
		_pyre_mark.close()
		_pyre_mark = null
	_thrown_open = false
	act = ""


func _exit_tree() -> void:
	_clear_trench_marks()
	super._exit_tree()


# ------------------------------------------------------------------ losses & his burning
func lost(s: Soul) -> void:
	if s == heart:
		_on_fell()


func _on_fell() -> void:
	souls.erase(heart)
	hush()
	_clear_trench_marks()
	state = DIE
	left = DYING
	_die_from = position
	fall()
	_drop_ring()
	_record_fall()
	GameFeel.hitstop(get_tree(), 0.18, 0.08, 2)
	shake(0.85)


## At the last kneel he goes down on his own pyre, and it takes him.
func _come_down(delta: float) -> void:
	_fell += delta
	position = _die_from.lerp(_flat(ring_at), clampf(_fell / 0.6, 0.0, 1.0))
	if heart != null and is_instance_valid(heart):
		heart.global_position = position
	if not _pyre_on and _fell > 0.35:
		_pyre_on = true
		_pyre_flare = 3.2
		var flare := light.open_holy(Light.ROUND, ring_at, Vector3.RIGHT, Vector2(PYRE_R + MARK, 0.0), 1)
		flare.burn()
		get_tree().create_timer(2.6, false).timeout.connect(flare.close)
		colony.knockback_rats_in_circle(ring_at, PYRE_R + 1.5, 7.0, false, 0.0)
		shake(0.6)
	if not _burnt and _fell > 1.25:
		_burnt = true
		burst(position, 6.0, 30, 20)
		crowd.rout(16.0)
		InkEffects.mark(get_tree(), &"crack", position, 0.7, 5.0, 20.0)
	if _fell > DYING and not done:
		done = true
		church.won("inquisitor_end")


func _flames(delta: float) -> void:
	_pyre_flare = maxf(0.0, _pyre_flare - delta)
	_flame_t -= delta
	if _flame_t > 0.0 or DisplayServer.get_name() == "headless":
		return
	_flame_t = 0.12
	if _pyre_flare > 0.0:
		InkEffects.play(get_tree(), &"flame", ring_at + Vector3(dice.randf_range(-0.8, 0.8), 0.5, dice.randf_range(-0.8, 0.8)), Vector3.UP, 1.3)
	for b in blows:
		if not b.live() or b.done:
			continue
		match b.kind:
			"trench":
				var lane: Array = b.lanes[0]
				var from: Vector3 = lane[0]
				var u: Vector3 = lane[1]
				var span: float = lane[2]
				var into := b.t - b.warn
				var head := minf(span, b.speed * into)
				var tail := clampf(b.speed * (into - FIRE_HOLD), 0.0, span)
				if head < span:
					InkEffects.play(get_tree(), &"flame", from + u * head + Vector3.UP * 0.4, u, 1.2)
				if head - tail > 1.0:
					InkEffects.play(get_tree(), &"flame", from + u * dice.randf_range(tail, head) + Vector3.UP * 0.3, Vector3.UP, 0.9)
			"ring_band":
				for k in 3:
					var a := dice.randf() * TAU
					InkEffects.play(get_tree(), &"flame", ring_at + _dir(a) * (b.r_from + 0.55) + Vector3.UP * 0.6, Vector3.UP, 1.1)


# ------------------------------------------------------------------ dev bot hooks
## His fire keeps to its trenches and his lattice shows its gaps, so a blow
## elsewhere in the seal is no reason to stand still: when nothing reaches the way
## to the goal, the bot walks there; otherwise it dodges as the base bot does.
func bait() -> Vector3:
	if naive or blows.is_empty():
		return super.bait()
	var here := _flat(lead.global_position)
	var goal := _bait_goal(here)
	if not goal.is_finite():
		return super.bait()
	goal = _flat(goal)
	var steps := clampi(ceili(here.distance_to(goal) / 1.5), 1, 16)
	for k in steps + 1:
		if _threatened(here.lerp(goal, float(k) / float(steps))):
			return super.bait()
	dodging = false
	_refuge = Vector3.INF
	return goal


## The bot walks in straight lines; round a wall or a well in the square it takes
## the nearest point from which both legs are clear.
func _bait_goal(here: Vector3) -> Vector3:
	var goal := _bait_target(here)
	if not goal.is_finite() or _clear_way(here, goal):
		return goal
	var best := goal
	var best_cost := INF
	for r: float in [2.5, 4.5, 7.0]:
		for k in 12:
			var p := goal + _dir(TAU * float(k) / 12.0) * r
			if not _inside_ring(p, 1.5) or not _clear_way(here, p):
				continue
			var cost := here.distance_to(p) + p.distance_to(goal) * (1.0 if _clear_way(p, goal) else 3.0)
			if cost < best_cost:
				best_cost = cost
				best = p
	return best


func _clear_way(a: Vector3, b: Vector3) -> bool:
	var steps := clampi(ceili(_flat(a).distance_to(_flat(b)) / 0.75), 1, 40)
	for k in range(1, steps + 1):
		var p := a.lerp(b, float(k) / float(steps))
		if colony.nav.is_blocked_xy(p.x, p.z):
			return false
	return true


func _bait_target(here: Vector3) -> Vector3:
	match state:
		ENTER, DIE:
			return Vector3.INF
		LULL:
			return _lull_bait(here)
		EXHAUSTED:
			return position
		KNEEL:
			return _hold_spot(here)
	var lc := _lead_chain()
	if lc != null and lc.hooked >= 0.0:
		return _escape_goal(lc, here)
	for c in chains:
		if not c.on_lead and c.hooked >= 0.0 and c.burning < 0.0 and not c.over:
			var link := _nearest_link(c, here)
			if link.is_finite():
				return link
	if lc != null:
		# It is coming: be well away from the pyre when it lands.
		return _hold_spot(here, 0.62)
	return _hold_spot(here)


func _hold_spot(here: Vector3, frac := 0.5) -> Vector3:
	var off := _flat(here - ring_at)
	var r := clampf(off.length(), 8.0, maxf(8.0, ring_r * frac))
	var dir := off.normalized() if off.length() > 0.5 else _dir(_lead_angle(ring_at))
	return _inside(ring_at + dir * r, 2.4)


func _escape_goal(c: Chain, here: Vector3) -> Vector3:
	var hand := _flat(_hand())
	var away := _flat(here - hand)
	away = away.normalized() if away.length() > 0.1 else _dir(dice.randf() * TAU)
	var room := _to_ring_edge(here, away, ring_r - 2.2)
	if room > 3.5 and _clear_way(here, here + away * 4.0):
		return here + away * minf(room, 8.0)
	var link := _nearest_link(c, here)
	return link if link.is_finite() else here + away * room


func _nearest_link(c: Chain, here: Vector3) -> Vector3:
	var best := Vector3.INF
	for s in c.links:
		if is_instance_valid(s) and (best == Vector3.INF or s.global_position.distance_to(here) < best.distance_to(here)):
			best = s.global_position
	return best


func _extra_candidates(out: Array[Vector3], here: Vector3, _goal: Vector3) -> void:
	for b in blows:
		match b.kind:
			"lattice":
				for g: Variant in b.gaps:
					out.append(g as Vector3)
			"trench":
				var lane: Array = b.lanes[0]
				var from: Vector3 = lane[0]
				var u: Vector3 = lane[1]
				var n := Vector3(-u.z, 0.0, u.x)
				var s := clampf(_flat(here - from).dot(u), 0.0, float(lane[2]))
				for side: float in [-1.0, 1.0]:
					out.append(from + u * s + n * side * (b.half + 1.8))
					out.append(from + u * s + n * side * (b.half + 3.5))
			"ring_band":
				var a := _lead_angle(ring_at)
				for k in 5:
					out.append(ring_at + _dir(a + (float(k) - 2.0) * 0.35) * maxf(2.0, b.r_to - 2.2))


# ------------------------------------------------------------------ films (--church-film)
func film_key() -> Array:
	match state:
		ENTER:
			return ["enter", 0.6]
		KNEEL:
			return ["w%d-kneel" % ward, 0.35]
		EXHAUSTED:
			return ["w%d-exhausted" % ward, 0.8]
		LULL:
			return ["lull%d" % ward, 3.5]
		DIE:
			return ["fall", 1.0]
	# The lattice is Ward III's own sight, so it is taken before a chain's haul.
	for b in blows:
		if b.kind == "lattice":
			if b.live():
				return ["w3-lattice", 0.25]
			if b.patches.is_empty():
				return ["w3-lattice-gaps", 0.35]
			return ["w3-lattice-warn", 0.7]
	var hooked := _hooked_count()
	if hooked >= 2:
		return ["w2-two-chains", 0.5]
	for b in blows:
		if b.kind == "pyre" and b.live():
			return ["w%d-pyre" % ward, 0.3]
	if hooked == 1:
		return ["w%d-haul" % ward, 0.7]
	for b in blows:
		match b.kind:
			"ring_band":
				return ["w3-ring-step" if b.live() else "w3-ring-warn", 0.4 if b.live() else 1.2]
			"trench":
				return ["w2-trench-fire" if b.live() else "w2-trench-warn", 0.9 if b.live() else 1.0]
			"cross":
				return ["w1-cross" if b.live() else "w1-cross-warn", 0.3 if b.live() else 1.0]
	for c in chains:
		if c.hooked < 0.0:
			return ["w%d-chain-warn" % ward, 0.6]
	return ["w%d-idle" % ward, 1.0]


# ------------------------------------------------------------------ drawn (existing art)
func _draw_ring_kit() -> void:
	if ring_kit.is_empty():
		return
	var bound_left := 0
	if not over and state != LULL and state != DIE and ward >= 1:
		bound_left = int(BOUND[clampi(ward, 1, 3) - 1])
	for row: Array in ring_kit:
		var a: float = float(row[0])
		var lands: float = float(row[1])
		if ring_falls < 0.0 and clock < lands - 0.15:
			continue
		var at := ring_at + _dir(a) * (ring_r + 0.55)
		if colony.nav.is_blocked_xy(at.x, at.z):
			continue
		var yaw := atan2(-cos(a), -sin(a))
		var lean_extra := 0.0
		if ring_falls >= 0.0:
			if ring_falls > RING_DROP_TIME:
				continue
			var u := clampf(ring_falls / RING_DROP_TIME, 0.0, 1.0)
			lean_extra = u * 1.1
			at += _dir(a) * u * 1.5
		var drop := clampf((lands - clock) / 0.15, 0.0, 1.0) * 6.0 if ring_falls < 0.0 else 0.0
		cast.place("staff", Transform3D(Basis(Vector3.RIGHT, -LEAN - lean_extra) * Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * STAKE_SIZE), at + Vector3(0.0, drop, 0.0)))
		if bool(row[2]) and bound_left > 0 and ring_falls < 0.0:
			bound_left -= 1
			var fig_at := at - _dir(a) * 0.55
			cast.place("tired_cowl" if int(a * 10.0) % 2 == 0 else "kneel", stand(fig_at, yaw, SIZE))
			cast.bar("rope", fig_at + Vector3(0.0, 1.0, 0.0), at + Vector3(0.0, 1.3, 0.0), 0.08)


func _draw_boss() -> void:
	_draw_pyre()
	_draw_blow_kit()
	for b in blows:
		if b.holy and not b.done:
			b.holy.draw_stakes(cast, clock)
	if over or state == DIE:
		_draw_burning()
		return
	var beat := floori(clock * 12.0)
	var shown := _pose()
	var key: String = shown[0]
	var jolt := Vector3(0.10 * (1.0 if beat % 2 else -1.0), 0.0, 0.0) if _hit > 0.0 and not UiKit.reduce_motion() else Vector3.ZERO
	var xf := stand(position + jolt, heart.yaw, BIG)
	if not UiKit.reduce_motion():
		xf.basis = xf.basis * Basis.from_scale(shown[2])
	_drawn = key
	_drawn_xf = xf
	cast.place(key, xf, heart.infection.flashing(Run.now_ms()))
	var held: Variant = Meshes.cross_at(key, xf, BIG, shown[1])
	if held != null:
		cast.place("inq_cross", held)
	else:
		# The cross lies where he dropped it, beside him, clear of him.
		cast.place("inq_cross", Transform3D(Basis(Vector3.UP, heart.yaw + DROPPED_TURN) * Basis(Vector3.RIGHT, -1.5) * Basis.from_scale(Vector3.ONE * BIG * 0.85), position + Basis(Vector3.UP, heart.yaw) * DROPPED_AT))
	_draw_chains()


## The street Inquisitor's drawing for what he does (inquisitor_meshes.gd `drawing()`):
## [key, cross grown, squash]. The acts are timed from when they are first drawn.
func _pose() -> Array:
	if act != _drawn_act or act_left > _act_was + 0.02:
		_drawn_act = act
		_act_from = clock
		_act_long = maxf(act_left, 0.05)
	_act_was = act_left
	var held := bearing()
	if held != "":
		return Meshes.drawing(held, 0.0, 1.0, clock)
	match state:
		KNEEL:
			return Meshes.drawing("open", KNEEL_TIME - left, KNEEL_TIME, clock)
		ENTER:
			return Meshes.drawing("walk", 0.0, 1.0, clock, INF, false, _strides)
	for c in chains:
		if c.hooked >= 0.0 and not c.over:
			return Meshes.drawing("haul", c.hooked, 6.0, clock)
	var since := clock - _act_from
	match act:
		"cast", "raise":
			return Meshes.drawing(act, since, _act_long, clock)
		"strike":
			return Meshes.drawing("brand", since, _act_long, clock, since)
		"reel":
			return Meshes.drawing("pyre", since, _act_long, clock)
	if position.distance_to(_stand_spot()) > 0.4:
		return Meshes.drawing("walk", 0.0, 1.0, clock, INF, false, _strides)
	return Meshes.drawing("walk", 0.0, 1.0, clock)


func _draw_pyre() -> void:
	if not sealed:
		return
	var c := _flat(ring_at)
	for k in 3:
		var off := (float(k) - 1.0) * 0.55
		cast.bar("pole", c + Vector3(-1.3, 0.22, off), c + Vector3(1.3, 0.22, off), 0.24)
		cast.bar("pole", c + Vector3(off, 0.52, -1.3), c + Vector3(off, 0.52, 1.3), 0.24)
	cast.place("staff", Transform3D(Basis(Vector3.RIGHT, -LEAN) * Basis.from_scale(Vector3.ONE * PYRE_STAKE), c + Vector3(0.0, 0.5, 0.0)))


func _draw_blow_kit() -> void:
	for b in blows:
		match b.kind:
			"cross":
				_draw_falling_staff(b, b.at, b.angle, CROSS_STAFF)
			"lattice":
				if b.patches.is_empty():
					continue
				for node: Variant in b.lanes:
					_draw_falling_staff(b, node as Vector3, b.angle, 1.05)
			"trench":
				var lane: Array = b.lanes[0]
				var from: Vector3 = lane[0]
				var u: Vector3 = lane[1]
				var span: float = lane[2]
				cast.place("staff", Transform3D(Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.UP, atan2(u.x, u.z)) * Basis.from_scale(Vector3.ONE * 1.25), from))
				if not b.live():
					continue
				var into := b.t - b.warn
				var head := minf(span, b.speed * into)
				var tail := clampf(b.speed * (into - FIRE_HOLD), 0.0, span)
				var n := Vector3(-u.z, 0.0, u.x)
				var s := tail + 1.2
				var drawn := 0
				while s < head and drawn < 10:
					var at := from + u * s
					cast.bar("pole", at - n * b.half + Vector3(0.0, 0.18, 0.0), at + n * b.half + Vector3(0.0, 0.18, 0.0), 0.18)
					s += 2.4
					drawn += 1


func _draw_falling_staff(b: Blow, at: Vector3, angle: float, size: float) -> void:
	var fall_in := 0.45
	var lift := 0.0
	if not b.live():
		var u := b.until()
		if u > fall_in:
			return
		lift = 7.0 * (u / fall_in) * (u / fall_in)
	cast.place("staff", Transform3D(Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.UP, angle) * Basis.from_scale(Vector3.ONE * size), _flat(at) + Vector3(0.0, lift, 0.0)))


func _draw_chains() -> void:
	var any := false
	for c in chains:
		if c.over or c.hooked < 0.0:
			continue
		any = true
		# From his fist on the page (the drawing's, not the fight's reckoning of it).
		var from := _drawn_xf * Meshes.hand(Meshes.pose(_drawn), 1.0)
		var to := from.lerp(c.end + Vector3(0.0, 0.45, 0.0), clampf(c.thrown, 0.0, 1.0))
		var length := from.distance_to(to)
		var n := clampi(roundi(length / 0.62), 2, 34)
		var slack := 0.10 if fmod(c.hooked, GRIP) < PULL else 0.5
		var last := from
		for k in n:
			var u := (float(k) + 1.0) / float(n)
			var p := from.lerp(to, u) - Vector3(0.0, sin(u * PI) * slack * length * 0.14, 0.0)
			if c.thrown < 1.0:
				p += Vector3(0.0, 0.0, 1.0) * sin(u * 9.0 + floorf(clock * 12.0)) * 0.3
			_link((last + p) * 0.5, p - last, k)
			last = p
		# Round its neck, or round the knot it caught.
		var round_r := 0.55 if c.on_lead else 1.2
		for k in 6:
			var a := TAU * float(k) / 6.0
			_link(c.end + Vector3(cos(a) * round_r, 0.45 + 0.1 * sin(a), sin(a) * round_r), Vector3(-sin(a), 0.0, cos(a)), k)
	if any:
		return
	# It hangs from his belt in loops.
	for k in 9:
		var a := PI * float(k) / 8.0
		_link(position + Basis(Vector3.RIGHT, -LEAN) * (Basis(Vector3.UP, heart.yaw) * Vector3(0.52 + 0.12 * sin(a * 2.0), 1.15 - 0.55 * sin(a), 0.5 - 0.5 * cos(a)) * BIG), Vector3(0.2, 1.0 if k < 4 else -1.0, 0.3), k)


func _link(at: Vector3, dir: Vector3, k: int) -> void:
	if dir.length_squared() < 0.0001:
		return
	var z := dir.normalized()
	var up := Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT
	cast.place("link", Transform3D(Basis.looking_at(z, up) * Basis(Vector3.BACK, PI * 0.5 * float(k % 2)) * Basis.from_scale(Vector3.ONE * 1.55), at))


## On his knees on his own pyre: it takes light, he burns white and falls to pieces.
func _draw_burning() -> void:
	var beat := floori(_fell * 12.0)
	var yaw := heart.yaw if heart != null and is_instance_valid(heart) else 0.0
	if _fell < 1.25:
		# The street Inquisitor's death: reeling, down on his knees, sinking.
		var shown := Meshes.drawing("death", _fell, 30.0, clock)
		var xf := stand(position + Vector3(0.0, 0.45 * clampf(_fell / 0.6, 0.0, 1.0), 0.0), yaw, BIG)
		if not UiKit.reduce_motion():
			xf.basis = xf.basis * Basis.from_scale(shown[2])
		cast.place(shown[0], xf, _fell > 0.35 and beat % 2 == 0)
		if not UiKit.reduce_motion() and beat % 2 == 0:
			church.bits.spear(position + Vector3(0.0, 1.5 + _fell, -0.6), dice.randf() * TAU, 1.5 + 3.0 * _fell, 0.16)
	else:
		# What is left: the hood and the robe, flat on the faggots.
		cast.place("fall_cone", Transform3D(Basis(Vector3.UP, yaw + 2.0) * Basis(Vector3.RIGHT, -1.5) * Basis.from_scale(Vector3(BIG, BIG, BIG * 0.35)), _flat(ring_at) + Vector3(0.0, 0.7, 0.0)))
	# His cross, leaning in the faggots and then fallen across them.
	cast.place("inq_cross", Transform3D(Basis(Vector3.RIGHT, -LEAN - 0.1) * Basis(Vector3.BACK, 0.12 if _fell < 1.25 else 1.2) * Basis.from_scale(Vector3.ONE * BIG * 0.85), _flat(ring_at) + Vector3(0.9, 0.5, -0.4)))
