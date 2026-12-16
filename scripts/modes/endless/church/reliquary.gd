extends "res://scripts/modes/endless/church/encounter.gd"
## The Reliquary: a shrine carried through the streets on two poles. It stops, its
## doors are thrown open and what burns inside goes round the street in three
## arms. The dark between them is safe. Its bearers hold the light up: bite them
## and it sags, their fellows run to take the pole, and when nobody can it falls.

const Meshes := preload("res://scripts/modes/endless/church/reliquary_meshes.gd")
const BEARERS := [Vector3(1.28, 0, 3.35), Vector3(-1.28, 0, 3.35), Vector3(1.28, 0, -3.35), Vector3(-1.28, 0, -3.35)]
const ESCORT := [Vector3(2.0, 0, 5.8), Vector3(-2.0, 0, 5.8), Vector3(1.5, 0, -5.9), Vector3(-1.5, 0, -5.9)]
const POLE := 1.98              # the height of a shoulder
const BIG := 1.72
const PACE := 2.5
const REACH := 16.0 * MARK
const ARMS := 3
const HALF := 0.36 * MARK
const WARN := 1.8
const HEAVE := 1.7
const FLING := 0.55
const HAND_RADIUS := 2.4 * MARK
const DROP_BAND := Vector2(3.5, 1.5) * MARK
const DROP_REST := 1.5
const HAND_REST := 0.8
const Bits := preload("res://scripts/modes/endless/church/bits.gd")
const BLAZE := 5.0
const REST := 3.6
const BEARER_CAP := 17.0
const TAKES := 0.15             # of the Colony, in one blaze
const TURN := 0.46
const LEAD_DAMAGE := 0.75
const GREAT_HALF := 0.34 * MARK        # half-angle of each of the three screen-wide arms
const GREAT_HOLE := 1.8 * MARK         # inner dark ring under the shrine
const GREAT_BURN := 4.4         # seconds to sweep a third of a turn
const GREAT_TURN := TAU / 3.0   # one third of a turn

enum { WALK, OPENING, BLAZING, SHUT, GREAT, HAND, SETDOWN }

var relic := InfectionComponent.new()
var state := WALK
var left := 2.0
var spin := 1.0
var at_angle := 0.0
var blazes := 0
var _turns := 0
var _drop_ready := 0.0
var _flung := false
var _bone: Bits.Bit
var _pool: Light.Patch
var _burn_left := 0.0
var _recovering := OPENING
var poles: Array = [null, null, null, null]
var tilt := Vector2.ZERO        # pitch, roll, of what they still hold up
var _quota := 0.0
var _patch: Light.Patch
var _great_patch: Light.Patch
var _great_angle := 0.0
var _great_spin := 1.0
var _beat := 0.0
var _stepped := 0.0
var _fell := 0.0
var _down := false
var _lie := 1.0


func begin() -> void:
	for k in 4:
		var s := add_soul("bearer", BEARER_CAP, "bald", _out(BEARERS[k]))
		s.post = BEARERS[k]
		poles[k] = s
	for k in 4:
		var s := add_soul("censer" if k < 2 else "candle", BEARER_CAP, "cowl", _out(ESCORT[k]))
		s.post = ESCORT[k]
	for k in mini(4, pilgrimage * 2):
		var s := add_soul("pike", 40.0, "cone", _out(Vector3(3.0 if k % 2 else -3.0, 0, 1.6 - 3.0 * (k / 2))))
		s.post = Vector3(3.0 if k % 2 else -3.0, 0, 1.6 - 3.0 * (k / 2))
	init_great_blow(LEAD_DAMAGE)


func raid_meter() -> InfectionComponent:
	add_child(relic)
	for s in living():
		s.infection.shared_meter = relic
		s.add_to_group("raid_quarry")
	relic.died.connect(fall)
	return relic


func raid_pose(warded: bool) -> void:
	hush()
	state = OPENING if warded else SHUT
	left = 0.5


func raid_resume() -> void:
	state = WALK
	left = REST


func _out(p: Vector3) -> Vector3:
	var yaw := atan2(heading.x, heading.z)
	return position + Basis(Vector3.UP, yaw) * p


func lost(s: Soul) -> void:
	var k := poles.find(s)
	if k >= 0:
		poles[k] = null
		shake(0.22)
		InkEffects.play(get_tree(), &"stomp", _out(BEARERS[k]))


func carried() -> int:
	var n := 0
	for s: Variant in poles:
		n += int(s != null and (s as Soul).global_position.distance_to(_out((s as Soul).post)) < 0.9)
	return n


func attack_reach() -> float:
	return REACH - 4.0


func step(delta: float) -> void:
	if over:
		_come_down(delta)
		return
	if state not in [HAND, SETDOWN] and holy.is_empty():
		keep_up()
	if _pool:
		_step_pool(delta)
	_beat += delta
	var held := carried()
	# An empty pole is taken up by whoever swings a censer or carries a candle.
	for k in 4:
		if poles[k] == null:
			var best: Soul = null
			for s in living():
				if s.role in ["censer", "candle"] and (best == null or s.global_position.distance_to(_out(BEARERS[k])) < best.global_position.distance_to(_out(BEARERS[k]))):
					best = s
			if best:
				best.role = "bearer"
				best.hood = "cowl"
				best.post = BEARERS[k]
				poles[k] = best
	if over:
		return
	var off := attack_point() - position
	match state:
		WALK:
			left -= delta
			var pace := (PACE + (2.6 if off.length() > 24.0 else 0.0)) * haste() * (0.25 + 0.25 * maxf(1.0, held))
			pace = minf(pace, 6.2)
			if held < 2:
				pace = 0.0
			var dir := along(position)
			if off.length() > 3.4 and dir != Vector3.ZERO:
				heading = (heading.lerp(dir, 1.0 - exp(-3.0 * delta))).normalized()
				# A step, and a rest under the weight.
				var push := 1.0 if fmod(_beat, 0.9) < 0.6 else 0.45
				position += dir * pace * push * delta
				_stepped += pace * push * delta
			if great != null and great.ready() and held >= 2:
				_begin_great()
			elif not (great != null and great.film_fast and great.casts == 0) and left <= 0.0 and held >= 2:
				var far := to_lead().length()
				if _turns % 4 == 3 and far <= Holy.SUN.x:
					_sunburst()
				elif far <= 5.0 and clock >= _drop_ready:
					_set_down()
				elif _turns % 3 == 2 and far >= 8.0 and far <= 16.0:
					_hand()
				elif off.length() < attack_reach():
					_open(off)
				if state != WALK:
					_turns += 1
		HAND, SETDOWN:
			_step_heave(delta)
		OPENING:
			left -= delta
			if not _patch:
				if holy.is_empty():
					_shut()
				elif left <= 0.0:
					state = BLAZING
					left = holy.back().burn
				_follow(delta)
				_sway(delta, held)
				return
			_patch.put(position, _dir())
			_patch.warn(1.0 - left / (WARN / haste()))
			_zones_of(maxf(0.05, left))
			if left <= 0.0:
				state = BLAZING
				left = BLAZE
				blazes += 1
				_quota = float(share(TAKES, 3))
				_patch.burn()
				impact(position, 0.45)
		BLAZING:
			if not _patch:
				left -= delta
				if holy.is_empty():
					_shut()
				_follow(delta)
				_sway(delta, held)
				return
			left -= delta
			at_angle += spin * TURN * haste() * delta
			_patch.put(position, _dir())
			_zones_of(0.15)
			_sear_t -= delta
			if _sear_t <= 0.0:
				_sear_t = 0.2
				var most := ceili(minf(_quota, _quota * 0.2 / maxf(0.4, left) + 1.0))
				_quota -= sear(burns, most, LEAD_DAMAGE)
				bless(burns, 14.0)
			if left <= 0.0:
				_shut()
		SHUT:
			left -= delta
			if _patch and left <= DROP_REST - 0.16:
				_patch.close()
				_patch = null
			if left <= 0.0:
				state = WALK
				_recovering = OPENING
				left = REST / haste()
		GREAT:
			_step_great(delta, held)
	if state == BLAZING and held < 2:
		_shut()
	_follow(delta)
	_sway(delta, held)
	if state == HAND and not _flung and 1.0 - left / (HEAVE / haste()) >= FLING:
		_flung = true
		_fling(delta)


func _sunburst() -> void:
	state = OPENING
	cast_holy("sunburst", position, to_lead())
	left = holy.back().warn


func _open(off: Vector3) -> void:
	state = OPENING
	left = WARN / haste()
	spin = 1.0 if dice.randf() < 0.5 else -1.0
	# The Lead Rat stands in a dark between two arms when it opens.
	at_angle = atan2(off.z, off.x) + (0.0 if defence.knot.is_finite() else PI / ARMS)
	_patch = light.open_holy(Light.CONE, position, _dir(), Vector2(REACH, HALF)).cut()
	_patch.gaps(ARMS, [])
	_patch.hole(1.2 * MARK)
	shake(0.15)


func _hand() -> void:
	state = HAND
	left = HEAVE / haste()
	_flung = false
	_patch = light.open_holy(Light.ROUND, lead.global_position, Vector3.RIGHT, Vector2(HAND_RADIUS, 0)).cut()


func _set_down() -> void:
	state = SETDOWN
	left = HEAVE / haste()
	_drop_ready = clock + 8.0
	_patch = light.open_holy(Light.RING, position, Vector3.RIGHT, DROP_BAND).cut()
	_patch.gaps(0, [])


func _step_heave(delta: float) -> void:
	left -= delta
	var t := 1.0 - left / (HEAVE / haste())
	_patch.warn(t)
	if state == HAND:
		danger(_patch.at, HAND_RADIUS, maxf(0.05, left))
	else:
		danger_ring(DROP_BAND, maxf(0.05, left))
	if left > 0.0:
		return
	_patch.burn()
	impact(_patch.at, 0.45)
	_recovering = state
	if state == HAND:
		_bone = null
		_pool = _patch
		_patch = null
		_burn_left = 2.0
		_sear_t = 0.0
		_step_pool(0.0)
		left = HAND_REST
	else:
		sear(_in_drop, -1, LEAD_DAMAGE, 0.9, 1.0)
		InkEffects.play(get_tree(), &"stomp", position)
		left = DROP_REST
	state = SHUT


func _fling_hand() -> Vector3:
	var yaw := atan2(heading.x, heading.z)
	var arm := _arm_transform(_shrine_transform(yaw, shown_now()), yaw)
	# The open palm is 0.46 past the last sleeve bend in Meshes.arm().
	var fling: Array = Meshes.THROWS[Meshes.ARMS["shrine_fling"]]
	var palm: Vector3 = fling[0][-1] + fling[1].normalized() * 0.46
	return arm * (palm * Meshes.ARM_SIZE)


func _fling(delta: float) -> void:
	var hand := _fling_hand()
	# Bits applies gravity before moving. Aim for the locked spot on the last tick.
	var fall := 4.0
	var velocity := (_patch.at - hand) / left + Vector3.UP * (0.5 * Bits.GRAVITY * fall * (left + delta))
	_bone = church.bits.toss("relic", hand, velocity, left, 1.8, 12.0, fall)


func _in_drop(p: Vector3) -> bool:
	return absf(Vector2(p.x - position.x, p.z - position.z).length() - DROP_BAND.x) <= DROP_BAND.y


func _in_pool(p: Vector3) -> bool:
	var off := p - _pool.at
	return off.x * off.x + off.z * off.z <= HAND_RADIUS * HAND_RADIUS


func _step_pool(delta: float) -> void:
	_burn_left -= delta
	if _burn_left <= 0.0:
		_pool.close()
		_pool = null
		return
	danger(_pool.at, HAND_RADIUS, -1.0)
	_sear_t -= delta
	if _sear_t <= 0.0:
		_sear_t = 0.2
		sear(_in_pool, -1, LEAD_DAMAGE)
		bless(_in_pool, 14.0)


func _shut() -> void:
	state = SHUT
	left = 0.5
	if _patch:
		_patch.close()
		_patch = null


func _dir() -> Vector3:
	return Vector3(cos(at_angle), 0, sin(at_angle))


func _great_dir() -> Vector3:
	return Vector3(cos(_great_angle), 0.0, sin(_great_angle))


func _begin_great() -> void:
	if great == null or not great.begin_charge(position, GREAT_BURN):
		return
	state = GREAT
	var off := attack_point() - position
	_great_spin = 1.0 if dice.randf() < 0.5 else -1.0
	_great_angle = atan2(off.z, off.x) + (0.0 if defence.knot.is_finite() else PI / ARMS)
	_great_patch = light.open_holy(Light.CONE, position, _great_dir(), Vector2(great.reach, GREAT_HALF), 4).cut()
	_great_patch.hole(GREAT_HOLE)
	_great_patch.gaps(ARMS, [])
	_great_patch.warn(0.0)
	shake(0.15)


func _step_great(delta: float, held: int) -> void:
	if great == null or held < 2:
		_end_great()
		return
	var ev: String = great.advance(delta)
	if ev == "aborted":
		_end_great()
		return
	if ev == "strike":
		if _great_patch:
			_great_patch.burn()
		for k in 12:
			church.bits.spear(position + Vector3(0.0, 2.6, -1.0), _great_angle + TAU * float(k) / 12.0, 5.2, 0.30)
		great.sear_step(delta, great_contains)
		bless(great_contains, 14.0)
		return
	if ev == "done":
		_end_great()
		return
	if great.charging():
		if _great_patch:
			_great_patch.put(position, _great_dir(), Vector2(great.reach, GREAT_HALF))
			_great_patch.warn(great.charge_progress())
		_great_zones(maxf(0.05, great.charge_left()))
	elif great.striking():
		_great_angle += _great_spin * (GREAT_TURN / GREAT_BURN) * delta
		if _great_patch:
			_great_patch.put(position, _great_dir(), Vector2(great.reach, GREAT_HALF))
		_great_zones(0.15)
		if great.sear_step(delta, great_contains) > 0:
			bless(great_contains, 14.0)


func _end_great() -> void:
	if _great_patch:
		_great_patch.close()
		_great_patch = null
	if great != null and great.active():
		great.cancel()
	if state == GREAT:
		state = SHUT
		left = 0.5


func _great_zones(when: float) -> void:
	var lead_r := clampf(to_lead().length(), 4.0, 28.0)
	var radii: Array[float] = [3.0, 6.5, 11.5, 18.0]
	if lead_r > 18.0:
		radii.append(lead_r)
	for k in ARMS:
		var a := _great_angle + TAU * float(k) / float(ARMS)
		var d := Vector3(cos(a), 0.0, sin(a))
		for r: float in radii:
			danger(position + d * r, minf(5.5, maxf(1.0, r * tan(GREAT_HALF) * 0.95)), when)


func great_contains(p: Vector3) -> bool:
	if great == null or not great.active():
		return false
	var x := p.x - position.x
	var z := p.z - position.z
	var r2 := x * x + z * z
	if r2 > great.reach * great.reach or r2 < GREAT_HOLE * GREAT_HOLE:
		return false
	var a := fposmod(atan2(z, x) - _great_angle + PI / ARMS, TAU / ARMS) - PI / ARMS
	return absf(a) < GREAT_HALF


func _zones_of(when: float) -> void:
	for k in ARMS:
		var a := at_angle + TAU * k / ARMS
		var d := Vector3(cos(a), 0, sin(a))
		for r: float in [2.6, 4.9, 8.0, 12.2, 18.0, 22.0]:
			danger(position + d * r, maxf(0.9, r * tan(HALF) * 0.95), when)


func burns(p: Vector3) -> bool:
	if not holy.is_empty():
		return super.burns(p)
	if state == SETDOWN:
		return _in_drop(p)
	if state == HAND and _patch:
		return Vector2(p.x - _patch.at.x, p.z - _patch.at.z).length() <= HAND_RADIUS
	if _pool:
		return _in_pool(p)
	if state == GREAT and great != null and great.striking():
		return great_contains(p)
	var x := p.x - position.x
	var z := p.z - position.z
	var r2 := x * x + z * z
	if r2 > REACH * REACH or r2 < (1.2 * MARK) ** 2:
		return false
	var a := fposmod(atan2(z, x) - at_angle + PI / ARMS, TAU / ARMS) - PI / ARMS
	return absf(a) < HALF


func bait() -> Vector3:
	if state == GREAT and great != null and great.active():
		var mine := lead.global_position - position
		var a := atan2(mine.z, mine.x)
		var k := roundf((a - _great_angle - PI / ARMS) / (TAU / ARMS))
		a = _great_angle + PI / ARMS + k * TAU / ARMS + _great_spin * 0.16
		return position + Vector3(cos(a), 0.0, sin(a)) * 4.5
	if state == BLAZING or state == OPENING:
		# In behind an arm, close enough to bite.
		var mine := lead.global_position - position
		var a := atan2(mine.z, mine.x)
		var k := roundf((a - at_angle - PI / ARMS) / (TAU / ARMS))
		a = at_angle + PI / ARMS + k * TAU / ARMS + spin * 0.12
		return position + Vector3(cos(a), 0, sin(a)) * 3.0
	var men := living("bearer")
	return men[0].global_position if men.size() else position


func _follow(delta: float) -> void:
	var yaw := atan2(heading.x, heading.z)
	for s in souls:
		if s.dead >= 0.0:
			continue
		var at := _out(s.post)
		var far := s.global_position.distance_to(at)
		walk(s, at, 3.2 + far * 1.4, delta, yaw if far < 1.2 else INF)
		if s.role == "censer" or s.role == "pike":
			fight(s)


func _sway(delta: float, held: int) -> void:
	var want := Vector2.ZERO
	for k in 4:
		if poles[k] == null or (poles[k] as Soul).global_position.distance_to(_out(BEARERS[k])) > 0.9:
			want.x += 0.15 * signf(BEARERS[k].z)
			want.y += 0.15 * signf(BEARERS[k].x)
	if held < 2:
		want *= 1.2
	tilt = tilt.lerp(want, 1.0 - exp(-5.0 * delta))


func hush() -> void:
	super.hush()
	_recovering = OPENING
	if _bone:
		church.bits.all.erase(_bone)
		_bone = null
	if _pool:
		_pool.close()
		_pool = null
	if _patch:
		_patch.close()
		_patch = null
	if _great_patch:
		_great_patch.close()
		_great_patch = null


func _come_down(delta: float) -> void:
	if _great_patch:
		_great_patch.close()
		_great_patch = null
	_fell += delta
	if not _down and _fell > 0.85:
		_down = true
		_lie = signf(tilt.y) if absf(tilt.y) > 0.05 else 1.0
		hush()
		burst(position, 7.0)
		colony.knockback_rats_in_circle(position, 4.5, 8.0, false, 0.0)
		InkEffects.play(get_tree(), &"topple", position)
		InkEffects.mark(get_tree(), &"crack", position, 0.4, 6.0, 20.0)
		crowd.rout(18.0)
	scatter(delta, position, _fell)     # nobody stays for the end of a saint
	done = _fell > 26.0 and to_lead().length() > 30.0 or to_lead().length() > 60.0


# ------------------------------------------------------------------ drawn
## The shrine and its bearers now (reliquary_meshes.gd): [shrine key, lift, squash, bearers'
## key], the key "" while it walks.
func shown_now() -> Array:
	match state:
		HAND:
			var t := 1.0 - left / (HEAVE / haste())
			if _flung:
				var fling := Meshes.blaze((t - FLING) * HEAVE / haste(), clock)
				fling[0] = "shrine_fling"
				return fling
			var cock := Meshes.tell(t / FLING, clock)
			cock[0] = "shrine_cock"
			return cock
		SETDOWN:
			var lift := Meshes.tell(1.0 - left / (HEAVE / haste()), clock)
			lift[1] *= 1.35
			# Heaved higher than for the blaze: up on their toes to reach it.
			if String(lift[3]).begins_with("bearer_lift"):
				lift[3] = "bearer_hoist"
			return lift
		OPENING:
			return Meshes.tell(1.0 - left / (WARN / haste()), clock)
		BLAZING:
			return Meshes.blaze((BLAZE if _patch else 1.0) - left, clock)
		SHUT:
			if _recovering == HAND:
				return Meshes.shut(HAND_REST - left)
			if _recovering == SETDOWN:
				var since := DROP_REST - left
				if since < 1.0 / 12.0:
					return ["shrine0", -POLE, Meshes.HIT, "bearer_drop"]
				if since < 1.0 / 6.0:
					return ["shrine0", -POLE + 0.35, Meshes.ONE, "bearer_drop"]
				if left > 0.5:
					return ["shrine0", -POLE, Meshes.ONE, "bearer_drop"]
				if left > 0.25:
					return ["shrine0", -POLE * 0.5, Meshes.ONE, "bearer_up"]
				return ["shrine0", 0.0, Meshes.ONE, "bearer_brace0"]
			return Meshes.shut(0.5 - left)
		GREAT:
			if great != null and great.charging():
				return Meshes.tell(great.charge_progress(), clock)
			if great != null and great.striking():
				return Meshes.blaze(great.elapsed, clock)
	return ["shrine0", 0.0, Vector3.ONE, ""]


func _shrine_transform(yaw: float, shown: Array, bob := 0.0, rock := 0.0) -> Transform3D:
	var turn := Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.UP, yaw)
	var sag := (absf(tilt.x) + absf(tilt.y)) * 0.9
	var squash: Vector3 = shown[2] if not UiKit.reduce_motion() else Vector3.ONE
	var lifted := POLE + bob - sag + float(shown[1]) * (1.0 - minf(1.0, sag))
	var lean := Basis(Vector3.RIGHT, tilt.x) * Basis(Vector3.BACK, -tilt.y + rock)
	return Transform3D(turn * lean * Basis.from_scale(squash * BIG), position + Vector3.UP * lifted)


func _arm_transform(body: Transform3D, yaw: float) -> Transform3D:
	var aim := 0.0
	if _patch:
		var to := _patch.at - position
		aim = angle_difference(yaw, atan2(to.x, to.z))
	return body * Transform3D(Basis(Vector3.UP, aim), Meshes.ROOT)


func draw() -> void:
	var yaw := atan2(heading.x, heading.z)
	var beat := frame(_beat)
	var shown := shown_now()
	var key: String = shown[0]
	if bearing() != "":
		key = "shrine_" + bearing()
		shown = [key, 0.0, Vector3.ONE, ""]
	if over:
		var t := floorf(minf(_fell, 1.05) * 12.0) / 12.0
		var down := clampf(t / 0.85, 0.0, 1.0)
		var angle := down * down * 1.75
		if _down:
			angle = 1.75 - (0.16 if t < 0.95 else 0.0)
		key = "shrine1"
		var side := _lie if _down else (signf(tilt.y) if absf(tilt.y) > 0.05 else 1.0)
		var pos := position + Vector3(0, lerpf(POLE, 0.95, down * down), 0)
		cast.place(key, Transform3D(Basis(Vector3.RIGHT, -LEAN * (1.0 - down)) * Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, -angle * side) * Basis.from_scale(Vector3.ONE * BIG), pos))
	else:
		var bob := (0.07 if beat % 2 else 0.0) if state == WALK else 0.0
		var rock := 0.035 * (1.0 if beat < 2 else -1.0) if state == WALK else 0.0
		var burning_now: bool = state == BLAZING or (state == GREAT and great != null and great.striking())
		if burning_now and not UiKit.reduce_motion():
			rock = 0.02 * (1.0 if beat % 2 else -1.0)
		var body := _shrine_transform(yaw, shown, bob, rock)
		cast.place(Meshes.STAND_IN.get(key, key), body)
		if Meshes.ARMS.has(key):
			cast.place(Meshes.ARMS[key], _arm_transform(body, yaw))
		if burning_now:
			for k in 3:
				var a := dice.randf() * TAU
				if church.bits.all.size() < 60 and dice.randf() < 0.3:
					church.bits.spear(position + Vector3(0, 2.6 + float(shown[1]), -1.0), a, dice.randf_range(2.0, 3.6), 0.2)
	for s in souls:
		var n := frame(clock + s.post.x * 0.13, 6.0)
		if bearing() == "exhausted" and s.role != "pike" and s.role != "bearer":
			put(s, "tired_" + s.hood)
			continue
		var burning_now: bool = state == BLAZING or (state == GREAT and great != null and great.striking())
		match s.role:
			"bearer":
				if shown[3] != "" and not over and bearing() == "":
					var bearer_key: String = shown[3]
					put(s, Meshes.STAND_IN.get(bearer_key, bearer_key))
				else:
					put(s, ("heave%d" if s.moving and state == WALK and poles.count(null) == 0 else "bear%d") % (n if s.moving else 1))
			"censer":
				put(s, "whirl%d" % frame(clock, 12.0) if clock - s.swung < 0.55 else "kneel" if burning_now else "censer%d" % n)
			"candle":
				put(s, "kneel" if burning_now else "candle%d" % n)
			"pike":
				var since := clock - s.swung
				put(s, "pike_up" if since < 0.12 else "pike_cut" if since < 0.4 else "pike%d" % n)
