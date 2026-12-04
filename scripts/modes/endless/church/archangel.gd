extends "res://scripts/modes/endless/church/encounter.gd"
## The Archangel. Six wings from one side of the page to the other, every one of
## them looking. Its two Wards close the heart. Between them it can be bitten, and each phase ends what it
## does with one thing that costs it: the sword driven into the street, the light
## spent. Then it is down among the rats, its face bare, and can be eaten.
##   I   the sword sweeps the streets, feathers fall and are called back; the
##       last stroke is driven into the ground and holds it there
##   II  its wheel burns round it; it judges the town: the page goes white but
##       for the shadow of its wings, and it sinks down spent
##   III its halo breaks, and it does all of that faster

const Seraph := preload("res://scripts/modes/endless/church/seraph.gd")
const Wings := preload("res://scripts/modes/endless/church/wings.gd")
const REACH := 23.0
const HOLE := 3.0               # close in under its arm nothing burns
const GUARD := 0.15
const PACE := 5.0
const FEATHERS := 13
const DYING := 7.0
const TICK := 1.0 / 12.0
const WARD := 3.4
const HALO := 3.4

enum { DESCEND, IDLE, SWEEP_WARN, SWEEP, STRIKE_WARN, STRIKE, RAIN, RECALL, WHEEL_WARN, WHEEL, JUDGE_WARN, JUDGE, OPEN, SHIFT, DIE }

const PLANS := [["sweep", "rain", "sweep", "strike"], ["wheel", "rain", "judge"], ["sweep", "sweep", "rain", "strike", "wheel", "judge"]]


class Quill extends RefCounted:
	## A feather that falls, stands in the street, and is called back.
	var at := Vector3.ZERO
	var t := 0.0
	var landed := false
	var patch: Light.Patch
	var lane: Light.Patch
	var gone := false
	var lean := 0.0


var heart: Soul
var state := DESCEND
var left := 4.4
var phase := 0
var plan: Array = []
var openings := 0
var strokes := 0
var base_at := Vector3.ZERO     # the street under it
var hover := 16.0               # how far up the page it hangs, metres
var want_hover := 2.0
var body := "hover0"
var quills: Array[Quill] = []
var patch: Light.Patch
var blade: Light.Patch
var blaze: Light.Patch
var flank := 1.0
var aim := 0.0                  # angle on the ground
var swept := 0.0
var half := 0.95
var shelters: Array = []
var wide: Array = Wings.WIDE.fold.duplicate()
var upper: Array = Wings.UPPER.veil.duplicate()
var lower: Array = Wings.LOWER.veil.duplicate()
var want_wide := "fold"
var want_upper := "veil"
var want_lower := "veil"
var eyes := 0.0                 # how many of them are open, 0..1
var shed := 0.0
var sword_out := true
var halo_broken := -1.0
var blank := false
var plane: Node                 # its own cast, flat to the page
var _quota := 0.0
var _tick := -1.0
var _ticks := 0
var _struck := 0.0
var _announced := false
var _stood := false
var _sunk := 0.0


func begin() -> void:
	add_to_group("archangel")
	heart = add_soul("archangel", GUARD)
	heart.infection.cleanse_rate = 0.4
	heart.infection.bitten.connect(func(_c: float) -> void: _struck = 0.1)
	plane = church.seraph
	var at: Vector3 = position
	var free: Vector2 = colony.nav.resolve_xy(Vector2(at.x, at.z))
	position = Vector3(free.x, 0, free.y)
	base_at = position
	plan = PLANS[0].duplicate()
	blaze = light.open(Light.ROUND, position, Vector3.RIGHT, Vector2(0.6, 0))
	blaze.burn()


func step(delta: float) -> void:
	left -= delta
	_struck = maxf(0.0, _struck - delta)
	if halo_broken >= 0.0:
		halo_broken += delta
	_step_quills(delta)
	if state == DIE:
		_die(delta)
		return
	match state:
		DESCEND:
			_descend(delta)
		IDLE:
			_drift(delta)
			if left <= 0.0:
				_next()
		SWEEP_WARN:
			patch.warn(1.0 - left / _warn_time())
			_sector_zones(maxf(0.05, left))
			if left <= 0.0:
				_sweep()
		SWEEP:
			_step_sweep(delta)
		STRIKE_WARN:
			if left > 0.45:
				aim = lerp_angle(aim, _lead_angle(), 1.0 - exp(-5.0 * delta))
				patch.put(position, _dir(aim), Vector2(REACH, 1.7))
			patch.warn(1.0 - left / _warn_time())
			danger_lane(position + _dir(aim) * 1.0, _dir(aim), REACH, 1.7, maxf(0.05, left))
			if left <= 0.0:
				_strike()
		STRIKE:
			if left <= 0.0:
				_open(6.4)
		RAIN:
			if left <= 0.0:
				_recall()
		RECALL:
			if left <= 0.0:
				_rest(0.9)
		WHEEL_WARN:
			patch.put(position, _dir(aim))
			patch.warn(1.0 - left / (1.5 / haste()))
			_wheel_zones(maxf(0.05, left))
			if left <= 0.0:
				state = WHEEL
				left = 4.6
				_quota = float(share(0.18, 3))
				patch.burn()
				shake(0.5)
		WHEEL:
			aim += flank * (0.42 if left > 2.2 else -0.42) * haste() * delta
			patch.put(position, _dir(aim))
			_wheel_zones(0.15)
			_burn(delta, 4.6)
			if left <= 0.0:
				_let_go()
				_rest(1.0)
		JUDGE_WARN:
			patch.cover(crowd.view)
			patch.warn(1.0 - left / _judge_time())
			if left <= 0.0:
				_judge()
		JUDGE:
			patch.cover(crowd.view)
			_burn(delta, 1.5)
			if left <= 0.0:
				_let_go()
				_open(6.6)
		OPEN:
			if left <= 0.0:
				_rise()
		SHIFT:
			_drift(delta * 0.4)
			if left <= 0.0:
				_rest(0.5)
	hover = lerpf(hover, want_hover, 1.0 - exp(-3.2 * delta))
	heart.global_position = base_at


# ------------------------------------------------------------------ how it moves
func _descend(_delta: float) -> void:
	want_hover = 13.0 if left > 3.4 else 2.4
	want_wide = "fold" if left > 1.7 else "spread"
	want_upper = "veil"
	want_lower = "veil"
	var open := 4.4 - left
	blaze.put(position, Vector3.RIGHT, Vector2(minf(5.5, 0.6 + open * 2.0), 0))
	if fmod(clock, 0.12) < 0.02:
		church.bits.toss("feather", position + Vector3(dice.randf_range(-9, 9), 8.0, dice.randf_range(-8, 2)), Vector3(dice.randf_range(-1, 1), -2.4, dice.randf_range(-0.6, 0.6)), 2.6, dice.randf_range(1.4, 2.8), dice.randf_range(-1.4, 1.4), 0.0)
	if not _announced and left < 1.6:
		# The wings open, and the town is under them.
		_announced = true
		body = "call"
		shake(0.9)
		GameFeel.hitstop(get_tree(), 0.14, 0.08, 2)
		colony.knockback_rats_in_circle(position, 7.0, 9.0, false, 0.0)
		crowd.rout(12.0)
		for k in 26:
			church.bits.spear(position + Vector3(0, 0.5, 0), TAU * k / 26, dice.randf_range(8.0, 15.0), dice.randf_range(0.3, 0.55))
	eyes = clampf((1.5 - left) / 1.2, 0.0, 1.0)
	if left <= 0.0:
		blaze.close()
		blaze = null
		_rest(0.8)


## It keeps up the page from the Lead Rat, where all of it can be seen.
func _drift(delta: float) -> void:
	keep_up()
	var to: Vector3 = lead.global_position + Vector3(2.5 * sin(clock * 0.5), 0, -1.0)
	var off := to - position
	off.y = 0.0
	var far := off.length()
	if far > 3.2:
		var step_to := position + off / far * minf(far - 2.4, (PACE + maxf(0.0, far - 8.0)) * haste() * delta)
		var walkable: Vector2 = colony.nav.resolve_xy(Vector2(step_to.x, step_to.z))
		position = Vector3(walkable.x, 0, walkable.y)
	base_at = position
	want_hover = 1.4 + 0.22 * sin(clock * 1.6)
	body = "hover0" if frame(clock, 2.0, 2) else "hover1"
	want_wide = "high" if frame(clock, 0.9, 2) else "half"
	want_upper = "veil"
	want_lower = "veil"
	eyes = minf(1.0, eyes + delta * 1.4)


func _rest(time: float) -> void:
	state = IDLE
	left = time / haste() * (0.7 if phase == 2 else 1.0)
	sword_out = true


func _next() -> void:
	if plan.is_empty():
		plan = PLANS[phase].duplicate()
	strokes += 1
	if to_lead().length() < 16.0:
		crowd.rout(12.0)
	match String(plan.pop_front()):
		"sweep":
			_aim_sweep()
		"strike":
			_aim_strike()
		"rain":
			_rain()
		"wheel":
			_aim_wheel()
		"judge":
			_aim_judge()


func _lead_angle() -> float:
	var off := to_lead()
	return atan2(off.z, off.x)


func _dir(a: float) -> Vector3:
	return Vector3(cos(a), 0, sin(a))


func _warn_time() -> float:
	return [1.5, 1.4, 1.1][phase] / haste()


# ------------------------------------------------------------------ the sword
func _aim_sweep() -> void:
	state = SWEEP_WARN
	left = _warn_time()
	aim = _lead_angle()
	flank = -flank
	half = 0.92
	body = "right" if flank > 0.0 else "left"
	want_wide = "high"
	patch = light.open(Light.CONE, position, _dir(aim), Vector2(REACH, half), 4)
	patch.hole(HOLE)


func _sector_zones(when: float) -> void:
	for r: float in [5.2, 9.0, 13.5]:
		for k in 3:
			danger(position + _dir(aim + (k - 1) * half * 0.62) * r, r * 0.30, when)


func _sweep() -> void:
	state = SWEEP
	left = 0.62 / haste()
	swept = 0.0
	_quota = float(share(0.14, 3))
	blade = light.open(Light.LANE, position, _dir(aim - flank * half), Vector2(REACH, 1.2), 4)
	blade.burn()
	want_wide = "low"
	shake(0.5)


func _edge(t: float) -> float:
	return aim + flank * half * (2.0 * t - 1.0)


func _step_sweep(delta: float) -> void:
	var total := 0.62 / haste()
	var was := swept
	swept = clampf(1.0 - left / total, 0.0, 1.0)
	var a := _edge(swept)
	blade.put(position, _dir(a), Vector2(REACH, 1.2))
	# What it has not come to yet is still warned of.
	var rest := half * (1.0 - swept)
	patch.put(position, _dir(_edge(swept) + flank * rest), Vector2(REACH, maxf(0.02, rest)))
	body = "right" if cos(a) < 0.0 else "left"
	var from := minf(_edge(was), a) - 0.05
	var to := maxf(_edge(was), a) + 0.05
	var mid := (from + to) * 0.5
	var arc := (to - from) * 0.5 + 0.03
	var in_arc := func(p: Vector3) -> bool:
		var x := p.x - position.x
		var z := p.z - position.z
		var r2 := x * x + z * z
		return r2 > HOLE * HOLE and r2 < REACH * REACH and absf(angle_difference(mid, atan2(z, x))) < arc
	_quota -= sear(in_arc, ceili(minf(_quota, 1.0 + _quota * 0.22)), 1.5)
	bless(in_arc, 10.0, 6)
	colony.sweep_rats_in_arc(position, _dir(mid), REACH * 0.8, arc, 0.0, 7.0, 0.0)
	if fmod(clock, 0.05) < delta:
		church.bits.spear(position + _dir(a) * dice.randf_range(5, 14), a + flank * 1.2, 3.0, 0.2)
	if left <= 0.0:
		blade.close()
		blade = null
		patch.close()
		patch = null
		if crowd.in_sight(position + _dir(a) * 9.0, 0.0):
			InkEffects.mark(get_tree(), &"crack", position + _dir(aim) * 9.0, aim, 7.0, 20.0)
		_rest(0.75)


func _aim_strike() -> void:
	state = STRIKE_WARN
	left = _warn_time()
	aim = _lead_angle()
	body = "raise"
	want_wide = "high"
	want_upper = "open"
	patch = light.open(Light.LANE, position, _dir(aim), Vector2(REACH, 1.7), 4)


func _strike() -> void:
	state = STRIKE
	left = 0.55
	body = "down"
	want_wide = "spread"
	_quota = float(share(0.12, 3))
	patch.burn()
	var dir := _dir(aim)
	var lane := func(p: Vector3) -> bool:
		var x := p.x - position.x
		var z := p.z - position.z
		var u := x * dir.x + z * dir.z
		return u > 0.4 and u < REACH and absf(z * dir.x - x * dir.z) < 1.7
	game.squares.fell(game, lane)
	_quota -= sear(lane, int(_quota), 2.0)
	for k in 5:
		colony.knockback_rats_in_circle(position + dir * (3.0 + 4.0 * k), 2.6, 8.0, false, 0.0)
		church.bits.spear(position + dir * (2.0 + 4.0 * k), aim + PI * 0.5, 4.0, 0.3)
		church.bits.spear(position + dir * (2.0 + 4.0 * k), aim - PI * 0.5, 4.0, 0.3)
		InkEffects.mark(get_tree(), &"crack", position + dir * (3.0 + 4.0 * k), aim, 3.4, 20.0)
	shake(1.0)
	GameFeel.hitstop(get_tree(), 0.12, 0.08, 2)
	var gone := patch
	patch = null
	get_tree().create_timer(0.5, false).timeout.connect(gone.close)


# ------------------------------------------------------------------ feathers
func _rain() -> void:
	state = RAIN
	body = "call"
	want_wide = "spread"
	var n := FEATHERS + 2 * phase + 2 * pilgrimage
	var spots: Array[Vector3] = []
	for k in mini(n, 18):
		for attempt in 8:
			var at: Vector3 = lead.global_position + (lead.velocity as Vector3).limit_length(6.0) * 0.6
			if k > 0:
				var a := dice.randf() * TAU
				at += Vector3(cos(a), 0, sin(a)) * dice.randf_range(2.4, 11.0)
			at.y = 0.0
			var ok := true
			for s in spots:
				ok = ok and s.distance_to(at) > 2.5
			if ok:
				spots.append(at)
				var q := Quill.new()
				q.at = at
				q.t = -(1.25 / haste() + 0.09 * k)
				q.lean = dice.randf_range(-0.3, 0.3)
				q.patch = light.open(Light.ROUND, at, Vector3.RIGHT, Vector2(1.25, 0), 4)
				quills.append(q)
				break
	left = 1.25 / haste() + 0.09 * n + 0.5


func _step_quills(_delta: float) -> void:
	for i in range(quills.size() - 1, -1, -1):
		var q := quills[i]
		q.t += _delta
		if not q.landed:
			if q.patch:
				q.patch.warn(1.0 + q.t / 1.4)
			danger(q.at, 1.25, maxf(0.05, -q.t))
			if q.t >= 0.0:
				q.landed = true
				q.patch.burn()
				var gone := q.patch
				q.patch = null
				get_tree().create_timer(0.16, false).timeout.connect(gone.close)
				var near := func(p: Vector3) -> bool: return Vector2(p.x - q.at.x, p.z - q.at.z).length_squared() < 1.6
				sear(near, share(0.014, 1), 1.0)
				colony.knockback_rats_in_circle(q.at, 2.4, 6.0, false, 0.0)
				shake(0.14)
				church.bits.toss("puff2", q.at, Vector3(0, 0.4, 0), 0.5, 1.5, 0.0)
		elif q.t > 9.0 or q.gone:
			if q.lane:
				q.lane.close()
			quills.remove_at(i)


## They go back to it, each along the way between, through whatever stands there.
func _recall() -> void:
	state = RECALL
	body = "curse"
	want_wide = "ward"
	var wait := 1.15 / haste()
	left = wait + 0.55
	for q in quills:
		if not q.landed:
			continue
		var off := position - q.at
		off.y = 0.0
		if off.length() < 2.0:
			q.gone = true
			continue
		q.lane = light.open(Light.LANE, q.at, off.normalized(), Vector2(off.length(), 0.5), 4)
	var tw := create_tween()
	tw.tween_method(_warn_lanes, 0.0, 1.0, wait)
	tw.tween_callback(_fly_back)


func _warn_lanes(t: float) -> void:
	for q in quills:
		if q.lane:
			q.lane.warn(t)
			var off := position - q.at
			off.y = 0.0
			if _zone_count < ZONES - 4:
				danger_lane(q.at, off.normalized(), minf(off.length(), 9.0), 0.8, maxf(0.05, 1.0 - t))


func _fly_back() -> void:
	if state == DIE:
		return
	for q in quills:
		if q.lane == null:
			continue
		q.lane.burn()
		var off := position - q.at
		off.y = 0.0
		var dir := off.normalized()
		var long := off.length()
		var at := q.at
		var lane := func(p: Vector3) -> bool:
			var x := p.x - at.x
			var z := p.z - at.z
			var u := x * dir.x + z * dir.z
			return u > -0.4 and u < long and absf(z * dir.x - x * dir.z) < 0.6
		sear(lane, share(0.012, 1), 1.0)
		q.t = 100.0
		for k in 3:
			church.bits.toss("feather", q.at.lerp(position, k * 0.2) + Vector3(0, 1.0, 0), off * 2.2 + Vector3(0, 6, 0), 0.4, 2.4, 0.0, 0.0)
		var gone := q.lane
		q.lane = null
		get_tree().create_timer(0.28, false).timeout.connect(gone.close)
	shake(0.5)


# ------------------------------------------------------------------ the wheel
func _aim_wheel() -> void:
	state = WHEEL_WARN
	left = 1.5 / haste()
	flank = 1.0 if dice.randf() < 0.5 else -1.0
	aim = _lead_angle() + PI / 5.0
	body = "curse"
	want_wide = "spread"
	patch = light.open(Light.CONE, position, _dir(aim), Vector2(REACH, 0.2), 4)
	patch.hole(HOLE)
	patch.gaps(5, [])


func _wheel_zones(when: float) -> void:
	for k in 5:
		for r: float in [4.6, 7.4, 11.0]:
			danger(position + _dir(aim + TAU * k / 5) * r, maxf(1.0, r * 0.2), when)


func _in_wheel(p: Vector3) -> bool:
	var x := p.x - position.x
	var z := p.z - position.z
	var r2 := x * x + z * z
	if r2 < HOLE * HOLE or r2 > REACH * REACH:
		return false
	return absf(fposmod(atan2(z, x) - aim + PI / 5.0, TAU / 5.0) - PI / 5.0) < 0.2


# ------------------------------------------------------------------ judgement
func _judge_time() -> float:
	return (3.4 if phase == 1 else 2.8) / (1.0 + 0.07 * pilgrimage)


func _aim_judge() -> void:
	state = JUDGE_WARN
	left = _judge_time()
	body = "call"
	want_wide = "high"
	want_upper = "veil"
	shelters = []
	# In the shadow of its own wings: one to each side, and never under it.
	var n := 3 if phase == 1 else 2
	var spin := dice.randf() * TAU
	for k in 40:
		if shelters.size() >= n:
			break
		var a := spin + TAU * k / 7.3
		var at: Vector3 = lead.global_position + Vector3(cos(a), 0, sin(a)) * dice.randf_range(4.0, 8.0 + k * 0.05)
		if colony.nav.is_blocked_xy(at.x, at.z) or at.distance_to(position) < 5.0:
			continue
		var ok := true
		for s: Vector4 in shelters:
			ok = ok and Vector2(s.x - at.x, s.y - at.z).length() > 8.0
		if ok:
			shelters.append(Vector4(at.x, at.z, 3.5, 2.7))
	var refuge := raid.Cast.reachable(game, lead.global_position, spin, 4.0)
	shelters.push_front(Vector4(refuge.x, refuge.z, 3.5, 2.7))
	shelters.resize(mini(shelters.size(), 4))
	patch = light.open(Light.JUDGE, position, Vector3.RIGHT, Vector2(60, 0), 4)
	patch.gaps(shelters.size(), shelters)


func _judge() -> void:
	state = JUDGE
	left = 1.5
	want_wide = "low"
	_quota = float(share(0.22, 4))
	if UiKit.reduce_motion() or Settings.effects_level == 0:
		patch.warn(1.0)
	else:
		patch.burn()
		shake(1.0)


func _judged(p: Vector3) -> bool:
	for s: Vector4 in shelters:
		var x := (p.x - s.x) / s.z
		var z := (p.z - s.y) / s.w
		if x * x + z * z < 1.15:
			return false
	return Vector2(p.x - position.x, p.z - position.z).length() < 34.0


func _burn(delta: float, total: float) -> void:
	_sear_t -= delta
	if _sear_t > 0.0:
		return
	_sear_t = 0.15
	var inside := burns
	_quota -= sear(inside, ceili(minf(_quota, 1.0 + _quota * 0.3 / maxf(0.3, total * 0.4))), 2.0 if state == JUDGE else 1.0, 3.0 if state == JUDGE else 0.9)
	bless(inside, 12.0)


func burns(p: Vector3) -> bool:
	match state:
		WHEEL, WHEEL_WARN:
			return _in_wheel(p)
		JUDGE, JUDGE_WARN:
			return _judged(p)
		SWEEP, SWEEP_WARN:
			var off := p - position
			return Vector2(off.x, off.z).length() > HOLE and absf(angle_difference(aim, atan2(off.z, off.x))) < half + 0.1
		STRIKE_WARN, STRIKE:
			var off := p - position
			var u := off.x * cos(aim) + off.z * sin(aim)
			return u > 0.0 and absf(off.z * cos(aim) - off.x * sin(aim)) < 2.0
	for q in quills:
		if not q.landed and Vector2(p.x - q.at.x, p.z - q.at.z).length() < 1.5:
			return true
	return false


func _let_go() -> void:
	for p: Light.Patch in [patch, blade, blaze]:
		if p:
			p.close()
	patch = null
	blade = null
	blaze = null


# ------------------------------------------------------------------ open
func _open(time: float) -> void:
	state = OPEN
	left = time
	openings += 1
	eyes = 0.0
	want_hover = 0.5
	body = "kneel0"
	want_wide = "slack"
	want_upper = "open"
	want_lower = "open"
	sword_out = false
	var free: Vector2 = colony.nav.resolve_xy(Vector2(position.x, position.z))
	base_at = Vector3(free.x, 0, free.y)
	position = base_at
	shake(0.5)


func _rise() -> void:
	# It throws them off, and they live.
	colony.knockback_rats_in_circle(base_at, 5.0, 10.0, false, 0.0)
	for k in 14:
		church.bits.spear(base_at + Vector3(0, 0.4, 0), TAU * k / 14, 5.5, 0.3)
	shake(0.4)
	_rest(0.8)


func raid_open() -> bool:
	return state == OPEN


func raid_meter() -> InfectionComponent:
	return heart.infection


func raid_pose(warded: bool) -> void:
	if not warded:
		_open(4.0)
		hover = want_hover
		return
	hover = 2.0
	var n := raid.phase
	if over:
		return
	_let_go()
	for q in quills:
		for p: Light.Patch in [q.patch, q.lane]:
			if p:
				p.close()
	quills.clear()
	if heart:
		heart.global_position = position
	phase = mini(n, 2)
	plan = PLANS[phase].duplicate()
	state = SHIFT
	left = WARD
	body = "struck0"
	eyes = 0.0
	want_wide = "spread"
	want_upper = "open"
	want_lower = "open"
	colony.knockback_rats_in_circle(position, 9.0, 12.0, false, 0.0)
	shake(1.0)
	var ring := light.open(Light.RING, position, Vector3.RIGHT, Vector2(1, 0.7), 4)
	ring.gaps(0, [])
	ring.burn()
	var from := position
	var tw := create_tween()
	tw.tween_method(func(r: float) -> void: ring.put(from, Vector3.RIGHT, Vector2(r, 0.7)), 1.0, 26.0, 0.9)
	tw.tween_callback(ring.close)
	_feathers_off(26)
	if phase == 2:
		halo_broken = 0.0


func raid_resume() -> void:
	_rise()


func _feathers_off(n: int) -> void:
	for k in n:
		church.bits.toss("feather", position + Vector3(dice.randf_range(-11, 11), dice.randf_range(3, 9), dice.randf_range(-7, 0)), Vector3(dice.randf_range(-4, 4), dice.randf_range(0, 4), dice.randf_range(-1, 2)), dice.randf_range(1.8, 3.4), dice.randf_range(1.2, 3.0), dice.randf_range(-3, 3), 0.12)


# ------------------------------------------------------------------ for the bot
func bait() -> Vector3:
	var here := lead.global_position
	match state:
		JUDGE_WARN, JUDGE:
			var best := here
			var least := INF
			for s: Vector4 in shelters:
				var at := Vector3(s.x, 0, s.y)
				if at.distance_to(here) < least and raid.Cast.clear_walk(game, here, at):
					least = at.distance_to(here)
					best = at
			return best
		SWEEP_WARN, SWEEP, WHEEL_WARN, WHEEL:
			return position + (here - position).normalized() * 2.0
		STRIKE_WARN, STRIKE:
			var side := _dir(aim + PI * 0.5)
			return position + side * (3.0 if (here - position).dot(side) >= 0.0 else -3.0)
		RAIN, RECALL:
			# Move between the landing marks. On recall, the lit paths converge
			# on the angel, so stay on the far side of the nearest feather.
			var best := here
			var best_clearance := -INF
			for i in 12:
				var at := here + _dir(TAU * i / 12) * 2.8
				if colony.nav.is_blocked_xy(at.x, at.z):
					continue
				var clearance := 5.0
				for q in quills:
					if state == RAIN and not q.landed:
						clearance = minf(clearance, at.distance_to(q.at))
					elif state == RECALL and q.lane:
						var near := Geometry3D.get_closest_point_to_segment(at, q.at, position)
						clearance = minf(clearance, at.distance_to(near))
				clearance -= at.distance_to(position) * 0.04
				if clearance > best_clearance:
					best_clearance = clearance
					best = at
			return best
		OPEN:
			return base_at
	return here


func hush() -> void:
	_let_go()
	for q in quills:
		for p: Light.Patch in [q.patch, q.lane]:
			if p:
				p.close()
	quills.clear()


# ------------------------------------------------------------------ its death
func lost(s: Soul) -> void:
	if s != heart:
		return
	souls.erase(s)
	hush()
	state = DIE
	left = DYING
	fall()
	_tick = -1.0
	body = "struck0"
	eyes = 0.0
	want_wide = "high"
	want_upper = "open"
	want_lower = "open"
	want_hover = 3.4
	GameFeel.hitstop(get_tree(), 0.5, 0.05, 2)
	shake(1.0)
	_feathers_off(20)


## The last flight feathers come away from the tips towards the shoulders.
func _moult() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or DisplayServer.get_name() == "headless":
		return
	var screen := get_viewport().get_visible_rect().size
	var long: float = cam.size * screen.aspect() * 0.53 / plane.global_basis.y.length()
	for side: float in [-1.0, 1.0]:
		var root := Wings.along(wide, long, clampf(1.0 - shed + dice.randf_range(-0.1, 0.1), 0.0, 1.0))
		var at: Vector3 = plane.to_global(Vector3(side * (0.62 + root.x), _shoulder() + root.y, 0.0))
		church.bits.toss("feather", at, Vector3(side * dice.randf_range(1.4, 3.5), 1.0, 1.8), 3.1, dice.randf_range(2.4, 3.7), side * 0.75, 0.18)


func _die(delta: float) -> void:
	var t := DYING - left
	hover = lerpf(hover, want_hover, 1.0 - exp(-2.0 * delta))
	if t < 0.7:
		body = "struck0" if frame(t, 8.0, 2) else "struck1"
	elif t < 3.3:
		body = "die"
		want_wide = "spread"
		want_upper = "slack"
		shed = clampf((t - 0.7) / 2.3, 0.0, 1.0)
		if fmod(t, 0.08) < delta:
			_moult()
			church.bits.spear(position + Vector3(0, 2.5, -2.0), dice.randf() * TAU, 5.0 + t * 4.0, 0.25)
		if fmod(t, 0.3) < delta:
			shake(0.25 + 0.2 * t)
	elif t < 4.1:
		if patch == null and not blank and not UiKit.reduce_motion() and Settings.effects_level > 0:
			# The page forgets the town for a breath.
			blank = true
			patch = light.open(Light.JUDGE, position, Vector3.RIGHT, Vector2(60, 0), 0)
			patch.gaps(0, [])
			patch.burn()
			GameFeel.hitstop(get_tree(), 0.3, 0.05, 2)
		if patch:
			patch.cover(crowd.view)
	elif not _stood:
		_stood = true
		_let_go()
		burst(position, 9.0, 34, 26)
		crowd.rout(40.0)
		colony.knockback_rats_in_circle(position, 7.0, 9.0, false, 0.0)
		for k in 5:
			InkEffects.mark(get_tree(), &"crack", position + Vector3(cos(k * 1.3), 0, sin(k * 1.3)) * 2.4, k, 8.0, 30.0)
		_feathers_off(40)
	if left <= 0.0 and not done and not game.picker.visible and not game.awakening.playing() and not game.announce.playing():
		done = true
		church.won()


# ------------------------------------------------------------------ drawn
func draw() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or plane == null:
		return
	var b := cam.global_basis
	# Small on a small page and large on a large one, but never less than huge.
	var size := clampf(cam.size / 31.0, 0.52, 1.52)
	_sink_to_page(cam, size, b)
	var flat := Transform3D(b.scaled_local(Vector3.ONE * size), position + b.y * (hover - _sunk) + b.z * 0.6)
	plane.global_transform = flat
	plane.lead_at(lead.global_position)
	light.behind(plane, 0.0 if _stood else 200.0)
	if clock - _tick < TICK and _tick >= 0.0:
		return
	_tick = clock
	_ticks += 1
	plane.start()
	_pose_wings(cam, size)
	_pose_body(flat)
	plane.finish()


## Only the drawing: it hangs so low that the whole head stays on the page. What it
## hits is on the ground and stays there.
func _sink_to_page(cam: Camera3D, size: float, b: Basis) -> void:
	var want := 0.0
	if not (_stood or state == DESCEND and not _announced):
		var key: String = body if bearing() == "" else bearing()
		var top := (position - cam.global_position).dot(b.y) + hover + (Seraph.head_at(key).y + 4.5) * size
		want = clampf(top - cam.size * 0.5, 0.0, 11.0 * size)
	_sunk = lerpf(_sunk, want, 0.18) if absf(want - _sunk) > 0.05 else want


func _pose_wings(cam: Camera3D, size: float) -> void:
	var quick := 0.5 if state in [SWEEP, STRIKE, SHIFT] or state == DESCEND and _announced else 0.24
	var spent := bearing() == "exhausted"
	wide = Wings.towards(wide, Wings.WIDE["low" if spent else want_wide], quick)
	upper = Wings.towards(upper, Wings.UPPER["slack" if spent else want_upper], 0.3)
	lower = Wings.towards(lower, Wings.LOWER["slack" if spent else want_lower], 0.3)
	if _stood:
		return
	var shown := cam.get_viewport().get_visible_rect().size
	var across := cam.size * shown.x / maxf(1.0, shown.y) / size
	var shoulder := Vector2(0.62, _shoulder())
	# To the edge of the page and past it.
	var long := across * 0.53
	for f: float in [-1.0, 1.0]:
		var n := 3 + int(f)
		Wings.shadow(plane, shoulder + Vector2(0.0, 0.6), f, long, wide, -3.1, _ticks, shed, n)
		Wings.lay(plane, shoulder + Vector2(0.0, 0.2), f, long, wide, -2.5, 0.62, _ticks, shed, n)
		Wings.lay(plane, shoulder + Vector2(-0.1, 0.4), f, 5.4, upper, -1.95, 0.92, _ticks, shed, n + 8)
		var under := want_lower == "veil"
		Wings.lay(plane, Vector2(0.95 if under else 0.45, _shoulder() - 2.0), f, 5.0, lower, 1.3 if under else -1.95, 0.92, _ticks, shed, n + 18)
		_eyes_of(Wings.eyes(shoulder + Vector2(0.0, 0.2), f, long, wide, 0.62, _ticks, n), -2.0, n)
		_eyes_of(Wings.eyes(shoulder + Vector2(-0.1, 0.4), f, 5.4, upper, 0.92, _ticks, n + 8), -1.5, n + 30)
		_eyes_of(Wings.eyes(Vector2(0.95 if under else 0.45, _shoulder() - 2.0), f, 5.0, lower, 0.92, _ticks, n + 18), 1.8 if under else -1.5, n + 40)


func _eyes_of(all: Array, z: float, n: int) -> void:
	for i in all.size():
		_eye(Vector3(all[i][0].x, all[i][0].y, z + 0.02 * i), all[i][1], n * 5 + i * 3, all[i][2])


## They open one after another, blink by themselves, are all on the Lead Rat, and shut
## together when a bite goes in.
func _eye(at: Vector3, r: float, n: int, turn := 0.0) -> void:
	if shed > 0.3 + 0.1 * (n % 5):
		return
	var wide_open := state in [WHEEL, JUDGE, WHEEL_WARN]
	var open := (eyes if bearing() != "ward" else 1.0) > (n % 8) / 8.0 and not (_struck > 0.0 and state in [OPEN, SHIFT]) and bearing() != "exhausted" and (n * 7 + _ticks / 2) % 29 != 0
	var basis := Basis(Vector3.BACK, turn)
	plane.place("eye0" if not open else "eye2" if wide_open else "eye1", Transform3D(basis * Basis.from_scale(Vector3(r, r, 1)), at))
	if not open:
		return
	var to: Vector3 = plane.to_local(lead.global_position) - at
	var look := Vector2(to.x, to.y).normalized()
	var iris := r * (0.40 if not wide_open else 0.50)
	plane.place("iris", Transform3D(Basis.from_scale(Vector3(iris, iris, 1)), at + Vector3(look.x * r * 0.34, look.y * r * 0.14, 0.12)))


func _shoulder() -> float:
	return 5.4 if not body.begins_with("kneel") else 3.4


func _pose_body(flat: Transform3D) -> void:
	if _stood:
		_draw_relics(flat)
		return
	var key := body
	if bearing() != "":
		key = bearing()
	elif state == OPEN:
		key = "kneel0" if frame(clock, 1.5, 2) else "kneel1"
		if _struck > 0.0 and _ticks % 5 < 2 and not UiKit.reduce_motion():
			key = "kneel1"
	elif state == SHIFT:
		key = "struck0" if frame(clock, 6.0, 2) else "struck1"
		if left < WARD * 0.5:
			key = "call"
	plane.set_blank(blank)
	plane.place("angel_" + key, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0)))
	_draw_mask(key)
	var head := Seraph.head_at(key) + Vector3(0, 0.1, -2.0)
	if halo_broken < 0.0:
		var turn := floorf(clock * 6.0) * (0.16 if state in [WHEEL, WHEEL_WARN] else 0.045)
		plane.place("halo", Transform3D(Basis(Vector3.BACK, turn) * Basis.from_scale(Vector3(HALO, HALO, 1.0)), head))
		for k in 7:
			var d := Vector2.from_angle(turn + TAU * k / 7)
			_eye(head + Vector3(d.x, d.y, 0.0) * HALO * 0.87 + Vector3(0, 0, 0.2), 0.58, k * 3 + 2, d.angle() + PI * 0.5)
		# The wheel in the wheel.
		for f: float in [-1.0, 1.0]:
			plane.place("hoop", Transform3D(Basis(Vector3.BACK, f * 0.42 + 0.06 * sin(floorf(clock * 6.0) * 0.4)) * Basis.from_scale(Vector3(6.2, 1.5 + 0.5 * sin(floorf(clock * 6.0) * 0.22 + f), 1.0)), head + Vector3(0, -0.4, -0.5 - 0.2 * f)))
	else:
		_draw_halves(head)
	_draw_sword(flat)
	_draw_quills(flat)


## Lids down while it waits and judges; it looks while nothing gets in; and when it
## is down among the rats the face has slipped.
func _draw_mask(key: String) -> void:
	var kind := 1 if eyes > 0.4 or bearing() == "ward" else 0
	if key in ["kneel0", "kneel1", "exhausted", "struck0", "struck1", "die"]:
		kind = 2
	elif state in [DESCEND, JUDGE, JUDGE_WARN]:
		kind = 0
	var askew := 0.0
	var at := Seraph.head_at(key)
	if key == "exhausted":
		askew = 0.42
	elif kind == 2:
		askew = 0.14 if _ticks % 4 < 2 else 0.22
	elif key == "left" or key == "right":
		askew = -0.14 if key == "left" else 0.14
	if state == DIE:
		# It comes off, and falls.
		var t := floorf(clampf(DYING - left - 1.2, 0.0, 2.0) * 12.0) / 12.0
		at += Vector3(0.5 * t, -2.6 * t * t, 0.6)
		askew += 1.1 * t
	if phase == 2 and state != DIE and key != "exhausted":
		# What was under it all the time.
		var wide_open := state in [SWEEP, STRIKE, JUDGE, WHEEL, SHIFT] or _ticks % 14 < 3
		plane.place("maw1" if wide_open else "maw0", Transform3D(Basis.from_scale(Vector3(1.35, 1.35, 1)), at + Vector3(0, -1.55, -0.3)))
		at += Vector3(0.10, 0.50, 0.1)
		askew += 0.09
	plane.place("mask%d" % kind, Transform3D(Basis(Vector3.BACK, askew) * Basis.from_scale(Vector3.ONE * 1.5), at))


func _draw_halves(head: Vector3) -> void:
	for f: float in [-1.0, 1.0]:
		var t := floorf(minf(halo_broken, 3.0) * 12.0) / 12.0
		if halo_broken > 3.0:
			# One half stays, askew, behind its head.
			if f > 0.0:
				plane.place("halo_r", Transform3D(Basis(Vector3.BACK, 0.5) * Basis.from_scale(Vector3(HALO, HALO, 1.0)), head + Vector3(0.3, -0.3, 0)))
			continue
		var fall := 0.0 if f > 0.0 else t * t * 2.4
		plane.place("halo_l" if f < 0.0 else "halo_r", Transform3D(Basis(Vector3.BACK, f * minf(0.5, t) + (t * 1.8 if f < 0.0 else 0.0)) * Basis.from_scale(Vector3(HALO, HALO, 1.0)), head + Vector3(f * minf(0.3, t), -fall, 0)))


func _draw_sword(flat: Transform3D) -> void:
	var key := "sword0" if _ticks % 4 < 2 else "sword1"
	var y := _shoulder()
	if state == DIE:
		# Released by its hand, the sword hangs for a beat, tips and strikes
		# the same spot where the player finds it after the page burns.
		var t := floorf((DYING - left) * 12.0) / 12.0
		var drop := clampf((t - 1.75) / 1.40, 0.0, 1.0)
		drop *= drop
		var grip := Vector3(-2.2, 6.0, 1.5).lerp(Vector3(0, 3.6 - hover + _sunk / plane.global_basis.y.length(), 1.0), drop)
		var angle := lerp_angle(1.86, PI + 0.08, smoothstep(0.35, 2.75, t))
		plane.place(key, Transform3D(Basis(Vector3.BACK, angle) * Basis.from_scale(Vector3(0.9, lerpf(0.82, 0.5, drop), 1)), grip))
		return
	if state == OPEN and openings > 0 and not sword_out:
		# Driven into the street before it, up to the quillons.
		plane.place(key, Transform3D(Basis(Vector3.BACK, PI + 0.06) * Basis.from_scale(Vector3(1.0, 0.42, 1.0)), Vector3(0, y - 0.6, 3.0)))
		return
	if state in [RAIN, RECALL, WHEEL, WHEEL_WARN, JUDGE, JUDGE_WARN, DESCEND, SHIFT, DIE]:
		if state in [RAIN, RECALL, JUDGE_WARN, JUDGE, WHEEL, WHEEL_WARN]:
			# It hangs over its head by itself.
			plane.place(key, Transform3D(Basis(Vector3.BACK, PI) * Basis.from_scale(Vector3(0.78, 0.62, 1)), Vector3(0, y + 7.0 + 0.08 * (_ticks % 3), -0.9)))
		elif state == DESCEND:
			plane.place(key, Transform3D(Basis(Vector3.BACK, PI) * Basis.from_scale(Vector3(0.62, 0.62, 1)), Vector3(0, y - 1.4, 1.4)))
		return
	var hand := Seraph.sword_hand(body) + Vector3.BACK * 0.55
	var angle := PI            # point down before it
	match state:
		SWEEP_WARN:
			angle = _page_angle(aim - flank * half * (1.25 + 0.1 * (_ticks % 2))) - PI * 0.5
		SWEEP:
			angle = _page_angle(_edge(swept)) - PI * 0.5
		STRIKE_WARN:
			angle = -0.93 + 0.035 * (_ticks % 2)
		STRIKE:
			angle = _page_angle(aim) - PI * 0.5
	var long := 1.0 if state in [SWEEP, STRIKE, SWEEP_WARN, STRIKE_WARN] else 0.62
	if state == SWEEP:
		# Where it has just been, cut as two more.
		for k in [1, 2]:
			var was := _page_angle(_edge(clampf(swept - 0.12 * k, 0.0, 1.0))) - PI * 0.5
			plane.place(key, Transform3D(Basis(Vector3.BACK, was) * Basis.from_scale(Vector3(0.7 / k, 1.05, 1.0)), hand - Vector3(0, 0, 0.1 * k)))
	plane.place(key, Transform3D(Basis(Vector3.BACK, angle) * Basis.from_scale(Vector3(1.15, long * 1.1, 1.0)), hand))


## A direction on the ground, as it lies on the page.
func _page_angle(a: float) -> float:
	return atan2(-sin(a) * 0.88, cos(a))


func _draw_quills(flat: Transform3D) -> void:
	var back := flat.affine_inverse()
	for q in quills:
		var fall := clampf(-q.t / 0.42, 0.0, 1.0)
		if not q.landed and q.t < -0.42:
			continue
		var at := back * (q.at + Vector3(0, 0.1, 0)) + Vector3(0, fall * 15.0, 2.0)
		# Point down; what is in the ground is not drawn.
		plane.place("feather1", Transform3D(Basis(Vector3.BACK, q.lean * (1.0 - fall)) * Basis.from_scale(Vector3(3.4, 3.0, 1)), at))


## What is left in the street: the sword, upright, and the wheel.
func _draw_relics(flat: Transform3D) -> void:
	plane.set_blank(false)
	plane.place("sword0", Transform3D(Basis(Vector3.BACK, PI + 0.08) * Basis.from_scale(Vector3(0.9, 0.5, 1)), Vector3(0, 3.6 - hover, 1.0)))
	var t := clampf(DYING - left - 4.1, 0.0, 1.6)
	plane.place("halo_l", Transform3D(Basis(Vector3.BACK, 1.1 + t * 1.5) * Basis.from_scale(Vector3(2.0, 1.2, 1)), Vector3(-2.0 - t * 2.2, 0.6 - hover, 0.5)))
