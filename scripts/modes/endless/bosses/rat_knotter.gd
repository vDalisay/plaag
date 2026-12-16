## The Gaoler (id rat_knotter, his old name)
extends "res://scripts/modes/endless/bosses/street_hunt.gd"

const Drawings := preload("res://scripts/modes/endless/bosses/rat_knotter_meshes.gd")
const SWING := 1.45
const SLAM := 1.65
const CAST := 1.5
const SPIN := 3.0
const REACH := 5.5
var _ward_wait := 0.0
var _ward_left := 0.0
var _ward_phase := 0
var _axis := Vector3.RIGHT
var _ward_landed := -1.0


func pose_action() -> String:
	if action == "ward" and zone:
		return "ward_swing"
	if action in ["ward", "exhausted"] and age - _ward_landed < 0.33:
		return "ward_swung"
	match action:
		"cast_out": return "throw"
		"haul": return "drag"
	return action


func pose_phase() -> float:
	if action == "ward" and zone:
		return 1.0 - _ward_left / SWING
	# Keep the release, without rewinding through the held-ball pose.
	if action == "cast_out":
		return 1.0
	return super()


func travel(delta: float, lead: Node3D) -> void:
	var dist := flat_dist(global_position, lead.global_position)
	approach(lead.global_position, 5.1 if dist > 11.0 else walk_speed, delta)


func playground_move(move: String) -> bool:
	match move:
		"swing", "slam", "throw":
			if not playground_in_range(9.0 if move == "throw" else REACH):
				return false
			_begin(move, lead_rat())
			return true
	return super(move)


func _begin(move: String, lead: Node3D) -> void:
	aim(lead.global_position)
	match move:
		"swing":
			enter(move, SWING)
			arc(REACH, 1.32)
		"slam":
			enter(move, SLAM)
			circle(global_position + heading * 4.0, 2.4)
		"throw":
			enter(move, CAST)
			thrust(9.0, 0.85)


func _start_barrage(lead: Node3D) -> bool:
	aim(lead.global_position)
	_axis = heading
	enter("spin", 1.5)
	circle(global_position, 7.0)
	turns_to_barrage = 3
	return true


func advance(lead: Node3D) -> void:
	match action:
		"walk":
			var move: String = ["swing", "slam", "throw"][beat_count % 3]
			if flat_dist(global_position, defence.target(lead.global_position)) > (9.0 if move == "throw" else REACH):
				enter("walk", 0.4)
				return
			_begin(move, lead)
			beat_count += 1
		"swing":
			sweep(lead, zone)
			enter("swing_rest", 1.35, true)
		"slam":
			strike_mark(lead, zone)
			land(lead, zone.danger_center, 0.65, heading)
			if figure:
				var crater := ground_token("gaol_crater", zone.danger_center, heading)
				crater.reparent(get_parent())
				get_tree().create_timer(10.0, false).timeout.connect(crater.queue_free)
			enter("slam_rest", 1.3, true)
		"throw":
			passed = false
			enter("cast_out", 0.65, false, true)
		"cast_out":
			land(lead, zone.finish, 0.48, heading)
			var end: Vector3 = zone.finish
			var start: Vector3 = zone.start
			zone.retire()
			enter("haul", CAST, false, true)
			zone = strip(end, start, 0.85, duration)
		"haul":
			passed = false
			enter("drag", 1.1, false, true)
		"drag":
			land(lead, global_position, 0.28, heading)
			enter("swing_rest", 1.35, true)
		"spin":
			passed = false
			enter("whirling", SPIN, false, true)
			land(lead, global_position, 0.4, heading)
		"whirling":
			enter("spin_rest", 1.65, true)
		_:
			enter("walk", 1.35)


func during(delta: float, lead: Node3D) -> void:
	var a := 1.0 - remaining / duration
	var b := minf(1.0, a + delta / duration)
	if action in ["cast_out", "drag"]:
		cross_lane(lead, zone, a, b)
	elif action == "whirling":
		# Two expanding turns and one full turn at the final reach.
		# Subdivide long steps so the outside of a late turn cannot
		# retroactively strike a rat missed by a shorter, earlier turn.
		while a < b:
			var end := minf(a + 1.0 / 36.0, b)
			var dir := _axis.rotated(Vector3.UP, 3.0 * TAU * (a + end) * 0.5)
			var half := 0.12 + 1.5 * TAU * (end - a)
			zone.set_arc(global_position, dir, _reach(end), half, 0.5, 0.01)
			Squares.arc(get_parent(), zone)
			if colony:
				colony.kill_followers_in_arc(global_position, dir, zone.danger_radius, half)
			if lead and not passed and zone.danger_contains(lead.global_position):
				lead.hit(1.0, global_position, kind, self)
				passed = true
			a = end
		heading = _axis.rotated(Vector3.UP, 3.0 * TAU * b)
		zone.set_circle(global_position, 7.0, 0.01)


func _reach(t: float) -> float:
	return minf(7.0, 3.0 + 6.0 * t)


## How high the spun ball's middle flies (the drawing only; the arc is on the street).
const SWUNG := 1.1


func fly() -> void:
	if action not in ["throw", "cast_out", "haul", "drag", "whirling"]:
		return
	var block := figure.block
	var mesh := block.mesh
	# Wind-up and the Ward's spin include the iron in the figure. The release,
	# the hauling drawings and the spin out to the arc leave ball and chain to
	# the flight: the chain one straight pull from the shackle.
	if not mesh or mesh.has_meta(&"ball") or not mesh.has_meta(&"chain_hand"):
		for token in flights:
			token.hide()
		return
	var joint := block.to_global(mesh.get_meta(&"chain_hand"))
	if flights.is_empty():
		flights.append(ground_token("ball", joint, heading))
		flights.append(ground_token("gaol_chain", joint, heading))
		released_at = joint
	var ball := flights[0] as Marks.Token
	var chain := flights[1]
	var centre := ball.block.global_basis * (Vector3.UP * Drawings.BALL)
	var t := 1.0 - remaining / duration
	match action:
		"throw":
			released_at = joint - centre
			ball.global_position = released_at
		"cast_out":
			ball.global_position = Marks.toss(released_at, zone.finish, t, released_at.y + 1.2)
		"haul", "drag":
			ball.global_position = zone.start.lerp(zone.finish, t if action == "drag" else 0.0)
		"whirling":
			# On the arc's leading edge at its true reach, swung low.
			ball.global_position = flat(global_position) + heading * _reach(t) + Vector3.UP * SWUNG - centre
	ball.show()
	var d := ball.global_position + centre - joint
	chain.visible = d.length() > Drawings.BALL
	if chain.visible:
		var yaw := Basis(Vector3.UP, atan2(d.x, d.z))
		var pitch := Basis(Vector3.RIGHT, -atan2(d.y, flat(d).length()))
		var links := yaw * pitch
		links.z *= d.length() / 6.0
		# The laid chain's centreline stands 8 cm above its local plane.
		chain.global_transform = Transform3D(links, joint - links.y * 0.08)


func ward_goal(phase_num: int) -> int:
	return 3 if phase_num >= 2 else 2


func ward_begin(phase_num: int) -> void:
	_ward_phase = phase_num
	_ward_wait = 0.35


func ward_tick(delta: float) -> bool:
	if not zone:
		_ward_wait -= delta
		if _ward_wait <= 0.0 and lead_rat():
			aim(lead_rat().global_position)
			arc(REACH, 1.32)
			_ward_left = SWING
			zone.danger_time_left = SWING
	else:
		_ward_left -= delta
		zone.danger_time_left = _ward_left
		if _ward_left <= 0.0:
			_ward_landed = age
			sweep(lead_rat(), zone)
			clear_zone()
			raid.steps += 1
			_ward_wait = 0.75 if _ward_phase >= 2 else 0.95
	return raid.steps >= ward_goal(_ward_phase)


func ward_bait() -> Vector3:
	return flat(global_position) - heading * (REACH + 2.2)


func ward_pursue(_next: Vector3, _shift: Vector3) -> void:
	clear_zone()
	_ward_wait = 0.4


func ward_end(_exiting: bool) -> void:
	clear_zone()
