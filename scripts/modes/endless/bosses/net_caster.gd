extends "res://scripts/modes/endless/bosses/hunt.gd"
## The Net-Caster (Harbour Exterminator).
## Casts weighted nets over patches of the Colony after marking the landing
## patch in enemy ink, holds rats caught under the net, and hauls them toward
## the nearest open-water edge (water_edge(p).at + out * 1.5) to drown.
## Biting through the net (or biting the Net-Caster) frees caught rats and puts
## them safely back on stone via NavField.resolve_xy.
## His own woodcut (net_caster_meshes.gd); the cast-net in the air, on the stone and
## drawn up round what it caught, and the drag marks, are tokens (token_meshes.gd), the
## haul rope a Marks.band, the marks Light.RING / Light.LANE telegraphs.

const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const Light := preload("res://scripts/modes/endless/church/light.gd")
const HarbourMark := preload("res://scripts/modes/endless/bosses/harbour_mark.gd")

const BOLAS_RANGE := 6.0
const TRAWL_LENGTH := 8.0
## Where the Trawl's net lies along its strip, from his boots: across its far end.
const TRAWL_NET_AT := 6.4

const NET_MARK_TIME := 1.15
const NET_WARD_MARK_TIME := 1.00
const NET_RADIUS := Defence.KNOT_RADIUS
const NET_HOLD_RADIUS := 1.45
const NET_MAX_RATS := 16
const NET_MAX_PUPS := 4
const NET_HAUL_SPEED := 2.85
const NET_WARD2_HAUL_SPEED := 3.25
const NET_WATER_PULL_SPEED := 2.5
const NET_DROWN_OFFSET := 1.5
const NET_MAX_LIFE := 12.0
const NET_ARC_HEIGHT := 3.6
const MAX_NORMAL_NETS := 2
const CASTER_FREE_BITE := 2.5

var pending_casts: Array[Dictionary] = []
var active_nets: Array[Dictionary] = []

## Telemetry counters (read by checks and film probes).
var nets_marked := 0
var nets_landed := 0
var nets_bitten := 0
var nets_freed_by_caster := 0
var nets_finished := 0
var rats_netted := 0
var rats_freed := 0
var rats_drowned := 0
var drowned_ids: Dictionary = {}

var _caster_bite_accum := 0.0
var _ward_phase_active := 0
var _ward_next_cast_in := 0.0
var _band_tick := 0.0
## The Trawl's net, flung low along its strip and heaved home, and its rope.
var _trawl_net: Marks.Token = null
var _trawl_rope: MeshInstance3D = null
var _trawl_laid := false


func runs_during_ward() -> bool:
	return true


func ward_goal(phase_num: int) -> int:
	return 3 if phase_num >= 2 else 2


func travel(delta: float, lead: Node3D) -> void:
	var dist: float = flat_dist(global_position, lead.global_position)
	if dist > 12.0:
		approach(lead.global_position, 4.9, delta)
	elif dist < 4.5:
		var away: Vector3 = flat(global_position - lead.global_position).normalized()
		if away.length_squared() < 0.01:
			away = Vector3.RIGHT
		approach(global_position + away * 3.0, walk_speed * 0.9, delta)
	else:
		# Drift toward the nearest water edge so haul lines read along the quay.
		var w: Dictionary = find_water_target(lead.global_position)
		if not w.is_empty():
			var edge_at: Vector3 = w["edge_at"] as Vector3
			var out_dir: Vector3 = w["out"] as Vector3
			var stand_spot: Vector3 = _resolve_open(edge_at - out_dir * 2.4)
			if flat_dist(global_position, stand_spot) > 3.0 and flat_dist(stand_spot, lead.global_position) < 13.0:
				approach(stand_spot, walk_speed, delta)
				return
		var to_lead: Vector3 = flat(lead.global_position - global_position).normalized()
		if to_lead.length_squared() < 0.01:
			to_lead = Vector3.RIGHT
		var side: Vector3 = to_lead.cross(Vector3.UP).normalized()
		approach(lead.global_position + side * (5.2 if int(age * 0.5) % 2 == 0 else -5.2), walk_speed, delta)


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "recover", "bolas_rest", "trawl_rest":
			enter("walk", 1.45)
		"walk":
			if flat_dist(global_position, target_at) > 16.5:
				enter("walk", 0.5)
				return
			if not has_meta("journeyman") and flat_dist(global_position, lead.global_position) <= BOLAS_RANGE:
				_bolas(lead)
				return
			var patch_pos: Vector3 = target_at if defence.knot.is_finite() else _pick_net_patch(target_at)
			# Alternate net and Trawl only when the chosen patch is in reach.
			if not has_meta("journeyman") and flat_dist(global_position, patch_pos) <= TRAWL_LENGTH:
				beat_count += 1
				if beat_count % 2 == 0:
					_trawl(patch_pos)
					return
			begin_cast_net(patch_pos, false)
		"cast_mark":
			_land_pending_casts(false)
			enter("cast_throw", 0.35)
		"cast_throw":
			if not active_nets.is_empty():
				enter("haul", 2.1, true)
			else:
				enter("recover", 1.25, true)
		"haul":
			enter("recover", 1.35, true)
		"bolas", "trawl":
			smash(zone)
			var at := zone.danger_center
			if zone.danger_contains(lead.global_position):
				lead.hit(1.0, at, kind, self)
			Impact.land(lead, at, 0.30, heading)
			Impact.jolt(lead, at, 0.60)
			if action == "bolas":
				if colony:
					colony.kill_followers_where(zone.danger_contains)
				var radius := (zone.danger_radius + (zone as HarbourMark).inner) * 0.5
				for i in 8:
					var dir := heading.rotated(Vector3.UP, i * TAU / 8.0)
					Vfx.play(get_tree(), &"stomp", at + dir * radius, dir)
				enter("bolas_rest", 1.2, true)
			else:
				_pull_trawl()
				enter("trawl_rest", 1.4, true)
				_scratch_trawl()


func _bolas(lead: Node3D) -> bool:
	aim(lead.global_position)
	enter("bolas", 1.3)
	zone = HarbourMark.new().ring(self, 3.4, 5.0)
	if not zone:
		enter("walk", 0.5)
		return false
	return true


func _trawl(at: Vector3) -> void:
	aim(at)
	enter("trawl", 1.3)
	zone = HarbourMark.new().lane(self, 0.0, TRAWL_LENGTH, 2.2)


func _pull_trawl() -> void:
	if not colony or not colony.sim:
		return
	# One heave, released the same tick. Use the haul's direct pull for
	# Adults and Pups alike. A lasting lure would cap the catch at 64 Adults
	# and its rounded ends would also take rats beyond the marked strip.
	var sim := colony.sim
	var feet := _resolve_open(global_position)
	for id in sim.rat_ids():
		if sim.rat_state(id) < ColonySim.STATE_FUNNEL_IN and zone.danger_contains(sim.rat_position(id)):
			sim.set_rat_position(id, feet)


## The Trawl's net, drawn only (it is the strip that catches): flung low out of his
## hands 0.25 s in (net_caster_meshes.gd "trawl0") to lie across the far end of the
## strip, on its rope; heaved home down the strip in two drawings as it strikes, to
## the heap at his boots that he is drawn with.
func _fly_trawl() -> void:
	var gone := duration - remaining
	var flying := action == "trawl" and gone >= 0.25
	var heaving := action == "trawl_rest" and _trawl_net != null and gone < 0.17
	if not flying and not heaving:
		_drop_trawl()
		return
	if _trawl_net == null:
		_trawl_net = Marks.token(self, "net_fly", 1.0)
		_trawl_rope = Marks.band(self)
		_trawl_laid = false
	var yaw := atan2(heading.x, heading.z)
	var feet := flat(global_position)
	var lies := feet + heading * TRAWL_NET_AT
	var at := lies
	if flying:
		var u := clampf((gone - 0.25) / 0.17, 0.0, 1.0)
		var from := feet + heading * 1.2 + Vector3.UP * 1.6
		at = from.lerp(lies, u)
		at.y = lerpf(from.y, 0.0, u) + 1.1 * u * (1.0 - u)
		if u >= 1.0 and not _trawl_laid:
			_trawl_laid = true
			Marks.redraw(_trawl_net, "net_open")
		var grow := lerpf(0.7, 1.0, u)
		var lie := Vector3(0.85, 1.0, 1.15) if _trawl_laid else Vector3.ONE * grow
		_trawl_net.global_transform = Transform3D(Basis(Vector3.UP, yaw + (0.0 if _trawl_laid else u * 2.4)) * Basis.from_scale(lie), at)
	else:
		at = lies.lerp(feet + heading * 1.4, clampf(gone / 0.17, 0.0, 1.0))
		_trawl_net.global_transform = Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(0.80, 1.0, 0.95)), at)
	var hands := feet + heading * 0.5 + Vector3.UP * 1.5
	var edge := at - heading * (1.3 if _trawl_laid else 0.3) + Vector3.UP * 0.25
	Marks.stroke(_trawl_rope, PackedVector3Array([hands, hands.lerp(edge, 0.5) - Vector3.UP * 0.25, edge]), 0.15, Color("191512"), Marks.over_crowd(self))


func _drop_trawl() -> void:
	if _trawl_net != null and is_instance_valid(_trawl_net):
		_trawl_net.queue_free()
	if _trawl_rope != null and is_instance_valid(_trawl_rope):
		_trawl_rope.queue_free()
	_trawl_net = null
	_trawl_rope = null
	_trawl_laid = false


## Where the Trawl was heaved home: scratches on the stone down its strip, a while.
func _scratch_trawl() -> void:
	var basis := Basis(heading, Vector3.UP, heading.cross(Vector3.UP))
	for d: float in [1.9, 3.5, 5.1, 6.7]:
		for s: float in [-0.55, 0.55]:
			var mark := Marks.token(self, "drag", 1.0)
			mark.global_transform = Transform3D(basis, flat(global_position) + heading * (d + s * 0.4) + heading.cross(Vector3.UP) * s)
			var wear := mark.create_tween()
			wear.tween_interval(3.2)
			wear.tween_callback(mark.queue_free)


## The drawings tell the net biting (net_caster_meshes.gd `net_snap`) from his
## Barrage, which barrage.gd also poses as `cast_throw`.
func pose_action() -> String:
	return "net_snap" if action == "cast_throw" else super()


## Dev (playground.gd): `net` casts where his turn would. It hauls only what
## it catches, so give the playground rats (--rats=) to see the haul.
func playground_move(move_name: String) -> bool:
	if move_name == "bolas":
		if has_meta("journeyman") or not playground_in_range(BOLAS_RANGE):
			return false
		return _bolas(lead_rat())
	if move_name == "trawl":
		if has_meta("journeyman") or not playground_in_range(TRAWL_LENGTH):
			return false
		var target := defence.target(lead_rat().global_position)
		_trawl(target if defence.knot.is_finite() else _pick_net_patch(target))
		return true
	if move_name != "net":
		return super(move_name)
	if not playground_in_range(16.5):
		return false
	var at := defence.target(lead_rat().global_position)
	begin_cast_net(at if defence.knot.is_finite() else _pick_net_patch(at), false)
	return true


func _light_mgr() -> Light:
	var parent_node := get_parent()
	if parent_node != null:
		var church: Variant = parent_node.get("church")
		if church != null and is_instance_valid(church):
			var lm: Variant = church.get("light")
			if lm is Light:
				return lm as Light
	return null


func _resolve_open(p: Vector3) -> Vector3:
	var flat_p := Vector3(p.x, 0.0, p.z)
	if colony != null and colony.nav != null:
		var r: Vector2 = colony.nav.resolve_xy(Vector2(flat_p.x, flat_p.z))
		return Vector3(r.x, 0.0, r.y)
	return flat_p


func _pick_net_patch(lead_pos: Vector3) -> Vector3:
	if colony and colony.sim and colony.sim.adult_count() >= 3:
		var knot := Defence.densest(colony, lead_pos, 14.0)
		if knot.is_finite():
			return _resolve_open(knot)
	return _resolve_open(lead_pos)


# ------------------------------------------------------------------ Water edge lookup
## Resolves the nearest open-water drowning point for a net at `from_pos`:
## `{"edge_at", "out", "drown_at" (edge_at + out * 1.5), "has_water"}`.
## Slides off gangplanks/decks so `drown_at` always sits over real open water.
func find_water_target(from_pos: Vector3) -> Dictionary:
	var game_node := get_parent()
	if game_node == null or not game_node.has_method("water_edge"):
		return {}
	var edge_raw: Variant = game_node.call("water_edge", from_pos)
	if not (edge_raw is Dictionary) or (edge_raw as Dictionary).is_empty():
		return {}
	var edge: Dictionary = edge_raw as Dictionary
	var edge_at: Vector3 = flat(edge["at"] as Vector3)
	var out_dir: Vector3 = flat(edge["out"] as Vector3).normalized()
	if out_dir.length_squared() < 0.01:
		return {}
	var drown_at: Vector3 = edge_at + out_dir * NET_DROWN_OFFSET
	var has_open_check: bool = game_node.has_method("is_open_water")
	if not has_open_check or bool(game_node.call("is_open_water", drown_at)):
		return {"edge_at": edge_at, "out": out_dir, "drown_at": drown_at, "has_water": true}

	# Slide along the quay tangent to clear a gangplank or boat deck.
	var tangent := Vector3(-out_dir.z, 0.0, out_dir.x)
	var offsets: Array[float] = []
	offsets.append(2.0)
	offsets.append(-2.0)
	offsets.append(4.0)
	offsets.append(-4.0)
	offsets.append(6.5)
	offsets.append(-6.5)
	offsets.append(9.0)
	offsets.append(-9.0)
	for off: float in offsets:
		var cand_edge: Vector3 = edge_at + tangent * off
		var cand_drown: Vector3 = cand_edge + out_dir * NET_DROWN_OFFSET
		if bool(game_node.call("is_open_water", cand_drown)):
			return {"edge_at": cand_edge, "out": out_dir, "drown_at": cand_drown, "has_water": true}

	# Broad scan over all standing quay segments for the closest real open-water lip.
	if game_node.has_method("quays"):
		var quays_raw: Variant = game_node.call("quays")
		if quays_raw is Array:
			var best_d := INF
			var best_res: Dictionary = {}
			for q_v: Variant in quays_raw as Array:
				if not (q_v is Dictionary):
					continue
				var q: Dictionary = q_v as Dictionary
				var qa: Vector3 = q["a"] as Vector3
				var qb: Vector3 = q["b"] as Vector3
				var qout: Vector3 = flat(q["out"] as Vector3).normalized()
				for frac: float in [0.15, 0.35, 0.5, 0.65, 0.85]:
					var pt: Vector3 = qa.lerp(qb, frac)
					var dr: Vector3 = pt + qout * NET_DROWN_OFFSET
					if bool(game_node.call("is_open_water", dr)):
						var d: float = flat_dist(from_pos, pt)
						if d < best_d:
							best_d = d
							best_res = {"edge_at": flat(pt), "out": qout, "drown_at": flat(dr), "has_water": true}
			if not best_res.is_empty():
				return best_res

	return {"edge_at": edge_at, "out": out_dir, "drown_at": drown_at, "has_water": true}


# ------------------------------------------------------------------ Casting & landing
## Marks a weighted net's landing patch and haul line in enemy ink before casting.
func begin_cast_net(target_pos: Vector3, is_ward := false, mark_time := -1.0) -> Dictionary:
	var target: Vector3 = _resolve_open(target_pos)
	var dur: float = mark_time if mark_time > 0.0 else (NET_WARD_MARK_TIME if is_ward else NET_MARK_TIME)
	var water: Dictionary = find_water_target(target)
	var lm := _light_mgr()
	var ring_patch: Light.Patch = null
	var haul_lane: Light.Patch = null
	if lm != null:
		ring_patch = lm.open(Light.RING, target, Vector3.RIGHT, Vector2(NET_RADIUS * 0.55, NET_RADIUS * 0.45), 3)
		ring_patch.gaps(0, [])
		ring_patch.warn(0.0)
		if not water.is_empty():
			var edge_at: Vector3 = water["edge_at"] as Vector3
			var to_edge: Vector3 = flat(edge_at - target)
			var haul_len: float = to_edge.length()
			if haul_len > 0.6:
				haul_lane = lm.open(Light.LANE, target, to_edge / haul_len, Vector2(haul_len, 0.55), 3)
				haul_lane.gaps(0, [])
				haul_lane.warn(0.0)
	var dz := world_zone("NetCastMark", target)
	dz.set_meta(&"priority_telegraph", true)
	dz.set_circle(target, NET_RADIUS, dur)
	var fly_tok: Node3D = null
	if figure != null:
		fly_tok = Marks.token(self, "net_fly0", 1.0)
		fly_tok.global_position = Vector3(global_position.x, 1.75, global_position.z)
		fly_tok.visible = false
	var cast_data := {
		"from": Vector3(global_position.x, 1.75, global_position.z),
		"to": target,
		"water": water,
		"ward": is_ward,
		"ring": ring_patch,
		"lane": haul_lane,
		"zone": dz,
		"token": fly_tok,
		"t": 0.0,
		"dur": dur,
	}
	pending_casts.append(cast_data)
	nets_marked += 1
	if not is_ward:
		aim(target)
		enter("cast_mark", dur)
	return cast_data


func _dispose_pending_cast(c: Dictionary) -> void:
	var rp: Light.Patch = c.get("ring") as Light.Patch
	if rp != null:
		rp.close()
	var lp: Light.Patch = c.get("lane") as Light.Patch
	if lp != null:
		lp.close()
	var dz: DangerZone = c.get("zone") as DangerZone
	if dz != null and is_instance_valid(dz):
		dz.retire()
	var tok: Node3D = c.get("token") as Node3D
	if tok != null and is_instance_valid(tok):
		tok.queue_free()


func _clear_pending_casts() -> void:
	for c: Dictionary in pending_casts:
		_dispose_pending_cast(c)
	pending_casts.clear()


func _land_pending_casts(ward_only := false) -> void:
	for i in range(pending_casts.size() - 1, -1, -1):
		var c: Dictionary = pending_casts[i]
		var is_ward: bool = bool(c["ward"])
		if ward_only and not is_ward:
			continue
		if not ward_only and is_ward:
			continue
		pending_casts.remove_at(i)
		_dispose_pending_cast(c)
		_land_net(c)


func _is_pup_netted(pid: int) -> bool:
	for net: Dictionary in active_nets:
		var pups: Array = net["pups"] as Array
		if pups.has(pid):
			return true
	return false


func tangle(at: Vector3, radius: float) -> void:
	leave_throw(at, radius, 6.0, "net_open", 0.6, 4)


func _land_net(c: Dictionary) -> Dictionary:
	Squares.crush(get_parent(), c.to, NET_RADIUS)
	var at: Vector3 = c["to"] as Vector3
	var is_ward: bool = bool(c["ward"])
	var water: Dictionary = c["water"] as Dictionary
	if water.is_empty():
		water = find_water_target(at)

	# Lead Rat caught under the falling weighted net takes a hit and is held briefly.
	var lead := lead_rat()
	if lead != null and is_instance_valid(lead) and not bool(lead.get("is_dead")) and not bool(lead.get("is_hidden")):
		if flat_dist(lead.global_position, at) <= NET_RADIUS:
			lead.hit(1.0, at, "net")

	# Capture outdoor Adults and Pups under the weighted net.
	var adults: Array[int] = []
	var pups: Array[int] = []
	if colony != null and colony.sim != null and colony.sim.rat_count() > 0:
		var sim: ColonySim = colony.sim
		var lured: PackedInt32Array = sim.lure_adults(at, at, NET_RADIUS, NET_MAX_RATS)
		for rid: int in lured:
			adults.append(rid)
		for rid: int in sim.rat_ids():
			if pups.size() >= NET_MAX_PUPS:
				break
			if not sim.rat_is_pup(rid) or sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
				continue
			if _is_pup_netted(rid):
				continue
			if flat_dist(sim.rat_position(rid), at) <= NET_RADIUS:
				pups.append(rid)

	var caught_count: int = adults.size() + pups.size()
	rats_netted += caught_count
	nets_landed += 1
	if DisplayServer.get_name() != "headless":
		Impact.land(lead, at, 0.26, heading)
		Impact.jolt(lead, at, 0.52)
		Vfx.play(get_tree(), &"trap_snap", at, Vector3.ZERO, 1.45)

	# A loaded haul still goes to water. A missed throw lies in wait.
	if caught_count == 0 and not is_ward:
		tangle(at, NET_RADIUS)
		return {}

	if not is_ward:
		var normal_count := 0
		var oldest_idx := -1
		for i in active_nets.size():
			if not bool(active_nets[i]["ward"]):
				normal_count += 1
				if oldest_idx < 0:
					oldest_idx = i
		if normal_count >= MAX_NORMAL_NETS and oldest_idx >= 0:
			_retire_net(oldest_idx, true)

	var has_water: bool = not water.is_empty() and bool(water.get("has_water", false))
	var edge_at: Vector3 = water["edge_at"] as Vector3 if has_water else flat(global_position)
	var out_dir: Vector3 = water["out"] as Vector3 if has_water else flat(global_position - at).normalized()
	var drown_at: Vector3 = water["drown_at"] as Vector3 if has_water else edge_at

	# Destructible Net node: Colony can bite through it to free every trapped rat.
	var target := Node3D.new()
	target.name = "WeightedNet_%d" % nets_landed
	var hp := InfectionComponent.new()
	hp.name = "Infection"
	hp.gain_multiplier = 10.0
	hp.gain_cap = 38.0
	target.add_child(hp)
	add_child(target)
	target.top_level = true
	target.global_position = at
	target.add_to_group("townsfolk")
	target.add_to_group("raid_quarry")
	hp.died.connect(_on_net_bitten_through.bind(target), CONNECT_ONE_SHOT)

	var ring_patch: Light.Patch = null
	var haul_lane: Light.Patch = null
	var lm := _light_mgr()
	if lm != null:
		ring_patch = lm.open(Light.RING, at, Vector3.RIGHT, Vector2(1.75, 0.30), 3)
		ring_patch.gaps(0, [])
		ring_patch.warn(0.9)
		if has_water:
			var to_d: Vector3 = flat(drown_at - at)
			var hl: float = to_d.length()
			if hl > 0.4:
				haul_lane = lm.open(Light.LANE, at, to_d / hl, Vector2(hl, 0.48), 3)
				haul_lane.gaps(0, [])
				haul_lane.warn(0.65)

	var token: Node3D = null
	var haul_rope: MeshInstance3D = null
	if figure != null:
		token = Marks.token(self, "net_full" if caught_count > 0 else "net_open", 1.15 if is_ward else 1.0)
		token.global_position = at
		haul_rope = Marks.band(self)

	var net_data := {
		"pos": at,
		"start_pos": at,
		"edge_at": edge_at,
		"out": out_dir,
		"drown_at": drown_at,
		"has_water": has_water,
		"phase": "land_haul",
		"ward": is_ward,
		"adults": adults,
		"pups": pups,
		"target": target,
		"ring": ring_patch,
		"haul_lane": haul_lane,
		"token": token,
		"rope": haul_rope,
		"drag_from": at,
		"age": 0.0,
		"speed": NET_WARD2_HAUL_SPEED if (is_ward and _ward_phase_active >= 2) else NET_HAUL_SPEED,
	}
	active_nets.append(net_data)
	_draw_net_bands(net_data)
	return net_data


func _on_net_bitten_through(target: Node3D) -> void:
	for i in range(active_nets.size() - 1, -1, -1):
		if active_nets[i].get("target") == target:
			var was_ward: bool = bool(active_nets[i]["ward"])
			var at: Vector3 = active_nets[i]["pos"] as Vector3
			nets_bitten += 1
			_retire_net(i, true)
			if DisplayServer.get_name() != "headless":
				Vfx.play(get_tree(), &"boss_break", at, Vector3.ZERO, 1.2)
			if was_ward and raid != null and raid.active:
				raid.steps += 1
				if raid.steps >= ward_goal(_ward_phase_active):
					raid.finish_ward()
			break


func _free_net_rats(net: Dictionary) -> void:
	if colony == null or not is_instance_valid(colony) or colony.sim == null:
		return
	var sim: ColonySim = colony.sim
	var nav: NavField = colony.nav
	var adults: Array = net["adults"] as Array
	for rid_v: Variant in adults:
		var rid: int = int(rid_v)
		sim.release_lure(rid)
		if sim.has_rat(rid):
			# Put any rat dragged near/over the quay lip safely back on stone.
			if nav != null:
				var rp: Vector3 = sim.rat_position(rid)
				var safe: Vector2 = nav.resolve_xy(Vector2(rp.x, rp.z))
				sim.set_rat_position(rid, Vector3(safe.x, 0.0, safe.y))
			rats_freed += 1
	adults.clear()
	var pups: Array = net["pups"] as Array
	for pid_v: Variant in pups:
		var pid: int = int(pid_v)
		if sim.has_rat(pid):
			if nav != null:
				var pp: Vector3 = sim.rat_position(pid)
				var safe_p: Vector2 = nav.resolve_xy(Vector2(pp.x, pp.z))
				sim.set_rat_position(pid, Vector3(safe_p.x, 0.0, safe_p.y))
			rats_freed += 1
	pups.clear()


func _drown_net_rats(net: Dictionary) -> void:
	if colony == null or not is_instance_valid(colony) or colony.sim == null:
		return
	var sim: ColonySim = colony.sim
	var drowned_now := 0
	var adults: Array = net["adults"] as Array
	for rid_v: Variant in adults:
		var rid: int = int(rid_v)
		sim.release_lure(rid)
		if sim.has_rat(rid):
			sim.kill_rat(rid)
			drowned_ids[rid] = true
			drowned_now += 1
	adults.clear()
	var pups: Array = net["pups"] as Array
	for pid_v: Variant in pups:
		var pid: int = int(pid_v)
		if sim.has_rat(pid):
			sim.kill_rat(pid)
			drowned_ids[pid] = true
			drowned_now += 1
	pups.clear()
	if drowned_now > 0:
		rats_drowned += drowned_now
		colony.settle()
		if DisplayServer.get_name() != "headless":
			var at: Vector3 = net["drown_at"] as Vector3
			var out_dir: Vector3 = net["out"] as Vector3
			Vfx.play(get_tree(), &"endless_crater", at, out_dir, 1.35)
			Vfx.play(get_tree(), &"stomp", at, out_dir, 1.5)


func _retire_net(idx: int, release_rats: bool) -> void:
	if idx < 0 or idx >= active_nets.size():
		return
	var net: Dictionary = active_nets[idx]
	active_nets.remove_at(idx)
	if release_rats:
		_free_net_rats(net)
	var rp: Light.Patch = net.get("ring") as Light.Patch
	if rp != null:
		rp.close()
	var hl: Light.Patch = net.get("haul_lane") as Light.Patch
	if hl != null:
		hl.close()
	for node_key: String in ["token", "rope"]:
		var n: Node3D = net.get(node_key) as Node3D
		if n != null and is_instance_valid(n):
			n.queue_free()
	var target: Node3D = net.get("target") as Node3D
	if target != null and is_instance_valid(target):
		if target.is_in_group("townsfolk"):
			target.remove_from_group("townsfolk")
		if target.is_in_group("raid_quarry"):
			target.remove_from_group("raid_quarry")
		target.queue_free()


## Frees every active net (optionally only non-Ward nets) and puts caught rats
## safely back on stone.
func free_all_nets(by_caster := false, ward_only := false) -> void:
	for i in range(active_nets.size() - 1, -1, -1):
		if ward_only and not bool(active_nets[i]["ward"]):
			continue
		if by_caster:
			nets_freed_by_caster += 1
		_retire_net(i, true)


# ------------------------------------------------------------------ Biting the Net-Caster frees nets
func _on_bitten(chunk: float) -> void:
	super(chunk)
	if is_beaten or active_nets.is_empty():
		return
	if raid != null and raid.active:
		return
	_caster_bite_accum += chunk
	if _caster_bite_accum >= CASTER_FREE_BITE:
		_caster_bite_accum = 0.0
		free_all_nets(true, false)
		if DisplayServer.get_name() != "headless":
			Vfx.play(get_tree(), &"boss_break", global_position, Vector3.ZERO, 1.3)
		enter("recover", 1.8, true)


# ------------------------------------------------------------------ Per-frame stepping
func during(delta: float, _lead: Node3D) -> void:
	if zone is HarbourMark:
		zone.warn(1.0 - (remaining - delta) / duration)
	_step_pending_casts(delta)
	_step_active_nets(delta)
	_fly_trawl()


func _step_pending_casts(delta: float) -> void:
	for i in range(pending_casts.size() - 1, -1, -1):
		var c: Dictionary = pending_casts[i]
		var t: float = float(c["t"]) + delta
		c["t"] = t
		var dur: float = maxf(0.05, float(c["dur"]))
		var frac: float = clampf(t / dur, 0.0, 1.0)
		var rp: Light.Patch = c.get("ring") as Light.Patch
		if rp != null:
			rp.warn(frac)
		var lp: Light.Patch = c.get("lane") as Light.Patch
		if lp != null:
			lp.warn(frac * 0.7)
		var dz: DangerZone = c.get("zone") as DangerZone
		if dz != null and is_instance_valid(dz):
			dz.danger_time_left = maxf(0.01, dur - t)
		var tok: Node3D = c.get("token") as Node3D
		if tok != null and is_instance_valid(tok):
			var u: float = clampf((frac - 0.35) / 0.65, 0.0, 1.0)
			var from_p: Vector3 = c["from"] as Vector3
			var to_p: Vector3 = c["to"] as Vector3
			var pos: Vector3 = from_p.lerp(to_p, u)
			pos.y = lerpf(from_p.y, 0.22, u) + 4.0 * NET_ARC_HEIGHT * u * (1.0 - u)
			tok.global_position = pos
			tok.rotation.y = u * TAU * 2.0
			# It opens as it flies, its weights swung out, to the net that lies on the stone as
			# it lands (throw_meshes.gd net_fly: 4.6 m across when open).
			var open := "net_fly%d" % mini(2, int(u * 3.0))
			if tok.get_meta(&"drawn", "") != open:
				tok.set_meta(&"drawn", open)
				Marks.redraw(tok as Marks.Token, open)
			tok.scale = Vector3.ONE * (0.93 if bool(c["ward"]) else 1.13)
			tok.visible = frac >= 0.35
		if t >= dur and (bool(c["ward"]) or action != "cast_mark"):
			pending_casts.remove_at(i)
			_dispose_pending_cast(c)
			_land_net(c)


func _step_active_nets(delta: float) -> void:
	if active_nets.is_empty():
		_caster_bite_accum = 0.0
		return
	_band_tick -= delta
	var redraw_bands: bool = _band_tick <= 0.0
	if redraw_bands:
		_band_tick = 1.0 / 12.0
	var sim: ColonySim = colony.sim if (colony != null and is_instance_valid(colony)) else null
	var nav: NavField = colony.nav if (colony != null and is_instance_valid(colony)) else null

	for i in range(active_nets.size() - 1, -1, -1):
		var net: Dictionary = active_nets[i]
		net["age"] = float(net["age"]) + delta
		var adults: Array = net["adults"] as Array
		var pups: Array = net["pups"] as Array

		# Prune rats that died from external sources while held.
		if sim != null:
			for j in range(adults.size() - 1, -1, -1):
				var rid: int = int(adults[j])
				if not sim.has_rat(rid):
					sim.release_lure(rid)
					adults.remove_at(j)
			for j in range(pups.size() - 1, -1, -1):
				if not sim.has_rat(int(pups[j])):
					pups.remove_at(j)

		# Retire if timed out or (for normal nets) all rats already gone.
		if float(net["age"]) >= NET_MAX_LIFE or (not bool(net["ward"]) and adults.is_empty() and pups.is_empty()):
			nets_finished += 1
			_retire_net(i, true)
			continue

		var pos: Vector3 = net["pos"] as Vector3
		var edge_at: Vector3 = net["edge_at"] as Vector3
		var out_dir: Vector3 = net["out"] as Vector3
		var drown_at: Vector3 = net["drown_at"] as Vector3
		var has_water: bool = bool(net["has_water"])
		var phase: String = str(net["phase"])
		var haul_speed: float = float(net["speed"])

		if phase == "land_haul":
			var to_edge: Vector3 = flat(edge_at - pos)
			var dist_edge: float = to_edge.length()
			if dist_edge <= 0.45:
				pos = edge_at
				if has_water:
					net["phase"] = "water_pull"
					phase = "water_pull"
				else:
					# Non-Harbour fallback: hold until bitten or timeout.
					pass
			else:
				pos += (to_edge / dist_edge) * minf(dist_edge, haul_speed * delta)
		if phase == "water_pull":
			var to_drown: Vector3 = flat(drown_at - pos)
			var dist_drown: float = to_drown.length()
			var step_d: float = NET_WATER_PULL_SPEED * delta
			if dist_drown <= maxf(0.35, step_d):
				pos = drown_at
				net["pos"] = pos
				_drown_net_rats(net)
				nets_finished += 1
				_retire_net(i, false)
				continue
			pos += (to_drown / dist_drown) * step_d

		net["pos"] = pos

		# Hold & drag every caught rat inside the net toward the water's edge.
		if sim != null:
			var total_caught: int = maxi(1, adults.size() + pups.size())
			for idx in adults.size():
				var rid: int = int(adults[idx])
				var ang: float = TAU * float(idx) / float(total_caught) + float(net["age"]) * 1.4
				var rad: float = 0.30 + 0.50 * fposmod(float(idx) * 0.618, 1.0)
				var slot: Vector3 = pos + Vector3(cos(ang), 0.0, sin(ang)) * (rad * (0.45 if phase == "water_pull" else 1.0))
				sim.lure_goal(rid, slot)
				if phase == "water_pull":
					sim.set_rat_position(rid, slot)
				else:
					var rp: Vector3 = sim.rat_position(rid)
					if flat_dist(rp, pos) > NET_HOLD_RADIUS:
						var pulled: Vector3 = rp.lerp(slot, clampf(delta * 8.0, 0.0, 1.0))
						if nav != null:
							var safe_xy: Vector2 = nav.resolve_xy(Vector2(pulled.x, pulled.z))
							pulled = Vector3(safe_xy.x, 0.0, safe_xy.y)
						sim.set_rat_position(rid, pulled)
			for idx in pups.size():
				var pid: int = int(pups[idx])
				var ang: float = TAU * float(adults.size() + idx) / float(total_caught) + float(net["age"]) * 1.4
				var slot: Vector3 = pos + Vector3(cos(ang), 0.0, sin(ang)) * 0.45
				var target_p: Vector3 = slot
				if phase != "water_pull" and nav != null:
					var safe_p: Vector2 = nav.resolve_xy(Vector2(slot.x, slot.z))
					target_p = Vector3(safe_p.x, 0.0, safe_p.y)
				sim.set_rat_position(pid, target_p)

		# Keep the destructible Net node on dry stone even during water_pull so free rats
		# on the quay lip can still bite through the net/rope up to the last moment.
		var target: Node3D = net.get("target") as Node3D
		if target != null and is_instance_valid(target):
			var bite_pos: Vector3 = _resolve_open(edge_at - out_dir * 0.45) if phase == "water_pull" else pos
			target.global_position = bite_pos
		var rp: Light.Patch = net.get("ring") as Light.Patch
		if rp != null:
			rp.put(pos, Vector3.RIGHT, Vector2(1.75, 0.30))
		var hl: Light.Patch = net.get("haul_lane") as Light.Patch
		if hl != null:
			var to_dr: Vector3 = flat(drown_at - pos)
			var hlen: float = to_dr.length()
			if hlen > 0.35:
				hl.put(pos, to_dr / hlen, Vector2(hlen, 0.48))
		var tok: Node3D = net.get("token") as Node3D
		if tok != null and is_instance_valid(tok):
			tok.global_position = pos
			if phase == "land_haul":
				_drag_marks(net, pos)
		if redraw_bands:
			_draw_net_bands(net)


func _draw_net_bands(net: Dictionary) -> void:
	if figure == null:
		return
	var pos: Vector3 = net["pos"] as Vector3
	var edge_at: Vector3 = net["edge_at"] as Vector3
	var lift: Vector3 = Marks.over_crowd(self)
	var rope: MeshInstance3D = net.get("rope") as MeshInstance3D
	if rope != null and is_instance_valid(rope):
		var anchor: Vector3 = global_position + Vector3.UP * 1.45
		var end_pt: Vector3 = pos + Vector3.UP * 0.35
		if flat_dist(anchor, end_pt) < 0.25:
			anchor = edge_at + Vector3.UP * 0.45
		var mid: Vector3 = anchor.lerp(end_pt, 0.5) - Vector3.UP * 0.16
		Marks.stroke(rope, PackedVector3Array([anchor, mid, end_pt]), 0.15, Color("191512"), lift)


## Scratches on the stone behind a net he hauls, each lying where it was dragged a while.
func _drag_marks(net: Dictionary, pos: Vector3) -> void:
	var from: Vector3 = net["drag_from"] as Vector3
	var step: Vector3 = flat(pos - from)
	if step.length() < 1.1:
		return
	net["drag_from"] = pos
	var dir: Vector3 = step.normalized()
	var mark := Marks.token(self, "drag", 1.0)
	mark.global_transform = Transform3D(Basis(dir, Vector3.UP, dir.cross(Vector3.UP)), flat(from.lerp(pos, 0.5)))
	var wear := mark.create_tween()
	wear.tween_interval(3.2)
	wear.tween_callback(mark.queue_free)


# ------------------------------------------------------------------ Ward hooks
func ward_begin(phase_num: int) -> void:
	_clear_pending_casts()
	free_all_nets(false, true)
	_ward_phase_active = phase_num
	_ward_next_cast_in = 0.0
	var lead_pos: Vector3 = raid.game._rat.position if raid != null and raid.game != null else global_position
	var initial_count: int = 2 if phase_num >= 2 else 1
	for i in initial_count:
		var ang: float = float(i) * PI + float(phase_num) * 0.8
		var spot := Vector3(lead_pos.x + cos(ang) * 3.8, 0.0, lead_pos.z + sin(ang) * 3.8)
		begin_cast_net(spot, true)
	_ward_next_cast_in = 1.6


func _active_ward_nets() -> int:
	var n := 0
	for net: Dictionary in active_nets:
		if bool(net["ward"]):
			n += 1
	for c: Dictionary in pending_casts:
		if bool(c["ward"]):
			n += 1
	return n


func ward_tick(delta: float) -> bool:
	var goal: int = ward_goal(_ward_phase_active)
	if raid != null and raid.steps >= goal:
		return true
	var remaining_needed: int = goal - (raid.steps if raid != null else 0)
	var cap_live: int = mini(remaining_needed, 2 if _ward_phase_active >= 2 else 1)
	if _active_ward_nets() < cap_live:
		_ward_next_cast_in -= delta
		if _ward_next_cast_in <= 0.0:
			var lead := lead_rat()
			var lp: Vector3 = lead.global_position if lead != null else global_position
			begin_cast_net(_pick_net_patch(lp), true)
			_ward_next_cast_in = 1.4
	return raid != null and raid.steps >= goal


func ward_bait() -> Vector3:
	var lead_pos: Vector3 = raid.game._rat.position if raid != null and raid.game != null else global_position
	var best: Vector3 = global_position
	var best_d2 := INF
	for net: Dictionary in active_nets:
		if not bool(net["ward"]):
			continue
		var target: Node3D = net.get("target") as Node3D
		if target != null and is_instance_valid(target):
			var d2: float = target.global_position.distance_squared_to(lead_pos)
			if d2 < best_d2:
				best_d2 = d2
				best = target.global_position
	return best


func ward_pursue(_next: Vector3, _shift: Vector3) -> void:
	_clear_pending_casts()
	free_all_nets(false, true)
	_ward_next_cast_in = 0.25


func ward_end(_exiting: bool) -> void:
	_ward_phase_active = 0
	_clear_pending_casts()
	free_all_nets(false, true)
	if _exiting:
		free_all_nets(false, false)


func _on_beaten() -> void:
	_drop_trawl()
	_clear_pending_casts()
	free_all_nets(false, false)
	super()


func _exit_tree() -> void:
	_clear_pending_casts()
	free_all_nets(false, false)
	super()
