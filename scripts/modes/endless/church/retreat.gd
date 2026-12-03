extends RefCounted
## A small Colony can keep moving down open streets. Probe this with normal
## inputs, leaving each procession alive as the next one arrives.
var next_arrival := 0.0
var heading := Vector3.RIGHT

func arrivals(game: Node, queue: Array) -> void:
	if queue.is_empty() or game.director.has_ended() or game.church.page.visible or game.picker.visible or game.director.elapsed < next_arrival:
		return
	var kind: String = queue.pop_front()
	game.church.spawn(kind)
	next_arrival = game.director.elapsed + 28.0
	print("CHURCH_RETREAT ", kind, " at=", snappedf(game.director.elapsed, 0.1), " health=", game._rat.health)

func direction(game: Node, here: Vector3) -> Vector3:
	var foes: Array = game.church.active.values()
	var angel: Node = game.church.active.get("archangel")
	if angel and angel.state in [angel.JUDGE_WARN, angel.JUDGE]:
		var shelter: Vector3 = angel.bait() - here
		return shelter.normalized() if shelter.length() > 0.5 else Vector3.ZERO
	var best := heading
	var best_score := -INF
	var zones := game.get_tree().get_nodes_in_group(DangerZone.GROUP)
	for i in 12:
		var dir := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 12)
		var score := 2.0 * dir.dot(heading)
		for step: float in [1.0, 3.0, 5.0]:
			var at := here + dir * step
			if game._colony.nav.is_blocked_xy(at.x, at.z):
				score -= 20.0 / step
			for zone: DangerZone in zones:
				if zone.danger_contains(at):
					score -= 3.0
		for foe: Node3D in foes:
			var near := here.distance_to(foe.position)
			score += maxf(0, 28.0 - near) * (here - foe.position).normalized().dot(dir) * 0.2
		if score > best_score:
			best_score = score
			best = dir
	heading = best
	return heading
