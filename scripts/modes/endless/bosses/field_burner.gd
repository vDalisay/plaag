## The Burning Rider (id field_burner, his old name)
extends "res://scripts/modes/endless/bosses/street_hunt.gd"

const Cast := preload("res://scripts/modes/endless/bosses/ward_cast.gd")
const Drawings := preload("res://scripts/modes/endless/bosses/field_burner_meshes.gd")
const ROLL_FRAMES := ["bale_roll0", "bale_roll1", "bale_roll2", "bale_roll3"]
const RADIUS := 7.0
const GAP := 1.5 / RADIUS
const HALF := 0.8
const LAP := 4.0
var ward_stacks: Array[Dictionary] = []
var ward_stacks_broken := 0
var _ward_center := Vector3.ZERO
var _start := Vector3.ZERO
var _mount := Vector3.ZERO
var _trail: Fire
var _roll_frame := -1


class Ring extends HarbourMark:
	var opening := 0.0
	var gap := GAP
	var ridden := 1.0
	var closing := -1.0
	var escaped := false
	var _printed := -1

	# Use the existing ring cut for the unlit part too. Refresh at the
	# figures' cadence, always printing the last frame of the lap/closure.
	func show_gap() -> void:
		if not patch or not patch.ink:
			return
		var frame := floori(ridden * 48.0) if ridden < 1.0 else 48 + floori(36.0 * (1.0 - gap / GAP))
		if frame == _printed:
			return
		_printed = frame
		var unlit := (PI - GAP) * (1.0 - ridden)
		if gap > 0.0:
			patch.gaps(1, [Vector4(opening - unlit, gap + unlit, 0, 0)])
		else:
			patch.gaps(0, [])


	func point(t: float) -> Vector3:
		var angle := opening + GAP + (TAU - 2.0 * GAP) * t
		return danger_center + Vector3(cos(angle), 0, sin(angle)) * RADIUS

	func danger_contains(p: Vector3) -> bool:
		if not super(p):
			return false
		var d := p - danger_center
		var angle := fposmod(atan2(d.z, d.x) - opening, TAU)
		return angle >= gap and angle <= TAU - gap and (ridden >= 1.0 or angle <= GAP + (TAU - 2.0 * GAP) * ridden)


func pose_action() -> String:
	match action:
		"line_warn": return "rear"
		"ring_warn": return "ring_ride"
		"roll": return "bale_rest"
	return action


func _walk_stride() -> float:
	if action in ["ring_warn", "ring_ride", "charge", "gallop"]:
		return 1.0
	return super()


func clear_zone() -> void:
	# A Ward midway through a ride stops the trail at the last hoofprint.
	if action in ["ring_ride", "gallop"] and _trail:
		_trail.left = minf(_trail.left, 8.0)
		if action == "ring_ride" and is_instance_valid(_trail.area) and _trail.area.ridden < 1.0:
			_trail.area.escaped = true
		_trail = null
	super()


func travel(delta: float, lead: Node3D) -> void:
	approach(lead.global_position, minf(walk_speed, 3.2), delta, 4.5)


func _start_barrage(lead: Node3D) -> bool:
	aim(lead.global_position)
	enter("rear", 1.6)
	thrust(20.0, 1.35)
	turns_to_barrage = 3
	return true


func playground_move(move: String) -> bool:
	if move not in ["gallop", "ring", "bale"]:
		return super(move)
	return _begin(move, lead_rat())


func _begin(move: String, lead: Node3D) -> bool:
	var target := lead.global_position if move == "ring" else defence.target(lead.global_position)
	if flat_dist(global_position, target) > (7.5 if move == "bale" else 13.0):
		return false
	aim(lead.global_position)
	_start = flat(global_position)
	match move:
		"gallop":
			enter("line_warn", 1.5)
			thrust(14.0, HALF)
		"bale":
			enter("bale", 1.6)
			zone = strip(_start + heading * 1.25, _start + heading * 7.25, HALF, duration)
			mark_landing(zone.finish, 2.0, 0.95)
		"ring":
			var at := flat(lead.global_position)
			var opening := _exit_angle(at)
			if not is_finite(opening):
				return false
			enter("ring_warn", 1.6)
			var ring := Ring.new()
			zone = ring.ring(self, RADIUS - HALF, RADIUS + HALF)
			if not zone:
				enter("walk", 0.45)
				return false
			ring.danger_center = at
			ring.global_position = at
			ring.patch.put(at)
			ring.opening = opening
			ring.show_gap()
			_mount = ring.point(0.0)
	return true


## Pick a clear radial run, allowing room on both sides of the Lead.
func _exit_angle(at: Vector3) -> float:
	var start := atan2(global_position.z - at.z, global_position.x - at.x) - GAP
	for i in 16:
		var angle := start + ((i + 1) >> 1) * (TAU / 16.0) * (-1 if i % 2 else 1)
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		if _clear_run(at, at + dir * 8.5):
			return angle
	return INF


func _clear_run(a: Vector3, b: Vector3) -> bool:
	if colony and colony.nav:
		var side := Vector2(a.z - b.z, b.x - a.x).normalized() * 0.45
		for i in range(-1, 2):
			if not colony.nav.clear_line_xy(Vector2(a.x, a.z) + side * i, Vector2(b.x, b.z) + side * i):
				return false
	for i in range(1, 18):
		if _burns(a.lerp(b, i / 17.0)):
			return false
	return true


func advance(lead: Node3D) -> void:
	match action:
		"walk":
			var move: String = ["gallop", "bale", "ring"][beat_count % 3]
			if _begin(move, lead) or (move == "ring" and _begin("gallop", lead)):
				beat_count += 1
			else:
				enter("walk", 0.4)
		"line_warn":
			passed = false
			enter("gallop", 1.6, false, true)
			_trail = ignite(strip(zone.start, zone.finish, HALF, -1.0), duration + 8.0)
			_trail.area.finish = zone.start
			_trail.area._warn(zone.start, 0.01)
			_trail.area.danger_time_left = -1.0
			if _trail.patch:
				_trail.patch.put(zone.start, zone.direction, Vector2(0.01, HALF))
		"rear":
			passed = false
			enter("charge", 1.25, false, true)
		"gallop", "charge":
			land(lead, global_position, 0.48, heading)
			enter("turn" if action == "gallop" else "charge_rest", 1.65, true)
		"ring_warn":
			enter("ring_ride", LAP, false, true)
			zone.ridden = 0.0
			zone.show_gap()
			_trail = ignite(zone, LAP + 8.0)
			zone.patch.cut().burn()
			_trail.points.clear()
			for i in 44:
				_trail.points.append(zone.point(i / 44.0))
			_trail.points.append(zone.point(1.0))
			zone = null
		"ring_ride":
			var ring := _trail.area as Ring
			ring.closing = 0.0
			var out := ring.danger_center + Vector3(cos(ring.opening), 0, sin(ring.opening)) * 8.5
			var p := flat(lead.global_position)
			var gate := ring.danger_center.lerp(out, RADIUS / 8.5)
			var available: float = lead.max_speed * maxf(0.0, 2.7 - lead.stun_left)
			if not _clear_run(p, gate) or not _clear_run(gate, out) or p.distance_to(out) > available:
				ring.escaped = true
			enter("turn", 1.35, true)
		"bale":
			passed = false
			land(lead, zone.start, 0.24, heading)
			_roll_frame = -1
			enter("roll", 0.95, false, true)
		"roll":
			var mark := landings.pop_back() as DangerZone
			strike_mark(lead, mark)
			land(lead, mark.danger_center, 0.45, heading)
			var fire := ignite(mark)
			if figure:
				fire.tokens.append(ground_token("bale_burst", mark.danger_center, heading))
			enter("bale_rest", 1.3, true)
		_:
			enter("walk", 1.1)


func _ride(to: Vector3) -> void:
	var dir := flat(to - global_position)
	if not dir.is_zero_approx():
		heading = dir.normalized()
	Squares.crush(get_parent(), to, 1.0)
	global_position = Vector3(to.x, global_position.y, to.z)


func during(delta: float, lead: Node3D) -> void:
	var a := 1.0 - remaining / duration
	var b := minf(1.0, a + delta / duration)
	match action:
		"gallop", "charge", "roll":
			cross_lane(lead, zone, a, b)
			if action != "roll":
				_ride(zone.start.lerp(zone.finish, b))
			if action == "gallop":
				var trail := _trail.area as Lane
				trail.finish = flat(global_position)
				trail._warn(trail.start, -1.0)
				trail.danger_time_left = -1.0
				if _trail.patch:
					_trail.patch.put(trail.start, trail.direction, Vector2(trail.danger_radius * 2.0, HALF))
		"ring_warn":
			zone.warn(b)
			_ride(_start.lerp(_mount, b))
		"ring_ride":
			var ring := _trail.area as Ring
			ring.ridden = b
			ring.show_gap()
			_ride(ring.point(b))
	if not landings.is_empty():
		landings[0].danger_time_left = maxf(0.01, remaining - delta + (0.95 if action == "bale" else 0.0))


func _step_fire(delta: float, lead: Node3D) -> void:
	for fire in fires:
		var ring := fire.area as Ring
		if not ring or ring.escaped or ring.gap <= 0.0:
			continue
		if lead and flat_dist(ring.danger_center, lead.global_position) > RADIUS + HALF:
			ring.escaped = true
		elif ring.closing >= 0.0:
			ring.closing += delta
			ring.gap = 0.0 if ring.closing >= 2.99999 else GAP * (1.0 - ring.closing / 3.0)
			ring.show_gap()
	super(delta, lead)


func fly() -> void:
	# The horse drawings already carry both chained bales.
	if action == "bale" and remaining <= 0.8:
		if flights.is_empty():
			var pose: Dictionary = Drawings.POSES[figure.pose_key]
			released_at = figure.block.to_global(pose.left)
			flights.append(Marks.thrown(self, "sheaf", 2.0))
		flights[0].global_position = Marks.toss(released_at, zone.start, 1.0 - remaining / 0.8, released_at.y + 1.0)
	elif action == "roll":
		var frame := floori((duration - remaining) * 12.0) % 4
		if flights.is_empty():
			flights.append(ground_token(ROLL_FRAMES[frame], zone.start, zone.direction))
		elif frame != _roll_frame:
			Marks.redraw(flights[0], ROLL_FRAMES[frame])
		_roll_frame = frame
		var pos: Vector3 = zone.start.lerp(zone.finish, 1.0 - remaining / duration)
		flights[0].global_transform = Transform3D(Basis(Vector3.UP, atan2(heading.x, heading.z)), pos)


func ward_goal(phase_num: int) -> int:
	return 3 if phase_num >= 2 else 2


func _resolve_open(p: Vector3) -> Vector3:
	var flat_p := Vector3(p.x, 0.0, p.z)
	if colony != null and colony.nav != null:
		var r: Vector2 = colony.nav.resolve_xy(Vector2(flat_p.x, flat_p.z))
		return Vector3(r.x, 0.0, r.y)
	return flat_p


func ward_begin(phase_num: int) -> void:
	_clear_ward_stacks()
	_ward_center = flat(lead_rat().global_position)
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
	var radial := flat(global_position - _ward_center)
	var angle := atan2(radial.z, radial.x) + 0.75 * delta
	var target := _ward_center + Vector3(cos(angle), 0, sin(angle)) * RADIUS
	_ride(flat(global_position).move_toward(target, 5.25 * delta))
	if raid.ring:
		raid.ring.put(global_position)
	return ward_stacks.is_empty()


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
	_ward_center = flat(lead_rat().global_position)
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
	_clear_ward_stacks()


func _on_beaten() -> void:
	_clear_ward_stacks()
	super()


func _exit_tree() -> void:
	_clear_ward_stacks()
	super()
