extends "res://scripts/town/kit_builder.gd"

const StreetGround := preload("res://scripts/town/street_ground.gd")
const Canal := preload("res://scripts/town/canal.gd")
const SIZE := 28
# Keys are the public theme IDs. Values select the dominant frontage.
const KINDS := {
	"alley": "cottage", "market": "inn", "churchyard": "gabled_house_1",
	"riverside": "workshop", "merchant_row": "gabled_house_2", "square": "gabled_house_1",
	"well": "cottage", "chapel": "gabled_house_2", "granary": "warehouse",
	"rite": "gabled_house_1",
}
var frontage: Array[Vector3] = [] # Local x, z and door yaw, before facing.
var scenery := Node3D.new()
var kind: String
var coordinate: Vector2i
var origin: Vector3
var facing: int
var chunk_seed: int
var region := NavField.new()
static var _yard_meshes := {}
var _yard_parts: Node3D
var _front_stock: Array = []
var _batch := not OS.get_cmdline_user_args().has("--no-batch")
var _water: MeshInstance3D       # the riverside street's canal (_quay)


## The theme and facing a street at `at` is built with: [kind, facing].
static func plan(at: Vector2i, world_seed: int, themes: Array) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([world_seed, at])
	var theme: String = themes[rng.randi_range(0, themes.size() - 1)]
	return [theme, 1 if rng.randi() % 2 else -1]


func begin(at: Vector2i, world_seed: int, themes: Array) -> void:
	coordinate = at
	chunk_seed = hash([world_seed, at])
	var planned := plan(at, world_seed, themes)
	kind = planned[0]
	facing = planned[1]
	origin = Vector3(at.x * SIZE, 0, at.y * SIZE)
	bounds = Rect2(Vector2(at * SIZE) - Vector2.ONE * SIZE / 2, Vector2.ONE * SIZE)
	_k = Props.new(chunk_seed)
	_collision = StaticBody3D.new()
	add_child(_collision)

	add_child(scenery)
	var setback := 4.9 if kind == "alley" else (6.0 if kind == "merchant_row" else 10.1)
	for side: int in [-1, 1]:
		var lots := [-9.8, 8.4] if side == -1 else [-7.4, 10.5]
		if kind == "alley":
			lots = [-11.0, 9.2] if side == -1 else [-9.2, 4.7, 11.0]
		if kind == "riverside":
			lots = [-9.0, 6.8] if side == -1 else [-8.4, 8.0]
		for x: float in lots:
			if kind in ["market", "churchyard"] and side > 0 and x > 0:
				continue
			var z := setback * side
			if kind == "market" and absf(x) < 9:
				z += 1.5 * side
			if kind == "riverside" and side > 0:
				z = 12.0
			if x == lots[0] and side == -1 and kind in ["granary", "chapel"]:
				x = -6.8
				z = -5.8
			frontage.append(Vector3(x, z, 180 if side > 0 else 0))


func house_count() -> int:
	return frontage.size()


## Where the street's wanderer first stands.
func wander_spot() -> Vector3:
	return origin + Vector3(0, 0, 5)


func build_house(slot: int) -> void:
	var lot := frontage[slot]
	var model: String = KINDS[kind]
	if slot != 0 and (slot % 2 == 1 or kind in ["chapel", "granary", "riverside", "market"]):
		model = "gabled_house_1"
	var pos := origin + Vector3(lot.x, 0, lot.y) * facing
	var yaw := lot.z + (180 if facing < 0 else 0)
	if kind == "merchant_row":
		_build_merchant_front(pos, yaw, slot)
		return
	var chapel := slot == 0 and kind in ["chapel", "churchyard"]
	_place_kit_house({"pos": pos, "rot": yaw}, model, false, not chapel)
	if chapel:
		var root: Node3D = _houses.back().root
		var tower := _k.node(root, Vector3(-1.3, KIT_HOUSES[model].top, 0))
		var masonry := _k.part(tower, _k.box(Vector3(2.25, 3.5, 2.25)), Props.STONE, Vector3.UP * 1.75)
		masonry.material_override = Ink.material(Props.STONE, &"Stone", preload("res://Assets/ink/textures/stone_blocks.png"))
		for x: float in [-0.92, 0.92]:
			for z: float in [-0.92, 0.92]:
				_k.part(tower, _k.box(Vector3(0.22, 1.5, 0.22)), Props.TIMBER, Vector3(x, 4.25, z))
		_k.part(tower, _k.cyl(0.12, 0.48, 0.75), Props.AMBER, Vector3.UP * 4.35)
		_k.part(tower, _k.cyl(0, 2.0, 2.3, 4), Props.SLATE, Vector3.UP * 6.15, Vector3(0, 45, 0))
		_cross(tower, Vector3.UP * 7.8, 0.95)
		MeshBatcher.merge(tower)


# Assemble and batch the merchant-row modules once per look stage. Reuse
# their meshes on streamed lots while keeping each door and resident independent.
static var _merchant_fronts := {}


func warm_merchant_front() -> void:
	var kept := visual_stage
	if _merchant_fronts.has(kept):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 714 + visual_stage
	var kit := preload("res://scripts/world/medieval_assets.gd")
	var holder := Node3D.new()
	var info := kit.build_house(holder, _k, Vector3.ZERO, 0, 4, 2, 2, "merchant", visual_stage, rng)
	var model: Node3D = info.root
	MeshBatcher.merge(model)
	var parts: Array = []
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mi.material_override in kit.roof_slates():
			parts.append([_slated(mi.mesh, info.pitch), _slate_ink()])
		else:
			parts.append([mi.mesh, mi.material_override])
	info.erase("root")
	info.parts = parts
	_merchant_fronts[kept] = info
	holder.free()


## The bought roof has no drawing of its own: one flat grey to the page. Slates
## are laid along the ridge (X) and down the slope, 0.28 of the drawing a metre.
static func _slated(mesh: Mesh, pitch: float) -> ArrayMesh:
	var out := ArrayMesh.new()
	var down := 1.0 / maxf(0.2, sin(deg_to_rad(pitch)))
	for surface in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(surface)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uvs := PackedVector2Array()
		for p in points:
			uvs.append(Vector2(p.x, -p.y * down) * 0.28)
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


static var _slates: ShaderMaterial

static func _slate_ink() -> ShaderMaterial:
	if _slates == null:
		# The four inks keep a line only if it is near black: a grey one falls
		# into the same ink as the slope.
		_slates = Ink.material(Color("8d8880"), &"Tile", preload("res://Assets/ink/textures/slate.png")).duplicate() as ShaderMaterial
		_slates.set_shader_parameter("ink_color", Color("16110e"))
		_slates.set_shader_parameter("line_ink", 0.92)
		_slates.set_shader_parameter("drawing_bias", -0.6)
	return _slates


func _build_merchant_front(pos: Vector3, yaw: float, slot: int) -> void:
	warm_merchant_front()
	var info: Dictionary = _merchant_fronts[visual_stage]
	var root := _k.node(self, pos, yaw)
	for part: Array in info.parts:
		var mi := MeshInstance3D.new()
		mi.mesh = part[0]
		mi.material_override = part[1]
		root.add_child(mi)
	_add_house_body(root, pos, yaw, info.length, info.depth, info.top, info.jetty,
			{"pitch": info.pitch, "door_bay": info.door_bay, "chimney": info.has_chimney}, info.n_bays)
	var h: Dictionary = _houses.back()
	h.roof_root = root
	h.chimney = info.chimney
	h.ridge = [Vector3(-3, 8.6, 0), Vector3(3, 8.6, 0)]
	_dress_shopfront(root, "warehouse", slot, false)


## Use the bench's timber seat planks for the chapel finial and grave markers.
static var _planks: ArrayMesh


func _cross(holder: Node3D, centre: Vector3, size: float) -> void:
	if _planks == null:
		var bench := preload("res://Assets/kit/props/bench.glb").instantiate()
		var source := bench.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		_planks = ArrayMesh.new()
		for i in source.mesh.get_surface_count():
			var material := source.mesh.surface_get_material(i)
			if material.resource_name == "Wood_BROWN_LIGHT":
				_planks.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, source.mesh.surface_get_arrays(i))
				_planks.surface_set_material(0, material)
				break
		bench.free()
	for upright: bool in [true, false]:
		var beam := MeshInstance3D.new()
		beam.mesh = _planks
		beam.rotation.z = PI / 2 if upright else 0.0
		beam.scale = Vector3(1.2 if upright else 0.8, 1.3, 0.42) * size
		beam.position = centre - beam.basis * _planks.get_aabb().get_center()
		if not upright:
			beam.position.y += 0.34 * size
		holder.add_child(beam)


func _spot(x: float, z: float) -> Vector3:
	return origin + Vector3(x, 0, z) * facing


## Keep detached shop goods in the same static batch as the yards. Fittings
## that follow a house cutaway are reparented to its root by _dress_shopfront.
func _market_detail(model: String, pos: Vector3, yaw: float, size: float) -> Node3D:
	var piece := super._market_detail(model, pos, yaw, size)
	piece.reparent(scenery, false)
	return piece


func _shop_goods(model: String, pos: Vector3, yaw: float) -> void:
	if not _batch:
		super._shop_goods(model, pos, yaw)
	elif not _yard_meshes.has(kind):
		var local := (pos - origin) * facing
		_front_stock.append([model, local.x, local.z, yaw - (180 if facing < 0 else 0)])


func _prop(model: String, x: float, z: float, yaw := 0.0, size := PROP_SCALE) -> Node3D:
	var piece := _kit_prop(model, _spot(x, z), yaw + (180 if facing < 0 else 0), size)
	_share_kit_drawings(piece, false)
	piece.reparent(scenery, false)
	return piece


func _paved_width() -> float:
	match kind:
		"market": return 3.9
		"square": return 3.1
		"merchant_row": return 1.95
	return 0.0


const GroundScatter := preload("res://scripts/world/ground_scatter.gd")
var _scatter: GroundScatter
var _scatter_task := -1
var _footprints: Array[Dictionary]


func _doors() -> Array[Vector3]:
	var doors: Array[Vector3] = []
	for h: Dictionary in _houses:
		doors.append(h.house.door_position)
	return doors


func _scatter_info(doors: Array[Vector3]) -> Dictionary:
	var lots := []
	for h: Dictionary in _houses:
		lots.append({"center": h.center, "size": h.size, "yaw": h.yaw})
	var width := _paved_width()
	var info := {"streets": [bounds], "houses": lots, "doors": doors, "chunk": true}
	if width > 0.0:
		info.paved = [Rect2(origin.x - 14, origin.z - width, SIZE, width * 2.0)]
		info.kerbs = []
		for side: int in [-1, 1]:
			info.kerbs.append([_spot(-10.8 * side, width * side), _spot(-5.4 * side, width * side)])
	else:
		info.ruts = [Vector3(origin.z, origin.x - 14, origin.x + 14)]
	if kind == "alley":
		info.byre = _spot(8.0, -9.8)
	elif kind == "granary":
		info.byre = _spot(-7.3, -2.9)
	return info


func _new_scatter() -> GroundScatter:
	var style := "merchant" if _paved_width() > 0.0 else "slums"
	return GroundScatter.new(null, null, visual_stage, style, chunk_seed)


func prepare_ground() -> void:
	_footprints = _blockers.duplicate(true)
	_scatter = _new_scatter()
	var query := free_in.bind(bounds, _footprints)
	_scatter_task = WorkerThreadPool.add_task(_scatter.prepare.bind(_scatter_info(_doors()), bounds, origin, query))


func dress_ground() -> void:
	var doors := _doors()
	StreetGround.lay(self, kind, origin, facing, doors, SIZE)
	if _scatter_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_scatter_task)
		_scatter_task = -1
		if _footprints == _blockers:
			_scatter.upload(self, _k)
			_scatter = null
			_footprints = []
			return
	_scatter = null
	_footprints = []
	var scatter := _new_scatter()
	scatter.prepare(_scatter_info(doors), bounds, origin, free_in.bind(bounds, _blockers))
	scatter.upload(self, _k)


func pave() -> void:
	var width := _paved_width()
	if width > 0.0:
		StreetGround.pave(self, origin, chunk_seed, width, SIZE)
		_market_detail("drain_grate", _spot(-6.3, width - 0.3), 0.0, 1.0)


func furnish() -> void:
	match kind:
		"market":
			_prop("well", 7.5, 9.7, 0, 1.25)
			for x: float in [-8.8, 8.8]:
				_prop("stall_striped", x, -4.3, 0, 0.95)
				_prop("stall_plain", x, 4.3, 180, 0.95)
		"alley":
			var sway := preload("res://scripts/world/sway.gd").new()
			add_child(sway)
			var lines: Array = []
			for x: float in [-9, 8]:
				lines.append([_spot(x, -3.1) + Vector3.UP * 2.8, _spot(x, 3.1) + Vector3.UP * 2.55])
			lines.append([_spot(-6.2, 4.3) + Vector3.UP * 2.1, _spot(1.7, 5.2) + Vector3.UP * 2.4])
			sway.setup(_k, lines, [], chunk_seed)
			_prop("log_pile", -5.2, -5.9, 4, 0.95)
			_prop("fence_wattle", -4.2, -7.2)
			_prop("drain_grate", -7, 1.8)
			if visual_stage < 2:
				var decor := preload("res://scripts/game/district_decor.gd").new(scenery, _k, visual_stage, "slums", chunk_seed)
				decor._puddle(_spot(7.4, 2.5))
			_prop("handcart", 4.2, -6.1, 70)
		"churchyard":
			_prop("tree_b", 10, 11)
			for x: int in [4, 6, 8]:
				for z: int in [6, 9]:
					_k.part(scenery, _k.box(Vector3(0.86, 0.17, 1.52)), Props.STONE, _spot(x, z) + Vector3.UP * 0.09)
					_cross(scenery, _spot(x, z - 0.55) + Vector3.UP * 0.65, 0.76)
			for x: int in [5, 8, 11]:
				_k.part(scenery, _k.box(Vector3(2.95, 0.74, 0.47)), Props.STONE, _spot(x, 4) + Vector3.UP * 0.37)
			_add_box(Transform3D(Basis.IDENTITY, _spot(8, 4)), Vector3(9, 0.74, 0.47))
		"riverside":
			_quay()
		"well", "square":
			if kind == "square":
				_prop("well", -4.5, -4.4, 12, 1.33)
			var feature := "well" if kind == "well" else "tree_a"
			_prop(feature, 3.8, 3.6, 0, 1.55)
			_prop("trough" if kind == "well" else "bench", 6.8, 3.7)
			if kind == "well":
				var ripple := preload("res://scripts/world/ripples.gd").new()
				add_child(ripple)
				ripple.setup(_k, [kit_water_surface(_spot(3.8, 3.6), feature, 1.55)], chunk_seed)
		"granary":
			_prop("handcart", -10, -2.6, 83)
			for i in 4:
				_prop("grain_sack", -11 + i * 1.1, -2.35, i * 33)
		"chapel":
			_prop("tree_a", -12, -5)
			_prop("bench", -10, -2.8)
			_prop("bench", -4, -2.8)
		"merchant_row":
			_prop("handcart", 3.4, 4.1, 82)
			_prop("notice_post", 11, -3)
	if _batch and not _yard_meshes.has(kind):
		_yard_parts = Node3D.new()
		for item: Array in _front_stock:
			_yard(item[0], item[1], item[2], item[3], 1.14)
	_front_stock.clear()
	_dress_yards()
	_k.lamp_post(scenery, _spot(2.1, -2.8))
	if _batch:
		_gather_scenery()


# The street furniture joined into one mesh per material. Its arrays are put
# together on a worker thread while the next frames go on.
var _groups := {}
var _gathered: Array[MeshInstance3D] = []
var _joined := {}
var _task := -1


func _gather_scenery() -> void:
	var parts: Array[MeshInstance3D] = []
	MeshBatcher._collect(scenery, [], parts)
	for mi in parts:
		if MeshBatcher._add(mi, MeshBatcher._relative(mi, scenery), 0.0, _groups):
			_gathered.append(mi)
	if _groups.size():
		_task = WorkerThreadPool.add_task(_join_scenery)


func _join_scenery() -> void:
	for key: String in _groups:
		_joined[key] = MeshBatcher.build_arrays(_groups[key]["items"])


## False while the worker is still joining (unless `wait` finishes it here).
func scenery_joined(wait: bool) -> bool:
	return _task < 0 or wait or WorkerThreadPool.is_task_completed(_task)


func place_scenery() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	for key: String in _joined:
		var out := MeshInstance3D.new()
		out.name = "Batch"
		out.mesh = ArrayMesh.new()
		(out.mesh as ArrayMesh).add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _joined[key])
		out.material_override = _groups[key]["mat"]
		out.cast_shadow = _groups[key]["shadow"]
		scenery.add_child(out)
	for mi in _gathered:
		mi.material_override = null
		mi.mesh = null
		mi.free()
	_groups.clear()
	_joined.clear()
	_gathered.clear()
	if _batch:
		_place_yard_mesh()


func _exit_tree() -> void:
	if _scatter_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_scatter_task)
		_scatter_task = -1
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	# A restart can interrupt furnish() before the detached yard is batched.
	if is_instance_valid(_yard_parts):
		_yard_parts.free()
		_yard_parts = null


func stock() -> void:
	var scrap := Scrap.new()
	scrap.kind = &"bone" if chunk_seed % 3 == 0 else &"crumb"
	scrap.position = _spot(2.4, -1.4)
	scrap.pickup_radius = Run.stat("scrap_radius")
	add_child(scrap)
	var smoke := preload("res://scripts/world/chimney_smoke.gd").new()
	add_child(smoke)
	var vents := get_tree().get_nodes_in_group(FireProps.VENT_GROUP).filter(func(n: Node) -> bool: return is_ancestor_of(n))
	smoke.setup(_k, 5 * house_count() + 9 * vents.size(), chunk_seed)
	for h: Dictionary in ambient_houses():
		if (h.chimney as Vector3).is_finite():
			smoke.add_emitter(h.root, h.chimney, h.house, 1.15)
			h.house.house_died.connect(smoke.stop.bind(h.house))
	smoke.add_vents(self)
	region.bake(bounds, _blockers)


## All additions in these yards are visual. The existing kit obstacles above
## still own the collision and the navigation footprints.
func _yard(model: String, x: float, z: float, yaw := 0.0, size := 1.0, height := 0.0) -> void:
	# Wind-bound pieces need their own anchor. All other yard goods share
	# the same local layout on every visit to a theme, in either facing.
	if not _batch or model in ["hen", "market_pennon", "shrub", "stall_plain"]:
		_market_detail(model, _spot(x, z) + Vector3.UP * height,
				yaw + (180 if facing < 0 else 0), size)
	elif _yard_parts:
		var piece := _kit_prop(model, Vector3(x, height, z), yaw, size, false, _yard_parts)
		if piece:
			_share_kit_drawings(piece, true)


func _place_yard_mesh() -> void:
	if _yard_parts:
		MeshBatcher.merge(_yard_parts)
		var mesh := ArrayMesh.new()
		for part: Node in _yard_parts.get_children():
			if part is MeshInstance3D:
				mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, part.mesh.surface_get_arrays(0))
				mesh.surface_set_material(mesh.get_surface_count() - 1, Ink.convert_material(part.material_override))
		_yard_meshes[kind] = mesh
		_yard_parts.free()
		_yard_parts = null
	var yard := MeshInstance3D.new()
	yard.name = "Yard"
	yard.mesh = _yard_meshes[kind]
	yard.position = origin
	yard.rotation.y = PI if facing < 0 else 0.0
	yard.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scenery.add_child(yard)


func _dress_yards() -> void:
	# Stage household stores along the blank rear walls. The two back rows
	# on the waterfront meet the chunk boundary, so use the wharf there.
	for i in frontage.size():
		var lot := frontage[i]
		var side := signf(lot.y)
		# The shop counter uses the right-hand window bay. A supplier's
		# delivery sits at the opposite jamb, leaving the threshold clear.
		if kind != "merchant_row":
			var front := lot.y - side * 2.72
			var bay := lot.x + side * 2.22
			_yard("barrel" if i % 2 == 0 else "grain_sack", bay, front, lot.z + 12, 1.05)
			var corner := bay + side * 0.92
			if absf(corner) < 13.55:
				_yard("grain_sack" if i % 2 == 0 else "crate_slatted", corner, front - side * 0.15, lot.z - 7)
		var back := lot.y + side * 2.7
		if absf(back) > 13.25 or (kind == "market" and i == 0):
			continue
		if i % 2 == 0:
			_yard("log_pile", lot.x + 0.6, back, lot.z + 4, 1.15)
			_yard("barrel", lot.x - 1.25, back, 7)
		else:
			_yard("grain_sack", lot.x + 0.7, back, -11)
			_yard("crate_slatted", lot.x - 0.55, back, lot.z + 8)
	match kind:
		"alley":
			# Washing bay under the line, kitchen garden and a wattle pig run
			# against the cottage's rear wall. Keep the cross lane open.
			_yard("wash_tub", -5.3, -3.4, -26, 1.22)
			_yard("bucket", -4.4, -3.2, 15, 1.05)
			_yard("herb_bed", -4.8, 6.1, 84)
			_yard("herb_bed", -8.0, 8.5, 3)
			_yard("fence_wattle", 7.5, -10.8, 0, 1.05)
			_yard("fence_wattle", 9.6, -10.8, -4, 1.05)
			_yard("fence_wattle", 10.65, -9.75, 90)
			_yard("pig", 8.7, -9.25, 30, 1.28)
			_yard("hay_sheaf", 10.0, -9.8, 8)
			_yard("hen", -4.2, 3.8, 65, 1.3)
			_yard("hen", -3.3, 4.3, -35, 1.20)
			_yard("bee_skeps", -4.7, 8.6, -8, 1.18)
			_yard("hay_sheaf", 4.2, -6.1, 70, 0.96, 0.68)
			_yard("herb_bed", -2.95, -6.6, 82)
			_yard("fence_wattle", -3.85, -8.0, -6)
			_yard("bench", -3.6, -3.7, 6)
			_yard("cloth_bolts", -3.6, -3.7, 92, 0.82, 0.51)
			_yard("dovecote", -5.35, 10.1, 12, 1.16)
			_yard("hay_sheaf", 6.0, -9.45, -15, 1.2)
			_yard("grain_sack", 5.85, -8.45, -7)
			_yard("barrel", -4.7, -4.3, 10)
		"riverside":
			_yard("river_punt", -7.8, 5.52, -4, 1.14, 0.035)
			_yard("fish_board", -9.3, 2.45, 6)
			_yard("crate_slatted", -10.6, 2.55, -15)
			_yard("smith_anvil", -4.6, -6.3, 14, 1.16)
			_yard("wash_tub", -3.25, -6.4, -8)
			_yard("plank_trestle", 3.5, -6.4, -10)
			_yard("log_pile", 3.1, -8.1, -8)
			_yard("forge_hearth", -3.1, -8.1, 25, 1.28)
			_yard("log_pile", -2.57, -10.0, 78)
			_yard("handcart", 6.8, -4.8, 69, 1.25)
			_yard("crate", 6.8, -4.8, 69, 0.88, 0.68)
			_yard("barrel", 8.65, -4.7, 0)
			_yard("basket_grain", -11.7, 2.6, 31)
			_yard("crate_slatted", -10.6, 2.55, 6, 0.86, 0.82)
			_yard("fish_board", 6.7, 2.65, -12, 1.15)
			_yard("bucket", 8.15, 2.8)
			_yard("cooper_frame", 3.0, -4.7, 17)
			_yard("fish_rack", -6.9, 2.85, -6, 1.17)
			_yard("fish_rack", -4.0, 10.1, 65)
			_yard("wash_tub", -3.25, 9.0, -22)
			_yard("basket_grain", -3.0, 10.8, 15)
			_yard("pot_shelf", 3.05, 10.05, -11, 1.17)
		"market":
			_yard("fish_board", -6.35, -4.4, -5)
			_yard("cloth_bolts", 6.65, 4.15, 68, 1.15)
			_yard("market_pennon", 7.0, -4.85)
			_yard("grain_spill", -7.6, 3.4, -18)
			_yard("bucket", 9.0, 9.3)
			_yard("wares_counter", -5.6, 4.7, -7, 1.13)
			_yard("basket_grain", -4.0, 4.85, 24)
			_yard("grain_sack", -3.4, 5.53, -11)
			_yard("handcart", 4.7, -5.0, 79, 1.25)
			_yard("cloth_bolts", 4.7, -5.0, 79, 1.05, 0.69)
			_yard("crate_slatted", 6.1, -5.8, 15)
			_yard("bench", 5.85, 9.0, 79)
			_yard("wash_tub", 5.6, 10.35, -8)
			_yard("pot_shelf", 4.65, 6.85, 60, 1.25)
			_yard("crate", 3.9, 8.15, -12)
			_yard("fish_rack", -4.95, -6.8, -9, 1.13)
			_yard("barrel", -3.4, -7.3, 10)
			_yard("bucket", -4.1, -5.95, -6)
		"square":
			_yard("stocks", -5.0, 4.5, 12, 1.15)
			_yard("notice_post", -6.8, 4.8, -8)
			_yard("stall_plain", 7.3, -4.35, 2, 1.05)
			_yard("market_pennon", 9.2, -4.6)
			_yard("bucket", -3.15, -3.9)
			_yard("trough", -6.7, -4.5, 68)
			_yard("fish_board", 4.85, -4.25, -6)
			_yard("basket_grain", 5.35, -5.5)
			_yard("bench", -6.5, 6.0, 8)
			_yard("pot_shelf", 4.9, -5.85, 8, 1.12)
		"merchant_row":
			_yard("plank_trestle", -2.35, 6.35, 78)
			_yard("cooper_frame", -2.05, 4.35, 15)
			_yard("cloth_bolts", 3.45, 4.12, 82, 0.90, 0.66)
			_yard("market_pennon", 3.25, -3.6)
			_yard("barrel", -3.2, 3.6, -9)
			_yard("barrel", -3.35, 4.65, 20)
			_yard("wares_counter", -3.4, -4.6, -12)
			_yard("crate_slatted", -1.95, -5.2, 13)
			_yard("basket_grain", -2.48, -3.55)
		"churchyard":
			_yard("votive_shrine", 3.1, 4.35, 12, 1.30)
			_yard("handcart", -3.9, 5.4, -25, 1.25)
			_yard("shrouds", -4.02, 5.17, -25, 1.18, 0.69)
			_yard("shrub", 11.6, 8.8, -5)
			_yard("plague_door", -4.31, 10.55, 90)
			_yard("plank_trestle", -3.15, 8.5, 76)
			_yard("shrouds", -3.16, 8.5, -14, 1.08, 1.0)
			_yard("bucket", -2.8, 6.8, 9)
			_yard("bench", 5.1, 3.05, 2)
			_yard("votive_shrine", 10.6, 4.95, -12)
			_yard("herb_bed", -4.7, -8.4, 86)
			_yard("dovecote", -4.4, -10.4, -7)
			_yard("fence_wattle", -3.25, -9.3, 84)
			_yard("bench", 7.7, 3.0, -4)
		"chapel":
			_yard("votive_shrine", -2.4, -3.2, 14, 1.35)
			_yard("herb_bed", -11.2, -8.3, 10)
			_yard("bench", -2.7, -5.5, 88)
			_yard("bee_skeps", -2.1, -7.8, 77, 1.18)
			_yard("herb_bed", -2.6, -10.0, 5)
			_yard("fence_wattle", -4.4, -10.1, 85)
			_yard("bucket", -1.78, -6.15)
		"well":
			_yard("wash_tub", 5.4, 2.3, -23, 1.18)
			_yard("bucket", 6.4, 2.2)
			_yard("bench", 7.5, 5.25)
			_yard("cloth_bolts", 7.65, 5.25, 90, 0.81, 0.50)
			var decor := preload("res://scripts/game/district_decor.gd").new(scenery, _k, visual_stage, "slums", chunk_seed)
			decor._puddle(_spot(4.9, 4.95))
			_yard("handcart", -4.6, -5.85, -22)
			_yard("barrel", -4.6, -5.85, 0, 0.83, 0.55)
			_yard("wash_tub", -5.8, -5.7, 10)
			_yard("bee_skeps", -3.5, 7.8, 8)
		"granary":
			_yard("hay_sheaf", -10, -2.6, 83, 0.95, 0.66)
			_yard("hay_sheaf", -9.1, -4.05, -17)
			_yard("hen", -7.2, -2.2, -70, 1.3)
			_yard("hen", -8.1, -1.6, 40, 1.2)
			_yard("pig", 5.8, 5.4, 72, 1.30)
			_yard("fence_wattle", 5.35, 4.1, 6)
			_yard("fence_wattle", 7.3, 4.23, -10)
			_yard("fence_wattle", 8.3, 5.35, 93)
			_yard("trough", 6.5, 6.6, 8)
			_yard("hay_sheaf", 4.65, 5.1)


# Canal.water computes distance to the bank stones at each vertex. Fill the
# existing cache for the two facings and their possible neighbours at load.
static func warm_canal() -> void:
	for end in [Canal.End.STEPS, Canal.End.CULVERT]:
		for east in [false, true]:
			Canal.stone(end, east)
			Canal.run(end, east)
		Canal.water(end, Canal.End.RUNS)
		Canal.water(Canal.End.RUNS, end)
		Canal.water(end, Canal.End.CULVERT if end == Canal.End.STEPS else Canal.End.STEPS)
		LoadingScreen.pump()
	Canal.water(Canal.End.RUNS, Canal.End.RUNS)


func _quay() -> void:
	# Bridge over the centre opening. Its deck stays at street height.
	var surface := MeshInstance3D.new()
	surface.name = "Water_Quay"
	surface.position = _spot(0, 6.2) + Vector3.UP * Canal.LIFT
	add_child(surface)
	var river := StandardMaterial3D.new()
	river.resource_name = "Water_BLUE"
	surface.material_override = river
	_water = surface
	for side: int in [-1, 1]:
		_add_box(Transform3D(Basis.IDENTITY, _spot(side * 8.1, 6.2)), Vector3(11.8, 0.8, 4.0))
		# The kerbs stop where the end's own stone (or its last stretch of kerb) begins.
		var length: float = 11.8 - Canal.REACH[_canal_end(side * facing > 0)]
		for z: float in [4.1, 8.3]:
			_k.part(scenery, _k.box(Vector3(length, 0.35, 0.42)), Props.STONE, _spot(side * (2.2 + length * 0.5), z) + Vector3.UP * 0.175)
	# Each end: its cut stone where the canal ends, or the kerbs run on.
	for east: bool in [false, true]:
		var end := _canal_end(east)
		for open: bool in [false, true]:
			var piece := MeshInstance3D.new()
			piece.name = ("Run" if open else "End") + ("East" if east else "West")
			piece.mesh = Canal.run(end, east) if open else Canal.stone(end, east)
			piece.material_override = _k.mat(Props.STONE) if open else Canal.stone_material()
			surface.add_child(piece)
	var town := get_parent()
	if town != null and town.has_method("canal_runs"):
		fit_canal(town.canal_runs(coordinate + Vector2i.LEFT, facing), town.canal_runs(coordinate + Vector2i.RIGHT, facing))
	else:
		fit_canal(false, false)
	for i in 15:
		_k.part(scenery, _k.box(Vector3(4.4, 0.12, 0.31)), Props.WOOD, _spot(0, 4.0 + i * 0.33) + Vector3.UP * 0.07)
	for x: int in [-12, -6, 5, 11]:
		_k.part(scenery, _k.cyl(0.14, 0.18, 1.15, 8), Props.TIMBER, _spot(x, 4.3) + Vector3.UP * 0.55)
		_prop("barrel", x, 3.2)
	for i in 9:
		var a := _spot(5 + i * 0.38, 4.14) + Vector3.UP * 0.9
		_k.strip(scenery, a, a + Vector3(0.72, -0.75, 0.18), 0.035, Props.TIMBER)
		_k.strip(scenery, a, a + Vector3(-0.72, -0.75, 0.18), 0.035, Props.TIMBER)


## How the canal ends on its east or west side: landing steps on the punt's
## side (the street's own -X, whichever way it faces), a culvert on the other.
func _canal_end(east: bool) -> Canal.End:
	return Canal.End.STEPS if east == (facing < 0) else Canal.End.CULVERT


## Opens the canal into the next street along at the west and the east, or
## closes it there with its cut stone (chunk_round.gd canal_runs decides).
func fit_canal(west_runs: bool, east_runs: bool) -> void:
	if not is_instance_valid(_water):
		return
	_water.mesh = Canal.water(Canal.End.RUNS if west_runs else _canal_end(false),
			Canal.End.RUNS if east_runs else _canal_end(true))
	for side: Array in [["West", west_runs], ["East", east_runs]]:
		(_water.get_node("End" + side[0]) as Node3D).visible = not side[1]
		(_water.get_node("Run" + side[0]) as Node3D).visible = side[1]
