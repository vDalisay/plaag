extends "res://scripts/modes/endless/discovery.gd"
## One detour per Area. All the action takes place inside a single reserved
## street. Its posts are in world space so the HUD, walkers, marks, art and
## tests of reach all refer to the same places on either facing of the street.
const QUESTS := {
	"town": ["The Granary", "Maw King"],
	"harbour": ["The Captive Boat", "Living Tide"],
	"pits": ["The Last Pyre", "Great Crow"],
	"countryside": ["The Harvest Fire", "Rat Wheel"],
	"abbey": ["The Bell Tower", "Bell Foundry"],
}
const PREVIEW := 1.25
const HOLD := 12.0
const RELIGHT := 1.8
const RING := 2.4
const SEMI := 1.75
const BANK := 6.6
const REACH := 1.65
const FIELD := [Vector2(-10, 0), Vector2(-5.4, -3.4), Vector2(-0.2, 1.9), Vector2(4.5, -2.0), Vector2(10.2, 2.7)]

var points: Array[Vector3] = []
var work: Array[float] = []
var facing := 1
var next := 0
var ready := 0.0
var failure := ""
var outside := 0.0
var workers: Array[Person] = []
var wave := 0.0


func _init(owner_: Node) -> void:
	super(owner_)
	kind = "quest"
	key = area + "/quest"
	title = QUESTS[area][0]
	family = QUESTS[area][1]
	due = 26.0
	spotted = true


func dress(chunk: Node3D) -> void:
	# Facing is a half turn. The granary alone always shows its doors to the
	# camera. Neither opening them nor winning changes the baked navigation.
	facing = chunk.facing
	points.clear()
	match area:
		"town":
			at = chunk.origin + Vector3(-2.2 * facing, 0, -3.7)
			chunk._add_box(Transform3D(Basis.IDENTITY, at), Vector3(6.6, 3.2, 3.1))
			for x: float in [-1.85, 1.85]:
				points.append(at + Vector3(x, 0, 2.25))
		"harbour":
			at = chunk._spot(3.8, 1.3)
			for x: float in [-2.2, 3.8, 10.1]:
				points.append(chunk._spot(x, 1.3))
		"pits":
			at = chunk._spot(0, -1.55)
			chunk._add_box(Transform3D(Basis.IDENTITY, at), Vector3(3.0, 2.1, 2.4))
			for x: float in [-2.35, 2.35, -2.35]:
				points.append(at + Vector3(x, 0, 0))
		"countryside":
			at = chunk.origin
			for v: Vector2 in FIELD:
				points.append(chunk._spot(v.x, v.y))
		"abbey":
			at = chunk.origin + Vector3(0, 0, -2.0)
			chunk._add_box(Transform3D(Basis.IDENTITY, at), Vector3(4.0, 4.5, 2.7))
			for offset: Vector3 in [Vector3(-4.4, 0, 1.3), Vector3(4.4, 0, 1.3), Vector3(0, 0, 4.9)]:
				points.append(at + offset)
	if work.is_empty():
		work.resize(points.size())
		work.fill(0.0)


func pin() -> Vector3:
	if state == "reward":
		return prize
	if points.is_empty():
		return at
	if area == "countryside" and next < points.size():
		return points[next]
	if state == "active" and area == "abbey" and not workers.is_empty() and _present(workers[0]):
		return workers[0].position
	if area in ["town", "harbour"]:
		for i in points.size():
			if work[i] < 1.0:
				return points[i]
	return at


var space := 1.22


func hold_radius() -> float:
	return (BANK if area == "pits" else 6.0) * space


func challenge(delta: float, gap: float) -> void:
	space = maxf(space, host.rites.yard_scale())
	if state == "failed":
		elapsed += delta
		if elapsed >= 2.75:
			state = "waiting"
		return
	if gap > 20.0 or not scene.chunks.has(cell) or lead.is_dead:
		if state == "active":
			_fail("Left the yard")
		ready = 0.0
		return
	if state == "waiting":
		var near := gap < 12.0
		if area == "countryside":
			near = lead.position.distance_to(points[0]) <= SEMI * space
		elif area == "pits":
			near = gap <= hold_radius()
		elif area == "abbey":
			near = gap <= hold_radius()
		ready = minf(PREVIEW, ready + delta) if near else 0.0
		if ready < PREVIEW:
			return
		if area == "town" and not _aiming():
			return
		if area == "harbour" and not points.any(func(v: Vector3) -> bool: return v.distance_to(lead.position) <= REACH * space):
			return
		state = "active"
		elapsed = 0.0
		if area == "countryside":
			_finish_point(0)
		elif area == "pits":
			Vfx.play(host.get_tree(), &"smoke", at + Vector3.UP, Vector3.UP, 1.8)
	if area in ["pits", "abbey"] and Hourglass.held():
		return
	elapsed += delta
	match area:
		"town", "harbour": _break_in(delta)
		"countryside": _run_fire()
		"pits", "abbey": _defend(delta)


func _aiming() -> bool:
	return colony.surging and lead.surge_point.is_finite() and lead.velocity.length_squared() > 0.4 \
			and colony.sim.adult_count() > 0


func _break_in(delta: float) -> void:
	var raid := area == "town"
	if elapsed > time_limit():
		_fail("Doors barred" if raid else "New ropes tied")
		return
	if raid and not _aiming():
		return
	var touch: Vector3 = colony.surge_center() if raid else lead.position
	# Adjacent enlarged circles can overlap. Aiming at the same spot
	# should never clear both doors or ropes, even after the first gives.
	var nearest := -1
	var distance := REACH * space
	for i in points.size():
		var gap := touch.distance_to(points[i])
		if gap <= distance:
			distance = gap
			nearest = i
	var done := 0.0
	for i in points.size():
		if i == nearest and work[i] < 1.0:
			work[i] = minf(1.0, work[i] + delta / (0.85 if raid else 0.45))
			if work[i] == 1.0:
				_finish_point(i)
		done += work[i]
	progress = done / points.size()
	if next == points.size():
		earn(at + (Vector3.BACK * 3.8 if raid else Vector3.FORWARD * 2.6 * facing))


func time_limit() -> float:
	return 18.0 if area == "town" else 14.0


func _finish_point(i: int) -> void:
	work[i] = 1.0
	next += 1
	if sign_:
		sign_.rattle()
	Vfx.play(host.get_tree(), &"stomp", points[i])


## The fire crosses the paddock in just over eight seconds. Passing a sheaf
## by on the wrong side leaves it behind the front and costs the attempt.
func fire_x() -> float:
	return -13.1 + elapsed * 2.85


func _run_fire() -> void:
	var pos: Vector3 = (lead.position - at) * facing
	if pos.x <= fire_x() or fire_x() > FIELD[next].x + SEMI * space or absf(pos.z) > 7.5:
		_fail("Fire caught the trail")
		return
	if lead.position.distance_to(points[next]) <= SEMI * space:
		_finish_point(next)
		progress = (next - 1.0) / (points.size() - 1.0)
		if next == points.size():
			earn(points.back())


## At the pyre three torch bearers come, each straight down the open lane.
## At the tower a single marked Nun makes for one rope at a time. A hit,
## grab or knockdown interrupts her and sends her running for shelter.
func _defend(delta: float) -> void:
	var tower := area == "abbey"
	if not tower:
		outside = 0.0 if at.distance_to(lead.position) <= hold_radius() else outside + delta
		if outside > 0.75:
			_fail("Left the pyre")
			return
	wave -= delta
	if wave <= 0.0 and next < points.size():
		var from := points[next] + (points[next] - at).normalized() * (4.6 if tower else 8.0)
		var p := recruit("abbey_nun" if tower else "lantern_watchman", from, next, 1.1)
		if not p:
			elapsed -= delta
			return
		p.spot = points[next]
		p.prop = "chapel_bell" if tower else "torch"
		p.size = 1.35
		workers.append(p)
		next += 1
		wave = INF if tower else 3.3
	for i in range(workers.size() - 1, -1, -1):
		var p := workers[i]
		var gone := not _present(p)
		if gone or tower and (p.infection.value > 0.0 or p.held or p.state == Person.REEL):
			workers.remove_at(i)
			if tower:
				if not gone:
					p.prop = ""
					if not p.held and p.state != Person.REEL:
						p.state = Person.PANIC
						p.wait = 0.0
				work[next - 1] = 1.0
				progress = float(next) / points.size()
				wave = 1.1
				if sign_:
					sign_.rattle()
			continue
		if p.held or p.state == Person.REEL or p.blind_left > 0.0:
			continue
		p.state = Person.POST
		var ix := int(p.slot.x)
		if p.position.distance_to(p.spot) < 1.1:
			work[ix] += delta / (RING if tower else RELIGHT)
			if work[ix] >= 1.0:
				_fail("The tower rang" if tower else "Pyre relit")
				return
		else:
			work[ix] = 0.0
	if not tower:
		progress = minf(1.0, elapsed / HOLD)
	if progress >= 1.0:
		_disperse()
		earn(at + Vector3.BACK * (4.9 if tower else 2.9 * facing))


func _present(p: Person) -> bool:
	return p.band == band and p.state != Person.AWAY


func post(p: Person, slow: float) -> void:
	if p.position.distance_to(p.spot) > 0.72:
		p.velocity = crowd.minds.steer(p, p.spot, 2.7 * slow)
	else:
		p.velocity = Vector3.ZERO
		p.yaw = atan2(at.x - p.position.x, at.z - p.position.z)


func _disperse() -> void:
	for p in workers:
		if _present(p) and not p.held:
			crowd.leave(p)
	workers.clear()
	release()


func _fail(reason: String) -> void:
	_disperse()
	state = "failed"
	failure = reason
	elapsed = 0.0
	wave = 0.0
	ready = 0.0
	outside = 0.0
	progress = 0.0
	next = 0
	work.fill(0.0)
	if sign_:
		sign_.rattle()


func instruction() -> String:
	if state == "failed":
		return "%s   ·   %s   ·   Try again" % [title, failure]
	match area:
		"town":
			if colony.sim.adult_count() == 0:
				return "Granary   ·   Feed to raise Adults for a Surge"
			var counter := "   ·   %d s" % ceili(time_limit() - elapsed) if state == "active" else ""
			return "Keep moving   ·   Aim Surge at both doors   %d / 2%s" % [next, counter]
		"harbour":
			var counter := "   ·   %d s" % ceili(time_limit() - elapsed) if state == "active" else ""
			return "Free the boat   ·   Stand by each knot to gnaw   %d / 3%s" % [next, counter]
		"pits":
			if state != "active":
				return "Stand in the ring to smother the pyre   ·   Keep the torches away"
			if outside > 0.0:
				return "Return to the pyre!"
			return "Hold the ring   ·   Stop the torches   ·   %d s" % ceili(HOLD - elapsed)
		"countryside":
			if state != "active":
				return "Stand at the first sheaf   ·   Race through the rings ahead of the fire"
			return "Outrun the fire   ·   Reach the next sheaf   %d / 4" % (next - 1)
		"abbey":
			if state != "active":
				return "Enter the tower ring   ·   Bite each ringer before she pulls"
			var counter := ""
			if next > 0 and work[next - 1] > 0.0 and work[next - 1] < 1.0:
				counter = "   ·   %.1f s" % ((1.0 - work[next - 1]) * RING)
			return "Bell Tower   ·   Bite the marked ringer   %d / 3%s" % [roundi(progress * 3.0), counter]
	return ""
