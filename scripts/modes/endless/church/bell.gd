extends "res://scripts/modes/endless/church/encounter.gd"
## The Bell of Saint Roch, drawn through the streets by penitents. The ringer
## hauls the rope and a ring of light runs out over the town; what it crosses is
## ash. It has gaps, and where they will be is seen before it is rung. When he
## has rung he hangs on the rope: bite him then. One of the team climbs up after
## him, while there is a team.

const Works := preload("res://scripts/modes/endless/church/works.gd")
const BellMeshes := preload("res://scripts/modes/endless/church/bell_meshes.gd")
const PrintedMark := preload("res://scripts/modes/endless/church/printed_mark.gd")
const BIG := 1.48
const PACE := 2.7
const NEAR := 13.0
const WIND := 2.0
const HEAVE := 2.1
const RUN_TIME := 0.8
const SCAR_STEP := 2.25
const RUN_DISTANCE := 12.0 * MARK
const RUN_LANE := Vector2(13.0, 2.4) * MARK
const FRONT := 2.5 * BIG # front of the cart bed, before the shafts
const KNELL_BAND := Vector2(4.35, 2.15) * MARK
const REACH := 25.0 * MARK
const SPEED := 10.5
const THICK := 0.95 * MARK
const HANGS := 2.8
const COUNTER_WAIT := 1.4
const CLIMB := 1.5
const TAKES := 0.13             # of the Colony, by one ring
const RINGERS := 3              # that ever climb up, at most
const TEAM := [Vector3(1.1, 0, 4.5), Vector3(-1.1, 0, 4.5), Vector3(0.45, 0, 5.9), Vector3(-0.45, 0, 5.9)]
const RINGER_AT := Vector3(0, 1.2, -1.55)
const ROLL_TIME := 3.4
const LEAD_DAMAGE := 1.25       # usual toll hit on the Lead Rat
const GREAT_THICK := 1.35 * MARK       # half-thickness of the screen-wide toll ring
const GREAT_SPEED := 16.0       # m/s outward speed of the great toll
const GREAT_GAP_HALF := 0.44    # half-angle (rad) of the dodge gap

enum { ROLL, WINDING, HANGING, CLIMBING, GREAT, RUNNING, KNELL }


class Ring extends RefCounted:
	var patch: Light.Patch
	var at := Vector3.ZERO
	var r := 0.0
	var gaps: Array = []            # Vector4(angle, half)
	var quota := 0.0
	var hit := false
	var felled_to := 0.0

	func inside(p: Vector3) -> bool:
		var x := p.x - at.x
		var z := p.z - at.z
		if absf(sqrt(x * x + z * z) - r) > THICK:
			return false
		return exposed(x, z)

	func exposed(x: float, z: float) -> bool:
		var a := atan2(z, x)
		for g: Vector4 in gaps:
			if absf(angle_difference(g.x, a)) < g.y:
				return false
		return true


var state := ROLL
var left := 2.5
var tolls := 0
var _turns := 0
var _knell_ready := 0.0
var _run_start := Vector3.ZERO
var _swept_from := 0.0
var _swept_to := 0.0
var _run_hit := false
var _next_scar := 0.0
var _spent_until := 0.0
var _knelled := -INF
var ringer: Soul
var climbed := 0
var rings: Array[Ring] = []
var gaps: Array = []
var counter: Array = []
var swing := 0.0                # angle of the bell
var _out_side := 1.0            # keep the same rail until he returns to his post
var rolled := 0.0
var preview: Light.Patch
var preview2: Light.Patch
var _great_preview: Light.Patch
var _great_charge: Light.Patch
var _great_ring: Light.Patch
var _great_at := Vector3.ZERO
var _great_r := 0.0
var _great_prev_r := 0.0
var _great_gaps: Array = []
var _fell := 0.0
var _split := false
var _down := Vector3.ZERO
var _down_dir := Vector3.RIGHT
var _rolling := 0.0
var _clanged := false
var _second := -1.0
var _tolled := -INF             # when it last tolled (drawn)


func begin() -> void:
	ringer = add_soul("ringer", 0.9, "cone")
	for p: Vector3 in TEAM:
		var s := add_soul("pull", 30.0, "cone", _out(p))
		s.post = p
	for k in 2 + mini(3, pilgrimage):
		var at := Vector3(2.9 if k % 2 else -2.9, 0, 0.6 - 2.4 * (k / 2))
		var s := add_soul("censer" if pilgrimage == 0 else "pike", 40.0, "cowl" if pilgrimage == 0 else "cone", _out(at))
		s.post = at
	init_great_blow(LEAD_DAMAGE)


func raid_open() -> bool:
	return state == HANGING and not shrug.active


func raid_meter() -> InfectionComponent:
	return ringer.infection


func raid_pose(warded: bool) -> void:
	if warded:
		hush()
	# Ending the Ward lets its last three waves run out.
	# A Ward can interrupt the drop. Both held poses put him back on the cart.
	ringer.global_position = _out(Vector3(0, 0, RINGER_AT.z))
	state = WINDING if warded else HANGING
	swing = 0.0


func ward_toll() -> void:
	_ring_bell()


func tick(delta: float) -> void:
	super.tick(delta)
	# A Ward suspends step(), including its normal pendulum updates.
	if (raid.active or raid.exhausted > 0.0) and not over:
		var since := clock - _tolled
		swing = 1.05 * cos(since * 5.0) * exp(-since * 0.82) if since < 2.8 else 0.0


func raid_resume() -> void:
	swing = 0.0
	state = ROLL
	left = 1.5


func _yaw() -> float:
	return atan2(heading.x, heading.z)


func _out(p: Vector3) -> Vector3:
	return position + Basis(Vector3.UP, _yaw()) * p * BIG


func attack_reach() -> float:
	return NEAR


func step(delta: float) -> void:
	_step_rings(delta)
	if over:
		_come_down(delta)
		return
	if state not in [RUNNING, KNELL]:
		keep_up()
	left -= delta
	var off := attack_point() - position
	var team := living("pull").size()
	match state:
		ROLL:
			var pace := (PACE + maxf(0.0, off.length() - 20.0) * 0.2) * haste() * (0.35 + 0.1625 * team)
			pace = minf(pace, 5.6) if team else 0.0
			var dir := along(position)
			if off.length() > 5.0 and dir != Vector3.ZERO and pace > 0.0:
				heading = heading.lerp(dir, 1.0 - exp(-2.2 * delta)).normalized()
				var push := 1.0 if fmod(clock, 1.1) < 0.8 else 0.5
				position += dir * pace * push * delta
				rolled += pace * push * delta
			swing = lerpf(swing, 0.10 * sin(clock * 4.0) * minf(1.0, pace), 0.1)
			if great != null and great.ready():
				_begin_great()
			elif not (great != null and great.film_fast and great.casts == 0) and left <= 0.0:
				var far := to_lead().length()
				if far <= 6.0 and clock >= _knell_ready:
					_knell()
				elif _turns % 3 == 2 and team == 4 and far >= 7.0 and far <= 14.0:
					_run()
				elif off.length() < NEAR or team == 0 and off.length() < REACH:
					_wind()
				if state != ROLL:
					_turns += 1
		RUNNING:
			_step_run(delta)
		KNELL:
			var t := 1.0 - left / (HEAVE / haste())
			swing = BellMeshes.tell(t, clock, 2.4)[0]
			preview.warn(t)
			danger_ring(KNELL_BAND, maxf(0.05, left))
			if left <= 0.0:
				preview.burn()
				_knelled = clock
				sear(_in_knell, -1, LEAD_DAMAGE, 0.9, 1.2)
				_hang()
		WINDING:
			var t := 1.0 - left / (WIND / haste())
			swing = BellMeshes.tell(t, clock)[0]
			preview.warn(t)
			_preview_zones(maxf(0.05, left))
			if left <= 0.0:
				_toll(gaps)
				if not counter.is_empty():
					_second = COUNTER_WAIT
					preview2 = light.open_holy(Light.RING, position, Vector3.RIGHT, Vector2((REACH + 1.5 * MARK) * 0.5, (REACH - 1.5 * MARK) * 0.5 + THICK)).cut()
					_keep_gap_reachable(counter, COUNTER_WAIT)
					preview2.gaps(counter.size(), counter)
				state = HANGING
				left = HANGS + (0.5 if not counter.is_empty() else 0.0)
		HANGING:
			# Swung through on the toll (bell_meshes.gd): it starts at its fore reach, and
			# again for a counter toll.
			if preview and clock - _knelled >= 0.16:
				preview.close()
				preview = null
			swing = BellMeshes.tolled(clock - _tolled, HANGS, clock, 0.94 if _knelled == _tolled else 1.05)[0] if left > 0.0 else 0.0
			if left <= 0.0 and not shrug.active:
				if not begin_shrug(false, -1.0, func() -> void:
					if not over and state == HANGING:
						state = ROLL
						left = 2.4 / haste()):
					state = ROLL
					left = 2.4 / haste()
		CLIMBING:
			swing = lerpf(swing, 0.0, 0.05)
			if left <= 0.0:
				state = ROLL
				left = 1.2
		GREAT:
			_step_great(delta)
	if _second >= 0.0 and clock > _tolled:
		_second -= delta
		preview2.warn(1.0 - _second / COUNTER_WAIT)
		if _second < 0.0:
			preview2.close()
			preview2 = null
			_toll(counter)
			counter = []
	for s in souls:
		if s.dead >= 0.0:
			continue
		if s.role == "ringer":
			if state != CLIMBING or left < 0.3:
				var out := _ringer_out(ringer_now()[0])
				if out == Transform3D.IDENTITY:
					_out_side = 1.0 if heading.x <= 0.0 else -1.0
				s.global_position = _out(Vector3(0, 0, RINGER_AT.z) + out.origin)
			else:
				walk(s, _out(Vector3(0, 0, RINGER_AT.z)), 6.0, delta)
			s.yaw = _yaw()
		elif s.role == "pull" and (state == RUNNING and left <= 0.0 or clock < _spent_until):
			s.global_position = _out(s.post)
			s.yaw = _yaw()
		else:
			var at := _out(s.post)
			walk(s, at, 3.4 + s.global_position.distance_to(at) * 1.5, delta, _yaw() if s.global_position.distance_to(at) < 1.0 else INF)
			if s.role != "pull":
				fight(s)


func _run() -> void:
	state = RUNNING
	left = HEAVE / haste()
	_run_start = position
	if not to_lead().is_zero_approx():
		heading = to_lead().normalized()
	_swept_from = 0.0
	_swept_to = 0.0
	_run_hit = false
	_next_scar = 0.0
	preview = PrintedMark.new(self, Light.LANE, position + heading * FRONT, heading, RUN_LANE)


func _in_lane(p: Vector3) -> bool:
	var off := p - preview.at
	var along_lane := off.dot(heading)
	return along_lane >= _swept_from and along_lane <= _swept_to and absf(off.x * heading.z - off.z * heading.x) <= RUN_LANE.y


func _step_run(delta: float) -> void:
	if left > 0.0:
		swing = BellMeshes.tell(1.0 - left / (HEAVE / haste()), clock)[0]
		preview.warn(1.0 - left / (HEAVE / haste()))
		danger_lane(preview.at, heading, RUN_LANE.x, RUN_LANE.y, left)
		return
	# The leading edge sweeps the print. Test the whole step even on a long tick.
	if preview.mode == Light.WARN:
		preview.burn()
		impact(position, 0.3)
	var distance := RUN_DISTANCE * minf(1.0, -left / RUN_TIME)
	_swept_from = RUN_DISTANCE * clampf((-left - delta) / RUN_TIME, 0.0, 1.0)
	_swept_to = distance + RUN_LANE.x - RUN_DISTANCE
	position = _run_start + heading * distance
	rolled += distance - _swept_from
	# The bell rocks on its axle as the team runs. Sample by distance,
	# including all wheel prints crossed on a long tick.
	swing = -0.82 * cos(TAU * distance / RUN_DISTANCE)
	while _next_scar <= distance:
		_wheel_print(_run_start + heading * _next_scar)
		_next_scar += SCAR_STEP
	danger_lane(preview.at + heading * distance, heading, RUN_LANE.x - distance, RUN_LANE.y, 0.05)
	game.squares.lane(game, preview.at + heading * _swept_from, preview.at + heading * _swept_to, RUN_LANE.y)
	sear_rats(_in_lane, 0.0 if _run_hit else LEAD_DAMAGE, 0.9, 1.5)
	_run_hit = _run_hit or _in_lane(lead.global_position)
	if distance >= RUN_DISTANCE:
		preview.close()
		preview = null
		_spent_until = clock + 1.6
		_hang()


func _wheel_print(at: Vector3) -> void:
	var vfx := InkEffects.get_vfx(get_tree())
	if not vfx:
		return
	# The same printed cracks as the other charges stay legible on cobbles.
	vfx.areas.add(InkEffects.Areas.Kind.FISSURE, at, 2.2, 6.0, InkEffects.Areas.BONE, heading)
	# Its scars (beta 4): the wheels tear the cobbles up down both tracks, a black
	# gouge with its lips broken and stones thrown (the dragged axe's furrow), one
	# piece a stride so the pieces run into one torn track, and they lie as long as
	# the cracks.
	var across := heading.cross(Vector3.UP).normalized()
	for side: float in [-1.0, 1.0]:
		var track := at + heading * SCAR_STEP * 0.5 - across * side * 1.62 * BIG
		vfx.areas.add(InkEffects.Areas.Kind.FURROW, track, SCAR_STEP * 0.62, 6.0, InkEffects.Areas.BONE, heading, 0.58 / (SCAR_STEP * 0.62), true)
	var wheel: Vector3 = Works.WHEELS[int(_next_scar / SCAR_STEP) % 2]
	var edge := at + (heading * wheel.z - across * wheel.x) * BIG
	InkEffects.play(get_tree(), &"endless_collapse", edge, -heading, 0.65)
	# Dust thrown off the front wheels, back and out, big enough for the street's zoom.
	if church and crowd.in_sight(at, 0.0):
		for side: float in [-1.0, 1.0]:
			var front := at + (heading * 1.55 - across * side * 1.62) * BIG + Vector3(0, 0.3, 0)
			for k in 2:
				var out := -heading * dice.randf_range(1.5, 3.5) - across * side * dice.randf_range(1.0, 3.0)
				church.bits.toss("puff%d" % dice.randi_range(0, 3), front, out + Vector3(0, dice.randf_range(0.6, 1.4), 0), dice.randf_range(0.7, 1.0), dice.randf_range(1.6, 2.3), dice.randf_range(-1.5, 1.5))


func _knell() -> void:
	state = KNELL
	left = HEAVE / haste()
	_knell_ready = clock + 8.0
	swing = 0.0
	preview = light.open_holy(Light.RING, position, Vector3.RIGHT, KNELL_BAND).cut()
	preview.gaps(0, [])


func _in_knell(p: Vector3) -> bool:
	return absf(Vector2(p.x - position.x, p.z - position.z).length() - KNELL_BAND.x) <= KNELL_BAND.y


func _ring_bell() -> void:
	_tolled = clock
	cast_holy("arcs", position, to_lead())


func _hang() -> void:
	state = HANGING
	left = HANGS
	_ring_bell()
	swing = 0.94 if _knelled == clock else 1.05
	impact(position, 0.6)


func _wind() -> void:
	state = WINDING
	left = WIND / haste()
	tolls += 1
	var off := attack_point() - position
	var mine := atan2(off.z, off.x)
	var half := 0.42 / (1.0 + 0.08 * pilgrimage)
	gaps = []
	# Never where the Lead Rat stands, and never out of its reach.
	var n := 3
	var turn := dice.randf_range(0.45, 0.8) * (1.0 if dice.randf() < 0.5 else -1.0)
	for k in n:
		gaps.append(Vector4(wrapf(mine + turn + TAU * k / n, -PI, PI), half, 0, 0))
	counter = []
	if tolls % 3 == 0 or pilgrimage > 0 and tolls % 2 == 0:
		for g: Vector4 in gaps:
			counter.append(Vector4(wrapf(g.x + PI / n, -PI, PI), half, 0, 0))
	_keep_gap_reachable(gaps, left)
	preview = light.open_holy(Light.RING, position, Vector3.RIGHT, Vector2((REACH + 1.5 * MARK) * 0.5, (REACH - 1.5 * MARK) * 0.5 + THICK)).cut()
	preview.gaps(n, gaps)


func _keep_gap_reachable(open: Array, warning: float) -> void:
	var g: Vector4 = open[0]
	var distance := to_lead().length()
	var goal := position + Vector3(cos(g.x), 0, sin(g.x)) * distance
	var travel := minf(4.5, maxf(0.0, warning - 0.25) * lead.max_speed)
	if lead.global_position.distance_to(goal) <= travel and raid.Cast.clear_walk(game, lead.global_position, goal):
		return
	var refuge := raid.Cast.reachable(game, lead.global_position, g.x, travel) - position
	g.x = atan2(refuge.z, refuge.x)
	open[0] = g


func _preview_zones(when: float) -> void:
	for k in 24:
		var a := TAU * k / 24
		var free := false
		for g: Vector4 in gaps:
			free = free or absf(angle_difference(g.x, a)) < g.y + 0.12
		if not free:
			danger(position + Vector3(cos(a), 0, sin(a)) * 7.5, 1.6, when)


func _begin_great() -> void:
	if great == null or not great.begin_charge(position, 0.0):
		return
	state = GREAT
	_great_at = Vector3(position.x, 0.0, position.z)
	var off := attack_point() - position
	var mine := atan2(off.z, off.x)
	var half := GREAT_GAP_HALF / (1.0 + 0.06 * pilgrimage)
	var turn := dice.randf_range(0.55, 0.85) * (1.0 if dice.randf() < 0.5 else -1.0)
	_great_gaps = [Vector4(wrapf(mine + turn, -PI, PI), half, 0.0, 0.0)]
	_keep_gap_reachable(_great_gaps, GreatBlow.CHARGE_TIME)
	_great_preview = light.open_holy(Light.RING, _great_at, Vector3.RIGHT, Vector2((great.reach + 1.5 * MARK) * 0.5, (great.reach - 1.5 * MARK) * 0.5 + GREAT_THICK), 4).cut()
	_great_preview.gaps(_great_gaps.size(), _great_gaps)
	_great_preview.warn(0.0)
	_great_charge = light.open_holy(Light.RING, _great_at, Vector3.RIGHT, Vector2(2.4, 0.25) * MARK, 4).cut()
	_great_charge.gaps(_great_gaps.size(), _great_gaps)
	_great_charge.warn(0.0)


func _step_great(delta: float) -> void:
	if great == null:
		_end_great()
		return
	var ev: String = great.advance(delta)
	if ev == "aborted":
		_end_great()
		return
	if ev == "strike":
		if _great_preview:
			_great_preview.close()
			_great_preview = null
		if _great_charge:
			_great_charge.close()
			_great_charge = null
		_great_at = Vector3(position.x, 0.0, position.z)
		_great_r = 1.5 * MARK
		_great_prev_r = 1.5 * MARK
		_great_ring = light.open_holy(Light.RING, _great_at, Vector3.RIGHT, Vector2(_great_r, GREAT_THICK), 4).cut()
		_great_ring.gaps(_great_gaps.size(), _great_gaps)
		_great_ring.burn()
		swing = 1.15
		_ring_bell()
		for k in 12:
			church.bits.spear(position + Vector3(0.0, 3.2, -1.6), TAU * float(k) / 12.0, 4.6, 0.30)
		great.sear_step(delta, _great_ring_inside, 0.0, 1.5, _great_at)
		bless(_great_ring_inside, 30.0, 12)
		return
	if great.charging():
		var u := great.charge_progress()
		swing = BellMeshes.tell(u, clock, 1.15)[0]
		_great_at = Vector3(position.x, 0.0, position.z)
		if _great_preview:
			_great_preview.put(_great_at, Vector3.RIGHT, Vector2((great.reach + 1.5 * MARK) * 0.5, (great.reach - 1.5 * MARK) * 0.5 + GREAT_THICK))
			_great_preview.warn(u)
		if _great_charge:
			_great_charge.put(_great_at, Vector3.RIGHT, Vector2(2.4 + 0.8 * u, 0.25 + 1.15 * u) * MARK)
			_great_charge.warn(u)
		_great_preview_zones(maxf(0.05, great.charge_left()))
	elif great.striking():
		swing = BellMeshes.tolled(great.elapsed, HANGS, clock, 1.15)[0]
		_great_prev_r = _great_r
		_great_r += GREAT_SPEED * delta
		if _great_ring:
			_great_ring.put(_great_at, Vector3.RIGHT, Vector2(_great_r, GREAT_THICK))
		great.sear_step(delta, _great_ring_inside, 0.0, 1.5, _great_at)
		bless(_great_ring_inside, 30.0, 12)
		for k in 12:
			var a := TAU * float(k) / 12.0 + 0.2
			var free := false
			for g: Vector4 in _great_gaps:
				free = free or absf(angle_difference(g.x, a)) < g.y + 0.08
			if not free:
				danger(_great_at + Vector3(cos(a), 0.0, sin(a)) * (_great_r + 1.4), 1.6, 0.15)
		if _great_r > great.reach:
			if _great_ring:
				_great_ring.close()
				_great_ring = null
			great.finish()
			state = HANGING
			left = HANGS


func _end_great() -> void:
	swing = 0.0
	if _great_preview:
		_great_preview.close()
		_great_preview = null
	if _great_charge:
		_great_charge.close()
		_great_charge = null
	if _great_ring:
		_great_ring.close()
		_great_ring = null
	if great != null and great.active():
		great.cancel()
	if state == GREAT:
		state = ROLL
		left = 2.0 / haste()


func _great_preview_zones(when: float) -> void:
	for k in 24:
		var a := TAU * float(k) / 24.0
		var free := false
		for g: Vector4 in _great_gaps:
			free = free or absf(angle_difference(g.x, a)) < g.y + 0.12
		if not free:
			danger(_great_at + Vector3(cos(a), 0.0, sin(a)) * 8.0, 1.8, when)


func _great_ring_inside(p: Vector3) -> bool:
	var x := p.x - _great_at.x
	var z := p.z - _great_at.z
	var dist := sqrt(x * x + z * z)
	if dist < _great_prev_r - GREAT_THICK or dist > _great_r + GREAT_THICK:
		return false
	var a := atan2(z, x)
	for g: Vector4 in _great_gaps:
		if absf(angle_difference(g.x, a)) < g.y:
			return false
	return true


func great_contains(p: Vector3) -> bool:
	if great == null or not great.active():
		return false
	var x := p.x - _great_at.x
	var z := p.z - _great_at.z
	var dist := sqrt(x * x + z * z)
	if dist < 1.5 or dist > great.reach:
		return false
	var a := atan2(z, x)
	for g: Vector4 in _great_gaps:
		if absf(angle_difference(g.x, a)) < g.y:
			return false
	return true


func _toll(open: Array) -> void:
	if preview:
		preview.close()
		preview = null
	var ring := Ring.new()
	ring.at = position
	ring.gaps = open.duplicate()
	ring.r = 1.5 * MARK
	ring.quota = float(share(TAKES, 3))
	ring.patch = light.open_holy(Light.RING, position, Vector3.RIGHT, Vector2(ring.r, THICK)).cut()
	ring.patch.gaps(open.size(), open)
	ring.patch.burn()
	rings.append(ring)
	impact(position, 0.6)
	_ring_bell()
	swing = 1.05
	for k in 12:
		church.bits.spear(position + Vector3(0, 3.2, -1.6), TAU * k / 12, 3.4, 0.25)


func _step_rings(delta: float) -> void:
	for i in range(rings.size() - 1, -1, -1):
		var ring := rings[i]
		ring.r = minf(REACH, ring.r + SPEED * delta)
		if ring.r >= ring.felled_to + 1.0 or ring.r >= REACH:
			var outer := ring.r + THICK
			game.squares.fell(game, func(p: Vector3):
				var off := p - ring.at
				var distance := off.length()
				return distance >= ring.felled_to and distance <= outer and ring.exposed(off.x, off.z), ring.at, outer)
			ring.felled_to = outer
		ring.patch.put(ring.at, Vector3.RIGHT, Vector2(ring.r, THICK))
		ring.quota -= sear_rats(ring.inside, 0.0 if ring.hit else LEAD_DAMAGE, 0.6)
		if not ring.hit and ring.inside(lead.global_position):
			ring.hit = true
			lead.knockback(ring.at, 1.2)
		bless(ring.inside, 30.0, 12)
		for k in 8:
			var a := TAU * k / 8 + 0.2
			danger(ring.at + Vector3(cos(a), 0, sin(a)) * (ring.r + 1.4), 1.2, 0.15)
		if ring.r >= REACH:
			ring.patch.close()
			rings.remove_at(i)


func burns(p: Vector3) -> bool:
	if super.burns(p):
		return true
	if state == KNELL:
		return _in_knell(p)
	if state == RUNNING and preview:
		var off := p - preview.at
		return off.dot(heading) >= _swept_from and off.dot(heading) <= RUN_LANE.x and absf(off.x * heading.z - off.z * heading.x) <= RUN_LANE.y
	if state == GREAT and great != null and great.striking() and _great_ring_inside(p):
		return true
	for ring in rings:
		if ring.inside(p):
			return true
	return false


func bait() -> Vector3:
	var off := lead.global_position - position
	if state == GREAT and great != null and great.active() and not _great_gaps.is_empty():
		var mine := atan2(off.z, off.x)
		var g: Vector4 = _great_gaps[0]
		if absf(angle_difference(g.x, mine)) > 0.12:
			return _great_at + Vector3(cos(g.x), 0.0, sin(g.x)) * clampf(off.length(), 4.5, 7.5)
	if state == WINDING or not rings.is_empty():
		var mine := atan2(off.z, off.x)
		var which: Array = gaps
		if state != WINDING and rings.size() and rings[-1].r > 12.0:
			return position
		if state != WINDING and rings.size():
			which = rings[-1].gaps
		var best := mine
		var least := INF
		for g: Vector4 in which:
			var d := absf(angle_difference(g.x, mine))
			if d < least:
				least = d
				best = g.x
		if least > 0.12:
			return position + Vector3(cos(best), 0, sin(best)) * clampf(off.length(), 4.5, 7.0)
	if state == HANGING:
		return ringer.global_position
	if living("pull").is_empty():
		return _out(Vector3(0, 0, RINGER_AT.z))
	return nearest(lead.global_position, "pull").global_position


func lost(s: Soul) -> void:
	if s != ringer or over:
		return
	hush()
	s.global_position.y = 1.6
	var next := nearest(position, "pull")
	if raid.phase == 2 or next == null or climbed >= RINGERS:
		fall()
		return
	climbed += 1
	next.role = "ringer"
	next.infection.gain_cap = 0.9 / (1.0 + 0.12 * pilgrimage)
	next.infection.value = minf(next.infection.value, 40.0)
	ringer = next
	state = CLIMBING
	left = CLIMB


func hush() -> void:
	super.hush()
	swing = 0.0
	_tolled = -INF
	_knelled = -INF
	_spent_until = 0.0
	if _great_preview:
		_great_preview.close()
		_great_preview = null
	if _great_charge:
		_great_charge.close()
		_great_charge = null
	if _great_ring:
		_great_ring.close()
		_great_ring = null
	if preview2:
		preview2.close()
		preview2 = null
	_second = -1.0
	if preview:
		preview.close()
		preview = null
	for ring in rings:
		ring.patch.close()
	rings.clear()


## The rope parts. The bell comes through its beam, splits, rolls away down the
## street over whoever is in it, and rings once more.
func _come_down(delta: float) -> void:
	_fell += delta
	scatter(delta, position, _fell)
	if not _split and _fell > 0.75:
		_split = true
		_down = position
		_down_dir = heading
		var off := lead.global_position - position
		# Away from the Lead Rat, along the street it stands in.
		if off.dot(heading) > 0.0:
			_down_dir = -heading
		burst(position, 5.0, 20, 10)
		colony.knockback_rats_in_circle(position, 4.0, 8.0, false, 0.0)
		InkEffects.play(get_tree(), &"topple", position)
		InkEffects.mark(get_tree(), &"crack", position, 1.1, 6.0, 24.0)
	if _split and not _clanged:
		_rolling += delta
		var pace := lerpf(6.0, 2.0, clampf(_rolling / ROLL_TIME, 0.0, 1.0))
		var to := _down + _down_dir * pace * delta
		game.squares.crush(game, to, 1.6)
		if colony.nav.is_blocked_xy(to.x + _down_dir.x * 1.6, to.z + _down_dir.z * 1.6) or _rolling > ROLL_TIME:
			_clang()
		else:
			_down = to
			for p in crowd.people:
				if p.position.distance_squared_to(_down) < 4.0 and p.infection.value < 100.0:
					game.effects.arms.blast_at = _down
					game.effects.arms.blast_force = 7.0
					p.infection.bite(4000.0, 0.0, &"town")
					game.effects.arms.blast_force = 0.0
			if fmod(_rolling, 0.25) < delta and crowd.in_sight(_down, 0.0):
				InkEffects.mark(get_tree(), &"crack", _down, _rolling * 3.0, 2.2, 14.0)
				church.bits.toss("puff3", _down, Vector3(dice.randf_range(-1, 1), 0.6, dice.randf_range(-1, 1)), 0.6, 1.2, 0.0)
				shake(0.16)
	done = _fell > 30.0 and (_down - lead.global_position).length() > 28.0 or to_lead().length() > 64.0


func feast_at() -> Vector3:
	return _down if _split else position


func _clang() -> void:
	_clanged = true
	impact(_down, 0.9)
	crowd.rout(26.0)
	InkEffects.mark(get_tree(), &"crack", _down, 0.0, 7.0, 24.0)
	var sound := light.open_holy(Light.RING, _down, Vector3.RIGHT, Vector2(2.0, 0.5) * MARK, 0).cut()
	sound.gaps(0, [])
	sound.burn()
	var run := create_tween()
	run.tween_method(func(r: float) -> void: sound.put(_down, Vector3.RIGHT, Vector2(r, 0.5) * MARK), 2.0, 24.0, 1.1)
	run.tween_callback(sound.close)
	for k in 16:
		church.bits.toss("shard", _down + Vector3(0, 1.4, 0), Vector3(cos(k), 0, sin(k)) * dice.randf_range(2, 6) + Vector3.UP * dice.randf_range(3, 7), 1.0, 1.0, 8.0)


# ------------------------------------------------------------------ drawn
func pull_now(s: Soul) -> String:
	if over:
		return "pull0"
	if state == RUNNING:
		if left <= 0.0:
			return "pull_run%d" % frame(rolled + s.post.x * 0.2, 0.75, 2)
		if left > HEAVE / haste() * 0.75:
			return "pull_brace"
		return "pull_heave%d" % frame(clock, 6.0, 2)
	if state == HANGING and clock < _spent_until:
		return "pull_spent"
	return "pull%d" % (frame(rolled + s.post.x * 0.2, 1.6) if state == ROLL else 1)


## The ringer's drawing now, how far the rope has him off the boards, his squash, and the
## bell's squash (bell_meshes.gd): [key, lift, squash, bell squash].
func ringer_now() -> Array:
	var one := Vector3.ONE
	if over:
		return ["ringer_drop", 0.0, one, one]
	if bearing() == "ward":
		return ["ringer_wait%d" % frame(clock, 2.0, 2), 0.0, one, one]
	if bearing() == "exhausted":
		# Down on the boards, blown, his back heaving (the held haul now leans back off the rope).
		return ["ringer_drop", 0.0, Vector3(1.02, 0.98, 1.02) if frame(clock, 1.5, 2) else one, one]
	match state:
		RUNNING:
			return ["ringer_down", 0.0, one, one]
		KNELL:
			var knell: Array = BellMeshes.knell(1.0 - left / (HEAVE / haste()), clock)
			return [knell[0], 0.0, knell[1], one]
		WINDING:
			var tell: Array = BellMeshes.tell(1.0 - left / (WIND / haste()), clock)
			return [tell[1], 0.0, tell[2], one]
		HANGING:
			var after: Array = BellMeshes.tolled(clock - _tolled, maxf(HANGS, clock - _tolled + left), clock)
			return [after[2], after[3], after[4], after[1]]
		GREAT:
			if great != null and great.charging():
				var tell: Array = BellMeshes.tell(great.charge_progress(), clock, 1.15)
				return [tell[1], 0.0, tell[2], one]
			var after: Array = BellMeshes.tolled(clock - _tolled, 30.0, clock, 1.15)
			return [after[2], after[3], after[4], after[1]]
	return ["ringer_wait%d" % frame(clock, 1.2, 2), 0.0, one, one]


func draw() -> void:
	var yaw := _yaw()
	var at12 := floorf(clock * 12.0) / 12.0
	var turn := Basis(Vector3.RIGHT, -0.62) * Basis(Vector3.UP, yaw)
	var bob := Vector3(0, 0.05 if state == ROLL and frame(rolled, 2.0, 2) else 0.0, 0)
	var scale_by := Basis.from_scale(Vector3.ONE * BIG)
	var tip := 0.0
	if over:
		tip = 0.28 if _split else 0.10 * sin(at12 * 40.0)
	elif not UiKit.reduce_motion():
		if state == RUNNING and left > 0.0:
			turn *= Basis(Vector3.RIGHT, -0.12 * smoothstep(0.0, 0.5, 1.0 - left / (HEAVE / haste())))
		elif clock - _tolled < 0.16:
			bob.y = 0.32 if clock - _knelled < 1.0 / 12.0 else 0.12
	var frame_xf := Transform3D(turn * Basis(Vector3.BACK, tip) * scale_by, position + bob)
	cast.place("cart", frame_xf)
	for k in 4:
		if _split and k == 1:
			continue
		cast.place("wheel", frame_xf * Transform3D(Basis(Vector3.RIGHT, floorf(rolled / 0.8 * 2.2) / 2.2 * 1.0), Works.WHEELS[k]))
	var shown := roundf(swing * 10.0) / 10.0
	if over and not _split:
		shown = sin(at12 * 30.0) * 0.6
	var ringer_shown := ringer_now()
	if not _split:
		var rung := bell_scale(clock - _tolled) if not over else Vector3.ONE
		cast.place("bell", frame_xf * Transform3D(Basis(Vector3.RIGHT, shown) * Basis.from_scale(rung), Works.BELL_AT))
	else:
		_draw_fallen()
	for s in souls:
		match s.role:
			"ringer":
				_draw_ringer(s, frame_xf, shown, ringer_shown)
			"pull" when bearing() != "" and not over:
				put(s, "pull%d" % (frame(clock, 2.0, 2) * 2) if bearing() == "ward" else "tired_" + s.hood)
			"pull":
				put(s, pull_now(s))
			"censer":
				put(s, "whirl%d" % frame(clock, 12.0) if clock - s.swung < 0.55 and clock >= s.swung else "censer%d" % frame(clock + s.post.x, 5.0))
			"pike":
				put(s, "pike_cut" if clock - s.swung < 0.4 and clock >= s.swung else "pike%d" % frame(clock + s.post.x, 5.0))
	if state != CLIMBING and not over:
		for s in living("pull"):
			cast.bar("rope", s.global_position + Vector3(0, 1.5, 0.2), _bar_end(s, frame_xf), 0.09)


func _bar_end(s: Soul, xf: Transform3D) -> Vector3:
	return xf * Vector3(s.post.x * 0.9, 1.05, Works.TEAM_AT)


func _ringer_out(key: String) -> Transform3D:
	if bearing() == "" and state in [WINDING, KNELL, HANGING, GREAT]:
		return BellMeshes.out_at(BellMeshes.STAND_IN.get(key, key), _out_side)
	return Transform3D.IDENTITY


func _draw_ringer(s: Soul, xf: Transform3D, shown: float, how: Array) -> void:
	if s.dead >= 0.0:
		put(s, "")
		return
	var rope_top := xf * (Works.BELL_AT + Vector3(0, -0.2 - 0.3 * shown, -1.15))
	if state == CLIMBING:
		# Up the back of the cart, hand over hand.
		var t := 1.0 - clampf(left / CLIMB, 0.0, 1.0)
		if t < 0.35:
			put(s, "pull%d" % frame(clock, 8.0))
			cast.bar("rope", rope_top, xf * (RINGER_AT + Vector3(0.1, 1.6, 0.5)), 0.10)
		else:
			# Hand over hand up the rope, drawn as the ringer he is becoming.
			var climb := "ringer_hang%d" % frame(clock, 4.0, 2)
			var him := xf * Transform3D(Basis.from_scale(Vector3.ONE * SIZE / BIG * BellMeshes.BIGGER), RINGER_AT + Vector3(0, -1.1 * (1.0 - (t - 0.35) / 0.65), -0.9 * (1.0 - t)))
			cast.place(climb, him)
			cast.bar("rope", rope_top, him * BellMeshes.grip(climb), 0.10)
		return
	if over:
		return
	var key: String = BellMeshes.STAND_IN.get(how[0], how[0])
	var hang := Vector3(0.12 * sin(floorf(clock * 6.0)), float(how[1]), 0)
	var squash: Vector3 = how[2] if not UiKit.reduce_motion() else Vector3.ONE
	var out := _ringer_out(how[0])
	# Drawn larger than the Church's people, so that he is found on the cart.
	var him_xf := xf * Transform3D(Basis.IDENTITY, RINGER_AT + hang) * out * Transform3D(Basis.from_scale(Vector3.ONE * SIZE / BIG * BellMeshes.BIGGER) * Basis.from_scale(squash), Vector3.ZERO)
	cast.place(key, him_xf, s.infection.flashing(Run.now_ms()))
	cast.bar("rope", rope_top, him_xf * BellMeshes.grip(key), 0.10)


func _draw_fallen() -> void:
	var side := _down_dir.cross(Vector3.UP).normalized()
	var r := 1.45 * BIG
	var turned := floorf(minf(_rolling, ROLL_TIME) * 8.0) / 8.0 * 3.2
	var land := clampf((_fell - 0.75) / 0.2, 0.0, 1.0)
	# Lying on its flank, mouth to one side, rolling about its own length.
	var lying := Basis(side, Vector3.UP, side.cross(Vector3.UP)) * Basis(Vector3.BACK, PI * 0.5)
	var spin := Basis(side, -turned)
	var xf := Transform3D(Basis(Vector3.RIGHT, -0.2) * spin * lying * Basis.from_scale(Vector3.ONE * BIG), _down + Vector3(0, lerpf(3.0, r, land), 0) + side * 1.4 * BIG)
	cast.place("bell_split", xf)
	if _clanged:
		# Who died (beta 4): the ringer, thrown out of its mouth where it came to rest, on his
		# face on the stones (bell_meshes.gd `ringer_fallen`; the feast draws `ringer_half_eaten`
		# in its place).
		# Beside its lip, on the side of it towards the page, where the lying bell (drawn up off
		# the stones) does not cover him; thrown out away from it.
		var by := side.cross(Vector3.UP).normalized()
		if by.z < 0.0:
			by = -by
		var at := _down + side * (4.0 * BIG) + by * 3.4
		cast.place("ringer_fallen", stand(Vector3(at.x, 0.0, at.z), atan2(by.x, by.z), SIZE * BellMeshes.BIGGER))
