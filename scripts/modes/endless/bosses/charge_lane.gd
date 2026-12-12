extends DangerZone
## The Executioner steps back to the edge of the street, then runs the marked
## strip. Only the part crossed this tick is lethal. Walls shorten both ends.
const View := preload("res://scripts/modes/endless/church/great_blow.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const HALF := 1.65
const DRAW := 1.65
const RUN := 0.68
var from: Vector3
var start: Vector3
var finish: Vector3
var direction: Vector3
var hit := false
var last_lead: Vector3


func prepare(boss) -> bool:
	from = boss.global_position
	direction = boss.heading
	var view := View.view_rect(boss.get_parent())
	var bounds: Rect2 = boss.wander_bounds
	if bounds.has_area():
		view = view.intersection(bounds)
	if not view.has_area():
		return false
	start = _edge(boss, view, -direction)
	finish = _edge(boss, view, direction)
	if (finish - from).dot(direction) < maxf(2.0, from.distance_to(boss.focus) - 0.15):
		return false
	if start.distance_to(finish) < 6.0:
		return false
	lane_half_width = HALF
	arc_dir = direction
	set_meta(&"priority_telegraph", true)
	boss.get_parent().add_child(self)
	global_rotation.y = atan2(direction.x, direction.z)
	_warn(start, DRAW)
	activate()
	return true


func _edge(boss, view: Rect2, dir: Vector3) -> Vector3:
	var reach := 32.0
	if absf(dir.x) > 0.001:
		reach = minf(reach, ((view.end.x if dir.x > 0 else view.position.x) - from.x) / dir.x)
	if absf(dir.z) > 0.001:
		reach = minf(reach, ((view.end.y if dir.z > 0 else view.position.y) - from.z) / dir.z)
	reach = maxf(0.0, reach - 0.65)
	if boss._clear(from, from + dir * reach):
		return from + dir * reach
	var lo := 0.0
	for i in 8:
		var mid := (lo + reach) * 0.5
		if boss._clear(from, from + dir * mid):
			lo = mid
		else:
			reach = mid
	return from + dir * maxf(0.0, lo - 0.2)


func _warn(at: Vector3, left: float) -> void:
	global_position = (at + finish) * 0.5
	set_circle(global_position, maxf(0.01, at.distance_to(finish) * 0.5), maxf(0.01, left))


func danger_contains(p: Vector3) -> bool:
	return _inside(p, danger_center - direction * danger_radius, finish)


func _inside(p: Vector3, a: Vector3, b: Vector3) -> bool:
	var d := p - a
	var along := d.dot(direction)
	return along >= 0.0 and along <= (b - a).dot(direction) and absf(d.x * direction.z - d.z * direction.x) <= HALF


func step(boss, lead: Node3D, time: float, last: float) -> void:
	# Use the nearest side of an enlarged Lead, measured across the lane.
	var along := clampf((lead.global_position - start).dot(direction), 0.0, start.distance_to(finish))
	var here: Vector3 = lead.damage_point(start + direction * along)
	if time < DRAW:
		last_lead = here
		boss.global_position = from.lerp(start, smoothstep(0.0, 0.78, time))
		danger_time_left = maxf(0.01, DRAW - time)
		return
	var before := start.lerp(finish, clampf((last - DRAW) / RUN, 0.0, 1.0))
	var after := start.lerp(finish, clampf((time - DRAW) / RUN, 0.0, 1.0))
	boss.global_position = after
	_warn(after, 0.01)
	if boss.colony:
		boss.colony.kill_followers_in_lane(before, after, HALF)
	# Catch a Lead that crosses the moving front between two physics samples.
	var old_gap := (last_lead - before).dot(direction)
	var new_gap := (here - after).dot(direction)
	if not hit and old_gap >= 0.0 and new_gap <= 0.0:
		var crossing := last_lead.lerp(here, old_gap / maxf(0.000001, old_gap - new_gap))
		if _inside(crossing, start, finish) and lead.can_take_hit():
			hit = true
			lead.hit(1.35, before, "axe")
	last_lead = here
	if last < DRAW or floori((last - DRAW) * 9.0) != floori((time - DRAW) * 9.0):
		Vfx.play(get_tree(), &"stomp", after, direction, 0.8)
