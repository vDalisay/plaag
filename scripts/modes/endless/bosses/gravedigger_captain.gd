extends "res://scripts/modes/endless/bosses/pits_hunt.gd"
## The Gravedigger Captain (Plague Pits Exterminator).
## Digs trenches that cut across the street, blocking the Colony via NavField
## (plus a matching physics barrier for the Lead Rat), never sealing the Lead Rat
## into a pocket. Marks each cave-in in enemy ink before collapsing the earth on
## rats caught inside, then closes trenches so the street opens again.

const Drawings := preload("res://scripts/modes/endless/bosses/gravedigger_captain_meshes.gd")
const HEAVE_AT := 0.45
const Light := preload("res://scripts/modes/endless/church/light.gd")

const DIG_MARK_TIME := 1.05
const TRENCH_LENGTH := 9.2
const TRENCH_BLOCK_HALF := 0.55
const TRENCH_CAVE_HALF := 2.05
const TRENCH_OPEN_TIME := 3.2
const TRENCH_WARD_OPEN_TIME := 1.8
const CAVE_WARN_TIME := 1.35
const TRENCH_CLOSE_DELAY := 1.4
const MAX_OPEN_TRENCHES := 3
const POCKET_MIN_CELLS := 80
const POCKET_MIN_REACH := 12.0
const LEAD_CLEARANCE := 1.85

var trenches: Array[Dictionary] = []
var pending_dig: Dictionary = {}
var trenches_dug := 0
var trenches_closed := 0
var cave_ins := 0
var cave_in_kills := 0
var pocket_rejections := 0
var _next_tamp := 0.0
var _ordered_trench: Dictionary = {}

var _ward_phase_active := 0
var _ward_dug := 0
var _ward_next_dig_in := 0.0


func runs_during_ward() -> bool:
	return true


## Which drawings he is in (gravedigger_captain_meshes.gd): each of his Ward's trenches is
## dug on the dig's own drawings (`ward_dig`), timed by its mark, so that the spade goes
## in as it opens, and he heaves on it for half a second after (`ward_dug`).
func pose_action() -> String:
	if action == "ward":
		if _ward_digging():
			return "ward_dig"
		if not trenches.is_empty() and bool(trenches[-1]["ward"]) and trenches[-1]["state"] == "open" and float(trenches[-1]["state_t"]) < 0.5:
			return "ward_dug"
	return super()


func pose_phase() -> float:
	if action == "ward" and _ward_digging():
		return clampf(float(pending_dig["t"]) / maxf(0.05, float(pending_dig["dur"])), 0.0, 1.0)
	return super()


func _ward_digging() -> bool:
	return not pending_dig.is_empty() and bool(pending_dig.get("ward", false))


func ward_goal(phase_num: int) -> int:
	return 3 if phase_num >= 2 else 2


func travel(delta: float, lead: Node3D) -> void:
	var dist: float = flat_dist(global_position, lead.global_position)
	approach(lead.global_position, 4.9 if dist > 12.0 else walk_speed, delta)


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "recover", "rest", "tamp_rest", "spadeful_rest", "cave":
			enter("walk", 1.35)
		"walk":
			if flat_dist(global_position, target_at) > 13.0:
				enter("walk", 0.45)
				return
			beat_count += 1
			if not has_meta("journeyman"):
				if age >= _next_tamp and flat_dist(global_position, lead.global_position) <= 4.0:
					_tamp(lead)
					return
				if beat_count % 3 == 0:
					_spadeful(target_at)
					return
			var trench := {}
			if defence.knot.is_finite():
				var axis := heading.cross(Vector3.UP).normalized()
				if can_place_trench(target_at, axis, TRENCH_LENGTH, lead.global_position):
					trench = {"origin": target_at, "axis": axis, "length": TRENCH_LENGTH}
			if not begin_dig_trench(target_at, _lead_heading(lead), false, trench):
				enter("walk", 0.75)
		"mark_dig":
			_finish_pending_dig()
			enter("recover", 1.45, true)
		"tamp":
			var at := zone.danger_center
			strike_mark(lead, zone)
			land(lead, at, 0.4, heading)
			Vfx.play(get_tree(), &"stomp", at, heading, 2.2)
			Vfx.play(get_tree(), &"topple", at, heading)
			enter("tamp_rest", 1.3, true)
		"spadeful":
			var nearest := landings[0].danger_center
			for mark in landings:
				strike_mark(lead, mark)
				var at := mark.danger_center
				Vfx.play(get_tree(), &"topple", at, heading)
				if at.distance_squared_to(lead.global_position) < nearest.distance_squared_to(lead.global_position):
					nearest = at
			land(lead, nearest, 0.33, heading)
			enter("spadeful_rest", 1.3, true)


func _tamp(lead: Node3D) -> void:
	_next_tamp = age + 6.0
	aim(lead.global_position)
	enter("tamp", 1.35)
	circle(global_position + heading * 2.6, 2.8)


func _spadeful(at: Vector3) -> void:
	aim(at)
	enter("spadeful", 1.4)
	for i in range(-1, 2):
		mark_landing(global_position + heading.rotated(Vector3.UP, i * 0.54) * 7.0, 1.8)


func fly() -> void:
	if action != "spadeful" or remaining > duration * (1.0 - HEAVE_AT):
		return
	if flights.is_empty():
		# Half a blade beyond the socket on the drawing that let go.
		var pose: Dictionary = Drawings.POSES[figure.pose_key]
		var axis: Vector3 = pose.axis.normalized()
		released_at = figure.block.to_global(pose.grip + axis * (Drawings.SHAFT + 0.5 * pose.get("blade", 1.0)))
		for mark in landings:
			flights.append(Marks.thrown(self, "clod", 2.0))
	var t := 1.0 - remaining / (duration * (1.0 - HEAVE_AT))
	for i in flights.size():
		flights[i].global_position = Marks.toss(released_at, landings[i].danger_center, t, released_at.y + 2.5)
		var clod := flights[i] as Marks.Token
		var roll := (t - 0.5) * 0.9 * (-1.0 if i == 1 else 1.0)
		clod.quaternion = Quaternion(clod.block.basis.z.normalized(), roll)


## Dev (playground.gd): `dig` marks a trench where his turn would.
func playground_move(move_name: String) -> bool:
	if move_name == "tamp":
		if has_meta("journeyman") or not playground_in_range(4.0):
			return false
		_tamp(lead_rat())
		return true
	if move_name == "spadeful":
		if has_meta("journeyman") or not playground_in_range(8.0, 6.0):
			return false
		_spadeful(lead_rat().global_position)
		return true
	if move_name != "dig":
		return super(move_name)
	if not playground_in_range(13.0):
		return false
	var lead := lead_rat()
	var target_at := defence.target(lead.global_position)
	var trench := {}
	if defence.knot.is_finite():
		var axis := heading.cross(Vector3.UP).normalized()
		if can_place_trench(target_at, axis, TRENCH_LENGTH, lead.global_position):
			trench = {"origin": target_at, "axis": axis, "length": TRENCH_LENGTH}
	if not begin_dig_trench(target_at, _lead_heading(lead), false, trench):
		return false
	beat_count += 1
	return true


func _lead_heading(lead: Node3D) -> Vector3:
	if lead != null and is_instance_valid(lead):
		var v: Variant = lead.get("velocity")
		if v is Vector3:
			var flat_v := Vector3((v as Vector3).x, 0.0, (v as Vector3).z)
			if flat_v.length_squared() > 0.25:
				return flat_v.normalized()
	var to_lead := flat(lead.global_position - global_position) if lead != null else heading
	return to_lead.normalized() if to_lead.length_squared() > 0.01 else Vector3.RIGHT


func _light_mgr() -> Light:
	var parent_node := get_parent()
	if parent_node != null:
		var church: Variant = parent_node.get("church")
		if church != null and is_instance_valid(church):
			var lm: Variant = church.get("light")
			if lm is Light:
				return lm as Light
	return null


func _base_nav() -> NavField:
	if colony == null:
		return null
	if colony._base_nav != null:
		return colony._base_nav
	return colony.nav


func _make_blocker(origin: Vector3, axis: Vector3, length: float) -> Dictionary:
	var x_axis := Vector3(axis.x, 0.0, axis.z).normalized()
	if x_axis.length_squared() < 0.01:
		x_axis = Vector3.RIGHT
	var z_axis := x_axis.cross(Vector3.UP).normalized()
	var xf := Transform3D(Basis(x_axis, Vector3.UP, z_axis), Vector3(origin.x, 0.0, origin.z))
	return {"xf": xf, "half": Vector2(length * 0.5, TRENCH_BLOCK_HALF)}


func _collect_blockers(extra_blocker: Dictionary = {}) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: Dictionary in trenches:
		if bool(t.get("blocking", false)):
			out.append(t["blocker"] as Dictionary)
	if not extra_blocker.is_empty():
		out.append(extra_blocker)
	return out


## True if a trench at (`origin`, `axis`, `length`) keeps the Lead Rat out of
## the trench blocker itself and never seals the Lead Rat into a closed pocket.
func can_place_trench(origin: Vector3, axis: Vector3, length: float, lead_pos: Vector3) -> bool:
	var x_axis := Vector3(axis.x, 0.0, axis.z).normalized()
	if x_axis.length_squared() < 0.01:
		return false
	var z_axis := x_axis.cross(Vector3.UP).normalized()
	var rel_lead := Vector3(lead_pos.x - origin.x, 0.0, lead_pos.z - origin.z)
	var lx: float = rel_lead.dot(x_axis)
	var lz: float = rel_lead.dot(z_axis)
	if absf(lx) <= length * 0.5 + 0.6 and absf(lz) <= TRENCH_BLOCK_HALF + LEAD_CLEARANCE:
		return false
	var nav := _base_nav()
	if nav == null:
		return true
	if not nav.bounds.grow(-1.5).has_point(Vector2(origin.x, origin.z)):
		return false
	var candidate := _make_blocker(origin, x_axis, length)
	var all_blockers: Array[Dictionary] = _collect_blockers(candidate)
	if nav.would_seal_pocket(Vector2(lead_pos.x, lead_pos.z), all_blockers, POCKET_MIN_CELLS, POCKET_MIN_REACH):
		pocket_rejections += 1
		return false
	return true


## Picks a safe trench line across the street near `lead_pos` without ever sealing
## the Lead Rat into a pocket. Returns empty Dictionary if none is safe.
func choose_safe_trench(lead_pos: Vector3, travel_dir: Vector3, desired_length := TRENCH_LENGTH) -> Dictionary:
	var forward := Vector3(travel_dir.x, 0.0, travel_dir.z).normalized()
	if forward.length_squared() < 0.01:
		forward = Vector3.RIGHT
	var across := forward.cross(Vector3.UP).normalized()
	var lengths: Array[float] = []
	lengths.append(desired_length)
	lengths.append(desired_length * 0.72)
	lengths.append(desired_length * 0.52)
	var offsets: Array[Vector2] = []
	offsets.append(Vector2(3.6, 0.0))
	offsets.append(Vector2(-3.6, 0.0))
	offsets.append(Vector2(4.4, 1.8))
	offsets.append(Vector2(4.4, -1.8))
	offsets.append(Vector2(0.0, 3.8))
	offsets.append(Vector2(0.0, -3.8))
	var tilts: Array[float] = []
	tilts.append(0.0)
	tilts.append(0.45)
	tilts.append(-0.45)
	tilts.append(PI * 0.5)
	for len_try: float in lengths:
		for off: Vector2 in offsets:
			var center := Vector3(lead_pos.x, 0.0, lead_pos.z) + forward * off.x + across * off.y
			for tilt: float in tilts:
				var axis := across.rotated(Vector3.UP, tilt)
				axis.y = 0.0
				axis = axis.normalized()
				if can_place_trench(center, axis, len_try, lead_pos):
					return {"origin": center, "axis": axis, "length": len_try}
	return {}


## Begins the enemy-ink dig telegraph before cutting a trench across the street.
func begin_dig_trench(lead_pos: Vector3, travel_dir: Vector3, is_ward := false, forced_spec: Dictionary = {}) -> bool:
	_clear_pending_dig()
	var spec: Dictionary = forced_spec if not forced_spec.is_empty() else choose_safe_trench(lead_pos, travel_dir, TRENCH_LENGTH)
	if spec.is_empty():
		return false
	var origin: Vector3 = spec["origin"] as Vector3
	var axis: Vector3 = (spec["axis"] as Vector3).normalized()
	var length: float = float(spec["length"])
	var start_pt: Vector3 = origin - axis * (length * 0.5)
	var mark_time: float = DIG_MARK_TIME * (0.85 if is_ward else 1.0)
	var lane: Light.Patch = null
	var lm := _light_mgr()
	if lm != null:
		lane = lm.open(Light.LANE, start_pt, axis, Vector2(length, TRENCH_BLOCK_HALF + 0.35), 3)
		lane.gaps(0, [])
		lane.warn(0.0)
	var dz := world_zone("TrenchDigMark", origin)
	dz.set_meta(&"priority_telegraph", true)
	dz.set_circle(origin, minf(length * 0.45, 3.2), mark_time)
	pending_dig = {
		"origin": origin,
		"axis": axis,
		"length": length,
		"ward": is_ward,
		"lane": lane,
		"zone": dz,
		"t": 0.0,
		"dur": mark_time,
	}
	if not is_ward:
		aim(origin)
		enter("mark_dig", mark_time)
	return true


func _clear_pending_dig() -> void:
	if pending_dig.is_empty():
		return
	var lane: Light.Patch = pending_dig.get("lane") as Light.Patch
	if lane != null:
		lane.close()
	var dz: DangerZone = pending_dig.get("zone") as DangerZone
	if dz != null and is_instance_valid(dz):
		dz.retire()
	pending_dig.clear()


func _finish_pending_dig() -> void:
	if pending_dig.is_empty():
		return
	var spec: Dictionary = pending_dig.duplicate()
	_clear_pending_dig()
	var lead := lead_rat()
	var lead_pos: Vector3 = lead.global_position if lead != null else global_position
	var origin: Vector3 = spec["origin"] as Vector3
	var axis: Vector3 = spec["axis"] as Vector3
	var length: float = float(spec["length"])
	# Re-verify pocket safety right as the ground opens (Lead Rat may have moved).
	if not can_place_trench(origin, axis, length, lead_pos):
		var fallback := choose_safe_trench(lead_pos, axis.cross(Vector3.UP).normalized(), length)
		if fallback.is_empty():
			return
		origin = fallback["origin"] as Vector3
		axis = fallback["axis"] as Vector3
		length = float(fallback["length"])
	open_trench(origin, axis, length, bool(spec["ward"]))


## Opens a blocking trench line on NavField and spawns its physics collider and visuals.
func open_trench(origin: Vector3, axis: Vector3, length: float, is_ward := false) -> Dictionary:
	if trenches.size() >= MAX_OPEN_TRENCHES:
		_close_trench(0)
	var x_axis := Vector3(axis.x, 0.0, axis.z).normalized()
	var z_axis := x_axis.cross(Vector3.UP).normalized()
	var blocker := _make_blocker(origin, x_axis, length)
	var start_pt: Vector3 = origin - x_axis * (length * 0.5)
	var end_pt: Vector3 = origin + x_axis * (length * 0.5)
	# Physics barrier on layer 1 so the Lead Rat cannot cross the open trench either.
	Squares.lane(get_parent(), start_pt, end_pt, TRENCH_BLOCK_HALF)
	var body := StaticBody3D.new()
	body.name = "TrenchWall_%d" % trenches_dug
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(length, 2.2, TRENCH_BLOCK_HALF * 2.0)
	shape.shape = box
	body.add_child(shape)
	body.top_level = true
	add_child(body)
	body.global_transform = Transform3D(Basis(x_axis, Vector3.UP, z_axis), Vector3(origin.x, 1.0, origin.z))
	var trench_patch: Light.Patch = null
	var lm := _light_mgr()
	if lm != null:
		trench_patch = lm.open(Light.LANE, start_pt, x_axis, Vector2(length, TRENCH_BLOCK_HALF + 0.22), 3)
		trench_patch.gaps(0, [])
		trench_patch.warn(0.35)
	var band: MeshInstance3D = null
	var markers: Array[Node3D] = []
	if figure != null:
		band = Marks.band(self)
		var pts := PackedVector3Array([
			start_pt + Vector3.UP * 0.12,
			origin + Vector3.UP * 0.12,
			end_pt + Vector3.UP * 0.12,
		])
		Marks.stroke(band, pts, TRENCH_BLOCK_HALF * 1.4, Color("191512"), Marks.over_crowd(self))
		for end_pos: Vector3 in [start_pt, end_pt]:
			var m := Marks.token(self, "block", 0.072)
			m.global_position = end_pos + Vector3.UP * 0.25
			markers.append(m)
	var trench := {
		"origin": origin,
		"axis": x_axis,
		"normal": z_axis,
		"length": length,
		"block_half": TRENCH_BLOCK_HALF,
		"cave_half": TRENCH_CAVE_HALF,
		"blocker": blocker,
		"blocking": true,
		"ward": is_ward,
		"state": "open",
		"state_t": 0.0,
		"open_dur": TRENCH_WARD_OPEN_TIME if is_ward else TRENCH_OPEN_TIME,
		"cave_warn_dur": CAVE_WARN_TIME * (0.85 if is_ward and _ward_phase_active >= 2 else 1.0),
		"body": body,
		"trench_patch": trench_patch,
		"cave_patch": null,
		"cave_zone": null,
		"band": band,
		"markers": markers,
	}
	trenches.append(trench)
	trenches_dug += 1
	_sync_nav_blockers()
	if DisplayServer.get_name() != "headless":
		land(lead_rat(), origin, 0.36, axis)
		Vfx.play(get_tree(), &"stomp", origin, Vector3.ZERO, 2.2)
		Vfx.play(get_tree(), &"stomp", start_pt.lerp(origin, 0.5), Vector3.ZERO, 1.4)
		Vfx.play(get_tree(), &"stomp", end_pt.lerp(origin, 0.5), Vector3.ZERO, 1.4)
	return trench


func _sync_nav_blockers() -> void:
	if colony == null or not is_instance_valid(colony):
		return
	var active_blockers: Array[Dictionary] = _collect_blockers()
	if active_blockers.is_empty():
		colony.clear_dynamic_blockers(get_instance_id())
	else:
		colony.set_dynamic_blockers(get_instance_id(), active_blockers)


## True if world XZ `pt` falls inside the marked cave-in corridor of `trench`.
func point_in_trench_cave(pt: Vector3, trench: Dictionary) -> bool:
	var origin: Vector3 = trench["origin"] as Vector3
	var x_axis: Vector3 = trench["axis"] as Vector3
	var z_axis: Vector3 = trench["normal"] as Vector3
	var half_len: float = float(trench["length"]) * 0.5 + 0.35
	var cave_half: float = float(trench["cave_half"])
	var rel_x: float = pt.x - origin.x
	var rel_z: float = pt.z - origin.z
	var lx: float = rel_x * x_axis.x + rel_z * x_axis.z
	var lz: float = rel_x * z_axis.x + rel_z * z_axis.z
	return absf(lx) <= half_len and absf(lz) <= cave_half


func during(delta: float, lead: Node3D) -> void:
	for mark in landings:
		mark.danger_time_left = maxf(0.01, remaining - delta)
	if not pending_dig.is_empty():
		pending_dig["t"] = float(pending_dig["t"]) + delta
		var dur: float = maxf(0.05, float(pending_dig["dur"]))
		var frac: float = clampf(float(pending_dig["t"]) / dur, 0.0, 1.0)
		var lane: Light.Patch = pending_dig.get("lane") as Light.Patch
		if lane != null:
			lane.warn(frac)
		var dz: DangerZone = pending_dig.get("zone") as DangerZone
		if dz != null and is_instance_valid(dz):
			dz.danger_time_left = maxf(0.01, dur - float(pending_dig["t"]))
	_step_trenches(delta, lead)
	# Follow the trench's clock, including its first tick (zero elapsed).
	# Hunt subtracts this delta after during(), before choosing the pose.
	if action == "cave":
		remaining = delta
		if _ordered_trench.state == "cave_warn":
			remaining += _ordered_trench.cave_warn_dur - _ordered_trench.state_t
		else:
			_ordered_trench = {}


func _step_trenches(delta: float, lead: Node3D) -> void:
	for i in range(trenches.size() - 1, -1, -1):
		var t: Dictionary = trenches[i]
		t["state_t"] = float(t["state_t"]) + delta
		var st: String = str(t["state"])
		if st == "open":
			if float(t["state_t"]) >= float(t["open_dur"]):
				_begin_cave_in_warn(t)
		elif st == "cave_warn":
			var warn_dur: float = maxf(0.05, float(t["cave_warn_dur"]))
			var frac: float = clampf(float(t["state_t"]) / warn_dur, 0.0, 1.0)
			var cp: Light.Patch = t.get("cave_patch") as Light.Patch
			if cp != null:
				cp.warn(frac)
			var cz: DangerZone = t.get("cave_zone") as DangerZone
			if cz != null and is_instance_valid(cz):
				cz.danger_time_left = maxf(0.01, warn_dur - float(t["state_t"]))
			if float(t["state_t"]) >= warn_dur:
				_execute_cave_in(t, lead)
		elif st == "closing":
			if float(t["state_t"]) >= TRENCH_CLOSE_DELAY:
				_close_trench(i)


func _begin_cave_in_warn(t: Dictionary) -> void:
	t["state"] = "cave_warn"
	t["state_t"] = 0.0
	var origin: Vector3 = t["origin"] as Vector3
	var x_axis: Vector3 = t["axis"] as Vector3
	var length: float = float(t["length"])
	var cave_half: float = float(t["cave_half"])
	var start_pt: Vector3 = origin - x_axis * (length * 0.5)
	var lm := _light_mgr()
	if lm != null:
		var cp := lm.open(Light.LANE, start_pt, x_axis, Vector2(length, cave_half), 3)
		cp.gaps(0, [])
		cp.warn(0.0)
		t["cave_patch"] = cp
	var cz := world_zone("TrenchCaveIn", origin)
	cz.set_meta(&"priority_telegraph", true)
	cz.set_circle(origin, maxf(cave_half, length * 0.42), float(t["cave_warn_dur"]))
	t["cave_zone"] = cz
	if action == "walk":
		_ordered_trench = t
		enter("cave", t["cave_warn_dur"])
		aim(origin)


func _execute_cave_in(t: Dictionary, lead: Node3D) -> void:
	var span: Vector3 = t.axis * (t.length * 0.5 + 0.35)
	Squares.lane(get_parent(), t.origin - span, t.origin + span, t.cave_half)
	t["state"] = "closing"
	t["state_t"] = 0.0
	cave_ins += 1
	var cp: Light.Patch = t.get("cave_patch") as Light.Patch
	if cp != null:
		cp.burn()
		cp.close()
		t["cave_patch"] = null
	var cz: DangerZone = t.get("cave_zone") as DangerZone
	if cz != null and is_instance_valid(cz):
		cz.retire()
	t["cave_zone"] = null
	var killed := 0
	if colony != null and colony.sim != null and colony.sim.rat_count() > 0:
		var sim: ColonySim = colony.sim
		for rid: int in sim.rat_ids():
			if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
				continue
			if point_in_trench_cave(sim.rat_position(rid), t):
				sim.kill_rat(rid)
				killed += 1
		if killed > 0:
			colony.settle()
			cave_in_kills += killed
	if lead != null and is_instance_valid(lead) and not bool(lead.get("is_dead")) and not bool(lead.get("is_hidden")):
		if point_in_trench_cave(lead.global_position, t):
			lead.hit(1.5, t["origin"] as Vector3, "cave_in")
	if DisplayServer.get_name() != "headless":
		var origin: Vector3 = t["origin"] as Vector3
		var x_axis: Vector3 = t["axis"] as Vector3
		var half_len: float = float(t["length"]) * 0.5
		Vfx.play(get_tree(), &"topple", origin, Vector3.ZERO, 2.6)
		Vfx.play(get_tree(), &"stomp", origin - x_axis * (half_len * 0.6), Vector3.ZERO, 1.8)
		Vfx.play(get_tree(), &"stomp", origin + x_axis * (half_len * 0.6), Vector3.ZERO, 1.8)
		land(lead, origin, 0.54, x_axis)
	if bool(t["ward"]) and raid != null and raid.active:
		raid.steps += 1


func _close_trench(idx: int) -> void:
	if idx < 0 or idx >= trenches.size():
		return
	var t: Dictionary = trenches[idx]
	trenches.remove_at(idx)
	trenches_closed += 1
	var body: StaticBody3D = t.get("body") as StaticBody3D
	if body != null and is_instance_valid(body):
		body.queue_free()
	var tp: Light.Patch = t.get("trench_patch") as Light.Patch
	if tp != null:
		tp.close()
	var cp: Light.Patch = t.get("cave_patch") as Light.Patch
	if cp != null:
		cp.close()
	var cz: DangerZone = t.get("cave_zone") as DangerZone
	if cz != null and is_instance_valid(cz):
		cz.retire()
	var band: MeshInstance3D = t.get("band") as MeshInstance3D
	if band != null and is_instance_valid(band):
		band.queue_free()
	var m_list: Variant = t.get("markers")
	if m_list is Array:
		for m: Variant in m_list as Array:
			if m is Node3D and is_instance_valid(m):
				(m as Node3D).queue_free()
	_sync_nav_blockers()


func _close_all_trenches() -> void:
	while not trenches.is_empty():
		_close_trench(trenches.size() - 1)
	if colony != null and is_instance_valid(colony):
		colony.clear_dynamic_blockers(get_instance_id())


# ------------------------------------------------------------------ Ward hooks
func ward_begin(phase_num: int) -> void:
	_clear_pending_dig()
	_ward_phase_active = phase_num
	_ward_dug = 0
	_ward_next_dig_in = 0.2


func ward_tick(delta: float) -> bool:
	var goal: int = ward_goal(_ward_phase_active)
	if raid != null and raid.steps >= goal:
		return true
	if not pending_dig.is_empty():
		if float(pending_dig["t"]) >= float(pending_dig["dur"]):
			_finish_pending_dig()
			_ward_dug += 1
			_ward_next_dig_in = 1.6 if _ward_phase_active >= 2 else 2.1
		return false
	if _ward_dug < goal:
		_ward_next_dig_in -= delta
		if _ward_next_dig_in <= 0.0:
			var lead := lead_rat()
			var lead_pos: Vector3 = lead.global_position if lead != null else global_position
			var dir := _lead_heading(lead).rotated(Vector3.UP, float(_ward_dug) * 0.9)
			if not begin_dig_trench(lead_pos, dir, true):
				_ward_next_dig_in = 0.5
	return raid != null and raid.steps >= goal


func ward_bait() -> Vector3:
	var lead := lead_rat()
	var lead_pos: Vector3 = lead.global_position if lead != null else global_position
	# Pick an open dodge spot outside any trench cave-in corridor.
	for i in 8:
		var ang: float = float(i) * TAU / 8.0
		var cand := Vector3(lead_pos.x + cos(ang) * 4.5, 0.0, lead_pos.z + sin(ang) * 4.5)
		if colony != null and colony.nav != null and colony.nav.is_blocked_xy(cand.x, cand.z):
			continue
		var safe := true
		for t: Dictionary in trenches:
			if point_in_trench_cave(cand, t):
				safe = false
				break
		if safe:
			return cand
	return lead_pos


func ward_pursue(_next: Vector3, _shift: Vector3) -> void:
	_clear_pending_dig()
	_close_all_trenches()
	_ward_next_dig_in = 0.4


func ward_end(_exiting: bool) -> void:
	_clear_pending_dig()
	_ward_phase_active = 0
	if _exiting:
		_close_all_trenches()


func _on_beaten() -> void:
	_clear_pending_dig()
	_close_all_trenches()
	super()


func _exit_tree() -> void:
	_clear_pending_dig()
	_close_all_trenches()
	super()
