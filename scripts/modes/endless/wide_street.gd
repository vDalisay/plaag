extends Node3D
## At ward scale repeated shells and fittings share a draw. The original transforms
## still belong to their houses, including the cutaway and a destroyed frontage.

const Figures := preload("res://scripts/modes/endless/crowd_figures.gd")

const AMBIENT := [preload("res://scripts/world/chimney_smoke.gd"),
	preload("res://scripts/world/sway.gd"), preload("res://scripts/world/ripples.gd")]
const WIDE := 36.0
const STRIPES := 4
const STEP := 1.0 / (12.0 * STRIPES)
const JOIN_US := 1500            # a loaded ward joins the batches over the next frames
const PAD := 4.0                 # camera travel between drawings and low shadows

class Batch:
	var copies := StreetCopies.new()
	var draw: MultiMeshInstance3D
	var stripe: int

class Ward:
	var bounds: Rect2
	var home: Node3D              # the chunk's scenery; any other root is a house
	var scenery: Array[Node3D] = []
	var detail: Array[Node3D] = []
	var ambient: Array[Node3D] = []
	var wide_applied := false
	var seen := true

class ResidentEntry:
	var person: Townsperson
	var root: Node3D
	var player: AnimationPlayer
	var visual: Node3D
	var inf: InfectionComponent
	var role: String
	var seed_val: float
	var phase_off: int
	var buf: StreetPoseBuffer


var _round: Node
var _batches := {}
var _wards := {}
var _residents: Dictionary[Townsperson, String] = {}
var _res_list: Array[ResidentEntry] = []
var _res_idx: Dictionary[Townsperson, int] = {}
var _pending: Array = []         # [root, ward]: houses and scenery yet to join a batch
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
	_join(0)
	district.chunk_loaded.connect(func(_at: Vector2i, chunk: Node): _collect(chunk))

func _actor_entered(node: Node) -> void:
	if node is Townsperson:
		node.ready.connect(_note_resident.bind(node), CONNECT_ONE_SHOT)

func _note_resident(node: Node) -> void:
	var person := node as Townsperson
	if not is_instance_valid(person) or person._model == null or _res_idx.has(person):
		return
	var role := person._model.root.scene_file_path.get_file().get_basename()
	if role in Figures.ROLES:
		_residents[person] = role
		var entry := ResidentEntry.new()
		entry.person = person
		entry.root = person._model.root
		entry.player = person._model.player
		entry.visual = person._visual
		entry.inf = person._infection
		entry.role = role
		entry.seed_val = person._model._plague_seed
		entry.phase_off = floori(entry.seed_val * 6.0)
		_res_idx[person] = _res_list.size()
		_res_list.append(entry)
		var drop := _drop_resident.bind(person)
		if not person.tree_exiting.is_connected(drop):
			person.tree_exiting.connect(drop)


## Removed in place, so the rest keep the order they came in: the role batches
## fill in that order, and a full batch must turn away the same residents.
func _drop_resident(person: Townsperson) -> void:
	_residents.erase(person)
	var idx: int = _res_idx.get(person, -1)
	if idx < 0:
		return
	_res_idx.erase(person)
	_res_list.remove_at(idx)
	for k in range(idx, _res_list.size()):
		_res_idx[_res_list[k].person] = k

## Draw the original trade, pose and Infection in the crowd's existing batch.
## The rig still plays individual strikes, deaths and transitions at any zoom.
func draw_residents(figures: Figures, beat: int) -> void:
	if not _wide or _res_list.is_empty():
		return
	var view: Rect2 = _round.crowd.view.grow(2.0)
	var now := Run.now_ms()
	var calm := InfectionComponent.calm
	var calm_ms := InfectionComponent.CALM_FLASH_MS
	var buffers: Dictionary = figures._buffers
	for e: ResidentEntry in _res_list:
		var person := e.person
		if person._dead:
			_show_rig(e.root, true)
			continue
		var anim := e.player.current_animation
		if anim != &"walk" and anim != &"run" and anim != &"idle":
			_show_rig(e.root, true)
			continue
		var at := person.global_position
		if not e.visual.is_visible_in_tree() or not view.has_point(Vector2(at.x, at.z)):
			_show_rig(e.root, false)
			continue
		var pose := Figures.IDLE
		var phase := beat + e.phase_off
		if anim == &"walk":
			pose = Figures.WALK + (phase * 2 / 3) % 6
		elif anim == &"run":
			pose = Figures.RUN + phase % 6
		var buf := e.buf
		if buf == null:
			buf = buffers[e.role]
			e.buf = buf
		var inf := e.inf
		var val := inf.value
		var plague := 0.0 if val <= 0.0 else lerpf(0.18, 0.85, smoothstep(0.0, 100.0, val))
		var flash := now - inf.flash_from < (calm_ms if calm else inf.flash_ms)
		var drawn := buf.put(e.visual.global_transform, Color(pose, plague, e.seed_val, 1.0 if flash else 0.0))
		_show_rig(e.root, not drawn)

## A batched walk already has its pose. The hidden skeleton and its attachments
## need to advance again as soon as the resident takes an individual action.
func _show_rig(rig: Node3D, shown: bool) -> void:
	var mode := Node.PROCESS_MODE_INHERIT if shown else Node.PROCESS_MODE_DISABLED
	if rig.process_mode != mode:
		rig.process_mode = mode
	if rig.visible != shown:
		rig.visible = shown

func _collect(chunk: Node) -> void:
	# Rigged and wind-driven props keep their own animation. A house still owns
	# its visual transform when its static kit parts join these batches.
	var ward := Ward.new()
	ward.bounds = chunk.bounds
	ward.home = chunk.scenery
	for child in chunk.get_children():
		if child.get_script() in AMBIENT and child.is_processing():
			ward.ambient.append(child)
		elif String(child.name) in ["Ground_straw", "Ground_scrap"]:
			ward.detail.append(child)
		elif child == chunk.scenery or child is GeometryInstance3D and child.visible:
			ward.scenery.append(child)
	_wards[chunk] = ward
	for house: Dictionary in chunk._houses:
		_pending.append([house.root, ward])
	for child in chunk.scenery.get_children():
		_pending.append([child, ward])
	chunk.tree_exiting.connect(func(): _wards.erase(chunk))
	chunk.tree_exited.connect(_queue_prune)

## Until a piece has joined its batch it simply draws itself.
func _join(budget_us: int) -> void:
	# Zero drains the initial wards while loading. In play bound new roots
	# even on a fast machine. Only live play also observes a time budget.
	var limit := _pending.size() if budget_us == 0 else mini(2, _pending.size())
	var until := Time.get_ticks_usec() + budget_us if budget_us and not Run.pinned else 0
	var done := 0
	while done < limit and (not until or Time.get_ticks_usec() < until):
		var root: Variant = _pending[done][0]
		var ward: Ward = _pending[done][1]
		done += 1
		if not is_instance_valid(root) or not root.is_inside_tree():
			continue
		var started := Time.get_ticks_usec() if PerfCounters.on else 0
		var details := ward.detail.size()
		if root is OmniLight3D and root.visible:
			ward.detail.append(root)
		for lamp in root.find_children("*", "OmniLight3D", true, false):
			if lamp.visible:
				ward.detail.append(lamp)
		if root.get_parent() != ward.home:
			_parts(root, ward)
		elif root is Node3D and root.scene_file_path.begins_with("res://Assets/kit/"):
			_parts(root, ward)
		elif root is MeshInstance3D and root.name == &"Yard":
			_register(root)
		if ward.detail.size() > details:
			ward.wide_applied = false
		if PerfCounters.on:
			PerfCounters.add(&"wide_roots_count", 1)
			if Time.get_ticks_usec() - started > 1000:
				PerfCounters.add(StringName("wide_slow_" + String(root.name).get_slice("@", 0)), Time.get_ticks_usec() - started)
	_pending = _pending.slice(done)

func _queue_prune() -> void:
	if not _prune_pending:
		_prune_pending = true
		_prune.call_deferred()

func _prune() -> void:
	_prune_pending = false
	# A small Colony can walk through many wards without ever opening the view.
	for key: Array in _batches.keys():
		var group: Batch = _batches[key]
		if group.copies.prune():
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
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		group.draw = MultiMeshInstance3D.new()
		if mesh.get_surface_count() == 1:
			multimesh.mesh = mesh
			group.draw.material_override = key[3]
		else:
			# The kit and yards already carry the final inks. Compare every
			# active override and never write one back into the shared mesh.
			var base: ArrayMesh = _round.kit_draw_mesh(mesh)
			var shared := base
			for surface in mesh.get_surface_count():
				if base.surface_get_material(surface) != key[3 + surface]:
					if shared == base:
						var copying := Time.get_ticks_usec() if PerfCounters.on else 0
						shared = base.duplicate() as ArrayMesh
						if PerfCounters.on:
							PerfCounters.add(&"wide_copy", Time.get_ticks_usec() - copying)
					shared.surface_set_material(surface, key[3 + surface])
			multimesh.mesh = shared
		group.draw.multimesh = multimesh
		group.copies.setup(group.draw, mesh.get_aabb())
		group.draw.cast_shadow = part.cast_shadow
		group.draw.layers = part.layers
		group.draw.hide()
		add_child(group.draw)
		_batches[key] = group
	group.copies.add(part)

func _process(delta: float) -> void:
	draw_us = 0
	if _round.light_frame and not _pending.is_empty():
		var joining := Time.get_ticks_usec() if PerfCounters.on else 0
		_join(JOIN_US)
		if PerfCounters.on:
			PerfCounters.add(&"wide_join", Time.get_ticks_usec() - joining)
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
			group.copies.draw(view)
	_stripe = (_stripe + steps) % STRIPES
	if started:
		draw_us = Time.get_ticks_usec() - started
		PerfCounters.add(&"wide_draw", draw_us)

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
			group.copies.release()
