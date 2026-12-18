extends "res://scripts/game/district.gd"

const Chunk := preload("res://scripts/town/chunk.gd")
signal chunk_loaded(coordinate: Vector2i, chunk: Node3D)
signal chunk_unloading(coordinate: Vector2i, chunk: Node3D)

## Character and town kit GLB PackedScenes kept resident across Runs in one session
## so leaving to the title or Nest never evicts and reloads them from disk.
static var _warm_kit: Array[PackedScene] = []
static var _kit_inks: Array[Material] = []
static var _kit_draws: Dictionary[ArrayMesh, ArrayMesh] = {}

@export var round_title := ""
var warm_scenes: Array[PackedScene] = []
var _glbs_ms := 0
var _glbs_cached := false
var _chunks_ms := 0


static func clear_warm_kit() -> void:
	_warm_kit.clear()
	_kit_inks.clear()
	_kit_draws.clear()


# WideStreet's MultiMeshes need their materials on the mesh. Keep one
# converted copy of each multi-surface building with the loaded kit.
func kit_draw_mesh(mesh: ArrayMesh) -> ArrayMesh:
	return _kit_draws.get(mesh, mesh)


# Ink's conversion cache is weak. Keep only the reusable kit materials warm,
# never a street's procedural materials or a mutable instance override.
static func _keep_inks(packed: PackedScene) -> void:
	var state := packed.get_state()
	for i in state.get_node_count():
		if state.get_node_type(i) != &"MeshInstance3D":
			continue
		for j in state.get_node_property_count(i):
			if state.get_node_property_name(i, j) != &"mesh":
				continue
			var mesh := state.get_node_property_value(i, j) as Mesh
			if not mesh:
				continue
			var building: ArrayMesh
			if mesh.get_surface_count() > 1 and mesh.resource_path.begins_with("res://Assets/kit/buildings/"):
				building = mesh as ArrayMesh
			if building and _kit_draws.has(building):
				continue
			var shared := mesh
			var is_kit_prop := mesh.resource_path.begins_with("res://Assets/kit/props/")
			var prop_am := mesh as ArrayMesh if is_kit_prop else null
			for surface in mesh.get_surface_count():
				if is_kit_prop and (prop_am == null or prop_am.surface_get_primitive_type(surface) == Mesh.PRIMITIVE_TRIANGLES):
					MeshBatcher.part_arrays(mesh, surface)
				var source := mesh.surface_get_material(surface)
				if not source is BaseMaterial3D or Ink.surface_of(source.resource_name) == &"Water":
					continue
				var ink := Ink.convert_material(source)
				if ink == source:
					continue
				if not _kit_inks.has(ink):
					_kit_inks.append(ink)
				if building:
					if shared == mesh:
						shared = mesh.duplicate() as ArrayMesh
					shared.surface_set_material(surface, ink)
			if shared != mesh:
				_kit_draws[building] = shared as ArrayMesh


var chunks := {}
var pending: Array[Vector2i] = []
var build_stage := 0
var active: Chunk
var streaming := false
var second_stage_budget_us := 0   # zero allows both visible build stages unconditionally
var world_seed: int
var themes: Array
var centre := Vector2i.MAX
var worker := Thread.new()
# A pinned street has a fixed publication frame. Its immutable regions are
# available several resident stages earlier. Never publish on worker timing.
var _ahead: Array[NavField] = []
var _ahead_bounds: Rect2
var retired: Array[Node3D] = []
var _shells: Array[Node3D] = []
var dirty := false
var needs_field := false
var look_left := 0.0
var _index_wait := false
var light_frame := true         # this frame may build: no physics step shares it
var _last_tick := 0
var _held_frames := 0
var _spare := false
## Metres past the picture that must stand already, further along the Lead
## Rat's way, and that a street may stay once it has been built.
const LOAD_MARGIN := 10.0
const LOAD_AHEAD := 20.0
const KEEP_MARGIN := 18.0
const REST_MARGIN := 12.0      # further from the picture than this, people rest


func _ready() -> void:
	_apply_district_def()
	visual_stage = _read_stage()
	_setup_light()
	_k = Props.new(layout_seed)
	_collision = StaticBody3D.new()
	add_child(_collision)
	configure_town()
	_apply_run_stats()
	_add_round_director()
	_add_hud()
	_parse_debug_args()
	_spawner.district = self
	_spawner.person_scene = load(TOWNSPERSON_SCENE)
	_spawner.container = self
	_index_wait = true
	var t_chunks := Time.get_ticks_msec()
	while not pending.is_empty():
		_begin_chunk(pending.pop_front())
		while active:
			_advance_chunk()
			LoadingScreen.pump()   # the loading screen's ring, while a run sets itself up
	_index_wait = false
	_index_chunks()
	_colony.install_nav(_bake(bounds, _regions()))
	_chunks_ms = Time.get_ticks_msec() - t_chunks


func configure_town() -> void:
	pass


func bounded_build(zone_seed: int, size: Vector2i, theme_list: Array) -> void:
	world_seed = zone_seed
	themes = theme_list
	var first := -(size / 2)
	bounds = Rect2(Vector2(first * Chunk.SIZE) - Vector2.ONE * Chunk.SIZE / 2, Vector2(size * Chunk.SIZE))
	for z in size.y:
		for x in size.x:
			pending.append(first + Vector2i(x, z))
	_add_bounds()


func streaming_build(town_seed: int, theme_list: Array) -> void:
	streaming = true
	var t_glbs := Time.get_ticks_msec()
	if district_def:
		warm_scenes.append(district_def.exterminator_packed())
	_glbs_cached = not _warm_kit.is_empty()
	if _warm_kit.is_empty():
		# Character variants are selected at spawn. Hold their PackedScenes so
		# unloading the last resident of one trade never evicts its source data.
		for variants: Array in Townsperson.ROLE_MODELS.values():
			for trade: String in variants:
				var path := "res://Assets/characters/%s/%s.glb" % [trade, trade]
				if ResourceLoader.exists(path):
					var packed := load(path) as PackedScene
					if packed != null:
						_warm_kit.append(packed)
						_keep_inks(packed)
					LoadingScreen.pump()
		for folder: String in ["buildings", "props"]:
			var directory := KIT + folder + "/"
			for file in ResourceLoader.list_directory(directory):
				if file.ends_with(".glb"):
					var packed := load(directory + file) as PackedScene
					if packed != null:
						_warm_kit.append(packed)
						_keep_inks(packed)
					LoadingScreen.pump()
	else:
		LoadingScreen.pump()
	warm_scenes.append_array(_warm_kit)
	_glbs_ms = Time.get_ticks_msec() - t_glbs
	world_seed = town_seed
	themes = theme_list
	bounds = Rect2(Vector2.ONE * -1.5 * Chunk.SIZE, Vector2.ONE * 3 * Chunk.SIZE)
	_camera.set("bounds", Rect2(Vector2.ONE * -1e6, Vector2.ONE * 2e6))
	_camera.call("snap")
	if "riverside" in themes:
		Chunk.warm_canal()
	_schedule(Vector2i.ZERO)


## The cells wanted round the ground the camera can show, with the Lead Rat's
## heading well ahead of it, nearest first. Streets are kept until they are far
## behind, so a walk back and forth over one corner builds nothing twice.
func _schedule(cell: Vector2i) -> void:
	centre = cell
	var want := view_rect(LOAD_MARGIN)
	var velocity: Vector3 = _rat.velocity
	var ahead := Vector2(velocity.x, velocity.z).limit_length(1.0) * LOAD_AHEAD
	want = want.merge(Rect2(want.position + ahead, want.size))
	want = want.merge(Rect2(Vector2(cell * Chunk.SIZE), Vector2.ZERO).grow(Chunk.SIZE))
	pending.clear()
	var first := coordinate_at(Vector3(want.position.x, 0, want.position.y))
	var last := coordinate_at(Vector3(want.end.x, 0, want.end.y))
	for z in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var at := Vector2i(x, z)
			if not chunks.has(at) and (not active or active.coordinate != at):
				pending.append(at)
	var here := Vector2(_rat.position.x, _rat.position.z) + ahead * 0.6
	pending.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return here.distance_squared_to(Vector2(a * Chunk.SIZE)) < here.distance_squared_to(Vector2(b * Chunk.SIZE)))
	var keep := view_rect(KEEP_MARGIN).merge(want).grow(Chunk.SIZE * 0.5)
	for at: Vector2i in chunks.keys():
		if not keep.has_point(Vector2(at * Chunk.SIZE)) and maxi(absi(at.x - cell.x), absi(at.y - cell.y)) > 1:
			chunk_unloading.emit(at, chunks[at])
			retired.append(chunks[at])
			chunks.erase(at)
			dirty = true


## Whoever is well out of the picture and has no quarrel stands still until the
## camera comes their way: they cost nothing meanwhile.
func _rest_far() -> void:
	var awake := view_rect(REST_MARGIN)
	for node: Node in get_tree().get_nodes_in_group("townsfolk"):
		var p := node as Townsperson
		if p == null or p.is_dead():
			continue
		var rests := not awake.has_point(Vector2(p.position.x, p.position.z)) and p._mode == Townsperson.Mode.WANDER and not p.always_fight and not p._infection.is_infected()
		p.process_mode = Node.PROCESS_MODE_DISABLED if rests else Node.PROCESS_MODE_INHERIT


func _begin_chunk(at: Vector2i) -> void:
	build_stage = 0
	active = _new_chunk()
	add_child(active)
	active.visual_stage = visual_stage
	active.begin(at, world_seed, themes_at(at))
	if streaming and at == Vector2i.ZERO:
		active.warm_merchant_front()


## The street to build next: the town's, or an Area's own (round.gd).
func _new_chunk() -> Chunk:
	return Chunk.new()


## Override for Zone themes or deterministic Landmark spacing.
func themes_at(_coordinate: Vector2i) -> Array:
	return themes


func _advance_chunk() -> void:
	var houses := active.house_count()
	if build_stage < houses:
		active.build_house(build_stage)
		if build_stage + 1 == houses and active.get_script() == Chunk and streaming and not _index_wait and not OS.has_feature("web"):
			active.prepare_ground()
	elif build_stage == houses:
		active.dress_ground()
	elif build_stage == houses + 1:
		active.pave()
	elif build_stage == houses + 2:
		active.furnish()
	elif build_stage == houses + 3:
		# The first streets stand before the Round starts; later ones wait their turn.
		if not active.scenery_joined(not streaming or _index_wait or Run.pinned):
			return
		active.place_scenery()
	elif build_stage == houses + 4:
		active.stock()
		if streaming and not _index_wait and not dirty and Run.pinned and not OS.has_feature("web") and not worker.is_started():
			_ahead = _regions()
			_ahead.append(active.region)
			_ahead_bounds = bounds.merge(active.bounds)
			if worker.start(_bake.bind(_ahead_bounds, _ahead)) != OK:
				_ahead = []
	elif build_stage == houses + 5:
		if houses == 0:
			# A street with no house (the Countryside's Hanged King's lea): nobody lives there.
			_finish_chunk()
		else:
			_add_wanderer()
	else:
		var slot := build_stage - houses - 6
		var h: House = active._houses[slot]["house"]
		h.index = hash([active.coordinate, slot])
		_spawn_resident(_spawner.person_scene, active, h, active.chunk_seed + slot + 1, active.bounds)
		if slot + 1 == houses:
			_finish_chunk()
	build_stage += 1


func _add_wanderer() -> void:
	var h: House = active._houses[0]["house"]
	var p := _spawner.person_scene.instantiate() as Townsperson
	p.position = active.wander_spot()
	p.wander_bounds = active.bounds.grow(4.0)
	if not streaming:
		p.wander_bounds = p.wander_bounds.intersection(bounds.grow(-1.0))
	p.rng_seed = active.chunk_seed
	p.home = h
	active.add_child(p)
	h.add_resident(p)


func _finish_chunk() -> void:
	var at := active.coordinate
	chunks[at] = active
	chunk_loaded.emit(at, active)
	active = null
	dirty = true
	fit_canals(at)


## A riverside street's canal runs on into the street east or west of it when
## that street is riverside too, faces the same way and keeps its canal; else
## it ends at its cut stone. A street not built yet is judged by the dice it
## will be built with, so nothing changes when it comes, unless it comes as
## something else (a rite's yard) or a Square clears it (squares.gd).
func canal_runs(at: Vector2i, facing: int) -> bool:
	var next: Chunk = chunks.get(at)
	if next == null and active != null and active.coordinate == at:
		next = active
	if next != null:
		return next.kind == "riverside" and next.facing == facing and not next.has_meta("square_yard")
	var planned := Chunk.plan(at, world_seed, themes_at(at))
	return planned[0] == "riverside" and planned[1] == facing


## Fits the canals of the street at `at` and its neighbours east and west.
func fit_canals(at: Vector2i) -> void:
	for x in [-1, 0, 1]:
		var chunk: Chunk = chunks.get(at + Vector2i(x, 0))
		if chunk != null and chunk.kind == "riverside":
			chunk.fit_canal(canal_runs(chunk.coordinate + Vector2i.LEFT, chunk.facing),
					canal_runs(chunk.coordinate + Vector2i.RIGHT, chunk.facing))


func _index_chunks() -> void:
	_blockers.clear()
	_houses.clear()
	_house_by_body.clear()
	var gates: Array[Vector3] = []
	for chunk: Chunk in chunks.values():
		_blockers.append_array(chunk._blockers)
		for lot: Dictionary in chunk._houses:
			if not lot.house.fallen:
				_houses.append(lot)
		_house_by_body.merge(chunk._house_by_body)
		gates.append(chunk.origin)
	if streaming:
		# Everything that stands. The camera never stops at an edge of it.
		var low := centre
		var high := centre
		for at: Vector2i in chunks:
			low = Vector2i(mini(low.x, at.x), mini(low.y, at.y))
			high = Vector2i(maxi(high.x, at.x), maxi(high.y, at.y))
		bounds = Rect2(Vector2(low * Chunk.SIZE) - Vector2.ONE * Chunk.SIZE / 2, Vector2((high - low + Vector2i.ONE) * Chunk.SIZE))
	else:
		_camera.set("bounds", bounds)
	_spawner.set_gates(gates)
	dirty = false


## Above the physics rate some frames carry no physics step. Building waits for
## one of those, two frames at the most, so that the two never share a frame.
## A pinned check reads no frame rate (the machine's speed), and builds as at a low one.
func _is_light() -> bool:
	var tick := Engine.get_physics_frames()
	var stepped := tick != _last_tick
	_last_tick = tick
	var fast := not Run.pinned and Engine.get_frames_per_second() > 1.2 * Engine.physics_ticks_per_second
	_spare = not stepped and fast
	if stepped and _held_frames < 2 and fast:
		_held_frames += 1
		return false
	_held_frames = 0
	return true


func _stream_stage() -> void:
	if not PerfCounters.on:
		_advance_chunk()
		return
	var offset := build_stage - active.house_count()
	var stage: String = "house" if offset < 0 else ["ground", "pave", "furnish", "scenery", "stock", "wander", "resident"][mini(offset, 6)]
	var label := StringName("chunk_" + stage + "_" + active.kind)
	var started := Time.get_ticks_usec()
	_advance_chunk()
	var elapsed := Time.get_ticks_usec() - started
	PerfCounters.add(&"chunk_step", elapsed)
	PerfCounters.add(label, elapsed)


func _process(delta: float) -> void:
	if streaming:
		var p := _rat.global_position
		var cell := coordinate_at(p)
		light_frame = _is_light()
		if light_frame and not _shells.is_empty():
			var shell: Node3D = _shells.pop_front()
			shell.queue_free()
			PerfCounters.add(&"shell_count", 1)
		if light_frame and not retired.is_empty():
			var old: Node3D = retired.pop_back()
			PerfCounters.add(&"retire_count", 1)
			# Leave actors, bodies and groups on their original deletion frame.
			# Only the visual roots can outlive it, detached after callbacks.
			_detach_shells.call_deferred(old)
			old.queue_free()
		look_left -= delta
		if cell != centre or look_left <= 0.0:
			look_left = 0.25
			var schedule_start := Time.get_ticks_usec() if PerfCounters.on else 0
			_schedule(cell)
			_rest_far()
			if PerfCounters.on:
				PerfCounters.add(&"schedule", Time.get_ticks_usec() - schedule_start)
		if not light_frame:
			pass
		elif active == null:
			if not pending.is_empty():
				_begin_chunk(pending.pop_front())
		else:
			# A pinned check counts steps, never microseconds: always the second, never a third.
			var budget := second_stage_budget_us if not Run.pinned else 0
			var began := Time.get_ticks_usec() if budget else 0
			_stream_stage()
			# An approaching street can take a second step in a light frame.
			if active and (not budget or Time.get_ticks_usec() - began < budget):
				if view_rect(6.0).intersects(active.bounds):
					_stream_stage()
					# A frame without a physics step has room for a third.
					if active and _spare and Time.get_ticks_usec() - began < 2 * budget:
						_stream_stage()
		if _ahead.is_empty() and worker.is_started() and not worker.is_alive():
			var field: NavField = worker.wait_to_finish()
			_colony.install_nav(field)
		if dirty and light_frame:
			var index_start := Time.get_ticks_usec() if PerfCounters.on else 0
			_index_chunks()
			if PerfCounters.on:
				PerfCounters.add(&"chunk_index", Time.get_ticks_usec() - index_start)
			needs_field = true
		if needs_field and (not worker.is_started() or not _ahead.is_empty()):
			var regions := _regions()
			var nav_start := Time.get_ticks_usec() if PerfCounters.on else 0
			var ready: NavField
			if not _ahead.is_empty():
				var prepared: NavField = worker.wait_to_finish()
				# Unloads, a fallen house or a square can replace a region.
				if bounds == _ahead_bounds and regions == _ahead:
					ready = prepared
					PerfCounters.add(&"nav_ready_count", 1)
				_ahead = []
			if ready:
				_colony.install_nav(ready)
			elif OS.has_feature("web") or Run.pinned or worker.start(_bake.bind(bounds, regions)) != OK:
				_colony.install_nav(_bake(bounds, regions))
			if PerfCounters.on:
				PerfCounters.add(&"nav_join", Time.get_ticks_usec() - nav_start)
			needs_field = false
	super(delta)


func _detach_shells(old: Chunk) -> void:
	if not is_inside_tree() or not is_instance_valid(old) or old.get_script() != Chunk:
		return
	var started := Time.get_ticks_usec() if PerfCounters.on else 0
	for lot: Dictionary in old._houses:
		var shell: Node3D = lot.root
		if is_instance_valid(shell) and shell.get_parent() == old and not shell.is_queued_for_deletion():
			old.remove_child(shell)
			_shells.append(shell)
	if PerfCounters.on:
		PerfCounters.add(&"detach", Time.get_ticks_usec() - started)


func _regions() -> Array[NavField]:
	var regions: Array[NavField] = []
	for chunk: Chunk in chunks.values():
		regions.append(chunk.region)
	return regions


static func _bake(rect: Rect2, regions: Array[NavField]) -> NavField:
	var field := NavField.new()
	field.join_regions(rect, regions)
	return field


func _exit_tree() -> void:
	for shell in _shells:
		shell.free()
	_shells.clear()
	if worker.is_started():
		worker.wait_to_finish()


func chunk_at(p: Vector3) -> Node3D:
	return chunks.get(coordinate_at(p), self)


static func coordinate_at(p: Vector3) -> Vector2i:
	return Vector2i((Vector2(p.x, p.z) / Chunk.SIZE + Vector2.ONE * 0.5).floor())


func get_round_title() -> String:
	return round_title
