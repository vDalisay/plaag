extends Node3D
## At ward scale repeated shells and fittings share a draw. The original transforms
## still belong to their houses, including the cutaway and a destroyed frontage.

const Figures := preload("res://scripts/modes/endless/crowd_figures.gd")

const AMBIENT := [preload("res://scripts/world/chimney_smoke.gd"),
	preload("res://scripts/world/sway.gd"), preload("res://scripts/world/ripples.gd")]
const WIDE := 36.0
const STRIPES := 4
const STEP := 1.0 / (12.0 * STRIPES)
const PAD := 4.0                 # camera travel between drawings and low shadows

class Copy:
	var part: MeshInstance3D
	var parent: Node3D
	var transform: Transform3D
	var bounds: AABB
	var ground: Rect2

	func update(xf: Transform3D, local_bounds: AABB) -> void:
		transform = xf
		bounds = xf * local_bounds
		ground = Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z).abs().grow(maxf(bounds.end.y, 0.0))

class Batch:
	var copies: Array[Copy] = []
	var draw: MultiMeshInstance3D
	var multimesh: MultiMesh
	var stripe: int
	var capacity := 0
	var written := 0
	var local_bounds: AABB
	var transforms: Array[Transform3D] = []

class Ward:
	var bounds: Rect2
	var scenery: Array[Node3D] = []
	var detail: Array[Node3D] = []
	var ambient: Array[Node3D] = []
	var wide_applied := false
	var seen := true

var _round: Node
var _batches := {}
var _wards := {}
var _residents: Dictionary[Townsperson, String] = {}
var _prune_pending := false
var _wide := false
var _left := 0.0
var _stripe := 0
var _next_stripe := 0
var _shadows: int
var draw_us := 0

func setup(district: Node) -> void:
	_round = district
	_shadows = district._sun.directional_shadow_mode
	for person in get_tree().get_nodes_in_group("townsfolk"):
		_note_resident(person)
	get_tree().node_added.connect(_actor_entered)
	for chunk in district.chunks.values():
		_collect(chunk)
	district.chunk_loaded.connect(func(_at: Vector2i, chunk: Node): _collect(chunk))

func _actor_entered(node: Node) -> void:
	if node is Townsperson:
		node.ready.connect(_note_resident.bind(node), CONNECT_ONE_SHOT)

func _note_resident(node: Node) -> void:
	var person := node as Townsperson
	if not is_instance_valid(person) or person._model == null:
		return
	var role := person._model.root.scene_file_path.get_file().get_basename()
	if role in Figures.ROLES:
		_residents[person] = role
		person.tree_exiting.connect(func(): _residents.erase(person))

## Draw the original trade, pose and Infection in the crowd's existing batch.
## The rig still plays individual strikes, deaths and transitions at any zoom.
func draw_residents(figures: Figures, beat: int) -> void:
	if not _wide:
		return
	var view: Rect2 = _round.crowd.view.grow(2.0)
	for person: Townsperson in _residents:
		var model := person._model
		var role := _residents[person]
		if person.is_dead() or model.player.current_animation not in [&"walk", &"run", &"idle"]:
			_show_rig(model.root, true)
			continue
		var at := person.global_position
		if not person._visual.is_visible_in_tree() or not view.has_point(Vector2(at.x, at.z)):
			_show_rig(model.root, false)
			continue
		var pose := Figures.IDLE
		var phase := beat + floori(model._plague_seed * 6.0)
		match model.player.current_animation:
			&"walk": pose = Figures.WALK + (phase * 2 / 3) % 6
			&"run": pose = Figures.RUN + phase % 6
		var drawn := figures.draw(role, person._visual.global_transform, pose,
			Townsperson.plague_amount(person._infection.value), model._plague_seed)
		_show_rig(model.root, not drawn)

## A batched walk already has its pose. The hidden skeleton and its attachments
## need to advance again as soon as the resident takes an individual action.
func _show_rig(rig: Node3D, shown: bool) -> void:
	var mode := Node.PROCESS_MODE_INHERIT if shown else Node.PROCESS_MODE_DISABLED
	if rig.process_mode != mode:
		rig.process_mode = mode
	rig.visible = shown

func _collect(chunk: Node) -> void:
	# Rigged and wind-driven props keep their own animation. A house still owns
	# its visual transform when its static kit parts join these batches.
	var ward := Ward.new()
	ward.bounds = chunk.bounds
	for child in chunk.get_children():
		if child.get_script() in AMBIENT and child.is_processing():
			ward.ambient.append(child)
		elif String(child.name) in ["Ground_straw", "Ground_scrap"]:
			ward.detail.append(child)
		elif child == chunk.scenery or child is GeometryInstance3D and child.visible:
			ward.scenery.append(child)
	for root in [chunk.scenery] + chunk._houses.map(func(h): return h.root):
		for lamp in root.find_children("*", "OmniLight3D", true, false):
			if lamp.visible:
				ward.detail.append(lamp)
	_wards[chunk] = ward
	for house: Dictionary in chunk._houses:
		_parts(house.root, ward)
	for child in chunk.scenery.get_children():
		if child is Node3D and child.scene_file_path.begins_with("res://Assets/kit/"):
			_parts(child, ward)
		elif child is MeshInstance3D and child.name == &"Yard":
			_register(child)
	chunk.tree_exiting.connect(func(): _wards.erase(chunk))
	chunk.tree_exited.connect(_queue_prune)

func _queue_prune() -> void:
	if not _prune_pending:
		_prune_pending = true
		_prune.call_deferred()

func _prune() -> void:
	_prune_pending = false
	# A small Colony can walk through many wards without ever opening the view.
	for key: Array in _batches.keys():
		var group: Batch = _batches[key]
		for i in range(group.copies.size() - 1, -1, -1):
			if not is_instance_valid(group.copies[i].part) or not group.copies[i].part.is_inside_tree():
				group.copies.remove_at(i)
		if group.copies.is_empty():
			group.draw.queue_free()
			_batches.erase(key)

func _parts(root: Node3D, ward: Ward) -> void:
	if root.get_script() != null:
		return
	if root is MeshInstance3D:
		var part := root as MeshInstance3D
		# A wall torch keeps its flame and iron bracket. At a 45-unit view the
		# two tiny cylinders behind that flame are one or two pixels apiece.
		if part.mesh is CylinderMesh and part.get_child_count() == 0:
			var stick := part.mesh as CylinderMesh
			if maxf(stick.top_radius, stick.bottom_radius) <= 0.07 and stick.height <= 0.65:
				ward.detail.append(part)
		if part.visible and part.get_child_count() == 0 and part.mesh is ArrayMesh and part.skin == null and part.material_overlay == null:
			_register(part)
	for child in root.get_children():
		if child is Node3D:
			_parts(child, ward)

func _register(part: MeshInstance3D) -> void:
	var mesh := part.mesh as ArrayMesh
	var key := [mesh, part.cast_shadow, part.layers]
	for surface in mesh.get_surface_count():
		key.append(Ink.convert_material(part.get_active_material(surface)))
	var group: Batch = _batches.get(key)
	if group == null:
		group = Batch.new()
		group.stripe = _next_stripe
		_next_stripe = (_next_stripe + 1) % STRIPES
		group.local_bounds = mesh.get_aabb()
		group.multimesh = MultiMesh.new()
		group.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		group.draw = MultiMeshInstance3D.new()
		if mesh.get_surface_count() == 1:
			group.multimesh.mesh = mesh
			group.draw.material_override = key[3]
		else:
			var shared := mesh.duplicate() as ArrayMesh
			for surface in shared.get_surface_count():
				shared.surface_set_material(surface, key[3 + surface])
			group.multimesh.mesh = shared
		group.draw.multimesh = group.multimesh
		group.draw.cast_shadow = part.cast_shadow
		group.draw.layers = part.layers
		group.draw.hide()
		add_child(group.draw)
		_batches[key] = group
	var copy := Copy.new()
	copy.part = part
	copy.parent = part.get_parent_node_3d()
	copy.update(part.global_transform, group.local_bounds)
	group.copies.append(copy)

func _process(delta: float) -> void:
	draw_us = 0
	_left -= delta
	if _left > 0.0:
		return
	var steps := mini(STRIPES, 1 + floori(-_left / STEP))
	_left = fposmod(_left, STEP)
	var wide: bool = _round._camera.size >= WIDE
	if wide != _wide:
		_switch(wide)
		steps = STRIPES
	if not wide:
		return
	var started := Time.get_ticks_usec() if _round.profile_frames else 0
	var view: Rect2 = _round.view_rect(PAD + 3.0)
	if _stripe + steps >= STRIPES:
		for ward: Ward in _wards.values():
			var seen := view.intersects(ward.bounds.grow(6.0))
			if ward.wide_applied and seen == ward.seen:
				continue
			ward.seen = seen
			ward.wide_applied = true
			for effect in ward.ambient:
				if effect.visible != seen:
					effect.visible = seen
					effect.set_process(seen)
			for item in ward.scenery:
				if item.visible != seen:
					item.visible = seen
			# Retain the drawn flame. Its domestic pool and the smallest
			# scraps on the ground drop out at this scale.
			for item in ward.detail:
				if is_instance_valid(item) and item.visible:
					item.hide()
					if item is FireLight:
						item.set_process(false)
	# Each piece still follows its house at twelve drawings a second.
	for group: Batch in _batches.values():
		if posmod(group.stripe - _stripe, STRIPES) < steps:
			_draw(group, view)
	_stripe = (_stripe + steps) % STRIPES
	if started:
		draw_us = Time.get_ticks_usec() - started

func _switch(wide: bool) -> void:
	_wide = wide
	_round.second_stage_budget_us = 1000 if wide else 0
	_round._sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if wide else _shadows
	if not wide:
		for person: Townsperson in _residents:
			_show_rig(person._model.root, true)
		for ward: Ward in _wards.values():
			ward.wide_applied = false
			for effect in ward.ambient:
				effect.show()
				effect.set_process(true)
			for item in ward.scenery + ward.detail:
				if is_instance_valid(item):
					item.show()
					if item is FireLight:
						item.set_process(true)
		for group: Batch in _batches.values():
			group.draw.hide()
			for i in group.copies.size():
				if is_instance_valid(group.copies[i].part):
					group.copies[i].part.show()

func _draw(group: Batch, view: Rect2) -> void:
	var count := 0
	var hull := AABB()
	if group.capacity < group.copies.size():
		group.capacity = maxi(8, nearest_po2(group.copies.size()))
		group.multimesh.instance_count = group.capacity
		group.transforms.clear()
		group.transforms.resize(group.capacity)
		group.written = 0
	for i in range(group.copies.size() - 1, -1, -1):
		if not is_instance_valid(group.copies[i].part):
			group.copies.remove_at(i)
			continue
		var copy := group.copies[i]
		var part := copy.part
		if part.visible:
			part.hide()
		if not copy.parent.is_visible_in_tree():
			continue
		var xf := part.global_transform
		# A yard spans an entire cell. Its origin can leave the frame well
		# before the market goods and the eaves at its far end do.
		if xf != copy.transform:
			copy.update(xf, group.local_bounds)
		if view.intersects(copy.ground, true):
			if count >= group.written or group.transforms[count] != xf:
				group.multimesh.set_instance_transform(count, xf)
				group.transforms[count] = xf
			hull = copy.bounds if count == 0 else hull.merge(copy.bounds)
			count += 1
	if count and group.draw.custom_aabb != hull:
		group.draw.custom_aabb = hull
		group.multimesh.custom_aabb = hull
	group.written = maxi(group.written, count)
	if group.multimesh.visible_instance_count != count:
		group.multimesh.visible_instance_count = count
	group.draw.visible = count > 0
