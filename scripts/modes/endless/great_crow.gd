extends RefCounted
## The Great Crow: the Murder gathered into one great crow wheeling over the Lead
## Rat. It grows across titan.STAGES from a dense flock (stage 0) to a great crow
## (stages 1-2) to a darkening canopy and sky that blacks the page out (stages 3-5),
## while keeping an eye of open street over the Lead Rat so enemy attacks remain
## readable. Surge sends it diving down the street the Lead Rat faces, carrying
## the Crowd along its line.
##
## Drawn entirely through murder.gd's batched MultiMesh crow pools (stand-in art
## from prey_figures.gd): zero extra nodes per bird.

const Birds := preload("res://scripts/modes/endless/bird_meshes.gd")
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const Areas := preload("res://scripts/vfx/vfx_areas.gd")

enum { WHEEL, TELEGRAPH, DIVE, PULLUP }

const STAGE_FLOCK := [22, 26, 34, 46, 60, 76]
const STAGE_SCALE := [0.0, 3.6, 5.6, 8.0, 11.2, 15.0]
const STAGE_HEIGHT := [6.5, 7.8, 8.8, 10.0, 11.4, 12.8]
const STAGE_ORBIT := [6.2, 7.2, 8.2, 9.0, 9.8, 10.6]
const EYE_CLEAR := 7.2           # clear radius kept open directly over the Lead Rat

var titan: Node
var arms: Node
var scene: Node
var lead: Node3D

var state := WHEEL
var angle := 0.0
var pos := Vector3.ZERO
var yaw := 0.0
var dives := 0
var surge_dives := 0
var carried_count := 0

var _held_surge := false
var _dive_cd := 0.8
var _auto_cd := 5.5
var _t := 0.0
var _telegraph_dur := 0.28
var _dive_dur := 0.82
var _pullup_dur := 0.45
var _dive_origin := Vector3.ZERO
var _dive_dir := Vector3.RIGHT
var _dive_len := 24.0
var _dive_half := 4.0
var _dive_surge := false
var _sweep_left := 0.0
var _vfx_left := 0.0
var _carried: Array[Person] = []


func _init(owner_titan: Node) -> void:
	titan = owner_titan
	arms = owner_titan.arms
	scene = owner_titan.scene
	lead = owner_titan.lead
	pos = lead.position + Vector3(STAGE_ORBIT[0], STAGE_HEIGHT[0], 0.0)
	if scene.director != null and not scene.director.round_ended.is_connected(_release_carried):
		scene.director.round_ended.connect(_release_carried)


func _release_carried(_reason := "") -> void:
	for p in _carried:
		if is_instance_valid(p) and not p.held:
			p.position.y = 0.0
	_carried.clear()


func tick(delta: float, strike: bool) -> void:
	var st: int = clampi(titan.stage, 0, STAGE_SCALE.size() - 1)
	var girth: float = titan.girth()
	_dive_cd = maxf(0.0, _dive_cd - delta)
	_auto_cd = maxf(0.0, _auto_cd - delta)
	_vfx_left = maxf(0.0, _vfx_left - delta)

	var surging: bool = bool(lead.surging)
	var surge_edge := surging and not _held_surge
	_held_surge = surging

	# Smoothly settle anyone previously carried in the slipstream back onto the street.
	_settle_carried(delta)

	match state:
		WHEEL:
			var orbit: float = STAGE_ORBIT[st] * arms.reach()
			var height: float = STAGE_HEIGHT[st]
			var speed: float = (1.35 + 0.14 * st) / maxf(0.65, arms.haste())
			angle = fmod(angle + delta * speed, TAU)
			var want := lead.position + Vector3(cos(angle) * orbit, height, sin(angle) * orbit)
			pos = pos.lerp(want, minf(1.0, delta * 7.5))
			yaw = atan2(-sin(angle), cos(angle))
			if strike:
				var under := Vector3(pos.x, 0.0, pos.z)
				var rad: float = (2.8 + 0.65 * st) * arms.reach()
				var pass_power: float = (34.0 + 14.0 * st) * arms.scale_damage() * (0.85 + 0.15 * girth)
				arms._sweep(under, rad, pass_power, "great_crow", 0, 5.0)
				if arms.figures and _vfx_left <= 0.0:
					_vfx_left = 0.35
					var v := InkEffects.get_vfx(arms.get_tree()) as InkEffects
					if v != null and v.areas != null:
						v.areas.add(Areas.Kind.WAVE, under, rad * 0.8, 0.32, Areas.RED)
			if surge_edge and _dive_cd <= 0.0:
				_begin_dive(true, st)
			elif _auto_cd <= 0.0:
				_begin_dive(false, st)

		TELEGRAPH:
			_t += delta
			var rear: Vector3 = _dive_origin - _dive_dir * 3.0 + Vector3.UP * (STAGE_HEIGHT[st] + 1.4)
			pos = pos.lerp(rear, minf(1.0, delta * 12.0))
			yaw = atan2(_dive_dir.x, _dive_dir.z)
			if _t >= _telegraph_dur:
				state = DIVE
				_t = 0.0
				_sweep_left = 0.0
				dives += 1
				if _dive_surge:
					surge_dives += 1
				if arms.figures:
					GameFeel.shake_camera(arms.get_tree(), 0.18 + 0.04 * st)

		DIVE:
			_t += delta
			var u := clampf(_t / maxf(0.1, _dive_dur), 0.0, 1.0)
			var along := lerpf(0.0, _dive_len, u)
			var head_xz := _dive_origin + _dive_dir * along
			head_xz.y = 0.0
			var dive_y := lerpf(STAGE_HEIGHT[st] * 0.65, 2.3 + 0.22 * st, sin(PI * clampf(u * 1.15, 0.0, 1.0)))
			pos = Vector3(head_xz.x, dive_y, head_xz.z)
			yaw = atan2(_dive_dir.x, _dive_dir.z)

			_carry_crowd(delta, head_xz, u)

			_sweep_left -= delta
			if _sweep_left <= 0.0:
				_sweep_left = 0.06
				var dive_power: float = (78.0 + 28.0 * st) * (1.25 if _dive_surge else 1.0) * arms.scale_damage() * (0.9 + 0.18 * girth)
				var struck: int = arms._sweep(head_xz, _dive_half, dive_power, "great_crow", 0, 11.0)
				_blind_corridor(head_xz, _dive_half * 1.1, 3.0 + 0.4 * st)
				_batter_houses(head_xz, _dive_half + 1.4)
				if arms.figures and _vfx_left <= 0.0:
					_vfx_left = 0.09
					InkEffects.play(arms.get_tree(), &"endless_wave", head_xz, _dive_dir, _dive_half * 0.55)
					if scene.prey and scene.prey.figures:
						scene.prey.figures.puff(head_xz + Vector3.UP * 1.0, 5)
					if struck > 0:
						GameFeel.shake_camera(arms.get_tree(), minf(0.36, 0.12 + struck * 0.015))

			if u >= 1.0:
				state = PULLUP
				_t = 0.0
				_dive_cd = 2.0 if _dive_surge else 1.4
				_auto_cd = maxf(4.2, 7.6 - 0.55 * st)

		PULLUP:
			_t += delta
			var u := clampf(_t / _pullup_dur, 0.0, 1.0)
			var orbit: float = STAGE_ORBIT[st] * arms.reach()
			var want := lead.position + Vector3(cos(angle) * orbit, STAGE_HEIGHT[st], sin(angle) * orbit)
			pos = pos.lerp(want, u)
			if u >= 1.0:
				state = WHEEL

	if arms.figures != null and arms.murder != null and arms.murder.ensure_pools():
		_draw(st, girth)


func _begin_dive(by_surge: bool, st: int) -> void:
	var heading: Vector3 = scene._colony.heading
	heading.y = 0.0
	if heading.length_squared() < 0.01:
		heading = Vector3.RIGHT
	_dive_dir = heading.normalized()
	_dive_origin = Vector3(lead.position.x, 0.0, lead.position.z) - _dive_dir * 3.5
	_dive_len = (22.0 + 4.5 * st) * (1.28 if by_surge else 1.0) * arms.reach()
	_dive_half = (3.4 + 0.72 * st) * (1.18 if by_surge else 1.0) * arms.reach()
	_dive_surge = by_surge
	_telegraph_dur = 0.22 if by_surge else 0.32
	_dive_dur = 0.72 + 0.08 * st
	_t = 0.0
	state = TELEGRAPH

	if arms.figures:
		var v := InkEffects.get_vfx(arms.get_tree()) as InkEffects
		if v != null and v.areas != null:
			var mid := _dive_origin + _dive_dir * (_dive_len * 0.5)
			var half_len := _dive_len * 0.5
			var ratio := clampf(_dive_half / maxf(1.0, half_len), 0.08, 0.48)
			v.areas.add(Areas.Kind.LANE, mid, half_len, _telegraph_dur + _dive_dur, Areas.RED, _dive_dir, ratio, true)


## Sweeps non-held Crowd people along the Great Crow's dive line, lifting them
## briefly in the draft and resolving walls cleanly through nav.resolve_xy.
func _carry_crowd(delta: float, head_xz: Vector3, progress: float) -> void:
	var nav: NavField = scene._colony.nav
	var carry_rad := _dive_half * 1.15
	var carry_rad2 := carry_rad * carry_rad
	var speed := (_dive_len / maxf(0.1, _dive_dur)) * 0.92
	var step := _dive_dir * speed * delta
	var side := Vector3(-_dive_dir.z, 0.0, _dive_dir.x)
	var pulled := 0
	for entry in arms.around(head_xz, carry_rad):
		if pulled >= 36:
			break
		if not is_instance_valid(entry) or not (entry is Person):
			continue
		var p := entry as Person
		if p.state == Person.AWAY or p.held or p.infection.is_dead():
			continue
		if p.band == null or p.band.kind == "elite" or p.is_in_group("exterminator"):
			continue
		var off := Vector3(p.position.x - head_xz.x, 0.0, p.position.z - head_xz.z)
		if off.length_squared() > carry_rad2:
			continue
		# Pull slightly inward toward the dive line as it carries them forward.
		var across := off.dot(side)
		var next := Vector2(p.position.x + step.x - side.x * across * minf(1.0, delta * 3.5),
				p.position.z + step.z - side.z * across * minf(1.0, delta * 3.5))
		var flat := nav.resolve_xy(next)
		p.position.x = flat.x
		p.position.z = flat.y
		p.position.y = lerpf(p.position.y, 0.45 + 0.45 * sin(PI * progress), minf(1.0, delta * 12.0))
		p.state = Person.REEL
		p.wait = maxf(p.wait, 0.65)
		p.cooldown = maxf(p.cooldown, 1.15)
		p.touch_left = maxf(p.touch_left, 1.15)
		p.velocity = _dive_dir * (speed * 0.65)
		p.yaw = atan2(_dive_dir.x, _dive_dir.z)
		if not _carried.has(p) and _carried.size() < 96:
			_carried.append(p)
			carried_count += 1
		pulled += 1


func _settle_carried(delta: float) -> void:
	for i in range(_carried.size() - 1, -1, -1):
		var p: Person = _carried[i]
		if not is_instance_valid(p) or p.state == Person.AWAY or p.held:
			_carried.remove_at(i)
			continue
		if state != DIVE:
			p.position.y = move_toward(p.position.y, 0.0, delta * 4.5)
			if p.position.y <= 0.001:
				p.position.y = 0.0
				_carried.remove_at(i)


func _blind_corridor(at: Vector3, radius: float, duration: float) -> void:
	var r2 := radius * radius
	var done := 0
	for entry in arms.around(at, radius):
		if done >= 8:
			break
		if not is_instance_valid(entry):
			continue
		var node := entry as Node3D
		if node.global_position.distance_squared_to(at) > r2:
			continue
		if node is Person:
			if scene.crowd.blind(node as Person, duration):
				done += 1
		elif node.has_method("blind"):
			if bool(node.call("blind", duration)):
				done += 1


func _batter_houses(at: Vector3, radius: float) -> void:
	var r2 := radius * radius
	var cell_x := floori(at.x / 28.0)
	var cell_z := floori(at.z / 28.0)
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var chunk: Node3D = scene.chunks.get(Vector2i(cell_x + dx, cell_z + dz))
			if not is_instance_valid(chunk):
				continue
			for lot: Dictionary in chunk._houses:
				var house: Node3D = lot.house
				if not is_instance_valid(house) or house.has_meta("broken") or not is_instance_valid(lot.root):
					continue
				if (lot.root.global_position as Vector3).distance_squared_to(at) <= r2:
					titan.break_house(house, true)


func _draw(st: int, girth: float) -> void:
	var clock: float = arms.clock
	var drawing := floori(clock * 12.0)
	var murder: RefCounted = arms.murder

	# 1) The Great Crow itself (coalesces from stage 1 onward; stage 0 is the gathered flock).
	var body_scale: float = STAGE_SCALE[st] * (0.9 + 0.08 * minf(girth, 5.0))
	if body_scale > 0.0:
		var main_pose: int
		var tilt := Vector3.ZERO
		match state:
			TELEGRAPH:
				main_pose = Birds.FLARE
				tilt.x = -0.35
			DIVE:
				main_pose = Birds.GLIDE if (drawing % 5) < 4 else Birds.DOWN
				tilt.x = 0.28
			PULLUP:
				main_pose = Birds.BEAT[drawing & 3]
				tilt.x = -0.25
			_:
				main_pose = Birds.GLIDE if (drawing % 13) >= 8 else Birds.BEAT[(drawing >> 1) & 3]
				tilt.z = -0.32
		murder.draw_crow(main_pose, pos, yaw, body_scale, tilt)

	# 2) The gathered Murder flock & darkening sky canopy.
	var flock_n: int = STAGE_FLOCK[st]
	var center := lead.position
	if state == DIVE:
		# During a dive, the flock streams in a dark V-wedge behind the Great Crow.
		var side := Vector3(-_dive_dir.z, 0.0, _dive_dir.x)
		var wedge_n := mini(flock_n, 48)
		for i in wedge_n:
			var row := (i >> 1) + 1
			var lr := 1.0 if i % 2 == 0 else -1.0
			var back := float(row) * (0.95 + 0.14 * st)
			var spread := float(row) * (0.55 + 0.16 * st) + sin(clock * 5.0 + i) * 0.4
			var bird_pos := pos - _dive_dir * back + side * (lr * spread) + Vector3.UP * (0.35 * float(row % 4))
			var bird_scale := (1.35 + 0.28 * st) * (1.0 + 0.15 * float(i % 3))
			var pose: int = Birds.GLIDE if (drawing + i) % 5 < 3 else Birds.BEAT[(drawing + i) & 3]
			murder.draw_crow(pose, bird_pos, yaw, bird_scale, Vector3(0.22, 0.0, lr * 0.25))
		return

	# Wheeling formation: stage 0 is a tight flock over the Lead Rat; stages 3-5
	# expand into a sky-spanning canopy that blacks out the outer page while keeping
	# an open eye of EYE_CLEAR over the Lead Rat so threats remain readable.
	var height: float = STAGE_HEIGHT[st]
	for i in flock_n:
		var frac := float(i) / float(maxi(1, flock_n))
		var ring_a: float
		var ring_r: float
		var bird_h: float
		var bird_scale: float
		if st == 0:
			# Stage 0: tight wheeling flock gathered around pos.
			ring_a = angle + frac * TAU
			ring_r = 2.4 + 2.6 * fposmod(float(i) * 0.618, 1.0)
			var flock_at := pos + Vector3(cos(ring_a) * ring_r, sin(clock * 2.4 + i) * 0.8, sin(ring_a) * ring_r)
			var byaw := atan2(-sin(ring_a), cos(ring_a))
			var pose: int = Birds.BEAT[(drawing + i) & 3] if (drawing + i) % 9 < 6 else Birds.GLIDE
			murder.draw_crow(pose, flock_at, byaw, 1.25 + 0.2 * float(i % 3), Vector3(0.0, 0.0, -0.35))
			continue

		if st <= 2:
			# Stages 1-2: Murder orbiting off the Great Crow's wings and inner sky ring.
			ring_a = angle + frac * TAU + sin(clock + i) * 0.15
			ring_r = lerpf(EYE_CLEAR + 0.6, 13.5 + 2.5 * st, fposmod(float(i) * 0.618, 1.0))
			bird_h = height + 0.8 + float(i % 4) * 0.55
			bird_scale = 1.45 + 0.35 * st + 0.22 * float(i % 3)
		else:
			# Stages 3-5: vast darkening sky canopy framing the page around the open eye.
			var speed_mult := 0.55 + 0.35 * float(i % 3)
			ring_a = angle * speed_mult + frac * TAU
			var spread_max := 18.0 + 4.5 * float(st - 2)
			ring_r = lerpf(EYE_CLEAR + 0.5, spread_max, sqrt(fposmod(float(i) * 0.618034, 1.0)))
			bird_h = height + 0.6 + float(i % 5) * 0.65
			bird_scale = lerpf(2.0, 2.8 + 0.75 * float(st - 2), fposmod(float(i) * 0.381966, 1.0))

		var canopy_pos := center + Vector3(cos(ring_a) * ring_r, bird_h, sin(ring_a) * ring_r)
		var canopy_yaw := atan2(-sin(ring_a), cos(ring_a))
		var canopy_pose: int = Birds.GLIDE if (st >= 4 and (drawing + i) % 7 < 5) else Birds.BEAT[(drawing + i) & 3]
		murder.draw_crow(canopy_pose, canopy_pos, canopy_yaw, bird_scale, Vector3(0.0, 0.0, -0.22))
