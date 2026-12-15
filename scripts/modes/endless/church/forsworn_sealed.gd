extends "res://scripts/modes/endless/church/sealed_fight.gd"
## The Forsworn, sealed under the Hanged King's tree (FORSWORN.md; GLOSSARY: Forsworn,
## Hanged King, King's signet): the King's champion who took the Church's oath and
## stood by while the land burned, called by the signet held under the tree
## (church/hanged_tree.gd). Not an Area's end boss: his fall gives the Champion's
## Sword and the Countryside goes on (schedule.gd _fallen). Fought as one, harder
## than any. He throws the hooks of his halo round the tree, the tree in the middle,
## and fights in three Wards:
##   Ward I, the Oath: he drags his greatsword through where the Lead Rat stands,
##     cuts down at it, and plants the sword as a cross whose fire runs out to the
##     hooks; then he kneels at it as at his oath, and the next of the three oath
##     seals on his breastplate lies on the street to be bitten out. Three out:
##     exhausted.
##   Lull (~10 s): pilgrims flee across the ring from the road.
##   Ward II, the Rope: he is hoisted under the great bough as his king was, three
##     ropes run over it to three stakes; the tree lets down nooses and the crows
##     dive at him down six lanes. Each rope is bitten through at its stake; the
##     last drops him out of the tree, exhausted.
##   Lull again.
##   Ward III, the Split: his plate splits, the helm opens and the eye looks out.
##     Its gaze burns down a lane and turns; what is inside reaches across the ring
##     down three lanes and is hauled back. Then he bows and the eye comes down to
##     the street to be bitten. Blinded, he falls.
## Fire (the drag's line, the cut's lane, the cross, the gaze, the hooks' band)
## wounds by dwell, one whole wound a tick (colony.gd single_wounds); the cut, the
## nooses, the crows, the reach and its haul are blows, shielded by the Colony
## (church/shield.gd). Every pattern is marked in the enemy ink before it lands and
## reaches the hooks. Built on church/sealed_fight.gd, as the Cherub is.

const Meshes := preload("res://scripts/modes/endless/bosses/forsworn_meshes.gd")
const HangedTree := preload("res://scripts/modes/endless/church/hanged_tree.gd")

# ------------------------------------------------------------------ tuning
## He, his seal and his tasks.
const BIG := 1.45                 # drawn half as large again as he is cut (about 13 m): he towers on his ring's page
const ENTER_TIME := 2.8
const ENTER_SINK := 7.0           # he climbs out of the roots from this far down
const DYING := 6.0
const WALK := 3.2
const HOME_OFF := 5.0             # Ward III: off the trunk, away from the Lead Rat
const NEAR_MOST := 10.0           # Ward I: he walks in when the Lead Rat is further than this
const TRUNK_CLEAR := 2.4          # he keeps this far from the middle of his tree's trunk
const HOME_MOST := 11.0           # Ward I: between patterns he keeps within this of the trunk
const PLANT_MOST := 10.0          # and plants the sword no further out than this
const RING_R := 21.0
const RING_HOOKS := 40
const RING_OUT := 0.45            # the hooks stand this far out past the seal's line
const RING_BAND := 0.45           # rats this near the seal's line or past it are torn by dwell
const RING_WOUND_EVERY := 1.0

const TASK_HALF := 50.0
const TASK_CLEANSE := 0.4
const SEAL_CAP := 30.0
const ROPE_CAP := 18.0
const EYE_CAP := 22.0
const SEAL_TIME := 8.0
const BOW_TIME := 6.0
const SEAL_SHARE := 8.0           # % of the bar an oath seal bitten out gives
const ROPE_SHARE := 8.0           # and a rope bitten through
const TASK_AHEAD := 2.4           # the seal or the eye lies this far before him
const RAISE_FLING := 5.0
const PATTERN_GAP := 0.9
const FIRST_PATTERN := 1.6

## Ward I: the Oath.
const DRAG_WARN := 2.2
const DRAG_AGAIN_WARN := 1.0
const DRAG_SPEED := 10.0
const DRAG_HALF := 1.0
const DRAG_BURN := 3.0
const CUT_WARN := 1.7
const CUT_AGAIN_WARN := 1.1
const CUT_HALF := 1.7
const CUT_STRIKE := 0.25
const CUT_FIRE := 2.0
const ROUND_WARN := 1.8
const ROUND_HOLE := 2.5
const ROUND_REACH := 10.5
const ROUND_RECOVERY := 1.2
const PLANT_WARN := 2.0
const PLANT_AHEAD := 2.4
const PLANT_HALF := 1.2
const PLANT_RUN := 16.0
const PLANT_BURN := 1.8
const SALTIRE_AFTER := 0.9        # the saltire lights this long after the cross has burned out

## Ward II: the Rope.
const HOIST_TIME := 1.6
const HANG_LIFT := 3.5
const ROPE_DROP := 1.1
const STAKE_NEAR := 9.0
const STAKE_FAR := 11.0
const DROP_TIME := 0.55
const WARD2_EVERY := 3.4
const NOOSE_R := 2.4
const NOOSE_WARN := 1.7
const NOOSE_BURN := 0.3
const CROW_LANES := 6
const CROW_HALF := 1.1
const CROW_WARN := 1.5
const CROW_BURN := 0.4
const CROW_AGAIN := 0.9           # the second volley, turned half a lane, after the first

## Ward III: the Split.
const SPLIT_TIME := 1.4
const GAZE_WARN := 1.9
const GAZE_HALF := 1.9
const GAZE_TURN := 0.6
const GAZE_TIME := 1.8
const GAZE_HOLE := 1.5
const GAZE_V := 0.6               # the two beams of the V start this far apart
const HOOKS_WARN := 1.6
const HOOKS_RECOVERY := 0.8
const REACH_WARN := 1.8
const REACH_APART := 0.3
const REACH_HALF := 1.5
const REACH_SPREAD := 0.7
const REACH_STRIKE := 0.25
const REACH_MOST := 5
const HAUL_AFTER := 0.6
const HAUL_BURN := 0.3

## Exhausted.
const EXHAUSTED_TIME := 14.0
const IDLE_GAP := 4.6
## Dev bot (--church-bot): how far its goals keep from the hooks, and beside a lane.
const BOT_EDGE := 6.0
const BOT_CLEAR := 4.0
const SPENT_WARN := 1.7
const SPENT_R := 4.4

## Fire by dwell, whole wounds.
const FIRE_TICK := 0.15
const FIRE_EVERY := {"drag": 0.5, "cut_fire": 0.5, "cross": 0.5, "gaze": 0.4}

## Damage & attrition (shares of the Lead Rat's max_health, shielded by church/shield.gd).
## Harder than the Cherub's (cherub_sealed.gd).
const WOUND := {"drag": 0.50, "cut": 0.70, "round": 0.70, "hooks": 0.60, "cut_fire": 0.45, "cross": 0.55, "saltire": 0.55, "noose": 0.60, "crows": 0.55,
	"gaze": 0.60, "reach": 0.75, "haul": 0.60, "spent": 0.45}
const CEILING := {"cut": 0.07, "noose": 0.06, "crows": 0.08, "reach": 0.09, "haul": 0.07, "spent": 0.05}
const FIRE := ["drag", "cut_fire", "cross", "gaze"]

enum { ENTER, FIGHT, LOWERED, EXHAUSTED, LULL, DIE }


var state := ENTER
var act := ""                     # "", "drag", "cut", "round", "plant", "hoist", "drop", "split", "gaze", "hooks", "reach"
var act_left := 0.0
var lift := 0.0                   # metres above the street (below it as he climbs out)
var tree: Node3D = null           # the Hanged King's tree (round.gd hanged), or none
var seals: Array[Soul] = []
var ropes: Array[Soul] = []
var eye: Soul
var stakes: Array[Vector3] = []
var seals_out := 0
var ropes_cut: Array[int] = []
var eye_out := false
var task: Soul = null             # the seal or the eye laid on the street to be bitten
var _step_i := 0
var _pattern_t := 0.0
var _drags_left := 0
var _drag: Blow = null
var _cuts_left := 0
var _hooks_rest := INF
var _plant_at := Vector3.INF
var _hoist_from := Vector3.ZERO
var _sway := 0.0
var _out_t := 9.0
var _out_kind := ""
var _idle_t := 0.0
var _exhausted_shrugged := false
var _fire_dwell := {}
var _fire_t := 0.0
var _flame_t := 0.0
var _burnt := false
var _strides := 0.0
var _hit := 0.0
var _lull_wave := -1.0
var _trace := "--church-trace" in OS.get_cmdline_user_args()
var _trace_t := 0.0
# Only for the drawing: what last struck, and when.
var _struck_kind := ""
var _struck_clock := -9.0
var _struck_angle := 0.0


func begin() -> void:
	left = ENTER_TIME
	lift = -ENTER_SINK
	var t: Variant = game.get("hanged") if game != null else null
	tree = t as Node3D
	# He is called at the trunk (schedule.gd spawn): the seal is round it.
	square = Vector3(position.x, 0.0, position.z)
	ring_at = square
	ring_r = RING_R
	position = _free(square + _dir(_lead_angle(square) + PI) * HOME_OFF)
	heart = add_soul("forsworn", 1.0, "cone", position)
	heart.size = BIG
	heart.infection.cleanse_rate = 0.0
	heart.infection.bitten.connect(func(_c: float) -> void: _hit = 0.12)
	_set_heart_open(false)
	heart.global_position = position
	heart.yaw = _yaw_of(_flat(lead.global_position - position))
	var health_mult := 1.0
	var hm: Variant = game.get("area_health_mult") if game != null else null
	if (hm is float or hm is int) and float(hm) > 0.0:
		health_mult = float(hm)
	for k in 3:
		seals.append(_task_soul("seal", SEAL_CAP, health_mult, _on_seal_out.bind(k)))
	for k in 3:
		ropes.append(_task_soul("rope", ROPE_CAP, health_mult, _on_rope_cut.bind(k)))
	eye = _task_soul("eye", EYE_CAP, health_mult, _on_eye_out)
	_init_sealed_rec(&"forsworn", {
		"trunk": [snappedf(square.x, 0.1), snappedf(square.z, 0.1)], "tree": tree != null, "hooks_blocked": -1, "hook_hedges": -1,
		"seals_out": [], "ropes_cut": [], "eye_out": -1.0, "lowered": {}, "drags": 0, "cuts": 0, "plants": 0, "nooses": 0,
		"crows": 0, "gazes": 0, "reaches": 0, "hauls": 0, "hoisted": -1.0, "dropped": -1.0, "split": -1.0, "stakes": [],
		"fire_wounds": 0, "fire_kills": 0, "ring_kills": 0, "lead_by": {}, "bite_secs": 0.0, "lulls": [],
	})


func _task_soul(role: String, cap: float, health_mult: float, on_out: Callable) -> Soul:
	var s := Soul.new(role, cap / (1.0 + 0.12 * pilgrimage) / sqrt(health_mult))
	s.size = 0.5
	s.infection.cleanse_rate = TASK_CLEANSE
	s.infection.gain_half = TASK_HALF
	s.top_level = true
	add_child(s)
	s.global_position = position
	s.remove_from_group("townsfolk")
	s.infection.died.connect(on_out, CONNECT_ONE_SHOT)
	s.infection.bitten.connect(func(_c: float) -> void: _hit = 0.12)
	return s


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


func _free(at: Vector3) -> Vector3:
	var free: Vector2 = colony.nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(free.x, 0.0, free.y)


func _ring_dist(p: Vector3) -> float:
	return Vector2(p.x - ring_at.x, p.z - ring_at.z).length()


func _yaw_of(v: Vector3) -> float:
	return atan2(v.x, v.z)


func _yaw_of_angle(a: float) -> float:
	return atan2(cos(a), sin(a))


func _inside(at: Vector3, margin: float) -> Vector3:
	var off := _flat(at - ring_at)
	var room := maxf(0.0, ring_r - margin)
	if off.length() > room:
		off = off.normalized() * room
	return _free(ring_at + off)


## Under the great bough, on the street: where he is hoisted.
func _hang_at() -> Vector3:
	if tree != null and is_instance_valid(tree):
		return _free(tree.call("hang_at"))
	return _free(square + HangedTree.BOUGH * HangedTree.BOUGH_OUT)


## Over where he is drawn hanging (HANG_DRAWN), not over where he hangs.
func _bough_at() -> Vector3:
	var out := HangedTree.BOUGH_OUT + HANG_DRAWN
	if tree != null and is_instance_valid(tree):
		return tree.call("bough_at", out)
	return square + HangedTree.bough_over(out)


func _home() -> Vector3:
	match ward:
		2:
			return _hang_at()
		3:
			return _inside(ring_at + _dir(_lead_angle(ring_at) + PI) * HOME_OFF, 3.0)
	# Ward I: near the Lead Rat, and back in off the hooks after a drag, so that what
	# he plants has room round it.
	var here := _flat(lead.global_position)
	var off := _flat(position) - here
	var to := _flat(position)
	if off.length() > NEAR_MOST:
		to = here + off.normalized() * (NEAR_MOST - 1.0)
	return _inside(to, ring_r - HOME_MOST)


## Times the Ward's task has been laid down already: each time, its patterns grow.
func _again() -> int:
	var what := "seal" if ward == 1 else ("eye" if ward == 3 else "rope")
	return int((rec["lowered"] as Dictionary).get(what, 0))


func _has_blow(kind: String, not_this: Blow = null) -> bool:
	for b in blows:
		if b != not_this and b.kind == kind and not b.done:
			return true
	return false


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
		return "Pilgrims  %d/%d" % [lull_eaten, maxi(1, lull_heads)]
	match ward:
		1:
			return "Seals  %d/3" % seals_out
		2:
			return "Ropes  %d/3" % ropes_cut.size()
	return "Eye  %d/1" % int(eye_out)


# ------------------------------------------------------------------ main tick
func step(delta: float) -> void:
	_beat += delta
	_hit = maxf(0.0, _hit - delta)
	_out_t += delta
	if _lull_wave >= 0.0:
		_lull_wave += delta
		if _lull_wave > 0.9:
			_lull_wave = -1.0
	if ring_falls >= 0.0:
		ring_falls += delta
	if over or state == DIE:
		_step_blows(delta)
		_step_fire(delta)
		_come_down(delta)
		return
	_set_heart_open(state == EXHAUSTED)
	left -= delta
	_step_blows(delta)
	_step_fire(delta)
	if sealed:
		_hold_ring(delta)
	match state:
		ENTER:
			_step_enter(delta)
		FIGHT:
			_step_fight(delta)
		LOWERED:
			if left <= 0.0:
				_raise()
		EXHAUSTED:
			_step_exhausted(delta)
		LULL:
			_step_lull(delta)
	_move(delta)
	heart.global_position = _flat(position)
	_place_tasks()
	_flames(delta)
	_trace_t -= delta
	if _trace and _trace_t <= 0.0:
		_trace_t = 2.0
		print("FORSWORN_TRACE t=%.1f ward=%d state=%d act=%s seals=%d ropes=%d eye=%s task=%.1f bar=%.1f open=%s boss=(%.1f,%.1f) lift=%.1f lead=(%.1f,%.1f) colony=%d blows=%d dodging=%s hp=%.1f" % [
			_now(), ward, state, act, seals_out, ropes_cut.size(), str(eye_out), task.infection.value if task != null else -1.0,
			heart.infection.value, str(raid_open()), position.x, position.z, lift, lead.global_position.x, lead.global_position.z,
			colony_size(), blows.size(), str(dodging), float(lead.health)])
		print("FORSWORN_RING t=%.1f lead_r=%.1f boss_r=%.1f ring_kills=%d fire_kills=%d" % [
			_now(), _ring_dist(lead.global_position), _ring_dist(position), int(rec["ring_kills"]), int(rec["fire_kills"])])
		if _trace and state == LULL:
			var alive := 0
			var nearest := INF
			var far := 0.0
			for p in crowd.people:
				if lull_bands.has(p.band):
					alive += 1
					nearest = minf(nearest, _flat(p.position).distance_to(_flat(lead.global_position)))
					far = maxf(far, _ring_dist(p.position))
			print("FORSWORN_LULL t=%.1f pilgrims=%d nearest=%.1f furthest_from_trunk=%.1f eaten=%d sent=%d" % [
				_now(), alive, nearest, far, lull_eaten, lull_heads])


func _move(delta: float) -> void:
	if state == DIE:
		return
	var face_way := _lead_angle()
	match state:
		ENTER:
			lift = move_toward(lift, 0.0, ENTER_SINK / ENTER_TIME * delta)
		FIGHT:
			match act:
				"drag":
					if _drag != null:
						var u: Vector3 = _drag.lanes[0][1]
						face_way = atan2(u.z, u.x)
				"hoist":
					var f := clampf(1.0 - act_left / HOIST_TIME, 0.0, 1.0)
					position = _hoist_from.lerp(_hang_at(), f)
					lift = HANG_LIFT * f
				"drop":
					lift = move_toward(lift, 0.0, HANG_LIFT / DROP_TIME * delta)
				"plant":
					if _plant_at.is_finite():
						var off := _flat(_plant_at - position)
						face_way = atan2(off.z, off.x)
				"":
					# He walks between his patterns, and stands while he works.
					if ward != 2:
						_walk_home(delta)
		LOWERED:
			if task != null:
				var off := _flat(task.global_position - position)
				if off.length() > 0.3:
					face_way = atan2(off.z, off.x)
		LULL:
			_walk_home(delta)
	if ward == 2 and state == FIGHT and act != "drop" and act != "hoist":
		_hang(delta)
	# He steps round his tree's trunk, never through it (his fire goes on along its lane).
	var round_trunk := _flat(position - square)
	if tree != null and round_trunk.length() < TRUNK_CLEAR:
		var away := round_trunk.normalized() if round_trunk.length() > 0.05 else _dir(_lead_angle(square) + PI)
		position = square + away * TRUNK_CLEAR
	heart.yaw = lerp_angle(heart.yaw, _yaw_of_angle(face_way), 1.0 - exp(-5.0 * delta))


func _walk_home(delta: float) -> void:
	if not sealed:
		return
	var off := _flat(_home() - position)
	var far := off.length()
	if far > 0.3:
		var moved := minf(far, WALK * haste() * (1.6 if far > 6.0 else 1.0) * delta)
		position += off / far * moved
		_strides += moved


## Hoisted, he hangs under the bough and swings; each rope bitten through lets him
## down a little.
func _hang(delta: float) -> void:
	_sway += delta
	var at := _hang_at()
	position = at + Vector3(0.3 * sin(_sway * 1.3), 0.0, 0.18 * sin(_sway * 0.9))
	lift = move_toward(lift, HANG_LIFT - ROPE_DROP * float(ropes_cut.size()), 3.0 * delta)


# ------------------------------------------------------------------ arrival & the seal
func _seal_group() -> String:
	return "forsworn"


## The seal is round the trunk, at its own size, never drawn to the Lead Rat.
func _ring_aim() -> Vector3:
	return square


func _hold_enter(delta: float) -> void:
	_entering = true
	var waiting: bool = church.page.modal or game.announce.playing() or not game.announce._due.is_empty()
	if waiting and left < 1.2 and _held < 12.0:
		_held += delta
		left = 1.2
	ring_r = RING_R
	ring_at = square


func _step_enter(delta: float) -> void:
	_hold_enter(delta)
	if left <= 0.0:
		lift = 0.0
		_seal()


func _on_seal_burst() -> void:
	for k in 16:
		var a := TAU * float(k) / 16.0
		church.bits.toss("forsworn_hook", position + Vector3(0.0, 6.0, 0.0), _dir(a) * dice.randf_range(7.0, 11.0) + Vector3.UP * 4.0, 0.8, 0.7, dice.randf_range(-8.0, 8.0))
	InkEffects.play(get_tree(), &"stomp", position)


## His seal: the hooks of his halo thrown out round the tree, one after another from
## where he faces, driven into the street and linked by a chain.
func _build_ring_kit() -> void:
	var from := _lead_angle(ring_at)
	var blocked := 0
	for k in RING_HOOKS:
		var a := TAU * float(k) / float(RING_HOOKS)
		var at := ring_at + _dir(a) * (ring_r + RING_OUT)
		if colony.nav.is_blocked_xy(at.x, at.z):
			blocked += 1
		var turn := fposmod(a - from, TAU) / TAU
		# [at, angle, lands_at]
		ring_kit.append([at, a, clock + 0.15 + 0.85 * minf(turn, 1.0 - turn) * 2.0])
	rec["hooks_blocked"] = blocked
	rec["hook_hedges"] = _hooks_in_hedges()
	rec["ring_at"] = [snappedf(ring_at.x, 0.1), snappedf(ring_at.z, 0.1)]
	rec["ring_r"] = ring_r


## How many of the hooks stand in a hedge, a wall or a house (the streets' cut), not
## only where the Colony cannot walk.
func _hooks_in_hedges() -> int:
	var n := 0
	for row: Array in ring_kit:
		var at: Vector3 = row[0]
		for o: Vector2 in [Vector2.ZERO, Vector2(0.3, 0.3), Vector2(-0.3, 0.3), Vector2(0.3, -0.3), Vector2(-0.3, -0.3)]:
			if colony.nav.is_blocked_xy(at.x + o.x, at.z + o.y):
				n += 1
				break
	return n


## Every task he carries: the three seals, the three ropes and the eye.
func _tasks() -> Array[Soul]:
	var out: Array[Soul] = []
	out.append_array(seals)
	out.append_array(ropes)
	out.append(eye)
	return out


func _on_sealed() -> void:
	_begin_ward(1)


func _begin_ward(n: int) -> void:
	if n > 1:
		ward = n
		wards_seen.append(n)
		(rec["wards"] as Array).append([n, snappedf(_now(), 0.1), -1.0])
	state = FIGHT
	act = ""
	task = null
	_set_heart_open(false)
	_pattern_t = FIRST_PATTERN
	_step_i = 0
	match n:
		2:
			_hoist()
		3:
			_split()


# ------------------------------------------------------------------ the Ward's patterns
func _step_fight(delta: float) -> void:
	act_left -= delta
	match act:
		"hoist":
			if act_left <= 0.0:
				act = ""
				position = _hang_at()
				lift = HANG_LIFT
				rec["hoisted"] = snappedf(_now(), 0.1)
				for k in 3:
					_set_task_open(ropes[k], not ropes_cut.has(k))
			return
		"drop":
			if act_left <= 0.0:
				lift = 0.0
				rec["dropped"] = snappedf(_now(), 0.1)
				_enter_exhausted()
			return
		"hooks":
			if clock >= _hooks_rest:
				act = ""
				_pattern_t = PATTERN_GAP / haste()
			return
		"split":
			if act_left <= 0.0:
				act = ""
				_pattern_t = PATTERN_GAP
			return
	if ward == 2:
		_pattern_t -= delta
		if _pattern_t <= 0.0:
			_begin_pattern()
		return
	if act == "":
		if ward == 1 and _ring_dist(position) > HOME_MOST + 1.0:
			return    # back in off the hooks first
		_pattern_t -= delta
		if _pattern_t <= 0.0:
			_begin_pattern()


func _begin_pattern() -> void:
	var again := _again()
	match ward:
		1:
			match _step_i % 3:
				0:
					# The second drag only from the third round: the cut and the saltire grow first.
					_drags_left = 2 if again >= 2 else 1
					_start_drag(DRAG_WARN)
				1:
					_cut(mini(1 + again, 3))
				_:
					_plant(again > 0)
		2:
			if _step_i % 2 == 0:
				_nooses()
			else:
				_crows(0.0, CROW_WARN / haste())
			_pattern_t = WARD2_EVERY / haste()
		_:
			match _step_i % 3:
				0: _gaze(again > 0)
				1: _hooks()
				2: _reach(mini(REACH_MOST, 3 + again))
	_step_i += 1


# ------------------------------------------------------------------ Ward I: the Oath
## He walks a straight line ring to ring through where the Lead Rat stands, the
## greatsword dragging, and its point cuts a burning line behind him.
func _start_drag(warn: float) -> void:
	act = "drag"
	var from := _inside(position, 2.0)
	var here := _flat(attack_point())
	var u := here - from
	u = u.normalized() if u.length() > 1.0 else _dir(_lead_angle(ring_at) + PI)
	var span := maxf(2.0, _to_ring_edge(from, u, ring_r - 1.2))
	var b := _new_blow("drag", "drag", warn / haste(), 0.1)
	b.at = from
	b.half = DRAG_HALF
	b.speed = DRAG_SPEED * haste()
	b.lanes.append([from, u, span])
	b.burn = span / b.speed + DRAG_BURN
	b.patches.append(light.open(Light.LANE, from, u, Vector2(span, DRAG_HALF), 3))
	_drag = b
	rec["drags"] = int(rec["drags"]) + 1


func _drag_done() -> void:
	_drags_left -= 1
	if _drags_left > 0 and state == FIGHT:
		_start_drag(DRAG_AGAIN_WARN)
		return
	_drags_left = 0
	_drag = null
	act = ""
	_pattern_t = PATTERN_GAP / haste()


## He heaves the greatsword over and brings it down at the Lead Rat; raised again, a
## second follows where the Lead Rat went. A third on the last repetitions.
func _cut(count: int) -> void:
	act = "cut"
	_cuts_left = count
	var at := _flat(position)
	_cut_lane(at, _lead_angle(at), CUT_WARN / haste(), 0)
	rec["cuts"] = int(rec["cuts"]) + 1


func _cut_lane(at: Vector3, a: float, warn: float, index: int) -> Blow:
	var u := _dir(a)
	var b := _new_blow("cut", "cut", warn, CUT_STRIKE)
	b.at = at
	b.angle = a
	b.half = CUT_HALF
	b.count = index
	var span := maxf(2.0, _to_ring_edge(at, u, ring_r))
	b.lanes.append([at, u, span])
	b.patches.append(light.open(Light.LANE, at, u, Vector2(span, CUT_HALF), 3))
	return b


func _round() -> void:
	act = "round"
	_struck_kind = ""
	var b := _new_blow("round", "round", ROUND_WARN / haste(), 0.3)
	b.at = _flat(position)
	b.angle = _lead_angle(b.at)
	b.hole = ROUND_HOLE
	b.radius = ROUND_REACH
	var band := Vector2((b.radius + b.hole) * 0.5, (b.radius - b.hole) * 0.5)
	var patch := light.open(Light.RING, b.at, Vector3.RIGHT, band, 3)
	patch.gaps(0, [])
	b.patches.append(patch)


## He drives the greatsword into the street as a cross; fire runs out along its arms
## to the hooks. Raised again, the saltire follows.
func _plant(saltire: bool) -> void:
	act = "plant"
	var here := _flat(attack_point())
	var off := here - _flat(position)
	var ahead := off.normalized() if off.length() > 0.5 else _dir(_lead_angle(ring_at))
	var at := _inside(_flat(position) + ahead * PLANT_AHEAD, ring_r - PLANT_MOST)
	_plant_at = at
	var to := here - at
	var a0 := atan2(to.z, to.x) if to.length() > 0.5 else atan2(ahead.z, ahead.x)
	var first := _cross(at, a0, PLANT_WARN / haste(), "cross")
	if saltire:
		# Once the cross has burned out, its dead arms are the saltire's quarters.
		_cross(at, a0 + PI * 0.25, first.warn + first.burn + SALTIRE_AFTER / haste(), "saltire")
	rec["plants"] = int(rec["plants"]) + 1


func _cross(at: Vector3, a0: float, warn: float, label: String) -> Blow:
	var b := _new_blow(label, "cross", warn, 0.1)
	b.at = at
	b.angle = a0
	b.half = PLANT_HALF
	b.speed = PLANT_RUN * haste()
	var longest := 0.0
	for k in 4:
		var u := _dir(a0 + PI * 0.5 * float(k))
		var span := maxf(1.0, _to_ring_edge(at, u, ring_r - 0.3))
		longest = maxf(longest, span)
		b.lanes.append([at, u, span])
		b.patches.append(light.open(Light.LANE, at, u, Vector2(span, PLANT_HALF), 3))
	b.burn = longest / b.speed + PLANT_BURN
	return b


## After the plant he kneels at the sword as at his oath, his breastplate down to the
## street: the next oath seal lies there to be bitten out.
func _kneel(after_round := false) -> void:
	if seals_out >= 3:
		_enter_exhausted()
		return
	var k := 0
	while k < 2 and seals[k].infection.is_dead():
		k += 1
	state = LOWERED
	act = "round" if after_round else ""
	left = ROUND_RECOVERY if after_round else SEAL_TIME
	task = seals[k]
	_set_task_open(task, true)
	# A brief chance at the same seal, without advancing the plant cycle.
	if after_round:
		return
	var by: Dictionary = rec["lowered"]
	by["seal"] = int(by.get("seal", 0)) + 1
	shake(0.45)
	InkEffects.play(get_tree(), &"stomp", position)


# ------------------------------------------------------------------ Ward II: the Rope
## He is hoisted under the great bough as his king was; three ropes run over it to
## three stakes a third of the ring apart.
func _hoist() -> void:
	act = "hoist"
	act_left = HOIST_TIME
	_hoist_from = _flat(position)
	_sway = 0.0
	stakes.clear()
	var base := _lead_angle(ring_at) + PI / 3.0
	var rows: Array = []
	for k in 3:
		var a := base + TAU * float(k) / 3.0
		var p := _free(ring_at + _dir(a) * lerpf(STAKE_NEAR, STAKE_FAR, dice.randf()))
		stakes.append(p)
		ropes[k].global_position = p
		ropes[k].post = p + Vector3.UP * 1.2
		rows.append(snappedf(_ring_dist(p), 0.1))
	rec["stakes"] = rows
	shake(0.5)


## The tree lets down nooses: on the Lead Rat, on the Colony's middle and on the
## stake most bitten, and one more for each rope bitten through.
func _nooses() -> void:
	var here := _flat(attack_point())
	var spots: Array[Vector3] = []
	spots.append(here)
	spots.append(_colony_middle(here))
	var most: Soul = null
	for k in 3:
		if ropes_cut.has(k):
			continue
		if most == null or ropes[k].infection.value > most.infection.value:
			most = ropes[k]
	if most != null:
		spots.append(_flat(most.global_position))
	for k in ropes_cut.size():
		spots.append(here + _dir(dice.randf() * TAU) * dice.randf_range(4.0, 7.0))
	var laid: Array[Vector3] = []
	for s in spots:
		var at := _inside(s, 1.5)
		for o in laid:
			if o.distance_to(at) < NOOSE_R * 1.2:
				at = _inside(at + _dir(dice.randf() * TAU) * NOOSE_R * 2.0, 1.5)
				break
		laid.append(at)
		var b := _new_blow("noose", "noose", NOOSE_WARN / haste(), NOOSE_BURN)
		b.at = at
		b.radius = NOOSE_R
		b.patches.append(light.open(Light.ROUND, at, Vector3.RIGHT, Vector2(NOOSE_R, 0.0), 3))
	rec["nooses"] = int(rec["nooses"]) + laid.size()


## The crows dive on him from the ring's edge down six lanes (one more for each rope
## bitten through); once a rope is through, a second volley follows turned half a lane.
func _crows(turned: float, warn: float) -> void:
	var from := _flat(_hang_at())
	var n := CROW_LANES + ropes_cut.size()
	var a0 := _lead_angle(from) + turned
	var b := _new_blow("crows", "crows", warn, CROW_BURN)
	b.at = from
	b.angle = a0
	b.half = CROW_HALF
	b.count = n
	for k in n:
		var u := _dir(a0 + TAU * float(k) / float(n))
		var span := maxf(2.0, _to_ring_edge(from, u, ring_r))
		b.lanes.append([from, u, span])
		b.patches.append(light.open(Light.LANE, from, u, Vector2(span, CROW_HALF), 3))
	rec["crows"] = int(rec["crows"]) + 1
	if turned == 0.0 and not ropes_cut.is_empty():
		_crows(PI / float(n), warn + CROW_AGAIN / haste())


# ------------------------------------------------------------------ Ward III: the Split
func _split() -> void:
	act = "split"
	act_left = SPLIT_TIME
	rec["split"] = snappedf(_now(), 0.1)
	shake(0.6)
	InkEffects.play(get_tree(), &"stomp", position)
	for k in 10:
		church.bits.toss("forsworn_flame%d" % (k % 3), position + Vector3(0.0, 5.0, 0.0), _dir(TAU * float(k) / 10.0) * 6.0 + Vector3.UP * 4.0, 0.6, 0.8, 0.0)


## The eye looks down the arena through the Lead Rat and its gaze turns; raised
## again, two of it, a V.
func _gaze(v: bool) -> void:
	act = "gaze"
	var at := _flat(position)
	var a := _lead_angle(at)
	if v:
		_gaze_beam(at, a - GAZE_V * 0.5, -1.0)
		_gaze_beam(at, a + GAZE_V * 0.5, 1.0)
	else:
		_gaze_beam(at, a, 1.0 if dice.randf() < 0.5 else -1.0)
	rec["gazes"] = int(rec["gazes"]) + 1


func _gaze_beam(at: Vector3, a: float, way: float) -> Blow:
	var b := _new_blow("gaze", "gaze", GAZE_WARN / haste(), GAZE_TIME / haste())
	b.at = at
	b.angle = a
	b.half = GAZE_HALF
	b.hole = GAZE_HOLE
	b.spin = way * GAZE_TURN / b.burn
	b.reach = ring_r + _ring_dist(at)
	# The way it will turn, printed under it; then the beam itself.
	var cone := light.open(Light.CONE, at, _dir(a + way * GAZE_TURN * 0.5), Vector2(b.reach, GAZE_TURN * 0.5 + 0.1), 3)
	cone.hole(GAZE_HOLE)
	b.patches.append(cone)
	b.patches.append(light.open(Light.LANE, at, _dir(a), Vector2(_to_ring_edge(at, _dir(a), ring_r), GAZE_HALF), 3))
	return b


func _gaze_angle(b: Blow, into: float) -> float:
	return b.angle + b.spin * clampf(into, 0.0, b.burn)


## What is inside reaches across the arena down three lanes (four, then five when
## raised again), one after another; each limb is hauled back along its lane.
func _reach(n: int) -> void:
	_cast_lanes(n, false)
	rec["reaches"] = int(rec["reaches"]) + 1


## All five at once, along the same fan as the last reach.
func _hooks() -> void:
	_hooks_rest = INF
	_cast_lanes(5, true)


func _cast_lanes(n: int, hooks: bool) -> void:
	act = "hooks" if hooks else "reach"
	var at := _flat(position)
	var a0 := _lead_angle(at)
	var side := 1.0 if hooks or dice.randf() < 0.5 else -1.0
	for i in n:
		var a := a0 + (float(i) - float(n - 1) * 0.5) * REACH_SPREAD * side
		var u := _dir(a)
		var warn := HOOKS_WARN if hooks else REACH_WARN + REACH_APART * float(i)
		var b := _new_blow(act, act, warn / haste(), REACH_STRIKE)
		b.at = at
		b.angle = a
		b.half = REACH_HALF
		b.count = i
		var span := maxf(2.0, _to_ring_edge(at, u, ring_r))
		b.lanes.append([at, u, span])
		b.patches.append(light.open(Light.LANE, at, u, Vector2(span, REACH_HALF), 3))


## He bows and the eye comes down to the street before him to be bitten.
func _bow() -> void:
	state = LOWERED
	act = ""
	left = BOW_TIME
	task = eye
	_set_task_open(eye, true)
	var by: Dictionary = rec["lowered"]
	by["eye"] = int(by.get("eye", 0)) + 1
	shake(0.45)
	InkEffects.play(get_tree(), &"stomp", position)


# ------------------------------------------------------------------ tasks: seals, ropes, the eye
func _set_task_open(s: Soul, open_now: bool) -> void:
	if s == null or not is_instance_valid(s):
		return
	if open_now and not over and not s.infection.is_dead():
		if not s.is_in_group("townsfolk"):
			s.add_to_group("townsfolk")
		if not s.is_in_group("raid_quarry"):
			s.add_to_group("raid_quarry")
	else:
		for grp: String in ["townsfolk", "raid_quarry"]:
			if s.is_in_group(grp):
				s.remove_from_group(grp)


## The task laid down lies before him, where the Colony can reach it; the ropes are
## at their stakes.
func _place_tasks() -> void:
	if task == null or state != LOWERED:
		return
	var face := _dir(_yaw_to_angle(heart.yaw))
	var at := _free(_flat(position) + face * TASK_AHEAD)
	task.global_position = at
	task.post = at + Vector3.UP * (0.5 if task == eye else 0.2)


func _yaw_to_angle(yaw: float) -> float:
	return atan2(cos(yaw), sin(yaw))


func _seal_time() -> float:
	return ROUND_RECOVERY if act == "round" else SEAL_TIME


func _raise() -> void:
	if task != null:
		rec["bite_secs"] = snappedf(float(rec["bite_secs"]) + (BOW_TIME if task == eye else _seal_time()), 0.1)
		_set_task_open(task, false)
	task = null
	state = FIGHT
	act = ""
	_plant_at = Vector3.INF
	_pattern_t = PATTERN_GAP / haste()
	# He rises and throws off what was at him.
	colony.knockback_rats_in_circle(position, 4.6, RAISE_FLING, false, 0.0)
	shake(0.35)


func _on_seal_out(k: int) -> void:
	if over:
		return
	seals_out += 1
	var s := seals[k]
	_set_task_open(s, false)
	_out_t = 0.0
	_out_kind = "seal"
	(rec["seals_out"] as Array).append([k, snappedf(_now(), 0.1)])
	_burst_task(s.global_position)
	var was_task := task == s
	if was_task:
		rec["bite_secs"] = snappedf(float(rec["bite_secs"]) + _seal_time() - maxf(0.0, left), 0.1)
		task = null
	heart.infection.apply_direct(SEAL_SHARE)
	if over or state == LULL or state == EXHAUSTED or ward != 1:
		return
	if seals_out >= 3:
		_enter_exhausted()
	elif was_task and state == LOWERED:
		_raise()


func _on_rope_cut(k: int) -> void:
	if over or ropes_cut.has(k):
		return
	ropes_cut.append(k)
	var s := ropes[k]
	_set_task_open(s, false)
	_out_t = 0.0
	_out_kind = "rope"
	(rec["ropes_cut"] as Array).append([k, snappedf(_now(), 0.1)])
	_burst_task(s.global_position)
	heart.infection.apply_direct(ROPE_SHARE)
	if over or state != FIGHT or ward != 2:
		return
	if ropes_cut.size() >= 3:
		# The last rope through: he falls out of the tree.
		hush()
		act = "drop"
		act_left = DROP_TIME
	else:
		shake(0.5)


func _on_eye_out() -> void:
	if eye_out or over:
		return
	eye_out = true
	_set_task_open(eye, false)
	_out_t = 0.0
	_out_kind = "eye"
	rec["eye_out"] = snappedf(_now(), 0.1)
	if task == eye:
		rec["bite_secs"] = snappedf(float(rec["bite_secs"]) + BOW_TIME - maxf(0.0, left), 0.1)
		task = null
	_burst_task(eye.global_position)
	_last_kneel()


func _burst_task(at: Vector3) -> void:
	InkEffects.play(get_tree(), &"rat_splat", at + Vector3.UP * 0.6, Vector3.ZERO, 1.8)
	InkEffects.mark(get_tree(), &"blood", at, dice.randf() * TAU, 1.8, 16.0)
	GameFeel.hitstop(get_tree(), 0.10, 0.1, 2)
	shake(0.6)


# ------------------------------------------------------------------ exhausted, the lull, the end
func _enter_exhausted() -> void:
	if state == EXHAUSTED or state == LULL or over:
		return
	hush()
	state = EXHAUSTED
	act = ""
	task = null
	lift = 0.0
	left = EXHAUSTED_TIME
	_exhausted_shrugged = false
	_idle_t = IDLE_GAP
	raid.exhausted = EXHAUSTED_TIME
	raid.tune(true)
	_set_heart_open(true)
	for s: Soul in _tasks():
		_set_task_open(s, false)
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
	# Still open to be bitten if the swarm hung back: a ring of his hooks scythes round
	# his knees, so whoever bites him pays and the way in stays open.
	_idle_t -= delta
	if _idle_t <= 0.0:
		_idle_t = IDLE_GAP / haste()
		var b := _new_blow("spent", "spent", SPENT_WARN / haste(), 0.3)
		b.at = _flat(position)
		b.radius = SPENT_R
		b.hole = 1.0
		var p := light.open(Light.RING, b.at, Vector3.RIGHT, Vector2((SPENT_R + 1.0) * 0.5, (SPENT_R - 1.0) * 0.5), 3)
		p.gaps(0, [])
		b.patches.append(p)


func _begin_lull() -> void:
	state = LULL
	act = ""
	task = null
	_start_lull()


## As sealed_fight.gd's, without its pulse of light: the pilgrims come.
func _start_lull() -> void:
	hush()
	_set_heart_open(false)
	var rows: Array = rec["wards"]
	if rows.size():
		rows[-1][2] = snappedf(_now(), 0.1)
	left = lull_time
	raid.exhausted = 0.0
	colony.knockback_rats_in_circle(position, 4.5, 5.5, false, 0.0)
	shake(0.6)
	_lull_wave = 0.0
	_send_pilgrims()
	rec["lull"] = {
		"from": snappedf(_now(), 0.1),
		"to": -1.0,
		"sent": lull_heads,
		"eaten": 0,
		"colony": colony_size(),
	}
	(rec["lulls"] as Array).append(rec["lull"])


func _last_kneel() -> void:
	hush()
	var meter := heart.infection
	meter.apply_direct(maxf(0.5, 100.0 - meter.value))


# ------------------------------------------------------------------ blows: hits, fire & hooks
func _wound_share(b: Blow) -> float:
	return float(WOUND.get(b.name, 0.45))


func _ceiling_share(b: Blow) -> float:
	return float(CEILING.get(b.name, 0.07))


func _burn(b: Blow, inside: Callable, rest := LEAD_HIT_REST) -> int:
	var hits_before := int(rec["lead_hits"])
	var got := 0
	if FIRE.has(b.kind):
		_strike_lead(b, inside, rest)
	else:
		got = super._burn(b, inside, HAUL_AFTER / haste() if b.kind == "hooks" else rest)
	if int(rec["lead_hits"]) > hits_before:
		var by: Dictionary = rec["lead_by"]
		by[b.name] = int(by.get(b.name, 0)) + 1
	return got


## The Lead Rat in his fire: the Colony shields it (church/shield.gd).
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


## The hooks' band tears what is driven onto it, while the seal holds and no lull is on.
func _ring_burns(p: Vector3) -> bool:
	return sealed and ring_falls < 0.0 and state != LULL and _ring_dist(p) >= ring_r - RING_BAND


## Fire wounds by dwell: a rat in it takes one whole wound for every so many
## seconds it stays (colony.gd single_wounds).
func _step_fire(delta: float) -> void:
	_fire_t -= delta
	if _fire_t > 0.0:
		return
	_fire_t = FIRE_TICK
	var live: Array[Blow] = []
	for b in blows:
		if b.live() and not b.done and FIRE.has(b.kind):
			live.append(b)
	var ring_on := sealed and ring_falls < 0.0 and state != LULL
	if (live.is_empty() and not ring_on) or colony.sim == null:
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
		var on_ring := in_fire == null and ring_on and _ring_burns(rp)
		if in_fire == null and not on_ring:
			continue
		var every := float(FIRE_EVERY.get(in_fire.kind, 0.5)) if in_fire != null else RING_WOUND_EVERY
		var dwell := float(_fire_dwell.get(rid, 0.0)) + FIRE_TICK
		if dwell >= every:
			dwell -= every
			sim.damage_rat(rid, 1.0)
			hurt = true
			rec["fire_wounds"] = int(rec["fire_wounds"]) + 1
			if not sim.has_rat(rid):
				if in_fire != null:
					in_fire.taken += 1
				else:
					rec["ring_kills"] = int(rec["ring_kills"]) + 1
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


## On a lane [from, u, span], `half` either side: the distance along it, or -1.
static func _along(lane: Array, p: Vector3, half: float) -> float:
	var from: Vector3 = lane[0]
	var u: Vector3 = lane[1]
	var span: float = lane[2]
	var q := Vector3(p.x - from.x, 0.0, p.z - from.z)
	var s := q.dot(u)
	if s < -0.3 or s > span + 0.3 or absf(q.x * u.z - q.z * u.x) > half:
		return -1.0
	return maxf(0.0, s)


## A struck blow `b` (marked, then live for its burn) is to reach `p` within `ahead`.
func _due(b: Blow, ahead: float) -> bool:
	if not b.live():
		return ahead > 0.0 and ahead >= b.until()
	return true


func _hits(b: Blow, p: Vector3, ahead := 0.0) -> bool:
	# Nothing he does reaches past his hooks.
	if sealed and _ring_dist(p) > ring_r + 0.8:
		return false
	match b.kind:
		"drag", "cross":
			# Fire that runs out along its lanes and burns a while behind its head.
			var hold := DRAG_BURN if b.kind == "drag" else PLANT_BURN
			var now := b.t - b.warn
			for lane: Array in b.lanes:
				var s := _along(lane, p, b.half)
				if s < 0.0:
					continue
				var on_at := s / maxf(b.speed, 0.1)
				if ahead <= 0.0:
					if now >= on_at and now <= on_at + hold:
						return true
				elif now + ahead >= on_at and now <= on_at + hold:
					return true
			return false
		"cut", "cut_fire", "reach", "hooks", "haul", "crows":
			if not _due(b, ahead):
				return false
			for lane: Array in b.lanes:
				if _along(lane, p, b.half) >= 0.0:
					return true
			return false
		"noose":
			if not _due(b, ahead):
				return false
			return _flat(p).distance_to(_flat(b.at)) < b.radius
		"round", "spent":
			if not _due(b, ahead):
				return false
			var d := _flat(p).distance_to(_flat(b.at))
			return d >= b.hole and d <= b.radius
		"gaze":
			return _gaze_hits(b, p, ahead)
	return false


## The beam out of the eye, `half` either side, turning while it burns.
func _gaze_hits(b: Blow, p: Vector3, ahead: float) -> bool:
	var off := _flat(p - b.at)
	if off.length() < b.hole:
		return false
	var a0: float
	var a1: float
	if not b.live():
		if ahead <= 0.0 or ahead < b.until():
			return false
		a0 = b.angle
		a1 = _gaze_angle(b, ahead - b.until())
	else:
		var into := b.t - b.warn
		a0 = _gaze_angle(b, into)
		a1 = _gaze_angle(b, into + maxf(0.0, ahead))
	for k in 5:
		var u := _dir(lerpf(a0, a1, float(k) / 4.0))
		if off.dot(u) > 0.0 and absf(off.x * u.z - off.z * u.x) <= b.half:
			return true
		if is_equal_approx(a0, a1):
			break
	return false


func _on_blow_strike(b: Blow) -> void:
	# His patterns are his own fire, blade, ropes, crows and limbs, drawn (_draw_kit);
	# their marks stay in the enemy's ink while they burn, never Church light.
	for p: Light.Patch in b.patches:
		p.warn(1.0)
	_struck_kind = b.kind
	_struck_clock = clock
	_struck_angle = b.angle
	match b.kind:
		"drag":
			impact(b.at, 0.3)
		"cut":
			if b.count + 1 < _cuts_left:
				# Lock the next line only after its predecessor lands.
				_cut_lane(b.at, _lead_angle(b.at), maxf(0.9, CUT_AGAIN_WARN / haste()), b.count + 1)
			var tip: Vector3 = b.lanes[0][0] + b.lanes[0][1] * minf(9.0, float(b.lanes[0][2]))
			InkEffects.mark(get_tree(), &"crack", tip, b.angle, 3.0, 12.0)
			impact(tip, 0.65)
		"cross":
			InkEffects.play(get_tree(), &"stomp", b.at)
			impact(b.at, 0.5)
		"noose":
			colony.knockback_rats_in_circle(b.at, NOOSE_R + 0.4, 2.5, false, 0.0)
			impact(b.at, 0.3)
		"crows":
			_lane_impact(b, 0.3)
		"gaze":
			(b.patches[0] as Light.Patch).close()
			impact(b.at, 0.35)
		"reach":
			var end: Vector3 = b.lanes[0][0] + b.lanes[0][1] * float(b.lanes[0][2])
			InkEffects.mark(get_tree(), &"crack", end, b.angle, 2.6, 12.0)
			_lane_impact(b, 0.5)
		"round":
			impact(b.at, 0.65)
		"hooks", "haul":
			if act != "hooks" or b.count == 0:
				_lane_impact(b, 0.5 if b.kind == "hooks" else 0.35, act == "hooks")
		"spent":
			colony.knockback_rats_in_circle(b.at, SPENT_R, 3.5, false, 0.0)
			impact(b.at, 0.4)


func _on_blow_live(b: Blow, delta: float, into: float) -> void:
	match b.kind:
		"drag":
			var lane: Array = b.lanes[0]
			var from: Vector3 = lane[0]
			var u: Vector3 = lane[1]
			var span: float = lane[2]
			# What has burned out loses its mark.
			if into > DRAG_BURN and b.patches.size():
				var tail := minf(span - 0.05, b.speed * (into - DRAG_BURN))
				(b.patches[0] as Light.Patch).put(from + u * tail, u, Vector2(maxf(0.05, span - tail), DRAG_HALF))
			if b == _drag and act == "drag":
				var run := minf(b.speed * into, span)
				position = from + u * run
				_strides += b.speed * delta
				if run >= span:
					_drag_done()
		"gaze":
			if b.patches.size() > 1:
				var u := _dir(_gaze_angle(b, into))
				(b.patches[1] as Light.Patch).put(b.at, u, Vector2(_to_ring_edge(b.at, u, ring_r), GAZE_HALF))


func _on_blow_end(b: Blow) -> void:
	match b.kind:
		"cut":
			# Where it came down, the lane burns a while.
			var fire := _new_blow("cut_fire", "cut_fire", 0.05, CUT_FIRE)
			fire.at = b.at
			fire.angle = b.angle
			fire.half = CUT_HALF * 0.8
			fire.lanes = b.lanes.duplicate()
			var lane: Array = b.lanes[0]
			var mark := light.open(Light.LANE, lane[0], lane[1], Vector2(float(lane[2]), fire.half), 3)
			mark.warn(1.0)
			fire.patches.append(mark)
			if state == FIGHT and act == "cut" and not _has_blow("cut", b):
				if _again() > 0:
					_round()
				else:
					act = ""
					_pattern_t = PATTERN_GAP / haste()
		"round":
			if state == FIGHT and act == "round":
				_kneel(true)
		"cross":
			if state == FIGHT and act == "plant" and not _has_blow("cross", b):
				_kneel()
		"reach", "hooks":
			var h := _new_blow("haul", "haul", HAUL_AFTER / haste(), HAUL_BURN)
			h.at = b.at
			h.angle = b.angle
			h.half = b.half
			h.count = b.count
			h.lanes = b.lanes.duplicate()
			var lane: Array = b.lanes[0]
			var mark := light.open(Light.LANE, lane[0], lane[1], Vector2(float(lane[2]), b.half), 3)
			mark.warn(1.0)
			h.patches.append(mark)
			rec["hauls"] = int(rec["hauls"]) + 1
		"haul":
			if state == FIGHT and not _has_blow("haul", b):
				if act == "hooks":
					_hooks_rest = clock + HOOKS_RECOVERY
				elif act == "reach" and not _has_blow("reach"):
					_bow()
		"gaze":
			if state == FIGHT and act == "gaze" and not _has_blow("gaze", b):
				act = ""
				_pattern_t = PATTERN_GAP / haste()


func _blow_sear_gap(_b: Blow) -> float:
	return 0.10


func _on_hush() -> void:
	_fire_dwell.clear()
	if act != "hoist" and act != "split":
		act = ""
	_drags_left = 0
	_drag = null
	_cuts_left = 0


# ------------------------------------------------------------------ losses & his fall
func lost(s: Soul) -> void:
	if s == heart:
		_on_fell()


func _on_fell() -> void:
	souls.erase(heart)
	hush()
	state = DIE
	left = DYING
	task = null
	for s: Soul in _tasks():
		_set_task_open(s, false)
	fall()
	_drop_ring()
	_record_fall()
	GameFeel.hitstop(get_tree(), 0.18, 0.08, 2)
	shake(0.85)


## He drops to his knees, then forward over the sword; what is inside goes slack; the
## crows come down on him; the hooks fall out of the street.
func _come_down(delta: float) -> void:
	_fell += delta
	lift = maxf(0.0, lift - 9.0 * delta)
	if heart != null and is_instance_valid(heart):
		heart.global_position = _flat(position)
	if not _burnt and _fell > 1.6:
		_burnt = true
		colony.knockback_rats_in_circle(position, 5.0, 6.0, false, 0.0)
		for k in 12:
			var a := TAU * float(k) / 12.0
			church.bits.toss("forsworn_crow", position + _dir(a) * 9.0 + Vector3(0.0, 10.0, 0.0), -_dir(a) * 5.0 + Vector3.DOWN * 2.0, dice.randf_range(1.2, 1.8), 1.0, 0.0, 0.2)
		crowd.rout(16.0)
		InkEffects.mark(get_tree(), &"crack", position, 0.7, 5.0, 20.0)
		GameFeel.hitstop(get_tree(), 0.10, 0.1, 2)
		shake(0.7)
	if _fell > DYING and not done:
		done = true


func _flames(delta: float) -> void:
	_flame_t -= delta
	if _flame_t > 0.0 or DisplayServer.get_name() == "headless":
		return
	_flame_t = 0.12
	if _drag != null and _drag.live() and act == "drag":
		var u: Vector3 = _drag.lanes[0][1]
		InkEffects.play(get_tree(), &"flame", _flat(position) - u * 1.2 + Vector3.UP * 0.4, u, 1.1)


# ------------------------------------------------------------------ dev bot hooks
## His fire keeps to its lanes, so a blow elsewhere in the seal is no reason to stand
## still: when nothing reaches the way to the goal, the bot walks there; otherwise it
## dodges as the base bot does.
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
			return _flat(position)
		LOWERED:
			if task != null and is_instance_valid(task):
				return _flat(task.global_position)
			return _flat(position)
	if ward == 2 and act != "hoist" and act != "drop":
		# The rope at the nearest stake still standing.
		var best := Vector3.INF
		for k in 3:
			if ropes_cut.has(k):
				continue
			var p := _flat(ropes[k].global_position)
			if not best.is_finite() or p.distance_to(here) < best.distance_to(here):
				best = p
		if best.is_finite():
			return best
	for b in blows:
		if b.done:
			continue
		match b.kind:
			"drag":
				if b == _drag:
					var lane: Array = b.lanes[0]
					var u: Vector3 = lane[1]
					var n := Vector3(-u.z, 0.0, u.x)
					var side := 1.0 if _flat(here - b.at).dot(n) >= 0.0 else -1.0
					return _inside(b.at + u * float(lane[2]) * 0.55 + n * side * (DRAG_HALF + BOT_CLEAR), BOT_EDGE)
			"cross":
				# The cross's quarters while it burns; once it is out, its dead arms,
				# which are the saltire's quarters.
				var c := b
				if b.name == "saltire":
					for o in blows:
						if o.name == "cross" and not o.done:
							c = o
				var to := _flat(here - c.at)
				var a := atan2(to.z, to.x)
				var q := c.angle + PI * 0.25 + roundf((a - c.angle - PI * 0.25) / (PI * 0.5)) * PI * 0.5
				return _inside(c.at + _dir(q) * clampf(to.length(), 9.0, 12.0), BOT_EDGE)
			"cut", "reach":
				var lane: Array = b.lanes[0]
				var u: Vector3 = lane[1]
				var n := Vector3(-u.z, 0.0, u.x)
				var to := _flat(here - b.at)
				var side := 1.0 if to.dot(n) >= 0.0 else -1.0
				return _inside(b.at + u * clampf(to.dot(u), 4.0, 10.0) + n * side * (b.half + BOT_CLEAR), BOT_EDGE)
			"gaze":
				var to := _flat(here - b.at)
				var away := -signf(b.spin) if b.spin != 0.0 else 1.0
				return _inside(b.at + _dir(b.angle + away * 0.9) * clampf(to.length(), 7.0, 11.0), BOT_EDGE)
	return _hold_spot(here)


## Near him on the Lead Rat's side, ready for what he lays down.
func _hold_spot(here: Vector3) -> Vector3:
	var off := _flat(here - position)
	var dir := off.normalized() if off.length() > 0.5 else _dir(_lead_angle(ring_at))
	return _inside(_flat(position) + dir * 6.5, BOT_EDGE)


## The bot keeps its Colony off the hooks' band, where it is torn: a place there
## counts as struck (sealed_fight.gd weighs the Colony's spread with it).
func _threatened(p: Vector3) -> bool:
	if _ring_burns(p) or (sealed and ring_falls < 0.0 and state != LULL and _ring_dist(p) >= ring_r - RING_BAND - 0.8):
		return true
	return super._threatened(p)


func _extra_candidates(out: Array[Vector3], here: Vector3, _goal: Vector3) -> void:
	for b in blows:
		match b.kind:
			"drag", "cut", "cut_fire", "reach", "haul", "crows", "cross":
				for lane: Array in b.lanes:
					var from: Vector3 = lane[0]
					var u: Vector3 = lane[1]
					var n := Vector3(-u.z, 0.0, u.x)
					var s := clampf(_flat(here - from).dot(u), 0.0, float(lane[2]))
					for side: float in [-1.0, 1.0]:
						out.append(from + u * s + n * side * (b.half + 1.6))
			"noose", "spent":
				for k in 8:
					out.append(b.at + _dir(TAU * float(k) / 8.0) * (b.radius + 2.2))
			"gaze":
				var r := clampf(_flat(here - b.at).length(), 4.0, 10.0)
				var away := -signf(b.spin) if b.spin != 0.0 else 1.0
				for k in 3:
					out.append(b.at + _dir(b.angle + away * (0.4 + 0.25 * float(k))) * r)


# ------------------------------------------------------------------ films (--church-film)
func film_key() -> Array:
	match state:
		ENTER:
			return ["enter", 0.9]
		LOWERED:
			return ["w%d-%s-low" % [ward, "seal" if ward == 1 else "eye"], 0.9]
		EXHAUSTED:
			return ["w%d-exhausted" % ward, 0.9]
		LULL:
			return ["lull%d" % ward, 3.5]
		DIE:
			return ["fall", 1.0]
	if _out_t < 1.2 and _out_kind != "":
		return ["w%d-%s-out" % [ward, _out_kind], 0.5]
	match act:
		"hoist":
			return ["w2-hoist", 0.6]
		"drop":
			return ["w2-drop", 0.2]
		"split":
			return ["w3-split", 0.6]
	for b in blows:
		var live := b.live()
		match b.kind:
			"drag":
				return ["w1-drag" if live else "w1-drag-warn", 0.6 if live else 1.0]
			"cut":
				return ["w1-cut" if live else "w1-cut-warn", 0.1 if live else 1.0]
			"cross":
				return ["w1-plant" if live else "w1-plant-warn", 0.6 if live else 1.2]
			"noose":
				return ["w2-noose" if live else "w2-noose-warn", 0.1 if live else 1.0]
			"crows":
				return ["w2-crows" if live else "w2-crows-warn", 0.2 if live else 1.0]
			"gaze":
				return ["w3-gaze" if live else "w3-gaze-warn", 0.6 if live else 1.2]
			"reach", "haul":
				return ["w3-%s" % b.kind if live else "w3-%s-warn" % b.kind, 0.1 if live else 1.0]
	return ["w%d-idle" % ward, 1.2]


# ------------------------------------------------------------------ framed
## His ring is framed nearer than the other seals frame theirs (sealed_fight.gd
## VIEW_ROOM), so that he towers on the page: the view holds the Lead Rat's swarm and
## the whole of him (helm, ring of hooks, what hangs from the bough) and as much of
## the ring round them as that leaves; never nearer than VIEW_NEAR of the ring's own
## framing, never wider than all of it.
const VIEW_NEAR := 0.65
const VIEW_SWARM := 5.0           # page metres kept round the Lead Rat for the swarm
const VIEW_EDGE := 1.5            # and round the both of them
## His height on the page over his feet as he is drawn, to the tips of his hooks (as
## measured in the film: his ring of hooks stands high over his helm), and his reach
## to either side, sword and all.
const VIEW_TALL := 10.8 * BIG
const VIEW_WIDE := 5.0 * BIG
## The top of the page the boss's bar and its task's line cover: he is framed under it.
const VIEW_BAR := 0.15
var _view_h := 0.0


func _view_at(pitch: float) -> Vector3:
	var s := sin(pitch)
	var room := get_viewport().get_visible_rect().size
	var aspect := room.x / maxf(1.0, room.y)
	var ring_h := 2.0 * ring_r * VIEW_ROOM * s
	# Each on the page: across it, and down it (a metre of street south is s of it).
	var l := _flat(lead.global_position) if lead != null and is_instance_valid(lead) else ring_at
	var b := _flat(position + _hung_out())
	var head := b.z * s - VIEW_TALL - maxf(0.0, lift) * LEAN_UP.dot(PAGE_UP)
	if ward == 2 and lift > 0.0:
		# The bough he hangs from, and a little over it.
		var bough := _bough_at()
		head = minf(head, bough.z * s - bough.y * cos(pitch) - 1.0)
	var lo :=Vector2(minf(l.x - VIEW_SWARM, b.x - VIEW_WIDE), minf(l.z * s - VIEW_SWARM, head)) - Vector2.ONE * VIEW_EDGE
	var hi := Vector2(maxf(l.x + VIEW_SWARM, b.x + VIEW_WIDE), maxf(l.z * s + VIEW_SWARM, b.z * s + 1.5)) + Vector2.ONE * VIEW_EDGE
	_view_h = clampf(maxf((hi.y - lo.y) / (1.0 - VIEW_BAR), (hi.x - lo.x) / aspect), ring_h * VIEW_NEAR, ring_h)
	lo.y -= _view_h * VIEW_BAR
	# Its middle as near the ring's as keeps the both of them on the page.
	var half := Vector2(_view_h * aspect, _view_h) * 0.5
	var mid := Vector2(ring_at.x, ring_at.z * s)
	var at := (lo + hi) * 0.5
	for i in 2:
		if hi[i] - half[i] <= lo[i] + half[i]:
			at[i] = clampf(mid[i], hi[i] - half[i], lo[i] + half[i])
	return Vector3(at.x, 0.0, at.y / s)


func _view_height(_pitch: float) -> float:
	return _view_h


# ------------------------------------------------------------------ drawn
## Poses that face what they strike; the rest turn no further from the page than his
## shoulder (SHOWN_FAR), so his hook crown and the dragged blade never go edge-on (and
## the Hooks' two fistfuls, held up wide, are seen spread, not one behind the other).
const SHOWN_AIMED := {"plant": true, "kneel": true, "cut": true, "heave": true, "gaze": true, "reach": true, "bow": true,
	"lift": true, "heave2": true, "chop": true, "cut2": true, "wrench": true, "raise0": true, "raise1": true,
	"glare0": true, "glare1": true, "clench0": true, "clench1": true, "haul": true,
	"round_hit": true, "hooks_hit": true}
const SHOWN_FAR := 1.0
## Hoisted, he is drawn up the way he leans (encounter.gd stand), as the tree is
## (hanged_tree.gd), so his feet hang clear of the street under the bough.
const LEAN_UP := Vector3(0.0, 0.9131, -0.4078)
## The page's up, for the eye's heart to look along.
const PAGE_UP := Vector3(0.0, 0.4695, -0.8829)
## How far the eye's heart goes from its middle, as cut (forsworn_meshes.gd GAZE open).
const IRIS_ROOM := Vector2(0.3, 0.09)


## The cut is never drawn end on: turned at least this far off the page's line, so
## the blade over his shoulder and the swing down read as he turns by the seal.
const SHOWN_TURNED := {"lift": true, "heave": true, "heave2": true, "chop": true, "cut": true, "cut2": true, "wrench": true}
const TURNED_LEAST := 0.6


func _shown_yaw(pose: String) -> float:
	var yaw := heart.yaw if heart != null and is_instance_valid(heart) else 0.0
	if act == "round" and state == FIGHT:
		for b in blows:
			if b.kind == "round":
				var turn := clampf((b.t - b.warn) / b.burn, 0.0, 1.0)
				return _yaw_of_angle(b.angle) + (TAU * turn if b.live() else PI)
	if SHOWN_TURNED.has(pose):
		yaw = wrapf(yaw, -PI, PI)
		var off := clampf(absf(yaw), TURNED_LEAST, PI - TURNED_LEAST)
		return off if yaw >= 0.0 else -off
	if SHOWN_AIMED.has(pose):
		return yaw
	yaw = wrapf(yaw, -PI, PI)
	var a := absf(yaw)
	if a > 0.7:
		a = 0.7 + (a - 0.7) / (PI - 0.7) * (SHOWN_FAR - 0.7)
	return a if yaw >= 0.0 else -a


func _body_xf(pose := "stand0") -> Transform3D:
	var up := LEAN_UP * lift if lift > 0.0 else Vector3.UP * lift * BIG
	return stand(position + up + _hung_out(), _shown_yaw(pose), BIG)


## Hoisted, he is drawn HANG_DRAWN further out along the bough than he hangs, so
## that as large as he is drawn his black clears the trunk's. Only the drawing moves:
## nothing is aimed from it, and in Ward II nothing bites him.
const HANG_DRAWN := 1.6


func _hung_out() -> Vector3:
	if ward != 2 or lift <= 0.0:
		return Vector3.ZERO
	return HangedTree.BOUGH * HANG_DRAWN * clampf(lift, 0.0, 1.0)


func _pose() -> String:
	return _drawing()[0]


## What is drawn (forsworn_meshes.gd drawing): [drawing, squash].
func _drawing() -> Array:
	if state == FIGHT and ward == 2:
		return ["stand0" if act == "drop" and lift < 0.5 else "hang%d" % frame(_sway, 1.2, 2), Vector3.ONE]
	var got := _drawn_action()
	return Meshes.drawing(String(got[0]), float(got[1]), float(got[2]), clock, _strides)


## The action drawn, how much of it has gone and how long since it began: each blow
## from its warning, its strike from the moment it lands.
func _drawn_action() -> Array:
	var hit := clock - _struck_clock
	match state:
		ENTER:
			return ["climb", 0.0, 0.0] if lift < -0.6 else ["stand", 0.0, 0.0]
		LOWERED:
			if act == "round":
				return ["round", 1.0, hit]
			if ward == 1:
				return ["kneel", 0.0, 0.0]
			if _struck_kind == "haul" and hit < 0.4:
				return ["haul", 0.0, hit]
			return ["lowered", 0.0, 0.0]
		EXHAUSTED:
			return ["spent", 0.0, 0.0]
		DIE:
			return ["fall", 0.0, _fell]
		LULL:
			return ["stand", 0.0, 0.0]
	match act:
		"drag":
			if _drag != null and _drag.live():
				return ["drag", 0.0, _drag.t - _drag.warn]
			if _drag != null:
				return ["set", _drag.t / maxf(0.01, _drag.warn), _drag.t]
		"round", "hooks":
			for b in blows:
				if b.kind == act and not b.done:
					if b.live():
						return [act, 1.0, b.t - b.warn]
					return [act + "_warn", b.t / b.warn, b.t]
			return ["haul" if _struck_kind == "haul" else "hooks", 1.0, hit]
		"cut":
			if _struck_kind == "cut" and hit < 0.5:
				return ["cut", 0.0, hit]
			for b in blows:
				if b.kind == "cut" and not b.done and not b.live():
					# A cut told as the last one landed takes up after its wrench.
					var since := b.t - 0.5 if _struck_kind == "cut" and hit <= b.t + 0.01 else b.t
					since = maxf(0.0, since)
					return ["cut_warn", since / maxf(0.01, since + b.until()), since]
			if _struck_kind == "cut":
				return ["cut", 0.0, hit]
		"plant":
			for b in blows:
				if b.name == "cross" and not b.done and not b.live():
					return ["raise", b.t / maxf(0.01, b.warn), b.t]
			return ["plant", 0.0, hit if _struck_kind == "cross" else 1.0]
		"split":
			return ["split", 0.0, SPLIT_TIME - act_left]
		"gaze":
			for b in blows:
				if b.kind == "gaze" and b.live():
					return ["gaze", 0.0, b.t - b.warn]
			for b in blows:
				if b.kind == "gaze" and not b.done:
					return ["glare", b.t / maxf(0.01, b.warn), b.t]
			return ["gaze", 0.0, 1.0]
		"reach":
			if _struck_kind in ["reach", "haul"] and hit < 1.2:
				return [_struck_kind, 0.0, hit]
			for b in blows:
				if b.kind == "reach" and not b.done:
					return ["clench", b.t / maxf(0.01, b.warn), b.t]
			return ["reach", 0.0, 1.0]
	if ward == 3:
		return ["torn", 0.0, 0.0]
	if position.distance_to(_home()) > 0.4:
		return ["walk", 0.0, 0.0]
	return ["stand", 0.0, 0.0]


func _draw_ring_kit() -> void:
	if ring_kit.is_empty():
		return
	var n := ring_kit.size()
	for k in n:
		var row: Array = ring_kit[k]
		var at: Vector3 = row[0]
		var lands: float = float(row[2])
		if ring_falls < 0.0 and clock < lands - 0.15:
			continue
		var drop := 0.0
		if ring_falls >= 0.0:
			if ring_falls > RING_DROP_TIME:
				continue
			drop = clampf(ring_falls / RING_DROP_TIME, 0.0, 1.0)
		var into := clampf((clock - lands + 0.15) / 0.3, 0.0, 1.0) if ring_falls < 0.0 else 1.0
		var tilt := (float(k % 5) - 2.0) * 0.1 + drop * 1.2
		var face := float(row[1]) + PI * 0.5
		cast.place("forsworn_hook", Transform3D(Basis(Vector3.UP, -face) * Basis(Vector3.BACK, tilt), at + Vector3.UP * (3.0 * (1.0 - into))))
		var nxt: Array = ring_kit[(k + 1) % n]
		var to: Vector3 = nxt[0]
		if drop <= 0.0 and into >= 1.0 and clock >= float(nxt[2]) + 0.15:
			var d := to - at
			cast.place("forsworn_chain", Transform3D(Basis(Vector3.UP, -atan2(d.z, d.x)) * Basis.from_scale(Vector3(d.length(), 1.0, 1.0)), at + Vector3.UP * 1.3))


func _draw_boss() -> void:
	_draw_kit()
	var drawn := _drawing()
	var pose: String = drawn[0]
	var body := _body_xf(pose)
	body.basis = body.basis * Basis.from_scale(drawn[1])
	var now := Run.now_ms()
	var flash := heart.infection.flashing(now) if heart != null and is_instance_valid(heart) else false
	if over or state == DIE:
		flash = _fell < 0.4 and floori(_fell * 12.0) % 2 == 0
	var beat := floori(clock * 12.0)
	if _hit > 0.0 and not UiKit.reduce_motion() and not over:
		body.origin += Vector3(0.10 * (1.0 if beat % 2 else -1.0), 0.0, 0.0)
	cast.place("forsworn_" + pose, body, flash)
	_draw_gaze(pose, body, flash)
	_draw_seals(pose, body, now)
	if act == "hooks":
		_draw_hooks(pose, body)
	else:
		_draw_sword(pose, body)
	_draw_ropes(pose, body)
	if task == eye and state == LOWERED:
		cast.place("forsworn_eye", Transform3D(Basis(Vector3.UP, heart.yaw) * Basis.from_scale(Vector3.ONE * BIG), _flat(eye.global_position)), eye.infection.flashing(now))


## The eye over his helm (forsworn_meshes.gd gaze), his sign: lidded in Wards I and
## II, open in III with its heart on the Lead Rat (or down the lane its gaze burns),
## ash once put out. When he bows it is on the stones before him (the kit's eye).
func _draw_gaze(pose: String, body: Transform3D, flash: bool) -> void:
	if pose == "bow":
		return
	var p: Dictionary = Meshes.POSES.get(pose, {})
	var xf := Meshes.gaze_xf(body, pose)
	if p.get("dead", false):
		cast.place("forsworn_gaze_dead", xf, flash)
		return
	if float(p.get("open", 0.0)) < 0.5:
		cast.place("forsworn_gaze_lid", xf, flash)
		return
	cast.place("forsworn_gaze_open", xf, flash)
	var look := Vector2.ZERO
	var far := 0.0
	for b in blows:
		if b.kind == "gaze" and b.live():
			var u := _dir(_gaze_angle(b, b.t - b.warn))
			look = Vector2(u.x, u.dot(PAGE_UP))
			far = 1.0
	if far <= 0.0 and lead != null and is_instance_valid(lead):
		var d := lead.global_position - xf.origin
		look = Vector2(d.x, d.dot(PAGE_UP))
		far = clampf(look.length() / 6.0, 0.0, 1.0)
	var off := look.normalized() * far if look.length_squared() > 0.0001 else Vector2.ZERO
	cast.place("forsworn_iris", xf * Transform3D(Basis.IDENTITY, Vector3(off.x * IRIS_ROOM.x, off.y * IRIS_ROOM.y, 0.07)), flash)


## The oath seals on his breastplate; the one laid down lies on the street.
func _draw_seals(pose: String, body: Transform3D, now: int) -> void:
	if ward != 1 or state == DIE:
		return
	for k in 3:
		var s := seals[k]
		if s.infection.is_dead():
			continue
		if s == task and state == LOWERED:
			cast.place("forsworn_seal", Transform3D(Basis(Vector3.RIGHT, -PI * 0.5) * Basis.from_scale(Vector3.ONE * 1.6), _flat(s.global_position) + Vector3.UP * 0.1), s.infection.flashing(now))
			continue
		cast.place("forsworn_seal", body * Meshes.seal_xf(pose, k))


## The greatsword: dragged behind him, heaved over, brought down along the cut, stood
## in the street as the cross he kneels at, hanging from his hand on the rope.
func _draw_sword(pose: String, body: Transform3D) -> void:
	var hand := body * Meshes.hand(pose)
	var yaw := _shown_yaw(pose)
	var ahead := Vector3(sin(yaw), 0.0, cos(yaw))
	var left := Vector3(cos(yaw), 0.0, -sin(yaw))
	# Dragged out behind his sword side, so the page sees it however he faces.
	var tip := _flat(hand) - (ahead * 4.6 + left * 3.0) * BIG + Vector3.UP * 0.1
	var p: Dictionary = Meshes.POSES.get(pose, {})
	var long := 1.0
	if over or state == DIE or state == EXHAUSTED:
		tip = _flat(hand) + Vector3(cos(yaw + 1.2), 0.0, sin(yaw + 1.2)) * 6.5 * BIG
		hand = _flat(hand) + Vector3.UP * 0.3 * BIG
	elif act == "round" and state == FIGHT and _struck_kind == "round":
		tip = hand + ahead * 6.8 * BIG
		long = 1.3
	elif pose.begins_with("set"):
		# Dug in at his sword side and behind, out where the page sees it past him.
		tip = _flat(hand) - (ahead * 2.4 + left * 5.4) * BIG + Vector3.UP * 0.1
	elif p.has("hilt"):
		# Lifted before him, point down, in both fists, to be driven in.
		hand = body * (p["hilt"] as Vector3)
		tip = body * (p["tip"] as Vector3)
	elif _plant_at.is_finite() and (act == "plant" or state == LOWERED and ward == 1):
		# Stood in the street before him as a cross, his fists on its grip: straight
		# down his drawing, as he leans to the page.
		hand = body * Vector3(0.0, 6.2, 2.4)
		tip = body * Vector3(0.0, -0.6, 2.4)
	elif p.has("blade"):
		# Up over him, out past his right shoulder, so it reads whichever way he cuts.
		tip = hand + (body.basis * (p["blade"] as Vector3)).normalized() * 6.8 * BIG
	elif pose in ["chop", "cut", "cut2", "wrench"]:
		var a := _struck_angle
		if pose == "chop":
			for b in blows:
				if b.kind == "cut" and not b.done and not b.live():
					a = b.angle
					break
		var u := _dir(a)
		if pose == "chop":
			# Coming over and down: up before him along the lane.
			tip = hand + (u * 0.55 + Vector3.UP * 0.84).normalized() * 6.8 * BIG
		else:
			tip = _flat(hand) + u * 6.8 * BIG
		if pose == "cut":
			# As it lands it is drawn longer than it is, out along all it cuts.
			long = 1.25
	elif ward == 2 and state == FIGHT and lift > 1.0:
		# Let fall as he was hoisted: it lies in the street under his feet, so the
		# page sees how far over the street he hangs (held down his side, it stood
		# him on its point).
		hand = _flat(position + _hung_out()) + Vector3(-1.2, 0.12, 1.0) * BIG
		tip = hand + Vector3(0.88, 0.0, 0.47) * 6.8 * BIG
	elif ward == 2 and state == FIGHT:
		tip = hand + Vector3.DOWN * 6.8 * BIG
	_place_sword(hand, tip, long)


func _place_sword(hilt: Vector3, tip: Vector3, long := 1.0) -> void:
	if (tip - hilt).length() < 0.1:
		return
	# Its flat turned to the page, so the blade reads its whole length; as large as he is.
	cast.place("forsworn_sword", Meshes.sword_xf(hilt, tip).scaled_local(Vector3(BIG, BIG * long, BIG)))


## Ward II: his rope over the bough, and the ropes from it down to the stakes.
func _draw_ropes(pose: String, body: Transform3D) -> void:
	if ward != 2 or stakes.is_empty() or state == DIE:
		return
	var bough := _bough_at()
	var hoisted := act != "hoist" or act_left < HOIST_TIME * 0.5
	for k in 3:
		cast.place("forsworn_stake", Transform3D(Basis.IDENTITY, stakes[k]))
		if ropes_cut.has(k) or not hoisted or state != FIGHT:
			continue
		_rope(bough, stakes[k] + Vector3.UP * 1.2)
	if state == FIGHT and act != "drop":
		# His own, from the knot at his neck: heavier, as large as he is.
		_rope(body * Meshes.neck_at(pose), bough, BIG * 1.2)


func _rope(a: Vector3, b: Vector3, heavy := 1.0) -> void:
	var d := b - a
	if d.length() < 0.1:
		return
	var y := d.normalized()
	var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(y)
	cast.place("forsworn_rope", Transform3D(Basis(x * heavy, y * d.length(), z * heavy), a))


## Keep each chain attached to the same fist through the wait and haul.
func _draw_hooks(pose: String, body: Transform3D) -> void:
	for b in blows:
		if b.kind not in ["hooks", "haul"] or (b.kind == "hooks" and not b.live()):
			continue
		var hand: Vector3 = body * (Meshes.POSES[pose]["right" if b.count >= 2 else "left"] as Vector3)
		var u: Vector3 = b.lanes[0][1]
		var far := b.at + u * float(b.lanes[0][2])
		var t := clampf((b.t - b.warn) / b.burn, 0.0, 1.0)
		var at := hand.lerp(far, t if b.kind == "hooks" else 1.0 - t)
		cast.place("forsworn_hook", stand(at, _yaw_of(u), 1.8))
		var d := at - hand
		if d.length() > 0.1:
			var along := Basis(Quaternion(Vector3.RIGHT, d.normalized()))
			cast.place("forsworn_chain", Transform3D(along * Basis.from_scale(Vector3(d.length(), 1.0, 1.0)), hand))


func _draw_kit() -> void:
	var fb := frame(clock, 8.0, 3)
	for b in blows:
		match b.kind:
			"drag":
				if b.live():
					_fire_lanes(b, DRAG_BURN, fb, 2.4)
			"cross":
				if b.live():
					_fire_lanes(b, PLANT_BURN, fb, 2.6)
			"cut_fire":
				var lane: Array = b.lanes[0]
				var s := 1.5
				var k := 0
				while s < float(lane[2]) and k < 14:
					_flame_at(lane[0] + lane[1] * s, (fb + k) % 3, 0.95)
					s += 2.6
					k += 1
			"noose":
				var h := 6.0 * clampf(b.until() / maxf(0.01, b.warn), 0.0, 1.0) if not b.live() else 0.3 + 4.0 * clampf((b.t - b.warn) / maxf(0.01, b.burn), 0.0, 1.0)
				cast.place("forsworn_noose", Transform3D(Basis.from_scale(Vector3(NOOSE_R, 1.0, NOOSE_R)), b.at + Vector3.UP * (0.3 + h)))
			"crows":
				if not b.live():
					continue
				var f := clampf((b.t - b.warn) / maxf(0.01, b.burn), 0.0, 1.0)
				for lane: Array in b.lanes:
					var u: Vector3 = lane[1]
					var span: float = lane[2]
					for j in 2:
						var at: Vector3 = lane[0] + u * span * (1.0 - f) * (1.0 - 0.3 * float(j))
						cast.place("forsworn_crow", Transform3D(Basis(Vector3.UP, _yaw_of(-u)) * Basis.from_scale(Vector3.ONE * 1.4), at + Vector3.UP * (1.2 + 3.0 * (1.0 - f))))
			"gaze":
				if not b.live():
					continue
				var u := _dir(_gaze_angle(b, b.t - b.warn))
				var span := _to_ring_edge(b.at, u, ring_r)
				var r := b.hole + 1.0
				var k := 0
				while r < span and k < 12:
					_flame_at(b.at + u * r, (fb + k) % 3, 1.1)
					r += 1.9
					k += 1
			"reach", "haul":
				if act == "hooks":
					continue
				var lane: Array = b.lanes[0]
				var span: float = lane[2]
				var long := 0.0
				if b.kind == "reach":
					long = span * clampf((b.t - b.warn) / maxf(0.01, b.burn), 0.0, 1.0) if b.live() else 0.0
				else:
					long = span * (1.0 - clampf((b.t - b.warn) / maxf(0.01, b.burn), 0.0, 1.0)) if b.live() else span
				if long > 0.5:
					var u: Vector3 = lane[1]
					var from: Vector3 = lane[0] + Vector3.UP * 0.6
					cast.place("forsworn_limb", Transform3D(Basis(Vector3.UP, _yaw_of(u)) * Basis.from_scale(Vector3(1.4, 1.4, long)), from))
					cast.place("forsworn_claw", Transform3D(Basis(Vector3.UP, _yaw_of(u)) * Basis.from_scale(Vector3.ONE * 1.4), from + u * long))
			"spent":
				if not b.live() and b.until() > 0.5:
					continue
				for k in 10:
					var a := TAU * float(k) / 10.0
					cast.place("forsworn_hook", Transform3D(Basis(Vector3.UP, -a), b.at + _dir(a) * (b.radius - 0.8)))
	if _lull_wave >= 0.0:
		var r := lerpf(1.5, ring_r, clampf(_lull_wave / 0.85, 0.0, 1.0))
		for k in 20:
			_flame_at(position + _dir(TAU * float(k) / 20.0) * r, (fb + k) % 3, 0.8)


## Flames where a lane's fire burns now (it runs out at the blow's speed and burns
## `hold` behind its head).
func _fire_lanes(b: Blow, hold: float, fb: int, every: float) -> void:
	var now := b.t - b.warn
	var k := 0
	for lane: Array in b.lanes:
		var span: float = lane[2]
		var s := every * 0.5
		while s < span and k < 40:
			var on_at := s / maxf(b.speed, 0.1)
			if now >= on_at and now <= on_at + hold:
				_flame_at(lane[0] + lane[1] * s, (fb + k) % 3, 0.95)
			s += every
			k += 1


func _flame_at(at: Vector3, f: int, size: float) -> void:
	cast.place("forsworn_flame%d" % f, Transform3D(Basis(Vector3.RIGHT, -LEAN) * Basis.from_scale(Vector3.ONE * size), _flat(at)))
