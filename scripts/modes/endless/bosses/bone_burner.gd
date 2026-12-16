## The Charnel Abbot (id bone_burner, his old name)
extends "res://scripts/modes/endless/bosses/street_hunt.gd"

const BORROW := {
	"lantern": "club", "lantern_rest": "club_rest", "wall": "draw_bone",
	"wall_rest": "recover", "bones": "skull", "bones_rest": "skull_rest",
	"barrage": "hurl_bone", "rolling_skull": "skull", "burning_bone": "bone",
}
const Cast := preload("res://scripts/modes/endless/bosses/ward_cast.gd")
const WARD_VOLLEY_PERIOD := 2.6
const THROW := 1.5
const ROLL := 1.9
var walls: Array[Dictionary] = []
var _row: Lane
var _row_left := 0.0
var _row_start := Vector3.ZERO
var _bones: Array[Node3D] = []
var pyre_pos := Vector3.ZERO
var pyre_ready := false
var ward_pyres: Array[Dictionary] = []
var ward_pyres_broken := 0

var _pyre_block: Node3D
var _pyre_brand: Node3D
var _pyre_ring: Light.Patch
var _pyre_fx_left := 0.0
var _ward_phase_active := 0
var _ward_volley_left := 0.0


func runs_during_ward() -> bool:
	return true


## Which drawings he is in (bone_burner_meshes.gd): each of his Ward's volleys is thrown on
## the throw's own drawings (`ward_hurl`), 0.9 s of wind-up before the bones leave and
## 0.5 s past it, timed by the volley's clock.
const WARD_HURL_LEAD := 0.9
const WARD_HURL := 1.4


func pose_action() -> String:
	if action == "ward" and _ward_hurl_at() >= 0.0:
		return "ward_hurl"
	var pose := "barrage" if action == "roll" else action
	return BORROW.get(pose, pose)


func pose_phase() -> float:
	var at := _ward_hurl_at()
	if action == "ward" and at >= 0.0:
		return at / WARD_HURL
	return super()


## How far into a Ward volley's throw he is (below nought: in none).
func _ward_hurl_at() -> float:
	if ward_pyres.is_empty():
		return -1.0
	if _ward_volley_left <= WARD_HURL_LEAD:
		return WARD_HURL_LEAD - _ward_volley_left
	var after := WARD_VOLLEY_PERIOD * (0.85 if _ward_phase_active >= 2 else 1.0) - _ward_volley_left
	if after >= 0.0 and after < WARD_HURL - WARD_HURL_LEAD:
		return WARD_HURL_LEAD + after
	return -1.0


func ward_goal(phase_num: int) -> int:
	return 2 if phase_num >= 2 else 1


func _resolve_open(p: Vector3) -> Vector3:
	var flat_p := Vector3(p.x, 0.0, p.z)
	if colony != null and colony.nav != null:
		var r: Vector2 = colony.nav.resolve_xy(Vector2(flat_p.x, flat_p.z))
		return Vector3(r.x, 0.0, r.y)
	return flat_p


## Places or moves the Charnel Abbot's home pyre to `spot`.
func establish_pyre(spot: Vector3) -> void:
	pyre_pos = _resolve_open(spot)
	pyre_ready = true
	if _pyre_ring != null:
		_pyre_ring.put(pyre_pos, Vector3.RIGHT, Vector2(1.45, 0.22))
	else:
		var lm := _light_mgr()
		if lm != null:
			_pyre_ring = lm.open(Light.RING, pyre_pos, Vector3.RIGHT, Vector2(1.45, 0.22), 3)
			_pyre_ring.gaps(0, [])
			_pyre_ring.warn(0.55)
	if figure != null:
		if _pyre_block == null or not is_instance_valid(_pyre_block):
			_pyre_block = Marks.token(self, "block", 0.095)
		_pyre_block.global_position = pyre_pos + Vector3.UP * 0.28
		_pyre_block.show()
		if _pyre_brand == null or not is_instance_valid(_pyre_brand):
			_pyre_brand = Marks.token(self, "torch_brand", 1.05)
		_pyre_brand.global_position = pyre_pos + Vector3.UP * 0.55
		_pyre_brand.show()


func _clear_home_pyre() -> void:
	pyre_ready = false
	if _pyre_ring != null:
		_pyre_ring.close()
		_pyre_ring = null
	if _pyre_block != null and is_instance_valid(_pyre_block):
		_pyre_block.queue_free()
	_pyre_block = null
	if _pyre_brand != null and is_instance_valid(_pyre_brand):
		_pyre_brand.queue_free()
	_pyre_brand = null


func _step_pyre_vfx(delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_pyre_fx_left -= delta
	if _pyre_fx_left > 0.0:
		return
	_pyre_fx_left = 0.24 if Settings.effects_level > 0 else 0.45
	if pyre_ready:
		Vfx.play(get_tree(), &"enemy_flame", pyre_pos + Vector3.UP * 0.45, Vector3.UP, 0.95)
	for wp: Dictionary in ward_pyres:
		var pos: Vector3 = wp["pos"] as Vector3
		Vfx.play(get_tree(), &"enemy_flame", pos + Vector3.UP * 0.55, Vector3.UP, 1.25)


func playground_move(move: String) -> bool:
	if move not in ["lantern", "wall", "bones"]:
		return super(move)
	return _begin(move, lead_rat())


func _begin(move: String, lead: Node3D) -> bool:
	if flat_dist(global_position, defence.target(lead.global_position)) > (4.5 if move == "lantern" else 19.0):
		return false
	if not pyre_ready:
		establish_pyre(global_position)
	aim(lead.global_position)
	match move:
		"lantern":
			enter(move, 1.4)
			arc(4.5, deg_to_rad(70.0))
		"bones":
			enter(move, THROW)
			_throw_row(lead)
		"wall":
			if flat_dist(global_position, lead.global_position) > 19.0:
				return false
			var dir := _lead_heading(lead)
			var mid := flat(lead.global_position) + dir * 4.0
			var axis := dir.cross(Vector3.UP)
			if not _safe(mid, axis, lead):
				return false
			enter(move, 1.4)
			zone = strip(mid - axis * 4.0, mid + axis * 4.0, 0.4, duration)
	return true


func advance(lead: Node3D) -> void:
	match action:
		"entrance":
			establish_pyre(global_position)
			enter("walk", 0.85)
		"walk":
			var move: String = ["bones", "wall", "lantern"][beat_count % 3]
			if _begin(move, lead) or (move == "wall" and _begin("bones", lead)):
				beat_count += 1
			else:
				enter("walk", 0.45)
		"lantern":
			sweep(lead, zone)
			ignite(zone)
			zone = null
			enter("lantern_rest", 1.3, true)
		"wall":
			_raise_wall(lead)
			enter("wall_rest", 1.3, true)
		"bones":
			enter("bones_rest", 1.3, true)
		"barrage":
			passed = false
			land(lead, pyre_pos, 0.62, heading)
			Squares.crush(get_parent(), pyre_pos, 1.4)
			Vfx.play(get_tree(), &"enemy_flame", pyre_pos, Vector3.UP, 2.0)
			enter("roll", ROLL, false, true)
			if figure:
				for lane in landings:
					flights.append(Marks.thrown(self, BORROW.rolling_skull, 1.5))
		"roll":
			enter("bones_rest", 1.65, true)
		_:
			enter("walk", 1.25)


func _throw_row(lead: Node3D) -> void:
	_clear_row()
	var at := flat(defence.target(lead.global_position))
	var side := _lead_heading(lead).cross(Vector3.UP) * 3.5
	_row = strip(at - side, at + side, 0.85, THROW)
	_row_left = THROW
	_row_start = flat(global_position) + Vector3.UP * 3.2


func _clear_row() -> void:
	if _row:
		_row.retire()
		_row = null
	for bone in _bones:
		bone.queue_free()
	_bones.clear()


func clear_zone() -> void:
	_clear_row()
	super()


func _safe(at: Vector3, dir: Vector3, lead: Node3D) -> bool:
	if walls.size() >= 2 or not colony or not colony.nav:
		return false
	for wall in walls:
		if wall.area.danger_center.distance_squared_to(at) < 1.0 and absf(dir.dot(wall.area.arc_dir)) > 0.9:
			return false
	var extra: Array[Dictionary] = [_make_blocker(at, dir, 8.0, 0.4)]
	var p := lead.global_position
	var offset := flat(p - at)
	if absf(offset.dot(dir)) < 4.6 and absf(offset.cross(dir).y) < 1.0:
		return false
	return colony.nav.bounds.grow(-1.5).has_point(Vector2(at.x, at.z)) and not colony.nav.would_seal_pocket(Vector2(p.x, p.z), extra)


func _raise_wall(lead: Node3D) -> void:
	strike_lane(lead, zone)
	var mid := zone.danger_center
	land(lead, mid, 0.5, heading)
	# If the Lead ran onto the line, the blow lands but leaves no trap.
	if not _safe(mid, zone.arc_dir, lead):
		return
	var spec := _make_blocker(mid, zone.arc_dir, 8.0, 0.4)
	zone.danger_time_left = -1.0
	walls.append({"blocker": spec, "body": _barrier(spec), "area": zone, "left": 10.0})
	zone = null
	_sync_walls()


func _sync_walls() -> void:
	var active: Array[Dictionary] = []
	for wall in walls:
		active.append(wall.blocker)
	if is_instance_valid(colony):
		colony.set_dynamic_blockers(get_instance_id(), active)


func _crumble(i: int) -> void:
	var wall := walls[i]
	wall.area.retire()
	wall.body.collision_layer = 0
	wall.body.queue_free()
	walls.remove_at(i)
	_sync_walls()


func _physics_process(delta: float) -> void:
	if not held():
		for i in range(walls.size() - 1, -1, -1):
			walls[i].left -= delta
			if walls[i].left <= 0.00001:
				_crumble(i)
	super(delta)


func _start_barrage(lead: Node3D) -> bool:
	if not pyre_ready or flat_dist(pyre_pos, lead.global_position) > 15.0:
		establish_pyre(global_position)
	enter("barrage", 1.55)
	turns_to_barrage = 3
	var dir := flat(lead.global_position - pyre_pos).normalized()
	if dir.is_zero_approx():
		dir = heading
	for i in 8:
		landings.append(strip(pyre_pos, pyre_pos + dir.rotated(Vector3.UP, i * TAU / 8.0) * 19.0, 0.65, duration))
	return true


func during(delta: float, lead: Node3D) -> void:
	_step_pyre_vfx(delta)
	if _row:
		_row_left -= delta
		_row.danger_time_left = maxf(0.01, _row_left)
		if _row_left <= 0.00001:
			strike_lane(lead, _row)
			land(lead, _row.danger_center, 0.4, heading)
			ignite(_row)
			_row = null
			_clear_row()
	if action == "barrage":
		for lane in landings:
			lane.danger_time_left = maxf(0.01, remaining - delta)
	elif action == "roll":
		var a := 1.0 - remaining / duration
		var b := minf(1.0, a + delta / duration)
		for lane in landings:
			cross_lane(lead, lane, a, b)


func fly() -> void:
	if _row and _row_left <= 0.85:
		if _bones.is_empty():
			for i in 5:
				_bones.append(Marks.thrown(self, BORROW.burning_bone, 1.6))
		for i in 5:
			var end := _row.start.lerp(_row.finish, i * 0.25)
			_bones[i].global_position = Marks.toss(_row_start, end, 1.0 - _row_left / 0.85, 5.2)
	elif action == "roll":
		for i in flights.size():
			var lane := landings[i] as Lane
			flights[i].global_position = lane.start.lerp(lane.finish, 1.0 - remaining / duration) + Vector3.UP * 0.4
			flights[i].rotation.z = remaining * 9.0


func ward_begin(phase_num: int) -> void:
	_clear_ward_pyres()
	_ward_phase_active = phase_num
	_ward_volley_left = 1.1
	var count: int = ward_goal(phase_num)
	var lead_pos: Vector3 = raid.game._rat.position if raid != null and raid.game != null else global_position
	if not pyre_ready:
		establish_pyre(global_position)
	for i in count:
		var spot: Vector3
		if i == 0 and flat_dist(pyre_pos, lead_pos) < 14.0:
			spot = pyre_pos
		else:
			var ang: float = float(i) * PI + float(phase_num) * 0.85
			spot = Cast.reachable(raid.game, lead_pos, ang, 6.2) if raid != null and raid.game != null else _resolve_open(lead_pos + Vector3(cos(ang), 0.0, sin(ang)) * 6.2)
		_spawn_ward_pyre(spot)


func _spawn_ward_pyre(spot: Vector3) -> void:
	var target := Node3D.new()
	target.name = "BoneBurnerPyre"
	var hp := InfectionComponent.new()
	hp.name = "Infection"
	hp.gain_multiplier = 8.5
	hp.gain_cap = 30.0
	target.add_child(hp)
	add_child(target)
	target.top_level = true
	target.global_position = spot
	target.add_to_group("townsfolk")
	target.add_to_group("raid_quarry")
	hp.died.connect(_on_ward_pyre_broken.bind(target), CONNECT_ONE_SHOT)
	var ring_patch: Light.Patch = null
	var lm := _light_mgr()
	if lm != null:
		ring_patch = lm.open(Light.RING, spot, Vector3.RIGHT, Vector2(1.55, 0.24), 3)
		ring_patch.gaps(0, [])
		ring_patch.warn(1.0)
	var tok_block: Node3D = null
	var tok_brand: Node3D = null
	if figure != null:
		tok_block = Marks.token(self, "block", 0.11)
		tok_block.global_position = spot + Vector3.UP * 0.30
		tok_brand = Marks.token(self, "torch_brand", 1.15)
		tok_brand.global_position = spot + Vector3.UP * 0.65
	ward_pyres.append({
		"pos": spot,
		"target": target,
		"ring": ring_patch,
		"block": tok_block,
		"brand": tok_brand,
	})


func _on_ward_pyre_broken(target: Node3D) -> void:
	for i in range(ward_pyres.size() - 1, -1, -1):
		if ward_pyres[i].get("target") == target:
			var at: Vector3 = ward_pyres[i]["pos"] as Vector3
			_retire_ward_pyre(i)
			ward_pyres_broken += 1
			if raid != null and raid.active:
				raid.steps += 1
			if DisplayServer.get_name() != "headless":
				Vfx.play(get_tree(), &"topple", at, Vector3.ZERO, 1.5)
			break
	if raid != null and raid.active and ward_pyres.is_empty():
		raid.finish_ward()


func _retire_ward_pyre(idx: int) -> void:
	if idx < 0 or idx >= ward_pyres.size():
		return
	var wp: Dictionary = ward_pyres[idx]
	ward_pyres.remove_at(idx)
	var rp: Light.Patch = wp.get("ring") as Light.Patch
	if rp != null:
		rp.close()
	var b: Node3D = wp.get("block") as Node3D
	if b != null and is_instance_valid(b):
		b.queue_free()
	var l: Node3D = wp.get("brand") as Node3D
	if l != null and is_instance_valid(l):
		l.queue_free()
	var target: Node3D = wp.get("target") as Node3D
	if target != null and is_instance_valid(target):
		if target.is_in_group("townsfolk"):
			target.remove_from_group("townsfolk")
		if target.is_in_group("raid_quarry"):
			target.remove_from_group("raid_quarry")
		target.queue_free()


func _clear_ward_pyres() -> void:
	while not ward_pyres.is_empty():
		_retire_ward_pyre(ward_pyres.size() - 1)


func ward_tick(delta: float) -> bool:
	if ward_pyres.is_empty():
		return true
	_ward_volley_left -= delta
	if _ward_volley_left <= 0.0:
		_ward_volley_left = WARD_VOLLEY_PERIOD * (0.85 if _ward_phase_active >= 2 else 1.0)
		var lead := lead_rat()
		if lead != null:
			_throw_row(lead)
	return false


func ward_bait() -> Vector3:
	var lead_pos: Vector3 = raid.game._rat.position if raid != null and raid.game != null else global_position
	var best: Vector3 = global_position
	var best_d2 := INF
	for wp: Dictionary in ward_pyres:
		var pp: Vector3 = wp["pos"] as Vector3
		var d2: float = pp.distance_squared_to(lead_pos)
		if d2 < best_d2:
			best_d2 = d2
			best = pp
	return best


func ward_pursue(next: Vector3, _shift: Vector3) -> void:
	_clear_row()
	establish_pyre(next)
	if raid == null or raid.game == null or not raid.active:
		return
	var lead_pos: Vector3 = raid.game._rat.position
	for i in ward_pyres.size():
		var wp: Dictionary = ward_pyres[i]
		var spot: Vector3 = Cast.reachable(raid.game, lead_pos, float(i) * PI, 6.0)
		wp["pos"] = spot
		var target: Node3D = wp.get("target") as Node3D
		if target != null and is_instance_valid(target):
			target.global_position = spot
		var rp: Light.Patch = wp.get("ring") as Light.Patch
		if rp != null:
			rp.put(spot)
		var b: Node3D = wp.get("block") as Node3D
		if b != null and is_instance_valid(b):
			b.global_position = spot + Vector3.UP * 0.30
		var l: Node3D = wp.get("brand") as Node3D
		if l != null and is_instance_valid(l):
			l.global_position = spot + Vector3.UP * 0.65


func ward_end(_exiting: bool) -> void:
	_clear_row()
	_ward_phase_active = 0
	_clear_ward_pyres()


func _clear_ground() -> void:
	while not walls.is_empty():
		_crumble(walls.size() - 1)
	_clear_ward_pyres()
	_clear_home_pyre()


func _on_beaten() -> void:
	_clear_ground()
	super()


func _exit_tree() -> void:
	_clear_ground()
	super()
