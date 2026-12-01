extends "res://scripts/town/kit_builder.gd"

const SIZE := 28
# Keys are the public theme IDs. Values select the dominant frontage.
const KINDS := {
	"alley": "cottage", "market": "inn", "churchyard": "gabled_house_1",
	"riverside": "workshop", "merchant_row": "gabled_house_2", "square": "gabled_house_1",
	"well": "cottage", "chapel": "gabled_house_2", "granary": "warehouse",
}
var frontage: Array[Vector3] = [] # Local x, z and door yaw, before facing.
var scenery := Node3D.new()
var kind: String
var coordinate: Vector2i
var origin: Vector3
var facing: int
var chunk_seed: int
var region := NavField.new()


func begin(at: Vector2i, world_seed: int, themes: Array) -> void:
	coordinate = at
	chunk_seed = hash([world_seed, at])
	var rng := RandomNumberGenerator.new()
	rng.seed = chunk_seed
	kind = themes[rng.randi_range(0, themes.size() - 1)]
	facing = 1 if rng.randi() % 2 else -1
	origin = Vector3(at.x * SIZE, 0, at.y * SIZE)
	bounds = Rect2(Vector2(at * SIZE) - Vector2.ONE * SIZE / 2, Vector2.ONE * SIZE)
	_k = Props.new(chunk_seed)
	_collision = StaticBody3D.new()
	add_child(_collision)
	var ground := PlaneMesh.new()
	ground.size = bounds.size
	_k.part(self, ground, Ink.PAGE, origin).material_override = Ink.material(Ink.PAGE, &"Ground")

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


# Assemble and batch the Merchant District modules once per Year stage. Reuse
# their meshes on streamed lots while keeping each door and resident independent.
static var _merchant_fronts := {}


func warm_merchant_front() -> void:
	if _merchant_fronts.has(visual_stage):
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
		parts.append([mi.mesh, mi.material_override])
	info.erase("root")
	info.parts = parts
	_merchant_fronts[visual_stage] = info
	holder.free()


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


func _prop(model: String, x: float, z: float, yaw := 0.0, size := PROP_SCALE) -> Node3D:
	var piece := _kit_prop(model, _spot(x, z), yaw + (180 if facing < 0 else 0), size)
	piece.reparent(scenery, false)
	return piece


func _pave(x0: float, x1: float, z0: float, z1: float) -> void:
	_k.cobbles(self, origin.x + x0, origin.x + x1, origin.z + z0, origin.z + z1, 0.56, 0, 0)


func dress_ground() -> void:
	var scatter := preload("res://scripts/world/ground_scatter.gd").new(self, _k, visual_stage, "slums", chunk_seed)
	var doors: Array = []
	for h: Dictionary in _houses:
		doors.append(h.house.door_position)
	scatter.build({"streets": [bounds], "houses": _houses, "doors": doors,
			"ruts": [Vector3(origin.z + 2.8, origin.x - 14, origin.x + 14)]})


func pave() -> void:
	var width := 2.0 if kind == "alley" else (3.0 if kind in ["merchant_row", "riverside"] else 7.2)
	_pave(-14, 14, -width, width)
	_pave(-1.8, 1.8, -14, -width)
	_pave(-1.8, 1.8, width, 14)
	if kind == "alley":
		# Shared back lanes between the washing yards of adjoining blocks.
		for z: float in [-12.5, 12.5]:
			_pave(-14, -1.8, z - 1.25, z + 1.25)
			_pave(1.8, 14, z - 1.25, z + 1.25)


func furnish() -> void:
	match kind:
		"market":
			for x: float in [-8.8, 8.8]:
				_prop("stall_striped", x, -4.3, 0, 0.95)
				_prop("stall_plain", x, 4.3, 180, 0.95)
		"alley":
			var sway := preload("res://scripts/world/sway.gd").new()
			add_child(sway)
			var lines: Array = []
			for x: float in [-9, 8]:
				lines.append([_spot(x, -3.1) + Vector3.UP * 2.8, _spot(x, 3.1) + Vector3.UP * 2.55])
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
	_k.lamp_post(scenery, _spot(2.1, -2.8))
	if not OS.get_cmdline_user_args().has("--no-batch"):
		MeshBatcher.merge(scenery)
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


func _quay() -> void:
	# Bridge over the centre opening. Its deck stays at street height.
	var water := PlaneMesh.new()
	water.size = Vector2(28, 4.0)
	var surface := _k.part(self, water, Ink.PAGE, _spot(0, 6.2) + Vector3.UP * 0.035)
	surface.name = "Water_Quay"
	var river := StandardMaterial3D.new()
	river.resource_name = "Water_BLUE"
	surface.material_override = river
	for side: int in [-1, 1]:
		_add_box(Transform3D(Basis.IDENTITY, _spot(side * 8.1, 6.2)), Vector3(11.8, 0.8, 4.0))
		for z: float in [4.1, 8.3]:
			_k.part(scenery, _k.box(Vector3(11.8, 0.35, 0.42)), Props.STONE, _spot(side * 8.1, z) + Vector3.UP * 0.175)
	for i in 15:
		_k.part(scenery, _k.box(Vector3(4.4, 0.12, 0.31)), Props.WOOD, _spot(0, 4.0 + i * 0.33) + Vector3.UP * 0.07)
	for x: int in [-12, -6, 5, 11]:
		_k.part(scenery, _k.cyl(0.14, 0.18, 1.15, 8), Props.TIMBER, _spot(x, 4.3) + Vector3.UP * 0.55)
		_prop("barrel", x, 3.2)
	for i in 9:
		var a := _spot(5 + i * 0.38, 4.14) + Vector3.UP * 0.9
		_k.strip(scenery, a, a + Vector3(0.72, -0.75, 0.18), 0.035, Props.TIMBER)
		_k.strip(scenery, a, a + Vector3(-0.72, -0.75, 0.18), 0.035, Props.TIMBER)
