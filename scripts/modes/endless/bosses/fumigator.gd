extends "res://scripts/modes/endless/bosses/pits_hunt.gd"
## The Fumigator (Plague Pits Exterminator).
## Sets down smoking pots of sulphur and herbs. Smoke drifts downwind along a
## single wind direction that turns between Wards. Rats inside smoke lose health;
## rats that leave recover. Harder Wards set more pots at once and grow the cloud.
## Drawn as himself (fumigator_meshes.gd, announce/fumigator.gd, after the redesign in
## docs/reference/woodcut/fumigator_*.webp); the pots he sets are his own pot (token_meshes.gd "pot"),
## and his smoke drifting down the lanes is green ("gas"), as all he lets out.

const Light := preload("res://scripts/modes/endless/church/light.gd")
const Cast := preload("res://scripts/modes/endless/bosses/ward_cast.gd")
const Wind := preload("res://scripts/modes/endless/bosses/wind.gd")
const Drawings := preload("res://scripts/modes/endless/bosses/fumigator_meshes.gd")
const Throws := preload("res://scripts/modes/endless/bosses/throw_meshes.gd")
var _next_censer := 0.0

# Two pots between fumigations. He plants his feet and lets the pressure
# out where he stood, leaving the edge and the way back in predictable.
const CLOUD_RADIUS := 5.8
const CLOUD_WARN := 1.65
const CLOUD_LIFE := 4.2
const CLOUD_PULSE := 0.65
const SULPHUR := preload("res://shaders/ink/sulphur.gdshader")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
var _cloud: DangerZone
var _vapour: MeshInstance3D
var _pulse := 0.0

const POT_MARK_TIME := 1.15
const POT_MARK_RADIUS := 1.55
const POT_LIFE := 8.0
const MAX_NORMAL_POTS := 4
const WIND_SPEED := 0.36
const PUSH_TIME := 1.5
const PUSH_RANGE := 8.0
const GUST_HALF := deg_to_rad(25.0)
var _bellows_due := false
## The bellows' gust over its lane while it blows (throw_meshes.gd gust).
var _gust: Marks.Token
const SMOKE_DRIFT_SPEED := 4.8
const SMOKE_BASE_LEN := 6.5
const SMOKE_BASE_RAD := 2.2
const SMOKE_WARD1_LEN := 8.5
const SMOKE_WARD1_RAD := 2.15
const SMOKE_WARD2_LEN := 10.5
const SMOKE_WARD2_RAD := 2.60
const SMOKE_TICK := 0.25
## Colony wounds are whole (colony.gd single_wounds): a rat takes one wound for each
## SMOKE_WOUND_EVERY seconds it stays in the smoke, so a swarm moving through gets out.
const SMOKE_WOUND_EVERY := 1.0
const SMOKE_RECOVER_RATE := 1.50
const LEAD_SMOKE_GRACE := 0.85
const LEAD_SMOKE_TICK := 0.95
const WARD_MARK_TIME := 0.95

var wind_dir := Vector3(1.0, 0.0, 0.0)
var wind_turns := 0
var pots: Array[Dictionary] = []
var pending_marks: Array[Dictionary] = []
var pots_placed := 0
var smoke_damage_ticks := 0
var smoke_recoveries := 0
var ward_pots_smashed := 0

var _smoke_hurt: Dictionary = {}
var _smoke_dwell: Dictionary = {}  # rat id -> seconds in the smoke since its last wound
var _smoke_tick_left := 0.0
var _vfx_tick_left := 0.0
var _lead_smoke_dwell := 0.0
var _lead_smoke_cd := 0.0
var _ward_phase_active := 0
var _ward_pot_spots: Array[Vector3] = []
var _ward_mark_left := 0.0
var _ward_pots_live := false


func _ready() -> void:
	super()
	wind_dir = Wind.pick_dir(_rng)


func runs_during_ward() -> bool:
	return true


## Which drawings he is in (fumigator_meshes.gd): `prime` has its own (the valve turned,
## the tank swelling), and the recovery after the cloud (2.25 s) is the cloud's cost,
## not the pot's bow (1.5 s).
func pose_action() -> String:
	match action:
		"mark_pot":
			return "flask"
		"stokes", "fumigate":
			return "vapour"
		"recover":
			return "vapour_rest" if duration > 2.0 else "bow"
	return action


func ward_goal(phase_num: int) -> int:
	return 4 if phase_num >= 2 else 3


## Turns the wind to a noticeably different heading (used between Wards).
func turn_wind(angle_delta := 0.0) -> void:
	wind_dir = Wind.turn_dir(wind_dir, _rng, angle_delta)
	wind_turns += 1
	for p: Dictionary in pots:
		if not p.ward:
			continue
		var lane: Light.Patch = p.get("lane") as Light.Patch
		if lane != null:
			lane.put(p["pos"] as Vector3, wind_dir, Vector2(float(p["length"]), float(p["radius"])))


func travel(delta: float, lead: Node3D) -> void:
	var dist: float = flat_dist(global_position, lead.global_position)
	if dist > 9.5:
		approach(lead.global_position, 4.4, delta)
	elif dist < 4.0:
		var away: Vector3 = flat(global_position - lead.global_position).normalized()
		if away.length_squared() < 0.01:
			away = Vector3.RIGHT
		approach(global_position + away * 3.0, walk_speed * 0.85, delta)
	else:
		var side: Vector3 = wind_dir.cross(Vector3.UP).normalized()
		var strafe: Vector3 = side * (1.0 if int(age * 0.45) % 2 == 0 else -1.0)
		approach(lead.global_position + strafe * 5.0, walk_speed, delta)


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"recover":
			if _bellows_due:
				_bellows_due = false
				_bellows(lead)
			else:
				enter("walk", 1.55)
		"entrance", "bellows_rest", "jet_rest", "censer_rest":
			enter("walk", 1.55)
		"walk":
			if flat_dist(global_position, target_at) > 15.0:
				enter("walk", 0.5)
				return
			var distance := flat_dist(global_position, lead.global_position)
			if not has_meta("journeyman") and distance <= 4.5 and age >= _next_censer:
				_censer(lead)
				return
			beat_count += 1
			if not has_meta("journeyman") and beat_count % 3 == 1 and distance >= 5.0 and distance <= 10.0:
				_jet(lead)
				return
			if beat_count % 3 == 2:
				aim(target_at)
				enter("prime", CLOUD_WARN)
				circle(global_position, CLOUD_RADIUS)
				return
			var count: int = 2 if beat_count % 3 == 0 else 1
			begin_pot_mark(target_at, count)
		"prime":
			smash(zone)
			var at := zone.danger_center
			enter("fumigate", CLOUD_LIFE)
			_release(at)
		"fumigate":
			_clear_cloud()
			enter("recover", 2.25, true)
		"mark_pot":
			_land_pending_marks(false)
			_bellows_due = not has_meta("journeyman") and not playground_turn.is_valid()
			enter("recover", 1.5, true)
		"bellows":
			for pot in pots:
				if not pot.ward and zone.danger_contains(pot.pos):
					pot.push = PUSH_TIME
					pot.dir = heading if pot.pos.is_equal_approx(focus) else pot.pos.direction_to(focus)
			land(lead, global_position, 0.22, heading)
			enter("bellows_rest", PUSH_TIME, true)
		"jet", "censer":
			var at := zone.danger_center
			strike_mark(lead, zone)
			if action == "jet":
				land(lead, at, 0.3, heading)
				for i in 19:
					Vfx.play(get_tree(), &"herb", at + heading * (i - 9) * 0.5, heading, 0.42)
				enter("jet_rest", 1.4, true)
			else:
				# Retiring a burnt patch leaves both edges of the actual warning.
				var ring := (zone as HarbourMark).patch
				ring.burn()
				# The pot comes down beside him. Put the grit on that spoke.
				var spoke := heading
				if figure:
					var foot: Vector3 = Drawings.POSES.censer_hit.chain[0]
					spoke = flat(figure.block.global_basis * foot).normalized()
				land(lead, ring.at + spoke * ring.size.x, 0.3, spoke)
				enter("censer_rest", 1.3, true)


func _bellows(lead: Node3D) -> void:
	enter("bellows", 1.65)
	aim(lead.global_position)
	arc(9.0, GUST_HALF)
	zone.arc_feet = 0.0


func _jet(lead: Node3D) -> void:
	aim(lead.global_position)
	enter("jet", 1.65)
	zone = HarbourMark.new().lane(self, 1.0, 9.0, 1.6)


func _censer(lead: Node3D) -> bool:
	aim(lead.global_position)
	enter("censer", 1.65)
	zone = HarbourMark.new().ring(self, 2.2, 4.6)
	if not zone:
		enter("walk", 0.5)
		return false
	_next_censer = age + 6.0
	return true


## Dev (playground.gd): `pot` and `pots` mark one or two pots where his turn would;
## `fumigate` primes the cloud round him. He has no Barrage to force.
func playground_move(move_name: String) -> bool:
	var lead := lead_rat()
	match move_name:
		"bellows":
			if has_meta("journeyman"):
				return false
			_bellows(lead)
			return true
		"jet":
			if has_meta("journeyman") or not playground_in_range(10.0, 5.0):
				return false
			_jet(lead)
			return true
		"censer":
			if has_meta("journeyman") or not playground_in_range(4.5):
				return false
			return _censer(lead)
		"pot", "pots":
			if not playground_in_range(15.0):
				return false
			begin_pot_mark(defence.target(lead.global_position), 2 if move_name == "pots" else 1)
			return action == "mark_pot"
		"fumigate":
			if not playground_in_range(15.0):
				return false
			aim(defence.target(lead.global_position))
			enter("prime", CLOUD_WARN)
			circle(global_position, CLOUD_RADIUS)
			return true
	return super(move_name)


func _release(at: Vector3) -> void:
	land(lead_rat(), at, 0.3, heading)
	_cloud = world_zone("Sulphur", at)
	_cloud.set_meta(&"priority_telegraph", true)
	_cloud.set_circle(at, CLOUD_RADIUS, -1.0)
	_pulse = 0.20
	if figure == null:
		return
	var ground := PlaneMesh.new()
	ground.size = Vector2.ONE * (2.0 * CLOUD_RADIUS)
	var gas := ShaderMaterial.new()
	gas.shader = SULPHUR
	gas.render_priority = Layers.MARK
	gas.set_shader_parameter("span", CLOUD_LIFE)
	_vapour = MeshInstance3D.new()
	_vapour.mesh = ground
	_vapour.material_override = gas
	_vapour.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cloud.add_child(_vapour)
	_vapour.position.y = 0.14
	Vfx.play(get_tree(), &"herb", at, Vector3.ZERO, 2.1)


func _clear_cloud() -> void:
	if is_instance_valid(_cloud):
		if is_instance_valid(_vapour):
			_vapour.hide()
		_cloud.retire()
	_cloud = null
	_vapour = null


# The fight can relocate to the next square if the Lead retreats far enough.
func raid_resume() -> void:
	_clear_cloud()
	_clear_pending_marks()
	super()


func raid_pose(warded: bool) -> void:
	_bellows_due = false
	_clear_cloud()
	super(warded)


## Set the pair in depth so the bellows can catch both, even across a crosswind.
func begin_pot_mark(lead_pos: Vector3, count := 1) -> void:
	_clear_pending_marks()
	aim(lead_pos)
	enter("mark_pot", POT_MARK_TIME)
	var distance := clampf(flat_dist(global_position, lead_pos) * 0.55, 3.2, 5.2)
	for i in count:
		var spot := _resolve_open(global_position + heading * (distance + 2.5 * i))
		_add_pending_mark(spot, 0.0, SMOKE_BASE_RAD, POT_MARK_TIME)


func _resolve_open(p: Vector3) -> Vector3:
	var flat_p := Vector3(p.x, 0.0, p.z)
	if colony != null and colony.nav != null:
		var r: Vector2 = colony.nav.resolve_xy(Vector2(flat_p.x, flat_p.z))
		return Vector3(r.x, 0.0, r.y)
	return flat_p


func _plume_max_len(ward_phase: int) -> float:
	if ward_phase >= 2:
		return SMOKE_WARD2_LEN
	if ward_phase == 1:
		return SMOKE_WARD1_LEN
	return SMOKE_BASE_LEN


func _plume_radius(ward_phase: int) -> float:
	if ward_phase >= 2:
		return SMOKE_WARD2_RAD
	if ward_phase == 1:
		return SMOKE_WARD1_RAD
	return SMOKE_BASE_RAD


func _light_mgr() -> Light:
	var parent_node := get_parent()
	if parent_node != null:
		var church: Variant = parent_node.get("church")
		if church != null and is_instance_valid(church):
			var lm: Variant = church.get("light")
			if lm is Light:
				return lm as Light
	return null


func _add_pending_mark(spot: Vector3, max_len: float, rad: float, mark_time: float) -> void:
	var lane: Light.Patch = null
	var lm := _light_mgr()
	if lm != null and max_len > 0.0:
		lane = lm.open(Light.LANE, spot, wind_dir, Vector2(max_len, rad), 3)
		lane.gaps(0, [])
		lane.warn(0.0)
	var dz := world_zone("SmokePotMark", spot)
	dz.set_meta(&"priority_telegraph", true)
	dz.set_circle(spot, POT_MARK_RADIUS if max_len > 0.0 else rad, mark_time)
	pending_marks.append({
		"pos": spot,
		"max_len": max_len,
		"radius": rad,
		"lane": lane,
		"zone": dz,
		"dur": mark_time,
		"t": 0.0,
	})


func _land_pending_marks(is_ward: bool) -> void:
	var landed: Array[Dictionary] = pending_marks.duplicate()
	_clear_pending_marks()
	for m: Dictionary in landed:
		Squares.crush(get_parent(), m.pos, POT_MARK_RADIUS if is_ward else m.radius)
		place_pot(m["pos"] as Vector3, float(m["max_len"]), float(m["radius"]), is_ward)


func _clear_pending_marks() -> void:
	for m: Dictionary in pending_marks:
		var lane: Light.Patch = m.get("lane") as Light.Patch
		if lane != null:
			lane.close()
		var dz: DangerZone = m.get("zone") as DangerZone
		if dz != null and is_instance_valid(dz):
			dz.retire()
	pending_marks.clear()


## Sets down a smoking sulphur-and-herb pot at `spot`.
func place_pot(spot: Vector3, max_len: float, rad: float, is_ward := false) -> Dictionary:
	while pots.size() >= MAX_NORMAL_POTS:
		_retire_pot(0)
	var lane: Light.Patch = null
	var ring: Light.Patch = null
	var lm := _light_mgr()
	var cloud: DangerZone
	if not is_ward:
		cloud = world_zone("Poison", spot)
		cloud.set_circle(spot, rad, -1.0)
		# The curls over the place are its mark, the enemy's ink round their outside its edge
		# (throw_meshes.gd cloud). No round of light under them: its ash outlived the cloud
		# as a black ring.
		cloud.set_meta(&"own_mark", true)
	elif lm != null:
		lane = lm.open(Light.LANE, spot, wind_dir, Vector2(1.4, rad), 3)
		lane.gaps(0, [])
		lane.warn(0.45)
		ring = lm.open(Light.RING, spot, Vector3.RIGHT, Vector2(1.35, 0.22), 3)
		ring.gaps(0, [])
		ring.warn(1.0)
	var token: Node3D = null
	var burst: Node3D = null
	var fume_nodes: Array[Node3D] = []
	if figure != null:
		if is_ward:
			token = Marks.token(self, "pot", 0.095)
			token.global_position = spot + Vector3.UP * 0.42
			var fume_count: int = 2 if Settings.effects_level == 0 else 4
			fume_nodes = Wind.spawn_wisps(self, spot, fume_count, 0.048, "gas")
		else:
			# The pot burst where it landed; its poison hangs over the place and goes where
			# the place goes (throw_meshes.gd cloud, burst_pot).
			token = Marks.thrown(self, "cloud0", rad / Throws.CLOUD)
			token.global_position = spot
			burst = Marks.token(self, "burst_pot", 1.0)
			burst.global_position = spot
	var target: Node3D = null
	if is_ward:
		target = Node3D.new()
		target.name = "SmokePotTarget"
		var hp := InfectionComponent.new()
		hp.name = "Infection"
		hp.gain_multiplier = 9.0
		hp.gain_cap = 32.0
		target.add_child(hp)
		add_child(target)
		target.top_level = true
		target.global_position = spot
		target.add_to_group("townsfolk")
		target.add_to_group("raid_quarry")
		hp.died.connect(_on_ward_pot_smashed.bind(target), CONNECT_ONE_SHOT)
	var pot := {
		"pos": spot,
		"age": 0.0,
		"life": INF if is_ward else POT_LIFE,
		"cloud": cloud, "push": 0.0, "dir": Vector3.ZERO,
		"ward": is_ward,
		"length": 1.4,
		"max_len": max_len,
		"radius": rad,
		"lane": lane,
		"ring": ring,
		"token": token,
		"burst": burst,
		"fumes": fume_nodes,
		"target": target,
	}
	pots.append(pot)
	pots_placed += 1
	if DisplayServer.get_name() != "headless":
		land(lead_rat(), spot, 0.19, wind_dir)
		Vfx.play(get_tree(), &"herb", spot, wind_dir, 1.4)
	return pot


func _on_ward_pot_smashed(target: Node3D) -> void:
	for i in range(pots.size() - 1, -1, -1):
		if pots[i].get("target") == target:
			_retire_pot(i)
			ward_pots_smashed += 1
			if raid != null and raid.active:
				raid.steps += 1
			break
	if DisplayServer.get_name() != "headless":
		Vfx.play(get_tree(), &"topple", target.global_position if is_instance_valid(target) else global_position, Vector3.ZERO, 1.2)
	if raid != null and raid.active and _ward_pots_live and _active_ward_pots() == 0:
		raid.finish_ward()


func _active_ward_pots() -> int:
	var n := 0
	for p: Dictionary in pots:
		if bool(p["ward"]):
			n += 1
	return n


func _retire_pot(idx: int) -> void:
	if idx < 0 or idx >= pots.size():
		return
	var p: Dictionary = pots[idx]
	pots.remove_at(idx)
	if is_instance_valid(p.cloud):
		p.cloud.retire()
	var lane: Light.Patch = p.get("lane") as Light.Patch
	if lane != null:
		lane.close()
	var ring: Light.Patch = p.get("ring") as Light.Patch
	if ring != null:
		ring.close()
	for art: String in ["token", "burst"]:
		var token: Node3D = p.get(art) as Node3D
		if token != null and is_instance_valid(token):
			token.queue_free()
	var fume_list: Variant = p.get("fumes")
	if fume_list is Array:
		Wind.free_wisps(fume_list as Array)
	var target: Node3D = p.get("target") as Node3D
	if target != null and is_instance_valid(target):
		if target.is_in_group("townsfolk"):
			target.remove_from_group("townsfolk")
		if target.is_in_group("raid_quarry"):
			target.remove_from_group("raid_quarry")
		target.queue_free()


func _clear_all_pots(ward_only := false) -> void:
	for i in range(pots.size() - 1, -1, -1):
		if not ward_only or bool(pots[i]["ward"]):
			_retire_pot(i)


## True if world XZ position `pt` lies in a plume or the marked cloud.
func is_in_smoke(pt: Vector3) -> bool:
	if _cloud and _cloud.danger_contains(pt):
		return true
	for p: Dictionary in pots:
		if _point_in_pot_smoke(pt, p):
			return true
	return false


func _point_in_pot_smoke(pt: Vector3, p: Dictionary) -> bool:
	if not p.ward:
		return p.cloud.danger_contains(pt)
	var origin: Vector3 = p["pos"] as Vector3
	var length: float = float(p["length"])
	var rad: float = float(p["radius"])
	var rel_x: float = pt.x - origin.x
	var rel_z: float = pt.z - origin.z
	var proj: float = rel_x * wind_dir.x + rel_z * wind_dir.z
	var clamped: float = clampf(proj, 0.0, length)
	var near_x: float = wind_dir.x * clamped
	var near_z: float = wind_dir.z * clamped
	var dx: float = rel_x - near_x
	var dz: float = rel_z - near_z
	return dx * dx + dz * dz <= rad * rad


func during(delta: float, lead: Node3D) -> void:
	if zone is HarbourMark:
		zone.warn(1.0 - maxf(remaining - delta, 0.0) / duration)
	if _cloud:
		if _vapour:
			(_vapour.material_override as ShaderMaterial).set_shader_parameter("age", CLOUD_LIFE - remaining)
		_pulse -= delta
		if _pulse <= 0.0:
			_pulse += CLOUD_PULSE
			if colony:
				colony.kill_followers_in_circle(_cloud.danger_center, CLOUD_RADIUS)
	_step_pending_marks(delta)
	_step_pots(delta, lead)
	_blow()


func fly() -> void:
	if pending_marks.is_empty():
		return
	var ward := _ward_phase_active > 0
	var span := WARD_MARK_TIME if ward else POT_MARK_TIME
	var left := _ward_mark_left if ward else remaining
	var release := 0.6 if ward else span * Drawings.THROW_AT
	if span - left + 0.000001 < release:
		return
	if flights.is_empty():
		released_at = figure.block.to_global(Drawings.POSES[figure.pose_key].right)
		for m in pending_marks:
			flights.append(Marks.thrown(self, "pot", 1.8 * figure.scale_by))
	var t := maxf(0.0, 1.0 - left / (span - release))
	for i in flights.size():
		var at: Vector3 = pending_marks[i].pos + Vector3.UP * 0.42
		flights[i].global_position = Marks.toss(released_at, at, t, released_at.y + 2.0)
		flights[i].rotation.z = -TAU * t


func _step_pending_marks(delta: float) -> void:
	for m: Dictionary in pending_marks:
		m["t"] = float(m["t"]) + delta
		var dur: float = maxf(0.05, float(m["dur"]))
		var frac: float = clampf(float(m["t"]) / dur, 0.0, 1.0)
		var lane: Light.Patch = m.get("lane") as Light.Patch
		if lane != null:
			lane.warn(frac)
		var dz: DangerZone = m.get("zone") as DangerZone
		if dz != null and is_instance_valid(dz):
			dz.danger_time_left = maxf(0.01, dur - float(m["t"]))


func _step_pots(delta: float, lead: Node3D) -> void:
	_vfx_tick_left -= delta
	var emit_vfx: bool = _vfx_tick_left <= 0.0
	if emit_vfx:
		_vfx_tick_left = 0.28 if Settings.effects_level > 0 else 0.50
	for i in range(pots.size() - 1, -1, -1):
		var p: Dictionary = pots[i]
		p["age"] = float(p["age"]) + delta
		var life: float = float(p["life"])
		if is_finite(life) and float(p["age"]) >= life - 0.00001:
			_retire_pot(i)
			continue
		if not p.ward:
			var push := minf(delta, p.push)
			p.push -= push
			p.pos += wind_dir * WIND_SPEED * (delta - push) + p.dir * (PUSH_RANGE * push / PUSH_TIME)
			p.cloud.global_position = p.pos
			p.cloud.danger_center = p.pos
			if p.lane:
				p.lane.put(p.pos)
			if p.token:
				_boil(p)
			continue
		var max_len: float = float(p["max_len"])
		var length: float = minf(max_len, float(p["length"]) + SMOKE_DRIFT_SPEED * delta)
		p["length"] = length
		var pos: Vector3 = p["pos"] as Vector3
		var rad: float = float(p["radius"])
		var lane: Light.Patch = p.get("lane") as Light.Patch
		if lane != null:
			lane.put(pos, wind_dir, Vector2(length, rad))
			lane.warn(0.55 if bool(p["ward"]) else 0.42)
		var fume_list: Variant = p.get("fumes")
		if fume_list is Array:
			Wind.step_wisps(fume_list as Array, pos, wind_dir, length, rad, float(p["age"]), 0.55)
		if emit_vfx:
			Wind.emit_drift_vfx(get_tree(), pos, wind_dir, length, rad * 0.75, _rng, &"herb")
	_step_smoke_health(delta, lead)


## A thrown pot's cloud over its place: down with a jolt on the drawing it lands, then
## boiling, three drawings at four a second.
func _boil(p: Dictionary) -> void:
	var cloud: Marks.Token = p.token
	cloud.global_position = p.pos
	var size: float = p.radius / Throws.CLOUD
	cloud.scale = Vector3(1.08, 0.86, 1.08) * size if p.age < 1.0 / 12.0 else Vector3.ONE * size
	var key := "cloud%d" % (int(p.age * 4.0) % 3)
	if cloud.get_meta(&"drawn", "cloud0") != key:
		cloud.set_meta(&"drawn", key)
		Marks.redraw(cloud, key)


## The gust off the bellows down its lane from his boots while it blows: three drawings at
## eight a second, the strokes running outward.
func _blow() -> void:
	if action != "bellows_rest" or figure == null:
		if _gust:
			_gust.hide()
		return
	if not _gust:
		_gust = Marks.token(self, "gust0", 1.0)
	_gust.show()
	_gust.global_transform = Transform3D(Basis.looking_at(-heading), flat(global_position))
	var key := "gust%d" % (int((duration - remaining) * 8.0) % 3)
	if _gust.get_meta(&"drawn", "gust0") != key:
		_gust.set_meta(&"drawn", key)
		Marks.redraw(_gust, key)


func _step_smoke_health(delta: float, lead: Node3D) -> void:
	# A gust carries a diameter past a stationary rat in 0.825 s.
	var blowing := action == "bellows_rest"
	var wound_every := 0.5 if blowing else SMOKE_WOUND_EVERY
	var grace := 0.45 if blowing else LEAD_SMOKE_GRACE
	_smoke_tick_left -= delta
	if _smoke_tick_left <= 0.0:
		_smoke_tick_left = SMOKE_TICK
		if colony != null and colony.sim != null:
			var sim: ColonySim = colony.sim
			var damaged_any := false
			var alive_ids: Dictionary = {}
			for rid: int in sim.rat_ids():
				alive_ids[rid] = true
				if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
					continue
				var rp: Vector3 = sim.rat_position(rid)
				if is_in_smoke(rp):
					if not _smoke_hurt.has(rid):
						_smoke_hurt[rid] = sim.rat_hp(rid)
					var dwell: float = float(_smoke_dwell.get(rid, 0.0)) + SMOKE_TICK
					if dwell >= wound_every:
						dwell -= wound_every
						sim.damage_rat(rid, 1.0)
						smoke_damage_ticks += 1
						damaged_any = true
					if sim.has_rat(rid):
						_smoke_dwell[rid] = dwell
					else:
						_smoke_hurt.erase(rid)
						_smoke_dwell.erase(rid)
				elif _smoke_hurt.has(rid):
					_smoke_dwell.erase(rid)
					var cap_hp: float = float(_smoke_hurt[rid])
					var cur_hp: float = sim.rat_hp(rid)
					var next_hp: float = minf(cap_hp, cur_hp + SMOKE_RECOVER_RATE * SMOKE_TICK)
					if next_hp > cur_hp + 0.0001:
						sim.set_rat_hp(rid, next_hp)
						smoke_recoveries += 1
					if next_hp >= cap_hp - 0.01:
						_smoke_hurt.erase(rid)
			for old_id_v: Variant in _smoke_hurt.keys():
				var old_id: int = int(old_id_v)
				if not alive_ids.has(old_id):
					_smoke_hurt.erase(old_id)
					_smoke_dwell.erase(old_id)
			if damaged_any:
				colony.settle()
	_lead_smoke_cd = maxf(0.0, _lead_smoke_cd - delta)
	if lead != null and is_instance_valid(lead) and not bool(lead.get("is_dead")) and not bool(lead.get("is_hidden")):
		if is_in_smoke(lead.global_position):
			_lead_smoke_dwell += delta
			if _lead_smoke_dwell >= grace and _lead_smoke_cd <= 0.0:
				_lead_smoke_cd = LEAD_SMOKE_TICK
				var source: Vector3 = global_position
				var best_d2 := INF
				for p: Dictionary in pots:
					var pp: Vector3 = p["pos"] as Vector3
					var d2: float = pp.distance_squared_to(lead.global_position)
					if d2 < best_d2:
						best_d2 = d2
						source = pp
				lead.hit(1.0, source, "smoke")
		else:
			_lead_smoke_dwell = maxf(0.0, _lead_smoke_dwell - delta * 2.0)


# ------------------------------------------------------------------ Ward hooks
func ward_begin(phase_num: int) -> void:
	_clear_cloud()
	_clear_pending_marks()
	_clear_all_pots(false)
	_ward_phase_active = phase_num
	_ward_pots_live = false
	turn_wind()
	var count: int = ward_goal(phase_num)
	var max_len: float = _plume_max_len(phase_num)
	var rad: float = _plume_radius(phase_num)
	var lead_pos: Vector3 = raid.game._rat.position if raid != null and raid.game != null else global_position
	_ward_pot_spots.clear()
	for i in count:
		var ang: float = float(i) * TAU / float(count) + float(phase_num) * 0.65
		var dist: float = 5.5 + 1.5 * float(i % 2)
		var spot: Vector3 = Cast.reachable(raid.game, lead_pos, ang, dist) if raid != null and raid.game != null else _resolve_open(lead_pos + Vector3(cos(ang), 0.0, sin(ang)) * dist)
		_ward_pot_spots.append(spot)
		_add_pending_mark(spot, max_len, rad, WARD_MARK_TIME)
	_ward_mark_left = WARD_MARK_TIME
	if figure:
		# Start his drawing with the marks, before the first Ward tick.
		figure.pose(global_position, heading, age, "ward", 0.0, 0.0)


func ward_tick(delta: float) -> bool:
	if not _ward_pots_live:
		_ward_mark_left -= delta
		if _ward_mark_left <= 0.0:
			_ward_pots_live = true
			clear_zone()
			_land_pending_marks(true)
		return false
	return _active_ward_pots() == 0


func ward_bait() -> Vector3:
	var lead_pos: Vector3 = raid.game._rat.position if raid != null and raid.game != null else global_position
	var best: Vector3 = global_position
	var best_d2 := INF
	for p: Dictionary in pots:
		if not bool(p["ward"]):
			continue
		var pp: Vector3 = p["pos"] as Vector3
		var d2: float = pp.distance_squared_to(lead_pos)
		if d2 < best_d2:
			best_d2 = d2
			best = pp
	return best


func ward_pursue(_next: Vector3, _shift: Vector3) -> void:
	if raid == null or raid.game == null or not raid.active:
		return
	var lead_pos: Vector3 = raid.game._rat.position
	var idx := 0
	for p: Dictionary in pots:
		if not bool(p["ward"]):
			continue
		var spot: Vector3 = Cast.reachable(raid.game, lead_pos, float(idx) * 2.1, 6.5)
		p["pos"] = spot
		var target: Node3D = p.get("target") as Node3D
		if target != null and is_instance_valid(target):
			target.global_position = spot
		var token: Node3D = p.get("token") as Node3D
		if token != null and is_instance_valid(token):
			token.global_position = spot + Vector3.UP * 0.42
		var ring: Light.Patch = p.get("ring") as Light.Patch
		if ring != null:
			ring.put(spot)
		idx += 1


func ward_end(_exiting: bool) -> void:
	_ward_pots_live = false
	_ward_phase_active = 0
	_clear_pending_marks()
	_clear_all_pots(true)


func _on_beaten() -> void:
	_clear_cloud()
	_clear_pending_marks()
	_clear_all_pots(false)
	_smoke_hurt.clear()
	super()


func _exit_tree() -> void:
	_clear_cloud()
	_clear_pending_marks()
	_clear_all_pots(false)
	_smoke_hurt.clear()
	super()
