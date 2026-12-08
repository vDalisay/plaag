## A street of the Harbour (areas.gd): a quay along open water, built in the
## town street's stages (chunk_round.gd) and seen as a town street is.
##
## Every street is a strip of quay with its buildings at the back and a basin
## in front: the quay's wall at z = LIP, the water to the mole's wall at MOLE,
## the mole to the street's edge (harbour_kit.gd). Rows face the camera and away
## by turns (even rows +1, odd rows -1), so two basins meet across one mole and
## two quays meet back to back behind their buildings: an Exterminators' Square
## takes a quay-to-quay seam (round.gd square_cell), whole land with the water
## at its north and south. A basin runs on into the next street along unless
## that street is the harbour square, where it ends at a landing.
##
## Open water is a wall to the Colony, the Lead Rat and the Crowd: blockers
## flagged "water", which neither a Square nor a falling house takes away.
## Gangplanks, moored decks, jetties and footbridges are left open over it, so
## every basin can be crossed somewhere in each street but the square's.
extends "res://scripts/town/chunk.gd"

const Kit := preload("res://scripts/town/harbour_kit.gd")
const HarbourBoat := preload("res://scripts/town/harbour_boat.gd")
const LIP := Kit.LIP
const MOLE := Kit.MOLE
const HOUSE_Z := -9.2            # the buildings' middles; their fronts look out over the quay
const PLANK := 2.1               # a gangplank's open width

## The Harbour's street kinds (areas.gd HARBOUR_STREETS) and its rite's yard.
const KINDS_OF := ["quay", "wharf", "warehouses", "boatyard", "fish_market", "net_lofts", "harbour_square"]
const RITE := "quay_rite"

## Boats by their build: their plan (harbour_kit.gd half: a barge's square
## ends, a cog's bluff bow and broad stern at +x, a fishing boat pointed at
## both, a skiff's transom at +x), the rail and its sheer, whether one may walk
## its deck.
const BOATS := {
	"lighter": {"plan": Vector4(3.0, 0.5, 0.62, 0.62), "sheer": Vector2(0.12, 0.12), "rail": 0.22, "decked": true, "walk": true, "deck": 0.0},
	"cog": {"plan": Vector4(2.0, 0.62, 0.0, 0.42), "sheer": Vector2(0.75, 0.3), "rail": 0.42, "decked": true, "walk": true, "deck": 0.0},
	"fisher": {"plan": Vector4(2.0, 0.95, 0.0, 0.0), "sheer": Vector2(0.4, 0.3), "rail": 0.2, "decked": false, "walk": false, "deck": -0.26},
	"rowing": {"plan": Vector4(2.0, 0.8, 0.0, 0.4), "sheer": Vector2(0.26, 0.1), "rail": 0.16, "decked": false, "walk": false, "deck": -0.3},
}
const STOCKS := Vector4(2.0, 0.85, 0.0, 0.3)   # the boatyard's hull, a fishing boat's with a transom

var has_water := true
var runs_west := true            # the street's own -x (local) end runs on
var runs_east := true
var _models: Array[String] = []
var _harbour: Node3D             # the waterside: water, stone edges, boats; a Square leaves it
var _walk: Array[Rect2] = []     # local, open over the water
var _wet: Array[Rect2] = []      # local, open water
var _boats: Array[HarbourBoat] = []   # by the design's order; null where one went down before this was built
var _gone: Array[int] = []       # the boats the water has closed over
var _sinking: Array[int] = []    # the boats going down, the water open within their waterlines
var _basin: MeshInstance3D        # its Water

static var _cuts := {}
static var _waters := {}
static var _ends := {}
static var _grounds := {}
static var _hoist: ArrayMesh


## The theme by the same die a town street throws; the facing by its row.
static func harbour_plan(at: Vector2i, world_seed: int, themes: Array) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([world_seed, at])
	var theme: String = themes[rng.randi_range(0, themes.size() - 1)]
	return [RITE if theme == "rite" else theme, 1 if posmod(at.y, 2) == 0 else -1]


func begin(at: Vector2i, world_seed: int, themes: Array) -> void:
	coordinate = at
	chunk_seed = hash([world_seed, at])
	var planned := harbour_plan(at, world_seed, themes)
	kind = planned[0]
	facing = planned[1]
	origin = Vector3(at.x * SIZE, 0, at.y * SIZE)
	bounds = Rect2(Vector2(at * SIZE) - Vector2.ONE * SIZE / 2, Vector2.ONE * SIZE)
	_k = Props.new(chunk_seed)
	_collision = StaticBody3D.new()
	add_child(_collision)
	add_child(scenery)
	has_water = kind != "harbour_square"
	var town := get_parent()
	if has_water and town != null and town.has_method("harbour_runs"):
		var west := Vector2i.LEFT if facing > 0 else Vector2i.RIGHT
		runs_west = town.harbour_runs(at + west, at)
		runs_east = town.harbour_runs(at - west, at)
	runs_west = runs_west and has_water
	runs_east = runs_east and has_water
	for house: Array in design(kind)["houses"]:
		frontage.append(Vector3(house[1], HOUSE_Z, 0.0))
		_models.append(house[0])


## Whether this street's basin runs on into `from` next to it along its row.
func water_toward(from: Vector2i) -> bool:
	if not has_water:
		return false
	var west := Vector2i.LEFT if facing > 0 else Vector2i.RIGHT
	if from == coordinate + west:
		return runs_west
	if from == coordinate - west:
		return runs_east
	return false


func wander_spot() -> Vector3:
	return _spot(0.6, -1.4)


func build_house(slot: int) -> void:
	var lot := frontage[slot]
	var model := _models[slot]
	var pos := origin + Vector3(lot.x, 0, lot.y) * facing
	var yaw := lot.z + (180 if facing < 0 else 0)
	_place_kit_house({"pos": pos, "rot": yaw}, model, false, false)
	var root: Node3D = _houses.back().root
	var depth := 2.0
	match model:
		"warehouse":
			var hoist := MeshInstance3D.new()
			hoist.name = "Hoist"
			hoist.mesh = _hoist_mesh()
			hoist.material_override = Kit.material()
			root.add_child(hoist)
		"cottage":
			if kind in ["fish_market", "net_lofts"]:
				var board := _market_detail("sign_fish" if kind == "fish_market" else "sign_tankard", Vector3.ZERO, 0.0, PROP_SCALE)
				board.reparent(root, false)
				board.position = Vector3(-2.1, 1.35, depth + 0.18)
		"gabled_house_2":
			if kind == "quay":
				var board := _market_detail("sign_tankard", Vector3.ZERO, 0.0, PROP_SCALE)
				board.reparent(root, false)
				board.position = Vector3(-2.1, 1.35, 1.55 + 0.18)


## A warehouse's hoist: a beam out from under its eaves over the quay, a block,
## the rope and a crate on it, in the house's own frame so it goes with the
## house's cutaway.
static func _hoist_mesh() -> ArrayMesh:
	if _hoist == null:
		var cut := Kit.Cut.new()
		cut.beam(Vector3(1.2, 2.62, 1.6), Vector3(1.2, 2.74, 3.55), 0.2, 0.22, Kit.TAR)
		cut.beam(Vector3(1.2, 2.2, 2.0), Vector3(1.2, 2.66, 3.0), 0.12, 0.12, Kit.TAR)
		cut.post(Vector3(1.2, 2.32, 3.38), 0.12, 0.22, 8, Kit.TAR, Kit.TAR)
		Kit.rope(cut, Vector3(1.2, 2.34, 3.38), Vector3(1.2, 1.62, 3.38), 0.0, Kit.BONE, 0.045)
		Kit.crate(cut, Vector3(1.2, 1.05, 3.38), Vector3(0.82, 0.56, 0.7))
		_hoist = cut.commit()
	return _hoist


func _paved_width() -> float:
	return 0.0


func dress_ground() -> void:
	_add_water_walls()
	_lay_ground()
	var doors: Array = []
	for h: Dictionary in _houses:
		doors.append(h.house.door_position)
	var land := Rect2(Vector2(-14.0, -14.0), Vector2(28.0, LIP - 0.7 + 14.0))
	var a := _spot(land.position.x, land.position.y)
	var b := _spot(land.end.x, land.end.y)
	var street := Rect2(Vector2(minf(a.x, b.x), minf(a.z, b.z)), Vector2(absf(a.x - b.x), absf(a.z - b.z)))
	var info := {"streets": [street], "houses": _houses, "doors": doors, "chunk": true,
			"ruts": [Vector3(_spot(0.0, -2.4).z, origin.x - 14, origin.x + 14)]}
	var scatter := preload("res://scripts/world/ground_scatter.gd").new(self, _k, visual_stage, "slums", chunk_seed)
	scatter.build(info)


func pave() -> void:
	pass


func furnish() -> void:
	var plan := design(kind)
	for p: Array in plan["props"]:
		var piece := _prop(p[0], p[1], p[2], p[3], p[4])
		if p.size() > 5 and piece != null:
			piece.position.y = p[5]
	if _batch and not _yard_meshes.has(kind):
		_yard_parts = Node3D.new()
	_front_stock.clear()
	_dress_yards()
	var lamp: Vector2 = plan["lamp"]
	_k.lamp_post(scenery, _spot(lamp.x, lamp.y))
	# Solid pieces cut into the quay: the crane's platform, the nets' poles.
	for box: Array in _cut_of(kind, _cam())["solid"]:
		var r: Rect2 = box[0]
		_add_box(Transform3D(Basis.IDENTITY, _spot(r.get_center().x, r.get_center().y)), Vector3(r.size.x, box[1], r.size.y))
	_build_waterside()
	if _batch:
		_gather_scenery()


func place_scenery() -> void:
	super()
	var land: ArrayMesh = _cut_of(kind, _cam())["land"]
	if land != null:
		var quayside := MeshInstance3D.new()
		quayside.name = "Quayside"
		quayside.mesh = land
		quayside.material_override = Kit.material()
		quayside.position = origin
		quayside.rotation.y = PI if facing < 0 else 0.0
		scenery.add_child(quayside)


## Household stores by each building's door, and the street's own goods.
func _dress_yards() -> void:
	for i in frontage.size():
		var lot := frontage[i]
		var front := lot.y + 2.75
		_yard("barrel" if i % 2 == 0 else "grain_sack", lot.x + 2.3, front, 12, 1.05)
		_yard("crate_slatted" if i % 2 == 0 else "basket_grain", lot.x + 3.2, front - 0.1, -9)
	for y: Array in design(kind)["yard"]:
		_yard(y[0], y[1], y[2], y[3], y[4], y[5] if y.size() > 5 else 0.0)


## The z sign of the street's own frame that looks at the camera.
func _cam() -> float:
	return 1.0 if facing > 0 else -1.0


# ---------------------------------------------------------------- the water
func _build_waterside() -> void:
	_harbour = Node3D.new()
	_harbour.name = "Harbour"
	_harbour.position = origin
	_harbour.rotation.y = PI if facing < 0 else 0.0
	add_child(_harbour)
	var cut := _cut_of(kind, _cam())
	var side := MeshInstance3D.new()
	side.name = "Waterside"
	side.mesh = cut["waterside"]
	side.material_override = Kit.material()
	_harbour.add_child(side)
	# The boats, each a node of its own; one gone down this Area is not built again.
	_boats.clear()
	_gone.clear()
	_sinking.clear()
	var fates := _fates()
	var boats: Array[Dictionary] = cut["boats"]
	for i in boats.size():
		var fate: Dictionary = fates.get(i, {})
		if str(fate.get("stage", "moored")) == "gone":
			_boats.append(null)
			_gone.append(i)
			continue
		var boat := boats[i]
		var node := HarbourBoat.new()
		node.name = "Boat%d" % i
		node.index = i
		node.kind = boat["type"]
		node.cell = coordinate
		node.setup(boat["mesh"], boat["at"], boat["length"], boat["beam"], _cam())
		_harbour.add_child(node)
		node.set_char(float(fate.get("char", 0.0)))
		node.sinking.connect(_on_boat_sinking.bind(i))
		node.closed.connect(_on_boat_closed.bind(i))
		_boats.append(node)
	if not has_water:
		return
	var water := MeshInstance3D.new()
	water.name = "Water"
	water.mesh = _water_of(kind, runs_west, runs_east, _gone)
	water.material_override = Ink.water_material(false)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_harbour.add_child(water)
	_basin = water
	for east: bool in [false, true]:
		var runs := runs_east if east else runs_west
		var piece := MeshInstance3D.new()
		piece.name = ("Run" if runs else "End") + ("East" if east else "West")
		piece.mesh = _end_of(east, runs)
		piece.material_override = Kit.material()
		_harbour.add_child(piece)


## Open water as walls (flagged "water"), with the decks and planks left open;
## the bollards on the quay's edge with them.
func _add_water_walls() -> void:
	var cut := _cut_of(kind, _cam())
	_walk.assign(cut["walk"])
	_wet.clear()
	if has_water:
		var x0 := -Kit.HALF if runs_west else -Kit.HALF + Kit.STOP
		var x1 := Kit.HALF if runs_east else Kit.HALF - Kit.STOP
		_wet = open_water(x0, x1, _walk)
	for r: Rect2 in _wet:
		_add_box(Transform3D(Basis.IDENTITY, _spot(r.get_center().x, r.get_center().y)), Vector3(r.size.x, 0.8, r.size.y))
		_blockers.back()["water"] = true
		_blockers.back()["push_z"] = true
	for p: Vector2 in cut["posts"]:
		_add_box(Transform3D(Basis.IDENTITY, _spot(p.x, p.y)), Vector3(0.44, 0.8, 0.44))
		_blockers.back()["water"] = true


## The basin from x0 to x1 less what may be walked over it, as rectangles.
static func open_water(x0: float, x1: float, walk: Array[Rect2]) -> Array[Rect2]:
	var marks: Array[float] = [x0, x1]
	for r in walk:
		for x: float in [r.position.x, r.end.x]:
			if x > x0 and x < x1:
				marks.append(x)
	marks.sort()
	var out: Array[Rect2] = []
	for i in marks.size() - 1:
		var a := marks[i]
		var b := marks[i + 1]
		if b - a < 0.01:
			continue
		var mid := (a + b) * 0.5
		var spans: Array[Vector2] = []
		for r in walk:
			if r.position.x <= mid and r.end.x >= mid:
				spans.append(Vector2(maxf(r.position.y, LIP), minf(r.end.y, MOLE)))
		spans.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x < q.x)
		var z := LIP
		for s in spans:
			if s.x > z + 0.01:
				out.append(Rect2(a, z, b - a, s.x - z))
			z = maxf(z, s.y)
		if MOLE > z + 0.01:
			out.append(Rect2(a, z, b - a, MOLE - z))
	return out


## The basin's water; the boats in `gone` (by index) no longer in it to foam
## round, those `sinking` only as a ring of foam where their waterline was.
static func _water_of(street: String, west: bool, east: bool, gone: Array[int] = [], sinking: Array[int] = []) -> ArrayMesh:
	var key := "%s|%s|%s" % [street, west, east]
	if not gone.is_empty() or not sinking.is_empty():
		var sunk := gone.duplicate()
		sunk.sort()
		var going := sinking.duplicate()
		going.sort()
		key += "|%s|%s" % [sunk, going]
	if not _waters.has(key):
		var cut := _cut_of(street, 1.0)
		var ends: Array[float] = []
		var x0 := -Kit.HALF
		var x1 := Kit.HALF
		if not west:
			x0 += Kit.STOP
			ends.append(x0)
		if not east:
			x1 -= Kit.STOP
			ends.append(x1)
		var solids: Array[PackedVector2Array] = []
		solids.assign(cut["solids"])
		var boats: Array[Dictionary] = cut["boats"]
		var rings: Array[PackedVector2Array] = []
		for i in gone + sinking:
			if i >= 0 and i < boats.size():
				solids.erase(boats[i]["line"])
				if sinking.has(i) and not gone.has(i):
					rings.append(boats[i]["line"])
		_waters[key] = Kit.water(x0, x1, solids, ends, rings)
	return _waters[key]


static func _end_of(east: bool, runs: bool) -> ArrayMesh:
	var key := "%s|%s" % [east, runs]
	if not _ends.has(key):
		var cut := Kit.Cut.new()
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(["harbour_end", key])
		if runs:
			Kit.run_piece(cut, east, rng)
		else:
			Kit.end_piece(cut, east, rng)
		_ends[key] = cut.commit()
	return _ends[key]


func _lay_ground() -> void:
	if not _grounds.has(kind):
		var paths: Array[Vector2] = []
		for f in frontage:
			paths.append(Vector2(f.x + 0.6, f.y + 2.0))
		_grounds[kind] = _ground_mesh(paths, has_water)
	if StreetGround._paper == null:
		StreetGround._paper = ShaderMaterial.new()
		StreetGround._paper.shader = preload("res://shaders/ink/town_ground.gdshader")
		StreetGround._paper.set_shader_parameter("wash_texture", preload("res://Assets/ink/textures/wash.png"))
		StreetGround._paper.set_shader_parameter("albedo_texture", preload("res://Assets/ink/textures/town_ground.png"))
	var ground := MeshInstance3D.new()
	ground.mesh = _grounds[kind]
	ground.material_override = StreetGround._paper
	ground.position = origin
	ground.rotation.y = PI if facing < 0 else 0.0
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ground)


## The quay's earth and the mole's, as the town's paper: the basin is cut out.
static func _ground_mesh(paths: Array[Vector2], water: bool) -> ArrayMesh:
	var noise := FastNoiseLite.new()
	noise.frequency = 1.15
	var strips: Array[Vector2] = [Vector2(-14.0, 14.0)]
	if water:
		strips = [Vector2(-14.0, LIP + 0.05), Vector2(MOLE - 0.05, 14.0)]
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colours := PackedColorArray()
	var indices := PackedInt32Array()
	for strip in strips:
		var rows := maxi(1, ceili(strip.y - strip.x))
		var first := points.size()
		for x in 29:
			for j in rows + 1:
				var p := Vector2(x - 14.0, lerpf(strip.x, strip.y, float(j) / rows))
				points.append(Vector3(p.x, 0.0, p.y))
				normals.append(Vector3.UP)
				uvs.append(p / 4.7)
				colours.append(StreetGround._pigment(p, "harbour", paths, noise, 14.0))
		for x in 28:
			for j in rows:
				var a := first + x * (rows + 1) + j
				var b := a + rows + 1
				indices.append_array(PackedInt32Array([a, b, a + 1, b, b + 1, a + 1]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


# ---------------------------------------------------------------- hooks
## The quay's edges as world segments: {"a", "b", "out" (towards the water),
## "kind" ("lip", "mole", "end"), "cell"}.
func quay_lines() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not has_water:
		return out
	var x0 := -Kit.HALF if runs_west else -Kit.HALF + Kit.STOP
	var x1 := Kit.HALF if runs_east else Kit.HALF - Kit.STOP
	out.append({"a": _spot(x0, LIP), "b": _spot(x1, LIP), "out": Vector3(0, 0, facing), "kind": "lip", "cell": coordinate})
	out.append({"a": _spot(x0, MOLE), "b": _spot(x1, MOLE), "out": Vector3(0, 0, -facing), "kind": "mole", "cell": coordinate})
	if not runs_west:
		out.append({"a": _spot(x0, LIP), "b": _spot(x0, MOLE), "out": Vector3(facing, 0, 0), "kind": "end", "cell": coordinate})
	if not runs_east:
		out.append({"a": _spot(x1, LIP), "b": _spot(x1, MOLE), "out": Vector3(-facing, 0, 0), "kind": "end", "cell": coordinate})
	return out


## Moored boats in world terms: {"at", "yaw", "half" (along, across),
## "kind", "deck" (Rect2 one may stand in, or none), "gangplanks" ([{"a" on
## the stone, "b" on the deck, "to" "lip"/"mole"}]), "cell", "index" (its
## place in the street), "stage" ("moored", "list" or "gone")}. A boat that
## went down is still listed: its deck and planks stay in the nav (HULL.md).
func boat_list() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var boats: Array[Dictionary] = _cut_of(kind, _cam())["boats"]
	for i in boats.size():
		var boat := boats[i]
		var at: Vector2 = boat["at"]
		var planks: Array[Dictionary] = []
		for plank: Dictionary in boat["planks"]:
			var land: Vector2 = plank["land"]
			var deck: Vector2 = plank["deck"]
			planks.append({"a": _spot(land.x, land.y), "b": _spot(deck.x, deck.y), "to": plank["to"]})
		var entry := {"at": _spot(at.x, at.y), "yaw": 0.0 if facing > 0 else PI, "half": Vector2(boat["length"], boat["beam"]) * 0.5,
				"kind": boat["type"], "gangplanks": planks, "cell": coordinate, "index": i, "stage": boat_stage(i)}
		if boat.has("walk"):
			entry["deck"] = _world_rect(boat["walk"])
		out.append(entry)
	return out


## The boat at `index` as a node, or null (not built yet, or gone down before
## this street was built).
func boat_node(index: int) -> HarbourBoat:
	if index < 0 or index >= _boats.size():
		return null
	return _boats[index]


func boat_stage(index: int) -> String:
	if index < _boats.size():
		var node := _boats[index]
		return "gone" if node == null else node.stage
	var fate: Dictionary = _fates().get(index, {})
	return str(fate.get("stage", "moored"))


## What became of this street's boats before it was built: index -> {"stage", "char"}.
func _fates() -> Dictionary:
	var town := get_parent()
	if town != null and town.has_method("boat_fates_of"):
		return town.boat_fates_of(coordinate)
	return {}


## A boat has begun to go down: the water within its waterline is open water,
## foaming along the line.
func _on_boat_sinking(index: int) -> void:
	if not _sinking.has(index) and not _gone.has(index):
		_sinking.append(index)
		_refresh_basin()


## The water has closed over a boat: its waterline leaves the water.
func _on_boat_closed(index: int) -> void:
	_sinking.erase(index)
	if not _gone.has(index):
		_gone.append(index)
	_refresh_basin()


func _refresh_basin() -> void:
	if _basin != null and is_instance_valid(_basin):
		_basin.mesh = _water_of(kind, runs_west, runs_east, _gone, _sinking)


## True if p stands over open water in this street.
func in_open_water(p: Vector3) -> bool:
	var l := (p - origin) * facing
	for r in _wet:
		if r.has_point(Vector2(l.x, l.z)):
			return true
	return false


func _world_rect(r: Rect2) -> Rect2:
	var a := _spot(r.position.x, r.position.y)
	var b := _spot(r.end.x, r.end.y)
	return Rect2(Vector2(minf(a.x, b.x), minf(a.z, b.z)), Vector2(absf(a.x - b.x), absf(a.z - b.z)))


# ---------------------------------------------------------------- the streets
## What stands in each kind of street, in its own frame (x along the quay, z
## out over the water). Houses stand at HOUSE_Z looking out; boats lie along x;
## planks name the x they cross at and the stone they reach.
static func design(street: String) -> Dictionary:
	var d := {"houses": [], "boats": [], "jetties": [], "bollards": [], "coils": [], "nets": [], "props": [], "yard": [],
			"lamp": Vector2(2.0, 1.4), "crane": Vector3.INF, "slip": Vector2.INF, "steps": Vector2.INF, "stocks": Vector4.INF,
			"timber": [], "anchor": Vector2.INF, "oars": Vector3.INF, "square": false}
	match street:
		"quay":
			d.houses = [["gabled_house_2", -8.0], ["cottage", 3.6]]
			d.boats = [
				{"type": "lighter", "at": Vector2(2.2, 7.3), "length": 9.0, "beam": 3.4, "planks": [[0.4, "lip"], [3.8, "mole"]]},
				{"type": "fisher", "at": Vector2(-6.8, 5.05), "length": 5.0, "beam": 1.9, "planks": []},
				{"type": "rowing", "at": Vector2(-6.0, 10.2), "length": 4.2, "beam": 1.6, "planks": []},
			]
			d.bollards = [[-9.6, "lip"], [-3.6, "lip"], [7.6, "lip"], [10.6, "lip"], [-1.2, "mole"], [7.4, "mole"]]
			d.coils = [Vector2(-2.3, 2.0), Vector2(9.2, 1.9)]
			d.nets = [[10.2, -4.9, 3.4, 2.4]]
			d.props = [["barrel", 7.6, -5.9, 0.0, 1.25], ["barrel", 8.5, -6.4, 30.0, 1.25], ["crate", 12.0, -6.0, 12.0, 1.25],
					["handcart", -3.2, -5.4, 70.0, 1.25]]
			d.yard = [["bucket", -0.9, 1.6, 0.0, 1.0], ["basket_grain", -4.8, 1.3, 20.0, 1.0], ["fish_board", -10.0, 1.2, 8.0, 1.0]]
			d.lamp = Vector2(-5.2, 1.3)
		"wharf":
			d.houses = [["warehouse", -8.2], ["gabled_house_1", 7.0]]
			d.jetties = [[-8.4, -3.6, false]]
			d.boats = [
				{"type": "cog", "at": Vector2(3.7, 7.3), "length": 12.0, "beam": 4.6, "planks": [[2.0, "lip"], [4.6, "mole"]]},
			]
			d.bollards = [[-10.6, "lip"], [-1.8, "lip"], [8.2, "lip"], [-10.0, "mole"], [-1.6, "mole"], [9.2, "mole"]]
			d.coils = [Vector2(-2.6, 1.9), Vector2(6.8, 2.1)]
			d.props = [["barrel", -7.6, 5.6, 0.0, 1.25, 0.07], ["crate", -7.5, 8.6, 6.0, 1.25, 0.07],
					["grain_sack", -10.8, -6.3, 0.0, 1.25], ["grain_sack", -9.9, -6.6, 40.0, 1.25], ["barrel", -5.4, -6.2, 0.0, 1.25],
					["handcart", 2.4, -5.6, 80.0, 1.25], ["crate_slatted", 10.2, -5.8, 0.0, 1.25]]
			d.yard = [["basket_grain", 0.4, 1.7, 0.0, 1.0], ["bucket", -4.4, 1.9, 0.0, 1.0]]
			d.lamp = Vector2(0.9, 1.5)
		"warehouses":
			d.houses = [["warehouse", -8.0], ["warehouse", 6.2]]
			d.crane = Vector3(-5.6, 1.0, 5.3)
			d.boats = [
				{"type": "lighter", "at": Vector2(-2.6, 7.4), "length": 9.0, "beam": 3.4, "planks": [[-0.9, "lip"], [-4.4, "mole"]]},
				{"type": "fisher", "at": Vector2(5.8, 5.1), "length": 5.0, "beam": 1.9, "planks": []},
				{"type": "rowing", "at": Vector2(6.4, 10.3), "length": 4.2, "beam": 1.6, "planks": []},
			]
			d.bollards = [[-10.8, "lip"], [2.6, "lip"], [9.6, "lip"], [-8.4, "mole"], [0.8, "mole"], [8.8, "mole"]]
			d.coils = [Vector2(1.6, 2.0), Vector2(-9.4, 1.8)]
			d.props = [["barrel", -11.4, -6.3, 0.0, 1.25], ["barrel", -10.5, -6.5, 20.0, 1.25], ["grain_sack", -6.0, -6.2, 0.0, 1.25],
					["crate", 3.0, -6.3, 0.0, 1.25], ["crate", 4.2, -6.2, 10.0, 1.25], ["barrel", 9.6, -6.2, 0.0, 1.25],
					["handcart", 12.3, -4.8, 95.0, 1.25]]
			d.lamp = Vector2(11.4, 1.3)
		"boatyard":
			d.houses = [["workshop", 5.0]]
			d.stocks = Vector4(-5.6, -3.0, 10.0, 3.6)
			d.slip = Vector2(-9.4, -5.6)
			d.jetties = [[3.0, 5.2, false]]
			d.boats = [
				{"type": "rowing", "at": Vector2(-1.4, 6.2), "length": 4.2, "beam": 1.6, "planks": []},
				{"type": "rowing", "at": Vector2(7.6, 9.9), "length": 4.0, "beam": 1.5, "planks": []},
				{"type": "fisher", "at": Vector2(-3.4, 10.0), "length": 4.8, "beam": 1.8, "planks": []},
			]
			d.bollards = [[-3.0, "lip"], [1.6, "lip"], [8.8, "lip"], [-8.0, "mole"], [-0.6, "mole"], [6.8, "mole"]]
			d.coils = [Vector2(0.4, 2.0)]
			d.timber = [[-11.4, -9.4, 3.6, 4], [-1.4, -8.8, 3.0, 3]]
			d.props = [["plank_trestle", 1.0, -6.6, 80.0, 1.25], ["log_pile", -6.2, -9.6, 4.0, 1.25], ["barrel", 11.6, -6.2, 0.0, 1.25]]
			d.yard = [["cooper_frame", 12.2, -1.6, 17.0, 1.0], ["bucket", 2.6, -4.6, 0.0, 1.0]]
			d.lamp = Vector2(1.8, 1.2)
		"fish_market":
			d.houses = [["inn", -8.4], ["cottage", 7.4]]
			d.steps = Vector2(-3.8, -6.0)
			d.boats = [
				{"type": "fisher", "at": Vector2(-5.0, 5.45), "length": 5.0, "beam": 1.9, "planks": []},
				{"type": "fisher", "at": Vector2(-4.4, 9.9), "length": 4.8, "beam": 1.8, "planks": []},
				{"type": "lighter", "at": Vector2(5.2, 7.6), "length": 9.0, "beam": 3.4, "planks": [[3.0, "lip"], [7.0, "mole"]]},
			]
			d.bollards = [[-9.2, "lip"], [-2.4, "lip"], [9.6, "lip"], [-7.6, "mole"], [1.0, "mole"], [9.4, "mole"]]
			d.props = [["stall_striped", -2.2, -3.6, 0.0, 0.95], ["stall_plain", 2.8, -3.4, 0.0, 0.95]]
			d.yard = [["fish_board", -5.0, 1.4, 6.0, 1.0], ["fish_board", 5.2, 1.7, -12.0, 1.15], ["fish_rack", -1.0, 1.9, -6.0, 1.15],
					["basket_grain", -3.0, 1.5, 15.0, 1.0], ["bucket", 0.8, 1.8, 0.0, 1.0], ["wash_tub", 6.4, 0.6, -8.0, 1.0],
					["fish_rack", 10.4, -4.4, 65.0, 1.0]]
			d.lamp = Vector2(0.4, 1.0)
		"net_lofts":
			d.houses = [["gabled_house_2", -8.6], ["gabled_house_2", 3.4], ["cottage", 10.6]]
			d.nets = [[-8.6, -5.3, 4.4, 2.6], [3.4, -5.3, 4.0, 2.6]]
			d.coils = [Vector2(9.0, -5.8), Vector2(10.3, -5.4), Vector2(-3.2, 2.0)]
			d.anchor = Vector2(12.2, -6.9)
			d.oars = Vector3(7.7, -6.9, 4)
			d.boats = [
				{"type": "lighter", "at": Vector2(-4.0, 7.2), "length": 9.0, "beam": 3.4, "planks": [[-2.2, "lip"], [-5.6, "mole"]]},
				{"type": "rowing", "at": Vector2(5.2, 5.0), "length": 4.2, "beam": 1.6, "planks": []},
				{"type": "rowing", "at": Vector2(6.8, 10.1), "length": 4.2, "beam": 1.6, "planks": []},
			]
			d.bollards = [[-10.8, "lip"], [0.4, "lip"], [6.0, "lip"], [-9.0, "mole"], [-1.6, "mole"], [9.4, "mole"]]
			d.props = [["barrel", 12.0, -5.4, 0.0, 1.25]]
			d.lamp = Vector2(0.9, 1.1)
		"harbour_square":
			# The fish market's open ground: the shrine the fishwives pray at, the
			# well, stalls, the notice post, the stocks.
			d.square = true
			d.houses = [["gabled_house_2", -8.4], ["gabled_house_1", 7.6]]
			d.props = [["votive_shrine", 3.2, 7.4, 0.0, 1.4], ["well", -4.4, 8.6, 0.0, 1.4], ["bench", 7.4, 10.2, 0.0, 1.25],
					["barrel", -11.0, -6.2, 0.0, 1.25], ["handcart", -7.4, 11.2, 10.0, 1.25], ["stall_striped", 9.8, 5.2, 0.0, 0.95],
					["notice_post", 0.4, 4.6, 0.0, 1.25], ["stocks", -10.6, 5.6, 80.0, 1.25], ["market_pennon", 5.6, 4.2, 0.0, 1.25]]
			d.yard = [["bucket", -3.0, 8.3, 0.0, 1.0], ["trough", -6.0, 8.8, 70.0, 1.0], ["fish_board", 8.6, 7.2, 10.0, 1.0],
					["fish_rack", 11.2, 9.4, 70.0, 1.0]]
			d.lamp = Vector2(-1.0, 4.2)
		_:
			# A rite's yard: the quay with its middle left open for what will stand there.
			d.houses = [["cottage", -10.6], ["gabled_house_1", 7.4]]
			d.boats = [
				{"type": "lighter", "at": Vector2(1.6, 7.3), "length": 9.0, "beam": 3.4, "planks": [[0.2, "lip"], [3.2, "mole"]]},
				{"type": "fisher", "at": Vector2(-6.8, 5.0), "length": 5.0, "beam": 1.9, "planks": []},
				{"type": "rowing", "at": Vector2(-6.6, 10.2), "length": 4.2, "beam": 1.6, "planks": []},
			]
			d.bollards = [[-9.0, "lip"], [-3.0, "lip"], [7.4, "lip"], [-1.6, "mole"], [6.8, "mole"]]
			d.coils = [Vector2(8.4, 2.0)]
			d.lamp = Vector2(6.0, 1.3)
	return d


## The street's stone, timber and boats, cut once per kind and side: the
## waterside mesh (kept by a Square), the quayside one (in the scenery a Square
## clears), what may be walked over the water, the boats (each with its own
## mesh, "mesh", and waterline, "line"), the solid footprints on the quay, the
## bollards, and the outlines the water foams round.
static func _cut_of(street: String, cam: float) -> Dictionary:
	var key := "%s|%d" % [street, int(cam)]
	if _cuts.has(key):
		return _cuts[key]
	var d := design(street)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["harbour", street])
	var side := Kit.Cut.new()
	var land := Kit.Cut.new()
	var land_used := false
	var walk: Array[Rect2] = []
	var solids: Array[PackedVector2Array] = []
	var solid: Array = []
	var posts: Array[Vector2] = []
	var boats: Array[Dictionary] = []
	var water: bool = not d.square
	if water:
		Kit.quay_edge(side, -Kit.HALF + Kit.STOP, Kit.HALF - Kit.STOP, LIP, 1.0, rng)
		Kit.quay_edge(side, -Kit.HALF + Kit.STOP, Kit.HALF - Kit.STOP, MOLE, -1.0, rng)
	for b: Array in d.bollards:
		var z: float = LIP - 0.3 if b[1] == "lip" else MOLE + 0.3
		Kit.bollard(side, Vector3(b[0], 0.07, z))
		posts.append(Vector2(b[0], z))
	for c: Vector2 in d.coils:
		var near_water := c.y > LIP - 1.4
		Kit.coil(side if near_water else land, Vector3(c.x, 0.0 if not near_water else 0.03, c.y), rng.randf_range(0.36, 0.48))
		land_used = land_used or not near_water
	for j: Array in d.jetties:
		var x0: float = j[0]
		var x1: float = j[1]
		Kit.jetty(side, x0, x1, LIP - 0.35, MOLE + 0.35, rng, j[2], cam)
		walk.append(Rect2(x0 + 0.1, LIP - 0.7, x1 - x0 - 0.2, MOLE - LIP + 1.4))
		solids.append(Kit.rect_outline(Rect2(x0, LIP, x1 - x0, MOLE - LIP)))
	# Each boat is cut on its own (harbour_boat.gd), its planks into the stone's.
	var own: Array[Kit.Cut] = []
	for boat: Dictionary in d.boats:
		own.append(Kit.Cut.new())
		boats.append(_boat(own.back(), side, boat, cam, rng, walk, solids, posts))
	# Mooring lines from the bow and stern of each boat to the nearest bollards:
	# they go with the boat.
	for i in boats.size():
		var boat := boats[i]
		var at: Vector2 = boat["at"]
		var half: float = boat["length"] * 0.5
		for end: float in [-1.0, 1.0]:
			var tip := Vector2(at.x + end * (half - 0.6), at.y)
			var best := Vector2.INF
			for p in posts:
				if absf(p.x - tip.x) < 4.5 and (best == Vector2.INF or p.distance_to(tip) < best.distance_to(tip)):
					best = p
			if best != Vector2.INF:
				Kit.rope(own[i], Vector3(best.x, 0.45, best.y), Vector3(tip.x, 0.16, tip.y + signf(best.y - tip.y) * boat["beam"] * 0.3), 0.3)
		boat["mesh"] = own[i].commit()
	if d.crane != Vector3.INF:
		var crane: Vector3 = d.crane
		Kit.crane(land, Vector2(crane.x, crane.y), crane.z, 1.3)
		land_used = true
		solid.append([Rect2(crane.x - 1.7, crane.y - 1.15, 3.4, 2.3), 1.2])
	for n: Array in d.nets:
		Kit.net(land, n[0], n[1], n[2], n[3], cam, rng)
		land_used = true
		solid.append([Rect2(n[0] - n[2] * 0.5 - 0.1, n[1] - 0.15, n[2] + 0.2, 0.3), 1.0])
	if d.slip != Vector2.INF:
		var slip: Vector2 = d.slip
		_slipway(side, slip.x, slip.y)
		solids.append(Kit.rect_outline(Rect2(slip.x, LIP, slip.y - slip.x, 5.0)))
	if d.steps != Vector2.INF:
		var steps: Vector2 = d.steps
		_landing_steps(side, steps.x, steps.y)
		solids.append(Kit.rect_outline(Rect2(minf(steps.x, steps.y), LIP, absf(steps.x - steps.y), 1.25)))
	if d.stocks != Vector4.INF:
		var s: Vector4 = d.stocks
		_on_stocks(land, Vector2(s.x, s.y), s.z, s.w, cam, rng)
		land_used = true
		solid.append([Rect2(s.x - s.z * 0.5, s.y - s.w * 0.5 - 1.0, s.z, s.w + 2.0), 1.4])
	for t: Array in d.timber:
		Kit.timber_stack(land, Vector2(t[0], t[1]), t[2], t[3], rng)
		land_used = true
		solid.append([Rect2(t[0] - t[2] * 0.5, t[1] - 0.65, t[2], 1.3), 0.8])
	if d.anchor != Vector2.INF:
		var a: Vector2 = d.anchor
		Kit.anchor(land, Vector3(a.x, 0.0, a.y), cam)
		land_used = true
	if d.oars != Vector3.INF:
		var o: Vector3 = d.oars
		Kit.oars(land, o.x, o.y, cam, int(o.z), rng)
		land_used = true
	var out := {"waterside": side.commit(), "land": land.commit() if land_used else null, "walk": walk, "boats": boats,
			"solids": solids, "solid": solid, "posts": posts}
	_cuts[key] = out
	return out


## One boat cut into `cut`, its planks into `stone`, what may be
## walked of it added to `walk` and its waterline to `solids`; returns it as the
## hooks tell it, with its waterline ("line").
static func _boat(cut: Kit.Cut, stone: Kit.Cut, boat: Dictionary, cam: float, rng: RandomNumberGenerator, walk: Array[Rect2],
		solids: Array[PackedVector2Array], posts: Array[Vector2]) -> Dictionary:
	var build: Dictionary = BOATS[boat["type"]]
	var at: Vector2 = boat["at"]
	var length: float = boat["length"]
	var beam: float = boat["beam"]
	var plan: Vector4 = build["plan"]
	var deck: float = build["deck"]
	var openings: Array[Vector2] = []
	for plank: Array in boat["planks"]:
		openings.append(Vector2(plank[0], -1.0 if plank[1] == "lip" else 1.0))
	var line := Kit.hull(cut, at, length, beam, plan, deck, Kit.WATER_Y - 0.06, cam, rng, build["decked"], openings, build["rail"],
			3 if boat["type"] == "cog" else 2, build["sheer"])
	solids.append(line)
	var out := {"type": boat["type"], "at": at, "length": length, "beam": beam, "planks": [], "line": line}
	if build["walk"]:
		# The waist, where the deck keeps nine tenths of its breadth.
		var inner_l := length - 0.5
		var inner_h := (beam - 0.36) * 0.5
		var x0 := at.x - Kit.reach(plan, 0.9, -1.0) * inner_l * 0.5
		var x1 := at.x + Kit.reach(plan, 0.9, 1.0) * inner_l * 0.5
		var r := Rect2(x0, at.y - inner_h * 0.88, x1 - x0, inner_h * 1.76)
		if boat["type"] == "cog":
			r.size.x = minf(r.size.x, at.x + length * 0.2 - r.position.x)
		walk.append(r)
		out["walk"] = r
		for plank: Array in boat["planks"]:
			var x: float = plank[0]
			var hb := Kit.half_beam(at, length, beam, plan, x)
			if plank[1] == "lip":
				var on := at.y - hb + 0.35
				Kit.gangplank(stone, x, LIP - 0.45, on, 0.12, deck + 0.05, PLANK - 0.3, rng)
				walk.append(Rect2(x - PLANK * 0.5, LIP - 0.7, PLANK, r.position.y + 0.4 - (LIP - 0.7)))
				out["planks"].append({"land": Vector2(x, LIP - 0.45), "deck": Vector2(x, on), "to": "lip"})
			else:
				var on := at.y + hb - 0.35
				Kit.gangplank(stone, x, on, MOLE + 0.45, deck + 0.05, 0.12, PLANK - 0.3, rng)
				walk.append(Rect2(x - PLANK * 0.5, r.end.y - 0.4, PLANK, MOLE + 0.7 - (r.end.y - 0.4)))
				out["planks"].append({"land": Vector2(x, MOLE + 0.45), "deck": Vector2(x, on), "to": "mole"})
	match boat["type"]:
		"cog":
			_cog_rig(cut, at, length, beam, cam, rng)
			posts.append(Vector2(at.x - 0.6, at.y))
		"lighter":
			# Its cargo stowed at the ends, clear of the way across.
			for end: float in [-1.0, 1.0]:
				var x := at.x + end * (length * 0.5 - 1.25)
				Kit.crate(cut, Vector3(x, deck, at.y - 0.45), Vector3(0.9, 0.6, 0.8))
				Kit.crate(cut, Vector3(x - end * 0.15, deck, at.y + 0.5), Vector3(0.8, 0.55, 0.75))
		"fisher":
			for k in 2:
				var x := at.x + (k - 0.5) * length * 0.32
				var hb := Kit.half_beam(at, length, beam, plan, x) - 0.12
				cut.block(x - 0.12, x + 0.12, at.y - hb, at.y + hb, deck, deck + 0.14, Kit.PLANK, Kit.GREY, 0.02)
			# A heap of net in the stern, two oars across.
			var heap := PackedVector2Array()
			for k in 9:
				var a := TAU * float(k) / 9.0
				heap.append(Vector2(at.x + length * 0.26 + cos(a) * rng.randf_range(0.42, 0.62), at.y + sin(a) * rng.randf_range(0.3, 0.45)))
			cut.prism(heap, deck - 0.02, deck + 0.24, 0.12, Kit.TAR, Kit.TAR)
			cut.beam(Vector3(at.x - length * 0.4, deck + 0.24, at.y - 0.2), Vector3(at.x + length * 0.1, deck + 0.24, at.y + 0.1), 0.07, 0.07, Kit.PLANK)
		"rowing":
			# Two thwarts, and the oars shipped along the sides, blades forward.
			for f: float in [-0.14, 0.16]:
				var x := at.x + f * length
				var hb := Kit.half_beam(at, length, beam, plan, x) - 0.1
				cut.block(x - 0.11, x + 0.11, at.y - hb, at.y + hb, deck, deck + 0.12, Kit.PLANK, Kit.GREY, 0.02)
			for side: float in [-1.0, 1.0]:
				var z := at.y + side * (beam * 0.5 - 0.3)
				var loom := Vector3(at.x + length * 0.3, deck + 0.17, z)
				var neck := Vector3(at.x - length * 0.18, deck + 0.17, z - side * 0.04)
				cut.beam(loom, neck, 0.07, 0.07, Kit.PLANK)
				cut.beam(neck, neck + Vector3(-length * 0.16, 0.0, -side * 0.03), 0.16, 0.03, Kit.TAR)
	return out


## The cog's stern castle, its mast, the yard with the sail furled on it, and
## the shrouds to its rails.
static func _cog_rig(cut: Kit.Cut, at: Vector2, length: float, beam: float, cam: float, rng: RandomNumberGenerator) -> void:
	var x0 := at.x + length * 0.2
	var x1 := at.x + length * 0.43
	var hb := Kit.half_beam(at, length, beam, BOATS["cog"]["plan"], x1) - 0.15
	cut.block(x0, x1, at.y - hb, at.y + hb, 0.0, 1.25, Kit.PLANK, Kit.TAR, 0.03)
	cut.block(x0 - 0.12, x0 + 0.06, at.y - hb, at.y + hb, 1.25, 1.62, Kit.TAR, Kit.TAR)
	cut.block(x0, x1, at.y + cam * hb - 0.09, at.y + cam * hb + 0.09, 1.25, 1.6, Kit.BONE, Kit.TAR)
	var mast := Vector3(at.x - 0.6, 0.0, at.y)
	cut.post(mast, 0.2, 7.6, 10, Kit.TAR, Kit.TAR, 0.14)
	var yard_y := 6.3
	cut.beam(mast + Vector3(0.0, yard_y, -beam * 0.62), mast + Vector3(0.0, yard_y + 0.1, beam * 0.62), 0.16, 0.16, Kit.TAR)
	# The furled sail: a fat roll of bone along the yard, tied in black.
	var last := Vector3.ZERO
	for k in 8:
		var t := float(k) / 7.0
		var z := lerpf(-beam * 0.58, beam * 0.58, t)
		var p := mast + Vector3(0.05, yard_y - 0.2 - 0.18 * sin(t * PI), z)
		if k > 0:
			cut.beam(last, p, 0.36, 0.34, Kit.BONE, Kit.BONE)
			cut.beam(last + (p - last) * 0.48 + Vector3(0.0, 0.0, 0.0), last + (p - last) * 0.56, 0.4, 0.38, Kit.TAR)
		last = p
	for side: float in [-1.0, 1.0]:
		for k in 2:
			var x := mast.x + (k * 1.1 - 0.4)
			var hz := Kit.half_beam(at, length, beam, BOATS["cog"]["plan"], x)
			cut.beam(mast + Vector3(0.0, 6.9, 0.0), Vector3(x, 0.42, at.y + side * hz), 0.05, 0.05, Kit.TAR)
	cut.beam(mast + Vector3(0.0, 7.4, 0.0), Vector3(at.x - length * 0.5, 0.5, at.y), 0.05, 0.05, Kit.TAR)


## The slipway: one ramp of planks from the quay down under the water, its
## seams cut along it, the ends of the sleepers under it showing black at its
## sides, a black runner either side.
static func _slipway(cut: Kit.Cut, x0: float, x1: float) -> void:
	var top := Vector3(0.0, 0.05, LIP - 1.4)
	var bottom := Vector3(0.0, Kit.WATER_Y - 0.3, LIP + 5.0)
	cut.quad(Vector3(x0, top.y, top.z), Vector3(x1, top.y, top.z), Vector3(x1, bottom.y, bottom.z), Vector3(x0, bottom.y, bottom.z), Vector3(0.0, 1.0, 0.3), Kit.PLANK)
	cut.quad(Vector3(x0, top.y - 0.12, top.z), Vector3(x1, top.y - 0.12, top.z), Vector3(x1, top.y, top.z), Vector3(x0, top.y, top.z), Vector3(0.0, 0.0, -1.0), Kit.TAR)
	var lift := Vector3(0.0, 0.008, 0.0)
	var x := x0 + 0.38
	var k := 0
	while x < x1 - 0.2:
		cut.quad(Vector3(x - 0.022, top.y, top.z) + lift, Vector3(x + 0.022, top.y, top.z) + lift, Vector3(x + 0.022, bottom.y, bottom.z) + lift,
				Vector3(x - 0.022, bottom.y, bottom.z) + lift, Vector3.UP, Kit.BLACK)
		# Here and there a butt joint across the board.
		if k % 3 == 1:
			var j := top.lerp(bottom, 0.3 + 0.13 * float(k % 4))
			cut.quad(Vector3(x, j.y, j.z - 0.02) + lift, Vector3(x + 0.38, j.y, j.z - 0.02) + lift, Vector3(x + 0.38, j.y, j.z + 0.02) + lift,
					Vector3(x, j.y, j.z + 0.02) + lift, Vector3.UP, Kit.BLACK)
		x += 0.38 + 0.04 * float(k % 3)
		k += 1
	for s in 7:
		var p := top.lerp(bottom, (float(s) + 0.5) / 7.0)
		for edge: float in [x0 - 0.22, x1 + 0.22]:
			cut.beam(Vector3((x0 + x1) * 0.5, p.y - 0.1, p.z), Vector3(edge, p.y - 0.1, p.z), 0.18, 0.14, Kit.TAR)
	for edge: float in [x0 - 0.1, x1 + 0.1]:
		cut.beam(Vector3(edge, top.y + 0.06, top.z), Vector3(edge, bottom.y + 0.06, bottom.z), 0.2, 0.2, Kit.TAR)

## Steps down the quay's wall to the water, from x0 down towards x1.
static func _landing_steps(cut: Kit.Cut, x0: float, x1: float) -> void:
	var dir := signf(x1 - x0)
	var n := 4
	var tread := absf(x1 - x0) / n
	var tones := [Kit.WORN, Kit.WALL, Kit.WALL, Kit.WET]
	for k in n:
		var a := x0 + dir * tread * k
		var b := a + dir * tread
		var y := -0.14 - k * 0.15
		cut.block(minf(a, b), maxf(a, b), LIP, LIP + 1.25, Kit.WATER_Y - 0.12, y, tones[k], Kit.BLACK, 0.03)
		if k < n - 1:
			# The nosing, worn bright where feet go down.
			cut.block(minf(b, b - dir * 0.1), maxf(b, b - dir * 0.1), LIP + 0.06, LIP + 1.18, y - 0.01, y + 0.012, Kit.BONE, Kit.BONE)
	# Its outer side, a wall of its own down to the water.
	cut.block(minf(x0, x1), maxf(x0, x1), LIP + 1.25, LIP + 1.4, Kit.WATER_Y - 0.12, 0.0, Kit.STONE, Kit.WALL, 0.02)


## A hull being built on stocks: the planked hull black with its bone laps,
## its inside open to the sky, the stern ceiled black, the frames standing up
## across the rest in bone pairs from the keelson to the rail and bare over the
## sheer at the bow, the stem post, keel blocks and the shores that hold it up.
static func _on_stocks(cut: Kit.Cut, at: Vector2, length: float, beam: float, cam: float, rng: RandomNumberGenerator) -> void:
	for f: float in [-0.32, 0.0, 0.32]:
		cut.block(at.x + f * length - 0.3, at.x + f * length + 0.3, at.y - 0.45, at.y + 0.45, 0.0, 0.42, Kit.TAR, Kit.BLACK, 0.02)
	var floor_y := 0.72
	var rail := 1.2
	var sheer := Vector2(0.5, 0.35)
	Kit.hull(cut, at, length, beam, STOCKS, floor_y, 0.4, cam, rng, false, [], rail, 3, sheer)
	var inner_l := length - 0.5
	var inner_h := (beam - 0.36) * 0.5
	var low := floor_y + 0.08
	# The stern's ceiling is in: black inside, one or two of its seams catching
	# the light and running out where the frames begin.
	var ceiled := at.x - inner_l * rng.randf_range(0.16, 0.24)
	cut.beam(Vector3(ceiled - 0.35, floor_y + 0.05, at.y), Vector3(at.x + inner_l * 0.46, floor_y + 0.05, at.y), 0.22, 0.1, Kit.PLANK, Kit.TAR)
	for side: float in [-1.0, 1.0]:
		for lift: float in [0.32, 0.62]:
			if lift > 0.5 and side < 0.0:
				continue
			var seam: Array[Vector3] = []
			for k in 4:
				var sx := lerpf(at.x - inner_l * 0.4, ceiled - 0.2, float(k) / 3.0)
				var sb := inner_h * Kit.half(clampf((sx - at.x) / (inner_l * 0.5), -1.0, 1.0), STOCKS) * (0.55 + lift * 0.5)
				seam.append(Vector3(sx, low + lift * (rail - 0.1), at.y + side * sb))
			for k in 3:
				cut.beam(seam[k], seam[k + 1], 0.07 - 0.015 * k, 0.04, Kit.PLANK)
	# The frames, doubled, the gaps between the pairs uneven; here and there a
	# futtock not yet up on one side.
	var x := ceiled
	var pair := false
	while x < at.x + inner_l * 0.44:
		var t := (x - at.x) / (length * 0.5)
		var hb := inner_h * Kit.half(clampf((x - at.x) / (inner_l * 0.5), -1.0, 1.0), STOCKS) - 0.05
		var top := floor_y + rail + (sheer.x if t < 0.0 else sheer.y) * pow(absf(t), 2.4) - 0.04
		var tops := Vector2(top, top)
		if rng.randf() < 0.24 and t < 0.3:
			if rng.randf() < 0.5:
				tops.x = lerpf(low + 0.25, top, 0.45)
			else:
				tops.y = lerpf(low + 0.25, top, 0.45)
		var path: Array[Vector3] = [Vector3(x, tops.x, at.y - hb * (0.8 if tops.x < top else 1.0)), Vector3(x, low + 0.25, at.y - hb * 0.62),
				Vector3(x, low, at.y - hb * 0.2), Vector3(x, low, at.y + hb * 0.2), Vector3(x, low + 0.25, at.y + hb * 0.62),
				Vector3(x, tops.y, at.y + hb * (0.8 if tops.y < top else 1.0))]
		for k in path.size() - 1:
			cut.beam(path[k], path[k + 1], 0.13, 0.11, Kit.PLANK, Kit.TAR)
		# Towards the bow they stand bare above the rail, the planking not up yet.
		if t > 0.3:
			for side: float in [-1.0, 1.0]:
				var foot := Vector3(x, top, at.y + side * hb)
				cut.beam(foot, foot + Vector3(0.04, 0.55 - (t - 0.3) * 0.5, side * 0.06), 0.13, 0.13, Kit.PLANK, Kit.TAR)
		x += rng.randf_range(0.2, 0.26) if not pair else rng.randf_range(0.55, 0.95)
		pair = not pair
	cut.beam(Vector3(at.x + length * 0.5 - 0.1, 0.5, at.y), Vector3(at.x + length * 0.5 + 0.35, 2.9, at.y), 0.2, 0.2, Kit.TAR)
	for f: float in [-0.25, 0.1]:
		for side: float in [-1.0, 1.0]:
			var sx := at.x + f * length
			var hb := Kit.half_beam(at, length, beam, STOCKS, sx)
			cut.beam(Vector3(sx, 0.0, at.y + side * (hb + 1.0)), Vector3(sx, 1.25, at.y + side * hb * 0.95), 0.14, 0.14, Kit.TAR)