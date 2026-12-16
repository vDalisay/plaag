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
## The hop back, the landing, and a held set while the axe is drawn back and
## grows (executioner_meshes.gd "dash"); the lane is marked only once he is down.
const DRAW := 2.05
const RUN := 0.68
## He runs through where the Lead Rat stood and this far on, then slashes on
## ahead (barrage.gd): the end of his run stays in the street, not at its edge.
const PAST := 4.5
## The hop back is at most this long and leaves this much street between him
## and the edge of the view behind him: his axe, drawn back and grown, reaches
## nearly ten metres behind him and must be seen while he sets (the user's ask
## of 2026-12-14). He hops at least HOP_LEAST if the view allows, even when
## the tip of the iron is then cut by its edge.
const HOP_MOST := 6.5
const HOP_LEAST := 2.5
const AXE_ROOM := 9.0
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
var marked := false


## The Executioner and Butcher carry the same tapered axe stroke. Its owner
## is the warning, so a Ward, death or interrupted charge takes it away too.
class Trail:
	var edge: MeshInstance3D
	var footfall := 0
	var stride := 0.0
	var passed := false
	var groove_from := Vector3.INF
	var groove_side := 0.0
	var groove_back := 0.0
	var groove_set := false
	var groove_done := false

	## `axe`: the Executioner's run, his axe dragged: sparks and a groove
	## (the user's ask of 2026-12-14). `iron` is where his drawing puts the
	## edge, Vector3.INF in a drawing that does not drag it. The Butcher's
	## run has neither.
	func follow(zone: DangerZone, lead: Node3D, first: Vector3, last: Vector3, at: Vector3, width: float, kick: float, axe := false, iron := Vector3.INF) -> void:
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
		# Where the edge first bites on the run it stays, so far behind him and
		# so far aside, for the sparks and the groove alike: one straight line,
		# whatever the drawings around it do with the axe.
		if axe and not groove_set and iron != Vector3.INF:
			groove_set = true
			var off := Vector3(iron.x - at.x, 0.0, iron.z - at.z)
			groove_side = off.dot(across)
			groove_back = -off.dot(ahead)
		if groove_set and not groove_done:
			# Sparks every tick, a groove laid a metre at a time that lies four
			# seconds, until he swings the axe up out of the stone for his slash.
			var bite := Vector3(at.x, 0.0, at.z) - ahead * groove_back + across * groove_side
			var lifted := iron == Vector3.INF
			if not lifted:
				vfx.burst(&"sparks", bite + Vector3.UP * 0.05, ahead, 1.0)
			if groove_from == Vector3.INF:
				groove_from = bite
			var cut := bite - groove_from
			if cut.length() >= 0.9 or lifted or at.is_equal_approx(last):
				if cut.length() > 0.05:
					vfx.burst(&"groove", groove_from + cut * 0.5, ahead, cut.length() + 0.35, 0.3)
				groove_from = bite
			groove_done = lifted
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
			if footfall > 0 and not axe:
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
	start = _edge(boss, view, -direction, HOP_MOST, AXE_ROOM, HOP_LEAST)
	# Through the Lead Rat and on, though he aims at a knot of its followers
	# short of it: whichever lies further down the lane.
	var reach := from.distance_to(boss.focus)
	var lead: Node3D = boss.lead_rat() if boss.has_method("lead_rat") else null
	if is_instance_valid(lead):
		var off := lead.global_position - from
		off.y = 0.0
		if off.dot(direction) > 0.0 and absf(off.dot(direction.cross(Vector3.UP).normalized())) <= HALF + 1.0:
			reach = maxf(reach, off.dot(direction))
	finish = _edge(boss, view, direction, reach + PAST)
	if (finish - from).dot(direction) < maxf(2.0, from.distance_to(boss.focus) - 0.15):
		return false
	if start.distance_to(finish) < 6.0:
		return false
	# Barbed along its sides, leaning the way he comes (vfx_areas.gd).
	set_meta(&"barbed", true)
	return true


## Marked once he is down at its end, for what is left of the set.
func _show(boss, left: float) -> void:
	marked = true
	mark(boss, HALF, maxf(0.05, left))


func mark(boss, half: float, seconds: float) -> void:
	lane_half_width = half
	arc_dir = direction
	set_meta(&"priority_telegraph", true)
	boss.get_parent().add_child(self)
	global_rotation.y = atan2(direction.x, direction.z)
	_warn(start, seconds)
	activate()


func _edge(boss, view: Rect2, dir: Vector3, most := 32.0, room := 0.65, least := 0.0) -> Vector3:
	var reach := 32.0
	if absf(dir.x) > 0.001:
		reach = minf(reach, ((view.end.x if dir.x > 0 else view.position.x) - from.x) / dir.x)
	if absf(dir.z) > 0.001:
		reach = minf(reach, ((view.end.y if dir.z > 0 else view.position.y) - from.z) / dir.z)
	reach = clampf(maxf(reach - room, minf(least, reach - 0.65)), 0.0, most)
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
			boss.Squares.crush(boss.get_parent(), start, 1.0)
			Impact.land(lead, start, 0.22, direction)
		# Nothing is marked while he is in the air (the user's ask of 2026-12-14).
		if time >= HOP_TO and not marked:
			_show(boss, DRAW - time)
		danger_time_left = maxf(0.01, DRAW - time)
		return
	if not marked:
		_show(boss, 0.05)
	var before := start.lerp(finish, pow(clampf((last - DRAW) / RUN, 0.0, 1.0), 2.5))
	var after := start.lerp(finish, pow(clampf((time - DRAW) / RUN, 0.0, 1.0), 2.5))
	boss.global_position = after
	cross_front(boss, lead, before, after, 1.35, "axe")
	trail.follow(self, lead, start, finish, after, HALF, 0.54, true, _iron(boss, after))
	if last < DRAW + RUN and time >= DRAW + RUN:
		Impact.land(lead, finish, 0.38, direction)


func cross_front(boss, lead: Node3D, before: Vector3, after: Vector3, damage: float, cause: String) -> void:
	var here := nearest(lead)
	_warn(after, 0.01)
	boss.Squares.lane(boss.get_parent(), before, after, lane_half_width)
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


## Where his axe's edge is drawn this moment (executioner_meshes.gd "iron"),
## in the street; Vector3.INF while his drawing does not drag it.
func _iron(boss, at: Vector3) -> Vector3:
	var figure = boss.get(&"figure")
	if figure and figure.block.mesh and figure.block.mesh.has_meta("iron"):
		# The figure stands where he stood last tick; he is at `at` now.
		return at + figure.block.transform * (figure.block.mesh.get_meta("iron") as Vector3)
	return Vector3.INF
