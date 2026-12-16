extends "res://scripts/modes/endless/bosses/pits_hunt.gd"
## Moving blows and the ground they leave. The same zone goes from warning
## to fire. Its clock survives a Ward, exhaustion and the end of the swing.
const Light := preload("res://scripts/modes/endless/church/light.gd")
const Lane := preload("res://scripts/modes/endless/bosses/charge_lane.gd")
const BURN_TICK := 0.15

class Fire:
	var area: DangerZone
	var left: float
	var dwell := 0.0
	var lit := 0.0
	var points := PackedVector3Array()
	var patch: Light.Patch
	var tokens: Array[Node3D] = []

	func retire() -> void:
		if patch:
			patch.close()
		for token in tokens:
			token.queue_free()
		area.retire()

var fires: Array[Fire] = []
var _burn_in := 0.0
var passed := false


## The token block already carries its own lean. Face the whole token
## along the street, leaving the lean and life size on the child.
func ground_token(key: String, at: Vector3, dir: Vector3) -> Marks.Token:
	var token := Marks.token(self, key, 1.0)
	token.global_transform = Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.z)), at)
	return token


func strip(start: Vector3, end: Vector3, half: float, seconds: float) -> Lane:
	var lane := Lane.new()
	lane.start = flat(start)
	lane.finish = flat(end)
	lane.direction = (lane.finish - lane.start).normalized()
	lane.mark(self, half, seconds)
	return lane


func sweep(lead: Node3D, mark: DangerZone) -> void:
	smash(mark)
	if colony:
		colony.kill_followers_in_arc(mark.danger_center, mark.arc_dir, mark.danger_radius, mark.arc_half, mark.arc_feet)
	if lead and mark.danger_contains(lead.global_position):
		lead.hit(1.0, mark.danger_center, kind, self)
	land(lead, mark.danger_center + mark.arc_dir * mark.danger_radius * 0.6, 0.42, mark.arc_dir)


## The existing charge test interpolates the Lead's movement through the
## front and shortens the warning to the part that has yet to hit.
func cross_lane(lead: Node3D, lane: Lane, from: float, to: float) -> void:
	if from <= 0.0:
		lane.last_lead = lane.nearest(lead)
	lane.hit = passed
	lane.cross_front(self, lead, lane.start.lerp(lane.finish, from), lane.start.lerp(lane.finish, to), 1.0, kind)
	passed = lane.hit


func strike_lane(lead: Node3D, lane: Lane) -> void:
	smash(lane)
	if colony:
		colony.kill_followers_in_lane(lane.start, lane.finish, lane.lane_half_width)
	if lane.danger_contains(lead.global_position):
		lead.hit(1.0, lane.start, kind, self)


func ignite(mark: DangerZone, seconds := 8.0) -> Fire:
	var fire := Fire.new()
	fire.area = mark
	fire.left = seconds
	mark.danger_time_left = -1.0
	var light := _light_mgr()
	if mark is Lane:
		if light:
			fire.patch = light.open(Light.LANE, mark.start, mark.direction, Vector2(mark.danger_radius * 2.0, mark.lane_half_width))
		var steps := ceili(mark.start.distance_to(mark.finish))
		for i in steps:
			fire.points.append(mark.start.lerp(mark.finish, (i + 0.5) / steps))
	elif mark.arc_half > 0.0:
		if light:
			fire.patch = light.open(Light.CONE, mark.danger_center, mark.arc_dir, Vector2(mark.danger_radius, mark.arc_half))
			fire.patch.hole(0.0)
		for i in 12:
			var dir := mark.arc_dir.rotated(Vector3.UP, lerpf(-mark.arc_half, mark.arc_half, i / 11.0))
			fire.points.append(mark.danger_center + dir * (mark.danger_radius - 0.5))
	elif not mark is HarbourMark:
		if light:
			fire.patch = light.open(Light.ROUND, mark.danger_center, Vector3.RIGHT, Vector2(mark.danger_radius, 0.0))
		fire.points.append(mark.danger_center)
	if fire.patch:
		fire.patch.cut().burn()
		if fire.patch.ink:
			mark.set_meta(&"own_mark", true)
	fires.append(fire)
	return fire


func _burns(p: Vector3) -> bool:
	for fire in fires:
		if fire.lit >= 0.25 and fire.area.danger_contains(p):
			return true
	return false


func _step_fire(delta: float, lead: Node3D) -> void:
	_burn_in -= delta
	for i in range(fires.size() - 1, -1, -1):
		var fire := fires[i]
		fire.left -= delta
		if fire.left <= 0.00001:
			fire.retire()
			fires.remove_at(i)
			continue
		fire.lit += delta
		if lead and fire.area.danger_contains(lead.global_position):
			if fire.dwell <= 0.25 and fire.dwell + delta > 0.25:
				lead.hit(2.0, fire.area.danger_center, "fire", self)
			fire.dwell += delta
		else:
			fire.dwell = 0.0
		if _burn_in <= 0.0 and figure:
			for p in fire.points:
				if fire.area.danger_contains(p):
					Vfx.play(get_tree(), &"enemy_flame", p, Vector3.UP, 0.85)
	if _burn_in > 0.0 or fires.is_empty():
		return
	_burn_in = BURN_TICK
	# One Colony pass for the union, even over overlapping lines.
	if colony and colony.sim and colony.sim.rat_count():
		var sim := colony.sim
		var hurt := false
		for id in sim.rat_ids():
			if sim.rat_state(id) < ColonySim.STATE_FUNNEL_IN and _burns(sim.rat_position(id)):
				sim.damage_rat(id, 3.0 * BURN_TICK)
				hurt = true
		if hurt:
			colony.settle()


func _physics_process(delta: float) -> void:
	if not fires.is_empty() and not held():
		_step_fire(delta, lead_rat())
	super(delta)


func _clear_fires() -> void:
	for fire in fires:
		fire.retire()
	fires.clear()


func _on_beaten() -> void:
	_clear_fires()
	super()


func _exit_tree() -> void:
	_clear_fires()
	super()


func _lead_heading(lead: Node3D) -> Vector3:
	if lead != null and is_instance_valid(lead):
		var v: Variant = lead.get("velocity")
		if v is Vector3:
			var flat_v := Vector3((v as Vector3).x, 0.0, (v as Vector3).z)
			if flat_v.length_squared() > 0.25:
				return flat_v.normalized()
	var to_lead := flat(lead.global_position - global_position) if lead != null else heading
	return to_lead.normalized() if to_lead.length_squared() > 0.01 else Vector3.RIGHT


func _light_mgr() -> Light:
	var parent_node := get_parent()
	if parent_node != null:
		var church: Variant = parent_node.get("church")
		if church != null and is_instance_valid(church):
			var lm: Variant = church.get("light")
			if lm is Light:
				return lm as Light
	return null


func _make_blocker(at: Vector3, axis: Vector3, length: float, half: float) -> Dictionary:
	var xf := Transform3D(Basis(axis, Vector3.UP, axis.cross(Vector3.UP)), flat(at))
	return {"xf": xf, "half": Vector2(length * 0.5, half)}


func _barrier(blocker: Dictionary) -> StaticBody3D:
	var length: float = blocker.half.x * 2.0
	var half: float = blocker.half.y
	var xf: Transform3D = blocker.xf
	var span := xf.basis.x * (length * 0.5)
	Squares.lane(get_parent(), xf.origin - span, xf.origin + span, half)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(length, 2.2, half * 2.0)
	shape.shape = box
	body.add_child(shape)
	body.top_level = true
	add_child(body)
	body.global_transform = xf.translated(Vector3.UP)
	return body
