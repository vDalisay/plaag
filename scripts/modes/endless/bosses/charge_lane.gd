extends DangerZone
## The Executioner hops back to the edge of the street, sets himself, then runs
## the marked strip. Only the part crossed this tick is lethal. Walls shorten both ends.
const View := preload("res://scripts/modes/endless/church/great_blow.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Areas := preload("res://scripts/vfx/vfx_areas.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const Impact := preload("res://scripts/game/impact.gd")
const HALF := 1.65
const DRAW := 1.65
const RUN := 0.68
## The hop back, within the draw: off his feet, and down at the lane's end
## (executioner_meshes.gd draws it; the user's ask of 2026-12-14, no sliding).
const HOP_FROM := 0.25
const HOP_TO := 0.83
var from: Vector3
var start: Vector3
var finish: Vector3
var direction: Vector3
var hit := false
var last_lead: Vector3
var trail := Trail.new()


## The Executioner and Butcher carry the same tapered axe stroke. Its owner
## is the warning, so a Ward, death or interrupted charge takes it away too.
class Trail:
	var edge: MeshInstance3D
	var footfall := 0
	var stride := 0.0
	var passed := false

	func follow(zone: DangerZone, lead: Node3D, first: Vector3, last: Vector3, at: Vector3, width: float, kick: float) -> void:
		if DisplayServer.get_name() == "headless":
			return
		var travel := last - first
		var ahead := travel.normalized()
		var vfx := Vfx.get_vfx(zone.get_tree()) as Vfx
		if not vfx:
			return
		if not edge:
			# Printed telegraphs hide their original node and all its children.
			edge = Marks.band(vfx)
			zone.tree_exiting.connect(edge.queue_free)
			var rim := PackedVector3Array()
			for i in 12:
				var u := i / 11.0
				var angle := lerpf(-1.35, 1.15, u)
				rim.append(ahead.rotated(Vector3.UP, angle) * width * (1.0 - 0.14 * u) + Vector3.UP * (0.18 + 0.55 * u))
			Marks.stroke(edge, rim, 0.17 * width)
			# Distance, not frames: sample even the longest street at most 14 times.
			stride = maxf(1.05, travel.length() / 14.0)
			if not vfx.full:
				stride *= 1.8
			Impact.shake(lead, first, kick * 0.55)
		var camera := zone.get_viewport().get_camera_3d()
		if camera:
			# Up the page, the hunter's foreshortened body fills the lane.
			var front := maxf(0.0, -ahead.z) * width * 1.45
			edge.global_position = at + ahead * front + camera.global_basis.z * (Layers.THREAT + 2.0 * Layers.OVER_CROWD)
		var along := (at - first).dot(ahead)
		# A single kick on the closest pass. The marked street ahead stays clean.
		if not passed and (along >= (lead.global_position - first).dot(ahead) or at.is_equal_approx(last)):
			passed = true
			Impact.shake(lead, at, kick)
		var across := ahead.cross(Vector3.UP).normalized()
		while footfall < 14 and footfall * stride < along:
			var foot := first + ahead * footfall * stride
			# Every footfall felt, the more the nearer it comes (the shake keeps the
			# largest asked for: a rumble, not a pile).
			Impact.shake(lead, foot, kick * 0.3)
			# His feet fall to either side of the furrow the axe drags, no two as heavy.
			var side := across * (0.42 if footfall % 2 == 0 else -0.42) * width
			var heavy := 0.55 + 0.45 * absf(sin(footfall * 2.3 + 0.7))
			vfx.areas.add(Areas.Kind.FISSURE, foot + side, width * 0.56 * heavy, 1.45, Areas.BONE, ahead)
			if footfall % 2 == 0 or heavy > 0.85:
				vfx.burst(&"giant_land", foot + side, ahead, width * heavy * 0.8)
			if footfall > 0:
				vfx.burst(&"furrow", foot - ahead * stride * 0.5, ahead, stride, width * 0.5)
			footfall += 1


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
	mark(boss, HALF, DRAW)
	return true


func mark(boss, half: float, seconds: float) -> void:
	lane_half_width = half
	arc_dir = direction
	set_meta(&"priority_telegraph", true)
	boss.get_parent().add_child(self)
	global_rotation.y = atan2(direction.x, direction.z)
	_warn(start, seconds)
	activate()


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
	return along >= 0.0 and along <= (b - a).dot(direction) and absf(d.x * direction.z - d.z * direction.x) <= lane_half_width


func nearest(lead: Node3D) -> Vector3:
	# Use the nearest side of an enlarged Lead, measured across the lane.
	var along := clampf((lead.global_position - start).dot(direction), 0.0, start.distance_to(finish))
	return lead.damage_point(start + direction * along)


func step(boss, lead: Node3D, time: float, last: float) -> void:
	if time < DRAW:
		last_lead = nearest(lead)
		# Through the air at one pace: the drawing does the rise and the fall.
		boss.global_position = from.lerp(start, clampf((time - HOP_FROM) / (HOP_TO - HOP_FROM), 0.0, 1.0))
		if last < HOP_TO and time >= HOP_TO:
			Impact.land(lead, start, 0.22, direction)
		danger_time_left = maxf(0.01, DRAW - time)
		return
	var before := start.lerp(finish, pow(clampf((last - DRAW) / RUN, 0.0, 1.0), 2.5))
	var after := start.lerp(finish, pow(clampf((time - DRAW) / RUN, 0.0, 1.0), 2.5))
	boss.global_position = after
	cross_front(boss, lead, before, after, 1.35, "axe")
	trail.follow(self, lead, start, finish, after, HALF, 0.54)
	if last < DRAW + RUN and time >= DRAW + RUN:
		Impact.land(lead, finish, 0.38, direction)


func cross_front(boss, lead: Node3D, before: Vector3, after: Vector3, damage: float, cause: String) -> void:
	var here := nearest(lead)
	_warn(after, 0.01)
	if boss.colony:
		boss.colony.kill_followers_in_lane(before, after, lane_half_width)
	# Catch a Lead that crosses the moving front between two physics samples.
	var old_gap := (last_lead - before).dot(direction)
	var new_gap := (here - after).dot(direction)
	if not hit and old_gap >= 0.0 and new_gap <= 0.0:
		var crossing := last_lead.lerp(here, old_gap / maxf(0.000001, old_gap - new_gap))
		if _inside(crossing, start, finish) and lead.can_take_hit():
			hit = true
			lead.hit(damage, before, cause, boss)
	last_lead = here
