extends Node
## The body of the Abomination. It grows with every death since it awoke and
## never stops: kills widen it, and at each STAGE it takes a further form. Its
## weapons bite through walls. What a blow does to a house is decided here.

const Mother := preload("res://scripts/modes/endless/mother_meshes.gd")

const STAGES := [35, 140, 400, 900, 1800]
const GIRTH_MAX := 7.5
const COLLAPSES := 2            # houses coming down in the same instant
const DIAL := 12
const DANCERS := 46             # her young in the herd at once
const ROOM := 6.5               # street kept open round the Lead Rat

var arms: Node
var ship: RefCounted
var body: RefCounted               # the Hellmouth, or the Great Bubo
var god: RefCounted
var scene: Node
var lead: Node3D
var form := ""
var kills := 0
var stage := 0
var angle := 0.0
var roll := 0.0
var since := 0.0                # since it awoke
var tolling := 0.0
var toll := 0
var hour := DIAL
var hour_left := 0.0
var dial_origin := Vector3.ZERO
var dial_angle := 0.0
var toll_radius := 4.5
var midnight_count := 0
var _stored_beat := false
var _holding := false
var _guard_pup := -1
var _guard_check := 0.0
var loose := 0
const WHEEL_PERIOD := 2.8
const WHEEL_SPIN := 0.78
const WHEEL_BEATS := 8
var _wheel_age := 0.0
var _wheel_beat := -1
var _mother := Vector3.INF
var ring_left := 6.0
var ring_time := 0.0
var _girth := 1.0
var _collapses := 0.0
var _houses: Array[Node3D] = []
var _pending_lies: Array[Node3D] = []
var _lie_wait := 0


func setup(owner_arms: Node) -> void:
	arms = owner_arms
	scene = arms.scene
	lead = arms.lead
	_blows.seed = randi()   # the common dice: random in play, a pinned check's own seed
	scene.chunk_loaded.connect(_rebuilt)
	set_process(false)


func awaken(key: String) -> void:
	form = key
	kills = 0
	stage = 0
	since = 0.0
	angle = arms.phase
	_wheel_age = 0.0
	_wheel_beat = -1
	if key == "ship":
		ship = preload("res://scripts/modes/endless/plague_ship.gd").new(self)
	elif key == "hellmouth":
		body = preload("res://scripts/modes/endless/hellmouth.gd").new(self)
	elif key == "great_bubo":
		body = preload("res://scripts/modes/endless/great_bubo.gd").new(self)
	elif key == "tide":
		god = preload("res://scripts/modes/endless/living_tide.gd").new(self)
	elif key == "drowned":
		god = preload("res://scripts/modes/endless/drowned_god.gd").new(self)
	elif key == "great_crow":
		god = preload("res://scripts/modes/endless/great_crow.gd").new(self)


func on_death(pos: Vector3) -> void:
	if form == "":
		return
	kills += 1
	if stage < STAGES.size() and kills >= STAGES[stage]:
		stage += 1
		scene.evolve_abomination(stage)
	if form == "rat_wheel" and kills % maxi(8, 24 - stage * 3) == 0:
		# A wheel that has eaten its fill breaks loose.
		var hub := _wheel_hub(loose % _wheels())
		loose += 1
		var dir: Vector3 = scene._colony.heading.rotated(Vector3.UP, [0.0, 0.55, -0.55, 1.2, -1.2][loose % 5])
		arms.roll(hub, dir, 30.0, _wheel_size() * 0.8, _wheel_power())
	if form == "hellmouth":
		body.on_death(pos)


## How big it has become: 1 as it wakes, about 2 at a hundred deaths, 4 at a
## thousand. It swells into its first size rather than appearing at it.
func girth() -> float:
	return _girth


func signature() -> bool:
	return "sources" in scene and scene.sources != null and scene.sources.owns_signature()


func tick(delta: float, strike: bool) -> void:
	since += delta
	var want := minf(GIRTH_MAX, 1.15 + 0.095 * sqrt(float(kills)) + 0.12 * stage)
	_girth = move_toward(_girth, want, delta * (0.4 + absf(want - _girth)))
	match form:
		"rat_wheel": _rat_wheel(delta)
		"hellmouth", "great_bubo": body.tick(delta, strike)
		"danse": _danse(delta, strike)
		"foundry": _foundry(delta, strike)
		"clock": _clock(delta, strike)
		"ship": ship.tick(delta, strike)
		"drowned", "tide", "great_crow": god.tick(delta, strike)


# ------------------------------------------------------------------ The Rat Wheel
func _wheels() -> int:
	return [2, 2, 3, 3, 4, 5][stage]


func _wheel_size() -> float:
	return 1.25 * pow(_girth, 0.85) * (1.0 + 0.02 * arms.tier())


func _wheel_power() -> float:
	return 22.0 * maxf(1.0, arms.effects.amount("lash")) * arms.scale_damage() * (2.0 + scene._colony.adult_count * 0.18)


func _wheel_hub(i: int) -> Vector3:
	var size := _wheel_size()
	return arms.hand(angle + TAU * i / _wheels(), (3.1 + size * 1.15) * arms.reach())


## Give the street back between passes. A loose wheel still runs free.
func _rat_wheel(delta: float) -> void:
	_wheel_age += delta
	if _wheel_age >= WHEEL_PERIOD:
		_wheel_age = fmod(_wheel_age, WHEEL_PERIOD)
		_wheel_beat = -1
	if _wheel_age >= WHEEL_SPIN:
		return
	var size := _wheel_size()
	var orbit: float = (3.1 + size * 1.15) * arms.reach()
	var phase := _wheel_age / WHEEL_SPIN
	var travel := delta * TAU / WHEEL_SPIN
	angle = fmod(angle + travel, TAU)
	roll += travel * orbit / size
	var beat := floori(phase * WHEEL_BEATS - 0.5)
	var strike := beat > _wheel_beat
	_wheel_beat = beat
	var scale := smoothstep(0.0, 0.07, phase) * (1.0 - smoothstep(0.93, 1.0, phase))
	var power := 0.0
	if strike:
		power = _wheel_power() * WHEEL_PERIOD * 1.10 / (WHEEL_BEATS * maxf(0.09, 0.24 * arms.haste()))
	for i in _wheels():
		var a := angle + TAU * i / _wheels()
		var hub := _wheel_hub(i)
		if arms.figures:
			draw_wheel(hub, Vector3(-sin(a), 0, cos(a)), size * maxf(0.12, scale), roll)
		if strike:
			arms._sweep(hub, size + 0.7, power, "lash", 0, 9.0 + size)
	if signature():
		var tooth: Vector3 = arms.hand(-angle, orbit + 1.4 * size)
		if arms.figures:
			draw_wheel(tooth, Vector3(-sin(angle), 0, -cos(angle)), 0.72 * size * maxf(0.12, scale), -roll)
		if strike:
			arms._sweep(tooth, 0.72 * size + 0.7, power * 0.68, "lash", 0, 7.0 + size)


## A wheel of rats, rolling along `dir`, leaned back so its face shows.
func draw_wheel(at: Vector3, dir: Vector3, size: float, turned: float) -> void:
	arms.figures.draw_wheel(at, dir, size, turned)


# ------------------------------------------------------------------ The Black Mother
## How many of her Dark Young follow her.
func dancers() -> int:
	return mini(DANCERS, 5 + kills / 4)


## Her young herd back along the way the Lead Rat came, two abreast once there
## are many, with the Black Mother walking beside them. They keep an arm's length
## from one another and out of a wide ring round the Lead Rat, so the street shows
## between them. Every few seconds they close into a ring and stamp the street flat.
func _danse(delta: float, strike: bool) -> void:
	ring_left -= delta
	ring_time = maxf(0.0, ring_time - delta)
	if ring_left <= 0.0:
		ring_left = maxf(5.0, 10.0 - stage)
		ring_time = 2.6
		if arms.figures:
			arms.InkEffects.play(get_tree(), &"endless_wave", lead.position, Vector3.ZERO, 7.0 + _girth)
	var ringing := smoothstep(0.0, 0.5, ring_time) * smoothstep(2.6, 2.1, ring_time)
	var count := dancers()
	var files := 1 + int(count > 14)
	var size := 1.1 * pow(_girth, 0.34)
	var gap := 1.9 * size
	angle = fmod(angle + delta * (1.9 + 0.2 * stage), TAU)
	var drawing := floorf(arms.clock * 12.0)
	var power: float = 24 * maxf(1.0, arms.effects.amount("march")) * arms.scale_damage() * (1.0 + 0.1 * stage)
	while _dancers.size() < count:
		_dancers.append(lead.position)
	for i in count:
		var row := i / files
		var back := ROOM * 0.8 + row * gap
		var goal: Vector3 = arms.along_trail(back)
		if files > 1:
			var along: Vector3 = arms.along_trail(back + 0.8) - goal
			var side := Vector3(-along.z, 0, along.x).normalized()
			goal += side * (i % files - (files - 1) * 0.5) * 2.3 * size
		if ringing > 0.0:
			var band := i % maxi(1, count / 18 + 1)
			var place: Vector3 = arms.hand(angle * (1.0 if band % 2 == 0 else -0.8) + TAU * i / count, (ROOM + 1.0 + band * 3.0 * size) * arms.reach())
			goal = goal.lerp(place, ringing)
		var pos: Vector3 = _dancers[i].lerp(goal, 1.0 - exp(-5.0 * delta))
		if pos.distance_to(goal) > 30.0:
			pos = goal
		_dancers[i] = pos
	if drawing != _spread_at:
		_spread_at = drawing
		_spread(count, 1.75 * size)
	# One guardian may enter the space otherwise kept clear around the Lead.
	if signature() and "pairs" in scene and scene.pairs:
		if since >= _guard_check:
			_guard_check = since + 0.35
			_guard_pup = scene.pairs.youngest()
		if scene.pairs.is_pup(_guard_pup):
			var ward: Vector3 = scene._colony.sim.rat_position(_guard_pup)
			_dancers[0] = ward + lead.position.direction_to(ward) * 1.15
	for i in count:
		var pos := _dancers[i]
		var a := angle * (1.0 if (i / files) % 2 == 0 else -1.0) + TAU * i / count
		if arms.figures:
			_draw_herd(i, pos, a, size * 0.9 * (1.0 + 0.10 * (i % 3)), int(drawing), ringing > 0.5)
		if strike and (i + int(drawing)) % (1 + count / 24) == 0:
			arms._sweep(pos, 2.6 * size * arms.reach(), power, "dancer", 0, 6.0)
	# The Black Mother walks beside the line with her ropes, always in sight.
	var tall := 1.9 * pow(_girth, 0.7)
	var flank := 3.5 + tall * 1.5
	var goal: Vector3 = lead.position - scene._colony.heading * flank * 0.7 + Vector3(-signf(scene._colony.heading.x + 0.01), 0, -0.35) * flank * 0.7
	if not _mother.is_finite() or _mother.distance_to(goal) > 30.0:
		_mother = goal
	_mother = _mother.lerp(goal, 1.0 - exp(-2.2 * delta))
	var keep := _mother - lead.position
	keep.y = 0.0
	if keep.length() < 4.0 + tall * 0.6:
		_mother = lead.position + keep.normalized() * (4.0 + tall * 0.6)
	var at := _mother
	if arms.figures:
		_draw_mother(at, tall, drawing, delta)
	if strike:
		arms._sweep(at, 3.4 * tall, power * 3.0, "dancer", 0, 8.0 + tall)


## One of her Dark Young where the herd has it, jostling about its place, turned
## towards the Lead Rat and lurching on its own foot; in the ring they stamp
## nearly together.
func _draw_herd(i: int, pos: Vector3, a: float, size: float, drawing: int, ringing: bool) -> void:
	var t: float = arms.clock
	var jostle := Vector3(sin(t * 1.3 + i * 2.1) + 0.5 * sin(t * 3.1 + i), 0.0, cos(t * 1.1 + i * 1.7) + 0.5 * sin(t * 2.3 + i * 0.7)) * 0.28 * size
	var to := lead.position - pos
	var yaw := clampf(to.x / maxf(to.length(), 1.0) * 0.9, -0.6, 0.6) + 0.15 * sin(a * 2.0 + i)
	arms.figures.draw_young(pos + jostle, yaw, drawing + (i % 3 if ringing else i * 5 + (i * i) % 7), size, ringing)


## The Black Mother lashes once in a second and a quarter, fifteen drawings.
## Walking she rocks from one hoof to the other. Her young drop out of her and run
## for the swarm, and her black birth lies along the way she came.
func _draw_mother(at: Vector3, tall: float, drawing: float, delta: float) -> void:
	_stride = _stride.lerp((at - _walked) / maxf(delta, 0.001) if at.distance_to(_walked) < 4.0 else Vector3.ZERO, 1.0 - exp(-5.0 * delta))
	_walked = at
	var frame := int(fmod(arms.clock * 0.8, 1.0) * Mother.SWING.size())
	var number := Mother.at(frame)
	var pose: Dictionary = Mother.POSES[number]
	var lean: float = pose["lean"]
	var pace := Vector2(_stride.x, _stride.z).length()
	var rock := lean * 0.25
	var bob := 0.0
	if pace > 0.8 and not UiKit.reduce_motion():
		var foot := int(drawing / 2.0) % 4
		bob = [0.0, 0.03, 0.0, 0.03][foot]
		rock += [0.04, 0.02, -0.04, -0.02][foot]
	var stand := Basis(Vector3.RIGHT, -0.5) * Basis(Vector3.BACK, rock)
	# Up off the hoof she rocks away from; the other stays on the stones.
	var stood := at + Vector3.UP * (absf(rock) * 0.6 + bob) * tall
	arms.figures.place(Mother.KEYS[number], Transform3D(stand.scaled(Vector3.ONE * tall), stood))
	if frame != _lashed:
		_lashed = frame
		var spouts: Array = Mother.DROPS.get(frame, [])
		for spout: int in spouts:
			var from: Vector3 = stood + stand * Mother.SPOUTS[spout] * tall
			var out := Vector3(from.x - at.x, 0.0, from.z - at.z)
			if out.length() < 0.1:
				out = Vector3(cos(frame * 2.4), 0.0, sin(frame * 2.4))
			_young.append({"from": from, "out": out.normalized().rotated(Vector3.UP, 0.5 * sin(frame * 7.1 + spout)), "age": 0.0})
	_draw_young(tall, delta)
	_draw_birth(at, tall)


## Each of her young drops head first to the stones, rolls up onto its feet and
## runs off into the swarm, where it is one of us.
func _draw_young(tall: float, delta: float) -> void:
	var size := 1.2 + 0.08 * tall
	for i in range(_young.size() - 1, -1, -1):
		var y: Dictionary = _young[i]
		var age: float = y["age"] + delta
		y["age"] = age
		if age > YOUNG_FALL + YOUNG_RUN:
			_young.remove_at(i)
			continue
		var from: Vector3 = y["from"]
		var out: Vector3 = y["out"]
		var yaw := atan2(-out.x, -out.z)
		if age < YOUNG_FALL:
			var f := age / YOUNG_FALL
			var pos := from + out * f * 0.35 * tall
			pos.y = from.y * (1.0 - f * f)
			arms.figures.draw_body("rat", pos, yaw, 0.6 * f, size, -1.3 + 0.9 * f)
		else:
			var r := age - YOUNG_FALL
			var pos := Vector3(from.x, 0.0, from.z) + out * (0.35 * tall + r * (2.0 + 1.2 * tall))
			pos.y = absf(sin(r * 17.0)) * 0.08 * tall
			arms.figures.draw_body("rat", pos, yaw, 0.0, size, 0.42)


## Where she walked she leaves wet black pools with dead young and cauls in them,
## one every so far and each lying a little its own way; while she stands in one
## it stays wet, and once she has left it, it shrinks, breaks and dries away.
func _draw_birth(at: Vector3, tall: float) -> void:
	var last := _births.size() - 1
	if last < 0 or Vector2(_births[last].x, _births[last].y).distance_to(Vector2(at.x, at.z)) > 1.5 * tall:
		_born += 1
		_births.append(Vector4(at.x, at.z, atan2(_stride.x, _stride.z) + 0.3 * sin(_born * 2.7), arms.clock))
		if _births.size() > 24:
			_births.remove_at(0)
	else:
		var wet := _births[last]
		wet.w = arms.clock
		_births[last] = wet
	for b: Vector4 in _births:
		var age: float = arms.clock - b.w
		if age < BIRTH_AGES[2]:
			var stage := 0 if age < BIRTH_AGES[0] else (1 if age < BIRTH_AGES[1] else 2)
			arms.figures.place("birth%d" % stage, Transform3D(Basis(Vector3.UP, b.z).scaled(Vector3.ONE * tall), Vector3(b.x, 0.0, b.y)))


const YOUNG_FALL := 0.32
const YOUNG_RUN := 0.9
## How long her birth lies fresh, broken, and drying, in seconds.
const BIRTH_AGES := [1.2, 2.6, 4.0]
var _stride := Vector3.ZERO
var _walked := Vector3.ZERO
var _lashed := -1
var _young: Array[Dictionary] = []
## Each patch of her birth: x, z, the way she was going, when she left it.
var _births: Array[Vector4] = []
var _born := 0
var _dancers: Array[Vector3] = []
var _spread_at := -1.0

## Once a drawing: apart from one another, and out of the ring.
func _spread(count: int, apart: float) -> void:
	for i in count:
		var pos := _dancers[i]
		for k in range(i + 1, count):
			var gap := pos - _dancers[k]
			if absf(gap.x) >= apart or absf(gap.z) >= apart:
				continue
			gap.y = 0.0
			var far := gap.length()
			if far < apart:
				var push := (gap / far if far > 0.05 else Vector3.RIGHT.rotated(Vector3.UP, i * 2.4)) * (apart - far) * 0.35
				pos += push
				_dancers[k] -= push
		var off := pos - lead.position
		off.y = 0.0
		if off.length() < ROOM:
			pos = lead.position + (off.normalized() if off.length() > 0.1 else Vector3.RIGHT.rotated(Vector3.UP, i * 2.4)) * lerpf(off.length(), ROOM, 0.5)
		_dancers[i] = pos


# ------------------------------------------------------------------ The Bell Foundry
func _bells() -> int:
	return [1, 1, 2, 2, 3, 3][stage]


## Bells swung round on a chain of rats. Each toll is a wave that can be seen,
## and opens graves round it.
func _foundry(delta: float, strike: bool) -> void:
	var size := 1.9 * pow(_girth, 0.68)
	var orbit: float = (3.0 + size * 1.05) * arms.reach()
	angle = fmod(angle + delta * (1.7 + arms.winding * 0.14) * minf(1.0, 7.0 / orbit), TAU)
	tolling -= delta
	var ring := tolling <= 0.0
	if ring:
		tolling = maxf(0.35, (1.25 - 0.1 * stage) * arms.haste() / (1.0 + 0.06 * arms.winding))
		toll += 1
	for i in _bells():
		var a := angle + TAU * i / _bells()
		var swing := sin(arms.clock * 4.2 + i * 2.1)
		var at: Vector3 = arms.hand(a, orbit)
		if arms.figures:
			var links := clampi(roundi(orbit / 2.1), 2, 6)
			for link in links:
				var along := (link + 1.0) / links
				arms.figures.draw_body("rat", arms.hand(a - 0.12 * (1.0 - along), orbit * along) + Vector3.UP * (0.3 + along * size * 0.5), -a - PI / 2, 0, 1.65 + 0.24 * size * along, 0.46)
			var tilt := Basis(Vector3.RIGHT, 0.75) * Basis(Vector3.BACK, floorf(swing * 6.0) / 6.0 * 0.75)
			arms.figures.place("bell", Transform3D(tilt.scaled(Vector3.ONE * size), at + Vector3.UP * size * 0.55 - tilt.y * size * 0.35))
		if strike:
			arms._sweep(at, size * 1.05, 22 * maxf(1.0, arms.effects.amount("lash")) * arms.scale_damage() * 2.0, "lash", 0, 9.0)
		if ring and (toll + i) % _bells() == 0:
			var wide: float = (4.5 + size * 1.25) * arms.reach()
			arms._sweep(at, wide, 60.0 * maxf(1.0, arms.effects.amount("lash")) * arms.scale_damage(), "bell", 0, 10.0)
			if arms.figures:
				arms.InkEffects.play(get_tree(), &"endless_toll", at, Vector3.ZERO, wide)
				GameFeel.shake_camera(get_tree(), 0.10 + 0.02 * size)
			if signature():
				arms.graves.open(at, 40 * arms.scale_damage(), 0, a, toll + 1)
			for shot in 1 + stage + arms.tier() / 2:
				arms.graves.dig(at, wide + 5.0, maxf(1.0, arms.effects.amount("mortar")) * 40 * arms.scale_damage())


# ------------------------------------------------------------------ The Ossuary Clock
func _hands() -> Array:
	# [share of the length, speed] of every hand
	return [[1.0, 1.0], [0.68, -2.0], [0.86, 0.5], [0.55, -3.2]].slice(0, [2, 2, 3, 3, 4, 4][stage])


## Hands of bone over the roofs. Twelve of the Black Mother's young stand at the
## hours round the dial, and at midnight they come down on it one after another.
func _clock(delta: float, strike: bool) -> void:
	var length: float = 8.5 * pow(_girth, 0.62) * arms.reach()
	angle = fmod(angle + delta * (1.7 + 0.12 * stage) / lerpf(1.0, arms.haste(), 0.5), TAU * 10.0)
	var power: float = 36 * maxf(1.0, arms.effects.amount("march")) * arms.scale_damage()
	var hands := _hands()
	if lead.surging and not _holding and _stored_beat and signature():
		_stored_beat = false
		var at: Vector3 = scene._colony.surge_center()
		arms._sweep(at, toll_radius, power * 2.0, "hour", 1, 11.0)
		if arms.figures:
			arms.InkEffects.play(get_tree(), &"endless_crater", at, Vector3.ZERO, toll_radius)
	_holding = lead.surging
	for h in hands.size():
		var reach: float = length * hands[h][0]
		var a: float = floorf(angle * 8.0) / 8.0 * hands[h][1] if h == 1 else angle * hands[h][1]
		a += h * 1.3
		var out := Vector3(cos(a), 0, sin(a))
		if arms.figures:
			var width: float = 1.3 + _girth * 0.32
			var basis := Basis(Vector3(out.z, 0, -out.x) * width, Vector3.UP * width, out * reach / 9.6)
			arms.figures.place("hand", Transform3D(basis, lead.position + Vector3.UP * (0.5 + 0.35 * h + 0.2 * _girth)))
		if strike:
			var steps := ceili(reach / 2.4)
			for s in range(1, steps + 1):
				arms._sweep(lead.position + out * reach * s / steps, 1.9 + 0.12 * _girth, power, "dancer", 0, 7.0)
	var tall := 1.15 * pow(_girth, 0.45)
	var face := length * 0.92 + 1.0
	if arms.figures:
		# The dial: a ring of running rats, and a rib for every hour.
		var rats := mini(80, int(TAU * face / (1.85 + 0.18 * _girth)))
		var run: float = arms.clock * 5.0 / face
		for k in rats:
			var a := TAU * k / rats + run
			arms.figures.draw_body("rat", lead.position + Vector3(cos(a), 0, sin(a)) * face, -a - PI, 0.0, 1.80 + 0.17 * _girth, 0.42)
		for k in DIAL * 2:
			var a := PI * k / DIAL + angle * 0.12
			var out := Vector3(cos(a), 0.06, sin(a))
			arms.figures.draw_bar("link", lead.position + out * (face - (2.6 if k % 2 else 1.2)), lead.position + out * (face - 0.8), 1.6 if k % 2 else 0.9)
		for k in DIAL:
			var a := TAU * k / DIAL + angle * 0.12
			var lit := k <= toll
			# One of her young at every hour, turned in to the Lead Rat; the hours
			# struck so far rear and stamp, the rest lurch where they stand. They
			# stand just outside the ring of rats, black on the paper, not on them.
			var at: Vector3 = lead.position + Vector3(cos(a), 0, sin(a)) * (face + 0.8 * tall)
			var to := lead.position - at
			var yaw := clampf(to.x / maxf(to.length(), 1.0) * 0.9, -0.6, 0.6) + 0.15 * sin(a * 2.0 + k)
			arms.figures.draw_young(at, yaw, floori(arms.clock * 12.0) + k * 5 + (k * k) % 7, tall * (1.25 if lit else 0.9), lit)
	if strike:
		for k in DIAL:
			if (k + toll) % 3 == 0:
				var a := TAU * k / DIAL + angle * 0.12
				arms._sweep(lead.position + Vector3(cos(a), 0, sin(a)) * (length * 0.92 + 1.0), 2.4 * tall, power, "dancer", 0, 6.0)
	_midnight(delta)


## Every twelfth strike of the hands falls sixteenfold and starts midnight.
func twelfth(at: Vector3) -> float:
	toll += 1
	if toll < DIAL:
		return 1.0
	toll = 0
	if hour == DIAL:
		hour = 0
		hour_left = 0.0
		dial_origin = lead.position
		dial_angle = angle
		toll_radius = 4.0 + _girth * 0.5
		midnight_count += 1
	if arms.figures and arms.thud_left <= 0.0:
		arms.thud_left = arms.THUD_GAP
		arms.InkEffects.play(get_tree(), &"endless_wave", at, Vector3.ZERO, 4)
	return 16.0


## Midnight leaves its dial in the street. Its twelve figures strike in order
## while the Lead Rat can already be leading the hands around the corner.
func _midnight(delta: float) -> void:
	if hour == DIAL:
		return
	hour_left -= delta
	var radius := 8.0 + _girth * 0.9
	if hour_left <= 0.0:
		var a := dial_angle + TAU * hour / DIAL
		var point := dial_origin + Vector3(cos(a), 0, sin(a)) * radius
		var dead: int = scene.director.dead_count
		var before: int = arms.hits
		arms._sweep(point, toll_radius, 2 * 24 * maxf(1.0, arms.effects.amount("march")) * arms.scale_damage(), "hour", 1, 11.0)
		if before == arms.hits and signature():
			_stored_beat = true
		toll_radius = minf(9.0, toll_radius + 0.5 * (scene.director.dead_count - dead))
		hour += 1
		hour_left = 0.09
		if arms.figures:
			arms.InkEffects.mark(get_tree(), &"crack", point, a, toll_radius * 0.4, 3.0)
			arms.InkEffects.play(get_tree(), &"endless_crater", point, Vector3.ZERO, toll_radius)
			GameFeel.shake_camera(get_tree(), 0.14 + 0.02 * _girth)
	if arms.figures:
		var tall := 1.5 * pow(_girth, 0.55)
		for i in range(maxi(0, hour - 4), hour):
			var a := dial_angle + TAU * i / DIAL
			var point := dial_origin + Vector3(cos(a), 0, sin(a)) * radius
			# The hour just struck is her young's lash (walk drawing 7), the one before
			# it past the lash (8), the older ones stamped squat on both hooves (ring 4).
			var ago := hour - 1 - i
			var yaw := clampf((dial_origin.x - point.x) / radius * 0.9, -0.6, 0.6)
			arms.figures.draw_young(point, yaw, 7 if ago == 0 else 8 if ago == 1 else 4, tall * (1.0 - 0.15 * ago), ago > 1)


# ------------------------------------------------------------------ houses
const Fallen := preload("res://scripts/modes/endless/fallen_house.gd")
const BATTERED := 6.0           # seconds until the same house is battered again
const FALLING := 24             # waiting to come down

var felled := 0
var battered := 0
var _down := {}                 # houses that lie, by street: they stay down when it is put away
var _blows := RandomNumberGenerator.new()


## Gnawed Foundations. Nothing else of ours brings a house down.
func fells() -> bool:
	return arms.effects.amount("foundations") > 0


func can_fell(house: House) -> bool:
	if not fells() or not (house.is_dead_house() or house.residents.is_empty()) or not house.living_occupants().is_empty():
		return false
	# Members of the Crowd keep a separate roster while sheltering indoors.
	for guest in scene.crowd.minds.doors.inside:
		if guest.door == house:
			return false
	return true


## The enemy's stone can fell an inhabited house. Our blows batter it until its
## people are dead, even with Gnawed Foundations.
func break_house(house: Node3D, always := false) -> bool:
	if house.has_meta("broken") or not (always or form != ""):
		return false
	if can_fell(house):
		fell(house)
		return true
	batter(house)
	return false


## It stands: the shutters fly, the roof is holed, and those inside sicken.
func batter(house: Node3D) -> void:
	var now: float = scene.director.elapsed if scene.director else 0.0
	if house.has_meta("broken") or now - float(house.get_meta("battered", -100.0)) < BATTERED:
		return
	house.set_meta("battered", now)
	battered += 1
	for person in house.living_occupants():
		person.get_node("Infection").catch_plague(4.0, 40.0 * arms.scale_damage())
	if not arms.figures or house.visual == null or not house.visual.visible:
		return
	house.shudder()
	Fallen.breach(house, _blows)
	var out: Vector3 = house.door_position
	arms.InkEffects.play(get_tree(), &"endless_collapse", house.visual.global_position.lerp(out, 0.6) + Vector3.UP * 1.5, Vector3.ZERO, 2.2)


## For good, and for anybody: the enemy's stones come here too.
func fell(house: Node3D) -> void:
	if house.has_meta("broken"):
		return
	house.set_meta("broken", true)
	house.set_meta("rammed", true)
	felled += 1
	for person in house.living_occupants():
		person.get_node("Infection").bite(1000.0, 0.0)
	_remember(house)
	if arms.figures and house.visual != null and house.visual.visible and _houses.size() < FALLING:
		_houses.append(house)
		set_process(true)
	elif arms.figures:
		_pending_lies.append(house)
		set_process(true)
	else:
		_lie(house)


## The Drowned God takes it down himself; what is left is drawn when it has gone under.
func drown(house: Node3D) -> void:
	if house.has_meta("broken"):
		return
	house.set_meta("broken", true)
	house.set_meta("rammed", true)
	felled += 1
	for person in house.living_occupants():
		person.get_node("Infection").bite(1000.0, 0.0)
	_remember(house)
	Fallen.open_ground(scene, house)


func _remember(house: Node3D) -> void:
	var chunk := house.get_parent()
	if "coordinate" in chunk:
		for slot in chunk._houses.size():
			if chunk._houses[slot].get("house") == house:
				_down.get_or_add(chunk.coordinate, {})[slot] = true


## A street that is built again keeps its gaps.
func _rebuilt(cell: Vector2i, chunk: Node) -> void:
	for slot: int in _down.get(cell, {}):
		var house: Node3D = chunk._houses[slot].house
		house.set_meta("broken", true)
		house.set_meta("rammed", true)
		_lie(house)


func was_felled(chunk: Node, house: House) -> bool:
	for slot: int in _down.get(chunk.coordinate, {}):
		if chunk._houses[slot].house == house:
			return true
	return false


func _lie(house: Node3D) -> void:
	Fallen.open_ground(scene, house)
	if house.visual != null:
		Fallen.lay(house)


## Stones can land before the Colony owns any street weapon.
func _process(delta: float) -> void:
	_collapses = maxf(0.0, _collapses - delta * 3.0)
	if not _houses.is_empty() and _collapses < COLLAPSES:
		_collapses += 1.0
		var next = _houses.pop_front()
		if is_instance_valid(next):
			_collapse(next)
	if not _pending_lies.is_empty():
		if scene.light_frame or _lie_wait >= 2:
			_lie_wait = 0
			var fallen_house: Node3D = _pending_lies.pop_front()
			if is_instance_valid(fallen_house):
				_lie(fallen_house)
		else:
			_lie_wait += 1
	if _houses.is_empty() and _pending_lies.is_empty() and _collapses <= 0.0:
		set_process(false)


func _collapse(house: Node3D) -> void:
	if not is_instance_valid(house) or house.visual == null:
		return
	if house.visual.get_node_or_null("FallenShell") == null:
		house._settle_house()
	var shell := house.visual.get_node_or_null("FallenShell") as Node3D
	var fall := signf(shell.rotation.z) if absf(shell.rotation.z) > 0.001 else 1.0
	var tw := shell.create_tween()
	tw.tween_interval(0.24)
	# Five drawings down: it holds, buckles, folds, and is flat.
	for step: Array in [[0.93, 0.13], [0.70, 0.19], [0.42, 0.25], [0.24, 0.21], [0.10, 0.12]]:
		tw.tween_callback(_buckle.bind(shell, step[0], step[1] * fall, house))
		tw.tween_interval(1.0 / 12.0)
	tw.tween_callback(_settle.bind(house))


func _buckle(shell: Node3D, height: float, lean: float, house: Node3D) -> void:
	if not is_instance_valid(house):
		return
	# Seen from over the roofs: it loses its height and slews off its footing.
	shell.scale = Vector3(lerpf(0.82, 1.0, height), height * 0.6, lerpf(0.72, 1.0, height))
	shell.rotation.z = lean
	shell.rotation.y += lean * 0.35
	var middle: Vector3 = house.visual.global_position
	arms.InkEffects.play(get_tree(), &"endless_collapse", middle, Vector3.ZERO, 3.4)


func _settle(house: Node3D) -> void:
	if not is_instance_valid(house):
		return
	_lie(house)
	GameFeel.shake_camera(get_tree(), 0.22)
