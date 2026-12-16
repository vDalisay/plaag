extends "res://scripts/modes/endless/bosses/hunt.gd"
## The Rat-Knotter (Countryside Exterminator).
## Catches Follower rats and knots their tails into a living knot swung as a
## flail. Every rat caught leaves the Colony while knotted and grows the knot:
## longer reach and a wider swing, marked in enemy ink before each swing.
## Decision: beating him cuts the knot loose and frees the surviving knotted
## rats back into the Colony.

const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const Light := preload("res://scripts/modes/endless/church/light.gd")
const PreyFigures := preload("res://scripts/modes/endless/prey_figures.gd")

const HarbourMark := preload("res://scripts/modes/endless/bosses/harbour_mark.gd")

const MAX_KNOT_RATS := 14
const BASE_SWING_REACH := 3.6
const REACH_PER_RAT := 0.32
const BASE_SWING_HALF := 0.58
const HALF_PER_RAT := 0.055
const MAX_SWING_HALF := 1.32
const SNATCH_MARK_TIME := 0.95
const SNATCH_RADIUS := 2.15
const SNATCH_MAX_CATCH := 2
const SWING_MARK_TIME := 1.15
const SWING_EXTRA_TIME_PER_RAT := 0.02
const WARD_SWEEP_MARK_I := 1.30
const WARD_SWEEP_MARK_II := 1.12
const TRAIL_TIME := 0.38

var knotted_rats: Array[Dictionary] = []
var pending_snatch: Dictionary = {}
var pending_swing: Dictionary = {}

## Telemetry for checks and film.
var snatches_marked := 0
var rats_caught := 0
var rats_freed := 0
var swings_marked := 0
var swings_landed := 0
var swing_kills := 0
var last_swing_reach := 0.0
var last_swing_half := 0.0

var _swing_turn := 0
var _whirl_ready := 0.0
var _knot_action := ""
var _knot_cord: MeshInstance3D
## The knot itself, cut (token_meshes.gd `knot`), at the cord's end, the tied rats round it.
var _knot_art: Node3D
var _sweep_trail: MeshInstance3D
var _knot_nodes: Array[Node3D] = []
var _knot_pos := Vector3.ZERO
var _trail_left := 0.0
var _trail_origin := Vector3.ZERO
var _trail_dir := Vector3.RIGHT
var _trail_reach := BASE_SWING_REACH
var _trail_half := BASE_SWING_HALF
var _knot_tick := -1
var _ward_phase_active := 0
var _ward_swings_started := 0
var _ward_pause_left := 0.0


func _build() -> void:
	super()
	_knot_pos = global_position + heading * 1.4
	if figure != null:
		_knot_cord = Marks.band(self)
		_sweep_trail = Marks.band(self)
		_sweep_trail.hide()
		_knot_art = Marks.token(self, "knot", 1.0)


func runs_during_ward() -> bool:
	return true


func ward_goal(phase_num: int) -> int:
	return 3 if phase_num >= 2 else 2


func knot_size() -> int:
	return knotted_rats.size()


func swing_reach() -> float:
	return BASE_SWING_REACH + float(knotted_rats.size()) * REACH_PER_RAT


func swing_half_angle() -> float:
	return minf(MAX_SWING_HALF, BASE_SWING_HALF + float(knotted_rats.size()) * HALF_PER_RAT)


func travel(delta: float, lead: Node3D) -> void:
	var dist: float = flat_dist(global_position, lead.global_position)
	var want_speed: float = 5.1 if dist > 11.0 else walk_speed
	approach(lead.global_position, want_speed, delta)


## His Ward's swings are drawn as his own (rat_knotter_meshes.gd): wound back while each is
## marked (`ward_swing`), flung across as it bites (`ward_swung`, while its trail runs).
func pose_action() -> String:
	if action == "ward" and not pending_swing.is_empty():
		return "ward_swing"
	if action == "ward" and _trail_left > 0.0:
		return "ward_swung"
	return "miss" if action == "recover" and duration < 1.2 else action


func pose_phase() -> float:
	if action == "ward" and not pending_swing.is_empty():
		return clampf(float(pending_swing["t"]) / maxf(0.05, float(pending_swing["dur"])), 0.0, 1.0)
	if action == "ward" and _trail_left > 0.0:
		return 1.0 - _trail_left / TRAIL_TIME
	return super()


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "tie", "recover", "flail_rest", "whirl_rest":
			enter("walk", 1.35)
		"walk":
			var dist: float = flat_dist(global_position, target_at)
			var reach: float = swing_reach()
			if dist > maxf(9.5, reach + 3.0):
				enter("walk", 0.45)
				return
			if not has_meta("journeyman") and age >= _whirl_ready and flat_dist(global_position, lead.global_position) <= reach * 0.6:
				_begin_whirl(lead)
				return
			beat_count += 1
			var has_followers: bool = colony != null and colony.sim != null and colony.sim.rat_count() > 0
			var wants_snatch: bool = has_followers and knot_size() < MAX_KNOT_RATS and (knot_size() < 2 or beat_count % 2 == 1)
			if wants_snatch:
				var spot: Vector3 = target_at if defence.knot.is_finite() else _pick_snatch_spot(target_at)
				begin_snatch_mark(spot)
			else:
				_swing_turn += 1
				if not has_meta("journeyman") and _swing_turn % 3 == 0:
					_begin_flail(lead)
				else:
					begin_swing_mark(target_at, false)
		"flail", "whirl":
			smash(zone)
			var at := zone.danger_center
			if colony:
				colony.kill_followers_where(zone.danger_contains)
			if zone.danger_contains(lead.global_position):
				lead.hit(1.25, at, kind, self)
			Impact.land(lead, at, 0.42, heading)
			Impact.jolt(lead, at, 0.84)
			if action == "whirl":
				zone.patch.burn()
				enter("whirl_rest", 1.4, true)
			else:
				enter("flail_rest", 1.3, true)
		"mark_snatch":
			_land_snatch()
		"mark_swing":
			_land_swing()


func _begin_flail(lead: Node3D) -> void:
	aim(lead.global_position)
	enter("flail", 1.35 + SWING_EXTRA_TIME_PER_RAT * knot_size())
	focus = flat(global_position) + heading * swing_reach() * 0.85
	circle(focus, 2.4)


func _begin_whirl(lead: Node3D) -> bool:
	aim(lead.global_position)
	enter("whirl", 1.5)
	zone = HarbourMark.new().ring(self, 1.4, swing_reach())
	if not zone:
		enter("walk", 0.5)
		return false
	_whirl_ready = age + 6.0
	return true


## Dev (playground.gd): `snatch` marks the grab where his turn would (in the swarm's
## nearest edge, or on the Lead Rat's spot); `swing` swings the knot at the Lead Rat,
## its reach and width by the rats in it.
func playground_move(move_name: String) -> bool:
	match move_name:
		"flail", "whirl":
			if has_meta("journeyman") or not playground_in_range(swing_reach() * 0.6 if move_name == "whirl" else swing_reach() * 0.85 + 2.4):
				return false
			if move_name == "whirl":
				return _begin_whirl(lead_rat())
			_begin_flail(lead_rat())
			return true
		"snatch", "swing":
			if not playground_in_range(maxf(9.5, swing_reach() + 3.0) if move_name == "swing" else 9.5):
				return false
			beat_count += 1
			var target_at := defence.target(lead_rat().global_position)
			if move_name == "swing":
				begin_swing_mark(target_at, false)
			else:
				begin_snatch_mark(target_at if defence.knot.is_finite() else _pick_snatch_spot(target_at))
			return true
	return super(move_name)


func _light_mgr() -> Light:
	var parent_node := get_parent()
	if parent_node != null:
		var church: Variant = parent_node.get("church")
		if church != null and is_instance_valid(church):
			var lm: Variant = church.get("light")
			if lm is Light:
				return lm as Light
	return null


func _pick_snatch_spot(lead_pos: Vector3) -> Vector3:
	if colony != null and colony.sim != null and colony.sim.rat_count() > 0:
		var q: Dictionary = colony.sim.query_crowd(global_position, 7.5)
		if int(q["count"]) > 0:
			var near_p: Vector3 = q["nearest"] as Vector3
			var off: Vector3 = flat(near_p - global_position).limit_length(5.0)
			return _resolve_open(flat(global_position) + off)
	var to_lead: Vector3 = flat(lead_pos - global_position).limit_length(4.2)
	return _resolve_open(flat(global_position) + to_lead)


func _resolve_open(p: Vector3) -> Vector3:
	var flat_p := Vector3(p.x, 0.0, p.z)
	if colony != null and colony.nav != null:
		var r: Vector2 = colony.nav.resolve_xy(Vector2(flat_p.x, flat_p.z))
		return Vector3(r.x, 0.0, r.y)
	return flat_p


## Marks the snatch circle in enemy ink before grabbing Follower rats into the knot.
func begin_snatch_mark(spot: Vector3, mark_time := SNATCH_MARK_TIME) -> void:
	_clear_pending_snatch()
	var at: Vector3 = _resolve_open(spot)
	aim(at)
	enter("mark_snatch", mark_time)
	circle(at, SNATCH_RADIUS)
	var patch: Light.Patch = null
	var lm := _light_mgr()
	if lm != null:
		patch = lm.open(Light.ROUND, at, Vector3.RIGHT, Vector2(SNATCH_RADIUS, 0.0), 3)
		patch.gaps(0, [])
		patch.warn(0.0)
	pending_snatch = {
		"pos": at,
		"radius": SNATCH_RADIUS,
		"patch": patch,
		"t": 0.0,
		"dur": mark_time,
	}
	snatches_marked += 1


func _clear_pending_snatch() -> void:
	if pending_snatch.is_empty():
		return
	var p: Light.Patch = pending_snatch.get("patch") as Light.Patch
	if p != null:
		p.close()
	pending_snatch.clear()


func _land_snatch() -> void:
	var at: Vector3 = pending_snatch.get("pos", global_position + heading * 2.5) as Vector3
	var radius: float = float(pending_snatch.get("radius", SNATCH_RADIUS))
	Squares.crush(get_parent(), at, radius)
	_clear_pending_snatch()
	clear_zone()
	var caught_now := 0
	var room: int = MAX_KNOT_RATS - knot_size()
	if room > 0 and colony != null and colony.sim != null and colony.sim.rat_count() > 0:
		var sim: ColonySim = colony.sim
		var r2: float = radius * radius
		var cands: Array = []
		for rid: int in sim.rat_ids():
			if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
				continue
			var rp: Vector3 = sim.rat_position(rid)
			var dx: float = rp.x - at.x
			var dz: float = rp.z - at.z
			var d2: float = dx * dx + dz * dz
			if d2 <= r2:
				cands.append([d2, rid])
		if not cands.is_empty():
			cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
			var take: int = mini(mini(SNATCH_MAX_CATCH, room), cands.size())
			for idx in take:
				var rid: int = int(cands[idx][1])
				if catch_rat_by_id(rid):
					caught_now += 1
			if caught_now > 0:
				colony.settle()
	var lead := lead_rat()
	if lead != null and DangerZone.circle_contains(at, radius, lead.global_position):
		lead.call("hit", 1.0, at, "rat_knotter_snatch")
	if DisplayServer.get_name() != "headless":
		Impact.land(lead, at, 0.24, heading)
		Impact.jolt(lead, at, 0.48)
		Vfx.play(get_tree(), &"trap_snap", at)
	if caught_now > 0:
		enter("tie", 0.85, true)
	else:
		enter("recover", 1.0, true)


## Knots a single living Follower rat into the living knot, removing it from the Colony.
func catch_rat_by_id(rid: int) -> bool:
	if knot_size() >= MAX_KNOT_RATS or colony == null or colony.sim == null:
		return false
	var sim: ColonySim = colony.sim
	if not sim.has_rat(rid):
		return false
	var is_pup: bool = sim.rat_is_pup(rid)
	knotted_rats.append({
		"is_pup": is_pup,
		"breed": sim.rat_breed(rid),
		"hp": sim.rat_hp(rid),
		"maturity": sim.rat_maturity(rid) if is_pup else 0.0,
	})
	sim.set_rat_position(rid, Colony.FAR_OFF)
	sim.kill_rat(rid)
	rats_caught += 1
	_add_knot_visual()
	return true


func _add_knot_visual() -> void:
	if figure == null:
		return
	var meshes: Dictionary = PreyFigures._cache.get("meshes", {}) as Dictionary
	if meshes.has("rat0"):
		var mi := MeshInstance3D.new()
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.mesh = meshes["rat0"] as Mesh
		mi.top_level = true
		add_child(mi)
		mi.global_position = _knot_pos
		_knot_nodes.append(mi)
	else:
		var tok: Node3D = Marks.token(self, "splinter", 0.062)
		tok.global_position = _knot_pos
		_knot_nodes.append(tok)


func _clear_knot_visuals() -> void:
	for n: Node3D in _knot_nodes:
		if n != null and is_instance_valid(n):
			n.queue_free()
	_knot_nodes.clear()


## Marks the living-knot flail arc in enemy ink before swinging.
func begin_swing_mark(target_pos: Vector3, is_ward := false, custom_mark_time := -1.0) -> void:
	_clear_pending_swing()
	aim(target_pos)
	var origin: Vector3 = flat(global_position)
	var reach: float = swing_reach()
	var half: float = swing_half_angle()
	var mark_time: float = custom_mark_time
	if mark_time <= 0.0:
		if is_ward:
			mark_time = WARD_SWEEP_MARK_II if _ward_phase_active >= 2 else WARD_SWEEP_MARK_I
		else:
			mark_time = SWING_MARK_TIME + SWING_EXTRA_TIME_PER_RAT * float(knot_size())
	var dz := world_zone("KnotSwingMark", origin)
	dz.set_meta(&"priority_telegraph", true)
	dz.set_arc(origin, heading, reach, half, 0.5, mark_time)
	var cone: Light.Patch = null
	var lm := _light_mgr()
	if lm != null:
		cone = lm.open(Light.CONE, origin, heading, Vector2(reach, half), 3)
		cone.hole(0.5)
		cone.warn(0.0)
	pending_swing = {
		"origin": origin,
		"dir": heading,
		"reach": reach,
		"half": half,
		"zone": dz,
		"cone": cone,
		"t": 0.0,
		"dur": mark_time,
		"ward": is_ward,
	}
	swings_marked += 1
	if not is_ward:
		enter("mark_swing", mark_time)


func _clear_pending_swing() -> void:
	if pending_swing.is_empty():
		return
	var cone: Light.Patch = pending_swing.get("cone") as Light.Patch
	if cone != null:
		cone.close()
	var dz: DangerZone = pending_swing.get("zone") as DangerZone
	if dz != null and is_instance_valid(dz):
		dz.retire()
	pending_swing.clear()


func _land_swing() -> void:
	if pending_swing.is_empty():
		return
	var origin: Vector3 = pending_swing["origin"] as Vector3
	var dir: Vector3 = pending_swing["dir"] as Vector3
	var reach: float = float(pending_swing["reach"])
	var half: float = float(pending_swing["half"])
	var is_ward: bool = bool(pending_swing["ward"])
	var cone: Light.Patch = pending_swing.get("cone") as Light.Patch
	if cone != null:
		cone.burn()
		cone.close()
	var dz: DangerZone = pending_swing.get("zone") as DangerZone
	if dz != null and is_instance_valid(dz):
		smash(dz)
		dz.retire()
	pending_swing.clear()

	var killed := 0
	if colony != null:
		killed = Impact.sweep(colony, origin, reach, reach + 1.2, 5.5 + 0.35 * float(knot_size()), 1.25, dir, half, true, "impact", self)
	swings_landed += 1
	swing_kills += killed
	last_swing_reach = reach
	last_swing_half = half

	sweep_trail(origin, dir, reach, half)

	if is_ward:
		if raid != null and raid.active:
			raid.steps += 1
	else:
		enter("recover", 1.45, true)


## Barrage turns him for the next mark before the first one lands. Keep
## the actual striking wave's direction through its sweep.
func sweep_trail(origin: Vector3, dir: Vector3, reach: float, half: float) -> void:
	_trail_left = TRAIL_TIME
	_trail_origin = origin
	_trail_dir = dir
	_trail_reach = reach
	_trail_half = half


## Frees all surviving knotted rats back into the Colony when the Rat-Knotter falls.
func release_knot() -> int:
	if knotted_rats.is_empty():
		return 0
	var freed_now := 0
	if colony != null and colony.sim != null:
		var sim: ColonySim = colony.sim
		var count: int = knotted_rats.size()
		var center: Vector3 = flat(global_position)
		for i in count:
			var entry: Dictionary = knotted_rats[i]
			var is_pup: bool = bool(entry.get("is_pup", false))
			var breed: int = int(entry.get("breed", 0))
			var ang: float = TAU * float(i) / float(maxi(1, count))
			var rad: float = 1.1 + 0.35 * float(i % 3)
			var spot: Vector3 = _resolve_open(center + Vector3(cos(ang), 0.0, sin(ang)) * rad)
			var rid: int = colony.return_follower(is_pup, spot, breed)
			if rid >= 0:
				sim.set_rat_hp(rid, maxf(1.0, float(entry.get("hp", 1.0))))
				if is_pup:
					sim.set_rat_maturity(rid, float(entry.get("maturity", 0.0)))
				freed_now += 1
		if freed_now > 0:
			colony._emit_counts_changed()
			if DisplayServer.get_name() != "headless":
				Vfx.play(get_tree(), &"pup_mature", center)
	rats_freed += freed_now
	knotted_rats.clear()
	_clear_knot_visuals()
	return freed_now


func during(delta: float, _lead: Node3D) -> void:
	if zone is HarbourMark:
		zone.warn(1.0 - maxf(remaining - delta, 0.0) / duration)
	if not pending_snatch.is_empty():
		pending_snatch["t"] = float(pending_snatch["t"]) + delta
		var dur: float = maxf(0.05, float(pending_snatch["dur"]))
		var p: Light.Patch = pending_snatch.get("patch") as Light.Patch
		if p != null:
			p.warn(clampf(float(pending_snatch["t"]) / dur, 0.0, 1.0))
	if not pending_swing.is_empty():
		pending_swing["t"] = float(pending_swing["t"]) + delta
		var dur: float = maxf(0.05, float(pending_swing["dur"]))
		var frac: float = clampf(float(pending_swing["t"]) / dur, 0.0, 1.0)
		var cone: Light.Patch = pending_swing.get("cone") as Light.Patch
		if cone != null:
			cone.warn(frac)
		var dz: DangerZone = pending_swing.get("zone") as DangerZone
		if dz != null and is_instance_valid(dz):
			dz.danger_time_left = maxf(0.01, dur - float(pending_swing["t"]))
	_trail_left = maxf(0.0, _trail_left - delta)


## Hunt has now turned the fist and resolved any contact on this drawing.
func _physics_process(delta: float) -> void:
	super(delta)
	if figure and not is_beaten:
		_update_knot_visuals()


func _update_knot_visuals() -> void:
	if figure._frame == _knot_tick and figure._action == _knot_action and _trail_left != TRAIL_TIME:
		return
	_knot_tick = figure._frame
	_knot_action = figure._action
	var lift: Vector3 = Marks.over_crowd(self)
	var hand: Vector3 = flat(global_position) + Vector3.UP * 1.65
	# stroke() moves the whole cord along the view axis. Use the actual grip
	# in world space here, before that lift is applied to both ends.
	if figure.block.mesh and figure.block.mesh.has_meta(&"knot_hand"):
		hand = figure.block.to_global(figure.block.mesh.get_meta(&"knot_hand"))
	var reach: float = swing_reach()
	var k_dir: Vector3 = heading
	var k_dist: float = clampf(1.5 + float(knot_size()) * 0.22, 1.5, reach * 0.72)
	var height := 0.45 + 0.15 * sin(age * 5.0)
	var elapsed := duration - remaining
	var phase := elapsed / duration
	if action == "flail":
		k_dir = heading.rotated(Vector3.UP, TAU * (1.0 - phase * phase) * 2.0)
		k_dist = lerpf(k_dist, 0.85 * reach, phase)
		height = lerpf(1.0, 5.8, smoothstep(0.0, 0.24, phase))
	elif action == "flail_rest":
		var haul := smoothstep(0.25, 1.1, elapsed)
		k_dist = lerpf(flat_dist(global_position, focus), k_dist, haul)
		height = lerpf(0.18, height, haul)
	elif action == "whirl":
		k_dir = heading.rotated(Vector3.UP, 1.4 - TAU * (phase + phase * phase))
		k_dist = lerpf(k_dist, reach * 0.92, phase)
		height = 0.85
	elif action == "whirl_rest":
		var turn := minf(1.0, elapsed / TRAIL_TIME)
		k_dir = heading.rotated(Vector3.UP, 1.4 - TAU * turn)
		k_dist = lerpf(reach * 0.92, k_dist, smoothstep(TRAIL_TIME, 1.1, elapsed))
	elif not pending_swing.is_empty():
		var u: float = clampf(float(pending_swing["t"]) / maxf(0.05, float(pending_swing["dur"])), 0.0, 1.0)
		# Wound back on his left, the fist's side, as he is drawn winding it (rat_knotter_meshes.gd).
		k_dir = (pending_swing["dir"] as Vector3).rotated(Vector3.UP, lerpf(0.6, 1.4, u))
		k_dist = minf(reach * 0.75, 2.2 + float(knot_size()) * 0.24)
	elif _trail_left > 0.0:
		var u: float = 1.0 - _trail_left / TRAIL_TIME
		# And swept across from there to his right, as he is drawn flinging it.
		var sweep_ang: float = lerpf(_trail_half, -_trail_half, u)
		k_dir = _trail_dir.rotated(Vector3.UP, sweep_ang)
		k_dist = _trail_reach * 0.92
	elif barrage and not barrage.waves.is_empty():
		var wave: Barrage.Wave = barrage.waves.front()
		var left := wave.delay + wave.warn - barrage.elapsed
		var wind := smoothstep(0.0, 0.4, left)
		k_dir = wave.dir.rotated(Vector3.UP, wave.half + TAU * maxf(0.0, left - 0.4) * 1.5)
		k_dist = lerpf(wave.radius * 0.75, 3.2, wind)
		height = lerpf(1.6, 5.8, wind)
	else:
		k_dir = heading.rotated(Vector3.UP, sin(age * 2.4) * 0.45)
	_knot_pos = flat(global_position) + k_dir * k_dist + Vector3.UP * height
	# The Gaoler's drawing carries his ball and chain while it is near him (rat_knotter_meshes.gd
	# meta `ball`): then only the drawn one shows, and what is tied to it goes round it.
	var drawn: bool = figure.block.mesh != null and figure.block.mesh.has_meta(&"ball")
	if drawn:
		_knot_pos = figure.block.to_global(figure.block.mesh.get_meta(&"ball"))
		if _knot_cord != null and is_instance_valid(_knot_cord):
			_knot_cord.hide()
		if _knot_art != null and is_instance_valid(_knot_art):
			_knot_art.hide()
	elif _knot_cord != null and is_instance_valid(_knot_cord):
		var mid: Vector3 = hand.lerp(_knot_pos, 0.5) - Vector3.UP * 0.35
		Marks.stroke(_knot_cord, PackedVector3Array([hand, mid, _knot_pos]), 1.6 * (0.085 + 0.008 * float(knot_size())), Color("191512"), lift)
		_knot_cord.show()
	if not drawn and _knot_art != null and is_instance_valid(_knot_art):
		# As big as his reach asks of it: a metre bare, half as much again with four tied.
		_knot_art.global_position = _knot_pos + lift * 0.2
		_knot_art.scale = Vector3.ONE * (0.8 + 0.12 * float(knot_size())) * figure.scale_by
		_knot_art.rotation.z = 0.35 * sin(age * 3.0)
		_knot_art.show()
	for i in _knot_nodes.size():
		var n: Node3D = _knot_nodes[i]
		if n == null or not is_instance_valid(n):
			continue
		var a: float = TAU * float(i) / float(maxi(1, _knot_nodes.size())) + age * 4.0
		var ring_r: float = 0.45 + 0.09 * float(knot_size())
		var offset := Vector3(cos(a) * ring_r, 0.14 * sin(a * 2.0 + float(i)), sin(a) * ring_r)
		n.global_position = _knot_pos + offset + lift * 0.25
		n.rotation = Vector3(0.0, a + PI * 0.5, 0.35 * sin(age * 6.0 + float(i)))
		n.scale = Vector3.ONE * 1.5
	if _sweep_trail != null and is_instance_valid(_sweep_trail):
		_sweep_trail.visible = _trail_left > 0.0
		if _sweep_trail.visible:
			var ran: float = clampf(1.0 - _trail_left / TRAIL_TIME, 0.0, 1.0)
			var rim := PackedVector3Array()
			for i in 14:
				var u: float = float(i) / 13.0
				var ang: float = lerpf(_trail_half, -_trail_half, lerpf(ran * 0.72, 1.0, u))
				rim.append(
					_trail_origin
					+ _trail_dir.rotated(Vector3.UP, ang) * (_trail_reach - 0.16 * sin(u * PI))
					+ Vector3.UP * (0.20 + 0.55 * (1.0 - u))
				)
			Marks.stroke(_sweep_trail, rim, (0.16 + 0.015 * float(knot_size())) * (1.0 - ran) + 0.05, Pigment.KEY, lift)


# ------------------------------------------------------------------ Ward hooks
func ward_begin(phase_num: int) -> void:
	_clear_pending_snatch()
	_clear_pending_swing()
	_ward_phase_active = phase_num
	_ward_swings_started = 0
	_ward_pause_left = 0.35


func ward_tick(delta: float) -> bool:
	var goal: int = ward_goal(_ward_phase_active)
	if raid != null and raid.steps >= goal:
		return true
	if not pending_swing.is_empty():
		if float(pending_swing["t"]) >= float(pending_swing["dur"]):
			_land_swing()
			_ward_pause_left = 0.75 if _ward_phase_active >= 2 else 0.95
		return raid != null and raid.steps >= goal
	if _ward_swings_started < goal:
		_ward_pause_left -= delta
		if _ward_pause_left <= 0.0:
			var lead := lead_rat()
			var target_pos: Vector3 = lead.global_position if lead != null else (global_position + heading * 4.0)
			_ward_swings_started += 1
			begin_swing_mark(target_pos, true)
	return raid != null and raid.steps >= goal


func ward_bait() -> Vector3:
	var lead := lead_rat()
	var lead_pos: Vector3 = lead.global_position if lead != null else global_position
	var away_dir: Vector3 = -heading if heading.length_squared() > 0.01 else Vector3.LEFT
	var safe_spot: Vector3 = _resolve_open(flat(global_position) + away_dir * (swing_reach() + 2.2))
	if not pending_swing.is_empty():
		var origin: Vector3 = pending_swing["origin"] as Vector3
		var dir: Vector3 = pending_swing["dir"] as Vector3
		var reach: float = float(pending_swing["reach"])
		var half: float = float(pending_swing["half"])
		if DangerZone.arc_contains(origin, dir, reach, half, 0.5, safe_spot):
			return _resolve_open(lead_pos - dir * 4.5)
	return safe_spot


func ward_pursue(_next: Vector3, _shift: Vector3) -> void:
	_clear_pending_snatch()
	_clear_pending_swing()
	_ward_pause_left = 0.4


func ward_end(_exiting: bool) -> void:
	_ward_phase_active = 0
	_clear_pending_snatch()
	_clear_pending_swing()


func _on_beaten() -> void:
	_clear_pending_snatch()
	_clear_pending_swing()
	release_knot()
	if _knot_cord != null and is_instance_valid(_knot_cord):
		_knot_cord.hide()
	if _knot_art != null and is_instance_valid(_knot_art):
		_knot_art.hide()
	if _sweep_trail != null and is_instance_valid(_sweep_trail):
		_sweep_trail.hide()
	super()


func _exit_tree() -> void:
	_clear_pending_snatch()
	_clear_pending_swing()
	_clear_knot_visuals()
	knotted_rats.clear()
	super()
