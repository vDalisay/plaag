extends "res://scripts/modes/endless/church/sealed_fight.gd"
## The Cherub, sealed (docs/plan/contrast-and-pressure.md, Decisions 14 and 15; GLOSSARY):
## the Countryside's Area end boss. Four faces on one neck, a man, a lion, an ox and
## an eagle; four wings; a sword of flame that turns every way. It seals the square
## with a ring of its own flame and fights in three Wards. In each Ward a face turns
## to the swarm and works; after its pattern the face is set down to be bitten, and
## the swarm bites out its eyes. A face put out hangs dark and never turns again.
##   Ward I, the Ox: it ploughs straight across the seal, ring to ring, and its
##     furrows burn behind it, with gaps left in them (along the Countryside's own
##     fields where they lie, best the ploughland; straight across the seal where
##     none do). Put out the Ox: exhausted, bitten until Ward I empties.
##   Lull (~10 s): pilgrims flee across the ring from the road.
##   Ward II, the Lion and the Eagle: the Lion roars, a cone of fire that drives the
##     swarm back out to the ring; the Eagle rises, its shadow marks where it will
##     stoop, and it stoops there. Put out both: exhausted again.
##   Lull: pilgrims again.
##   Ward III, the Man and the sword: the sword turns every way out to the ring,
##     a band left where it does not reach; the Man names the Lead Rat, his mark
##     follows it, and the sword strikes there late. Put out the last face and the
##     Cherub falls.
## Fire (the furrows, the Lion's roar, the stoop's embers, the ring) wounds by dwell,
## one whole wound a tick (colony.gd single_wounds); the stoop, the sweep and the
## strike are blows, shielded by the Colony (church/shield.gd). Every pattern is
## marked in the enemy ink before it lands, made of the Cherub and its kit (never
## plain light), and reaches the seal. Built on church/sealed_fight.gd.

const Meshes := preload("res://scripts/modes/endless/bosses/cherub_meshes.gd")

# ------------------------------------------------------------------ tuning
## It, its ring and its faces.
const BIG := 1.35
const ENTER_TIME := 2.4
const ENTER_LIFT := 11.0
const DYING := 5.6
const WALK := 3.4
const FLY := 13.0
const FLY_LIFT := 1.4
const HOME_OFF := 3.0             # where it stands between patterns, off the middle away from the Lead Rat
const RING_FLAMES := 44
const RING_FLAME := 1.15
const RING_OUT := 0.45            # the flames stand this far out past the seal's line
const RING_BAND := 0.45           # rats this near the seal's line or past it burn by dwell
const SWORD := 0.82               # the sword in the hand, as cut (bosses/cherub_meshes.gd)
const TURN_RATE := 3.4            # radians a second the faces turn round the neck
const OUT_DROOP := 0.95
const WARD_FACES := {1: ["ox"], 2: ["lion", "eagle"], 3: ["man"]}

## A face set down to be bitten.
const FACE_CAP := 13.0            # the most its meter climbs in a second
const FACE_HALF := 40.0           # half of it at this bite rate
const FACE_CLEANSE := 0.4
const LOWER_TIME := [7.0, 6.2, 6.0]
const FACE_SHARE := [20.0, 12.0]  # % of the bar a face put out gives, Wards I and II
const RAISE_FLING := 5.0
const PATTERN_GAP := 1.1          # between a face raised (or put out) and the next pattern
const FIRST_PATTERN := 1.6

## Ward I: the Ox at the plough.
const FURROWS := 3                # the first time; one more each time it ploughs again, to FURROWS_MOST
const FURROWS_MOST := 4
const FURROW_TIGHT := 5.0          # the nearest furrows lie, to keep them in a narrow field
const FURROW_SPACE := 6.2
const FURROW_HALF := 1.05
const FURROW_GAPS := 2
const GAP_LEN := 3.4
const PLOUGH_WARN := 2.3
const PLOUGH_SPEED := 10.5
const PLOUGH_IN := 2.6            # it starts and stops this far in from the seal
const FIRE_HOLD := 2.6            # seconds a stretch of furrow burns once ploughed
const FURROW_STEP := 2.6
const FURROW_SIZE := 1.3

## Ward II: the Lion's roar and the Eagle's stoop.
const ROAR_WARN := 1.55
const ROAR_BURN := 1.5
const ROAR_HALF := 0.46           # radians either side of its way
const ROAR_HOLE := 1.4
const ROAR_PUSH := 7.5            # metres a second it drives the swarm back
const ROAR_NEXT := 0.45           # each roar follows the last by this
const ROARS_MOST := 4              # two, three, then four quick turns
const RISE_TIME := 1.0
const RISE_HEIGHT := 7.5
const HUNT_TIME := 2.5
const LOCK_TIME := 0.55
const STOOP_TIME := 0.35
const STOOP_BURN := 0.3
const SHADOW_CHASE := 0.78        # of the Lead Rat's best speed
const STOOP_R := 4.2
const STOOP_FIRE := 1.6
const STOOPS_MOST := 2             # one the first time, then two, the second risen to at once
const RERISE := 0.55               # of RISE_TIME, for the second
const SHADOW_SIZE := 1.15
const DART_WARN := 1.9
const RETURN_WARN := 0.8
const DART_TIME := 0.35
const DART_HALF := 1.5
const DART_RECOVERY := 1.2

## Ward III: the sword that turns every way, and the Man's mark.
const WAYS_WARN := 1.6
const WAYS_BURN := 1.2
const WAYS_HALF := 1.3
const WAYS_RECOVERY := 1.0
const SWEEP_WARN := 1.9
const SWEEP_TIME := 1.5
const SWEEP_HALF := 0.85          # metres either side of the blade
const SWEEP_HOLE := 2.2
const SWEEP_GAP := 3.2            # the band it leaves
const MARK_FOLLOW := 2.8
const MARK_LOCK := 0.55
const MARK_BURN := 0.35
const MARK_R := 3.0
const MARK_CHASE := 0.8
const MARK_CHASE_MORE := 0.08       # faster each time the Man is raised again
const SWEEPS_MOST := 3
const MARK_STUCK := 1.4           # the sword stands in the street this long after

## Exhausted.
const EXHAUSTED_TIME := 14.0
const IDLE_GAP := 4.6
const SPENT_WARN := 1.7
const SPENT_R := 4.4

## Fire by dwell, whole wounds.
const FIRE_TICK := 0.15
const FIRE_WOUND_EVERY := 0.5
const ROAR_WOUND_EVERY := 1.0      # the roar's breath drives the swarm back more than it burns it: one wound a roar at most
const RING_WOUND_EVERY := 1.0      # the seal's flames, to what of the swarm spills onto them

## Damage & attrition (shares of the Lead Rat's max_health, shielded by church/shield.gd).
## Harder than the Inquisitor's (inquisitor_sealed.gd): more, faster and wider.
const WOUND := {"furrow": 0.48, "roar": 0.46, "ways": 0.46, "dart": 0.60, "stoop": 0.62, "stoop_fire": 0.40, "sweep": 0.60, "mark": 0.64, "spent": 0.42}
const CEILING := {"stoop": 0.08, "sweep": 0.08, "dart": 0.08, "mark": 0.075, "spent": 0.05}
const FIRE := ["furrow", "roar", "ways", "stoop_fire"]

enum { ENTER, FIGHT, LOWERED, EXHAUSTED, LULL, DIE }


var state := ENTER
var act := ""                     # "", "fly", "plough", "roar", "rise", "hunt", "stoop", "dart", "sweep", "ways", "name"
var act_left := 0.0
var faces := {}                   # face -> its Soul (the meter the swarm bites)
var put_out: Array[String] = []
var out_yaw := {}                 # face -> the way it hangs, frozen when it was put out
var _out_seen := {}               # face -> the way it was first seen hanging dark
var lowered := ""
var head_yaw := 0.0               # the Man's face's yaw; the rest are round the neck from it
var lift := 0.0                   # metres above the street
var furrows: Array = []           # [a: Vector3, b: Vector3] the furrows last laid
var field_given := false
var field_rect := Rect2()
var sweeps := 0
var stoops := 0                   # the Eagle's stoops still to come this time
var _furrow_n := FURROWS
var _pattern_t := 0.0
var _next_face := 0
var _cycles := 0
var _fly_to := Vector3.INF
var _mid_furrow: Blow = null      # the furrow it ploughs itself; the rest burn with it
var _from_road := false
var _road_angle := 0.0
var _plough_from := Vector3.ZERO
var _plough_u := Vector3.RIGHT
var _plough_run := 0.0
var _stoop_from := Vector3.ZERO
var _stoop_lift := 0.0
var _dart_way := Vector3.RIGHT
var _dart_previous := 0.0
var _dart_landed := -INF
var _ways_angle := 0.0
var _ways_bow := INF
var _struck_at := Vector3.INF     # where the sword stands after the Man's strike
var _struck_t := 0.0
var _out_t := 0.0                 # seconds since a face was put out
var _out_kind := ""
var _lull_wave := -1.0
var _idle_t := 0.0
var _exhausted_shrugged := false
var _fire_dwell := {}
var _fire_t := 0.0
var _flame_t := 0.0
var _toss_t := 0.0
var _die_from := Vector3.ZERO
var _burnt := false
var _strides := 0.0
var _hit := 0.0
var _trace := "--church-trace" in OS.get_cmdline_user_args()
var _trace_t := 0.0
# Only for the drawing: when it came down at the furrow's end, touched the street, and
# last let out a breath.
var _yoke_at := -1.0
var _touch_at := -1.0
var _breath_at := -1.0


func begin() -> void:
	left = ENTER_TIME
	lift = ENTER_LIFT
	heart = add_soul("cherub", 1.0, "cone", position)
	heart.size = BIG
	heart.infection.cleanse_rate = 0.0
	heart.infection.bitten.connect(func(_c: float) -> void: _hit = 0.12)
	_set_heart_open(false)
	var free: Vector2 = colony.nav.resolve_xy(Vector2(position.x, position.z))
	position = Vector3(free.x, 0.0, free.y)
	heart.global_position = position
	heart.yaw = atan2(heading.x, heading.z)
	head_yaw = heart.yaw
	square = position
	ring_at = position
	var health_mult := 1.0
	var hm: Variant = game.get("area_health_mult") if game != null else null
	if (hm is float or hm is int) and float(hm) > 0.0:
		health_mult = float(hm)
	for kind: String in Meshes.FACES:
		var s := Soul.new("face", FACE_CAP / (1.0 + 0.12 * pilgrimage) / sqrt(health_mult))
		s.size = 0.5
		s.infection.cleanse_rate = FACE_CLEANSE
		s.infection.gain_half = FACE_HALF
		s.top_level = true
		add_child(s)
		s.global_position = position
		s.remove_from_group("townsfolk")
		s.infection.died.connect(_on_face_out.bind(kind), CONNECT_ONE_SHOT)
		s.infection.bitten.connect(func(_c: float) -> void: _hit = 0.12)
		faces[kind] = s
	_init_sealed_rec(&"cherub_end", {
		"faces_out": [], "lowered": {}, "plough": 0, "furrows": 0, "furrows_on_field": 0, "field_given": false,
		"roars": 0, "roar_pushed": 0, "stoops": 0, "stoop_miss": -1.0, "sweeps": 0, "sweep_gap": [], "marks": 0,
		"mark_late": [], "out_turned": 0.0, "fire_wounds": 0, "fire_kills": 0, "ring_kills": 0, "lead_by": {},
		"bite_secs": 0.0, "lulls": [],
	})


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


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
	var free: Vector2 = colony.nav.resolve_xy(Vector2(ring_at.x + off.x, ring_at.z + off.z))
	return Vector3(free.x, 0.0, free.y)


func _ward_faces() -> Array:
	return WARD_FACES.get(clampi(ward, 1, 3), ["man"])


func _ward_left() -> Array[String]:
	var out: Array[String] = []
	for kind: String in _ward_faces():
		if not put_out.has(kind):
			out.append(kind)
	return out


func _home() -> Vector3:
	if ward == 1:
		return position
	if ward == 3:
		return _inside(ring_at, 1.0)
	return _inside(ring_at + _dir(_lead_angle(ring_at) + PI) * HOME_OFF, 3.0)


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
	var all := _ward_faces()
	return "Faces  %d/%d" % [all.size() - _ward_left().size(), all.size()]


# ------------------------------------------------------------------ main tick
func step(delta: float) -> void:
	_beat += delta
	_hit = maxf(0.0, _hit - delta)
	_out_t += delta
	_struck_t = maxf(0.0, _struck_t - delta)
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
		_flames(delta)
		return
	_set_heart_open(state == EXHAUSTED)
	left -= delta
	_steer_blows(delta)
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
	_turn_faces(delta)
	heart.global_position = position
	_place_faces()
	_watch_out_faces()
	_flames(delta)
	_trace_t -= delta
	if _trace and _trace_t <= 0.0:
		_trace_t = 2.0
		var near := 0
		if colony.sim != null:
			for p: Vector3 in colony.sim.rat_positions(false):
				if _flat(p).distance_to(position) < 5.0:
					near += 1
		var low_v := -1.0
		if lowered != "":
			low_v = (faces[lowered] as Soul).infection.value
		print("CHERUB_TRACE t=%.1f ward=%d state=%d act=%s low=%s face=%.1f out=%s bar=%.1f open=%s boss=(%.1f,%.1f) lift=%.1f lead=(%.1f,%.1f) d=%.1f colony=%d near=%d blows=%d dodging=%s hp=%.1f" % [
			_now(), ward, state, act, lowered, low_v, str(put_out), heart.infection.value, str(raid_open()), position.x, position.z, lift,
			lead.global_position.x, lead.global_position.z, _flat(lead.global_position).distance_to(position), colony_size(), near,
			blows.size(), str(dodging), float(lead.health)])


func _move(delta: float) -> void:
	if state == DIE:
		return
	var face_way := _lead_angle()
	var lift_to := 0.0
	match state:
		ENTER:
			lift_to = 0.0
			lift = move_toward(lift, 0.0, ENTER_LIFT / ENTER_TIME * delta)
		FIGHT:
			match act:
				"fly":
					lift_to = FLY_LIFT
					if _fly_to.is_finite():
						var off := _flat(_fly_to - position)
						if off.length() > 0.05:
							position += off.normalized() * minf(off.length(), FLY * haste() * delta)
							_strides += minf(off.length(), FLY * haste() * delta)
						face_way = atan2(_plough_u.z, _plough_u.x)
				"plough":
					face_way = atan2(_plough_u.z, _plough_u.x)
				"rise", "hunt":
					lift_to = RISE_HEIGHT
				"stoop":
					lift_to = -1.0
				"dart":
					face_way = atan2(_dart_way.z, _dart_way.x)
					if _fly_to.is_finite():
						lift_to = FLY_LIFT
						position = position.move_toward(_fly_to, FLY * haste() * delta)
						if position == _fly_to:
							_fly_to = Vector3.INF
							_dart_lane(_dart_way, false)
				"ways":
					face_way = _ways_angle
				_:
					_walk_home(delta)
		LULL:
			_walk_home(delta)
	if lift_to >= 0.0 and state != ENTER:
		lift = move_toward(lift, lift_to, (RISE_HEIGHT / maxf(0.2, RISE_TIME) if lift_to > lift else 9.0) * delta)
	heart.yaw = lerp_angle(heart.yaw, _yaw_of_angle(face_way), 1.0 - exp(-6.0 * delta))


func _walk_home(delta: float) -> void:
	if not sealed:
		return
	var off := _flat(_home() - position)
	var far := off.length()
	if far > 0.3:
		var moved := minf(far, WALK * haste() * (1.6 if far > 6.0 else 1.0) * delta)
		position += off / far * moved
		_strides += moved


## Which face looks, and which way: the Ward's face at work turns to its work, to
## the swarm; a face set down looks where the body bows.
func _look() -> Array:
	var kind := ""
	var a := _lead_angle()
	match state:
		LOWERED:
			return [lowered, heart.yaw]
		FIGHT:
			match act:
				"fly", "plough":
					kind = "ox"
					a = atan2(_plough_u.z, _plough_u.x)
				"roar":
					kind = "lion"
					var next := _next_roar()
					if next != null:
						a = next.angle
				"rise", "hunt", "stoop":
					kind = "eagle"
					for b in blows:
						if b.kind == "stoop":
							a = _lead_angle_to(b.at)
				"dart":
					kind = "eagle"
					a = atan2(_dart_way.z, _dart_way.x)
				"ways":
					kind = "man"
					a = _ways_angle
				"sweep", "name":
					kind = "man"
					for b in blows:
						if b.kind == "mark":
							a = _lead_angle_to(b.at)
	if kind == "" or put_out.has(kind):
		var left_now := _ward_left()
		kind = left_now[_next_face % left_now.size()] if not left_now.is_empty() else "man"
	return [kind, _yaw_of_angle(a)]


func _lead_angle_to(p: Vector3) -> float:
	var off := _flat(p - position)
	return atan2(off.z, off.x) if off.length() > 0.2 else _lead_angle()


func _turn_faces(delta: float) -> void:
	var look := _look()
	var kind: String = look[0]
	var want := wrapf(float(look[1]) - float(Meshes.TURN.get(kind, 0.0)), -PI, PI)
	var d := angle_difference(head_yaw, want)
	head_yaw = wrapf(head_yaw + clampf(d, -TURN_RATE * haste() * delta, TURN_RATE * haste() * delta), -PI, PI)


# ------------------------------------------------------------------ arrival & seal hooks
func _seal_group() -> String:
	return "cherub_end"


func _step_enter(delta: float) -> void:
	_hold_enter(delta)
	if left <= 0.0:
		lift = 0.0
		_seal()


func _on_seal_place() -> void:
	position = _inside(ring_at + _dir(_lead_angle(ring_at) + PI) * HOME_OFF, 3.0)
	heart.global_position = position


func _on_seal_burst() -> void:
	for k in 16:
		var a := TAU * float(k) / 16.0
		church.bits.toss("cherub_flame%d" % (k % 3), position + Vector3(0.0, 0.6, 0.0), _dir(a) * dice.randf_range(7.0, 11.0) + Vector3.UP * 3.0, 0.7, 0.9, 0.0)
	InkEffects.play(get_tree(), &"stomp", position)


func _build_ring_kit() -> void:
	# The seal is its own fire: tongues of flame stood round the square in the enemy's ink.
	var from := _lead_angle(ring_at)
	for k in RING_FLAMES:
		var a := TAU * float(k) / float(RING_FLAMES)
		var at := ring_at + _dir(a) * (ring_r + RING_OUT)
		if colony.nav.is_blocked_xy(at.x, at.z):
			continue
		var turn := fposmod(a - from, TAU) / TAU
		# [at, angle, lands_at]
		ring_kit.append([at, a, clock + 0.15 + 0.85 * minf(turn, 1.0 - turn) * 2.0])


func _on_sealed() -> void:
	_begin_ward(1)


func _begin_ward(n: int) -> void:
	if n > 1:
		ward = n
		wards_seen.append(n)
		(rec["wards"] as Array).append([n, snappedf(_now(), 0.1), -1.0])
	state = FIGHT
	act = ""
	lowered = ""
	_set_heart_open(false)
	_pattern_t = FIRST_PATTERN
	_next_face = 0
	_cycles = 0
	if n > 1:
		shake(0.6)
		InkEffects.play(get_tree(), &"stomp", position)
		for k in 10:
			church.bits.toss("cherub_flame%d" % (k % 3), position + Vector3(0.0, 2.4, 0.0), _dir(TAU * float(k) / 10.0) * 6.0 + Vector3.UP * 4.0, 0.6, 0.8, 0.0)


# ------------------------------------------------------------------ the Ward's patterns
func _step_fight(delta: float) -> void:
	act_left -= delta
	match act:
		"ways":
			if clock >= _ways_bow + WAYS_RECOVERY:
				_name()
		"rise":
			if act_left <= 0.0:
				_hunt()
		"":
			_pattern_t -= delta
			if _pattern_t <= 0.0:
				_begin_pattern()


func _begin_pattern() -> void:
	var left_now := _ward_left()
	if left_now.is_empty():
		return
	var kind: String = left_now[_next_face % left_now.size()]
	_next_face += 1
	_cycles += 1
	# Each time a face is raised again its pattern comes back more, faster and wider.
	match kind:
		"ox":
			_furrow_n = mini(FURROWS_MOST, FURROWS + _again("ox"))
			_plough()
		"lion":
			_roar()
		"eagle":
			stoops = mini(STOOPS_MOST, 1 + _again("eagle"))
			_rise()
		_:
			_man()


## How many times this face has been set down already.
func _again(kind: String) -> int:
	return int((rec["lowered"] as Dictionary).get(kind, 0))


func _has_blow(kind: String) -> bool:
	for b in blows:
		if b.kind == kind and not b.done:
			return true
	return false


# ------------------------------------------------------------------ Ward I: the Ox at the plough
## Lays the furrows: along the Countryside's field nearest the Lead Rat (the
## ploughland best), as near it as the field lets; straight across the seal, at the
## Lead Rat, where no field lies in it. `given` stands in for game.fields().
func lay_furrows(given: Array = []) -> Array:
	var source: Array = given
	if source.is_empty() and game != null and game.has_method("fields"):
		var raw: Variant = game.call("fields")
		if raw is Array:
			source = raw as Array
	var field := _pick_field(source)
	var here := _flat(lead.global_position)
	var u := Vector3.ZERO
	var mid_off := 0.0
	field_given = not field.is_empty()
	if field_given:
		field_rect = field["rect"]
		u = Vector3.RIGHT if field_rect.size.x >= field_rect.size.y else Vector3.BACK
		var n0 := Vector3(-u.z, 0.0, u.x)
		var c := Vector3(field_rect.get_center().x, 0.0, field_rect.get_center().y)
		var field_off := _flat(c - ring_at).dot(n0)
		var half_w := (field_rect.size.y if u == Vector3.RIGHT else field_rect.size.x) * 0.5
		mid_off = clampf(_flat(here - ring_at).dot(n0), field_off - half_w + 1.0, field_off + half_w - 1.0)
	else:
		u = _dir(dice.randf_range(0.0, PI))
		var n1 := Vector3(-u.z, 0.0, u.x)
		mid_off = _flat(here - ring_at).dot(n1)
	var n := Vector3(-u.z, 0.0, u.x)
	var count := _furrow_n
	var space := FURROW_SPACE
	if field_given:
		# Drawn in as near as they may lie, to keep them in the field.
		var width := field_rect.size.y if u == Vector3.RIGHT else field_rect.size.x
		space = clampf((width - 2.0) / float(maxi(1, count - 1)), FURROW_TIGHT, FURROW_SPACE)
		var c2 := Vector3(field_rect.get_center().x, 0.0, field_rect.get_center().y)
		var off2 := _flat(c2 - ring_at).dot(n)
		var spread := space * float(count - 1) * 0.5
		var w2 := width * 0.5 - 1.0
		if spread <= w2:
			mid_off = clampf(mid_off, off2 - w2 + spread, off2 + w2 - spread)
		else:
			mid_off = off2
	var room := ring_r - 1.0 - space * float(count - 1) * 0.5 - 4.0
	mid_off = clampf(mid_off, -room, room)
	var lines: Array = []
	for i in count:
		var off := mid_off + (float(i) - float(count - 1) * 0.5) * space
		var d := absf(off)
		var r := ring_r - 0.3
		if d >= r - 2.0:
			continue
		var half_span := sqrt(r * r - d * d)
		var mid := _flat(ring_at) + n * off
		lines.append([mid - u * half_span, mid + u * half_span])
	furrows = lines
	rec["field_given"] = field_given
	return lines


func _pick_field(source: Array) -> Dictionary:
	var best := {}
	var best_score := INF
	var here := _flat(lead.global_position)
	for f_v: Variant in source:
		if not (f_v is Dictionary):
			continue
		var f: Dictionary = f_v
		var rv: Variant = f.get("rect")
		if not (rv is Rect2):
			continue
		var r: Rect2 = rv
		if r.size.x < 4.0 or r.size.y < 4.0:
			continue
		# Its middle well inside the seal, so its furrows lie in the seal.
		var c := Vector3(r.get_center().x, 0.0, r.get_center().y)
		if _ring_dist(c) > ring_r - 4.0:
			continue
		var score := c.distance_to(here) + (0.0 if str(f.get("kind", "")) == "ploughed" else 25.0)
		if score < best_score:
			best_score = score
			best = f
	return best


func _plough() -> void:
	var lines := lay_furrows()
	if lines.is_empty():
		_pattern_t = 0.5
		return
	var mid_i := lines.size() >> 1
	var mid_line: Array = lines[mid_i]
	var a: Vector3 = mid_line[0]
	var e: Vector3 = mid_line[1]
	# It starts from the end of the middle furrow nearer to it.
	if position.distance_to(e) < position.distance_to(a):
		var swap := a
		a = e
		e = swap
	var u := (e - a).normalized()
	_plough_u = u
	_plough_from = a + u * PLOUGH_IN
	_plough_run = maxf(1.0, a.distance_to(e) - 2.0 * PLOUGH_IN)
	_fly_to = _plough_from
	var fly_for := position.distance_to(_plough_from) / (FLY * haste())
	var warn := maxf(PLOUGH_WARN / haste(), fly_for + 0.6)
	var speed := PLOUGH_SPEED * haste()
	var plough_n := 0
	for line: Array in lines:
		var la: Vector3 = line[0]
		var le: Vector3 = line[1]
		if (le - la).dot(u) < 0.0:
			var sw := la
			la = le
			le = sw
		var span := la.distance_to(le)
		var b := _new_blow("furrow", "furrow", warn, 0.1)
		b.at = la
		b.half = FURROW_HALF
		b.speed = speed
		b.lanes.append([la, u, span])
		# Where the plough stands along this furrow when it sets off.
		b.r_from = (_plough_from - la).dot(u)
		b.burn = maxf(0.2, (span - b.r_from) / speed) + FIRE_HOLD
		b.count = plough_n
		if plough_n == mid_i:
			_mid_furrow = b
		_gap_furrow(b, span, plough_n)
		_mark_furrow(b)
		plough_n += 1
		rec["furrows"] = int(rec["furrows"]) + 1
		if field_given and _line_crosses(la, le, field_rect):
			rec["furrows_on_field"] = int(rec["furrows_on_field"]) + 1
	rec["plough"] = int(rec["plough"]) + 1
	act = "fly"
	act_left = warn


## Gaps left in a furrow where it does not burn: never in its first or last few
## metres, and staggered from its neighbour's so no way runs straight through.
func _gap_furrow(b: Blow, span: float, index: int) -> void:
	var usable := span - 8.0
	if usable < GAP_LEN * 2.0:
		return
	for k in FURROW_GAPS:
		var slot := (float(k) + 0.25 + 0.5 * float(index % 2)) / float(FURROW_GAPS)
		var mid := 4.0 + usable * clampf(slot + dice.randf_range(-0.08, 0.08), 0.05, 0.95)
		b.gaps.append(Vector2(mid - GAP_LEN * 0.5, mid + GAP_LEN * 0.5))


func _mark_furrow(b: Blow) -> void:
	var lane: Array = b.lanes[0]
	var from: Vector3 = lane[0]
	var u: Vector3 = lane[1]
	var span: float = lane[2]
	var s := 0.0
	var cuts: Array = b.gaps.duplicate()
	cuts.sort_custom(func(x: Vector2, y: Vector2) -> bool: return x.x < y.x)
	cuts.append(Vector2(span, span))
	for g: Vector2 in cuts:
		var to := clampf(g.x, 0.0, span)
		if to - s > 0.4:
			b.patches.append(light.open(Light.LANE, from + u * s, u, Vector2(to - s, FURROW_HALF), 3))
		s = maxf(s, g.y)


func _line_crosses(a: Vector3, b: Vector3, r: Rect2) -> bool:
	var steps := 40
	for k in steps + 1:
		var p := a.lerp(b, float(k) / float(steps))
		if r.has_point(Vector2(p.x, p.z)):
			return true
	return false


## The plough's head along furrow `b`, `into` seconds after it sets off.
func _furrow_head(b: Blow, into: float) -> float:
	return b.r_from + b.speed * into


func _furrow_lit(b: Blow, s: float, now: float) -> bool:
	var on_at := maxf(0.0, s - b.r_from) / maxf(b.speed, 0.1)
	return now >= on_at and now <= on_at + FIRE_HOLD


func _in_gap(b: Blow, s: float) -> bool:
	for g: Variant in b.gaps:
		var gv: Vector2 = g
		if s >= gv.x and s <= gv.y:
			return true
	return false


# ------------------------------------------------------------------ Ward II: the Lion and the Eagle
func _roar() -> void:
	act = "roar"
	var w := ROAR_WARN / haste()
	var first := _lead_angle(position)
	var count := mini(ROARS_MOST, 2 + _again("lion"))
	if count == 4:
		# Four compass points, shorter breaths. Diagonals stay open.
		for i in 4:
			var short := _cast_roar(first + i * PI * 0.5, w + i * 1.15)
			short.burn = 0.85
		rec["roars"] = int(rec["roars"]) + 1
		return
	_cast_roar(first, w)
	# The second at the Colony's middle where it lies apart; else wheeled round.
	var mid := _colony_middle(_flat(lead.global_position))
	var off := _flat(mid - position)
	var second := first + (0.95 if dice.randf() < 0.5 else -0.95)
	if off.length() > 3.0 and absf(angle_difference(first, atan2(off.z, off.x))) > ROAR_HALF * 1.4:
		second = atan2(off.z, off.x)
	var step := ROAR_BURN + ROAR_NEXT / haste()
	_cast_roar(second, w + step)
	# Raised again, a third: back at the Lead Rat, from the other side of the first.
	if count >= 3:
		_cast_roar(first - angle_difference(first, second) * 0.5, w + step * 2.0)
	rec["roars"] = int(rec["roars"]) + 1


func _cast_roar(angle: float, warn: float) -> Blow:
	var b := _new_blow("roar", "roar", warn, ROAR_BURN)
	b.at = _flat(position)
	b.angle = angle
	b.half = ROAR_HALF
	b.hole = ROAR_HOLE
	b.reach = _to_ring_edge(b.at, _dir(angle), ring_r)
	var p := light.open(Light.CONE, b.at, _dir(angle), Vector2(b.reach, ROAR_HALF), 3)
	p.hole(ROAR_HOLE)
	b.patches.append(p)
	return b


func _next_roar() -> Blow:
	var best: Blow = null
	for b in blows:
		if b.kind == "roar" and not b.done and (best == null or b.t - b.warn > best.t - best.warn):
			best = b
	return best


func _rise() -> void:
	act = "rise"
	act_left = RISE_TIME / haste()
	shake(0.35)


func _hunt() -> void:
	act = "hunt"
	var b := _new_blow("stoop", "stoop", (HUNT_TIME + LOCK_TIME + STOOP_TIME) / haste(), STOOP_BURN)
	b.at = _inside(position, 2.0)
	b.radius = STOOP_R
	b.reversed = false            # locked
	b.patches.append(light.open(Light.ROUND, b.at, Vector3.RIGHT, Vector2(STOOP_R, 0.0), 3))
	rec["stoops"] = int(rec["stoops"]) + 1


## Fly to the nearer end of the diameter through the Lead Rat before the tell.
## The whole lane is marked, with the hooves just inside the fire at either end.
func _dart() -> void:
	act = "dart"
	_dart_way = _dir(_lead_angle(ring_at))
	if (position - ring_at).dot(_dart_way) > 0.0:
		_dart_way = -_dart_way
	_fly_to = ring_at - _dart_way * (ring_r - PLOUGH_IN)


func _dart_lane(u: Vector3, back: bool) -> void:
	_dart_way = u
	var b := _new_blow("dart", "dart", RETURN_WARN if back else DART_WARN / haste(), DART_TIME)
	b.reversed = back
	b.at = ring_at - u * ring_r
	b.half = DART_HALF
	b.lanes.append([b.at, u, ring_r * 2.0])
	b.patches.append(light.open(Light.LANE, b.at, u, Vector2(ring_r * 2.0, b.half), 3))
	_dart_previous = 0.0


# ------------------------------------------------------------------ Ward III: the Man and the sword
func _man() -> void:
	act = "sweep"
	sweeps = mini(SWEEPS_MOST, 1 + _again("man"))
	_sweep(SWEEP_WARN / haste())


func _sweep(warn: float) -> Blow:
	var at := _flat(position)
	var b := _new_blow("sweep", "sweep", warn, SWEEP_TIME / haste())
	b.at = at
	b.hole = SWEEP_HOLE
	b.half = SWEEP_HALF
	b.reach = ring_r + _ring_dist(at)
	var near_edge := maxf(SWEEP_HOLE + SWEEP_GAP + 2.0, ring_r - _ring_dist(at))
	var lead_r := _flat(lead.global_position - at).length()
	var lo := SWEEP_HOLE + 1.5
	var hi := near_edge - SWEEP_GAP - 1.0
	# The band it leaves lies away from where the Lead Rat stands: it has to go there.
	# Of the two sides, the one that keeps the band furthest from it once it fits.
	var best_from := lo
	var best_off := -1.0
	for side: float in [5.5, -5.5]:
		var from := clampf(lead_r + side - SWEEP_GAP * 0.5, lo, maxf(lo, hi))
		var off := absf(from + SWEEP_GAP * 0.5 - lead_r)
		if off > best_off:
			best_off = off
			best_from = from
	b.r_from = best_from
	b.r_to = b.r_from + SWEEP_GAP
	var turn_way := 1.0 if dice.randf() < 0.5 else -1.0
	b.angle = _lead_angle(at) + PI
	b.spin = turn_way * TAU / b.burn
	var inner := light.open(Light.RING, at, Vector3.RIGHT, Vector2((b.hole + b.r_from) * 0.5, (b.r_from - b.hole) * 0.5), 3)
	inner.gaps(0, [])
	b.patches.append(inner)
	var outer := light.open(Light.RING, at, Vector3.RIGHT, Vector2((b.r_to + b.reach) * 0.5, (b.reach - b.r_to) * 0.5), 3)
	outer.gaps(0, [])
	b.patches.append(outer)
	rec["sweeps"] = int(rec["sweeps"]) + 1
	return b


func _ways(diagonal := false) -> void:
	act = "ways"
	_ways_bow = INF
	if not diagonal:
		_ways_angle = PI * 0.5 - head_yaw
	var angle := _ways_angle + (PI * 0.25 if diagonal else 0.0)
	# Keep the full interval on repeats so the first fire clears before the turn.
	var warn := WAYS_WARN if diagonal else WAYS_WARN / haste()
	for i in 4:
		var b := _new_blow("ways", "ways", warn, WAYS_BURN)
		b.at = _flat(position)
		b.count = i
		b.reversed = diagonal
		b.angle = angle + i * PI * 0.5
		b.half = WAYS_HALF
		var u := _dir(b.angle)
		var span := _to_ring_edge(b.at, u, ring_r)
		b.lanes.append([b.at, u, span])
		b.patches.append(light.open(Light.LANE, b.at, u, Vector2(span, b.half), 3))


func _name() -> void:
	act = "name"
	var b := _new_blow("mark", "mark", (MARK_FOLLOW + MARK_LOCK) / haste(), MARK_BURN)
	var here := _flat(attack_point())
	var back := _flat(position - here)
	b.at = _inside(here + (back.normalized() * 3.0 if back.length() > 0.5 else Vector3.ZERO), 1.5)
	b.radius = MARK_R
	b.reversed = false            # locked
	b.patches.append(light.open(Light.ROUND, b.at, Vector3.RIGHT, Vector2(MARK_R, 0.0), 3))
	rec["marks"] = int(rec["marks"]) + 1


## Per-frame telegraphs that move: the plough flies to its furrow; the Eagle's
## shadow and the Man's mark follow the Lead Rat, then lock.
func _steer_blows(delta: float) -> void:
	for b in blows:
		if b.live() or b.done:
			continue
		match b.kind:
			"stoop":
				var lock_at := (LOCK_TIME + STOOP_TIME) / haste()
				if b.until() > lock_at:
					var to := _flat(attack_point())
					b.at = _inside(b.at.move_toward(to, SHADOW_CHASE * float(lead.max_speed) * delta), 1.5)
				elif not b.reversed:
					b.reversed = true
					shake(0.2)
				if b.until() <= STOOP_TIME / haste() and act != "stoop":
					act = "stoop"
					_stoop_from = position
					_stoop_lift = lift
				if act == "stoop":
					var f := 1.0 - b.until() / maxf(0.01, STOOP_TIME / haste())
					position = _stoop_from.lerp(b.at, clampf(f, 0.0, 1.0))
					lift = lerpf(_stoop_lift, 0.0, clampf(f, 0.0, 1.0))
				for p: Light.Patch in b.patches:
					p.put(b.at, Vector3.RIGHT, Vector2(STOOP_R, 0.0))
			"mark":
				if b.until() > MARK_LOCK / haste():
					var to := _flat(attack_point())
					var chase := MARK_CHASE + MARK_CHASE_MORE * float(_again("man"))
					b.at = _inside(b.at.move_toward(to, chase * float(lead.max_speed) * delta), 1.5)
				elif not b.reversed:
					b.reversed = true
					(rec["mark_late"] as Array).append([snappedf(b.at.distance_to(_flat(lead.global_position)), 0.1)])
				for p: Light.Patch in b.patches:
					p.put(b.at, Vector3.RIGHT, Vector2(MARK_R, 0.0))


# ------------------------------------------------------------------ faces set down, put out
func _lower(kind: String) -> void:
	if over or state != FIGHT or put_out.has(kind):
		return
	state = LOWERED
	lowered = kind
	act = ""
	left = float(LOWER_TIME[clampi(ward, 1, 3) - 1])
	_fly_to = Vector3.INF
	var s: Soul = faces[kind]
	_set_face_open(s, true)
	var by: Dictionary = rec["lowered"]
	by[kind] = int(by.get(kind, 0)) + 1
	shake(0.4)
	InkEffects.play(get_tree(), &"stomp", position)


func _raise() -> void:
	if lowered != "":
		var s: Soul = faces[lowered]
		rec["bite_secs"] = snappedf(float(rec["bite_secs"]) + float(LOWER_TIME[clampi(ward, 1, 3) - 1]), 0.1)
		_set_face_open(s, false)
	lowered = ""
	state = FIGHT
	act = ""
	_pattern_t = PATTERN_GAP / haste()
	# It lifts its face and throws off what was at it.
	colony.knockback_rats_in_circle(position, 4.2, RAISE_FLING, false, 0.0)
	shake(0.35)


func _set_face_open(s: Soul, open_now: bool) -> void:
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


## The swarm has bitten out its eyes: it hangs dark and never turns again.
func _on_face_out(kind: String) -> void:
	if put_out.has(kind) or over:
		return
	var s: Soul = faces[kind]
	out_yaw[kind] = face_yaw(kind)
	put_out.append(kind)
	_set_face_open(s, false)
	_out_t = 0.0
	_out_kind = kind
	(rec["faces_out"] as Array).append([kind, snappedf(_now(), 0.1)])
	var at := s.global_position
	InkEffects.play(get_tree(), &"rat_splat", at + Vector3.UP * 0.6, Vector3.ZERO, 1.8)
	InkEffects.mark(get_tree(), &"blood", at, dice.randf() * TAU, 1.8, 16.0)
	GameFeel.hitstop(get_tree(), 0.10, 0.1, 2)
	shake(0.6)
	if lowered == kind:
		rec["bite_secs"] = snappedf(float(rec["bite_secs"]) + float(LOWER_TIME[clampi(ward, 1, 3) - 1]) - maxf(0.0, left), 0.1)
		lowered = ""
	var left_now := _ward_left()
	var meter := heart.infection
	if ward == 3:
		if left_now.is_empty():
			_last_kneel()
		return
	meter.apply_direct(float(FACE_SHARE[clampi(ward, 1, 2) - 1]))
	if over or state == LULL or state == EXHAUSTED:
		return
	if left_now.is_empty():
		_enter_exhausted()
		return
	state = FIGHT
	act = ""
	_pattern_t = PATTERN_GAP / haste()


## A face put out never turns again: the most any has turned since, kept.
func _watch_out_faces() -> void:
	for kind: String in put_out:
		var y := face_yaw(kind)
		if not _out_seen.has(kind):
			_out_seen[kind] = y
		rec["out_turned"] = maxf(float(rec["out_turned"]), snappedf(absf(angle_difference(float(_out_seen[kind]), y)), 0.0001))


## The way a face looks, as drawn (radians, as stand() turns a figure).
func face_yaw(kind: String) -> float:
	var pose := _pose()
	var xf := _face_xf(kind, pose, _body_xf())
	var z := xf.basis.z
	return atan2(z.x, z.z)


func _place_faces() -> void:
	if lowered == "":
		return
	var s: Soul = faces[lowered]
	var xf := _face_xf(lowered, _pose(), _body_xf())
	var look := _flat(xf.basis.z)
	var at := _flat(xf.origin) + (look.normalized() * 0.5 if look.length() > 0.01 else Vector3.ZERO)
	var free: Vector2 = colony.nav.resolve_xy(Vector2(at.x, at.z))
	s.global_position = Vector3(free.x, 0.0, free.y)
	s.post = xf.origin


# ------------------------------------------------------------------ exhausted, the lull, the end
func _enter_exhausted() -> void:
	if state == EXHAUSTED or state == LULL or over:
		return
	hush()
	state = EXHAUSTED
	act = ""
	lowered = ""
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
	# Still open to be bitten if the swarm hung back: the sword stabs round its
	# knees, slower, so whoever bites it pays and the way in stays open.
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
	lowered = ""
	_start_lull()


## As sealed_fight.gd's, without its pulse of light: the ring's own fire runs out
## from the Cherub to the seal, and the pilgrims come.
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
	_from_road = false
	_send_pilgrims()
	rec["lull"] = {
		"from": snappedf(_now(), 0.1),
		"to": -1.0,
		"sent": lull_heads,
		"eaten": 0,
		"colony": colony_size(),
		"road": _from_road,
		"road_way": snappedf(_road_angle, 0.01),
	}
	(rec["lulls"] as Array).append(rec["lull"])


## The pilgrims come from the road: both bands set off from its side of the ring.
func _pilgrim_ways(here: Vector3) -> Array:
	var road := PackedVector3Array()
	if game != null and game.has_method("road_points"):
		var raw: Variant = game.call("road_points")
		if raw is PackedVector3Array:
			road = raw
	if road.is_empty():
		return super._pilgrim_ways(here)
	var best := Vector3.INF
	var best_d := INF
	for p: Vector3 in road:
		var d := _flat(p).distance_to(_flat(ring_at))
		if d < best_d:
			best_d = d
			best = _flat(p)
	var off := best - _flat(here)
	var a := atan2(off.z, off.x) if off.length() > 0.5 else _lead_angle(ring_at) + PI
	var ways: Array = []
	for side: float in [-1.0, 1.0]:
		var pick := a + side * 0.5
		for k in 6:
			var tryit := a + side * (0.5 + 0.18 * float(k))
			var start := here + _dir(tryit) * _to_ring_edge(here, _dir(tryit), ring_r + 2.5)
			if not colony.nav.is_blocked_xy(start.x, start.z):
				pick = tryit
				break
		ways.append(_dir(pick))
	_from_road = true
	_road_angle = a
	return ways


func _last_kneel() -> void:
	hush()
	var meter := heart.infection
	meter.apply_direct(maxf(0.5, 100.0 - meter.value))


# ------------------------------------------------------------------ blows: hits, fire & hooks
func _wound_share(b: Blow) -> float:
	return float(WOUND.get(b.name, 0.42))


func _ceiling_share(b: Blow) -> float:
	return float(CEILING.get(b.name, 0.07))


func _burn(b: Blow, inside: Callable, rest := LEAD_HIT_REST) -> int:
	var hits_before := int(rec["lead_hits"])
	var got := 0
	if FIRE.has(b.kind):
		_strike_lead(b, inside, ROAR_WOUND_EVERY if b.kind == "ways" else rest)
	else:
		got = super._burn(b, inside, rest)
	if int(rec["lead_hits"]) > hits_before:
		var by: Dictionary = rec["lead_by"]
		by[b.name] = int(by.get(b.name, 0)) + 1
	return got


## The Lead Rat in its fire: the Colony shields it (church/shield.gd).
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


## The ring itself burns what is driven onto it, while the seal holds and no lull is on.
func _ring_burns(p: Vector3) -> bool:
	return sealed and ring_falls < 0.0 and state != LULL and _ring_dist(p) >= ring_r - RING_BAND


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
		var every := FIRE_WOUND_EVERY if in_fire != null and in_fire.kind not in ["roar", "ways"] else (ROAR_WOUND_EVERY if in_fire != null else RING_WOUND_EVERY)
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


func _hits(b: Blow, p: Vector3, ahead := 0.0) -> bool:
	# Nothing it does reaches past its seal.
	if sealed and _ring_dist(p) > ring_r + 0.8:
		return false
	match b.kind:
		"dart", "ways":
			if not b.live() and ahead < b.until():
				return false
			var u: Vector3 = b.lanes[0][1]
			var q := _flat(p - b.at)
			var s := q.dot(u)
			var span: float = b.lanes[0][2]
			if s < 0.0 or s > span or absf(q.x * u.z - q.z * u.x) > b.half:
				return false
			if b.kind == "ways":
				return true
			# Test all the ground covered since the previous tick, even at low FPS.
			return s >= _dart_previous and s <= span * (b.t - b.warn + ahead) / b.burn
		"furrow":
			var lane: Array = b.lanes[0]
			var from: Vector3 = lane[0]
			var u: Vector3 = lane[1]
			var span: float = lane[2]
			var q := _flat(p - from)
			var s := q.dot(u)
			if s < -0.3 or s > span + 0.3 or absf(q.x * u.z - q.z * u.x) > b.half:
				return false
			if _in_gap(b, s):
				return false
			var on_at := maxf(0.0, s - b.r_from) / maxf(b.speed, 0.1)
			var now := b.t - b.warn
			if ahead <= 0.0:
				return now >= on_at and now <= on_at + FIRE_HOLD
			return now + ahead >= on_at and now <= on_at + FIRE_HOLD
		"roar":
			if ahead <= 0.0 and not b.live():
				return false
			if not b.live() and ahead < b.until():
				return false
			var off := _flat(p - b.at)
			var r := off.length()
			if r < b.hole * 0.5:
				return false
			return absf(angle_difference(b.angle, atan2(off.z, off.x))) <= b.half
		"stoop", "mark", "stoop_fire":
			if not b.live() and ahead < b.until():
				return false
			if ahead <= 0.0 and not b.live():
				return false
			return _flat(p).distance_to(_flat(b.at)) < b.radius
		"spent":
			if not b.live() and ahead < b.until():
				return false
			if ahead <= 0.0 and not b.live():
				return false
			var d := _flat(p).distance_to(_flat(b.at))
			return d >= b.hole and d <= b.radius
		"sweep":
			return _sweep_hits(b, p, ahead)
	return false


## The sword turns once round, out to the seal, sparing the band it leaves (r_from
## to r_to) and the ground at its feet.
func _sweep_hits(b: Blow, p: Vector3, ahead: float) -> bool:
	var off := _flat(p - b.at)
	var r := off.length()
	if r < b.hole or (r >= b.r_from and r <= b.r_to):
		return false
	if not b.live():
		return ahead > 0.0 and ahead >= b.until()
	var into := b.t - b.warn
	var way := signf(b.spin) if b.spin != 0.0 else 1.0
	var swept := absf(b.spin) * into
	var blade := b.angle + b.spin * into
	var a := atan2(off.z, off.x)
	var w := b.half / maxf(r, 1.0)
	var behind := wrapf((blade - a) * way, 0.0, TAU)
	if behind <= w + absf(b.spin) * 0.12 and behind <= swept + w:
		return true
	var before := wrapf((a - blade) * way, 0.0, TAU)
	if before <= w:
		return true
	if ahead > 0.0 and before / maxf(absf(b.spin), 0.01) <= ahead and swept + before <= TAU + w:
		return true
	return false


func _on_blow_strike(b: Blow) -> void:
	# Its patterns are its own fire and blade, drawn (_draw_kit); their marks stay
	# in the enemy's ink while they burn, never Church light.
	for p: Light.Patch in b.patches:
		p.warn(1.0)
	match b.kind:
		"furrow":
			if b == _mid_furrow and act == "fly":
				act = "plough"
				_fly_to = Vector3.INF
				position = _plough_from
				impact(position, 0.3)
		"dart":
			_lane_impact(b, 0.6)
		"ways":
			if b.count == 0:
				_lane_impact(b, 0.5, true)
				# Tell the diagonals as the first breath strikes.
				if not b.reversed:
					_ways(true)
		"roar":
			# The Lead Rat in its way is driven back once; the swarm all the while.
			if _hits(b, lead.global_position, 0.0) and not lead.is_dead:
				lead.knockback(b.at, 1.8)
			var n := 0
			if colony.sim != null:
				for rp: Vector3 in colony.sim.rat_positions(false):
					if _hits(b, rp, 0.0):
						n += 1
			rec["roar_pushed"] = int(rec["roar_pushed"]) + n
			impact(b.at, 0.5)
		"stoop":
			var missed := position.distance_to(_flat(b.at))
			rec["stoop_miss"] = snappedf(maxf(float(rec["stoop_miss"]), missed), 0.01)
			position = _flat(b.at)
			lift = 0.0
			colony.knockback_rats_in_circle(b.at, STOOP_R + 0.6, 5.5, false, 0.0)
			var fire := _new_blow("stoop_fire", "stoop_fire", 0.05, STOOP_FIRE)
			fire.at = _flat(b.at)
			fire.radius = STOOP_R * 0.75
			var mark := light.open(Light.ROUND, fire.at, Vector3.RIGHT, Vector2(fire.radius, 0.0), 3)
			mark.warn(1.0)
			fire.patches.append(mark)
			for k in 12:
				church.bits.toss("cherub_flame%d" % (k % 3), b.at + Vector3(0.0, 0.4, 0.0), _dir(TAU * float(k) / 12.0) * dice.randf_range(4.0, 8.0) + Vector3.UP * 4.0, 0.6, 0.85, 0.0)
			InkEffects.mark(get_tree(), &"crack", b.at, dice.randf() * TAU, 3.0, 12.0)
			impact(b.at, 0.7)
		"sweep":
			# The band it spares, and where the Lead Rat stood as it began.
			(rec["sweep_gap"] as Array).append([snappedf(b.r_from, 0.1), snappedf(b.r_to, 0.1), snappedf(_flat(lead.global_position - b.at).length(), 0.1)])
			impact(b.at, 0.45)
		"mark":
			_struck_at = _flat(b.at)
			_struck_t = MARK_STUCK + MARK_BURN
			colony.knockback_rats_in_circle(b.at, MARK_R + 0.5, 4.5, false, 0.0)
			for k in 8:
				church.bits.toss("cherub_flame%d" % (k % 3), b.at + Vector3(0.0, 0.4, 0.0), _dir(TAU * float(k) / 8.0) * 5.0 + Vector3.UP * 5.0, 0.55, 0.8, 0.0)
			InkEffects.mark(get_tree(), &"crack", b.at, dice.randf() * TAU, 2.4, 12.0)
			impact(b.at, 0.6)
		"spent":
			colony.knockback_rats_in_circle(b.at, SPENT_R, 3.5, false, 0.0)
			impact(b.at, 0.4)


func _on_blow_live(b: Blow, delta: float, into: float) -> void:
	match b.kind:
		"dart":
			var span := ring_r * 2.0
			_dart_previous = span * maxf(0.0, into - delta) / b.burn
			position = b.at + _dart_way * clampf(span * into / b.burn, PLOUGH_IN, span - PLOUGH_IN)
		"furrow":
			var lane: Array = b.lanes[0]
			var from: Vector3 = lane[0]
			var u: Vector3 = lane[1]
			var span: float = lane[2]
			# What has burned out loses its mark; what burns or is still to burn keeps it.
			var tail := b.r_from + b.speed * (into - FIRE_HOLD) if into > FIRE_HOLD else -1.0
			_trim_furrow(b, from, u, span, tail)
			if b == _mid_furrow and act == "plough":
				var run := minf(b.speed * into, _plough_run)
				position = _plough_from + _plough_u * run
				_strides += b.speed * delta
				if run >= _plough_run:
					act = ""
					_lower("ox")
		"roar":
			_push_roar(b, delta)
			_toss_t -= delta
			if _toss_t <= 0.0 and DisplayServer.get_name() != "headless":
				_toss_t = 0.07
				var a := b.angle + dice.randf_range(-b.half, b.half) * 0.8
				church.bits.toss("cherub_flame%d" % dice.randi_range(0, 2), b.at + _dir(a) * 1.6 + Vector3(0.0, 1.8, 0.0), _dir(a) * dice.randf_range(11.0, 16.0) + Vector3.UP * 0.8, 0.75, 1.0, 0.0, 6.0)


## Only what of a furrow still burns, or is still to burn, keeps its mark: each
## stretch between its gaps from where the fire has gone out (`tail`) on.
func _trim_furrow(b: Blow, from: Vector3, u: Vector3, span: float, tail: float) -> void:
	var cuts: Array = b.gaps.duplicate()
	cuts.sort_custom(func(x: Vector2, y: Vector2) -> bool: return x.x < y.x)
	cuts.append(Vector2(span, span))
	var s := 0.0
	var k := 0
	for g: Vector2 in cuts:
		var to := clampf(g.x, 0.0, span)
		if to - s > 0.4:
			if k < b.patches.size():
				var lo := maxf(s, tail)
				if lo >= to - 0.05:
					b.patches[k].put(from + u * (to - 0.05), u, Vector2(0.05, 0.05))
				else:
					b.patches[k].put(from + u * lo, u, Vector2(to - lo, FURROW_HALF))
			k += 1
		s = maxf(s, g.y)


func _push_roar(b: Blow, delta: float) -> void:
	if colony.sim == null:
		return
	var sim: ColonySim = colony.sim
	var nav: NavField = colony.nav
	for rid: int in sim.rat_ids():
		if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
			continue
		var rp := sim.rat_position(rid)
		if not _hits(b, rp, 0.0):
			continue
		var out := _flat(rp - b.at)
		if out.length() < 0.05:
			out = _dir(b.angle)
		var to := rp + out.normalized() * ROAR_PUSH * delta
		# Driven back to the seal's edge, not into its fire.
		var off := _flat(to - ring_at)
		var edge := ring_r - RING_BAND - 0.5
		if off.length() > edge:
			to = Vector3(ring_at.x, rp.y, ring_at.z) + off.normalized() * edge
		if nav != null:
			var safe: Vector2 = nav.resolve_xy(Vector2(to.x, to.z))
			to = Vector3(safe.x, rp.y, safe.y)
		sim.set_rat_position(rid, to)


func _on_blow_end(b: Blow) -> void:
	match b.kind:
		"roar":
			_breath_at = clock
			if state == FIGHT and act == "roar" and not _has_blow_besides("roar", b):
				_lower("lion")
		"stoop":
			if state == FIGHT:
				stoops -= 1
				if stoops > 0:
					# Up again at once from where it struck, for the second.
					act = "rise"
					act_left = RISE_TIME * RERISE / haste()
				elif _again("eagle") > 0:
					_dart()
				else:
					_lower("eagle")
		"dart":
			if state == FIGHT and act == "dart":
				if b.reversed:
					_dart_landed = clock
					_lower("eagle")
				else:
					_dart_lane(-_dart_way, true)
		"ways":
			if b.count == 0 and state == FIGHT and act == "ways":
				if b.reversed:
					_ways_bow = clock
				else:
					_ways_angle += PI * 0.25
		"sweep":
			sweeps -= 1
			if state == FIGHT and act == "sweep":
				if sweeps > 0:
					_sweep(SWEEP_WARN * 0.7 / haste())
				elif _again("man") > 0:
					_ways()
				else:
					_name()
		"mark":
			if state == FIGHT:
				_lower("man")


func _has_blow_besides(kind: String, not_this: Blow) -> bool:
	for b in blows:
		if b != not_this and b.kind == kind and not b.done:
			return true
	return false


func _blow_sear_gap(b: Blow) -> float:
	return 0.0 if b.kind == "dart" else (0.05 if b.kind == "sweep" else 0.10)


func _on_hush() -> void:
	_fire_dwell.clear()
	act = ""
	_fly_to = Vector3.INF
	_struck_t = 0.0
	sweeps = 0


# ------------------------------------------------------------------ losses & its fall
func lost(s: Soul) -> void:
	if s == heart:
		_on_fell()


func _on_fell() -> void:
	souls.erase(heart)
	hush()
	state = DIE
	left = DYING
	lowered = ""
	_die_from = position
	for kind: String in Meshes.FACES:
		if not put_out.has(kind):
			out_yaw[kind] = face_yaw(kind)
			put_out.append(kind)
		_set_face_open(faces[kind], false)
	fall()
	_drop_ring()
	_record_fall()
	GameFeel.hitstop(get_tree(), 0.18, 0.08, 2)
	shake(0.85)


## Its last face put out, it rears, sinks, goes over and lies with its wings out;
## the ring goes out with it.
func _come_down(delta: float) -> void:
	_fell += delta
	lift = maxf(0.0, lift - 9.0 * delta)
	if heart != null and is_instance_valid(heart):
		heart.global_position = position
	if not _burnt and _fell > 1.6:
		_burnt = true
		colony.knockback_rats_in_circle(position, 5.0, 6.0, false, 0.0)
		for k in 24:
			var a := TAU * float(k) / 24.0
			church.bits.toss("cherub_flame%d" % (k % 3), position + Vector3(0.0, 1.0, 0.0), _dir(a) * dice.randf_range(4.0, 10.0) + Vector3.UP * dice.randf_range(3.0, 7.0), dice.randf_range(0.6, 1.1), 0.9, 0.0)
		for k in 18:
			var a := TAU * float(k) / 18.0 + dice.randf() * 0.2
			church.bits.toss("shard", position + Vector3(0.0, 0.8, 0.0), _dir(a) * dice.randf_range(2.0, 7.0) + Vector3.UP * dice.randf_range(3.0, 8.0), dice.randf_range(0.7, 1.3), dice.randf_range(0.5, 1.2), dice.randf_range(-12.0, 12.0))
		crowd.rout(16.0)
		InkEffects.mark(get_tree(), &"crack", position, 0.7, 5.0, 20.0)
		GameFeel.hitstop(get_tree(), 0.10, 0.1, 2)
		shake(0.7)
	if _fell > DYING and not done:
		done = true
		church.won("cherub_end")


func _flames(delta: float) -> void:
	_flame_t -= delta
	if _flame_t > 0.0 or DisplayServer.get_name() == "headless":
		return
	_flame_t = 0.12
	for b in blows:
		if not b.live() or b.done:
			continue
		match b.kind:
			"furrow":
				var lane: Array = b.lanes[0]
				var from: Vector3 = lane[0]
				var u: Vector3 = lane[1]
				var span: float = lane[2]
				var head := clampf(_furrow_head(b, b.t - b.warn), 0.0, span)
				if head < span and not _in_gap(b, head):
					InkEffects.play(get_tree(), &"flame", from + u * head + Vector3.UP * 0.4, u, 1.1)
			"stoop_fire":
				InkEffects.play(get_tree(), &"flame", b.at + _dir(dice.randf() * TAU) * dice.randf_range(0.0, b.radius) + Vector3.UP * 0.4, Vector3.UP, 1.0)


# ------------------------------------------------------------------ dev bot hooks
## Its fire keeps to its furrows and its sweep leaves its band, so a blow elsewhere
## in the seal is no reason to stand still: when nothing reaches the way to the
## goal, the bot walks there; otherwise it dodges as the base bot does.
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
			var s: Soul = faces.get(lowered)
			if s != null and is_instance_valid(s):
				return _flat(s.global_position)
			return _flat(position)
	for b in blows:
		match b.kind:
			"furrow":
				if b == _mid_furrow:
					# Wait between the furrows, near where it will stop and set its face down.
					var stop := _plough_from + _plough_u * _plough_run
					var n := Vector3(-_plough_u.z, 0.0, _plough_u.x)
					var side := 1.0 if _flat(here - stop).dot(n) >= 0.0 else -1.0
					return _inside(stop - _plough_u * 4.5 + n * side * FURROW_SPACE * 0.5, 2.4)
			"sweep":
				var a := _lead_angle(b.at)
				return _inside(b.at + _dir(a) * (b.r_from + b.r_to) * 0.5, 1.5)
			"roar":
				var to := _flat(here - b.at)
				var a := atan2(to.z, to.x)
				var side := signf(angle_difference(b.angle, a))
				if side == 0.0:
					side = 1.0
				return _inside(b.at + _dir(b.angle + side * (b.half + 0.7)) * clampf(to.length(), 5.0, 8.0), 2.4)
	return _hold_spot(here)


## Near the Cherub on the Lead Rat's side, ready for the face it sets down.
func _hold_spot(here: Vector3) -> Vector3:
	var off := _flat(here - position)
	var dir := off.normalized() if off.length() > 0.5 else _dir(_lead_angle(ring_at))
	return _inside(_flat(position) + dir * 6.5, 2.4)


func _extra_candidates(out: Array[Vector3], here: Vector3, _goal: Vector3) -> void:
	for b in blows:
		match b.kind:
			"furrow":
				var lane: Array = b.lanes[0]
				var from: Vector3 = lane[0]
				var u: Vector3 = lane[1]
				var n := Vector3(-u.z, 0.0, u.x)
				for g: Variant in b.gaps:
					var gv: Vector2 = g
					out.append(from + u * ((gv.x + gv.y) * 0.5))
				var s := clampf(_flat(here - from).dot(u), 0.0, float(lane[2]))
				for side: float in [-1.0, 1.0]:
					out.append(from + u * s + n * side * FURROW_SPACE * 0.5)
			"sweep":
				var a := _lead_angle(b.at)
				for k in 7:
					out.append(b.at + _dir(a + (float(k) - 3.0) * 0.3) * (b.r_from + b.r_to) * 0.5)
			"roar":
				var r := clampf(_flat(here - b.at).length(), 4.0, 9.0)
				for side: float in [-1.0, 1.0]:
					out.append(b.at + _dir(b.angle + side * (b.half + 0.6)) * r)
					out.append(b.at + _dir(b.angle + side * (b.half + 1.1)) * r)
			"stoop", "mark", "stoop_fire":
				for k in 8:
					out.append(b.at + _dir(TAU * float(k) / 8.0) * (b.radius + 2.2))


# ------------------------------------------------------------------ films (--church-film)
func film_key() -> Array:
	match state:
		ENTER:
			return ["enter", 0.9]
		LOWERED:
			return ["w%d-%s-low" % [ward, lowered], 0.9]
		EXHAUSTED:
			return ["w%d-exhausted" % ward, 0.9]
		LULL:
			return ["lull%d" % ward, 3.5]
		DIE:
			return ["fall", 1.0]
	if _out_t < 1.2 and _out_kind != "":
		return ["w%d-%s-out" % [ward, _out_kind], 0.5]
	match act:
		"fly":
			return ["w1-plough-warn", 0.9]
		"plough":
			return ["w1-plough", 0.8]
		"rise":
			return ["w2-eagle-rise", 0.6]
		"hunt":
			return ["w2-eagle-shadow", 1.5]
		"stoop":
			return ["w2-eagle-stoop", 0.15]
	for b in blows:
		match b.kind:
			"roar":
				return ["w2-roar" if b.live() else "w2-roar-warn", 0.5 if b.live() else 1.0]
			"sweep":
				return ["w3-sweep" if b.live() else "w3-sweep-warn", 0.6 if b.live() else 1.2]
			"mark":
				return ["w3-mark-strike" if b.live() else ("w3-mark-locked" if b.reversed else "w3-mark"), 0.05 if b.live() else (0.3 if b.reversed else 1.6)]
			"stoop_fire":
				return ["w2-stoop-fire", 0.4]
	return ["w%d-idle" % ward, 1.2]


# ------------------------------------------------------------------ drawn
func _body_xf() -> Transform3D:
	return stand(position + Vector3.UP * lift, heart.yaw if heart != null and is_instance_valid(heart) else 0.0, BIG)


## Where a face is drawn. A face put out hangs from the neck the way it hung when
## it went dark, whatever the neck does after. `drawn_yaw`: the way the body is drawn
## facing, if not its heading (the sweep turns it with its blade).
func _face_xf(kind: String, pose: String, body: Transform3D, drawn_yaw := INF) -> Transform3D:
	var cluster := body * Meshes.anchor(pose)
	if put_out.has(kind) and out_yaw.has(kind):
		var hang := Transform3D(Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.UP, float(out_yaw[kind])) * Basis.from_scale(Vector3.ONE * BIG), cluster.origin)
		return Meshes.face_at(hang, 0.0, Meshes.TILT, OUT_DROOP)
	var body_yaw := heart.yaw if heart != null and is_instance_valid(heart) else 0.0
	if drawn_yaw != INF:
		body_yaw = drawn_yaw
	var turn := wrapf(head_yaw + float(Meshes.TURN[kind]) - body_yaw, -PI, PI)
	return Meshes.face_at(cluster, turn, Meshes.TILT, 0.0)


## Where a face is printed: where it hangs, or on the stones when the neck is bowed to
## them (cherub_meshes.on_stones). Its Soul stays where it hangs.
func _printed_xf(kind: String, pose: String, body: Transform3D, drawn_yaw := INF) -> Transform3D:
	var xf := _face_xf(kind, pose, body, drawn_yaw)
	if Meshes.ON_STONES.has(pose):
		xf = Meshes.on_stones(kind, xf, state == LOWERED and kind == lowered, Meshes.FACES.find(kind))
	return xf


func _face_state(kind: String) -> String:
	if put_out.has(kind):
		return "out"
	if state == LOWERED and lowered == kind or state == EXHAUSTED:
		return "low"
	if kind == "lion" and act == "roar":
		# Its mouth opens as the breath comes, not before.
		for b in blows:
			if b.kind == "roar" and b.live():
				return "roar"
	if act == "ways" and state == FIGHT:
		# The Four Ways: every face breathes down its way as the four lanes burn.
		for b in blows:
			if b.kind == "ways" and b.live():
				return "roar"
	return "up"


func _pose() -> String:
	match state:
		ENTER:
			return "rise%d" % frame(clock, 6.0, 2) if lift > 0.5 else "stand0"
		LOWERED:
			return "bow"
		EXHAUSTED:
			return "spent%d" % frame(clock, 2.0, 2)
		DIE:
			return "fall%d" % clampi(int(_fell / 0.55), 0, 3)
		LULL:
			return "stand%d" % frame(clock, 2.0, 2)
	match act:
		"fly":
			return "rise%d" % frame(clock, 8.0, 2)
		"plough":
			return "plough%d" % frame(_strides, 0.45, 2)
		"rise", "hunt":
			return "rise%d" % frame(clock, 6.0 if act == "rise" else 4.0, 2)
		"stoop":
			return "stoop"
		"roar":
			for b in blows:
				if b.kind == "roar" and (b.live() or b.until() < 0.35):
					return "roar"
			return "stand1"
		"name":
			return "name"
	if position.distance_to(_home()) > 0.4 and ward > 1:
		return "stand%d" % frame(_strides, 0.6, 2)
	return "stand%d" % frame(clock, 2.0, 2)


## What is drawn (cherub_meshes.gd drawing): [drawing, squash, the way it is drawn
## facing]. Only the drawing: `_pose()` still says where its faces are bitten.
func _drawing() -> Array:
	var got := _drawn_action()
	var d: Array = Meshes.drawing(String(got[0]), float(got[1]), float(got[2]), clock, _strides)
	var yaw := heart.yaw if heart != null and is_instance_valid(heart) else 0.0
	if got.size() > 3:
		yaw = float(got[3])
	return [d[0], d[1], yaw]


## The action drawn, how much of it has gone and how long since it began: each blow
## from its warning, its strike from the moment it lands.
func _drawn_action() -> Array:
	if state != FIGHT or act != "fly":
		_yoke_at = -1.0
	match state:
		ENTER:
			if lift > 0.5:
				return ["enter", 0.0, 0.0]
			if _touch_at < 0.0:
				_touch_at = clock
			return ["land", 0.0, clock - _touch_at] if clock - _touch_at < 0.6 else ["stand", 0.0, 0.0]
		LOWERED:
			var low := float(LOWER_TIME[clampi(ward, 1, 3) - 1]) - left
			if lowered == "eagle" and (low < 0.45 or clock - _dart_landed < DART_RECOVERY):
				# Still down where it struck, past it, before it bows.
				return ["land", 0.0, STOOP_BURN + low]
			return ["lowered", 0.0, low]
		EXHAUSTED:
			return ["spent", 0.0, 0.0]
		DIE:
			return ["fall", 0.0, _fell]
		LULL:
			return ["stand", 0.0, 0.0]
	match act:
		"fly":
			if _fly_to.is_finite() and position.distance_to(_fly_to) > 0.3:
				return ["fly", 0.0, 0.0]
			if _yoke_at < 0.0:
				_yoke_at = clock
			return ["yoke", 0.0, clock - _yoke_at]
		"plough":
			if _mid_furrow != null:
				return ["plough", 0.0, _mid_furrow.t - _mid_furrow.warn]
			return ["plough", 0.0, 1.0]
		"dart":
			if _fly_to.is_finite():
				return ["fly", 0.0, 0.0]
			for b in blows:
				if b.kind != "dart" or b.done:
					continue
				if b.live():
					return ["dart", 0.0, b.t - b.warn, _yaw_of(_dart_way)]
				if b.reversed and b.t < 0.2:
					return ["skid", 0.0, b.t, _yaw_of(-_dart_way)]
				return ["dart_warn", b.t / b.warn, b.t - 0.2 if b.reversed else b.t]
		"ways":
			for b in blows:
				if b.kind == "ways" and not b.done:
					if b.live():
						return ["ways", 0.0, b.t - b.warn, _ways_drawn_yaw(b.angle)]
					var since := maxf(0.0, b.t - WAYS_BURN) if b.reversed else b.t
					return ["ways_warn", since / (since + b.until()), since, _ways_drawn_yaw(b.angle)]
			return ["lowered", 0.0, clock - _ways_bow]
		"roar":
			var live: Blow = null
			var next: Blow = null
			for b in blows:
				if b.kind != "roar" or b.done:
					continue
				if b.live():
					if live == null or b.t - b.warn < live.t - live.warn:
						live = b
				elif next == null or b.until() < next.until():
					next = b
			if live != null:
				return ["roar", 0.0, live.t - live.warn]
			if next != null:
				# A breath drawn again between two roars.
				if _breath_at >= 0.0 and clock - _breath_at < next.t:
					var gap := clock - _breath_at
					return ["roar_warn", gap / maxf(0.01, gap + next.until()), gap]
				return ["roar_warn", next.t / maxf(0.01, next.warn), next.t]
			return ["roar_gap", 0.0, 0.0]
		"rise":
			return ["rise", 0.0, 0.0]
		"hunt", "stoop":
			for b in blows:
				if b.kind != "stoop" or b.done:
					continue
				if b.live():
					return ["land", 0.0, b.t - b.warn]
				var lock_at := (LOCK_TIME + STOOP_TIME) / haste()
				var dive := STOOP_TIME / haste()
				if act == "stoop" or b.until() <= dive:
					return ["stoop", 0.0, dive - b.until()]
				if b.until() <= lock_at:
					return ["tuck", 0.0, lock_at - b.until()]
			return ["hunt", 0.0, 0.0]
		"sweep":
			for b in blows:
				if b.kind != "sweep" or b.done:
					continue
				if b.live():
					var into := b.t - b.warn
					# Its right arm out along the blade, the whole of it turning with it.
					return ["sweep", 0.0, into, PI - (b.angle + b.spin * into)]
				return ["wind", b.t / maxf(0.01, b.warn), b.t]
			return ["wind", 1.0, 1.0]
		"name":
			for b in blows:
				if b.kind != "mark" or b.done:
					continue
				if b.live():
					return ["name", 0.0, b.t - b.warn]
				var lock := MARK_LOCK / haste()
				if b.until() <= lock:
					return ["throw", 0.0, lock - b.until()]
				return ["aim", b.t / maxf(0.01, b.warn - lock), b.t]
			return ["name", 0.0, 1.0]
	if position.distance_to(_home()) > 0.4 and ward > 1:
		return ["walk", 0.0, 0.0]
	return ["stand", 0.0, 0.0]


## The Four Ways are the same whichever of its lanes it faces: it is drawn facing the
## one nearest the page, so that its four wings are seen flung out to the quarters and
## never edge on. Its faces still look down their own ways (_face_xf).
func _ways_drawn_yaw(a: float) -> float:
	var yaw := _yaw_of_angle(a)
	return yaw - roundf(yaw / (PI * 0.5)) * PI * 0.5


func _draw_ring_kit() -> void:
	if ring_kit.is_empty():
		return
	var low := 0.55 if state == LULL else 1.0
	for k in ring_kit.size():
		var row: Array = ring_kit[k]
		var at: Vector3 = row[0]
		var lands: float = float(row[2])
		if ring_falls < 0.0 and clock < lands - 0.15:
			continue
		var size := RING_FLAME * low
		if ring_falls >= 0.0:
			if ring_falls > RING_DROP_TIME:
				continue
			size *= 1.0 - clampf(ring_falls / RING_DROP_TIME, 0.0, 1.0)
		var grow := clampf((clock - lands + 0.15) / 0.3, 0.15, 1.0) if ring_falls < 0.0 else 1.0
		var f := (frame(clock, 8.0, 3) + k) % 3
		var tilt := (float(k % 5) - 2.0) * 0.12
		cast.place("cherub_flame%d" % f, Transform3D(Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.UP, tilt) * Basis.from_scale(Vector3(size, size * grow, size)), at))


func _draw_boss() -> void:
	_draw_kit()
	if over or state == DIE:
		_draw_fall()
		return
	var drawn := _drawing()
	var pose: String = drawn[0]
	var yaw: float = drawn[2]
	var body := stand(position + Vector3.UP * lift, yaw, BIG)
	body.basis = body.basis * Basis.from_scale(drawn[1])
	var now := Run.now_ms()
	var flash := heart.infection.flashing(now) if heart != null and is_instance_valid(heart) else false
	var beat := floori(clock * 12.0)
	if _hit > 0.0 and not UiKit.reduce_motion() and not over:
		body.origin += Vector3(0.10 * (1.0 if beat % 2 else -1.0), 0.0, 0.0)
	cast.place("cherub_" + pose, body, flash)
	for kind: String in Meshes.FACES:
		var s: Soul = faces[kind]
		var lit := flash or (s != null and is_instance_valid(s) and s.infection.flashing(now))
		# Only a face at work is printed in paper when the body is struck. One set down is
		# not, or on the paper street it would be gone half the time it is bitten (its bar
		# and its biters show the bites), nor one put out, which stays dark.
		lit = lit and _face_state(kind) in ["up", "roar"]
		cast.place("cherub_%s_%s" % [kind, _face_state(kind)], _printed_xf(kind, pose, body, yaw), lit)
	_draw_sword(pose, body)


func _draw_sword(pose: String, body: Transform3D) -> void:
	var p: Dictionary = Meshes.POSES[pose]
	var hand: Vector3 = p.get("right", Vector3(-1.3, 3.7, 1.0))
	var f := frame(clock, 10.0, 3)
	if over or state == DIE:
		# Down beside it, flat on the street.
		var at := _flat(body * hand) + Vector3(0.0, 0.15, 0.0)
		cast.place("cherub_sword%d" % f, Transform3D(Basis(Vector3.UP, heart.yaw + 1.2) * Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3.ONE * SWORD * BIG), at))
		return
	if _struck_t > 0.0 or act == "name" and _mark_locked():
		_draw_thrown_sword(f, body)
		return
	if p.has("blade") and not (state == EXHAUSTED or pose.begins_with("spent")):
		# Held still, as the drawing says: the wheel of it stopped for the blow.
		var y: Vector3 = (p["blade"] as Vector3).normalized()
		var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
		cast.place("cherub_sword%d" % f, body * Transform3D(Basis(x, y, x.cross(y)) * Basis.from_scale(Vector3.ONE * SWORD), hand))
		return
	for b in blows:
		if b.kind == "sweep" and b.live():
			# Laid flat, out along the way it turns, at the height of the hand.
			var into := b.t - b.warn
			var d := _dir(b.angle + b.spin * into)
			var at := body * hand
			var y := d
			var z := Vector3.UP
			var x := y.cross(z)
			# Its own drawing, the fire torn off the edge that trails: cut moving to +x,
			# turned over along the blade when it turns the other way.
			var over := Basis.IDENTITY if b.spin >= 0.0 else Basis(Vector3.UP, PI)
			cast.place("cherub_sweep%d" % f, Transform3D(Basis(x, y, z) * over * Basis.from_scale(Vector3.ONE * SWORD * BIG * 1.15), at))
			return
	if state in [LOWERED, EXHAUSTED] or pose == "bow" or pose.begins_with("spent"):
		var at := _flat(body * hand) + Vector3(0.0, 0.15, 0.0)
		cast.place("cherub_sword%d" % f, Transform3D(Basis(Vector3.UP, heart.yaw - 0.4) * Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3.ONE * SWORD * BIG), at))
		return
	var held := Basis(Vector3.BACK, 0.5)
	if pose == "name":
		held = Basis(Vector3.RIGHT, 1.05)
	elif pose.begins_with("plough"):
		held = Basis(Vector3.RIGHT, -1.1) * Basis(Vector3.BACK, 0.4)
	else:
		# It turns every way: a wheel of fire in the hand, at twelve steps a second.
		held = Basis(Vector3.BACK, 0.5 + floorf(clock * 12.0) / 12.0 * 4.2)
	cast.place("cherub_sword%d" % f, body * Transform3D(held * Basis.from_scale(Vector3.ONE * SWORD), hand))


func _mark_locked() -> bool:
	for b in blows:
		if b.kind == "mark" and b.reversed:
			return true
	return false


## The sword leaves the hand for the Man's mark on the drawing that throws it: it
## flies, larger than it is, over and down, point first into the mark as the mark
## strikes, and stands there a while.
const THROWN := 1.8


func _draw_thrown_sword(f: int, body: Transform3D) -> void:
	var at := _struck_at
	var long := 3.6 * SWORD * BIG
	for b in blows:
		if b.kind == "mark" and not b.live():
			var lock := maxf(0.01, MARK_LOCK / haste())
			var u := clampf(1.0 - b.until() / lock, 0.0, 1.0)
			var to := _flat(b.at) + Vector3(0.0, long - 0.9, 0.0)
			var from := body * (Meshes.POSES["throw0"]["right"] as Vector3)
			var path := func(v: float) -> Vector3: return from.lerp(to, v) + Vector3.UP * 4.5 * sin(PI * v)
			var p: Vector3 = path.call(u)
			var y: Vector3 = (path.call(minf(1.0, u + 0.04)) - path.call(maxf(0.0, u - 0.04))).normalized()
			var page := Vector3(0.0, 0.47, 0.88)
			var z := (page - y * page.dot(y)).normalized()
			var size := lerpf(THROWN, 1.0, smoothstep(0.85, 1.0, u)) * SWORD * BIG
			cast.place("cherub_sword%d" % f, Transform3D(Basis(z.cross(y), y, z) * Basis.from_scale(Vector3.ONE * size), p))
			return
	if not at.is_finite():
		return
	cast.place("cherub_sword%d" % f, Transform3D(Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.RIGHT, PI) * Basis.from_scale(Vector3.ONE * SWORD * BIG), at + Vector3(0.0, long - 0.9, 0.0)))


func _draw_kit() -> void:
	var fb := frame(clock, 8.0, 3)
	for b in blows:
		match b.kind:
			"ways":
				if b.live():
					var u: Vector3 = b.lanes[0][1]
					for i in ceili(float(b.lanes[0][2]) / 1.8):
						_flame_at(b.at + u * (0.8 + 1.8 * i), (fb + i) % 3, 1.05)
			"furrow":
				_draw_furrow(b, fb)
			"stoop":
				var yaw := _yaw_of(_flat(lead.global_position) - b.at) if _flat(lead.global_position).distance_to(b.at) > 0.5 else 0.0
				var grow := clampf(lift / RISE_HEIGHT, 0.55, 1.0)
				cast.place("cherub_shadow", Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * SHADOW_SIZE * grow), _flat(b.at) + Vector3(0.0, 0.02, 0.0)))
			"stoop_fire":
				var n := 9
				for k in n:
					var a := TAU * float(k) / float(n) + clock * 0.4
					var r := b.radius * (0.35 + 0.6 * float((k * 5) % 3) / 2.0)
					_flame_at(b.at + _dir(a) * r, (fb + k) % 3, 0.8)
			"sweep":
				if not b.live():
					continue
				var into := b.t - b.warn
				for row in 3:
					var a := b.angle + b.spin * (into - 0.05 * float(row))
					var r := b.hole + 3.2
					var k := 0
					while r < ring_r + _ring_dist(b.at) and k < 12:
						var p := b.at + _dir(a) * r
						if (r < b.r_from or r > b.r_to) and _ring_dist(p) < ring_r:
							_flame_at(p, (fb + k + row) % 3, 1.05 - 0.25 * float(row))
						r += 1.8
						k += 1
			"spent":
				if not b.live() and b.until() > 0.5:
					continue
				for k in 10:
					_flame_at(b.at + _dir(TAU * float(k) / 10.0) * (b.radius - 0.8), (fb + k) % 3, 0.75)
	if _lull_wave >= 0.0:
		var r := lerpf(1.5, ring_r, clampf(_lull_wave / 0.85, 0.0, 1.0))
		for k in 20:
			_flame_at(position + _dir(TAU * float(k) / 20.0) * r, (fb + k) % 3, 0.8)


func _flame_at(at: Vector3, f: int, size: float) -> void:
	cast.place("cherub_flame%d" % f, Transform3D(Basis(Vector3.RIGHT, -LEAN) * Basis.from_scale(Vector3.ONE * size), _flat(at)))


func _draw_furrow(b: Blow, fb: int) -> void:
	if not b.live():
		return
	var lane: Array = b.lanes[0]
	var from: Vector3 = lane[0]
	var u: Vector3 = lane[1]
	var span: float = lane[2]
	var now := b.t - b.warn
	var head := clampf(_furrow_head(b, now), 0.0, span)
	var yaw := _yaw_of(u)
	var s := FURROW_STEP * 0.5
	var k := 0
	while s < head and k < 24:
		if not _in_gap(b, s):
			cast.place("cherub_furrow", Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * FURROW_SIZE), from + u * s + Vector3(0.0, 0.02, 0.0)))
			if _furrow_lit(b, s, now):
				var n := Vector3(-u.z, 0.0, u.x)
				_flame_at(from + u * s + n * (0.35 if k % 2 == 0 else -0.35), (fb + k) % 3, 0.95)
		s += FURROW_STEP
		k += 1


## Its fall: it rears, sinks, goes over and lies there, every face dark.
func _draw_fall() -> void:
	var pose: String = _drawing()[0]
	var body := _body_xf()
	cast.place("cherub_" + pose, body, _fell < 0.4 and floori(_fell * 12.0) % 2 == 0)
	for kind: String in Meshes.FACES:
		cast.place("cherub_%s_out" % kind, _printed_xf(kind, pose, body))
	_draw_sword(pose, body)
