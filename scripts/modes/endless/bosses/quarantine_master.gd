extends "res://scripts/modes/endless/bosses/hunt.gd"
## The Quarantine Master (Harbour Exterminator).
## Hangs yellow flags and chains off the quays into pens that cut the Colony
## apart until the swarm bites a post down or the pen times out, never sealing
## the Lead Rat in. Sets moored boats with rats aboard alight after marking
## their deck in enemy ink; rats staying aboard take whole wounds on a dwell
## period while rats that leave the deck escape.
## His own woodcut (quarantine_master_meshes.gd); the yellow flags, mooring posts,
## heavy chain links, firebrand and deck fire are tokens (token_meshes.gd), the marks
## Light.LANE / Light.RING telegraphs.

const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const Light := preload("res://scripts/modes/endless/church/light.gd")
const HarbourMark := preload("res://scripts/modes/endless/bosses/harbour_mark.gd")

const GAVEL_RANGE := 3.6
const CORDON_START := 1.2
const CORDON_LENGTH := 9.0

const PEN_MARK_TIME := 1.35
const PEN_WARD_MARK_TIME := 1.05
const PEN_HALF_WIDTH := 3.8
const PEN_DEPTH := 4.8
const PEN_LIP_OVERLAP := 0.65
const CHAIN_BLOCK_HALF := 0.42
const PEN_LIFE := 10.0
const MAX_NORMAL_PENS := 2
const POCKET_MIN_CELLS := 80
const POCKET_MIN_REACH := 12.0
const LEAD_PEN_MARGIN := 1.45
const QUAY_SEARCH_RANGE := 26.0

const BOAT_MARK_TIME := 1.35
const BOAT_BURN_DURATION := 7.5
const BOAT_BURN_TICK := 0.20
## Colony wounds are whole (colony.gd single_wounds): a rat on a burning deck
## takes one whole wound per BOAT_WOUND_EVERY seconds of dwell, so rats that
## leave the deck survive while rats that stay aboard die.
const BOAT_WOUND_EVERY := 0.65
const LEAD_BOAT_GRACE := 0.65
const LEAD_BOAT_TICK := 0.85
const BOAT_SEARCH_RANGE := 34.0
const BOAT_ARC_HEIGHT := 4.0

var pens: Array[Dictionary] = []
var pending_pens: Array[Dictionary] = []
var burning_boats: Array[Dictionary] = []
var pending_boats: Array[Dictionary] = []

## Telemetry counters (read by checks and film probes).
var pens_marked := 0
var pens_closed := 0
var pens_broken := 0
var pens_timed_out := 0
var pocket_rejections := 0
var boats_marked := 0
var boats_ignited := 0
var boat_burn_wounds := 0
var boat_burn_kills := 0
var boat_burned_ids: Dictionary = {}
var boats_sunk := 0

var _next_gavel := 0.0
## The Cordon's chain lying down the strip after it struck, and which drawing of it.
var _laid_chain: Marks.Token = null
var _laid_key := ""
var _boat_dwell: Dictionary = {}  # rat id -> seconds spent on a burning boat since last wound
var _boat_tick_left := 0.0
var _lead_boat_dwell := 0.0
var _lead_boat_cd := 0.0
var _ward_phase_active := 0
var _ward_pens_live := false
var _ward_mark_left := 0.0
var _ward_boat_cd := 0.0


func runs_during_ward() -> bool:
	return true


func ward_goal(phase_num: int) -> int:
	return 3 if phase_num >= 2 else 2


func travel(delta: float, lead: Node3D) -> void:
	var dist: float = flat_dist(global_position, lead.global_position)
	if dist > 10.5:
		approach(lead.global_position, 4.4, delta)
	elif dist < 3.8:
		var away: Vector3 = flat(global_position - lead.global_position).normalized()
		if away.length_squared() < 0.01:
			away = Vector3.RIGHT
		approach(global_position + away * 3.0, walk_speed * 0.85, delta)
	else:
		var to_lead: Vector3 = flat(lead.global_position - global_position).normalized()
		if to_lead.length_squared() < 0.01:
			to_lead = Vector3.RIGHT
		var side: Vector3 = to_lead.cross(Vector3.UP).normalized()
		var strafe: Vector3 = side * (1.0 if int(age * 0.42) % 2 == 0 else -1.0)
		approach(lead.global_position + strafe * 5.0, walk_speed, delta)


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "recover", "gavel_rest", "cordon_rest":
			enter("walk", 1.55)
		"walk":
			if flat_dist(global_position, target_at) > 16.0:
				enter("walk", 0.5)
				return
			if not has_meta("journeyman") and age >= _next_gavel and flat_dist(global_position, lead.global_position) <= GAVEL_RANGE:
				_gavel(lead)
				return
			# If a moored boat has rats aboard, prioritise setting it alight.
			var target_boat: Dictionary = find_target_boat(target_at, true)
			if not defence.knot.is_finite() and not target_boat.is_empty():
				if begin_burn_boat(target_boat):
					return
			if not has_meta("journeyman") and target_boat.is_empty():
				beat_count += 1
				if beat_count % 4 == 0:
					_cordon(target_at)
					return
			var pen_target: Vector3 = target_at if defence.knot.is_finite() else _pick_swarm_focus(target_at)
			if begin_pen_mark(pen_target, lead.global_position, false):
				return
			# Fallback: if no pen could safely close, ignite a nearby boat if any stands.
			var any_boat: Dictionary = find_target_boat(target_at, false)
			if not any_boat.is_empty() and begin_burn_boat(any_boat):
				return
			enter("walk", 0.8)
		"mark_pen":
			_finish_pending_pens(false)
			enter("recover", 1.55, true)
		"mark_boat":
			_finish_pending_boats()
			enter("recover", 1.45, true)
		"gavel", "cordon":
			smash(zone)
			var at := zone.danger_center
			if colony:
				if action == "gavel":
					colony.kill_followers_in_circle(at, zone.danger_radius)
				else:
					colony.kill_followers_where(zone.danger_contains)
			if zone.danger_contains(lead.global_position):
				lead.hit(1.0, at, kind, self)
			Impact.land(lead, at, 0.34, heading)
			Impact.jolt(lead, at, 0.68)
			if action == "gavel":
				Vfx.play(get_tree(), &"stomp", at, heading, 1.4)
				enter("gavel_rest", 1.3, true)
			else:
				for u: float in [-0.8, -0.4, 0.0, 0.4, 0.8]:
					Vfx.play(get_tree(), &"topple", at + heading * zone.danger_radius * u, heading)
				enter("cordon_rest", 1.4, true)
				if _laid_chain == null:
					_lay_chain()


func _gavel(lead: Node3D) -> void:
	_next_gavel = age + 6.0
	aim(lead.global_position)
	enter("gavel", 1.45)
	circle(global_position, 3.4)


func _cordon(target_at: Vector3) -> void:
	aim(target_at if defence.knot.is_finite() else _pick_swarm_focus(target_at, false))
	enter("cordon", 1.5)
	zone = HarbourMark.new().lane(self, CORDON_START, CORDON_LENGTH, 0.9)


## The Cordon's chain, lashed down the strip as it strikes: drawn only, it hurts nothing.
func _lay_chain() -> void:
	_drop_chain()
	_laid_key = "chain_laid"
	_laid_chain = Marks.token(self, _laid_key, 1.0)
	_laid_chain.global_transform = Transform3D(Basis(Vector3.UP, atan2(heading.x, heading.z)), flat(global_position))


## Hauled home hand over fist as he rests (quarantine_master_meshes.gd "cordon_rest"):
## shorter, shorter, then in his hand.
func _haul_chain() -> void:
	# Lashed down with the drawing before the strip bites, the last twelfth of a second
	# (quarantine_master_meshes.gd `_cordon`), the one his chain leaves his fist in.
	if action == "cordon" and remaining < 0.08 and _laid_chain == null:
		_lay_chain()
	if _laid_chain == null or action == "cordon":
		return
	var gone := duration - remaining
	if action != "cordon_rest" or gone >= 0.92:
		_drop_chain()
		return
	var key := "chain_laid" if gone < 0.42 else ("chain_haul" if gone < 0.67 else "chain_end")
	if key != _laid_key:
		_laid_key = key
		Marks.redraw(_laid_chain, key)


func _drop_chain() -> void:
	if _laid_chain != null and is_instance_valid(_laid_chain):
		_laid_chain.queue_free()
	_laid_chain = null
	_laid_key = ""


## The drawings tell his two recoveries apart (quarantine_master_meshes.gd): after a
## boat (the shorter) he watches his fire; after a pen he is winded on his staff.
func pose_action() -> String:
	return "boat_rest" if action == "recover" and duration < 1.5 else super()


## Dev (playground.gd): `pen` marks a pen where his turn would; `boat` sets the
## nearest moored deck alight, rats aboard or not (on the Harbour's ground).
func playground_move(move_name: String) -> bool:
	var lead := lead_rat()
	match move_name:
		"pen":
			if not playground_in_range(16.0):
				return false
			var at := defence.target(lead.global_position)
			return begin_pen_mark(at if defence.knot.is_finite() else _pick_swarm_focus(at), lead.global_position, false)
		"boat":
			return begin_burn_boat(find_target_boat(defence.target(lead.global_position), false))
		"gavel":
			if has_meta("journeyman") or not playground_in_range(GAVEL_RANGE):
				return false
			_gavel(lead)
			return true
		"cordon":
			if has_meta("journeyman") or not playground_in_range(CORDON_START + CORDON_LENGTH, CORDON_START):
				return false
			_cordon(defence.target(lead.global_position))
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


func _pick_swarm_focus(lead_pos: Vector3, for_pen := true) -> Vector3:
	if colony != null and colony.sim != null and colony.sim.adult_count() >= 4:
		var samples: PackedVector3Array = colony.sim.sample_adult_positions(24)
		if not samples.is_empty():
			# Prefer a follower cluster trailing behind the Lead Rat so the pen splits the Colony.
			var sum := Vector3.ZERO
			var count := 0
			for s: Vector3 in samples:
				var d: float = flat_dist(s, lead_pos)
				if d >= 2.2 and d <= 16.0:
					sum += s
					count += 1
			if count >= 2:
				return Vector3(sum.x / float(count), 0.0, sum.z / float(count))
	return flat(lead_pos) - heading * 4.0 if for_pen else flat(lead_pos)


# ------------------------------------------------------------------ Pen geometry & safety
func _make_segment_blocker(p0: Vector3, p1: Vector3) -> Dictionary:
	var diff := Vector3(p1.x - p0.x, 0.0, p1.z - p0.z)
	var length: float = maxf(0.4, diff.length())
	var x_axis: Vector3 = diff / length if diff.length_squared() > 0.0001 else Vector3.RIGHT
	var z_axis: Vector3 = x_axis.cross(Vector3.UP).normalized()
	var mid := Vector3((p0.x + p1.x) * 0.5, 0.0, (p0.z + p1.z) * 0.5)
	var xf := Transform3D(Basis(x_axis, Vector3.UP, z_axis), mid)
	return {"xf": xf, "half": Vector2(length * 0.5, CHAIN_BLOCK_HALF)}


func _collect_blockers(extra: Array[Dictionary] = []) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for pen: Dictionary in pens:
		if bool(pen.get("blocking", false)):
			var blist: Variant = pen.get("blockers")
			if blist is Array:
				for b: Variant in blist as Array:
					if b is Dictionary:
						out.append(b as Dictionary)
	for e: Dictionary in extra:
		out.append(e)
	return out


func _sync_nav_blockers() -> void:
	if colony == null or not is_instance_valid(colony):
		return
	var active_blockers: Array[Dictionary] = _collect_blockers()
	if active_blockers.is_empty():
		colony.clear_dynamic_blockers(get_instance_id())
	else:
		colony.set_dynamic_blockers(get_instance_id(), active_blockers)


## True if world XZ `pt` lies inside the pen's rectangular interior (expanded by `margin`).
func point_in_pen(pt: Vector3, spec: Dictionary, margin := 0.0) -> bool:
	var center: Vector3 = spec["center"] as Vector3
	var along: Vector3 = spec["along"] as Vector3
	var inland: Vector3 = spec["inland"] as Vector3
	var half_w: float = float(spec["half_w"]) + margin
	var half_d: float = float(spec["depth"]) * 0.5 + margin
	var rx: float = pt.x - center.x
	var rz: float = pt.z - center.z
	var u: float = rx * along.x + rz * along.z
	var v: float = rx * inland.x + rz * inland.z
	return absf(u) <= half_w and absf(v) <= half_d


func _point_seg_dist_xz(pt: Vector3, a: Vector3, b: Vector3) -> float:
	var abx: float = b.x - a.x
	var abz: float = b.z - a.z
	var len2: float = abx * abx + abz * abz
	if len2 < 0.0001:
		return Vector2(pt.x - a.x, pt.z - a.z).length()
	var t: float = clampf(((pt.x - a.x) * abx + (pt.z - a.z) * abz) / len2, 0.0, 1.0)
	var nx: float = a.x + abx * t
	var nz: float = a.z + abz * t
	return Vector2(pt.x - nx, pt.z - nz).length()


## Builds a pen geometry specification anchored to a quay lip (3 chain walls +
## water edge, or 4 chain walls if the lip spans a gangplank or dry square).
func build_pen_spec(
	anchor: Vector3, along_dir: Vector3, inland_dir: Vector3, half_w: float, depth: float, quay_anchored: bool
) -> Dictionary:
	var along := Vector3(along_dir.x, 0.0, along_dir.z).normalized()
	if along.length_squared() < 0.01:
		along = Vector3.RIGHT
	var inland := Vector3(inland_dir.x, 0.0, inland_dir.z).normalized()
	if inland.length_squared() < 0.01:
		inland = along.cross(Vector3.UP).normalized()
	var out_dir := -inland
	var lip_ext: float = PEN_LIP_OVERLAP if quay_anchored else 0.0
	var p_l0 := Vector3(anchor.x, 0.0, anchor.z) - along * half_w + out_dir * lip_ext
	var p_r0 := Vector3(anchor.x, 0.0, anchor.z) + along * half_w + out_dir * lip_ext
	var p_l1 := Vector3(anchor.x, 0.0, anchor.z) - along * half_w + inland * depth
	var p_r1 := Vector3(anchor.x, 0.0, anchor.z) + along * half_w + inland * depth
	var center := Vector3(anchor.x, 0.0, anchor.z) + inland * (depth * 0.5)

	# Close the 4th side with a chain too if there is no continuous open water at the lip
	# (e.g. a gangplank runs across the lip, or the fight is in a dry square).
	var close_front := not quay_anchored
	if quay_anchored:
		var game_node := get_parent()
		if game_node != null and game_node.has_method("is_open_water"):
			for frac: float in [-0.6, 0.0, 0.6]:
				var probe := Vector3(anchor.x, 0.0, anchor.z) + along * (half_w * frac) + out_dir * 1.4
				if not bool(game_node.call("is_open_water", probe)):
					close_front = true
					break

	var segs: Array[Array] = []
	segs.append([p_l0, p_l1])
	segs.append([p_l1, p_r1])
	segs.append([p_r1, p_r0])
	if close_front:
		var f_l := Vector3(anchor.x, 0.0, anchor.z) - along * half_w
		var f_r := Vector3(anchor.x, 0.0, anchor.z) + along * half_w
		segs.append([f_r, f_l])

	var post_spots: Array[Vector3] = []
	post_spots.append(p_l1)
	post_spots.append(p_r1)
	var flag_spots: Array[Vector3] = []
	flag_spots.append(p_l0)
	flag_spots.append(p_l1)
	flag_spots.append(p_r1)
	flag_spots.append(p_r0)

	return {
		"anchor": Vector3(anchor.x, 0.0, anchor.z),
		"center": center,
		"along": along,
		"inland": inland,
		"half_w": half_w,
		"depth": depth,
		"quay_anchored": quay_anchored,
		"close_front": close_front,
		"segments": segs,
		"posts": post_spots,
		"flags": flag_spots,
	}


## True if `spec` keeps the Lead Rat outside the pen and its chains, and never
## seals the Lead Rat inside a closed NavField pocket.
func can_place_pen(spec: Dictionary, lead_pos: Vector3) -> bool:
	if spec.is_empty():
		return false
	if point_in_pen(lead_pos, spec, LEAD_PEN_MARGIN):
		return false
	var segs: Variant = spec.get("segments")
	if not (segs is Array) or (segs as Array).is_empty():
		return false
	var cand_blockers: Array[Dictionary] = []
	for s_v: Variant in segs as Array:
		var pair: Array = s_v as Array
		var a: Vector3 = pair[0] as Vector3
		var b: Vector3 = pair[1] as Vector3
		if _point_seg_dist_xz(lead_pos, a, b) <= CHAIN_BLOCK_HALF + 1.15:
			return false
		cand_blockers.append(_make_segment_blocker(a, b))
	var nav := _base_nav()
	if nav == null:
		return true
	var center: Vector3 = spec["center"] as Vector3
	for existing: Dictionary in pens:
		if flat_dist(existing["center"] as Vector3, center) < 5.0:
			return false
	for pend: Dictionary in pending_pens:
		var pspec: Dictionary = pend["spec"] as Dictionary
		if flat_dist(pspec["center"] as Vector3, center) < 5.0:
			return false
	if not nav.bounds.grow(-1.5).has_point(Vector2(center.x, center.z)):
		return false
	if nav.is_blocked_xy(center.x, center.z):
		return false
	var all_blockers: Array[Dictionary] = _collect_blockers(cand_blockers)
	for owner_id in colony._dynamic_blockers:
		if owner_id != get_instance_id():
			all_blockers.append_array(colony._dynamic_blockers[owner_id])
	if nav.would_seal_pocket(Vector2(lead_pos.x, lead_pos.z), all_blockers, POCKET_MIN_CELLS, POCKET_MIN_REACH):
		pocket_rejections += 1
		return false
	return true


## Picks a safe quay-anchored pen (or open-stone pen if no quay lip is near)
## that splits the Colony near `target_pos` without ever sealing `lead_pos` in.
func choose_safe_pen(target_pos: Vector3, lead_pos: Vector3) -> Dictionary:
	var game_node := get_parent()
	var quays_raw: Variant = game_node.call("quays") if (game_node != null and game_node.has_method("quays")) else []
	var lip_candidates: Array[Dictionary] = []
	if quays_raw is Array:
		for q_v: Variant in quays_raw as Array:
			if not (q_v is Dictionary):
				continue
			var q: Dictionary = q_v as Dictionary
			if str(q.get("kind", "")) != "lip":
				continue
			var a: Vector3 = q["a"] as Vector3
			var b: Vector3 = q["b"] as Vector3
			var ab: Vector3 = b - a
			var seg_len: float = Vector2(ab.x, ab.z).length()
			if seg_len < 7.0:
				continue
			var t: float = clampf(((target_pos.x - a.x) * ab.x + (target_pos.z - a.z) * ab.z) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
			var proj: Vector3 = a + ab * t
			var dist: float = flat_dist(target_pos, proj)
			if dist <= QUAY_SEARCH_RANGE:
				lip_candidates.append({"q": q, "proj": proj, "dist": dist})
	lip_candidates.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["dist"]) < float(y["dist"]))

	var sizes: Array[Vector2] = []
	sizes.append(Vector2(PEN_HALF_WIDTH, PEN_DEPTH))
	sizes.append(Vector2(3.1, 3.8))

	var slides: Array[float] = []
	slides.append(0.0)
	slides.append(4.5)
	slides.append(-4.5)
	slides.append(8.5)
	slides.append(-8.5)

	for cand: Dictionary in lip_candidates:
		var q: Dictionary = cand["q"] as Dictionary
		var a: Vector3 = q["a"] as Vector3
		var b: Vector3 = q["b"] as Vector3
		var out_dir: Vector3 = (q["out"] as Vector3).normalized()
		var inland_dir := -out_dir
		var along: Vector3 = flat(b - a).normalized()
		var seg_len: float = flat_dist(a, b)
		var base_proj: Vector3 = cand["proj"] as Vector3
		var base_s: float = (base_proj - a).dot(along)
		for sz: Vector2 in sizes:
			var hw: float = sz.x
			var dep: float = sz.y
			var min_s: float = hw + 0.6
			var max_s: float = seg_len - hw - 0.6
			if max_s < min_s:
				continue
			for slide: float in slides:
				var s: float = clampf(base_s + slide, min_s, max_s)
				var anchor: Vector3 = a + along * s
				var spec: Dictionary = build_pen_spec(anchor, along, inland_dir, hw, dep, true)
				if can_place_pen(spec, lead_pos):
					return spec

	# Fallback on dry stone (e.g. harbour_square or center of an Exterminator Square).
	var to_target: Vector3 = flat(target_pos - lead_pos)
	var forward: Vector3 = to_target.normalized() if to_target.length_squared() > 0.04 else heading
	if forward.length_squared() < 0.01:
		forward = Vector3.RIGHT
	var side: Vector3 = forward.cross(Vector3.UP).normalized()
	var offsets: Array[Vector2] = []
	offsets.append(Vector2(5.2, 0.0))
	offsets.append(Vector2(-5.2, 0.0))
	offsets.append(Vector2(0.0, 5.2))
	offsets.append(Vector2(0.0, -5.2))
	offsets.append(Vector2(4.2, 4.2))
	offsets.append(Vector2(4.2, -4.2))
	for sz: Vector2 in sizes:
		for off: Vector2 in offsets:
			var anchor: Vector3 = flat(lead_pos) + forward * off.x + side * off.y - forward * (sz.y * 0.5)
			var spec: Dictionary = build_pen_spec(anchor, side, forward, sz.x, sz.y, false)
			if can_place_pen(spec, lead_pos):
				return spec
	return {}


# ------------------------------------------------------------------ Pen lifecycle
## Telegraphs a Quarantine Pen first: yellow flags rise and chain lanes fill in
## enemy ink before the chain snaps shut.
func begin_pen_mark(target_pos: Vector3, lead_pos: Vector3, is_ward := false, forced_spec: Dictionary = {}) -> bool:
	var spec: Dictionary = forced_spec if not forced_spec.is_empty() else choose_safe_pen(target_pos, lead_pos)
	if spec.is_empty():
		return false
	var mark_time: float = PEN_WARD_MARK_TIME if is_ward else PEN_MARK_TIME
	var lanes: Array[Light.Patch] = []
	var lm := _light_mgr()
	var segs: Array = spec["segments"] as Array
	if lm != null:
		for s_v: Variant in segs:
			var pair: Array = s_v as Array
			var a: Vector3 = pair[0] as Vector3
			var b: Vector3 = pair[1] as Vector3
			var d: Vector3 = flat(b - a)
			var seg_len: float = maxf(0.4, d.length())
			var lane := lm.open(Light.LANE, a, d / seg_len, Vector2(seg_len, CHAIN_BLOCK_HALF + 0.35), 3)
			lane.gaps(0, [])
			lane.warn(0.0)
			lanes.append(lane)
	var center: Vector3 = spec["center"] as Vector3
	var dz := world_zone("QuarantinePenMark", center)
	dz.set_meta(&"priority_telegraph", true)
	dz.set_circle(center, maxf(float(spec["half_w"]), float(spec["depth"]) * 0.5), mark_time)
	# Yellow quarantine flags go up at the corners before the chain closes: limp while
	# they are raised, flying once they are up.
	var flag_tokens: Array[Node3D] = []
	if figure != null:
		for fp: Vector3 in _flag_spots(spec, is_ward):
			var tok := Marks.token(self, "flag_limp", 1.0)
			tok.global_position = fp
			flag_tokens.append(tok)
	pending_pens.append({
		"spec": spec,
		"ward": is_ward,
		"lanes": lanes,
		"zone": dz,
		"flags": flag_tokens,
		"t": 0.0,
		"dur": mark_time,
	})
	pens_marked += 1
	if not is_ward:
		aim(center)
		enter("mark_pen", mark_time)
	return true


func _clear_pending_pens() -> void:
	for m: Dictionary in pending_pens:
		_dispose_pending_pen(m)
	pending_pens.clear()


func _dispose_pending_pen(m: Dictionary) -> void:
	var lanes: Variant = m.get("lanes")
	if lanes is Array:
		for lp: Variant in lanes as Array:
			if lp is Light.Patch:
				(lp as Light.Patch).close()
	var dz: DangerZone = m.get("zone") as DangerZone
	if dz != null and is_instance_valid(dz):
		dz.retire()
	var flags: Variant = m.get("flags")
	if flags is Array:
		for f: Variant in flags as Array:
			if f is Node3D and is_instance_valid(f):
				(f as Node3D).queue_free()


func _finish_pending_pens(ward_only := false) -> void:
	var lead := lead_rat()
	var lead_pos: Vector3 = lead.global_position if lead != null else global_position
	for i in range(pending_pens.size() - 1, -1, -1):
		var m: Dictionary = pending_pens[i]
		var is_ward: bool = bool(m["ward"])
		if ward_only and not is_ward:
			continue
		if not ward_only and is_ward:
			continue
		pending_pens.remove_at(i)
		var spec: Dictionary = m["spec"] as Dictionary
		_dispose_pending_pen(m)
		# The warned chains catch it here, even if the walls must go elsewhere
		# to keep a way out. The pen has no direct damage.
		if lead and lead.can_take_hit() and point_in_pen(lead_pos, spec, CHAIN_BLOCK_HALF):
			lead.stun(0.6)
		# Re-check pocket safety right as the chain closes (Lead Rat may have stepped inside).
		if not can_place_pen(spec, lead_pos):
			var fallback: Dictionary = choose_safe_pen(spec["center"] as Vector3, lead_pos)
			if fallback.is_empty():
				continue
			spec = fallback
		close_pen(spec, is_ward)


## Reuse the pen's posts, break rule and both sets of walls. Test the actual
## landing against the live field, including blockers owned by other hunters.
func fence(posts: PackedVector3Array, lead_pos: Vector3) -> bool:
	var a := posts[0]
	var b := posts[posts.size() - 1]
	var along := a.direction_to(b)
	var spec := {
		"center": (a + b) * 0.5, "along": along, "inland": along.cross(Vector3.UP),
		"depth": 0.0, "half_w": a.distance_to(b) * 0.5,
		"segments": [[a, b]], "posts": Array(posts), "flags": [], "fence": true,
	}
	if not can_place_pen(spec, lead_pos):
		return false
	close_pen(spec)
	return true


## Snaps a Quarantine Pen shut: registers NavField dynamic blockers + layer-1
## physics walls, chains, flags, and destructible posts the Colony can bite down.
func close_pen(spec: Dictionary, is_ward := false) -> Dictionary:
	if not is_ward:
		var normal_count := 0
		var oldest_idx := -1
		for i in pens.size():
			if not bool(pens[i]["ward"]):
				normal_count += 1
				if oldest_idx < 0:
					oldest_idx = i
		if normal_count >= MAX_NORMAL_PENS and oldest_idx >= 0:
			_open_pen(oldest_idx, false, true)

	var blockers: Array[Dictionary] = []
	var bodies: Array[StaticBody3D] = []
	var chain_links: Array[Node3D] = []
	var chain_patches: Array[Light.Patch] = []
	var lm := _light_mgr()
	var segs: Array = spec["segments"] as Array
	for s_idx in segs.size():
		var pair: Array = segs[s_idx] as Array
		var a: Vector3 = pair[0] as Vector3
		var b: Vector3 = pair[1] as Vector3
		var diff: Vector3 = flat(b - a)
		var seg_len: float = maxf(0.4, diff.length())
		var x_axis: Vector3 = diff / seg_len
		var z_axis: Vector3 = x_axis.cross(Vector3.UP).normalized()
		var mid := Vector3((a.x + b.x) * 0.5, 0.0, (a.z + b.z) * 0.5)
		blockers.append(_make_segment_blocker(a, b))
		Squares.lane(get_parent(), a, b, CHAIN_BLOCK_HALF + 0.16)

		# Physics barrier on layer 1 so neither Lead Rat nor folk pass through closed chains.
		var body := StaticBody3D.new()
		body.name = "QuarantineChain_%d_%d" % [pens_closed, s_idx]
		body.collision_layer = 1
		body.collision_mask = 0
		var col_shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(seg_len, 2.0, CHAIN_BLOCK_HALF * 2.0)
		col_shape.shape = box
		body.add_child(col_shape)
		body.top_level = true
		add_child(body)
		body.global_transform = Transform3D(Basis(x_axis, Vector3.UP, z_axis), Vector3(mid.x, 1.0, mid.z))
		bodies.append(body)

		if lm != null:
			var cp := lm.open(Light.LANE, a, x_axis, Vector2(seg_len, CHAIN_BLOCK_HALF + 0.16), 3)
			cp.gaps(0, [])
			cp.warn(0.55 if is_ward else 0.42)
			chain_patches.append(cp)

		if figure != null and not spec.get("fence", false):
			_hang_chain(a, b, is_ward, chain_links)
	if figure != null and spec.get("fence", false):
		_lay_fence(spec["posts"] as Array, chain_links)

	# Destructible Quarantine Posts at the inland corners: biting a post down opens the pen.
	var post_nodes: Array[Node3D] = []
	var post_rings: Array[Light.Patch] = []
	var post_tokens: Array[Node3D] = []
	var post_spots: Array = spec["posts"] as Array
	# Ward pens carry 1 post each (so 2 Ward pens = 2 posts, 3 = 3 posts);
	# normal pens carry 2 posts (biting either one drops the whole pen).
	var take_posts: int = 1 if is_ward else post_spots.size()
	for p_idx in mini(take_posts, post_spots.size()):
		var raw_spot: Vector3 = post_spots[p_idx] as Vector3
		var spot := Vector3(raw_spot.x, 0.0, raw_spot.z)
		var target := Node3D.new()
		target.name = "QuarantinePost_%d_%d" % [pens_closed, p_idx]
		var hp := InfectionComponent.new()
		hp.name = "Infection"
		hp.gain_multiplier = 9.0
		hp.gain_cap = 34.0
		target.add_child(hp)
		add_child(target)
		target.top_level = true
		target.global_position = spot
		target.add_to_group("townsfolk")
		target.add_to_group("raid_quarry")
		hp.died.connect(_on_post_bitten_down.bind(target), CONNECT_ONE_SHOT)
		post_nodes.append(target)

		if lm != null:
			var ring_p := lm.open(Light.RING, spot, Vector3.RIGHT, Vector2(1.30, 0.22), 3)
			ring_p.gaps(0, [])
			ring_p.warn(1.0)
			post_rings.append(ring_p)

		if figure != null:
			# Larger than life, so the swarm sees what to bite past the chain.
			var post_tok := Marks.token(self, "post", 1.5 if is_ward else 1.35)
			post_tok.global_position = spot
			post_tokens.append(post_tok)

	if figure != null:
		for fp: Vector3 in _flag_spots(spec, is_ward):
			var flag_tok := Marks.token(self, "flag", 1.0)
			flag_tok.global_position = fp
			post_tokens.append(flag_tok)

	var pen := {
		"spec": spec,
		"center": spec["center"] as Vector3,
		"ward": is_ward,
		"blocking": true,
		"blockers": blockers,
		"bodies": bodies,
		"links": chain_links,
		"patches": chain_patches,
		"posts": post_nodes,
		"post_rings": post_rings,
		"post_tokens": post_tokens,
		"age": 0.0,
		"life": INF if is_ward else PEN_LIFE,
	}
	pens.append(pen)
	pens_closed += 1
	_sync_nav_blockers()
	if DisplayServer.get_name() != "headless":
		Impact.land(lead_rat(), spec["center"] as Vector3, 0.30, heading)
		Impact.jolt(lead_rat(), spec["center"] as Vector3, 0.60)
		Vfx.play(get_tree(), &"trap_snap", spec["center"] as Vector3, Vector3.ZERO, 1.5)
	return pen


func _on_post_bitten_down(post: Node3D) -> void:
	for i in range(pens.size() - 1, -1, -1):
		var p_nodes: Array = pens[i]["posts"] as Array
		if p_nodes.has(post):
			var was_ward: bool = bool(pens[i]["ward"])
			var at: Vector3 = post.global_position if is_instance_valid(post) else (pens[i]["center"] as Vector3)
			_open_pen(i, true, false)
			if figure != null:
				_topple_post(at)
			if DisplayServer.get_name() != "headless":
				Vfx.play(get_tree(), &"topple", at, Vector3.ZERO, 1.4)
			if was_ward and raid != null and raid.active:
				raid.steps += 1
				if _ward_pens_live and _active_ward_pens() == 0:
					raid.finish_ward()
			break


## Where a pen's yellow flags stand: at its corners, beside the post where one stands.
func _flag_spots(spec: Dictionary, is_ward: bool) -> Array[Vector3]:
	var spots: Array[Vector3] = []
	var posts: Array = spec["posts"] as Array
	var with_post: int = mini(1 if is_ward else posts.size(), posts.size())
	var center: Vector3 = spec["center"] as Vector3
	for f_v: Variant in spec["flags"] as Array:
		var at: Vector3 = flat(f_v as Vector3)
		for p_idx in with_post:
			if flat_dist(at, posts[p_idx] as Vector3) < 0.05:
				at += flat(at - center).normalized() * 0.55
				break
		spots.append(at)
	return spots


## The heavy chain hung between two corners of a pen, sagging between them: its links
## one upright and one lying, black, or in a ward pen the enemy's ink.
func _hang_chain(a: Vector3, b: Vector3, is_ward: bool, into: Array[Node3D]) -> void:
	var span: Vector3 = flat(b - a)
	var length: float = span.length()
	if length < 0.3:
		return
	# It stops short of the corners, so the posts and flags there stand clear of it.
	var inset: float = minf(0.45, length * 0.2)
	var from: Vector3 = flat(a) + span / length * inset
	var to: Vector3 = flat(b) - span / length * inset
	var count: int = maxi(2, roundi((length - inset * 2.0) / 0.62))
	var key: String = "link_ward" if is_ward else "link"
	for i in count:
		var t: float = (i + 0.5) / float(count)
		var at: Vector3 = from.lerp(to, t) + Vector3.UP * _chain_height(t)
		var ahead: Vector3 = from.lerp(to, t + 0.02) + Vector3.UP * _chain_height(t + 0.02)
		var dir: Vector3 = (ahead - at).normalized()
		var up: Vector3 = (Vector3.UP - dir * dir.y).normalized()
		var link := Marks.token(self, key if i % 2 == 0 else key + "_edge", 1.0)
		link.global_transform = Transform3D(Basis(dir, up, dir.cross(up)), at)
		into.append(link)


## A fence's chain laid along the street from post to post (token_meshes.gd chain_ground,
## 0.84 m across), and its loose ends run on past the first and last posts, where the row is
## open.
func _lay_fence(posts: Array, into: Array[Node3D]) -> void:
	for i in posts.size() - 1:
		into.append(_chain_token("chain_ground", flat(posts[i] as Vector3), flat(posts[i + 1] as Vector3)))
	if posts.size() >= 2:
		for e: Array in [[posts[0], posts[1]], [posts[-1], posts[-2]]]:
			var at := flat(e[0] as Vector3)
			into.append(_chain_token("chain_loose", at, at + at - flat(e[1] as Vector3), false))


## A chain drawing (3 m along +z) laid from `a` towards `b`, stretched to reach it.
func _chain_token(key: String, a: Vector3, b: Vector3, stretch := true) -> Node3D:
	var span := b - a
	var length := maxf(0.3, span.length())
	var along := span / length
	var tok := Marks.token(self, key, 1.0)
	tok.global_transform = Transform3D(Basis(Vector3.UP.cross(along).normalized(), Vector3.UP, along * (length / 3.0 if stretch else 1.0)), a)
	return tok


## A bitten pen's chain fallen slack along each side a while (token_meshes.gd chain_fallen).
func _fall_chain(spec: Dictionary) -> void:
	var sides: Array = []
	var posts: Array = spec.get("posts", []) as Array
	if spec.get("fence", false):
		for i in posts.size() - 1:
			sides.append([posts[i], posts[i + 1]])
	else:
		sides = spec.get("segments", []) as Array
	for pair: Array in sides:
		var tok := _chain_token("chain_fallen", flat(pair[0] as Vector3), flat(pair[1] as Vector3))
		var lie := tok.create_tween()
		lie.tween_interval(2.4)
		lie.tween_callback(tok.queue_free)


## How high the chain hangs a share `t` of the way along a side: from the corners down.
static func _chain_height(t: float) -> float:
	return 0.30 + 0.62 * pow(2.0 * t - 1.0, 2.0)


## A post bitten down tips, then lies by its gnawed stump a while.
func _topple_post(at: Vector3) -> void:
	var tok := Marks.token(self, "post_tip", 1.0)
	tok.global_position = flat(at)
	var fall := tok.create_tween()
	fall.tween_interval(0.16)
	fall.tween_callback(func() -> void: Marks.redraw(tok, "post_down"))
	fall.tween_interval(2.4)
	fall.tween_callback(tok.queue_free)


func _open_pen(idx: int, broken: bool, timed_out: bool) -> void:
	if idx < 0 or idx >= pens.size():
		return
	var pen: Dictionary = pens[idx]
	pens.remove_at(idx)
	if broken:
		pens_broken += 1
	elif timed_out:
		pens_timed_out += 1
	for body: Variant in pen["bodies"] as Array:
		if body is StaticBody3D and is_instance_valid(body):
			(body as StaticBody3D).queue_free()
	if broken and figure != null:
		_fall_chain(pen["spec"] as Dictionary)
	for link: Variant in pen["links"] as Array:
		if is_instance_valid(link):
			(link as Node3D).queue_free()
	for cp: Variant in pen["patches"] as Array:
		if cp is Light.Patch:
			(cp as Light.Patch).close()
	for pr: Variant in pen["post_rings"] as Array:
		if pr is Light.Patch:
			(pr as Light.Patch).close()
	for tok: Variant in pen["post_tokens"] as Array:
		if tok is Node3D and is_instance_valid(tok):
			(tok as Node3D).queue_free()
	for post: Variant in pen["posts"] as Array:
		if post is Node3D and is_instance_valid(post):
			var pn := post as Node3D
			if pn.is_in_group("townsfolk"):
				pn.remove_from_group("townsfolk")
			if pn.is_in_group("raid_quarry"):
				pn.remove_from_group("raid_quarry")
			pn.queue_free()
	_sync_nav_blockers()


func _clear_all_pens(ward_only := false) -> void:
	for i in range(pens.size() - 1, -1, -1):
		if not ward_only or bool(pens[i]["ward"]):
			_open_pen(i, false, false)
	if not ward_only and colony != null and is_instance_valid(colony):
		colony.clear_dynamic_blockers(get_instance_id())


func _active_ward_pens() -> int:
	var n := 0
	for pen: Dictionary in pens:
		if bool(pen["ward"]):
			n += 1
	return n


# ------------------------------------------------------------------ Burning moored boats
func _boat_already_targeted(at: Vector3) -> bool:
	for pb: Dictionary in pending_boats:
		if flat_dist(pb["at"] as Vector3, at) < 1.2:
			return true
	for bb: Dictionary in burning_boats:
		if flat_dist(bb["at"] as Vector3, at) < 1.2:
			return true
	return false


func _rats_aboard_deck(deck: Rect2, lead_pos: Vector3) -> int:
	var grown: Rect2 = deck.grow(0.35)
	var count := 0
	if grown.has_point(Vector2(lead_pos.x, lead_pos.z)):
		count += 3
	if colony != null and colony.sim != null and colony.sim.rat_count() > 0:
		var sim: ColonySim = colony.sim
		for rid: int in sim.rat_ids():
			if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
				continue
			var rp: Vector3 = sim.rat_position(rid)
			if grown.has_point(Vector2(rp.x, rp.z)):
				count += 1
	return count


## Finds a moored boardable boat (`game.boats()` with `"deck"`), preferring one
## with rats aboard. Returns empty Dictionary if none qualifies.
func find_target_boat(lead_pos: Vector3, require_rats := true) -> Dictionary:
	var game_node := get_parent()
	if game_node == null or not game_node.has_method("boats"):
		return {}
	var boats_raw: Variant = game_node.call("boats")
	if not (boats_raw is Array):
		return {}
	var best: Dictionary = {}
	var best_score := -INF
	for b_v: Variant in boats_raw as Array:
		if not (b_v is Dictionary):
			continue
		var boat: Dictionary = b_v as Dictionary
		if not boat.has("deck") or str(boat.get("stage", "moored")) != "moored":
			continue
		var at: Vector3 = boat["at"] as Vector3
		if _boat_already_targeted(at):
			continue
		var d_lead: float = flat_dist(at, lead_pos)
		var d_boss: float = flat_dist(at, global_position)
		if minf(d_lead, d_boss) > BOAT_SEARCH_RANGE:
			continue
		var deck: Rect2 = boat["deck"] as Rect2
		var aboard: int = _rats_aboard_deck(deck, lead_pos)
		if require_rats and aboard <= 0:
			continue
		var score: float = float(aboard) * 12.0 - d_lead * 0.4
		if score > best_score:
			best_score = score
			best = boat
	return best


## Marks a moored boat's deck in enemy ink and throws a firebrand before setting
## it alight.
func begin_burn_boat(forced_boat: Dictionary = {}, is_ward := false) -> bool:
	var lead := lead_rat()
	var lead_pos: Vector3 = lead.global_position if lead != null else global_position
	var boat: Dictionary = forced_boat if not forced_boat.is_empty() else find_target_boat(lead_pos, true)
	# A boat that has burnt through has gone down: there is nothing left to set alight.
	if boat.is_empty() or not boat.has("deck") or str(boat.get("stage", "moored")) != "moored":
		return false
	var deck: Rect2 = boat["deck"] as Rect2
	var at: Vector3 = boat["at"] as Vector3
	var center := Vector3(deck.get_center().x, 0.0, deck.get_center().y)
	var axis: Vector3 = Vector3.RIGHT if deck.size.x >= deck.size.y else Vector3.BACK
	var length: float = maxf(deck.size.x, deck.size.y)
	var half_w: float = minf(deck.size.x, deck.size.y) * 0.5
	var start_pt: Vector3 = center - axis * (length * 0.5)

	var lane: Light.Patch = null
	var lm := _light_mgr()
	if lm != null:
		lane = lm.open(Light.LANE, start_pt, axis, Vector2(length, half_w + 0.25), 3)
		lane.gaps(0, [])
		lane.warn(0.0)
	var dz := world_zone("BoatFireMark", center)
	dz.set_meta(&"priority_telegraph", true)
	dz.set_circle(center, maxf(length * 0.52, 2.2), BOAT_MARK_TIME)
	var brand_tok: Node3D = null
	if figure != null:
		brand_tok = Marks.token(self, "brand", 2.0)
		brand_tok.global_position = Vector3(global_position.x, 1.8, global_position.z)
		brand_tok.visible = false
	pending_boats.append({
		"boat": boat,
		"at": at,
		"deck": deck,
		"center": center,
		"axis": axis,
		"length": length,
		"half_w": half_w,
		"from": Vector3(global_position.x, 1.8, global_position.z),
		"lane": lane,
		"zone": dz,
		"token": brand_tok,
		"t": 0.0,
		"dur": BOAT_MARK_TIME,
	})
	boats_marked += 1
	if not is_ward:
		aim(center)
		enter("mark_boat", BOAT_MARK_TIME)
	return true


func _dispose_pending_boat(pb: Dictionary) -> void:
	var lane: Light.Patch = pb.get("lane") as Light.Patch
	if lane != null:
		lane.close()
	var dz: DangerZone = pb.get("zone") as DangerZone
	if dz != null and is_instance_valid(dz):
		dz.retire()
	var tok: Node3D = pb.get("token") as Node3D
	if tok != null and is_instance_valid(tok):
		tok.queue_free()


func _clear_pending_boats() -> void:
	for pb: Dictionary in pending_boats:
		_dispose_pending_boat(pb)
	pending_boats.clear()


func _finish_pending_boats() -> void:
	var landed: Array[Dictionary] = pending_boats.duplicate()
	pending_boats.clear()
	for pb: Dictionary in landed:
		_dispose_pending_boat(pb)
		_ignite_boat(pb)


func _ignite_boat(pb: Dictionary) -> Dictionary:
	var deck: Rect2 = pb["deck"] as Rect2
	var at: Vector3 = pb["at"] as Vector3
	var center: Vector3 = pb["center"] as Vector3
	var axis: Vector3 = pb["axis"] as Vector3
	var length: float = float(pb["length"])
	var half_w: float = float(pb["half_w"])
	var start_pt: Vector3 = center - axis * (length * 0.5)

	var burn_lane: Light.Patch = null
	Squares.lane(get_parent(), start_pt, start_pt + axis * length, half_w + 0.2)
	var lm := _light_mgr()
	if lm != null:
		burn_lane = lm.open(Light.LANE, start_pt, axis, Vector2(length, half_w + 0.2), 3)
		burn_lane.gaps(0, [])
		burn_lane.warn(1.0)
	var dz := world_zone("BurningBoat", center)
	dz.set_circle(center, maxf(length * 0.52, 2.2), -1.0)
	var fires: Array[Node3D] = []
	if figure != null:
		var across: Vector3 = axis.cross(Vector3.UP).normalized()
		var places: Array[Vector3] = []
		# One blaze with a tall heart, not a row of even flames: x along the deck, y the
		# size, z across it.
		places.append(Vector3(-0.36, 0.85, 0.25))
		places.append(Vector3(-0.10, 1.5, -0.20))
		places.append(Vector3(0.14, 1.05, 0.30))
		places.append(Vector3(0.38, 0.7, -0.10))
		for j in places.size():
			var fire := Marks.token(self, "fire%d" % (j % 3), places[j].y * clampf(half_w / 1.1, 0.8, 1.3))
			fire.global_position = center + axis * (length * places[j].x) + across * (half_w * places[j].z)
			fires.append(fire)
	var fire_light: FireLight = null
	if DisplayServer.get_name() != "headless":
		fire_light = FireLight.fire(maxf(2.4, length * 0.45))
		fire_light.top_level = true
		add_child(fire_light)
		fire_light.global_position = center + Vector3.UP * 0.65
		Impact.land(lead_rat(), center, 0.37, axis)
		Impact.jolt(lead_rat(), center, 0.74)
		Vfx.play(get_tree(), &"torch_impact", center, Vector3.ZERO, 1.8)
		for u: float in [-0.35, 0.0, 0.35]:
			Vfx.play(get_tree(), &"flame", center + axis * (length * u), Vector3.UP, 1.2)
	# The hull chars black as the fire burns (harbour_boat.gd).
	var boat: Dictionary = pb.get("boat", {}) as Dictionary
	var game_node := get_parent()
	if not boat.is_empty() and game_node != null and game_node.has_method("char_boat"):
		game_node.call("char_boat", boat, BOAT_BURN_DURATION)
	var burn := {
		"boat": boat,
		"at": at,
		"deck": deck,
		"center": center,
		"axis": axis,
		"length": length,
		"half_w": half_w,
		"left": BOAT_BURN_DURATION,
		"lane": burn_lane,
		"zone": dz,
		"light": fire_light,
		"fires": fires,
		"beat": 0,
		"fx_left": 0.0,
	}
	burning_boats.append(burn)
	boats_ignited += 1
	return burn


## A fire that `burnt_out` sends its boat down where it burned; one put out
## sooner (he is beaten, or gone) leaves the boat as charred as it got. The
## deck stays in the nav either way, as it always has: the hull is a picture.
func _retire_burning_boat(idx: int, burnt_out := false) -> void:
	if idx < 0 or idx >= burning_boats.size():
		return
	var b: Dictionary = burning_boats[idx]
	burning_boats.remove_at(idx)
	var boat: Dictionary = b.get("boat", {}) as Dictionary
	var game_node := get_parent()
	if not boat.is_empty() and game_node != null and game_node.has_method("sink_boat"):
		if burnt_out:
			if bool(game_node.call("sink_boat", boat)):
				boats_sunk += 1
		else:
			game_node.call("quench_boat", boat)
	var lane: Light.Patch = b.get("lane") as Light.Patch
	if lane != null:
		lane.close()
	var dz: DangerZone = b.get("zone") as DangerZone
	if dz != null and is_instance_valid(dz):
		dz.retire()
	var fl: FireLight = b.get("light") as FireLight
	if fl != null and is_instance_valid(fl):
		fl.queue_free()
	for fire: Variant in b.get("fires", []) as Array:
		if is_instance_valid(fire):
			(fire as Node3D).queue_free()


func _clear_all_burning_boats() -> void:
	while not burning_boats.is_empty():
		_retire_burning_boat(burning_boats.size() - 1)
	_boat_dwell.clear()


## True if world XZ `pt` is standing on any currently burning boat deck.
func is_on_burning_boat(pt: Vector3) -> bool:
	var p2 := Vector2(pt.x, pt.z)
	for b: Dictionary in burning_boats:
		var deck: Rect2 = b["deck"] as Rect2
		if deck.grow(0.25).has_point(p2):
			return true
	return false


# ------------------------------------------------------------------ Per-frame stepping
func during(delta: float, lead: Node3D) -> void:
	if zone is HarbourMark:
		zone.warn(1.0 - (remaining - delta) / duration)
	_step_pending_pens(delta)
	_step_pens(delta)
	_step_pending_boats(delta)
	_step_burning_boats(delta, lead)
	_haul_chain()


func _step_pending_pens(delta: float) -> void:
	for m: Dictionary in pending_pens:
		m["t"] = float(m["t"]) + delta
		var dur: float = maxf(0.05, float(m["dur"]))
		var frac: float = clampf(float(m["t"]) / dur, 0.0, 1.0)
		for lp: Variant in m["lanes"] as Array:
			if lp is Light.Patch:
				(lp as Light.Patch).warn(frac)
		var dz: DangerZone = m.get("zone") as DangerZone
		if dz != null and is_instance_valid(dz):
			dz.danger_time_left = maxf(0.01, dur - float(m["t"]))
		if frac >= 0.45 and not bool(m.get("raised", false)):
			m["raised"] = true
			for tok: Variant in m["flags"] as Array:
				if is_instance_valid(tok):
					Marks.redraw(tok as Marks.Token, "flag")


func _step_pens(delta: float) -> void:
	for i in range(pens.size() - 1, -1, -1):
		var pen: Dictionary = pens[i]
		pen["age"] = float(pen["age"]) + delta
		var life: float = float(pen["life"])
		if is_finite(life) and float(pen["age"]) >= life:
			_open_pen(i, false, true)


func _step_pending_boats(delta: float) -> void:
	for i in range(pending_boats.size() - 1, -1, -1):
		var pb: Dictionary = pending_boats[i]
		var t: float = float(pb["t"]) + delta
		pb["t"] = t
		var dur: float = maxf(0.05, float(pb["dur"]))
		var frac: float = clampf(t / dur, 0.0, 1.0)
		var lane: Light.Patch = pb.get("lane") as Light.Patch
		if lane != null:
			lane.warn(frac)
		var dz: DangerZone = pb.get("zone") as DangerZone
		if dz != null and is_instance_valid(dz):
			dz.danger_time_left = maxf(0.01, dur - t)
		var tok: Node3D = pb.get("token") as Node3D
		if tok != null and is_instance_valid(tok):
			var u: float = clampf((frac - 0.35) / 0.65, 0.0, 1.0)
			var from_p: Vector3 = pb["from"] as Vector3
			var to_p: Vector3 = pb["center"] as Vector3
			var pos: Vector3 = from_p.lerp(to_p, u)
			pos.y = lerpf(from_p.y, 0.18, u) + 4.0 * BOAT_ARC_HEIGHT * u * (1.0 - u)
			tok.global_position = pos
			tok.rotation.z = u * TAU * 1.4
			tok.visible = frac >= 0.35
		if t >= dur and action != "mark_boat":
			pending_boats.remove_at(i)
			_dispose_pending_boat(pb)
			_ignite_boat(pb)


func _step_burning_boats(delta: float, lead: Node3D) -> void:
	for i in range(burning_boats.size() - 1, -1, -1):
		var b: Dictionary = burning_boats[i]
		var left: float = float(b["left"]) - delta
		b["left"] = left
		if left <= 0.0:
			_retire_burning_boat(i, true)
			continue
		var fl: FireLight = b.get("light") as FireLight
		if fl != null and is_instance_valid(fl):
			fl.base_energy = 0.8 * clampf(left / 0.8, 0.0, 1.0)
		# The fire boils: each tongue to its next drawing, eight times a second.
		var beat: int = int((BOAT_BURN_DURATION - left) * 8.0)
		if beat != int(b["beat"]):
			b["beat"] = beat
			var fires: Array = b["fires"] as Array
			for j in fires.size():
				if is_instance_valid(fires[j]):
					Marks.redraw(fires[j] as Marks.Token, "fire%d" % ((beat + j) % 3))
		var fx_left: float = float(b["fx_left"]) - delta
		if fx_left <= 0.0:
			fx_left = 0.20 if Settings.effects_level > 0 else 0.42
			if DisplayServer.get_name() != "headless":
				var center: Vector3 = b["center"] as Vector3
				var axis: Vector3 = b["axis"] as Vector3
				var side: Vector3 = axis.cross(Vector3.UP).normalized()
				var length: float = float(b["length"])
				var half_w: float = float(b["half_w"])
				var pt: Vector3 = center + axis * _rng.randf_range(-length * 0.42, length * 0.42) + side * _rng.randf_range(-half_w * 0.7, half_w * 0.7)
				Vfx.play(get_tree(), &"flame", pt, Vector3.UP, 1.05)
				if _rng.randf() < 0.35:
					Vfx.play(get_tree(), &"smoke", pt + Vector3.UP * 0.25, Vector3.UP, 0.9)
		b["fx_left"] = fx_left

	if burning_boats.is_empty():
		_boat_dwell.clear()
		_lead_boat_dwell = maxf(0.0, _lead_boat_dwell - delta * 2.0)
		return

	# Count dwell per rat and deal one whole wound per BOAT_WOUND_EVERY s.
	_boat_tick_left -= delta
	if _boat_tick_left <= 0.0:
		_boat_tick_left = BOAT_BURN_TICK
		if colony != null and colony.sim != null:
			var sim: ColonySim = colony.sim
			var damaged_any := false
			var alive_ids: Dictionary = {}
			for rid: int in sim.rat_ids():
				alive_ids[rid] = true
				if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
					continue
				var rp: Vector3 = sim.rat_position(rid)
				if is_on_burning_boat(rp):
					var dwell: float = float(_boat_dwell.get(rid, 0.0)) + BOAT_BURN_TICK
					if dwell >= BOAT_WOUND_EVERY:
						dwell -= BOAT_WOUND_EVERY
						sim.damage_rat(rid, 1.0)
						boat_burned_ids[rid] = true
						boat_burn_wounds += 1
						damaged_any = true
						if not sim.has_rat(rid):
							boat_burn_kills += 1
							_boat_dwell.erase(rid)
							continue
					_boat_dwell[rid] = dwell
				elif _boat_dwell.has(rid):
					_boat_dwell.erase(rid)
			for old_v: Variant in _boat_dwell.keys():
				var old_id: int = int(old_v)
				if not alive_ids.has(old_id):
					_boat_dwell.erase(old_id)
			if damaged_any:
				colony.settle()

	_lead_boat_cd = maxf(0.0, _lead_boat_cd - delta)
	if lead != null and is_instance_valid(lead) and not bool(lead.get("is_dead")) and not bool(lead.get("is_hidden")):
		if is_on_burning_boat(lead.global_position):
			_lead_boat_dwell += delta
			if _lead_boat_dwell >= LEAD_BOAT_GRACE and _lead_boat_cd <= 0.0:
				_lead_boat_cd = LEAD_BOAT_TICK
				lead.hit(1.0, global_position, "fire", self)
		else:
			_lead_boat_dwell = maxf(0.0, _lead_boat_dwell - delta * 2.0)


# ------------------------------------------------------------------ Ward hooks
func ward_begin(phase_num: int) -> void:
	_clear_pending_pens()
	_clear_all_pens(true)
	_ward_phase_active = phase_num
	_ward_pens_live = false
	_ward_boat_cd = 1.6
	var goal: int = ward_goal(phase_num)
	var lead_pos: Vector3 = raid.game._rat.position if raid != null and raid.game != null else global_position
	var placed := 0
	for i in goal:
		var ang: float = float(i) * TAU / float(goal) + float(phase_num) * 0.7
		var target_pt := Vector3(lead_pos.x + cos(ang) * 6.5, 0.0, lead_pos.z + sin(ang) * 6.5)
		if begin_pen_mark(target_pt, lead_pos, true):
			placed += 1
	if placed == 0:
		# Guaranteed fallback post pen near the boss so Ward can never soft-lock.
		var fallback: Dictionary = build_pen_spec(_resolve_open(global_position + Vector3(3.5, 0.0, 0.0)), Vector3.RIGHT, Vector3.BACK, 2.8, 3.2, false)
		begin_pen_mark(lead_pos, lead_pos, true, fallback)
	_ward_mark_left = PEN_WARD_MARK_TIME


func ward_tick(delta: float) -> bool:
	if not _ward_pens_live:
		_ward_mark_left -= delta
		if _ward_mark_left <= 0.0:
			_ward_pens_live = true
			_finish_pending_pens(true)
			if _active_ward_pens() == 0:
				return true
		return false
	if _ward_phase_active >= 2:
		_ward_boat_cd -= delta
		if _ward_boat_cd <= 0.0:
			_ward_boat_cd = 4.5
			var lead := lead_rat()
			var lp: Vector3 = lead.global_position if lead != null else global_position
			var boat: Dictionary = find_target_boat(lp, false)
			if not boat.is_empty():
				begin_burn_boat(boat, true)
	return _active_ward_pens() == 0


func ward_bait() -> Vector3:
	var lead_pos: Vector3 = raid.game._rat.position if raid != null and raid.game != null else global_position
	var best: Vector3 = global_position
	var best_d2 := INF
	for pen: Dictionary in pens:
		if not bool(pen["ward"]):
			continue
		for post_v: Variant in pen["posts"] as Array:
			if post_v is Node3D and is_instance_valid(post_v):
				var pp: Vector3 = (post_v as Node3D).global_position
				var d2: float = pp.distance_squared_to(lead_pos)
				if d2 < best_d2:
					best_d2 = d2
					best = pp
	return best


func ward_pursue(_next: Vector3, _shift: Vector3) -> void:
	_clear_pending_pens()
	_clear_all_pens(true)
	if raid != null and raid.active:
		ward_begin(_ward_phase_active)
		# Pursuit leaves the action at "ward". Restart only the drawing's
		# clock so the staff lands again with the new set of pens.
		if figure:
			figure._since = age
			figure._frame = -1


func ward_end(_exiting: bool) -> void:
	_ward_pens_live = false
	_ward_phase_active = 0
	_clear_pending_pens()
	_clear_all_pens(true)
	if _exiting:
		_clear_all_pens(false)
		_clear_pending_boats()
		_clear_all_burning_boats()


func _on_beaten() -> void:
	_drop_chain()
	_clear_pending_pens()
	_clear_all_pens(false)
	_clear_pending_boats()
	_clear_all_burning_boats()
	super()


func _exit_tree() -> void:
	_clear_pending_pens()
	_clear_all_pens(false)
	_clear_pending_boats()
	_clear_all_burning_boats()
	super()
