extends "res://scripts/modes/endless/bosses/pits_hunt.gd"
## The Field-Burner (Countryside Exterminator).
## Sets the stubble alight in lines of fire that creep downwind a few metres a
## second and close pockets from either side, always leaving a runnable gap
## verified against NavField.would_seal_pocket(). Reuses shared wind (wind.gd)
## and WeaponComponent.FirePatch for burning.

const Drawings := preload("res://scripts/modes/endless/bosses/field_burner_meshes.gd")
const SHEAF_STEP := 0.2
const SHEAF_COUNT := 4
const Light := preload("res://scripts/modes/endless/church/light.gd")
const Cast := preload("res://scripts/modes/endless/bosses/ward_cast.gd")
const Wind := preload("res://scripts/modes/endless/bosses/wind.gd")

const LINE_MARK_TIME := 1.10
const LINE_WARD_MARK_TIME := 0.90
const LINE_LENGTH := 11.0
const PINCER_LENGTH := 9.8
const LINE_HALF_WIDTH := 0.85
const GAP_WIDTH := 3.4
const CREEP_SPEED := 2.8
const WARD2_CREEP_SPEED := 3.3
const MAX_TRAVEL := 13.5
const WARD_MAX_TRAVEL := 15.5
const FIRE_PATCH_RADIUS := 0.85
const FIRE_BURN_DELAY := 0.25
const FIRE_WOUND_EVERY := 0.35
const FIRE_TICK := 0.15
const MAX_ACTIVE_LINES := 4
const POCKET_MIN_CELLS := 80
const POCKET_MIN_REACH := 12.0
const LEAD_IGNITION_CLEARANCE := 2.0
const WARD_LINE_PERIOD := 4.0

var wind_dir := Vector3(1.0, 0.0, 0.0)
var wind_turns := 0
var pending_lines: Array[Dictionary] = []
var fire_lines: Array[Dictionary] = []
var ward_stacks: Array[Dictionary] = []

## Telemetry for checks and film.
var lines_marked := 0
var lines_lit := 0
var line_burns := 0
var line_burned_ids: Dictionary = {}
var pocket_rejections := 0
var ward_stacks_broken := 0

var _field_turn := 0
var _round_ready := 0.0
var _lighting: Array[Dictionary] = []
var _wind_wisps: Array[Node3D] = []
var _fire_dwell: Dictionary = {}      # rat id -> seconds inside fire line since last wound
var _fire_tick_left := 0.0
var _vfx_tick_left := 0.0
var _ward_phase_active := 0
var _ward_line_left := 0.0
## When the Ward's last lines caught, and how long his torch is drawn laying them.
var _ward_lit_at := -9.0
const WARD_LIT := 0.45


func _ready() -> void:
	super()
	wind_dir = Wind.pick_dir(_rng)
	if figure != null:
		var count: int = 2 if Settings.effects_level == 0 else 4
		_wind_wisps = Wind.spawn_wisps(self, global_position, count, 0.044)


func runs_during_ward() -> bool:
	return true


func ward_goal(phase_num: int) -> int:
	return 3 if phase_num >= 2 else 2


## His Ward's lines are drawn as his own (field_burner_meshes.gd): the torch raised while they
## are marked (`ward_line`), and laid along the stubble as they catch (`ward_lit`).
func pose_action() -> String:
	if action == "ward" and not pending_lines.is_empty():
		return "ward_line"
	if action == "ward" and age - _ward_lit_at < WARD_LIT:
		return "ward_lit"
	return super()


func pose_phase() -> float:
	if action == "ward" and not pending_lines.is_empty():
		var m: Dictionary = pending_lines[0]
		return clampf(float(m["t"]) / maxf(0.05, float(m["dur"])), 0.0, 1.0)
	if action == "ward" and age - _ward_lit_at < WARD_LIT:
		return (age - _ward_lit_at) / WARD_LIT
	return super()


## Turns the wind to a noticeably different heading (used between Wards).
func turn_wind(angle_delta := 0.0) -> void:
	wind_dir = Wind.turn_dir(wind_dir, _rng, angle_delta)
	wind_turns += 1


func travel(delta: float, lead: Node3D) -> void:
	var dist: float = flat_dist(global_position, lead.global_position)
	if dist > 10.5:
		approach(lead.global_position, 4.7, delta)
	elif dist < 4.2:
		var away: Vector3 = flat(global_position - lead.global_position).normalized()
		if away.length_squared() < 0.01:
			away = -wind_dir
		approach(global_position + away * 3.0, walk_speed * 0.85, delta)
	else:
		var upwind_flank: Vector3 = flat(lead.global_position) - wind_dir * 6.0 + Wind.cross_dir(wind_dir) * (3.5 if int(age * 0.4) % 2 == 0 else -3.5)
		approach(upwind_flank, walk_speed, delta)


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "recover", "sheaf_rest", "round_rest":
			enter("walk", 1.45)
		"walk":
			if flat_dist(global_position, target_at) > 16.0:
				enter("walk", 0.5)
				return
			if not has_meta("journeyman"):
				if age >= _round_ready and flat_dist(global_position, lead.global_position) <= 4.2:
					_begin_round(lead)
					return
				_field_turn += 1
				if _field_turn % 3 == 0:
					_begin_sheaf(lead)
					return
			beat_count += 1
			var pincer: bool = (beat_count % 2 == 0)
			if not begin_fire_lines(target_at, pincer, false):
				enter("walk", 0.7)
		"sheaf":
			_burst(lead)
			enter("sheaf_rest", 1.3, true, true)
		"round":
			strike_mark(lead, zone)
			land(lead, zone.danger_center, 0.38, heading)
			zone.patch.burn()
			for i in 16:
				var spoke := heading.rotated(Vector3.UP, TAU * i / 16.0)
				Vfx.play(get_tree(), &"enemy_flame", zone.danger_center + spoke * 3.1, spoke, 1.5)
			enter("round_rest", 1.3, true)
		"mark_line":
			_ignite_pending_lines()
			enter("ignite", 0.45)
		"ignite":
			enter("recover", 1.35, true)


func _begin_round(lead: Node3D) -> bool:
	aim(lead.global_position)
	enter("round", 1.5)
	zone = HarbourMark.new().ring(self, 1.8, 4.4)
	if not zone:
		enter("walk", 0.5)
		return false
	_round_ready = age + 6.0
	return true


func _begin_sheaf(lead: Node3D) -> void:
	aim(lead.global_position)
	enter("sheaf", 1.6)
	var first := flat(global_position) + heading * clampf(flat_dist(global_position, focus), 7.0, 9.0)
	for i in SHEAF_COUNT:
		mark_landing(first + wind_dir * (2.4 * i), 1.5, SHEAF_STEP * i)


func _burst(lead: Node3D) -> void:
	var mark: DangerZone = landings.pop_front()
	strike_mark(lead, mark)
	land(lead, mark.danger_center, 0.31, wind_dir)
	Vfx.play(get_tree(), &"enemy_flame", mark.danger_center, wind_dir, 1.6)
	mark.retire()
	if not flights.is_empty():
		var sheaf: Node3D = flights.pop_back()
		sheaf.hide()
		sheaf.queue_free()


## Dev (playground.gd): `line` marks one line of fire upwind of the Lead Rat where his
## turn would, `pincer` the two that close on him from either side. A layout that
## would seal him in is refused, and the move waits for the next turn.
func playground_move(move_name: String) -> bool:
	if move_name in ["sheaf", "round"]:
		if has_meta("journeyman") or not playground_in_range(4.2 if move_name == "round" else 16.0):
			return false
		if move_name == "round":
			return _begin_round(lead_rat())
		_begin_sheaf(lead_rat())
		return true
	if move_name not in ["line", "pincer"]:
		return super(move_name)
	if not playground_in_range(16.0):
		return false
	beat_count += 1
	return begin_fire_lines(defence.target(lead_rat().global_position), move_name == "pincer", false)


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


func _resolve_open(p: Vector3) -> Vector3:
	var flat_p := Vector3(p.x, 0.0, p.z)
	if colony != null and colony.nav != null:
		var r: Vector2 = colony.nav.resolve_xy(Vector2(flat_p.x, flat_p.z))
		return Vector3(r.x, 0.0, r.y)
	return flat_p


## Splits a line into 1 or 2 continuous burning segments, excluding its runnable gap.
static func line_segments(
	origin: Vector3, axis: Vector3, length: float, gap_offset: float, gap_half: float
) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var half_len: float = length * 0.5
	var x_axis := Vector3(axis.x, 0.0, axis.z).normalized()
	if x_axis.length_squared() < 0.01:
		x_axis = Vector3.RIGHT
	if is_nan(gap_offset) or gap_half <= 0.0:
		out.append({
			"from": -half_len,
			"to": half_len,
			"center": origin,
			"start": origin - x_axis * half_len,
			"end": origin + x_axis * half_len,
			"length": length,
		})
		return out
	var g0: float = clampf(gap_offset - gap_half, -half_len, half_len)
	var g1: float = clampf(gap_offset + gap_half, -half_len, half_len)
	if g0 - (-half_len) >= 0.9:
		var seg_len: float = g0 + half_len
		var mid_off: float = (-half_len + g0) * 0.5
		out.append({
			"from": -half_len,
			"to": g0,
			"center": origin + x_axis * mid_off,
			"start": origin - x_axis * half_len,
			"end": origin + x_axis * g0,
			"length": seg_len,
		})
	if half_len - g1 >= 0.9:
		var seg_len: float = half_len - g1
		var mid_off: float = (g1 + half_len) * 0.5
		out.append({
			"from": g1,
			"to": half_len,
			"center": origin + x_axis * mid_off,
			"start": origin + x_axis * g1,
			"end": origin + x_axis * half_len,
			"length": seg_len,
		})
	return out


func _spec_blockers(spec: Dictionary, shift := Vector3.ZERO) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var origin: Vector3 = (spec["origin"] as Vector3) + shift
	var x_axis: Vector3 = (spec["axis"] as Vector3).normalized()
	var z_axis: Vector3 = x_axis.cross(Vector3.UP).normalized()
	var length: float = float(spec["length"])
	var half_w: float = float(spec.get("half_width", LINE_HALF_WIDTH))
	var gap_off: float = float(spec.get("gap_offset", NAN))
	var gap_h: float = float(spec.get("gap_half", 0.0))
	for seg: Dictionary in line_segments(origin, x_axis, length, gap_off, gap_h):
		var seg_c: Vector3 = seg["center"] as Vector3
		var seg_len: float = float(seg["length"])
		var xf := Transform3D(Basis(x_axis, Vector3.UP, z_axis), Vector3(seg_c.x, 0.0, seg_c.z))
		out.append({"xf": xf, "half": Vector2(seg_len * 0.5, half_w)})
	return out


func _collect_fire_blockers(extra_specs: Array[Dictionary], shift := Vector3.ZERO) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for line: Dictionary in fire_lines:
		for b: Dictionary in _spec_blockers(line, Vector3.ZERO):
			out.append(b)
	for spec: Dictionary in extra_specs:
		for b: Dictionary in _spec_blockers(spec, shift):
			out.append(b)
	return out


## True if `pt` lies inside a burning segment of `spec` (false in its gap).
static func point_in_fire_line(pt: Vector3, spec: Dictionary) -> bool:
	var origin: Vector3 = spec["origin"] as Vector3
	var x_axis: Vector3 = (spec["axis"] as Vector3).normalized()
	var z_axis: Vector3 = x_axis.cross(Vector3.UP).normalized()
	var half_len: float = float(spec["length"]) * 0.5
	var half_w: float = float(spec.get("half_width", LINE_HALF_WIDTH))
	var rel_x: float = pt.x - origin.x
	var rel_z: float = pt.z - origin.z
	var lx: float = rel_x * x_axis.x + rel_z * x_axis.z
	var lz: float = rel_x * z_axis.x + rel_z * z_axis.z
	if absf(lx) > half_len or absf(lz) > half_w:
		return false
	var gap_off: float = float(spec.get("gap_offset", NAN))
	var gap_h: float = float(spec.get("gap_half", 0.0))
	if not is_nan(gap_off) and gap_h > 0.0 and absf(lx - gap_off) <= gap_h:
		return false
	return true


## True if world XZ `pt` is inside any active creeping fire line (never inside a gap).
func is_in_fire_line(pt: Vector3) -> bool:
	for line: Dictionary in fire_lines:
		if point_in_fire_line(pt, line):
			return true
	return false


## Verifies that placing `specs` neither ignites directly under the Lead Rat nor
## seals the Lead Rat inside a closed fire-and-wall pocket (at ignition or mid-creep).
func can_place_fire_lines(specs: Array[Dictionary], lead_pos: Vector3, custom_nav: NavField = null) -> bool:
	if specs.is_empty():
		return false
	for spec: Dictionary in specs:
		var origin: Vector3 = spec["origin"] as Vector3
		var x_axis: Vector3 = (spec["axis"] as Vector3).normalized()
		var z_axis: Vector3 = x_axis.cross(Vector3.UP).normalized()
		var half_len: float = float(spec["length"]) * 0.5
		var half_w: float = float(spec.get("half_width", LINE_HALF_WIDTH))
		var gap_off: float = float(spec.get("gap_offset", NAN))
		var gap_h: float = float(spec.get("gap_half", 0.0))
		var rel_x: float = lead_pos.x - origin.x
		var rel_z: float = lead_pos.z - origin.z
		var lx: float = rel_x * x_axis.x + rel_z * x_axis.z
		var lz: float = rel_x * z_axis.x + rel_z * z_axis.z
		var in_gap: bool = not is_nan(gap_off) and gap_h > 0.0 and absf(lx - gap_off) <= maxf(0.4, gap_h - 0.5)
		if not in_gap and absf(lx) <= half_len + 0.5 and absf(lz) <= half_w + LEAD_IGNITION_CLEARANCE:
			return false
	var nav: NavField = custom_nav if custom_nav != null else _base_nav()
	if nav == null:
		return true
	var lead_xy := Vector2(lead_pos.x, lead_pos.z)
	var blockers_now: Array[Dictionary] = _collect_fire_blockers(specs, Vector3.ZERO)
	if nav.would_seal_pocket(lead_xy, blockers_now, POCKET_MIN_CELLS, POCKET_MIN_REACH):
		pocket_rejections += 1
		return false
	if specs.size() >= 2:
		var mid_blockers: Array[Dictionary] = []
		for line: Dictionary in fire_lines:
			for b: Dictionary in _spec_blockers(line, Vector3.ZERO):
				mid_blockers.append(b)
		for spec: Dictionary in specs:
			var cdir: Vector3 = (spec.get("creep_dir", wind_dir) as Vector3).normalized()
			for b: Dictionary in _spec_blockers(spec, cdir * 3.2):
				mid_blockers.append(b)
		if nav.would_seal_pocket(lead_xy, mid_blockers, POCKET_MIN_CELLS, POCKET_MIN_REACH):
			pocket_rejections += 1
			return false
	return true


## Ensures a candidate set of fire lines always leaves a runnable gap for the swarm.
## Carves or shifts a gap if a closed pocket would form; returns [] if no safe layout exists.
func ensure_fire_gap(specs: Array[Dictionary], lead_pos: Vector3, custom_nav: NavField = null) -> Array[Dictionary]:
	if specs.is_empty():
		return []
	if can_place_fire_lines(specs, lead_pos, custom_nav):
		return specs
	var offsets: Array[float] = []
	offsets.append(0.0)
	offsets.append(2.2)
	offsets.append(-2.2)
	offsets.append(3.4)
	offsets.append(-3.4)
	var gap_widths: Array[float] = []
	gap_widths.append(GAP_WIDTH)
	gap_widths.append(GAP_WIDTH + 1.0)
	for gap_w: float in gap_widths:
		for off: float in offsets:
			var trial: Array[Dictionary] = []
			for spec: Dictionary in specs:
				var copy: Dictionary = spec.duplicate()
				copy["gap_offset"] = off
				copy["gap_half"] = gap_w * 0.5
				trial.append(copy)
			if can_place_fire_lines(trial, lead_pos, custom_nav):
				return trial
	# Fall back to the first single line with a clear middle gap if two lines would pinch a tight alley.
	var single: Dictionary = specs[0].duplicate()
	single["gap_offset"] = 0.0
	single["gap_half"] = (GAP_WIDTH + 0.6) * 0.5
	var one_arr: Array[Dictionary] = []
	one_arr.append(single)
	if can_place_fire_lines(one_arr, lead_pos, custom_nav):
		return one_arr
	return []


func _build_line_specs(lead_pos: Vector3, pincer: bool, is_ward: bool) -> Array[Dictionary]:
	var specs: Array[Dictionary] = []
	var across: Vector3 = Wind.cross_dir(wind_dir)
	var speed: float = WARD2_CREEP_SPEED if (is_ward and _ward_phase_active >= 2) else CREEP_SPEED
	var travel_dist: float = WARD_MAX_TRAVEL if is_ward else MAX_TRAVEL
	var flat_lead: Vector3 = flat(lead_pos)
	if not pincer:
		var origin: Vector3 = flat_lead - wind_dir * 5.2
		var gap_off: float = 1.9 if (beat_count % 2 == 0) else -1.9
		specs.append({
			"origin": origin,
			"axis": across,
			"length": LINE_LENGTH,
			"half_width": LINE_HALF_WIDTH,
			"creep_dir": wind_dir,
			"creep_speed": speed,
			"max_travel": travel_dist,
			"gap_offset": gap_off,
			"gap_half": GAP_WIDTH * 0.5,
			"ward": is_ward,
		})
		return specs
	# Two lines from either side closing a pocket downwind, with an open gap to run through.
	var side_signs: Array[float] = []
	side_signs.append(-1.0)
	side_signs.append(1.0)
	for side_sign: float in side_signs:
		var tilt: float = side_sign * 0.28
		var line_axis: Vector3 = across.rotated(Vector3.UP, tilt)
		line_axis.y = 0.0
		line_axis = line_axis.normalized()
		var cdir: Vector3 = (wind_dir - across * (side_sign * 0.25)).normalized()
		var origin: Vector3 = flat_lead + across * (side_sign * 4.6) - wind_dir * 3.8
		specs.append({
			"origin": origin,
			"axis": line_axis,
			"length": PINCER_LENGTH,
			"half_width": LINE_HALF_WIDTH,
			"creep_dir": cdir,
			"creep_speed": speed,
			"max_travel": travel_dist,
			"gap_offset": -side_sign * 1.4,
			"gap_half": GAP_WIDTH * 0.5,
			"ward": is_ward,
		})
	return specs


## Marks one or two fire lines in enemy ink before igniting them.
func begin_fire_lines(
	lead_pos: Vector3, pincer := false, is_ward := false, forced_specs: Array[Dictionary] = []
) -> bool:
	_clear_pending_lines()
	var raw_specs: Array[Dictionary] = forced_specs if not forced_specs.is_empty() else _build_line_specs(lead_pos, pincer, is_ward)
	var safe_specs: Array[Dictionary] = ensure_fire_gap(raw_specs, lead_pos)
	if safe_specs.is_empty():
		return false
	var mark_time: float = LINE_WARD_MARK_TIME if is_ward else LINE_MARK_TIME
	var lm := _light_mgr()
	for spec: Dictionary in safe_specs:
		var origin: Vector3 = spec["origin"] as Vector3
		var x_axis: Vector3 = (spec["axis"] as Vector3).normalized()
		var cdir: Vector3 = (spec.get("creep_dir", wind_dir) as Vector3).normalized()
		var length: float = float(spec["length"])
		var half_w: float = float(spec.get("half_width", LINE_HALF_WIDTH))
		var gap_off: float = float(spec.get("gap_offset", NAN))
		var gap_h: float = float(spec.get("gap_half", 0.0))
		var seg_lanes: Array[Light.Patch] = []
		var wind_lane: Light.Patch = null
		if lm != null:
			for seg: Dictionary in line_segments(origin, x_axis, length, gap_off, gap_h):
				var lp: Light.Patch = lm.open(Light.LANE, seg["start"] as Vector3, x_axis, Vector2(float(seg["length"]), half_w), 3)
				lp.gaps(0, [])
				lp.warn(0.0)
				seg_lanes.append(lp)
			# Downwind sweep cue showing the direction the fire line will creep.
			wind_lane = lm.open(Light.LANE, origin, cdir, Vector2(5.5, 0.55), 3)
			wind_lane.gaps(0, [])
			wind_lane.warn(0.25)
		var dz := world_zone("FireLineMark", origin)
		dz.set_meta(&"priority_telegraph", true)
		dz.set_circle(origin, minf(length * 0.45, 3.6), mark_time)
		pending_lines.append({
			"spec": spec,
			"seg_lanes": seg_lanes,
			"wind_lane": wind_lane,
			"zone": dz,
			"t": 0.0,
			"dur": mark_time,
		})
		lines_marked += 1
	if not is_ward:
		var first_origin: Vector3 = safe_specs[0]["origin"] as Vector3
		aim(first_origin)
		enter("mark_line", mark_time)
	return true


func _clear_pending_lines() -> void:
	for m: Dictionary in pending_lines:
		var sl: Variant = m.get("seg_lanes")
		if sl is Array:
			for lp_v: Variant in sl as Array:
				var lp: Light.Patch = lp_v as Light.Patch
				if lp != null:
					lp.close()
		var wl: Light.Patch = m.get("wind_lane") as Light.Patch
		if wl != null:
			wl.close()
		var dz: DangerZone = m.get("zone") as DangerZone
		if dz != null and is_instance_valid(dz):
			dz.retire()
	pending_lines.clear()


func _ignite_pending_lines() -> void:
	var to_light: Array[Dictionary] = []
	for m: Dictionary in pending_lines:
		to_light.append(m["spec"] as Dictionary)
	_clear_pending_lines()
	for spec: Dictionary in to_light:
		ignite_fire_line(spec)


## Ignites a fire line using WeaponComponent.FirePatch along every burning segment
## (skipping its gap) so the front creeps downwind and burns rats it reaches.
func ignite_fire_line(spec: Dictionary) -> Dictionary:
	while fire_lines.size() >= MAX_ACTIVE_LINES:
		_retire_fire_line(0)
	WeaponComponent.warm_fire_patch(FIRE_PATCH_RADIUS)
	var origin: Vector3 = spec["origin"] as Vector3
	var x_axis: Vector3 = (spec["axis"] as Vector3).normalized()
	var cdir: Vector3 = (spec.get("creep_dir", wind_dir) as Vector3).normalized()
	var length: float = float(spec["length"])
	var half_w: float = float(spec.get("half_width", LINE_HALF_WIDTH))
	var gap_off: float = float(spec.get("gap_offset", NAN))
	var gap_h: float = float(spec.get("gap_half", 0.0))
	var speed: float = float(spec.get("creep_speed", CREEP_SPEED))
	var max_travel: float = float(spec.get("max_travel", MAX_TRAVEL))
	var life: float = max_travel / maxf(0.5, speed) + 0.4
	var host: Node = get_parent() if get_parent() != null else self
	var lm := _light_mgr()

	var patch_entries: Array[Dictionary] = []
	var seg_lanes: Array[Light.Patch] = []
	var segs: Array[Dictionary] = line_segments(origin, x_axis, length, gap_off, gap_h)
	for seg_idx in segs.size():
		var seg: Dictionary = segs[seg_idx]
		var seg_from: float = float(seg["from"])
		var seg_to: float = float(seg["to"])
		Squares.lane(get_parent(), origin + x_axis * seg_from, origin + x_axis * seg_to, half_w)
		var seg_len: float = float(seg["length"])
		var count: int = maxi(2, ceili(seg_len / (FIRE_PATCH_RADIUS * 1.45)))
		for k in count:
			var frac: float = (float(k) + 0.5) / float(count)
			var off: float = lerpf(seg_from, seg_to, frac)
			var at: Vector3 = origin + x_axis * off
			var fp := WeaponComponent.FirePatch.new()
			fp.name = "FieldFireLine_%d_%d_%d" % [lines_lit, seg_idx, k]
			fp.setup(_props, FIRE_PATCH_RADIUS, life + 0.8, FIRE_BURN_DELAY, 2.5)
			fp.flame_effect = &"enemy_flame"
			fp.position = at
			host.add_child(fp)
			fp._light.light_color = fp.Dress.TRIM
			patch_entries.append({"patch": fp, "off": off})
		if lm != null:
			var lp: Light.Patch = lm.open(Light.LANE, seg["start"] as Vector3, x_axis, Vector2(seg_len, half_w), 3)
			lp.gaps(0, [])
			lp.burn()
			seg_lanes.append(lp)

	var wisps: Array[Node3D] = []
	if figure != null:
		var wisp_n: int = 2 if Settings.effects_level == 0 else 4
		wisps = Wind.spawn_wisps(self, origin, wisp_n, 0.048)

	var line_data := {
		"origin": origin,
		"start_origin": origin,
		"axis": x_axis,
		"creep_dir": cdir,
		"creep_speed": speed,
		"length": length,
		"half_width": half_w,
		"gap_offset": gap_off,
		"gap_half": gap_h,
		"traveled": 0.0,
		"max_travel": max_travel,
		"age": 0.0,
		"life": life,
		"patches": patch_entries,
		"seg_lanes": seg_lanes,
		"wisps": wisps,
		"ward": bool(spec.get("ward", false)),
	}
	fire_lines.append(line_data)
	lines_lit += 1
	if figure and not segs.is_empty():
		_lighting.append({"segments": segs, "start": age, "next": 0})
	if DisplayServer.get_name() != "headless":
		for seg: Dictionary in segs:
			land(lead_rat(), seg["center"] as Vector3, 0.26, cdir)
			Vfx.play(get_tree(), &"enemy_flame", seg["center"] as Vector3, cdir, 1.35)
	return line_data


func _retire_fire_line(idx: int) -> void:
	if idx < 0 or idx >= fire_lines.size():
		return
	var line: Dictionary = fire_lines[idx]
	fire_lines.remove_at(idx)
	var patches_v: Variant = line.get("patches")
	if patches_v is Array:
		for entry_v: Variant in patches_v as Array:
			var entry: Dictionary = entry_v as Dictionary
			var fp: WeaponComponent.FirePatch = entry.get("patch") as WeaponComponent.FirePatch
			if fp != null and is_instance_valid(fp):
				fp.retire()
	var lanes_v: Variant = line.get("seg_lanes")
	if lanes_v is Array:
		for lp_v: Variant in lanes_v as Array:
			var lp: Light.Patch = lp_v as Light.Patch
			if lp != null:
				lp.close()
	var wisps_v: Variant = line.get("wisps")
	if wisps_v is Array:
		Wind.free_wisps(wisps_v as Array)


func _clear_all_fire_lines() -> void:
	_lighting.clear()
	while not fire_lines.is_empty():
		_retire_fire_line(fire_lines.size() - 1)
	_fire_dwell.clear()


func during(delta: float, lead: Node3D) -> void:
	if zone is HarbourMark:
		zone.warn(1.0 - maxf(remaining - delta, 0.0) / duration)
	if not landings.is_empty():
		# The remaining circles count down through the open recovery.
		var left := maxf(0.0, remaining - delta) if action == "sheaf" else remaining - delta - duration
		for i in landings.size():
			landings[i].danger_time_left = left + (SHEAF_COUNT - landings.size() + i) * SHEAF_STEP
		while action == "sheaf_rest" and not landings.is_empty() and landings[0].danger_time_left <= 0.00001:
			_burst(lead)
	if not _wind_wisps.is_empty():
		Wind.step_wisps(_wind_wisps, global_position, wind_dir, 4.8, 1.2, age, 0.65)
	_step_pending_lines(delta)
	_step_fire_lines(delta, lead)


## After the figure has turned, use the flame root or tines on that drawing.
func fly() -> void:
	if _lighting.is_empty() and not barrage and action != "sheaf":
		return
	var pose: Dictionary = Drawings.POSES[figure.pose_key]
	if action == "sheaf" and remaining <= duration * 0.5 + 0.00001:
		if flights.is_empty():
			released_at = figure.block.to_global(pose.left + (pose.fork as Vector3).normalized() * 2.0)
			flights.append(Marks.thrown(self, "sheaf", 2.0, "torch_brand"))
		var t := clampf(1.0 - remaining / (duration * 0.5), 0.0, 1.0)
		flights[0].global_position = Marks.toss(released_at, landings[0].danger_center, t, released_at.y + 2.5)
		flights[0].rotation.z = TAU * t
	if barrage:
		_fling_brands(pose)
	if not _lighting.is_empty():
		_trace_fire(pose)


func _fling_brands(pose: Dictionary) -> void:
	for wave in barrage.waves:
		if wave.zones.is_empty():
			continue
		# The first raised torch snaps up on drawing 2. The second
		# row leaves as its warning opens, 0.95 s into the Barrage.
		var start := maxf(wave.delay, 2.0 / 12.0)
		if barrage.elapsed + 0.00001 < start:
			continue
		if wave.art.is_empty():
			wave.launched_from = _torch(pose)
			for at in wave.points:
				wave.art.append(Marks.thrown(self, "torch_brand", 1.6 * figure.scale_by))
		var t := clampf((barrage.elapsed - start) / (wave.delay + wave.warn - start), 0.0, 1.0)
		for i in wave.art.size():
			var prop := wave.art[i]
			prop.global_position = Marks.toss(wave.launched_from, wave.points[i], t, wave.launched_from.y + 3.0)
			prop.rotation.z = t * TAU * (1 if i % 2 else -1)


func _trace_fire(pose: Dictionary) -> void:
	for stroke in _lighting:
		if not stroke.has("from"):
			var tip := _torch(pose)
			var nearest := Vector3.INF
			for seg: Dictionary in stroke.segments:
				var p := Geometry3D.get_closest_point_to_segment(tip, seg.start, seg.end)
				if tip.distance_squared_to(p) < tip.distance_squared_to(nearest):
					nearest = p
			stroke.from = tip
			stroke.to = nearest
			stroke.steps = clampi(ceili(tip.distance_to(nearest)), 1, 16)
		# Purely a trace. Only the marked stretches burn.
		var ran := clampf((age - stroke.start) * 6.0, 0.0, 1.0)
		while stroke.next <= ran * stroke.steps:
			var at: Vector3 = stroke.from.lerp(stroke.to, float(stroke.next) / stroke.steps)
			Vfx.play(get_tree(), &"enemy_flame", at, heading, 1.1)
			stroke.next += 1
	if age - _lighting[0].start >= 1.0 / 6.0:
		_lighting.clear()


func _torch(pose: Dictionary) -> Vector3:
	return figure.block.to_global(pose.right + (pose.torch as Vector3).normalized() * 1.45)


func _step_pending_lines(delta: float) -> void:
	for m: Dictionary in pending_lines:
		m["t"] = float(m["t"]) + delta
		var dur: float = maxf(0.05, float(m["dur"]))
		var frac: float = clampf(float(m["t"]) / dur, 0.0, 1.0)
		var sl: Variant = m.get("seg_lanes")
		if sl is Array:
			for lp_v: Variant in sl as Array:
				var lp: Light.Patch = lp_v as Light.Patch
				if lp != null:
					lp.warn(frac)
		var dz: DangerZone = m.get("zone") as DangerZone
		if dz != null and is_instance_valid(dz):
			dz.danger_time_left = maxf(0.01, dur - float(m["t"]))


func _step_fire_lines(delta: float, _lead: Node3D) -> void:
	_vfx_tick_left -= delta
	var emit_vfx: bool = _vfx_tick_left <= 0.0
	if emit_vfx:
		_vfx_tick_left = 0.24 if Settings.effects_level > 0 else 0.48
	for i in range(fire_lines.size() - 1, -1, -1):
		var line: Dictionary = fire_lines[i]
		line["age"] = float(line["age"]) + delta
		var speed: float = float(line["creep_speed"])
		var cdir: Vector3 = line["creep_dir"] as Vector3
		var step_dist: float = speed * delta
		var origin: Vector3 = (line["origin"] as Vector3) + cdir * step_dist
		line["origin"] = origin
		line["traveled"] = float(line["traveled"]) + step_dist
		if float(line["traveled"]) >= float(line["max_travel"]) or float(line["age"]) >= float(line["life"]):
			_retire_fire_line(i)
			continue
		var x_axis: Vector3 = line["axis"] as Vector3
		var length: float = float(line["length"])
		var half_w: float = float(line["half_width"])
		var gap_off: float = float(line["gap_offset"])
		var gap_h: float = float(line["gap_half"])
		var patches_v: Variant = line.get("patches")
		if patches_v is Array:
			for entry_v: Variant in patches_v as Array:
				var entry: Dictionary = entry_v as Dictionary
				var fp: WeaponComponent.FirePatch = entry.get("patch") as WeaponComponent.FirePatch
				if fp != null and is_instance_valid(fp):
					var at: Vector3 = origin + x_axis * float(entry["off"])
					fp.position = at
					fp.danger_center = Vector3(at.x, 0.0, at.z)
		var segs: Array[Dictionary] = line_segments(origin, x_axis, length, gap_off, gap_h)
		var lanes_v: Variant = line.get("seg_lanes")
		if lanes_v is Array:
			var lane_arr: Array = lanes_v as Array
			for k in mini(segs.size(), lane_arr.size()):
				var lp: Light.Patch = lane_arr[k] as Light.Patch
				if lp != null:
					lp.put(segs[k]["start"] as Vector3, x_axis, Vector2(float(segs[k]["length"]), half_w))
		var wisps_v: Variant = line.get("wisps")
		if wisps_v is Array:
			Wind.step_wisps(wisps_v as Array, origin, wind_dir, 4.2, length * 0.45, float(line["age"]), 0.60)
		if emit_vfx and not segs.is_empty():
			var seg_pick: Dictionary = segs[_rng.randi() % segs.size()]
			Wind.emit_drift_vfx(get_tree(), seg_pick["center"] as Vector3, wind_dir, 3.6, 0.95, _rng, &"smoke")
			if DisplayServer.get_name() != "headless":
				Vfx.play(get_tree(), &"enemy_flame", seg_pick["center"] as Vector3, cdir, 0.9)

	if fire_lines.is_empty():
		_fire_dwell.clear()
		return
	_fire_tick_left -= delta
	if _fire_tick_left > 0.0:
		return
	_fire_tick_left = FIRE_TICK
	if colony != null and colony.sim != null and colony.sim.rat_count() > 0:
		var sim: ColonySim = colony.sim
		var burned_any := false
		var alive_ids: Dictionary = {}
		for rid: int in sim.rat_ids():
			alive_ids[rid] = true
			if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
				continue
			var rp: Vector3 = sim.rat_position(rid)
			if is_in_fire_line(rp):
				# Record burn attribution on contact (FirePatch may also wound on its own tick).
				line_burned_ids[rid] = true
				var dwell: float = float(_fire_dwell.get(rid, 0.0)) + FIRE_TICK
				if dwell >= FIRE_WOUND_EVERY:
					dwell -= FIRE_WOUND_EVERY
					sim.damage_rat(rid, 1.0)
					line_burns += 1
					burned_any = true
				if sim.has_rat(rid):
					_fire_dwell[rid] = dwell
				else:
					_fire_dwell.erase(rid)
			else:
				_fire_dwell.erase(rid)
		for old_v: Variant in _fire_dwell.keys():
			var old_id: int = int(old_v)
			if not alive_ids.has(old_id):
				_fire_dwell.erase(old_id)
		if burned_any:
			colony.settle()


# ------------------------------------------------------------------ Ward hooks
func ward_begin(phase_num: int) -> void:
	_clear_pending_lines()
	_clear_ward_stacks()
	_ward_phase_active = phase_num
	turn_wind()
	_ward_line_left = 0.55
	var count: int = ward_goal(phase_num)
	var lead_pos: Vector3 = raid.game._rat.position if raid != null and raid.game != null else global_position
	for i in count:
		var ang: float = float(i) * TAU / float(count) + float(phase_num) * 0.75
		var dist: float = 6.0 + 1.2 * float(i % 2)
		var spot: Vector3 = Cast.reachable(raid.game, lead_pos, ang, dist) if raid != null and raid.game != null else _resolve_open(lead_pos + Vector3(cos(ang), 0.0, sin(ang)) * dist)
		_spawn_ward_stack(spot)


func _spawn_ward_stack(spot: Vector3) -> void:
	var target := Node3D.new()
	target.name = "StubbleStackTarget"
	var hp := InfectionComponent.new()
	hp.name = "Infection"
	hp.gain_multiplier = 8.5
	hp.gain_cap = 32.0
	target.add_child(hp)
	add_child(target)
	target.top_level = true
	target.global_position = spot
	target.add_to_group("townsfolk")
	target.add_to_group("raid_quarry")
	hp.died.connect(_on_ward_stack_broken.bind(target), CONNECT_ONE_SHOT)
	var ring_patch: Light.Patch = null
	var lm := _light_mgr()
	if lm != null:
		ring_patch = lm.open(Light.RING, spot, Vector3.RIGHT, Vector2(1.45, 0.22), 3)
		ring_patch.gaps(0, [])
		ring_patch.warn(1.0)
	var tok_block: Node3D = null
	var tok_lantern: Node3D = null
	if figure != null:
		tok_block = Marks.token(self, "block", 0.10)
		tok_block.global_position = spot + Vector3.UP * 0.28
		tok_lantern = Marks.token(self, "torch_brand", 1.05)
		tok_lantern.global_position = spot + Vector3.UP * 0.60
	ward_stacks.append({
		"pos": spot,
		"target": target,
		"ring": ring_patch,
		"block": tok_block,
		"lantern": tok_lantern,
	})


func _on_ward_stack_broken(target: Node3D) -> void:
	for i in range(ward_stacks.size() - 1, -1, -1):
		if ward_stacks[i].get("target") == target:
			var at: Vector3 = ward_stacks[i]["pos"] as Vector3
			_retire_ward_stack(i)
			ward_stacks_broken += 1
			if raid != null and raid.active:
				raid.steps += 1
			if DisplayServer.get_name() != "headless":
				Vfx.play(get_tree(), &"topple", at, Vector3.ZERO, 1.4)
			break
	if raid != null and raid.active and ward_stacks.is_empty():
		raid.finish_ward()


func _retire_ward_stack(idx: int) -> void:
	if idx < 0 or idx >= ward_stacks.size():
		return
	var ws: Dictionary = ward_stacks[idx]
	ward_stacks.remove_at(idx)
	var rp: Light.Patch = ws.get("ring") as Light.Patch
	if rp != null:
		rp.close()
	var b: Node3D = ws.get("block") as Node3D
	if b != null and is_instance_valid(b):
		b.queue_free()
	var l: Node3D = ws.get("lantern") as Node3D
	if l != null and is_instance_valid(l):
		l.queue_free()
	var target: Node3D = ws.get("target") as Node3D
	if target != null and is_instance_valid(target):
		if target.is_in_group("townsfolk"):
			target.remove_from_group("townsfolk")
		if target.is_in_group("raid_quarry"):
			target.remove_from_group("raid_quarry")
		target.queue_free()


func _clear_ward_stacks() -> void:
	while not ward_stacks.is_empty():
		_retire_ward_stack(ward_stacks.size() - 1)


func ward_tick(delta: float) -> bool:
	if ward_stacks.is_empty():
		return true
	if not pending_lines.is_empty():
		var ready_all := true
		for m: Dictionary in pending_lines:
			if float(m["t"]) < float(m["dur"]):
				ready_all = false
				break
		if ready_all:
			_ignite_pending_lines()
			_ward_lit_at = age
		return false
	_ward_line_left -= delta
	if _ward_line_left <= 0.0:
		_ward_line_left = WARD_LINE_PERIOD * (0.85 if _ward_phase_active >= 2 else 1.0)
		var lead := lead_rat()
		if lead != null:
			begin_fire_lines(lead.global_position, true, true)
	return false


func ward_bait() -> Vector3:
	var lead_pos: Vector3 = raid.game._rat.position if raid != null and raid.game != null else global_position
	var best: Vector3 = global_position
	var best_d2 := INF
	for ws: Dictionary in ward_stacks:
		var pp: Vector3 = ws["pos"] as Vector3
		var d2: float = pp.distance_squared_to(lead_pos)
		if d2 < best_d2:
			best_d2 = d2
			best = pp
	return best


func ward_pursue(_next: Vector3, _shift: Vector3) -> void:
	_clear_pending_lines()
	if raid == null or raid.game == null or not raid.active:
		return
	var lead_pos: Vector3 = raid.game._rat.position
	for i in ward_stacks.size():
		var ws: Dictionary = ward_stacks[i]
		var spot: Vector3 = Cast.reachable(raid.game, lead_pos, float(i) * 2.2, 6.2)
		ws["pos"] = spot
		var target: Node3D = ws.get("target") as Node3D
		if target != null and is_instance_valid(target):
			target.global_position = spot
		var rp: Light.Patch = ws.get("ring") as Light.Patch
		if rp != null:
			rp.put(spot)
		var b: Node3D = ws.get("block") as Node3D
		if b != null and is_instance_valid(b):
			b.global_position = spot + Vector3.UP * 0.28
		var l: Node3D = ws.get("lantern") as Node3D
		if l != null and is_instance_valid(l):
			l.global_position = spot + Vector3.UP * 0.60


func ward_end(_exiting: bool) -> void:
	_ward_phase_active = 0
	_clear_pending_lines()
	_clear_ward_stacks()
	if _exiting:
		_clear_all_fire_lines()


func _on_beaten() -> void:
	_clear_pending_lines()
	_clear_all_fire_lines()
	_clear_ward_stacks()
	Wind.free_wisps(_wind_wisps)
	_wind_wisps.clear()
	super()


func _exit_tree() -> void:
	_clear_pending_lines()
	_clear_all_fire_lines()
	_clear_ward_stacks()
	Wind.free_wisps(_wind_wisps)
	_wind_wisps.clear()
	super()
