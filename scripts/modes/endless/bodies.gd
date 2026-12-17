extends Node3D
## The Crowd's dead. Each body lies flat and bled pale, so the black Colony reads
## on top of it, stands in the body field the rats climb over, and after a while
## sinks into its own stain: at once when it is gnawed clean. The batches are
## those of crowd_figures.gd; everything steps at 12 fps and is capped.

const Figures := preload("res://scripts/modes/endless/crowd_figures.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")

const KEEP := Vector2(90.0, 98.0)   # how long a body lies
const SINK := 2.6                   # how long it takes to go under
const AHEAD := 18                   # bodies sent under early when a trade's batch is full
const STEP := 1.0 / 12.0
const BLED := 0.88
const CROWDED := 2.4               # this deep already: the next body on top goes under soon
const STACK := 0.11
const PALE := Color(0.90, 0.85, 0.74)
const GORE_PER_SECOND := 14.0

class Body extends StreetBody:
	pass

## Bled pale meshes and lying-pose halves cached per role across Runs in one session.
## Body materials are never mutated during play (Drowned God's wet() only touches _live).
static var _pale_cache := {}        # role -> {"mesh": ArrayMesh, "middle": Array}

var figures: Figures
var stains: Node3D
var colony: Colony
var lying := 0
var _batches := {}                  # role -> Array[Body]
var _next := {}
var _end: Dictionary[String, int] = {}     # exclusive high-water slot in each ring
var _uploads: Dictionary[String, StreetPoseBuffer] = {}
var _middle := {}                   # role -> [Vector3, Vector3]: the two halves of the lying pose
var last_middle := Vector3.ZERO
var last_along := Vector3.ZERO
var has_last_middle := false
var _left := 0.0
var _gore := 0.0
var death_queue: StreetDeathQueue


func bind_death_queue(dq: StreetDeathQueue) -> void:
	death_queue = dq
	for role: String in _batches:
		var halves: Array = _middle[role]
		death_queue.register_body_role(role, _batches[role], halves[0], halves[1])


static func clear_cache() -> void:
	_pale_cache.clear()


func setup(of: Figures, stain: Node3D, rats: Colony) -> void:
	figures = of
	stains = stain
	colony = rats
	for role: String in figures._bodies:
		_end[role] = 0
		if figures._bodies[role].mesh != null:
			_prepare(role)


func lay(role: String, xf: Transform3D, seed_value: float, meal: Node3D = null) -> void:
	if death_queue and death_queue.can_rest_native():
		death_queue.rest_script(role, xf, seed_value, meal, false)
		death_queue.sync_counters()
		var halves: Array = _middle[role]
		var head := xf * (halves[0] as Vector3)
		var feet := xf * (halves[1] as Vector3)
		last_middle = (head + feet) * 0.5
		last_along = feet - head
		has_last_middle = true
		return
	if not _batches.has(role):
		_prepare(role)
	var list: Array = _batches[role]
	var n: int = _next[role]
	_next[role] = (n + 1) % list.size()
	_end[role] = maxi(_end[role], n + 1)
	var body: Body = list[n]
	if body.lies:
		_lift(body)
	var life := lerpf(KEEP.x, KEEP.y, fposmod(seed_value * 7.31, 1.0))
	var going := SINK
	# Compute the two supports just once. Remove the old stamp before
	# sampling the new lift, then add the new halves in the same order.
	var halves: Array = _middle[role]
	var head := xf * (halves[0] as Vector3)
	var feet := xf * (halves[1] as Vector3)
	var deep: float = colony.body_field.depth(head) if colony.body_field else 0.0
	if deep > CROWDED:
		life = 2.5 + 2.0 * fposmod(seed_value * 3.1, 1.0)
		going = 1.4
	body.place(xf, life, going, minf(deep, CROWDED) * STACK, seed_value,
			Color(Figures.LYING, 0.12, seed_value, 0.0), meal, head, feet)
	if colony.body_field:
		colony.body_field.stamp_pair(head, feet, 1.0)
	lying += 1
	var middle := (head + feet) * 0.5
	last_middle = middle
	last_along = feet - head
	has_last_middle = true
	if is_instance_valid(meal):
		meal.position = Vector3(middle.x, 0.0, middle.z)
	figures.total_bodies += 1
	stains.add(middle, seed_value, 1.15)
	# The batch comes round: whoever it takes next goes under in time.
	var next: Body = list[(n + AHEAD) % list.size()]
	if next.lies and next.age < next.until:
		next.until = next.age
		next.going = 0.9


## Open Wide pulls the same body and its two climbable halves home.
func draw_meal(meal: Node3D, at: Vector3) -> void:
	var move := at - meal.global_position
	for list: Array in _batches.values():
		for body: Body in list:
			if not body.lies or body.meal != meal or body.generation != meal.generation:
				continue
			body.xf.origin += move
			body.dirty = true
			for i in body.halves.size():
				if colony.body_field:
					colony.body_field.stamp(body.halves[i], -1.0)
				body.halves[i] += move
				if colony.body_field:
					colony.body_field.stamp(body.halves[i], 1.0)
			return


func _process(delta: float) -> void:
	_left -= delta
	_gore = minf(4.0, _gore + GORE_PER_SECOND * delta)
	if _left > 0.0 or colony == null:
		return
	_left = STEP
	var lead := colony.lead if is_instance_valid(colony.lead) else null
	var eaten: Variant = lead.get("feeding_corpse") if lead else null
	var before := Time.get_ticks_usec() if PerfCounters.on else 0
	var view: Rect2 = get_parent().view.grow(3.0)
	# Preserve the original role order even if death first requests a role.
	for role: String in _end:
		var end := _end[role]
		if end == 0:
			continue
		var mm: MultiMesh = figures._bodies[role]
		var list: Array = _batches[role]
		var upload := _uploads[role]
		_end[role] = StreetBody.advance(list, end, upload, view, self, lead,
			eaten if is_instance_valid(eaten) else null, colony.sim)
		if death_queue:
			death_queue.set_body_end(role, _end[role])
		# StreetPoseBuffer compares rows and calls set_buffer only on change.
		figures.show_count(mm, upload.flush())
	if PerfCounters.on:
		PerfCounters.add(&"bodies_us", Time.get_ticks_usec() - before)
		PerfCounters.add(&"body_frames", 1000)


func _eaten(body: Body) -> void:
	var at := _mid(body)
	Vfx.play(get_tree(), &"gnawed", at, Vector3.ZERO, 1.1)
	stains.add(at, body.seed + 0.31, 1.55)


func _gnaw(body: Body, progress: float) -> void:
	if body.wear == 0.0:
		stains.add(_mid(body), body.seed + 0.17, 1.2)
	body.wear = maxf(body.wear, progress)
	if _gore >= 1.0 and fposmod(body.age + body.seed, 0.42) < STEP:
		_gore -= 1.0
		Vfx.play(get_tree(), &"gore", _mid(body), Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU), 0.75)


func _mid(body: Body) -> Vector3:
	return (body.halves[0] + body.halves[1]) * 0.5


func _lift(body: Body) -> void:
	body.lies = false
	body.meal = null
	lying -= 1
	if colony.body_field and body.halves.size() == 2:
		colony.body_field.stamp_pair(body.halves[0], body.halves[1], -1.0)
	elif colony.body_field:
		for at in body.halves:
			colony.body_field.stamp(at, -1.0)


## A role's first death: its batch gets a bled copy of the mesh, and the lying
## pose says where the two halves of a body are.
func _prepare(role: String) -> void:
	figures.ensure_role(role)
	var mm: MultiMesh = figures._bodies[role]
	if _pale_cache.has(role):
		var cached: Dictionary = _pale_cache[role]
		mm.mesh = cached["mesh"] as ArrayMesh
		_middle[role] = (cached["middle"] as Array).duplicate()
	else:
		var mesh := mm.mesh as ArrayMesh
		var arrays := mesh.surface_get_arrays(0)
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		for i in colors.size():
			var c := colors[i]
			var bled := c.lerp(PALE, BLED)
			colors[i] = Color(bled.r, bled.g, bled.b, c.a)
		arrays[Mesh.ARRAY_COLOR] = colors
		var pale := ArrayMesh.new()
		pale.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], figures.pose_lods[role])
		pale.custom_aabb = mesh.custom_aabb
		# Bled dry: fewer lines than the living, so a heap is a pale mass and not a knot of ink.
		var material := (mesh.surface_get_material(0) as ShaderMaterial).duplicate() as ShaderMaterial
		for setting: Array in [["line_ink", 0.16], ["hatch_strength", 0.14], ["mid_hatch", 0.0], ["shade_tone", 1.0], ["mottle", 0.02]]:
			material.set_shader_parameter(setting[0], setting[1])
		pale.surface_set_material(0, material)
		mm.mesh = pale
		# The original baked vertices are already on the CPU. Sampling the pose
		# texture back from the GPU would stall the first death of every trade.
		var points: PackedVector2Array = figures.lying_points[role]
		var middle := Vector2.ZERO
		for point in points:
			middle += point
		middle /= maxf(1.0, points.size())
		var xx := 0.0
		var zz := 0.0
		var xz := 0.0
		for point in points:
			var d := point - middle
			xx += d.x * d.x
			zz += d.y * d.y
			xz += d.x * d.y
		var turn := 0.5 * atan2(2.0 * xz, xx - zz)
		var along := Vector3(cos(turn), 0.0, sin(turn)) * 0.45
		var centre := Vector3(middle.x, 0.0, middle.y)
		var halves: Array = [centre - along, centre + along]
		_middle[role] = halves.duplicate()
		_pale_cache[role] = {"mesh": pale, "middle": halves}
	var upload := StreetPoseBuffer.new()
	upload.setup(mm)
	_uploads[role] = upload
	var list: Array[Body] = []
	for i in mm.instance_count:
		list.append(Body.new())
	_batches[role] = list
	_next[role] = 0
	_end[role] = 0
	if death_queue:
		var h: Array = _middle[role]
		death_queue.register_body_role(role, list, h[0], h[1])
