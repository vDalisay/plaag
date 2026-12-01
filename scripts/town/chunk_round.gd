extends "res://scripts/game/district.gd"

const Chunk := preload("res://scripts/town/chunk.gd")
signal chunk_loaded(coordinate: Vector2i, chunk: Node3D)
signal chunk_unloading(coordinate: Vector2i, chunk: Node3D)

@export var round_title := ""
var warm_scenes: Array[PackedScene] = []
var chunks := {}
var pending: Array[Vector2i] = []
var build_stage := 0
var active: Chunk
var streaming := false
var world_seed: int
var themes: Array
var centre := Vector2i.MAX
var worker := Thread.new()
var retired: Array[Node3D] = []
var dirty := false
var needs_field := false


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
	while not pending.is_empty():
		_begin_chunk(pending.pop_front())
		while active:
			_advance_chunk()
	_index_chunks()
	_colony.install_nav(_bake(bounds, _regions()))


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
	if district_def:
		warm_scenes.append(district_def.exterminator_packed())
	# Character variants are selected at spawn. Hold their PackedScenes so
	# unloading the last resident of one trade never evicts its source data.
	for variants: Array in Townsperson.ROLE_MODELS.values():
		for trade: String in variants:
			var path := "res://Assets/characters/%s/%s.glb" % [trade, trade]
			if ResourceLoader.exists(path):
				warm_scenes.append(load(path))
	warm_scenes.append(load(Townsperson.SKELETON_PATH))
	for folder: String in ["buildings", "props"]:
		var directory := KIT + folder + "/"
		for file in ResourceLoader.list_directory(directory):
			if file.ends_with(".glb"):
				warm_scenes.append(load(directory + file))
	world_seed = town_seed
	themes = theme_list
	bounds = Rect2(Vector2.ONE * -1.5 * Chunk.SIZE, Vector2.ONE * 3 * Chunk.SIZE)
	_schedule(Vector2i.ZERO)


func _schedule(cell: Vector2i) -> void:
	centre = cell
	pending.clear()
	for z in range(-1, 2):
		for x in range(-1, 2):
			var at := cell + Vector2i(x, z)
			if not chunks.has(at) and (not active or active.coordinate != at):
				pending.append(at)
	for at: Vector2i in chunks.keys():
		if maxi(absi(at.x - cell.x), absi(at.y - cell.y)) > 2:
			chunk_unloading.emit(at, chunks[at])
			retired.append(chunks[at])
			chunks.erase(at)
			dirty = true


func _begin_chunk(at: Vector2i) -> void:
	build_stage = 0
	active = Chunk.new()
	add_child(active)
	active.visual_stage = visual_stage
	active.begin(at, world_seed, themes_at(at))
	if streaming and at == Vector2i.ZERO:
		active.warm_merchant_front()


## Override for Zone themes or deterministic Landmark spacing.
func themes_at(_coordinate: Vector2i) -> Array:
	return themes


func _advance_chunk() -> void:
	var houses := active.house_count()
	if build_stage < houses:
		active.build_house(build_stage)
	elif build_stage == houses:
		active.dress_ground()
	elif build_stage == houses + 1:
		active.pave()
	elif build_stage == houses + 2:
		active.furnish()
	elif build_stage == houses + 3:
		_add_wanderer()
	else:
		var slot := build_stage - houses - 4
		var h: House = active._houses[slot]["house"]
		h.index = hash([active.coordinate, slot])
		_spawn_resident(_spawner.person_scene, active, h, active.chunk_seed + slot + 1, active.bounds)
		if slot + 1 == houses:
			_finish_chunk()
	build_stage += 1


func _add_wanderer() -> void:
	var h: House = active._houses[0]["house"]
	var p := _spawner.person_scene.instantiate() as Townsperson
	p.position = active.origin + Vector3(0, 0, 5)
	p.wander_bounds = active.bounds.grow(4.0)
	if not streaming:
		p.wander_bounds = p.wander_bounds.intersection(bounds.grow(-1.0))
	p.rng_seed = active.chunk_seed
	p.home = h
	active.add_child(p)
	h.add_resident(p)


func _finish_chunk() -> void:
	chunks[active.coordinate] = active
	chunk_loaded.emit(active.coordinate, active)
	active = null
	dirty = true


func _index_chunks() -> void:
	_blockers.clear()
	_houses.clear()
	_house_by_body.clear()
	var gates: Array[Vector3] = []
	for chunk: Chunk in chunks.values():
		_blockers.append_array(chunk._blockers)
		_houses.append_array(chunk._houses)
		_house_by_body.merge(chunk._house_by_body)
		gates.append(chunk.origin)
	if streaming:
		bounds = Rect2(Vector2((centre - Vector2i.ONE) * Chunk.SIZE) - Vector2.ONE * Chunk.SIZE / 2, Vector2.ONE * 3 * Chunk.SIZE)
	_camera.set("bounds", bounds)
	_spawner.set_gates(gates)
	dirty = false


func _process(delta: float) -> void:
	if streaming:
		var p := _rat.global_position
		var cell := coordinate_at(p)
		if not retired.is_empty():
			var old: Node3D = retired.pop_back()
			old.queue_free()
		if cell != centre:
			_schedule(cell)
		if active == null:
			if not pending.is_empty():
				_begin_chunk(pending.pop_front())
		else:
			_advance_chunk()
		if worker.is_started() and not worker.is_alive():
			var field: NavField = worker.wait_to_finish()
			_colony.install_nav(field)
		if dirty:
			_index_chunks()
			needs_field = true
		if needs_field and not worker.is_started():
			var regions := _regions()
			if OS.has_feature("web") or worker.start(_bake.bind(bounds, regions)) != OK:
				_colony.install_nav(_bake(bounds, regions))
			needs_field = false
	super(delta)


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
	if worker.is_started():
		worker.wait_to_finish()


func chunk_at(p: Vector3) -> Node3D:
	return chunks.get(coordinate_at(p), self)


static func coordinate_at(p: Vector3) -> Vector2i:
	return Vector2i((Vector2(p.x, p.z) / Chunk.SIZE + Vector2.ONE * 0.5).floor())


func get_round_title() -> String:
	return round_title
