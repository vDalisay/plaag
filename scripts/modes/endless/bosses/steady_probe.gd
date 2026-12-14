extends RefCounted
## --steady on the raid driver. Fourth field names a second hunter.
## Sample consecutive walk steps only. An attack ends the observation window.
var partner := ""
var knots := false
var centre := Vector3.INF
var watches: Array[Watch] = []


func start(game: Node, foe: Node) -> void:
	watches.append(Watch.new(foe))
	if partner != "":
		var other: Node3D = game.call_hunter(partner)
		other.position = foe.position + Vector3.BACK * 1.0
		watches.append(Watch.new(other))


func sample(delta: float) -> void:
	for watch in watches:
		if is_instance_valid(watch.boss):
			watch.step(delta)


## Keep the Lead Rat beyond reach after the entrance. Two nearly even
## clusters trade the majority, then one drifts across the arrival radius.
func stage(game: Node, foe: Node, elapsed: float) -> bool:
	if elapsed >= 45.0:
		return true
	if elapsed < 2.2:
		return false
	game._rat.position = foe.position + Vector3.RIGHT * 21.0
	for watch in watches:
		watch.boss.infection.ward_left = 0.2
	if elapsed < 6.1:
		return false
	if not centre.is_finite():
		centre = foe.position
	var sim: ColonySim = game._colony.sim
	for i in maxi(0, 120 - sim.rat_count()):
		sim.add_rat(false, centre)
	var ids := sim.rat_ids()
	var split := 0.54 if int(elapsed * 3) % 2 else 0.46
	for i in ids.size():
		var z := 2.95 if i < ids.size() * split else -2.95
		var at := centre + Vector3.BACK * z
		if elapsed >= 26.0:
			at = foe.position + Vector3.BACK * (1.4 + 0.2 * sin(elapsed * 9.0))
		sim.set_rat_position(ids[i], at + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * 0.35)
	return false


func report() -> void:
	for watch in watches:
		print("STEADY ", watch.kind, " ", JSON.stringify(watch.counts))


class Watch:
	var boss: Node
	var kind: String
	var counts := {"seconds": 0.0, "knot": 0.0, "push": 0.0, "max_turn": 0.0}
	var history: Array[Vector3] = []
	var times: Array[float] = []
	var last_knot := Vector3.INF
	var slide := 1.0
	var push := Vector3.ZERO
	var frame := -1
	var side := 0.0
	var yaw := 0.0
	var walking := false
	var last_flip := -1.0
	var last_toggle := -1.0
	var last_hop := -1.0

	func _init(hunter: Node) -> void:
		boss = hunter
		kind = hunter.kind

	func count(key: String) -> void:
		counts[key] = counts.get(key, 0) + 1

	func step(delta: float) -> void:
		var fig: Node = boss.figure
		if boss.action != "walk" or boss.held():
			history.clear()
			times.clear()
			frame = fig._frame
			side = 0.0
			return
		var now: float = boss.age
		var knot: Vector3 = boss.defence.knot
		var h: Vector3 = boss.heading
		var apart: Vector3 = boss._apart()
		counts.seconds += delta
		if knot.is_finite():
			counts.knot += delta
		if apart.length() > 0.01:
			counts.push += delta
		if not history.is_empty():
			if boss._side != slide:
				count("wall_swap")
			if apart.dot(push) < 0:
				count("push_reverse")
			if knot.is_finite() and last_knot.is_finite() and knot.distance_to(last_knot) > 2.6:
				count("hop")
				last_hop = now
			counts.max_turn = maxf(counts.max_turn, h.angle_to(history.back()) / delta)
		while not times.is_empty() and now - times[0] > 0.50001:
			times.pop_front()
			history.pop_front()
		for old in history:
			if old.dot(h) < -0.00001:
				count("reverse")
				count("on_knot" if knot.is_finite() else "on_lead")
				if now - last_hop <= 0.5:
					count("after_hop")
				if not knot.is_finite() and boss.position.distance_to(boss.lead_rat().position) < (2.8 if kind == "catcher" else 1.4):
					count("close")
				if slide != boss._side:
					count("with_swap")
				if apart.length() > 0.01:
					count("while_pushed")
				history.clear()
				times.clear()
				break
		times.append(now)
		history.append(h)
		last_knot = knot
		slide = boss._side
		push = apart
		if frame == fig._frame:
			return
		var moving: bool = boss._stride > 0.12
		if side != 0.0:
			if walking != moving:
				count("toggle")
				if knot.is_finite():
					count("knot_toggle")
				if now - last_toggle < 0.49:
					count("fast_toggle")
				last_toggle = now
			if side != fig._side:
				count("flip")
				if h.z < 0:
					count("behind")
				if now - last_flip < 0.49:
					count("fast_flip")
				last_flip = now
			if yaw * fig._yaw < 0:
				count("yaw_cross")
		else:
			last_flip = -1.0
			last_toggle = -1.0
		frame = fig._frame
		walking = moving
		side = fig._side
		yaw = fig._yaw
