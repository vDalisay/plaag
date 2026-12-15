extends Node3D
## The Crowd's dead. Each body lies flat and bled pale, so the black Colony reads
## on top of it, stands in the body field the rats climb over, and after a while
## sinks into its own stain: at once when it is gnawed clean. The batches are
## those of crowd_figures.gd; everything steps at 12 fps and is capped.

const Figures := preload("res://scripts/modes/endless/crowd_figures.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")

const KEEP := Vector2(90.0, 98.0)   # how long a body lies
const SINK := 2.6                   # how long it takes to go under
const GNAW := 0.5                   # the last of an eaten one
const AHEAD := 18                   # bodies sent under early when a trade's batch is full
const FLAT := 0.40
const STEP := 1.0 / 12.0
const BLED := 0.88
const CROWDED := 2.4               # this deep already: the next body on top goes under soon
const STACK := 0.11
const PALE := Color(0.90, 0.85, 0.74)
const GORE_PER_SECOND := 14.0

class Body:
	var xf: Transform3D
	var age := 0.0
	var until := 0.0
	var going := 0.0                # how fast it goes under once its time is up
	var gone := 0.0
	var lift := 0.0
	var wear := 0.0
	var seed := 0.0
	var lies := false
	var dirty := true
	var drawn: Transform3D
	var custom: Color
	var generation := 0
	var meal: Node3D
	var halves: Array[Vector3] = []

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
var _left := 0.0
var _gore := 0.0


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
	if not _batches.has(role):
		_prepare(role)
	var list: Array = _batches[role]
	var n: int = _next[role]
	_next[role] = (n + 1) % list.size()
	_end[role] = maxi(_end[role], n + 1)
	var body: Body = list[n]
	if body.lies:
		_lift(body)
	body.xf = xf
	body.age = 0.0
	body.until = lerpf(KEEP.x, KEEP.y, fposmod(seed_value * 7.31, 1.0))
	body.going = SINK
	# One body lies over another, not through it; a heap never gets deeper than a few.
	var deep: float = colony.body_field.depth(xf * (_middle[role][0] as Vector3)) if colony.body_field else 0.0
	body.lift = minf(deep, CROWDED) * STACK
	if deep > CROWDED:
		body.until = 2.5 + 2.0 * fposmod(seed_value * 3.1, 1.0)
		body.going = 1.4
	body.gone = 0.0
	body.wear = 0.0
	body.seed = seed_value
	body.custom = Color(Figures.LYING, 0.12, seed_value, 0.0)
	body.lies = true
	body.dirty = true
	body.meal = meal
	body.generation = meal.generation if meal else 0
	body.halves.clear()
	for half: Vector3 in _middle[role]:
		var at := xf * half
		body.halves.append(at)
		if colony.body_field:
			colony.body_field.stamp(at, 1.0)
	lying += 1
	if is_instance_valid(meal):
		var mid: Vector3 = (body.halves[0] + body.halves[1]) * 0.5
		meal.position = Vector3(mid.x, 0.0, mid.z)
	figures.total_bodies += 1
	var middle: Vector3 = (body.halves[0] + body.halves[1]) * 0.5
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
	var eaten: Node = colony.lead.get("feeding_corpse") if is_instance_valid(colony.lead) else null
	var view: Rect2 = get_parent().view.grow(3.0)
	# Preserve the original role order even if death first requests a role.
	for role: String in _end:
		var end := _end[role]
		if end == 0:
			continue
		var mm: MultiMesh = figures._bodies[role]
		var list: Array = _batches[role]
		var upload := _uploads[role]
		upload.begin()
		var last := 0
		for index in end:
			var body: Body = list[index]
			if not body.lies:
				continue
			body.age += STEP
			if body.meal != null:
				_gnaw(body, eaten)
			if body.age >= body.until:
				body.gone = minf(1.0, (body.age - body.until) / body.going)
				if body.gone >= 1.0:
					_lift(body)
					continue
			last = index + 1
			if not view.has_point(Vector2(body.xf.origin.x, body.xf.origin.z)):
				continue
			if body.dirty or body.wear > 0.0 or body.gone > 0.0:
				body.drawn = _transform(body)
				body.dirty = false
			upload.put(body.drawn, body.custom)
		_end[role] = last
		# StreetPoseBuffer compares rows and calls set_buffer only on change.
		figures.show_count(mm, upload.flush())


## Rats at a body: it shakes, wears down, bleeds, and is gone when they are done.
func _gnaw(body: Body, eaten: Node) -> void:
	if not is_instance_valid(body.meal) or body.meal.generation != body.generation:
		body.meal = null
		return
	if body.meal.get("eaten"):
		body.meal = null
		body.until = body.age
		body.going = GNAW
		var at := _mid(body)
		Vfx.play(get_tree(), &"gnawed", at, Vector3.ZERO, 1.1)
		stains.add(at, body.seed + 0.31, 1.55)
		return
	if not body.meal.is_in_group("corpses"):
		body.meal = null
		return
	var progress: float = colony.sim.feed_progress(body.meal.get_instance_id()) if colony.sim else 0.0
	if eaten == body.meal:
		progress = maxf(progress, float(colony.lead.call("meal_progress")))
	if progress <= 0.0:
		return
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
	if colony.body_field:
		for at in body.halves:
			colony.body_field.stamp(at, -1.0)


func _transform(body: Body) -> Transform3D:
	var wide := (1.0 - 0.24 * body.wear) * (1.0 - 0.45 * body.gone)
	var high := FLAT * (1.0 - 0.35 * body.wear) * (1.0 - body.gone)
	var mid := _mid(body)
	var basis := Basis(body.xf.basis.x * wide, body.xf.basis.y * maxf(high, 0.02), body.xf.basis.z * wide)
	var at := mid + (body.xf.origin - mid) * wide
	at.y = body.xf.origin.y + body.lift * (1.0 - body.gone) - 0.10 * body.gone
	if body.wear > 0.0 and body.gone == 0.0:
		var shake := floorf(body.age * 12.0) * 2.4 + body.seed * 9.0
		at += Vector3(sin(shake), 0.0, cos(shake * 1.7)) * 0.07
	return Transform3D(basis, at)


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
