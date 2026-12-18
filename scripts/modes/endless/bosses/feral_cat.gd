extends CharacterBody3D
## A feral cat poured from the Mother of Cats' skirts.
## Attached onto scenes/game/cat.tscn and rendered with the existing 23 woodcut
## cat poses cached in PreyFigures (cat_meshes.gd). Hunts Followers at the
## Colony's outer edge, marks its pounce in enemy ink before springing, carries
## a caught Follower back to the Mother of Cats (permanently lost on delivery),
## and can be killed by the swarm (dropping a carried rat if killed in transit).

const PreyFigures := preload("res://scripts/modes/endless/prey_figures.gd")
const Light := preload("res://scripts/modes/endless/church/light.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")

const SPRINT_SPEED := 7.8
const WARD2_SPRINT_SPEED := 8.7
const CARRY_SPEED := 5.4
const HUNT_RANGE := 20.0
const POUNCE_RANGE := 3.5
const POUNCE_COIL_TIME := 0.48
const POUNCE_SPRING_TIME := 0.22
const POUNCE_RADIUS := 1.20
const CATCH_RADIUS := POUNCE_RADIUS
const DELIVER_REACH := 2.10
const PAUSE_TIME := 0.70
# Two unmodified opening Swipes (20 Infection each), even in the Countryside.
const CAT_BASE_GAIN := 2.5
var flank := Vector3.ZERO
## The drawn size of the pack cat (cat_meshes.gd, shared with the town's cats): 1.1 m nose to
## rump (18 December; it was 0.96, 1.34 m), many small hunters at the Mother's skirts. Drawing
## only: its reach, speed and pounce stay as they are. `HELD` keeps the rat in its jaws and the
## dead cat on the street, both placed for the old size.
const CAT_SCALE := 0.79
const HELD := CAT_SCALE / 0.96
const DEAD_LINGER := 2.4

enum Mode { HUNT, COIL, SPRING, CARRY, PAUSE, DEAD }

var master: Node3D
var colony: Colony
var is_ward := false
var ward_phase := 0
var mode: int = Mode.HUNT
var infection: InfectionComponent
var carrying_rat := false
var carried_rat: Dictionary = {}
var target_rat_id := -1

var _pounce_spot := Vector3.ZERO
var _spring_from := Vector3.ZERO
var _state_t := 0.0
var _pause_left := 0.0
var _hurt_left := 0.0
var _dead_time := 0.0
var _gait := 0.0
var _yaw := 0.0
var _order := 0
var _tick := -1
var _white := false
var _pounce_zone: DangerZone
var _ward_ring: Light.Patch
var _visual: Node3D
var _block: MeshInstance3D
var _carried_mesh: MeshInstance3D


func _ready() -> void:
	_order = get_instance_id() & 255
	infection = InfectionComponent.new()
	infection.name = "Infection"
	infection.gain_multiplier = CAT_BASE_GAIN
	infection.gain_cap = 0.0
	add_child(infection)
	infection.died.connect(_on_died)
	infection.bitten.connect(_on_bitten)
	add_to_group("cats")
	add_to_group("exterminator_pets")
	add_to_group("townsfolk")
	if is_ward:
		add_to_group("raid_quarry")
	_build_visual()
	if is_ward:
		var lm := _light_mgr()
		if lm != null:
			_ward_ring = lm.open(Light.RING, global_position, Vector3.RIGHT, Vector2(1.05, 0.16), 3)
			_ward_ring.gaps(0, [])
			_ward_ring.warn(1.0)


func _build_visual() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual)
	var meshes: Dictionary = PreyFigures._cache.get("meshes", {}) as Dictionary
	if not meshes.has("cat0"):
		return
	_block = MeshInstance3D.new()
	_block.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_block.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_block.mesh = meshes["cat0"] as Mesh
	_block.basis = Basis(Vector3.RIGHT, -0.38).scaled(Vector3.ONE * CAT_SCALE)
	_visual.add_child(_block)
	if meshes.has("rat0"):
		_carried_mesh = MeshInstance3D.new()
		_carried_mesh.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		_carried_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_carried_mesh.mesh = meshes["rat0"] as Mesh
		_carried_mesh.transform = Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * 0.62 * HELD), Vector3(0.0, 0.50, 0.72) * HELD)
		_carried_mesh.visible = false
		_visual.add_child(_carried_mesh)


## Start facing out of the skirts. The ordinary hunt owns the next step.
func leave_hem(yaw: float) -> void:
	_yaw = yaw
	flank = Vector3(sin(yaw), 0.0, cos(yaw))
	rotation.y = yaw
	if _block:
		var meshes: Dictionary = PreyFigures._cache["meshes"]
		_block.mesh = meshes["cat%d" % PreyFigures.CAT_LEAP]
		_tick = 0


func _light_mgr() -> Light:
	if master != null and is_instance_valid(master) and master.has_method("_light_mgr"):
		return master.call("_light_mgr") as Light
	return null


func is_dead() -> bool:
	return mode == Mode.DEAD or (infection != null and infection.is_dead())


func _physics_process(delta: float) -> void:
	if mode == Mode.DEAD:
		_dead_time += delta
		if _dead_time >= DEAD_LINGER:
			queue_free()
		return
	if Hourglass.held():
		velocity = Vector3.ZERO
		return
	if master == null or not is_instance_valid(master) or bool(master.get("is_beaten")):
		force_die(false)
		return
	_hurt_left = maxf(0.0, _hurt_left - delta)
	_gait += delta
	match mode:
		Mode.HUNT:
			_step_hunt(delta)
		Mode.COIL:
			_step_coil(delta)
		Mode.SPRING:
			_step_spring(delta)
		Mode.CARRY:
			_step_carry(delta)
		Mode.PAUSE:
			_pause_left -= delta
			velocity = Vector3.ZERO
			if _pause_left <= 0.0:
				mode = Mode.HUNT
	if _ward_ring != null:
		_ward_ring.put(global_position)
	_animate()


func _step_hunt(delta: float) -> void:
	var sim: ColonySim = colony.sim if colony != null else null
	var target_pos := Vector3.INF
	if sim != null and sim.rat_count() > 0:
		if target_rat_id < 0 or not sim.has_rat(target_rat_id) or sim.rat_state(target_rat_id) >= ColonySim.STATE_FUNNEL_IN:
			target_rat_id = _pick_edge_follower()
		if target_rat_id >= 0 and sim.has_rat(target_rat_id):
			target_pos = sim.rat_position(target_rat_id)
	else:
		target_rat_id = -1
		var lead := _lead_rat()
		if lead != null:
			target_pos = lead.global_position
	if not target_pos.is_finite():
		var orbit: Vector3 = master.global_position + Vector3(cos(_gait + float(_order)), 0.0, sin(_gait + float(_order))) * 3.5
		_move_toward(orbit, SPRINT_SPEED * 0.55, delta)
		return
	var off := Vector3(target_pos.x - global_position.x, 0.0, target_pos.z - global_position.z)
	var dist: float = off.length()
	if dist <= POUNCE_RANGE:
		begin_pounce(target_pos)
		return
	var spd: float = WARD2_SPRINT_SPEED if (is_ward and ward_phase >= 2) else SPRINT_SPEED
	# Approach on different bearings before closing for the pounce.
	var lead := _lead_rat()
	if lead and dist > POUNCE_RANGE + 1.0:
		var edge := target_pos.distance_to(lead.global_position)
		target_pos += flank * minf(2.4, dist - POUNCE_RANGE) * clampf(1.0 - edge / HUNT_RANGE, 0.0, 1.0)
	_move_toward(target_pos, spd, delta)


## Marks the pounce landing circle in enemy ink and enters the cat's COIL tell.
func begin_pounce(spot: Vector3) -> void:
	_clear_pounce_mark()
	var flat_spot := Vector3(spot.x, 0.0, spot.z)
	if colony != null and colony.nav != null:
		var r: Vector2 = colony.nav.resolve_xy(Vector2(flat_spot.x, flat_spot.z))
		flat_spot = Vector3(r.x, 0.0, r.y)
	_pounce_spot = flat_spot
	_spring_from = Vector3(global_position.x, 0.0, global_position.z)
	_state_t = 0.0
	mode = Mode.COIL
	velocity = Vector3.ZERO
	var aim := Vector3(_pounce_spot.x - global_position.x, 0.0, _pounce_spot.z - global_position.z)
	if aim.length_squared() > 0.001:
		_yaw = atan2(aim.x, aim.z)
		rotation.y = _yaw
	var world: Node = master.get_parent() if master != null and master.get_parent() != null else get_parent()
	_pounce_zone = DangerZone.new()
	_pounce_zone.name = "FeralCatPounceMark"
	_pounce_zone.set_meta(&"priority_telegraph", true)
	world.add_child(_pounce_zone)
	_pounce_zone.global_position = _pounce_spot
	_pounce_zone.set_circle(_pounce_spot, POUNCE_RADIUS, POUNCE_COIL_TIME + POUNCE_SPRING_TIME)
	_pounce_zone.activate()
	_pounce_zone.set_meta(&"enemy_rim", true)
	if master != null and is_instance_valid(master):
		master.set("pounces_marked", int(master.get("pounces_marked")) + 1)


func _step_coil(delta: float) -> void:
	_state_t += delta
	velocity = Vector3.ZERO
	var total_t: float = POUNCE_COIL_TIME + POUNCE_SPRING_TIME
	if _pounce_zone != null and is_instance_valid(_pounce_zone):
		_pounce_zone.danger_time_left = maxf(0.01, total_t - _state_t)
	if _state_t >= POUNCE_COIL_TIME:
		_spring_from = Vector3(global_position.x, 0.0, global_position.z)
		_state_t = 0.0
		mode = Mode.SPRING


func _step_spring(delta: float) -> void:
	_state_t += delta
	var u: float = clampf(_state_t / POUNCE_SPRING_TIME, 0.0, 1.0)
	var p: Vector3 = _spring_from.lerp(_pounce_spot, u)
	p.y = sin(u * PI) * 0.65
	global_position = p
	if _pounce_zone != null and is_instance_valid(_pounce_zone):
		_pounce_zone.danger_time_left = maxf(0.01, POUNCE_SPRING_TIME - _state_t)
	if _state_t >= POUNCE_SPRING_TIME:
		global_position = Vector3(_pounce_spot.x, 0.0, _pounce_spot.z)
		_land_pounce()


func _land_pounce() -> void:
	master.smash(_pounce_zone)
	_clear_pounce_mark()
	var sim: ColonySim = colony.sim if colony != null else null
	var lead := _lead_rat()
	# With followers present the cat still takes its prey, but a Lead Rat
	# under the landing gets knocked aside too. Only a solo pounce wounds.
	if lead and sim and sim.rat_count() > 0 and lead.can_take_hit() and DangerZone.circle_contains(_pounce_spot, POUNCE_RADIUS, lead.global_position):
		lead.knockback(_spring_from, 2.5)
	var caught_id := -1
	if sim != null and sim.rat_count() > 0:
		var catch_r2: float = CATCH_RADIUS * CATCH_RADIUS
		if target_rat_id >= 0 and sim.has_rat(target_rat_id) and sim.rat_state(target_rat_id) < ColonySim.STATE_FUNNEL_IN:
			var tp: Vector3 = sim.rat_position(target_rat_id)
			var dx: float = tp.x - _pounce_spot.x
			var dz: float = tp.z - _pounce_spot.z
			if dx * dx + dz * dz <= catch_r2:
				caught_id = target_rat_id
		if caught_id < 0:
			var best_d2: float = catch_r2
			for rid: int in sim.rat_ids():
				if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
					continue
				var rp: Vector3 = sim.rat_position(rid)
				var dx: float = rp.x - _pounce_spot.x
				var dz: float = rp.z - _pounce_spot.z
				var d2: float = dx * dx + dz * dz
				if d2 <= best_d2:
					best_d2 = d2
					caught_id = rid
	if caught_id >= 0 and sim != null:
		var is_pup: bool = sim.rat_is_pup(caught_id)
		carried_rat = {
			"is_pup": is_pup,
			"breed": sim.rat_breed(caught_id),
			"hp": sim.rat_hp(caught_id),
			"maturity": sim.rat_maturity(caught_id) if is_pup else 0.0,
		}
		carrying_rat = true
		sim.set_rat_position(caught_id, Colony.FAR_OFF)
		sim.kill_rat(caught_id)
		colony.settle()
		target_rat_id = -1
		if _carried_mesh != null and is_instance_valid(_carried_mesh):
			_carried_mesh.visible = true
		if DisplayServer.get_name() != "headless":
			Vfx.play(get_tree(), &"cat_pounce", _pounce_spot)
		if master != null and is_instance_valid(master):
			master.set("rats_caught", int(master.get("rats_caught")) + 1)
		mode = Mode.CARRY
		return
	# Solo Lead Rat fallback if no Followers exist.
	if (sim == null or sim.rat_count() == 0) and lead != null:
		var lp: Vector3 = lead.global_position
		var dx: float = lp.x - _pounce_spot.x
		var dz: float = lp.z - _pounce_spot.z
		if dx * dx + dz * dz <= POUNCE_RADIUS * POUNCE_RADIUS:
			lead.call("hit", 1.0, _spring_from, "feral_cat")
	mode = Mode.PAUSE
	_pause_left = PAUSE_TIME


func _step_carry(delta: float) -> void:
	if not carrying_rat:
		mode = Mode.HUNT
		return
	var home: Vector3 = Vector3(master.global_position.x, 0.0, master.global_position.z)
	var off := Vector3(home.x - global_position.x, 0.0, home.z - global_position.z)
	if off.length() <= DELIVER_REACH:
		carrying_rat = false
		carried_rat.clear()
		if _carried_mesh != null and is_instance_valid(_carried_mesh):
			_carried_mesh.visible = false
		if master != null and is_instance_valid(master) and master.has_method("on_cat_delivered_rat"):
			master.call("on_cat_delivered_rat", self)
		mode = Mode.PAUSE
		_pause_left = PAUSE_TIME
		velocity = Vector3.ZERO
		return
	_move_toward(home, CARRY_SPEED, delta)


## Picks an outermost edge Follower (furthest from Lead Rat while reachable).
func _pick_edge_follower() -> int:
	if colony == null or colony.sim == null or colony.sim.rat_count() <= 0:
		return -1
	var sim: ColonySim = colony.sim
	var lead := _lead_rat()
	var lead_pos: Vector3 = lead.global_position if lead != null else global_position
	var range2: float = HUNT_RANGE * HUNT_RANGE
	var best_id := -1
	var best_score := -INF
	for rid: int in sim.rat_ids():
		if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
			continue
		var rp: Vector3 = sim.rat_position(rid)
		var cdx: float = rp.x - global_position.x
		var cdz: float = rp.z - global_position.z
		var cd2: float = cdx * cdx + cdz * cdz
		if cd2 > range2:
			continue
		var d_lead: float = Vector2(rp.x - lead_pos.x, rp.z - lead_pos.z).length()
		var d_cat: float = sqrt(cd2)
		var score: float = (rp - lead_pos).dot(flank) + 0.35 * d_lead - 0.3 * d_cat
		if score > best_score:
			best_score = score
			best_id = rid
	return best_id


func _lead_rat() -> Node3D:
	var r := get_tree().get_first_node_in_group("lead_rat") as Node3D
	if r == null or not is_instance_valid(r) or bool(r.get("is_dead")) or bool(r.get("is_hidden")):
		return null
	return r


func _move_toward(dest: Vector3, speed: float, delta: float) -> void:
	var off := Vector3(dest.x - global_position.x, 0.0, dest.z - global_position.z)
	var d: float = off.length()
	if d < 0.05:
		velocity = Vector3.ZERO
		return
	var dir: Vector3 = off / d
	velocity = dir * speed
	var next_p: Vector3 = global_position + velocity * delta
	if colony != null and colony.nav != null:
		var flat: Vector2 = colony.nav.resolve_xy(Vector2(next_p.x, next_p.z))
		global_position = Vector3(flat.x, 0.0, flat.y)
	else:
		move_and_slide()
		global_position.y = 0.0
	_yaw = lerp_angle(_yaw, atan2(dir.x, dir.z), minf(1.0, delta * 12.0))
	rotation.y = _yaw


func _on_bitten(_chunk: float) -> void:
	if mode == Mode.DEAD:
		return
	_hurt_left = 0.25


func _on_died() -> void:
	force_die(true)


func force_die(notify_master: bool) -> void:
	if mode == Mode.DEAD:
		return
	mode = Mode.DEAD
	_dead_time = 0.0
	velocity = Vector3.ZERO
	_clear_pounce_mark()
	if _ward_ring != null:
		_ward_ring.close()
		_ward_ring = null
	if is_in_group("townsfolk"):
		remove_from_group("townsfolk")
	if is_in_group("raid_quarry"):
		remove_from_group("raid_quarry")
	if is_in_group("cats"):
		remove_from_group("cats")
	if is_in_group("exterminator_pets"):
		remove_from_group("exterminator_pets")
	# Rescue a carried rat if the swarm killed the cat before delivery.
	if carrying_rat and notify_master and colony != null and colony.sim != null:
		var is_pup: bool = bool(carried_rat.get("is_pup", false))
		var breed: int = int(carried_rat.get("breed", 0))
		var drop: Vector3 = Vector3(global_position.x, 0.0, global_position.z)
		if colony.nav != null:
			var flat: Vector2 = colony.nav.resolve_xy(Vector2(drop.x, drop.z))
			drop = Vector3(flat.x, 0.0, flat.y)
		var rid: int = colony.return_follower(is_pup, drop, breed)
		if rid >= 0:
			colony.sim.set_rat_hp(rid, maxf(1.0, float(carried_rat.get("hp", 1.0))))
			if is_pup:
				colony.sim.set_rat_maturity(rid, float(carried_rat.get("maturity", 0.0)))
			colony._emit_counts_changed()
		if master != null and is_instance_valid(master):
			master.set("rats_rescued", int(master.get("rats_rescued")) + 1)
	carrying_rat = false
	carried_rat.clear()
	if _carried_mesh != null and is_instance_valid(_carried_mesh):
		_carried_mesh.visible = false
	if _block != null and is_instance_valid(_block):
		var meshes: Dictionary = PreyFigures._cache.get("meshes", {}) as Dictionary
		if meshes.has("cat22"):
			_block.mesh = meshes["cat22"] as Mesh
		_block.transform = Transform3D(Basis(Vector3.BACK, PI * 0.5).scaled(Vector3.ONE * CAT_SCALE), Vector3(0.0, 0.16 * HELD, 0.0))
	if notify_master and master != null and is_instance_valid(master) and master.has_method("on_cat_killed"):
		master.call("on_cat_killed", self)


func _clear_pounce_mark() -> void:
	if _pounce_zone != null and is_instance_valid(_pounce_zone):
		_pounce_zone.retire()
	_pounce_zone = null


func _animate() -> void:
	if _block == null or not is_instance_valid(_block):
		return
	var white: bool = infection != null and infection.flashing(Run.now_ms())
	if white != _white:
		_white = white
		_block.set_instance_shader_parameter(&"flash", 1.0 if white else 0.0)
	var tick: int = floori(_gait * 12.0)
	if tick == _tick:
		return
	_tick = tick
	var pose: int = PreyFigures.CAT_SIT
	if _hurt_left > 0.0:
		pose = PreyFigures.CAT_ARCH
	else:
		match mode:
			Mode.COIL:
				var d: int = int(_state_t * 12.0)
				if d <= 0:
					pose = PreyFigures.CAT_SINK
				elif d >= 5:
					pose = PreyFigures.CAT_COIL
				else:
					pose = PreyFigures.CAT_WIGGLE + ((d + 1) % 2)
			Mode.SPRING:
				pose = PreyFigures.CAT_LEAP if _state_t < POUNCE_SPRING_TIME * 0.5 else PreyFigures.CAT_REACH
			Mode.CARRY, Mode.HUNT:
				pose = PreyFigures.CAT_RUN + ((tick + _order) % 4)
			Mode.PAUSE:
				pose = PreyFigures.CAT_PIN if _pause_left > PAUSE_TIME * 0.5 else PreyFigures.CAT_SIT
	var meshes: Dictionary = PreyFigures._cache.get("meshes", {}) as Dictionary
	var key := "cat%d" % pose
	if meshes.has(key):
		_block.mesh = meshes[key] as Mesh


func _exit_tree() -> void:
	_clear_pounce_mark()
	if _ward_ring != null:
		_ward_ring.close()
		_ward_ring = null
